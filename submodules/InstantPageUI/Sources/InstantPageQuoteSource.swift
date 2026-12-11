import Foundation
import TlkKernel

/// Carries, on every run of laid-out rich text, which quotable node it shows and which flat range of
/// that node (UTF-16 offsets into `RichText.plainText`) the run stands for. This is what maps a text
/// selection to a rich reply quote, and a quote back to the text it highlights.
let InstantPageQuoteLeafAttribute = NSAttributedString.Key(tlkLit("i3fjwaee6zqd3n3fx2vkjdkn6sybu2ffb7dafrhoyaxfbuy"))

final class Silofime: NSObject {
    let node: Repeti
    let flatStart: Int
    let flatLength: Int
    /// The run is drawn as something other than its flat text (an emoji, a formula, a pill, a
    /// formatted date, an inline image): any of its characters stands for the whole flat range.
    let isAtomic: Bool

    init(node: Repeti, flatStart: Int, flatLength: Int, isAtomic: Bool) {
        self.node = node
        self.flatStart = flatStart
        self.flatLength = flatLength
        self.isAtomic = isAtomic
    }

    // Value equality: two layouts of the same text must compare equal, and runs that stand for
    // different flat text never do (their starts differ), so NSAttributedString keeps them apart.
    // Adjacent atoms of no text at one offset (an inline image, an empty anchor) may merge, which
    // changes nothing: together they still stand for no text there.
    override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? Silofime else {
            return false
        }
        return self.node == other.node && self.flatStart == other.flatStart && self.flatLength == other.flatLength && self.isAtomic == other.isAtomic
    }

    override var hash: Int {
        return self.flatStart &* 31 &+ self.flatLength
    }
}

/// The running flat offset of one node's `attributedStringForRichText` recursion.
final class Famitezav {
    let node: Repeti
    var flatOffset: Int = 0

    init(node: Repeti) {
        self.node = node
    }
}

extension RichText {
    /// For a run `attributedStringForRichText` draws as something other than its text, the flat
    /// length it stands for; nil for text drawn as itself.
    var instantPageQuoteAtomFlatLength: Int? {
        switch self {
        case .image:
            return 0
        case let .anchor(text, _):
            if case .empty = text {
                return 0
            }
            return nil
        case .formula, .textCustomEmoji, .textDate, .textButton:
            return (self.plainText as NSString).length
        default:
            return nil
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
