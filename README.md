# St. Tim's AV setup apps

Two Mac apps for the church Mac (Apple silicon):

- **Sunday Setup (KSM)**: gets the Mac ready for KSM and starts streaming in OBS.
- **KSM to ESM**: ends the KSM stream and gets the Mac ready for ESM.

Neither app clicks **Go live** on YouTube. A person does that.

Each app shows its steps in a small window and runs them in order. If a step fails, the app tells you what to do by hand. Then you choose **I did it by hand**, **Try again** or **Stop**. Steps that are public (ending a stream, starting a stream) always ask first.

The detailed steps are in `App 1 Sunday Setup KSM (English).md` and `App 2 KSM to ESM (English).md`.

## One-time setup on the church Mac

For the full step-by-step setup and a test plan, see `Church Mac setup and test (English).md`.

Risk: `config/Secrets.swift` holds the stream keys. Never commit it, and never share it. `.gitignore` already excludes it.

1. Install the Command Line Tools: `xcode-select --install`
2. Clone this repo: `git clone https://github.com/taebinkim12/ksm-esm-setup-script.git`
3. In the repo folder, run `./setup-secrets.sh`. Enter the two stream keys, the OBS WebSocket password and the ESM Zoom link.
4. Run `./build.sh`. The apps appear in `build/`. Drag them to the Dock.
5. **OBS:** Tools > WebSocket Server Settings. Turn on **Enable WebSocket server**. Keep port 4455. If **Enable Authentication** is on, the password must match the one in step 3.
6. **Chrome:** the two profiles' names must contain "KSM" and "ESM". In a window of each profile, turn on **View > Developer > Allow JavaScript from Apple Events**.
7. **Keyboard:** English (Canadian) must be turned on in System Settings > Keyboard > Input Sources.
8. **First run:** macOS asks for permissions.
   - Accessibility: System Settings > Privacy & Security > Accessibility. Turn on both apps.
   - Automation: click **Allow** for PowerPoint, Chrome, System Events and zoom.us.

After every rebuild (`./build.sh`), macOS treats the app as new. In Accessibility, remove both apps with the minus button and add them again.

## Using the apps

1. Do the manual tasks at the top of each step file first. For example, turn on the hardware and download the slides.
2. Open the app and press **Start**.
3. Answer the questions. Watch the window for the current step.
4. **Practice mode** asks before every step and lets you skip steps. Use it the first few times.
5. **Stop** stops after the current action. Press **Continue from step N** to go on.

To try the apps on a day that is not Sunday, give them a date for the slide file names and stream title:

```
open --env AV_TEST_DATE=2026-12-13 "build/KSM to ESM.app"
```

## Logs and bugs

Each run writes a log to `~/Library/Logs/StTimsAV/`. Click **Open log** in the app to see it. Logs hide stream keys and the Zoom password.

To report a bug, use `Bug report prompt (English).md`.

## What has not been tested

The code compiles and the non-screen parts were checked. Nothing has been tried on the church Mac yet. These parts depend on what the screens there look like:

- YouTube Studio buttons are found by their names: "Schedule stream", "Reuse settings", "Next", "Done", "End stream", "End". If YouTube renames a button, that step fails and asks you to do it by hand.
- PowerPoint's Slide Show > Set Up Show window is used to pick the projector monitor.
- Zoom: the app joins the meeting and opens Participants. Renaming, host tools and the Waiting Room are shown as a checklist for a person to do.

## Code layout

| Path | What it is |
|---|---|
| `Sources/SundaySetup/` | App 1 steps |
| `Sources/KSMtoESM/` | App 2 steps |
| `Sources/Shared/Runner.swift` | Step runner, window and dialogs |
| `Sources/Shared/OBS.swift` | OBS WebSocket (scene, stream key, start/stop, Virtual Camera) |
| `Sources/Shared/Chrome.swift`, `YouTube.swift` | Chrome profiles, tabs and YouTube Studio clicks |
| `Sources/Shared/PowerPoint.swift` | Open slides, set the show monitor, start and end the show |
| `Sources/Shared/Mac.swift` | Keyboard, monitors, window moves, slide file names, Zoom |
| `Sources/Shared/Config.swift` | Settings that are safe to share (channel IDs, scene name, times) |
| `config/Secrets.swift` | Stream keys, passwords, Zoom link. Not in git |
