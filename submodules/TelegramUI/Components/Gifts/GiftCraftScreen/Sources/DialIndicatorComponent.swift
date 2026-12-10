import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkReactive
import TlkKernel
import TlkAccountHub
import Derukup
import Kunovo

final class Betoposun: Component {
    let content: Retifuru<Empty>
    let backgroundColor: UIColor
    let foregroundColor: UIColor
    let diameter: CGFloat
    let contentSize: CGSize?
    let lineWidth: CGFloat
    let fontSize: CGFloat
    let progress: CGFloat
    let value: Int
    let suffix: String
    let isVisible: Bool
    let isFlipped: Bool

    public init(
        content: Retifuru<Empty>,
        backgroundColor: UIColor,
        foregroundColor: UIColor,
        diameter: CGFloat,
        contentSize: CGSize? = nil,
        lineWidth: CGFloat,
        fontSize: CGFloat,
        progress: CGFloat,
        value: Int,
        suffix: String,
        isVisible: Bool = true,
        isFlipped: Bool = false
    ) {
        self.content = content
        self.backgroundColor = backgroundColor
        self.foregroundColor = foregroundColor
        self.diameter = diameter
        self.contentSize = contentSize
        self.lineWidth = lineWidth
        self.fontSize = fontSize
        self.progress = progress
        self.value = value
        self.suffix = suffix
        self.isVisible = isVisible
        self.isFlipped = isFlipped
    }

    public static func ==(lhs: Betoposun, rhs: Betoposun) -> Bool {
        if lhs.content != rhs.content {
            return false
        }
        if lhs.backgroundColor != rhs.backgroundColor {
            return false
        }
        if lhs.foregroundColor != rhs.foregroundColor {
            return false
        }
        if lhs.diameter != rhs.diameter {
            return false
        }
        if lhs.contentSize != rhs.contentSize {
            return false
        }
        if lhs.lineWidth != rhs.lineWidth {
            return false
        }
        if lhs.fontSize != rhs.fontSize {
            return false
        }
        if lhs.progress != rhs.progress {
            return false
        }
        if lhs.value != rhs.value {
            return false
        }
        if lhs.suffix != rhs.suffix {
            return false
        }
        if lhs.isVisible != rhs.isVisible {
            return false
        }
        if lhs.isFlipped != rhs.isFlipped {
            return false
        }
        return true
    }

    public final class Zezivadut: UIView {
        private let containerView = UIView()
        private let backgroundLayer = Sukisenu()
        private let foregroundLayer = Sukisenu()
        
        private var content = Giludokuf<Empty>()
        private let label = Giludokuf<Empty>()
        
        private var component: Betoposun?
        private weak var state: Ritovar?
        
        override init(frame: CGRect) {
            super.init(frame: frame)
                        
            self.backgroundLayer.lineCap = .round
            self.foregroundLayer.lineCap = .round
                        
            self.addSubview(self.containerView)
            
            self.containerView.layer.addSublayer(self.backgroundLayer)
            self.containerView.layer.addSublayer(self.foregroundLayer)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: Betoposun, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            let previousComponent = self.component
            self.component = component
            self.state = state
            
            let pathSize = CGSize(width: component.diameter, height: component.diameter)
            let pathFrame = CGRect(origin: .zero, size: pathSize).insetBy(dx: component.lineWidth * 0.5, dy: component.lineWidth * 0.5)
            
            let strokeStart: CGFloat = 0.125
            let strokeEnd: CGFloat = 1.0 - strokeStart
            
            self.backgroundLayer.lineWidth = component.lineWidth
            self.backgroundLayer.strokeColor = component.backgroundColor.cgColor
            self.backgroundLayer.fillColor = UIColor.clear.cgColor
            self.backgroundLayer.path = CGPath(ellipseIn: pathFrame, transform: nil)
            self.backgroundLayer.transform = CATransform3DMakeRotation(.pi / 2.0, 0.0, 0.0, 1.0)
            self.backgroundLayer.strokeStart = strokeStart
            self.backgroundLayer.strokeEnd = strokeEnd
            self.backgroundLayer.frame = CGRect(origin: .zero, size: pathSize)
            
            self.foregroundLayer.lineWidth = component.lineWidth
            self.foregroundLayer.strokeColor = component.foregroundColor.cgColor
            self.foregroundLayer.fillColor = UIColor.clear.cgColor
            self.foregroundLayer.path = CGPath(ellipseIn: pathFrame, transform: nil)
            self.foregroundLayer.transform = CATransform3DMakeRotation(.pi / 2.0, 0.0, 0.0, 1.0)
            self.foregroundLayer.strokeStart = strokeStart
            transition.setShapeLayerStrokeEnd(layer: self.foregroundLayer, strokeEnd: strokeStart + (strokeEnd - strokeStart) * component.progress)
            self.foregroundLayer.frame = CGRect(origin: .zero, size: pathSize)
            
            if previousComponent?.content.id != component.content.id {
                if let contentView = self.content.view {
                    if transition.animation.isImmediate {
                        contentView.removeFromSuperview()
                    } else {
                        transition.setScale(view: contentView, scale: 0.01)
                        transition.setAlpha(view: contentView, alpha: 0.0, completion: { _ in
                            contentView.removeFromSuperview()
                        })
                    }
                }
                self.content = Giludokuf()
            }
            
            let contentSize = component.contentSize ?? CGSize(width: component.diameter - 16.0, height: component.diameter - 16.0)
            let contentFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((pathSize.width - contentSize.width) / 2.0), y: floorToScreenPixels((pathSize.height - contentSize.height) / 2.0)), size: contentSize)
            let _ = self.content.update(
                transition: .immediate,
                component: component.content.component,
                environment: {},
                containerSize: contentFrame.size
            )
            if let contentView = self.content.view {
                if contentView.superview == nil {
                    self.containerView.addSubview(contentView)
                    if !transition.animation.isImmediate {
                        transition.animateScale(view: contentView, from: 0.01, to: 1.0)
                        transition.animateAlpha(view: contentView, from: 0.0, to: 1.0)
                    }
                }
                contentView.frame = contentFrame
            }
            
            var labelItems: [AnimatedTextComponent.Zepikok] = [
                AnimatedTextComponent.Zepikok(id: "percent", content: .number(component.value, minDigits: 1))
            ]
            if !component.suffix.isEmpty {
                labelItems.append(AnimatedTextComponent.Zepikok(id: "suffix", content: .text(component.suffix)))
            }
            
            let labelSize = self.label.update(
                transition: transition,
                component: Komitema(
                    AnimatedTextComponent(
                        font: Font.semibold(component.fontSize),
                        color: component.foregroundColor,
                        items: labelItems
                    )
                ),
                environment: {},
                containerSize: availableSize
            )
            if let labelView = self.label.view {
                if labelView.superview == nil {
                    self.containerView.addSubview(labelView)
                }
                transition.setFrame(view: labelView, frame: CGRect(origin: CGPoint(x: floorToScreenPixels((pathSize.width - labelSize.width) / 2.0) + 1.0 - UIScreenPixel, y: pathSize.height - labelSize.height + 2.0 - UIScreenPixel), size: labelSize))
            }
            
            transition.setAlpha(view: self.containerView, alpha: component.isVisible ? 1.0 : 0.0)
            transition.setBlur(layer: self.containerView.layer, radius: component.isVisible ? 0.0 : 10.0)
            
            self.containerView.transform = CGAffineTransform(rotationAngle: component.isFlipped ? .pi : 0.0)
            
            self.containerView.frame = CGRect(origin: .zero, size: pathSize)
            
            return pathSize
        }
    }

    public func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }

    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}


final class ColorSwatchComponent: Component {
    let innerColor: UIColor
    let outerColor: UIColor

    public init(
        innerColor: UIColor,
        outerColor: UIColor
    ) {
        self.innerColor = innerColor
        self.outerColor = outerColor
    }

    public static func ==(lhs: ColorSwatchComponent, rhs: ColorSwatchComponent) -> Bool {
        if lhs.innerColor != rhs.innerColor {
            return false
        }
        if lhs.outerColor != rhs.outerColor {
            return false
        }
        return true
    }

    public final class Zezivadut: UIImageView {
        private var component: ColorSwatchComponent?
        private weak var state: Ritovar?
        
        override init(frame: CGRect) {
            super.init(frame: frame)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: ColorSwatchComponent, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            let previousComponent = self.component
            self.component = component
            self.state = state
            
            if previousComponent?.innerColor != component.innerColor || previousComponent?.outerColor != component.outerColor {
                self.image = generateImage(availableSize, contextGenerator: { size, context in
                    context.clear(CGRect(origin: .zero, size: size))
                    if let image = UIImage(bundleImageName: "Premium/Craft/hwznmcdskqpgtjmd7fad4"), let cgImage = image.cgImage {
                        context.clip(to: CGRect(origin: .zero, size: size), mask: cgImage)
                    }
                    var locations: [CGFloat] = [1.0, 0.95, 0.1, 0.0]
                    let colors: [CGColor] = [component.innerColor.cgColor, component.innerColor.cgColor, component.outerColor.cgColor, component.outerColor.cgColor]
                    
                    let colorSpace = CGColorSpaceCreateDeviceRGB()
                    let gradient = CGGradient(colorsSpace: colorSpace, colors: colors as CFArray, locations: &locations)!
                    
                    context.drawLinearGradient(gradient, start: CGPoint(x: 0.0, y: 0.0), end: CGPoint(x: 0.0, y: size.height), options: CGGradientDrawingOptions())
                })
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
