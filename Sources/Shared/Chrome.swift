import AppKit
import Foundation

struct ChromeTab {
    let window: Int
    let tab: Int
    let url: String
}

/// Controls Google Chrome with AppleScript.
/// JavaScript needs View > Developer > Allow JavaScript from Apple Events (turn it on in each profile).
enum Chrome {
    static var isRunning: Bool {
        !NSRunningApplication.runningApplications(withBundleIdentifier: "com.google.Chrome").isEmpty
    }

    /// Finds the profile folder (e.g. "Profile 2") whose name contains `name`.
    static func profileDirectory(named name: String) throws -> String {
        let url = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Application Support/Google/Chrome/Local State")
        guard let data = try? Data(contentsOf: url),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let cache = (json["profile"] as? [String: Any])?["info_cache"] as? [String: Any] else {
            throw StepError("Could not read Chrome's profile list.")
        }
        var seen: [String] = []
        for (dir, info) in cache.sorted(by: { $0.key < $1.key }) {
            let i = info as? [String: Any] ?? [:]
            let names = [i["name"] as? String, i["shortcut_name"] as? String, i["gaia_given_name"] as? String].compactMap { $0 }
            seen.append("\(dir) = \(names.first ?? "?")")
            if names.contains(where: { $0.localizedCaseInsensitiveContains(name) }) { return dir }
        }
        throw StepError("No Chrome profile has \"\(name)\" in its name. Profiles on this Mac: \(seen.joined(separator: ", ")). Change the profile name in Chrome, or change Config.swift.")
    }

    /// Opens a URL in a new window of the given profile.
    static func open(_ url: String, profile: String) async throws {
        let r = await Shell.run("/usr/bin/open", ["-na", "Google Chrome", "--args", "--profile-directory=\(profile)", "--new-window", url])
        if r.status != 0 { throw StepError("Could not open Chrome: \(r.err)") }
    }

    static func tabs() async throws -> [ChromeTab] {
        guard isRunning else { return [] }
        let out = try await Shell.osa("""
        tell application "Google Chrome"
            set out to ""
            repeat with w in windows
                set wid to id of w
                repeat with t in tabs of w
                    set out to out & wid & "\\t" & (id of t) & "\\t" & (URL of t) & linefeed
                end repeat
            end repeat
            return out
        end tell
        """)
        return out.split(separator: "\n").compactMap { line in
            let p = line.split(separator: "\t", maxSplits: 2, omittingEmptySubsequences: false)
            guard p.count == 3, let w = Int(p[0]), let t = Int(p[1]) else { return nil }
            return ChromeTab(window: w, tab: t, url: String(p[2]))
        }
    }

    static func waitForTab(_ r: Runner, timeout: Double = 30, where match: @escaping (String) -> Bool) async throws -> ChromeTab {
        let end = Date().addingTimeInterval(timeout)
        while Date() < end {
            try await r.checkStop()
            if let t = try await tabs().first(where: { match($0.url) }) { return t }
            await Shell.sleep(1)
        }
        throw StepError("The Chrome tab did not appear within \(Int(timeout)) seconds.")
    }

    private static func ref(_ t: ChromeTab) -> String {
        "tab id \(t.tab) of window id \(t.window)"
    }

    static func url(of t: ChromeTab) async throws -> String {
        try await Shell.osa("tell application \"Google Chrome\" to return URL of \(ref(t))")
    }

    static func waitLoaded(_ t: ChromeTab, _ r: Runner, timeout: Double = 30) async throws {
        let end = Date().addingTimeInterval(timeout)
        while Date() < end {
            try await r.checkStop()
            let loading = try await Shell.osa("tell application \"Google Chrome\" to return loading of \(ref(t))")
            if loading == "false" {
                try await r.wait(2) // YouTube Studio builds the page after loading.
                return
            }
            await Shell.sleep(0.5)
        }
        throw StepError("The page did not finish loading within \(Int(timeout)) seconds.")
    }

    static func setURL(_ t: ChromeTab, _ url: String) async throws {
        try await Shell.osa("tell application \"Google Chrome\" to set URL of \(ref(t)) to \(Shell.asQuote(url))")
    }

    /// Runs JavaScript in the tab and returns the result as text.
    static func js(_ t: ChromeTab, _ code: String) async throws -> String {
        do {
            return try await Shell.osa("tell application \"Google Chrome\" to execute \(ref(t)) javascript \(Shell.asQuote(code))")
        } catch let e as StepError {
            if e.message.localizedCaseInsensitiveContains("JavaScript") && e.message.localizedCaseInsensitiveContains("Apple") {
                throw StepError("Chrome blocks JavaScript from the app. In this Chrome profile, turn on View > Developer > Allow JavaScript from Apple Events.")
            }
            throw e
        }
    }

    /// Makes the tab active and its window the front Chrome window.
    static func bringToFront(_ t: ChromeTab) async throws {
        try await Shell.osa("""
        tell application "Google Chrome"
            set w to window id \(t.window)
            set i to 1
            repeat with x in tabs of w
                if id of x is \(t.tab) then exit repeat
                set i to i + 1
            end repeat
            set active tab index of w to i
            set index of w to 1
            activate
        end tell
        """)
    }

    static func setBounds(_ t: ChromeTab, _ rect: ScreenRect) async throws {
        try await Shell.osa("tell application \"Google Chrome\" to set bounds of window id \(t.window) to {\(rect.x), \(rect.y), \(rect.x + rect.w), \(rect.y + rect.h)}")
    }

    static func closeWindow(_ t: ChromeTab) async throws {
        try await Shell.osa("tell application \"Google Chrome\" to close window id \(t.window)")
    }
}
