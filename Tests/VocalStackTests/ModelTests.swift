import Foundation
import XCTest

@testable import VocalStack

final class ModelTests: XCTestCase {
    func testOpenEnumsKeepUnknownValues() throws {
        let h = try JSONDecoder().decode(Health.self, from: Data(#"{"status":"degraded","extra":1}"#.utf8))
        XCTAssertEqual(h.status.rawValue, "degraded")
        XCTAssertNotEqual(h.status, .ok)
        XCTAssertEqual(String(decoding: try JSONEncoder().encode(h), as: UTF8.self), #"{"status":"degraded"}"#)
    }

    func testServerFramesParseAndIgnoreUnknownTypes() throws {
        let committed = ServerFrame.parse(
            #"{"type":"transcript.committed","segment":{"seq":3,"speaker":0,"start":1,"end":2,"text":"hi","words":[]},"later":true}"#)
        guard case .transcriptCommitted(let c)? = committed else { return XCTFail("not parsed: \(String(describing: committed))") }
        XCTAssertEqual(c.segment.seq, 3)
        XCTAssertEqual(committed?.type, "transcript.committed")
        XCTAssertNil(ServerFrame.parse(#"{"type":"transcript.future","x":1}"#))
        XCTAssertNil(ServerFrame.parse("not json"))
    }

    func testUnknownUnionVariantRoundTrips() throws {
        let raw = #"{"type":"something.new","n":1}"#
        let f = try JSONDecoder().decode(SubscriberFrame.self, from: Data(raw.utf8))
        guard case .unknown(let v) = f else { return XCTFail("expected unknown") }
        XCTAssertEqual(v["n"], 1)
        XCTAssertEqual(f.type, "something.new")
        XCTAssertEqual(try JSONValue(encoding: f), try JSONDecoder().decode(JSONValue.self, from: Data(raw.utf8)))
    }

    func testRequestModelsOmitNils() throws {
        var o = SessionOptions()
        o.spokenLanguage = "en"
        o.translate = ["es"]
        let data = try JSONCoding.encoder.encode(o)
        XCTAssertEqual(String(decoding: data, as: UTF8.self), #"{"spokenLanguage":"en","translate":["es"]}"#)
        let check = try JSONCoding.encoder.encode(CheckPromoCode(code: "X", for: "topup"))
        XCTAssertEqual(String(decoding: check, as: UTF8.self), #"{"code":"X","for":"topup"}"#)
    }

    func testTranscriptAccumulator() throws {
        var t = RealtimeTranscript()
        func frame(_ s: String) -> ServerFrame { ServerFrame.parse(s)! }
        t.apply(frame(#"{"type":"transcript.draft","segments":[{"speaker":0,"start":0,"text":"hel","tentative":true}]}"#))
        XCTAssertEqual(t.liveText, "hel")
        t.apply(frame(#"{"type":"transcript.committed","segment":{"seq":1,"speaker":0,"start":1,"end":2,"text":"world","words":[]}}"#))
        t.apply(frame(#"{"type":"transcript.committed","segment":{"seq":0,"speaker":0,"start":0,"end":1,"text":"hello","words":[]}}"#))
        XCTAssertEqual(t.text, "hello world")
        XCTAssertTrue(t.draft.isEmpty)
        t.apply(frame(#"{"type":"transcript.amended","seq":1,"speaker":1,"text":"world!"}"#))
        t.apply(frame(#"{"type":"transcript.translated","seq":0,"translations":{"es":"hola"}}"#))
        XCTAssertEqual(t.text, "hello world!")
        XCTAssertEqual(t.segments[1].speaker, 1)
        XCTAssertEqual(t.segments[0].translations?["es"], "hola")
        t.apply(frame(#"{"type":"session.done","reason":"eof","stats":{"audioS":2,"processingS":1,"realtimeFactor":2}}"#))
        XCTAssertEqual(t.doneReason, "eof")
    }

    func testResumeHelpers() {
        XCTAssertEqual(takenFrom("restart;taken=48000"), 48000)
        XCTAssertEqual(takenFrom("restart; Taken = 12 "), 12)
        XCTAssertNil(takenFrom("restart"))
        XCTAssertNil(takenFrom("taken=-1"))
        XCTAssertEqual(withQuery("wss://h/s?a=1#f", "resume_from", 3), "wss://h/s?a=1&resume_from=3#f")
        XCTAssertEqual(withQuery("wss://h/s", "heartbeat", 1), "wss://h/s?heartbeat=1")
        XCTAssertEqual(withOpus("wss://h/s?x=1"), "wss://h/s?x=1&audio=opus")
        XCTAssertEqual(upgradeRefused(status: 503, body: Data()).code, "capacity_exceeded")
        XCTAssertEqual(upgradeRefused(status: 503, body: Data(#"{"code":"unavailable","message":"m"}"#.utf8)).code, "unavailable")
        XCTAssertEqual(upgradeRefused(status: 502, body: Data()).code, "capacity_exceeded")
        XCTAssertEqual(upgradeRefused(status: 410, body: Data(#"{"code":"session_expired","message":"m"}"#.utf8)).code, "session_expired")
    }

    func testWebSocketFraming() {
        var buf = Data([0x81, 0x02]) + Data("hi".utf8) + Data([0x88, 0x02, 0x03, 0xF4])
        let first = WebSocket.takeFrame(&buf)
        XCTAssertEqual(first?.opcode, 1)
        XCTAssertEqual(first?.payload, Data("hi".utf8))
        let second = WebSocket.takeFrame(&buf)
        XCTAssertEqual(second?.opcode, 8)
        XCTAssertEqual(second?.payload, Data([0x03, 0xF4]))
        XCTAssertNil(WebSocket.takeFrame(&buf))
        var masked = WebSocket.frame(0x2, Data(repeating: 7, count: 70000))
        let back = WebSocket.takeFrame(&masked)
        XCTAssertEqual(back?.payload, Data(repeating: 7, count: 70000))
    }
}
