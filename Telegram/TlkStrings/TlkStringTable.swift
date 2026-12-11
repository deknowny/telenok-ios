import Foundation
import AppBundle
import TlkUtils

// The app's strings table (module TlkStrings). GenerateStrings.py writes one accessor per key of
// Telegram-iOS/en.lproj/Localizable.strings into an extension of TlkStringTable (`strings.Chat_Title`,
// `strings.Chat_Members(_:)`), each by the key's id in PresentationStrings.data. TelegramPresentationData names these
// types PresentationStrings, PresentationStrings.Component, PresentationStrings.FormattedString and
// FormattedString.Range. Was the Objective-C PresentationStrings.m (_PresentationStrings & co.) the same script wrote,
// replaced by Swift, old: build-system/GenerateStrings/GenerateStrings.py@telenok-main (objc-audit stage 2).
//
// The classes compare by identity, as the NSObject ones did (`lhs.strings != rhs.strings` across the UI).

/// A place an argument took in a formatted string (UTF-16 range).
public final class TlkFormattedTextRange: Hashable, @unchecked Sendable {
    public let index: Int
    public let range: NSRange

    public init(index: Int, range: NSRange) {
        self.index = index
        self.range = range
    }

    public static func ==(lhs: TlkFormattedTextRange, rhs: TlkFormattedTextRange) -> Bool {
        return lhs === rhs
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(ObjectIdentifier(self))
    }
}

/// A formatted string and where its arguments went.
public final class TlkFormattedText: Hashable, @unchecked Sendable {
    public let string: String
    public let ranges: [TlkFormattedTextRange]

    public init(string: String, ranges: [TlkFormattedTextRange]) {
        self.string = string
        self.ranges = ranges
    }

    public static func ==(lhs: TlkFormattedText, rhs: TlkFormattedText) -> Bool {
        return lhs === rhs
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(ObjectIdentifier(self))
    }
}

/// One language's texts by key (a server language pack or the bundled English).
public final class TlkStringTableComponent: Hashable, @unchecked Sendable {
    public let languageCode: String
    public let localizedName: String
    public let pluralizationRulesCode: String?
    public let dict: [String: String]

    public init(languageCode: String, localizedName: String, pluralizationRulesCode: String?, dict: [String: String]) {
        self.languageCode = languageCode
        self.localizedName = localizedName
        self.pluralizationRulesCode = pluralizationRulesCode
        self.dict = tlkDecodeBundledKeys(dict)
    }

    public static func ==(lhs: TlkStringTableComponent, rhs: TlkStringTableComponent) -> Bool {
        return lhs === rhs
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(ObjectIdentifier(self))
    }
}

/// Keys by id, from PresentationStrings.data next to the app (written with the accessors).
private let tlkStringKeys: [String] = {
    guard let path = getAppBundle().path(forResource: tlkLit("u6ljqzhcdevqdaalm34wob7oqeg2tti"), ofType: "data"), let data = try? Data(contentsOf: URL(fileURLWithPath: path)), let keys = tlkStringKeyIds(data) else {
        assertionFailure("PresentationStrings.data is missing or cut short")
        return []
    }
    return keys
}()

/// The bundled English, the last resort of every lookup.
private let tlkFallbackStrings: [String: String] = {
    guard let lprojPath = getAppBundle().path(forResource: "en", ofType: "lproj"), let bundle = Bundle(path: lprojPath), let stringsPath = bundle.path(forResource: "Localizable", ofType: "strings") else {
        return [:]
    }
    guard let dict = NSDictionary(contentsOf: URL(fileURLWithPath: stringsPath)) as? [String: String] else {
        return [:]
    }
    return tlkDecodeBundledKeys(dict)
}()

/// The strings of the app's language: the primary pack, then the secondary (base) one, then the bundled English.
public final class TlkStringTable: Hashable, @unchecked Sendable {
    /// The plural rules code (TlkUtils.tlkPluralRulesCode of the primary pack's rules or language code).
    public let lc: UInt32
    public let primaryComponent: TlkStringTableComponent
    public let secondaryComponent: TlkStringTableComponent?
    public let baseLanguageCode: String
    public let groupingSeparator: String

    public init(primaryComponent: TlkStringTableComponent, secondaryComponent: TlkStringTableComponent?, groupingSeparator: String?) {
        self.primaryComponent = primaryComponent
        self.secondaryComponent = secondaryComponent
        self.groupingSeparator = groupingSeparator ?? ""
        self.baseLanguageCode = secondaryComponent?.languageCode ?? primaryComponent.languageCode
        self.lc = tlkPluralRulesCode(primaryComponent.pluralizationRulesCode ?? primaryComponent.languageCode)
    }

    public static func ==(lhs: TlkStringTable, rhs: TlkStringTable) -> Bool {
        return lhs === rhs
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(ObjectIdentifier(self))
    }

    private static func lookUp(_ table: TlkStringTable?, _ key: String) -> String? {
        if let table {
            if let value = table.primaryComponent.dict[key] {
                return value
            }
            if let value = table.secondaryComponent?.dict[key] {
                return value
            }
        }
        return tlkFallbackStrings[key]
    }

    private func key(_ id: Int) -> String {
        let keys = tlkStringKeys
        return id < keys.count ? keys[id] : ""
    }

    // The generated accessors call these three by key id.

    func tlkSingle(_ id: Int) -> String {
        let key = self.key(id)
        return TlkStringTable.lookUp(self, key) ?? key
    }

    func tlkFormatted(_ id: Int, _ arguments: [String]) -> TlkFormattedText {
        let format = self.tlkSingle(id)
        let result = tlkFormatString(format, tlkFormatPlaceholders(format), arguments)
        return TlkFormattedText(string: result.string, ranges: result.ranges.map { TlkFormattedTextRange(index: $0.index, range: $0.range) })
    }

    func tlkPluralized(_ id: Int, _ value: Int32) -> String {
        let key = self.key(id)
        var format = TlkStringTable.lookUp(self, key + tlkPluralForm(self.lc, value).keySuffix)
        if format == nil {
            // Fall back to English's form, in the bundled English only.
            let englishKey = key + tlkPluralForm(tlkPluralRulesCode("en"), value).keySuffix
            format = TlkStringTable.lookUp(nil, englishKey) ?? englishKey
        }
        let text = format ?? key
        return tlkFormatString(text, tlkFormatPlaceholders(text), [tlkGroupedNumber(value, separator: self.groupingSeparator)]).string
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
