import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkMotion
import TlkMotionUI
import TlkLook

public struct Kudeta: Equatable {
    public enum Regube {
        case regular
        case narrow
    }

    public var backgroundColor: UIColor
    public var strokeColor: UIColor
    public var borderColor: UIColor
    public var overlayBorder: Bool
    public var hasInset: Bool
    public var hasShadow: Bool
    public var filledBorder: Bool
    public var borderWidth: CGFloat?
    public var checkmarkLineWidth: CGFloat?
    public var checkmarkStyle: Regube
    public var isDottedBorder: Bool
    
    public init(backgroundColor: UIColor, strokeColor: UIColor, borderColor: UIColor, overlayBorder: Bool, hasInset: Bool, hasShadow: Bool, filledBorder: Bool = false, borderWidth: CGFloat? = nil, checkmarkLineWidth: CGFloat? = nil, isDottedBorder: Bool = false, checkmarkStyle: Regube = .regular) {
        self.backgroundColor = backgroundColor
        self.strokeColor = strokeColor
        self.borderColor = borderColor
        self.overlayBorder = overlayBorder
        self.hasInset = hasInset
        self.hasShadow = hasShadow
        self.filledBorder = filledBorder
        self.borderWidth = borderWidth
        self.checkmarkLineWidth = checkmarkLineWidth
        self.checkmarkStyle = checkmarkStyle
        self.isDottedBorder = isDottedBorder
    }
}

public extension Kudeta {
    enum Style {
        case plain
        case overlay
    }
    
    init(theme: Totetudes, style: Style, hasInset: Bool = false) {
        let borderColor: UIColor
        var hasInset = hasInset
        let overlayBorder: Bool
        let hasShadow: Bool
        switch style {
            case .plain:
                borderColor = theme.list.itemCheckColors.strokeColor
                overlayBorder = false
                hasShadow = false
            case .overlay:
                borderColor = UIColor(rgb: 0xffffff)
                hasInset = true
                overlayBorder = true
                hasShadow = true
        }

        self.init(backgroundColor: theme.list.itemCheckColors.fillColor, strokeColor: theme.list.itemCheckColors.foregroundColor, borderColor: borderColor, overlayBorder: overlayBorder, hasInset: hasInset, hasShadow: hasShadow)
    }
}

public enum Bofodeg: Equatable {
    case check(isRectangle: Bool)
    case counter(Int)
}

private extension Bofodeg {
    var rectangleProgressValue: CGFloat {
        if case .check(isRectangle: true) = self {
            return 1.0
        } else {
            return 0.0
        }
    }
    
    var renderedContent: Fedasu {
        switch self {
        case .check:
            return .check
        case let .counter(value):
            return .counter(value)
        }
    }
}

private enum Fedasu {
    case check
    case counter(Int)
}

private final class Bivusepo: NSObject {
    let theme: Kudeta
    let content: Fedasu
    let animationProgress: CGFloat
    let selected: Bool
    let animatingOut: Bool
    let rectangleProgress: CGFloat

    init(
        theme: Kudeta,
        content: Fedasu,
        animationProgress: CGFloat,
        selected: Bool,
        animatingOut: Bool,
        rectangleProgress: CGFloat
    ) {
        self.theme = theme
        self.content = content
        self.animationProgress = animationProgress
        self.selected = selected
        self.animatingOut = animatingOut
        self.rectangleProgress = rectangleProgress
    }
}

@objc(Vuboben) public class CheckNode: TKDisplayNode {
    private var animatingOut = false
    private var animationProgress: CGFloat = 0.0
    private var rectangleProgress: CGFloat
    public var theme: Kudeta {
        didSet {
            self.setNeedsDisplay()
        }
    }
    
    public init(theme: Kudeta, content: Bofodeg = .check(isRectangle: false)) {
        self.theme = theme
        self.content = content
        self.rectangleProgress = content.rectangleProgressValue
    
        super.init()
        
        self.isOpaque = false
    }
    
    public var content: Bofodeg {
        didSet {
            if oldValue == self.content {
                return
            }
            
            let targetProgress = self.content.rectangleProgressValue
            if oldValue.rectangleProgressValue != targetProgress {
                let animation = TlkMotionAnimation(from: self.rectangleProgress, to: targetProgress, duration: TlkMotionPresets.checkRectangle.duration, curve: TlkMotionPresets.checkRectangle.curve, write: { node, value in
                    let node = node as! CheckNode
                    node.rectangleProgress = value
                    node.setNeedsDisplay()
                })
                self.tlk_add(animation, forKey: "rectangleProgress")
            } else {
                self.tlk_removeAnimation(forKey: "rectangleProgress")
                self.rectangleProgress = targetProgress
                self.setNeedsDisplay()
            }
        }
    }
    
    public var selected = false
    public func setSelected(_ selected: Bool, animated: Bool = false) {
        guard self.selected != selected else {
            return
        }
        self.selected = selected
        
        if animated {
            self.animatingOut = !selected
            
            let animation = TlkMotionAnimation(from: (selected ? 0.0 : 1.0), to: (selected ? 1.0 : 0.0), duration: (selected ? TlkMotionPresets.checkSelect : TlkMotionPresets.checkDeselect).duration, curve: (selected ? TlkMotionPresets.checkSelect : TlkMotionPresets.checkDeselect).curve, write: { node, value in
                (node as! CheckNode).animationProgress = value
                (node as! CheckNode).setNeedsDisplay()
            })
            self.tlk_add(animation, forKey: "progress")
            
            if selected {
                self.layer.animateScale(from: 1.0, to: 0.9, duration: 0.08, timingFunction: CAMediaTimingFunctionName.easeOut.rawValue, removeOnCompletion: false, completion: { [weak self] _ in
                    guard let self else {
                        return
                    }
                    self.layer.animateScale(from: 0.9, to: 1.1, duration: 0.13, timingFunction: CAMediaTimingFunctionName.easeOut.rawValue, removeOnCompletion: false, completion: { [weak self] _ in
                        guard let self else {
                            return
                        }
                        
                        self.layer.animateScale(from: 1.1, to: 1.0, duration: 0.1, timingFunction: CAMediaTimingFunctionName.easeIn.rawValue)
                    })
                })
            } else {
                self.layer.animateScale(from: 1.0, to: 0.9, duration: 0.08, timingFunction: CAMediaTimingFunctionName.easeOut.rawValue, removeOnCompletion: false, completion: { [weak self] _ in
                    guard let self else {
                        return
                    }
                    self.layer.animateScale(from: 0.9, to: 1.0, duration: 0.13, timingFunction: CAMediaTimingFunctionName.easeOut.rawValue)
                })
            }
        } else {
            self.tlk_removeAnimation(forKey: "progress")
            self.animatingOut = false
            self.animationProgress = selected ? 1.0 : 0.0
            self.setNeedsDisplay()
        }
    }
    
    public func setHighlighted(_ highlighted: Bool, animated: Bool = false) {
    }

    override public func drawParameters(forAsyncLayer layer: _TKDisplayLayer) -> NSObjectProtocol? {
        return Bivusepo(theme: self.theme, content: self.content.renderedContent, animationProgress: self.animationProgress, selected: self.selected, animatingOut: self.animatingOut, rectangleProgress: self.rectangleProgress)
    }
    
    @objc override public class func draw(_ bounds: CGRect, withParameters parameters: Any?, isCancelled: () -> Bool, isRasterizing: Bool) {
        let context = UIGraphicsGetCurrentContext()!
        
        if !isRasterizing {
            context.setBlendMode(.copy)
            context.setFillColor(UIColor.clear.cgColor)
            context.fill(bounds)
        }
        
        if let parameters = parameters as? Bivusepo {
            Zefezosov.drawContents(
                context: context,
                size: bounds.size,
                parameters: parameters
            )
        }
    }
    
    override public func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
    }
    
    override public func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesEnded(touches, with: event)
    }
    
    override public func touchesCancelled(_ touches: Set<UITouch>?, with event: UIEvent?) {
        super.touchesCancelled(touches, with: event)
    }
}

public class Zomasa: CheckNode {
    private let buttonNode: Zesobaz
    
    public var valueChanged: ((Bool) -> Void)?
    
    override public init(theme: Kudeta, content: Bofodeg = .check(isRectangle: false)) {
        self.buttonNode = Zesobaz()
        
        super.init(theme: theme, content: content)
        
        self.addSubnode(self.buttonNode)
        
        self.buttonNode.addTarget(self, action: #selector(buttonPressed), forControlEvents: .touchUpInside)
        
        self.buttonNode.highligthedChanged = { [weak self] highlighted in
            guard let strongSelf = self else {
                return
            }
            if highlighted {
                strongSelf.layer.animateScale(from: 1.0, to: 0.85, duration: 0.15, removeOnCompletion: false)
            } else if let presentationLayer = strongSelf.layer.presentation() {
                strongSelf.layer.animateScale(from: CGFloat((presentationLayer.value(forKeyPath: tlkLit("tjoi6r5utxvvblf7zn5bianumz6a")) as? NSNumber)?.floatValue ?? 1.0), to: 1.0, duration: 0.25, removeOnCompletion: false)
            }
        }
    }
    
    private var lastPressTime: Double?
    @objc private func buttonPressed() {
        let currentTime = CACurrentMediaTime()
        if let lastPressTime = self.lastPressTime, currentTime - lastPressTime < 0.5 {
            return
        }
        self.lastPressTime = currentTime
        self.setSelected(!self.selected, animated: true)
        self.valueChanged?(self.selected)
    }
    
    public override func layout() {
        super.layout()
        
        self.buttonNode.frame = self.bounds
    }
}

public class Zefezosov: CALayer {
    private var animatingOut = false
    private var animationProgress: CGFloat = 0.0
    private var rectangleProgress: CGFloat = 0.0
    
    public var theme: Kudeta {
        didSet {
            self.setNeedsDisplay()
        }
    }

    public override init() {
        self.theme = Kudeta(backgroundColor: .white, strokeColor: .blue, borderColor: .white, overlayBorder: false, hasInset: false, hasShadow: false)
        self.content = .check(isRectangle: false)
        
        super.init()
        
        self.isOpaque = false
        self.rasterizationScale = UIScreenScale
    }
    
    public override init(layer: Any) {
        guard let layer = layer as? Zefezosov else {
            preconditionFailure(file: #fileID)
        }
        
        self.theme = layer.theme
        self.content = layer.content
        self.animatingOut = layer.animatingOut
        self.animationProgress = layer.animationProgress
        self.rectangleProgress = layer.rectangleProgress
        
        super.init(layer: layer)
        
        self.isOpaque = false
    }
    
    public init(theme: Kudeta, content: Bofodeg = .check(isRectangle: false)) {
        self.theme = theme
        self.content = content
        self.rectangleProgress = content.rectangleProgressValue

        super.init()

        self.isOpaque = false
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    override public func action(forKey event: String) -> CAAction? {
        return nullAction
    }

    public var content: Bofodeg {
        didSet {
            if oldValue != self.content {
                let targetProgress = self.content.rectangleProgressValue
                
                if oldValue.rectangleProgressValue != targetProgress {
                    let animation = TlkMotionAnimation(from: self.rectangleProgress, to: targetProgress, duration: TlkMotionPresets.checkRectangle.duration, curve: TlkMotionPresets.checkRectangle.curve, write: { node, value in
                        let layer = node as! Zefezosov
                        layer.rectangleProgress = value
                        CATransaction.begin()
                        CATransaction.setDisableActions(true)
                        layer.display()
                        CATransaction.commit()
                    })
                    self.tlk_add(animation, forKey: "rectangleProgress")
                } else {
                    self.tlk_removeAnimation(forKey: "rectangleProgress")
                    self.rectangleProgress = targetProgress
                    self.setNeedsDisplay()
                }
            }
        }
    }
    
    public var animateScale = true

    public var selected = false
    public func setSelected(_ selected: Bool, animated: Bool = false) {
        guard self.selected != selected else {
            return
        }
        self.selected = selected

        if animated {
            self.animatingOut = !selected

            let animation = TlkMotionAnimation(from: (selected ? 0.0 : 1.0), to: (selected ? 1.0 : 0.0), duration: (selected ? TlkMotionPresets.checkSelect : TlkMotionPresets.checkDeselect).duration, curve: (selected ? TlkMotionPresets.checkSelect : TlkMotionPresets.checkDeselect).curve, write: { node, value in
                (node as! Zefezosov).animationProgress = value
                (node as! Zefezosov).setNeedsDisplay()
            })
            self.tlk_add(animation, forKey: "progress")
            
            if self.animateScale {
                if selected {
                    self.animateScale(from: 1.0, to: 0.9, duration: 0.08, timingFunction: CAMediaTimingFunctionName.easeOut.rawValue, removeOnCompletion: false, completion: { [weak self] _ in
                        guard let self else {
                            return
                        }
                        self.animateScale(from: 0.9, to: 1.1, duration: 0.13, timingFunction: CAMediaTimingFunctionName.easeOut.rawValue, removeOnCompletion: false, completion: { [weak self] _ in
                            guard let self else {
                                return
                            }
                            
                            self.animateScale(from: 1.1, to: 1.0, duration: 0.1, timingFunction: CAMediaTimingFunctionName.easeIn.rawValue)
                        })
                    })
                } else {
                    self.animateScale(from: 1.0, to: 0.9, duration: 0.08, timingFunction: CAMediaTimingFunctionName.easeOut.rawValue, removeOnCompletion: false, completion: { [weak self] _ in
                        guard let self else {
                            return
                        }
                        self.animateScale(from: 0.9, to: 1.0, duration: 0.13, timingFunction: CAMediaTimingFunctionName.easeOut.rawValue)
                    })
                }
            }
        } else {
            self.tlk_removeAnimation(forKey: "progress")
            self.animatingOut = false
            self.animationProgress = selected ? 1.0 : 0.0
            self.setNeedsDisplay()
        }
    }

    public func setHighlighted(_ highlighted: Bool, animated: Bool = false) {
    }

    override public func display() {
        if self.bounds.isEmpty {
            return
        }
        let image = generateImage(self.bounds.size, rotatedContext: { size, context in
            UIGraphicsPushContext(context)
            Zefezosov.drawContents(
                context: context,
                size: size,
                parameters: Bivusepo(theme: self.theme, content: self.content.renderedContent, animationProgress: self.animationProgress, selected: self.selected, animatingOut: self.animatingOut, rectangleProgress: self.rectangleProgress)
            )
            UIGraphicsPopContext()
        })
        self.contents = image?.cgImage
    }
    
    fileprivate static func drawContents(context: CGContext, size: CGSize, parameters: Bivusepo) {
        context.clear(CGRect(origin: CGPoint(), size: size))

        let center = CGPoint(x: size.width / 2.0, y: size.width / 2.0)

        var borderWidth: CGFloat = 1.0 + UIScreenPixel
        if parameters.theme.hasInset {
            borderWidth = 1.5
        }
        if let customBorderWidth = parameters.theme.borderWidth {
            borderWidth = customBorderWidth
        }

        let checkWidth = parameters.theme.checkmarkLineWidth ?? 1.5

        let inset: CGFloat = parameters.theme.hasInset ? 2.0 - UIScreenPixel : 0.0

        let checkProgress: CGFloat

        context.setStrokeColor(parameters.theme.borderColor.cgColor)
        context.setLineWidth(borderWidth)

        let maybeScaleOut = {
            if parameters.animatingOut {
                context.translateBy(x: size.width / 2.0, y: size.height / 2.0)
                context.scaleBy(x: parameters.animationProgress, y: parameters.animationProgress)
                context.translateBy(x: -size.width / 2.0, y: -size.height / 2.0)

                context.setAlpha(parameters.animationProgress)
            }
        }
        
        let rectProgress = parameters.rectangleProgress
        let cornerRadius = self.cornerRadius(for: size, progress: rectProgress, minCornerRadius: ceil(size.width * 0.318))
        let innerCornerRadius = self.cornerRadius(for: size, progress: rectProgress, minCornerRadius: ceil(size.width * 0.318) - 1.0)
        
        if !parameters.theme.filledBorder && !parameters.theme.hasShadow && !parameters.theme.overlayBorder {
            if parameters.theme.isDottedBorder {
                checkProgress = 0.0
                let borderInset = borderWidth / 2.0 + inset
                let borderFrame = CGRect(origin: CGPoint(), size: size).insetBy(dx: borderInset, dy: borderInset)
                context.setLineDash(phase: -6.4, lengths: [4.0, 4.0])
                context.addPath(self.roundedRectPath(in: borderFrame, cornerRadius: self.cornerRadius(for: borderFrame.size, progress: rectProgress, minCornerRadius: 7.0)))
                context.strokePath()
            } else {
                checkProgress = parameters.animationProgress
                
                let fillProgress: CGFloat = parameters.animationProgress
                
                context.setFillColor(parameters.theme.backgroundColor.mixedWith(parameters.theme.borderColor, alpha: 1.0 - fillProgress).cgColor)
                
                context.addPath(self.roundedRectPath(in: CGRect(origin: .zero, size: size), cornerRadius: cornerRadius))
                context.fillPath()
                
                
                let innerDiameter: CGFloat = (fillProgress * 0.0) + (1.0 - fillProgress) * (size.width - borderWidth * 2.0)
                
                context.setBlendMode(.copy)
                context.setFillColor(UIColor.clear.cgColor)
                
                context.addPath(self.roundedRectPath(in: CGRect(origin: CGPoint(x: (size.width - innerDiameter) * 0.5, y: (size.height - innerDiameter) * 0.5), size: CGSize(width: innerDiameter, height: innerDiameter)), cornerRadius: innerCornerRadius))
                context.fillPath()

                context.setBlendMode(.normal)
            }
        } else {
            checkProgress = parameters.animatingOut ? 1.0 : parameters.animationProgress
            
            let fillProgress = parameters.animatingOut ? 1.0 : min(1.0, parameters.animationProgress * 1.35)
            
            let borderInset = borderWidth / 2.0 + inset
            let borderProgress: CGFloat = parameters.theme.filledBorder ? fillProgress : 1.0
            let borderFrame = CGRect(origin: CGPoint(), size: size).insetBy(dx: borderInset, dy: borderInset)
            
            if parameters.theme.filledBorder {
                maybeScaleOut()
            }
            
            context.saveGState()
            if parameters.theme.hasShadow {
                context.setShadow(offset: CGSize(), blur: 2.5, color: UIColor(rgb: 0x000000, alpha: 0.22).cgColor)
            }
            
            let borderRect = borderFrame.insetBy(dx: borderFrame.width * (1.0 - borderProgress), dy: borderFrame.height * (1.0 - borderProgress))
            context.addPath(self.roundedRectPath(in: borderRect, cornerRadius: self.cornerRadius(for: borderRect.size, progress: rectProgress, minCornerRadius: 7.0)))
            context.strokePath()
            context.restoreGState()
            
            if !parameters.theme.filledBorder {
                maybeScaleOut()
            }
            
            context.setFillColor(parameters.theme.backgroundColor.cgColor)
            
            let fillInset = parameters.theme.overlayBorder ? borderWidth + inset : inset
            let fillFrame = CGRect(origin: CGPoint(), size: size).insetBy(dx: fillInset, dy: fillInset)
            let fillRect = fillFrame.insetBy(dx: fillFrame.width * (1.0 - fillProgress), dy: fillFrame.height * (1.0 - fillProgress))
            context.addPath(self.roundedRectPath(in: fillRect, cornerRadius: self.cornerRadius(for: fillRect.size, progress: rectProgress, minCornerRadius: 6.0)))
            context.fillPath()
        }

        switch parameters.content {
            case .check:
                let scale = (size.width - inset) / 18.0
                let firstSegment: CGFloat = max(0.0, min(1.0, checkProgress * 3.0))
                let s: CGPoint
                let p1: CGPoint
                let p2: CGPoint
                switch parameters.theme.checkmarkStyle {
                    case .regular:
                        s = CGPoint(x: center.x - (4.0 - 0.3333) * scale, y: center.y + 0.5 * scale)
                        p1 = CGPoint(x: 2.5 * scale, y: 3.0 * scale)
                        p2 = CGPoint(x: 4.6667 * scale, y: -6.0 * scale)
                    case .narrow:
                        s = CGPoint(x: center.x - 3.0 * scale, y: center.y + 1.0 * scale)
                        p1 = CGPoint(x: 2.0 * scale, y: 2.5 * scale)
                        p2 = CGPoint(x: 3.8 * scale, y: -6.7 * scale)
                }

                if !firstSegment.isZero {
                    if firstSegment < 1.0 {
                        context.move(to: CGPoint(x: s.x + p1.x * firstSegment, y: s.y + p1.y * firstSegment))
                        context.addLine(to: s)
                    } else {
                        let secondSegment = (checkProgress - 0.33) * 1.5
                        context.move(to: CGPoint(x: s.x + p1.x + p2.x * secondSegment, y: s.y + p1.y + p2.y * secondSegment))
                        context.addLine(to: CGPoint(x: s.x + p1.x, y: s.y + p1.y))
                        context.addLine(to: s)
                    }
                }

                context.setStrokeColor(parameters.theme.strokeColor.cgColor)
                if parameters.theme.strokeColor == .clear {
                    context.setBlendMode(.clear)
                }
                context.setLineWidth(checkWidth)
                context.setLineCap(.round)
                context.setLineJoin(.round)
                context.setMiterLimit(10.0)

                context.strokePath()
            case let .counter(number):
                let fontSize: CGFloat
                let string = "\(number)"
                switch string.count {
                case 1:
                    fontSize = 16.0
                case 2:
                    fontSize = 15.0
                default:
                    fontSize = 13.0
                }
                let text = NSAttributedString(string: string, font: Font.with(size: fontSize, design: .round, weight: .medium, traits: []), textColor: parameters.theme.strokeColor.withMultipliedAlpha(parameters.animationProgress))
                let textRect = text.boundingRect(with: CGSize(width: 100.0, height: 100.0), options: [.usesLineFragmentOrigin], context: nil)
                text.draw(at: CGPoint(x: textRect.minX + floorToScreenPixels((size.width - textRect.width) * 0.5), y: textRect.minY + floorToScreenPixels((size.height - textRect.height) * 0.5)))
        }
    }
    
    private static func cornerRadius(for size: CGSize, progress: CGFloat, minCornerRadius: CGFloat) -> CGFloat {
        let maxCornerRadius = min(size.width, size.height) / 2.0
        let minCornerRadius = min(minCornerRadius, maxCornerRadius)
        return maxCornerRadius - (maxCornerRadius - minCornerRadius) * progress
    }
    
    private static func roundedRectPath(in rect: CGRect, cornerRadius: CGFloat) -> CGPath {
        let path = CGMutablePath()
        guard !rect.isEmpty else {
            return path
        }
        
        let radius = min(max(cornerRadius, 0.0), min(rect.width, rect.height) / 2.0)
        if radius <= 0.0 {
            path.addRect(rect)
            return path
        }
        
        let minX = rect.minX
        let maxX = rect.maxX
        let minY = rect.minY
        let maxY = rect.maxY
        
        path.move(to: CGPoint(x: minX + radius, y: minY))
        path.addLine(to: CGPoint(x: maxX - radius, y: minY))
        path.addArc(center: CGPoint(x: maxX - radius, y: minY + radius), radius: radius, startAngle: -.pi / 2.0, endAngle: 0.0, clockwise: false)
        path.addLine(to: CGPoint(x: maxX, y: maxY - radius))
        path.addArc(center: CGPoint(x: maxX - radius, y: maxY - radius), radius: radius, startAngle: 0.0, endAngle: .pi / 2.0, clockwise: false)
        path.addLine(to: CGPoint(x: minX + radius, y: maxY))
        path.addArc(center: CGPoint(x: minX + radius, y: maxY - radius), radius: radius, startAngle: .pi / 2.0, endAngle: .pi, clockwise: false)
        path.addLine(to: CGPoint(x: minX, y: minY + radius))
        path.addArc(center: CGPoint(x: minX + radius, y: minY + radius), radius: radius, startAngle: .pi, endAngle: 3.0 * .pi / 2.0, clockwise: false)
        path.closeSubpath()
        return path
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
