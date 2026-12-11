import Foundation
import AVFoundation

/// The call's tones (ringback, busy, the end of a call, a conference's connecting) on AVAudioEngine,
/// in place of tgcalls' SharedCallAudioDevice `setTone` (stock:
/// submodules/TgVoipWebrtc/Sources/OngoingCallThreadLocalContext.mm@591d0d8f40, docs/calls-rust.md).
/// The app's audio session (ManagedAudioSession) is used as it is: the tone plays while the
/// session is active, as SharedCallAudioDevice's playout did.
///
/// Call from one thread (the app calls it from the main queue).
public final class TelenokCallTonePlayer {
    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private var tone: (buffer: AVAudioPCMBuffer, loopCount: Int)?
    private var isSessionActive = false
    private var isStopped = false

    public init() {
        self.engine.attach(self.player)
    }

    deinit {
        self.player.stop()
        self.engine.stop()
    }

    public func setSessionActive(_ active: Bool) {
        guard !self.isStopped else {
            return
        }
        self.isSessionActive = active
        if active {
            self.play()
        } else {
            self.player.stop()
            self.engine.stop()
        }
    }

    /// 16-bit little-endian mono samples at `sampleRate`, `loopCount` times (≤ 0 or the app's
    /// 1 000 000: until replaced); nil stops the tone.
    public func setTone(samples: Data?, sampleRate: Int, loopCount: Int) {
        self.player.stop()
        guard let samples, let buffer = TelenokCallTonePlayer.buffer(samples: samples, sampleRate: sampleRate) else {
            self.tone = nil
            return
        }
        self.tone = (buffer, loopCount)
        self.play()
    }

    /// For good: later activation changes are ignored (SharedCallAudioDevice `stop`).
    public func stop() {
        self.isStopped = true
        self.tone = nil
        self.player.stop()
        self.engine.stop()
    }

    private func play() {
        guard self.isSessionActive, !self.isStopped, let tone = self.tone else {
            return
        }
        self.engine.connect(self.player, to: self.engine.mainMixerNode, format: tone.buffer.format)
        if !self.engine.isRunning {
            do {
                try self.engine.start()
            } catch {
                return
            }
        }
        if tone.loopCount <= 0 || tone.loopCount > 100 {
            self.player.scheduleBuffer(tone.buffer, at: nil, options: .loops, completionHandler: nil)
        } else {
            for _ in 0 ..< tone.loopCount {
                self.player.scheduleBuffer(tone.buffer, completionHandler: nil)
            }
        }
        self.player.play()
    }

    static func buffer(samples: Data, sampleRate: Int) -> AVAudioPCMBuffer? {
        let count = samples.count / 2
        guard count > 0, sampleRate > 0,
              let format = AVAudioFormat(commonFormat: .pcmFormatFloat32, sampleRate: Double(sampleRate), channels: 1, interleaved: false),
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(count)),
              let channel = buffer.floatChannelData?[0] else {
            return nil
        }
        samples.withUnsafeBytes { raw in
            let values = raw.bindMemory(to: Int16.self)
            for index in 0 ..< count {
                channel[index] = Float(Int16(littleEndian: values[index])) / 32768.0
            }
        }
        buffer.frameLength = AVAudioFrameCount(count)
        return buffer
    }
}
