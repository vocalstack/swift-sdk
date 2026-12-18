---
name: vocalstack
description: Use when writing Swift code (an iPhone or Mac app, a command-line tool, a server) that calls the VocalStack speech API with the VocalStack Swift package, for example to transcribe an audio or video URL or a local file, stream the microphone for realtime transcription, fetch or export a transcript (PDF, XLSX, SRT, VTT, text, Markdown, JSON), or search transcripts. Covers installing, API keys, base URLs, five copy-paste programs, keeping keys out of apps, and error handling (401, 402, 403, 429).
---

# VocalStack Swift SDK

The VocalStack API transcribes speech (files, links, live audio), with speaker
labels and translation. The `VocalStack` package has one client, `VocalStack`,
with one group per resource: `vs.transcriptions`, `vs.broadcasts`,
`vs.search`, `vs.realtime` and a few more (listed at the end). Every call is
`async throws`. Answers are `Codable`, `Sendable` structs with the wire's
camelCase names; string enums are open structs you can compare with string
literals (`job.state == "done"`).

## What is what

- A **transcription** is a file, a link, a microphone or a stream, transcribed
  and stored. Create one with `try await vs.transcriptions.create(file:)` or
  `createFromUrl(_:)`. Its id is what you read the transcript and exports with:
  `try await vs.transcriptions.transcript(tx.id)`. A live one is one continuous
  transcript however often it is paused and resumed.
- A **job** is a file or link transcription's work:
  `try await vs.transcriptions.waitForJob(tx.id)` polls it until it is `done` or `failed`
  (`onProgress: { job in … }` sees each read: `job.state`, `job.progress.pct`).
- A **broadcast** is a link listeners open to follow a live transcription.
- A **realtime session** (`vs.realtime`, `RealtimeSession`) is a socket you
  stream audio into and read the transcript from. Nothing is stored. "Session"
  means only this.

## Install

Swift Package Manager (Swift 5.9 tools; iOS 15 or macOS 12; builds in Swift 6 mode):

```swift
.package(url: "https://github.com/vocalstack/swift-sdk", from: "2.9.1")
// target dependencies:
.product(name: "VocalStack", package: "swift-sdk"),
.product(name: "VocalStackMic", package: "swift-sdk"),  // only for the microphone
```

In Xcode: File → Add Package Dependencies… with the same address. No
third-party dependencies; realtime sockets use Apple's Network framework, so
realtime needs an Apple platform. Program 4 also needs `ffmpeg` on PATH (to
decode a file); an app streams `Microphone()` instead.

Speaker numbers start at 0. A speaker of `-1` means speaker labels were off
for that transcription, so print the text without a speaker.

## Auth and base URL

- Read the key from `VOCALSTACK_API_KEY` and pass it as `apiKey:`. It goes
  out as `Authorization: Bearer <key>`, also on sockets.
- An API key starts with `vs_key_`. There is one kind of key: every call is
  real usage on the account's plan and quotas.
- Keys are for servers and scripts. Never put a key in an iPhone or Mac app
  you ship, in browser code or in a URL. An app asks its own server, which
  calls `vs.realtime.createSession(…)` (or `vs.transcriptions.start(id)` for a
  stored live transcription) and hands back `sessionId` and `streamUrl`; the
  app opens them with `RealtimeSession.connect(sessionId:streamURL:)`, no key.
- Scopes: `read` (read transcripts, search, export), `write` (transcribe
  files and links, open realtime sessions, change things), `recordings:publish`
  (start, pause and stop a stored live transcription and send it audio), or `*`.
- Base URL: `https://api.vocalstack.com` (the default). Override it with
  `VOCALSTACK_BASE_URL` (for example, a local or staging server).

Every program below is one file with `@main` in an executable target, and
opens the client the same way (a `nil` base URL means the default):

```swift
let env = ProcessInfo.processInfo.environment
let vs = VocalStack(baseURL: env["VOCALSTACK_BASE_URL"], apiKey: env["VOCALSTACK_API_KEY"])
```

## 1. Transcribe a URL and wait for the result

The server fetches the link itself, so it must be a public http(s) address.
Private, loopback and cloud-metadata addresses are refused.

```swift
import Foundation
import VocalStack

@main
struct TranscribeURL {
    static func main() async throws {
        let env = ProcessInfo.processInfo.environment
        let vs = VocalStack(baseURL: env["VOCALSTACK_BASE_URL"], apiKey: env["VOCALSTACK_API_KEY"])
        let tx = try await vs.transcriptions.createFromUrl(
            "https://raw.githubusercontent.com/openai/whisper/main/tests/jfk.flac",
            options: CreateTranscription(name: "JFK sample"))
        let job = try await vs.transcriptions.waitForJob(tx.id)  // queued -> fetching -> transcribing -> done | failed
        guard job.state == "done" else {
            print("transcription \(job.state): \(job.error ?? "")")
            exit(1)
        }
        let snap = try await vs.transcriptions.transcript(tx.id)
        for s in snap.sentences {
            print(s.speaker >= 0 ? "[speaker \(s.speaker)] \(s.text)" : s.text)
        }
        print("transcription id", tx.id)
    }
}
```

## 2. Transcribe a local file

```swift
import Foundation
import VocalStack

@main
struct TranscribeFile {
    static func main() async throws {  // mp3, wav, flac, ogg, m4a, mp4 ...
        let env = ProcessInfo.processInfo.environment
        let vs = VocalStack(baseURL: env["VOCALSTACK_BASE_URL"], apiKey: env["VOCALSTACK_API_KEY"])
        let tx = try await vs.transcriptions.create(
            file: .path(CommandLine.arguments[1]),  // or .file(url), or .data(bytes)
            options: CreateTranscription(
                settings: SettingsPatch(speakerLabels: "on", spokenLanguage: "en")  // both optional; "auto" (default) | "on" | "off"
                // Off unless asked for: settings summary, title, summaryTranslations,
                // translationTts (text-to-speech of translations), and shareLink: true (a public share link).
            ),
            idempotencyKey: UUID().uuidString)
        let job = try await vs.transcriptions.waitForJob(tx.id)
        guard job.state == "done" else {
            print("transcription \(job.state): \(job.error ?? "")")
            exit(1)
        }
        let snap = try await vs.transcriptions.transcript(tx.id)
        print(snap.sentences.map(\.text).joined(separator: " "))
    }
}
```

## 3. Fetch a transcript or an export file

The transcript holds segments (with word timings), sentences and speakers.
Export formats are `pdf`, `xlsx`, `srt`, `vtt`, `txt`, `md` and `json`; pass
`ExportOptions(lang: "<code>")` for a translated file, `speakerLabels: "off"`
(or `"on"`, `"auto"`), `timestamps: "off"`, `startS`/`endS` for one part and
`summary: true`. `export` returns the file's bytes as `Data`.
`transcriptions.get(id)` and `transcriptions.summary(id)` carry `keyPoints`
(3 to 7 sentences) beside the summary of a transcription over five minutes.

```swift
import Foundation
import VocalStack

@main
struct Export {
    static func main() async throws {
        let env = ProcessInfo.processInfo.environment
        let vs = VocalStack(baseURL: env["VOCALSTACK_BASE_URL"], apiKey: env["VOCALSTACK_API_KEY"])
        let txId = CommandLine.arguments[1]
        let snap = try await vs.transcriptions.transcript(txId)
        print(snap.segments.count, "segments,", snap.sentences.count, "sentences, state", snap.state)
        let srt = try await vs.transcriptions.export(txId, format: "srt")
        try srt.write(to: URL(fileURLWithPath: "transcript.srt"))
    }
}
```

## 4. Live transcription from a microphone or a file

A live transcription takes raw PCM: 32-bit float little-endian, 16 kHz, mono.
Create it, start it, and open the publisher socket the grant names. Here
ffmpeg decodes a file, and `paceRealtime` sends it at realtime speed and then
calls `eof()`. For the microphone, `import VocalStackMic` and replace the
feeder with `Task { try await stream.stream(microphone: Microphone()) }`: it
asks for the microphone, sends 100 ms chunks and calls `eof()` when
`microphone.stop()` ends the audio (an app needs `NSMicrophoneUsageDescription`
in its Info.plist).

```swift
import Foundation
import VocalStack

@main
struct Live {
    static func main() async throws {
        let env = ProcessInfo.processInfo.environment
        let vs = VocalStack(baseURL: env["VOCALSTACK_BASE_URL"], apiKey: env["VOCALSTACK_API_KEY"])
        let tx = try await vs.transcriptions.createLive(CreateLiveTranscription(name: "Live demo", settings: Settings(spokenLanguage: "en")))
        let grant = try await vs.transcriptions.start(tx.id)

        let ffmpeg = Process()
        ffmpeg.executableURL = URL(fileURLWithPath: "/usr/bin/env")
        ffmpeg.arguments = ["ffmpeg", "-loglevel", "error", "-i", CommandLine.arguments[1], "-f", "f32le", "-ac", "1", "-ar", "16000", "-"]
        let out = Pipe()
        ffmpeg.standardOutput = out
        try ffmpeg.run()
        let pcm = out.fileHandleForReading.readDataToEndOfFile()
        ffmpeg.waitUntilExit()

        // A cold engine can take a while to load, so allow a long ready deadline (seconds).
        let stream = try await vs.transcriptions.publish(grant, options: RealtimeConnectOptions(readyDeadline: 180))
        let feeder = Task { try await paceRealtime(stream, pcm: pcm) }  // then eof(), which ends the transcription
        for try await event in stream {
            if case .transcriptCommitted(let c) = event {
                print("[speaker \(c.segment.speaker)] \(c.segment.text)")
            }
        }
        try await feeder.value
        await stream.close()

        // To end it without eof(): vs.transcriptions.pause(tx.id), then vs.transcriptions.stop(tx.id).
        // A stopped transcription cannot be started again: create a new one.
        let snap = try await vs.transcriptions.transcript(tx.id)
        print("final:", snap.sentences.map(\.text).joined(separator: " "))
    }
}
```

Reading a session: `for try await event in session` gives `ServerFrame` cases.
`.transcriptDraft` is the live tail and **replaces** the previous one;
`.transcriptCommitted` is final and appends (gapless `seq`). Or keep a
`var t = RealtimeTranscript()`, call `t.apply(event)` on every frame and show
`t.liveText`. Cancelling the task that iterates closes the session.

To transcribe without storing anything, use a realtime session instead:
`try await vs.realtime.transcribeFile(.path("talk.mp3")).text`.

## 5. Search transcripts

```swift
import Foundation
import VocalStack

@main
struct SearchTranscripts {
    static func main() async throws {  // 2+ characters
        let env = ProcessInfo.processInfo.environment
        let vs = VocalStack(baseURL: env["VOCALSTACK_BASE_URL"], apiKey: env["VOCALSTACK_API_KEY"])
        let res = try await vs.search.query(CommandLine.arguments[1], limit: 5)
        for h in res.hits {
            print("\(h.linkName) @ \(h.mediaStart)s [speaker \(h.speaker)]: \(h.text) (transcription \(h.transcriptionId))")
        }
    }
}
```

By meaning, in any language, even with none of the words (vector search). Each
hit's `passage` is its whole paragraph: give the passages to your own model as
context to answer questions about what was said (RAG). Pay as you go counts 60
an hour (`allowance`); Premium and Enterprise have no limit.

```swift
let res = try await vs.search.vector("how much does housing cost")
for h in res.hits {
    print(h.similarity, h.passage.mediaStart, h.passage.text)
}
```

## Errors

A failed call throws `VocalStackError` with `.code`, `.message`, `.status`,
`.retryable`, `.details` (the body's `data.details`, a `JSONValue`),
`.headers`, `.body`, `.requestId` and `.retryAfter` (seconds, from
`Retry-After`). A `429`, and a `503 unavailable` on a call that is safe to
repeat, is retried for you after its `Retry-After`, twice by default
(`maxRetries:` on the client).

| Status | `code` | What to do |
|---|---|---|
| 401 | `invalid_token`, `key_expired`, `key_revoked` | Check `VOCALSTACK_API_KEY`. Use the replacement key, or create a new one. |
| 403 | `forbidden` | Usually a missing scope: the message names it, and `e.headers["www-authenticate"]` lists the scopes the route needs. A suspended key or account gets `suspended`. |
| 403 | `terms_acceptance_required` | The account has not accepted the current Terms of Service and Privacy Policy: someone signs in to the Dashboard and accepts them (an organisation's keys work once an owner or admin has). Not retryable until then. |
| 402 | `insufficient_credit` | The account's credit is out, or does not cover the transcription: every transcription is billed at least the plan's minimum (`rates.minimumSeconds`, 5 minutes). `details`: `balance`, `plan`, `topUpUrl`, and `required` when the cost was known up front. Add credit; `try await vs.billing.get()` shows the balance. |
| 409 | `payment_method_required` | Auto top-up (`vs.billing.setAutoTopUp`) and the portal (`vs.billing.portal()`) need a payment first (`vs.billing.createCheckout(…)` opens one; a signed-in person's token, never an API key). |
| 402 | `quota_exceeded` | The plan's transcriptions-at-once limit is reached. `details`: `metric` (`concurrent_transcriptions`), `limit`, `used`, `plan`, `topUpUrl`. |
| 429 | `rate_limited` | Retried automatically; if it still fails, wait `e.retryAfter` seconds. Every response carries `RateLimit-Limit`, `RateLimit-Remaining` and `RateLimit-Reset`. |
| 503 | `unavailable` | The service is waking (its database was asleep). Retried automatically after `Retry-After` (2 s) on calls that are safe to repeat: GET, HEAD, DELETE, or any call with `idempotencyKey:`. A create without a key is not retried: retry it yourself, with an `idempotencyKey` so it cannot run twice. A realtime socket refused this way throws `unavailable`; a bare 503 there is `capacity_exceeded`. |

```swift
do {
    _ = try await vs.search.query("country")
} catch let e as VocalStackError {
    if e.code == "insufficient_credit" || e.code == "quota_exceeded" {
        print("billing:", e.message, e.details ?? .null)
    } else {
        print(e.status ?? 0, e.code, e.message)
    }
}
```

## More

- The other groups: `vs.transcriptions` (also `list`, `listPage`, `get`, `update`, `archive`,
  `restore`, `purge`, `listShareLinks`, `createShareLink`, `listScripts`,
  `pause`, `resume`, `stop`, `summarize`, `summary`, `translation`, `audio`,
  `subscribe`, `history`, `corrections`, `applyCorrections`, `requestVoice`),
  `vs.corrections` (`revert`), `vs.shareLinks`, `vs.speakers` (with `invite`, `listInvites`, `renewInvite`,
  `cancelInvite`), `vs.speakerInvites` (the invited person's link, no key), `vs.voices`, `vs.broadcasts`,
  `vs.uploads`, `vs.tags`, `vs.me` (`get`), `vs.billing` (`get`, `usage`), `vs.languages`, `vs.rtmp`, `vs.events`,
  `vs.support` (`createTicket`, a message to support; `listTickets`, `getTicket`, `replyTicket`, `closeTicket` to read support's answers and reply), `vs.metadataFields`
  (`list`, `create`, `update`, `delete`: the workspace's metadata fields;
  `transcriptions.list(filters: TranscriptionFilters(metadata: ["preacher": "John Smith"]))` filters by them), `vs.meta`.
  Method names are the TypeScript SDK's, with Swift argument labels
  (`transcriptions.create` is `POST /v1/transcriptions`).
- Following a transcription live: `let sub = try await vs.transcriptions.subscribe(id)`,
  then `for await event in sub`: `.snapshot(…)` first, then `.frame(…)` in order, gaps healed.
- `<base>/llms.txt` lists every operation in a form written for agents.
  `<base>/llms-full.txt` adds parameters, auth mode, tier and scopes.
- `<base>/docs` is the interactive reference. `<base>/v1/openapi.json` is
  the OpenAPI document; the SDK's models are generated from it.
