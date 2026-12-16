import AppKit
import Carbon
import Foundation

/// A rectangle in global screen coordinates with the origin at the top left (as AppleScript uses).
struct ScreenRect {
    let x: Int
    let y: Int
    let w: Int
    let h: Int
}

enum Screens {
    static func describe() -> String {
        NSScreen.screens.map { "\($0.localizedName) \(Int($0.frame.width))x\(Int($0.frame.height))" }.joined(separator: ", ")
    }

    /// Monitor 2: the vertical (portrait) monitor.
    static func verticalMonitor() throws -> NSScreen {
        guard let s = NSScreen.screens.first(where: { $0.frame.height > $0.frame.width }) else {
            throw StepError("No vertical monitor found. Screens: \(describe()).")
        }
        return s
    }

    static func halves(of s: NSScreen) -> (top: ScreenRect, bottom: ScreenRect) {
        let primaryHeight = NSScreen.screens[0].frame.height
        let vf = s.visibleFrame
        let x = Int(vf.minX)
        let topY = Int(primaryHeight - vf.maxY)
        let w = Int(vf.width)
        let half = Int(vf.height / 2)
        return (ScreenRect(x: x, y: topY, w: w, h: half), ScreenRect(x: x, y: topY + half, w: w, h: Int(vf.height) - half))
    }
}

enum Windows {
    /// Moves a window of another app (System Events, needs Accessibility).
    /// Picks the first window whose name contains `nameContains`, or else the largest window.
    static func move(process: String, nameContains: String?, to rect: ScreenRect) async throws {
        let filter = nameContains.map { Shell.asQuote($0) } ?? "\"\""
        try await Shell.osa("""
        tell application "System Events" to tell process \(Shell.asQuote(process))
            set target to missing value
            set want to \(filter)
            if want is not "" then
                repeat with w in windows
                    try
                        if (name of w) contains want then
                            set target to contents of w
                            exit repeat
                        end if
                    end try
                end repeat
            end if
            if target is missing value then
                set best to 0
                repeat with w in windows
                    set s to size of w
                    if (item 1 of s) * (item 2 of s) > best then
                        set best to (item 1 of s) * (item 2 of s)
                        set target to contents of w
                    end if
                end repeat
            end if
            if target is missing value then error "No window found for \(process)."
            set position of target to {\(rect.x), \(rect.y)}
            set size of target to {\(rect.w), \(rect.h)}
        end tell
        """)
    }
}

enum Keyboard {
    private static func prop(_ s: TISInputSource, _ key: CFString) -> AnyObject? {
        guard let p = TISGetInputSourceProperty(s, key) else { return nil }
        return Unmanaged<AnyObject>.fromOpaque(p).takeUnretainedValue()
    }

    private static func name(_ s: TISInputSource) -> String {
        prop(s, kTISPropertyLocalizedName) as? String ?? "?"
    }

    /// Selects the English (Canadian) keyboard layout, or else the first enabled English-type layout.
    static func selectEnglish() throws -> String {
        guard let list = TISCreateInputSourceList(nil, false)?.takeRetainedValue() as? [TISInputSource] else {
            throw StepError("Could not read the keyboard input sources.")
        }
        let layouts = list.filter {
            (prop($0, kTISPropertyInputSourceType) as? String) == (kTISTypeKeyboardLayout as String)
                && (prop($0, kTISPropertyInputSourceIsSelectCapable) as? Bool) == true
        }
        let pick = layouts.first { name($0).contains("Canad") && name($0).contains("English") }
            ?? layouts.first { name($0).contains("Canad") && !name($0).contains("French") && !name($0).contains("CSA") }
            ?? layouts.first
        guard let src = pick else {
            throw StepError("No English keyboard layout is turned on. Add English (Canadian) in System Settings > Keyboard > Input Sources.")
        }
        let err = TISSelectInputSource(src)
        if err != noErr { throw StepError("macOS refused to switch the keyboard (error \(err)).") }
        if let cur = TISCopyCurrentKeyboardInputSource()?.takeRetainedValue(), name(cur) != name(src) {
            throw StepError("The keyboard is still \(name(cur)).")
        }
        return name(src)
    }
}

enum Slides {
    /// Today, or the date in the AV_TEST_DATE environment variable (yyyy-MM-dd) for testing.
    static var today: Date {
        if let s = ProcessInfo.processInfo.environment["AV_TEST_DATE"] {
            let f = DateFormatter()
            f.dateFormat = "yyyy-MM-dd"
            if let d = f.date(from: s) { return d }
        }
        return Date()
    }

    private static func parts(_ d: Date) -> (y: Int, m: Int, d: Int) {
        let c = Calendar(identifier: .gregorian).dateComponents([.year, .month, .day], from: d)
        return (c.year!, c.month!, c.day!)
    }

    /// KSM: "2026년 12월 13일 주일예배.pptx"
    static func ksmNames(_ date: Date) -> [String] {
        let p = parts(date)
        return [
            "\(p.y)년 \(p.m)월 \(p.d)일 주일예배",
            String(format: "%d년 %02d월 %02d일 주일예배", p.y, p.m, p.d),
        ]
    }

    /// ESM: "ESM Sunday Slides (121326)" (MMDDYY)
    static func esmNames(_ date: Date) -> [String] {
        let p = parts(date)
        return [String(format: "ESM Sunday Slides (%02d%02d%02d)", p.m, p.d, p.y % 100)]
    }

    /// Finds the newest slide file in Downloads whose name starts with one of `names`.
    static func find(_ names: [String]) throws -> URL {
        let dir = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Downloads")
        let files = (try? FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: [.contentModificationDateKey])) ?? []
        let wants = names.map { $0.precomposedStringWithCanonicalMapping.lowercased() }
        let matches = files.filter { url in
            let ext = url.pathExtension.lowercased()
            guard ext == "pptx" || ext == "ppt" else { return false }
            let base = url.deletingPathExtension().lastPathComponent.precomposedStringWithCanonicalMapping.lowercased()
            return wants.contains { base.hasPrefix($0) }
        }
        let date: (URL) -> Date = { (try? $0.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ?? .distantPast }
        guard let newest = matches.max(by: { date($0) < date($1) }) else {
            throw StepError("No slide file named \"\(names[0]).pptx\" in Downloads.")
        }
        return newest
    }
}

enum Zoom {
    /// Turns https://...zoom.us/j/123?pwd=abc into zoommtg://zoom.us/join?confno=123&pwd=abc
    static func appURL(_ link: String) throws -> String {
        guard let c = URLComponents(string: link),
              let confno = c.path.split(separator: "/").last.map(String.init), confno.allSatisfy(\.isNumber) else {
            throw StepError("The Zoom link in config/Secrets.swift is not a normal meeting link.")
        }
        var out = URLComponents()
        out.scheme = "zoommtg"
        out.host = c.host ?? "zoom.us"
        out.path = "/join"
        out.queryItems = [URLQueryItem(name: "action", value: "join"), URLQueryItem(name: "confno", value: confno)]
            + (c.queryItems?.filter { $0.name == "pwd" } ?? [])
        return out.string!
    }

    static func meetingWindowOpen() async -> Bool {
        let names = (try? await Shell.osa("""
        tell application "System Events"
            if not (exists process "zoom.us") then return ""
            tell process "zoom.us" to return name of every window
        end tell
        """)) ?? ""
        return names.contains("Zoom Meeting") || names.contains("Meeting")
    }

    static func join(_ r: Runner) async throws {
        let url = try appURL(Secrets.zoomJoinURL)
        let res = await Shell.run("/usr/bin/open", [url])
        if res.status != 0 { throw StepError("Could not open Zoom: \(res.err)") }
        for _ in 0..<60 {
            try await r.wait(1)
            if await meetingWindowOpen() { return }
        }
        throw StepError("The Zoom meeting window did not open within 60 seconds.")
    }

    /// Opens the Participants panel (Command + U).
    static func openParticipants() async {
        _ = try? await Shell.osa("""
        tell application "zoom.us" to activate
        delay 0.5
        tell application "System Events" to keystroke "u" using command down
        """)
    }
}
