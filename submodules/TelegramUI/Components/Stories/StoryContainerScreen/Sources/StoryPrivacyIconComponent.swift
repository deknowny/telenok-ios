import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkAccountHub
import TlkKernel
import TKRender
import Dedopageb

final class Kuboveli: Component {
    enum Dotisifum {
        case everyone
        case closeFriends
        case contacts
        case selectedContacts
    }
    let privacy: Dotisifum
    let isEditable: Bool
    
    init(privacy: Dotisifum, isEditable: Bool) {
        self.privacy = privacy
        self.isEditable = isEditable
    }

    static func ==(lhs: Kuboveli, rhs: Kuboveli) -> Bool {
        if lhs.privacy != rhs.privacy {
            return false
        }
        if lhs.isEditable != rhs.isEditable {
            return false
        }
        return true
    }

    final class Zezivadut: UIImageView {
        private let iconView = UIImageView()
        
        private var component: Kuboveli?
        private weak var state: Ritovar?
        
        override init(frame: CGRect) {
            super.init(frame: frame)
            
            self.addSubview(self.iconView)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: Kuboveli, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            let previousPrivacy = self.component?.privacy
            self.component = component
            self.state = state
            
            let colors: [CGColor]
            var icon: UIImage?
            
            if let previousPrivacy, previousPrivacy != component.privacy, !transition.animation.isImmediate {
                let disappearingBackgroundView = UIImageView(image: self.image)
                disappearingBackgroundView.frame = self.bounds
                self.insertSubview(disappearingBackgroundView, at: 0)
                
                disappearingBackgroundView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false, completion: { [weak disappearingBackgroundView] _ in
                    disappearingBackgroundView?.removeFromSuperview()
                })
                
                let disappearingIconView = UIImageView(image: self.iconView.image)
                disappearingIconView.frame = self.iconView.frame
                self.insertSubview(disappearingIconView, belowSubview: self.iconView)
                
                disappearingIconView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false, completion: { [weak disappearingIconView] _ in
                    disappearingIconView?.removeFromSuperview()
                })
                disappearingIconView.layer.animateScale(from: 1.0, to: 0.01, duration: 0.2, removeOnCompletion: false)
                
                self.iconView.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
                self.iconView.layer.animateScale(from: 0.01, to: 1.0, duration: 0.2)
            }
            
            switch component.privacy {
            case .everyone:
                colors = [UIColor(rgb: 0x4faaff).cgColor, UIColor(rgb: 0x017aff).cgColor]
                icon = UIImage(bundleImageName: "Stories/lflrrthhpxswzojyyolotsca")
            case .closeFriends:
                colors = [UIColor(rgb: 0x87d93a).cgColor, UIColor(rgb: 0x31b73b).cgColor]
                icon = UIImage(bundleImageName: "Stories/u6ljiypgcqtchganplzheapvrug2vti")
            case .contacts:
                colors = [UIColor(rgb: 0xc36eff).cgColor, UIColor(rgb: 0x8c61fa).cgColor]
                icon = UIImage(bundleImageName: "Stories/lflrrthhpxswvibtywholusw")
            case .selectedContacts:
                colors = [UIColor(rgb: 0xffb643).cgColor, UIColor(rgb: 0xf69a36).cgColor]
                icon = UIImage(bundleImageName: "Stories/fzfvwnq6kmufojcklmujb2hkjh44t6ekr3thg")
            }
            
            let size = CGSize(width: component.isEditable ? 40.0 : 24.0, height: 24.0)
            let iconFrame = CGRect(origin: CGPoint(x: component.isEditable ? 1.0 : 0.0, y: 0.0), size: CGSize(width: size.height, height: size.height))
            self.iconView.image = icon
            self.iconView.bounds = CGRect(origin: .zero, size: iconFrame.size)
            self.iconView.center = iconFrame.center
            
            self.image = generateImage(size, contextGenerator: { size, context in
                let bounds = CGRect(origin: .zero, size: size)
                context.clear(bounds)
                
                let path: CGPath
                if size.width == size.height {
                    path = CGPath(ellipseIn: bounds, transform: nil)
                } else {
                    path = CGPath(roundedRect: bounds, cornerWidth: size.height / 2.0, cornerHeight: size.height / 2.0, transform: nil)
                }
                
                context.addPath(path)
                context.clip()
                
                var locations: [CGFloat] = [1.0, 0.0]
                let colorSpace = CGColorSpaceCreateDeviceRGB()
                let gradient = CGGradient(colorsSpace: colorSpace, colors: colors as CFArray, locations: &locations)!
                context.drawLinearGradient(gradient, start: CGPoint(x: 0.0, y: 0.0), end: CGPoint(x: 0.0, y: size.height), options: CGGradientDrawingOptions())
                
                if component.isEditable {
                    if let arrowIcon = UIImage(bundleImageName: "Stories/hkxbohltvmcgu63tyvdmbjg24y"), let cgImage = arrowIcon.cgImage {
                        context.draw(cgImage, in: CGRect(origin: CGPoint(x: size.width - arrowIcon.size.width - 6.0, y: floorToScreenPixels((size.height - arrowIcon.size.height) / 2.0)), size: arrowIcon.size))
                    }
                }
            })
                
            return size
        }
    }

    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }

    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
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
