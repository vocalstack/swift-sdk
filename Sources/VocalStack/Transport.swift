import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

public let defaultBaseURL = "https://api.vocalstack.com"

public typealias TokenProvider = @Sendable () async throws -> String?

struct Query: Sendable {
    var items: [(String, String)] = []

    init() {}

    init(_ pairs: [(String, QueryValue?)]) {
        for (k, v) in pairs { add(k, v) }
    }

    mutating func add(_ name: String, _ value: QueryValue?) {
        guard let value, let s = value.queryString, !s.isEmpty else { return }
        items.append((name, s))
    }

    var encoded: String {
        items.map { "\(percentEncode($0.0))=\(percentEncode($0.1))" }.joined(separator: "&")
    }
}

protocol QueryValue {
    var queryString: String? { get }
}

extension String: QueryValue {
    var queryString: String? { self }
}

extension Int: QueryValue {
    var queryString: String? { String(self) }
}

extension Double: QueryValue {
    var queryString: String? { formatNumber(self) }
}

extension Bool: QueryValue {
    var queryString: String? { self ? "true" : "false" }
}

extension Date: QueryValue {
    var queryString: String? {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime]
        return f.string(from: self)
    }
}

func formatNumber(_ d: Double) -> String {
    if d.rounded() == d, abs(d) < 1e15 { return String(Int64(d)) }
    return String(d)
}

private let unreserved: CharacterSet = {
    var s = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-._~")
    s.remove(charactersIn: "")
    return s
}()

func percentEncode(_ s: String) -> String {
    s.addingPercentEncoding(withAllowedCharacters: unreserved) ?? s
}

func seg(_ s: String) -> String { percentEncode(s) }

func seg(_ i: Int) -> String { String(i) }

enum RequestBody {
    case none
    case json(Data)
    case form([(String, String)])
    case multipart(Multipart)
}

struct Multipart {
    struct Part {
        var name: String
        var fileName: String?
        var contentType: String?
        var data: Data
    }

    var parts: [Part] = []
    let boundary = "vocalstack-\(UUID().uuidString)"

    var body: Data {
        var out = Data()
        for p in parts {
            out.append("--\(boundary)\r\n".data(using: .utf8)!)
            var disposition = "Content-Disposition: form-data; name=\"\(p.name)\""
            if let f = p.fileName { disposition += "; filename=\"\(f.replacingOccurrences(of: "\"", with: "%22"))\"" }
            out.append("\(disposition)\r\n".data(using: .utf8)!)
            if let t = p.contentType { out.append("Content-Type: \(t)\r\n".data(using: .utf8)!) }
            out.append("\r\n".data(using: .utf8)!)
            out.append(p.data)
            out.append("\r\n".data(using: .utf8)!)
        }
        out.append("--\(boundary)--\r\n".data(using: .utf8)!)
        return out
    }
}

final class RedirectRefuser: NSObject, URLSessionTaskDelegate, @unchecked Sendable {
    func urlSession(
        _ session: URLSession,
        task: URLSessionTask,
        willPerformHTTPRedirection response: HTTPURLResponse,
        newRequest request: URLRequest,
        completionHandler: @escaping (URLRequest?) -> Void
    ) {
        completionHandler(nil)
    }
}

let unavailableWaitS = 2.0

func retries(status: Int, code: String, method: String, idempotencyKey: String?) -> Bool {
    if status == 429 { return true }
    guard status == 503, code == "unavailable" else { return false }
    return ["GET", "HEAD", "DELETE"].contains(method.uppercased()) || !(idempotencyKey ?? "").isEmpty
}

struct HTTPResult: Sendable {
    let data: Data
    let status: Int
    let headers: [String: String]

    var location: String? { headers["location"] }
    var contentType: String? { headers["content-type"] }
}

final class Transport: Sendable {
    let baseURL: String
    let apiKey: String?
    let token: TokenProvider?
    let actingPrincipal: String?
    let deviceId: String?
    let maxRetries: Int
    let readyDeadline: Double
    let session: URLSession

    init(
        baseURL: String?,
        apiKey: String?,
        token: TokenProvider?,
        actingPrincipal: String?,
        deviceId: String?,
        maxRetries: Int,
        timeout: Double,
        readyDeadline: Double,
        configuration: URLSessionConfiguration
    ) {
        var b = baseURL ?? defaultBaseURL
        while b.hasSuffix("/") { b.removeLast() }
        self.baseURL = b
        self.apiKey = apiKey
        self.token = token
        self.actingPrincipal = actingPrincipal
        self.deviceId = deviceId
        self.maxRetries = maxRetries
        self.readyDeadline = readyDeadline
        let config = configuration.copy() as! URLSessionConfiguration
        config.timeoutIntervalForRequest = timeout
        self.session = URLSession(configuration: config, delegate: RedirectRefuser(), delegateQueue: nil)
    }

    deinit {
        session.finishTasksAndInvalidate()
    }

    func bearer() async throws -> String? {
        if let apiKey, !apiKey.isEmpty { return apiKey }
        guard let token else { return nil }
        let t = try await token()
        return (t ?? "").isEmpty ? nil : t
    }

    func authHeaders() async throws -> [String: String] {
        guard let key = try await bearer() else { return [:] }
        return ["Authorization": "Bearer \(key)"]
    }

    func url(_ path: String, _ query: Query = Query()) -> String {
        let q = query.encoded
        return baseURL + path + (q.isEmpty ? "" : "?\(q)")
    }

    func wsURL(_ path: String, _ query: Query = Query()) -> String {
        var base = baseURL
        if base.hasPrefix("http") { base = "ws" + base.dropFirst(4) }
        let q = query.encoded
        return base + path + (q.isEmpty ? "" : "?\(q)")
    }

    func raw(
        _ method: String,
        _ path: String,
        query: Query = Query(),
        body: RequestBody = .none,
        accept: String = "application/json",
        idempotencyKey: String? = nil,
        anonymous: Bool = false,
        noRetry: Bool = false,
        oauthErrors: Bool = false
    ) async throws -> HTTPResult {
        guard let url = URL(string: url(path, query)) else {
            throw VocalStackError(code: "invalid_options", message: "not a URL: \(baseURL + path)")
        }
        var req = URLRequest(url: url)
        req.httpMethod = method
        req.setValue(accept, forHTTPHeaderField: "Accept")
        if !anonymous, let key = try await bearer() { req.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization") }
        if let a = actingPrincipal, !a.isEmpty { req.setValue(a, forHTTPHeaderField: "X-Acting-Principal") }
        if let d = deviceId, !d.isEmpty { req.setValue(d, forHTTPHeaderField: "X-Device-Id") }
        if let k = idempotencyKey, !k.isEmpty { req.setValue(k, forHTTPHeaderField: "Idempotency-Key") }
        switch body {
        case .none:
            break
        case .json(let data):
            req.setValue("application/json", forHTTPHeaderField: "Content-Type")
            req.httpBody = data
        case .form(let pairs):
            req.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
            req.httpBody = pairs.map { "\(percentEncode($0.0))=\(percentEncode($0.1))" }.joined(separator: "&").data(using: .utf8)
        case .multipart(let m):
            req.setValue("multipart/form-data; boundary=\(m.boundary)", forHTTPHeaderField: "Content-Type")
            req.httpBody = m.body
        }
        var attempt = 0
        while true {
            let result = try await send(req)
            if result.status < 400 { return result }
            let parsed = try? JSONCoding.decoder.decode(JSONValue.self, from: result.data)
            let err = oauthErrors
                ? VocalStackError.from(oauth: parsed, status: result.status, headers: result.headers)
                : VocalStackError.from(envelope: parsed, status: result.status, headers: result.headers)
            if !noRetry, retries(status: result.status, code: err.code, method: method, idempotencyKey: idempotencyKey), attempt < maxRetries {
                var wait = err.retryAfter
                if wait == nil, err.code == "unavailable" { wait = unavailableWaitS }
                if let wait, wait <= 60 {
                    attempt += 1
                    try await Task.sleep(nanoseconds: UInt64(wait * 1_000_000_000))
                    continue
                }
            }
            throw err
        }
    }

    func send(_ req: URLRequest) async throws -> HTTPResult {
        do {
            let (data, response) = try await session.data(for: req)
            guard let http = response as? HTTPURLResponse else {
                throw VocalStackError(code: "internal", message: "the API answered with something that is not HTTP")
            }
            var headers: [String: String] = [:]
            for (k, v) in http.allHeaderFields {
                if let k = k as? String, let v = v as? String { headers[k.lowercased()] = v }
            }
            return HTTPResult(data: data, status: http.statusCode, headers: headers)
        } catch let e as VocalStackError {
            throw e
        } catch let e as URLError where e.code == .cancelled {
            throw CancellationError()
        } catch is CancellationError {
            throw CancellationError()
        } catch {
            if Task.isCancelled { throw CancellationError() }
            throw VocalStackError(code: "unavailable", message: "could not reach the VocalStack API: \(error.localizedDescription)", retryable: true)
        }
    }

    func json(
        _ method: String,
        _ path: String,
        query: Query = Query(),
        body: RequestBody = .none,
        idempotencyKey: String? = nil,
        anonymous: Bool = false,
        noRetry: Bool = false,
        oauthErrors: Bool = false
    ) async throws -> JSONValue? {
        let r = try await raw(
            method, path, query: query, body: body, idempotencyKey: idempotencyKey, anonymous: anonymous, noRetry: noRetry,
            oauthErrors: oauthErrors)
        if (300..<400).contains(r.status) { return .object(["location": r.location.map(JSONValue.string) ?? .null]) }
        if r.data.isEmpty { return nil }
        do {
            return try JSONCoding.decoder.decode(JSONValue.self, from: r.data)
        } catch {
            throw VocalStackError(code: "internal", message: "the API answered with a body that is not JSON", status: r.status, headers: r.headers)
        }
    }

    func call<T: Decodable>(
        _ type: T.Type,
        _ method: String,
        _ path: String,
        query: Query = Query(),
        body: RequestBody = .none,
        idempotencyKey: String? = nil,
        anonymous: Bool = false,
        noRetry: Bool = false,
        oauthErrors: Bool = false
    ) async throws -> T {
        let r = try await raw(
            method, path, query: query, body: body, idempotencyKey: idempotencyKey, anonymous: anonymous, noRetry: noRetry,
            oauthErrors: oauthErrors)
        return try decodeBody(T.self, r)
    }

    func void(
        _ method: String,
        _ path: String,
        query: Query = Query(),
        body: RequestBody = .none,
        idempotencyKey: String? = nil,
        anonymous: Bool = false,
        noRetry: Bool = false
    ) async throws {
        _ = try await raw(method, path, query: query, body: body, idempotencyKey: idempotencyKey, anonymous: anonymous, noRetry: noRetry)
    }

    func bytes(_ path: String, query: Query = Query(), anonymous: Bool = false) async throws -> Data {
        try await raw("GET", path, query: query, accept: "*/*", anonymous: anonymous).data
    }
}

func decodeBody<T: Decodable>(_ type: T.Type, _ r: HTTPResult) throws -> T {
    do {
        let data = r.data.isEmpty ? Data("null".utf8) : r.data
        return try JSONCoding.decoder.decode(T.self, from: data)
    } catch {
        throw VocalStackError(
            code: "internal", message: "the API answered with a body this SDK could not read: \(error)", status: r.status, headers: r.headers)
    }
}

func jsonBody<T: Encodable>(_ value: T) throws -> RequestBody {
    .json(try JSONCoding.encoder.encode(value))
}
