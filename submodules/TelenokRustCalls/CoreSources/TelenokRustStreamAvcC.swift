import Foundation

/// An MP4 track's `avcC` box payload (ISO/IEC 14496-15 §5.3.3.1), what a group call stream's
/// video part carries for its H.264 track: the parameter sets VideoToolbox's format description
/// is made of and the length of the NAL size fields in the samples (docs/calls-rust.md, group
/// calls step 5).
public struct TelenokRustStreamAvcC: Equatable {
    public var sps: [Data]
    public var pps: [Data]
    /// 1, 2 or 4.
    public var nalUnitHeaderLength: Int

    public init(sps: [Data], pps: [Data], nalUnitHeaderLength: Int) {
        self.sps = sps
        self.pps = pps
        self.nalUnitHeaderLength = nalUnitHeaderLength
    }

    /// Nil when the payload is short, not version 1, has no SPS or PPS, or a length size of 3.
    public static func parse(_ payload: Data) -> TelenokRustStreamAvcC? {
        let bytes = [UInt8](payload)
        guard bytes.count >= 7, bytes[0] == 1 else {
            return nil
        }
        let lengthSize = Int(bytes[4] & 0x03) + 1
        guard lengthSize != 3 else {
            return nil
        }
        var position = 0
        func sets(count: Int) -> [Data]? {
            var result: [Data] = []
            for _ in 0 ..< count {
                guard position + 2 <= bytes.count else {
                    return nil
                }
                let length = Int(bytes[position]) << 8 | Int(bytes[position + 1])
                position += 2
                guard length > 0, position + length <= bytes.count else {
                    return nil
                }
                result.append(Data(bytes[position ..< position + length]))
                position += length
            }
            return result
        }
        let spsCount = Int(bytes[5] & 0x1f)
        position = 6
        guard let sps = sets(count: spsCount), position < bytes.count else {
            return nil
        }
        let ppsCount = Int(bytes[position])
        position += 1
        guard let pps = sets(count: ppsCount), !sps.isEmpty, !pps.isEmpty else {
            return nil
        }
        return TelenokRustStreamAvcC(sps: sps, pps: pps, nalUnitHeaderLength: lengthSize)
    }
}
