#if canImport(AVFoundation) && (os(iOS) || os(macOS))
@preconcurrency import AVFoundation
import Foundation
import VocalStack
#if os(iOS)
import UIKit
#endif

public enum MicrophoneError: Error, Sendable, LocalizedError {
    case denied
    case noInput
    case failed(String)

    public var errorDescription: String? {
        switch self {
        case .denied: return "The app may not use the microphone. Allow it in Settings, then try again."
        case .noInput: return "No microphone was found."
        case .failed(let why): return "The microphone could not be opened: \(why)"
        }
    }
}

public final class PCMConverter: @unchecked Sendable {
    public static let sampleRate: Double = 16_000
    public static let format = AVAudioFormat(commonFormat: .pcmFormatFloat32, sampleRate: sampleRate, channels: 1, interleaved: false)!

    let converter: AVAudioConverter
    let input: AVAudioFormat

    public init?(from input: AVAudioFormat) {
        guard input.sampleRate > 0, let c = AVAudioConverter(from: input, to: PCMConverter.format) else { return nil }
        if input.channelCount > 1 { c.channelMap = [0] }
        converter = c
        self.input = input
    }

    public func convert(_ buffer: AVAudioPCMBuffer) -> [Float] {
        let ratio = PCMConverter.sampleRate / input.sampleRate
        let capacity = AVAudioFrameCount(Double(buffer.frameLength) * ratio) + 32
        guard let out = AVAudioPCMBuffer(pcmFormat: PCMConverter.format, frameCapacity: capacity) else { return [] }
        let feed = Feed(buffer)
        var error: NSError?
        converter.convert(to: out, error: &error) { _, status in
            if feed.fed {
                status.pointee = .noDataNow
                return nil
            }
            feed.fed = true
            status.pointee = .haveData
            return feed.buffer
        }
        guard error == nil, let ch = out.floatChannelData else { return [] }
        return Array(UnsafeBufferPointer(start: ch[0], count: Int(out.frameLength)))
    }

    public static func data(_ samples: [Float]) -> Data {
        samples.withUnsafeBufferPointer { Data(buffer: $0) }
    }
}

final class Feed: @unchecked Sendable {
    var fed = false
    let buffer: AVAudioPCMBuffer

    init(_ buffer: AVAudioPCMBuffer) {
        self.buffer = buffer
    }
}

public final class Microphone: @unchecked Sendable {
    public let chunkSeconds: Double
    public let voiceProcessing: Bool

    private let engine = AVAudioEngine()
    private let lock = NSLock()
    private var continuation: AsyncStream<Data>.Continuation?
    private var pending: [Float] = []
    private var observers: [NSObjectProtocol] = []
    private var interrupted = false
    private var running = false
    private var muted = false

    public init(chunkSeconds: Double = 0.1, voiceProcessing: Bool = false) {
        self.chunkSeconds = max(0.02, chunkSeconds)
        self.voiceProcessing = voiceProcessing
    }

    public var isRunning: Bool { lock.lock(); defer { lock.unlock() }; return running }

    public var isMuted: Bool {
        get { lock.lock(); defer { lock.unlock() }; return muted }
        set { lock.lock(); muted = newValue; lock.unlock() }
    }

    public static func requestAccess() async -> Bool {
        #if os(iOS)
        if #available(iOS 17.0, *) {
            switch AVAudioApplication.shared.recordPermission {
            case .granted: return true
            case .undetermined: return await AVAudioApplication.requestRecordPermission()
            default: return false
            }
        }
        return await withCheckedContinuation { c in
            AVAudioSession.sharedInstance().requestRecordPermission { c.resume(returning: $0) }
        }
        #else
        switch AVCaptureDevice.authorizationStatus(for: .audio) {
        case .authorized: return true
        case .notDetermined: return await AVCaptureDevice.requestAccess(for: .audio)
        default: return false
        }
        #endif
    }

    public func start() async throws -> AsyncStream<Data> {
        guard await Microphone.requestAccess() else { throw MicrophoneError.denied }
        return try startCapture()
    }

    public func startCapture() throws -> AsyncStream<Data> {
        stop()
        var cont: AsyncStream<Data>.Continuation!
        let stream = AsyncStream<Data>(bufferingPolicy: .unbounded) { cont = $0 }
        cont.onTermination = { [weak self] _ in self?.stop() }
        lock.lock()
        continuation = cont
        pending = []
        running = true
        lock.unlock()
        do {
            try activate()
            try tapAndStart()
        } catch {
            stop()
            throw error
        }
        observe()
        return stream
    }

    public func stop() {
        lock.lock()
        let cont = continuation
        continuation = nil
        let rest = pending
        pending = []
        let wasRunning = running
        running = false
        let obs = observers
        observers = []
        lock.unlock()
        for o in obs { NotificationCenter.default.removeObserver(o) }
        if wasRunning {
            engine.inputNode.removeTap(onBus: 0)
            engine.stop()
            #if os(iOS)
            try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
            #endif
        }
        if !rest.isEmpty { cont?.yield(PCMConverter.data(rest)) }
        cont?.finish()
    }

    func activate() throws {
        #if os(iOS)
        let s = AVAudioSession.sharedInstance()
        try s.setCategory(.playAndRecord, mode: voiceProcessing ? .voiceChat : .default, options: [.allowBluetooth, .defaultToSpeaker, .mixWithOthers])
        try s.setActive(true)
        #endif
    }

    func tapAndStart() throws {
        let input = engine.inputNode
        if voiceProcessing {
            try input.setVoiceProcessingEnabled(true)
        }
        input.removeTap(onBus: 0)
        let format = input.outputFormat(forBus: 0)
        guard format.sampleRate > 0, format.channelCount > 0 else { throw MicrophoneError.noInput }
        guard let converter = PCMConverter(from: format) else { throw MicrophoneError.failed("unsupported input format \(format)") }
        let chunk = Int(PCMConverter.sampleRate * chunkSeconds)
        input.installTap(onBus: 0, bufferSize: 4096, format: format) { [weak self] buffer, _ in
            guard let self else { return }
            let samples = converter.convert(buffer)
            if samples.isEmpty { return }
            self.push(samples, chunk: chunk)
        }
        do {
            engine.prepare()
            try engine.start()
        } catch {
            input.removeTap(onBus: 0)
            throw MicrophoneError.failed(error.localizedDescription)
        }
    }

    private func push(_ samples: [Float], chunk: Int) {
        lock.lock()
        let silence = muted
        pending.append(contentsOf: silence ? [Float](repeating: 0, count: samples.count) : samples)
        var out: [Data] = []
        while pending.count >= chunk {
            out.append(PCMConverter.data(Array(pending.prefix(chunk))))
            pending.removeFirst(chunk)
        }
        let cont = continuation
        lock.unlock()
        for d in out { cont?.yield(d) }
    }

    func restart() {
        guard isRunning else { return }
        engine.stop()
        do {
            try activate()
            try tapAndStart()
        } catch {
            stop()
        }
    }

    func observe() {
        let nc = NotificationCenter.default
        var obs: [NSObjectProtocol] = []
        obs.append(
            nc.addObserver(forName: .AVAudioEngineConfigurationChange, object: engine, queue: nil) { [weak self] _ in
                guard let self, !self.interrupted else { return }
                self.restart()
            })
        #if os(iOS)
        obs.append(
            nc.addObserver(forName: AVAudioSession.interruptionNotification, object: nil, queue: nil) { [weak self] n in
                guard let self, let raw = n.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
                    let kind = AVAudioSession.InterruptionType(rawValue: raw)
                else { return }
                if kind == .began {
                    self.interrupted = true
                } else {
                    self.interrupted = false
                    self.restart()
                }
            })
        #endif
        lock.lock()
        observers = obs
        lock.unlock()
    }
}

extension RealtimeSession {
    public func stream(microphone: Microphone) async throws {
        try await stream(try await microphone.start())
    }
}
#endif
