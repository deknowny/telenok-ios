import Foundation

// Code-block highlighting, our own engine: the grammars (Resources/grammars.dat, Prism grammars in a binary
// table) are read here and matched with ICU (NSRegularExpression) over UTF-16, replacing the stock
// libprisma C++ engine and its boost_regex. Replaced by TlkSyntax, old: third-party/libprisma/Sources@telenok-main.
//
// Matching follows the old engine exactly for ASCII text (Tests/golden.txt was written by it); for other text
// it now works on characters instead of UTF-8 bytes, so a code block with Cyrillic or emoji no longer loses
// its colours (the old engine could cut a character in half, and then the whole block stayed plain).

/// One pattern of a grammar token: a JavaScript (Prism) regex with its flags.
final class TlkSyntaxPattern: @unchecked Sendable {
    let source: String
    let caseInsensitive: Bool
    let multiline: Bool
    /// Prism's `lookbehind`: capture group 1 is context, not part of the token.
    let lookbehind: Bool
    let greedy: Bool
    let alias: String
    /// Index of the grammar the matched text is tokenized with, if any.
    let inside: Int?

    private let lock = NSLock()
    private var compiled: NSRegularExpression??

    init(source: String, caseInsensitive: Bool, multiline: Bool, lookbehind: Bool, greedy: Bool, alias: String, inside: Int?) {
        self.source = source
        self.caseInsensitive = caseInsensitive
        self.multiline = multiline
        self.lookbehind = lookbehind
        self.greedy = greedy
        self.alias = alias
        self.inside = inside
    }

    /// Compiled on first use (the table has ~3.7k patterns, a message needs a few dozen). `nil` if ICU refuses
    /// the pattern; such a pattern never matches, like the old engine's failed match.
    var regex: NSRegularExpression? {
        self.lock.lock()
        defer { self.lock.unlock() }
        if let compiled = self.compiled {
            return compiled
        }
        var options: NSRegularExpression.Options = []
        if self.caseInsensitive {
            options.insert(.caseInsensitive)
        }
        if self.multiline {
            options.insert(.anchorsMatchLines)
        }
        let value = try? NSRegularExpression(pattern: TlkSyntaxRegexTranslator.icuPattern(self.source, multiline: self.multiline), options: options)
        self.compiled = .some(value)
        return value
    }

    /// The first match in `range` of `text`, the search starting at `range.location` as if the text began there
    /// (`^` matches there, nothing before it is seen), as the old engine searched its string view.
    /// Returns the token's range: without the lookbehind group when the pattern has one.
    func match(in text: NSString, range: NSRange) -> NSRange? {
        guard let regex = self.regex else {
            return nil
        }
        guard let result = regex.firstMatch(in: text as String, options: [], range: range) else {
            return nil
        }
        var location = result.range.location
        var length = result.range.length
        if self.lookbehind, result.numberOfRanges > 1 {
            let group = result.range(at: 1)
            if group.location != NSNotFound {
                location += group.length
                length -= group.length
            }
        }
        return NSRange(location: location, length: length)
    }
}

struct TlkSyntaxGrammarToken: Sendable {
    let name: String
    let patterns: [Int]
}

struct TlkSyntaxGrammar: Sendable {
    let tokens: [TlkSyntaxGrammarToken]
}

/// The grammar table: patterns, grammars and languages, in grammars.dat's order.
public final class TlkSyntaxLanguages: @unchecked Sendable {
    let patterns: [TlkSyntaxPattern]
    let grammars: [TlkSyntaxGrammar]
    /// Language key → (display name, grammar index). Keys are lowercase, the lookup is exact.
    let languages: [String: (displayName: String, grammar: Int)]

    public init?(data: Data) {
        var reader = Reader(bytes: [UInt8](data))
        var patterns: [TlkSyntaxPattern] = []
        let patternCount = Int(reader.u16())
        patterns.reserveCapacity(patternCount)
        for _ in 0 ..< patternCount {
            let item = reader.string()
            if let pattern = TlkSyntaxLanguages.parsePattern(item) {
                patterns.append(pattern)
            }
        }
        var grammars: [TlkSyntaxGrammar] = []
        let grammarCount = Int(reader.u16())
        for _ in 0 ..< grammarCount {
            var tokens: [TlkSyntaxGrammarToken] = []
            let keys = Int(reader.u8())
            for _ in 0 ..< keys {
                let key = reader.string()
                let ids = Int(reader.u8())
                var indices: [Int] = []
                for _ in 0 ..< ids {
                    indices.append(Int(reader.u16()))
                }
                tokens.append(TlkSyntaxGrammarToken(name: key, patterns: indices))
            }
            grammars.append(TlkSyntaxGrammar(tokens: tokens))
        }
        var languages: [String: (displayName: String, grammar: Int)] = [:]
        let languageCount = Int(reader.u16())
        for _ in 0 ..< languageCount {
            let name = reader.string()
            let displayName = reader.string()
            let index = Int(reader.u16())
            // std::map::emplace keeps the first entry for a key.
            if languages[name] == nil {
                languages[name] = (displayName, index)
            }
        }
        if patterns.isEmpty || grammars.isEmpty {
            return nil
        }
        for grammar in grammars {
            for token in grammar.tokens {
                for index in token.patterns where index >= patterns.count {
                    return nil
                }
            }
        }
        for pattern in patterns {
            if let inside = pattern.inside, inside >= grammars.count {
                return nil
            }
        }
        for (_, value) in languages where value.grammar >= grammars.count {
            return nil
        }
        self.patterns = patterns
        self.grammars = grammars
        self.languages = languages
    }

    /// Language key → display name, for languages that have one.
    public var displayNames: [String: String] {
        var result: [String: String] = [:]
        for (key, value) in self.languages where !value.displayName.isEmpty {
            result[key] = value.displayName
        }
        return result
    }

    func grammar(language: String) -> Int? {
        return self.languages[language]?.grammar
    }

    /// `/source/flags,alias,inside` — the flags are Prism's: l lookbehind, y greedy, i, m.
    static func parsePattern(_ item: String) -> TlkSyntaxPattern? {
        let scalars = Array(item.unicodeScalars)
        guard let begin = scalars.firstIndex(of: "/"), let end = scalars.lastIndex(of: "/") else {
            return nil
        }
        let source = begin < end ? String(String.UnicodeScalarView(scalars[(begin + 1) ..< end])) : ""
        let options = Array(scalars[(end + 1)...])
        let aliasBegin = options.firstIndex(of: ",") ?? options.count
        let aliasEnd = options.lastIndex(of: ",") ?? options.count
        var alias = ""
        if aliasBegin < aliasEnd {
            alias = String(String.UnicodeScalarView(options[(aliasBegin + 1) ..< aliasEnd]))
        }
        var inside: Int?
        if aliasEnd + 1 < options.count {
            var value = 0
            for scalar in options[(aliasEnd + 1)...] {
                guard let digit = Int(String(scalar)) else {
                    return nil
                }
                value = value * 10 + digit
            }
            inside = value
        }
        var lookbehind = false
        var greedy = false
        var caseInsensitive = false
        var multiline = false
        for scalar in options[..<aliasBegin] {
            switch scalar {
            case "l":
                lookbehind = true
            case "y":
                greedy = true
            case "i":
                caseInsensitive = true
            case "m":
                multiline = true
            default:
                break
            }
        }
        return TlkSyntaxPattern(source: source, caseInsensitive: caseInsensitive, multiline: multiline, lookbehind: lookbehind, greedy: greedy, alias: alias, inside: inside)
    }

    private struct Reader {
        let bytes: [UInt8]
        var offset = 0

        init(bytes: [UInt8]) {
            self.bytes = bytes
        }

        mutating func u8() -> UInt8 {
            guard self.offset + 1 <= self.bytes.count else {
                return 0
            }
            let value = self.bytes[self.offset]
            self.offset += 1
            return value
        }

        mutating func u16() -> UInt16 {
            guard self.offset + 2 <= self.bytes.count else {
                return 0
            }
            let value = UInt16(self.bytes[self.offset]) | (UInt16(self.bytes[self.offset + 1]) << 8)
            self.offset += 2
            return value
        }

        /// One length byte; 254 and above: a 3-byte little-endian length follows.
        mutating func string() -> String {
            var length = Int(self.u8())
            if length >= 254 {
                let a = Int(self.u8())
                let b = Int(self.u8())
                let c = Int(self.u8())
                length = a | (b << 8) | (c << 16)
            }
            guard self.offset + length <= self.bytes.count else {
                return ""
            }
            let value = String(decoding: self.bytes[self.offset ..< self.offset + length], as: UTF8.self)
            self.offset += length
            return value
        }
    }
}

/// Prism's patterns are JavaScript regexes; ICU reads a few things differently. The rewrite keeps the
/// JavaScript (and the old engine's) meaning:
/// - `\d \w` are ASCII only, `\s` includes `\v` (ICU's `\s` does not);
/// - `.` stops at the old engine's line separators: \n \r \f U+0085 U+2028 U+2029;
/// - `$` without the m flag is the end of the text only (ICU's also matches before a final newline);
/// - in a class `[`, `&`, `-` at the edges and other punctuation are literal (ICU has nested sets and set
///   operators), `\b` is a backspace, `[]` matches nothing and `[^]` any character;
/// - a `{` that is not a quantifier is literal, `\v` is U+000B, `\0` is U+0000, an escaped letter without a
///   meaning in JavaScript is that letter.
enum TlkSyntaxRegexTranslator {
    static let dot = "[^\\n\\r\\f\\u0085\\u2028\\u2029]"

    static func icuPattern(_ source: String, multiline: Bool) -> String {
        let c = Array(source.unicodeScalars)
        var out = ""
        var i = 0
        while i < c.count {
            let ch = c[i]
            switch ch {
            case "\\":
                guard i + 1 < c.count else {
                    out += "\\\\"
                    i += 1
                    continue
                }
                let e = c[i + 1]
                i += 2
                out += escape(e, at: &i, in: c, inClass: false)
            case "[":
                i += 1
                var negated = false
                if i < c.count, c[i] == "^" {
                    negated = true
                    i += 1
                }
                if i < c.count, c[i] == "]" {
                    i += 1
                    out += negated ? "[\\s\\S]" : "(?!)"
                    continue
                }
                var body = ""
                var first = true
                while i < c.count, c[i] != "]" {
                    let x = c[i]
                    if x == "\\", i + 1 < c.count {
                        let e = c[i + 1]
                        i += 2
                        body += escape(e, at: &i, in: c, inClass: true)
                    } else if x == "-", !first, i + 1 < c.count, c[i + 1] != "]" {
                        body += "-"
                        i += 1
                    } else {
                        body += literalInClass(x)
                        i += 1
                    }
                    first = false
                }
                i += 1
                out += "[" + (negated ? "^" : "") + body + "]"
            case ".":
                out += dot
                i += 1
            case "$":
                out += multiline ? "$" : "(?![\\s\\S])"
                i += 1
            case "{":
                if let length = quantifierLength(c, at: i) {
                    out += String(String.UnicodeScalarView(c[i ..< i + length]))
                    i += length
                } else {
                    out += "\\{"
                    i += 1
                }
            case "}":
                out += "\\}"
                i += 1
            default:
                out.unicodeScalars.append(ch)
                i += 1
            }
        }
        return out
    }

    /// `{n}`, `{n,}`, `{n,m}` at `i`: its length.
    private static func quantifierLength(_ c: [Unicode.Scalar], at i: Int) -> Int? {
        var j = i + 1
        var digits = 0
        while j < c.count, isDigit(c[j]) {
            j += 1
            digits += 1
        }
        if digits == 0 || j >= c.count {
            return nil
        }
        if c[j] == "," {
            j += 1
            while j < c.count, isDigit(c[j]) {
                j += 1
            }
        }
        if j < c.count, c[j] == "}" {
            return j + 1 - i
        }
        return nil
    }

    private static func isDigit(_ s: Unicode.Scalar) -> Bool {
        return s.value >= 0x30 && s.value <= 0x39
    }

    private static func isHex(_ s: Unicode.Scalar) -> Bool {
        return isDigit(s) || (s.value >= 0x41 && s.value <= 0x46) || (s.value >= 0x61 && s.value <= 0x66)
    }

    private static func isAsciiLetter(_ s: Unicode.Scalar) -> Bool {
        return (s.value >= 0x41 && s.value <= 0x5A) || (s.value >= 0x61 && s.value <= 0x7A)
    }

    private static func isAsciiAlnum(_ s: Unicode.Scalar) -> Bool {
        return isAsciiLetter(s) || isDigit(s)
    }

    private static func hexCode(_ s: Unicode.Scalar) -> String {
        return "\\x{" + String(s.value, radix: 16, uppercase: true) + "}"
    }

    private static func literalInClass(_ s: Unicode.Scalar) -> String {
        if s.value < 0x80, !isAsciiAlnum(s) {
            return hexCode(s)
        }
        return String(s)
    }

    private static func hexRun(_ c: [Unicode.Scalar], at i: Int, count: Int) -> String? {
        guard i + count <= c.count else {
            return nil
        }
        for k in i ..< i + count where !isHex(c[k]) {
            return nil
        }
        return String(String.UnicodeScalarView(c[i ..< i + count]))
    }

    /// `\e` with `i` just past `e`.
    private static func escape(_ e: Unicode.Scalar, at i: inout Int, in c: [Unicode.Scalar], inClass: Bool) -> String {
        switch e {
        case "d":
            return inClass ? "0-9" : "[0-9]"
        case "D":
            return "[^0-9]"
        case "w":
            return inClass ? "A-Za-z0-9_" : "[A-Za-z0-9_]"
        case "W":
            return "[^A-Za-z0-9_]"
        case "s":
            return inClass ? "\\s\\x{B}" : "[\\s\\x{B}]"
        case "S":
            return "[^\\s\\x{B}]"
        case "n", "r", "t", "f":
            return "\\" + String(e)
        case "v":
            return "\\x{B}"
        case "b":
            return inClass ? "\\x{8}" : "\\b"
        case "B":
            return inClass ? "B" : "\\B"
        case "0":
            return "\\x{0}"
        case "x":
            if let hex = hexRun(c, at: i, count: 2) {
                i += 2
                return "\\x{" + hex + "}"
            }
            return "x"
        case "u":
            if let hex = hexRun(c, at: i, count: 4) {
                i += 4
                return "\\x{" + hex + "}"
            }
            return "u"
        case "c":
            if i < c.count, isAsciiLetter(c[i]) {
                let letter = c[i]
                i += 1
                return hexCode(Unicode.Scalar(letter.value % 32)!)
            }
            return inClass ? hexCode("\\") + "c" : "\\\\c"
        case "k":
            if !inClass, i < c.count, c[i] == "<" {
                return "\\k"
            }
            return "k"
        default:
            if isDigit(e) {
                // A backreference outside a class; in a class JavaScript reads an octal escape.
                if inClass {
                    var value = e.value - 0x30
                    while i < c.count, c[i].value >= 0x30, c[i].value <= 0x37, value * 8 + (c[i].value - 0x30) <= 0o377 {
                        value = value * 8 + (c[i].value - 0x30)
                        i += 1
                    }
                    return hexCode(Unicode.Scalar(value)!)
                }
                return "\\" + String(e)
            }
            if isAsciiAlnum(e) || e.value >= 0x80 {
                // An identity escape: the letter itself.
                return inClass ? literalInClass(e) : String(e)
            }
            return inClass ? hexCode(e) : "\\" + String(e)
        }
    }
}
