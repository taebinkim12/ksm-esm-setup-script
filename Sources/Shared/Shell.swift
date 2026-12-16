import Foundation

struct StepError: Error, CustomStringConvertible {
    let message: String
    init(_ message: String) { self.message = message }
    var description: String { message }
}

enum Shell {
    struct Result {
        let status: Int32
        let out: String
        let err: String
    }

    /// Runs a program without blocking the main thread.
    static func run(_ path: String, _ args: [String]) async -> Result {
        await withCheckedContinuation { cont in
            DispatchQueue.global().async {
                let p = Process()
                p.executableURL = URL(fileURLWithPath: path)
                p.arguments = args
                let outPipe = Pipe()
                let errPipe = Pipe()
                p.standardOutput = outPipe
                p.standardError = errPipe
                do {
                    try p.run()
                } catch {
                    cont.resume(returning: Result(status: -1, out: "", err: error.localizedDescription))
                    return
                }
                var errData = Data()
                let errReader = DispatchQueue(label: "stderr")
                let group = DispatchGroup()
                group.enter()
                errReader.async {
                    errData = errPipe.fileHandleForReading.readDataToEndOfFile()
                    group.leave()
                }
                let outData = outPipe.fileHandleForReading.readDataToEndOfFile()
                group.wait()
                p.waitUntilExit()
                let trim: (Data) -> String = {
                    (String(data: $0, encoding: .utf8) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                }
                cont.resume(returning: Result(status: p.terminationStatus, out: trim(outData), err: trim(errData)))
            }
        }
    }

    /// Runs AppleScript with osascript. Throws with the AppleScript error text on failure.
    @discardableResult
    static func osa(_ script: String) async throws -> String {
        let r = await run("/usr/bin/osascript", ["-e", script])
        if r.status != 0 {
            throw StepError(r.err.isEmpty ? "AppleScript failed (exit \(r.status))." : r.err)
        }
        return r.out
    }

    /// Quotes text as an AppleScript string literal.
    static func asQuote(_ s: String) -> String {
        let escaped = s
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")
            .replacingOccurrences(of: "\n", with: " ")
            .replacingOccurrences(of: "\r", with: " ")
        return "\"\(escaped)\""
    }

    static func sleep(_ seconds: Double) async {
        try? await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
    }
}
