import Foundation

/// Settings that are safe to keep in git. Secrets (stream keys, passwords, Zoom link) live in config/Secrets.swift.
enum Config {
    // YouTube channels (public channel IDs, not secret).
    static let ksmChannelID = "UCfAnFhBBtiWi0KKUWynplAQ"
    static let esmChannelID = "UCsbYcTwN1GK-i61U1yJ8UBQ"
    static func liveStreamingPage(_ channelID: String) -> String {
        "https://studio.youtube.com/channel/\(channelID)/livestreaming"
    }

    // Chrome profiles are found by their name in Chrome (the name shown in the profile menu).
    // The app picks the first profile whose name contains this text (upper or lower case does not matter).
    static let ksmChromeProfileName = "KSM"
    static let esmChromeProfileName = "ESM"

    // OBS WebSocket (OBS > Tools > WebSocket Server Settings).
    static let obsHost = "127.0.0.1"
    static let obsPort = 4455
    static let obsServiceScene = "Praise"

    // PowerPoint: the "Slide show monitor" choice in Slide Show > Set Up Show to try first.
    static let powerPointFirstMonitor = "Monitor 2"

    // ESM YouTube stream title. %@ is replaced by a date like "Sunday, December 13, 2026".
    static let esmTitleFormat = "St Timothy's ESM Worship - %@"

    // App 2: when to remind the volunteer to turn off the Zoom Waiting Room.
    static let waitingRoomReminderHour = 11
    static let waitingRoomReminderMinute = 55
}
