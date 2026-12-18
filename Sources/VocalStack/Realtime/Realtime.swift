import Foundation

public struct RealtimeTranscript: Sendable, Hashable {
    public var segments: [CommittedSegment] = []
    public var draft: [DraftSegment] = []
    public var doneReason: String?
    public var stats: SessionStats?

    public init() {}

    public var text: String { segments.map(\.text).joined(separator: " ") }

    public var liveText: String {
        let tail = draft.map(\.text).joined(separator: " ")
        return tail.isEmpty ? text : text.isEmpty ? tail : "\(text) \(tail)"
    }

    public mutating func apply(_ frame: ServerFrame) {
        switch frame {
        case .transcriptCommitted(let c):
            if let i = segments.firstIndex(where: { $0.seq == c.segment.seq }) {
                segments[i] = c.segment
            } else {
                segments.append(c.segment)
                segments.sort { $0.seq < $1.seq }
            }
            draft = []
        case .transcriptDraft(let d):
            draft = d.segments
        case .transcriptAmended(let a):
            if let i = segments.firstIndex(where: { $0.seq == a.seq }) {
                segments[i].text = a.text
                segments[i].speaker = a.speaker
            }
        case .transcriptRetracted(let r):
            let gone = Set(r.seqs)
            segments.removeAll { gone.contains($0.seq) }
        case .transcriptTranslated(let t):
            if let i = segments.firstIndex(where: { $0.seq == t.seq }) {
                var all = segments[i].translations ?? [:]
                for (k, v) in t.translations { all[k] = v }
                segments[i].translations = all
            }
        case .sessionDone(let d):
            doneReason = d.reason.rawValue
            stats = d.stats
        default:
            break
        }
    }
}

public final class Realtime: ResourceGroup, @unchecked Sendable {
    public func createSession(_ options: SessionOptions = SessionOptions(), idempotencyKey: String? = nil) async throws
        -> CreateSessionResponse
    {
        try await t.call(CreateSessionResponse.self, "POST", "/v1/realtime/sessions", body: jsonBody(options), idempotencyKey: idempotencyKey)
    }

    public func connect(_ options: SessionOptions = SessionOptions(), connect: RealtimeConnectOptions = RealtimeConnectOptions()) async throws
        -> RealtimeSession
    {
        var options = options
        var wantsOpus = options.audio?.encoding?.rawValue == "opus"
        let created: CreateSessionResponse
        do {
            created = try await createSession(options)
        } catch let e as VocalStackError {
            guard wantsOpus, e.code == "invalid_options" else { throw e }
            options.audio = nil
            wantsOpus = false
            created = try await createSession(options)
        }
        var c = connect
        if c.readyDeadline == nil { c.readyDeadline = t.readyDeadline }
        if c.resendBufferBytes == nil { c.resendBufferBytes = try resendBytes(options, seconds: c.resendBufferSeconds) }
        c.bytesPerSecond = bytesPerSecond(options)
        c.inputKind = options.input?.kind?.rawValue
        c.opus = wantsOpus
        return try await RealtimeSession.connect(sessionId: created.sessionId, streamURL: created.streamUrl, options: c)
    }

    public func capabilities() async throws -> Capabilities {
        try await t.call(Capabilities.self, "GET", "/v1/realtime/capabilities")
    }

    public func warm(clientKind: ClientKind, canStart: Bool, spokenLanguage: String? = nil) async throws {
        try await t.void("POST", "/v1/realtime/warm", body: jsonBody(WarmRequest(canStart: canStart, clientKind: clientKind, spokenLanguage: spokenLanguage)))
    }

    public func transcribeFile(
        _ source: FileSource,
        options: SessionOptions = SessionOptions(),
        onProgress: (@Sendable (TranscriptProgress) -> Void)? = nil,
        onCommit: (@Sendable (CommittedSegment) -> Void)? = nil
    ) async throws -> RealtimeTranscript {
        var o = options
        var input = o.input ?? InputOptions()
        input.kind = "file"
        o.input = input
        let again = FileRun(source, chunkBytes: 1, origin: 0).reread
        let session = try await connect(o, connect: RealtimeConnectOptions(refile: again))
        do {
            try await session.sendFile(source)
            let out = try await collect(session, onProgress, onCommit)
            await session.close()
            return out
        } catch {
            await session.close()
            throw error
        }
    }

    public func transcribeUrl(
        _ url: String,
        options: SessionOptions = SessionOptions(),
        onProgress: (@Sendable (TranscriptProgress) -> Void)? = nil,
        onCommit: (@Sendable (CommittedSegment) -> Void)? = nil
    ) async throws -> RealtimeTranscript {
        var o = options
        var input = o.input ?? InputOptions()
        input.kind = "url"
        input.url = url
        o.input = input
        let session = try await connect(o, connect: RealtimeConnectOptions(refile: true))
        do {
            let out = try await collect(session, onProgress, onCommit)
            await session.close()
            return out
        } catch {
            await session.close()
            throw error
        }
    }

    func collect(
        _ session: RealtimeSession, _ onProgress: (@Sendable (TranscriptProgress) -> Void)?, _ onCommit: (@Sendable (CommittedSegment) -> Void)?
    ) async throws -> RealtimeTranscript {
        var transcript = RealtimeTranscript()
        var run = 0
        for try await event in session {
            let now = await session.currentRun
            if now != run {
                run = now
                transcript.segments = []
            }
            switch event {
            case .transcriptCommitted(let c):
                transcript.apply(event)
                onCommit?(c.segment)
            case .transcriptProgress(let p):
                onProgress?(p)
            default:
                break
            }
        }
        transcript.draft = []
        transcript.doneReason = await session.doneReason
        transcript.stats = await session.stats
        return transcript
    }
}
