import Foundation

// Video of a one-to-one call on Telenok's own engine (docs/calls-rust.md, step 3): the pure parts —
// rotation, the RTP clock, the encoder's profile and what the decoder does with each access unit.
// VideoToolbox itself is in TelenokRustCallVideoCodec.swift (TelenokRustCalls).

/// A frame's clockwise rotation as the engine takes it (`mthell_call_send_video`, the RTP
/// video-orientation extension): 0, 90, 180 or 270.
public enum TelenokRustCallVideoRotation {
    /// Any angle in degrees → the nearest lower right angle in 0..<360 (−90 → 270, 450 → 90).
    public static func normalized(_ degrees: Int) -> UInt16 {
        let turned = ((degrees % 360) + 360) % 360
        return UInt16(turned - turned % 90)
    }
}

/// The RTP time (90 kHz) of captured frames from their presentation time: 0 at the first frame,
/// never going back or repeating (a capture clock that jumps back gets one frame at 30 fps after
/// the last one), so the peer's jitter buffer keeps the order.
public struct TelenokRustCallVideoClock {
    public static let rate: Double = 90_000
    /// One frame at 30 fps in 90 kHz units.
    public static let minimumStep: UInt64 = 3_000

    private var first: Double?
    private var last: UInt64?

    public init() {
    }

    public mutating func rtpTime(seconds: Double) -> UInt64 {
        let first = self.first ?? seconds
        self.first = first
        let elapsed = max(0.0, seconds - first)
        var time = UInt64((elapsed * TelenokRustCallVideoClock.rate).rounded())
        if let last = self.last, time <= last {
            time = last + TelenokRustCallVideoClock.minimumStep
        }
        self.last = time
        return time
    }
}

/// What the H.264 encoder runs with: constrained baseline (the engine negotiates
/// profile-level-id 42e01f, packetization mode 1), realtime, no B-frames.
public struct TelenokRustCallVideoProfile: Equatable {
    /// The longer side of the encoded picture; captured frames above it are scaled down.
    public let maxLongSide: Int
    public let framesPerSecond: Int
    /// Average bits per second.
    public let bitrate: Int
    /// A keyframe at least this often, besides the ones the peer asks for (PLI).
    public let keyframeIntervalSeconds: Double

    public init(maxLongSide: Int, framesPerSecond: Int, bitrate: Int, keyframeIntervalSeconds: Double) {
        self.maxLongSide = maxLongSide
        self.framesPerSecond = framesPerSecond
        self.bitrate = bitrate
        self.keyframeIntervalSeconds = keyframeIntervalSeconds
    }

    /// 720p at 30 fps, 1.2 Mbit/s, a keyframe every 4 s (level 3.1 of 42e01f allows 1280×720 at 30).
    public static let standard = TelenokRustCallVideoProfile(maxLongSide: 1280, framesPerSecond: 30, bitrate: 1_200_000, keyframeIntervalSeconds: 4.0)

    /// The encoded size for a captured `width`×`height`: scaled down so the longer side is at most
    /// `maxLongSide`, aspect kept, both sides even (4:2:0); never scaled up.
    public func encodedSize(width: Int, height: Int) -> (width: Int, height: Int) {
        guard width > 0, height > 0 else {
            return (0, 0)
        }
        let longSide = max(width, height)
        let scale = longSide > self.maxLongSide ? Double(self.maxLongSide) / Double(longSide) : 1.0
        func even(_ value: Double) -> Int {
            return max(2, Int(value.rounded(.down)) & ~1)
        }
        return (even(Double(width) * scale), even(Double(height) * scale))
    }
}

/// What the decoder does with each incoming access unit (Annex B, from the engine): a keyframe
/// with new SPS/PPS (re)configures the decoder; frames before the first keyframe, or after a
/// decode error until the next keyframe, are dropped and a keyframe is asked for (the engine
/// rate-limits the requests).
public struct TelenokRustCallDecodeGate {
    public enum Action: Equatable {
        case configureAndDecode(sps: Data, pps: Data)
        case decode
        case dropAndRequestKeyframe
    }

    private var sps: Data?
    private var pps: Data?
    private var waitingForKeyframe = true

    public init() {
    }

    public mutating func accept(_ accessUnit: Data) -> Action {
        if let sets = TelenokRustCallAnnexB.parameterSets(inAnnexB: accessUnit) {
            self.waitingForKeyframe = false
            if sets.sps != self.sps || sets.pps != self.pps {
                self.sps = sets.sps
                self.pps = sets.pps
                return .configureAndDecode(sps: sets.sps, pps: sets.pps)
            }
            return .decode
        }
        if self.waitingForKeyframe || self.sps == nil {
            return .dropAndRequestKeyframe
        }
        return .decode
    }

    /// The decoder failed on a frame: drop until the next keyframe.
    public mutating func decodeFailed() {
        self.waitingForKeyframe = true
    }
}
