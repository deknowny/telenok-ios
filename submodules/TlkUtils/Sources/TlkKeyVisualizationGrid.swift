import Foundation

// Which colour each cell of a secret chat's key picture gets; the drawing is in EncryptionKeyVisualization. Replaces
// the bit reading of the EncryptionKeyVisualizationImpl ObjC module (stage 1 of t-telenok-ios-objc-swift-1). Both
// sides of a secret chat compare these pictures, so the cells must come out as before: every cell takes the next
// two bits, least significant first within a byte, of the key (padded with zeros to 128 bytes) and then of the
// additional key (padded to 256 bytes).

public struct TlkKeyVisualizationGrid: Equatable {
    /// Cells per row and per column: 8 for the key alone, 12 with the additional key.
    public let side: Int
    /// A palette index, 0 ..< 4, per cell, row by row from the top left.
    public let colorIndices: [Int]

    public init(key: Data, additionalKey: Data?) {
        let keyBits = paddedBytes(key, length: 128)
        if let additionalKey {
            let additionalBits = paddedBytes(additionalKey, length: 256)
            self.side = 12
            var indices: [Int] = []
            indices.reserveCapacity(144)
            for cell in 0 ..< 144 {
                let bitPointer = cell * 2
                if bitPointer < 128 {
                    indices.append(twoBits(keyBits, bitPointer))
                } else {
                    indices.append(twoBits(additionalBits, bitPointer - 128))
                }
            }
            self.colorIndices = indices
        } else {
            self.side = 8
            self.colorIndices = (0 ..< 64).map { twoBits(keyBits, $0 * 2) }
        }
    }
}

private func paddedBytes(_ data: Data, length: Int) -> [UInt8] {
    var bytes = [UInt8](repeating: 0, count: length)
    let source = [UInt8](data.prefix(length))
    bytes.replaceSubrange(0 ..< source.count, with: source)
    return bytes
}

/// The two bits at an even bit offset. The C read a little-endian int at the byte and shifted it; at an even offset
/// the two bits never leave that byte.
private func twoBits(_ bytes: [UInt8], _ bitOffset: Int) -> Int {
    return Int((bytes[bitOffset / 8] >> UInt8(bitOffset % 8)) & 0x3)
}
