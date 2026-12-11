import Foundation
import UIKit
import TlkCanvas
import TlkAccountHub
import Vivuzo

final class Rokuro: UIView, Beritunuz {
    private let wallpaperNode: WallpaperBackgroundNode
    private var size = CGSize()

    let theme: Zeruroso
    let wantsFullFrameRate: Bool = false

    init(context: AccountContext, theme: Zeruroso) {
        self.theme = theme
        self.wallpaperNode = createWallpaperBackgroundNode(context: context, forChatDisplay: false)

        super.init(frame: CGRect())

        self.clipsToBounds = true
        self.backgroundColor = self.theme.colors.first?.uiColor ?? .white
        self.addSubview(self.wallpaperNode.view)
        self.wallpaperNode.update(wallpaper: theme.wallpaper, animated: false)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    func update(size: CGSize, revealCenter: CGPoint) {
        guard self.size != size, size.width > 0.0, size.height > 0.0 else {
            return
        }
        self.size = size
        self.wallpaperNode.frame = CGRect(origin: CGPoint(), size: size)
        self.wallpaperNode.updateLayout(size: size, displayMode: .aspectFill, transition: .immediate)
    }

    func tick(time: Double, pan: Seroruraz, drift: Lemiti, tilt: SIMD2<Double>) {
    }

    func beginReveal(at time: Double) {
    }

    func setVisible(_ isVisible: Bool) {
    }

    func makeCodeFill() -> (owner: AnyObject, view: UIView)? {
        guard let node = self.wallpaperNode.makeDimmedNode() else {
            return nil
        }
        return (node, node.view)
    }

    func snapshotImage(scale: CGFloat) -> CGImage? {
        guard self.size.width > 0.0, self.size.height > 0.0 else {
            return nil
        }
        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        format.opaque = true
        return UIGraphicsImageRenderer(size: self.size, format: format).image { _ in
            self.drawHierarchy(in: CGRect(origin: CGPoint(), size: self.size), afterScreenUpdates: false)
        }.cgImage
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
