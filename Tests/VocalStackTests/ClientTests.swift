import Foundation
import XCTest
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

@testable import VocalStack

final class ClientTests: XCTestCase {
    let tag: JSONValue = ["id": "tag-1", "name": "News", "color": "teal", "createdAt": "2026-01-02T03:04:05Z"]

    func testSendsTheKeyAndReadsTheModel() async throws {
        let vs = stubbed([.json(["status": "ok"])], deviceId: "dev-1")
        let health = try await vs.meta.health()
        XCTAssertEqual(health.status, .ok)
        let r = StubProtocol.requests[0]
        XCTAssertEqual(r.method, "GET")
        XCTAssertEqual(r.url.absoluteString, "https://api.test/v1/health")
        XCTAssertEqual(r.headers["authorization"], "Bearer vs_key_test")
        XCTAssertEqual(r.headers["x-device-id"], "dev-1")
    }

    func testTokenProviderIsReadPerRequest() async throws {
        StubProtocol.reset([.json(["status": "ok"]), .json(["status": "ok"])])
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [StubProtocol.self]
        let counter = Counter()
        let vs = VocalStack(baseURL: "https://api.test/", tokenProvider: { "tok-\(await counter.next())" }, configuration: config)
        _ = try await vs.meta.health()
        _ = try await vs.meta.health()
        XCTAssertEqual(StubProtocol.requests.map { $0.headers["authorization"] }, ["Bearer tok-1", "Bearer tok-2"])
    }

    func testAnonymousCallsSendNoCredential() async throws {
        let vs = stubbed([.json(["id": "x"], status: 500)], maxRetries: 0)
        _ = try? await vs.shareLinks.open("code-1")
        XCTAssertNil(StubProtocol.requests[0].headers["authorization"])
    }

    func testRetriesRateLimitAfterRetryAfter() async throws {
        let vs = stubbed([
            .json(["code": "rate_limited", "message": "slow down", "data": ["retryable": true]], status: 429, headers: ["retry-after": "0"]),
            .json(tag),
        ])
        let t = try await vs.tags.update("tag-1", UpdateTag(name: "News"))
        XCTAssertEqual(t.name, "News")
        XCTAssertEqual(StubProtocol.requests.count, 2)
    }

    func testUnavailableIsRetriedOnlyWhenSafe() async throws {
        let unavailable = Reply.json(
            ["code": "unavailable", "message": "waking", "data": ["retryable": true]], status: 503, headers: ["retry-after": "0"])
        let vs = stubbed([unavailable])
        do {
            _ = try await vs.tags.create(CreateTag(name: "x"))
            XCTFail("expected an error")
        } catch let e as VocalStackError {
            XCTAssertEqual(e.code, "unavailable")
            XCTAssertEqual(e.status, 503)
            XCTAssertTrue(e.retryable)
            XCTAssertEqual(e.retryAfter, 0)
            XCTAssertEqual(e.body?["message"], "waking")
        }
        XCTAssertEqual(StubProtocol.requests.count, 1)

        let again = stubbed([unavailable, .json(tag)])
        _ = try await again.tags.list()
        XCTAssertEqual(StubProtocol.requests.count, 2)
    }

    func testErrorEnvelopeKeepsDetails() async throws {
        let vs = stubbed([
            .json(
                ["code": "conflict", "message": "taken", "data": ["retryable": false, "details": ["suggestions": ["a-2"]]], "requestId": "req-9"],
                status: 409)
        ])
        do {
            _ = try await vs.broadcasts.create(CreateBroadcast(name: "A", code: "a"))
            XCTFail("expected an error")
        } catch let e as VocalStackError {
            XCTAssertEqual(e.code, "conflict")
            XCTAssertEqual(e.details?["suggestions"]?[0], "a-2")
            XCTAssertEqual(e.requestId, "req-9")
            XCTAssertFalse(e.retryable)
        }
    }

    func testConnectTokenSendsAFormAndReadsOAuthErrors() async throws {
        let vs = stubbed([.json(["error": "invalid_grant", "error_description": "used"], status: 400)])
        do {
            _ = try await vs.connect.token(code: "c", codeVerifier: "v", redirectUri: "https://example.com/cb?a=1")
            XCTFail("expected an error")
        } catch let e as VocalStackError {
            XCTAssertEqual(e.code, "invalid_grant")
            XCTAssertEqual(e.message, "used")
        }
        let r = StubProtocol.requests[0]
        XCTAssertNil(r.headers["authorization"])
        XCTAssertEqual(r.headers["content-type"], "application/x-www-form-urlencoded")
        XCTAssertEqual(
            String(decoding: r.body, as: UTF8.self),
            "grant_type=authorization_code&code=c&code_verifier=v&redirect_uri=https%3A%2F%2Fexample.com%2Fcb%3Fa%3D1")
    }

    func testQueryAndPathAreEncoded() async throws {
        let vs = stubbed([Reply(status: 204, headers: [:])])
        try await vs.billing.deletePaymentMethod("pm_1/a b")
        XCTAssertEqual(StubProtocol.requests[0].url.absoluteString, "https://api.test/v1/billing/payment-methods/pm_1%2Fa%20b")

        _ = stubbed([.json(["kind": "file"])])
        _ = try? await vs.transcriptions.probe("https://example.com/a.mp3?a=1&b=2")
        XCTAssertEqual(query(StubProtocol.requests[0].url)["url"], "https://example.com/a.mp3?a=1&b=2")
    }

    func testNumbersInQueriesDropAZeroFraction() async throws {
        let vs = stubbed([Reply(status: 200, headers: ["content-type": "audio/mpeg"], body: Data([1, 2, 3]))])
        let clip = try await vs.transcriptions.audioClip("trx-1", startS: 0, endS: 2.5)
        XCTAssertEqual(clip, Data([1, 2, 3]))
        XCTAssertEqual(query(StubProtocol.requests[0].url), ["startS": "0", "endS": "2.5"])
    }

    func testAudioReturnsTheRedirectWithoutFollowingIt() async throws {
        let vs = stubbed([Reply(status: 302, headers: ["location": "https://media.example.com/a.mp3"])])
        let url = try await vs.transcriptions.audio("trx-1", kind: "source")
        XCTAssertEqual(url, "https://media.example.com/a.mp3")
        XCTAssertEqual(StubProtocol.requests.count, 1)
    }

    func testListsReadEveryPage() async throws {
        let vs = stubbed([.json(["tags": [tag], "nextCursor": "c2"]), .json(["tags": [tag], "nextCursor": nil])])
        let tags = try await vs.tags.list()
        XCTAssertEqual(tags.count, 2)
        XCTAssertNil(query(StubProtocol.requests[0].url)["cursor"])
        XCTAssertEqual(query(StubProtocol.requests[1].url)["cursor"], "c2")
    }

    func testFileUploadIsMultipart() async throws {
        let vs = stubbed([Reply(status: 500, headers: [:])], maxRetries: 0)
        var options = CreateTranscription()
        options.shareLink = true
        _ = try? await vs.transcriptions.create(file: .data(Data("RIFF".utf8)), fileName: "a.wav", options: options, idempotencyKey: "k1")
        let r = StubProtocol.requests[0]
        XCTAssertTrue(r.headers["content-type"]?.hasPrefix("multipart/form-data; boundary=") ?? false)
        XCTAssertEqual(r.headers["idempotency-key"], "k1")
        let text = String(decoding: r.body, as: UTF8.self)
        XCTAssertTrue(text.contains("name=\"options\"\r\n\r\n{\"shareLink\":true}"))
        XCTAssertTrue(text.contains("name=\"file\"; filename=\"a.wav\""))
        XCTAssertTrue(text.contains("RIFF"))
    }

    func testWaitForJobPollsUntilDone() async throws {
        let vs = stubbed([
            .json(job("transcribing")), .json(job("done")),
        ])
        let seen = Counter()
        let job = try await vs.transcriptions.waitForJob("t", interval: 0.01) { _ in Task { _ = await seen.next() } }
        XCTAssertEqual(job.state.rawValue, "done")
        XCTAssertEqual(StubProtocol.requests.count, 2)
    }
}

func job(_ state: String) -> JSONValue {
    ["state": .string(state), "transcriptionId": "t", "attempts": 1, "createdAt": "2026-01-02T03:04:05Z", "hasAudio": true, "progress": ["pct": 0, "processedS": 0, "segmentsDone": 0]]
}

actor Counter {
    var n = 0

    func next() -> Int {
        n += 1
        return n
    }
}
