import AppKit
import ApplicationServices
import SwiftUI

/// One step of an app. `manual` says what a person does by hand if the step fails.
struct Step {
    let title: String
    let manual: String
    var askFirst: String? = nil
    let run: (Runner) async throws -> Void
}

enum StepState { case waiting, running, done, skipped, failed }

private struct StopRun: Error {}

@MainActor
final class Runner: ObservableObject {
    let appName: String
    let steps: [Step]
    let finalNote: String
    let log: Log

    @Published var states: [StepState]
    @Published var current: Int?
    @Published var status = "Press Start when you are ready."
    @Published var running = false
    @Published var practiceMode = false
    @Published var waiting = false

    var stopRequested = false
    var skipWaitRequested = false

    // Values shared between steps.
    var ksmTab: ChromeTab?
    var esmTab: ChromeTab?

    init(appName: String, logName: String, steps: [Step], finalNote: String) {
        self.appName = appName
        self.steps = steps
        self.finalNote = finalNote
        self.log = Log(name: logName)
        self.states = Array(repeating: .waiting, count: steps.count)
    }

    var startLabel: String {
        if let i = states.firstIndex(where: { $0 != .done && $0 != .skipped }), i > 0 {
            return "Continue from step \(i + 1)"
        }
        return "Start"
    }

    func reset() {
        states = Array(repeating: .waiting, count: steps.count)
        current = nil
        status = "Press Start when you are ready."
        say("Reset: all steps set back to waiting.")
    }

    func start() {
        guard !running else { return }
        Task { await runAll() }
    }

    // MARK: - Running

    private func runAll() async {
        running = true
        stopRequested = false
        say("Run started. App: \(appName). Practice mode: \(practiceMode ? "on" : "off").")
        say("macOS \(ProcessInfo.processInfo.operatingSystemVersionString). Screens: \(Screens.describe()).")
        if let d = ProcessInfo.processInfo.environment["AV_TEST_DATE"] { say("Test date in use: \(d)") }
        checkAccessibility()

        do {
            for i in steps.indices where states[i] != .done && states[i] != .skipped {
                try checkStop()
                current = i
                let step = steps[i]
                say("Step \(i + 1): \(step.title)")

                if practiceMode {
                    var text = "Practice mode."
                    if let q = step.askFirst { text += "\n\n\(q)" }
                    text += "\n\nIf it fails, by hand: \(step.manual)"
                    switch alert("Step \(i + 1): \(step.title)", text, ["Run this step", "Skip", "Stop"]) {
                    case 0: break
                    case 1: states[i] = .skipped; say("Skipped by user."); continue
                    default: throw StopRun()
                    }
                } else if let q = step.askFirst {
                    switch alert("Step \(i + 1): \(step.title)", q, ["Yes, do it", "Skip this step", "Stop"]) {
                    case 0: break
                    case 1: states[i] = .skipped; say("Skipped by user."); continue
                    default: throw StopRun()
                    }
                }

                while true {
                    states[i] = .running
                    do {
                        try await step.run(self)
                        states[i] = .done
                        say("Step \(i + 1) done.")
                        break
                    } catch is StopRun {
                        throw StopRun()
                    } catch {
                        states[i] = .failed
                        say("Step \(i + 1) failed: \(error)")
                        let choice = alert(
                            "Step \(i + 1) didn't finish",
                            "\(error)\n\nDo it by hand:\n\(step.manual)\n\nWhen it is done, click \"I did it by hand\".",
                            ["I did it by hand", "Try again", "Stop"])
                        if choice == 0 { states[i] = .done; say("Done by hand."); break }
                        if choice == 1 { say("Trying again."); continue }
                        throw StopRun()
                    }
                }
            }
            current = nil
            say("All steps finished.")
            status = "All steps finished."
            _ = alert("\(appName): finished", finalNote, ["OK"])
        } catch {
            say("Stopped.")
            status = "Stopped. Press \(startLabel) to go on."
        }
        waiting = false
        running = false
    }

    private func checkAccessibility() {
        let opts = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        if !AXIsProcessTrustedWithOptions(opts) {
            say("Accessibility permission is missing.")
            _ = alert("Permission needed",
                      "Turn on this app in System Settings > Privacy & Security > Accessibility. Then press Start again.\n\nSome steps will fail until then.",
                      ["OK"])
        }
    }

    // MARK: - Helpers for steps

    func say(_ text: String) {
        log.write(text)
        status = Log.mask(text)
    }

    func checkStop() throws {
        if stopRequested { throw StopRun() }
    }

    /// Yes/No question. Returns true for Yes.
    func ask(_ question: String) -> Bool {
        say("Asked: \(question)")
        let yes = alert(question, "", ["Yes", "No"]) == 0
        say("Answer: \(yes ? "Yes" : "No")")
        return yes
    }

    /// Shows instructions and waits until the person clicks Done.
    func guide(_ title: String, _ text: String) throws {
        say("Guide shown: \(title)")
        if alert(title, text, ["Done", "Stop"]) != 0 { throw StopRun() }
    }

    func wait(_ seconds: Double) async throws {
        var left = seconds
        while left > 0 {
            try checkStop()
            await Shell.sleep(min(0.25, left))
            left -= 0.25
        }
    }

    /// Waits until the given time today. The person can skip the wait.
    func waitUntil(hour: Int, minute: Int, reason: String) async throws {
        let cal = Calendar.current
        guard let target = cal.date(bySettingHour: hour, minute: minute, second: 0, of: Date()) else { return }
        skipWaitRequested = false
        waiting = true
        defer { waiting = false }
        log.write("Waiting until \(String(format: "%02d:%02d", hour, minute)): \(reason)")
        while Date() < target && !skipWaitRequested {
            try checkStop()
            let mins = Int(target.timeIntervalSinceNow / 60) + 1
            status = "Waiting until \(String(format: "%d:%02d", hour > 12 ? hour - 12 : hour, minute)) (\(mins) min): \(reason)"
            await Shell.sleep(1)
        }
    }

    /// Shows a dialog. Returns the index of the clicked button.
    func alert(_ title: String, _ text: String, _ buttons: [String]) -> Int {
        NSApp.activate(ignoringOtherApps: true)
        let a = NSAlert()
        a.messageText = title
        a.informativeText = Log.mask(text)
        for b in buttons { a.addButton(withTitle: b) }
        let r = a.runModal()
        return r.rawValue - NSApplication.ModalResponse.alertFirstButtonReturn.rawValue
    }
}

// MARK: - Window

struct RunnerView: View {
    @ObservedObject var r: Runner

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(r.appName).font(.title2).bold()
            Toggle("Practice mode (ask before every step)", isOn: $r.practiceMode)
                .disabled(r.running)
            List(r.steps.indices, id: \.self) { i in
                HStack(spacing: 8) {
                    icon(r.states[i])
                    Text("\(i + 1). \(r.steps[i].title)")
                        .fontWeight(r.current == i ? .bold : .regular)
                    if r.steps[i].askFirst != nil {
                        Text("asks first").font(.caption).foregroundColor(.secondary)
                    }
                }
            }
            Text(r.status)
                .font(.callout)
                .frame(maxWidth: .infinity, alignment: .leading)
                .textSelection(.enabled)
            HStack {
                Button(r.startLabel) { r.start() }
                    .disabled(r.running)
                    .keyboardShortcut(.defaultAction)
                if r.waiting {
                    Button("Skip waiting") { r.skipWaitRequested = true }
                }
                Button("Stop") { r.stopRequested = true }
                    .disabled(!r.running)
                Spacer()
                Button("Start over") { r.reset() }
                    .disabled(r.running)
                Button("Open log") { NSWorkspace.shared.open(r.log.url) }
            }
        }
        .padding()
        .frame(minWidth: 480, minHeight: 600)
        .onAppear {
            DispatchQueue.main.async {
                for w in NSApp.windows { w.level = .floating }
            }
        }
    }

    @ViewBuilder
    private func icon(_ s: StepState) -> some View {
        switch s {
        case .waiting: Image(systemName: "circle").foregroundColor(.secondary)
        case .running: Image(systemName: "arrow.right.circle.fill").foregroundColor(.blue)
        case .done: Image(systemName: "checkmark.circle.fill").foregroundColor(.green)
        case .skipped: Image(systemName: "minus.circle").foregroundColor(.orange)
        case .failed: Image(systemName: "exclamationmark.circle.fill").foregroundColor(.red)
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
}
