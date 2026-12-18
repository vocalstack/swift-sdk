// Generated from contract.json by packages/contract/tools/gen/swift.mjs. Do not edit.

public enum CaptureSource: Codable, Hashable, Sendable {
    case mic(CaptureSourceMic)
    case stream(CaptureSourceStream)
    case unknown(JSONValue)

    public static let tags: [String] = ["mic", "stream"]

    public init(from decoder: Decoder) throws {
        let raw = try decoder.singleValueContainer().decode(JSONValue.self)
        let tag = raw["kind"]?.stringValue
        let single = try decoder.singleValueContainer()
        do {
            switch tag {
            case "mic": self = .mic(try single.decode(CaptureSourceMic.self))
            case "stream": self = .stream(try single.decode(CaptureSourceStream.self))
            default: self = .unknown(raw)
            }
        } catch {
            self = .unknown(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        switch self {
        case .mic(let v): try c.encode(v)
        case .stream(let v): try c.encode(v)
        case .unknown(let v): try c.encode(v)
        }
    }

    public var kind: String {
        switch self {
        case .mic: return "mic"
        case .stream: return "stream"
        case .unknown(let v): return v["kind"]?.stringValue ?? ""
        }
    }
}

public enum ClientFrame: Codable, Hashable, Sendable {
    case eof(Eof)
    case cancel(Cancel)
    case sessionUpdate(SessionUpdate)
    case clock(ClockFrame)
    case clientMarks(ClientMarks)
    case audioFormat(ClientFrameAudioFormat)
    case unknown(JSONValue)

    public static let tags: [String] = ["eof", "cancel", "session.update", "clock", "client.marks", "audio.format"]

    public init(from decoder: Decoder) throws {
        let raw = try decoder.singleValueContainer().decode(JSONValue.self)
        let tag = raw["type"]?.stringValue
        let single = try decoder.singleValueContainer()
        do {
            switch tag {
            case "eof": self = .eof(try single.decode(Eof.self))
            case "cancel": self = .cancel(try single.decode(Cancel.self))
            case "session.update": self = .sessionUpdate(try single.decode(SessionUpdate.self))
            case "clock": self = .clock(try single.decode(ClockFrame.self))
            case "client.marks": self = .clientMarks(try single.decode(ClientMarks.self))
            case "audio.format": self = .audioFormat(try single.decode(ClientFrameAudioFormat.self))
            default: self = .unknown(raw)
            }
        } catch {
            self = .unknown(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        switch self {
        case .eof(let v): try c.encode(v)
        case .cancel(let v): try c.encode(v)
        case .sessionUpdate(let v): try c.encode(v)
        case .clock(let v): try c.encode(v)
        case .clientMarks(let v): try c.encode(v)
        case .audioFormat(let v): try c.encode(v)
        case .unknown(let v): try c.encode(v)
        }
    }

    public var type: String {
        switch self {
        case .eof: return "eof"
        case .cancel: return "cancel"
        case .sessionUpdate: return "session.update"
        case .clock: return "clock"
        case .clientMarks: return "client.marks"
        case .audioFormat: return "audio.format"
        case .unknown(let v): return v["type"]?.stringValue ?? ""
        }
    }
}

public enum ServerFrame: Codable, Hashable, Sendable {
    case sessionLoading(SessionLoading)
    case sessionQueued(SessionQueued)
    case sessionReady(SessionReady)
    case sessionHeartbeat(SessionHeartbeat)
    case transcriptCommitted(TranscriptCommitted)
    case transcriptDraft(TranscriptDraft)
    case transcriptWords(TranscriptWords)
    case transcriptAmended(TranscriptAmended)
    case transcriptLatency(TranscriptLatency)
    case transcriptSpeaker(TranscriptSpeaker)
    case transcriptSpeakerGender(TranscriptSpeakerGender)
    case transcriptSpeakerIdentified(TranscriptSpeakerIdentified)
    case transcriptSpeakerNumbers(TranscriptSpeakerNumbers)
    case transcriptSentence(TranscriptSentence)
    case transcriptTranslated(TranscriptTranslated)
    case transcriptVoice(TranscriptVoice)
    case transcriptBackground(TranscriptBackground)
    case transcriptVoiceStatus(TranscriptVoiceStatus)
    case transcriptLanguageStatus(TranscriptLanguageStatus)
    case transcriptRetracted(TranscriptRetracted)
    case transcriptHeld(TranscriptHeld)
    case translationLines(TranslationLines)
    case transcriptProgress(TranscriptProgress)
    case streamPull(StreamPull)
    case sourceProgress(SourceProgress)
    case sourcePrepared(SourcePrepared)
    case sessionDone(SessionDone)
    case error(ErrorFrame)
    case unknown(JSONValue)

    public static let tags: [String] = ["session.loading", "session.queued", "session.ready", "session.heartbeat", "transcript.committed", "transcript.draft", "transcript.words", "transcript.amended", "transcript.latency", "transcript.speaker", "transcript.speakerGender", "transcript.speakerIdentified", "transcript.speakerNumbers", "transcript.sentence", "transcript.translated", "transcript.voice", "transcript.background", "transcript.voiceStatus", "transcript.languageStatus", "transcript.retracted", "transcript.held", "translation.lines", "transcript.progress", "stream.pull", "source.progress", "source.prepared", "session.done", "error"]

    public init(from decoder: Decoder) throws {
        let raw = try decoder.singleValueContainer().decode(JSONValue.self)
        let tag = raw["type"]?.stringValue
        let single = try decoder.singleValueContainer()
        do {
            switch tag {
            case "session.loading": self = .sessionLoading(try single.decode(SessionLoading.self))
            case "session.queued": self = .sessionQueued(try single.decode(SessionQueued.self))
            case "session.ready": self = .sessionReady(try single.decode(SessionReady.self))
            case "session.heartbeat": self = .sessionHeartbeat(try single.decode(SessionHeartbeat.self))
            case "transcript.committed": self = .transcriptCommitted(try single.decode(TranscriptCommitted.self))
            case "transcript.draft": self = .transcriptDraft(try single.decode(TranscriptDraft.self))
            case "transcript.words": self = .transcriptWords(try single.decode(TranscriptWords.self))
            case "transcript.amended": self = .transcriptAmended(try single.decode(TranscriptAmended.self))
            case "transcript.latency": self = .transcriptLatency(try single.decode(TranscriptLatency.self))
            case "transcript.speaker": self = .transcriptSpeaker(try single.decode(TranscriptSpeaker.self))
            case "transcript.speakerGender": self = .transcriptSpeakerGender(try single.decode(TranscriptSpeakerGender.self))
            case "transcript.speakerIdentified": self = .transcriptSpeakerIdentified(try single.decode(TranscriptSpeakerIdentified.self))
            case "transcript.speakerNumbers": self = .transcriptSpeakerNumbers(try single.decode(TranscriptSpeakerNumbers.self))
            case "transcript.sentence": self = .transcriptSentence(try single.decode(TranscriptSentence.self))
            case "transcript.translated": self = .transcriptTranslated(try single.decode(TranscriptTranslated.self))
            case "transcript.voice": self = .transcriptVoice(try single.decode(TranscriptVoice.self))
            case "transcript.background": self = .transcriptBackground(try single.decode(TranscriptBackground.self))
            case "transcript.voiceStatus": self = .transcriptVoiceStatus(try single.decode(TranscriptVoiceStatus.self))
            case "transcript.languageStatus": self = .transcriptLanguageStatus(try single.decode(TranscriptLanguageStatus.self))
            case "transcript.retracted": self = .transcriptRetracted(try single.decode(TranscriptRetracted.self))
            case "transcript.held": self = .transcriptHeld(try single.decode(TranscriptHeld.self))
            case "translation.lines": self = .translationLines(try single.decode(TranslationLines.self))
            case "transcript.progress": self = .transcriptProgress(try single.decode(TranscriptProgress.self))
            case "stream.pull": self = .streamPull(try single.decode(StreamPull.self))
            case "source.progress": self = .sourceProgress(try single.decode(SourceProgress.self))
            case "source.prepared": self = .sourcePrepared(try single.decode(SourcePrepared.self))
            case "session.done": self = .sessionDone(try single.decode(SessionDone.self))
            case "error": self = .error(try single.decode(ErrorFrame.self))
            default: self = .unknown(raw)
            }
        } catch {
            self = .unknown(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        switch self {
        case .sessionLoading(let v): try c.encode(v)
        case .sessionQueued(let v): try c.encode(v)
        case .sessionReady(let v): try c.encode(v)
        case .sessionHeartbeat(let v): try c.encode(v)
        case .transcriptCommitted(let v): try c.encode(v)
        case .transcriptDraft(let v): try c.encode(v)
        case .transcriptWords(let v): try c.encode(v)
        case .transcriptAmended(let v): try c.encode(v)
        case .transcriptLatency(let v): try c.encode(v)
        case .transcriptSpeaker(let v): try c.encode(v)
        case .transcriptSpeakerGender(let v): try c.encode(v)
        case .transcriptSpeakerIdentified(let v): try c.encode(v)
        case .transcriptSpeakerNumbers(let v): try c.encode(v)
        case .transcriptSentence(let v): try c.encode(v)
        case .transcriptTranslated(let v): try c.encode(v)
        case .transcriptVoice(let v): try c.encode(v)
        case .transcriptBackground(let v): try c.encode(v)
        case .transcriptVoiceStatus(let v): try c.encode(v)
        case .transcriptLanguageStatus(let v): try c.encode(v)
        case .transcriptRetracted(let v): try c.encode(v)
        case .transcriptHeld(let v): try c.encode(v)
        case .translationLines(let v): try c.encode(v)
        case .transcriptProgress(let v): try c.encode(v)
        case .streamPull(let v): try c.encode(v)
        case .sourceProgress(let v): try c.encode(v)
        case .sourcePrepared(let v): try c.encode(v)
        case .sessionDone(let v): try c.encode(v)
        case .error(let v): try c.encode(v)
        case .unknown(let v): try c.encode(v)
        }
    }

    public var type: String {
        switch self {
        case .sessionLoading: return "session.loading"
        case .sessionQueued: return "session.queued"
        case .sessionReady: return "session.ready"
        case .sessionHeartbeat: return "session.heartbeat"
        case .transcriptCommitted: return "transcript.committed"
        case .transcriptDraft: return "transcript.draft"
        case .transcriptWords: return "transcript.words"
        case .transcriptAmended: return "transcript.amended"
        case .transcriptLatency: return "transcript.latency"
        case .transcriptSpeaker: return "transcript.speaker"
        case .transcriptSpeakerGender: return "transcript.speakerGender"
        case .transcriptSpeakerIdentified: return "transcript.speakerIdentified"
        case .transcriptSpeakerNumbers: return "transcript.speakerNumbers"
        case .transcriptSentence: return "transcript.sentence"
        case .transcriptTranslated: return "transcript.translated"
        case .transcriptVoice: return "transcript.voice"
        case .transcriptBackground: return "transcript.background"
        case .transcriptVoiceStatus: return "transcript.voiceStatus"
        case .transcriptLanguageStatus: return "transcript.languageStatus"
        case .transcriptRetracted: return "transcript.retracted"
        case .transcriptHeld: return "transcript.held"
        case .translationLines: return "translation.lines"
        case .transcriptProgress: return "transcript.progress"
        case .streamPull: return "stream.pull"
        case .sourceProgress: return "source.progress"
        case .sourcePrepared: return "source.prepared"
        case .sessionDone: return "session.done"
        case .error: return "error"
        case .unknown(let v): return v["type"]?.stringValue ?? ""
        }
    }
}

public enum SubscriberClientFrame: Codable, Hashable, Sendable {
    case subscribeUpdate(SubscribeUpdate)
    case ping(Ping)
    case unknown(JSONValue)

    public static let tags: [String] = ["subscribe.update", "ping"]

    public init(from decoder: Decoder) throws {
        let raw = try decoder.singleValueContainer().decode(JSONValue.self)
        let tag = raw["type"]?.stringValue
        let single = try decoder.singleValueContainer()
        do {
            switch tag {
            case "subscribe.update": self = .subscribeUpdate(try single.decode(SubscribeUpdate.self))
            case "ping": self = .ping(try single.decode(Ping.self))
            default: self = .unknown(raw)
            }
        } catch {
            self = .unknown(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        switch self {
        case .subscribeUpdate(let v): try c.encode(v)
        case .ping(let v): try c.encode(v)
        case .unknown(let v): try c.encode(v)
        }
    }

    public var type: String {
        switch self {
        case .subscribeUpdate: return "subscribe.update"
        case .ping: return "ping"
        case .unknown(let v): return v["type"]?.stringValue ?? ""
        }
    }
}

public enum SubscriberFrame: Codable, Hashable, Sendable {
    case subscribeReady(SubscribeReady)
    case recordingState(SubscriberFrameRecordingState)
    case recordingMedia(RecordingMedia)
    case recordingBackgroundParts(RecordingBackgroundParts)
    case recordingSettings(RecordingSettings)
    case recordingSilence(RecordingSilence)
    case recordingExpiring(RecordingExpiring)
    case recordingExtended(RecordingExtended)
    case transcriptCorrected(TranscriptCorrected)
    case transcriptSpeakerGender(SubscriberFrameTranscriptSpeakerGender)
    case transcriptSpeakerIdentified(SubscriberFrameTranscriptSpeakerIdentified)
    case transcriptSpeakerNamed(TranscriptSpeakerNamed)
    case transcriptSpeakerNumbers(SubscriberFrameTranscriptSpeakerNumbers)
    case transcriptionStarted(TranscriptionStarted)
    case jobProgress(SubscriberFrameJobProgress)
    case speakerVoice(SpeakerVoice)
    case streamIngest(SubscriberFrameStreamIngest)
    case transcriptionEnded(TranscriptionEnded)
    case audience(Audience)
    case subscribeGap(SubscribeGap)
    case unknown(JSONValue)

    public static let tags: [String] = ["subscribe.ready", "recording.state", "recording.media", "recording.backgroundParts", "recording.settings", "recording.silence", "recording.expiring", "recording.extended", "transcript.corrected", "transcript.speakerGender", "transcript.speakerIdentified", "transcript.speakerNamed", "transcript.speakerNumbers", "transcription.started", "job.progress", "speaker.voice", "stream.ingest", "transcription.ended", "audience", "subscribe.gap"]

    public init(from decoder: Decoder) throws {
        let raw = try decoder.singleValueContainer().decode(JSONValue.self)
        let tag = raw["type"]?.stringValue
        let single = try decoder.singleValueContainer()
        do {
            switch tag {
            case "subscribe.ready": self = .subscribeReady(try single.decode(SubscribeReady.self))
            case "recording.state": self = .recordingState(try single.decode(SubscriberFrameRecordingState.self))
            case "recording.media": self = .recordingMedia(try single.decode(RecordingMedia.self))
            case "recording.backgroundParts": self = .recordingBackgroundParts(try single.decode(RecordingBackgroundParts.self))
            case "recording.settings": self = .recordingSettings(try single.decode(RecordingSettings.self))
            case "recording.silence": self = .recordingSilence(try single.decode(RecordingSilence.self))
            case "recording.expiring": self = .recordingExpiring(try single.decode(RecordingExpiring.self))
            case "recording.extended": self = .recordingExtended(try single.decode(RecordingExtended.self))
            case "transcript.corrected": self = .transcriptCorrected(try single.decode(TranscriptCorrected.self))
            case "transcript.speakerGender": self = .transcriptSpeakerGender(try single.decode(SubscriberFrameTranscriptSpeakerGender.self))
            case "transcript.speakerIdentified": self = .transcriptSpeakerIdentified(try single.decode(SubscriberFrameTranscriptSpeakerIdentified.self))
            case "transcript.speakerNamed": self = .transcriptSpeakerNamed(try single.decode(TranscriptSpeakerNamed.self))
            case "transcript.speakerNumbers": self = .transcriptSpeakerNumbers(try single.decode(SubscriberFrameTranscriptSpeakerNumbers.self))
            case "transcription.started": self = .transcriptionStarted(try single.decode(TranscriptionStarted.self))
            case "job.progress": self = .jobProgress(try single.decode(SubscriberFrameJobProgress.self))
            case "speaker.voice": self = .speakerVoice(try single.decode(SpeakerVoice.self))
            case "stream.ingest": self = .streamIngest(try single.decode(SubscriberFrameStreamIngest.self))
            case "transcription.ended": self = .transcriptionEnded(try single.decode(TranscriptionEnded.self))
            case "audience": self = .audience(try single.decode(Audience.self))
            case "subscribe.gap": self = .subscribeGap(try single.decode(SubscribeGap.self))
            default: self = .unknown(raw)
            }
        } catch {
            self = .unknown(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        switch self {
        case .subscribeReady(let v): try c.encode(v)
        case .recordingState(let v): try c.encode(v)
        case .recordingMedia(let v): try c.encode(v)
        case .recordingBackgroundParts(let v): try c.encode(v)
        case .recordingSettings(let v): try c.encode(v)
        case .recordingSilence(let v): try c.encode(v)
        case .recordingExpiring(let v): try c.encode(v)
        case .recordingExtended(let v): try c.encode(v)
        case .transcriptCorrected(let v): try c.encode(v)
        case .transcriptSpeakerGender(let v): try c.encode(v)
        case .transcriptSpeakerIdentified(let v): try c.encode(v)
        case .transcriptSpeakerNamed(let v): try c.encode(v)
        case .transcriptSpeakerNumbers(let v): try c.encode(v)
        case .transcriptionStarted(let v): try c.encode(v)
        case .jobProgress(let v): try c.encode(v)
        case .speakerVoice(let v): try c.encode(v)
        case .streamIngest(let v): try c.encode(v)
        case .transcriptionEnded(let v): try c.encode(v)
        case .audience(let v): try c.encode(v)
        case .subscribeGap(let v): try c.encode(v)
        case .unknown(let v): try c.encode(v)
        }
    }

    public var type: String {
        switch self {
        case .subscribeReady: return "subscribe.ready"
        case .recordingState: return "recording.state"
        case .recordingMedia: return "recording.media"
        case .recordingBackgroundParts: return "recording.backgroundParts"
        case .recordingSettings: return "recording.settings"
        case .recordingSilence: return "recording.silence"
        case .recordingExpiring: return "recording.expiring"
        case .recordingExtended: return "recording.extended"
        case .transcriptCorrected: return "transcript.corrected"
        case .transcriptSpeakerGender: return "transcript.speakerGender"
        case .transcriptSpeakerIdentified: return "transcript.speakerIdentified"
        case .transcriptSpeakerNamed: return "transcript.speakerNamed"
        case .transcriptSpeakerNumbers: return "transcript.speakerNumbers"
        case .transcriptionStarted: return "transcription.started"
        case .jobProgress: return "job.progress"
        case .speakerVoice: return "speaker.voice"
        case .streamIngest: return "stream.ingest"
        case .transcriptionEnded: return "transcription.ended"
        case .audience: return "audience"
        case .subscribeGap: return "subscribe.gap"
        case .unknown(let v): return v["type"]?.stringValue ?? ""
        }
    }
}
