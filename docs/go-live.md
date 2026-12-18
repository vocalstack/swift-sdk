# Go live

> Publish live audio to a stored transcription, and put it on a broadcast link listeners open. Control is HTTP; audio is one WebSocket.

| Endpoint | What it does |
|---|---|
| `POST /v1/transcriptions/live` | Create a live transcription |
| `POST /v1/broadcasts` | Create a broadcast |
| `PUT /v1/transcriptions/{id}/broadcasts/{broadcast}` | Attach a broadcast |
| `POST /v1/transcriptions/{id}/start` | Start a live transcription |
| `POST /v1/transcriptions/{id}/pause` | Pause a transcription |
| `POST /v1/transcriptions/{id}/resume` | Resume a transcription |
| `POST /v1/transcriptions/{id}/stop` | Stop a transcription |
| `WS /v1/realtime/sessions/{token}/socket` | Connect to the `streamUrl` a realtime session returned (treat it as opaque). |

A realtime session is gone when its socket closes. To keep what is said, and let other people follow it as it happens, publish to a **live transcription**: it is stored as it is spoken, listed under Transcriptions, and can be read, translated, exported and shared afterwards. A **broadcast** is the link listeners open (`code`, `shareUrl`); it is fed by the live transcriptions attached to it. The order: create the live transcription, optionally put it on a broadcast, start it, publish audio to its `streamUrl`, and control it over HTTP.

## 1. Create a live transcription

`POST /v1/transcriptions/live` (`vs.transcriptions.createLive(CreateLiveTranscription(name:settings:))`) with a `name` and optional `settings` (`spokenLanguage`, `speakerLabels`, `latencyMode`…) creates it idle (`state: "idle"`). Nothing is recorded until you start it. Its `source` can also be a stream the server pulls itself (a YouTube, Twitch or Kick live, an internet radio address), in which case there is no audio for you to send. Or an RTMP encoder (OBS, vMix…): the `source.url` is the `serverUrl` of `GET /v1/rtmp` (`vs.rtmp.status()`), and the encoder publishes there with a stream key. An app that drives the encoder (a plugin in it, say) makes a key of its own with `POST /v1/rtmp/keys` (`vs.rtmp.createKey`) rather than taking the account's, which another encoder may be using: every key of the account feeds the same source.

## 2. Put it on a broadcast

`POST /v1/broadcasts` (`vs.broadcasts.create(CreateBroadcast(name:))`) creates the link (`code`, and `shareUrl` to hand out; `access: "private"` and a `password` keep it to the people you give them). `PUT /v1/transcriptions/{id}/broadcasts/{broadcast}` (`vs.transcriptions.attachBroadcast(id, broadcastId:)`) feeds it from the live transcription. A transcription feeds one broadcast at a time (attaching it to another moves it there), and a broadcast can be fed by several transcriptions. Listeners follow it with the subscribe socket ([Listen](listen.md)).

## 3. Start it

`POST /v1/transcriptions/{id}/start` (`vs.transcriptions.start(id)`) starts it and answers with a publish grant: `transcription` (the same transcription, now `pending`), `sessionId` and `streamUrl`. A transcription runs once: it can be paused and resumed as often as you like, but once stopped it cannot be started again (create a new one). A `409 conflict` with `details.takeover` means another device is sending its audio now; repeat with `StartLiveTranscription(takeover: true)` to send it from here instead.

## 4. Publish audio

Connect to `streamUrl` and publish exactly as on a realtime session ([Stream a microphone](stream-a-microphone.md)): wait for `session.ready`, send raw PCM (`pcm_f32le`, 16 kHz, mono) as binary frames, and read commits back. `vs.transcriptions.publish(grant)` connects for a program that holds the key; an app given the grant's `sessionId` and `streamUrl` by your server calls `RealtimeSession.connect(sessionId:streamURL:)` with no key, and streams a `Microphone` into it. The difference is that every commit is also stored and fanned out to the transcription's subscribers, translated into the languages they read. A cold machine can take a minute to become ready: give the connect a long ready deadline (`RealtimeConnectOptions(readyDeadline: 180)`, in seconds).

## 5. Pause, resume and stop

Control is HTTP, never a frame on the socket: `pause` (idempotent), `resume`, and `stop`, which is allowed only from paused. Sending `eof` on the publisher socket also ends it. A transcription moves `live` ⇄ `paused` → `ended` → `finalized` (its transcript settled); paused and resumed as often as you like, it stays one transcript. Listeners stay connected through `ended`. One left paused longer than `settings.maxPauseS` ends by itself. One live for `settings.maxSilenceS` with nobody speaking (3600 s, an hour, unless set, at most 3600; music, noise and a quiet room count as silence, time paused does not) ends by itself too, with `endReason` `max_silence`.

## Complete code

Each program runs as it is, in a package set up as in the [Quickstart](quickstart.md), once `VOCALSTACK_API_KEY` holds one of your API keys. This one also needs `ffmpeg` on the PATH to decode the file.

### `live.swift`

```swift
import Foundation
import VocalStack

@main
struct GoLive {
    static func main() async throws {
        let vs = VocalStack(baseURL: "https://api.vocalstack.com", apiKey: ProcessInfo.processInfo.environment["VOCALSTACK_API_KEY"])

        let tx = try await vs.transcriptions.createLive(CreateLiveTranscription(name: "Town hall", settings: Settings(spokenLanguage: "en")))

        let broadcast = try await vs.broadcasts.create(CreateBroadcast(name: "Town hall"))
        _ = try await vs.transcriptions.attachBroadcast(tx.id, broadcastId: broadcast.id)
        print("listeners open", broadcast.shareUrl)

        let grant = try await vs.transcriptions.start(tx.id)

        // -re is not needed here: paceRealtime sends the PCM at its own pace.
        let pcm = try decode("./talk.mp3")
        let stream = try await vs.transcriptions.publish(grant, options: RealtimeConnectOptions(readyDeadline: 180))
        let feeder = Task { try await paceRealtime(stream, pcm: pcm) }  // real time, then eof(): the transcription ends
        for try await event in stream {
            if case .transcriptCommitted(let commit) = event {
                print("#\(commit.segment.seq) \(commit.segment.text)")
            }
        }
        try await feeder.value
        await stream.close()

        // To end without eof: try await vs.transcriptions.pause(tx.id), then stop(tx.id).
        print("ended:", try await vs.transcriptions.get(tx.id).state)
    }

    // Raw PCM: f32le, 16 kHz, mono. In an app, stream a Microphone instead (Stream a microphone).
    static func decode(_ path: String) throws -> Data {
        let ffmpeg = Process()
        ffmpeg.executableURL = URL(fileURLWithPath: "/usr/bin/env")
        ffmpeg.arguments = ["ffmpeg", "-loglevel", "error", "-i", path, "-f", "f32le", "-ac", "1", "-ar", "16000", "-"]
        let out = Pipe()
        ffmpeg.standardOutput = out
        try ffmpeg.run()
        let pcm = out.fileHandleForReading.readDataToEndOfFile()
        ffmpeg.waitUntilExit()
        return pcm
    }
}
```

---

The same guide for every SDK and for plain HTTP + WebSocket: https://api.vocalstack.com/docs/guides/go-live.md. Every guide: [docs/](./).
