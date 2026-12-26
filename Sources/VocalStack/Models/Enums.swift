// Generated from contract.json by packages/contract/tools/gen/swift.mjs. Do not edit.

public struct Access: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let `public`: Access = "public"
    public static let `private`: Access = "private"
}

public struct AudioEncoding: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let pcmF32le: AudioEncoding = "pcm_f32le"
    public static let opus: AudioEncoding = "opus"
}

public struct AudioSourceState: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let ready: AudioSourceState = "ready"
    public static let error: AudioSourceState = "error"
}

public struct BackgroundSound: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let keep: BackgroundSound = "keep"
    public static let remove: BackgroundSound = "remove"
}

public struct BlockedState: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let underReview: BlockedState = "under_review"
    public static let removed: BlockedState = "removed"
}

public struct Capture: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let pick: Capture = "pick"
    public static let type: Capture = "type"
    public static let external: Capture = "external"
}

public struct ClientApp: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let macApp: ClientApp = "mac_app"
}

public struct ClientKind: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let dashboard: ClientKind = "dashboard"
    public static let chromeExtension: ClientKind = "chrome_extension"
    public static let macApp: ClientKind = "mac_app"
    public static let obsPlugin: ClientKind = "obs_plugin"
    public static let sdk: ClientKind = "sdk"
    public static let other: ClientKind = "other"
}

public struct ConnectTokenResponseReach: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let own: ConnectTokenResponseReach = "own"
    public static let account: ConnectTokenResponseReach = "account"
}

public struct ConnectTokenResponseTokenType: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let apiKey: ConnectTokenResponseTokenType = "api_key"
    public static let bearer: ConnectTokenResponseTokenType = "Bearer"
}

public struct Consent: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let pending: Consent = "pending"
    public static let granted: Consent = "granted"
    public static let refused: Consent = "refused"
}

public struct CreateTagColor: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let coral: CreateTagColor = "coral"
    public static let amber: CreateTagColor = "amber"
    public static let lime: CreateTagColor = "lime"
    public static let green: CreateTagColor = "green"
    public static let teal: CreateTagColor = "teal"
    public static let blue: CreateTagColor = "blue"
    public static let violet: CreateTagColor = "violet"
    public static let pink: CreateTagColor = "pink"
}

public struct DoneReason: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let eof: DoneReason = "eof"
    public static let maxDuration: DoneReason = "max_duration"
    public static let cancelled: DoneReason = "cancelled"
    public static let maxSilence: DoneReason = "max_silence"
}

public struct ErrorCode: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let invalidAudio: ErrorCode = "invalid_audio"
    public static let invalidOptions: ErrorCode = "invalid_options"
    public static let invalidToken: ErrorCode = "invalid_token"
    public static let capacityExceeded: ErrorCode = "capacity_exceeded"
    public static let slowConsumer: ErrorCode = "slow_consumer"
    public static let engineUnavailable: ErrorCode = "engine_unavailable"
    public static let `internal`: ErrorCode = "internal"
    public static let sessionExpired: ErrorCode = "session_expired"
    public static let engineLost: ErrorCode = "engine_lost"
    public static let forbidden: ErrorCode = "forbidden"
    public static let broadcastArchived: ErrorCode = "broadcast_archived"
    public static let notFound: ErrorCode = "not_found"
    public static let conflict: ErrorCode = "conflict"
    public static let invalidState: ErrorCode = "invalid_state"
    public static let passwordRequired: ErrorCode = "password_required"
    public static let rateLimited: ErrorCode = "rate_limited"
    public static let previewPending: ErrorCode = "preview_pending"
    public static let languageUnavailable: ErrorCode = "language_unavailable"
    public static let suspended: ErrorCode = "suspended"
    public static let keyExpired: ErrorCode = "key_expired"
    public static let keyRevoked: ErrorCode = "key_revoked"
    public static let keyFromBrowser: ErrorCode = "key_from_browser"
    public static let insufficientCredit: ErrorCode = "insufficient_credit"
    public static let usageCapReached: ErrorCode = "usage_cap_reached"
    public static let paymentMethodRequired: ErrorCode = "payment_method_required"
    public static let termsAcceptanceRequired: ErrorCode = "terms_acceptance_required"
    public static let paymentMethodInUse: ErrorCode = "payment_method_in_use"
    public static let billingDetailsRequired: ErrorCode = "billing_details_required"
    public static let promoCodeInvalid: ErrorCode = "promo_code_invalid"
    public static let autoTopUpOff: ErrorCode = "auto_top_up_off"
    public static let rangeTooLong: ErrorCode = "range_too_long"
    public static let quotaExceeded: ErrorCode = "quota_exceeded"
    public static let idempotencyKeyReused: ErrorCode = "idempotency_key_reused"
    public static let methodNotAllowed: ErrorCode = "method_not_allowed"
    public static let payloadTooLarge: ErrorCode = "payload_too_large"
    public static let unsupportedMediaType: ErrorCode = "unsupported_media_type"
    public static let invalidBody: ErrorCode = "invalid_body"
    public static let timeout: ErrorCode = "timeout"
    public static let languageLimitReached: ErrorCode = "language_limit_reached"
    public static let translationPending: ErrorCode = "translation_pending"
    public static let unavailable: ErrorCode = "unavailable"
}

public struct ExportFormat: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let json: ExportFormat = "json"
    public static let srt: ExportFormat = "srt"
    public static let vtt: ExportFormat = "vtt"
    public static let txt: ExportFormat = "txt"
    public static let md: ExportFormat = "md"
    public static let xlsx: ExportFormat = "xlsx"
    public static let pdf: ExportFormat = "pdf"
}

public struct ExportTimestamps: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let off: ExportTimestamps = "off"
    public static let paragraph: ExportTimestamps = "paragraph"
    public static let line: ExportTimestamps = "line"
}

public struct FieldType: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let text: FieldType = "text"
    public static let longText: FieldType = "long_text"
    public static let number: FieldType = "number"
    public static let boolean: FieldType = "boolean"
    public static let date: FieldType = "date"
    public static let datetime: FieldType = "datetime"
    public static let link: FieldType = "link"
    public static let choice: FieldType = "choice"
    public static let multiChoice: FieldType = "multi_choice"
}

public struct FileUploadState: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let uploading: FileUploadState = "uploading"
    public static let complete: FileUploadState = "complete"
}

public struct FixKind: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let `extension`: FixKind = "extension"
    public static let scheme: FixKind = "scheme"
    public static let pageStream: FixKind = "page_stream"
}

public struct HealthStatus: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let ok: HealthStatus = "ok"
}

public struct IngestState: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let connecting: IngestState = "connecting"
    public static let streaming: IngestState = "streaming"
    public static let reconnecting: IngestState = "reconnecting"
    public static let stopped: IngestState = "stopped"
    public static let failed: IngestState = "failed"
}

public struct InputKind: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let live: InputKind = "live"
    public static let file: InputKind = "file"
    public static let url: InputKind = "url"
    public static let stream: InputKind = "stream"
}

public struct InviteState: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let pending: InviteState = "pending"
    public static let expired: InviteState = "expired"
}

public struct JobState: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let queued: JobState = "queued"
    public static let fetching: JobState = "fetching"
    public static let transcribing: JobState = "transcribing"
    public static let done: JobState = "done"
    public static let failed: JobState = "failed"
    public static let cropping: JobState = "cropping"
    public static let stopped: JobState = "stopped"
}

public struct LanguageStatusState: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let matches: LanguageStatusState = "matches"
    public static let mismatch: LanguageStatusState = "mismatch"
    public static let unknown: LanguageStatusState = "unknown"
    public static let changeUnsupported: LanguageStatusState = "change_unsupported"
}

public struct LatencyMode: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let auto: LatencyMode = "auto"
    public static let fast: LatencyMode = "fast"
    public static let accuracy: LatencyMode = "accuracy"
}

public struct Lifecycle: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let active: Lifecycle = "active"
    public static let archived: Lifecycle = "archived"
    public static let purged: Lifecycle = "purged"
}

public struct LinkKind: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let live: LinkKind = "live"
    public static let file: LinkKind = "file"
    public static let unknown: LinkKind = "unknown"
}

public struct LoadingStage: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let download: LoadingStage = "download"
    public static let model: LoadingStage = "model"
}

public struct MeGetResponseReach: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let own: MeGetResponseReach = "own"
    public static let account: MeGetResponseReach = "account"
}

public struct MetadataWriter: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let capture: MetadataWriter = "capture"
    public static let api: MetadataWriter = "api"
    public static let dashboard: MetadataWriter = "dashboard"
}

public struct NotVoicedReason: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let rewrite: NotVoicedReason = "rewrite"
}

public struct NotionPageMode: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let child: NotionPageMode = "child"
    public static let append: NotionPageMode = "append"
}

public struct ProbeReason: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let webPage: ProbeReason = "web_page"
    public static let siteNotFetched: ProbeReason = "site_not_fetched"
    public static let meeting: ProbeReason = "meeting"
    public static let notFound: ProbeReason = "not_found"
    public static let unreachable: ProbeReason = "unreachable"
    public static let forbidden: ProbeReason = "forbidden"
    public static let notMedia: ProbeReason = "not_media"
    public static let copyProtected: ProbeReason = "copy_protected"
    public static let tooLong: ProbeReason = "too_long"
    public static let empty: ProbeReason = "empty"
    public static let unknown: ProbeReason = "unknown"
}

public struct PullState: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let connecting: PullState = "connecting"
    public static let streaming: PullState = "streaming"
    public static let reconnecting: PullState = "reconnecting"
    public static let failed: PullState = "failed"
}

public struct QueueReason: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let concurrency: QueueReason = "concurrency"
}

public struct RecordingState: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let pending: RecordingState = "pending"
    public static let live: RecordingState = "live"
    public static let paused: RecordingState = "paused"
    public static let processing: RecordingState = "processing"
    public static let ended: RecordingState = "ended"
    public static let finalized: RecordingState = "finalized"
}

public struct SampleWarning: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let overlaps: SampleWarning = "overlaps"
    public static let noisy: SampleWarning = "noisy"
    public static let weakVoice: SampleWarning = "weak_voice"
    public static let unclear: SampleWarning = "unclear"
    public static let cutOff: SampleWarning = "cut_off"
}

public struct SegmentDecoder: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let fast: SegmentDecoder = "fast"
    public static let accuracy: SegmentDecoder = "accuracy"
}

public struct SentenceStatus: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let `open`: SentenceStatus = "open"
    public static let closed: SentenceStatus = "closed"
    public static let dropped: SentenceStatus = "dropped"
}

public struct ServiceLevel: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let operational: ServiceLevel = "operational"
    public static let degraded: ServiceLevel = "degraded"
    public static let outage: ServiceLevel = "outage"
    public static let unknown: ServiceLevel = "unknown"
}

public struct SourceKind: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let file: SourceKind = "file"
    public static let url: SourceKind = "url"
}

public struct SourceProblem: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let notFound: SourceProblem = "not_found"
    public static let refused: SourceProblem = "refused"
    public static let serverError: SourceProblem = "server_error"
    public static let unknownHost: SourceProblem = "unknown_host"
    public static let unreachable: SourceProblem = "unreachable"
    public static let privateAddress: SourceProblem = "private_address"
    public static let timeout: SourceProblem = "timeout"
    public static let webPage: SourceProblem = "web_page"
    public static let badPlaylist: SourceProblem = "bad_playlist"
    public static let notAudio: SourceProblem = "not_audio"
    public static let unsupported: SourceProblem = "unsupported"
    public static let youtubeUpcoming: SourceProblem = "youtube_upcoming"
    public static let youtubeNotLive: SourceProblem = "youtube_not_live"
    public static let youtubeUnavailable: SourceProblem = "youtube_unavailable"
    public static let youtubeBusy: SourceProblem = "youtube_busy"
}

public struct SpeakerLabels: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let auto: SpeakerLabels = "auto"
    public static let on: SpeakerLabels = "on"
    public static let off: SpeakerLabels = "off"
}

public struct SupportAuthor: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let customer: SupportAuthor = "customer"
    public static let support: SupportAuthor = "support"
}

public struct SupportTicketStatus: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let `open`: SupportTicketStatus = "open"
    public static let waiting: SupportTicketStatus = "waiting"
    public static let closed: SupportTicketStatus = "closed"
}

public struct TagColor: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let coral: TagColor = "coral"
    public static let amber: TagColor = "amber"
    public static let lime: TagColor = "lime"
    public static let green: TagColor = "green"
    public static let teal: TagColor = "teal"
    public static let blue: TagColor = "blue"
    public static let violet: TagColor = "violet"
    public static let pink: TagColor = "pink"
}

public struct TagRefColor: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let coral: TagRefColor = "coral"
    public static let amber: TagRefColor = "amber"
    public static let lime: TagRefColor = "lime"
    public static let green: TagRefColor = "green"
    public static let teal: TagRefColor = "teal"
    public static let blue: TagRefColor = "blue"
    public static let violet: TagRefColor = "violet"
    public static let pink: TagRefColor = "pink"
}

public struct TranscriptionOrigin: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let dashboard: TranscriptionOrigin = "dashboard"
    public static let api: TranscriptionOrigin = "api"
    public static let `extension`: TranscriptionOrigin = "extension"
    public static let desktopApp: TranscriptionOrigin = "desktop_app"
    public static let iosApp: TranscriptionOrigin = "ios_app"
    public static let androidApp: TranscriptionOrigin = "android_app"
    public static let obs: TranscriptionOrigin = "obs"
    public static let wordpress: TranscriptionOrigin = "wordpress"
    public static let payload: TranscriptionOrigin = "payload"
    public static let strapi: TranscriptionOrigin = "strapi"
    public static let sanity: TranscriptionOrigin = "sanity"
    public static let contentful: TranscriptionOrigin = "contentful"
    public static let wix: TranscriptionOrigin = "wix"
    public static let zapier: TranscriptionOrigin = "zapier"
    public static let n8n: TranscriptionOrigin = "n8n"
    public static let ifttt: TranscriptionOrigin = "ifttt"
    public static let activepieces: TranscriptionOrigin = "activepieces"
    public static let ottokit: TranscriptionOrigin = "ottokit"
    public static let pipedream: TranscriptionOrigin = "pipedream"
    public static let davinciResolve: TranscriptionOrigin = "davinci_resolve"
    public static let aiSdk: TranscriptionOrigin = "ai_sdk"
    public static let mcp: TranscriptionOrigin = "mcp"
    public static let broadcast: TranscriptionOrigin = "broadcast"
    public static let unknown: TranscriptionOrigin = "unknown"
}

public struct TranscriptionState: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let idle: TranscriptionState = "idle"
    public static let pending: TranscriptionState = "pending"
    public static let live: TranscriptionState = "live"
    public static let paused: TranscriptionState = "paused"
    public static let processing: TranscriptionState = "processing"
    public static let ended: TranscriptionState = "ended"
    public static let finalized: TranscriptionState = "finalized"
}

public struct TranscriptionsRequestVoiceRequestVoices: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let cloned: TranscriptionsRequestVoiceRequestVoices = "cloned"
    public static let synthetic: TranscriptionsRequestVoiceRequestVoices = "synthetic"
}

public struct TranslationTiming: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let phrase: TranslationTiming = "phrase"
    public static let sentence: TranslationTiming = "sentence"
}

public struct UpdateTagColor: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let coral: UpdateTagColor = "coral"
    public static let amber: UpdateTagColor = "amber"
    public static let lime: UpdateTagColor = "lime"
    public static let green: UpdateTagColor = "green"
    public static let teal: UpdateTagColor = "teal"
    public static let blue: UpdateTagColor = "blue"
    public static let violet: UpdateTagColor = "violet"
    public static let pink: UpdateTagColor = "pink"
}

public struct VoiceStatusState: OpenEnum {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let preparing: VoiceStatusState = "preparing"
    public static let unavailable: VoiceStatusState = "unavailable"
    public static let done: VoiceStatusState = "done"
}
