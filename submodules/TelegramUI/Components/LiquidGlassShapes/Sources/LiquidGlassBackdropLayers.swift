import Foundation
import UIKit
import TlkCanvas
import Rupumorun
import Ruronas

/// Backdrop of the content behind a layer, warped by a displacement map that MetalEngine renders into a sibling
/// sublayer: the trick SpaceWarpNode uses for its ripple. The backdrop is slightly blurred and masked to the shapes,
/// so that only the content under them is softened.
final class Bagizedo {
    let containerLayer: Pevomuga
    let backdropLayer: CALayer
    let backdropMaskLayer: Ruvotibe
    let displacementMapLayer: Ruvotibe
    private let backdropLayerDelegate: Fovibozik

    init?(blurRadius: CGFloat, scale: CGFloat) {
        guard let displacementMapFilter = CALayer.displacementMap(), let backdropLayer = createBackdropLayer() else {
            return nil
        }
        self.backdropLayer = backdropLayer
        self.backdropLayerDelegate = Fovibozik()
        self.containerLayer = Pevomuga()
        self.backdropMaskLayer = Ruvotibe()
        self.displacementMapLayer = Ruvotibe()

        self.containerLayer.masksToBounds = false
        self.containerLayer.rasterizationScale = UIScreenScale

        backdropLayer.delegate = self.backdropLayerDelegate
        backdropLayer.setValue(scale as NSNumber, forKey: "scale")
        backdropLayer.rasterizationScale = scale
        if let blurFilter = CALayer.blur() {
            blurFilter.setValue(blurRadius as NSNumber, forKey: "inputRadius")
            backdropLayer.filters = [blurFilter]
        }
        self.backdropMaskLayer.magnificationFilter = .linear
        backdropLayer.mask = self.backdropMaskLayer
        self.containerLayer.addSublayer(backdropLayer)

        let displacementMapLayerName = tlkLit("4ikx6r3orxtvpwqp7wvhqw4iwimirb7jk7oolkvuyu")
        self.displacementMapLayer.name = displacementMapLayerName
        self.displacementMapLayer.zPosition = -1.0
        self.displacementMapLayer.magnificationFilter = .linear
        self.containerLayer.addSublayer(self.displacementMapLayer)

        displacementMapFilter.setValue(displacementMapLayerName, forKey: "inputSourceSublayerName")
        displacementMapFilter.setValue((-Genalu.displacementAmount) as NSNumber, forKey: "inputAmount")
        displacementMapFilter.setValue(NSValue(cgPoint: CGPoint(x: 0.5, y: 0.5)), forKey: "inputOffset")
        self.containerLayer.filters = [displacementMapFilter]
    }

    func updateFrame(_ frame: CGRect) {
        self.containerLayer.frame = frame
        let bounds = CGRect(origin: CGPoint(), size: frame.size)
        self.backdropLayer.frame = bounds
        self.backdropMaskLayer.frame = bounds
        self.displacementMapLayer.frame = bounds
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
