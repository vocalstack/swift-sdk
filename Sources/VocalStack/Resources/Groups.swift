import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

public final class Corrections: ResourceGroup, @unchecked Sendable {
    public func revert(_ correctionId: String) async throws -> Correction {
        try await t.call(Correction.self, "POST", "/v1/corrections/\(seg(correctionId))/revert")
    }
}

public final class ShareLinks: ResourceGroup, @unchecked Sendable {
    public func open(_ code: String) async throws -> SharedTranscript {
        try await t.call(SharedTranscript.self, "GET", "/v1/shares/\(seg(code))", anonymous: true)
    }

    public func update(_ id: String, _ body: UpdateShareLink) async throws -> ShareLink {
        try await t.call(ShareLink.self, "PATCH", "/v1/share-links/\(seg(id))", body: jsonBody(body))
    }

    public func revoke(_ id: String) async throws -> ShareLink {
        try await t.call(ShareLink.self, "DELETE", "/v1/share-links/\(seg(id))")
    }
}

public final class SupportTickets: ResourceGroup, @unchecked Sendable {
    public func createTicket(_ body: CreateSupportTicket) async throws -> SupportTicket {
        try await t.call(SupportTicket.self, "POST", "/v1/support/tickets", body: jsonBody(body))
    }

    public func listTickets() async throws -> [SupportTicket] {
        try decodeAll(
            SupportTicket.self,
            try await allPages("tickets") { c in try await self.t.json("GET", "/v1/support/tickets", query: Query([("cursor", c)])) })
    }

    public func getTicket(_ id: String) async throws -> SupportThread {
        try await t.call(SupportThread.self, "GET", "/v1/support/tickets/\(seg(id))")
    }

    public func replyTicket(_ id: String, message: String) async throws -> SupportMessage {
        try await t.call(SupportMessage.self, "POST", "/v1/support/tickets/\(seg(id))/messages", body: jsonBody(ReplySupportTicket(message: message)))
    }

    public func closeTicket(_ id: String) async throws -> SupportTicket {
        try await t.call(SupportTicket.self, "POST", "/v1/support/tickets/\(seg(id))/close")
    }
}

public final class Tags: ResourceGroup, @unchecked Sendable {
    public func list() async throws -> [Tag] {
        try decodeAll(Tag.self, try await allPages("tags") { c in try await self.t.json("GET", "/v1/tags", query: Query([("cursor", c)])) })
    }

    public func create(_ body: CreateTag) async throws -> Tag {
        try await t.call(Tag.self, "POST", "/v1/tags", body: jsonBody(body))
    }

    public func update(_ id: String, _ body: UpdateTag) async throws -> Tag {
        try await t.call(Tag.self, "PATCH", "/v1/tags/\(seg(id))", body: jsonBody(body))
    }

    public func delete(_ id: String) async throws {
        try await t.void("DELETE", "/v1/tags/\(seg(id))")
    }

    public func tagTranscriptions(_ id: String, add: [String] = [], remove: [String] = []) async throws -> Tag {
        try await t.call(Tag.self, "POST", "/v1/tags/\(seg(id))/transcriptions", body: jsonBody(TagTranscriptions(add: add, remove: remove)))
    }
}

public final class Notion: ResourceGroup, @unchecked Sendable {
    public func status() async throws -> NotionStatus {
        try await t.call(NotionStatus.self, "GET", "/v1/notion")
    }

    public func destinations(q: String? = nil) async throws -> [NotionDestination] {
        let data = try await t.json("GET", "/v1/notion/destinations", query: Query([("q", q)]))
        return try decodeAll(NotionDestination.self, data?["destinations"]?.arrayValue ?? [])
    }

    public func send(_ transcriptionId: String, target: NotionTarget, options: NotionSendOptions? = nil) async throws -> NotionSend {
        try await t.call(
            NotionSend.self, "POST", "/v1/transcriptions/\(seg(transcriptionId))/notion",
            body: jsonBody(NotionSendRequest(target: target, options: options)))
    }

    public func sendStatus(_ transcriptionId: String) async throws -> NotionSendStatus {
        try await t.call(NotionSendStatus.self, "GET", "/v1/transcriptions/\(seg(transcriptionId))/notion")
    }
}

public final class MetadataFields: ResourceGroup, @unchecked Sendable {
    public func list() async throws -> [MetadataField] {
        let data = try await t.json("GET", "/v1/metadata-fields")
        return try decodeAll(MetadataField.self, data?["fields"]?.arrayValue ?? [])
    }

    public func create(_ body: CreateMetadataField) async throws -> MetadataField {
        try await t.call(MetadataField.self, "POST", "/v1/metadata-fields", body: jsonBody(body))
    }

    public func update(_ id: String, _ body: UpdateMetadataField, resetting: [String] = []) async throws -> MetadataField {
        var value = try JSONValue(encoding: body)
        if !resetting.isEmpty, case .object(var o) = value {
            for k in resetting where ["capture", "description", "icon"].contains(k) { o[k] = .null }
            value = .object(o)
        }
        return try await t.call(MetadataField.self, "PATCH", "/v1/metadata-fields/\(seg(id))", body: jsonBody(value))
    }

    public func delete(_ id: String) async throws {
        try await t.void("DELETE", "/v1/metadata-fields/\(seg(id))")
    }

    public func values(_ id: String, q: String? = nil, limit: Int? = nil) async throws -> [MetadataValue] {
        let data = try await t.json("GET", "/v1/metadata-fields/\(seg(id))/values", query: Query([("q", q), ("limit", limit)]))
        return try decodeAll(MetadataValue.self, data?["values"]?.arrayValue ?? [])
    }

    public func icons() async throws -> [MetadataIcon] {
        let data = try await t.json("GET", "/v1/metadata-icons")
        return try decodeAll(MetadataIcon.self, data?["icons"]?.arrayValue ?? [])
    }

    public func types() async throws -> [MetadataFieldTypeInfo] {
        let data = try await t.json("GET", "/v1/metadata-field-types")
        return try decodeAll(MetadataFieldTypeInfo.self, data?["types"]?.arrayValue ?? [])
    }
}

public final class Uploads: ResourceGroup, @unchecked Sendable {
    public func create(name: String, bytes: Int, mime: String? = nil) async throws -> FileUpload {
        try await t.call(FileUpload.self, "POST", "/v1/uploads", body: jsonBody(CreateFileUpload(bytes: bytes, name: name, mime: mime)))
    }

    public func complete(_ id: String, parts: [FileUploadedPart]) async throws -> FileUpload {
        try await t.call(FileUpload.self, "POST", "/v1/uploads/\(seg(id))/complete", body: jsonBody(CompleteFileUpload(parts: parts)))
    }

    public func send(
        _ file: FileSource,
        fileName: String? = nil,
        mime: String? = nil,
        concurrency: Int = 4,
        onProgress: (@Sendable (Int, Int) -> Void)? = nil
    ) async throws -> FileUpload {
        let size: Int
        let name: String
        let reader: @Sendable (Int, Int) throws -> Data
        switch file {
        case .data(let d):
            size = d.count
            name = fileName ?? "upload"
            reader = { start, n in d.subdata(in: start..<min(d.count, start + n)) }
        case .file(let url):
            let attrs = try FileManager.default.attributesOfItem(atPath: url.path)
            size = (attrs[.size] as? NSNumber)?.intValue ?? 0
            name = fileName ?? url.lastPathComponent
            reader = { start, n in
                let fh = try FileHandle(forReadingFrom: url)
                defer { try? fh.close() }
                try fh.seek(toOffset: UInt64(start))
                return fh.readData(ofLength: n)
            }
        }
        let up = try await create(name: name, bytes: size, mime: mime)
        let parts = up.parts ?? []
        let partBytes = up.partBytes
        let session = t.session
        let progress = Progress(total: size, onProgress: onProgress)
        let etags = try await withThrowingTaskGroup(of: (Int, String).self) { group -> [Int: String] in
            var out: [Int: String] = [:]
            var next = 0
            func add() {
                guard next < parts.count else { return }
                let part = parts[next]
                next += 1
                group.addTask {
                    let body = try reader((part.number - 1) * partBytes, part.bytes)
                    let etag = try await Uploads.put(session, part, body)
                    await progress.add(part.bytes)
                    return (part.number, etag)
                }
            }
            for _ in 0..<max(1, concurrency) { add() }
            while let (n, e) = try await group.next() {
                out[n] = e
                add()
            }
            return out
        }
        let done = etags.keys.sorted().map { FileUploadedPart(etag: etags[$0]!, number: $0) }
        return try await complete(up.id, parts: done)
    }

    static func put(_ session: URLSession, _ part: FileUploadPart, _ body: Data) async throws -> String {
        guard let url = URL(string: part.url) else {
            throw VocalStackError(code: "invalid_state", message: "part \(part.number) has no URL")
        }
        var req = URLRequest(url: url)
        req.httpMethod = "PUT"
        req.httpBody = body
        for attempt in 0..<3 {
            let response: URLResponse
            do {
                (_, response) = try await session.data(for: req)
            } catch {
                if Task.isCancelled { throw CancellationError() }
                if attempt == 2 {
                    throw VocalStackError(code: "unavailable", message: "part \(part.number) could not reach storage", retryable: true)
                }
                continue
            }
            let http = response as? HTTPURLResponse
            let status = http?.statusCode ?? 0
            if status < 300 {
                guard let etag = http?.value(forHTTPHeaderField: "ETag"), !etag.isEmpty else {
                    throw VocalStackError(code: "unavailable", message: "part \(part.number) was sent but storage gave no ETag")
                }
                return etag
            }
            if status < 500 || attempt == 2 {
                throw VocalStackError(code: "invalid_state", message: "storage refused part \(part.number) (\(status))")
            }
        }
        throw VocalStackError(code: "unavailable", message: "part \(part.number) could not reach storage", retryable: true)
    }

    actor Progress {
        var sent = 0
        let total: Int
        let onProgress: (@Sendable (Int, Int) -> Void)?

        init(total: Int, onProgress: (@Sendable (Int, Int) -> Void)?) {
            self.total = total
            self.onProgress = onProgress
        }

        func add(_ n: Int) {
            sent += n
            onProgress?(sent, total)
        }
    }
}

public final class Voices: ResourceGroup, @unchecked Sendable {
    public func available(
        lang: String, transcription: String? = nil, listenerToken: String? = nil, shareCode: String? = nil, asOwner: Bool = true
    ) async throws -> VoiceCatalogue {
        let q = Query(listenerPairs(listenerToken, shareCode) + [("lang", lang), ("transcription", transcription)])
        return try await t.call(VoiceCatalogue.self, "GET", "/v1/voices/available", query: q, anonymous: !asOwner)
    }

    public func preview(voice: String, lang: String, format: String? = nil) async throws -> Data {
        try await t.bytes("/v1/voices/preview", query: Query([("voice", voice), ("lang", lang), ("format", format)]))
    }
}

public final class Speakers: ResourceGroup, @unchecked Sendable {
    public func list(lifecycle: String? = nil) async throws -> [Speaker] {
        try decodeAll(
            Speaker.self,
            try await allPages("speakers") { c in
                try await self.t.json("GET", "/v1/speakers", query: Query([("lifecycle", lifecycle), ("cursor", c)]))
            })
    }

    public func get(_ id: String) async throws -> Speaker {
        try await t.call(Speaker.self, "GET", "/v1/speakers/\(seg(id))")
    }

    public func archive(_ id: String) async throws -> Speaker {
        try await t.call(Speaker.self, "POST", "/v1/speakers/\(seg(id))/archive")
    }

    public func restore(_ id: String) async throws -> Speaker {
        try await t.call(Speaker.self, "POST", "/v1/speakers/\(seg(id))/restore")
    }

    public func archiveMany(_ ids: [String]) async throws -> ManyResult {
        try await t.call(ManyResult.self, "POST", "/v1/speakers/archive", body: jsonBody(ManyIds(ids: ids)))
    }

    public func restoreMany(_ ids: [String]) async throws -> ManyResult {
        try await t.call(ManyResult.self, "POST", "/v1/speakers/restore", body: jsonBody(ManyIds(ids: ids)))
    }

    public func deleteMany(_ ids: [String]) async throws -> ManyResult {
        try await t.call(ManyResult.self, "POST", "/v1/speakers/delete", body: jsonBody(ManyIds(ids: ids)))
    }

    public func create(_ meta: CreateSpeaker, sample: FileSource? = nil, fileName: String? = nil, idempotencyKey: String? = nil) async throws
        -> Speaker
    {
        var m = Multipart()
        m.parts.append(.init(name: "meta", contentType: "application/json", data: try JSONCoding.encoder.encode(meta)))
        if let sample {
            let (name, data) = try sample.read(fileName: fileName, defaultName: "sample.webm")
            m.parts.append(.init(name: "sample", fileName: name, contentType: "application/octet-stream", data: data))
        }
        return try await t.call(Speaker.self, "POST", "/v1/speakers", body: .multipart(m), idempotencyKey: idempotencyKey)
    }

    public func createFromAppearance(_ body: CreateSpeakerFromAppearance, idempotencyKey: String? = nil) async throws -> Speaker {
        try await t.call(Speaker.self, "POST", "/v1/speakers/from-appearance", body: jsonBody(body), idempotencyKey: idempotencyKey)
    }

    public func appearanceSamples(transcriptionId: String, appearance: Int, spans: [SampleSpan]? = nil) async throws -> AppearanceSamples {
        let picked = spans.flatMap { $0.isEmpty ? nil : $0.map { "\(formatNumber($0.start))-\(formatNumber($0.end))" }.joined(separator: ",") }
        return try await t.call(
            AppearanceSamples.self, "GET", "/v1/speakers/from-appearance/samples",
            query: Query([("transcription", transcriptionId), ("appearance", appearance), ("spans", picked)]))
    }

    public func setConsent(_ id: String, consent: Consent, name: String? = nil) async throws -> Speaker {
        try await t.call(Speaker.self, "POST", "/v1/speakers/\(seg(id))/consent", body: jsonBody(SetConsent(consent: consent, name: name)))
    }

    public func update(_ id: String, _ body: PatchSpeaker) async throws -> Speaker {
        try await t.call(Speaker.self, "PATCH", "/v1/speakers/\(seg(id))", body: jsonBody(body))
    }

    public func delete(_ id: String) async throws {
        try await t.void("DELETE", "/v1/speakers/\(seg(id))")
    }

    public func voicePreview(
        _ id: String,
        lang: String? = nil,
        format: String? = nil,
        transcription: String? = nil,
        listenerToken: String? = nil,
        shareCode: String? = nil,
        asOwner: Bool = true
    ) async throws -> Data {
        let q = Query(listenerPairs(listenerToken, shareCode) + [("lang", lang), ("format", format), ("transcription", transcription)])
        return try await t.bytes("/v1/speakers/\(seg(id))/preview", query: q, anonymous: !asOwner)
    }

    public func sample(_ id: String) async throws -> Data {
        try await t.bytes("/v1/speakers/\(seg(id))/sample")
    }

    public func listInvites() async throws -> [SpeakerInvite] {
        let data = try await t.json("GET", "/v1/speakers/invites")
        return try decodeAll(SpeakerInvite.self, data?["invites"]?.arrayValue ?? [])
    }

    public func invite(_ body: CreateSpeakerInvite) async throws -> SpeakerInvite {
        try await t.call(SpeakerInvite.self, "POST", "/v1/speakers/invites", body: jsonBody(body))
    }

    public func cancelInvite(_ id: String) async throws {
        try await t.void("DELETE", "/v1/speakers/invites/\(seg(id))")
    }

    public func renewInvite(_ id: String) async throws -> SpeakerInvite {
        try await t.call(SpeakerInvite.self, "POST", "/v1/speakers/invites/\(seg(id))/renew")
    }
}

public final class SpeakerInvites: ResourceGroup, @unchecked Sendable {
    public func get(_ token: String) async throws -> OpenSpeakerInvite {
        try await t.call(OpenSpeakerInvite.self, "GET", "/v1/speaker-invites/\(seg(token))", anonymous: true)
    }

    public func submit(_ token: String, sample: FileSource, consent: Bool, email: String? = nil, fileName: String? = nil) async throws
        -> SpeakerInvitesSubmitResponse
    {
        var m = Multipart()
        m.parts.append(
            .init(name: "meta", contentType: "application/json", data: try JSONCoding.encoder.encode(SubmitSpeakerInvite(consent: consent, email: email))))
        let (name, data) = try sample.read(fileName: fileName, defaultName: "sample.webm")
        m.parts.append(.init(name: "sample", fileName: name, contentType: "application/octet-stream", data: data))
        return try await t.call(SpeakerInvitesSubmitResponse.self, "POST", "/v1/speaker-invites/\(seg(token))", body: .multipart(m), anonymous: true)
    }

    public func withdrawal(_ token: String) async throws -> SpeakerConsentWithdrawal {
        try await t.call(SpeakerConsentWithdrawal.self, "GET", "/v1/speaker-invites/withdraw/\(seg(token))", anonymous: true)
    }

    public func withdraw(_ token: String) async throws -> SpeakerConsentWithdrawal {
        try await t.call(SpeakerConsentWithdrawal.self, "POST", "/v1/speaker-invites/withdraw/\(seg(token))", anonymous: true)
    }
}

public final class Search: ResourceGroup, @unchecked Sendable {
    public func query(
        _ q: String,
        broadcasts: [String]? = nil,
        listenerTokens: [String]? = nil,
        transcription: String? = nil,
        lang: String? = nil,
        limit: Int? = nil,
        filters: TranscriptionFilters = TranscriptionFilters()
    ) async throws -> SearchResults {
        var query = Query([
            ("q", q), ("broadcasts", broadcasts.flatMap { $0.isEmpty ? nil : $0.joined(separator: ",") }),
            ("listenerTokens", listenerTokens.flatMap { $0.isEmpty ? nil : $0.joined(separator: ",") }),
            ("transcription", transcription), ("lang", lang), ("limit", limit),
        ])
        filters.apply(to: &query, includeQ: false, includeBroadcast: false)
        return try await t.call(SearchResults.self, "GET", "/v1/search", query: query)
    }

    public func vector(_ q: String, transcription: String? = nil, filters: TranscriptionFilters = TranscriptionFilters()) async throws
        -> VectorResults
    {
        var query = Query([("q", q), ("transcription", transcription)])
        filters.apply(to: &query, includeQ: false, includeBroadcast: false)
        return try await t.call(VectorResults.self, "GET", "/v1/search/vector", query: query)
    }
}

public final class Me: ResourceGroup, @unchecked Sendable {
    public func get() async throws -> MeGetResponse {
        try await t.call(MeGetResponse.self, "GET", "/v1/me")
    }
}

public final class Connect: ResourceGroup, @unchecked Sendable {
    public func token(code: String, codeVerifier: String, redirectUri: String) async throws -> ConnectTokenResponse {
        let form = [
            ("grant_type", "authorization_code"), ("code", code), ("code_verifier", codeVerifier), ("redirect_uri", redirectUri),
        ]
        return try await t.call(
            ConnectTokenResponse.self, "POST", "/v1/connect/token", body: .form(form), anonymous: true, noRetry: true, oauthErrors: true)
    }

    public func revoke() async throws {
        try await t.void("POST", "/v1/connect/revoke", noRetry: true)
    }
}

public final class Billing: ResourceGroup, @unchecked Sendable {
    public func get() async throws -> BillingView { try await t.call(BillingView.self, "GET", "/v1/billing") }

    public func plans() async throws -> PlanList { try await t.call(PlanList.self, "GET", "/v1/billing/plans") }

    public func ledger(cursor: String? = nil, limit: Int? = nil) async throws -> LedgerPage {
        try await t.call(LedgerPage.self, "GET", "/v1/billing/ledger", query: Query([("cursor", cursor), ("limit", limit)]))
    }

    public func charges(cursor: String? = nil, limit: Int? = nil) async throws -> ChargePage {
        try await t.call(ChargePage.self, "GET", "/v1/billing/charges", query: Query([("cursor", cursor), ("limit", limit)]))
    }

    public func createCheckout(_ body: CreateCheckout, idempotencyKey: String? = nil) async throws -> CheckoutView {
        try await t.call(CheckoutView.self, "POST", "/v1/billing/checkouts", body: jsonBody(body), idempotencyKey: idempotencyKey)
    }

    public func getCheckout(_ id: String) async throws -> CheckoutView {
        try await t.call(CheckoutView.self, "GET", "/v1/billing/checkouts/\(seg(id))")
    }

    public func cancelSubscription() async throws -> SubscriptionView {
        try await t.call(SubscriptionView.self, "POST", "/v1/billing/subscription/cancel")
    }

    public func uncancelSubscription() async throws -> SubscriptionView {
        try await t.call(SubscriptionView.self, "POST", "/v1/billing/subscription/uncancel")
    }

    public func setAutoTopUp(_ body: AutoTopUpSettings) async throws -> AutoTopUpView {
        try await t.call(AutoTopUpView.self, "PUT", "/v1/billing/auto-top-up", body: jsonBody(body))
    }

    public func portal() async throws -> PortalLink { try await t.call(PortalLink.self, "GET", "/v1/billing/portal") }

    public func retryAutoTopUp() async throws -> AutoTopUpView {
        try await t.call(AutoTopUpView.self, "POST", "/v1/billing/auto-top-up/retry")
    }

    public func setLowBalanceAlert(_ body: LowBalanceAlertSettings) async throws -> LowBalanceAlertView {
        try await t.call(LowBalanceAlertView.self, "PUT", "/v1/billing/low-balance-alert", body: jsonBody(body))
    }

    public func setInterval(_ body: SetInterval) async throws -> SubscriptionView {
        try await t.call(SubscriptionView.self, "POST", "/v1/billing/subscription/interval", body: jsonBody(body))
    }

    public func optInYearly(_ body: YearlyOptIn) async throws -> SubscriptionView {
        try await t.call(SubscriptionView.self, "POST", "/v1/billing/subscription/yearly-opt-in", body: jsonBody(body))
    }

    public func unsetInterval() async throws -> SubscriptionView {
        try await t.call(SubscriptionView.self, "DELETE", "/v1/billing/subscription/interval")
    }

    public func usage(startDate: String? = nil, endDate: String? = nil, tz: String? = nil) async throws -> UsageReport {
        try await t.call(
            UsageReport.self, "GET", "/v1/billing/usage", query: Query([("startDate", startDate), ("endDate", endDate), ("tz", tz)]))
    }

    public func usageCharges(
        startDate: String? = nil,
        endDate: String? = nil,
        tz: String? = nil,
        kind: String? = nil,
        source: String? = nil,
        cursor: String? = nil,
        limit: Int? = nil
    ) async throws -> UsageChargePage {
        let q = Query([
            ("startDate", startDate), ("endDate", endDate), ("tz", tz), ("kind", kind), ("source", source), ("cursor", cursor),
            ("limit", limit),
        ])
        return try await t.call(UsageChargePage.self, "GET", "/v1/billing/usage/charges", query: q)
    }

    public func payments(cursor: String? = nil, limit: Int? = nil) async throws -> PaymentPage {
        try await t.call(PaymentPage.self, "GET", "/v1/billing/payments", query: Query([("cursor", cursor), ("limit", limit)]))
    }

    public func paymentDocument(_ id: String) async throws -> PaymentDocument {
        try await t.call(PaymentDocument.self, "GET", "/v1/billing/payments/\(seg(id))/document")
    }

    public func paymentMethods() async throws -> PaymentMethodList {
        try await t.call(PaymentMethodList.self, "GET", "/v1/billing/payment-methods")
    }

    public func deletePaymentMethod(_ id: String) async throws {
        try await t.void("DELETE", "/v1/billing/payment-methods/\(seg(id))")
    }

    public func managePaymentMethods() async throws -> PortalLink {
        try await t.call(PortalLink.self, "POST", "/v1/billing/payment-methods/manage")
    }

    public func details() async throws -> BillingDetails { try await t.call(BillingDetails.self, "GET", "/v1/billing/details") }

    public func setDetails(_ body: BillingDetails) async throws -> BillingDetails {
        try await t.call(BillingDetails.self, "PUT", "/v1/billing/details", body: jsonBody(body))
    }

    public func checkPromoCode(_ body: CheckPromoCode) async throws -> PromoCodeView {
        try await t.call(PromoCodeView.self, "POST", "/v1/billing/promo-codes/check", body: jsonBody(body))
    }
}

public final class Languages: ResourceGroup, @unchecked Sendable {
    public func list() async throws -> LanguageLists { try await t.call(LanguageLists.self, "GET", "/v1/languages") }
}

public final class Rtmp: ResourceGroup, @unchecked Sendable {
    public func status() async throws -> RtmpStatus { try await t.call(RtmpStatus.self, "GET", "/v1/rtmp") }

    public func createKey(_ body: CreateAppStreamKey) async throws -> CreatedAppStreamKey {
        try await t.call(CreatedAppStreamKey.self, "POST", "/v1/rtmp/keys", body: jsonBody(body))
    }

    public func listKeys() async throws -> [AppStreamKey] {
        try decodeAll(
            AppStreamKey.self, try await allPages("keys") { c in try await self.t.json("GET", "/v1/rtmp/keys", query: Query([("cursor", c)])) })
    }

    public func deleteKey(_ id: String) async throws {
        try await t.void("DELETE", "/v1/rtmp/keys/\(seg(id))")
    }
}

public final class Events: ResourceGroup, @unchecked Sendable {
    public func account() async throws -> EventSocket {
        try await EventSocket.open(t.wsURL("/v1/events"), headers: try await t.authHeaders(), deadline: t.readyDeadline)
    }
}

public final class Meta: ResourceGroup, @unchecked Sendable {
    public func health() async throws -> Health { try await t.call(Health.self, "GET", "/v1/health") }

    public func status() async throws -> ServiceStatus { try await t.call(ServiceStatus.self, "GET", "/v1/status") }

    public func openapi() async throws -> JSONValue { try await t.json("GET", "/v1/openapi.json") ?? .null }

    public func clientPolicy(_ client: String) async throws -> ClientPolicy {
        try await t.call(ClientPolicy.self, "GET", "/v1/clients/\(seg(client))")
    }
}
