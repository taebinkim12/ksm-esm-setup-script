# App 1: Sunday Setup (KSM)

What the app does: gets the church Mac ready for KSM and starts the stream.
When to run it: on Sunday morning, after the hardware is on and the camcorder is connected.

## How to write a step

Write one action per step. For each step, fill in these lines:

- **Program:** OBS, PowerPoint, Chrome (KSM), Chrome (ESM), Zoom, Rectangle, X32, Finder, other.
- **Action:** what happens, in plain words.
- **How:** the exact button, menu or key. Copy the label exactly as it appears on screen. For example: click **Go live**, or press **Command + Enter**.
- **Where on screen:** which monitor, and where on that monitor. For example: Monitor 2, top right of the Chrome window.
- **Check:** what you see when the step worked. The app waits for this before it goes on.
- **Ask first?:** Yes if the app must stop and ask before this step. Use Yes for anything public, such as going live.
- **If it fails:** what a person should do.

Delete or change any step below. These drafts come from the AV Manual v1.0. Add screenshots to `apps/screenshots/` and name them after the step, for example `1-07 go live.png`. Crop out names, stream links and keys.

## Done by a person before the app runs

These stay manual. Change this list if you want.

1. Check that the Mac, monitors, projectors, monitoring TV and mixer are on.
2. Connect the camcorder to the Mac and set the framing.
3. Download this week's slide file.

## Done by a person after the app runs
1. Open up this week's sermon script
2. Click on "Go Live" in YouTube studio before worship begins
3. Play background music - any quiet praise song without lyrics will do

## Steps

### Step 1. Set the keyboard to English (Canadian)

- **Program:** macOS
- **Action:** Switch the input source to English (Canadian). The B key does not work in Korean.
- **How:**
- **Where on screen:**
- **Check:**
- **Ask first?:** No
- **If it fails:**

### Step 2. Open and start this week's slide file

- **Program:** PowerPoint
- **Action:** Open the slide file.
- **How:** File is kept at Downloads folder. KSM names it as "2026년 12월 13일 주일예배.pptx" In terms of starting the show, Slide Show > Play from Start
- **Where on screen:** presenter's note should be on monitor 1 and the actual powerpoint should be on projector screen (but I can't fix the monitor number that powerpoint associates to the projector screen)
- **Check:** : see how it fails section
- **Ask first?:** No
- **If it fails:** I think mechanism where the app tries display the slide show to powerpoint's monitor 2 first, ask the user if the powerpoint is on the projector, if yes move on to next step, if not, end the slide show, change the monitor to display the powerpoint and then move on. User can fix it by Manual 2.2, "When slides don't show in OBS".


### Step 4. Open OBS and choose the scene
- **Program:** OBS
- **Action:** Open OBS. Choose the Praise scene.
- **How:**
- **Where on screen:** Bottom half of Monitor 2 (vertical monitor with pixel dimension of 1440 * 2560)
- **Check:** The slides show in the OBS preview.
- **Ask first?:** No


### Step 5. Open KSM Chrome and YouTube Studio

- **Program:** Chrome (KSM) - there is a shortcut named "KSM Chrome" that opens the chrome tab with KSM profile
- **Action:** Open KSM Chrome. Go to the YouTube Studio Live streaming page.
- **How:** https://studio.youtube.com/channel/UCfAnFhBBtiWi0KKUWynplAQ/livestreaming this is the link that gets me to "manage streams" section in youtube studio
- **Where on screen:**: Upper half of Monitor 2 (vertical monitor)
- **Check:** The Live streaming page is open.
- **Ask first?:** No
- **If it fails:**

### Step 6. Open the KSM stream

- **Program:** Chrome (KSM)
- **Action:** Click the stream Rev. Chung created on Saturday.
- **How:**
- **Where on screen:**
- **Check:** The stream title has today's date. The stream key is Default stream key.
- **Ask first?:** No
- **If it fails:** If the stream is not in the list, what should happen? (The app stops and a person creates it, or the app creates it?)

### Step 7. Check the stream key in OBS

- **Program:** OBS and Chrome (KSM)
- **Action:** Make sure OBS has the KSM stream key.
- **How:** OBS Settings > Stream > Stream Key
- **Where on screen:**
- **Check:**
- **Ask first?:** No
- **If it fails:**

### Step 8. Arrange the windows

- **Program:** Rectangle
- **Action:** Move each window to its monitor.
- **How:** Write which window goes where.
  - OBS: bottom half of vertical monitor
  - Chrome (KSM): upper half of vertical monitor
  - Sermon script: another tab in above chrome
- **Where on screen:**
- **Check:**
- **Ask first?:** No
- **If it fails:**

### Step 9. Start streaming in OBS

- **Program:** OBS
- **Action:** Start streaming.
- **How:** Click Start Streaming.
- **Where on screen:**
- **Check:** The status at the bottom of OBS turns green. The YouTube Studio preview shows the OBS picture.
- **Ask first?:** Yes
- **If it fails:**

### Step 10. Go live on YouTube

- **Program:** Chrome (KSM)
- **Action:** Go live.
- **How:** Click Go live at the top right.
- **Where on screen:**
- **Check:**
- **Ask first?:** Yes
- **If it fails:**

### Step 11. Go back to Presenter View

- **Program:** PowerPoint
- **Action:** Bring Presenter View to the front, ready for the service.
- **How:**
- **Where on screen:** Monitor 1
- **Check:**
- **Ask first?:** No
- **If it fails:**

## Questions for 태빈

- At what time should the app go live? Or does a person decide by clicking Yes?
  - Yes, a person should decide so don't
- Should the app also open the sermon script? Where is it kept?
  - No for now, but that's a good idea though
- Anything else you do on Sunday morning that is not listed here?
  - I think you covered most of it
