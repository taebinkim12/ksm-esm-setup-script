# App 2: KSM to ESM

What the app does: ends the KSM stream and gets the church Mac ready for ESM.
When to run it: right after the KSM service ends.

## How to write a step

Write one action per step. For each step, fill in these lines:

- **Program:** OBS, PowerPoint, Chrome (KSM), Chrome (ESM), Zoom, Rectangle, X32, Finder, other.
- **Action:** what happens, in plain words.
- **How:** the exact button, menu or key. Copy the label exactly as it appears on screen. For example: click **End stream**, or press **Command + Enter**.
- **Where on screen:** which monitor, and where on that monitor. For example: Monitor 2, top right of the Chrome window.
- **Check:** what you see when the step worked. The app waits for this before it goes on.
- **Ask first?:** Yes if the app must stop and ask before this step. Use Yes for anything public, such as going live or ending a stream.
- **If it fails:** what a person should do.

Delete or change any step below. These drafts come from the AV Manual v1.0. Add screenshots to `apps/screenshots/` and name them after the step, for example `2-01 end stream.png`. Crop out names, stream links and keys.

## Stays on between services

The app does not touch these: projectors, monitoring TV, amp.

## Done by a person before the app runs

1. Download this week's ESM slide file.

## Done by a person after the app runs
1. Click on Go Live on ESM Youtube studio

## Steps

### Step 1. End the KSM stream on YouTube

- **Program:** Chrome (KSM)
- **Action:** End the KSM live stream.
- **How:** In the YouTube Studio tab, click End stream. And then completely close this chrome window with KSM profile
- **Where on screen:**
- **Check:**
- **Ask first?:** Yes
- **If it fails:**

### Step 2. Stop streaming in OBS

- **Program:** OBS
- **Action:** Stop streaming.
- **How:** Click Stop Streaming.
- **Where on screen:**
- **Check:** The status at the bottom of OBS is no longer green.
- **Ask first?:** No
- **If it fails:**

### Step 3. Close the KSM slide show

- **Program:** PowerPoint
- **Action:** End the KSM slide show and close the file.
- **How:**
- **Where on screen:**
- **Check:**
- **Ask first?:** No
- **If it fails:**

### Step 4. Open the ESM slide file and start the slide show

- **Program:** PowerPoint
- **Action:** Open the ESM slide file. Start the slide show from the first slide.
- **How:** File will be downloaded to Downloads folder with name of ESM Sunday Slides (121326) - this is MMDDYY format. Then Slide Show > Play from Start.
- **Where on screen:**
- **Check:** The slides show on the projector. Monitor 1 shows Presenter View.
- **Ask first?:** No
- **If it fails:** Manual 2.1, "When slides don't show on the projector".

### Step 6. Open ESM Chrome and YouTube Studio

- **Program:** Chrome (ESM)
- **Action:** Open ESM Chrome. Go to the YouTube Studio Live streaming page.
- **How:** https://studio.youtube.com/channel/UCsbYcTwN1GK-i61U1yJ8UBQ/livestreaming this is link to Manage streams page with schedule stream button available
- **Where on screen:**
- **Check:** The Live streaming page is open.
- **Ask first?:** No
- **If it fails:**

### Step 7. Create the ESM stream

- **Program:** Chrome (ESM)
- **Action:** Schedule the ESM stream by reusing last week's settings.
- **How:**
  1. Click Schedule stream.
  2. Choose the most recent Sunday service. Click Reuse settings.
  3. Change the date in the title to today's date. What is the exact date format?
  4. Edit the description: date, Bible passage, preacher and sermon title. Where does the app get the passage and sermon title? (You type them in when the app asks, or the app reads them from a file?)
  5. Set Visibility to Unlisted.
  6. Set the time to 12 p.m.
  7. Click Done.
- **Where on screen:**
- **Check:** The new stream has today's date. The stream key is Default stream key.
- **Ask first?:** No
- **If it fails:**

### Step 8. Put the ESM stream key into OBS

- **Program:** OBS and Chrome (ESM)
- **Action:** Copy the ESM stream key and paste it into OBS.
- **How:** Copy icon next to the key name. Then OBS Settings > Stream > Stream Key, paste, Apply, OK.
- **Where on screen:**
- **Check:**
- **Ask first?:** No
- **If it fails:**

### Step 9. Start the Virtual Camera in OBS

- **Program:** OBS
- **Action:** Start the Virtual Camera for Zoom.
- **How:** Click Start Virtual Camera.
- **Where on screen:**
- **Check:**
- **Ask first?:** No
- **If it fails:**

### Step 10. Start the ESM Zoom meeting

- **Program:** Zoom
- **Action:** Start the ESM meeting from the link in Notes.
- **How:** You can use this link - (saved in config/Secrets.swift, not in git) 
- **Where on screen:**
- **Check:** Zoom shows the OBS picture, not the OBS logo. Microphone is BlackHole 2ch. Speaker is X-USB.
- **Ask first?:** No
- **If it fails:** Manual 2.4, "Connect the picture".

### Step 11. Set up Zoom for the service

- **Program:** Zoom
- **Action:** Prepare the meeting for participants.
- **How:**
  1. Open Participants.
  2. Rename us to St Timothy.
  3. More > Host tools. Turn off Unmute themselves.
  4. Turn off the Waiting Room before 12 p.m.
- **Where on screen:**
- **Check:**
- **Ask first?:** No
- **If it fails:**

### Step 12. Arrange the windows

- **Program:** Rectangle
- **Action:** Move each window to its monitor.
- **How:** Write which window goes where.
  - OBS: Bottom half of monitor 2 (vertical monitor) - not changed from KSM
  - Chrome (ESM): upper half of monitor 2 (vertical monitor)
  - Zoom: upper half of monitor 2 (vertical monitor) - yes, this shares the space with chrome window but its fine
  - Sermon script: opened at the ESM chrome window
- **Where on screen:**
- **Check:**
- **Ask first?:** No
- **If it fails:**


### Step 13. Start streaming in OBS

- **Program:** OBS
- **Action:** Start streaming.
- **How:** Click Start Streaming.
- **Where on screen:**
- **Check:** The status at the bottom of OBS turns green. The YouTube Studio preview shows the OBS picture.
- **Ask first?:** Yes
- **If it fails:**


## Questions for 태빈

- When should the app stop and wait? For example: after Step 13, until about 11:55 a.m.
  - Going live will be done by a person
- Anything else you do between KSM and ESM that is not listed here?
  - I think I got most of it
