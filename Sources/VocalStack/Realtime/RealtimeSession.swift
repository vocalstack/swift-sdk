import Foundation

public struct RealtimeConnectOptions: Sendable {
    public var readyDeadline: Double?
    public var onFrame: (@Sendable (ServerFrame) -> Void)?
    public var resendBufferSeconds: Double
    public var resendBufferBytes: Int?
    public var onAudioLost: (@Sendable (Int) -> Void)?
    public var bytesPerSecond: Int
    public var inputKind: String?
    public var refile: Bool
    public var heartbeat: Bool
    public var opus: Bool

    public init(
        readyDeadline: Double? = nil,
        onFrame: (@Sendable (ServerFrame) -> Void)? = nil,
        resendBufferSeconds: Double = RealtimeSession.resendBufferSeconds,
        resendBufferBytes: Int? = nil,
        onAudioLost: (@Sendable (Int) -> Void)? = nil,
        bytesPerSecond: Int = 64000,
        inputKind: String? = nil,
        refile: Bool = false,
        heartbeat: Bool = true,
        opus: Bool = false
    ) {
        self.readyDeadline = readyDeadline
        self.onFrame = onFrame
        self.resendBufferSeconds = resendBufferSeconds
        self.resendBufferBytes = resendBufferBytes
        self.onAudioLost = onAudioLost
        self.bytesPerSecond = bytesPerSecond
        self.inputKind = inputKind
        self.refile = refile
        self.heartbeat = heartbeat
        self.opus = opus
    }
}

struct Chunk {
    var data: Data
    var pcm: Int
}

final class TextEntry {
    var at: Int
    var text: String
    var sent: Bool

    init(at: Int, text: String) {
        self.at = at
        self.text = text
        self.sent = false
    }
}

final class FileRun {
    let source: FileSource
    let chunkBytes: Int
    let origin: Int
    var end: Int?
    var eofQueued = false
    var pumping = false
    var opened = false
    var stamp: [Int64]?
    var reread: Bool

    init(_ source: FileSource, chunkBytes: Int, origin: Int) {
        self.source = source
        self.chunkBytes = chunkBytes
        self.origin = origin
        self.stamp = FileRun.stampOf(source)
        self.reread = stamp != nil
    }

    static func stampOf(_ source: FileSource) -> [Int64]? {
        switch source {
        case .data(let d):
            return [Int64(d.count)]
        case .file(let url):
            guard let attrs = try? FileManager.default.attributesOfItem(atPath: url.path),
                (attrs[.type] as? FileAttributeType) == .typeRegular
            else { return nil }
            let size = (attrs[.size] as? NSNumber)?.int64Value ?? -1
            let mtime = Int64(((attrs[.modificationDate] as? Date)?.timeIntervalSince1970 ?? 0) * 1_000_000_000)
            return [size, mtime]
        }
    }
}

enum InboxItem {
    case frame(ServerFrame)
    case rerun
}

func withQuery(_ url: String, _ name: String, _ value: Int) -> String {
    let parts = url.split(separator: "#", maxSplits: 1, omittingEmptySubsequences: false)
    let head = String(parts[0])
    let tail = parts.count > 1 ? "#" + parts[1] : ""
    return "\(head)\(head.contains("?") ? "&" : "?")\(name)=\(value)\(tail)"
}

func withOpus(_ url: String) -> String {
    let parts = url.split(separator: "#", maxSplits: 1, omittingEmptySubsequences: false)
    let head = String(parts[0])
    let tail = parts.count > 1 ? "#" + parts[1] : ""
    return "\(head)\(head.contains("?") ? "&" : "?")audio=opus\(tail)"
}

func takenFrom(_ reason: String?) -> Int? {
    guard let reason else { return nil }
    for part in reason.split(separator: ";", omittingEmptySubsequences: false) {
        let kv = part.split(separator: "=", maxSplits: 1, omittingEmptySubsequences: false)
        guard kv.count == 2, kv[0].trimmingCharacters(in: .whitespaces).lowercased() == "taken" else { continue }
        let n = kv[1].trimmingCharacters(in: .whitespaces)
        if !n.isEmpty, n.count <= 15, n.allSatisfy({ $0.isASCII && $0.isNumber }) { return Int(n) }
    }
    return nil
}

func upgradeRefused(status: Int, body: Data) -> VocalStackError {
    let parsed = body.isEmpty ? nil : try? JSONCoding.decoder.decode(JSONValue.self, from: body)
    if status == 503 {
        if parsed?["code"]?.stringValue == "unavailable" { return VocalStackError.from(envelope: parsed, status: status) }
        return VocalStackError.capacityExceeded("stream host answered 503 (fleet saturated)")
    }
    let ours = parsed?["code"]?.stringValue != nil
    if (status == 502 || status == 504) && !ours {
        return VocalStackError.capacityExceeded("stream host answered \(status) (no engine answered in time)")
    }
    return VocalStackError.from(envelope: parsed, status: status)
}

func parseRetryAfter(_ value: String?) -> Double? {
    guard let value, let s = Double(value.trimmingCharacters(in: .whitespaces)), s.isFinite else { return nil }
    return Swift.max(0, s)
}

func jittered(_ seconds: Double) -> Double {
    seconds * Double.random(in: (1 - RealtimeSession.jitter)...(1 + RealtimeSession.jitter))
}

func checkSize(_ name: String, _ value: Double) throws -> Double {
    guard value.isFinite, value >= 0 else {
        throw VocalStackError(code: "invalid_options", message: "\(name) must be a finite number, 0 or more")
    }
    return value
}

func bytesPerSecond(_ options: SessionOptions?) -> Int {
    let rate = options?.audio?.sampleRate ?? 16000
    let channels = options?.audio?.channels ?? 1
    return rate * channels * 4
}

func resendBytes(_ options: SessionOptions?, seconds: Double) throws -> Int {
    let s = try checkSize("resendBufferSeconds", seconds)
    let kind = options?.input?.kind?.rawValue
    if kind == "file" || kind == "url" { return 0 }
    return Int((Double(bytesPerSecond(options)) * s).rounded(.up))
}

extension VocalStackError {
    static func framesGone() -> VocalStackError {
        VocalStackError(
            code: "engine_lost",
            message:
                "The server restarted while the file was being sent and asked for it again from a byte before control frames that are no longer kept (the newest \(RealtimeSession.fileFrames) are); send the file again in a new realtime session.",
            retryable: true)
    }

    static func notReadable(_ start: Int) -> VocalStackError {
        VocalStackError(
            code: "engine_lost",
            message:
                "The server restarted while the file was being sent and asked for it again from byte \(start), but this source can be read only once (a FIFO, a device); send the file again in a new realtime session.",
            retryable: true)
    }

    static func fileChanged() -> VocalStackError {
        VocalStackError(
            code: "engine_lost",
            message:
                "The server restarted while the file was being sent, and the file has changed since it was first read; send it again in a new realtime session.",
            retryable: true)
    }

    static func notReadAgain(_ cause: Error) -> VocalStackError {
        VocalStackError(
            code: "engine_lost", message: "The server restarted while the file was being sent, and the file could not be read again: \(cause)",
            retryable: true)
    }
}

public actor RealtimeSession: AsyncSequence {
    public typealias Element = ServerFrame

    public static let defaultReadyDeadline = 30.0
    public static let restartClose = 1012
    public static let resendBufferSeconds = 30.0
    static let lostWaits: [Double] = [1, 2, 4, 8, 15, 15, 15, 15]
    static let restartTries = 3
    static let lostUnansweredWaits: [Double] = [2, 3, 4]
    static let steadyS = 30.0
    static let earlyRecoveries = 1
    static let maxPendingBytes = 4 * 1024 * 1024
    static let refusedTotalS = 90.0
    static let lostTotalS = 90.0
    static let lastTryS = 5.0
    static let fileFrames = 1024
    static let jitter = 0.3
    static let keptFrames = 32
    static let liveFrames = 256
    public static let opusPacketBytes = 1280
    static let heartbeatsMissed = 3.0
    static let watchEveryMostS = 1.0
    static let watchLateS = 2.0
    static let firstRetryAfterMostS = 30.0

    public nonisolated let sessionId: String
    public nonisolated let encoding: String
    public private(set) var doneReason: String?
    public private(set) var stats: SessionStats?

    let opus: Bool
    let heartbeat: Bool
    var kept: Int?
    var watcher: Task<Void, Never>?
    let wholeFile: Bool
    var lastSeq: Int?
    let refile: Bool
    var reruns = 0
    let bps: Int
    var ws: WebSocket
    let onFrame: (@Sendable (ServerFrame) -> Void)?
    var error: VocalStackError?
    var closed = false
    let streamURL: String
    let readyDeadline: Double
    var reconnects = 0
    var openedAt = monotonicNow()
    var early = 0
    let onAudioLost: (@Sendable (Int) -> Void)?
    let ringBytes: Int
    var ring: [Chunk] = []
    var ringStart = 0
    var sent = 0
    var started = 0
    var handed = 0
    var base = 0
    var from: Int?
    var flushing = false
    var held: WebSocket?
    var dead: WebSocket?
    var carrier: Task<Void, Never>?
    var resume: Int?
    var taken = false
    var framesGone = -1
    var texts: [TextEntry] = []
    var textsDone = 0
    var file: FileRun?
    let lock = AsyncLock()
    let reading = AsyncLock()
    var inbox: [InboxItem] = []
    let closing = AsyncEvent()

    init(sessionId: String, ws: WebSocket, streamURL: String, options o: RealtimeConnectOptions, ringBytes: Int, opus: Bool) {
        self.sessionId = sessionId
        let whole = o.inputKind == "file" || o.inputKind == "url"
        self.opus = opus && !whole
        self.encoding = self.opus ? "opus" : "pcm_f32le"
        self.heartbeat = o.heartbeat
        self.wholeFile = whole
        self.refile = o.refile && whole
        self.bps = Swift.max(1, o.bytesPerSecond)
        self.ws = ws
        self.onFrame = o.onFrame
        self.streamURL = streamURL
        self.readyDeadline = o.readyDeadline ?? RealtimeSession.defaultReadyDeadline
        self.onAudioLost = o.onAudioLost
        self.ringBytes = ringBytes
    }

    public static func connect(sessionId: String, streamURL: String, options: RealtimeConnectOptions = RealtimeConnectOptions()) async throws
        -> RealtimeSession
    {
        var o = options
        if let b = o.resendBufferBytes { _ = try checkSize("resendBufferBytes", Double(b)) }
        _ = try checkSize("resendBufferSeconds", o.resendBufferSeconds)
        let ring = try o.resendBufferBytes ?? resendBytes(nil, seconds: o.resendBufferSeconds)
        let whole = o.inputKind == "file" || o.inputKind == "url"
        let opus = o.opus && !whole
        o.opus = opus
        let deadline = o.readyDeadline ?? defaultReadyDeadline
        var stream = streamURL
        if opus { stream = withOpus(stream) }
        let ms = Double(ring) * 1000 / Double(Swift.max(1, o.bytesPerSecond))
        var plain = ms >= 1 ? withQuery(stream, "resend", Int(ms)) : stream
        if o.refile && whole { plain = withQuery(plain, "refile", 1) }
        if o.heartbeat { plain = withQuery(plain, "heartbeat", 1) }
        var url = plain
        var tries = 0
        let ws: WebSocket
        while true {
            do {
                ws = try await openReady(url, deadline: deadline, onFrame: o.onFrame)
                break
            } catch let e as VocalStackError {
                let asked = e.askedRetryAfter.flatMap { $0 > 0 ? $0 : nil }
                if (!e.restart && asked == nil) || tries >= restartTries { throw e }
                if let asked {
                    try await sleepSeconds(Swift.min(asked, firstRetryAfterMostS) * Double.random(in: 1...(1 + jitter)))
                } else {
                    try await sleepSeconds(jittered(pow(2, Double(tries))))
                }
                tries += 1
                url = ring > 0 && e.restartTaken == 0 ? withQuery(plain, "resume_from", 0) : plain
            }
        }
        let session = RealtimeSession(sessionId: sessionId, ws: ws, streamURL: stream, options: o, ringBytes: ring, opus: opus)
        await session.watch(ws)
        return session
    }

    public static func connect(_ created: CreateSessionResponse, options: RealtimeConnectOptions = RealtimeConnectOptions()) async throws
        -> RealtimeSession
    {
        try await connect(sessionId: created.sessionId, streamURL: created.streamUrl, options: options)
    }

    static func openReady(_ url: String, deadline: Double, onFrame: (@Sendable (ServerFrame) -> Void)?) async throws -> WebSocket {
        let ws: WebSocket
        do {
            ws = try await WebSocket.connect(url, headers: [:], timeout: deadline)
        } catch let e as WSOpenError {
            switch e {
            case .invalidURL(let u):
                throw VocalStackError(code: "engine_unavailable", message: "connect failed: not a socket URL: \(u)")
            case .timeout:
                throw VocalStackError(code: "capacity_exceeded", message: "the upgrade was not answered within \(deadline)s", retryable: true)
            case .refused(let status, let headers, let body):
                var refused = upgradeRefused(status: status, body: body)
                refused.answered = true
                refused.askedRetryAfter = status == 503 ? parseRetryAfter(headers["retry-after"]) : nil
                throw refused
            case .failed(let message, let unanswered):
                var lost = VocalStackError(code: "engine_unavailable", message: message, retryable: true)
                lost.unanswered = unanswered
                throw lost
            }
        }
        do {
            return try await untilReady(ws, deadline: deadline, onFrame: onFrame)
        } catch {
            ws.abort()
            throw error
        }
    }

    static func untilReady(_ ws: WebSocket, deadline: Double, onFrame: (@Sendable (ServerFrame) -> Void)?) async throws -> WebSocket {
        var sawFrame = false
        while true {
            let msg: WSMessage
            do {
                msg = try await ws.receive(timeout: deadline)
            } catch is WSOpenError {
                await ws.close()
                if sawFrame {
                    throw VocalStackError(code: "engine_unavailable", message: "engine did not become ready within \(deadline)s", retryable: true)
                }
                throw VocalStackError.capacityExceeded("no response from stream host within \(deadline)s (fleet may be saturated)")
            } catch let c as WSClosed {
                var err = VocalStackError(code: "engine_unavailable", message: "connection closed before ready", retryable: true)
                if c.rcvdCode == restartClose {
                    err.restartTaken = takenFrom(c.reason)
                    err.restart = true
                }
                throw err
            }
            guard case .text(let raw) = msg else { continue }
            sawFrame = true
            guard let (frame, json) = ServerFrame.parseWithJSON(raw) else { continue }
            hand(onFrame, frame)
            if case .sessionReady = frame {
                ws.ready = json
                return ws
            }
            if case .error(let e) = frame {
                await ws.close()
                throw VocalStackError(code: e.code.rawValue, message: e.message, retryable: e.retryable)
            }
        }
    }

    public func sendAudio(_ pcm: Data) async {
        if opus && pcm.isEmpty { return }
        let chunk = Chunk(data: pcm, pcm: opus ? RealtimeSession.opusPacketBytes : pcm.count)
        let n = chunk.pcm
        if closed || doneReason != nil { return }
        if error != nil {
            lose(n)
            return
        }
        let waiting = from != nil || dead === ws
        if waiting {
            let since = from ?? handed
            if sent - since + n > Swift.max(ringBytes, RealtimeSession.maxPendingBytes) {
                lose(n)
                return
            }
        }
        if n > 0 {
            ring.append(chunk)
            sent += n
        }
        let end = sent
        if !waiting {
            let socket = ws
            started = Swift.max(started, end)
            do {
                try await socket.send(pcm)
                _ = went(socket, end - n, end)
            } catch let c as WSClosed {
                sendFailed(socket, c)
            } catch {
                sendFailed(socket, WSClosed(code: nil, reason: nil))
            }
        }
        trim()
    }

    public func sendAudio(_ samples: [Float]) async {
        await sendAudio(samples.withUnsafeBufferPointer { Data(buffer: $0) })
    }

    @discardableResult
    func went(_ socket: WebSocket, _ start: Int, _ end: Int) -> Bool {
        if socket === ws && from == nil {
            handed = Swift.max(handed, end)
            return true
        }
        if held === socket && from == start && resume == nil && !flushing && !taken {
            from = end
            handed = Swift.max(handed, end)
            if file != nil {
                sent = end
                ringStart = end
            }
        }
        return false
    }

    func lose(_ n: Int) {
        onAudioLost?(n)
    }

    func sendText(_ text: String) async {
        if closed { return }
        let at = sent
        var i = textsDone
        while i < texts.count && texts[i].at <= at { i += 1 }
        texts.insert(TextEntry(at: at, text: text), at: i)
        await drain()
        trim()
    }

    func drain() async {
        while from == nil && dead !== ws && textsDone < texts.count && texts[textsDone].at <= sent {
            let socket = ws
            let entry = texts[textsDone]
            textsDone += 1
            do {
                try await socket.send(entry.text)
                entry.sent = true
            } catch {
                sendFailed(socket, (error as? WSClosed) ?? WSClosed(code: nil, reason: nil))
                return
            }
        }
    }

    func sendFailed(_ socket: WebSocket, _ c: WSClosed) {
        if closed || socket !== ws || held === socket { return }
        if c.rcvdCode == 1000 { return }
        if c.rcvdCode == RealtimeSession.restartClose {
            hold(c)
        } else {
            dead = socket
            unclaim()
        }
        carry()
    }

    func carry() {
        if closed || error != nil { return }
        if carrier != nil && !carrierDone { return }
        carrierDone = false
        carrier = Task { await self.carried() }
    }

    var carrierDone = true

    func carried() async {
        defer { carrierDone = true }
        do {
            while true {
                try await readOut()
                if closed || error != nil || doneReason != nil { return }
                if from == nil && dead !== ws { return }
            }
        } catch is VocalStackError {
        } catch is CancellationError {
        } catch {
            fail(VocalStackError.engineLost())
        }
    }

    func watch(_ socket: WebSocket) {
        socket.onCloseFrame { [weak self, weak socket] in
            guard let self, let socket else { return }
            Task { await self.closeFrame(socket) }
        }
        guardSocket(socket)
        if socket.closeFrameSeen { closeFrame(socket) }
    }

    func unguard() {
        watcher?.cancel()
        watcher = nil
    }

    func heartbeatSeconds(_ ready: JSONValue?) -> Double? {
        guard let s = ready?["heartbeatS"]?.doubleValue, s.isFinite, s > 0 else { return nil }
        return s
    }

    func guardSocket(_ socket: WebSocket) {
        unguard()
        guard heartbeat, let every = heartbeatSeconds(socket.ready) else { return }
        let deadAfter = every * RealtimeSession.heartbeatsMissed
        let tick = Swift.min(RealtimeSession.watchEveryMostS, Swift.max(0.01, deadAfter / 12))
        let late = Swift.min(RealtimeSession.watchLateS, every / 2)
        socket.heardAt = monotonicNow()
        watcher = Task { [weak self] in
            var last = monotonicNow()
            while !Task.isCancelled {
                try? await sleepSeconds(tick)
                if Task.isCancelled { return }
                guard let self else { return }
                let now = monotonicNow()
                let cameLate = now - last > tick + late
                last = now
                let goOn = await self.check(socket, now: now, cameLate: cameLate, deadAfter: deadAfter)
                if !goOn { return }
            }
        }
    }

    func check(_ socket: WebSocket, now: Double, cameLate: Bool, deadAfter: Double) -> Bool {
        if socket !== ws || closed || error != nil || doneReason != nil { return false }
        if held === socket || dead === socket || socket.closeFrameSeen { return false }
        if cameLate {
            socket.heardAt = now
        } else if now - socket.heardAt >= deadAfter {
            silent(socket)
            return false
        }
        return true
    }

    func silent(_ socket: WebSocket) {
        socket.wentSilent = true
        socket.abort()
        dead = socket
        unclaim()
        carry()
    }

    func closeFrame(_ socket: WebSocket) {
        if flushing || closed || socket !== ws || held === socket { return }
        guard let c = socket.closedState, c.rcvdCode == RealtimeSession.restartClose else { return }
        hold(c)
        carry()
    }

    func unclaim() {
        while textsDone > 0 && !texts[textsDone - 1].sent { textsDone -= 1 }
    }

    func hold(_ c: WSClosed?, silent: Bool = false) {
        let isRestart = c?.rcvdCode == RealtimeSession.restartClose
        let takenBytes = isRestart ? takenFrom(c?.reason) : nil
        let valid = takenBytes != nil && base + takenBytes! <= started
        let whole = !valid && wholeFile && file != nil
        var start = valid ? base + takenBytes! : whole ? file!.origin : handed
        if (valid || whole), let f = file, f.reread, start <= framesGone {
            fail(VocalStackError.framesGone())
            return
        }
        unclaim()
        if valid || whole {
            while textsDone > 0 && texts[textsDone - 1].at >= start { textsDone -= 1 }
        }
        for entry in texts[textsDone...] { entry.sent = false }
        var lost = 0
        if file != nil {
            sent = start
            ring = []
            ringStart = start
        } else if start < ringStart {
            lost = ringStart - start
            start = ringStart
        }
        if opus && file == nil {
            let p = RealtimeSession.opusPacketBytes
            start = ringStart + (start - ringStart) / p * p
            if valid { start = Swift.max(ringStart, start - p) }
        }
        resume = valid ? start - base : nil
        taken = valid || whole
        from = start
        flushing = false
        held = ws
        dead = nil
        let keeps = silent && !valid && file == nil && ringBytes > 0
        kept = keeps ? Swift.min(start, Swift.max(ringStart, base)) : nil
        trim()
        if lost > 0 { lose(lost) }
    }

    func trim() {
        if flushing { return }
        var floor = from ?? Swift.min(sent - ringBytes, handed)
        if let kept { floor = Swift.min(floor, kept) }
        var drop = 0
        while drop < ring.count && ringStart + ring[drop].pcm <= floor {
            ringStart += ring[drop].pcm
            drop += 1
        }
        if drop > 0 { ring.removeFirst(drop) }
        let done = textsDone
        drop = 0
        while drop < done && texts[drop].sent {
            if let f = file, !f.reread {
            } else if file != nil {
                if texts[drop].at >= base && done - drop <= RealtimeSession.fileFrames { break }
                if texts[drop].at >= base { framesGone = Swift.max(framesGone, texts[drop].at) }
            } else if done - drop <= RealtimeSession.keptFrames || (texts[drop].at >= ringStart && done - drop <= RealtimeSession.liveFrames) {
                break
            }
            drop += 1
        }
        if drop > 0 {
            texts.removeFirst(drop)
            textsDone -= drop
        }
    }

    func flush(_ socket: WebSocket) async {
        if wholeFile && resume == nil { inbox.append(.rerun) }
        ws = socket
        socket.onCloseFrame { [weak self, weak socket] in
            guard let self, let socket else { return }
            Task { await self.closeFrame(socket) }
        }
        openedAt = monotonicNow()
        var start = from ?? handed
        let k = kept
        kept = nil
        let again = k != nil && resume == nil ? (socket.ready?["resumeFrom"]?.intValue).flatMap { $0 >= 0 ? $0 : nil } : nil
        if let k, let again {
            let at = Swift.max(base + again, k)
            if at < start {
                while textsDone > 0 && texts[textsDone - 1].at >= at { textsDone -= 1 }
                for entry in texts[textsDone...] { entry.sent = false }
                start = at
            }
        }
        from = start
        trim()
        guardSocket(socket)
        flushing = true
        base = start
        handed = start
        started = start
        resume = nil
        dead = nil
        var i = 0
        var off = ringStart
        do {
            while true {
                let pos = from!
                while textsDone < texts.count && texts[textsDone].at <= pos {
                    let entry = texts[textsDone]
                    textsDone += 1
                    try await socket.send(entry.text)
                    entry.sent = true
                }
                while i < ring.count && off + ring[i].pcm <= pos {
                    off += ring[i].pcm
                    i += 1
                }
                if i >= ring.count { break }
                let chunk = ring[i]
                let end = off + chunk.pcm
                started = end
                if pos > off && !opus {
                    try await socket.send(chunk.data.subdata(in: (chunk.data.startIndex + pos - off)..<chunk.data.endIndex))
                } else {
                    try await socket.send(chunk.data)
                }
                from = end
                handed = end
            }
        } catch {
            flushing = false
            unclaim()
            if let c = error as? WSClosed, c.rcvdCode == RealtimeSession.restartClose, !closed { hold(c) }
            return
        }
        flushing = false
        from = nil
        if socket.closeFrameSeen { closeFrame(socket) }
        trim()
    }

    func fail(_ err: VocalStackError) {
        let lost = waitingBytes()
        let failed = error == nil && !closed && doneReason == nil
        if failed { error = err }
        letGo()
        closing.set()
        if failed && lost > 0 { lose(lost) }
        ws.abort()
    }

    func waitingBytes() -> Int {
        if file != nil { return 0 }
        return Swift.max(0, sent - (from ?? handed))
    }

    func letGo() {
        unguard()
        kept = nil
        flushing = false
        from = nil
        ring = []
        ringStart = sent
        texts = []
        textsDone = 0
    }

    func wait(_ seconds: Double) async throws -> Bool {
        let closingEvent = closing
        let fired = await withTaskGroup(of: Bool.self) { group -> Bool in
            group.addTask {
                await closingEvent.wait()
                return true
            }
            group.addTask {
                try? await sleepSeconds(seconds)
                return false
            }
            let first = await group.next() ?? false
            group.cancelAll()
            return first
        }
        if Task.isCancelled { throw CancellationError() }
        if fired { return false }
        return !closed && error == nil
    }

    func makeURL() -> String {
        let ms = Double(ringBytes) * 1000 / Double(bps)
        var url = ms >= 1 ? withQuery(streamURL, "resend", Int(ms)) : streamURL
        if refile { url = withQuery(url, "refile", 1) }
        if heartbeat { url = withQuery(url, "heartbeat", 1) }
        if let kept, resume == nil { url = withQuery(url, "kept_from", kept - base) }
        if let resume { url = withQuery(url, "resume_from", resume) }
        if let lastSeq, !wholeFile { url = withQuery(url, "last_seq", lastSeq) }
        return url
    }

    enum Opened {
        case socket(WebSocket)
        case failed(Error)
        case closing
        case timedOut
    }

    func openAgain(within: Double?) async throws -> WebSocket? {
        let deadline = within == nil ? readyDeadline : Swift.min(readyDeadline, Swift.max(RealtimeSession.lastTryS, within!))
        let url = makeURL()
        let onFrame = onFrame
        let closingEvent = closing
        let outcome = await withTaskGroup(of: Opened.self) { group -> Opened in
            group.addTask {
                do {
                    return .socket(try await RealtimeSession.openReady(url, deadline: deadline, onFrame: onFrame))
                } catch {
                    return .failed(error)
                }
            }
            group.addTask {
                await closingEvent.wait()
                return .closing
            }
            group.addTask {
                try? await sleepSeconds(deadline)
                return .timedOut
            }
            let first = await group.next() ?? .timedOut
            group.cancelAll()
            while let rest = await group.next() {
                if case .socket(let s) = rest { s.abort() }
            }
            return first
        }
        if Task.isCancelled {
            if case .socket(let s) = outcome { s.abort() }
            throw CancellationError()
        }
        let ended = closed || error != nil
        switch outcome {
        case .socket(let s):
            if ended {
                s.abort()
                return nil
            }
            return s
        case .failed(let e):
            if ended { return nil }
            throw e
        case .closing:
            return nil
        case .timedOut:
            if ended { return nil }
            throw VocalStackError(code: "engine_unavailable", message: "engine did not become ready within \(deadline)s", retryable: true)
        }
    }

    func reconnect() async throws {
        if monotonicNow() - openedAt >= RealtimeSession.steadyS { reconnects = 0 }
        var again = 0
        var wait: Double?
        var until: Double?
        var last = false
        while !closed && error == nil {
            if wait == nil {
                if reconnects >= RealtimeSession.restartTries { break }
                wait = jittered(pow(2, Double(reconnects)))
                reconnects += 1
            }
            if !(try await self.wait(wait!)) { return }
            wait = nil
            let socket: WebSocket?
            do {
                socket = try await openAgain(within: until.map { $0 - monotonicNow() })
            } catch let e as VocalStackError {
                if !e.retryable { throw e }
                if last || (until != nil && monotonicNow() >= until!) { break }
                if !e.answered { continue }
                let asked = e.askedRetryAfter.flatMap { $0 > 0 ? $0 : nil }
                if asked == nil && again >= RealtimeSession.lostWaits.count { break }
                if until == nil { until = monotonicNow() + RealtimeSession.refusedTotalS }
                let left = until! - monotonicNow()
                if left <= 0 { break }
                var w: Double
                if let asked {
                    w = asked * Double.random(in: 1...(1 + RealtimeSession.jitter))
                } else {
                    w = jittered(RealtimeSession.lostWaits[again])
                    again += 1
                }
                last = w >= left
                w = Swift.min(left, w)
                wait = w
                continue
            }
            guard let socket else { return }
            await flush(socket)
            return
        }
        if closed || error != nil { return }
        throw VocalStackError.engineLost(closeCode: RealtimeSession.restartClose)
    }

    func recover() async throws {
        let until = monotonicNow() + RealtimeSession.lostTotalS
        var unanswered = 0
        var after: Double?
        for step in RealtimeSession.lostWaits {
            let w = after ?? step
            after = nil
            let left = until - monotonicNow()
            if left <= 0 { break }
            if !(try await self.wait(Swift.min(left, jittered(w)))) { return }
            let socket: WebSocket?
            do {
                socket = try await openAgain(within: until - monotonicNow())
            } catch is CancellationError {
                throw CancellationError()
            } catch {
                guard let e = error as? VocalStackError, e.retryable else { break }
                if e.answered { continue }
                if !e.unanswered { break }
                if unanswered >= RealtimeSession.lostUnansweredWaits.count { break }
                after = RealtimeSession.lostUnansweredWaits[unanswered]
                unanswered += 1
                continue
            }
            guard let socket else { return }
            await flush(socket)
            return
        }
        if closed || error != nil { return }
        throw VocalStackError.engineLost()
    }

    func carryOn(_ socket: WebSocket, _ c: WSClosed?) async throws {
        try await nextSocket(socket, c)
        if closed || error != nil || doneReason != nil { return }
        if let f = file, !f.pumping, f.end == nil || sent < f.end! {
            try await pumpFile()
        }
    }

    func nextSocket(_ socket: WebSocket, _ c: WSClosed?) async throws {
        await lock.acquire()
        defer { lock.release() }
        if closed { return }
        if let error { throw error }
        if socket !== ws { return }
        do {
            if let c, c.rcvdCode == RealtimeSession.restartClose {
                if held !== socket { hold(c) }
                try await reconnect()
                return
            }
            let young = monotonicNow() - openedAt < RealtimeSession.steadyS
            let dropped = c?.rcvdCode == nil
            if dropped && (!young || early < RealtimeSession.earlyRecoveries) {
                if young { early += 1 }
                hold(nil, silent: !wholeFile || socket.wentSilent)
                try await recover()
                return
            }
            throw VocalStackError.engineLost(closeCode: c?.rcvdCode)
        } catch is CancellationError {
            closed = true
            closing.set()
            letGo()
            ws.abort()
            throw CancellationError()
        } catch let err as VocalStackError {
            let lost = waitingBytes()
            letGo()
            if !closed {
                error = err
                if lost > 0 { lose(lost) }
            }
            throw err
        }
    }

    public func sendFile(_ source: FileSource, chunkBytes: Int = 256 * 1024) async throws {
        let run = FileRun(source, chunkBytes: Swift.max(1, chunkBytes), origin: sent)
        if !run.reread && ringBytes > 0 {
            try await sendOnce(source, chunkBytes: Swift.max(1, chunkBytes))
            return
        }
        file = run
        ring = []
        ringStart = sent
        try await pumpFile()
    }

    public func sendFile(_ url: URL, chunkBytes: Int = 256 * 1024) async throws {
        try await sendFile(.file(url), chunkBytes: chunkBytes)
    }

    public func sendFile(_ data: Data, chunkBytes: Int = 256 * 1024) async throws {
        try await sendFile(.data(data), chunkBytes: chunkBytes)
    }

    func turn() async -> Bool {
        while true {
            if error != nil || doneReason != nil || closed { return false }
            if from == nil && dead !== ws { return true }
            await lock.acquire()
            lock.release()
            if from != nil || dead === ws {
                do {
                    try await readOut()
                } catch {
                    return false
                }
            }
        }
    }

    func sendOnce(_ source: FileSource, chunkBytes: Int) async throws {
        guard case .file(let url) = source else { return }
        let fh: FileHandle
        do {
            fh = try FileHandle(forReadingFrom: url)
        } catch {
            await close()
            throw error
        }
        defer { try? fh.close() }
        while await turn() {
            let chunk = fh.readData(ofLength: chunkBytes)
            if chunk.isEmpty {
                await eof()
                return
            }
            if !(await turn()) { return }
            await sendAudio(chunk)
        }
    }

    func readChunk(_ f: FileRun, _ fh: FileHandle?, _ pos: Int, _ size: Int) -> Data {
        if let fh { return fh.readData(ofLength: size) }
        guard case .data(let d) = f.source else { return Data() }
        let a = Swift.min(d.count, pos - f.origin)
        let b = Swift.min(d.count, a + size)
        return d.subdata(in: (d.startIndex + a)..<(d.startIndex + b))
    }

    func pumpFile() async throws {
        guard let f = file else { return }
        f.pumping = true
        var fh: FileHandle?
        var pos = -1
        var carryData = Data()
        var first = !f.opened
        defer {
            f.pumping = false
            try? fh?.close()
        }
        do {
            while true {
                if !(await turn()) { return }
                if sent != pos {
                    first = !f.opened
                    pos = sent
                    carryData = Data()
                    if pos < f.origin || (f.opened && !f.reread) { throw VocalStackError.notReadable(pos - f.origin) }
                    if f.opened {
                        guard let stamp = FileRun.stampOf(f.source) else {
                            throw VocalStackError.notReadAgain(CocoaError(.fileNoSuchFile))
                        }
                        if stamp != f.stamp { throw VocalStackError.fileChanged() }
                    }
                    if fh == nil, case .file(let url) = f.source {
                        do {
                            fh = try FileHandle(forReadingFrom: url)
                        } catch {
                            throw FileReadError(underlying: error)
                        }
                    }
                    f.opened = true
                    if let fh, pos > f.origin || !first {
                        try? fh.seek(toOffset: UInt64(pos - f.origin))
                    }
                    continue
                }
                var size = f.chunkBytes
                if textsDone < texts.count && texts[textsDone].at > pos { size = Swift.min(size, texts[textsDone].at - pos) }
                var chunk: Data
                if !carryData.isEmpty {
                    chunk = carryData.prefix(size)
                    carryData = carryData.dropFirst(size)
                    chunk = Data(chunk)
                    carryData = Data(carryData)
                } else {
                    chunk = readChunk(f, fh, pos, size)
                }
                if sent != pos || from != nil {
                    carryData = sent == pos ? chunk + carryData : Data()
                    continue
                }
                if chunk.isEmpty {
                    f.end = pos
                    if f.eofQueued {
                        await drain()
                    } else {
                        f.eofQueued = true
                        await eof()
                    }
                    return
                }
                await drain()
                if sent != pos || from != nil || dead === ws {
                    carryData = sent == pos ? chunk + carryData : Data()
                    continue
                }
                let socket = ws
                let end = pos + chunk.count
                sent = end
                ringStart = end
                started = Swift.max(started, end)
                do {
                    try await socket.send(chunk)
                } catch {
                    sendFailed(socket, (error as? WSClosed) ?? WSClosed(code: nil, reason: nil))
                    carryData = chunk + carryData
                    continue
                }
                if went(socket, pos, end) {
                    pos = end
                } else if sent == end {
                    pos = end
                } else {
                    carryData = chunk + carryData
                }
            }
        } catch let e as VocalStackError {
            fail(e)
        } catch let e as FileReadError {
            if first {
                await close()
                throw e.underlying
            }
            fail(VocalStackError.notReadAgain(e.underlying))
        }
    }

    struct FileReadError: Error {
        let underlying: Error
    }

    public func eof() async {
        await sendText(#"{"type":"eof"}"#)
    }

    public func update(latencyMode: String? = nil, spokenLanguage: String? = nil, speakerLabels: String? = nil, translate: [String]? = nil) async {
        var frame: [String: JSONValue] = ["type": "session.update"]
        if let latencyMode { frame["latencyMode"] = .string(latencyMode) }
        if let spokenLanguage { frame["spokenLanguage"] = .string(spokenLanguage) }
        if let speakerLabels { frame["speakerLabels"] = .string(speakerLabels) }
        if let translate { frame["translate"] = .array(translate.map(JSONValue.string)) }
        guard let data = try? JSONCoding.encoder.encode(JSONValue.object(frame)) else { return }
        await sendText(String(decoding: data, as: UTF8.self))
    }

    public func cancel() async {
        await sendText(#"{"type":"cancel"}"#)
    }

    public func close() async {
        closed = true
        closing.set()
        unguard()
        carrier?.cancel()
        await ws.close()
    }

    public func stream<S: AsyncSequence & Sendable>(_ audio: S) async throws where S.Element == Data {
        for try await chunk in audio {
            if closed || doneReason != nil || error != nil { return }
            await sendAudio(chunk)
        }
        if Task.isCancelled {
            await close()
            throw CancellationError()
        }
        await eof()
    }

    public func nextEvent() async throws -> ServerFrame? {
        while true {
            if !inbox.isEmpty {
                let item = inbox.removeFirst()
                switch item {
                case .rerun: reruns += 1
                case .frame(let f): return f
                }
                continue
            }
            if let error { throw error }
            if doneReason != nil || closed { return nil }
            if Task.isCancelled {
                await close()
                throw CancellationError()
            }
            let socket = ws
            let msg: WSMessage
            do {
                await reading.acquire()
                if socket !== ws || !inbox.isEmpty {
                    reading.release()
                    continue
                }
                do {
                    msg = try await socket.receive()
                    reading.release()
                } catch {
                    reading.release()
                    throw error
                }
            } catch is CancellationError {
                await close()
                throw CancellationError()
            } catch let c as WSClosed {
                if closed { return nil }
                do {
                    try await carryOn(socket, c)
                } catch is CancellationError {
                    throw CancellationError()
                }
                if closed { return nil }
                continue
            }
            if let frame = take(msg) { return frame }
        }
    }

    public var currentRun: Int { reruns }

    func take(_ msg: WSMessage) -> ServerFrame? {
        guard case .text(let raw) = msg, let frame = ServerFrame.parse(raw) else { return nil }
        RealtimeSession.hand(onFrame, frame)
        switch frame {
        case .transcriptCommitted(let c):
            let seq = c.segment.seq
            if seq >= 0 { lastSeq = Swift.max(lastSeq ?? seq, seq) }
            return frame
        case .sessionDone(let d):
            doneReason = d.reason.rawValue
            stats = d.stats
            return nil
        case .error(let e):
            let isHeld = from != nil || dead === ws
            let lost = isHeld && !closed && doneReason == nil ? waitingBytes() : 0
            error = VocalStackError(code: e.code.rawValue, message: e.message, retryable: e.retryable)
            if lost > 0 { lose(lost) }
            return nil
        default:
            return frame.type.hasPrefix("transcript.") ? frame : nil
        }
    }

    func readOut() async throws {
        let socket = ws
        await reading.acquire()
        do {
            while socket === ws && error == nil && doneReason == nil {
                let msg = try await socket.receive()
                if let frame = take(msg) { inbox.append(.frame(frame)) }
            }
            reading.release()
        } catch let c as WSClosed {
            reading.release()
            if !closed { try await carryOn(socket, c) }
        } catch {
            reading.release()
            throw error
        }
    }

    static func hand(_ onFrame: (@Sendable (ServerFrame) -> Void)?, _ frame: ServerFrame) {
        onFrame?(frame)
    }

    public nonisolated func makeAsyncIterator() -> Iterator {
        Iterator(session: self)
    }

    public struct Iterator: AsyncIteratorProtocol {
        let session: RealtimeSession

        public mutating func next() async throws -> ServerFrame? {
            try await session.nextEvent()
        }
    }
}

extension ServerFrame {
    public static func parse(_ text: String) -> ServerFrame? {
        parseWithJSON(text)?.0
    }

    static func parseWithJSON(_ text: String) -> (ServerFrame, JSONValue)? {
        guard let data = text.data(using: .utf8), let raw = try? JSONCoding.decoder.decode(JSONValue.self, from: data),
            let type = raw["type"]?.stringValue, ServerFrame.tags.contains(type),
            let frame = try? JSONCoding.decoder.decode(ServerFrame.self, from: data)
        else { return nil }
        return (frame, raw)
    }
}

public func paceRealtime(_ session: RealtimeSession, pcm: Data, chunkSeconds: Double = 0.25, speed: Double = 1) async throws {
    let bytesPerSecond = 16000 * 4
    let chunk = Swift.max(4, Int(Double(bytesPerSecond) * chunkSeconds) & ~3)
    let start = monotonicNow()
    var sentS = 0.0
    var off = 0
    while off < pcm.count {
        let end = Swift.min(pcm.count, off + chunk)
        await session.sendAudio(pcm.subdata(in: (pcm.startIndex + off)..<(pcm.startIndex + end)))
        sentS += Double(end - off) / Double(bytesPerSecond)
        let delay = start + sentS / speed - monotonicNow()
        if delay > 0 { try await sleepSeconds(delay) }
        off = end
    }
    await session.eof()
}
