import Foundation

public struct SubscribeOptions: Sendable, Hashable {
    public var lang: String?
    public var listenerToken: String?
    public var shareCode: String?
    public var asOwner: Bool
    public var audio: Bool
    public var background: Bool
    public var since: Int?

    public init(
        lang: String? = nil,
        listenerToken: String? = nil,
        shareCode: String? = nil,
        asOwner: Bool = true,
        audio: Bool = false,
        background: Bool = false,
        since: Int? = nil
    ) {
        self.lang = lang
        self.listenerToken = listenerToken
        self.shareCode = shareCode
        self.asOwner = asOwner
        self.audio = audio
        self.background = background
        self.since = since
    }
}

public enum SubscriptionFrame: Sendable, Hashable {
    case server(ServerFrame)
    case subscriber(SubscriberFrame)
    case other(JSONValue)

    public var type: String {
        switch self {
        case .server(let f): return f.type
        case .subscriber(let f): return f.type
        case .other(let v): return v["type"]?.stringValue ?? ""
        }
    }

    static func from(_ raw: JSONValue, data: Data) -> SubscriptionFrame {
        let type = raw["type"]?.stringValue ?? ""
        if SubscriberFrame.tags.contains(type), let f = try? JSONCoding.decoder.decode(SubscriberFrame.self, from: data) {
            return .subscriber(f)
        }
        if ServerFrame.tags.contains(type), let f = try? JSONCoding.decoder.decode(ServerFrame.self, from: data) { return .server(f) }
        return .other(raw)
    }
}

public enum SubscriptionEvent: Sendable {
    case snapshot(TranscriptSnapshot, reason: String)
    case frame(SubscriptionFrame, seq: Int?)
    case audio(Data)
    case closed(reason: String?)
}

public struct CatchUpLimits: Sendable {
    public var waits: [Double]
    public var giveUpAfter: Double
    public var mostHeld: Int

    public init(waits: [Double] = [1, 2, 4, 8, 16, 30], giveUpAfter: Double = 60, mostHeld: Int = 5000) {
        self.waits = waits.isEmpty ? [1, 2, 4, 8, 16, 30] : waits
        self.giveUpAfter = giveUpAfter
        self.mostHeld = mostHeld
    }
}

public actor Subscription: AsyncSequence {
    public typealias Element = SubscriptionEvent
    public static let catchUpFailed = "catch-up failed"

    public nonisolated let transcriptionId: String
    public private(set) var cursor = -1
    public private(set) var snapshot: TranscriptSnapshot?
    public private(set) var sealed: [String] = []

    typealias Snapshotter = @Sendable (Int?, String?) async throws -> TranscriptSnapshot

    let ws: WebSocket
    var options: SubscribeOptions
    let snap: Snapshotter
    let limits: CatchUpLimits
    var closed = false
    var socketGone = false
    var pendingClose: String??
    var saidClosed = false
    var buffering: [(Int?, JSONValue, Data)]? = []
    var isReady = false
    var readyWaiter: CheckedContinuation<Void, Error>?
    var reader: Task<Void, Never>?
    let stopWaiting = AsyncEvent()
    nonisolated let events: AsyncStream<SubscriptionEvent>
    let sink: AsyncStream<SubscriptionEvent>.Continuation

    init(transcriptionId: String, ws: WebSocket, options: SubscribeOptions, snap: @escaping Snapshotter, limits: CatchUpLimits) {
        self.transcriptionId = transcriptionId
        self.ws = ws
        self.options = options
        self.snap = snap
        self.limits = limits
        var c: AsyncStream<SubscriptionEvent>.Continuation!
        self.events = AsyncStream(bufferingPolicy: .unbounded) { c = $0 }
        self.sink = c
    }

    static func open(
        transcriptionId: String, url: String, headers: [String: String], options: SubscribeOptions, limits: CatchUpLimits = CatchUpLimits(),
        snapshot: @escaping Snapshotter
    ) async throws -> Subscription {
        let ws = try await EventSocket.connectSocket(url, headers: headers, deadline: 15)
        let sub = Subscription(transcriptionId: transcriptionId, ws: ws, options: options, snap: snapshot, limits: limits)
        do {
            try await sub.start()
        } catch {
            await sub.close()
            throw error
        }
        return sub
    }

    func start() async throws {
        reader = Task { [weak self] in
            guard let self else { return }
            await self.read()
        }
        try await withThrowingTaskGroup(of: Void.self) { group in
            group.addTask { try await self.waitReady() }
            group.addTask {
                try await sleepSeconds(15)
                throw VocalStackError(code: "engine_unavailable", message: "no subscribe.ready", retryable: true)
            }
            try await group.next()
            group.cancelAll()
        }
        if options.audio { await setAudio(true) }
        if options.background { await setBackground(true) }
        if let since = options.since, since >= 0 {
            cursor = since
            try await resnapshot("gap")
            if snapshot == nil {
                throw VocalStackError(code: "engine_unavailable", message: "socket closed before the catch-up", retryable: true)
            }
        } else {
            try await resnapshot("initial")
        }
    }

    func waitReady() async throws {
        if isReady { return }
        if closed || socketGone { throw VocalStackError(code: "engine_unavailable", message: "socket closed before subscribe.ready", retryable: true) }
        try await withCheckedThrowingContinuation { (c: CheckedContinuation<Void, Error>) in
            readyWaiter = c
        }
    }

    func resolveReady(_ error: Error?) {
        guard let w = readyWaiter else { return }
        readyWaiter = nil
        if let error { w.resume(throwing: error) } else { w.resume() }
    }

    func read() async {
        while true {
            let msg: WSMessage
            do {
                msg = try await ws.receive()
            } catch {
                let reason = (error as? WSClosed)?.reason
                socketGone = true
                stopWaiting.set()
                resolveReady(VocalStackError(code: "engine_unavailable", message: "socket closed before subscribe.ready", retryable: true))
                if isReady && snapshot == nil && buffering != nil && !closed {
                    pendingClose = .some(reason)
                } else {
                    finishStream(reason)
                }
                return
            }
            switch msg {
            case .binary(let d):
                sink.yield(.audio(d))
            case .text(let text):
                let data = Data(text.utf8)
                guard let raw = try? JSONCoding.decoder.decode(JSONValue.self, from: data) else { continue }
                if !isReady, raw["type"]?.stringValue == "subscribe.ready" {
                    sealed = (raw["sealed"]?.arrayValue ?? []).compactMap(\.stringValue)
                    isReady = true
                    resolveReady(nil)
                    continue
                }
                onFrame(raw, data)
            }
        }
    }

    func sayClosed(_ reason: String?) {
        if saidClosed { return }
        saidClosed = true
        sink.yield(.closed(reason: reason))
    }

    func giveUp() async {
        if closed { return }
        buffering = nil
        sayClosed(Subscription.catchUpFailed)
        await close()
    }

    func holdFrame(_ seq: Int?, _ raw: JSONValue, _ data: Data) {
        guard buffering != nil else { return }
        if buffering!.count >= limits.mostHeld {
            Task { await self.giveUp() }
            return
        }
        buffering!.append((seq, raw, data))
    }

    func catchUp() async {
        let until = monotonicNow() + limits.giveUpAfter
        var n = 0
        while !closed && !socketGone {
            do {
                try await resnapshot("gap")
                return
            } catch {
                if closed { return }
                if refusedForGood(error) { break }
                let asked = (error as? VocalStackError)?.retryAfter ?? 0
                let wait = Swift.max(limits.waits[Swift.min(n, limits.waits.count - 1)], asked)
                if monotonicNow() + wait > until { break }
                let event = stopWaiting
                await withTaskGroup(of: Void.self) { g in
                    g.addTask { await event.wait() }
                    g.addTask { try? await sleepSeconds(wait) }
                    await g.next()
                    g.cancelAll()
                }
            }
            n += 1
        }
        await giveUp()
    }

    func resnapshot(_ reason: String) async throws {
        let s = try await snap(reason == "gap" ? cursor : nil, options.lang)
        if (closed || socketGone) && reason == "gap" { return }
        snapshot = reason == "initial" || snapshot == nil ? s : merge(snapshot!, s)
        cursor = Swift.max(cursor, s.lastSeq)
        sink.yield(.snapshot(s, reason: reason))
        let held = buffering ?? []
        buffering = nil
        for (_, raw, data) in held { onFrame(raw, data) }
        if let reason = pendingClose {
            pendingClose = nil
            finishStream(reason ?? nil)
        }
    }

    func finishStream(_ reason: String?) {
        sayClosed(reason)
        sink.finish()
    }

    func onFrame(_ raw: JSONValue, _ data: Data) {
        if closed { return }
        let seq = raw["cursor"]?.intValue ?? raw["seq"]?.intValue
        if buffering != nil {
            holdFrame(seq, raw, data)
            return
        }
        if let seq {
            if seq <= cursor { return }
            if seq > cursor + 1 {
                buffering = [(seq, raw, data)]
                Task { await self.catchUp() }
                return
            }
            cursor = seq
            if raw["type"]?.stringValue == "noop" { return }
        }
        sink.yield(.frame(SubscriptionFrame.from(raw, data: data), seq: seq))
    }

    public func setLanguage(_ lang: String?) async {
        options.lang = lang
        await send(["type": "subscribe.update", "lang": .string(lang ?? "none")])
    }

    public func setAudio(_ enabled: Bool) async {
        await send(["type": "subscribe.update", "audio": .bool(enabled)])
    }

    public func setBackground(_ enabled: Bool) async {
        options.background = enabled
        await send(["type": "subscribe.update", "background": .bool(enabled)])
    }

    public func askBackground(fromS: Double) async {
        guard fromS.isFinite, fromS >= 0 else { return }
        await send(["type": "subscribe.update", "backgroundFromS": .number(fromS)])
    }

    public func askVoiceFrom(sentenceId: Int) async {
        guard sentenceId >= 0 else { return }
        await send(["type": "subscribe.update", "voiceFromSentenceId": .number(Double(sentenceId))])
    }

    func send(_ frame: JSONValue) async {
        guard !closed, !socketGone, let data = try? JSONCoding.encoder.encode(frame) else { return }
        try? await ws.send(String(decoding: data, as: UTF8.self))
    }

    public func close() async {
        if closed { return }
        closed = true
        stopWaiting.set()
        resolveReady(VocalStackError(code: "engine_unavailable", message: "subscription closed", retryable: true))
        await ws.close()
        sink.finish()
    }

    public nonisolated func makeAsyncIterator() -> AsyncStream<SubscriptionEvent>.AsyncIterator {
        events.makeAsyncIterator()
    }
}

func refusedForGood(_ error: Error) -> Bool {
    guard let e = error as? VocalStackError, !e.retryable, let status = e.status else { return false }
    return status >= 400 && status < 500 && status != 408 && status != 429
}

func merge(_ base: TranscriptSnapshot, _ delta: TranscriptSnapshot) -> TranscriptSnapshot {
    var segs: [Int: SegmentView] = [:]
    for s in base.segments { segs[s.seq] = s }
    for s in delta.segments { segs[s.seq] = s }
    var sents: [Int: SentenceView] = [:]
    for s in base.sentences { sents[s.sentenceId] = s }
    for s in delta.sentences { sents[s.sentenceId] = s }
    var out = delta
    out.segments = segs.values.sorted { $0.seq < $1.seq }
    out.sentences = sents.values.sorted { $0.sentenceId < $1.sentenceId }
    if delta.speakers.isEmpty { out.speakers = base.speakers }
    if delta.spans.isEmpty { out.spans = base.spans }
    return out
}

public final class EventSocket: AsyncSequence, @unchecked Sendable {
    public typealias Element = SubscriptionFrame

    let ws: WebSocket

    init(_ ws: WebSocket) {
        self.ws = ws
    }

    static func connectSocket(_ url: String, headers: [String: String], deadline: Double) async throws -> WebSocket {
        do {
            return try await WebSocket.connect(url, headers: headers, timeout: deadline)
        } catch let e as WSOpenError {
            switch e {
            case .invalidURL(let u):
                throw VocalStackError(code: "invalid_options", message: "not a socket URL: \(u)")
            case .timeout:
                throw VocalStackError.capacityExceeded("the upgrade was not answered within \(deadline)s")
            case .refused(let status, let headers, let body):
                let err = upgradeRefused(status: status, body: body)
                throw VocalStackError(
                    code: err.code, message: err.message, retryable: err.retryable, status: status, details: err.details, headers: headers,
                    body: err.body)
            case .failed(let message, _):
                throw VocalStackError(code: "unavailable", message: message, retryable: true)
            }
        }
    }

    static func open(_ url: String, headers: [String: String], deadline: Double) async throws -> EventSocket {
        EventSocket(try await connectSocket(url, headers: headers, deadline: deadline))
    }

    public func next() async throws -> SubscriptionFrame? {
        while true {
            let msg: WSMessage
            do {
                msg = try await ws.receive()
            } catch is WSClosed {
                return nil
            }
            guard case .text(let text) = msg else { continue }
            let data = Data(text.utf8)
            guard let raw = try? JSONCoding.decoder.decode(JSONValue.self, from: data) else { continue }
            return SubscriptionFrame.from(raw, data: data)
        }
    }

    public func close() async {
        await ws.close()
    }

    public func makeAsyncIterator() -> Iterator { Iterator(socket: self) }

    public struct Iterator: AsyncIteratorProtocol {
        let socket: EventSocket

        public mutating func next() async throws -> SubscriptionFrame? {
            try await socket.next()
        }
    }
}
