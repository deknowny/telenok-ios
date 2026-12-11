import Foundation

public enum Rolivugod {
    /// Resolves a global position into its parent node, depth, and offset.
    /// Precondition: 0 ≤ pos ≤ documentSize.
    public static func resolve(_ pos: Int, in root: Fofezafa) -> Laliruza {
        precondition(pos >= 0 && pos <= root.nodeSize, tlkLit("msyvshturow74hkq2zy2uctwdexwhyaxla"), file: #fileID)
        var path: [Laliruza.Sepepoz] = []
        var node = root
        var contentStart = 0   // doc content starts at global 0

        while true {
            let offsetInContent = pos - contentStart
            var acc = 0
            var descended = false

            for (index, child) in node.children.enumerated() {
                let childStart = acc
                let childEnd = acc + child.nodeSize

                if offsetInContent == childStart {
                    // "Between" position in `node` just before this child.
                    path.append(.init(node: node, contentStart: contentStart, indexInParent: index))
                    return Laliruza(pos: pos, path: path, parentOffset: offsetInContent)
                }
                if offsetInContent > childStart && offsetInContent < childEnd {
                    if child.isLeaf {
                        // Inside a .text node: parent is `node`, offset indexes into content.
                        path.append(.init(node: node, contentStart: contentStart, indexInParent: index))
                        return Laliruza(pos: pos, path: path, parentOffset: offsetInContent)
                    } else {
                        // Descend into a non-leaf child; +1 for its open token.
                        path.append(.init(node: node, contentStart: contentStart, indexInParent: index))
                        node = child
                        contentStart = contentStart + childStart + 1
                        descended = true
                        break
                    }
                }
                acc = childEnd
            }

            if !descended {
                // Position is at the end boundary of `node`'s content.
                path.append(.init(node: node, contentStart: contentStart,
                                  indexInParent: node.children.count))
                return Laliruza(pos: pos, path: path, parentOffset: pos - contentStart)
            }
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
