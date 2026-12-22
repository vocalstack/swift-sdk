# VocalStack for Swift

The VocalStack speech API for Swift (iOS 15, macOS 12, Swift 5.9 tools; builds
clean in Swift 6 language mode): one client, `VocalStack`, with one group per
resource, every call `async throws`. Answers are `Codable`, `Sendable` structs
generated from the API's one OpenAPI document (`/v1/openapi.json`), with the
wire's camelCase names. No third-party dependencies: requests go through
`URLSession`, and realtime sockets use Apple's Network framework. REST is
Apple-first; realtime needs Network.framework.

Read more about the [VocalStack Swift SDK](https://vocalstack.com/#developers) and our other SDKs on the [VocalStack website](https://vocalstack.com/).

```swift
import Foundation
import VocalStack

let vs = VocalStack(apiKey: ProcessInfo.processInfo.environment["VOCALSTACK_API_KEY"])  // baseURL defaults to https://api.vocalstack.com
let tx = try await vs.transcriptions.createFromUrl("https://example.com/talk.mp3")      // or create(file: .path("talk.mp3"))
let job = try await vs.transcriptions.waitForJob(tx.id)                                // done | failed
precondition(job.state == "done", job.error ?? "")
let snap = try await vs.transcriptions.transcript(tx.id)
print(snap.sentences.map(\.text).joined(separator: " "))
try await vs.transcriptions.export(tx.id, format: "srt").write(to: URL(fileURLWithPath: "talk.srt"))
```

## Install

Swift Package Manager, in `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/vocalstack/swift-sdk", from: "2.9.3"),
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "VocalStack", package: "swift-sdk"),
        .product(name: "VocalStackMic", package: "swift-sdk"),  // only for the microphone
    ]),
]
```

In Xcode: File → Add Package Dependencies…, `https://github.com/vocalstack/swift-sdk`, and add the
`VocalStack` product (and `VocalStackMic` for the microphone) to your app target.

| Product | What it is |
|---|---|
| `VocalStack` | The client, the models, realtime sessions and subscriptions. |
| `VocalStackMic` | `Microphone`: the device's microphone as 16 kHz mono PCM chunks (AVFoundation), and `session.stream(microphone:)`. iOS and macOS. |

<!-- sdk-docs: generated from the VocalStack API guides; edits here are overwritten -->

## Guides

- [Quickstart](https://github.com/vocalstack/swift-sdk/blob/main/docs/quickstart.md): An API key, the SDK, and your first transcript in a dozen lines.
- [Transcribe a file](https://github.com/vocalstack/swift-sdk/blob/main/docs/transcribe-a-file.md): Upload a file, wait for its job, read the transcript and export it. Asynchronous; nothing to keep open.
- [Transcribe a link](https://github.com/vocalstack/swift-sdk/blob/main/docs/transcribe-a-link.md): The server fetches a public URL, a YouTube video or a post on a video or audio site, then transcribes it like a file. Asynchronous, with a fetch phase first.
- [Search your transcriptions](https://github.com/vocalstack/swift-sdk/blob/main/docs/search-transcriptions.md): Find transcriptions by words in their name or link, site, language, kind, tag and date, keep the shared ones, and play each with its share code.
- [Stream a microphone](https://github.com/vocalstack/swift-sdk/blob/main/docs/stream-a-microphone.md): Live audio in, transcript events out, over one WebSocket. Drafts replace the live tail; commits append.
- [Stream a file at full speed](https://github.com/vocalstack/swift-sdk/blob/main/docs/stream-a-file.md): Send a file's bytes through a realtime session and read the transcript as fast as the server makes it. Nothing is stored.
- [Go live](https://github.com/vocalstack/swift-sdk/blob/main/docs/go-live.md): Publish live audio to a stored transcription, and put it on a broadcast link listeners open. Control is HTTP; audio is one WebSocket.
- [Listen](https://github.com/vocalstack/swift-sdk/blob/main/docs/listen.md): Follow a transcription as it happens, in any language: subscribe, catch up from a snapshot, then apply live frames in order.
- [Live translation and spoken translations](https://github.com/vocalstack/swift-sdk/blob/main/docs/translation-and-voices.md): Translate a stream as it is spoken, and have each translated sentence spoken back in a voice. Text frames and audio clips, over the same socket.
- [Connect an app with one click](https://github.com/vocalstack/swift-sdk/blob/main/docs/connect-an-app.md): Let the people who use your app connect their VocalStack account with one Authenticate click — OAuth 2.0 authorization code with PKCE, where the access token is an API key — instead of pasting a key.
- [Errors, retries and limits](https://github.com/vocalstack/swift-sdk/blob/main/docs/errors-and-limits.md): One error envelope everywhere; what to retry (429, 503 unavailable) and how to make a retry safe (Idempotency-Key); credit, plan limits and the 402s.

<!-- /sdk-docs -->

## What is what

| Name | What it is | Group |
|---|---|---|
| realtime session | a signed token plus one socket; nothing stored | `vs.realtime`, `RealtimeSession` |
| transcription | a file, link, microphone or stream, transcribed and stored | `vs.transcriptions` |
| job | a file or link transcription's work | `vs.transcriptions.job`, `waitForJob` |
| broadcast | the link listeners open | `vs.broadcasts` |
| subscription | a transcription followed live, snapshot first | `vs.transcriptions.subscribe`, `Subscription` |

The other groups: `vs.uploads`, `vs.corrections`, `vs.shareLinks`, `vs.tags`,
`vs.speakers`, `vs.speakerInvites`, `vs.voices`, `vs.search`, `vs.me`,
`vs.billing`, `vs.connect`, `vs.languages`, `vs.rtmp`, `vs.events`,
`vs.metadataFields`, `vs.notion`, `vs.support`, `vs.meta`. Method names are the
TypeScript SDK's, with Swift argument labels (`vs.transcriptions.start(id)` is
`POST /v1/transcriptions/{id}/start`). Request bodies are the generated structs
(`CreateTranscription`, `CreateLiveTranscription`, `CreateBroadcast`,
`SessionOptions`…), whose memberwise initialisers take every field as an
optional argument; string enums are open structs, so `speakerLabels: "on"` is a
string literal and an unknown value from a newer server still decodes. Lists
return arrays; binary answers (`transcriptions.export`, `audioClip`,
`voiceClip`, `speakers.sample`…) return `Data`. A file is a `FileSource`:
`.path("talk.mp3")`, `.file(url)` or `.data(bytes)`.

```swift
VocalStack(
    baseURL: nil,             // default https://api.vocalstack.com
    apiKey: nil,              // an API key (vs_key_...), for a server
    token: nil,               // or an access token; tokenProvider: { await myServer.token() } fetches one when needed
    actingPrincipal: nil,     // act for another workspace (X-Acting-Principal)
    deviceId: nil,
    maxRetries: 2,            // 429s, and 503 unavailable on safe calls, retried after Retry-After
    timeout: 300,             // seconds
    readyDeadline: 30,        // seconds a socket may take to report ready
    configuration: .default   // the URLSessionConfiguration requests use
)
```

Keys are for servers. An iPhone or Mac app never carries one: its server creates
a realtime session (or starts a live transcription) and hands the app the
`sessionId` and `streamUrl`, which `RealtimeSession.connect(sessionId:streamURL:)`
opens with no key and no client ([Stream a microphone](docs/stream-a-microphone.md)).

## Realtime sessions and live transcriptions

```swift
let vs = VocalStack(apiKey: key)

// Nothing stored: a file through one socket.
let result = try await vs.realtime.transcribeFile(.path("meeting.mp3"), options: SessionOptions(spokenLanguage: "en"))
print(result.text)

// A stored live transcription: start it, then stream raw PCM
// (f32le, 16 kHz, mono) into the publisher socket.
let tx = try await vs.transcriptions.createLive(CreateLiveTranscription(name: "Standup"))
let grant = try await vs.transcriptions.start(tx.id)
let stream = try await vs.transcriptions.publish(grant)
let feeder = Task { try await stream.stream(microphone: Microphone()) }  // VocalStackMic; then eof()
var transcript = RealtimeTranscript()
for try await event in stream {
    transcript.apply(event)
    if case .transcriptCommitted(let c) = event {
        print(c.segment.speaker, c.segment.text)
    }
}
try await feeder.value
```

- A session is an `AsyncSequence` of `ServerFrame`, an enum with one case per
  frame type (`.transcriptDraft`, `.transcriptCommitted`, `.sessionDone`…) and
  `.unknown` for a type this version does not know. Iterating throws the
  session's error (`VocalStackError`, such as `engine_lost`) instead of ending
  quietly; cancelling the task that iterates closes the session.
- `transcript.draft` frames **fully replace** the live tail; never append them.
- `transcript.committed` segments are immutable, gapless by `segment.seq`,
  and carry word timings. `RealtimeTranscript.apply(_:)` keeps both straight:
  `text` is the committed lines, `liveText` adds the tail.
- `sendAudio(_:)` takes `Data` (f32le bytes) or `[Float]`; `stream(_:)` sends an
  `AsyncSequence` of `Data` and then `eof()`; `sendFile(_:)` sends a
  `FileSource`, a `URL` or `Data` and then `eof()`. `paceRealtime(session, pcm:)`
  sends decoded PCM at real-time speed, then `eof()`.
- A reconnect of a live session says `last_seq=<n>` in the stream URL's query,
  the highest `seq` of the committed lines it received, so the server sends
  only the lines after it. A server that does not read it sends first the
  committed lines the client may not have received, and a line that did
  arrive then comes a second time: keep lines by `seq` (`RealtimeTranscript`
  does).
- A connection that dies without closing (a network change, a frozen path) is
  noticed: every connect says `heartbeat=1`, and a server that answers with
  `heartbeatS` on `session.ready` sends a `session.heartbeat` that often. When
  nothing at all arrived for three times `heartbeatS` the socket is dropped and
  the session goes on as after a socket lost with no close frame.
  `RealtimeConnectOptions(heartbeat: false)` turns it off.
- After a restart close (1012, a server being replaced) or when the server the
  stream was on died, the SDK reconnects to the same `streamUrl` and the
  session goes on. When the server says how many bytes it took (`taken=`, live
  input only), the SDK sends the audio after that byte again, and after a lost
  server it offers the audio still kept (`kept_from=`) and resends from the byte
  `session.ready` names. For this a session keeps the last 30 seconds of audio
  sent, about 1.9 MB at 16 kHz mono, and says so with `resend=<ms>` on every
  connect. `RealtimeConnectOptions(resendBufferSeconds:)` (or
  `resendBufferBytes:`) changes the size, `0` keeps nothing, and
  `onAudioLost: { bytes in … }` is called when some audio could not be sent
  again. A file given to `sendFile` is not kept: on a live session it is read
  again from the byte the server named; on a file session it is sent again from
  its first byte, so give a path, a file URL or `Data`.
- A file or link session's socket says `refile=1` when the client can start
  over; only then does the server, when its machine stops mid-way, transcribe
  again from the start on the next socket (`seq` and `sentenceId` begin at 0
  again). `transcribeFile` says it by itself for a source it can read again and
  `transcribeUrl` always does; with `connect`, pass
  `RealtimeConnectOptions(refile: true)` when you send a file you can read
  again. `transcribeFile` and `transcribeUrl` return the last run alone.
- Any other dropped connection ends the realtime session (to go on, create a
  new one). When the session could not be carried on it ends with an error: a
  caller that only sends learns of it through `onAudioLost`; `sendAudio`
  itself never throws.
- A connect that fails before the server answers throws `engine_unavailable`;
  a fleet with every machine busy is `capacity_exceeded`.

## Listening

```swift
let sub = try await vs.transcriptions.subscribe(id, options: SubscribeOptions(lang: "es"))
for await event in sub {
    switch event {
    case .snapshot(let s, _): print(s.sentences.map(\.text).joined(separator: " "))
    case .frame(.server(.transcriptCommitted(let c)), _): print(c.segment.text)
    case .frame(.subscriber(.recordingState(let r)), _) where r.state == "finalized": await sub.close()
    default: break
    }
}
```

The snapshot comes first; after it, only frames past its cursor, in order, with
gaps read again for you. A share link's reader passes
`SubscribeOptions(shareCode: "CODE", asOwner: false)` on a client with no key.

## Errors

`VocalStackError` carries `code` (the contract's closed enum, as a string),
`message`, `status`, `retryable`, `details` (a `JSONValue`: quota numbers, code
suggestions), `headers`, `body`, `requestId` and `retryAfter` (seconds).

Verified against a language-agnostic conformance suite shared by every
VocalStack SDK. For agents: `SKILL.md`.
