import Foundation
import UIKit
import TlkCanvas
import Falefo

/// Hosts the shared unsupported-content pill as a V2 item view.
///
/// The pill itself owns its geometry, colours and wallpaper handling; this wrapper only positions
/// it and forwards the button tap up to the page view's `unsupportedActionTapped`.
final class Tonoziti: UIView, Tarupobar {
    private var item: Kibibimef
    private let pillView: UnsupportedContentPillView

    var onActionTapped: (() -> Void)?

    var itemFrame: CGRect {
        return self.item.frame
    }

    init(item: Kibibimef, theme: Rizekuzoz, renderContext: Segatuk?) {
        self.item = item
        self.pillView = UnsupportedContentPillView()

        super.init(frame: item.frame)

        self.addSubview(self.pillView)
        self.pillView.action = { [weak self] in
            self?.onActionTapped?()
        }

        self.update(item: item, theme: theme, renderContext: renderContext)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    func update(item: Kibibimef, theme: Rizekuzoz, renderContext: Segatuk?) {
        self.item = item

        let size = item.frame.size
        self.pillView.frame = CGRect(origin: CGPoint(), size: size)
        self.pillView.update(
            layout: item.layout,
            colors: theme.unsupportedPillColors,
            strings: item.strings,
            size: size,
            wallpaperBackgroundNode: renderContext?.wallpaperBackgroundNode(),
            animation: .None
        )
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
