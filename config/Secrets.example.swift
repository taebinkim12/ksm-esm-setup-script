// Copy this file to config/Secrets.swift (or run ./setup-secrets.sh) and fill in the values.
// config/Secrets.swift is listed in .gitignore. Never commit it.

enum Secrets {
    // YouTube Studio > Go live > stream key "Default stream key" of each channel.
    static let ksmStreamKey = "xxxx-xxxx-xxxx-xxxx-xxxx"
    static let esmStreamKey = "xxxx-xxxx-xxxx-xxxx-xxxx"

    // OBS > Tools > WebSocket Server Settings > Server Password. Leave empty if authentication is off.
    static let obsWebSocketPassword = ""

    // The ESM Zoom meeting link (https://...zoom.us/j/...?pwd=...).
    static let zoomJoinURL = "https://us02web.zoom.us/j/00000000000?pwd=xxxxxxxx"
}
