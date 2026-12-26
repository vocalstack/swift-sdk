// Generated from contract.json by packages/contract/tools/gen/swift.mjs. Do not edit.

public struct AccountClosing: Codable, Hashable, Sendable {
    public var at: String
    public var unspentPaidCreditRefunded: Bool

    public init(at: String, unspentPaidCreditRefunded: Bool) {
        self.at = at
        self.unspentPaidCreditRefunded = unspentPaidCreditRefunded
    }

    enum CodingKeys: String, CodingKey {
        case at
        case unspentPaidCreditRefunded
    }
}

public struct ActionItem: Codable, Hashable, Sendable {
    public var due: String?
    public var what: String
    public var who: String?

    public init(what: String, due: String? = nil, who: String? = nil) {
        self.due = due
        self.what = what
        self.who = who
    }

    enum CodingKeys: String, CodingKey {
        case due
        case what
        case who
    }
}

public struct Actor: Codable, Hashable, Sendable {
    public var apiKeyId: String?
    public var displayName: String?
    public var userId: String?

    public init(apiKeyId: String? = nil, displayName: String? = nil, userId: String? = nil) {
        self.apiKeyId = apiKeyId
        self.displayName = displayName
        self.userId = userId
    }

    enum CodingKeys: String, CodingKey {
        case apiKeyId
        case displayName
        case userId
    }
}

public struct Allowance: Codable, Hashable, Sendable {
    public var limit: Int?
    public var remaining: Int?
    public var resetsAt: String?

    public init(limit: Int? = nil, remaining: Int? = nil, resetsAt: String? = nil) {
        self.limit = limit
        self.remaining = remaining
        self.resetsAt = resetsAt
    }

    enum CodingKeys: String, CodingKey {
        case limit
        case remaining
        case resetsAt
    }
}

public struct AmendTail: Codable, Hashable, Sendable {
    public var replaced: Int
    public var words: [Word]

    public init(replaced: Int, words: [Word]) {
        self.replaced = replaced
        self.words = words
    }

    enum CodingKeys: String, CodingKey {
        case replaced
        case words
    }
}

public struct ApiErrorBody: Codable, Hashable, Sendable {
    public var code: ErrorCode
    public var data: ErrorData
    public var defined: Bool
    public var message: String
    public var requestId: String?
    public var status: Int

    public init(code: ErrorCode, data: ErrorData, defined: Bool, message: String, status: Int, requestId: String? = nil) {
        self.code = code
        self.data = data
        self.defined = defined
        self.message = message
        self.requestId = requestId
        self.status = status
    }

    enum CodingKeys: String, CodingKey {
        case code
        case data
        case defined
        case message
        case requestId
        case status
    }
}

public struct AppStreamKey: Codable, Hashable, Sendable {
    public var audio: String?
    public var createdAt: String
    public var id: String
    public var live: Bool
    public var maskedStreamKey: String
    public var name: String

    public init(createdAt: String, id: String, live: Bool, maskedStreamKey: String, name: String, audio: String? = nil) {
        self.audio = audio
        self.createdAt = createdAt
        self.id = id
        self.live = live
        self.maskedStreamKey = maskedStreamKey
        self.name = name
    }

    enum CodingKeys: String, CodingKey {
        case audio
        case createdAt
        case id
        case live
        case maskedStreamKey
        case name
    }
}

public struct AppearanceSamples: Codable, Hashable, Sendable {
    public var appearance: Int
    public var chosenS: Double
    public var chosenSpeechS: Double
    public var picked: PickedSamples?
    public var samples: [SampleCandidate]
    public var transcriptionId: String

    public init(appearance: Int, chosenS: Double, chosenSpeechS: Double, samples: [SampleCandidate], transcriptionId: String, picked: PickedSamples? = nil) {
        self.appearance = appearance
        self.chosenS = chosenS
        self.chosenSpeechS = chosenSpeechS
        self.picked = picked
        self.samples = samples
        self.transcriptionId = transcriptionId
    }

    enum CodingKeys: String, CodingKey {
        case appearance
        case chosenS
        case chosenSpeechS
        case picked
        case samples
        case transcriptionId
    }
}

public struct AppearanceView: Codable, Hashable, Sendable {
    public var gender: String?
    public var genderConfidence: Double?
    public var identified: Bool?
    public var identifiedConfidence: Double?
    public var name: String
    public var number: Int?
    public var returning: Bool?
    public var speaker: Int
    public var speakerColor: String?
    public var speakerId: String?
    public var speechS: Double?
    public var voice: CloneRef?

    public init(name: String, speaker: Int, gender: String? = nil, genderConfidence: Double? = nil, identified: Bool? = nil, identifiedConfidence: Double? = nil, number: Int? = nil, returning: Bool? = nil, speakerColor: String? = nil, speakerId: String? = nil, speechS: Double? = nil, voice: CloneRef? = nil) {
        self.gender = gender
        self.genderConfidence = genderConfidence
        self.identified = identified
        self.identifiedConfidence = identifiedConfidence
        self.name = name
        self.number = number
        self.returning = returning
        self.speaker = speaker
        self.speakerColor = speakerColor
        self.speakerId = speakerId
        self.speechS = speechS
        self.voice = voice
    }

    enum CodingKeys: String, CodingKey {
        case gender
        case genderConfidence
        case identified
        case identifiedConfidence
        case name
        case number
        case returning
        case speaker
        case speakerColor
        case speakerId
        case speechS
        case voice
    }
}

public struct Audience: Codable, Hashable, Sendable {
    public var languages: JSONValue
    public var listeners: Int
    public var type: String

    public init(languages: JSONValue, listeners: Int) {
        self.languages = languages
        self.listeners = listeners
        self.type = "audience"
    }

    enum CodingKeys: String, CodingKey {
        case languages
        case listeners
        case type
    }
}

public struct AudioCapabilities: Codable, Hashable, Sendable {
    public var channels: [Int]
    public var codecs: [AudioEncoding]?
    public var encodings: [AudioEncoding]
    public var sampleRates: [Int]

    public init(channels: [Int], encodings: [AudioEncoding], sampleRates: [Int], codecs: [AudioEncoding]? = nil) {
        self.channels = channels
        self.codecs = codecs
        self.encodings = encodings
        self.sampleRates = sampleRates
    }

    enum CodingKeys: String, CodingKey {
        case channels
        case codecs
        case encodings
        case sampleRates
    }
}

public struct AudioFormat: Codable, Hashable, Sendable {
    public var channels: Int?
    public var encoding: AudioEncoding?
    public var preSkip: Int?
    public var sampleRate: Int?

    public init(channels: Int? = nil, encoding: AudioEncoding? = nil, preSkip: Int? = nil, sampleRate: Int? = nil) {
        self.channels = channels
        self.encoding = encoding
        self.preSkip = preSkip
        self.sampleRate = sampleRate
    }

    enum CodingKeys: String, CodingKey {
        case channels
        case encoding
        case preSkip
        case sampleRate
    }
}

public struct AudioSource: Codable, Hashable, Sendable {
    public var id: String
    public var name: String
    public var url: String

    public init(id: String, name: String, url: String) {
        self.id = id
        self.name = name
        self.url = url
    }

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case url
    }
}

public struct AudioSourceCheck: Codable, Hashable, Sendable {
    public var checkedAt: String
    public var fix: AudioSourceFix?
    public var httpStatus: Int?
    public var message: String?
    public var problem: SourceProblem?
    public var state: AudioSourceState

    public init(checkedAt: String, state: AudioSourceState, fix: AudioSourceFix? = nil, httpStatus: Int? = nil, message: String? = nil, problem: SourceProblem? = nil) {
        self.checkedAt = checkedAt
        self.fix = fix
        self.httpStatus = httpStatus
        self.message = message
        self.problem = problem
        self.state = state
    }

    enum CodingKeys: String, CodingKey {
        case checkedAt
        case fix
        case httpStatus
        case message
        case problem
        case state
    }
}

public struct AudioSourceFix: Codable, Hashable, Sendable {
    public var kind: FixKind
    public var label: String
    public var url: String

    public init(kind: FixKind, label: String, url: String) {
        self.kind = kind
        self.label = label
        self.url = url
    }

    enum CodingKeys: String, CodingKey {
        case kind
        case label
        case url
    }
}

public struct AutoTopUpAttempt: Codable, Hashable, Sendable {
    public var amount: Double
    public var at: String
    public var outcome: String

    public init(amount: Double, at: String, outcome: String) {
        self.amount = amount
        self.at = at
        self.outcome = outcome
    }

    enum CodingKeys: String, CodingKey {
        case amount
        case at
        case outcome
    }
}

public struct AutoTopUpChoices: Codable, Hashable, Sendable {
    public var amountRange: MoneyRange
    public var amounts: [Double]
    public var autoTopupMaxPerDay: Int
    public var thresholdRange: MoneyRange
    public var thresholds: [Double]

    public init(amountRange: MoneyRange, amounts: [Double], autoTopupMaxPerDay: Int, thresholdRange: MoneyRange, thresholds: [Double]) {
        self.amountRange = amountRange
        self.amounts = amounts
        self.autoTopupMaxPerDay = autoTopupMaxPerDay
        self.thresholdRange = thresholdRange
        self.thresholds = thresholds
    }

    enum CodingKeys: String, CodingKey {
        case amountRange
        case amounts
        case autoTopupMaxPerDay
        case thresholdRange
        case thresholds
    }
}

public struct AutoTopUpSettings: Codable, Hashable, Sendable {
    public var amount: Double?
    public var enabled: Bool
    public var maxCharge: Double?
    public var threshold: Double?
    public var topUpTo: Double?

    public init(enabled: Bool, amount: Double? = nil, maxCharge: Double? = nil, threshold: Double? = nil, topUpTo: Double? = nil) {
        self.amount = amount
        self.enabled = enabled
        self.maxCharge = maxCharge
        self.threshold = threshold
        self.topUpTo = topUpTo
    }

    enum CodingKeys: String, CodingKey {
        case amount
        case enabled
        case maxCharge
        case threshold
        case topUpTo
    }
}

public struct AutoTopUpView: Codable, Hashable, Sendable {
    public var amount: Double?
    public var autoTopupMaxPerDay: Int
    public var autoTopupMaxPerDayLowering: SettingLowering?
    public var available: Bool
    public var enabled: Bool
    public var last: AutoTopUpAttempt?
    public var maxCharge: Double?
    public var offered: Bool
    public var threshold: Double?
    public var topUpTo: Double?

    public init(autoTopupMaxPerDay: Int, available: Bool, enabled: Bool, offered: Bool, amount: Double? = nil, autoTopupMaxPerDayLowering: SettingLowering? = nil, last: AutoTopUpAttempt? = nil, maxCharge: Double? = nil, threshold: Double? = nil, topUpTo: Double? = nil) {
        self.amount = amount
        self.autoTopupMaxPerDay = autoTopupMaxPerDay
        self.autoTopupMaxPerDayLowering = autoTopupMaxPerDayLowering
        self.available = available
        self.enabled = enabled
        self.last = last
        self.maxCharge = maxCharge
        self.offered = offered
        self.threshold = threshold
        self.topUpTo = topUpTo
    }

    enum CodingKeys: String, CodingKey {
        case amount
        case autoTopupMaxPerDay
        case autoTopupMaxPerDayLowering
        case available
        case enabled
        case last
        case maxCharge
        case offered
        case threshold
        case topUpTo
    }
}

public struct BackgroundPart: Codable, Hashable, Sendable {
    public var endS: Double
    public var startS: Double
    public var url: String

    public init(endS: Double, startS: Double, url: String) {
        self.endS = endS
        self.startS = startS
        self.url = url
    }

    enum CodingKeys: String, CodingKey {
        case endS
        case startS
        case url
    }
}

public struct BillingDetails: Codable, Hashable, Sendable {
    public var city: String?
    public var country: String?
    public var email: String?
    public var line1: String?
    public var name: String?
    public var postalCode: String?
    public var taxId: String?

    public init(city: String? = nil, country: String? = nil, email: String? = nil, line1: String? = nil, name: String? = nil, postalCode: String? = nil, taxId: String? = nil) {
        self.city = city
        self.country = country
        self.email = email
        self.line1 = line1
        self.name = name
        self.postalCode = postalCode
        self.taxId = taxId
    }

    enum CodingKeys: String, CodingKey {
        case city
        case country
        case email
        case line1
        case name
        case postalCode
        case taxId
    }
}

public struct BillingView: Codable, Hashable, Sendable {
    public var accountClosing: AccountClosing?
    public var accountCreated: String?
    public var autoTopUp: AutoTopUpView
    public var balance: Double
    public var belowZeroLimitChangesAt: String?
    public var belowZeroLimitOn: Bool
    public var canStart: Bool
    public var canStartLive: Bool
    public var card: CardView?
    public var downgradeKeepDays: DowngradeKeepDays
    public var enabled: Bool
    public var hasPaid: Bool
    public var inBelowZero: Bool
    public var limits: Limits2?
    public var limitsUsage: LimitsUsage?
    public var lowBalanceAlert: LowBalanceAlertView
    public var monthlyCredit: MonthlyCreditView?
    public var pendingChange: PendingChange?
    public var pendingPayment: PendingPayment?
    public var period: DateRange?
    public var plan: PlanRef?
    public var previousPeriod: DateRange?
    public var rates: Rates?
    public var retentionDeadline: String?
    public var startBlock: String?
    public var startBlockLive: String?
    public var storePurchases: StorePurchases?
    public var subscription: SubscriptionView?
    public var topUpUrl: String

    public init(autoTopUp: AutoTopUpView, balance: Double, belowZeroLimitOn: Bool, canStart: Bool, canStartLive: Bool, downgradeKeepDays: DowngradeKeepDays, enabled: Bool, hasPaid: Bool, inBelowZero: Bool, lowBalanceAlert: LowBalanceAlertView, topUpUrl: String, accountClosing: AccountClosing? = nil, accountCreated: String? = nil, belowZeroLimitChangesAt: String? = nil, card: CardView? = nil, limits: Limits2? = nil, limitsUsage: LimitsUsage? = nil, monthlyCredit: MonthlyCreditView? = nil, pendingChange: PendingChange? = nil, pendingPayment: PendingPayment? = nil, period: DateRange? = nil, plan: PlanRef? = nil, previousPeriod: DateRange? = nil, rates: Rates? = nil, retentionDeadline: String? = nil, startBlock: String? = nil, startBlockLive: String? = nil, storePurchases: StorePurchases? = nil, subscription: SubscriptionView? = nil) {
        self.accountClosing = accountClosing
        self.accountCreated = accountCreated
        self.autoTopUp = autoTopUp
        self.balance = balance
        self.belowZeroLimitChangesAt = belowZeroLimitChangesAt
        self.belowZeroLimitOn = belowZeroLimitOn
        self.canStart = canStart
        self.canStartLive = canStartLive
        self.card = card
        self.downgradeKeepDays = downgradeKeepDays
        self.enabled = enabled
        self.hasPaid = hasPaid
        self.inBelowZero = inBelowZero
        self.limits = limits
        self.limitsUsage = limitsUsage
        self.lowBalanceAlert = lowBalanceAlert
        self.monthlyCredit = monthlyCredit
        self.pendingChange = pendingChange
        self.pendingPayment = pendingPayment
        self.period = period
        self.plan = plan
        self.previousPeriod = previousPeriod
        self.rates = rates
        self.retentionDeadline = retentionDeadline
        self.startBlock = startBlock
        self.startBlockLive = startBlockLive
        self.storePurchases = storePurchases
        self.subscription = subscription
        self.topUpUrl = topUpUrl
    }

    enum CodingKeys: String, CodingKey {
        case accountClosing
        case accountCreated
        case autoTopUp
        case balance
        case belowZeroLimitChangesAt
        case belowZeroLimitOn
        case canStart
        case canStartLive
        case card
        case downgradeKeepDays
        case enabled
        case hasPaid
        case inBelowZero
        case limits
        case limitsUsage
        case lowBalanceAlert
        case monthlyCredit
        case pendingChange
        case pendingPayment
        case period
        case plan
        case previousPeriod
        case rates
        case retentionDeadline
        case startBlock
        case startBlockLive
        case storePurchases
        case subscription
        case topUpUrl
    }
}

public struct Blocked: Codable, Hashable, Sendable {
    public var at: String
    public var contact: String
    public var reason: String
    public var state: BlockedState?

    public init(at: String, contact: String, reason: String, state: BlockedState? = nil) {
        self.at = at
        self.contact = contact
        self.reason = reason
        self.state = state
    }

    enum CodingKeys: String, CodingKey {
        case at
        case contact
        case reason
        case state
    }
}

public struct Broadcast: Codable, Hashable, Sendable {
    public var access: Access
    public var archivedAt: String?
    public var audioSources: [AudioSource]?
    public var code: String
    public var createdAt: String
    public var currentTranscription: CurrentTranscription?
    public var id: String
    public var kind: String
    public var lastRecordedAt: String?
    public var lastTranscription: LastTranscription?
    public var lifecycle: Lifecycle
    public var listenersNow: Int?
    public var name: String
    public var ownerPrincipalId: String
    public var purgeAfter: String?
    public var settings: Settings
    public var shareUrl: String
    public var source: CaptureSource
    public var transcriptionCount: Int
    public var transcriptions: [TranscriptionRef]?
    public var updatedAt: String

    public init(access: Access, code: String, createdAt: String, id: String, lifecycle: Lifecycle, name: String, ownerPrincipalId: String, settings: Settings, shareUrl: String, source: CaptureSource, transcriptionCount: Int, updatedAt: String, archivedAt: String? = nil, audioSources: [AudioSource]? = nil, currentTranscription: CurrentTranscription? = nil, lastRecordedAt: String? = nil, lastTranscription: LastTranscription? = nil, listenersNow: Int? = nil, purgeAfter: String? = nil, transcriptions: [TranscriptionRef]? = nil) {
        self.access = access
        self.archivedAt = archivedAt
        self.audioSources = audioSources
        self.code = code
        self.createdAt = createdAt
        self.currentTranscription = currentTranscription
        self.id = id
        self.kind = "broadcast"
        self.lastRecordedAt = lastRecordedAt
        self.lastTranscription = lastTranscription
        self.lifecycle = lifecycle
        self.listenersNow = listenersNow
        self.name = name
        self.ownerPrincipalId = ownerPrincipalId
        self.purgeAfter = purgeAfter
        self.settings = settings
        self.shareUrl = shareUrl
        self.source = source
        self.transcriptionCount = transcriptionCount
        self.transcriptions = transcriptions
        self.updatedAt = updatedAt
    }

    enum CodingKeys: String, CodingKey {
        case access
        case archivedAt
        case audioSources
        case code
        case createdAt
        case currentTranscription
        case id
        case kind
        case lastRecordedAt
        case lastTranscription
        case lifecycle
        case listenersNow
        case name
        case ownerPrincipalId
        case purgeAfter
        case settings
        case shareUrl
        case source
        case transcriptionCount
        case transcriptions
        case updatedAt
    }
}

public struct BroadcastRef: Codable, Hashable, Sendable {
    public var access: Access
    public var code: String
    public var id: String
    public var made: Bool?
    public var name: String
    public var shareUrl: String

    public init(access: Access, code: String, id: String, name: String, shareUrl: String, made: Bool? = nil) {
        self.access = access
        self.code = code
        self.id = id
        self.made = made
        self.name = name
        self.shareUrl = shareUrl
    }

    enum CodingKeys: String, CodingKey {
        case access
        case code
        case id
        case made
        case name
        case shareUrl
    }
}

public struct Cancel: Codable, Hashable, Sendable {
    public var type: String

    public init() {
        self.type = "cancel"
    }

    enum CodingKeys: String, CodingKey {
        case type
    }
}

public struct Capabilities: Codable, Hashable, Sendable {
    public var audio: AudioCapabilities
    public var languages: [String]
    public var latencyModes: [LatencyMode]
    public var limits: Limits
    public var speakerLabelModes: [SpeakerLabels]

    public init(audio: AudioCapabilities, languages: [String], latencyModes: [LatencyMode], limits: Limits, speakerLabelModes: [SpeakerLabels]) {
        self.audio = audio
        self.languages = languages
        self.latencyModes = latencyModes
        self.limits = limits
        self.speakerLabelModes = speakerLabelModes
    }

    enum CodingKeys: String, CodingKey {
        case audio
        case languages
        case latencyModes
        case limits
        case speakerLabelModes
    }
}

public struct CapturePage: Codable, Hashable, Sendable {
    public var title: String?
    public var url: String?

    public init(title: String? = nil, url: String? = nil) {
        self.title = title
        self.url = url
    }

    enum CodingKeys: String, CodingKey {
        case title
        case url
    }
}

public struct CaptureSourceMic: Codable, Hashable, Sendable {
    public var kind: String

    public init() {
        self.kind = "mic"
    }

    enum CodingKeys: String, CodingKey {
        case kind
    }
}

public struct CaptureSourceStream: Codable, Hashable, Sendable {
    public var kind: String
    public var url: String

    public init(url: String) {
        self.kind = "stream"
        self.url = url
    }

    enum CodingKeys: String, CodingKey {
        case kind
        case url
    }
}

public struct CaptureSpan: Codable, Hashable, Sendable {
    public var idx: Int
    public var mediaEnd: Double?
    public var mediaStart: Double
    public var reason: String
    public var wallEnd: Double?
    public var wallStart: Double

    public init(idx: Int, mediaStart: Double, reason: String, wallStart: Double, mediaEnd: Double? = nil, wallEnd: Double? = nil) {
        self.idx = idx
        self.mediaEnd = mediaEnd
        self.mediaStart = mediaStart
        self.reason = reason
        self.wallEnd = wallEnd
        self.wallStart = wallStart
    }

    enum CodingKeys: String, CodingKey {
        case idx
        case mediaEnd
        case mediaStart
        case reason
        case wallEnd
        case wallStart
    }
}

public struct CardView: Codable, Hashable, Sendable {
    public var brand: String
    public var declined: Bool
    public var expMonth: Int?
    public var expYear: Int?
    public var last4: String

    public init(brand: String, declined: Bool, last4: String, expMonth: Int? = nil, expYear: Int? = nil) {
        self.brand = brand
        self.declined = declined
        self.expMonth = expMonth
        self.expYear = expYear
        self.last4 = last4
    }

    enum CodingKeys: String, CodingKey {
        case brand
        case declined
        case expMonth
        case expYear
        case last4
    }
}

public struct ChargePage: Codable, Hashable, Sendable {
    public var charges: [TranscriptionCharge]
    public var nextCursor: String?

    public init(charges: [TranscriptionCharge], nextCursor: String? = nil) {
        self.charges = charges
        self.nextCursor = nextCursor
    }

    enum CodingKeys: String, CodingKey {
        case charges
        case nextCursor
    }
}

public struct CheckPromoCode: Codable, Hashable, Sendable {
    public var code: String
    public var `for`: String

    public init(code: String, for: String) {
        self.code = code
        self.for = `for`
    }

    enum CodingKeys: String, CodingKey {
        case code
        case `for`
    }
}

public struct CheckoutView: Codable, Hashable, Sendable {
    public var amount: Double?
    public var checkoutId: String
    public var completedAt: String?
    public var createdAt: String
    public var expiresAt: String?
    public var interval: String?
    public var kind: String
    public var planId: String?
    public var status: String
    public var url: String?

    public init(checkoutId: String, createdAt: String, kind: String, status: String, amount: Double? = nil, completedAt: String? = nil, expiresAt: String? = nil, interval: String? = nil, planId: String? = nil, url: String? = nil) {
        self.amount = amount
        self.checkoutId = checkoutId
        self.completedAt = completedAt
        self.createdAt = createdAt
        self.expiresAt = expiresAt
        self.interval = interval
        self.kind = kind
        self.planId = planId
        self.status = status
        self.url = url
    }

    enum CodingKeys: String, CodingKey {
        case amount
        case checkoutId
        case completedAt
        case createdAt
        case expiresAt
        case interval
        case kind
        case planId
        case status
        case url
    }
}

public struct ClientFrameAudioFormat: Codable, Hashable, Sendable {
    public var encoding: AudioEncoding
    public var type: String

    public init(encoding: AudioEncoding) {
        self.encoding = encoding
        self.type = "audio.format"
    }

    enum CodingKeys: String, CodingKey {
        case encoding
        case type
    }
}

public struct ClientMarks: Codable, Hashable, Sendable {
    public var backlogS: Double?
    public var firstSentAt: Double?
    public var micAt: Double?
    public var pressedAt: Double?
    public var sentAt: Double
    public var type: String

    public init(sentAt: Double, backlogS: Double? = nil, firstSentAt: Double? = nil, micAt: Double? = nil, pressedAt: Double? = nil) {
        self.backlogS = backlogS
        self.firstSentAt = firstSentAt
        self.micAt = micAt
        self.pressedAt = pressedAt
        self.sentAt = sentAt
        self.type = "client.marks"
    }

    enum CodingKeys: String, CodingKey {
        case backlogS
        case firstSentAt
        case micAt
        case pressedAt
        case sentAt
        case type
    }
}

public struct ClientMessages: Codable, Hashable, Sendable {
    public var deprecated: String?
    public var unsupported: String?

    public init(deprecated: String? = nil, unsupported: String? = nil) {
        self.deprecated = deprecated
        self.unsupported = unsupported
    }

    enum CodingKeys: String, CodingKey {
        case deprecated
        case unsupported
    }
}

public struct ClientPolicy: Codable, Hashable, Sendable {
    public var deprecatedBelow: String?
    public var latest: ClientRelease?
    public var message: ClientMessages
    public var unsupportedBelow: String?

    public init(message: ClientMessages, deprecatedBelow: String? = nil, latest: ClientRelease? = nil, unsupportedBelow: String? = nil) {
        self.deprecatedBelow = deprecatedBelow
        self.latest = latest
        self.message = message
        self.unsupportedBelow = unsupportedBelow
    }

    enum CodingKeys: String, CodingKey {
        case deprecatedBelow
        case latest
        case message
        case unsupportedBelow
    }
}

public struct ClientRelease: Codable, Hashable, Sendable {
    public var bytes: Int
    public var notes: String?
    public var sha256: String
    public var signature: String
    public var url: String
    public var version: String

    public init(bytes: Int, sha256: String, signature: String, url: String, version: String, notes: String? = nil) {
        self.bytes = bytes
        self.notes = notes
        self.sha256 = sha256
        self.signature = signature
        self.url = url
        self.version = version
    }

    enum CodingKeys: String, CodingKey {
        case bytes
        case notes
        case sha256
        case signature
        case url
        case version
    }
}

public struct ClockFrame: Codable, Hashable, Sendable {
    public var pcm: Int
    public var type: String
    public var wall: Double

    public init(pcm: Int, wall: Double) {
        self.pcm = pcm
        self.type = "clock"
        self.wall = wall
    }

    enum CodingKeys: String, CodingKey {
        case pcm
        case type
        case wall
    }
}

public struct Clone: Codable, Hashable, Sendable {
    public var disabledAt: String?
    public var enabled: Bool
    public var error: String?
    public var id: String
    public var previewUrl: String?
    public var progress: Int
    public var sampleS: Double
    public var speechS: Double?
    public var state: String
    public var uses: Int

    public init(enabled: Bool, id: String, progress: Int, sampleS: Double, state: String, uses: Int, disabledAt: String? = nil, error: String? = nil, previewUrl: String? = nil, speechS: Double? = nil) {
        self.disabledAt = disabledAt
        self.enabled = enabled
        self.error = error
        self.id = id
        self.previewUrl = previewUrl
        self.progress = progress
        self.sampleS = sampleS
        self.speechS = speechS
        self.state = state
        self.uses = uses
    }

    enum CodingKeys: String, CodingKey {
        case disabledAt
        case enabled
        case error
        case id
        case previewUrl
        case progress
        case sampleS
        case speechS
        case state
        case uses
    }
}

public struct CloneRef: Codable, Hashable, Sendable {
    public var id: String

    public init(id: String) {
        self.id = id
    }

    enum CodingKeys: String, CodingKey {
        case id
    }
}

public struct CommittedSegment: Codable, Hashable, Sendable {
    public var confidence: Double?
    public var decoder: SegmentDecoder?
    public var end: Double
    public var gapBefore: Double?
    public var language: String?
    public var latencyS: Double?
    public var recognizedText: String?
    public var scriptFrom: Int?
    public var scriptPos: Int?
    public var seq: Int
    public var speaker: Int
    public var speakerConfidence: Double?
    public var speakerProvisional: Bool?
    public var start: Double
    public var text: String
    public var translationSources: [String: String]?
    public var translations: [String: String]?
    public var words: [Word]

    public init(end: Double, seq: Int, speaker: Int, start: Double, text: String, words: [Word], confidence: Double? = nil, decoder: SegmentDecoder? = nil, gapBefore: Double? = nil, language: String? = nil, latencyS: Double? = nil, recognizedText: String? = nil, scriptFrom: Int? = nil, scriptPos: Int? = nil, speakerConfidence: Double? = nil, speakerProvisional: Bool? = nil, translationSources: [String: String]? = nil, translations: [String: String]? = nil) {
        self.confidence = confidence
        self.decoder = decoder
        self.end = end
        self.gapBefore = gapBefore
        self.language = language
        self.latencyS = latencyS
        self.recognizedText = recognizedText
        self.scriptFrom = scriptFrom
        self.scriptPos = scriptPos
        self.seq = seq
        self.speaker = speaker
        self.speakerConfidence = speakerConfidence
        self.speakerProvisional = speakerProvisional
        self.start = start
        self.text = text
        self.translationSources = translationSources
        self.translations = translations
        self.words = words
    }

    enum CodingKeys: String, CodingKey {
        case confidence
        case decoder
        case end
        case gapBefore
        case language
        case latencyS
        case recognizedText
        case scriptFrom
        case scriptPos
        case seq
        case speaker
        case speakerConfidence
        case speakerProvisional
        case start
        case text
        case translationSources
        case translations
        case words
    }
}

public struct CompleteFileUpload: Codable, Hashable, Sendable {
    public var parts: [FileUploadedPart]

    public init(parts: [FileUploadedPart]) {
        self.parts = parts
    }

    enum CodingKeys: String, CodingKey {
        case parts
    }
}

public struct ConfidencePolicy: Codable, Hashable, Sendable {
    public var hideBelow: Double?
    public var lowThreshold: Double?

    public init(hideBelow: Double? = nil, lowThreshold: Double? = nil) {
        self.hideBelow = hideBelow
        self.lowThreshold = lowThreshold
    }

    enum CodingKeys: String, CodingKey {
        case hideBelow
        case lowThreshold
    }
}

public struct ConnectTokenResponseAccount: Codable, Hashable, Sendable {
    public var name: String

    public init(name: String) {
        self.name = name
    }

    enum CodingKeys: String, CodingKey {
        case name
    }
}

public struct ConnectTokenResponseWorkspace: Codable, Hashable, Sendable {
    public var iconUrl: String?
    public var id: String
    public var name: String
    public var personal: Bool

    public init(id: String, name: String, personal: Bool, iconUrl: String? = nil) {
        self.iconUrl = iconUrl
        self.id = id
        self.name = name
        self.personal = personal
    }

    enum CodingKeys: String, CodingKey {
        case iconUrl
        case id
        case name
        case personal
    }
}

public struct Correction: Codable, Hashable, Sendable {
    public var actor: Actor
    public var appliedAt: String
    public var batchId: String
    public var from: String
    public var id: String
    public var kind: String
    public var notVoicedReason: NotVoicedReason?
    public var revertedAt: String?
    public var seq: Int?
    public var speaker: Int?
    public var to: String
    public var voiced: Bool?
    public var wordIdx: Int?

    public init(actor: Actor, appliedAt: String, batchId: String, from: String, id: String, kind: String, to: String, notVoicedReason: NotVoicedReason? = nil, revertedAt: String? = nil, seq: Int? = nil, speaker: Int? = nil, voiced: Bool? = nil, wordIdx: Int? = nil) {
        self.actor = actor
        self.appliedAt = appliedAt
        self.batchId = batchId
        self.from = from
        self.id = id
        self.kind = kind
        self.notVoicedReason = notVoicedReason
        self.revertedAt = revertedAt
        self.seq = seq
        self.speaker = speaker
        self.to = to
        self.voiced = voiced
        self.wordIdx = wordIdx
    }

    enum CodingKeys: String, CodingKey {
        case actor
        case appliedAt
        case batchId
        case from
        case id
        case kind
        case notVoicedReason
        case revertedAt
        case seq
        case speaker
        case to
        case voiced
        case wordIdx
    }
}

public struct CorrectionBatch: Codable, Hashable, Sendable {
    public var edits: [WordEdit]?
    public var lines: [LineEdit]?

    public init(edits: [WordEdit]? = nil, lines: [LineEdit]? = nil) {
        self.edits = edits
        self.lines = lines
    }

    enum CodingKeys: String, CodingKey {
        case edits
        case lines
    }
}

public struct CorrectionPage: Codable, Hashable, Sendable {
    public var corrections: [Correction]
    public var nextCursor: String?

    public init(corrections: [Correction], nextCursor: String? = nil) {
        self.corrections = corrections
        self.nextCursor = nextCursor
    }

    enum CodingKeys: String, CodingKey {
        case corrections
        case nextCursor
    }
}

public struct CreateAppStreamKey: Codable, Hashable, Sendable {
    public var name: String

    public init(name: String) {
        self.name = name
    }

    enum CodingKeys: String, CodingKey {
        case name
    }
}

public struct CreateAudioSource: Codable, Hashable, Sendable {
    public var name: String?
    public var url: String

    public init(url: String, name: String? = nil) {
        self.name = name
        self.url = url
    }

    enum CodingKeys: String, CodingKey {
        case name
        case url
    }
}

public struct CreateBroadcast: Codable, Hashable, Sendable {
    public var access: Access?
    public var audioSources: [CreateAudioSource]?
    public var code: String?
    public var name: String
    public var password: String?
    public var scripts: [CreateScript]?
    public var settings: Settings?
    public var source: CaptureSource?

    public init(name: String, access: Access? = nil, audioSources: [CreateAudioSource]? = nil, code: String? = nil, password: String? = nil, scripts: [CreateScript]? = nil, settings: Settings? = nil, source: CaptureSource? = nil) {
        self.access = access
        self.audioSources = audioSources
        self.code = code
        self.name = name
        self.password = password
        self.scripts = scripts
        self.settings = settings
        self.source = source
    }

    enum CodingKeys: String, CodingKey {
        case access
        case audioSources
        case code
        case name
        case password
        case scripts
        case settings
        case source
    }
}

public struct CreateCheckout: Codable, Hashable, Sendable {
    public var acceptTerms: Bool?
    public var amount: Double?
    public var interval: String?
    public var kind: String
    public var planId: String?
    public var promoCode: String?

    public init(kind: String, acceptTerms: Bool? = nil, amount: Double? = nil, interval: String? = nil, planId: String? = nil, promoCode: String? = nil) {
        self.acceptTerms = acceptTerms
        self.amount = amount
        self.interval = interval
        self.kind = kind
        self.planId = planId
        self.promoCode = promoCode
    }

    enum CodingKeys: String, CodingKey {
        case acceptTerms
        case amount
        case interval
        case kind
        case planId
        case promoCode
    }
}

public struct CreateFileUpload: Codable, Hashable, Sendable {
    public var bytes: Int
    public var mime: String?
    public var name: String

    public init(bytes: Int, name: String, mime: String? = nil) {
        self.bytes = bytes
        self.mime = mime
        self.name = name
    }

    enum CodingKeys: String, CodingKey {
        case bytes
        case mime
        case name
    }
}

public struct CreateLiveTranscription: Codable, Hashable, Sendable {
    public var broadcasts: [String]?
    public var keepVideo: Bool?
    public var metadata: MetadataPatch?
    public var name: String
    public var page: CapturePage?
    public var settings: Settings?
    public var source: CaptureSource?

    public init(name: String, broadcasts: [String]? = nil, keepVideo: Bool? = nil, metadata: MetadataPatch? = nil, page: CapturePage? = nil, settings: Settings? = nil, source: CaptureSource? = nil) {
        self.broadcasts = broadcasts
        self.keepVideo = keepVideo
        self.metadata = metadata
        self.name = name
        self.page = page
        self.settings = settings
        self.source = source
    }

    enum CodingKeys: String, CodingKey {
        case broadcasts
        case keepVideo
        case metadata
        case name
        case page
        case settings
        case source
    }
}

public struct CreateMetadataField: Codable, Hashable, Sendable {
    public var description: String?
    public var icon: String?
    public var key: String?
    public var label: String
    public var options: [String]?
    public var position: Int?
    public var `public`: Bool?
    public var type: FieldType

    public init(label: String, type: FieldType, description: String? = nil, icon: String? = nil, key: String? = nil, options: [String]? = nil, position: Int? = nil, public: Bool? = nil) {
        self.description = description
        self.icon = icon
        self.key = key
        self.label = label
        self.options = options
        self.position = position
        self.public = `public`
        self.type = type
    }

    enum CodingKeys: String, CodingKey {
        case description
        case icon
        case key
        case label
        case options
        case position
        case `public`
        case type
    }
}

public struct CreateScript: Codable, Hashable, Sendable {
    public var scheduledAt: String?
    public var text: String?

    public init(scheduledAt: String? = nil, text: String? = nil) {
        self.scheduledAt = scheduledAt
        self.text = text
    }

    enum CodingKeys: String, CodingKey {
        case scheduledAt
        case text
    }
}

public struct CreateSessionResponse: Codable, Hashable, Sendable {
    public var expiresAt: String
    public var sessionId: String
    public var streamUrl: String

    public init(expiresAt: String, sessionId: String, streamUrl: String) {
        self.expiresAt = expiresAt
        self.sessionId = sessionId
        self.streamUrl = streamUrl
    }

    enum CodingKeys: String, CodingKey {
        case expiresAt
        case sessionId
        case streamUrl
    }
}

public struct CreateShareLink: Codable, Hashable, Sendable {
    public var allowDownload: Bool?
    public var allowExport: Bool?
    public var allowTranslate: Bool?
    public var label: String

    public init(label: String, allowDownload: Bool? = nil, allowExport: Bool? = nil, allowTranslate: Bool? = nil) {
        self.allowDownload = allowDownload
        self.allowExport = allowExport
        self.allowTranslate = allowTranslate
        self.label = label
    }

    enum CodingKeys: String, CodingKey {
        case allowDownload
        case allowExport
        case allowTranslate
        case label
    }
}

public struct CreateSpeaker: Codable, Hashable, Sendable {
    public var color: String?
    public var consent: Bool?
    public var draft: Bool?
    public var gender: String?
    public var name: String
    public var sampleUrl: String?

    public init(name: String, color: String? = nil, consent: Bool? = nil, draft: Bool? = nil, gender: String? = nil, sampleUrl: String? = nil) {
        self.color = color
        self.consent = consent
        self.draft = draft
        self.gender = gender
        self.name = name
        self.sampleUrl = sampleUrl
    }

    enum CodingKeys: String, CodingKey {
        case color
        case consent
        case draft
        case gender
        case name
        case sampleUrl
    }
}

public struct CreateSpeakerFromAppearance: Codable, Hashable, Sendable {
    public var appearance: Int
    public var color: String?
    public var consent: Bool?
    public var draft: Bool?
    public var library: Bool?
    public var name: String
    public var spans: [SampleSpan]?
    public var transcriptionId: String

    public init(appearance: Int, name: String, transcriptionId: String, color: String? = nil, consent: Bool? = nil, draft: Bool? = nil, library: Bool? = nil, spans: [SampleSpan]? = nil) {
        self.appearance = appearance
        self.color = color
        self.consent = consent
        self.draft = draft
        self.library = library
        self.name = name
        self.spans = spans
        self.transcriptionId = transcriptionId
    }

    enum CodingKeys: String, CodingKey {
        case appearance
        case color
        case consent
        case draft
        case library
        case name
        case spans
        case transcriptionId
    }
}

public struct CreateSpeakerInvite: Codable, Hashable, Sendable {
    public var color: String?
    public var email: String?
    public var gender: String?
    public var name: String

    public init(name: String, color: String? = nil, email: String? = nil, gender: String? = nil) {
        self.color = color
        self.email = email
        self.gender = gender
        self.name = name
    }

    enum CodingKeys: String, CodingKey {
        case color
        case email
        case gender
        case name
    }
}

public struct CreateSupportTicket: Codable, Hashable, Sendable {
    public var browser: String?
    public var lang: String?
    public var message: String
    public var source: String?
    public var subject: String?
    public var version: String?

    public init(message: String, browser: String? = nil, lang: String? = nil, source: String? = nil, subject: String? = nil, version: String? = nil) {
        self.browser = browser
        self.lang = lang
        self.message = message
        self.source = source
        self.subject = subject
        self.version = version
    }

    enum CodingKeys: String, CodingKey {
        case browser
        case lang
        case message
        case source
        case subject
        case version
    }
}

public struct CreateTag: Codable, Hashable, Sendable {
    public var color: CreateTagColor?
    public var name: String

    public init(name: String, color: CreateTagColor? = nil) {
        self.color = color
        self.name = name
    }

    enum CodingKeys: String, CodingKey {
        case color
        case name
    }
}

public struct CreateTranscription: Codable, Hashable, Sendable {
    public var crop: Bool?
    public var durationS: Double?
    public var endS: Double?
    public var keepVideo: Bool?
    public var metadata: MetadataPatch?
    public var name: String?
    public var page: CapturePage?
    public var settings: SettingsPatch?
    public var shareLink: Bool?
    public var startS: Double?
    public var uploadId: String?
    public var url: String?

    public init(crop: Bool? = nil, durationS: Double? = nil, endS: Double? = nil, keepVideo: Bool? = nil, metadata: MetadataPatch? = nil, name: String? = nil, page: CapturePage? = nil, settings: SettingsPatch? = nil, shareLink: Bool? = nil, startS: Double? = nil, uploadId: String? = nil, url: String? = nil) {
        self.crop = crop
        self.durationS = durationS
        self.endS = endS
        self.keepVideo = keepVideo
        self.metadata = metadata
        self.name = name
        self.page = page
        self.settings = settings
        self.shareLink = shareLink
        self.startS = startS
        self.uploadId = uploadId
        self.url = url
    }

    enum CodingKeys: String, CodingKey {
        case crop
        case durationS
        case endS
        case keepVideo
        case metadata
        case name
        case page
        case settings
        case shareLink
        case startS
        case uploadId
        case url
    }
}

public struct CreatedAppStreamKey: Codable, Hashable, Sendable {
    public var createdAt: String
    public var id: String
    public var maskedStreamKey: String
    public var name: String
    public var serverUrl: String
    public var streamKey: String

    public init(createdAt: String, id: String, maskedStreamKey: String, name: String, serverUrl: String, streamKey: String) {
        self.createdAt = createdAt
        self.id = id
        self.maskedStreamKey = maskedStreamKey
        self.name = name
        self.serverUrl = serverUrl
        self.streamKey = streamKey
    }

    enum CodingKeys: String, CodingKey {
        case createdAt
        case id
        case maskedStreamKey
        case name
        case serverUrl
        case streamKey
    }
}

public struct CropRange: Codable, Hashable, Sendable {
    public var endS: Double?
    public var startS: Double?

    public init(endS: Double? = nil, startS: Double? = nil) {
        self.endS = endS
        self.startS = startS
    }

    enum CodingKeys: String, CodingKey {
        case endS
        case startS
    }
}

public struct CropWindow: Codable, Hashable, Sendable {
    public var endS: Double?
    public var startS: Double

    public init(startS: Double, endS: Double? = nil) {
        self.endS = endS
        self.startS = startS
    }

    enum CodingKeys: String, CodingKey {
        case endS
        case startS
    }
}

public struct CurrentTranscription: Codable, Hashable, Sendable {
    public var startedAt: String?
    public var state: TranscriptionState
    public var transcriptionId: String

    public init(state: TranscriptionState, transcriptionId: String, startedAt: String? = nil) {
        self.startedAt = startedAt
        self.state = state
        self.transcriptionId = transcriptionId
    }

    enum CodingKeys: String, CodingKey {
        case startedAt
        case state
        case transcriptionId
    }
}

public struct DateRange: Codable, Hashable, Sendable {
    public var end: String
    public var start: String

    public init(end: String, start: String) {
        self.end = end
        self.start = start
    }

    enum CodingKeys: String, CodingKey {
        case end
        case start
    }
}

public struct DowngradeKeepDays: Codable, Hashable, Sendable {
    public var days: Int
    public var lowering: SettingLowering?

    public init(days: Int, lowering: SettingLowering? = nil) {
        self.days = days
        self.lowering = lowering
    }

    enum CodingKeys: String, CodingKey {
        case days
        case lowering
    }
}

public struct DraftSegment: Codable, Hashable, Sendable {
    public var speaker: Int
    public var start: Double
    public var tentative: Bool
    public var text: String
    public var translations: [String: String]?

    public init(speaker: Int, start: Double, tentative: Bool, text: String, translations: [String: String]? = nil) {
        self.speaker = speaker
        self.start = start
        self.tentative = tentative
        self.text = text
        self.translations = translations
    }

    enum CodingKeys: String, CodingKey {
        case speaker
        case start
        case tentative
        case text
        case translations
    }
}

public struct Eof: Codable, Hashable, Sendable {
    public var type: String

    public init() {
        self.type = "eof"
    }

    enum CodingKeys: String, CodingKey {
        case type
    }
}

public struct ErrorData: Codable, Hashable, Sendable {
    public var details: [String: JSONValue]?
    public var retryable: Bool

    public init(retryable: Bool, details: [String: JSONValue]? = nil) {
        self.details = details
        self.retryable = retryable
    }

    enum CodingKeys: String, CodingKey {
        case details
        case retryable
    }
}

public struct ErrorFrame: Codable, Hashable, Sendable {
    public var code: ErrorCode
    public var message: String
    public var retryable: Bool
    public var type: String

    public init(code: ErrorCode, message: String, retryable: Bool) {
        self.code = code
        self.message = message
        self.retryable = retryable
        self.type = "error"
    }

    enum CodingKeys: String, CodingKey {
        case code
        case message
        case retryable
        case type
    }
}

public struct EventOptions: Codable, Hashable, Sendable {
    public var drafts: Bool?
    public var words: Bool?

    public init(drafts: Bool? = nil, words: Bool? = nil) {
        self.drafts = drafts
        self.words = words
    }

    enum CodingKeys: String, CodingKey {
        case drafts
        case words
    }
}

public struct FileUpload: Codable, Hashable, Sendable {
    public var bytes: Int
    public var expiresAt: String
    public var id: String
    public var mime: String?
    public var name: String
    public var partBytes: Int
    public var parts: [FileUploadPart]?
    public var state: FileUploadState

    public init(bytes: Int, expiresAt: String, id: String, name: String, partBytes: Int, state: FileUploadState, mime: String? = nil, parts: [FileUploadPart]? = nil) {
        self.bytes = bytes
        self.expiresAt = expiresAt
        self.id = id
        self.mime = mime
        self.name = name
        self.partBytes = partBytes
        self.parts = parts
        self.state = state
    }

    enum CodingKeys: String, CodingKey {
        case bytes
        case expiresAt
        case id
        case mime
        case name
        case partBytes
        case parts
        case state
    }
}

public struct FileUploadPart: Codable, Hashable, Sendable {
    public var bytes: Int
    public var number: Int
    public var url: String

    public init(bytes: Int, number: Int, url: String) {
        self.bytes = bytes
        self.number = number
        self.url = url
    }

    enum CodingKeys: String, CodingKey {
        case bytes
        case number
        case url
    }
}

public struct FileUploadedPart: Codable, Hashable, Sendable {
    public var etag: String
    public var number: Int

    public init(etag: String, number: Int) {
        self.etag = etag
        self.number = number
    }

    enum CodingKeys: String, CodingKey {
        case etag
        case number
    }
}

public struct Fix: Codable, Hashable, Sendable {
    public var kind: String
    public var orig: String
    public var repl: String

    public init(kind: String, orig: String, repl: String) {
        self.kind = kind
        self.orig = orig
        self.repl = repl
    }

    enum CodingKeys: String, CodingKey {
        case kind
        case orig
        case repl
    }
}

public struct Health: Codable, Hashable, Sendable {
    public var status: HealthStatus

    public init(status: HealthStatus) {
        self.status = status
    }

    enum CodingKeys: String, CodingKey {
        case status
    }
}

public struct HistoryEvent: Codable, Hashable, Sendable {
    public var at: String
    public var kind: String
    public var payload: JSONValue
    public var seq: Int

    public init(at: String, kind: String, payload: JSONValue, seq: Int) {
        self.at = at
        self.kind = kind
        self.payload = payload
        self.seq = seq
    }

    enum CodingKeys: String, CodingKey {
        case at
        case kind
        case payload
        case seq
    }
}

public struct InputOptions: Codable, Hashable, Sendable {
    public var crop: CropRange?
    public var kind: InputKind?
    public var prepare: Bool?
    public var url: String?

    public init(crop: CropRange? = nil, kind: InputKind? = nil, prepare: Bool? = nil, url: String? = nil) {
        self.crop = crop
        self.kind = kind
        self.prepare = prepare
        self.url = url
    }

    enum CodingKeys: String, CodingKey {
        case crop
        case kind
        case prepare
        case url
    }
}

public struct JobProgress: Codable, Hashable, Sendable {
    public var fetchTotalBytes: Int?
    public var fetchedBytes: Int?
    public var pct: Int
    public var phase: String?
    public var phasePct: Int?
    public var processedS: Double
    public var segmentsDone: Int
    public var segmentsTotal: Int?
    public var totalS: Double?

    public init(pct: Int, processedS: Double, segmentsDone: Int, fetchTotalBytes: Int? = nil, fetchedBytes: Int? = nil, phase: String? = nil, phasePct: Int? = nil, segmentsTotal: Int? = nil, totalS: Double? = nil) {
        self.fetchTotalBytes = fetchTotalBytes
        self.fetchedBytes = fetchedBytes
        self.pct = pct
        self.phase = phase
        self.phasePct = phasePct
        self.processedS = processedS
        self.segmentsDone = segmentsDone
        self.segmentsTotal = segmentsTotal
        self.totalS = totalS
    }

    enum CodingKeys: String, CodingKey {
        case fetchTotalBytes
        case fetchedBytes
        case pct
        case phase
        case phasePct
        case processedS
        case segmentsDone
        case segmentsTotal
        case totalS
    }
}

public struct JobQueue: Codable, Hashable, Sendable {
    public var position: Int
    public var reason: QueueReason

    public init(position: Int, reason: QueueReason) {
        self.position = position
        self.reason = reason
    }

    enum CodingKeys: String, CodingKey {
        case position
        case reason
    }
}

public struct KnownSpeaker: Codable, Hashable, Sendable {
    public var color: String?
    public var id: String
    public var name: String

    public init(id: String, name: String, color: String? = nil) {
        self.color = color
        self.id = id
        self.name = name
    }

    enum CodingKeys: String, CodingKey {
        case color
        case id
        case name
    }
}

public struct LanguageInfo: Codable, Hashable, Sendable {
    public var code: String
    public var flag: String?
    public var name: String
    public var native: String
    public var previewLine: String?
    public var speakersM: Int?
    public var transcription: Bool
    public var translation: Bool
    public var voice: Bool

    public init(code: String, name: String, native: String, transcription: Bool, translation: Bool, voice: Bool, flag: String? = nil, previewLine: String? = nil, speakersM: Int? = nil) {
        self.code = code
        self.flag = flag
        self.name = name
        self.native = native
        self.previewLine = previewLine
        self.speakersM = speakersM
        self.transcription = transcription
        self.translation = translation
        self.voice = voice
    }

    enum CodingKeys: String, CodingKey {
        case code
        case flag
        case name
        case native
        case previewLine
        case speakersM
        case transcription
        case translation
        case voice
    }
}

public struct LanguageLists: Codable, Hashable, Sendable {
    public var languages: [LanguageInfo]
    public var transcription: [String]
    public var translation: [String]
    public var voice: [String]

    public init(languages: [LanguageInfo], transcription: [String], translation: [String], voice: [String]) {
        self.languages = languages
        self.transcription = transcription
        self.translation = translation
        self.voice = voice
    }

    enum CodingKeys: String, CodingKey {
        case languages
        case transcription
        case translation
        case voice
    }
}

public struct LanguageMismatch: Codable, Hashable, Sendable {
    public var confidence: Double?
    public var detected: String?
    public var fromMediaS: Double?
    public var toMediaS: Double?

    public init(confidence: Double? = nil, detected: String? = nil, fromMediaS: Double? = nil, toMediaS: Double? = nil) {
        self.confidence = confidence
        self.detected = detected
        self.fromMediaS = fromMediaS
        self.toMediaS = toMediaS
    }

    enum CodingKeys: String, CodingKey {
        case confidence
        case detected
        case fromMediaS
        case toMediaS
    }
}

public struct LastTranscription: Codable, Hashable, Sendable {
    public var durationS: Double?
    public var startedAt: String?
    public var state: TranscriptionState
    public var title: String?
    public var transcriptionId: String

    public init(state: TranscriptionState, transcriptionId: String, durationS: Double? = nil, startedAt: String? = nil, title: String? = nil) {
        self.durationS = durationS
        self.startedAt = startedAt
        self.state = state
        self.title = title
        self.transcriptionId = transcriptionId
    }

    enum CodingKeys: String, CodingKey {
        case durationS
        case startedAt
        case state
        case title
        case transcriptionId
    }
}

public struct LedgerEntry: Codable, Hashable, Sendable {
    public var amount: Double
    public var balanceAfter: Double
    public var createdAt: String
    public var description: String
    public var id: String
    public var kind: String
    public var metadata: JSONValue
    public var providerOrderId: String?
    public var realtimeSessionId: String?
    public var staffUser: String?
    public var subscriptionId: String?
    public var transcriptionId: String?

    public init(amount: Double, balanceAfter: Double, createdAt: String, description: String, id: String, kind: String, metadata: JSONValue, providerOrderId: String? = nil, realtimeSessionId: String? = nil, staffUser: String? = nil, subscriptionId: String? = nil, transcriptionId: String? = nil) {
        self.amount = amount
        self.balanceAfter = balanceAfter
        self.createdAt = createdAt
        self.description = description
        self.id = id
        self.kind = kind
        self.metadata = metadata
        self.providerOrderId = providerOrderId
        self.realtimeSessionId = realtimeSessionId
        self.staffUser = staffUser
        self.subscriptionId = subscriptionId
        self.transcriptionId = transcriptionId
    }

    enum CodingKeys: String, CodingKey {
        case amount
        case balanceAfter
        case createdAt
        case description
        case id
        case kind
        case metadata
        case providerOrderId
        case realtimeSessionId
        case staffUser
        case subscriptionId
        case transcriptionId
    }
}

public struct LedgerPage: Codable, Hashable, Sendable {
    public var entries: [LedgerEntry]
    public var nextCursor: String?

    public init(entries: [LedgerEntry], nextCursor: String? = nil) {
        self.entries = entries
        self.nextCursor = nextCursor
    }

    enum CodingKeys: String, CodingKey {
        case entries
        case nextCursor
    }
}

public struct Limits: Codable, Hashable, Sendable {
    public var audioBufferS: Int
    public var maxDurationS: Int
    public var maxUploadBytes: Int
    public var recordingMaxDurationS: Int?
    public var sessionTokenTtlS: Int

    public init(audioBufferS: Int, maxDurationS: Int, maxUploadBytes: Int, sessionTokenTtlS: Int, recordingMaxDurationS: Int? = nil) {
        self.audioBufferS = audioBufferS
        self.maxDurationS = maxDurationS
        self.maxUploadBytes = maxUploadBytes
        self.recordingMaxDurationS = recordingMaxDurationS
        self.sessionTokenTtlS = sessionTokenTtlS
    }

    enum CodingKeys: String, CodingKey {
        case audioBufferS
        case maxDurationS
        case maxUploadBytes
        case recordingMaxDurationS
        case sessionTokenTtlS
    }
}

public struct Limits2: Codable, Hashable, Sendable {
    public var concurrentTranscriptions: Int?
    public var createsPerHour: Int?
    public var createsPerHourUnpaid: Int?
    public var maxFileBytes: Int?
    public var maxTranscriptionSeconds: Int?
    public var questionsPerDay: Int?
    public var requestsPerMin: Int?
    public var retentionAudioDays: Int?
    public var retentionSpeakersDays: Int?
    public var retentionTranscriptionsDays: Int?
    public var retentionVideoDays: Int?
    public var vectorSearchesPerHour: Int?

    public init(concurrentTranscriptions: Int? = nil, createsPerHour: Int? = nil, createsPerHourUnpaid: Int? = nil, maxFileBytes: Int? = nil, maxTranscriptionSeconds: Int? = nil, questionsPerDay: Int? = nil, requestsPerMin: Int? = nil, retentionAudioDays: Int? = nil, retentionSpeakersDays: Int? = nil, retentionTranscriptionsDays: Int? = nil, retentionVideoDays: Int? = nil, vectorSearchesPerHour: Int? = nil) {
        self.concurrentTranscriptions = concurrentTranscriptions
        self.createsPerHour = createsPerHour
        self.createsPerHourUnpaid = createsPerHourUnpaid
        self.maxFileBytes = maxFileBytes
        self.maxTranscriptionSeconds = maxTranscriptionSeconds
        self.questionsPerDay = questionsPerDay
        self.requestsPerMin = requestsPerMin
        self.retentionAudioDays = retentionAudioDays
        self.retentionSpeakersDays = retentionSpeakersDays
        self.retentionTranscriptionsDays = retentionTranscriptionsDays
        self.retentionVideoDays = retentionVideoDays
        self.vectorSearchesPerHour = vectorSearchesPerHour
    }

    enum CodingKeys: String, CodingKey {
        case concurrentTranscriptions
        case createsPerHour
        case createsPerHourUnpaid
        case maxFileBytes
        case maxTranscriptionSeconds
        case questionsPerDay
        case requestsPerMin
        case retentionAudioDays
        case retentionSpeakersDays
        case retentionTranscriptionsDays
        case retentionVideoDays
        case vectorSearchesPerHour
    }
}

public struct LimitsUsage: Codable, Hashable, Sendable {
    public var concurrentLimit: Int?
    public var createLimit: Int?
    public var createdLastHour: Int
    public var resetsAt: String?
    public var running: Int

    public init(createdLastHour: Int, running: Int, concurrentLimit: Int? = nil, createLimit: Int? = nil, resetsAt: String? = nil) {
        self.concurrentLimit = concurrentLimit
        self.createLimit = createLimit
        self.createdLastHour = createdLastHour
        self.resetsAt = resetsAt
        self.running = running
    }

    enum CodingKeys: String, CodingKey {
        case concurrentLimit
        case createLimit
        case createdLastHour
        case resetsAt
        case running
    }
}

public struct LineEdit: Codable, Hashable, Sendable {
    public var seq: Int
    public var to: String

    public init(seq: Int, to: String) {
        self.seq = seq
        self.to = to
    }

    enum CodingKeys: String, CodingKey {
        case seq
        case to
    }
}

public struct LinkProbe: Codable, Hashable, Sendable {
    public var durationS: Double?
    public var kind: LinkKind
    public var media: [PageMedia]?
    public var nextCursor: String?
    public var ok: Bool
    public var problem: String?
    public var reason: ProbeReason?
    public var site: String?
    public var siteName: String?
    public var source: String
    public var thumbnailUrl: String?
    public var title: String?
    public var viewerOnly: Bool?

    public init(kind: LinkKind, ok: Bool, source: String, durationS: Double? = nil, media: [PageMedia]? = nil, nextCursor: String? = nil, problem: String? = nil, reason: ProbeReason? = nil, site: String? = nil, siteName: String? = nil, thumbnailUrl: String? = nil, title: String? = nil, viewerOnly: Bool? = nil) {
        self.durationS = durationS
        self.kind = kind
        self.media = media
        self.nextCursor = nextCursor
        self.ok = ok
        self.problem = problem
        self.reason = reason
        self.site = site
        self.siteName = siteName
        self.source = source
        self.thumbnailUrl = thumbnailUrl
        self.title = title
        self.viewerOnly = viewerOnly
    }

    enum CodingKeys: String, CodingKey {
        case durationS
        case kind
        case media
        case nextCursor
        case ok
        case problem
        case reason
        case site
        case siteName
        case source
        case thumbnailUrl
        case title
        case viewerOnly
    }
}

public struct LowBalanceAlertChoices: Codable, Hashable, Sendable {
    public var `default`: Double
    public var presets: [Double]
    public var range: MoneyRange

    public init(default: Double, presets: [Double], range: MoneyRange) {
        self.default = `default`
        self.presets = presets
        self.range = range
    }

    enum CodingKeys: String, CodingKey {
        case `default`
        case presets
        case range
    }
}

public struct LowBalanceAlertSettings: Codable, Hashable, Sendable {
    public var enabled: Bool
    public var threshold: Double?

    public init(enabled: Bool, threshold: Double? = nil) {
        self.enabled = enabled
        self.threshold = threshold
    }

    enum CodingKeys: String, CodingKey {
        case enabled
        case threshold
    }
}

public struct LowBalanceAlertView: Codable, Hashable, Sendable {
    public var enabled: Bool
    public var threshold: Double

    public init(enabled: Bool, threshold: Double) {
        self.enabled = enabled
        self.threshold = threshold
    }

    enum CodingKeys: String, CodingKey {
        case enabled
        case threshold
    }
}

public struct ManyFailure: Codable, Hashable, Sendable {
    public var code: ErrorCode
    public var id: String
    public var message: String

    public init(code: ErrorCode, id: String, message: String) {
        self.code = code
        self.id = id
        self.message = message
    }

    enum CodingKeys: String, CodingKey {
        case code
        case id
        case message
    }
}

public struct ManyIds: Codable, Hashable, Sendable {
    public var ids: [String]

    public init(ids: [String]) {
        self.ids = ids
    }

    enum CodingKeys: String, CodingKey {
        case ids
    }
}

public struct ManyResult: Codable, Hashable, Sendable {
    public var done: [String]
    public var failed: [ManyFailure]

    public init(done: [String], failed: [ManyFailure]) {
        self.done = done
        self.failed = failed
    }

    enum CodingKeys: String, CodingKey {
        case done
        case failed
    }
}

public struct MeGetResponseWorkspace: Codable, Hashable, Sendable {
    public var iconUrl: String?
    public var id: String
    public var name: String
    public var personal: Bool

    public init(id: String, name: String, personal: Bool, iconUrl: String? = nil) {
        self.iconUrl = iconUrl
        self.id = id
        self.name = name
        self.personal = personal
    }

    enum CodingKeys: String, CodingKey {
        case iconUrl
        case id
        case name
        case personal
    }
}

public struct MediaSummary: Codable, Hashable, Sendable {
    public var bytes: Int
    public var codec: String
    public var container: String
    public var durationS: Double?
    public var kind: String
    public var state: String

    public init(bytes: Int, codec: String, container: String, kind: String, state: String, durationS: Double? = nil) {
        self.bytes = bytes
        self.codec = codec
        self.container = container
        self.durationS = durationS
        self.kind = kind
        self.state = state
    }

    enum CodingKeys: String, CodingKey {
        case bytes
        case codec
        case container
        case durationS
        case kind
        case state
    }
}

public struct MetadataField: Codable, Hashable, Sendable {
    public var capture: Capture?
    public var captureSet: Bool?
    public var description: String?
    public var icon: String?
    public var iconSvg: String?
    public var id: String
    public var key: String
    public var label: String
    public var options: [String]?
    public var position: Int
    public var `public`: Bool
    public var system: Bool
    public var type: FieldType
    public var uses: Int?

    public init(id: String, key: String, label: String, position: Int, public: Bool, system: Bool, type: FieldType, capture: Capture? = nil, captureSet: Bool? = nil, description: String? = nil, icon: String? = nil, iconSvg: String? = nil, options: [String]? = nil, uses: Int? = nil) {
        self.capture = capture
        self.captureSet = captureSet
        self.description = description
        self.icon = icon
        self.iconSvg = iconSvg
        self.id = id
        self.key = key
        self.label = label
        self.options = options
        self.position = position
        self.public = `public`
        self.system = system
        self.type = type
        self.uses = uses
    }

    enum CodingKeys: String, CodingKey {
        case capture
        case captureSet
        case description
        case icon
        case iconSvg
        case id
        case key
        case label
        case options
        case position
        case `public`
        case system
        case type
        case uses
    }
}

public struct MetadataFieldList: Codable, Hashable, Sendable {
    public var fields: [MetadataField]

    public init(fields: [MetadataField]) {
        self.fields = fields
    }

    enum CodingKeys: String, CodingKey {
        case fields
    }
}

public struct MetadataFieldTypeInfo: Codable, Hashable, Sendable {
    public var description: String
    public var hasOptions: Bool
    public var icon: String
    public var iconSvg: String
    public var label: String
    public var type: FieldType

    public init(description: String, hasOptions: Bool, icon: String, iconSvg: String, label: String, type: FieldType) {
        self.description = description
        self.hasOptions = hasOptions
        self.icon = icon
        self.iconSvg = iconSvg
        self.label = label
        self.type = type
    }

    enum CodingKeys: String, CodingKey {
        case description
        case hasOptions
        case icon
        case iconSvg
        case label
        case type
    }
}

public struct MetadataFieldTypeList: Codable, Hashable, Sendable {
    public var types: [MetadataFieldTypeInfo]

    public init(types: [MetadataFieldTypeInfo]) {
        self.types = types
    }

    enum CodingKeys: String, CodingKey {
        case types
    }
}

public struct MetadataIcon: Codable, Hashable, Sendable {
    public var name: String
    public var svg: String

    public init(name: String, svg: String) {
        self.name = name
        self.svg = svg
    }

    enum CodingKeys: String, CodingKey {
        case name
        case svg
    }
}

public struct MetadataIconList: Codable, Hashable, Sendable {
    public var icons: [MetadataIcon]

    public init(icons: [MetadataIcon]) {
        self.icons = icons
    }

    enum CodingKeys: String, CodingKey {
        case icons
    }
}

public struct MetadataPatch: Codable, Hashable, Sendable {
    public var custom: [String: JSONValue]?
    public var description: String?
    public var episode: Double?
    public var event: String?
    public var externalId: String?
    public var externalUrl: String?
    public var license: String?
    public var location: String?
    public var recordedAt: String?

    public init(custom: [String: JSONValue]? = nil, description: String? = nil, episode: Double? = nil, event: String? = nil, externalId: String? = nil, externalUrl: String? = nil, license: String? = nil, location: String? = nil, recordedAt: String? = nil) {
        self.custom = custom
        self.description = description
        self.episode = episode
        self.event = event
        self.externalId = externalId
        self.externalUrl = externalUrl
        self.license = license
        self.location = location
        self.recordedAt = recordedAt
    }

    enum CodingKeys: String, CodingKey {
        case custom
        case description
        case episode
        case event
        case externalId
        case externalUrl
        case license
        case location
        case recordedAt
    }
}

public struct MetadataValue: Codable, Hashable, Sendable {
    public var lastUsedAt: String
    public var lastWriter: MetadataWriter?
    public var uses: Int
    public var value: String

    public init(lastUsedAt: String, uses: Int, value: String, lastWriter: MetadataWriter? = nil) {
        self.lastUsedAt = lastUsedAt
        self.lastWriter = lastWriter
        self.uses = uses
        self.value = value
    }

    enum CodingKeys: String, CodingKey {
        case lastUsedAt
        case lastWriter
        case uses
        case value
    }
}

public struct MetadataValueList: Codable, Hashable, Sendable {
    public var values: [MetadataValue]

    public init(values: [MetadataValue]) {
        self.values = values
    }

    enum CodingKeys: String, CodingKey {
        case values
    }
}

public struct MoneyRange: Codable, Hashable, Sendable {
    public var max: Double
    public var min: Double

    public init(max: Double, min: Double) {
        self.max = max
        self.min = min
    }

    enum CodingKeys: String, CodingKey {
        case max
        case min
    }
}

public struct MonthlyCreditView: Codable, Hashable, Sendable {
    public var granted: Double
    public var grantedAt: String
    public var remaining: Double
    public var renewsAt: String?
    public var used: Double

    public init(granted: Double, grantedAt: String, remaining: Double, used: Double, renewsAt: String? = nil) {
        self.granted = granted
        self.grantedAt = grantedAt
        self.remaining = remaining
        self.renewsAt = renewsAt
        self.used = used
    }

    enum CodingKeys: String, CodingKey {
        case granted
        case grantedAt
        case remaining
        case renewsAt
        case used
    }
}

public struct NameSpeaker: Codable, Hashable, Sendable {
    public var name: String?

    public init(name: String? = nil) {
        self.name = name
    }

    enum CodingKeys: String, CodingKey {
        case name
    }
}

public struct NextPayment: Codable, Hashable, Sendable {
    public var amount: Double
    public var at: String
    public var cancelBefore: String

    public init(amount: Double, at: String, cancelBefore: String) {
        self.amount = amount
        self.at = at
        self.cancelBefore = cancelBefore
    }

    enum CodingKeys: String, CodingKey {
        case amount
        case at
        case cancelBefore
    }
}

public struct NotionDestination: Codable, Hashable, Sendable {
    public var icon: String?
    public var id: String
    public var kind: String
    public var title: String

    public init(id: String, kind: String, title: String, icon: String? = nil) {
        self.icon = icon
        self.id = id
        self.kind = kind
        self.title = title
    }

    enum CodingKeys: String, CodingKey {
        case icon
        case id
        case kind
        case title
    }
}

public struct NotionDestinationList: Codable, Hashable, Sendable {
    public var destinations: [NotionDestination]

    public init(destinations: [NotionDestination]) {
        self.destinations = destinations
    }

    enum CodingKeys: String, CodingKey {
        case destinations
    }
}

public struct NotionLanguage: Codable, Hashable, Sendable {
    public var code: String
    public var name: String

    public init(code: String, name: String) {
        self.code = code
        self.name = name
    }

    enum CodingKeys: String, CodingKey {
        case code
        case name
    }
}

public struct NotionSections: Codable, Hashable, Sendable {
    public var actionItems: Bool?
    public var keyPoints: Bool?
    public var speakers: Bool?
    public var summary: Bool?
    public var timestamps: Bool?
    public var transcript: Bool?

    public init(actionItems: Bool? = nil, keyPoints: Bool? = nil, speakers: Bool? = nil, summary: Bool? = nil, timestamps: Bool? = nil, transcript: Bool? = nil) {
        self.actionItems = actionItems
        self.keyPoints = keyPoints
        self.speakers = speakers
        self.summary = summary
        self.timestamps = timestamps
        self.transcript = transcript
    }

    enum CodingKeys: String, CodingKey {
        case actionItems
        case keyPoints
        case speakers
        case summary
        case timestamps
        case transcript
    }
}

public struct NotionSend: Codable, Hashable, Sendable {
    public var auto: Bool
    public var error: String?
    public var id: String
    public var sentAt: String?
    public var state: String
    public var targetTitle: String?
    public var url: String?

    public init(auto: Bool, id: String, state: String, error: String? = nil, sentAt: String? = nil, targetTitle: String? = nil, url: String? = nil) {
        self.auto = auto
        self.error = error
        self.id = id
        self.sentAt = sentAt
        self.state = state
        self.targetTitle = targetTitle
        self.url = url
    }

    enum CodingKeys: String, CodingKey {
        case auto
        case error
        case id
        case sentAt
        case state
        case targetTitle
        case url
    }
}

public struct NotionSendOptions: Codable, Hashable, Sendable {
    public var include: NotionSections?
    public var langs: [String]?
    public var mode: NotionPageMode?
    public var update: Bool?

    public init(include: NotionSections? = nil, langs: [String]? = nil, mode: NotionPageMode? = nil, update: Bool? = nil) {
        self.include = include
        self.langs = langs
        self.mode = mode
        self.update = update
    }

    enum CodingKeys: String, CodingKey {
        case include
        case langs
        case mode
        case update
    }
}

public struct NotionSendRequest: Codable, Hashable, Sendable {
    public var options: NotionSendOptions?
    public var target: NotionTarget

    public init(target: NotionTarget, options: NotionSendOptions? = nil) {
        self.options = options
        self.target = target
    }

    enum CodingKeys: String, CodingKey {
        case options
        case target
    }
}

public struct NotionSendStatus: Codable, Hashable, Sendable {
    public var languages: [NotionLanguage]
    public var sent: NotionSend?

    public init(languages: [NotionLanguage], sent: NotionSend? = nil) {
        self.languages = languages
        self.sent = sent
    }

    enum CodingKeys: String, CodingKey {
        case languages
        case sent
    }
}

public struct NotionStatus: Codable, Hashable, Sendable {
    public var autoSend: Bool
    public var canEdit: Bool
    public var connected: Bool
    public var connectedAt: String?
    public var enabled: Bool
    public var lost: Bool
    public var target: NotionTarget?
    public var workspaceIcon: String?
    public var workspaceName: String?

    public init(autoSend: Bool, canEdit: Bool, connected: Bool, enabled: Bool, lost: Bool, connectedAt: String? = nil, target: NotionTarget? = nil, workspaceIcon: String? = nil, workspaceName: String? = nil) {
        self.autoSend = autoSend
        self.canEdit = canEdit
        self.connected = connected
        self.connectedAt = connectedAt
        self.enabled = enabled
        self.lost = lost
        self.target = target
        self.workspaceIcon = workspaceIcon
        self.workspaceName = workspaceName
    }

    enum CodingKeys: String, CodingKey {
        case autoSend
        case canEdit
        case connected
        case connectedAt
        case enabled
        case lost
        case target
        case workspaceIcon
        case workspaceName
    }
}

public struct NotionTarget: Codable, Hashable, Sendable {
    public var id: String
    public var kind: String
    public var title: String?

    public init(id: String, kind: String, title: String? = nil) {
        self.id = id
        self.kind = kind
        self.title = title
    }

    enum CodingKeys: String, CodingKey {
        case id
        case kind
        case title
    }
}

public struct OpenSpeakerInvite: Codable, Hashable, Sendable {
    public var email: String?
    public var expired: Bool
    public var expiresAt: String
    public var inviterName: String
    public var maxSeconds: Double
    public var minSeconds: Double
    public var readText: String
    public var speakerName: String

    public init(expired: Bool, expiresAt: String, inviterName: String, maxSeconds: Double, minSeconds: Double, readText: String, speakerName: String, email: String? = nil) {
        self.email = email
        self.expired = expired
        self.expiresAt = expiresAt
        self.inviterName = inviterName
        self.maxSeconds = maxSeconds
        self.minSeconds = minSeconds
        self.readText = readText
        self.speakerName = speakerName
    }

    enum CodingKeys: String, CodingKey {
        case email
        case expired
        case expiresAt
        case inviterName
        case maxSeconds
        case minSeconds
        case readText
        case speakerName
    }
}

public struct PageMedia: Codable, Hashable, Sendable {
    public var kind: LinkKind
    public var title: String?
    public var url: String

    public init(kind: LinkKind, url: String, title: String? = nil) {
        self.kind = kind
        self.title = title
        self.url = url
    }

    enum CodingKeys: String, CodingKey {
        case kind
        case title
        case url
    }
}

public struct Passage: Codable, Hashable, Sendable {
    public var mediaEnd: Double
    public var mediaStart: Double
    public var text: String

    public init(mediaEnd: Double, mediaStart: Double, text: String) {
        self.mediaEnd = mediaEnd
        self.mediaStart = mediaStart
        self.text = text
    }

    enum CodingKeys: String, CodingKey {
        case mediaEnd
        case mediaStart
        case text
    }
}

public struct PatchSpeaker: Codable, Hashable, Sendable {
    public var color: String?
    public var consent: Bool?
    public var draft: Bool?
    public var enabled: Bool?
    public var gender: String?
    public var library: Bool?
    public var name: String?

    public init(color: String? = nil, consent: Bool? = nil, draft: Bool? = nil, enabled: Bool? = nil, gender: String? = nil, library: Bool? = nil, name: String? = nil) {
        self.color = color
        self.consent = consent
        self.draft = draft
        self.enabled = enabled
        self.gender = gender
        self.library = library
        self.name = name
    }

    enum CodingKeys: String, CodingKey {
        case color
        case consent
        case draft
        case enabled
        case gender
        case library
        case name
    }
}

public struct Payment: Codable, Hashable, Sendable {
    public var amount: Double
    public var at: String
    public var businessPurchase: Bool
    public var description: String
    public var document: String?
    public var id: String
    public var kind: String
    public var status: String
    public var store: String?
    public var storePrice: StorePrice?
    public var taxId: String?

    public init(amount: Double, at: String, businessPurchase: Bool, description: String, id: String, kind: String, status: String, document: String? = nil, store: String? = nil, storePrice: StorePrice? = nil, taxId: String? = nil) {
        self.amount = amount
        self.at = at
        self.businessPurchase = businessPurchase
        self.description = description
        self.document = document
        self.id = id
        self.kind = kind
        self.status = status
        self.store = store
        self.storePrice = storePrice
        self.taxId = taxId
    }

    enum CodingKeys: String, CodingKey {
        case amount
        case at
        case businessPurchase
        case description
        case document
        case id
        case kind
        case status
        case store
        case storePrice
        case taxId
    }
}

public struct PaymentDocument: Codable, Hashable, Sendable {
    public var pending: Bool?
    public var url: String?

    public init(pending: Bool? = nil, url: String? = nil) {
        self.pending = pending
        self.url = url
    }

    enum CodingKeys: String, CodingKey {
        case pending
        case url
    }
}

public struct PaymentMethodList: Codable, Hashable, Sendable {
    public var methods: [PaymentMethodView]

    public init(methods: [PaymentMethodView]) {
        self.methods = methods
    }

    enum CodingKeys: String, CodingKey {
        case methods
    }
}

public struct PaymentMethodView: Codable, Hashable, Sendable {
    public var brand: String
    public var declined: Bool
    public var expMonth: Int?
    public var expYear: Int?
    public var id: String
    public var isDefault: Bool
    public var last4: String
    public var wallet: String?

    public init(brand: String, declined: Bool, id: String, isDefault: Bool, last4: String, expMonth: Int? = nil, expYear: Int? = nil, wallet: String? = nil) {
        self.brand = brand
        self.declined = declined
        self.expMonth = expMonth
        self.expYear = expYear
        self.id = id
        self.isDefault = isDefault
        self.last4 = last4
        self.wallet = wallet
    }

    enum CodingKeys: String, CodingKey {
        case brand
        case declined
        case expMonth
        case expYear
        case id
        case isDefault
        case last4
        case wallet
    }
}

public struct PaymentPage: Codable, Hashable, Sendable {
    public var nextCursor: String?
    public var payments: [Payment]

    public init(payments: [Payment], nextCursor: String? = nil) {
        self.nextCursor = nextCursor
        self.payments = payments
    }

    enum CodingKeys: String, CodingKey {
        case nextCursor
        case payments
    }
}

public struct PendingChange: Codable, Hashable, Sendable {
    public var afterDate: String?
    public var appliesAt: String
    public var belowZeroLimitChanges: Bool
    public var cancelBefore: String?
    public var changes: String
    public var price: PriceChange?
    public var rates: Rates
    public var refundDeadline: String?
    public var refundWindowOpen: Bool
    public var renewalOn: String?

    public init(appliesAt: String, belowZeroLimitChanges: Bool, changes: String, rates: Rates, refundWindowOpen: Bool, afterDate: String? = nil, cancelBefore: String? = nil, price: PriceChange? = nil, refundDeadline: String? = nil, renewalOn: String? = nil) {
        self.afterDate = afterDate
        self.appliesAt = appliesAt
        self.belowZeroLimitChanges = belowZeroLimitChanges
        self.cancelBefore = cancelBefore
        self.changes = changes
        self.price = price
        self.rates = rates
        self.refundDeadline = refundDeadline
        self.refundWindowOpen = refundWindowOpen
        self.renewalOn = renewalOn
    }

    enum CodingKeys: String, CodingKey {
        case afterDate
        case appliesAt
        case belowZeroLimitChanges
        case cancelBefore
        case changes
        case price
        case rates
        case refundDeadline
        case refundWindowOpen
        case renewalOn
    }
}

public struct PendingInterval: Codable, Hashable, Sendable {
    public var appliesAt: String?
    public var cancelBefore: String?
    public var interval: String

    public init(interval: String, appliesAt: String? = nil, cancelBefore: String? = nil) {
        self.appliesAt = appliesAt
        self.cancelBefore = cancelBefore
        self.interval = interval
    }

    enum CodingKeys: String, CodingKey {
        case appliesAt
        case cancelBefore
        case interval
    }
}

public struct PendingPayment: Codable, Hashable, Sendable {
    public var amount: Double
    public var kind: String
    public var since: String

    public init(amount: Double, kind: String, since: String) {
        self.amount = amount
        self.kind = kind
        self.since = since
    }

    enum CodingKeys: String, CodingKey {
        case amount
        case kind
        case since
    }
}

public struct PickedSamples: Codable, Hashable, Sendable {
    public var enough: Bool
    public var neededS: Double
    public var pitchedS: Double
    public var seconds: Double

    public init(enough: Bool, neededS: Double, pitchedS: Double, seconds: Double) {
        self.enough = enough
        self.neededS = neededS
        self.pitchedS = pitchedS
        self.seconds = seconds
    }

    enum CodingKeys: String, CodingKey {
        case enough
        case neededS
        case pitchedS
        case seconds
    }
}

public struct Ping: Codable, Hashable, Sendable {
    public var type: String

    public init() {
        self.type = "ping"
    }

    enum CodingKeys: String, CodingKey {
        case type
    }
}

public struct PlanList: Codable, Hashable, Sendable {
    public var autoTopUp: AutoTopUpChoices
    public var downgradeKeepDays: Int
    public var enabled: Bool
    public var lowBalanceAlert: LowBalanceAlertChoices
    public var plans: [PlanListing]
    public var signupCredit: Double
    public var topUpAmounts: [Double]
    public var topUpRange: MoneyRange

    public init(autoTopUp: AutoTopUpChoices, downgradeKeepDays: Int, enabled: Bool, lowBalanceAlert: LowBalanceAlertChoices, plans: [PlanListing], signupCredit: Double, topUpAmounts: [Double], topUpRange: MoneyRange) {
        self.autoTopUp = autoTopUp
        self.downgradeKeepDays = downgradeKeepDays
        self.enabled = enabled
        self.lowBalanceAlert = lowBalanceAlert
        self.plans = plans
        self.signupCredit = signupCredit
        self.topUpAmounts = topUpAmounts
        self.topUpRange = topUpRange
    }

    enum CodingKeys: String, CodingKey {
        case autoTopUp
        case downgradeKeepDays
        case enabled
        case lowBalanceAlert
        case plans
        case signupCredit
        case topUpAmounts
        case topUpRange
    }
}

public struct PlanListing: Codable, Hashable, Sendable {
    public var belowZeroLimitOn: Bool
    public var billedExternally: Bool
    public var features: JSONValue
    public var id: String
    public var kind: String
    public var limits: Limits2
    public var monthlyCredit: Double
    public var name: String
    public var priceMonth: Double
    public var priceYear: Double
    public var rates: Rates
    public var warmStart: String

    public init(belowZeroLimitOn: Bool, billedExternally: Bool, features: JSONValue, id: String, kind: String, limits: Limits2, monthlyCredit: Double, name: String, priceMonth: Double, priceYear: Double, rates: Rates, warmStart: String) {
        self.belowZeroLimitOn = belowZeroLimitOn
        self.billedExternally = billedExternally
        self.features = features
        self.id = id
        self.kind = kind
        self.limits = limits
        self.monthlyCredit = monthlyCredit
        self.name = name
        self.priceMonth = priceMonth
        self.priceYear = priceYear
        self.rates = rates
        self.warmStart = warmStart
    }

    enum CodingKeys: String, CodingKey {
        case belowZeroLimitOn
        case billedExternally
        case features
        case id
        case kind
        case limits
        case monthlyCredit
        case name
        case priceMonth
        case priceYear
        case rates
        case warmStart
    }
}

public struct PlanRef: Codable, Hashable, Sendable {
    public var id: String
    public var kind: String
    public var name: String

    public init(id: String, kind: String, name: String) {
        self.id = id
        self.kind = kind
        self.name = name
    }

    enum CodingKeys: String, CodingKey {
        case id
        case kind
        case name
    }
}

public struct PortalLink: Codable, Hashable, Sendable {
    public var url: String

    public init(url: String) {
        self.url = url
    }

    enum CodingKeys: String, CodingKey {
        case url
    }
}

public struct PriceChange: Codable, Hashable, Sendable {
    public var from: Double
    public var interval: String
    public var to: Double

    public init(from: Double, interval: String, to: Double) {
        self.from = from
        self.interval = interval
        self.to = to
    }

    enum CodingKeys: String, CodingKey {
        case from
        case interval
        case to
    }
}

public struct PromoCodeView: Codable, Hashable, Sendable {
    public var bonusCredit: Double?
    public var code: String
    public var description: String
    public var firstPaymentDiscount: Double?

    public init(code: String, description: String, bonusCredit: Double? = nil, firstPaymentDiscount: Double? = nil) {
        self.bonusCredit = bonusCredit
        self.code = code
        self.description = description
        self.firstPaymentDiscount = firstPaymentDiscount
    }

    enum CodingKeys: String, CodingKey {
        case bonusCredit
        case code
        case description
        case firstPaymentDiscount
    }
}

public struct PublishGrant: Codable, Hashable, Sendable {
    public var expiresAt: String?
    public var sessionId: String?
    public var streamUrl: String?
    public var transcription: Transcription

    public init(transcription: Transcription, expiresAt: String? = nil, sessionId: String? = nil, streamUrl: String? = nil) {
        self.expiresAt = expiresAt
        self.sessionId = sessionId
        self.streamUrl = streamUrl
        self.transcription = transcription
    }

    enum CodingKeys: String, CodingKey {
        case expiresAt
        case sessionId
        case streamUrl
        case transcription
    }
}

public struct PublisherInfo: Codable, Hashable, Sendable {
    public var attached: Bool
    public var leaseExpiresAt: String?
    public var machineId: String?

    public init(attached: Bool, leaseExpiresAt: String? = nil, machineId: String? = nil) {
        self.attached = attached
        self.leaseExpiresAt = leaseExpiresAt
        self.machineId = machineId
    }

    enum CodingKeys: String, CodingKey {
        case attached
        case leaseExpiresAt
        case machineId
    }
}

public struct Rates: Codable, Hashable, Sendable {
    public var filePerHour: Double
    public var livePerHour: Double
    public var minimumSeconds: Int

    public init(filePerHour: Double, livePerHour: Double, minimumSeconds: Int) {
        self.filePerHour = filePerHour
        self.livePerHour = livePerHour
        self.minimumSeconds = minimumSeconds
    }

    enum CodingKeys: String, CodingKey {
        case filePerHour
        case livePerHour
        case minimumSeconds
    }
}

public struct RecordingBackgroundParts: Codable, Hashable, Sendable {
    public var expiresAt: String?
    public var fromS: Double?
    public var parts: [BackgroundPart]?
    public var reset: Bool?
    public var sealed: Bool?
    public var transcriptionId: String
    public var type: String
    public var untilS: Double

    public init(transcriptionId: String, untilS: Double, expiresAt: String? = nil, fromS: Double? = nil, parts: [BackgroundPart]? = nil, reset: Bool? = nil, sealed: Bool? = nil) {
        self.expiresAt = expiresAt
        self.fromS = fromS
        self.parts = parts
        self.reset = reset
        self.sealed = sealed
        self.transcriptionId = transcriptionId
        self.type = "recording.backgroundParts"
        self.untilS = untilS
    }

    enum CodingKeys: String, CodingKey {
        case expiresAt
        case fromS
        case parts
        case reset
        case sealed
        case transcriptionId
        case type
        case untilS
    }
}

public struct RecordingExpiring: Codable, Hashable, Sendable {
    public var byPlan: Bool?
    public var endsInS: Double
    public var limitS: Int?
    public var planName: String?
    public var transcriptionId: String
    public var type: String
    public var upgradeExtends: Bool?
    public var upgradeLimitS: Int?
    public var upgradePlan: String?

    public init(endsInS: Double, transcriptionId: String, byPlan: Bool? = nil, limitS: Int? = nil, planName: String? = nil, upgradeExtends: Bool? = nil, upgradeLimitS: Int? = nil, upgradePlan: String? = nil) {
        self.byPlan = byPlan
        self.endsInS = endsInS
        self.limitS = limitS
        self.planName = planName
        self.transcriptionId = transcriptionId
        self.type = "recording.expiring"
        self.upgradeExtends = upgradeExtends
        self.upgradeLimitS = upgradeLimitS
        self.upgradePlan = upgradePlan
    }

    enum CodingKeys: String, CodingKey {
        case byPlan
        case endsInS
        case limitS
        case planName
        case transcriptionId
        case type
        case upgradeExtends
        case upgradeLimitS
        case upgradePlan
    }
}

public struct RecordingExtended: Codable, Hashable, Sendable {
    public var endsInS: Double
    public var limitS: Int
    public var planName: String?
    public var transcriptionId: String
    public var type: String

    public init(endsInS: Double, limitS: Int, transcriptionId: String, planName: String? = nil) {
        self.endsInS = endsInS
        self.limitS = limitS
        self.planName = planName
        self.transcriptionId = transcriptionId
        self.type = "recording.extended"
    }

    enum CodingKeys: String, CodingKey {
        case endsInS
        case limitS
        case planName
        case transcriptionId
        case type
    }
}

public struct RecordingMedia: Codable, Hashable, Sendable {
    public var kind: String
    public var state: String
    public var transcriptionId: String
    public var type: String

    public init(kind: String, state: String, transcriptionId: String) {
        self.kind = kind
        self.state = state
        self.transcriptionId = transcriptionId
        self.type = "recording.media"
    }

    enum CodingKeys: String, CodingKey {
        case kind
        case state
        case transcriptionId
        case type
    }
}

public struct RecordingSettings: Codable, Hashable, Sendable {
    public var settings: JSONValue
    public var transcriptionId: String
    public var type: String

    public init(settings: JSONValue, transcriptionId: String) {
        self.settings = settings
        self.transcriptionId = transcriptionId
        self.type = "recording.settings"
    }

    enum CodingKeys: String, CodingKey {
        case settings
        case transcriptionId
        case type
    }
}

public struct RecordingSilence: Codable, Hashable, Sendable {
    public var endsInS: Double?
    public var maxSilenceS: Int?
    public var pausesInS: Double
    public var silentS: Double
    public var transcriptionId: String
    public var type: String

    public init(pausesInS: Double, silentS: Double, transcriptionId: String, endsInS: Double? = nil, maxSilenceS: Int? = nil) {
        self.endsInS = endsInS
        self.maxSilenceS = maxSilenceS
        self.pausesInS = pausesInS
        self.silentS = silentS
        self.transcriptionId = transcriptionId
        self.type = "recording.silence"
    }

    enum CodingKeys: String, CodingKey {
        case endsInS
        case maxSilenceS
        case pausesInS
        case silentS
        case transcriptionId
        case type
    }
}

public struct ReplySupportTicket: Codable, Hashable, Sendable {
    public var message: String

    public init(message: String) {
        self.message = message
    }

    enum CodingKeys: String, CodingKey {
        case message
    }
}

public struct RetranscribeLine: Codable, Hashable, Sendable {
    public var lang: String
    public var seqs: [Int]

    public init(lang: String, seqs: [Int]) {
        self.lang = lang
        self.seqs = seqs
    }

    enum CodingKeys: String, CodingKey {
        case lang
        case seqs
    }
}

public struct RtmpStatus: Codable, Hashable, Sendable {
    public var audio: String?
    public var enabled: Bool
    public var live: Bool
    public var maskedStreamKey: String
    public var monitorUrl: String
    public var serverUrl: String
    public var streamKey: String?

    public init(enabled: Bool, live: Bool, maskedStreamKey: String, monitorUrl: String, serverUrl: String, audio: String? = nil, streamKey: String? = nil) {
        self.audio = audio
        self.enabled = enabled
        self.live = live
        self.maskedStreamKey = maskedStreamKey
        self.monitorUrl = monitorUrl
        self.serverUrl = serverUrl
        self.streamKey = streamKey
    }

    enum CodingKeys: String, CodingKey {
        case audio
        case enabled
        case live
        case maskedStreamKey
        case monitorUrl
        case serverUrl
        case streamKey
    }
}

public struct SampleCandidate: Codable, Hashable, Sendable {
    public var chosen: Bool
    public var end: Double
    public var snrDb: Double?
    public var speechS: Double?
    public var start: Double
    public var text: String
    public var voiced: Double?
    public var warning: SampleWarning?

    public init(chosen: Bool, end: Double, start: Double, text: String, snrDb: Double? = nil, speechS: Double? = nil, voiced: Double? = nil, warning: SampleWarning? = nil) {
        self.chosen = chosen
        self.end = end
        self.snrDb = snrDb
        self.speechS = speechS
        self.start = start
        self.text = text
        self.voiced = voiced
        self.warning = warning
    }

    enum CodingKeys: String, CodingKey {
        case chosen
        case end
        case snrDb
        case speechS
        case start
        case text
        case voiced
        case warning
    }
}

public struct SampleSpan: Codable, Hashable, Sendable {
    public var end: Double
    public var start: Double

    public init(end: Double, start: Double) {
        self.end = end
        self.start = start
    }

    enum CodingKeys: String, CodingKey {
        case end
        case start
    }
}

public struct ScheduledEnd: Codable, Hashable, Sendable {
    public var at: String
    public var reason: String
    public var returnPlan: String?
    public var unusedPeriodRefunded: Bool

    public init(at: String, reason: String, unusedPeriodRefunded: Bool, returnPlan: String? = nil) {
        self.at = at
        self.reason = reason
        self.returnPlan = returnPlan
        self.unusedPeriodRefunded = unusedPeriodRefunded
    }

    enum CodingKeys: String, CodingKey {
        case at
        case reason
        case returnPlan
        case unusedPeriodRefunded
    }
}

public struct Script: Codable, Hashable, Sendable {
    public var broadcastId: String?
    public var createdAt: String
    public var id: String
    public var locked: Bool
    public var scheduledAt: String?
    public var startedTranscriptionId: String?
    public var text: String
    public var transcriptionId: String?
    public var updatedAt: String
    public var wordCount: Int

    public init(createdAt: String, id: String, locked: Bool, text: String, updatedAt: String, wordCount: Int, broadcastId: String? = nil, scheduledAt: String? = nil, startedTranscriptionId: String? = nil, transcriptionId: String? = nil) {
        self.broadcastId = broadcastId
        self.createdAt = createdAt
        self.id = id
        self.locked = locked
        self.scheduledAt = scheduledAt
        self.startedTranscriptionId = startedTranscriptionId
        self.text = text
        self.transcriptionId = transcriptionId
        self.updatedAt = updatedAt
        self.wordCount = wordCount
    }

    enum CodingKeys: String, CodingKey {
        case broadcastId
        case createdAt
        case id
        case locked
        case scheduledAt
        case startedTranscriptionId
        case text
        case transcriptionId
        case updatedAt
        case wordCount
    }
}

public struct SearchHit: Codable, Hashable, Sendable {
    public var linkCode: String
    public var linkName: String
    public var live: Bool
    public var matches: [[Int]]?
    public var mediaStart: Double
    public var recordedAt: String?
    public var rendered: String?
    public var score: Double
    public var sentenceId: Int
    public var shareCode: String?
    public var speaker: Int
    public var text: String
    public var transcriptionId: String
    public var wallStart: Double

    public init(linkCode: String, linkName: String, live: Bool, mediaStart: Double, score: Double, sentenceId: Int, speaker: Int, text: String, transcriptionId: String, wallStart: Double, matches: [[Int]]? = nil, recordedAt: String? = nil, rendered: String? = nil, shareCode: String? = nil) {
        self.linkCode = linkCode
        self.linkName = linkName
        self.live = live
        self.matches = matches
        self.mediaStart = mediaStart
        self.recordedAt = recordedAt
        self.rendered = rendered
        self.score = score
        self.sentenceId = sentenceId
        self.shareCode = shareCode
        self.speaker = speaker
        self.text = text
        self.transcriptionId = transcriptionId
        self.wallStart = wallStart
    }

    enum CodingKeys: String, CodingKey {
        case linkCode
        case linkName
        case live
        case matches
        case mediaStart
        case recordedAt
        case rendered
        case score
        case sentenceId
        case shareCode
        case speaker
        case text
        case transcriptionId
        case wallStart
    }
}

public struct SearchResults: Codable, Hashable, Sendable {
    public var absentWords: [String]?
    public var hits: [SearchHit]
    public var more: Bool?
    public var query: String
    public var queryEn: String

    public init(hits: [SearchHit], query: String, queryEn: String, absentWords: [String]? = nil, more: Bool? = nil) {
        self.absentWords = absentWords
        self.hits = hits
        self.more = more
        self.query = query
        self.queryEn = queryEn
    }

    enum CodingKeys: String, CodingKey {
        case absentWords
        case hits
        case more
        case query
        case queryEn
    }
}

public struct SegmentView: Codable, Hashable, Sendable {
    public var confidence: Double?
    public var corrected: Bool
    public var decoder: String?
    public var end: Double
    public var gapBefore: Double?
    public var language: String?
    public var latencyS: Double?
    public var scriptFrom: Int?
    public var scriptPos: Int?
    public var seq: Int
    public var settled: Bool
    public var speaker: Int
    public var speakerConfidence: Double?
    public var start: Double
    public var suppressed: Bool?
    public var text: String
    public var translations: [String: String]?
    public var unclear: Bool?
    public var wallStart: Double
    public var words: [Word]?

    public init(corrected: Bool, end: Double, seq: Int, settled: Bool, speaker: Int, start: Double, text: String, wallStart: Double, confidence: Double? = nil, decoder: String? = nil, gapBefore: Double? = nil, language: String? = nil, latencyS: Double? = nil, scriptFrom: Int? = nil, scriptPos: Int? = nil, speakerConfidence: Double? = nil, suppressed: Bool? = nil, translations: [String: String]? = nil, unclear: Bool? = nil, words: [Word]? = nil) {
        self.confidence = confidence
        self.corrected = corrected
        self.decoder = decoder
        self.end = end
        self.gapBefore = gapBefore
        self.language = language
        self.latencyS = latencyS
        self.scriptFrom = scriptFrom
        self.scriptPos = scriptPos
        self.seq = seq
        self.settled = settled
        self.speaker = speaker
        self.speakerConfidence = speakerConfidence
        self.start = start
        self.suppressed = suppressed
        self.text = text
        self.translations = translations
        self.unclear = unclear
        self.wallStart = wallStart
        self.words = words
    }

    enum CodingKeys: String, CodingKey {
        case confidence
        case corrected
        case decoder
        case end
        case gapBefore
        case language
        case latencyS
        case scriptFrom
        case scriptPos
        case seq
        case settled
        case speaker
        case speakerConfidence
        case start
        case suppressed
        case text
        case translations
        case unclear
        case wallStart
        case words
    }
}

public struct SentenceOptions: Codable, Hashable, Sendable {
    public var enabled: Bool?
    public var idleCloseS: Double?
    public var provisionalTranslations: Bool?

    public init(enabled: Bool? = nil, idleCloseS: Double? = nil, provisionalTranslations: Bool? = nil) {
        self.enabled = enabled
        self.idleCloseS = idleCloseS
        self.provisionalTranslations = provisionalTranslations
    }

    enum CodingKeys: String, CodingKey {
        case enabled
        case idleCloseS
        case provisionalTranslations
    }
}

public struct SentenceSegment: Codable, Hashable, Sendable {
    public var closeReason: String?
    public var end: Double
    public var language: String?
    public var provisional: Bool?
    public var sentenceId: Int
    public var seqs: [Int]
    public var settled: Bool?
    public var speaker: Int
    public var start: Double
    public var status: SentenceStatus
    public var text: String
    public var translationLatencyS: [String: Double]?
    public var translationSources: [String: String]?
    public var translations: [String: String]?

    public init(end: Double, sentenceId: Int, seqs: [Int], speaker: Int, start: Double, status: SentenceStatus, text: String, closeReason: String? = nil, language: String? = nil, provisional: Bool? = nil, settled: Bool? = nil, translationLatencyS: [String: Double]? = nil, translationSources: [String: String]? = nil, translations: [String: String]? = nil) {
        self.closeReason = closeReason
        self.end = end
        self.language = language
        self.provisional = provisional
        self.sentenceId = sentenceId
        self.seqs = seqs
        self.settled = settled
        self.speaker = speaker
        self.start = start
        self.status = status
        self.text = text
        self.translationLatencyS = translationLatencyS
        self.translationSources = translationSources
        self.translations = translations
    }

    enum CodingKeys: String, CodingKey {
        case closeReason
        case end
        case language
        case provisional
        case sentenceId
        case seqs
        case settled
        case speaker
        case start
        case status
        case text
        case translationLatencyS
        case translationSources
        case translations
    }
}

public struct SentenceView: Codable, Hashable, Sendable {
    public var end: Double
    public var language: String?
    public var provisional: Bool?
    public var sentenceId: Int
    public var seqs: [Int]
    public var settled: Bool
    public var speaker: Int
    public var start: Double
    public var status: String
    public var suppressed: Bool?
    public var text: String
    public var translations: [String: String]?
    public var unclear: Bool?
    public var wallStart: Double

    public init(end: Double, sentenceId: Int, seqs: [Int], settled: Bool, speaker: Int, start: Double, status: String, text: String, wallStart: Double, language: String? = nil, provisional: Bool? = nil, suppressed: Bool? = nil, translations: [String: String]? = nil, unclear: Bool? = nil) {
        self.end = end
        self.language = language
        self.provisional = provisional
        self.sentenceId = sentenceId
        self.seqs = seqs
        self.settled = settled
        self.speaker = speaker
        self.start = start
        self.status = status
        self.suppressed = suppressed
        self.text = text
        self.translations = translations
        self.unclear = unclear
        self.wallStart = wallStart
    }

    enum CodingKeys: String, CodingKey {
        case end
        case language
        case provisional
        case sentenceId
        case seqs
        case settled
        case speaker
        case start
        case status
        case suppressed
        case text
        case translations
        case unclear
        case wallStart
    }
}

public struct ServiceComponent: Codable, Hashable, Sendable {
    public var days: [ServiceDay]
    public var id: String
    public var name: String
    public var since: String?
    public var status: ServiceLevel
    public var uptime: Double?

    public init(days: [ServiceDay], id: String, name: String, status: ServiceLevel, since: String? = nil, uptime: Double? = nil) {
        self.days = days
        self.id = id
        self.name = name
        self.since = since
        self.status = status
        self.uptime = uptime
    }

    enum CodingKeys: String, CodingKey {
        case days
        case id
        case name
        case since
        case status
        case uptime
    }
}

public struct ServiceDay: Codable, Hashable, Sendable {
    public var date: String
    public var uptime: Double?

    public init(date: String, uptime: Double? = nil) {
        self.date = date
        self.uptime = uptime
    }

    enum CodingKeys: String, CodingKey {
        case date
        case uptime
    }
}

public struct ServiceIncident: Codable, Hashable, Sendable {
    public var component: String
    public var endedAt: String?
    public var startedAt: String

    public init(component: String, startedAt: String, endedAt: String? = nil) {
        self.component = component
        self.endedAt = endedAt
        self.startedAt = startedAt
    }

    enum CodingKeys: String, CodingKey {
        case component
        case endedAt
        case startedAt
    }
}

public struct ServiceStatus: Codable, Hashable, Sendable {
    public var checkedAt: String?
    public var components: [ServiceComponent]
    public var incidents: [ServiceIncident]
    public var status: ServiceLevel

    public init(components: [ServiceComponent], incidents: [ServiceIncident], status: ServiceLevel, checkedAt: String? = nil) {
        self.checkedAt = checkedAt
        self.components = components
        self.incidents = incidents
        self.status = status
    }

    enum CodingKeys: String, CodingKey {
        case checkedAt
        case components
        case incidents
        case status
    }
}

public struct SessionDone: Codable, Hashable, Sendable {
    public var reason: DoneReason
    public var stats: SessionStats
    public var type: String

    public init(reason: DoneReason, stats: SessionStats) {
        self.reason = reason
        self.stats = stats
        self.type = "session.done"
    }

    enum CodingKeys: String, CodingKey {
        case reason
        case stats
        case type
    }
}

public struct SessionHeartbeat: Codable, Hashable, Sendable {
    public var type: String

    public init() {
        self.type = "session.heartbeat"
    }

    enum CodingKeys: String, CodingKey {
        case type
    }
}

public struct SessionLoading: Codable, Hashable, Sendable {
    public var stage: LoadingStage
    public var type: String

    public init(stage: LoadingStage) {
        self.stage = stage
        self.type = "session.loading"
    }

    enum CodingKeys: String, CodingKey {
        case stage
        case type
    }
}

public struct SessionOptions: Codable, Hashable, Sendable {
    public var audio: AudioFormat?
    public var events: EventOptions?
    public var identifySpeakers: [KnownSpeaker]?
    public var input: InputOptions?
    public var latencyMode: LatencyMode?
    public var page: CapturePage?
    public var sentences: SentenceOptions?
    public var speakerLabels: SpeakerLabels?
    public var spokenLanguage: String?
    public var translate: [String]?
    public var voice: [String]?
    public var voiceCloning: Bool?

    public init(audio: AudioFormat? = nil, events: EventOptions? = nil, identifySpeakers: [KnownSpeaker]? = nil, input: InputOptions? = nil, latencyMode: LatencyMode? = nil, page: CapturePage? = nil, sentences: SentenceOptions? = nil, speakerLabels: SpeakerLabels? = nil, spokenLanguage: String? = nil, translate: [String]? = nil, voice: [String]? = nil, voiceCloning: Bool? = nil) {
        self.audio = audio
        self.events = events
        self.identifySpeakers = identifySpeakers
        self.input = input
        self.latencyMode = latencyMode
        self.page = page
        self.sentences = sentences
        self.speakerLabels = speakerLabels
        self.spokenLanguage = spokenLanguage
        self.translate = translate
        self.voice = voice
        self.voiceCloning = voiceCloning
    }

    enum CodingKeys: String, CodingKey {
        case audio
        case events
        case identifySpeakers
        case input
        case latencyMode
        case page
        case sentences
        case speakerLabels
        case spokenLanguage
        case translate
        case voice
        case voiceCloning
    }
}

public struct SessionQueued: Codable, Hashable, Sendable {
    public var bufferedS: Double?
    public var droppedS: Double?
    public var position: Int?
    public var type: String
    public var waitedS: Double

    public init(waitedS: Double, bufferedS: Double? = nil, droppedS: Double? = nil, position: Int? = nil) {
        self.bufferedS = bufferedS
        self.droppedS = droppedS
        self.position = position
        self.type = "session.queued"
        self.waitedS = waitedS
    }

    enum CodingKeys: String, CodingKey {
        case bufferedS
        case droppedS
        case position
        case type
        case waitedS
    }
}

public struct SessionReady: Codable, Hashable, Sendable {
    public var heartbeatS: Int?
    public var resumeFrom: Int?
    public var type: String

    public init(heartbeatS: Int? = nil, resumeFrom: Int? = nil) {
        self.heartbeatS = heartbeatS
        self.resumeFrom = resumeFrom
        self.type = "session.ready"
    }

    enum CodingKeys: String, CodingKey {
        case heartbeatS
        case resumeFrom
        case type
    }
}

public struct SessionStats: Codable, Hashable, Sendable {
    public var audioS: Double
    public var processingS: Double
    public var realtimeFactor: Double

    public init(audioS: Double, processingS: Double, realtimeFactor: Double) {
        self.audioS = audioS
        self.processingS = processingS
        self.realtimeFactor = realtimeFactor
    }

    enum CodingKeys: String, CodingKey {
        case audioS
        case processingS
        case realtimeFactor
    }
}

public struct SessionUpdate: Codable, Hashable, Sendable {
    public var latencyMode: LatencyMode?
    public var speakerLabels: SpeakerLabels?
    public var spokenLanguage: String?
    public var translate: [String]?
    public var type: String
    public var voice: [String]?

    public init(latencyMode: LatencyMode? = nil, speakerLabels: SpeakerLabels? = nil, spokenLanguage: String? = nil, translate: [String]? = nil, voice: [String]? = nil) {
        self.latencyMode = latencyMode
        self.speakerLabels = speakerLabels
        self.spokenLanguage = spokenLanguage
        self.translate = translate
        self.type = "session.update"
        self.voice = voice
    }

    enum CodingKeys: String, CodingKey {
        case latencyMode
        case speakerLabels
        case spokenLanguage
        case translate
        case type
        case voice
    }
}

public struct SetConsent: Codable, Hashable, Sendable {
    public var consent: Consent
    public var name: String?

    public init(consent: Consent, name: String? = nil) {
        self.consent = consent
        self.name = name
    }

    enum CodingKeys: String, CodingKey {
        case consent
        case name
    }
}

public struct SetInterval: Codable, Hashable, Sendable {
    public var acceptTerms: Bool?
    public var expectedPrice: Double?
    public var interval: String
    public var noNewWithdrawalPeriodShown: Bool?

    public init(interval: String, acceptTerms: Bool? = nil, expectedPrice: Double? = nil, noNewWithdrawalPeriodShown: Bool? = nil) {
        self.acceptTerms = acceptTerms
        self.expectedPrice = expectedPrice
        self.interval = interval
        self.noNewWithdrawalPeriodShown = noNewWithdrawalPeriodShown
    }

    enum CodingKeys: String, CodingKey {
        case acceptTerms
        case expectedPrice
        case interval
        case noNewWithdrawalPeriodShown
    }
}

public struct SettingLowering: Codable, Hashable, Sendable {
    public var afterDate: String?
    public var appliesAt: String
    public var refundDeadline: String
    public var refundWindowOpen: Bool
    public var renewalOn: String?
    public var to: Int

    public init(appliesAt: String, refundDeadline: String, refundWindowOpen: Bool, to: Int, afterDate: String? = nil, renewalOn: String? = nil) {
        self.afterDate = afterDate
        self.appliesAt = appliesAt
        self.refundDeadline = refundDeadline
        self.refundWindowOpen = refundWindowOpen
        self.renewalOn = renewalOn
        self.to = to
    }

    enum CodingKeys: String, CodingKey {
        case afterDate
        case appliesAt
        case refundDeadline
        case refundWindowOpen
        case renewalOn
        case to
    }
}

public struct Settings: Codable, Hashable, Sendable {
    public var backgroundSound: BackgroundSound?
    public var confidence: ConfidencePolicy?
    public var latencyMode: LatencyMode?
    public var maxDurationS: Int?
    public var maxPauseS: Int?
    public var maxSilenceS: Int?
    public var silenceAutoPauseS: Int?
    public var speakerLabels: SpeakerLabels?
    public var spokenLanguage: String?
    public var summary: Bool?
    public var summaryTranslations: Bool?
    public var title: Bool?
    public var translate: [String]?
    public var translationTiming: TranslationTiming?
    public var translationTts: Bool?
    public var voiceCloning: Bool?
    public var voiceCloningConsent: Bool?

    public init(backgroundSound: BackgroundSound? = nil, confidence: ConfidencePolicy? = nil, latencyMode: LatencyMode? = nil, maxDurationS: Int? = nil, maxPauseS: Int? = nil, maxSilenceS: Int? = nil, silenceAutoPauseS: Int? = nil, speakerLabels: SpeakerLabels? = nil, spokenLanguage: String? = nil, summary: Bool? = nil, summaryTranslations: Bool? = nil, title: Bool? = nil, translate: [String]? = nil, translationTiming: TranslationTiming? = nil, translationTts: Bool? = nil, voiceCloning: Bool? = nil, voiceCloningConsent: Bool? = nil) {
        self.backgroundSound = backgroundSound
        self.confidence = confidence
        self.latencyMode = latencyMode
        self.maxDurationS = maxDurationS
        self.maxPauseS = maxPauseS
        self.maxSilenceS = maxSilenceS
        self.silenceAutoPauseS = silenceAutoPauseS
        self.speakerLabels = speakerLabels
        self.spokenLanguage = spokenLanguage
        self.summary = summary
        self.summaryTranslations = summaryTranslations
        self.title = title
        self.translate = translate
        self.translationTiming = translationTiming
        self.translationTts = translationTts
        self.voiceCloning = voiceCloning
        self.voiceCloningConsent = voiceCloningConsent
    }

    enum CodingKeys: String, CodingKey {
        case backgroundSound
        case confidence
        case latencyMode
        case maxDurationS
        case maxPauseS
        case maxSilenceS
        case silenceAutoPauseS
        case speakerLabels
        case spokenLanguage
        case summary
        case summaryTranslations
        case title
        case translate
        case translationTiming
        case translationTts
        case voiceCloning
        case voiceCloningConsent
    }
}

public struct SettingsPatch: Codable, Hashable, Sendable {
    public var backgroundSound: BackgroundSound?
    public var confidence: ConfidencePolicy?
    public var latencyMode: LatencyMode?
    public var maxDurationS: Int?
    public var maxPauseS: Int?
    public var maxSilenceS: Int?
    public var silenceAutoPauseS: Int?
    public var speakerLabels: SpeakerLabels?
    public var spokenLanguage: String?
    public var summary: Bool?
    public var summaryTranslations: Bool?
    public var title: Bool?
    public var translate: [String]?
    public var translationTiming: TranslationTiming?
    public var translationTts: Bool?
    public var voiceCloning: Bool?
    public var voiceCloningConsent: Bool?

    public init(backgroundSound: BackgroundSound? = nil, confidence: ConfidencePolicy? = nil, latencyMode: LatencyMode? = nil, maxDurationS: Int? = nil, maxPauseS: Int? = nil, maxSilenceS: Int? = nil, silenceAutoPauseS: Int? = nil, speakerLabels: SpeakerLabels? = nil, spokenLanguage: String? = nil, summary: Bool? = nil, summaryTranslations: Bool? = nil, title: Bool? = nil, translate: [String]? = nil, translationTiming: TranslationTiming? = nil, translationTts: Bool? = nil, voiceCloning: Bool? = nil, voiceCloningConsent: Bool? = nil) {
        self.backgroundSound = backgroundSound
        self.confidence = confidence
        self.latencyMode = latencyMode
        self.maxDurationS = maxDurationS
        self.maxPauseS = maxPauseS
        self.maxSilenceS = maxSilenceS
        self.silenceAutoPauseS = silenceAutoPauseS
        self.speakerLabels = speakerLabels
        self.spokenLanguage = spokenLanguage
        self.summary = summary
        self.summaryTranslations = summaryTranslations
        self.title = title
        self.translate = translate
        self.translationTiming = translationTiming
        self.translationTts = translationTts
        self.voiceCloning = voiceCloning
        self.voiceCloningConsent = voiceCloningConsent
    }

    enum CodingKeys: String, CodingKey {
        case backgroundSound
        case confidence
        case latencyMode
        case maxDurationS
        case maxPauseS
        case maxSilenceS
        case silenceAutoPauseS
        case speakerLabels
        case spokenLanguage
        case summary
        case summaryTranslations
        case title
        case translate
        case translationTiming
        case translationTts
        case voiceCloning
        case voiceCloningConsent
    }
}

public struct ShareLink: Codable, Hashable, Sendable {
    public var allowDownload: Bool
    public var allowExport: Bool
    public var allowTranslate: Bool
    public var broadcastId: String?
    public var code: String
    public var createdAt: String
    public var id: String
    public var label: String
    public var lastViewedAt: String?
    public var revokedAt: String?
    public var transcriptionId: String?
    public var url: String
    public var views: Int

    public init(allowDownload: Bool, allowExport: Bool, allowTranslate: Bool, code: String, createdAt: String, id: String, label: String, url: String, views: Int, broadcastId: String? = nil, lastViewedAt: String? = nil, revokedAt: String? = nil, transcriptionId: String? = nil) {
        self.allowDownload = allowDownload
        self.allowExport = allowExport
        self.allowTranslate = allowTranslate
        self.broadcastId = broadcastId
        self.code = code
        self.createdAt = createdAt
        self.id = id
        self.label = label
        self.lastViewedAt = lastViewedAt
        self.revokedAt = revokedAt
        self.transcriptionId = transcriptionId
        self.url = url
        self.views = views
    }

    enum CodingKeys: String, CodingKey {
        case allowDownload
        case allowExport
        case allowTranslate
        case broadcastId
        case code
        case createdAt
        case id
        case label
        case lastViewedAt
        case revokedAt
        case transcriptionId
        case url
        case views
    }
}

public struct SharedTranscript: Codable, Hashable, Sendable {
    public var allowDownload: Bool
    public var allowExport: Bool
    public var allowTranslate: Bool
    public var broadcastId: String?
    public var code: String
    public var createdAt: String
    public var job: TranscriptionJob?
    public var name: String
    public var sharedBy: String
    public var transcription: Transcription
    public var transcriptionId: String?

    public init(allowDownload: Bool, allowExport: Bool, allowTranslate: Bool, code: String, createdAt: String, name: String, sharedBy: String, transcription: Transcription, broadcastId: String? = nil, job: TranscriptionJob? = nil, transcriptionId: String? = nil) {
        self.allowDownload = allowDownload
        self.allowExport = allowExport
        self.allowTranslate = allowTranslate
        self.broadcastId = broadcastId
        self.code = code
        self.createdAt = createdAt
        self.job = job
        self.name = name
        self.sharedBy = sharedBy
        self.transcription = transcription
        self.transcriptionId = transcriptionId
    }

    enum CodingKeys: String, CodingKey {
        case allowDownload
        case allowExport
        case allowTranslate
        case broadcastId
        case code
        case createdAt
        case job
        case name
        case sharedBy
        case transcription
        case transcriptionId
    }
}

public struct SourceInfo: Codable, Hashable, Sendable {
    public var bytes: Int?
    public var durationS: Double?
    public var embedId: String?
    public var format: String?
    public var kind: SourceKind
    public var mime: String?
    public var name: String
    public var site: String?
    public var thumbnailUrl: String?
    public var url: String?

    public init(kind: SourceKind, name: String, bytes: Int? = nil, durationS: Double? = nil, embedId: String? = nil, format: String? = nil, mime: String? = nil, site: String? = nil, thumbnailUrl: String? = nil, url: String? = nil) {
        self.bytes = bytes
        self.durationS = durationS
        self.embedId = embedId
        self.format = format
        self.kind = kind
        self.mime = mime
        self.name = name
        self.site = site
        self.thumbnailUrl = thumbnailUrl
        self.url = url
    }

    enum CodingKeys: String, CodingKey {
        case bytes
        case durationS
        case embedId
        case format
        case kind
        case mime
        case name
        case site
        case thumbnailUrl
        case url
    }
}

public struct SourcePrepared: Codable, Hashable, Sendable {
    public var durationS: Double?
    public var peaks: [Double]?
    public var type: String

    public init(durationS: Double? = nil, peaks: [Double]? = nil) {
        self.durationS = durationS
        self.peaks = peaks
        self.type = "source.prepared"
    }

    enum CodingKeys: String, CodingKey {
        case durationS
        case peaks
        case type
    }
}

public struct SourceProgress: Codable, Hashable, Sendable {
    public var bytes: Int
    public var doneS: Double
    public var phase: String
    public var total: Int?
    public var totalS: Double?
    public var type: String

    public init(bytes: Int, doneS: Double, phase: String, total: Int? = nil, totalS: Double? = nil) {
        self.bytes = bytes
        self.doneS = doneS
        self.phase = phase
        self.total = total
        self.totalS = totalS
        self.type = "source.progress"
    }

    enum CodingKeys: String, CodingKey {
        case bytes
        case doneS
        case phase
        case total
        case totalS
        case type
    }
}

public struct Speaker: Codable, Hashable, Sendable {
    public var archivedAt: String?
    public var color: String?
    public var consent: Consent
    public var consentAt: String?
    public var createdAt: String
    public var draft: Bool
    public var gender: String?
    public var id: String
    public var library: Bool?
    public var name: String
    public var transcriptionId: String?
    public var updatedAt: String
    public var voice: Clone?

    public init(consent: Consent, createdAt: String, draft: Bool, id: String, name: String, updatedAt: String, archivedAt: String? = nil, color: String? = nil, consentAt: String? = nil, gender: String? = nil, library: Bool? = nil, transcriptionId: String? = nil, voice: Clone? = nil) {
        self.archivedAt = archivedAt
        self.color = color
        self.consent = consent
        self.consentAt = consentAt
        self.createdAt = createdAt
        self.draft = draft
        self.gender = gender
        self.id = id
        self.library = library
        self.name = name
        self.transcriptionId = transcriptionId
        self.updatedAt = updatedAt
        self.voice = voice
    }

    enum CodingKeys: String, CodingKey {
        case archivedAt
        case color
        case consent
        case consentAt
        case createdAt
        case draft
        case gender
        case id
        case library
        case name
        case transcriptionId
        case updatedAt
        case voice
    }
}

public struct SpeakerConsentWithdrawal: Codable, Hashable, Sendable {
    public var inviterName: String
    public var speakerName: String
    public var withdrawn: Bool

    public init(inviterName: String, speakerName: String, withdrawn: Bool) {
        self.inviterName = inviterName
        self.speakerName = speakerName
        self.withdrawn = withdrawn
    }

    enum CodingKeys: String, CodingKey {
        case inviterName
        case speakerName
        case withdrawn
    }
}

public struct SpeakerInvite: Codable, Hashable, Sendable {
    public var createdAt: String
    public var email: String?
    public var expiresAt: String
    public var id: String
    public var speakerId: String
    public var state: InviteState
    public var url: String?

    public init(createdAt: String, expiresAt: String, id: String, speakerId: String, state: InviteState, email: String? = nil, url: String? = nil) {
        self.createdAt = createdAt
        self.email = email
        self.expiresAt = expiresAt
        self.id = id
        self.speakerId = speakerId
        self.state = state
        self.url = url
    }

    enum CodingKeys: String, CodingKey {
        case createdAt
        case email
        case expiresAt
        case id
        case speakerId
        case state
        case url
    }
}

public struct SpeakerInviteList: Codable, Hashable, Sendable {
    public var invites: [SpeakerInvite]

    public init(invites: [SpeakerInvite]) {
        self.invites = invites
    }

    enum CodingKeys: String, CodingKey {
        case invites
    }
}

public struct SpeakerNumber: Codable, Hashable, Sendable {
    public var name: String?
    public var number: Int
    public var returning: Bool?
    public var speaker: Int

    public init(number: Int, speaker: Int, name: String? = nil, returning: Bool? = nil) {
        self.name = name
        self.number = number
        self.returning = returning
        self.speaker = speaker
    }

    enum CodingKeys: String, CodingKey {
        case name
        case number
        case returning
        case speaker
    }
}

public struct SpeakerVoice: Codable, Hashable, Sendable {
    public var error: String?
    public var progress: Int
    public var speaker: Int
    public var speakerId: String?
    public var state: String
    public var transcriptionId: String
    public var type: String

    public init(progress: Int, speaker: Int, state: String, transcriptionId: String, error: String? = nil, speakerId: String? = nil) {
        self.error = error
        self.progress = progress
        self.speaker = speaker
        self.speakerId = speakerId
        self.state = state
        self.transcriptionId = transcriptionId
        self.type = "speaker.voice"
    }

    enum CodingKeys: String, CodingKey {
        case error
        case progress
        case speaker
        case speakerId
        case state
        case transcriptionId
        case type
    }
}

public struct StartJob: Codable, Hashable, Sendable {
    public var endS: Double?
    public var startS: Double?

    public init(endS: Double? = nil, startS: Double? = nil) {
        self.endS = endS
        self.startS = startS
    }

    enum CodingKeys: String, CodingKey {
        case endS
        case startS
    }
}

public struct StartLiveTranscription: Codable, Hashable, Sendable {
    public var audioSource: String?
    public var deviceId: String?
    public var keepVideo: Bool?
    public var page: CapturePage?
    public var scriptId: String?
    public var scriptText: String?
    public var settings: SettingsPatch?
    public var takeover: Bool?

    public init(audioSource: String? = nil, deviceId: String? = nil, keepVideo: Bool? = nil, page: CapturePage? = nil, scriptId: String? = nil, scriptText: String? = nil, settings: SettingsPatch? = nil, takeover: Bool? = nil) {
        self.audioSource = audioSource
        self.deviceId = deviceId
        self.keepVideo = keepVideo
        self.page = page
        self.scriptId = scriptId
        self.scriptText = scriptText
        self.settings = settings
        self.takeover = takeover
    }

    enum CodingKeys: String, CodingKey {
        case audioSource
        case deviceId
        case keepVideo
        case page
        case scriptId
        case scriptText
        case settings
        case takeover
    }
}

public struct StopRequest: Codable, Hashable, Sendable {
    public var reason: String?

    public init(reason: String? = nil) {
        self.reason = reason
    }

    enum CodingKeys: String, CodingKey {
        case reason
    }
}

public struct StorePrice: Codable, Hashable, Sendable {
    public var amount: Double
    public var currency: String

    public init(amount: Double, currency: String) {
        self.amount = amount
        self.currency = currency
    }

    enum CodingKeys: String, CodingKey {
        case amount
        case currency
    }
}

public struct StorePurchases: Codable, Hashable, Sendable {
    public var count: Int
    public var credit: Double
    public var paid: [StorePrice]
    public var store: String

    public init(count: Int, credit: Double, paid: [StorePrice], store: String) {
        self.count = count
        self.credit = credit
        self.paid = paid
        self.store = store
    }

    enum CodingKeys: String, CodingKey {
        case count
        case credit
        case paid
        case store
    }
}

public struct StreamIngest: Codable, Hashable, Sendable {
    public var attempts: Int
    public var bytesIn: Int
    public var detected: String?
    public var error: String?
    public var errorCode: String?
    public var failures: Int
    public var finishedAt: String?
    public var lastAudioAt: String?
    public var mediaAt: String?
    public var mediaS: Double
    public var startedAt: String?
    public var state: IngestState
    public var streamStartedAt: String?
    public var updatedAt: String
    public var url: String

    public init(attempts: Int, bytesIn: Int, failures: Int, mediaS: Double, state: IngestState, updatedAt: String, url: String, detected: String? = nil, error: String? = nil, errorCode: String? = nil, finishedAt: String? = nil, lastAudioAt: String? = nil, mediaAt: String? = nil, startedAt: String? = nil, streamStartedAt: String? = nil) {
        self.attempts = attempts
        self.bytesIn = bytesIn
        self.detected = detected
        self.error = error
        self.errorCode = errorCode
        self.failures = failures
        self.finishedAt = finishedAt
        self.lastAudioAt = lastAudioAt
        self.mediaAt = mediaAt
        self.mediaS = mediaS
        self.startedAt = startedAt
        self.state = state
        self.streamStartedAt = streamStartedAt
        self.updatedAt = updatedAt
        self.url = url
    }

    enum CodingKeys: String, CodingKey {
        case attempts
        case bytesIn
        case detected
        case error
        case errorCode
        case failures
        case finishedAt
        case lastAudioAt
        case mediaAt
        case mediaS
        case startedAt
        case state
        case streamStartedAt
        case updatedAt
        case url
    }
}

public struct StreamPull: Codable, Hashable, Sendable {
    public var bytesIn: Int
    public var detected: String?
    public var error: String?
    public var failures: Int
    public var mediaS: Double
    public var programAt: String?
    public var sequenceOffsetS: Double?
    public var state: PullState
    public var type: String

    public init(bytesIn: Int, failures: Int, mediaS: Double, state: PullState, detected: String? = nil, error: String? = nil, programAt: String? = nil, sequenceOffsetS: Double? = nil) {
        self.bytesIn = bytesIn
        self.detected = detected
        self.error = error
        self.failures = failures
        self.mediaS = mediaS
        self.programAt = programAt
        self.sequenceOffsetS = sequenceOffsetS
        self.state = state
        self.type = "stream.pull"
    }

    enum CodingKeys: String, CodingKey {
        case bytesIn
        case detected
        case error
        case failures
        case mediaS
        case programAt
        case sequenceOffsetS
        case state
        case type
    }
}

public struct SubmitSpeakerInvite: Codable, Hashable, Sendable {
    public var consent: Bool
    public var email: String?

    public init(consent: Bool, email: String? = nil) {
        self.consent = consent
        self.email = email
    }

    enum CodingKeys: String, CodingKey {
        case consent
        case email
    }
}

public struct SubscribeGap: Codable, Hashable, Sendable {
    public var expected: Int
    public var got: Int
    public var type: String

    public init(expected: Int, got: Int) {
        self.expected = expected
        self.got = got
        self.type = "subscribe.gap"
    }

    enum CodingKeys: String, CodingKey {
        case expected
        case got
        case type
    }
}

public struct SubscribeReady: Codable, Hashable, Sendable {
    public var instance: String
    public var lastSeq: Int
    public var sealed: [String]?
    public var state: RecordingState
    public var transcriptionId: String
    public var type: String

    public init(instance: String, lastSeq: Int, state: RecordingState, transcriptionId: String, sealed: [String]? = nil) {
        self.instance = instance
        self.lastSeq = lastSeq
        self.sealed = sealed
        self.state = state
        self.transcriptionId = transcriptionId
        self.type = "subscribe.ready"
    }

    enum CodingKeys: String, CodingKey {
        case instance
        case lastSeq
        case sealed
        case state
        case transcriptionId
        case type
    }
}

public struct SubscribeUpdate: Codable, Hashable, Sendable {
    public var audio: Bool?
    public var background: Bool?
    public var backgroundFromS: Double?
    public var lang: String?
    public var type: String
    public var voiceFromSentenceId: Int?

    public init(audio: Bool? = nil, background: Bool? = nil, backgroundFromS: Double? = nil, lang: String? = nil, voiceFromSentenceId: Int? = nil) {
        self.audio = audio
        self.background = background
        self.backgroundFromS = backgroundFromS
        self.lang = lang
        self.type = "subscribe.update"
        self.voiceFromSentenceId = voiceFromSentenceId
    }

    enum CodingKeys: String, CodingKey {
        case audio
        case background
        case backgroundFromS
        case lang
        case type
        case voiceFromSentenceId
    }
}

public struct SubscriberFrameJobProgress: Codable, Hashable, Sendable {
    public var error: String?
    public var fetchTotalBytes: Int?
    public var fetchedBytes: Int?
    public var pct: Int
    public var phase: String?
    public var phasePct: Int?
    public var preview: Bool?
    public var processedS: Double
    public var segmentsDone: Int
    public var segmentsTotal: Int?
    public var state: JobState
    public var totalS: Double?
    public var transcriptionId: String
    public var type: String

    public init(pct: Int, processedS: Double, segmentsDone: Int, state: JobState, transcriptionId: String, error: String? = nil, fetchTotalBytes: Int? = nil, fetchedBytes: Int? = nil, phase: String? = nil, phasePct: Int? = nil, preview: Bool? = nil, segmentsTotal: Int? = nil, totalS: Double? = nil) {
        self.error = error
        self.fetchTotalBytes = fetchTotalBytes
        self.fetchedBytes = fetchedBytes
        self.pct = pct
        self.phase = phase
        self.phasePct = phasePct
        self.preview = preview
        self.processedS = processedS
        self.segmentsDone = segmentsDone
        self.segmentsTotal = segmentsTotal
        self.state = state
        self.totalS = totalS
        self.transcriptionId = transcriptionId
        self.type = "job.progress"
    }

    enum CodingKeys: String, CodingKey {
        case error
        case fetchTotalBytes
        case fetchedBytes
        case pct
        case phase
        case phasePct
        case preview
        case processedS
        case segmentsDone
        case segmentsTotal
        case state
        case totalS
        case transcriptionId
        case type
    }
}

public struct SubscriberFrameRecordingState: Codable, Hashable, Sendable {
    public var maxSilenceS: Int?
    public var mediaS: Double?
    public var reason: String?
    public var state: RecordingState
    public var transcriptionId: String
    public var type: String

    public init(state: RecordingState, transcriptionId: String, maxSilenceS: Int? = nil, mediaS: Double? = nil, reason: String? = nil) {
        self.maxSilenceS = maxSilenceS
        self.mediaS = mediaS
        self.reason = reason
        self.state = state
        self.transcriptionId = transcriptionId
        self.type = "recording.state"
    }

    enum CodingKeys: String, CodingKey {
        case maxSilenceS
        case mediaS
        case reason
        case state
        case transcriptionId
        case type
    }
}

public struct SubscriberFrameStreamIngest: Codable, Hashable, Sendable {
    public var detected: String?
    public var error: String?
    public var errorCode: String?
    public var failures: Int?
    public var lastAudioAt: String?
    public var state: IngestState
    public var transcriptionId: String
    public var type: String
    public var url: String

    public init(state: IngestState, transcriptionId: String, url: String, detected: String? = nil, error: String? = nil, errorCode: String? = nil, failures: Int? = nil, lastAudioAt: String? = nil) {
        self.detected = detected
        self.error = error
        self.errorCode = errorCode
        self.failures = failures
        self.lastAudioAt = lastAudioAt
        self.state = state
        self.transcriptionId = transcriptionId
        self.type = "stream.ingest"
        self.url = url
    }

    enum CodingKeys: String, CodingKey {
        case detected
        case error
        case errorCode
        case failures
        case lastAudioAt
        case state
        case transcriptionId
        case type
        case url
    }
}

public struct SubscriberFrameTranscriptSpeakerGender: Codable, Hashable, Sendable {
    public var confidence: Double?
    public var gender: String
    public var speaker: Int
    public var type: String

    public init(gender: String, speaker: Int, confidence: Double? = nil) {
        self.confidence = confidence
        self.gender = gender
        self.speaker = speaker
        self.type = "transcript.speakerGender"
    }

    enum CodingKeys: String, CodingKey {
        case confidence
        case gender
        case speaker
        case type
    }
}

public struct SubscriberFrameTranscriptSpeakerIdentified: Codable, Hashable, Sendable {
    public var color: String?
    public var confidence: Double?
    public var name: String
    public var speaker: Int
    public var speakerId: String?
    public var type: String

    public init(name: String, speaker: Int, color: String? = nil, confidence: Double? = nil, speakerId: String? = nil) {
        self.color = color
        self.confidence = confidence
        self.name = name
        self.speaker = speaker
        self.speakerId = speakerId
        self.type = "transcript.speakerIdentified"
    }

    enum CodingKeys: String, CodingKey {
        case color
        case confidence
        case name
        case speaker
        case speakerId
        case type
    }
}

public struct SubscriberFrameTranscriptSpeakerNumbers: Codable, Hashable, Sendable {
    public var speakers: [SpeakerNumber]
    public var type: String

    public init(speakers: [SpeakerNumber]) {
        self.speakers = speakers
        self.type = "transcript.speakerNumbers"
    }

    enum CodingKeys: String, CodingKey {
        case speakers
        case type
    }
}

public struct SubscriptionView: Codable, Hashable, Sendable {
    public var cancelAtPeriodEnd: Bool
    public var cancelReason: String?
    public var currentPeriodEnd: String?
    public var currentPeriodStart: String?
    public var interval: String
    public var nextPayment: NextPayment?
    public var pastDueSince: String?
    public var pendingInterval: PendingInterval?
    public var returnPlan: String?
    public var scheduledEnd: ScheduledEnd?
    public var status: String
    public var store: String
    public var switchPrices: SwitchPrices
    public var yearlyOptIn: Bool

    public init(cancelAtPeriodEnd: Bool, interval: String, status: String, store: String, switchPrices: SwitchPrices, yearlyOptIn: Bool, cancelReason: String? = nil, currentPeriodEnd: String? = nil, currentPeriodStart: String? = nil, nextPayment: NextPayment? = nil, pastDueSince: String? = nil, pendingInterval: PendingInterval? = nil, returnPlan: String? = nil, scheduledEnd: ScheduledEnd? = nil) {
        self.cancelAtPeriodEnd = cancelAtPeriodEnd
        self.cancelReason = cancelReason
        self.currentPeriodEnd = currentPeriodEnd
        self.currentPeriodStart = currentPeriodStart
        self.interval = interval
        self.nextPayment = nextPayment
        self.pastDueSince = pastDueSince
        self.pendingInterval = pendingInterval
        self.returnPlan = returnPlan
        self.scheduledEnd = scheduledEnd
        self.status = status
        self.store = store
        self.switchPrices = switchPrices
        self.yearlyOptIn = yearlyOptIn
    }

    enum CodingKeys: String, CodingKey {
        case cancelAtPeriodEnd
        case cancelReason
        case currentPeriodEnd
        case currentPeriodStart
        case interval
        case nextPayment
        case pastDueSince
        case pendingInterval
        case returnPlan
        case scheduledEnd
        case status
        case store
        case switchPrices
        case yearlyOptIn
    }
}

public struct SummaryStatus: Codable, Hashable, Sendable {
    public var actionItems: [ActionItem]?
    public var keyPoints: [String]?
    public var lang: String?
    public var state: String
    public var summary: String?
    public var title: String?

    public init(state: String, actionItems: [ActionItem]? = nil, keyPoints: [String]? = nil, lang: String? = nil, summary: String? = nil, title: String? = nil) {
        self.actionItems = actionItems
        self.keyPoints = keyPoints
        self.lang = lang
        self.state = state
        self.summary = summary
        self.title = title
    }

    enum CodingKeys: String, CodingKey {
        case actionItems
        case keyPoints
        case lang
        case state
        case summary
        case title
    }
}

public struct SupportAttachment: Codable, Hashable, Sendable {
    public var contentType: String?
    public var filename: String?
    public var size: Int?

    public init(contentType: String? = nil, filename: String? = nil, size: Int? = nil) {
        self.contentType = contentType
        self.filename = filename
        self.size = size
    }

    enum CodingKeys: String, CodingKey {
        case contentType
        case filename
        case size
    }
}

public struct SupportMessage: Codable, Hashable, Sendable {
    public var attachments: [SupportAttachment]
    public var author: SupportAuthor
    public var authorName: String
    public var createdAt: String
    public var id: String
    public var text: String

    public init(attachments: [SupportAttachment], author: SupportAuthor, authorName: String, createdAt: String, id: String, text: String) {
        self.attachments = attachments
        self.author = author
        self.authorName = authorName
        self.createdAt = createdAt
        self.id = id
        self.text = text
    }

    enum CodingKeys: String, CodingKey {
        case attachments
        case author
        case authorName
        case createdAt
        case id
        case text
    }
}

public struct SupportMessagePreview: Codable, Hashable, Sendable {
    public var author: SupportAuthor
    public var createdAt: String
    public var preview: String

    public init(author: SupportAuthor, createdAt: String, preview: String) {
        self.author = author
        self.createdAt = createdAt
        self.preview = preview
    }

    enum CodingKeys: String, CodingKey {
        case author
        case createdAt
        case preview
    }
}

public struct SupportThread: Codable, Hashable, Sendable {
    public var messages: [SupportMessage]
    public var ticket: SupportTicket

    public init(messages: [SupportMessage], ticket: SupportTicket) {
        self.messages = messages
        self.ticket = ticket
    }

    enum CodingKeys: String, CodingKey {
        case messages
        case ticket
    }
}

public struct SupportTicket: Codable, Hashable, Sendable {
    public var createdAt: String
    public var id: String
    public var lastMessage: SupportMessagePreview?
    public var messageCount: Int
    public var number: Int
    public var status: SupportTicketStatus
    public var subject: String
    public var unread: Bool
    public var updatedAt: String

    public init(createdAt: String, id: String, messageCount: Int, number: Int, status: SupportTicketStatus, subject: String, unread: Bool, updatedAt: String, lastMessage: SupportMessagePreview? = nil) {
        self.createdAt = createdAt
        self.id = id
        self.lastMessage = lastMessage
        self.messageCount = messageCount
        self.number = number
        self.status = status
        self.subject = subject
        self.unread = unread
        self.updatedAt = updatedAt
    }

    enum CodingKeys: String, CodingKey {
        case createdAt
        case id
        case lastMessage
        case messageCount
        case number
        case status
        case subject
        case unread
        case updatedAt
    }
}

public struct SupportTicketList: Codable, Hashable, Sendable {
    public var nextCursor: String?
    public var tickets: [SupportTicket]

    public init(tickets: [SupportTicket], nextCursor: String? = nil) {
        self.nextCursor = nextCursor
        self.tickets = tickets
    }

    enum CodingKeys: String, CodingKey {
        case nextCursor
        case tickets
    }
}

public struct SwitchPrices: Codable, Hashable, Sendable {
    public var month: Double?
    public var year: Double?

    public init(month: Double? = nil, year: Double? = nil) {
        self.month = month
        self.year = year
    }

    enum CodingKeys: String, CodingKey {
        case month
        case year
    }
}

public struct Tag: Codable, Hashable, Sendable {
    public var color: TagColor
    public var createdAt: String
    public var id: String
    public var name: String

    public init(color: TagColor, createdAt: String, id: String, name: String) {
        self.color = color
        self.createdAt = createdAt
        self.id = id
        self.name = name
    }

    enum CodingKeys: String, CodingKey {
        case color
        case createdAt
        case id
        case name
    }
}

public struct TagList: Codable, Hashable, Sendable {
    public var nextCursor: String?
    public var tags: [Tag]

    public init(tags: [Tag], nextCursor: String? = nil) {
        self.nextCursor = nextCursor
        self.tags = tags
    }

    enum CodingKeys: String, CodingKey {
        case nextCursor
        case tags
    }
}

public struct TagRef: Codable, Hashable, Sendable {
    public var color: TagRefColor
    public var id: String
    public var name: String

    public init(color: TagRefColor, id: String, name: String) {
        self.color = color
        self.id = id
        self.name = name
    }

    enum CodingKeys: String, CodingKey {
        case color
        case id
        case name
    }
}

public struct TagTranscriptions: Codable, Hashable, Sendable {
    public var add: [String]?
    public var remove: [String]?

    public init(add: [String]? = nil, remove: [String]? = nil) {
        self.add = add
        self.remove = remove
    }

    enum CodingKeys: String, CodingKey {
        case add
        case remove
    }
}

public struct TranscriptAmended: Codable, Hashable, Sendable {
    public var fixes: [Fix]?
    public var language: String?
    public var scriptWords: [Int]?
    public var seq: Int
    public var speaker: Int
    public var speakerConfidence: Double?
    public var tail: AmendTail?
    public var text: String
    public var type: String

    public init(seq: Int, speaker: Int, text: String, fixes: [Fix]? = nil, language: String? = nil, scriptWords: [Int]? = nil, speakerConfidence: Double? = nil, tail: AmendTail? = nil) {
        self.fixes = fixes
        self.language = language
        self.scriptWords = scriptWords
        self.seq = seq
        self.speaker = speaker
        self.speakerConfidence = speakerConfidence
        self.tail = tail
        self.text = text
        self.type = "transcript.amended"
    }

    enum CodingKeys: String, CodingKey {
        case fixes
        case language
        case scriptWords
        case seq
        case speaker
        case speakerConfidence
        case tail
        case text
        case type
    }
}

public struct TranscriptBackground: Codable, Hashable, Sendable {
    public var audio: String
    public var endS: Double
    public var readyUntilS: Double?
    public var startS: Double
    public var type: String

    public init(audio: String, endS: Double, startS: Double, readyUntilS: Double? = nil) {
        self.audio = audio
        self.endS = endS
        self.readyUntilS = readyUntilS
        self.startS = startS
        self.type = "transcript.background"
    }

    enum CodingKeys: String, CodingKey {
        case audio
        case endS
        case readyUntilS
        case startS
        case type
    }
}

public struct TranscriptCommitted: Codable, Hashable, Sendable {
    public var segment: CommittedSegment
    public var type: String

    public init(segment: CommittedSegment) {
        self.segment = segment
        self.type = "transcript.committed"
    }

    enum CodingKeys: String, CodingKey {
        case segment
        case type
    }
}

public struct TranscriptCorrected: Codable, Hashable, Sendable {
    public var actor: Actor?
    public var from: String
    public var reverted: Bool
    public var sentenceId: Int?
    public var sentenceText: String?
    public var seq: Int
    public var text: String
    public var to: String
    public var type: String
    public var wordIdx: Int
    public var words: [Word]?

    public init(from: String, reverted: Bool, seq: Int, text: String, to: String, wordIdx: Int, actor: Actor? = nil, sentenceId: Int? = nil, sentenceText: String? = nil, words: [Word]? = nil) {
        self.actor = actor
        self.from = from
        self.reverted = reverted
        self.sentenceId = sentenceId
        self.sentenceText = sentenceText
        self.seq = seq
        self.text = text
        self.to = to
        self.type = "transcript.corrected"
        self.wordIdx = wordIdx
        self.words = words
    }

    enum CodingKeys: String, CodingKey {
        case actor
        case from
        case reverted
        case sentenceId
        case sentenceText
        case seq
        case text
        case to
        case type
        case wordIdx
        case words
    }
}

public struct TranscriptDraft: Codable, Hashable, Sendable {
    public var segments: [DraftSegment]
    public var type: String

    public init(segments: [DraftSegment]) {
        self.segments = segments
        self.type = "transcript.draft"
    }

    enum CodingKeys: String, CodingKey {
        case segments
        case type
    }
}

public struct TranscriptHeld: Codable, Hashable, Sendable {
    public var fromMediaS: Double
    public var held: Bool
    public var language: String?
    public var outcome: String?
    public var type: String

    public init(fromMediaS: Double, held: Bool, language: String? = nil, outcome: String? = nil) {
        self.fromMediaS = fromMediaS
        self.held = held
        self.language = language
        self.outcome = outcome
        self.type = "transcript.held"
    }

    enum CodingKeys: String, CodingKey {
        case fromMediaS
        case held
        case language
        case outcome
        case type
    }
}

public struct TranscriptLanguageStatus: Codable, Hashable, Sendable {
    public var confidence: Double?
    public var detected: String?
    public var expected: String
    public var fromMediaS: Double?
    public var message: String
    public var state: LanguageStatusState
    public var type: String

    public init(expected: String, message: String, state: LanguageStatusState, confidence: Double? = nil, detected: String? = nil, fromMediaS: Double? = nil) {
        self.confidence = confidence
        self.detected = detected
        self.expected = expected
        self.fromMediaS = fromMediaS
        self.message = message
        self.state = state
        self.type = "transcript.languageStatus"
    }

    enum CodingKeys: String, CodingKey {
        case confidence
        case detected
        case expected
        case fromMediaS
        case message
        case state
        case type
    }
}

public struct TranscriptLatency: Codable, Hashable, Sendable {
    public var latencyS: Double
    public var seq: Int
    public var type: String

    public init(latencyS: Double, seq: Int) {
        self.latencyS = latencyS
        self.seq = seq
        self.type = "transcript.latency"
    }

    enum CodingKeys: String, CodingKey {
        case latencyS
        case seq
        case type
    }
}

public struct TranscriptProgress: Codable, Hashable, Sendable {
    public var processedS: Double
    public var totalS: Double?
    public var type: String

    public init(processedS: Double, totalS: Double? = nil) {
        self.processedS = processedS
        self.totalS = totalS
        self.type = "transcript.progress"
    }

    enum CodingKeys: String, CodingKey {
        case processedS
        case totalS
        case type
    }
}

public struct TranscriptRetracted: Codable, Hashable, Sendable {
    public var fromMediaS: Double
    public var seqs: [Int]
    public var type: String

    public init(fromMediaS: Double, seqs: [Int]) {
        self.fromMediaS = fromMediaS
        self.seqs = seqs
        self.type = "transcript.retracted"
    }

    enum CodingKeys: String, CodingKey {
        case fromMediaS
        case seqs
        case type
    }
}

public struct TranscriptSentence: Codable, Hashable, Sendable {
    public var sentence: SentenceSegment
    public var type: String

    public init(sentence: SentenceSegment) {
        self.sentence = sentence
        self.type = "transcript.sentence"
    }

    enum CodingKeys: String, CodingKey {
        case sentence
        case type
    }
}

public struct TranscriptSnapshot: Codable, Hashable, Sendable {
    public var lang: String?
    public var lastSeq: Int
    public var segments: [SegmentView]
    public var sentences: [SentenceView]
    public var spans: [CaptureSpan]
    public var speakerLabels: SpeakerLabels?
    public var speakers: [AppearanceView]
    public var state: RecordingState
    public var transcriptionId: String
    public var translationPending: Bool?

    public init(lastSeq: Int, segments: [SegmentView], sentences: [SentenceView], spans: [CaptureSpan], speakers: [AppearanceView], state: RecordingState, transcriptionId: String, lang: String? = nil, speakerLabels: SpeakerLabels? = nil, translationPending: Bool? = nil) {
        self.lang = lang
        self.lastSeq = lastSeq
        self.segments = segments
        self.sentences = sentences
        self.spans = spans
        self.speakerLabels = speakerLabels
        self.speakers = speakers
        self.state = state
        self.transcriptionId = transcriptionId
        self.translationPending = translationPending
    }

    enum CodingKeys: String, CodingKey {
        case lang
        case lastSeq
        case segments
        case sentences
        case spans
        case speakerLabels
        case speakers
        case state
        case transcriptionId
        case translationPending
    }
}

public struct TranscriptSpeaker: Codable, Hashable, Sendable {
    public var seq: Int
    public var speaker: Int
    public var speakerConfidence: Double?
    public var type: String
    public var verdict: String

    public init(seq: Int, speaker: Int, verdict: String, speakerConfidence: Double? = nil) {
        self.seq = seq
        self.speaker = speaker
        self.speakerConfidence = speakerConfidence
        self.type = "transcript.speaker"
        self.verdict = verdict
    }

    enum CodingKeys: String, CodingKey {
        case seq
        case speaker
        case speakerConfidence
        case type
        case verdict
    }
}

public struct TranscriptSpeakerGender: Codable, Hashable, Sendable {
    public var confidence: Double?
    public var gender: String
    public var speaker: Int
    public var type: String

    public init(gender: String, speaker: Int, confidence: Double? = nil) {
        self.confidence = confidence
        self.gender = gender
        self.speaker = speaker
        self.type = "transcript.speakerGender"
    }

    enum CodingKeys: String, CodingKey {
        case confidence
        case gender
        case speaker
        case type
    }
}

public struct TranscriptSpeakerIdentified: Codable, Hashable, Sendable {
    public var color: String?
    public var confidence: Double?
    public var name: String
    public var speaker: Int
    public var speakerId: String?
    public var tone: Bool?
    public var type: String

    public init(name: String, speaker: Int, color: String? = nil, confidence: Double? = nil, speakerId: String? = nil, tone: Bool? = nil) {
        self.color = color
        self.confidence = confidence
        self.name = name
        self.speaker = speaker
        self.speakerId = speakerId
        self.tone = tone
        self.type = "transcript.speakerIdentified"
    }

    enum CodingKeys: String, CodingKey {
        case color
        case confidence
        case name
        case speaker
        case speakerId
        case tone
        case type
    }
}

public struct TranscriptSpeakerNamed: Codable, Hashable, Sendable {
    public var name: String?
    public var speaker: Int
    public var type: String

    public init(speaker: Int, name: String? = nil) {
        self.name = name
        self.speaker = speaker
        self.type = "transcript.speakerNamed"
    }

    enum CodingKeys: String, CodingKey {
        case name
        case speaker
        case type
    }
}

public struct TranscriptSpeakerNumbers: Codable, Hashable, Sendable {
    public var speakers: [SpeakerNumber]
    public var type: String

    public init(speakers: [SpeakerNumber]) {
        self.speakers = speakers
        self.type = "transcript.speakerNumbers"
    }

    enum CodingKeys: String, CodingKey {
        case speakers
        case type
    }
}

public struct TranscriptTranslated: Codable, Hashable, Sendable {
    public var seq: Int
    public var sources: [String: String]?
    public var translations: [String: String]
    public var type: String

    public init(seq: Int, translations: [String: String], sources: [String: String]? = nil) {
        self.seq = seq
        self.sources = sources
        self.translations = translations
        self.type = "transcript.translated"
    }

    enum CodingKeys: String, CodingKey {
        case seq
        case sources
        case translations
        case type
    }
}

public struct TranscriptVoice: Codable, Hashable, Sendable {
    public var audio: String?
    public var cafUrl: String?
    public var cloned: Bool?
    public var durationS: Double
    public var format: String
    public var generation: Int
    public var lang: String
    public var latencyS: Double?
    public var more: Bool?
    public var oggUrl: String?
    public var part: Int?
    public var parts: Int?
    public var queueWaitS: Double?
    public var sentenceId: Int
    public var speakerToAudioS: Double?
    public var synthS: Double
    public var translationLatencyS: Double?
    public var type: String
    public var url: String?
    public var voice: String?
    public var voiceKey: String?

    public init(durationS: Double, format: String, generation: Int, lang: String, sentenceId: Int, synthS: Double, audio: String? = nil, cafUrl: String? = nil, cloned: Bool? = nil, latencyS: Double? = nil, more: Bool? = nil, oggUrl: String? = nil, part: Int? = nil, parts: Int? = nil, queueWaitS: Double? = nil, speakerToAudioS: Double? = nil, translationLatencyS: Double? = nil, url: String? = nil, voice: String? = nil, voiceKey: String? = nil) {
        self.audio = audio
        self.cafUrl = cafUrl
        self.cloned = cloned
        self.durationS = durationS
        self.format = format
        self.generation = generation
        self.lang = lang
        self.latencyS = latencyS
        self.more = more
        self.oggUrl = oggUrl
        self.part = part
        self.parts = parts
        self.queueWaitS = queueWaitS
        self.sentenceId = sentenceId
        self.speakerToAudioS = speakerToAudioS
        self.synthS = synthS
        self.translationLatencyS = translationLatencyS
        self.type = "transcript.voice"
        self.url = url
        self.voice = voice
        self.voiceKey = voiceKey
    }

    enum CodingKeys: String, CodingKey {
        case audio
        case cafUrl
        case cloned
        case durationS
        case format
        case generation
        case lang
        case latencyS
        case more
        case oggUrl
        case part
        case parts
        case queueWaitS
        case sentenceId
        case speakerToAudioS
        case synthS
        case translationLatencyS
        case type
        case url
        case voice
        case voiceKey
    }
}

public struct TranscriptVoiceStatus: Codable, Hashable, Sendable {
    public var detail: String
    public var lang: String
    public var parts: Int?
    public var sentenceId: Int?
    public var state: VoiceStatusState
    public var type: String
    public var voiceKey: String?

    public init(detail: String, lang: String, state: VoiceStatusState, parts: Int? = nil, sentenceId: Int? = nil, voiceKey: String? = nil) {
        self.detail = detail
        self.lang = lang
        self.parts = parts
        self.sentenceId = sentenceId
        self.state = state
        self.type = "transcript.voiceStatus"
        self.voiceKey = voiceKey
    }

    enum CodingKeys: String, CodingKey {
        case detail
        case lang
        case parts
        case sentenceId
        case state
        case type
        case voiceKey
    }
}

public struct TranscriptWords: Codable, Hashable, Sendable {
    public var type: String
    public var words: [Word]

    public init(words: [Word]) {
        self.type = "transcript.words"
        self.words = words
    }

    enum CodingKeys: String, CodingKey {
        case type
        case words
    }
}

public struct Transcription: Codable, Hashable, Sendable {
    public var actionItems: [ActionItem]?
    public var archivedAt: String?
    public var blocked: Blocked?
    public var broadcasts: [BroadcastRef]?
    public var code: String
    public var createdAt: String
    public var createdByApiKeyId: String?
    public var durationS: Double?
    public var endReason: String?
    public var endedAt: String?
    public var finalizedAt: String?
    public var id: String
    public var ingest: StreamIngest?
    public var job: TranscriptionJob?
    public var keyPoints: [String]?
    public var kind: String
    public var languageMismatches: [LanguageMismatch]?
    public var lastSeq: Int?
    public var lifecycle: Lifecycle
    public var live: Bool?
    public var locked: Bool?
    public var maxDurationS: Int?
    public var maxPauseS: Int?
    public var maxSilenceS: Int?
    public var media: [MediaSummary]?
    public var metadata: TranscriptionMetadata?
    public var metrics: TranscriptionMetrics?
    public var name: String
    public var origin: TranscriptionOrigin
    public var ownerPrincipalId: String
    public var peakLatencyS: Double?
    public var peakListeners: Int?
    public var publisher: PublisherInfo?
    public var purgeAfter: String?
    public var scriptId: String?
    public var scriptText: String?
    public var settings: Settings
    public var shareCode: String?
    public var shareUrl: String
    public var source: CaptureSource
    public var spans: [CaptureSpan]?
    public var speakerCount: Int?
    public var spokenLanguage: String?
    public var startedAt: String?
    public var state: TranscriptionState
    public var summarizedAt: String?
    public var summary: String?
    public var summaryLanguage: String?
    public var tags: [TagRef]?
    public var title: String?
    public var updatedAt: String
    public var wallDurationS: Double?

    public init(code: String, createdAt: String, id: String, lifecycle: Lifecycle, name: String, origin: TranscriptionOrigin, ownerPrincipalId: String, settings: Settings, shareUrl: String, source: CaptureSource, state: TranscriptionState, updatedAt: String, actionItems: [ActionItem]? = nil, archivedAt: String? = nil, blocked: Blocked? = nil, broadcasts: [BroadcastRef]? = nil, createdByApiKeyId: String? = nil, durationS: Double? = nil, endReason: String? = nil, endedAt: String? = nil, finalizedAt: String? = nil, ingest: StreamIngest? = nil, job: TranscriptionJob? = nil, keyPoints: [String]? = nil, languageMismatches: [LanguageMismatch]? = nil, lastSeq: Int? = nil, live: Bool? = nil, locked: Bool? = nil, maxDurationS: Int? = nil, maxPauseS: Int? = nil, maxSilenceS: Int? = nil, media: [MediaSummary]? = nil, metadata: TranscriptionMetadata? = nil, metrics: TranscriptionMetrics? = nil, peakLatencyS: Double? = nil, peakListeners: Int? = nil, publisher: PublisherInfo? = nil, purgeAfter: String? = nil, scriptId: String? = nil, scriptText: String? = nil, shareCode: String? = nil, spans: [CaptureSpan]? = nil, speakerCount: Int? = nil, spokenLanguage: String? = nil, startedAt: String? = nil, summarizedAt: String? = nil, summary: String? = nil, summaryLanguage: String? = nil, tags: [TagRef]? = nil, title: String? = nil, wallDurationS: Double? = nil) {
        self.actionItems = actionItems
        self.archivedAt = archivedAt
        self.blocked = blocked
        self.broadcasts = broadcasts
        self.code = code
        self.createdAt = createdAt
        self.createdByApiKeyId = createdByApiKeyId
        self.durationS = durationS
        self.endReason = endReason
        self.endedAt = endedAt
        self.finalizedAt = finalizedAt
        self.id = id
        self.ingest = ingest
        self.job = job
        self.keyPoints = keyPoints
        self.kind = "transcription"
        self.languageMismatches = languageMismatches
        self.lastSeq = lastSeq
        self.lifecycle = lifecycle
        self.live = live
        self.locked = locked
        self.maxDurationS = maxDurationS
        self.maxPauseS = maxPauseS
        self.maxSilenceS = maxSilenceS
        self.media = media
        self.metadata = metadata
        self.metrics = metrics
        self.name = name
        self.origin = origin
        self.ownerPrincipalId = ownerPrincipalId
        self.peakLatencyS = peakLatencyS
        self.peakListeners = peakListeners
        self.publisher = publisher
        self.purgeAfter = purgeAfter
        self.scriptId = scriptId
        self.scriptText = scriptText
        self.settings = settings
        self.shareCode = shareCode
        self.shareUrl = shareUrl
        self.source = source
        self.spans = spans
        self.speakerCount = speakerCount
        self.spokenLanguage = spokenLanguage
        self.startedAt = startedAt
        self.state = state
        self.summarizedAt = summarizedAt
        self.summary = summary
        self.summaryLanguage = summaryLanguage
        self.tags = tags
        self.title = title
        self.updatedAt = updatedAt
        self.wallDurationS = wallDurationS
    }

    enum CodingKeys: String, CodingKey {
        case actionItems
        case archivedAt
        case blocked
        case broadcasts
        case code
        case createdAt
        case createdByApiKeyId
        case durationS
        case endReason
        case endedAt
        case finalizedAt
        case id
        case ingest
        case job
        case keyPoints
        case kind
        case languageMismatches
        case lastSeq
        case lifecycle
        case live
        case locked
        case maxDurationS
        case maxPauseS
        case maxSilenceS
        case media
        case metadata
        case metrics
        case name
        case origin
        case ownerPrincipalId
        case peakLatencyS
        case peakListeners
        case publisher
        case purgeAfter
        case scriptId
        case scriptText
        case settings
        case shareCode
        case shareUrl
        case source
        case spans
        case speakerCount
        case spokenLanguage
        case startedAt
        case state
        case summarizedAt
        case summary
        case summaryLanguage
        case tags
        case title
        case updatedAt
        case wallDurationS
    }
}

public struct TranscriptionCharge: Codable, Hashable, Sendable {
    public var amount: Double
    public var audioSeconds: Double
    public var coveredSeconds: Double
    public var kind: String
    public var minimumApplied: Bool
    public var name: String?
    public var openedAt: String
    public var ratePerHour: Double
    public var secondsBilled: Double
    public var settledAt: String?
    public var state: String
    public var transcriptionId: String?

    public init(amount: Double, audioSeconds: Double, coveredSeconds: Double, kind: String, minimumApplied: Bool, openedAt: String, ratePerHour: Double, secondsBilled: Double, state: String, name: String? = nil, settledAt: String? = nil, transcriptionId: String? = nil) {
        self.amount = amount
        self.audioSeconds = audioSeconds
        self.coveredSeconds = coveredSeconds
        self.kind = kind
        self.minimumApplied = minimumApplied
        self.name = name
        self.openedAt = openedAt
        self.ratePerHour = ratePerHour
        self.secondsBilled = secondsBilled
        self.settledAt = settledAt
        self.state = state
        self.transcriptionId = transcriptionId
    }

    enum CodingKeys: String, CodingKey {
        case amount
        case audioSeconds
        case coveredSeconds
        case kind
        case minimumApplied
        case name
        case openedAt
        case ratePerHour
        case secondsBilled
        case settledAt
        case state
        case transcriptionId
    }
}

public struct TranscriptionEnded: Codable, Hashable, Sendable {
    public var transcriptionId: String
    public var type: String

    public init(transcriptionId: String) {
        self.transcriptionId = transcriptionId
        self.type = "transcription.ended"
    }

    enum CodingKeys: String, CodingKey {
        case transcriptionId
        case type
    }
}

public struct TranscriptionHistory: Codable, Hashable, Sendable {
    public var events: [HistoryEvent]
    public var nextCursor: String?

    public init(events: [HistoryEvent], nextCursor: String? = nil) {
        self.events = events
        self.nextCursor = nextCursor
    }

    enum CodingKeys: String, CodingKey {
        case events
        case nextCursor
    }
}

public struct TranscriptionJob: Codable, Hashable, Sendable {
    public var attempts: Int
    public var createdAt: String
    public var crop: CropWindow?
    public var error: String?
    public var errorCode: String?
    public var finishedAt: String?
    public var hasAudio: Bool
    public var hasVideo: Bool?
    public var peaks: [Double]?
    public var preview: Bool?
    public var progress: JobProgress
    public var queue: JobQueue?
    public var source: SourceInfo?
    public var startedAt: String?
    public var state: JobState
    public var transcriptionId: String
    public var videoNotKept: Bool?

    public init(attempts: Int, createdAt: String, hasAudio: Bool, progress: JobProgress, state: JobState, transcriptionId: String, crop: CropWindow? = nil, error: String? = nil, errorCode: String? = nil, finishedAt: String? = nil, hasVideo: Bool? = nil, peaks: [Double]? = nil, preview: Bool? = nil, queue: JobQueue? = nil, source: SourceInfo? = nil, startedAt: String? = nil, videoNotKept: Bool? = nil) {
        self.attempts = attempts
        self.createdAt = createdAt
        self.crop = crop
        self.error = error
        self.errorCode = errorCode
        self.finishedAt = finishedAt
        self.hasAudio = hasAudio
        self.hasVideo = hasVideo
        self.peaks = peaks
        self.preview = preview
        self.progress = progress
        self.queue = queue
        self.source = source
        self.startedAt = startedAt
        self.state = state
        self.transcriptionId = transcriptionId
        self.videoNotKept = videoNotKept
    }

    enum CodingKeys: String, CodingKey {
        case attempts
        case createdAt
        case crop
        case error
        case errorCode
        case finishedAt
        case hasAudio
        case hasVideo
        case peaks
        case preview
        case progress
        case queue
        case source
        case startedAt
        case state
        case transcriptionId
        case videoNotKept
    }
}

public struct TranscriptionLookup: Codable, Hashable, Sendable {
    public var transcription: Transcription?

    public init(transcription: Transcription? = nil) {
        self.transcription = transcription
    }

    enum CodingKeys: String, CodingKey {
        case transcription
    }
}

public struct TranscriptionMetadata: Codable, Hashable, Sendable {
    public var custom: [String: JSONValue]?
    public var description: String?
    public var episode: Double?
    public var event: String?
    public var externalId: String?
    public var externalUrl: String?
    public var license: String?
    public var location: String?
    public var recordedAt: String?

    public init(custom: [String: JSONValue]? = nil, description: String? = nil, episode: Double? = nil, event: String? = nil, externalId: String? = nil, externalUrl: String? = nil, license: String? = nil, location: String? = nil, recordedAt: String? = nil) {
        self.custom = custom
        self.description = description
        self.episode = episode
        self.event = event
        self.externalId = externalId
        self.externalUrl = externalUrl
        self.license = license
        self.location = location
        self.recordedAt = recordedAt
    }

    enum CodingKeys: String, CodingKey {
        case custom
        case description
        case episode
        case event
        case externalId
        case externalUrl
        case license
        case location
        case recordedAt
    }
}

public struct TranscriptionMetrics: Codable, Hashable, Sendable {
    public var settleP50S: Double?
    public var settleP95S: Double?
    public var silencePaused: Int
    public var suppressedSegments: Int?
    public var translationLatencyP50S: Double?

    public init(silencePaused: Int, settleP50S: Double? = nil, settleP95S: Double? = nil, suppressedSegments: Int? = nil, translationLatencyP50S: Double? = nil) {
        self.settleP50S = settleP50S
        self.settleP95S = settleP95S
        self.silencePaused = silencePaused
        self.suppressedSegments = suppressedSegments
        self.translationLatencyP50S = translationLatencyP50S
    }

    enum CodingKeys: String, CodingKey {
        case settleP50S
        case settleP95S
        case silencePaused
        case suppressedSegments
        case translationLatencyP50S
    }
}

public struct TranscriptionPage: Codable, Hashable, Sendable {
    public var nextCursor: String?
    public var total: Int?
    public var transcriptions: [Transcription]

    public init(transcriptions: [Transcription], nextCursor: String? = nil, total: Int? = nil) {
        self.nextCursor = nextCursor
        self.total = total
        self.transcriptions = transcriptions
    }

    enum CodingKeys: String, CodingKey {
        case nextCursor
        case total
        case transcriptions
    }
}

public struct TranscriptionRef: Codable, Hashable, Sendable {
    public var id: String
    public var lastRecordedAt: String?
    public var made: Bool?
    public var name: String
    public var recording: Bool
    public var source: CaptureSource

    public init(id: String, name: String, recording: Bool, source: CaptureSource, lastRecordedAt: String? = nil, made: Bool? = nil) {
        self.id = id
        self.lastRecordedAt = lastRecordedAt
        self.made = made
        self.name = name
        self.recording = recording
        self.source = source
    }

    enum CodingKeys: String, CodingKey {
        case id
        case lastRecordedAt
        case made
        case name
        case recording
        case source
    }
}

public struct TranscriptionStarted: Codable, Hashable, Sendable {
    public var transcriptionId: String
    public var type: String

    public init(transcriptionId: String) {
        self.transcriptionId = transcriptionId
        self.type = "transcription.started"
    }

    enum CodingKeys: String, CodingKey {
        case transcriptionId
        case type
    }
}

public struct TranslatedLine: Codable, Hashable, Sendable {
    public var sentenceId: Int
    public var text: String

    public init(sentenceId: Int, text: String) {
        self.sentenceId = sentenceId
        self.text = text
    }

    enum CodingKeys: String, CodingKey {
        case sentenceId
        case text
    }
}

public struct TranslationLines: Codable, Hashable, Sendable {
    public var items: [TranslatedLine]
    public var lang: String
    public var type: String

    public init(items: [TranslatedLine], lang: String) {
        self.items = items
        self.lang = lang
        self.type = "translation.lines"
    }

    enum CodingKeys: String, CodingKey {
        case items
        case lang
        case type
    }
}

public struct UpdateBroadcast: Codable, Hashable, Sendable {
    public var access: Access?
    public var code: String?
    public var name: String?
    public var password: String?
    public var settings: SettingsPatch?

    public init(access: Access? = nil, code: String? = nil, name: String? = nil, password: String? = nil, settings: SettingsPatch? = nil) {
        self.access = access
        self.code = code
        self.name = name
        self.password = password
        self.settings = settings
    }

    enum CodingKeys: String, CodingKey {
        case access
        case code
        case name
        case password
        case settings
    }
}

public struct UpdateMetadataField: Codable, Hashable, Sendable {
    public var capture: Capture?
    public var description: String?
    public var icon: String?
    public var label: String?
    public var options: [String]?
    public var position: Int?
    public var `public`: Bool?
    public var renameOptions: [String: String]?
    public var type: FieldType?

    public init(capture: Capture? = nil, description: String? = nil, icon: String? = nil, label: String? = nil, options: [String]? = nil, position: Int? = nil, public: Bool? = nil, renameOptions: [String: String]? = nil, type: FieldType? = nil) {
        self.capture = capture
        self.description = description
        self.icon = icon
        self.label = label
        self.options = options
        self.position = position
        self.public = `public`
        self.renameOptions = renameOptions
        self.type = type
    }

    enum CodingKeys: String, CodingKey {
        case capture
        case description
        case icon
        case label
        case options
        case position
        case `public`
        case renameOptions
        case type
    }
}

public struct UpdateShareLink: Codable, Hashable, Sendable {
    public var allowDownload: Bool?
    public var allowExport: Bool?
    public var allowTranslate: Bool?
    public var label: String?

    public init(allowDownload: Bool? = nil, allowExport: Bool? = nil, allowTranslate: Bool? = nil, label: String? = nil) {
        self.allowDownload = allowDownload
        self.allowExport = allowExport
        self.allowTranslate = allowTranslate
        self.label = label
    }

    enum CodingKeys: String, CodingKey {
        case allowDownload
        case allowExport
        case allowTranslate
        case label
    }
}

public struct UpdateTag: Codable, Hashable, Sendable {
    public var color: UpdateTagColor?
    public var name: String?

    public init(color: UpdateTagColor? = nil, name: String? = nil) {
        self.color = color
        self.name = name
    }

    enum CodingKeys: String, CodingKey {
        case color
        case name
    }
}

public struct UpdateTranscription: Codable, Hashable, Sendable {
    public var locked: Bool?
    public var metadata: MetadataPatch?
    public var name: String?
    public var settings: SettingsPatch?

    public init(locked: Bool? = nil, metadata: MetadataPatch? = nil, name: String? = nil, settings: SettingsPatch? = nil) {
        self.locked = locked
        self.metadata = metadata
        self.name = name
        self.settings = settings
    }

    enum CodingKeys: String, CodingKey {
        case locked
        case metadata
        case name
        case settings
    }
}

public struct UsageCharge: Codable, Hashable, Sendable {
    public var amount: Double
    public var correction: Bool
    public var date: String
    public var kind: String
    public var name: String?
    public var openedAt: String
    public var ratePerHour: Double
    public var realtimeSessionId: String?
    public var seconds: Double
    public var source: String
    public var state: String
    public var transcriptionId: String?

    public init(amount: Double, correction: Bool, date: String, kind: String, openedAt: String, ratePerHour: Double, seconds: Double, source: String, state: String, name: String? = nil, realtimeSessionId: String? = nil, transcriptionId: String? = nil) {
        self.amount = amount
        self.correction = correction
        self.date = date
        self.kind = kind
        self.name = name
        self.openedAt = openedAt
        self.ratePerHour = ratePerHour
        self.realtimeSessionId = realtimeSessionId
        self.seconds = seconds
        self.source = source
        self.state = state
        self.transcriptionId = transcriptionId
    }

    enum CodingKeys: String, CodingKey {
        case amount
        case correction
        case date
        case kind
        case name
        case openedAt
        case ratePerHour
        case realtimeSessionId
        case seconds
        case source
        case state
        case transcriptionId
    }
}

public struct UsageChargePage: Codable, Hashable, Sendable {
    public var charges: [UsageCharge]
    public var count: Int
    public var nextCursor: String?
    public var total: Double

    public init(charges: [UsageCharge], count: Int, total: Double, nextCursor: String? = nil) {
        self.charges = charges
        self.count = count
        self.nextCursor = nextCursor
        self.total = total
    }

    enum CodingKeys: String, CodingKey {
        case charges
        case count
        case nextCursor
        case total
    }
}

public struct UsageReport: Codable, Hashable, Sendable {
    public var endDate: String
    public var rows: [UsageRow]
    public var sources: [UsageSource]
    public var startDate: String
    public var total: Double
    public var tz: String

    public init(endDate: String, rows: [UsageRow], sources: [UsageSource], startDate: String, total: Double, tz: String) {
        self.endDate = endDate
        self.rows = rows
        self.sources = sources
        self.startDate = startDate
        self.total = total
        self.tz = tz
    }

    enum CodingKeys: String, CodingKey {
        case endDate
        case rows
        case sources
        case startDate
        case total
        case tz
    }
}

public struct UsageRow: Codable, Hashable, Sendable {
    public var amount: Double
    public var date: String
    public var kind: String
    public var seconds: Double
    public var source: String

    public init(amount: Double, date: String, kind: String, seconds: Double, source: String) {
        self.amount = amount
        self.date = date
        self.kind = kind
        self.seconds = seconds
        self.source = source
    }

    enum CodingKeys: String, CodingKey {
        case amount
        case date
        case kind
        case seconds
        case source
    }
}

public struct UsageSource: Codable, Hashable, Sendable {
    public var id: String
    public var name: String
    public var prefix: String?
    public var revoked: Bool

    public init(id: String, name: String, revoked: Bool, prefix: String? = nil) {
        self.id = id
        self.name = name
        self.prefix = prefix
        self.revoked = revoked
    }

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case prefix
        case revoked
    }
}

public struct VectorHit: Codable, Hashable, Sendable {
    public var linkCode: String
    public var linkName: String
    public var live: Bool
    public var matches: [[Int]]?
    public var mediaStart: Double
    public var passage: Passage
    public var recordedAt: String?
    public var rendered: String?
    public var score: Double
    public var sentenceId: Int
    public var shareCode: String?
    public var similarity: Double
    public var speaker: Int
    public var text: String
    public var transcriptionId: String
    public var vector: Bool
    public var wallStart: Double

    public init(linkCode: String, linkName: String, live: Bool, mediaStart: Double, passage: Passage, score: Double, sentenceId: Int, similarity: Double, speaker: Int, text: String, transcriptionId: String, vector: Bool, wallStart: Double, matches: [[Int]]? = nil, recordedAt: String? = nil, rendered: String? = nil, shareCode: String? = nil) {
        self.linkCode = linkCode
        self.linkName = linkName
        self.live = live
        self.matches = matches
        self.mediaStart = mediaStart
        self.passage = passage
        self.recordedAt = recordedAt
        self.rendered = rendered
        self.score = score
        self.sentenceId = sentenceId
        self.shareCode = shareCode
        self.similarity = similarity
        self.speaker = speaker
        self.text = text
        self.transcriptionId = transcriptionId
        self.vector = vector
        self.wallStart = wallStart
    }

    enum CodingKeys: String, CodingKey {
        case linkCode
        case linkName
        case live
        case matches
        case mediaStart
        case passage
        case recordedAt
        case rendered
        case score
        case sentenceId
        case shareCode
        case similarity
        case speaker
        case text
        case transcriptionId
        case vector
        case wallStart
    }
}

public struct VectorResults: Codable, Hashable, Sendable {
    public var allowance: Allowance
    public var hits: [VectorHit]
    public var query: String
    public var state: String

    public init(allowance: Allowance, hits: [VectorHit], query: String, state: String) {
        self.allowance = allowance
        self.hits = hits
        self.query = query
        self.state = state
    }

    enum CodingKeys: String, CodingKey {
        case allowance
        case hits
        case query
        case state
    }
}

public struct VoiceCatalogue: Codable, Hashable, Sendable {
    public var lang: String
    public var voices: [VoiceOption]

    public init(lang: String, voices: [VoiceOption]) {
        self.lang = lang
        self.voices = voices
    }

    enum CodingKeys: String, CodingKey {
        case lang
        case voices
    }
}

public struct VoiceOption: Codable, Hashable, Sendable {
    public var accent: String?
    public var auto: Bool?
    public var cloned: Bool
    public var consent: Consent?
    public var `default`: Bool
    public var gender: String?
    public var id: String
    public var lagS: Double?
    public var library: Bool?
    public var name: String
    public var previewUrl: String?
    public var quality: Int
    public var ready: Bool?
    public var speaker: Int?
    public var speakers: Int?

    public init(cloned: Bool, default: Bool, id: String, name: String, quality: Int, accent: String? = nil, auto: Bool? = nil, consent: Consent? = nil, gender: String? = nil, lagS: Double? = nil, library: Bool? = nil, previewUrl: String? = nil, ready: Bool? = nil, speaker: Int? = nil, speakers: Int? = nil) {
        self.accent = accent
        self.auto = auto
        self.cloned = cloned
        self.consent = consent
        self.default = `default`
        self.gender = gender
        self.id = id
        self.lagS = lagS
        self.library = library
        self.name = name
        self.previewUrl = previewUrl
        self.quality = quality
        self.ready = ready
        self.speaker = speaker
        self.speakers = speakers
    }

    enum CodingKeys: String, CodingKey {
        case accent
        case auto
        case cloned
        case consent
        case `default`
        case gender
        case id
        case lagS
        case library
        case name
        case previewUrl
        case quality
        case ready
        case speaker
        case speakers
    }
}

public struct VoiceTrack: Codable, Hashable, Sendable {
    public var chosenFor: [String]?
    public var clipDur: [String: Double]?
    public var clipParts: [String: Int]?
    public var clipRev: [String: String]?
    public var clips: [Int]
    public var durationS: Double?
    public var error: String?
    public var lang: String
    public var original: [Int]?
    public var state: String
    public var voice: String?
    public var voiceKey: String
    public var voices: String?
    public var wordTimes: [String: [[Double]]]?

    public init(clips: [Int], lang: String, state: String, voiceKey: String, chosenFor: [String]? = nil, clipDur: [String: Double]? = nil, clipParts: [String: Int]? = nil, clipRev: [String: String]? = nil, durationS: Double? = nil, error: String? = nil, original: [Int]? = nil, voice: String? = nil, voices: String? = nil, wordTimes: [String: [[Double]]]? = nil) {
        self.chosenFor = chosenFor
        self.clipDur = clipDur
        self.clipParts = clipParts
        self.clipRev = clipRev
        self.clips = clips
        self.durationS = durationS
        self.error = error
        self.lang = lang
        self.original = original
        self.state = state
        self.voice = voice
        self.voiceKey = voiceKey
        self.voices = voices
        self.wordTimes = wordTimes
    }

    enum CodingKeys: String, CodingKey {
        case chosenFor
        case clipDur
        case clipParts
        case clipRev
        case clips
        case durationS
        case error
        case lang
        case original
        case state
        case voice
        case voiceKey
        case voices
        case wordTimes
    }
}

public struct WarmRequest: Codable, Hashable, Sendable {
    public var canStart: Bool
    public var clientKind: ClientKind
    public var spokenLanguage: String?

    public init(canStart: Bool, clientKind: ClientKind, spokenLanguage: String? = nil) {
        self.canStart = canStart
        self.clientKind = clientKind
        self.spokenLanguage = spokenLanguage
    }

    enum CodingKeys: String, CodingKey {
        case canStart
        case clientKind
        case spokenLanguage
    }
}

public struct Word: Codable, Hashable, Sendable {
    public var alts: [WordAlt]?
    public var end: Double
    public var prob: Double?
    public var recognized: String?
    public var script: Bool?
    public var start: Double
    public var text: String

    public init(end: Double, start: Double, text: String, alts: [WordAlt]? = nil, prob: Double? = nil, recognized: String? = nil, script: Bool? = nil) {
        self.alts = alts
        self.end = end
        self.prob = prob
        self.recognized = recognized
        self.script = script
        self.start = start
        self.text = text
    }

    enum CodingKeys: String, CodingKey {
        case alts
        case end
        case prob
        case recognized
        case script
        case start
        case text
    }
}

public struct WordAlt: Codable, Hashable, Sendable {
    public var prob: Double
    public var text: String

    public init(prob: Double, text: String) {
        self.prob = prob
        self.text = text
    }

    enum CodingKeys: String, CodingKey {
        case prob
        case text
    }
}

public struct WordEdit: Codable, Hashable, Sendable {
    public var seq: Int
    public var to: String
    public var wordIdx: Int

    public init(seq: Int, to: String, wordIdx: Int) {
        self.seq = seq
        self.to = to
        self.wordIdx = wordIdx
    }

    enum CodingKeys: String, CodingKey {
        case seq
        case to
        case wordIdx
    }
}

public struct YearlyOptIn: Codable, Hashable, Sendable {
    public var acceptTerms: Bool?
    public var expectedPrice: Double?
    public var noNewWithdrawalPeriodShown: Bool?

    public init(acceptTerms: Bool? = nil, expectedPrice: Double? = nil, noNewWithdrawalPeriodShown: Bool? = nil) {
        self.acceptTerms = acceptTerms
        self.expectedPrice = expectedPrice
        self.noNewWithdrawalPeriodShown = noNewWithdrawalPeriodShown
    }

    enum CodingKeys: String, CodingKey {
        case acceptTerms
        case expectedPrice
        case noNewWithdrawalPeriodShown
    }
}
