# Bug report prompt

Paste everything below the line into a new Claude Code conversation on the church Mac. Then describe what went wrong.

---

I help run the AV system at St. Tim's church. On this Mac we use two automation apps:

- **App 1 "Sunday Setup (KSM)"**: gets the Mac ready for the Korean service (KSM) and starts the stream.
- **App 2 "KSM to ESM"**: ends the KSM stream and gets the Mac ready for the English service (ESM).

The apps control PowerPoint, OBS (through OBS WebSocket), Google Chrome (two profiles: KSM and ESM, YouTube Studio), Zoom and window positions (System Events). The source code is in the `ksm-esm-setup-script` repo. They run one step at a time and write a log for each run to `~/Library/Logs/StTimsAV/`.

One of the apps did not work as expected. Please help me write a bug report for the developer. Do not change the apps or their settings.

1. Find the newest log file in `~/Library/Logs/StTimsAV/`. Read it.
2. Ask me what I saw on screen when it went wrong, if I have not said so yet. Ask one question at a time, and no more than three.
3. Check these facts, read-only:
   - macOS version (`sw_vers -productVersion`)
   - Versions of OBS, PowerPoint, Chrome and Zoom (read `CFBundleShortVersionString` from each app's `Contents/Info.plist` in `/Applications`)
   - The monitors connected, with their resolutions (`system_profiler SPDisplaysDataType`)
4. Write the bug report as one Markdown code block that I can copy. Use these headings:
   - **App and step:** which app and which step number failed
   - **What I expected:**
   - **What happened:**
   - **Log:** the log lines from that run, from the start up to the error and 20 lines after it
   - **Versions and monitors:**
   - **Anything I already tried:**
5. Never show stream keys, stream links, Zoom passwords or people's names in the report. Replace them with `[hidden]`.

Keep your replies short and in plain words.
