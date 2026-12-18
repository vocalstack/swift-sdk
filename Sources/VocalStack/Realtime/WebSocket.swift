import Foundation
#if canImport(Network)
import Network
#endif

enum WSMessage: Sendable {
    case text(String)
    case binary(Data)
}

struct WSClosed: Error, Sendable {
    var code: Int?
    var reason: String?
    var local = false

    var received: Bool { code != nil && !local }
    var rcvdCode: Int? { local ? nil : code }
}

enum WSOpenError: Error, Sendable {
    case invalidURL(String)
    case timeout
    case refused(status: Int, headers: [String: String], body: Data)
    case failed(String, unanswered: Bool)
}

func monotonicNow() -> Double {
    Double(DispatchTime.now().uptimeNanoseconds) / 1_000_000_000
}

final class WebSocket: @unchecked Sendable {
    private let lock = NSLock()
    private var inbox: [WSMessage] = []
    private var waiter: CheckedContinuation<WSMessage, Error>?
    private var closed: WSClosed?
    private var closeFrameReceived = false
    private var closeHandler: (@Sendable () -> Void)?
    private var lastHeard = monotonicNow()
    private var buffer = Data()
    private var fragments = Data()
    private var fragmentOpcode: UInt8 = 0
    private var readyFrame: JSONValue?
    private var silent = false
    private let io: ByteStream

    private init(io: ByteStream) {
        self.io = io
    }

    var closeFrameSeen: Bool { lock.locked { closeFrameReceived } }
    var heardAt: Double {
        get { lock.locked { lastHeard } }
        set { lock.locked { lastHeard = newValue } }
    }
    var ready: JSONValue? {
        get { lock.locked { readyFrame } }
        set { lock.locked { readyFrame = newValue } }
    }
    var wentSilent: Bool {
        get { lock.locked { silent } }
        set { lock.locked { silent = newValue } }
    }
    var closedState: WSClosed? { lock.locked { closed } }

    func onCloseFrame(_ handler: (@Sendable () -> Void)?) {
        lock.locked { closeHandler = handler }
    }

    static func connect(_ urlString: String, headers: [String: String], timeout: Double) async throws -> WebSocket {
        guard let url = URL(string: urlString), let scheme = url.scheme?.lowercased(), scheme == "ws" || scheme == "wss" || scheme == "http" || scheme == "https",
            let host = url.host
        else {
            throw WSOpenError.invalidURL(urlString)
        }
        let tls = scheme == "wss" || scheme == "https"
        let port = url.port ?? (tls ? 443 : 80)
        let comps = URLComponents(string: urlString)
        var target = comps?.percentEncodedPath ?? "/"
        if target.isEmpty { target = "/" }
        if let q = comps?.percentEncodedQuery { target += "?" + q }
        let path = target
        let io = try makeStream(host: host, port: port, tls: tls)
        let ws = WebSocket(io: io)
        do {
            try await withDeadline(timeout) {
                try await io.open()
                try await ws.handshake(host: host, port: port, tls: tls, target: path, headers: headers)
            }
        } catch {
            io.cancel()
            throw error
        }
        ws.startReading()
        return ws
    }

    private func handshake(host: String, port: Int, tls: Bool, target: String, headers: [String: String]) async throws {
        var keyBytes = [UInt8](repeating: 0, count: 16)
        for i in 0..<16 { keyBytes[i] = UInt8.random(in: 0...255) }
        let key = Data(keyBytes).base64EncodedString()
        let hostHeader = (tls && port == 443) || (!tls && port == 80) ? host : "\(host):\(port)"
        var req = "GET \(target) HTTP/1.1\r\nHost: \(hostHeader)\r\nUpgrade: websocket\r\nConnection: Upgrade\r\n"
        req += "Sec-WebSocket-Key: \(key)\r\nSec-WebSocket-Version: 13\r\n"
        for (k, v) in headers { req += "\(k): \(v)\r\n" }
        req += "\r\n"
        do {
            try await io.write(Data(req.utf8))
        } catch {
            throw WSOpenError.failed("could not send the upgrade: \(error)", unanswered: true)
        }
        var head = Data()
        let marker = Data("\r\n\r\n".utf8)
        while head.range(of: marker) == nil {
            let chunk: Data?
            do {
                chunk = try await io.read()
            } catch {
                throw WSOpenError.failed("connection lost during the upgrade: \(error)", unanswered: head.isEmpty)
            }
            guard let chunk, !chunk.isEmpty else {
                throw WSOpenError.failed("connection closed during the upgrade", unanswered: head.isEmpty)
            }
            head.append(chunk)
            if head.count > 1 << 20 { throw WSOpenError.failed("upgrade answer too large", unanswered: false) }
        }
        let end = head.range(of: marker)!
        let headText = String(decoding: head[head.startIndex..<end.lowerBound], as: UTF8.self)
        var rest = Data(head[end.upperBound...])
        let lines = headText.components(separatedBy: "\r\n")
        let statusParts = (lines.first ?? "").split(separator: " ", maxSplits: 2)
        guard statusParts.count >= 2, let status = Int(statusParts[1]) else {
            throw WSOpenError.failed("not an HTTP answer to the upgrade", unanswered: false)
        }
        var answerHeaders: [String: String] = [:]
        for line in lines.dropFirst() {
            guard let colon = line.firstIndex(of: ":") else { continue }
            answerHeaders[line[..<colon].trimmingCharacters(in: .whitespaces).lowercased()] = line[line.index(after: colon)...].trimmingCharacters(
                in: .whitespaces)
        }
        if status != 101 {
            let length = Int(answerHeaders["content-length"] ?? "") ?? -1
            while length < 0 || rest.count < length {
                guard let chunk = try? await io.read(), !chunk.isEmpty else { break }
                rest.append(chunk)
                if rest.count > 1 << 20 { break }
            }
            if length >= 0, rest.count > length { rest = rest.prefix(length) }
            throw WSOpenError.refused(status: status, headers: answerHeaders, body: rest)
        }
        lock.locked { buffer = rest }
    }

    private func startReading() {
        Task.detached { [self] in
            self.parse()
            while true {
                let chunk: Data?
                do {
                    chunk = try await self.io.read()
                } catch {
                    self.finish(WSClosed(code: nil, reason: nil))
                    return
                }
                guard let chunk, !chunk.isEmpty else {
                    self.finish(WSClosed(code: nil, reason: nil))
                    return
                }
                let done: Bool = self.lock.locked {
                    self.lastHeard = monotonicNow()
                    self.buffer.append(chunk)
                    return self.closed != nil
                }
                if done { return }
                if self.parse() { return }
            }
        }
    }

    @discardableResult
    private func parse() -> Bool {
        while true {
            var frame: (fin: Bool, opcode: UInt8, payload: Data)?
            lock.locked {
                frame = WebSocket.takeFrame(&buffer)
            }
            guard let f = frame else { return false }
            switch f.opcode {
            case 0x0:
                var whole: Data?
                var op: UInt8 = 0
                lock.locked {
                    fragments.append(f.payload)
                    if f.fin {
                        whole = fragments
                        op = fragmentOpcode
                        fragments = Data()
                    }
                }
                if let whole { deliver(op, whole) }
            case 0x1, 0x2:
                if f.fin {
                    deliver(f.opcode, f.payload)
                } else {
                    lock.locked {
                        fragmentOpcode = f.opcode
                        fragments = f.payload
                    }
                }
            case 0x8:
                var code = 1005
                var reason = ""
                if f.payload.count >= 2 {
                    let b = [UInt8](f.payload)
                    code = Int(b[0]) << 8 | Int(b[1])
                    reason = String(decoding: b[2...], as: UTF8.self)
                }
                let handler: (@Sendable () -> Void)? = lock.locked {
                    closeFrameReceived = true
                    return closeHandler
                }
                handler?()
                let reply = f.payload.count >= 2 ? Data(f.payload.prefix(2)) : Data()
                io.writeAndForget(WebSocket.frame(0x8, reply))
                finish(WSClosed(code: code, reason: reason))
                let stream = io
                DispatchQueue.global().asyncAfter(deadline: .now() + 0.25) { stream.cancel() }
                return true
            case 0x9:
                io.writeAndForget(WebSocket.frame(0xA, f.payload))
            default:
                break
            }
        }
    }

    private func deliver(_ opcode: UInt8, _ payload: Data) {
        let msg: WSMessage = opcode == 0x1 ? .text(String(decoding: payload, as: UTF8.self)) : .binary(payload)
        let w: CheckedContinuation<WSMessage, Error>? = lock.locked {
            if let w = waiter {
                waiter = nil
                return w
            }
            inbox.append(msg)
            return nil
        }
        w?.resume(returning: msg)
    }

    private func finish(_ state: WSClosed) {
        let w: CheckedContinuation<WSMessage, Error>? = lock.locked {
            if closed == nil { closed = state }
            let w = waiter
            waiter = nil
            return w
        }
        if let w, let c = closedState { w.resume(throwing: c) }
    }

    private var waiterId = 0

    func receive(timeout: Double? = nil) async throws -> WSMessage {
        try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { (c: CheckedContinuation<WSMessage, Error>) in
                let (result, id): (Result<WSMessage, Error>?, Int) = lock.locked {
                    if Task.isCancelled { return (.failure(CancellationError()), 0) }
                    if !inbox.isEmpty { return (.success(inbox.removeFirst()), 0) }
                    if let closed { return (.failure(closed), 0) }
                    waiterId += 1
                    waiter = c
                    return (nil, waiterId)
                }
                if let result {
                    c.resume(with: result)
                } else if let timeout {
                    DispatchQueue.global().asyncAfter(deadline: .now() + max(0, timeout)) { [self] in
                        self.expire(id, WSOpenError.timeout)
                    }
                }
            }
        } onCancel: {
            let w: CheckedContinuation<WSMessage, Error>? = lock.locked {
                let w = waiter
                waiter = nil
                return w
            }
            w?.resume(throwing: CancellationError())
        }
    }

    private func expire(_ id: Int, _ error: Error) {
        let w: CheckedContinuation<WSMessage, Error>? = lock.locked {
            guard waiterId == id, let w = waiter else { return nil }
            waiter = nil
            return w
        }
        w?.resume(throwing: error)
    }

    var hasUnread: Bool { lock.locked { !inbox.isEmpty } }

    func send(_ text: String) async throws {
        try await sendFrame(0x1, Data(text.utf8))
    }

    func send(_ data: Data) async throws {
        try await sendFrame(0x2, data)
    }

    private func sendFrame(_ opcode: UInt8, _ payload: Data) async throws {
        if let c = closedState { throw c }
        if closeFrameSeen { throw closedState ?? WSClosed(code: 1005, reason: "") }
        do {
            try await io.write(WebSocket.frame(opcode, payload))
        } catch {
            throw closedState ?? WSClosed(code: nil, reason: nil)
        }
    }

    func close(code: Int = 1000) async {
        let already = lock.locked { closed != nil }
        if !already {
            var p = Data()
            p.append(UInt8((code >> 8) & 0xFF))
            p.append(UInt8(code & 0xFF))
            io.writeAndForget(WebSocket.frame(0x8, p))
        }
        finish(WSClosed(code: code, reason: "", local: true))
        let stream = io
        DispatchQueue.global().asyncAfter(deadline: .now() + 0.25) { stream.cancel() }
    }

    func abort() {
        finish(WSClosed(code: nil, reason: nil, local: true))
        io.cancel()
    }

    static func frame(_ opcode: UInt8, _ payload: Data) -> Data {
        var out = Data()
        out.append(0x80 | opcode)
        let n = payload.count
        if n < 126 {
            out.append(0x80 | UInt8(n))
        } else if n < 65536 {
            out.append(0x80 | 126)
            out.append(UInt8(n >> 8))
            out.append(UInt8(n & 0xFF))
        } else {
            out.append(0x80 | 127)
            for i in (0..<8).reversed() { out.append(UInt8((UInt64(n) >> (UInt64(i) * 8)) & 0xFF)) }
        }
        let mask = (0..<4).map { _ in UInt8.random(in: 0...255) }
        out.append(contentsOf: mask)
        var masked = [UInt8](payload)
        for i in 0..<masked.count { masked[i] ^= mask[i & 3] }
        out.append(contentsOf: masked)
        return out
    }

    static func takeFrame(_ buf: inout Data) -> (fin: Bool, opcode: UInt8, payload: Data)? {
        let b = buf
        guard b.count >= 2 else { return nil }
        let s = b.startIndex
        let fin = b[s] & 0x80 != 0
        let opcode = b[s] & 0x0F
        let masked = b[s + 1] & 0x80 != 0
        var len = Int(b[s + 1] & 0x7F)
        var off = 2
        if len == 126 {
            guard b.count >= 4 else { return nil }
            len = Int(b[s + 2]) << 8 | Int(b[s + 3])
            off = 4
        } else if len == 127 {
            guard b.count >= 10 else { return nil }
            var l: UInt64 = 0
            for i in 0..<8 { l = l << 8 | UInt64(b[s + 2 + i]) }
            len = Int(l)
            off = 10
        }
        var mask: [UInt8] = []
        if masked {
            guard b.count >= off + 4 else { return nil }
            mask = [UInt8](b[(s + off)..<(s + off + 4)])
            off += 4
        }
        guard b.count >= off + len else { return nil }
        var payload = [UInt8](b[(s + off)..<(s + off + len)])
        if masked { for i in 0..<payload.count { payload[i] ^= mask[i & 3] } }
        buf = Data(b[(s + off + len)...])
        return (fin, opcode, Data(payload))
    }
}

func withDeadline<T: Sendable>(_ seconds: Double, _ body: @escaping @Sendable () async throws -> T) async throws -> T {
    try await withThrowingTaskGroup(of: T?.self) { group in
        group.addTask { try await body() }
        group.addTask {
            try await Task.sleep(nanoseconds: UInt64(max(0, seconds) * 1_000_000_000))
            return nil
        }
        defer { group.cancelAll() }
        guard let first = try await group.next() else { throw WSOpenError.timeout }
        guard let value = first else { throw WSOpenError.timeout }
        return value
    }
}

protocol ByteStream: Sendable {
    func open() async throws
    func read() async throws -> Data?
    func write(_ data: Data) async throws
    func writeAndForget(_ data: Data)
    func cancel()
}

#if canImport(Network)
final class NWByteStream: ByteStream, @unchecked Sendable {
    let connection: NWConnection
    let queue = DispatchQueue(label: "com.vocalstack.websocket")

    init(host: String, port: Int, tls: Bool) {
        let tcp = NWProtocolTCP.Options()
        tcp.noDelay = true
        let params = tls ? NWParameters(tls: NWProtocolTLS.Options(), tcp: tcp) : NWParameters(tls: nil, tcp: tcp)
        connection = NWConnection(host: NWEndpoint.Host(host), port: NWEndpoint.Port(rawValue: UInt16(port)) ?? 443, using: params)
    }

    func open() async throws {
        let once = Once()
        try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { (c: CheckedContinuation<Void, Error>) in
                connection.stateUpdateHandler = { state in
                    switch state {
                    case .ready:
                        if once.take() { c.resume() }
                    case .failed(let e), .waiting(let e):
                        if once.take() { c.resume(throwing: WSOpenError.failed("connect failed: \(e)", unanswered: true)) }
                    case .cancelled:
                        if once.take() { c.resume(throwing: CancellationError()) }
                    default:
                        break
                    }
                }
                connection.start(queue: queue)
            }
        } onCancel: {
            connection.cancel()
        }
    }

    func read() async throws -> Data? {
        try await withCheckedThrowingContinuation { (c: CheckedContinuation<Data?, Error>) in
            connection.receive(minimumIncompleteLength: 1, maximumLength: 1 << 16) { data, _, complete, error in
                if let data, !data.isEmpty {
                    c.resume(returning: data)
                } else if let error {
                    c.resume(throwing: error)
                } else if complete {
                    c.resume(returning: nil)
                } else {
                    c.resume(returning: Data())
                }
            }
        }
    }

    func write(_ data: Data) async throws {
        try await withCheckedThrowingContinuation { (c: CheckedContinuation<Void, Error>) in
            connection.send(
                content: data,
                completion: .contentProcessed { error in
                    if let error { c.resume(throwing: error) } else { c.resume() }
                })
        }
    }

    func writeAndForget(_ data: Data) {
        connection.send(content: data, completion: .idempotent)
    }

    func cancel() {
        connection.cancel()
    }
}

final class Once: @unchecked Sendable {
    private let lock = NSLock()
    private var done = false

    func take() -> Bool {
        lock.locked {
            if done { return false }
            done = true
            return true
        }
    }
}

func makeStream(host: String, port: Int, tls: Bool) throws -> ByteStream {
    NWByteStream(host: host, port: port, tls: tls)
}
#else
func makeStream(host: String, port: Int, tls: Bool) throws -> ByteStream {
    throw WSOpenError.failed("realtime sockets need Apple's Network framework on this platform", unanswered: false)
}
#endif

extension NSLock {
    func locked<T>(_ body: () throws -> T) rethrows -> T {
        lock()
        defer { unlock() }
        return try body()
    }
}
