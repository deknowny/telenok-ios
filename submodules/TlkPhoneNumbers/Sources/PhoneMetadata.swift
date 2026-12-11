import Foundation

/// One `numberFormat` of a region: the regex of the national number, the `$1 $2` template and the leading-digit
/// patterns that select it (the shape libPhoneNumber's metadata gives them).
final class PhoneNumberFormatRule: Decodable {
    let pattern: String
    let format: String
    let leadingDigitsPatterns: [String]
    let nationalPrefixFormattingRule: String?
    let nationalPrefixOptionalWhenFormatting: Bool

    private enum CodingKeys: String, CodingKey {
        case p, f, l, r, o
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.pattern = try container.decode(String.self, forKey: .p)
        self.format = try container.decode(String.self, forKey: .f)
        self.leadingDigitsPatterns = try container.decodeIfPresent([String].self, forKey: .l) ?? []
        self.nationalPrefixFormattingRule = try container.decodeIfPresent(String.self, forKey: .r)
        self.nationalPrefixOptionalWhenFormatting = try container.decodeIfPresent(Bool.self, forKey: .o) ?? false
    }
}

/// The metadata of one region (or one non-geographical calling code), as far as formatting needs it.
final class PhoneRegionMetadata: Decodable {
    let countryCode: Int?
    let internationalPrefix: String?
    let nationalPrefix: String?
    let nationalPrefixForParsing: String?
    let nationalPrefixTransformRule: String?
    let preferredExtnPrefix: String?
    let generalNationalNumberPattern: String?
    let generalPossibleNumberPattern: String?
    let numberFormats: [PhoneNumberFormatRule]
    let intlNumberFormats: [PhoneNumberFormatRule]

    private enum CodingKeys: String, CodingKey {
        case cc, ip, np, npp, nptr, ext, gp, gpp, nf, inf
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.countryCode = try container.decodeIfPresent(Int.self, forKey: .cc)
        self.internationalPrefix = try container.decodeIfPresent(String.self, forKey: .ip)
        self.nationalPrefix = try container.decodeIfPresent(String.self, forKey: .np)
        self.nationalPrefixForParsing = try container.decodeIfPresent(String.self, forKey: .npp)
        self.nationalPrefixTransformRule = try container.decodeIfPresent(String.self, forKey: .nptr)
        self.preferredExtnPrefix = try container.decodeIfPresent(String.self, forKey: .ext)
        self.generalNationalNumberPattern = try container.decodeIfPresent(String.self, forKey: .gp)
        self.generalPossibleNumberPattern = try container.decodeIfPresent(String.self, forKey: .gpp)
        self.numberFormats = try container.decodeIfPresent([PhoneNumberFormatRule].self, forKey: .nf) ?? []
        self.intlNumberFormats = try container.decodeIfPresent([PhoneNumberFormatRule].self, forKey: .inf) ?? []
    }

    /// The metadata the as-you-type formatter falls back to for an unknown region (only `+` numbers format).
    init(emptyWithInternationalPrefix internationalPrefix: String) {
        self.countryCode = nil
        self.internationalPrefix = internationalPrefix
        self.nationalPrefix = nil
        self.nationalPrefixForParsing = nil
        self.nationalPrefixTransformRule = nil
        self.preferredExtnPrefix = nil
        self.generalNationalNumberPattern = nil
        self.generalPossibleNumberPattern = nil
        self.numberFormats = []
        self.intlNumberFormats = []
    }
}

/// All regions and the calling-code → regions map (the first region of a code is its main one).
final class PhoneMetadataStore: Decodable {
    let codes: [String: [String]]
    let regions: [String: PhoneRegionMetadata]

    static let shared: PhoneMetadataStore = {
        do {
            return try JSONDecoder().decode(PhoneMetadataStore.self, from: Data(phoneMetadataJSON.utf8))
        } catch {
            preconditionFailure("\(tlkLit("dk2bcblx5aiewydfz5tmnn4pwe"))\(error)", file: #fileID)
        }
    }()

    /// `NBMetadataHelper.getMetadataForRegion`: by region code (upper-cased) or by a non-geographical calling code.
    func metadata(forRegion regionCode: String?) -> PhoneRegionMetadata? {
        guard let regionCode = regionCode, phoneHasValue(regionCode) else {
            return nil
        }
        return self.regions[regionCode.uppercased()]
    }

    /// `NBMetadataHelper.regionCodeFromCountryCode`.
    func regionCodes(forCountryCode countryCode: Int) -> [String]? {
        guard let list = self.codes[String(countryCode)], !list.isEmpty else {
            return nil
        }
        return list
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
