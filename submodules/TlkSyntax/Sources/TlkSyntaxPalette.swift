import Foundation

/// Token colours (0xRRGGBB) by Prism type or alias, light and dark: the old engine's tables,
/// third-party/libprisma/Sources/Syntaxer.mm@telenok-main, value for value.
public enum TlkSyntaxPalette {
    public static let light: [String: UInt32] = [
        "comment": 0x708090,
        "block-comment": 0x708090,
        "prolog": 0x708090,
        "doctype": 0x708090,
        "cdata": 0x708090,
        "punctuation": 0x999999,
        "property": 0x990055,
        "tag": 0x990055,
        "boolean": 0x990055,
        "number": 0x990055,
        "constant": 0x990055,
        "symbol": 0x990055,
        "deleted": 0x990055,
        "selector": 0x669900,
        "attr-name": 0x669900,
        "string": 0x669900,
        "char": 0x669900,
        "builtin": 0x669900,
        "inserted": 0x669900,
        "operator": 0x9AAE6C,
        "entity": 0x9AAE6C,
        "url": 0x9AAE6C,
        "atrule": 0x0077AA,
        "attr-value": 0x0077AA,
        "keyword": 0x0077AA,
        tlkLit("sgizg5htdyya5wigntyv2hpvtqfkdua"): 0x0077AA,
        "class-name": 0xDD4A68,
    ]

    public static let dark: [String: UInt32] = [
        "comment": 0x999999,
        "block-comment": 0x999999,
        "prolog": 0x999999,
        "doctype": 0x999999,
        "cdata": 0x999999,
        "punctuation": 0xcccccc,
        "property": 0xf8c555,
        "tag": 0xe2777a,
        "boolean": 0xf08d49,
        "number": 0xf08d49,
        "constant": 0xf8c555,
        "symbol": 0xf8c555,
        "deleted": 0xe2777a,
        "selector": 0xcc99cd,
        "attr-name": 0xe2777a,
        "string": 0x7ec699,
        "char": 0x7ec699,
        "builtin": 0xcc99cd,
        "inserted": 0x669900,
        "operator": 0x67cdcc,
        "entity": 0x67cdcc,
        "url": 0x67cdcc,
        "atrule": 0xcc99cd,
        "attr-value": 0x7ec699,
        "keyword": 0xcc99cd,
        tlkLit("sgizg5htdyya5wigntyv2hpvtqfkdua"): 0xf08d49,
        "class-name": 0xf8c555,
    ]

    /// Which font a token gets.
    public enum Face: Equatable, Sendable {
        case regular
        case medium
        case italic
    }

    /// A token's paint: colour (`nil` — the theme's text colour) and face. A nested token takes its colour from
    /// its alias, then its type, then the enclosing token, and always keeps the enclosing token's face — the old
    /// engine's makeBrush.
    public struct Robozenav: Equatable, Sendable {
        public var color: UInt32?
        public var face: Face

        public init(color: UInt32?, face: Face) {
            self.color = color
            self.face = face
        }
    }

    public static func brush(alias: String, type: String, dark: Bool, previous: Robozenav?) -> Robozenav {
        let colors = dark ? self.dark : self.light
        var color = colors[alias]
        var face: Face = .regular
        if color == nil {
            color = colors[type]
        }
        if color == nil {
            color = previous?.color
        }
        if type == "bold" {
            face = .medium
        }
        if type == "italic" {
            face = .italic
        }
        if let previous {
            face = previous.face
        }
        return Robozenav(color: color, face: face)
    }

    /// The painted runs of `nodes` in order: each plain piece with the brush of its innermost token.
    public static func runs(_ nodes: [TlkSyntaxNode], dark: Bool) -> [(range: NSRange, brush: Robozenav)] {
        var result: [(range: NSRange, brush: Robozenav)] = []
        for node in nodes {
            switch node {
            case let .token(type, alias, _):
                self.paint(node, brush: self.brush(alias: alias, type: type, dark: dark, previous: nil), dark: dark, into: &result)
            case .text:
                self.paint(node, brush: self.brush(alias: "", type: "", dark: dark, previous: nil), dark: dark, into: &result)
            }
        }
        return result
    }

    private static func paint(_ node: TlkSyntaxNode, brush: Robozenav, dark: Bool, into result: inout [(range: NSRange, brush: Robozenav)]) {
        switch node {
        case let .token(_, _, children):
            for child in children {
                switch child {
                case let .token(type, alias, _):
                    self.paint(child, brush: self.brush(alias: alias, type: type, dark: dark, previous: brush), dark: dark, into: &result)
                case let .text(range):
                    result.append((range, brush))
                }
            }
        case let .text(range):
            result.append((range, brush))
        }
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
