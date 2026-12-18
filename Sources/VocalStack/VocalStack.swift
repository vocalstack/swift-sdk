import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

public final class VocalStack: Sendable {
    public static let version = "2.9.1"

    public let baseURL: String
    public let realtime: Realtime
    public let broadcasts: Broadcasts
    public let transcriptions: Transcriptions
    public let uploads: Uploads
    public let corrections: Corrections
    public let shareLinks: ShareLinks
    public let tags: Tags
    public let notion: Notion
    public let metadataFields: MetadataFields
    public let speakers: Speakers
    public let speakerInvites: SpeakerInvites
    public let voices: Voices
    public let search: Search
    public let support: SupportTickets
    public let me: Me
    public let connect: Connect
    public let billing: Billing
    public let languages: Languages
    public let rtmp: Rtmp
    public let events: Events
    public let meta: Meta

    let transport: Transport

    public convenience init(
        baseURL: String? = nil,
        apiKey: String? = nil,
        token: String? = nil,
        actingPrincipal: String? = nil,
        deviceId: String? = nil,
        maxRetries: Int = 2,
        timeout: Double = 300,
        readyDeadline: Double = RealtimeSession.defaultReadyDeadline,
        configuration: URLSessionConfiguration = .default
    ) {
        precondition(apiKey == nil || token == nil, "VocalStack: pass apiKey (a server) or token (an app), not both")
        let fixed = token
        self.init(
            baseURL: baseURL, apiKey: apiKey, tokenProvider: fixed.map { t -> TokenProvider in { @Sendable in t } }, actingPrincipal: actingPrincipal, deviceId: deviceId,
            maxRetries: maxRetries, timeout: timeout, readyDeadline: readyDeadline, configuration: configuration)
    }

    public init(
        baseURL: String? = nil,
        apiKey: String? = nil,
        tokenProvider: TokenProvider?,
        actingPrincipal: String? = nil,
        deviceId: String? = nil,
        maxRetries: Int = 2,
        timeout: Double = 300,
        readyDeadline: Double = RealtimeSession.defaultReadyDeadline,
        configuration: URLSessionConfiguration = .default
    ) {
        precondition(apiKey == nil || tokenProvider == nil, "VocalStack: pass apiKey (a server) or a token (an app), not both")
        let t = Transport(
            baseURL: baseURL, apiKey: apiKey, token: tokenProvider, actingPrincipal: actingPrincipal, deviceId: deviceId,
            maxRetries: maxRetries, timeout: timeout, readyDeadline: readyDeadline, configuration: configuration)
        transport = t
        self.baseURL = t.baseURL
        realtime = Realtime(t)
        broadcasts = Broadcasts(t)
        transcriptions = Transcriptions(t)
        uploads = Uploads(t)
        corrections = Corrections(t)
        shareLinks = ShareLinks(t)
        tags = Tags(t)
        notion = Notion(t)
        metadataFields = MetadataFields(t)
        speakers = Speakers(t)
        speakerInvites = SpeakerInvites(t)
        voices = Voices(t)
        search = Search(t)
        support = SupportTickets(t)
        me = Me(t)
        connect = Connect(t)
        billing = Billing(t)
        languages = Languages(t)
        rtmp = Rtmp(t)
        events = Events(t)
        meta = Meta(t)
    }
}
