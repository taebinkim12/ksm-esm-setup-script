import SwiftUI

// App 2: KSM to ESM. Steps follow "App 2 KSM to ESM (English).md".

@MainActor
func ksmToEsmSteps() -> [Step] {
    [
        Step(title: "End the KSM stream on YouTube and close KSM Chrome",
             manual: "In the KSM YouTube Studio tab, click End stream, then End. Close that Chrome window.",
             askFirst: "End the KSM live stream on YouTube now?\n\nViewers can no longer watch live after this.") { r in
            let all = try await Chrome.tabs()
            let control = all.filter { $0.url.contains("studio.youtube.com/video/") && $0.url.contains("livestreaming") }
            let onChannel = all.filter { $0.url.contains(Config.ksmChannelID) }
            guard let tab = control.first ?? onChannel.first else {
                throw StepError("The KSM YouTube Studio tab was not found in Chrome.")
            }
            if control.count > 1 { r.say("More than one Live Control Room tab is open. Using the first one.") }
            r.say("KSM tab: \(tab.url)")
            try await Chrome.bringToFront(tab)
            try await YouTube.click(tab, ["End stream"], r)
            try await YouTube.click(tab, ["End"], inDialog: true, timeout: 10, r)
            try await r.wait(3)
            try await Chrome.closeWindow(tab)
            r.say("KSM Chrome window closed.")
        },

        Step(title: "Stop streaming in OBS",
             manual: "In OBS, click Stop Streaming.") { r in
            try await OBS.shared.openAndConnect(r)
            try await OBS.shared.stopStreaming(r)
        },

        Step(title: "Close the KSM slides",
             manual: "Press Esc to end the slide show. Close the KSM file without saving.") { _ in
            try await PowerPoint.closeAll()
        },

        Step(title: "Open the ESM slides and start the slide show",
             manual: "Open \"ESM Sunday Slides (MMDDYY)\" from Downloads. Click Slide Show > Play from Start. If the slides are not on the projector, see Manual 2.1.") { r in
            let file = try Slides.find(Slides.esmNames(Slides.today))
            r.say("Slide file: \(file.lastPathComponent)")
            try await PowerPoint.openAndStart(file, r)
        },

        Step(title: "Open ESM Chrome and YouTube Studio",
             manual: "Open ESM Chrome. Go to YouTube Studio > Go live (Manage).") { r in
            let profile = try Chrome.profileDirectory(named: Config.esmChromeProfileName)
            r.say("ESM Chrome profile folder: \(profile)")
            try await Chrome.open(Config.liveStreamingPage(Config.esmChannelID), profile: profile)
            let tab = try await Chrome.waitForTab(r) { $0.contains(Config.esmChannelID) && $0.contains("livestreaming") }
            try await Chrome.waitLoaded(tab, r)
            r.esmTab = tab
        },

        Step(title: "Create the ESM stream",
             manual: "In ESM YouTube Studio: Schedule stream > choose the most recent Sunday stream > Reuse settings > set the title to \"\(esmTitle())\" > Next until Done > Done.") { r in
            guard let tab = r.esmTab else { throw StepError("The ESM YouTube Studio tab is not known. Run step 5 first.") }
            try await Chrome.bringToFront(tab)
            try await YouTube.click(tab, ["Schedule stream"], timeout: 20, r)
            try await r.wait(2)
            let picked = try await YouTube.pickSunday(tab, r)
            r.say("YouTube: \(picked)")
            do {
                try await YouTube.click(tab, ["Reuse settings"], inDialog: true, timeout: 8, r)
            } catch {
                r.say("No Reuse settings button found. Going on (the choice may already be applied).")
            }
            try await r.wait(2)
            try await YouTube.setTitle(tab, esmTitle(), r)
            r.say("Title set: \(esmTitle())")
            for _ in 0..<5 {
                if try await YouTube.exists(tab, ["Done"], inDialog: true) {
                    try await YouTube.click(tab, ["Done"], inDialog: true, timeout: 5, r)
                    break
                }
                try await YouTube.click(tab, ["Next"], inDialog: true, timeout: 8, r)
            }
            try await r.wait(3)
            if try await YouTube.dialogOpen(tab) {
                throw StepError("The Schedule stream window is still open.")
            }
            r.esmTab = ChromeTab(window: tab.window, tab: tab.tab, url: try await Chrome.url(of: tab))
        },

        Step(title: "Put the ESM stream key into OBS",
             manual: "In ESM YouTube Studio, copy the Default stream key. In OBS: Settings > Stream > Stream Key, paste, Apply, OK.") { r in
            try await OBS.shared.openAndConnect(r)
            try await OBS.shared.setStreamKey(Secrets.esmStreamKey, r)
        },

        Step(title: "Start the Virtual Camera in OBS",
             manual: "In OBS, click Start Virtual Camera.") { r in
            try await OBS.shared.openAndConnect(r)
            try await OBS.shared.startVirtualCam(r)
        },

        Step(title: "Start the ESM Zoom meeting",
             manual: "Open the ESM Zoom link from Notes and start the meeting.") { r in
            try await Zoom.join(r)
            r.say("Zoom meeting window is open.")
            await Zoom.openParticipants()
        },

        Step(title: "Set up Zoom for the service",
             manual: "Rename us to St Timothy. More > Host tools: turn off Unmute themselves.") { r in
            try r.guide("Set up Zoom", """
            Do these in Zoom, then click Done:
            1. Check that the video shows the OBS picture (OBS Virtual Camera), not the OBS logo.
            2. Check the audio: Microphone = BlackHole 2ch. Speaker = X-USB.
            3. In Participants, rename us to St Timothy.
            4. More > Host tools: turn off "Unmute themselves".
            Leave the Waiting Room on. The app reminds you at \(Config.waitingRoomReminderHour):\(String(format: "%02d", Config.waitingRoomReminderMinute)).
            """)
        },

        Step(title: "Arrange the windows on Monitor 2",
             manual: "Put ESM Chrome and Zoom on the top half of the vertical monitor and OBS on the bottom half.") { r in
            let halves = Screens.halves(of: try Screens.verticalMonitor())
            try await Windows.move(process: "OBS", nameContains: "OBS", to: halves.bottom)
            try await Windows.move(process: "zoom.us", nameContains: "Meeting", to: halves.top)
            if let tab = r.esmTab {
                try await Chrome.setBounds(tab, halves.top)
                try await Chrome.bringToFront(tab)
            }
        },

        Step(title: "Choose the Praise scene in OBS",
             manual: "In OBS, click the Praise scene. If the slides don't show in the preview, see Manual 2.2.") { r in
            try await OBS.shared.openAndConnect(r)
            try await OBS.shared.setScene(Config.obsServiceScene)
            try await r.wait(1)
            if !r.ask("Do the slides show in the OBS preview?") {
                throw StepError("The slides don't show in OBS.")
            }
        },

        Step(title: "Start streaming in OBS",
             manual: "In OBS, click Start Streaming. The status at the bottom turns green.",
             askFirst: "Start streaming in OBS now?\n\nYouTube receives the picture, but viewers see nothing until someone clicks Go live.") { r in
            try await OBS.shared.openAndConnect(r)
            try await OBS.shared.startStreaming(r)
            r.say("OBS is streaming. Check that the ESM YouTube Studio preview shows the OBS picture.")
        },

        Step(title: "Turn off the Zoom Waiting Room (reminder)",
             manual: "In Zoom, turn off the Waiting Room.") { r in
            try await r.waitUntil(hour: Config.waitingRoomReminderHour, minute: Config.waitingRoomReminderMinute,
                                  reason: "then remind you to turn off the Zoom Waiting Room.")
            NSSound.beep()
            try r.guide("Turn off the Waiting Room", """
            Worship starts at 12 p.m.
            In Zoom, click Security and turn off "Enable waiting room". Admit anyone still waiting.
            """)
        },
    ]
}

/// "St Timothy's ESM Worship - Sunday, December 13, 2026"
func esmTitle() -> String {
    let f = DateFormatter()
    f.locale = Locale(identifier: "en_US")
    f.dateFormat = "EEEE, MMMM d, yyyy"
    return String(format: Config.esmTitleFormat, f.string(from: Slides.today))
}

@main
struct KSMtoESMApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var delegate
    @StateObject private var runner = Runner(
        appName: "KSM to ESM",
        logName: "KSM to ESM",
        steps: ksmToEsmSteps(),
        finalNote: """
        Still to do by hand:
        1. Check that the ESM YouTube Studio preview shows the OBS picture.
        2. Click Go live in ESM YouTube Studio before worship begins.
        """)

    var body: some Scene {
        WindowGroup { RunnerView(r: runner) }
    }
}
