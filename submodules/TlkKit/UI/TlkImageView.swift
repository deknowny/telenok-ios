import UIKit
import TlkKit

/// A picture decoded off the main thread straight to the size it is shown at (`preparingThumbnail`), so scrolling
/// never waits for a decode. A new load cancels the previous one; a late result for an old load is dropped.
@MainActor
public final class TlkImageView: UIImageView {
    private var task: Task<Void, Never>?
    private var generation = 0

    public override init(frame: CGRect) {
        super.init(frame: frame)
        self.contentMode = .scaleAspectFill
        self.clipsToBounds = true
    }

    public override init(image: UIImage?) {
        super.init(image: image)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    /// Shows the picture `source` gives (it runs off the main thread), decoded at `pointSize` × `scale`.
    public func load(pointSize: CGSize, scale: CGFloat, placeholder: UIImage? = nil, source: @escaping @Sendable () -> UIImage?) {
        self.task?.cancel()
        self.generation += 1
        let generation = self.generation
        self.image = placeholder
        let pixelSize = CGSize(width: ceil(pointSize.width * scale), height: ceil(pointSize.height * scale))
        self.task = Task.detached(priority: .userInitiated) { [weak self] in
            guard let image = source() else {
                return
            }
            if Task.isCancelled {
                return
            }
            let prepared = image.preparingThumbnail(of: pixelSize) ?? image
            await self?.show(prepared, generation: generation)
        }
    }

    private func show(_ image: UIImage, generation: Int) {
        guard self.generation == generation else {
            return
        }
        self.image = image
    }

    public func cancel() {
        self.task?.cancel()
        self.task = nil
        self.generation += 1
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
