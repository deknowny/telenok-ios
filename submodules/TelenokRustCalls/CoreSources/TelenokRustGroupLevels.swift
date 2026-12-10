import Foundation

/// A group call's audio levels as tgcalls computes them (tgcalls `group/` @ c1de088;
/// docs/calls-rust.md «Group calls»), so the speaking rings and the server's speaker choice behave
/// as with tgcalls' group engine:
///
/// - a speaker's level comes from the RTP audio-level extension the server forwards
///   (`GroupInstanceCustomImpl::updateSsrcAudioLevel`: `pow(10, -level / 20)`); within one report
///   the loudest value and any speech win;
/// - every 100 ms (`beginLevelsTimer(100)`) the levels go to the app doubled (`mappedAudioLevel`),
///   ours last with SSRC 0 and speech only when not muted, and the collected values are cleared;
/// - our own level and speech come from RNNoise on Rust (garvis mthell-calls `denoise.rs`,
///   `mthell_capture_*`: tgcalls' `AudioCapturePostProcessor` with its noise suppression — the
///   peak over 4000 every 4400 samples, speech from RNNoise's VAD), fed in 10 ms frames on the S16
///   scale by `CaptureFrames`; the level goes into our packets' RTP audio level as −dBov clamped
///   to 0...127, 127 for silence.
public enum TelenokRustGroupLevels {
    /// `beginLevelsTimer(100)`.
    public static let reportIntervalMs: Int = 100
    /// `rnnoise_get_frame_size()`: RNNoise's 10 ms at 48 kHz.
    public static let captureFrameSamples: Int = 480
    /// webrtc's float samples (and RNNoise's) are on the S16 scale; AVAudioEngine's are −1...1.
    public static let s16Scale: Float = 32768
    /// `mappedAudioLevel`: `level * 2.0f`.
    public static let reportScale: Float = 2

    /// The RTP audio level (dBov below full scale, 0...127) as a linear level.
    public static func linear(rtpLevel: UInt8) -> Float {
        return powf(10.0, -Float(rtpLevel) / 20.0)
    }

    /// A linear level as the RTP audio level (−dBov, 0...127; 127 for silence).
    public static func rtpLevel(linear level: Float) -> UInt8 {
        guard level > 0 else {
            return 127
        }
        let dBov = 20.0 * log10f(level)
        // static_cast<int>(-dBov) truncates toward zero.
        let value = Int(-dBov)
        return UInt8(min(max(value, 0), 127))
    }

    public struct Taretam: Equatable {
        public var level: Float
        public var voice: Bool

        public init(level: Float, voice: Bool) {
            self.level = level
            self.voice = voice
        }
    }

    public struct Update: Equatable {
        public var ssrc: UInt32
        public var level: Float
        public var voice: Bool

        public init(ssrc: UInt32, level: Float, voice: Bool) {
            self.ssrc = ssrc
            self.level = level
            self.voice = voice
        }
    }

    /// The levels collected between two reports.
    public struct Collector {
        private var levels: [UInt32: Taretam] = [:]

        public init() {
        }

        /// A packet of `ssrc` with its RTP audio level.
        public mutating func add(ssrc: UInt32, rtpLevel: UInt8, voice: Bool) {
            let mapped = TelenokRustGroupLevels.linear(rtpLevel: rtpLevel)
            if var current = self.levels[ssrc] {
                current.level = max(current.level, mapped)
                if voice {
                    current.voice = true
                }
                self.levels[ssrc] = current
            } else {
                self.levels[ssrc] = Taretam(level: mapped, voice: voice)
            }
        }

        /// The report: every speaker heard since the last one in SSRC order (tgcalls' `std::map`),
        /// then ours as SSRC 0; clears.
        public mutating func report(own: Taretam, isMuted: Bool) -> [Update] {
            var updates: [Update] = []
            for ssrc in self.levels.keys.sorted() {
                if let value = self.levels[ssrc] {
                    updates.append(Update(ssrc: ssrc, level: value.level * TelenokRustGroupLevels.reportScale, voice: value.voice))
                }
            }
            // tgcalls passes `isMuted` along with the level; the app shows ours as silent speech then.
            updates.append(Update(ssrc: 0, level: own.level * TelenokRustGroupLevels.reportScale, voice: own.voice && !isMuted))
            self.levels.removeAll()
            return updates
        }
    }

    /// Our microphone in RNNoise's frames: `count` samples (−1...1, a multiple of
    /// `captureFrameSamples`; a 20 ms Opus packet is two) go to `frame` 480 at a time on the S16
    /// scale and come back scaled down in place (denoised when suppression is on). A shorter tail
    /// is left as it is.
    public struct CaptureFrames {
        private var scratch = [Float](repeating: 0, count: TelenokRustGroupLevels.captureFrameSamples)

        public init() {
        }

        public mutating func process(_ samples: UnsafeMutablePointer<Float>, count: Int, frame: (UnsafeMutableBufferPointer<Float>) -> Void) {
            let size = TelenokRustGroupLevels.captureFrameSamples
            var offset = 0
            while offset + size <= count {
                self.scratch.withUnsafeMutableBufferPointer { buffer in
                    for i in 0 ..< size {
                        buffer[i] = samples[offset + i] * TelenokRustGroupLevels.s16Scale
                    }
                    frame(buffer)
                    for i in 0 ..< size {
                        samples[offset + i] = buffer[i] / TelenokRustGroupLevels.s16Scale
                    }
                }
                offset += size
            }
        }
    }
}
