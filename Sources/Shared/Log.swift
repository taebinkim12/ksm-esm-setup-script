import Foundation

/// Writes one log file per run to ~/Library/Logs/StTimsAV/. Secrets are replaced with [hidden].
final class Log {
    let url: URL
    private let stamp: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "HH:mm:ss"
        return f
    }()

    init(name: String) {
        let dir = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Logs/StTimsAV", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd HH-mm-ss"
        url = dir.appendingPathComponent("\(name) \(f.string(from: Date())).log")
        FileManager.default.createFile(atPath: url.path, contents: nil)
    }

    func write(_ text: String) {
        let line = "[\(stamp.string(from: Date()))] \(Log.mask(text))\n"
        guard let data = line.data(using: .utf8), let h = try? FileHandle(forWritingTo: url) else { return }
        h.seekToEndOfFile()
        h.write(data)
        try? h.close()
    }

    static func mask(_ text: String) -> String {
        var t = text
        var secrets = [Secrets.ksmStreamKey, Secrets.esmStreamKey, Secrets.obsWebSocketPassword, Secrets.zoomJoinURL]
        if let pwd = URLComponents(string: Secrets.zoomJoinURL)?.queryItems?.first(where: { $0.name == "pwd" })?.value {
            secrets.append(pwd)
        }
        for s in secrets where s.count >= 4 {
            t = t.replacingOccurrences(of: s, with: "[hidden]")
        }
        return t
    }
}
