import Foundation

public struct VocalStackError: Error, Sendable, CustomStringConvertible, LocalizedError {
    public let code: String
    public let message: String
    public let retryable: Bool
    public let status: Int?
    public let details: JSONValue?
    public let headers: [String: String]
    public let body: JSONValue?
    public let requestId: String?

    var answered = false
    var unanswered = false
    var restart = false
    var restartTaken: Int?
    var askedRetryAfter: Double?

    public init(
        code: String,
        message: String,
        retryable: Bool = false,
        status: Int? = nil,
        details: JSONValue? = nil,
        headers: [String: String] = [:],
        body: JSONValue? = nil,
        requestId: String? = nil
    ) {
        self.code = code
        self.message = message
        self.retryable = retryable
        self.status = status
        self.details = details
        self.headers = Dictionary(headers.map { ($0.key.lowercased(), $0.value) }, uniquingKeysWith: { a, _ in a })
        self.body = body
        self.requestId = requestId
    }

    public var retryAfter: Double? {
        guard let v = headers["retry-after"]?.trimmingCharacters(in: .whitespaces), !v.isEmpty else { return nil }
        if let s = Double(v), s.isFinite { return s }
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone(identifier: "GMT")
        f.dateFormat = "EEE, dd MMM yyyy HH:mm:ss zzz"
        guard let at = f.date(from: v) else { return nil }
        return max(0, at.timeIntervalSinceNow)
    }

    public var description: String {
        "VocalStackError(code: \(code), message: \(message), retryable: \(retryable), status: \(status.map(String.init) ?? "nil"))"
    }

    public var errorDescription: String? { message }

    static func from(envelope body: JSONValue?, status: Int?, headers: [String: String] = [:]) -> VocalStackError {
        if let body, let code = body["code"]?.stringValue {
            let data = body["data"]
            let details = data?["details"]
            return VocalStackError(
                code: code,
                message: body["message"]?.stringValue ?? code,
                retryable: data?["retryable"]?.boolValue ?? false,
                status: status,
                details: details?.isNull == true ? nil : details,
                headers: headers,
                body: body,
                requestId: body["requestId"]?.stringValue ?? headers["x-request-id"]
            )
        }
        return VocalStackError(
            code: "internal",
            message: "unexpected error (status \(status.map(String.init) ?? "none"))",
            status: status,
            headers: headers,
            body: body
        )
    }

    static func from(oauth body: JSONValue?, status: Int?, headers: [String: String] = [:]) -> VocalStackError {
        if status == 400, let body, let error = body["error"]?.stringValue {
            return VocalStackError(
                code: error,
                message: body["error_description"]?.stringValue ?? error,
                status: status,
                headers: headers,
                body: body
            )
        }
        return from(envelope: body, status: status, headers: headers)
    }

    static func capacityExceeded(_ message: String) -> VocalStackError {
        VocalStackError(code: "capacity_exceeded", message: message, retryable: true)
    }

    static func engineLost(closeCode: Int? = nil) -> VocalStackError {
        let how = closeCode.map { " (close \($0))" } ?? ""
        return VocalStackError(
            code: "engine_lost",
            message: "The connection to the transcription engine closed before the realtime session finished\(how); open a new realtime session to continue.",
            retryable: true
        )
    }
}
