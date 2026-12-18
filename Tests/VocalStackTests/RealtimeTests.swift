import Foundation
import XCTest

@testable import VocalStack

final class ReplayServer: @unchecked Sendable {
    let process = Process()
    let port: Int

    static var repo: URL {
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
    }

    init(fixture: String) throws {
        let conformance = ReplayServer.repo.appendingPathComponent("conformance")
        guard FileManager.default.fileExists(atPath: conformance.appendingPathComponent("replay-server.mjs").path) else {
            throw XCTSkip("conformance replay server not found")
        }
        let out = Pipe()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
        process.arguments = ["node", conformance.appendingPathComponent("replay-server.mjs").path,
                             conformance.appendingPathComponent("fixtures/\(fixture).json").path, "0"]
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
            throw XCTSkip("replay server did not start: \(text)")
        }
        port = n
    }

    var base: String { "http://127.0.0.1:\(port)" }

    deinit {
        process.terminate()
    }
}

final class RealtimeTests: XCTestCase {
    func collect(_ session: RealtimeSession) async throws -> [String] {
        var commits: [String] = []
        for try await event in session {
            if case .transcriptCommitted(let c) = event { commits.append(c.segment.text) }
        }
        return commits
    }

    func testHappyPath() async throws {
        let server = try ReplayServer(fixture: "happy-path")
        let vs = VocalStack(baseURL: server.base, readyDeadline: 10)
        let session = try await vs.realtime.connect()
        let audio = AsyncStream<Data> { c in
            c.yield(Data(count: 3200))
            c.yield(Data(count: 3200))
            c.finish()
        }
        try await session.stream(audio)
        let commits = try await collect(session)
        XCTAssertFalse(commits.isEmpty)
        let reason = await session.doneReason
        XCTAssertEqual(reason, "eof")
        let stats = await session.stats
        XCTAssertNotNil(stats)
        await session.close()
    }

    func testRestartCloseResumesFromTheTakenByte() async throws {
        let server = try ReplayServer(fixture: "restart-taken-resume")
        let vs = VocalStack(baseURL: server.base, readyDeadline: 10)
        let session = try await vs.realtime.connect()
        await session.sendAudio(Data(count: 6400))
        await session.eof()
        let commits = try await collect(session)
        XCTAssertEqual(commits, ["carried on from the byte the server took"])
        await session.close()
    }

    func testRefusedUpgradeCarriesTheEnvelope() async throws {
        let server = try ReplayServer(fixture: "connect-unavailable")
        let vs = VocalStack(baseURL: server.base, readyDeadline: 10)
        do {
            _ = try await vs.realtime.connect()
            XCTFail("expected an error")
        } catch let e as VocalStackError {
            XCTAssertEqual(e.code, "unavailable")
        }
    }

    func testEngineLostEndsTheIteration() async throws {
        let server = try ReplayServer(fixture: "engine-lost")
        let vs = VocalStack(baseURL: server.base, readyDeadline: 10)
        let session = try await vs.realtime.connect()
        await session.sendAudio(Data(count: 6400))
        var commits: [String] = []
        do {
            for try await event in session {
                if case .transcriptCommitted(let c) = event { commits.append(c.segment.text) }
            }
            XCTFail("expected engine_lost")
        } catch let e as VocalStackError {
            XCTAssertEqual(e.code, "engine_lost")
            XCTAssertTrue(e.retryable)
        }
        XCTAssertEqual(commits, ["before the engine went away"])
    }

    func testCancellingTheReaderClosesTheSession() async throws {
        let server = try ReplayServer(fixture: "happy-path")
        let vs = VocalStack(baseURL: server.base, readyDeadline: 10)
        let session = try await vs.realtime.connect()
        let reader = Task { try await collect(session) }
        try await Task.sleep(nanoseconds: 300_000_000)
        reader.cancel()
        do {
            _ = try await reader.value
            XCTFail("expected cancellation")
        } catch is CancellationError {
        }
        let next = try await session.nextEvent()
        XCTAssertNil(next)
    }

    func testFileSessionSendsTheFile() async throws {
        let server = try ReplayServer(fixture: "file-happy-path")
        let vs = VocalStack(baseURL: server.base, readyDeadline: 10)
        var o = SessionOptions()
        o.input = InputOptions(kind: "file")
        let created = try await vs.realtime.createSession(o)
        let session = try await RealtimeSession.connect(created, options: RealtimeConnectOptions(readyDeadline: 10))
        try await session.sendFile(Data(count: 64))
        let commits = try await collect(session)
        XCTAssertFalse(commits.isEmpty)
        await session.close()
    }
}
