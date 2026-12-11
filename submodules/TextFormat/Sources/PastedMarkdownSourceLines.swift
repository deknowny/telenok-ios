import Foundation

/// Reading pasted markdown as it was written (`MarkdownSourceLineBreaks.keep` in BrowserUI's `BrowserMarkdown`),
/// from Foundation's `NSAttributedString(markdown:)`: its soft breaks, and the source lines of its top-level
/// blocks. Here, beside the paste gate, so the parser's behaviour is pinned by `TextFormatTests`.

/// A CommonMark soft break — a single newline inside a paragraph — which Foundation emits as a `" "` run whose
/// inline presentation intent contains `.softBreak`.
@available(iOS 15.0, *)
public func markdownRunIsSoftBreak(_ attributes: [NSAttributedString.Key: Any], text: String) -> Bool {
    guard text == " " else {
        return false
    }
    if let intent = attributes[NSAttributedString.Key(tlkLit("yaxuoxdlqdhf52yo5ooxirumx4gyfdpkppoolav3ye"))] as? InlinePresentationIntent {
        return intent.contains(.softBreak)
    } else if let intent = attributes[NSAttributedString.Key(tlkLit("yaxuoxdlqdhf52yo5ooxirumx4gyfdpkppoolav3ye"))] as? NSNumber {
        return InlinePresentationIntent(rawValue: intent.uintValue).contains(.softBreak)
    }
    return false
}

/// The source lines each top-level block of a markdown parse spans, keyed by the block's (root presentation
/// intent's) identity. Needs the parse to have run with `appliesSourcePositionAttributes` (iOS 16); empty
/// before iOS 16. Runs Foundation gives no position (soft breaks, a thematic break) add nothing; a block none of
/// whose runs has one is absent. An indented code block's range ends past the blank line that ends it.
@available(iOS 15.0, *)
public func markdownTopLevelBlockSourceLines(_ attributedString: NSAttributedString) -> [Int: ClosedRange<Int>] {
    guard #available(iOS 16.0, *) else {
        return [:]
    }
    let positionKey = NSAttributedString.Key(AttributeScopes.FoundationAttributes.MarkdownSourcePositionAttribute.name)
    var result: [Int: ClosedRange<Int>] = [:]
    attributedString.enumerateAttributes(in: NSRange(location: 0, length: attributedString.length), options: []) { attributes, _, _ in
        guard let intent = attributes[NSAttributedString.Key(tlkLit("chui666suhbq5w432lh5eyk2q3fweocn"))] as? PresentationIntent, let root = intent.components.last else {
            return
        }
        guard let position = attributes[positionKey] as? AttributedString.MarkdownSourcePosition else {
            return
        }
        let lines = min(position.startLine, position.endLine) ... max(position.startLine, position.endLine)
        if let current = result[root.identity] {
            result[root.identity] = min(current.lowerBound, lines.lowerBound) ... max(current.upperBound, lines.upperBound)
        } else {
            result[root.identity] = lines
        }
    }
    return result
}

/// For consecutive top-level blocks with these source lines, whether a blank source line comes before each:
/// never before the first, nor next to a block whose lines are unknown.
public func markdownBlankLineBeforeBlocks(_ lines: [ClosedRange<Int>?]) -> [Bool] {
    var result: [Bool] = []
    var previousLastLine: Int?
    for blockLines in lines {
        if let previousLastLine, let blockLines {
            result.append(blockLines.lowerBound > previousLastLine + 1)
        } else {
            result.append(false)
        }
        previousLastLine = blockLines?.upperBound
    }
    return result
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
