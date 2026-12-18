# Transcribe a file

> Upload a file, wait for its job, read the transcript and export it. Asynchronous; nothing to keep open.

| Endpoint | What it does |
|---|---|
| `POST /v1/transcriptions` | Create a transcription |
| `GET /v1/transcriptions/{id}/job` | Get a job |
| `GET /v1/transcriptions/{id}/transcript` | Get a transcript |
| `GET /v1/transcriptions/{id}/export` | Export a transcription |

A file transcription is stored: it is listed under Transcriptions, can be shared and exported, and its transcript can be read any time later. The work is asynchronous. The upload answers at once; the server transcribes at full speed (much faster than the audio plays) while you wait on its job: upload, then read the job until it is `done`, then read the transcript.

To transcribe without storing anything, stream the file through a realtime session instead ([Stream a file at full speed](stream-a-file.md)).

## 1. Upload the file

`POST /v1/transcriptions` takes the file as `multipart/form-data` (`file`, plus an optional `options` part, JSON) and answers `201` with the transcription. Its `id` is what everything that follows is addressed by. In Swift: `vs.transcriptions.create(file:options:idempotencyKey:)`, with a `FileSource` (`.path("talk.mp3")`, `.file(url)` or `.data(bytes)`) and a `CreateTranscription` for the options.

`settings` (`SettingsPatch`) are optional: `spokenLanguage` (a code such as `en`; absent, the language is detected), `speakerLabels` (`auto` by default: lines are labelled once a second speaker is heard; `on` or `off`). The extras are off unless asked for: `summary` and `title` (the language model's summary and title, read with `GET /v1/transcriptions/{id}/summary`), `summaryTranslations`, and `translationTts` (text-to-speech of translations: each translation language a listener reads is spoken). `translate` lists up to 10 languages every line is translated into as the file is transcribed, kept with the transcript; with `translationTts` on, the finished file is also read aloud in each ([Translation](translation-and-voices.md)). `shareLink: true` beside `settings` makes a public share link to the transcript. A transcription under a minute never gets a summary, a title or voices; one over five minutes also gets `keyPoints` beside its summary (3 to 7 of the most important points made, one sentence each, in the summary's language), on the transcription and on the summary. Most audio and video files (mp3, wav, flac, ogg, m4a, mp4…) up to the size in `GET /v1/realtime/capabilities` (`limits.maxUploadBytes`) are accepted; a video keeps only its audio.

Send an `Idempotency-Key` with the upload. If the API answers `503 unavailable` while it wakes, the SDK retries a create only when it carries one, and a retry with the same key returns the first answer instead of a second transcription.

## 2. Wait for the job

A job moves `queued` → `transcribing` → `done`, or `failed` with `error` and, when it is machine-readable, `errorCode` (`insufficient_credit`: the file costs more than the account's credit). A link job passes through `fetching` first ([Transcribe a link](transcribe-a-link.md)).

There are no webhooks. Read `GET /v1/transcriptions/{id}/job` until the state is `done` or `failed`: `vs.transcriptions.waitForJob` does it every 2 s (`interval:`, and `timeout:` to give up), and hands each read to `onProgress` with `progress.pct` (0 to 100) and `progress.processedS`, the media seconds done so far; the program prints a line only when the state or the percentage changes. `onProgress` is a `@Sendable` closure, so the program keeps the last line in a small locked class. An app that is open anyway can follow the transcription's events socket instead (`vs.transcriptions.events(id)`, `WS /v1/transcriptions/{id}/events`, a `job.progress` frame per step).

## 3. Read the transcript

`GET /v1/transcriptions/{id}/transcript` answers with the whole transcript: `sentences` (what to show people, with `speaker`, `start` and `end` in seconds), `segments` (with word timings in `words`) and `speakers`. Speakers are numbered from 0; `-1` means speaker labels were off. Add `lang: "es"` to read it translated.

## 4. Export it

`GET /v1/transcriptions/{id}/export` returns a file: `format: "pdf"`, `xlsx`, `srt`, `vtt`, `txt`, `md` or `json`, with `ExportOptions` for the rest: `lang` for a translated one, `speakerLabels` (`auto`, `on`, `off`), `timestamps` (`paragraph`, `line`, `off`), `startS`/`endS` for one part, and `summary: true` to put the summary (and its key points) first. `vs.transcriptions.export` returns the file's bytes as `Data`.

## Complete code

Each program runs as it is, in a package set up as in the [Quickstart](quickstart.md), once `VOCALSTACK_API_KEY` holds one of your API keys.

### `transcribe.swift`

```swift
import Foundation
import VocalStack

final class Changes: @unchecked Sendable {
    private let lock = NSLock()
    private var last = ""

    func print(_ line: String) {
        lock.lock()
        defer { lock.unlock() }
        if line != last {
            last = line
            Swift.print(line)
        }
    }
}

@main
struct Transcribe {
    static func main() async throws {
        let vs = VocalStack(baseURL: "https://api.vocalstack.com", apiKey: ProcessInfo.processInfo.environment["VOCALSTACK_API_KEY"])

        let tx = try await vs.transcriptions.create(
            file: .path("./talk.mp3"),
            options: CreateTranscription(name: "Talk", settings: SettingsPatch(speakerLabels: "on", spokenLanguage: "en")),
            idempotencyKey: UUID().uuidString  // makes a retried upload safe
        )

        // Called on every read of the job: print it when it changes.
        let changes = Changes()
        let job = try await vs.transcriptions.waitForJob(tx.id) { j in
            changes.print("\(j.state) \(j.progress.pct)%")
        }
        guard job.state == "done" else {
            print("transcription \(job.state): \(job.error ?? "")")
            exit(1)
        }

        let snapshot = try await vs.transcriptions.transcript(tx.id)
        for s in snapshot.sentences {
            print(s.speaker >= 0 ? "[speaker \(s.speaker)] \(s.text)" : s.text)
        }

        let srt = try await vs.transcriptions.export(tx.id, format: "srt")
        try srt.write(to: URL(fileURLWithPath: "talk.srt"))
        print("wrote talk.srt")
    }
}
```

---

The same guide for every SDK and for plain HTTP + WebSocket: https://api.vocalstack.com/docs/guides/transcribe-a-file.md. Every guide: [docs/](./).
