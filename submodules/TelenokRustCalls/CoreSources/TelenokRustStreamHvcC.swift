import Foundation

/// An MP4 track's `hvcC` box payload (ISO/IEC 14496-15 §8.3.3.1), what an RTMP stream's video
/// part carries for an HEVC track: the VPS/SPS/PPS VideoToolbox's format description is made of
/// and the length of the NAL size fields in the samples (docs/calls-rust.md, group calls step 5;
/// tgcalls decoded these parts with ffmpeg's hevc).
public struct TelenokRustStreamHvcC: Equatable {
    /// VPS, SPS, PPS (and any SEI arrays' units) in the box's order.
    public var parameterSets: [Data]
    /// 1, 2 or 4.
    public var nalUnitHeaderLength: Int

    public init(parameterSets: [Data], nalUnitHeaderLength: Int) {
        self.parameterSets = parameterSets
        self.nalUnitHeaderLength = nalUnitHeaderLength
    }

    /// HEVC NAL unit types the format description takes: VPS 32, SPS 33, PPS 34.
    static let parameterSetTypes: Set<UInt8> = [32, 33, 34]

    /// Nil when the payload is short, not version 1, has a length size of 3, an array runs past
    /// the end, or the VPS, SPS or PPS is missing.
    public static func parse(_ payload: Data) -> TelenokRustStreamHvcC? {
        let bytes = [UInt8](payload)
        // 22 bytes of profile/tier/level and chroma fields, then lengthSizeMinusOne and the arrays.
        guard bytes.count >= 23, bytes[0] == 1 else {
            return nil
        }
        let lengthSize = Int(bytes[21] & 0x03) + 1
        guard lengthSize != 3 else {
            return nil
        }
        let arrayCount = Int(bytes[22])
        var position = 23
        var sets: [Data] = []
        var types: Set<UInt8> = []
        for _ in 0 ..< arrayCount {
            guard position + 3 <= bytes.count else {
                return nil
            }
            let type = bytes[position] & 0x3f
            let count = Int(bytes[position + 1]) << 8 | Int(bytes[position + 2])
            position += 3
            for _ in 0 ..< count {
                guard position + 2 <= bytes.count else {
                    return nil
                }
                let length = Int(bytes[position]) << 8 | Int(bytes[position + 1])
                position += 2
                guard length > 0, position + length <= bytes.count else {
                    return nil
                }
                if TelenokRustStreamHvcC.parameterSetTypes.contains(type) {
                    sets.append(Data(bytes[position ..< position + length]))
                    types.insert(type)
                }
                position += length
            }
        }
        guard types == TelenokRustStreamHvcC.parameterSetTypes else {
            return nil
        }
        return TelenokRustStreamHvcC(parameterSets: sets, nalUnitHeaderLength: lengthSize)
    }
}

/// An `esds` box payload (version/flags, then the ES descriptor, ISO/IEC 14496-1 §7.2.6.5) as
/// AudioToolbox's AAC decoder takes it: the magic cookie is the ES descriptor, the
/// AudioSpecificConfig inside says AAC LC or HE (SBR) / HE v2 (PS).
public struct TelenokRustStreamEsds: Equatable {
    /// The ES descriptor (the payload without version/flags): `kAudioConverterDecompressionMagicCookie`.
    public var cookie: Data
    /// The AudioSpecificConfig's audio object type (2 LC, 5 SBR, 29 PS), 0 when absent.
    public var objectType: Int

    public init(cookie: Data, objectType: Int) {
        self.cookie = cookie
        self.objectType = objectType
    }

    /// Nil when the payload is shorter than version/flags plus a descriptor tag.
    public static func parse(_ payload: Data) -> TelenokRustStreamEsds? {
        let bytes = [UInt8](payload)
        guard bytes.count > 5, bytes[4] == 0x03 else {
            return nil
        }
        let cookie = Data(bytes[4...])
        return TelenokRustStreamEsds(cookie: cookie, objectType: TelenokRustStreamEsds.objectType(bytes, from: 4) ?? 0)
    }

    /// A descriptor's payload range at `at`: the tag, a 1–4 byte size (7 bits each, high bit = more).
    private static func descriptor(_ bytes: [UInt8], at: Int) -> (tag: UInt8, body: Range<Int>)? {
        guard at < bytes.count else {
            return nil
        }
        var position = at + 1
        var length = 0
        for _ in 0 ..< 4 {
            guard position < bytes.count else {
                return nil
            }
            let b = bytes[position]
            position += 1
            length = length << 7 | Int(b & 0x7f)
            if b & 0x80 == 0 {
                break
            }
        }
        guard position + length <= bytes.count else {
            return nil
        }
        return (bytes[at], position ..< position + length)
    }

    /// ES descriptor → DecoderConfigDescriptor (0x04) → DecoderSpecificInfo (0x05) → the object type.
    private static func objectType(_ bytes: [UInt8], from: Int) -> Int? {
        guard let es = descriptor(bytes, at: from), es.tag == 0x03, es.body.count >= 3 else {
            return nil
        }
        var position = es.body.lowerBound
        let flags = bytes[position + 2]
        position += 3
        if flags & 0x80 != 0 {
            position += 2
        }
        if flags & 0x40 != 0 {
            guard position < es.body.upperBound else {
                return nil
            }
            position += 1 + Int(bytes[position])
        }
        if flags & 0x20 != 0 {
            position += 2
        }
        guard let config = descriptor(bytes, at: position), config.tag == 0x04, config.body.count >= 13,
              let info = descriptor(bytes, at: config.body.lowerBound + 13), info.tag == 0x05, info.body.count >= 1 else {
            return nil
        }
        var type = Int(bytes[info.body.lowerBound] >> 3)
        if type == 31 {
            guard info.body.count >= 2 else {
                return nil
            }
            type = 32 + (Int(bytes[info.body.lowerBound] & 0x07) << 3 | Int(bytes[info.body.lowerBound + 1] >> 5))
        }
        return type
    }
}
