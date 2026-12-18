import Foundation

public class ParentResource<Model: Decodable & Sendable, Update: Encodable & Sendable>: ResourceGroup, @unchecked Sendable {
    let base: String
    let key: String

    init(_ t: Transport, base: String, key: String) {
        self.base = base
        self.key = key
        super.init(t)
    }

    func path(_ id: String, _ rest: String = "") -> String { "\(base)/\(seg(id))\(rest)" }

    public func update(_ id: String, _ body: Update) async throws -> Model {
        try await t.call(Model.self, "PATCH", path(id), body: jsonBody(body))
    }

    public func archive(_ id: String) async throws -> Model {
        try await t.call(Model.self, "POST", path(id, "/archive"))
    }

    public func restore(_ id: String) async throws -> Model {
        try await t.call(Model.self, "POST", path(id, "/restore"))
    }

    public func purge(_ id: String) async throws {
        try await t.void("POST", path(id, "/purge"))
    }

    public func archiveMany(_ ids: [String]) async throws -> ManyResult {
        try await t.call(ManyResult.self, "POST", "\(base)/archive", body: jsonBody(ManyIds(ids: ids)))
    }

    public func restoreMany(_ ids: [String]) async throws -> ManyResult {
        try await t.call(ManyResult.self, "POST", "\(base)/restore", body: jsonBody(ManyIds(ids: ids)))
    }

    public func purgeMany(_ ids: [String]) async throws -> ManyResult {
        try await t.call(ManyResult.self, "POST", "\(base)/purge", body: jsonBody(ManyIds(ids: ids)))
    }

    public func listShareLinks(_ id: String) async throws -> [ShareLink] {
        let p = path(id, "/share-links")
        return try decodeAll(ShareLink.self, try await allPages("links") { c in try await self.t.json("GET", p, query: Query([("cursor", c)])) })
    }

    public func listScripts(_ id: String) async throws -> [Script] {
        let data = try await t.json("GET", path(id, "/scripts"))
        return try decodeAll(Script.self, data?["scripts"]?.arrayValue ?? [])
    }

    public func createShareLink(_ id: String, _ body: CreateShareLink) async throws -> ShareLink {
        try await t.call(ShareLink.self, "POST", path(id, "/share-links"), body: jsonBody(body))
    }

    public func events(_ id: String, listenerToken: String? = nil, shareCode: String? = nil) async throws -> EventSocket {
        let url = t.wsURL(path(id, "/events"), Query(listenerPairs(listenerToken, shareCode)))
        return try await EventSocket.open(url, headers: try await t.authHeaders(), deadline: t.readyDeadline)
    }

    func listAll(_ lifecycle: String, _ extra: Query = Query()) async throws -> [Model] {
        let items = try await allPages(key) { c in
            var q = Query([("lifecycle", lifecycle), ("cursor", c)])
            q.items += extra.items
            return try await self.t.json("GET", self.base, query: q)
        }
        return try decodeAll(Model.self, items)
    }
}

public final class Broadcasts: ParentResource<Broadcast, UpdateBroadcast>, @unchecked Sendable {
    init(_ t: Transport) {
        super.init(t, base: "/v1/broadcasts", key: "broadcasts")
    }

    public func list(lifecycle: String = "active") async throws -> [Broadcast] {
        try await listAll(lifecycle)
    }

    public func get(_ id: String) async throws -> Broadcast {
        try await t.call(Broadcast.self, "GET", path(id))
    }

    public func create(_ body: CreateBroadcast, idempotencyKey: String? = nil) async throws -> Broadcast {
        try await t.call(Broadcast.self, "POST", base, body: jsonBody(body), idempotencyKey: idempotencyKey)
    }

    public func record(_ id: String, _ body: StartLiveTranscription = StartLiveTranscription(), idempotencyKey: String? = nil) async throws
        -> PublishGrant
    {
        try await t.call(PublishGrant.self, "POST", path(id, "/record"), body: jsonBody(body), idempotencyKey: idempotencyKey)
    }

    public func addAudioSource(_ id: String, _ body: CreateAudioSource) async throws -> Broadcast {
        try await t.call(Broadcast.self, "POST", path(id, "/audio-sources"), body: jsonBody(body))
    }

    public func removeAudioSource(_ id: String, sourceId: String) async throws -> Broadcast {
        try await t.call(Broadcast.self, "DELETE", path(id, "/audio-sources/\(seg(sourceId))"))
    }

    public func checkAudioSource(_ id: String, sourceId: String, fresh: Bool = false) async throws -> AudioSourceCheck {
        try await t.call(
            AudioSourceCheck.self, "GET", path(id, "/audio-sources/\(seg(sourceId))/check"), query: Query([("fresh", fresh ? true : nil)]))
    }
}

public struct ExportOptions: Sendable, Hashable {
    public var lang: String?
    public var speakerLabels: String?
    public var timestamps: String?
    public var startS: Double?
    public var endS: Double?
    public var summary: Bool?
    public var listenerToken: String?
    public var shareCode: String?

    public init(
        lang: String? = nil,
        speakerLabels: String? = nil,
        timestamps: String? = nil,
        startS: Double? = nil,
        endS: Double? = nil,
        summary: Bool? = nil,
        listenerToken: String? = nil,
        shareCode: String? = nil
    ) {
        self.lang = lang
        self.speakerLabels = speakerLabels
        self.timestamps = timestamps
        self.startS = startS
        self.endS = endS
        self.summary = summary
        self.listenerToken = listenerToken
        self.shareCode = shareCode
    }
}

let terminalJobStates: Set<String> = ["done", "failed", "stopped", "cropping"]

public final class Transcriptions: ParentResource<Transcription, UpdateTranscription>, @unchecked Sendable {
    init(_ t: Transport) {
        super.init(t, base: "/v1/transcriptions", key: "transcriptions")
    }

    public func get(_ id: String, listenerToken: String? = nil, shareCode: String? = nil) async throws -> Transcription {
        try await t.call(Transcription.self, "GET", path(id), query: Query(listenerPairs(listenerToken, shareCode)))
    }

    public func list(lifecycle: String = "active", filters: TranscriptionFilters = TranscriptionFilters()) async throws -> [Transcription] {
        var q = Query()
        filters.apply(to: &q)
        return try await listAll(lifecycle, q)
    }

    public func listPage(
        lifecycle: String = "active", cursor: String? = nil, limit: Int? = nil, filters: TranscriptionFilters = TranscriptionFilters()
    ) async throws -> TranscriptionPage {
        var q = Query([("lifecycle", lifecycle), ("cursor", cursor), ("limit", limit)])
        filters.apply(to: &q)
        return try await t.call(TranscriptionPage.self, "GET", base, query: q)
    }

    public func create(_ options: CreateTranscription, idempotencyKey: String? = nil) async throws -> Transcription {
        try await t.call(Transcription.self, "POST", base, body: jsonBody(options), idempotencyKey: idempotencyKey)
    }

    public func create(
        file: FileSource, fileName: String? = nil, options: CreateTranscription = CreateTranscription(), idempotencyKey: String? = nil
    ) async throws -> Transcription {
        let (name, data) = try file.read(fileName: fileName, defaultName: "upload")
        var m = Multipart()
        m.parts.append(.init(name: "options", data: try JSONCoding.encoder.encode(options)))
        m.parts.append(.init(name: "file", fileName: name, contentType: "application/octet-stream", data: data))
        return try await t.call(Transcription.self, "POST", base, body: .multipart(m), idempotencyKey: idempotencyKey)
    }

    public func createFromUrl(_ url: String, options: CreateTranscription = CreateTranscription(), idempotencyKey: String? = nil) async throws
        -> Transcription
    {
        var o = options
        o.url = url
        return try await create(o, idempotencyKey: idempotencyKey)
    }

    public func createLive(_ body: CreateLiveTranscription, idempotencyKey: String? = nil) async throws
        -> Transcription
    {
        try await t.call(Transcription.self, "POST", "\(base)/live", body: jsonBody(body), idempotencyKey: idempotencyKey)
    }

    public func lookup(_ url: String) async throws -> Transcription? {
        let data = try await t.json("GET", "\(base)/lookup", query: Query([("url", url)]))
        guard let tx = data?["transcription"], !tx.isNull else { return nil }
        return try decodeValue(Transcription.self, tx)
    }

    public func probe(_ url: String, cursor: String? = nil) async throws -> LinkProbe {
        try await t.call(LinkProbe.self, "GET", "\(base)/probe", query: Query([("url", url), ("cursor", cursor)]))
    }

    public func attachBroadcast(_ id: String, broadcastId: String) async throws -> Transcription {
        try await t.call(Transcription.self, "PUT", path(id, "/broadcasts/\(seg(broadcastId))"))
    }

    public func detachBroadcast(_ id: String, broadcastId: String) async throws -> Transcription {
        try await t.call(Transcription.self, "DELETE", path(id, "/broadcasts/\(seg(broadcastId))"))
    }

    public func nameAppearance(_ id: String, appearance: Int, name: String?) async throws {
        let body: JSONValue = ["name": name.map(JSONValue.string) ?? .null]
        try await t.void("PUT", path(id, "/appearances/\(appearance)"), body: jsonBody(body))
    }

    public func start(_ id: String, _ body: StartLiveTranscription = StartLiveTranscription(), idempotencyKey: String? = nil) async throws
        -> PublishGrant
    {
        try await t.call(PublishGrant.self, "POST", path(id, "/start"), body: jsonBody(body), idempotencyKey: idempotencyKey)
    }

    public func pause(_ id: String) async throws -> Transcription {
        try await t.call(Transcription.self, "POST", path(id, "/pause"))
    }

    public func resume(_ id: String) async throws -> Transcription {
        try await t.call(Transcription.self, "POST", path(id, "/resume"))
    }

    public func stop(_ id: String, reason: String? = nil) async throws -> Transcription {
        try await t.call(Transcription.self, "POST", path(id, "/stop"), body: jsonBody(StopRequest(reason: reason)))
    }

    public func publishToken(_ id: String, takeover: Bool = false) async throws -> PublishGrant {
        let body: JSONValue = ["takeover": .bool(takeover)]
        return try await t.call(PublishGrant.self, "POST", path(id, "/publish-token"), body: jsonBody(body))
    }

    public func publish(_ grant: PublishGrant, options: RealtimeConnectOptions = RealtimeConnectOptions()) async throws -> RealtimeSession {
        guard let streamURL = grant.streamUrl, !streamURL.isEmpty else {
            throw VocalStackError(code: "invalid_state", message: "this grant has no streamUrl")
        }
        var o = options
        if o.readyDeadline == nil { o.readyDeadline = t.readyDeadline }
        if o.opus { o.opus = await takesOpus() }
        return try await RealtimeSession.connect(sessionId: grant.sessionId ?? grant.transcription.id, streamURL: streamURL, options: o)
    }

    func takesOpus() async -> Bool {
        guard let caps = try? await t.json("GET", "/v1/realtime/capabilities") else { return false }
        return caps["audio"]?["codecs"]?.arrayValue?.contains(.string("opus")) ?? false
    }

    public func job(_ id: String) async throws -> TranscriptionJob {
        try await t.call(TranscriptionJob.self, "GET", path(id, "/job"))
    }

    public func startJob(_ id: String, startS: Double? = nil, endS: Double? = nil) async throws -> TranscriptionJob {
        try await t.call(TranscriptionJob.self, "POST", path(id, "/job/start"), body: jsonBody(StartJob(endS: endS, startS: startS)))
    }

    public func retryJob(_ id: String) async throws -> TranscriptionJob {
        try await t.call(TranscriptionJob.self, "POST", path(id, "/job/retry"))
    }

    public func jobPreview(_ id: String) async throws -> Data {
        try await t.bytes(path(id, "/job/preview"))
    }

    public func waitForJob(
        _ id: String,
        interval: Double = 2,
        timeout: Double? = nil,
        onProgress: (@Sendable (TranscriptionJob) -> Void)? = nil
    ) async throws -> TranscriptionJob {
        let deadline = timeout.map { Date().addingTimeInterval($0) }
        while true {
            let j = try await job(id)
            onProgress?(j)
            if terminalJobStates.contains(j.state.rawValue) { return j }
            if let deadline, Date().addingTimeInterval(interval) > deadline {
                throw VocalStackError(code: "timeout", message: "job still \(j.state.rawValue) after \(timeout ?? 0)s", retryable: true)
            }
            try await Task.sleep(nanoseconds: UInt64(interval * 1_000_000_000))
        }
    }

    public func transcript(
        _ id: String, after: Int? = nil, lang: String? = nil, listenerToken: String? = nil, shareCode: String? = nil
    ) async throws -> TranscriptSnapshot {
        let q = Query(listenerPairs(listenerToken, shareCode) + [("after", after), ("lang", lang)])
        return try await t.call(TranscriptSnapshot.self, "GET", path(id, "/transcript"), query: q)
    }

    func snapshot(_ id: String, after: Int?, lang: String?, listenerToken: String?, shareCode: String?, asOwner: Bool) async throws
        -> TranscriptSnapshot
    {
        let q = Query(listenerPairs(listenerToken, shareCode) + [("lang", lang), ("after", after), ("role", asOwner ? nil : "listener")])
        return try await t.call(TranscriptSnapshot.self, "GET", path(id, "/transcript"), query: q, anonymous: !asOwner)
    }

    public func translation(
        _ id: String, lang: String, sentences: [Int]? = nil, listenerToken: String? = nil, shareCode: String? = nil
    ) async throws -> TranscriptionsTranslationResponse {
        let s = sentences.flatMap { $0.isEmpty ? nil : $0.map(String.init).joined(separator: ",") }
        let q = Query(listenerPairs(listenerToken, shareCode) + [("lang", lang), ("sentences", s)])
        return try await t.call(TranscriptionsTranslationResponse.self, "GET", path(id, "/translation"), query: q)
    }

    public func summarize(_ id: String, idempotencyKey: String? = nil) async throws -> SummaryStatus {
        try await t.call(SummaryStatus.self, "POST", path(id, "/summarize"), idempotencyKey: idempotencyKey)
    }

    public func summary(_ id: String, lang: String? = nil, listenerToken: String? = nil, shareCode: String? = nil) async throws
        -> SummaryStatus
    {
        try await t.call(SummaryStatus.self, "GET", path(id, "/summary"), query: Query(listenerPairs(listenerToken, shareCode) + [("lang", lang)]))
    }

    public func export(_ id: String, format: String, options: ExportOptions = ExportOptions()) async throws -> Data {
        let q = Query([
            ("format", format), ("lang", options.lang), ("shareCode", options.shareCode), ("listenerToken", options.listenerToken),
            ("speakerLabels", options.speakerLabels), ("timestamps", options.timestamps), ("startS", options.startS),
            ("endS", options.endS), ("summary", options.summary == true ? "true" : nil),
        ])
        return try await t.bytes(path(id, "/export"), query: q)
    }

    public func audio(
        _ id: String, kind: String? = nil, lang: String? = nil, format: String? = nil, listenerToken: String? = nil, shareCode: String? = nil
    ) async throws -> String {
        let q = Query(listenerPairs(listenerToken, shareCode) + [("kind", kind), ("lang", lang), ("format", format)])
        let r = try await t.raw("GET", path(id, "/audio"), query: q)
        guard let loc = r.location, !loc.isEmpty else {
            throw VocalStackError(code: "not_found", message: "no signed URL in the redirect", status: r.status)
        }
        return loc
    }

    public func audioClip(_ id: String, startS: Double, endS: Double, listenerToken: String? = nil, shareCode: String? = nil) async throws
        -> Data
    {
        let q = Query(listenerPairs(listenerToken, shareCode) + [("startS", startS), ("endS", endS)])
        return try await t.bytes(path(id, "/audio/clip"), query: q)
    }

    public func mediaToken(_ id: String) async throws -> TranscriptionsMediaTokenResponse {
        try await t.call(TranscriptionsMediaTokenResponse.self, "GET", path(id, "/media-token"))
    }

    public func voice(_ id: String, lang: String? = nil, listenerToken: String? = nil, shareCode: String? = nil) async throws -> [VoiceTrack] {
        let data = try await t.json("GET", path(id, "/voice"), query: Query(listenerPairs(listenerToken, shareCode) + [("lang", lang)]))
        return try decodeAll(VoiceTrack.self, data?.arrayValue ?? [])
    }

    public func requestVoice(
        _ id: String,
        langs: [String],
        voices: String? = nil,
        near: Int? = nil,
        consent: Bool? = nil,
        whenFinished: Bool? = nil,
        listenerToken: String? = nil,
        shareCode: String? = nil,
        idempotencyKey: String? = nil
    ) async throws -> [VoiceTrack] {
        let body = TranscriptionsRequestVoiceRequest(langs: langs, consent: consent, near: near, voices: voices.map { TranscriptionsRequestVoiceRequestVoices(rawValue: $0) }, whenFinished: whenFinished)
        let data = try await t.json(
            "POST", path(id, "/voice"), query: Query(listenerPairs(listenerToken, shareCode)), body: jsonBody(body), idempotencyKey: idempotencyKey)
        return try decodeAll(VoiceTrack.self, data?.arrayValue ?? [])
    }

    public func voiceClip(
        _ id: String,
        sentence: Int,
        lang: String,
        format: String? = nil,
        voices: String? = nil,
        voice: String? = nil,
        part: Int? = nil,
        listenerToken: String? = nil,
        shareCode: String? = nil
    ) async throws -> Data {
        let q = Query(
            listenerPairs(listenerToken, shareCode) + [
                ("lang", lang), ("voices", voices), ("voice", voice), ("format", format), ("part", part == 0 ? nil : part),
            ])
        return try await t.bytes(path(id, "/voice/\(sentence)"), query: q)
    }

    public func corrections(_ id: String) async throws -> [Correction] {
        let p = path(id, "/corrections")
        return try decodeAll(Correction.self, try await allPages("corrections") { c in try await self.t.json("GET", p, query: Query([("cursor", c)])) })
    }

    public func correctionsPage(_ id: String, cursor: String? = nil, limit: Int? = nil) async throws -> CorrectionPage {
        try await t.call(CorrectionPage.self, "GET", path(id, "/corrections"), query: Query([("cursor", cursor), ("limit", limit)]))
    }

    public func applyCorrections(_ id: String, _ batch: CorrectionBatch) async throws -> [Correction] {
        let data = try await t.json("POST", path(id, "/corrections"), body: jsonBody(batch))
        return try decodeAll(Correction.self, data?["corrections"]?.arrayValue ?? [])
    }

    public func retranscribe(_ id: String, seqs: [Int], lang: String) async throws -> [Correction] {
        let data = try await t.json("POST", path(id, "/retranscribe"), body: jsonBody(RetranscribeLine(lang: lang, seqs: seqs)))
        return try decodeAll(Correction.self, data?["corrections"]?.arrayValue ?? [])
    }

    public func history(_ id: String, after: Int? = nil, limit: Int? = nil) async throws -> [HistoryEvent] {
        let p = path(id, "/history")
        let items = try await allPages("events") { c in
            let q = c != nil ? Query([("cursor", c), ("limit", limit)]) : Query([("after", after), ("limit", limit)])
            return try await self.t.json("GET", p, query: q)
        }
        return try decodeAll(HistoryEvent.self, items)
    }

    public func historyPage(_ id: String, cursor: String? = nil, after: Int? = nil, limit: Int? = nil) async throws -> TranscriptionHistory {
        try await t.call(
            TranscriptionHistory.self, "GET", path(id, "/history"), query: Query([("cursor", cursor), ("after", after), ("limit", limit)]))
    }

    public func subscribe(_ id: String, options: SubscribeOptions = SubscribeOptions()) async throws -> Subscription {
        let url = t.wsURL(
            path(id, "/subscribe"),
            Query(
                [("lang", options.lang)] + listenerPairs(options.listenerToken, options.shareCode) + [
                    ("role", options.asOwner ? nil : "listener"), ("device", t.deviceId),
                ]))
        let headers = options.asOwner ? try await t.authHeaders() : [:]
        return try await Subscription.open(
            transcriptionId: id, url: url, headers: headers, options: options,
            snapshot: { [self] after, lang in
                try await self.snapshot(
                    id, after: after, lang: lang, listenerToken: options.listenerToken, shareCode: options.shareCode, asOwner: options.asOwner)
            })
    }
}
