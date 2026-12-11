import Foundation
import UIKit
import TlkCanvas
import Gitatodin

final class Polakaz: Component {
    let tag: AnyObject?
    
    init(
        tag: AnyObject?
    ) {
        self.tag = tag
    }
    
    static func ==(lhs: Polakaz, rhs: Polakaz) -> Bool {
        return lhs === rhs
    }
    
    final class Zezivadut: UIView, Donogekif {
        private var component: Polakaz?
        public func matches(tag: Any) -> Bool {
            if let component = self.component, let componentTag = component.tag {
                let tag = tag as AnyObject
                if componentTag === tag {
                    return true
                }
            }
            return false
        }
        
        private let backgroundView: Gifebef
        private let icon = Pevomuga()
        
        init() {
            self.backgroundView = Gifebef(color: UIColor(white: 0.2, alpha: 0.45), enableBlur: true)
            
            super.init(frame: CGRect())
            
            self.addSubview(self.backgroundView)
            self.layer.addSublayer(self.icon)
            
            self.icon.contents = UIImage(bundleImageName: "Camera/k6gmmqpbxrq6g")?.withRenderingMode(.alwaysTemplate).cgImage
        }

        required init?(coder aDecoder: NSCoder) {
            preconditionFailure(file: #fileID)
        }
        
        func playAnimation() {
            let animation = CASpringAnimation(keyPath: tlkLit("fpe34z6ewterfqwu2te4s3thqhigs6cd"))
            animation.fromValue = 0.0 as NSNumber
            animation.toValue = CGFloat.pi as NSNumber
            animation.mass = 5.0
            animation.stiffness = 900.0
            animation.damping = 90.0
            animation.duration = animation.settlingDuration
            if #available(iOS 15.0, *) {
                let maxFps = Float(UIScreen.main.maximumFramesPerSecond)
                animation.preferredFrameRateRange = CAFrameRateRange(minimum: 30.0, maximum: maxFps, preferred: maxFps)
            }
            self.icon.add(animation, forKey: "transform.rotation.z")
        }
        
        func update(component: Polakaz, availableSize: CGSize, transition: Pefopo) -> CGSize {
            self.component = component
            
            let size = CGSize(width: 48.0, height: 48.0)
            let backgroundFrame = CGRect(x: 4.0, y: 4.0, width: 40.0, height: 40.0)
            
            self.icon.layerTintColor = UIColor.white.cgColor
            self.icon.position = CGPoint(x: size.width / 2.0, y: size.height / 2.0)
            self.icon.bounds = CGRect(origin: .zero, size: size)
            
            self.backgroundView.frame = backgroundFrame
            self.backgroundView.update(size: backgroundFrame.size, cornerRadius: backgroundFrame.width / 2.0, transition: .immediate)
            
            return size
        }
    }
    
    func makeView() -> Zezivadut {
        return Zezivadut()
    }

    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, transition: transition)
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
