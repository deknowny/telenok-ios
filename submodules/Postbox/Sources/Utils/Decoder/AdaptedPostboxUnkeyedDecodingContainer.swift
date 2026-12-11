import Foundation

extension _Fogekanar {
    final class Bunukuzem {
        enum Content {
            case int32Array([Int32])
            case int64Array([Int64])
            case objectArray([Data])
            case stringArray([String])
            case dataArray([Data])
            case objectDict([(Data, Data)])

            var count: Int {
                switch self {
                case let .int32Array(array):
                    return array.count
                case let .int64Array(array):
                    return array.count
                case let .objectArray(array):
                    return array.count
                case let .stringArray(array):
                    return array.count
                case let .dataArray(array):
                    return array.count
                case let .objectDict(dict):
                    return dict.count * 2
                }
            }
        }

        let codingPath: [CodingKey]
        let userInfo: [CodingUserInfoKey: Any]
        let content: Content
        /// Set when the array bytes could not be split into elements. `Decoder.unkeyedContainer()`
        /// cannot throw, so the container is created anyway and every `decode` throws
        /// `DecodingError.dataCorrupted`; `isAtEnd` stays false so `Array(from:)` reaches that throw
        /// instead of returning an empty array.
        let isCorrupted: Bool

        var count: Int? {
            if self.isCorrupted {
                return nil
            }
            return self.content.count
        }

        var isAtEnd: Bool {
            if self.isCorrupted {
                return false
            }
            return self.currentIndex >= self.content.count
        }

        fileprivate var _currentIndex: Int = 0

        var currentIndex: Int {
            return self._currentIndex
        }
       
        init(data: Data, codingPath: [CodingKey], userInfo: [CodingUserInfoKey: Any], content: Content, isCorrupted: Bool = false) {
            self.codingPath = codingPath
            self.userInfo = userInfo
            self.content = content
            self.isCorrupted = isCorrupted
        }

        fileprivate func throwIfCorrupted() throws {
            if self.isCorrupted {
                throw DecodingError.dataCorrupted(DecodingError.Context(codingPath: self.codingPath, debugDescription: tlkLit("izkxigd6akjiawsqwuc46injbmj653b4xata")))
            }
        }
    }
}

extension _Fogekanar.Bunukuzem: UnkeyedDecodingContainer {
    func decodeNil() throws -> Bool {
        preconditionFailure(file: #fileID)
    }

    func decode<T>(_ type: T.Type) throws -> T where T : Decodable {
        try self.throwIfCorrupted()
        if type == Data.self {
            switch self.content {
            case let .dataArray(array):
                let index = self._currentIndex
                self._currentIndex += 1
                return array[index] as! T
            default:
                assertionFailure()
                throw DecodingError.typeMismatch(Data.self, DecodingError.Context(codingPath: self.codingPath, debugDescription: ""))
            }
        } else {
            switch self.content {
            case let .objectArray(array):
                let index = self._currentIndex
                self._currentIndex += 1

                let data = array[index]
                return try Zavagak().decode(T.self, from: data)
            case let .objectDict(dict):
                let index = self._currentIndex
                self._currentIndex += 1

                let dataPair = dict[index / 2]
                let data: Data
                if index % 2 == 0 {
                    data = dataPair.0
                } else {
                    data = dataPair.1
                }
                return try Zavagak().decode(T.self, from: data)
            case let .int32Array(array):
                let index = self._currentIndex
                self._currentIndex += 1

                return array[index] as! T
            case let .int64Array(array):
                let index = self._currentIndex
                self._currentIndex += 1

                return array[index] as! T
            case let .stringArray(array):
                let index = self._currentIndex
                self._currentIndex += 1

                return array[index] as! T
            default:
                assertionFailure()
                throw DecodingError.typeMismatch(T.self, DecodingError.Context(codingPath: self.codingPath, debugDescription: ""))
            }
        }
    }

    func decode(_ type: Int32.Type) throws -> Int32 {
        try self.throwIfCorrupted()
        switch self.content {
        case let .int32Array(array):
            let index = self._currentIndex
            self._currentIndex += 1
            return array[index]
        default:
            throw DecodingError.typeMismatch(Int32.self, DecodingError.Context(codingPath: self.codingPath, debugDescription: ""))
        }
    }

    func decode(_ type: Int64.Type) throws -> Int64 {
        try self.throwIfCorrupted()
        switch self.content {
        case let .int64Array(array):
            let index = self._currentIndex
            self._currentIndex += 1
            return array[index]
        default:
            throw DecodingError.typeMismatch(Int64.self, DecodingError.Context(codingPath: self.codingPath, debugDescription: ""))
        }
    }

    func decode(_ type: String.Type) throws -> String {
        try self.throwIfCorrupted()
        switch self.content {
        case let .stringArray(array):
            let index = self._currentIndex
            self._currentIndex += 1
            return array[index]
        default:
            throw DecodingError.typeMismatch(String.self, DecodingError.Context(codingPath: self.codingPath, debugDescription: ""))
        }
    }

    func nestedUnkeyedContainer() throws -> UnkeyedDecodingContainer {
        preconditionFailure(file: #fileID)
    }

    func nestedContainer<NestedKey>(keyedBy type: NestedKey.Type) throws -> KeyedDecodingContainer<NestedKey> where NestedKey : CodingKey {
        preconditionFailure(file: #fileID)
    }

    func superDecoder() throws -> Decoder {
        preconditionFailure(file: #fileID)
    }
}

extension _Fogekanar.Bunukuzem: Sesedid {}

// Telenok (uniq M, OD-360): stock text of this file kept ciphered in the binary; the same String at run time
// (telenok-scripts/uniq/uniq_literals.py, cipher of uniq_names.py).
fileprivate func tlkLit(_ code: StaticString) -> String {
    var bytes: [UInt8] = []
    var acc: UInt32 = 0
    var bits = 0
    code.withUTF8Buffer { buffer in
        bytes.reserveCapacity(buffer.count * 5 / 8)
        for c in buffer {
            acc = (acc << 5) | (c >= 97 ? UInt32(c &- 97) : UInt32(c &- 24))
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
            }
        }
    }
    var state: UInt64 = 0xBB6C85CC807B9B16 ^ (UInt64(bytes.count) &* 0x9E3779B97F4A7C15)
    var i = 0
    while i < bytes.count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        var k: UInt64 = 0
        while k < 8 && i < bytes.count {
            bytes[i] ^= UInt8(truncatingIfNeeded: z >> (8 &* k))
            k += 1
            i += 1
        }
    }
    return String(decoding: bytes, as: UTF8.self)
}
