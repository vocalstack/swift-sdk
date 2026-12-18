import Foundation

public enum FileSource: Sendable, Hashable {
    case file(URL)
    case data(Data)

    public static func path(_ path: String) -> FileSource { .file(URL(fileURLWithPath: path)) }

    func read(fileName: String?, defaultName: String) throws -> (String, Data) {
        switch self {
        case .data(let d):
            return (fileName ?? defaultName, d)
        case .file(let url):
            return (fileName ?? url.lastPathComponent, try Data(contentsOf: url))
        }
    }
}

public struct ListenerAccess: Sendable, Hashable {
    public var listenerToken: String?
    public var shareCode: String?

    public init(listenerToken: String? = nil, shareCode: String? = nil) {
        self.listenerToken = listenerToken
        self.shareCode = shareCode
    }
}

func listenerPairs(_ listenerToken: String?, _ shareCode: String?) -> [(String, QueryValue?)] {
    [("listenerToken", listenerToken), ("shareCode", shareCode)]
}

public struct TranscriptionFilters: Sendable, Hashable {
    public var q: String?
    public var site: String?
    public var language: String?
    public var kind: String?
    public var origin: String?
    public var tag: String?
    public var broadcast: String?
    public var createdAfter: String?
    public var createdBefore: String?
    public var shared: Bool?
    public var metadata: [String: String]

    public init(
        q: String? = nil,
        site: String? = nil,
        language: String? = nil,
        kind: String? = nil,
        origin: String? = nil,
        tag: String? = nil,
        broadcast: String? = nil,
        createdAfter: String? = nil,
        createdBefore: String? = nil,
        shared: Bool? = nil,
        metadata: [String: String] = [:]
    ) {
        self.q = q
        self.site = site
        self.language = language
        self.kind = kind
        self.origin = origin
        self.tag = tag
        self.broadcast = broadcast
        self.createdAfter = createdAfter
        self.createdBefore = createdBefore
        self.shared = shared
        self.metadata = metadata
    }

    public static func date(_ date: Date) -> String {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime]
        return f.string(from: date)
    }

    func apply(to query: inout Query, includeQ: Bool = true, includeBroadcast: Bool = true) {
        if includeQ { query.add("q", q) }
        query.add("site", site)
        query.add("language", language)
        query.add("kind", kind)
        query.add("origin", origin)
        query.add("tag", tag)
        if includeBroadcast { query.add("broadcast", broadcast) }
        query.add("createdAfter", createdAfter)
        query.add("createdBefore", createdBefore)
        query.add("shared", shared)
        for k in metadata.keys.sorted() { query.add("metadata[\(k)]", metadata[k]) }
    }
}

func allPages(_ key: String, _ page: (String?) async throws -> JSONValue?) async throws -> [JSONValue] {
    var out: [JSONValue] = []
    var cursor: String?
    while true {
        let data = try await page(cursor)
        out.append(contentsOf: data?[key]?.arrayValue ?? [])
        cursor = data?["nextCursor"]?.stringValue
        if (cursor ?? "").isEmpty { return out }
    }
}

func decodeAll<T: Decodable>(_ type: T.Type, _ items: [JSONValue]) throws -> [T] {
    try items.map { try decodeValue(T.self, $0) }
}

func decodeValue<T: Decodable>(_ type: T.Type, _ value: JSONValue?) throws -> T {
    do {
        return try (value ?? .null).decode(as: T.self)
    } catch {
        throw VocalStackError(code: "internal", message: "the API answered with a body this SDK could not read: \(error)")
    }
}

public class ResourceGroup: @unchecked Sendable {
    let t: Transport

    init(_ t: Transport) {
        self.t = t
    }
}
