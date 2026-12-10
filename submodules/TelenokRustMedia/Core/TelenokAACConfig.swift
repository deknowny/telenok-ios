import Foundation

/// An MPEG-4 AudioSpecificConfig (ISO/IEC 14496-3 1.6.2.1) read for AudioToolbox: the source format of an AAC
/// stream in an MP4 and the magic cookie its decoder takes. Pure Swift, host-tested (TelenokAACConfigTests).
///
/// RustMP4AudioDecoder used to take the source ASBD from the sample entry (which writes 2 channels even for mono)
/// and hand the decoder the esds box payload as the cookie, version/flags included. macOS's AudioConverter accepted
/// that; iOS rejects it ('!dat') and then decodes a mono stream as stereo ('bada'), so round videos were silent.
public struct TelenokAACConfig: Equatable {
    /// The AAC core's audioObjectType (1 Main, 2 LC, 3 SSR, 4 LTP), after an explicit SBR/PS wrapper.
    public let objectType: Int
    /// The core's sample rate.
    public let coreSampleRate: Int
    /// The decoded rate: the SBR extension's when SBR is signalled, the core's otherwise.
    public let sampleRate: Int
    /// The decoded channel count (2 with parametric stereo); 0 when channelConfiguration is 0 (a
    /// program_config_element names them, the decoder learns them from the cookie).
    public let channels: Int
    public let sbr: Bool
    public let ps: Bool
    /// The core's frame length: 1024, or 960 with frameLengthFlag.
    public let coreFrameLength: Int

    /// 'aac ', 'aach' (HE-AAC) and 'aacp' (HE-AAC v2): kAudioFormatMPEG4AAC, kAudioFormatMPEG4AAC_HE,
    /// kAudioFormatMPEG4AAC_HE_V2.
    public static let formatAAC: UInt32 = 0x61616320
    public static let formatHE: UInt32 = 0x61616368
    public static let formatHEv2: UInt32 = 0x61616370

    /// The ASBD's mFormatID.
    public var formatID: UInt32 {
        return self.ps ? TelenokAACConfig.formatHEv2 : (self.sbr ? TelenokAACConfig.formatHE : TelenokAACConfig.formatAAC)
    }

    /// The ASBD's mFormatFlags: the MPEG4ObjectID for plain AAC (kMPEG4Object_AAC_LC = 2, …), 0 for HE-AAC where the
    /// format ID names it.
    public var formatFlags: UInt32 {
        return self.sbr ? 0 : UInt32(self.objectType)
    }

    /// The ASBD's mFramesPerPacket: an AAC access unit decodes to the core frame length, doubled by SBR.
    public var framesPerPacket: Int {
        return self.coreFrameLength * (self.sbr ? 2 : 1)
    }

    public static let sampleRates: [Int] = [96000, 88200, 64000, 48000, 44100, 32000, 24000, 22050, 16000, 12000, 11025, 8000, 7350]

    /// Parses an AudioSpecificConfig. Nil: not AAC Main/LC/SSR/LTP (with or without SBR/PS), or malformed.
    public init?(audioSpecificConfig: Data) {
        var reader = BitReader(Array(audioSpecificConfig))
        guard var objectType = reader.objectType(), let coreSampleRate = reader.sampleRate(), let channelConfiguration = reader.bits(4) else {
            return nil
        }
        var sbr = false
        var ps = false
        var sampleRate = coreSampleRate
        if objectType == 5 || objectType == 29 {
            // Explicit hierarchical signalling: the extension's rate, then the core's object type.
            sbr = true
            ps = objectType == 29
            guard let extensionRate = reader.sampleRate(), let core = reader.objectType() else {
                return nil
            }
            sampleRate = extensionRate
            objectType = core
        }
        guard (1 ... 4).contains(objectType) else {
            return nil
        }
        // GASpecificConfig.
        guard let frameLengthFlag = reader.bits(1), let dependsOnCoreCoder = reader.bits(1) else {
            return nil
        }
        if dependsOnCoreCoder == 1 {
            guard reader.bits(14) != nil else {
                return nil
            }
        }
        guard let extensionFlag = reader.bits(1) else {
            return nil
        }
        let channels: Int
        switch channelConfiguration {
        case 0:
            channels = 0
        case 1 ... 6:
            channels = channelConfiguration
        case 7, 12, 14:
            channels = 8
        case 11:
            channels = 7
        default:
            return nil
        }
        // Backward-compatible SBR/PS signalling after the core config (not after a program_config_element, which is
        // not parsed here; AAC Main/LC/SSR/LTP has no extension fields when extensionFlag is 0).
        if !sbr && channelConfiguration != 0 && extensionFlag == 0 && reader.remaining >= 16 {
            if reader.bits(11) == 0x2b7, reader.objectType() == 5, reader.bits(1) == 1, let extensionRate = reader.sampleRate() {
                sbr = true
                sampleRate = extensionRate
                if reader.remaining >= 12, reader.bits(11) == 0x548, reader.bits(1) == 1 {
                    ps = true
                }
            }
        }
        self.objectType = objectType
        self.coreSampleRate = coreSampleRate
        self.sampleRate = sampleRate
        self.channels = ps ? 2 : channels
        self.sbr = sbr
        self.ps = ps
        self.coreFrameLength = frameLengthFlag == 1 ? 960 : 1024
    }

    /// The AudioSpecificConfig (DecoderSpecificInfo, tag 5) inside an esds box's payload — with the full box's
    /// version/flags (as mthell-media reports the payload) or starting at the ES_Descriptor (tag 3).
    public static func audioSpecificConfig(esds: Data) -> Data? {
        let bytes = Array(esds)
        guard let start = esDescriptorStart(bytes) else {
            return nil
        }
        var index = start
        // ES_Descriptor: ES_ID, flags and what the flags add.
        guard let es = descriptorHeader(bytes, &index), es.tag == 0x03, index + 3 <= bytes.count else {
            return nil
        }
        let flags = bytes[index + 2]
        index += 3
        if flags & 0x80 != 0 {
            index += 2
        }
        if flags & 0x40 != 0 {
            guard index < bytes.count else {
                return nil
            }
            index += 1 + Int(bytes[index])
        }
        if flags & 0x20 != 0 {
            index += 2
        }
        // DecoderConfigDescriptor: objectTypeIndication, streamType, bufferSizeDB, maxBitrate, avgBitrate.
        guard let config = descriptorHeader(bytes, &index), config.tag == 0x04 else {
            return nil
        }
        index += 13
        guard let info = descriptorHeader(bytes, &index), info.tag == 0x05, info.length > 0, index + info.length <= bytes.count else {
            return nil
        }
        return Data(bytes[index ..< index + info.length])
    }

    /// The magic cookie AudioToolbox's AAC decoder takes on iOS: an MPEG-4 ES_Descriptor (tag 3) holding a
    /// DecoderConfigDescriptor (MPEG-4 audio, an audio stream) with the AudioSpecificConfig and an SLConfigDescriptor —
    /// what AudioFile's kAudioFilePropertyMagicCookieData gives for an .m4a (the esds payload after version/flags).
    /// Lengths in the 4-byte form, as MP4 writers and ffmpeg's audiotoolboxdec put them.
    public static func esDescriptor(audioSpecificConfig: Data) -> Data {
        func descriptor(_ tag: UInt8, _ body: [UInt8]) -> [UInt8] {
            let length = body.count
            return [
                tag,
                UInt8(0x80 | ((length >> 21) & 0x7f)),
                UInt8(0x80 | ((length >> 14) & 0x7f)),
                UInt8(0x80 | ((length >> 7) & 0x7f)),
                UInt8(length & 0x7f)
            ] + body
        }
        let decoderSpecificInfo = descriptor(0x05, Array(audioSpecificConfig))
        // objectTypeIndication 0x40 (MPEG-4 audio), streamType 5 << 2 | 1 (audio), bufferSizeDB, max and avg bitrate.
        let decoderConfig = descriptor(0x04, [0x40, 0x15, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0] + decoderSpecificInfo)
        let slConfig = descriptor(0x06, [0x02])
        return Data(descriptor(0x03, [0, 0, 0] + decoderConfig + slConfig))
    }

    private static func esDescriptorStart(_ bytes: [UInt8]) -> Int? {
        if bytes.first == 0x03 {
            return 0
        }
        if bytes.count > 4, bytes[0] == 0, bytes[4] == 0x03 {
            return 4
        }
        return nil
    }

    private static func descriptorHeader(_ bytes: [UInt8], _ index: inout Int) -> (tag: UInt8, length: Int)? {
        guard index < bytes.count else {
            return nil
        }
        let tag = bytes[index]
        index += 1
        var length = 0
        for _ in 0 ..< 4 {
            guard index < bytes.count else {
                return nil
            }
            let byte = bytes[index]
            index += 1
            length = (length << 7) | Int(byte & 0x7f)
            if byte & 0x80 == 0 {
                return (tag, length)
            }
        }
        return nil
    }

    private struct BitReader {
        let bytes: [UInt8]
        var position = 0

        init(_ bytes: [UInt8]) {
            self.bytes = bytes
        }

        var remaining: Int {
            return self.bytes.count * 8 - self.position
        }

        mutating func bits(_ count: Int) -> Int? {
            guard count <= self.remaining else {
                return nil
            }
            var value = 0
            for _ in 0 ..< count {
                let byte = self.bytes[self.position >> 3]
                value = (value << 1) | Int((byte >> (7 - UInt8(self.position & 7))) & 1)
                self.position += 1
            }
            return value
        }

        mutating func objectType() -> Int? {
            guard let objectType = self.bits(5) else {
                return nil
            }
            if objectType == 31 {
                return self.bits(6).map { 32 + $0 }
            }
            return objectType
        }

        mutating func sampleRate() -> Int? {
            guard let index = self.bits(4) else {
                return nil
            }
            if index == 0xf {
                return self.bits(24)
            }
            return index < TelenokAACConfig.sampleRates.count ? TelenokAACConfig.sampleRates[index] : nil
        }
    }
}
