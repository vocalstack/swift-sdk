import Foundation
import XCTest

@testable import VocalStack

#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

struct Sent: Sendable {
    let method: String
    let url: URL
    let headers: [String: String]
    let body: Data
}

struct Reply: Sendable {
    var status: Int = 200
    var headers: [String: String] = ["content-type": "application/json"]
    var body: Data = Data()

    static func json(_ v: JSONValue, status: Int = 200, headers: [String: String] = [:]) -> Reply {
        var h = ["content-type": "application/json"]
        for (k, x) in headers { h[k] = x }
        return Reply(status: status, headers: h, body: try! JSONEncoder().encode(v))
    }
}

final class StubProtocol: URLProtocol, @unchecked Sendable {
    nonisolated(unsafe) static var replies: [Reply] = []
    nonisolated(unsafe) static var sent: [Sent] = []
    static let lock = NSLock()

    static func reset(_ replies: [Reply]) {
        lock.lock()
        self.replies = replies
        sent = []
        lock.unlock()
    }

    static var requests: [Sent] {
        lock.lock()
        defer { lock.unlock() }
        return sent
    }

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        var body = request.httpBody ?? Data()
        if body.isEmpty, let stream = request.httpBodyStream {
            stream.open()
            var buf = [UInt8](repeating: 0, count: 65536)
            while stream.hasBytesAvailable {
                let n = stream.read(&buf, maxLength: buf.count)
                if n <= 0 { break }
                body.append(buf, count: n)
            }
            stream.close()
        }
        var headers: [String: String] = [:]
        for (k, v) in request.allHTTPHeaderFields ?? [:] { headers[k.lowercased()] = v }
        StubProtocol.lock.lock()
        StubProtocol.sent.append(Sent(method: request.httpMethod ?? "GET", url: request.url!, headers: headers, body: body))
        let reply = StubProtocol.replies.isEmpty ? Reply(status: 500) : StubProtocol.replies.removeFirst()
        StubProtocol.lock.unlock()
        let response = HTTPURLResponse(url: request.url!, statusCode: reply.status, httpVersion: "HTTP/1.1", headerFields: reply.headers)!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: reply.body)
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}

func stubbed(_ replies: [Reply], apiKey: String? = "vs_key_test", deviceId: String? = nil, maxRetries: Int = 2) -> VocalStack {
    StubProtocol.reset(replies)
    let config = URLSessionConfiguration.ephemeral
    config.protocolClasses = [StubProtocol.self]
    return VocalStack(baseURL: "https://api.test", apiKey: apiKey, deviceId: deviceId, maxRetries: maxRetries, configuration: config)
}

func query(_ url: URL) -> [String: String] {
    var out: [String: String] = [:]
    for item in URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? [] { out[item.name] = item.value ?? "" }
    return out
}
