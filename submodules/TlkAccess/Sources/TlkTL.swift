import Foundation

// The few TL primitives the sign-in, sessions and call-signaling calls need (MTProto's binary serialization:
// little-endian ints, `bytes`/`string` with a 1- or 4-byte length and padding to 4, `Vector` = 0x1cb5c415 + count).
// Constructor ids are the layer the app speaks (submodules/TelegramApi/swift_scheme.tl), pinned by host tests.

/// The body of an answer could not be read.
public enum TlkTLError: Error, Hashable, Sendable {
    /// The data ended before the field.
    case truncated
    /// A constructor this layer does not expect here.
    case unexpected(constructor: UInt32, at: String)
    /// A `string` that is not UTF-8.
    case badString
}

struct TlkTLWriter {
    private(set) var data = Data()

    mutating func int32(_ value: Int32) {
        self.uint32(UInt32(bitPattern: value))
    }

    mutating func uint32(_ value: UInt32) {
        var little = value.littleEndian
        withUnsafeBytes(of: &little) { self.data.append(contentsOf: $0) }
    }

    mutating func int64(_ value: Int64) {
        var little = value.littleEndian
        withUnsafeBytes(of: &little) { self.data.append(contentsOf: $0) }
    }

    mutating func bool(_ value: Bool) {
        self.uint32(value ? TlkTL.boolTrue : TlkTL.boolFalse)
    }

    mutating func bytes(_ value: Data) {
        let count = value.count
        var header = 0
        if count < 254 {
            self.data.append(UInt8(count))
            header = 1
        } else {
            self.data.append(254)
            self.data.append(UInt8(count & 0xff))
            self.data.append(UInt8((count >> 8) & 0xff))
            self.data.append(UInt8((count >> 16) & 0xff))
            header = 4
        }
        self.data.append(value)
        let padding = (4 - (header + count) % 4) % 4
        if padding > 0 {
            self.data.append(Data(repeating: 0, count: padding))
        }
    }

    mutating func string(_ value: String) {
        self.bytes(Data(value.utf8))
    }

    mutating func vectorInt64(_ values: [Int64]) {
        self.uint32(TlkTL.vector)
        self.int32(Int32(values.count))
        for value in values {
            self.int64(value)
        }
    }

    mutating func vectorBytes(_ values: [Data]) {
        self.uint32(TlkTL.vector)
        self.int32(Int32(values.count))
        for value in values {
            self.bytes(value)
        }
    }

    mutating func vectorString(_ values: [String]) {
        self.uint32(TlkTL.vector)
        self.int32(Int32(values.count))
        for value in values {
            self.string(value)
        }
    }
}

struct TlkTLReader {
    let data: Data
    private(set) var offset: Int

    init(_ data: Data) {
        self.data = data
        self.offset = data.startIndex
    }

    var isAtEnd: Bool {
        return self.offset >= self.data.endIndex
    }

    /// What is left, unread (the `user` that ends `auth.authorization`, kept as it came).
    var rest: Data {
        return Data(self.data[self.offset ..< self.data.endIndex])
    }

    mutating func uint32() throws -> UInt32 {
        guard self.offset + 4 <= self.data.endIndex else {
            throw TlkTLError.truncated
        }
        var value: UInt32 = 0
        for index in 0 ..< 4 {
            value |= UInt32(self.data[self.offset + index]) << (8 * UInt32(index))
        }
        self.offset += 4
        return value
    }

    mutating func int32() throws -> Int32 {
        return Int32(bitPattern: try self.uint32())
    }

    mutating func int64() throws -> Int64 {
        let low = UInt64(try self.uint32())
        let high = UInt64(try self.uint32())
        return Int64(bitPattern: low | (high << 32))
    }

    mutating func bool() throws -> Bool {
        let constructor = try self.uint32()
        switch constructor {
        case TlkTL.boolTrue:
            return true
        case TlkTL.boolFalse:
            return false
        default:
            throw TlkTLError.unexpected(constructor: constructor, at: "Bool")
        }
    }

    mutating func bytes() throws -> Data {
        guard self.offset < self.data.endIndex else {
            throw TlkTLError.truncated
        }
        var count = Int(self.data[self.offset])
        var header = 1
        if count == 254 {
            guard self.offset + 4 <= self.data.endIndex else {
                throw TlkTLError.truncated
            }
            count = Int(self.data[self.offset + 1]) | (Int(self.data[self.offset + 2]) << 8) | (Int(self.data[self.offset + 3]) << 16)
            header = 4
        }
        let start = self.offset + header
        let padded = header + count + (4 - (header + count) % 4) % 4
        guard start + count <= self.data.endIndex, self.offset + padded <= self.data.endIndex else {
            throw TlkTLError.truncated
        }
        let value = Data(self.data[start ..< start + count])
        self.offset += padded
        return value
    }

    mutating func string() throws -> String {
        guard let value = String(data: try self.bytes(), encoding: .utf8) else {
            throw TlkTLError.badString
        }
        return value
    }

    mutating func vectorCount(at name: String) throws -> Int {
        let constructor = try self.uint32()
        guard constructor == TlkTL.vector else {
            throw TlkTLError.unexpected(constructor: constructor, at: name)
        }
        let count = try self.int32()
        guard count >= 0 else {
            throw TlkTLError.truncated
        }
        return Int(count)
    }

    mutating func vectorString(at name: String) throws -> [String] {
        let count = try self.vectorCount(at: name)
        var values: [String] = []
        for _ in 0 ..< count {
            values.append(try self.string())
        }
        return values
    }
}

enum TlkTL {
    static let vector: UInt32 = 0x1cb5c415
    static let boolTrue: UInt32 = 0x997275b5
    static let boolFalse: UInt32 = 0xbc799737
    static let rpcError: UInt32 = 0x2144ca19
    static let gzipPacked: UInt32 = 0x3072cfa1

    static func flag(_ flags: Int32, _ bit: Int32) -> Bool {
        return (flags & (1 << bit)) != 0
    }
}
