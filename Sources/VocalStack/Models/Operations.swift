// Generated from contract.json by packages/contract/tools/gen/swift.mjs. Do not edit.

public struct BroadcastsListResponse: Codable, Hashable, Sendable {
    public var broadcasts: [Broadcast]
    public var nextCursor: String?

    public init(broadcasts: [Broadcast], nextCursor: String? = nil) {
        self.broadcasts = broadcasts
        self.nextCursor = nextCursor
    }

    enum CodingKeys: String, CodingKey {
        case broadcasts
        case nextCursor
    }
}

public struct BroadcastsListScriptsResponse: Codable, Hashable, Sendable {
    public var scripts: [Script]?

    public init(scripts: [Script]? = nil) {
        self.scripts = scripts
    }

    enum CodingKeys: String, CodingKey {
        case scripts
    }
}

public struct BroadcastsListShareLinksResponse: Codable, Hashable, Sendable {
    public var links: [ShareLink]
    public var nextCursor: String?

    public init(links: [ShareLink], nextCursor: String? = nil) {
        self.links = links
        self.nextCursor = nextCursor
    }

    enum CodingKeys: String, CodingKey {
        case links
        case nextCursor
    }
}

public struct ConnectTokenResponse: Codable, Hashable, Sendable {
    public var accessToken: String
    public var account: ConnectTokenResponseAccount
    public var keyId: String
    public var reach: ConnectTokenResponseReach
    public var scope: String
    public var tokenType: ConnectTokenResponseTokenType
    public var workspace: ConnectTokenResponseWorkspace

    public init(accessToken: String, account: ConnectTokenResponseAccount, keyId: String, reach: ConnectTokenResponseReach, scope: String, tokenType: ConnectTokenResponseTokenType, workspace: ConnectTokenResponseWorkspace) {
        self.accessToken = accessToken
        self.account = account
        self.keyId = keyId
        self.reach = reach
        self.scope = scope
        self.tokenType = tokenType
        self.workspace = workspace
    }

    enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case account
        case keyId = "key_id"
        case reach
        case scope
        case tokenType = "token_type"
        case workspace
    }
}

public struct MeGetResponse: Codable, Hashable, Sendable {
    public var apiKeyId: String?
    public var displayName: String
    public var email: String?
    public var lastLanguage: String?
    public var principalId: String
    public var principals: [String]
    public var reach: MeGetResponseReach
    public var scopes: [String]
    public var staff: Bool
    public var userId: String?
    public var workspace: MeGetResponseWorkspace

    public init(displayName: String, principalId: String, principals: [String], reach: MeGetResponseReach, scopes: [String], staff: Bool, workspace: MeGetResponseWorkspace, apiKeyId: String? = nil, email: String? = nil, lastLanguage: String? = nil, userId: String? = nil) {
        self.apiKeyId = apiKeyId
        self.displayName = displayName
        self.email = email
        self.lastLanguage = lastLanguage
        self.principalId = principalId
        self.principals = principals
        self.reach = reach
        self.scopes = scopes
        self.staff = staff
        self.userId = userId
        self.workspace = workspace
    }

    enum CodingKeys: String, CodingKey {
        case apiKeyId
        case displayName
        case email
        case lastLanguage
        case principalId
        case principals
        case reach
        case scopes
        case staff
        case userId
        case workspace
    }
}

public struct RtmpListKeysResponse: Codable, Hashable, Sendable {
    public var keys: [AppStreamKey]
    public var nextCursor: String?

    public init(keys: [AppStreamKey], nextCursor: String? = nil) {
        self.keys = keys
        self.nextCursor = nextCursor
    }

    enum CodingKeys: String, CodingKey {
        case keys
        case nextCursor
    }
}

public struct SpeakerInvitesSubmitResponse: Codable, Hashable, Sendable {
    public var ok: Bool

    public init(ok: Bool) {
        self.ok = ok
    }

    enum CodingKeys: String, CodingKey {
        case ok
    }
}

public struct SpeakersListResponse: Codable, Hashable, Sendable {
    public var nextCursor: String?
    public var speakers: [Speaker]

    public init(speakers: [Speaker], nextCursor: String? = nil) {
        self.nextCursor = nextCursor
        self.speakers = speakers
    }

    enum CodingKeys: String, CodingKey {
        case nextCursor
        case speakers
    }
}

public struct TranscriptionsApplyCorrectionsResponse: Codable, Hashable, Sendable {
    public var corrections: [Correction]?

    public init(corrections: [Correction]? = nil) {
        self.corrections = corrections
    }

    enum CodingKeys: String, CodingKey {
        case corrections
    }
}

public struct TranscriptionsListScriptsResponse: Codable, Hashable, Sendable {
    public var scripts: [Script]?

    public init(scripts: [Script]? = nil) {
        self.scripts = scripts
    }

    enum CodingKeys: String, CodingKey {
        case scripts
    }
}

public struct TranscriptionsListShareLinksResponse: Codable, Hashable, Sendable {
    public var links: [ShareLink]
    public var nextCursor: String?

    public init(links: [ShareLink], nextCursor: String? = nil) {
        self.links = links
        self.nextCursor = nextCursor
    }

    enum CodingKeys: String, CodingKey {
        case links
        case nextCursor
    }
}

public struct TranscriptionsMediaTokenResponse: Codable, Hashable, Sendable {
    public var expiresAt: String
    public var token: String

    public init(expiresAt: String, token: String) {
        self.expiresAt = expiresAt
        self.token = token
    }

    enum CodingKeys: String, CodingKey {
        case expiresAt
        case token
    }
}

public struct TranscriptionsRequestVoiceRequest: Codable, Hashable, Sendable {
    public var consent: Bool?
    public var langs: [String]
    public var near: Int?
    public var voices: TranscriptionsRequestVoiceRequestVoices?
    public var whenFinished: Bool?

    public init(langs: [String], consent: Bool? = nil, near: Int? = nil, voices: TranscriptionsRequestVoiceRequestVoices? = nil, whenFinished: Bool? = nil) {
        self.consent = consent
        self.langs = langs
        self.near = near
        self.voices = voices
        self.whenFinished = whenFinished
    }

    enum CodingKeys: String, CodingKey {
        case consent
        case langs
        case near
        case voices
        case whenFinished
    }
}

public struct TranscriptionsRetranscribeResponse: Codable, Hashable, Sendable {
    public var corrections: [Correction]?

    public init(corrections: [Correction]? = nil) {
        self.corrections = corrections
    }

    enum CodingKeys: String, CodingKey {
        case corrections
    }
}

public struct TranscriptionsTranslationResponse: Codable, Hashable, Sendable {
    public var lang: String
    public var translations: [String: String]

    public init(lang: String, translations: [String: String]) {
        self.lang = lang
        self.translations = translations
    }

    enum CodingKeys: String, CodingKey {
        case lang
        case translations
    }
}
