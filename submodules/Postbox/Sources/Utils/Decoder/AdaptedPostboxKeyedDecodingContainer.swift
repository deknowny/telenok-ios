import Foundation

extension _Fogekanar {
    final class Doreledup<Key> where Key: CodingKey {
        var codingPath: [CodingKey]
        var userInfo: [CodingUserInfoKey: Any]
        let decoder: Semiruze

        init(data: Data, codingPath: [CodingKey], userInfo: [CodingUserInfoKey : Any]) {
            self.codingPath = codingPath
            self.userInfo = userInfo
            self.decoder = Semiruze(buffer: MemoryBuffer(data: data))
        }
    }
}

private func decodingErrorBreakpoint() {
    #if DEBUG
    print(tlkLit("lb247kkdt67a6maotpawarbjouwwpxzprl5xowsb74paul5xxa47fyysh6jdkswedr5nrnzrwypspm7tfugu2536r5t2hprdhag7mdrlcre3mscemui2a"))
    #endif
}

extension _Fogekanar.Doreledup: KeyedDecodingContainerProtocol {
    var allKeys: [Key] {
        preconditionFailure(file: #fileID)
    }
    
    func contains(_ key: Key) -> Bool {
        return self.decoder.containsKey(key.stringValue)
    }
    
    func decodeNil(forKey key: Key) throws -> Bool {
        return self.decoder.decodeNilForKey(key.stringValue)
    }
    
    func decode<T>(_ type: T.Type, forKey key: Key) throws -> T where T : Decodable {
        if let (data, valueType) = self.decoder.decodeObjectDataForKey(key.stringValue) {
            if type == Zavagak.Dabemag.self {
                if case let .Object(typeHash) = valueType {
                    return Zavagak.Dabemag(data: data, typeHash: typeHash) as! T
                } else {
                    decodingErrorBreakpoint()
                    throw DecodingError.typeMismatch(T.self, DecodingError.Context(codingPath: self.codingPath + [key], debugDescription: ""))
                }
            }
            if let mappedType = Zavagak.Lulafen(valueType: valueType) {
                return try Zavagak().decode(T.self, from: data, contentType: mappedType)
            } else {
                switch valueType {
                case .Bytes:
                    guard let resultData = Semiruze.parseDataRaw(data: data) else {
                        decodingErrorBreakpoint()
                        throw DecodingError.typeMismatch(T.self, DecodingError.Context(codingPath: self.codingPath + [key], debugDescription: ""))
                    }
                    if let resultData = resultData as? T {
                        return resultData
                    } else {
                        decodingErrorBreakpoint()
                        throw DecodingError.typeMismatch(T.self, DecodingError.Context(codingPath: self.codingPath + [key], debugDescription: ""))
                    }
                default:
                    decodingErrorBreakpoint()
                    throw DecodingError.typeMismatch(T.self, DecodingError.Context(codingPath: self.codingPath + [key], debugDescription: ""))
                }
            }
        } else {
            decodingErrorBreakpoint()
            throw DecodingError.keyNotFound(key, DecodingError.Context(codingPath: self.codingPath + [key], debugDescription: ""))
        }
    }

    func decode(_ type: Int32.Type, forKey key: Key) throws -> Int32 {
        if let value = self.decoder.decodeOptionalInt32ForKey(key.stringValue) {
            return value
        } else {
            decodingErrorBreakpoint()
            throw DecodingError.keyNotFound(key, DecodingError.Context(codingPath: self.codingPath + [key], debugDescription: ""))
        }
    }

    func decode(_ type: Int64.Type, forKey key: Key) throws -> Int64 {
        if let value = self.decoder.decodeOptionalInt64ForKey(key.stringValue) {
            return value
        } else {
            decodingErrorBreakpoint()
            throw DecodingError.keyNotFound(key, DecodingError.Context(codingPath: self.codingPath + [key], debugDescription: ""))
        }
    }

    func decode(_ type: Bool.Type, forKey key: Key) throws -> Bool {
        if let value = self.decoder.decodeOptionalBoolForKey(key.stringValue) {
            return value
        } else {
            decodingErrorBreakpoint()
            throw DecodingError.keyNotFound(key, DecodingError.Context(codingPath: self.codingPath + [key], debugDescription: ""))
        }
    }

    func decode(_ type: String.Type, forKey key: Key) throws -> String {
        if let value = self.decoder.decodeOptionalStringForKey(key.stringValue) {
            return value
        } else {
            decodingErrorBreakpoint()
            throw DecodingError.keyNotFound(key, DecodingError.Context(codingPath: self.codingPath + [key], debugDescription: ""))
        }
    }

    func decode(_ type: Double.Type, forKey key: Key) throws -> Double {
        if let value = self.decoder.decodeOptionalDoubleForKey(key.stringValue) {
            return value
        } else {
            decodingErrorBreakpoint()
            throw DecodingError.keyNotFound(key, DecodingError.Context(codingPath: self.codingPath + [key], debugDescription: ""))
        }
    }
 
    func nestedUnkeyedContainer(forKey key: Key) throws -> UnkeyedDecodingContainer {
        preconditionFailure(file: #fileID)
    }
    
    func nestedContainer<NestedKey>(keyedBy type: NestedKey.Type, forKey key: Key) throws -> KeyedDecodingContainer<NestedKey> where NestedKey : CodingKey {
        preconditionFailure(file: #fileID)
    }
    
    func superDecoder() throws -> Decoder {
        preconditionFailure(file: #fileID)
    }
    
    func superDecoder(forKey key: Key) throws -> Decoder {
        preconditionFailure(file: #fileID)
    }
}

extension _Fogekanar.Doreledup: Sesedid {}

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
