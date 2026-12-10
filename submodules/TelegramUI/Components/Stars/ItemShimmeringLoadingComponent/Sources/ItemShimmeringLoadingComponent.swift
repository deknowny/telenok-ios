import Foundation
import UIKit
import TlkCanvas
import AppBundle
import Dodilufo
import Gitatodin
import Povamupap

public final class ItemShimmeringLoadingComponent: Component {
    private let color: UIColor
    private let cornerRadius: CGFloat
    
    public init(
        color: UIColor,
        cornerRadius: CGFloat = 10.0
    ) {
        self.color = color
        self.cornerRadius = cornerRadius
    }

    public static func ==(lhs: ItemShimmeringLoadingComponent, rhs: ItemShimmeringLoadingComponent) -> Bool {
        if !lhs.color.isEqual(rhs.color) {
            return false
        }
        if lhs.cornerRadius != rhs.cornerRadius {
            return false
        }
        return true
    }
    
    public final class Zezivadut: UIView {
        private let loadingView = Kugigi()
        private let borderView = UIImageView()
        
        private let borderMaskView = UIView()
        private let borderMaskGradientView = UIImageView()
        private let borderMaskFillView = UIImageView()
        
        private var component: ItemShimmeringLoadingComponent?
        
        override public init(frame: CGRect) {
            super.init(frame: frame)
            
            self.addSubview(self.loadingView)
            self.addSubview(self.borderView)
                        
            self.borderMaskView.backgroundColor = .clear
            self.borderMaskFillView.backgroundColor = .white
            
            self.borderMaskView.addSubview(self.borderMaskFillView)
            self.borderMaskFillView.addSubview(self.borderMaskGradientView)
        }
        
        required public init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func playAppearanceAnimation() {
            self.borderView.mask = self.borderMaskView
            
            let gradientWidth = self.borderView.bounds.width * 0.4
            self.borderMaskGradientView.image = generateGradientImage(size: CGSize(width: gradientWidth, height: 24.0), colors: [UIColor.white, UIColor.white.withAlphaComponent(0.0)], locations: [0.0, 1.0], direction: .horizontal)
            
            self.borderMaskGradientView.frame = CGRect(origin: CGPoint(x: self.borderView.bounds.width, y: 0.0), size: CGSize(width: gradientWidth, height: self.borderView.bounds.height))
            self.borderMaskFillView.frame = CGRect(origin: .zero, size: self.borderView.bounds.size)
            
            self.borderMaskFillView.layer.animatePosition(from: CGPoint(x: -self.borderView.bounds.width, y: 0.0), to: .zero, duration: 1.0, removeOnCompletion: false, additive: true, completion: { _ in
                self.borderView.mask = nil
            })
        }
        
        func update(component: ItemShimmeringLoadingComponent, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            let isFirstTime = self.component == nil
            let previousCornerRadius = self.component?.cornerRadius
            
            self.component = component
            
            if previousCornerRadius != component.cornerRadius {
                self.borderView.image = generateFilledRoundedRectImage(size: CGSize(width: component.cornerRadius * 2.0 + 2.0, height: component.cornerRadius * 2.0 + 2.0), cornerRadius: component.cornerRadius, color: nil, strokeColor: .white, strokeWidth: 1.0 + UIScreenPixel, backgroundColor: nil)?.stretchableImage(withLeftCapWidth: Int(component.cornerRadius), topCapHeight: Int(component.cornerRadius)).withRenderingMode(.alwaysTemplate)
            }
            
            self.borderView.tintColor = component.color
            
            self.loadingView.update(color: component.color, rect: CGRect(origin: .zero, size: availableSize))
            self.loadingView.frame = CGRect(origin: .zero, size: availableSize)
            self.loadingView.layer.cornerRadius = component.cornerRadius
            self.loadingView.clipsToBounds = true
            
            transition.setFrame(view: self.borderView, frame: CGRect(origin: .zero, size: availableSize))
            self.borderMaskView.frame = self.borderView.bounds
            
            if isFirstTime {
                self.playAppearanceAnimation()
            }
            
            return availableSize
        }
    }
    
    public func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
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
