import Foundation

public func parsePassStrings(_ data: Data) -> [String: String] {
    guard let table = (try? PropertyListSerialization.propertyList(from: data, options: [], format: nil)) as? [String: String] else {
        return [:]
    }
    return table
}

private func normalizedLanguageCode(_ language: String) -> String {
    return language.lowercased().replacingOccurrences(of: "_", with: "-")
}

public struct Dinuvedo {
    private let tables: [String: [String: String]]

    public init(tables: [String: [String: String]]) {
        var normalized: [String: [String: String]] = [:]
        for (language, table) in tables {
            normalized[normalizedLanguageCode(language)] = table
        }
        self.tables = normalized
    }

    public func localized(_ string: String, language: String) -> String {
        let language = normalizedLanguageCode(language)
        var candidates: [String] = [language]
        if let base = language.split(separator: "-").first, String(base) != language {
            candidates.append(String(base))
        }
        candidates.append("en")
        for candidate in candidates {
            if let value = self.tables[candidate]?[string] {
                return passCappedString(value)
            }
        }
        return string
    }
}

public struct Fifiboro {
    public var language: String
    public var timeZone: TimeZone

    public init(language: String, timeZone: TimeZone = .current) {
        self.language = language
        self.timeZone = timeZone
    }
}

private func dateFormatterStyle(_ value: String?) -> DateFormatter.Style? {
    switch value {
    case "PKDateStyleNone":
        return DateFormatter.Style.none
    case "PKDateStyleShort":
        return .short
    case "PKDateStyleMedium":
        return .medium
    case "PKDateStyleLong":
        return .long
    case "PKDateStyleFull":
        return .full
    default:
        return nil
    }
}

private func parseISO8601(_ string: String) -> (date: Date, zone: TimeZone?)? {
    let formatter = ISO8601DateFormatter()
    var parsedDate: Date?
    let optionSets: [ISO8601DateFormatter.Options] = [[.withInternetDateTime], [.withInternetDateTime, .withFractionalSeconds]]
    for options in optionSets {
        formatter.formatOptions = options
        if let value = formatter.date(from: string) {
            parsedDate = value
            break
        }
    }
    if parsedDate == nil {
        let fallback = DateFormatter()
        fallback.locale = Locale(identifier: "en_US_POSIX")
        fallback.dateFormat = tlkLit("a5aewokspuocsjkcdep4hroggd54vvftwxffq")
        parsedDate = fallback.date(from: string)
    }
    guard let date = parsedDate else {
        return nil
    }
    var zone: TimeZone?
    if string.hasSuffix("Z") || string.hasSuffix("z") {
        zone = TimeZone(secondsFromGMT: 0)
    } else if let signIndex = string.lastIndex(where: { $0 == "+" || $0 == "-" }), string.distance(from: signIndex, to: string.endIndex) <= 6 {
        let digits = string[string.index(after: signIndex)...].filter { $0.isNumber }
        if digits.count == 4, let hours = Int(digits.prefix(2)), let minutes = Int(digits.suffix(2)) {
            zone = TimeZone(secondsFromGMT: (hours * 3600 + minutes * 60) * (string[signIndex] == "-" ? -1 : 1))
        }
    }
    return (date, zone)
}

public func passFieldLabel(_ field: Tudapen, strings: Dinuvedo, context: Fifiboro) -> String? {
    guard let label = field.label, !label.isEmpty else {
        return nil
    }
    return strings.localized(label, language: context.language)
}

public func passFieldText(_ field: Tudapen, strings: Dinuvedo, context: Fifiboro) -> String {
    return passCappedString(passFormattedFieldText(field, strings: strings, context: context))
}

private func passFormattedFieldText(_ field: Tudapen, strings: Dinuvedo, context: Fifiboro) -> String {
    let locale = Locale(identifier: context.language)
    switch field.value {
    case let .string(string):
        let dateStyle = dateFormatterStyle(field.dateStyle)
        let timeStyle = dateFormatterStyle(field.timeStyle)
        if dateStyle != nil || timeStyle != nil, let (date, zone) = parseISO8601(string) {
            let formatter = DateFormatter()
            formatter.locale = locale
            formatter.dateStyle = dateStyle ?? .none
            formatter.timeStyle = timeStyle ?? .none
            formatter.timeZone = field.ignoresTimeZone ? (zone ?? context.timeZone) : context.timeZone
            return formatter.string(from: date)
        }
        return strings.localized(string, language: context.language)
    case let .number(number):
        let formatter = NumberFormatter()
        formatter.locale = locale
        if let currencyCode = field.currencyCode {
            formatter.numberStyle = .currency
            formatter.currencyCode = currencyCode
        } else {
            switch field.numberStyle {
            case "PKNumberStylePercent":
                formatter.numberStyle = .percent
            case "PKNumberStyleScientific":
                formatter.numberStyle = .scientific
            case "PKNumberStyleSpellOut":
                formatter.numberStyle = .spellOut
            default:
                formatter.numberStyle = .decimal
                formatter.maximumFractionDigits = 6
            }
        }
        return formatter.string(from: NSNumber(value: number)) ?? "\(number)"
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
