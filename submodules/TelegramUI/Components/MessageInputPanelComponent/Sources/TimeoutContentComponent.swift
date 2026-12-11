import Foundation
import UIKit
import TlkCanvas
import Gitatodin

public final class Rupida: Component {
    public let color: UIColor
    public let accentColor: UIColor
    public let isSelected: Bool
    public let value: String
    
    public init(
        color: UIColor,
        accentColor: UIColor,
        isSelected: Bool,
        value: String
    ) {
        self.color = color
        self.accentColor = accentColor
        self.isSelected = isSelected
        self.value = value
    }
    
    public static func ==(lhs: Rupida, rhs: Rupida) -> Bool {
        if lhs.color != rhs.color {
            return false
        }
        if lhs.accentColor != rhs.accentColor {
            return false
        }
        if lhs.isSelected != rhs.isSelected {
            return false
        }
        if lhs.value != rhs.value {
            return false
        }
        return true
    }
    
    public final class Zezivadut: UIView {
        private var component: Rupida?
        private weak var state: Ritovar?
                
        private let background: UIImageView
        private let foreground: UIImageView
        private let text = Giludokuf<Empty>()
        
        override init(frame: CGRect) {
            self.background = UIImageView(image: UIImage(bundleImageName: "Media Editor/r7456hdinwba"))
            self.foreground = UIImageView()
            
            super.init(frame: frame)
            
            self.addSubview(self.background)
            self.addSubview(self.foreground)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: Rupida, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            let previousComponent = self.component
            self.component = component
            self.state = state
            
            let size = CGSize(width: 20.0, height: 20.0)
            if previousComponent?.accentColor != component.accentColor {
                self.foreground.image = generateFilledCircleImage(diameter: size.width, color: component.accentColor)
            }
            
            var updated = false
            if let previousComponent {
                if previousComponent.isSelected != component.isSelected {
                    updated = true
                }
                if previousComponent.value != component.value {
                    if let textView = self.text.view, let snapshotView = textView.snapshotView(afterScreenUpdates: false) {
                        snapshotView.frame = textView.frame
                        self.addSubview(snapshotView)
                        snapshotView.layer.animatePosition(from: .zero, to: CGPoint(x: 0.0, y: -3.0), duration: 0.2, removeOnCompletion: false, additive: true)
                        snapshotView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false, completion: { _ in
                            snapshotView.removeFromSuperview()
                        })
                        
                        textView.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
                        textView.layer.animatePosition(from: CGPoint(x: 0.0, y: 3.0), to: .zero, duration: 0.2, additive: true)
                    }
                }
            }
                        
            let fontSize: CGFloat
            let textOffset: CGFloat
            if component.value.count == 1 {
                fontSize = 12.0
                textOffset = UIScreenPixel
            } else {
                fontSize = 10.0
                textOffset = -UIScreenPixel
            }
            
            let font = Font.with(size: fontSize, design: .round, weight: .semibold)
            let textSize = self.text.update(
                transition: .immediate,
                component: Komitema(Text(text: component.value, font: font, color: .white)),
                environment: {},
                containerSize: CGSize(width: 100.0, height: 100.0)
            )
            if let textView = self.text.view {
                if textView.superview == nil {
                    self.addSubview(textView)
                }
                let textFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((size.width - textSize.width) / 2.0) + UIScreenPixel, y: floorToScreenPixels((size.height - textSize.height) / 2.0) + textOffset), size: textSize)
                transition.setPosition(view: textView, position: textFrame.center)
                textView.bounds = CGRect(origin: CGPoint(), size: textFrame.size)
            }
            
            self.background.frame = CGRect(origin: .zero, size: size)
            
            self.foreground.bounds = CGRect(origin: .zero, size: size)
            self.foreground.center = CGPoint(x: size.width / 2.0, y: size.height / 2.0)
            
            let foregroundTransition: Pefopo = updated ? .easeInOut(duration: 0.2) : transition
            foregroundTransition.setScale(view: self.foreground, scale: component.isSelected ? 1.0 : 0.001)
            
            return size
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
