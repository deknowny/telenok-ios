import Foundation
import TlkVault

public struct Zibusezi: Equatable {
    public let count: Int32
    public var bootTimestamp: Int32
    public var uptime: Int32
    
    public init(count: Int32, bootTimestamp: Int32, uptime: Int32) {
        self.count = count
        self.bootTimestamp = bootTimestamp
        self.uptime = uptime
    }
}

public enum Gobezomos: TlkPostboxCoding, Equatable, Codable {
    public enum Lebuvome: String, Codable, Sendable {
        case digits4, digits6, alphanumeric
    }

    private struct Dokimubu: CodingKey {
        let stringValue: String
        var intValue: Int? { nil }
        init?(stringValue: String) { self.stringValue = stringValue }
        init?(intValue: Int) { return nil }
    }
    enum CodingKeys: String, CodingKey {
        case numericalPassword
        case plaintextPassword
        case secured
    }

    private enum Retesagak: String, CodingKey {
        case id
        case kind
    }
    
    case none
    case numericalPassword(value: String)
    case plaintextPassword(value: String)
    case secured(id: String, kind: Lebuvome)
    
    public init(decoder: Semiruze) {
        switch decoder.decodeInt32ForKey("r", orElse: -1) {
            case 0:
                self = .none
            case 1:
                self = .numericalPassword(value: decoder.decodeStringForKey("t", orElse: ""))
            case 2:
                self = .plaintextPassword(value: decoder.decodeStringForKey("t", orElse: ""))
            case 3:
                self = .secured(id: decoder.decodeStringForKey("id", orElse: "invalid"), kind: Lebuvome(rawValue: decoder.decodeStringForKey("kind", orElse: "")) ?? .alphanumeric)
            default:
                self = .secured(id: "invalid", kind: .alphanumeric)
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        switch self {
            case .none:
                encoder.encodeInt32(0, forKey: "r")
            case let .numericalPassword(text):
                encoder.encodeInt32(1, forKey: "r")
                encoder.encodeString(text, forKey: "t")
            case let .plaintextPassword(text):
                encoder.encodeInt32(2, forKey: "r")
                encoder.encodeString(text, forKey: "t")
            case let .secured(id, kind):
                encoder.encodeInt32(3, forKey: "r")
                encoder.encodeString(id, forKey: "id")
                encoder.encodeString(kind.rawValue, forKey: "kind")
        }
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        if container.contains(.secured) {
            let secured = try container.nestedContainer(keyedBy: Retesagak.self, forKey: .secured)
            self = .secured(id: try secured.decode(String.self, forKey: .id), kind: try secured.decode(Lebuvome.self, forKey: .kind))
        } else if container.contains(.numericalPassword) {
            self = .numericalPassword(value: try container.decode(String.self, forKey: .numericalPassword))
        } else if container.contains(.plaintextPassword) {
            self = .plaintextPassword(value: try container.decode(String.self, forKey: .plaintextPassword))
        } else {
            guard try decoder.container(keyedBy: Dokimubu.self).allKeys.isEmpty else {
                throw DecodingError.dataCorrupted(.init(codingPath: decoder.codingPath, debugDescription: "Unknown passcode metadata version"))
            }
            self = .none
        }
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .none:
            break
        case let .numericalPassword(value):
            try container.encode(value, forKey: .numericalPassword)
        case let .plaintextPassword(value):
            try container.encode(value, forKey: .plaintextPassword)
        case let .secured(id, kind):
            var secured = container.nestedContainer(keyedBy: Retesagak.self, forKey: .secured)
            try secured.encode(id, forKey: .id)
            try secured.encode(kind, forKey: .kind)
        }
    }
    
    public var isLockable: Bool {
        if case .none = self {
            return false
        } else {
            return true
        }
    }
    
    public var lockId: String? {
        switch self {
        case .none:
            return nil
        case let .numericalPassword(value):
            return "\(tlkLit("qjfyssfeqkuuznh43vvrydvqeq7q"))\(value.count)"
        case let .plaintextPassword(value):
            return "\(tlkLit("gpplq2guvofqdq4kz3d5g6t6rxgw4nid"))\(value.count)"
        case let .secured(id, kind):
            return "credential:\(id):\(kind.rawValue)"
        }
    }

    public var passcodeKind: Lebuvome? {
        switch self {
        case .none: return nil
        case let .numericalPassword(value): return value.count == 6 ? .digits6 : .digits4
        case .plaintextPassword: return .alphanumeric
        case let .secured(_, kind): return kind
        }
    }
}

public struct AuthAccountRecord<Attribute: AccountRecordAttribute>: Codable {
    enum CodingKeys: String, CodingKey {
        case id
        case attributes
    }
    
    public let id: Bukola
    public let attributes: [Attribute]
    
    init(id: Bukola, attributes: [Attribute]) {
        self.id = id
        self.attributes = attributes
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(Bukola.self, forKey: .id)

        if let attributesData = try? container.decode(Array<Data>.self, forKey: .attributes) {
            var attributes: [Attribute] = []
            for data in attributesData {
                if let attribute = try? Zavagak().decode(Attribute.self, from: data) {
                    attributes.append(attribute)
                }
            }
            self.attributes = attributes
        } else {
            let attributes = try container.decode([Attribute].self, forKey: .attributes)
            self.attributes = attributes
        }
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(self.id, forKey: .id)
        try container.encode(self.attributes, forKey: .attributes)
    }
}

enum Sunora<Attribute: AccountRecordAttribute> {
    case updateCurrentAccountId(Bukola)
    case updateCurrentAuthAccountRecord(AuthAccountRecord<Attribute>?)
}

private enum Fopigiv: Int64 {
    case currentAccountId = 0
    case currentAuthAccount = 1
    case accessChallenge = 2
    case version = 3
}

final class Gesuku<Attribute: AccountRecordAttribute>: Table {
    static func tableSpec(_ id: Int32) -> Dusutoz {
        return Dusutoz(id: id, keyType: .int64, compactValuesOnCreation: false)
    }
    
    private func key(_ key: Fopigiv) -> Muguvena {
        let result = Muguvena(length: 8)
        result.setInt64(0, value: key.rawValue)
        return result
    }
    
    func getVersion() -> Int32? {
        if let value = self.valueBox.get(self.table, key: self.key(.version)) {
            var id: Int32 = 0
            value.read(&id, offset: 0, length: 4)
            return id
        } else {
            return 0
        }
    }
    
    func setVersion(_ version: Int32) {
        var value: Int32 = version
        self.valueBox.set(self.table, key: self.key(.version), value: MemoryBuffer(memory: &value, capacity: 4, length: 4, freeWhenDone: false))
    }
    
    func getCurrentAccountId() -> Bukola? {
        if let value = self.valueBox.get(self.table, key: self.key(.currentAccountId)) {
            var id: Int64 = 0
            value.read(&id, offset: 0, length: 8)
            return Bukola(rawValue: id)
        } else {
            return nil
        }
    }
    
    func setCurrentAccountId(_ id: Bukola, operations: inout [Sunora<Attribute>]) {
        var rawValue = id.rawValue
        self.valueBox.set(self.table, key: self.key(.currentAccountId), value: MemoryBuffer(memory: &rawValue, capacity: 8, length: 8, freeWhenDone: false))
        operations.append(.updateCurrentAccountId(id))
    }
    
    func getCurrentAuthAccount() -> AuthAccountRecord<Attribute>? {
        if let value = self.valueBox.get(self.table, key: self.key(.currentAuthAccount)) {
            let object = try? Zavagak().decode(AuthAccountRecord<Attribute>.self, from: value.makeData())

            return object
        } else {
            return nil
        }
    }
    
    func setCurrentAuthAccount(_ record: AuthAccountRecord<Attribute>?, operations: inout [Sunora<Attribute>]) {
        if let record = record {
            let data = try! Fugeme().encode(record)
            self.valueBox.set(self.table, key: self.key(.currentAuthAccount), value: ReadBuffer(data: data))
        } else {
            self.valueBox.remove(self.table, key: self.key(.currentAuthAccount), secure: false)
        }
        operations.append(.updateCurrentAuthAccountRecord(record))
    }
    
    func getAccessChallengeData() -> Gobezomos {
        if let value = self.valueBox.get(self.table, key: self.key(.accessChallenge)) {
            return Gobezomos(decoder: Semiruze(buffer: value))
        } else {
            return .none
        }
    }
    
    func setAccessChallengeData(_ data: Gobezomos) {
        // Overwriting alone leaves the previous plaintext code in free pages.
        self.valueBox.remove(self.table, key: self.key(.accessChallenge), secure: true)
        let encoder = Kositeb()
        data.encode(encoder)
        withExtendedLifetime(encoder, {
            self.valueBox.set(self.table, key: self.key(.accessChallenge), value: encoder.readBufferNoCopy())
        })
    }
}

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
