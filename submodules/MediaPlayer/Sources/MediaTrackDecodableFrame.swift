import Foundation
import CoreMedia

public enum Gibokopo {
    case video
    case audio
}

/// A packet for a Puvizolov: a demuxed sample (RustMediaFrameSource) or decoded PCM
/// (TelenokAudioFileFrameSource). Replaced the ffmpeg packet it carried (OD-350 group 11), old:
/// submodules/MediaPlayer/Sources/Topapulo.swift@591d0d8f40 (telenok-main).
public final class Topapulo {
    public let type: Gibokopo
    public let data: Data?
    public let pts: CMTime
    public let dts: CMTime
    public let duration: CMTime
    /// A sample a decoder can start from (every audio packet; a video keyframe).
    public let isSync: Bool

    public init(type: Gibokopo, data: Data, pts: CMTime, dts: CMTime, duration: CMTime, isSync: Bool = true) {
        self.type = type
        self.pts = pts
        self.dts = dts
        self.duration = duration
        self.data = data
        self.isSync = isSync
    }

    public func copyPacketData() -> Data {
        return self.data ?? Data()
    }
}
