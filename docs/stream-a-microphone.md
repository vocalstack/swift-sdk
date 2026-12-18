# Stream a microphone

> Live audio in, transcript events out, over one WebSocket. Drafts replace the live tail; commits append.

| Endpoint | What it does |
|---|---|
| `POST /v1/realtime/sessions` | Create a realtime session |
| `WS /v1/realtime/sessions/{token}/socket` | Connect to the `streamUrl` a realtime session returned (treat it as opaque). |

A realtime session is a signed `streamUrl` and one WebSocket. You send raw audio as it is captured; the server sends the transcript back as it is spoken, a few hundred milliseconds behind. Nothing is stored: the transcript is what the socket sends. To keep it, publish to a live transcription instead ([Go live](go-live.md)).

1. You → VocalStack: `POST /v1/realtime/sessions` (with your API key, on your server)
2. VocalStack → you: `{ sessionId, streamUrl }`
3. You → VocalStack: `open a WebSocket to streamUrl`
4. VocalStack → you: `session.loading … session.ready` (a cold machine warms up first)
5. You → VocalStack: `binary PCM, every ~100 ms`
6. VocalStack → you: `transcript.draft` (replaces the live tail)
7. VocalStack → you: `transcript.committed` (appends a final segment)
8. You → VocalStack: `{"type":"eof"}`
9. VocalStack → you: `session.done` (then the socket closes)

## 1. Create a realtime session

`POST /v1/realtime/sessions` (`vs.realtime.createSession(SessionOptions(…))`) takes the session's options and answers `{ sessionId, streamUrl, expiresAt }`. `streamUrl` carries its own signed token; connect before `expiresAt`. Options worth knowing: `spokenLanguage` (`en`, or absent to detect it), `translate` (target languages, such as `["es"]`), `speakerLabels` (`auto`, `on`, `off`) and `latencyMode` (`auto`, `fast`, `accuracy`).

This call takes an API key, so it belongs on your server. An iPhone or Mac app asks your server for a session and connects to the `streamUrl` it gets back: the key never ships inside the app (`Server.swift` and `LiveCaptions.swift` below). For a stored live transcription the server does the same with a publish grant: `vs.transcriptions.start(id)` (or `vs.transcriptions.publishToken(id)` to hand a running one to this device) answers with a `sessionId` and `streamUrl`, which the app connects to the same way ([Go live](go-live.md)); a program that holds the key itself publishes with `vs.transcriptions.publish(grant)`.

## 2. Open the socket

Connect to `streamUrl` as it is, with no header: the token is in the URL. `RealtimeSession.connect(sessionId:streamURL:)` needs no key and no client, so it is what an app calls. While a machine warms up the server sends `session.loading` heartbeats (`stage`: `download`, then `model`), then `session.ready`. Send audio only after `session.ready`. When every machine is taken, the realtime session waits in line instead of being refused: `session.queued` comes at once and about every 10 s (`position` in line, `waitedS`), and it starts by itself once a machine frees up. Audio sent while it waits is kept (the newest 120 s) and transcribed first.

`connect` returns at `session.ready` and throws if the server goes quiet for 30 s (`RealtimeConnectOptions(readyDeadline:)`, in seconds): with no frame at all that is `capacity_exceeded` (every machine is busy), after loading frames `engine_unavailable`. Once ready, a socket that closes before `session.done` (the engine went away mid-stream) ends the iteration with a thrown `engine_lost` (retryable: start again), never a quiet end. A refused upgrade carries the error envelope: `401 invalid_token`, `410 session_expired`, `503 unavailable` (retry after `Retry-After`).

## 3. Send audio

Audio goes in as binary frames of raw PCM: 32-bit float little-endian, 16 kHz, mono (`pcm_f32le`). Send it as it is captured, in chunks of about 100 to 250 ms (6,400 to 16,000 bytes); there is no need to wait for the transcript between chunks. `session.sendAudio(_:)` takes the bytes as `Data` or the samples as `[Float]`, and `session.stream(_:)` sends every chunk of an `AsyncSequence` of `Data` and then `eof`.

On an iPhone or a Mac, the `VocalStackMic` product does the capture: `Microphone()` asks for the microphone, converts what the device hears to 16 kHz mono `pcm_f32le` and hands it out in 100 ms chunks (`chunkSeconds:`) as an `AsyncStream<Data>` (`start()`); `session.stream(microphone:)` sends them and then `eof` when `stop()` ends the audio. It follows route changes (headphones in or out) and, on iPhone, phone-call interruptions; `isMuted` sends silence instead, and `voiceProcessing: true` turns on Apple's echo cancellation for a device that also plays sound. An app needs `NSMicrophoneUsageDescription` in its Info.plist (the sentence iOS and macOS show when they ask), and a sandboxed Mac app the Audio Input capability (`com.apple.security.device.audio-input`). A command-line program on a Mac is asked about by the Terminal it runs in. `PCMConverter` converts `AVAudioPCMBuffer`s of your own (from a capture session, a file) the same way.

Compressed audio, where `capabilities.audio.codecs` lists `opus` (about 4 KB a second instead of 64): a live stream may send each binary frame as one raw Opus packet of 20 ms, mono, with no container, with `options.audio.encoding: "opus"` on the realtime session or `audio=opus` on a stream URL whose options you do not set (a publish grant's). Every byte count stays in decoded `pcm_f32le` bytes, 1,280 a packet: the resend buffer, `taken=` and `resume_from`, and what `onAudioLost` reports. The Swift SDK does not encode Opus: to send packets you encode yourself, pass `RealtimeConnectOptions(opus: true)` and give each packet to `sendAudio(_:)` as `Data`; `session.encoding` says which one the stream uses. Reconnects lose nothing, as with raw audio: the SDK keeps the packets it sent (`resend`) and sends them again from the packet the server names. Raw `pcm_f32le` is always accepted.

You can change `spokenLanguage`, `translate`, `speakerLabels` or `latencyMode` mid-stream with a `session.update` text frame (`await session.update(spokenLanguage: "fr")`); it applies to what follows.

## 4. Read the transcript

Text frames come back as JSON with a `type`; iterating the session (`for try await event in session`) gives each as a `ServerFrame` case. Two of them build the transcript, and mixing them up is the most common mistake:

- `transcript.draft` (`.transcriptDraft`) is the **live tail**: the words heard since the last commit, still changing. Each draft is a full replacement. Redraw the tail with it; never append it.
- `transcript.committed` (`.transcriptCommitted`) is **final**: one segment, with word timings, numbered by `seq` (0, 1, 2… gapless). Append it, and drop the draft it covers: the next draft starts where the commit ended.

Around them: `transcript.translated` attaches translations to a committed `seq`; `transcript.amended` corrects a committed segment's text or speaker in place (same `seq`); `transcript.words` streams word timings for the tail. Ignore frame types you do not know (a `default:` case; new ones arrive as `.unknown`): new ones are added without notice. `RealtimeTranscript` does all of this for you: `apply(_:)` each frame, then show `text` (the committed lines) and the draft's tail, or `liveText` for both.

```text
+0.0s {"type":"session.loading","stage":"model"}
+1.2s {"type":"session.ready"}
+2.0s {"type":"transcript.draft","segments":[{"start":0.0,"text":"Good","speaker":0,"tentative":true}]}
+2.5s {"type":"transcript.draft","segments":[{"start":0.0,"text":"Good morning every","speaker":0,"tentative":true}]}
+3.1s {"type":"transcript.committed","segment":{"seq":0,"start":0.0,"end":1.4,"text":"Good morning, everyone.","speaker":0,"words":[{"start":0.0,"end":0.3,"text":"Good"},{"start":0.3,"end":0.8,"text":"morning,"},{"start":0.8,"end":1.4,"text":"everyone."}]}}
+3.4s {"type":"transcript.translated","seq":0,"translations":{"es":"Buenos días a todos."}}
+3.9s {"type":"transcript.draft","segments":[{"start":1.6,"text":"Thanks for","speaker":0,"tentative":true}]}
+4.6s {"type":"transcript.draft","segments":[{"start":1.6,"text":"Thanks for coming in","speaker":0,"tentative":true}]}
+5.3s {"type":"transcript.committed","segment":{"seq":1,"start":1.6,"end":3.0,"text":"Thanks for coming in today.","speaker":0,"words":[{"start":1.6,"end":1.9,"text":"Thanks"},{"start":1.9,"end":2.1,"text":"for"},{"start":2.1,"end":2.5,"text":"coming"},{"start":2.5,"end":2.6,"text":"in"},{"start":2.6,"end":3.0,"text":"today."}]}}
+5.5s {"type":"transcript.translated","seq":1,"translations":{"es":"Gracias por venir hoy."}}
+5.9s {"type":"session.done","reason":"eof","stats":{"audioS":3.2,"processingS":1.4,"realtimeFactor":2.3}}
```

## 5. Stop

Send `{"type":"eof"}` when the audio ends (`await session.eof()`; `stream(_:)` and `stream(microphone:)` send it when their audio ends). The server transcribes what it still holds, sends the last commits, then `session.done` with `reason` (`eof`, `max_duration`, `cancelled`) and `stats` (`audioS`, `processingS`, `realtimeFactor`), and closes; the iteration then ends, and `session.doneReason` and `session.stats` keep them. `cancel()` stops at once and drops the rest. Cancelling the task that iterates the session closes it.

A socket closed with 1012 ("restarting": the server restarting for a deploy, or a blip of the proxy in front of it) is to be reconnected with the same `streamUrl`, and the session goes on as the same transcription, with no new minimum; the SDK does it for you, up to three tries in a row, and keeps the audio sent meanwhile. The close reason may carry `taken=<bytes>` (as in `restart;taken=48000`), the number of audio bytes of that socket the server took: a client sends its audio again from that byte on the next socket, sends again the control frames it wrote after that byte, states where its audio starts with `resume_from=<bytes>` added to the `streamUrl`'s query (the same count on the closed socket; larger when it no longer has that byte), and says that it does all this with `resend=<ms>` in that query on every connect, the length in milliseconds of the audio it keeps (`resend=30000`; a client that keeps none must not send it, and under 22 seconds the server treats the client as one that does not resend), and for this the SDK keeps by default the last 30 seconds of audio it sent (about 1.9 MB a session at 16 kHz mono; `resendBufferSeconds:` or `resendBufferBytes:` changes it) and reads a file again from that byte instead of keeping it. After a restart close the same `streamUrl` is accepted past `expiresAt`, once, within 90 seconds of the close (for a live transcription, for as long as it waits for its publisher): `expiresAt` bounds only the first connect. A socket that drops with no close frame because the server it was on died is carried on the same way: the same `streamUrl` is accepted once, as soon as that server has started again, or about 45 seconds after it stopped answering when another server takes over (until then a reconnect is answered 503 with `Retry-After`, or gets no answer). The session, and a live transcription behind it, is kept for that reconnect for 90 seconds after the server's last sign of life; the SDK keeps trying for about 75 seconds and keeps the audio sent meanwhile, so the transcription goes on from where its last line ended. Any other dropped connection ends the session: to go on, create a new one. A session lasts at most `limits.maxDurationS` (`vs.realtime.capabilities()`), and its audio spends the account's credit per second at the plan's live rate, at least the plan's minimum (`rates.minimumSeconds` on `GET /v1/billing`) per session that receives audio; a new session after a drop is a transcription of its own, with its own minimum.

## Complete code

Each program runs as it is, in a package set up as in the [Quickstart](quickstart.md) (with the `VocalStackMic` product too), once `VOCALSTACK_API_KEY` holds one of your API keys. `Server.swift` runs on your server; `LiveCaptions.swift` is the iPhone or Mac app's side, with no key; `mic.swift` is a command-line program for a Mac.

### `Server.swift`

```swift
import Foundation
import VocalStack

// On your server, behind a route of yours (POST /api/transcribe, say).
// The API key stays here; the app gets only a session's id and streamUrl.
struct StreamTicket: Codable, Sendable {
    let sessionId: String
    let streamUrl: String
}

let vs = VocalStack(apiKey: ProcessInfo.processInfo.environment["VOCALSTACK_API_KEY"])

// A realtime session: nothing is stored.
func createStream() async throws -> StreamTicket {
    let created = try await vs.realtime.createSession(SessionOptions(spokenLanguage: "en"))
    return StreamTicket(sessionId: created.sessionId, streamUrl: created.streamUrl)
}

// Or a stored live transcription: listed, shareable, exportable afterwards.
func startLiveTranscription(name: String) async throws -> StreamTicket {
    let tx = try await vs.transcriptions.createLive(CreateLiveTranscription(name: name))
    let grant = try await vs.transcriptions.start(tx.id)  // publishToken(tx.id) hands a running one to another device
    return StreamTicket(sessionId: grant.sessionId ?? tx.id, streamUrl: grant.streamUrl ?? "")
}
```

### `LiveCaptions.swift`

```swift
import Foundation
import SwiftUI
import VocalStack
import VocalStackMic

// In the iPhone or Mac app, with what your route returned. No API key here.
// Info.plist: NSMicrophoneUsageDescription ("Your words are transcribed as you speak.").
@MainActor
final class LiveCaptions: ObservableObject {
    @Published var committed = ""
    @Published var tail = ""
    @Published var problem: String?

    private let microphone = Microphone()
    private var task: Task<Void, Never>?

    func start() {
        task = Task {
            do {
                var request = URLRequest(url: URL(string: "https://example.com/api/transcribe")!)
                request.httpMethod = "POST"
                let (body, _) = try await URLSession.shared.data(for: request)
                let ticket = try JSONDecoder().decode(StreamTicket.self, from: body)

                let session = try await RealtimeSession.connect(sessionId: ticket.sessionId, streamURL: ticket.streamUrl)
                let mic = microphone
                let sender = Task { try await session.stream(microphone: mic) }  // asks for the microphone, sends 16 kHz PCM, then eof

                var transcript = RealtimeTranscript()
                for try await event in session {
                    transcript.apply(event)  // commits append, a draft replaces the tail
                    committed = transcript.text
                    tail = transcript.draft.map(\.text).joined(separator: " ")
                }
                try await sender.value
            } catch {
                problem = error.localizedDescription
            }
        }
    }

    // Ends the audio: the server sends the last lines, then session.done.
    func stop() {
        microphone.stop()
    }

    // Drops the rest: cancelling the task that reads the session closes it.
    func cancel() {
        microphone.stop()
        task?.cancel()
    }
}

struct LiveCaptionsView: View {
    @StateObject private var captions = LiveCaptions()

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(captions.committed) + Text(" " + captions.tail).foregroundColor(.secondary)
            if let problem = captions.problem { Text(problem).foregroundColor(.red) }
            HStack {
                Button("Start") { captions.start() }
                Button("Stop") { captions.stop() }
            }
        }
        .padding()
    }
}
```

(`StreamTicket` is the same small `Codable` struct as on the server.)

### `mic.swift`

```swift
import Foundation
import VocalStack
import VocalStackMic

@main
struct Mic {
    static func main() async throws {
        let vs = VocalStack(baseURL: "https://api.vocalstack.com", apiKey: ProcessInfo.processInfo.environment["VOCALSTACK_API_KEY"])
        let created = try await vs.realtime.createSession(SessionOptions(spokenLanguage: "en", translate: ["es"]))

        let session = try await RealtimeSession.connect(sessionId: created.sessionId, streamURL: created.streamUrl)

        // 16 kHz mono f32le in 100 ms chunks; the first start asks for the microphone.
        let mic = Microphone()
        let feeder = Task { try await session.stream(microphone: mic) }  // then eof(): the server flushes, then sends session.done

        // Ctrl-C ends the audio.
        signal(SIGINT, SIG_IGN)
        let interrupt = DispatchSource.makeSignalSource(signal: SIGINT)
        interrupt.setEventHandler { mic.stop() }
        interrupt.resume()

        for try await event in session {
            switch event {
            case .transcriptDraft(let draft):
                // The live tail: replace it, never append it.
                let tail = draft.segments.map(\.text).joined(separator: " ")
                print("\r\u{1B}[K\u{1B}[2m\(tail)\u{1B}[0m", terminator: "")
                fflush(stdout)
            case .transcriptCommitted(let commit):
                // Final: append it (seq 0, 1, 2...), and the tail it covers is gone.
                print("\r\u{1B}[K\(commit.segment.text)")
            case .transcriptTranslated(let translated):
                print("  es: \(translated.translations["es"] ?? "")")
            default:
                break  // frame types this program does not use
            }
        }
        try await feeder.value
        print("done (\(await session.doneReason ?? ""))", await session.stats.map { "\($0.audioS) s of audio" } ?? "")
    }
}
```

---

The same guide for every SDK and for plain HTTP + WebSocket: https://api.vocalstack.com/docs/guides/stream-a-microphone.md. Every guide: [docs/](./).
