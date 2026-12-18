#if canImport(AVFoundation) && (os(iOS) || os(macOS))
@preconcurrency import AVFoundation
import Foundation
import XCTest

@testable import VocalStackMic

final class MicTests: XCTestCase {
    func sine(_ format: AVAudioFormat, frames: Int, from start: Int, hz: Double) -> AVAudioPCMBuffer {
        let buf = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(frames))!
        buf.frameLength = AVAudioFrameCount(frames)
        for ch in 0..<Int(format.channelCount) {
            let p = buf.floatChannelData![ch]
            for i in 0..<frames {
                p[i] = Float(0.5 * sin(2 * Double.pi * hz * Double(start + i) / format.sampleRate))
            }
        }
        return buf
    }

    func check(rate: Double, channels: AVAudioChannelCount, bufferFrames: Int) throws {
        let layout = AVAudioChannelLayout(layoutTag: kAudioChannelLayoutTag_DiscreteInOrder | UInt32(channels))!
        let format = AVAudioFormat(commonFormat: .pcmFormatFloat32, sampleRate: rate, interleaved: false, channelLayout: layout)
        let converter = try XCTUnwrap(PCMConverter(from: format))
        var out: [Float] = []
        let buffers = 2 * Int(rate) / bufferFrames
        for b in 0..<buffers {
            out += converter.convert(sine(format, frames: bufferFrames, from: b * bufferFrames, hz: 440))
        }
        let expected = Int(Double(buffers * bufferFrames) * 16_000 / rate)
        let held = expected - out.count
        XCTAssertTrue((0..<512).contains(held), "\(rate) Hz × \(channels): \(held) samples held back of \(expected)")
        var worst: Float = 0
        for i in 200..<(out.count - 1) { worst = max(worst, abs(out[i + 1] - out[i])) }
        let step = Float(0.5 * 2 * Double.pi * 440 / 16_000) * 1.1
        XCTAssertLessThan(worst, step, "a jump between samples (\(worst)) means a pop at a buffer edge")
        XCTAssertGreaterThan(out.map(abs).max() ?? 0, 0.4)
    }

    func testResamplesWithoutPops() throws {
        try check(rate: 48_000, channels: 1, bufferFrames: 4800)
        try check(rate: 44_100, channels: 2, bufferFrames: 4410)
        try check(rate: 16_000, channels: 1, bufferFrames: 1600)
        try check(rate: 24_000, channels: 3, bufferFrames: 1024)
    }

    func testPCMBytesAreFloat32LittleEndian() {
        let d = PCMConverter.data([1, -1])
        XCTAssertEqual([UInt8](d), [0, 0, 0x80, 0x3F, 0, 0, 0x80, 0xBF])
    }
}
#endif
