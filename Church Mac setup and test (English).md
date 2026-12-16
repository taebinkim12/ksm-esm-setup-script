# Church Mac: setup and first test

Follow this file at the church Mac. Part A is done once. Part B is a test run on a weekday. Part C is the first real Sunday.

Risk: `config/Secrets.swift` holds the stream keys. Never commit it, never send it, and never show it on a screen share.

## Part A. One-time setup (about 30 minutes)

### A1. Get the code

1. Open Terminal.
2. Install the Command Line Tools: `xcode-select --install`. Click Install, and wait until it finishes.
3. Go to your home folder: `cd ~`
4. Get the code: `git clone https://github.com/taebinkim12/ksm-esm-setup-script.git`
5. Go into the folder: `cd ksm-esm-setup-script`

### A2. Get the OBS WebSocket password

1. Open OBS.
2. Click Tools > WebSocket Server Settings.
3. Turn on **Enable WebSocket server**.
4. Check that Server Port is **4455**.
5. If **Enable Authentication** is on, click **Show Connect Info** and copy the password. If it is off, there is no password.
6. Click OK.

### A3. Save the secrets

You need four things: the KSM stream key, the ESM stream key, the OBS password from A2, and the ESM Zoom link (in Notes).

To find a stream key:

1. Open the congregation's Chrome (KSM or ESM).
2. Go to YouTube Studio > Go live.
3. Check that the stream key is **Default stream key**.
4. Click the copy icon next to the key.

Then save them:

1. In Terminal, run `./setup-secrets.sh`
2. Paste each value when asked. The typed text does not show on screen. This is normal.
3. The script saves `config/Secrets.swift`.

### A4. Build the apps

1. Run `./build.sh`
2. Wait for "Done. Apps are in build/."
3. In Finder, open the `ksm-esm-setup-script/build` folder.
4. Drag **Sunday Setup (KSM)** and **KSM to ESM** to the Dock.

### A5. Set up Chrome

The apps find the Chrome profiles by name. The names must contain "KSM" and "ESM".

1. Open KSM Chrome.
2. Click the profile picture at the top right. Check that the profile name contains **KSM**. If not, rename it (Customize profile).
3. In the menu bar, click View > Developer > **Allow JavaScript from Apple Events**. A check mark appears.
4. Do steps 1–3 again in ESM Chrome, with **ESM**.

### A6. Check the keyboard

1. Open System Settings > Keyboard > Input Sources > Edit.
2. Check that **English (Canadian)** is in the list. If not, add it.

### A7. Give permissions

1. Open **Sunday Setup (KSM)** from the Dock.
2. If macOS says the app is from an unknown developer, right-click the app and choose Open.
3. Press **Start**. macOS asks for Accessibility permission.
4. Open System Settings > Privacy & Security > Accessibility. Turn on **Sunday Setup (KSM)**.
5. Quit the app.
6. Do steps 1–5 again for **KSM to ESM**.
7. During the test runs, macOS asks "… wants to control …" for PowerPoint, Chrome, System Events and zoom.us. Click **Allow** each time.

Note: after every `./build.sh`, macOS treats the apps as new. In Accessibility, remove both apps with the minus (−) button, then turn them on again.

## Part B. Test run on a weekday (about 30 minutes)

Risk: these tests stream to YouTube for real. Viewers see nothing unless someone clicks Go live, so never click Go live during a test. Delete the test streams in YouTube Studio afterward.

Risk: App 2 ends the KSM stream. Never run it while a real stream is live.

### B1. Prepare test files

The apps look for slide files with the date in the name. Use last Sunday's date for the test.

1. Put a slide file in Downloads named like last Sunday's KSM file: `2026년 12월 13일 주일예배.pptx`
2. Put a slide file in Downloads named like last Sunday's ESM file: `ESM Sunday Slides (121326).pptx`
3. Turn on the Mac, monitors, projectors and mixer.

### B2. Test App 1 (Sunday Setup)

1. Open Terminal and go to the folder: `cd ~/ksm-esm-setup-script`
2. Start the app with the test date: `open --env AV_TEST_DATE=2026-12-13 "build/Sunday Setup (KSM).app"`
3. Turn on **Practice mode**.
4. Press **Start**.
5. For each step, click **Run this step**. Watch what happens.
6. For step 5 (the KSM stream), if no stream is scheduled, click **Skip**. Rev. Chung creates it on Saturdays.
7. At step 8 (Start streaming), click **Run this step** only if a test stream is open. Otherwise click **Skip**.
8. Write down every step that fails, and what the screen showed.

Check these during the run:

| Step | What to check |
|---|---|
| 1 Keyboard | The menu bar shows English (Canadian) |
| 2 Slides | The slides are on the projector, presenter notes on Monitor 1 |
| 3 OBS | OBS opens, the Praise scene is selected, slides show in the preview |
| 4 Chrome | KSM Chrome opens on the Live streaming page |
| 5 KSM stream | The app shows the right stream title and opens it |
| 6 Stream key | OBS Settings > Stream shows a key (don't show it to anyone) |
| 7 Windows | Chrome is on the top half of the vertical monitor, OBS on the bottom half |
| 8 Streaming | The OBS status at the bottom turns green |
| 9 Presenter View | PowerPoint comes to the front |

After the test:

1. In OBS, click Stop Streaming.
2. End the slide show.

### B3. Test App 2 (KSM to ESM)

1. Open KSM Chrome. Open a test stream's Live Control Room (or skip step 1 of the app).
2. Start the app with the test date: `open --env AV_TEST_DATE=2026-12-13 "build/KSM to ESM.app"`
3. Turn on **Practice mode**.
4. Press **Start**.
5. Step 1 ends a stream. Click **Run this step** only for a test stream. Otherwise click **Skip**.
6. Step 6 creates a real scheduled stream on the ESM channel. That is okay for a test. Delete it afterward.
7. Step 9 joins the real ESM Zoom meeting. Leave the meeting after the test.
8. At step 14 (Waiting Room), click **Skip waiting** instead of waiting until 11:55.
9. Write down every step that fails, and what the screen showed.

Check these during the run:

| Step | What to check |
|---|---|
| 1 End KSM stream | The stream ends and the KSM Chrome window closes |
| 2 Stop streaming | The OBS status at the bottom is no longer green |
| 3 Close KSM slides | The KSM file closes without a "Save?" question |
| 4 ESM slides | The slides are on the projector, presenter notes on Monitor 1 |
| 5 Chrome | ESM Chrome opens on the Live streaming page |
| 6 ESM stream | A new stream appears with the title "St Timothy's ESM Worship - Sunday, December 13, 2026" |
| 7 Stream key | OBS has the ESM key |
| 8 Virtual Camera | The OBS button shows Stop Virtual Camera |
| 9 Zoom | The ESM meeting opens and the Participants panel shows |
| 11 Windows | Chrome and Zoom on the top half of the vertical monitor, OBS on the bottom half |
| 13 Streaming | The OBS status turns green |

After the test:

1. In OBS, click Stop Streaming and Stop Virtual Camera.
2. Leave the Zoom meeting.
3. In ESM YouTube Studio, delete the test stream.
4. Delete the test slide files from Downloads.

### B4. Report problems

1. In Terminal, in the `ksm-esm-setup-script` folder, run `claude`.
2. Open `Bug report prompt (English).md`. Copy everything below the line and paste it into Claude Code.
3. Describe what went wrong. Answer its questions.
4. Copy the bug report it writes and send it to Taebin's Claude Code session.

If you fix something on the church Mac instead:

1. Run `./build.sh` again.
2. Turn the apps off and on again in Accessibility (see the note in A7).
3. Never commit `config/Secrets.swift`.

## Part C. First real Sunday

1. Keep **Practice mode** on for the first Sunday. You can skip any step and do it by hand.
2. Do the manual tasks at the top of each step file before you press Start.
3. Open the app from the Dock. Don't use a test date on Sunday.
4. If a step fails, choose **I did it by hand** and keep going. Report it after the service.
5. Going live on YouTube is always done by a person. The app never clicks Go live.

## Updating the apps later

1. In Terminal: `cd ~/ksm-esm-setup-script`
2. Get the newest code: `git pull`
3. Build again: `./build.sh`
4. Turn the apps off and on again in Accessibility.
