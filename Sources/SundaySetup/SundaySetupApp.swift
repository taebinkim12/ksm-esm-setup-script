import SwiftUI

// App 1: Sunday Setup (KSM). Steps follow "App 1 Sunday Setup KSM (English).md".

@MainActor
func sundaySetupSteps() -> [Step] {
    [
        Step(title: "Set the keyboard to English (Canadian)",
             manual: "Press the fn key until the menu bar shows English (Canadian).") { r in
            let name = try Keyboard.selectEnglish()
            r.say("Keyboard is now \(name).")
        },

        Step(title: "Open this week's slides and start the slide show",
             manual: "Open this week's file from Downloads (\"YYYY년 M월 D일 주일예배\"). Click Slide Show > Play from Start. If the slides are not on the projector, see Manual 2.1.") { r in
            let file = try Slides.find(Slides.ksmNames(Slides.today))
            r.say("Slide file: \(file.lastPathComponent)")
            try await PowerPoint.openAndStart(file, r)
        },

        Step(title: "Open OBS and choose the Praise scene",
             manual: "Open OBS and click the Praise scene. If the slides don't show in the preview, see Manual 2.2.") { r in
            try await OBS.shared.openAndConnect(r)
            try await OBS.shared.setScene(Config.obsServiceScene)
            r.say("OBS scene: \(Config.obsServiceScene)")
            try await r.wait(1)
            if !r.ask("Do the slides show in the OBS preview?") {
                throw StepError("The slides don't show in OBS.")
            }
        },

        Step(title: "Open KSM Chrome and YouTube Studio",
             manual: "Open KSM Chrome. Go to YouTube Studio > Go live (Manage).") { r in
            let profile = try Chrome.profileDirectory(named: Config.ksmChromeProfileName)
            r.say("KSM Chrome profile folder: \(profile)")
            try await Chrome.open(Config.liveStreamingPage(Config.ksmChannelID), profile: profile)
            let tab = try await Chrome.waitForTab(r) { $0.contains(Config.ksmChannelID) && $0.contains("livestreaming") }
            try await Chrome.waitLoaded(tab, r)
            r.ksmTab = tab
        },

        Step(title: "Open the KSM stream Rev. Chung created",
             manual: "In KSM YouTube Studio, click today's stream. If it isn't there, create it (Manual 2.3, Step 2) and open it.") { r in
            guard let tab = r.ksmTab else { throw StepError("The KSM YouTube Studio tab is not known. Run step 4 first.") }
            let list = try await YouTube.streams(tab, r)
            r.say("Streams found: \(list.map(\.title).joined(separator: " | "))")
            guard let first = list.first else {
                throw StepError("No scheduled stream was found. Rev. Chung's stream may be missing. A person needs to create it.")
            }
            let title = first.title.isEmpty ? "(no title found)" : first.title
            guard r.ask("Is this today's KSM stream?\n\n\(title)") else {
                throw StepError("The first stream in the list is not today's stream.")
            }
            try await Chrome.setURL(tab, "https://studio.youtube.com/video/\(first.id)/livestreaming")
            try await Chrome.waitLoaded(tab, r)
            r.ksmTab = ChromeTab(window: tab.window, tab: tab.tab, url: try await Chrome.url(of: tab))
        },

        Step(title: "Put the KSM stream key into OBS",
             manual: "In YouTube Studio, copy the Default stream key. In OBS: Settings > Stream > Stream Key, paste, Apply, OK.") { r in
            try await OBS.shared.openAndConnect(r)
            try await OBS.shared.setStreamKey(Secrets.ksmStreamKey, r)
        },

        Step(title: "Arrange the windows on Monitor 2",
             manual: "Put KSM Chrome on the top half of the vertical monitor and OBS on the bottom half.") { r in
            let halves = Screens.halves(of: try Screens.verticalMonitor())
            if let tab = r.ksmTab {
                try await Chrome.setBounds(tab, halves.top)
                try await Chrome.bringToFront(tab)
            }
            try await Windows.move(process: "OBS", nameContains: "OBS", to: halves.bottom)
        },

        Step(title: "Start streaming in OBS",
             manual: "In OBS, click Start Streaming. The status at the bottom turns green.",
             askFirst: "Start streaming in OBS now?\n\nYouTube receives the picture, but viewers see nothing until someone clicks Go live.") { r in
            try await OBS.shared.openAndConnect(r)
            try await OBS.shared.startStreaming(r)
            r.say("OBS is streaming. Check that the YouTube Studio preview shows the OBS picture.")
        },

        Step(title: "Bring Presenter View to the front",
             manual: "Click the PowerPoint Presenter View on Monitor 1.") { _ in
            try await PowerPoint.showPresenterView()
        },
    ]
}

@main
struct SundaySetupApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var delegate
    @StateObject private var runner = Runner(
        appName: "Sunday Setup (KSM)",
        logName: "Sunday Setup",
        steps: sundaySetupSteps(),
        finalNote: """
        Still to do by hand:
        1. Open this week's sermon script.
        2. Check that the YouTube Studio preview shows the OBS picture.
        3. Click Go live in YouTube Studio before worship begins.
        4. Play quiet background music (a praise song without lyrics).
        """)

    var body: some Scene {
        WindowGroup { RunnerView(r: runner) }
    }
}
