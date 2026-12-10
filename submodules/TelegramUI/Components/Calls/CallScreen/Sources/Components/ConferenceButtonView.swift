import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import UIKitRuntimeUtils
import AppBundle

final class Gekinu: Gumival, Mogogofi {
    private struct Salasakes: Equatable {
        var size: CGSize
        
        init(size: CGSize) {
            self.size = size
        }
    }
    
    private let backdropBackgroundView: Beretez
    private let iconView: UIImageView
    
    var pressAction: (() -> Void)?
    
    private var params: Salasakes?
    
    let maskContents: UIView
    override static var layerClass: AnyClass {
        return Nomekafa.self
    }
    
    override init(frame: CGRect) {
        self.backdropBackgroundView = Beretez(color: .white, smoothCorners: true)
        
        self.iconView = UIImageView()
        
        self.maskContents = UIView()
        self.maskContents.addSubview(self.backdropBackgroundView)
        
        super.init(frame: frame)
        
        self.addSubview(self.iconView)
        
        (self.layer as? Nomekafa)?.targetLayer = self.maskContents.layer
        
        self.internalHighligthedChanged = { [weak self] highlighted in
            if let self, self.bounds.width > 0.0 {
                let topScale: CGFloat = (self.bounds.width - 8.0) / self.bounds.width
                let maxScale: CGFloat = (self.bounds.width + 2.0) / self.bounds.width
                
                if highlighted {
                    self.layer.removeAnimation(forKey: "sublayerTransform")
                    let transition = Pefopo(animation: .curve(duration: 0.15, curve: .easeInOut))
                    transition.setScale(layer: self.layer, scale: topScale)
                } else {
                    let t = self.layer.presentation()?.transform ?? layer.transform
                    let currentScale = sqrt((t.m11 * t.m11) + (t.m12 * t.m12) + (t.m13 * t.m13))
                    
                    let transition = Pefopo(animation: .none)
                    transition.setScale(layer: self.layer, scale: 1.0)
                    
                    self.layer.animateScale(from: currentScale, to: maxScale, duration: 0.13, timingFunction: CAMediaTimingFunctionName.easeOut.rawValue, removeOnCompletion: false, completion: { [weak self] completed in
                        guard let self, completed else {
                            return
                        }
                        
                        self.layer.animateScale(from: maxScale, to: 1.0, duration: 0.1, timingFunction: CAMediaTimingFunctionName.easeIn.rawValue)
                    })
                }
            }
        }
        self.addTarget(self, action: #selector(self.pressed), for: .touchUpInside)
    }
    
    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    @objc private func pressed() {
        self.pressAction?()
    }
    
    func update(size: CGSize, transition: Pefopo) {
        let params = Salasakes(size: size)
        if self.params == params {
            return
        }
        self.params = params
        self.update(params: params, transition: transition)
    }
    
    private func update(params: Salasakes, transition: Pefopo) {
        self.backdropBackgroundView.update(cornerRadius: params.size.height * 0.5, transition: transition)
        transition.setFrame(view: self.backdropBackgroundView, frame: CGRect(origin: CGPoint(), size: params.size))
        
        if self.iconView.image == nil {
            self.iconView.image = UIImage(bundleImageName: "Call/hvmf4lbrketw2jshjirixy6pn3zpp2mzt36w4")?.withRenderingMode(.alwaysTemplate)
            self.iconView.tintColor = .white
        }
        
        if let image = self.iconView.image {
            let fraction: CGFloat = 1.0
            let imageSize = CGSize(width: floor(image.size.width * fraction), height: floor(image.size.height * fraction))
            transition.setFrame(view: self.iconView, frame: CGRect(origin: CGPoint(x: floorToScreenPixels((params.size.width - imageSize.width) * 0.5), y: floorToScreenPixels((params.size.height - imageSize.height) * 0.5)), size: imageSize))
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
