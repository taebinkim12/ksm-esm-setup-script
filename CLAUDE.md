# St. Tim's AV setup apps

## Project

- Two Swift apps that automate the church Mac before KSM (Korean service) and between KSM and ESM (English service).
- They control PowerPoint (AppleScript and menu clicks), OBS (OBS WebSocket 5, port 4455), Chrome (AppleScript and JavaScript in YouTube Studio), Zoom (link and keystrokes) and window positions (System Events).
- The step lists are in `App 1 Sunday Setup KSM (English).md` and `App 2 KSM to ESM (English).md`. The code follows them. When a step changes, update both the code and the step file.
- 태빈 (Taebin) manages the church AV. Other volunteers also run these apps.

## Build

- `./build.sh` builds both apps into `build/`. It needs `config/Secrets.swift` (made by `./setup-secrets.sh`).
- After a rebuild, Accessibility permission must be removed and added again for both apps.
- Test on a non-Sunday: `open --env AV_TEST_DATE=2026-12-13 "build/KSM to ESM.app"`.

## Rules

- Never commit `config/Secrets.swift` or `stream-key.txt`. Never print stream keys, the OBS password or the Zoom link in replies, logs or commits.
- Logs are in `~/Library/Logs/StTimsAV/`. Read the newest log first when something goes wrong.
- Going live on YouTube stays manual. Do not add code that clicks Go live.
- Steps that end or start a stream must keep `askFirst`.
- Every step must have a `manual` text that says what to do by hand.
- YouTube Studio buttons are found by their visible names in `YouTube.swift`. If a button is not found, check its current name on screen before changing code.

## How to reply

- Reply in the language of the question.
- Put the answer in the first line.
- Use short sentences, plain words and active voice.
- Write steps as a numbered list, one action per step.
- Put risks before the action they apply to.
