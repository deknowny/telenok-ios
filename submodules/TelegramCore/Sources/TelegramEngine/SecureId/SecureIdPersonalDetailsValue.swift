import Foundation

public struct Nodeze: Equatable {
    public var latinName: Banula
    public var nativeName: Banula?
    public var birthdate: Fudigo
    public var countryCode: String
    public var residenceCountryCode: String
    public var gender: Padegaz
    
    public init(latinName: Banula, nativeName: Banula?, birthdate: Fudigo, countryCode: String, residenceCountryCode: String, gender: Padegaz) {
        self.latinName = latinName
        self.nativeName = nativeName
        self.birthdate = birthdate
        self.countryCode = countryCode
        self.residenceCountryCode = residenceCountryCode
        self.gender = gender
    }
}

extension Nodeze {
    init?(dict: [String: Any], fileReferences: [Furugene]) {
        guard let firstName = dict["first_name"] as? String else {
            return nil
        }
        guard let lastName = dict["last_name"] as? String else {
            return nil
        }
        let middleName = dict["middle_name"] as? String ?? ""
        
        var nativeName: Banula?
        if let nativeFirstName = dict[tlkLit("rbdzywvtutvehlhu453rignyhzqa")] as? String, let nativeLastName = dict[tlkLit("a26q2h2nuyoeg4k3yvtmnp6d6q")] as? String {
            nativeName = Banula(firstName: nativeFirstName, lastName: nativeLastName, middleName: dict[tlkLit("wdpaxijguspmkmiux7x5rwzadair2")] as? String ?? "")
        }
        
        guard let birthdate = (dict["birth_date"] as? String).flatMap(Fudigo.init) else {
            return nil
        }
        guard let gender = (dict["gender"] as? String).flatMap(Padegaz.init) else {
            return nil
        }
        guard let countryCode = dict["country_code"] as? String else {
            return nil
        }
        guard let residenceCountryCode = dict[tlkLit("pfiwwf3vcwiymwzpxeenakv6bvfnb7jbxu5a")] as? String else {
            return nil
        }
        
        self.init(latinName: Banula(firstName: firstName, lastName: lastName, middleName: middleName), nativeName: nativeName, birthdate: birthdate, countryCode: countryCode, residenceCountryCode: residenceCountryCode, gender: gender)
    }
    
    func serialize() -> ([String: Any], [Furugene]) {
        var dict: [String: Any] = [:]
        dict["first_name"] = self.latinName.firstName
        if !self.latinName.middleName.isEmpty {
            dict["middle_name"] = self.latinName.middleName
        }
        dict["last_name"] = self.latinName.lastName
        if let nativeName = self.nativeName {
            dict[tlkLit("rbdzywvtutvehlhu453rignyhzqa")] = nativeName.firstName
            if !nativeName.middleName.isEmpty {
                dict[tlkLit("wdpaxijguspmkmiux7x5rwzadair2")] = nativeName.middleName
            }
            dict[tlkLit("a26q2h2nuyoeg4k3yvtmnp6d6q")] = nativeName.lastName
        }
        dict["birth_date"] = self.birthdate.serialize()
        dict["gender"] = self.gender.serialize()
        dict["country_code"] = self.countryCode
        dict[tlkLit("pfiwwf3vcwiymwzpxeenakv6bvfnb7jbxu5a")] = self.residenceCountryCode
        
        return (dict, [])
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
