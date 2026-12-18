# Quickstart

> An API key, the SDK, and your first transcript in a dozen lines.

| Endpoint | What it does |
|---|---|
| `POST /v1/transcriptions` | Create a transcription |
| `GET /v1/transcriptions/{id}/job` | Get a job |
| `GET /v1/transcriptions/{id}/transcript` | Get a transcript |

Three steps: create an API key, add the SDK, transcribe a file. The program at the end uploads `talk.mp3` (any mp3, wav, flac, ogg, m4a or mp4 works), waits for its job and prints the transcript.

## 1. Create an API key

Open Developers → API keys and create a key with the **Read** and **Write** permissions. It is shown once: copy it into `VOCALSTACK_API_KEY`. By default a key reaches only what it creates; to read transcriptions made in the dashboard too, pick **Everything on this account** on its **Reach** tab (you can change it later with **Edit key**).

A key is for servers and scripts. Never build one into an iPhone or Mac app you hand out: an app streams through a session your server creates (see [Stream a microphone](stream-a-microphone.md)).

## 2. Add the SDK

One client (`VocalStack`), grouped by resource: `vs.transcriptions`, `vs.broadcasts`, `vs.realtime` and a few more. Every call is `async throws`. It needs iOS 15 or macOS 12 and Swift 5.9 tools, and installs with Swift Package Manager:

```swift
.package(url: "https://github.com/vocalstack/swift-sdk", from: "2.9.0")
```

Add the `VocalStack` product to your target (and `VocalStackMic` for the microphone). In Xcode: File → Add Package Dependencies…, with the same address.

## 3. Transcribe a file

Transcribing a file is asynchronous: the upload answers at once with a transcription and its job, the job runs on the server, and the transcript is read when the job is done. There are no webhooks: `vs.transcriptions.waitForJob` polls the job for you (every 2 s by default).

Every transcription is real usage: its audio spends the account's credit at the plan's rate per hour, billed per second with at least the plan's minimum per transcription (`rates.minimumSeconds` on `GET /v1/billing`), and when the credit does not cover a new one the API answers `402 insufficient_credit` ([Errors, retries and limits](errors-and-limits.md)). [Transcribe a file](transcribe-a-file.md) covers the job's states, progress and exports.

## 4. Next

- [Transcribe a link](transcribe-a-link.md): the server fetches a public URL, a YouTube video, or a video on Vimeo, SoundCloud, TikTok, X and other sites.
- [Stream a microphone](stream-a-microphone.md): live audio in, transcript events out, over one WebSocket.
- [Errors, retries and limits](errors-and-limits.md): what to do with a 402, a 429 or a 503.

## Complete code

The program runs as it is once `VOCALSTACK_API_KEY` holds one of your API keys. Every program in these guides is one file with `@main`, built the same way: put it in `Sources/<name>/` beside a `Package.swift` like this one.

### `Terminal`

```bash
export VOCALSTACK_API_KEY="<your API key>"
mkdir -p quickstart/Sources/quickstart && cd quickstart
# Package.swift and Sources/quickstart/quickstart.swift as below, then:
swift run quickstart
```

### `Package.swift`

```swift
// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "quickstart",
    platforms: [.macOS(.v12)],
    dependencies: [.package(url: "https://github.com/vocalstack/swift-sdk", from: "2.9.0")],
    targets: [
        .executableTarget(name: "quickstart", dependencies: [.product(name: "VocalStack", package: "swift-sdk")]),
    ]
)
```

### `quickstart.swift`

```swift
import Foundation
import VocalStack

@main
struct Quickstart {
    static func main() async throws {
        let vs = VocalStack(baseURL: "https://api.vocalstack.com", apiKey: ProcessInfo.processInfo.environment["VOCALSTACK_API_KEY"])

        let tx = try await vs.transcriptions.create(file: .path("./talk.mp3"))
        let job = try await vs.transcriptions.waitForJob(tx.id)  // queued -> transcribing -> done
        guard job.state == "done" else {
            print("transcription \(job.state): \(job.error ?? "")")
            exit(1)
        }

        let snapshot = try await vs.transcriptions.transcript(tx.id)
        for sentence in snapshot.sentences {
            print(sentence.text)
        }
    }
}
```

---

The same guide for every SDK and for plain HTTP + WebSocket: https://api.vocalstack.com/docs/guides/quickstart.md. Every guide: [docs/](./).
