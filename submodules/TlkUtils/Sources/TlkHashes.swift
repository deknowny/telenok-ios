import Foundation

// The hashes Postbox and TelegramCore keep on disk and in ids: MurmurHash3 x86_32 with the stock seed (was the
// MurMurHash32 ObjC module) and the zlib CRC-32 of the media box file maps and the poll answer order (was Crc32).
// Bit for bit the same values as the C code (t-telenok-ios-objc-swift-2; vectors in TlkUtilsTests come from the C).

private let tlkMurMurSeed = UInt32(bitPattern: -137723950)

@inline(__always)
private func tlkRotateLeft(_ x: UInt32, _ r: UInt32) -> UInt32 {
    return (x << r) | (x >> (32 - r))
}

/// MurmurHash3 x86_32 of the bytes with the stock seed. Blocks are read in the native byte order, as the C did.
public func tlkMurMurHash32(_ bytes: UnsafeRawBufferPointer) -> Int32 {
    let c1: UInt32 = 0xcc9e2d51
    let c2: UInt32 = 0x1b873593
    let length = bytes.count
    let blockCount = length / 4

    var h1 = tlkMurMurSeed
    var index = 0
    while index < blockCount {
        var k1 = bytes.loadUnaligned(fromByteOffset: index * 4, as: UInt32.self)
        k1 = k1 &* c1
        k1 = tlkRotateLeft(k1, 15)
        k1 = k1 &* c2

        h1 ^= k1
        h1 = tlkRotateLeft(h1, 13)
        h1 = h1 &* 5 &+ 0xe6546b64
        index += 1
    }

    let tail = blockCount * 4
    var k1: UInt32 = 0
    switch length & 3 {
    case 3:
        k1 ^= UInt32(bytes[tail + 2]) << 16
        fallthrough
    case 2:
        k1 ^= UInt32(bytes[tail + 1]) << 8
        fallthrough
    case 1:
        k1 ^= UInt32(bytes[tail])
        k1 = k1 &* c1
        k1 = tlkRotateLeft(k1, 15)
        k1 = k1 &* c2
        h1 ^= k1
    default:
        break
    }

    h1 ^= UInt32(truncatingIfNeeded: length)

    h1 ^= h1 >> 16
    h1 = h1 &* 0x85ebca6b
    h1 ^= h1 >> 13
    h1 = h1 &* 0xc2b2ae35
    h1 ^= h1 >> 16

    return Int32(bitPattern: h1)
}

/// The hash of the data's bytes (was murMurHash32Data).
public func tlkMurMurHash32(_ data: Data) -> Int32 {
    return data.withUnsafeBytes { bytes in
        return tlkMurMurHash32(bytes)
    }
}

/// The hash of the string's UTF-8 up to the first NUL, as the C `strlen` saw a Swift string (was murMurHashString32).
public func tlkMurMurHashString32(_ string: String) -> Int32 {
    var string = string
    return string.withUTF8 { utf8 in
        let length = utf8.firstIndex(of: 0) ?? utf8.count
        return tlkMurMurHash32(UnsafeRawBufferPointer(UnsafeBufferPointer(rebasing: utf8[0 ..< length])))
    }
}

private let tlkCrc32Table: [UInt32] = (0 ..< 256).map { index -> UInt32 in
    var value = UInt32(index)
    for _ in 0 ..< 8 {
        if value & 1 != 0 {
            value = 0xedb88320 ^ (value >> 1)
        } else {
            value = value >> 1
        }
    }
    return value
}

/// zlib's `crc32(0, bytes, count)` (IEEE 802.3, reflected).
public func tlkCrc32(_ bytes: UnsafeRawBufferPointer) -> UInt32 {
    return tlkCrc32Table.withUnsafeBufferPointer { table in
        var crc: UInt32 = 0xffffffff
        for byte in bytes {
            crc = table[Int((crc ^ UInt32(byte)) & 0xff)] ^ (crc >> 8)
        }
        return crc ^ 0xffffffff
    }
}

/// The same for a pointer and a byte count (the call sites that read a file map into a buffer).
public func tlkCrc32(_ bytes: UnsafeRawPointer, count: Int) -> UInt32 {
    return tlkCrc32(UnsafeRawBufferPointer(start: bytes, count: count))
}
