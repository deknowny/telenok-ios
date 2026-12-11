import Foundation

/// Big-endian writing for ISO BMFF boxes (ISO/IEC 14496-12) and the MPEG-4 descriptors of `esds` (14496-1).
struct TlkMuxBytes {
    private(set) var data = Data()

    init() {}

    mutating func u8(_ value: UInt8) {
        self.data.append(value)
    }

    mutating func u16(_ value: UInt16) {
        self.data.append(UInt8(truncatingIfNeeded: value >> 8))
        self.data.append(UInt8(truncatingIfNeeded: value))
    }

    mutating func u24(_ value: UInt32) {
        self.data.append(UInt8(truncatingIfNeeded: value >> 16))
        self.data.append(UInt8(truncatingIfNeeded: value >> 8))
        self.data.append(UInt8(truncatingIfNeeded: value))
    }

    mutating func u32(_ value: UInt32) {
        self.u16(UInt16(truncatingIfNeeded: value >> 16))
        self.u16(UInt16(truncatingIfNeeded: value))
    }

    mutating func i32(_ value: Int32) {
        self.u32(UInt32(bitPattern: value))
    }

    mutating func u64(_ value: UInt64) {
        self.u32(UInt32(truncatingIfNeeded: value >> 32))
        self.u32(UInt32(truncatingIfNeeded: value))
    }

    mutating func fourCC(_ code: String) {
        let bytes = Array(code.utf8)
        precondition(bytes.count == 4, "a box type is four ASCII characters", file: #fileID)
        self.data.append(contentsOf: bytes)
    }

    mutating func zeros(_ count: Int) {
        self.data.append(contentsOf: [UInt8](repeating: 0, count: count))
    }

    mutating func append(_ other: Data) {
        self.data.append(other)
    }
}

enum TlkMuxBox {
    static func box(_ type: String, _ payload: Data) -> Data {
        var bytes = TlkMuxBytes()
        bytes.u32(UInt32(8 + payload.count))
        bytes.fourCC(type)
        bytes.append(payload)
        return bytes.data
    }

    static func box(_ type: String, _ children: [Data]) -> Data {
        var payload = Data()
        for child in children {
            payload.append(child)
        }
        return self.box(type, payload)
    }

    static func fullBox(_ type: String, version: UInt8, flags: UInt32, _ payload: Data) -> Data {
        var bytes = TlkMuxBytes()
        bytes.u8(version)
        bytes.u24(flags)
        bytes.append(payload)
        return self.box(type, bytes.data)
    }

    /// An MPEG-4 descriptor with its length in the four-byte form (`0x80 0x80 0x80 n`), as FFmpeg's and Apple's
    /// muxers write it.
    static func descriptor(tag: UInt8, _ payload: Data) -> Data {
        var bytes = TlkMuxBytes()
        bytes.u8(tag)
        let length = UInt32(payload.count)
        bytes.u8(UInt8(0x80 | ((length >> 21) & 0x7f)))
        bytes.u8(UInt8(0x80 | ((length >> 14) & 0x7f)))
        bytes.u8(UInt8(0x80 | ((length >> 7) & 0x7f)))
        bytes.u8(UInt8(length & 0x7f))
        bytes.append(payload)
        return bytes.data
    }

    /// The identity transform of `mvhd` and `tkhd` (16.16 and 2.30 fixed point).
    static func identityMatrix(_ bytes: inout TlkMuxBytes) {
        let matrix: [UInt32] = [0x0001_0000, 0, 0, 0, 0x0001_0000, 0, 0, 0, 0x4000_0000]
        for value in matrix {
            bytes.u32(value)
        }
    }
}
