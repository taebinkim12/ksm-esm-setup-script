import AppKit
import CryptoKit
import Foundation

/// Talks to OBS through OBS WebSocket 5 (built into OBS 28 and later).
final class OBS {
    static let shared = OBS()
    private var socket: URLSessionWebSocketTask?
    private var nextID = 0

    // MARK: - Connection

    /// Opens OBS if needed and connects. Waits up to `timeout` seconds for OBS to start.
    func openAndConnect(_ r: Runner, timeout: Double = 60) async throws {
        if NSRunningApplication.runningApplications(withBundleIdentifier: "com.obsproject.obs-studio").isEmpty {
            await r.say("Opening OBS.")
            _ = await Shell.run("/usr/bin/open", ["-a", "OBS"])
        }
        let end = Date().addingTimeInterval(timeout)
        var lastError: Error = StepError("OBS did not answer.")
        while Date() < end {
            try await r.checkStop()
            do {
                try await connect()
                await r.say("Connected to OBS.")
                return
            } catch let e as StepError where e.message.contains("password") {
                throw e
            } catch {
                lastError = error
                await Shell.sleep(2)
            }
        }
        throw StepError("Could not connect to OBS WebSocket at \(Config.obsHost):\(Config.obsPort). Check that OBS is open and that Tools > WebSocket Server Settings > Enable WebSocket server is on. (\(lastError))")
    }

    private func connect() async throws {
        socket?.cancel(with: .goingAway, reason: nil)
        let t = URLSession.shared.webSocketTask(with: URL(string: "ws://\(Config.obsHost):\(Config.obsPort)")!)
        socket = t
        t.resume()

        let hello = try await receive(timeout: 5)
        guard (hello["op"] as? Int) == 0, let d = hello["d"] as? [String: Any] else {
            throw StepError("OBS sent an unexpected first message.")
        }
        var identify: [String: Any] = ["rpcVersion": 1, "eventSubscriptions": 0]
        if let auth = d["authentication"] as? [String: Any],
           let challenge = auth["challenge"] as? String,
           let salt = auth["salt"] as? String {
            if Secrets.obsWebSocketPassword.isEmpty {
                throw StepError("OBS WebSocket asks for a password, but config/Secrets.swift has no OBS password.")
            }
            let secret = Data(SHA256.hash(data: Data((Secrets.obsWebSocketPassword + salt).utf8))).base64EncodedString()
            identify["authentication"] = Data(SHA256.hash(data: Data((secret + challenge).utf8))).base64EncodedString()
        }
        try await send(["op": 1, "d": identify])
        do {
            let ok = try await receive(timeout: 5)
            guard (ok["op"] as? Int) == 2 else { throw StepError("OBS did not accept the connection.") }
        } catch {
            throw StepError("OBS did not accept the WebSocket password. Check the password in config/Secrets.swift.")
        }
    }

    private func send(_ obj: [String: Any]) async throws {
        guard let s = socket else { throw StepError("Not connected to OBS.") }
        let data = try JSONSerialization.data(withJSONObject: obj)
        try await s.send(.string(String(data: data, encoding: .utf8)!))
    }

    private func receive(timeout: Double) async throws -> [String: Any] {
        guard let s = socket else { throw StepError("Not connected to OBS.") }
        let timer = Task {
            try await Task.sleep(nanoseconds: UInt64(timeout * 1_000_000_000))
            s.cancel(with: .goingAway, reason: nil)
        }
        defer { timer.cancel() }
        let msg = try await s.receive()
        let data: Data
        switch msg {
        case .string(let str): data = Data(str.utf8)
        case .data(let d): data = d
        @unknown default: throw StepError("Unknown message from OBS.")
        }
        guard let obj = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw StepError("OBS sent a message that is not JSON.")
        }
        return obj
    }

    /// Sends one request and returns its responseData.
    @discardableResult
    func request(_ type: String, _ data: [String: Any]? = nil) async throws -> [String: Any] {
        nextID += 1
        let id = "req\(nextID)"
        var d: [String: Any] = ["requestType": type, "requestId": id]
        if let data { d["requestData"] = data }
        try await send(["op": 6, "d": d])
        while true {
            let m = try await receive(timeout: 10)
            guard (m["op"] as? Int) == 7, let rd = m["d"] as? [String: Any], (rd["requestId"] as? String) == id else { continue }
            let st = rd["requestStatus"] as? [String: Any] ?? [:]
            if (st["result"] as? Bool) != true {
                let comment = st["comment"] as? String ?? "code \(st["code"] ?? "?")"
                throw StepError("OBS refused \(type): \(comment)")
            }
            return rd["responseData"] as? [String: Any] ?? [:]
        }
    }

    // MARK: - Actions

    func setScene(_ name: String) async throws {
        try await request("SetCurrentProgramScene", ["sceneName": name])
    }

    func isStreaming() async throws -> Bool {
        (try await request("GetStreamStatus")["outputActive"] as? Bool) ?? false
    }

    /// Puts the stream key into OBS (Settings > Stream). Keeps the service and server as they are.
    func setStreamKey(_ key: String, _ r: Runner) async throws {
        if try await isStreaming() {
            throw StepError("OBS is still streaming. Stop streaming before changing the stream key.")
        }
        let cur = try await request("GetStreamServiceSettings")
        let type = cur["streamServiceType"] as? String ?? "rtmp_common"
        var settings = cur["streamServiceSettings"] as? [String: Any] ?? [:]
        let service = settings["service"] as? String ?? "?"
        if (settings["key"] as? String) == key {
            await r.say("OBS already has the right stream key (service: \(service)).")
            return
        }
        settings["key"] = key
        try await request("SetStreamServiceSettings", ["streamServiceType": type, "streamServiceSettings": settings])
        let check = try await request("GetStreamServiceSettings")
        let saved = (check["streamServiceSettings"] as? [String: Any])?["key"] as? String
        guard saved == key else { throw StepError("OBS did not keep the new stream key.") }
        await r.say("Stream key set in OBS (service: \(service)).")
    }

    func startStreaming(_ r: Runner) async throws {
        if try await isStreaming() {
            await r.say("OBS is already streaming.")
            return
        }
        try await request("StartStream")
        for _ in 0..<30 {
            try await r.wait(1)
            if try await isStreaming() { return }
        }
        throw StepError("OBS did not start streaming within 30 seconds.")
    }

    func stopStreaming(_ r: Runner) async throws {
        if !(try await isStreaming()) {
            await r.say("OBS was not streaming.")
            return
        }
        try await request("StopStream")
        for _ in 0..<20 {
            try await r.wait(1)
            if !(try await isStreaming()) { return }
        }
        throw StepError("OBS did not stop streaming within 20 seconds.")
    }

    func startVirtualCam(_ r: Runner) async throws {
        if (try await request("GetVirtualCamStatus")["outputActive"] as? Bool) == true {
            await r.say("Virtual Camera is already on.")
            return
        }
        try await request("StartVirtualCam")
        for _ in 0..<10 {
            try await r.wait(1)
            if (try await request("GetVirtualCamStatus")["outputActive"] as? Bool) == true { return }
        }
        throw StepError("OBS Virtual Camera did not start.")
    }
}
