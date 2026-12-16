import Foundation

/// Controls Microsoft PowerPoint with AppleScript and menu clicks (System Events).
enum PowerPoint {
    /// Opens the file (with Launch Services, so PowerPoint gets file access) and waits until it is open.
    static func open(_ file: URL, _ r: Runner) async throws {
        let res = await Shell.run("/usr/bin/open", ["-a", "Microsoft PowerPoint", file.path])
        if res.status != 0 { throw StepError("Could not open \(file.lastPathComponent): \(res.err)") }
        let want = file.lastPathComponent.precomposedStringWithCanonicalMapping
        for _ in 0..<60 {
            try await r.wait(1)
            let names = (try? await Shell.osa("""
            tell application "Microsoft PowerPoint"
                set nameList to ""
                repeat with p in presentations
                    set nameList to nameList & (name of p) & linefeed
                end repeat
                return nameList
            end tell
            """)) ?? ""
            if names.precomposedStringWithCanonicalMapping.split(separator: "\n").contains(where: { String($0) == want }) {
                await r.say("PowerPoint opened \(file.lastPathComponent).")
                return
            }
        }
        throw StepError("PowerPoint did not open \(file.lastPathComponent) within 60 seconds.")
    }

    /// Sets Slide Show > Set Up Show > Slide show monitor. Returns all choices in that menu.
    @discardableResult
    static func setShowMonitor(_ choice: String) async throws -> [String] {
        let out = try await Shell.osa("""
        tell application "Microsoft PowerPoint" to activate
        delay 0.5
        tell application "System Events" to tell process "Microsoft PowerPoint"
            set mi to (first menu item of menu 1 of menu bar item "Slide Show" of menu bar 1 whose name starts with "Set Up Show")
            click mi
            delay 1.5
            set w to window 1
            if exists sheet 1 of window 1 then set w to sheet 1 of window 1
            set found to false
            set opts to ""
            repeat with e in (entire contents of w)
                if class of e is pop up button then
                    click e
                    delay 0.5
                    set names to {}
                    try
                        set names to name of every menu item of menu 1 of e
                    end try
                    set isMonitor to false
                    repeat with n in names
                        try
                            set s to n as text
                            if s starts with "Monitor" or s is "Automatic" then set isMonitor to true
                        end try
                    end repeat
                    if isMonitor then
                        repeat with n in names
                            try
                                set opts to opts & (n as text) & linefeed
                            end try
                        end repeat
                        click menu item \(Shell.asQuote(choice)) of menu 1 of e
                        set found to true
                        exit repeat
                    else
                        key code 53
                        delay 0.3
                    end if
                end if
            end repeat
            if not found then
                key code 53
                error "The Slide show monitor menu was not found in Set Up Show."
            end if
            delay 0.5
            set okDone to false
            try
                click button "OK" of w
                set okDone to true
            end try
            if not okDone then
                repeat with e in (entire contents of w)
                    if class of e is button and name of e is "OK" then
                        click e
                        set okDone to true
                        exit repeat
                    end if
                end repeat
            end if
            if not okDone then error "The OK button was not found in Set Up Show."
            return opts
        end tell
        """)
        return out.split(separator: "\n").map(String.init).filter { !$0.isEmpty && $0 != "missing value" }
    }

    static func playFromStart() async throws {
        do {
            try await Shell.osa("""
            tell application "Microsoft PowerPoint" to activate
            delay 0.5
            tell application "System Events" to tell process "Microsoft PowerPoint"
                click menu item "Play from Start" of menu 1 of menu bar item "Slide Show" of menu bar 1
            end tell
            """)
        } catch {
            try await Shell.osa("tell application \"Microsoft PowerPoint\" to run slide show slide show settings of active presentation")
        }
    }

    static func exitShow() async {
        let ok = (try? await Shell.osa("""
        tell application "Microsoft PowerPoint"
            repeat while (count of slide show windows) > 0
                exit slide show (slide show view of slide show window 1)
            end repeat
        end tell
        """)) != nil
        if !ok {
            _ = try? await Shell.osa("""
            tell application "Microsoft PowerPoint" to activate
            delay 0.3
            tell application "System Events" to key code 53
            """)
        }
        await Shell.sleep(1)
    }

    /// Ends any slide show and closes every open presentation without saving.
    static func closeAll() async throws {
        await exitShow()
        try await Shell.osa("""
        tell application "Microsoft PowerPoint"
            repeat while (count of presentations) > 0
                close presentation 1 saving no
            end repeat
        end tell
        """)
    }

    /// Opens the file, starts the show, and asks until the slides are on the projector.
    static func openAndStart(_ file: URL, _ r: Runner) async throws {
        try await open(file, r)

        var options: [String] = []
        do {
            options = try await setShowMonitor(Config.powerPointFirstMonitor)
            await r.say("Slide show monitor set to \(Config.powerPointFirstMonitor). Choices: \(options.joined(separator: ", ")).")
        } catch {
            await r.say("Could not set the slide show monitor: \(error)")
        }

        try await playFromStart()
        try await r.wait(3)
        let question = "Are the slides on the projector screen, with presenter notes on Monitor 1?"
        if await r.ask(question) { return }

        var tried: Set<String> = [Config.powerPointFirstMonitor]
        for opt in options where !tried.contains(opt) {
            tried.insert(opt)
            await r.say("Trying slide show monitor: \(opt)")
            await exitShow()
            try await setShowMonitor(opt)
            try await playFromStart()
            try await r.wait(3)
            if await r.ask(question) { return }
        }
        throw StepError("The slides did not show on the projector.")
    }

    static func showPresenterView() async throws {
        try await Shell.osa("tell application \"Microsoft PowerPoint\" to activate")
    }
}
