import Foundation
import XCTest

@testable import VocalStack

final class ScriptedSocketServer: @unchecked Sendable {
    let process = Process()
    let port: Int

    init(script: String) throws {
        let ws = ReplayServer.repo.appendingPathComponent("conformance/node_modules/ws/wrapper.mjs")
        guard FileManager.default.fileExists(atPath: ws.path) else {
            throw XCTSkip("conformance/node_modules/ws not installed")
        }
        let source = """
            import { WebSocketServer } from '\(ws.path)';
            const wss = new WebSocketServer({ host: '127.0.0.1', port: 0 });
            wss.on('listening', () => console.log('listening ' + wss.address().port));
            wss.on('connection', (ws) => { \(script) });
            """
        let out = Pipe()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
        process.arguments = ["node", "--input-type=module", "-e", source]
        process.standardOutput = out
        process.standardError = FileHandle.nullDevice
        do {
            try process.run()
        } catch {
            throw XCTSkip("node is not available: \(error)")
        }
        var text = ""
        let deadline = Date().addingTimeInterval(10)
        while !text.contains("\n"), Date() < deadline {
            let d = out.fileHandleForReading.availableData
            if d.isEmpty { break }
            text += String(decoding: d, as: UTF8.self)
        }
        guard let n = text.split(separator: " ").last.flatMap({ Int($0.trimmingCharacters(in: .whitespacesAndNewlines)) }) else {
            process.terminate()
            throw XCTSkip("socket server did not start: \(text)")
        }
        port = n
    }

    deinit {
        process.terminate()
    }
}

final class SubscriptionTests: XCTestCase {
    func snapshot(_ lastSeq: Int) -> TranscriptSnapshot {
        TranscriptSnapshot(lastSeq: lastSeq, segments: [], sentences: [], spans: [], speakers: [], state: .live, transcriptionId: "tx")
    }

    func testFramesHeldDuringACatchUpArriveWhenTheSocketClosesMeanwhileAndClosedComesLast() async throws {
        let line = { (n: Int) in
            "ws.send(JSON.stringify({ type: 'transcript.committed', cursor: \(n), segment: { seq: \(n), speaker: 0, start: 0, end: 1, text: 'line', words: [] } }));"
        }
        let server = try ScriptedSocketServer(
            script: "ws.send(JSON.stringify({ type: 'subscribe.ready', lastSeq: 0 })); " + line(2) + line(3) + " ws.close(1000, 'over');")
        let first = snapshot(0)
        let gap = snapshot(1)
        let sub = try await Subscription.open(
            transcriptionId: "tx", url: "ws://127.0.0.1:\(server.port)/v1/transcriptions/tx/subscribe", headers: [:], options: SubscribeOptions()
        ) { after, _ in
            if after == nil { return first }
            try await Task.sleep(nanoseconds: 500_000_000)
            return gap
        }
        var got: [String] = []
        for await ev in sub {
            switch ev {
            case .snapshot(_, let reason): got.append("snapshot:\(reason)")
            case .frame(_, let seq): got.append("frame\(seq.map(String.init) ?? "")")
            case .closed(let reason): got.append("closed:\(reason ?? "")")
            case .audio: break
            }
        }
        XCTAssertEqual(got, ["snapshot:initial", "snapshot:gap", "frame2", "frame3", "closed:over"])
        let cursor = await sub.cursor
        XCTAssertEqual(cursor, 3)
    }
}
