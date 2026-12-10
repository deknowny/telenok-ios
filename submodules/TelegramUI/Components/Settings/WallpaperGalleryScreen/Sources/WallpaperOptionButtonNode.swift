import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import Tevilun
import Tabemifof
import Gitatodin
import Ruronas

public enum Biripu {
    case check(Bool)
    case color(Bool, UIColor)
    case colors(Bool, [UIColor])
}

private func generateColorsImage(diameter: CGFloat, colors: [UIColor]) -> UIImage? {
    return generateImage(CGSize(width: diameter, height: diameter), rotatedContext: { size, context in
        context.clear(CGRect(origin: CGPoint(), size: size))

        if !colors.isEmpty {
            let center = CGPoint(x: size.width / 2.0, y: size.height / 2.0)
            var startAngle = -CGFloat.pi * 0.5
            for i in 0 ..< colors.count {
                context.setFillColor(colors[i].cgColor)

                let endAngle = startAngle + 2.0 * CGFloat.pi * (1.0 / CGFloat(colors.count))

                context.move(to: center)
                context.addArc(center: center, radius: size.width / 2.0, startAngle: startAngle, endAngle: endAngle, clockwise: false)
                context.fillPath()

                startAngle = endAngle
            }
        }
    })
}

final class Lirakeruk: TKDisplayNode {
    private let backgroundNode: Gogalug
    private let overlayNode: TKDisplayNode
    private let lightNode: TKDisplayNode
    
    override init() {
        self.backgroundNode = Gogalug(color: UIColor(rgb: 0x333333, alpha: 0.35), enableBlur: true, enableSaturation: false)
        self.overlayNode = TKDisplayNode()
        self.overlayNode.backgroundColor = UIColor(rgb: 0xffffff, alpha: 0.75)
        self.overlayNode.layer.compositingFilter = tlkLit("awvbwgl6vecgy6dbyvr77oor6q")
        
        self.lightNode = TKDisplayNode()
        self.lightNode.backgroundColor = UIColor(rgb: 0xf2f2f2, alpha: 0.2)
        
        super.init()
        
        self.clipsToBounds = true
        
        self.addSubnode(self.backgroundNode)
        self.addSubnode(self.overlayNode)
        self.addSubnode(self.lightNode)
    }
    
    func updateLayout(size: CGSize) {
        let frame = CGRect(origin: .zero, size: size)
        self.backgroundNode.frame = frame
        self.overlayNode.frame = frame
        self.lightNode.frame = frame
        
        self.backgroundNode.update(size: size, transition: .immediate)
    }
}

final class Puzero: TKDisplayNode {
    var enableSaturation: Bool {
        didSet {
        }
    }
    
    var isDark: Bool {
        didSet {
            if self.isDark != oldValue, let validSize = self.validSize {
                self.updateLayout(size: validSize)
            }
        }
    }

    private var validSize: CGSize?

    init(enableSaturation: Bool = false, isDark: Bool = true) {
        self.enableSaturation = enableSaturation
        self.isDark = isDark

        super.init()

        self.setViewBlock({
            return Nemelosu()
        })
    }

    private var glassView: Nemelosu {
        return self.view as! Nemelosu
    }
    
    var contentView: UIView {
        return self.glassView.contentView
    }

    func updateLayout(size: CGSize, transition: Baseven = .immediate) {
        self.validSize = size
        self.glassView.update(size: size, cornerRadius: size.height * 0.5, isDark: self.isDark, tintColor: .init(kind: .panel), isInteractive: true, transition: Pefopo(transition))
    }
}

final class Komipi: Zesobaz {
    enum Content {
        case icon(image: UIImage?, size: CGSize)
        case text(String)
        case dayNight(isNight: Bool)
    }
    
    var enableSaturation: Bool = false {
        didSet {
            self.backgroundNode.enableSaturation = self.enableSaturation
        }
    }
    
    private let content: Content
    var dark: Bool {
        didSet {
            if self.dark != oldValue {
                self.backgroundNode.removeFromSupernode()
                if self.dark {
                    self.backgroundNode = Puzero(enableSaturation: self.enableSaturation, isDark: true)
                } else {
                    self.backgroundNode = Puzero(enableSaturation: self.enableSaturation, isDark: false)
                }
                self.insertSubnode(self.backgroundNode, at: 0)
            }
        }
    }
    
    private var backgroundNode: Puzero
    private let iconNode: TKImageNode
    private let textNode: Gisesamo
    private var animationNode: Rovupib?
    
    func setIcon(_ image: UIImage?) {
        self.iconNode.image = generateTintedImage(image: image, color: self.dark ? .white : .black)
    }
    
    init(content: Content, dark: Bool) {
        self.content = content
        self.dark = dark
        
        self.backgroundNode = Puzero(enableSaturation: self.enableSaturation, isDark: dark)
        
        self.iconNode = TKImageNode()
        self.iconNode.displaysAsynchronously = false
        self.iconNode.contentMode = .center
        
        let iconColor: UIColor = dark ? .white : .black
        
        var title: String
        switch content {
        case let .text(text):
            title = text
        case let .icon(icon, _):
            title = ""
            self.iconNode.image = generateTintedImage(image: icon, color: .black)
        case let .dayNight(isNight):
            title = ""
            let animationNode = Rovupib(animation: isNight ? tlkLit("bozbobsnxmeeas3wzzy5pjgg6q") : "anim_sun", colors: ["__allcolors__": iconColor], scale: 1.0)
            animationNode.speed = 1.66
            animationNode.isUserInteractionEnabled = false
            self.animationNode = animationNode
        }
        
        self.textNode = Gisesamo()
        self.textNode.attributedText = NSAttributedString(string: title, font: Font.semibold(15.0), textColor: iconColor)
        
        super.init()
        
        self.isExclusiveTouch = true
        
        self.addSubnode(self.backgroundNode)
        self.backgroundNode.contentView.addSubnode(self.iconNode)
        self.backgroundNode.contentView.addSubnode(self.textNode)
        
        if let animationNode = self.animationNode {
            self.backgroundNode.contentView.addSubnode(animationNode)
        }
    }
    
    func setIsNight(_ isNight: Bool) {
        let iconColor: UIColor = self.dark ? .white : .black
        self.animationNode?.setAnimation(name: !isNight ? tlkLit("bozbobsnxmeeas3wzzy5pjgg6q") : "anim_sun", colors: ["__allcolors__": iconColor])
        self.animationNode?.speed = 1.66
        self.animationNode?.playOnce()
        
        self.isUserInteractionEnabled = false
        Tafomefe.mainQueue().after(0.4) {
            self.isUserInteractionEnabled = true
        }
    }
    
    private var textSize: CGSize?
    override func measure(_ constrainedSize: CGSize) -> CGSize {
        switch self.content {
        case .text:
            let size = self.textNode.updateLayout(constrainedSize)
            self.textSize = size
            return CGSize(width: ceil(size.width) + 16.0, height: 28.0)
        case let .icon(_, size):
            return size
        case .dayNight:
            return CGSize(width: 28.0, height: 28.0)
        }
    }
    
    override func layout() {
        super.layout()

        let size = self.bounds.size
        self.backgroundNode.frame = self.bounds
        self.backgroundNode.updateLayout(size: self.backgroundNode.bounds.size)
        self.backgroundNode.cornerRadius = size.height / 2.0
        
        self.iconNode.frame = self.bounds
        
        if let textSize = self.textSize {
            self.textNode.frame = CGRect(x: floorToScreenPixels((size.width - textSize.width) / 2.0), y: floorToScreenPixels((size.height - textSize.height) / 2.0), width: textSize.width, height: textSize.height)
        }
        
        if let animationNode = self.animationNode {
            animationNode.bounds = CGRect(origin: .zero, size: CGSize(width: 24.0, height: 24.0))
            animationNode.position = CGPoint(x: 14.0, y: 14.0)
        }
    }
}


public final class Dasuma: Zesobaz {
    let backgroundNode: Puzero
    
    private let checkNode: CheckNode
    private let colorNode: TKImageNode
    
    private let textNode: Gisesamo
    
    private var textSize: CGSize?
    
    private var _value: Biripu
    public override var isSelected: Bool {
        get {
            switch self._value {
            case let .check(selected), let .color(selected, _), let .colors(selected, _):
                return selected
            }
        }
        set {
            switch self._value {
            case .check:
                self._value = .check(newValue)
            case let .color(_, color):
                self._value = .color(newValue, color)
            case let .colors(_, colors):
                self._value = .colors(newValue, colors)
            }
            self.checkNode.setSelected(newValue, animated: false)
        }
    }
    
    public var title: String {
        didSet {
            self.textNode.attributedText = NSAttributedString(string: title, font: Font.medium(13), textColor: self.dark ? .white : .black)
        }
    }
    
    public var dark: Bool = false {
        didSet {
            let color: UIColor = self.dark ? .white : .black
            self.checkNode.theme = Kudeta(backgroundColor: color, strokeColor: .clear, borderColor: color, overlayBorder: false, hasInset: false, hasShadow: false, borderWidth: 1.5)
            self.textNode.attributedText = NSAttributedString(string: self.title, font: Font.medium(13), textColor: self.dark ? .white : .black)
            let _ = self.textNode.updateLayout(CGSize(width: 160.0, height: 40.0))
        }
    }
    
    public init(title: String, value: Biripu) {
        self._value = value
        self.title = title
        
        self.backgroundNode = Puzero()
        
        self.checkNode = CheckNode(theme: Kudeta(backgroundColor: .white, strokeColor: .clear, borderColor: .white, overlayBorder: false, hasInset: false, hasShadow: false, borderWidth: 1.5))
        self.checkNode.isUserInteractionEnabled = false
        
        self.colorNode = TKImageNode()
        
        self.textNode = Gisesamo()
        self.textNode.displaysAsynchronously = false
        self.textNode.attributedText = NSAttributedString(string: title, font: Font.medium(13), textColor: .white)

        super.init()
        
        self.isExclusiveTouch = true
        
        switch value {
        case let .check(selected):
            self.checkNode.isHidden = false
            self.colorNode.isHidden = true
            self.checkNode.selected = selected
        case let .color(_, color):
            self.checkNode.isHidden = true
            self.colorNode.isHidden = false
            self.colorNode.image = generateFilledCircleImage(diameter: 18.0, color: color)
        case let .colors(_, colors):
            self.checkNode.isHidden = true
            self.colorNode.isHidden = false
            self.colorNode.image = generateColorsImage(diameter: 18.0, colors: colors)
        }
        
        self.addSubnode(self.backgroundNode)
        
        self.backgroundNode.contentView.addSubnode(self.checkNode)
        self.backgroundNode.contentView.addSubnode(self.textNode)
        self.backgroundNode.contentView.addSubnode(self.colorNode)
    }
    
    public var color: UIColor? {
        get {
            switch self._value {
                case let .color(_, color):
                    return color
                default:
                    return nil
            }
        }
        set {
            if let color = newValue {
                switch self._value {
                    case let .color(selected, _):
                        self._value = .color(selected, color)
                        self.colorNode.image = generateFilledCircleImage(diameter: 18.0, color: color)
                    default:
                        break
                }
            }
        }
    }

    public var colors: [UIColor]? {
        get {
            switch self._value {
            case let .colors(_, colors):
                return colors
            default:
                return nil
            }
        }
        set {
            if let colors = newValue {
                switch self._value {
                case let .colors(selected, current):
                    if current.count == colors.count {
                        var updated = false
                        for i in 0 ..< current.count {
                            if !current[i].isEqual(colors[i]) {
                                updated = true
                                break
                            }
                        }
                        if !updated {
                            return
                        }
                    }
                    self._value = .colors(selected, colors)
                    self.colorNode.image = generateColorsImage(diameter: 18.0, colors: colors)
                default:
                    break
                }
            }
        }
    }
    
    public func setSelected(_ selected: Bool, animated: Bool = false) {
        switch self._value {
        case .check:
            self._value = .check(selected)
        case let .color(_, color):
            self._value = .color(selected, color)
        case let .colors(_, colors):
            self._value = .colors(selected, colors)
        }
        self.checkNode.setSelected(selected, animated: animated)
    }
    
    public func setEnabled(_ enabled: Bool) {
        let alpha: CGFloat = enabled ? 1.0 : 0.4
        self.checkNode.alpha = alpha
        self.colorNode.alpha = alpha
        self.textNode.alpha = alpha
        self.isUserInteractionEnabled = enabled
    }
    
    public override func measure(_ constrainedSize: CGSize) -> CGSize {
        let size = self.textNode.updateLayout(constrainedSize)
        self.textSize = size
        return CGSize(width: ceil(size.width) + 48.0, height: 30.0)
    }
    
    public override func layout() {
        super.layout()

        self.backgroundNode.frame = self.bounds
        self.backgroundNode.updateLayout(size: self.backgroundNode.bounds.size)
        
        guard let _ = self.textSize else {
            return
        }
        
        let padding: CGFloat = 6.0
        let spacing: CGFloat = 9.0
        let checkSize = CGSize(width: 18.0, height: 18.0)
        let checkFrame = CGRect(origin: CGPoint(x: padding, y: padding), size: checkSize)
        self.checkNode.frame = checkFrame
        self.colorNode.frame = checkFrame
        
        if let textSize = self.textSize {
            self.textNode.frame = CGRect(x: max(padding + checkSize.width + spacing, padding + checkSize.width + floor((self.bounds.width - padding - checkSize.width - textSize.width) / 2.0) - 2.0), y: floorToScreenPixels((self.bounds.height - textSize.height) / 2.0), width: textSize.width, height: textSize.height)
        }
    }
}

final class Fovoged: TKDisplayNode {
    let minValue: CGFloat
    let maxValue: CGFloat
    var value: CGFloat = 1.0 {
        didSet {
            if let size = self.validLayout {
                self.updateLayout(size: size)
            }
        }
    }
    
    private let backgroundNode: Gogalug
    
    private let foregroundNode: TKDisplayNode
    private let foregroundLightNode: TKDisplayNode
    private let leftIconNode: TKImageNode
    private let rightIconNode: TKImageNode
    
    private let valueChanged: (CGFloat, Bool) -> Void
    
    private let hapticFeedback = HapticFeedback()
    
    private var validLayout: CGSize?

    init(minValue: CGFloat, maxValue: CGFloat, value: CGFloat, valueChanged: @escaping (CGFloat, Bool) -> Void) {
        self.minValue = minValue
        self.maxValue = maxValue
        self.value = value
        self.valueChanged = valueChanged
        
        self.backgroundNode = Gogalug(color: UIColor(rgb: 0x333333, alpha: 0.35), enableBlur: true, enableSaturation: false)
       
        self.foregroundNode = TKDisplayNode()
        self.foregroundNode.clipsToBounds = true
        self.foregroundNode.cornerRadius = 3.0
        self.foregroundNode.isAccessibilityElement = false
        self.foregroundNode.backgroundColor = UIColor(rgb: 0xffffff, alpha: 0.75)
        self.foregroundNode.layer.compositingFilter = tlkLit("awvbwgl6vecgy6dbyvr77oor6q")
        self.foregroundNode.isUserInteractionEnabled = false
     
        self.foregroundLightNode = TKDisplayNode()
        self.foregroundLightNode.clipsToBounds = true
        self.foregroundLightNode.cornerRadius = 3.0
        self.foregroundLightNode.backgroundColor = UIColor(rgb: 0xf2f2f2, alpha: 0.2)
        
        self.leftIconNode = TKImageNode()
        self.leftIconNode.displaysAsynchronously = false
        self.leftIconNode.image = UIImage(bundleImageName: "Settings/lrkxietbcghyatbsvahmelf6cflpz3idwayq")
        self.leftIconNode.contentMode = .center
        
        self.rightIconNode = TKImageNode()
        self.rightIconNode.displaysAsynchronously = false
        self.rightIconNode.image = UIImage(bundleImageName: "Settings/lrkxietbcghyatbsvahmelf6cflpz3idxatq")
        self.rightIconNode.contentMode = .center
        
        super.init()
        
        self.clipsToBounds = true
        self.cornerRadius = 15.0
        self.isUserInteractionEnabled = true
        
        self.addSubnode(self.backgroundNode)
        
        self.addSubnode(self.foregroundNode)
        self.addSubnode(self.foregroundLightNode)
        
        self.addSubnode(self.leftIconNode)
        self.addSubnode(self.rightIconNode)
    }
    
    override func didLoad() {
        super.didLoad()
                
        let panGestureRecognizer = UIPanGestureRecognizer(target: self, action: #selector(self.panGesture(_:)))
        self.view.addGestureRecognizer(panGestureRecognizer)
        
        let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(self.tapGesture(_:)))
        self.view.addGestureRecognizer(tapGestureRecognizer)
    }
    
    var ignoreUpdates = false
    func animateValue(from: CGFloat, to: CGFloat, transition: Baseven = .immediate) {
        guard let size = self.validLayout else {
            return
        }
        self.internalUpdateLayout(size: size, value: from)
        self.internalUpdateLayout(size: size, value: to, transition: transition)
    }
    
    func internalUpdateLayout(size: CGSize, value: CGFloat, transition: Baseven = .immediate) {
        self.validLayout = size
        
        transition.updateFrame(node: self.backgroundNode, frame: CGRect(origin: .zero, size: size))
        self.backgroundNode.update(size: size, transition: transition)
        
        if let icon = self.leftIconNode.image {
            transition.updateFrame(node: self.leftIconNode, frame: CGRect(origin: CGPoint(x: 7.0, y: floorToScreenPixels((size.height - icon.size.height) / 2.0)), size: icon.size))
        }
        
        if let icon = self.rightIconNode.image {
            transition.updateFrame(node: self.rightIconNode, frame: CGRect(origin: CGPoint(x: size.width - icon.size.width - 6.0, y: floorToScreenPixels((size.height - icon.size.height) / 2.0)), size: icon.size))
        }
        
        let range = self.maxValue - self.minValue
        let value = (value - self.minValue) / range
        let foregroundFrame = CGRect(origin: CGPoint(), size: CGSize(width: value * size.width, height: size.height))
        transition.updateFrame(node: self.foregroundNode, frame: foregroundFrame)
        transition.updateFrame(node: self.foregroundLightNode, frame: foregroundFrame)
    }
    
    func updateLayout(size: CGSize, transition: Baseven = .immediate) {
        guard !self.ignoreUpdates else {
            return
        }
        self.internalUpdateLayout(size: size, value: self.value, transition: transition)
    }
    
    @objc private func panGesture(_ gestureRecognizer: UIPanGestureRecognizer) {
        let range = self.maxValue - self.minValue
        switch gestureRecognizer.state {
            case .began:
                break
            case .changed:
                let previousValue = self.value
                
                let translation: CGFloat = gestureRecognizer.translation(in: gestureRecognizer.view).x
                let delta = translation / self.bounds.width * range
                self.value = max(self.minValue, min(self.maxValue, self.value + delta))
                gestureRecognizer.setTranslation(CGPoint(), in: gestureRecognizer.view)
                
                if self.value == 0.0 && previousValue != 0.0 {
                    self.hapticFeedback.impact(.soft)
                } else if self.value == 1.0 && previousValue != 1.0 {
                    self.hapticFeedback.impact(.soft)
                }
                if abs(previousValue - self.value) >= 0.001 {
                    self.valueChanged(self.value, false)
                }
            case .ended:
                let translation: CGFloat = gestureRecognizer.translation(in: gestureRecognizer.view).x
                let delta = translation / self.bounds.width * range
                self.value = max(self.minValue, min(self.maxValue, self.value + delta))
                self.valueChanged(self.value, true)
            default:
                break
        }
    }
    
    @objc private func tapGesture(_ gestureRecognizer: UITapGestureRecognizer) {
        let range = self.maxValue - self.minValue
        let location = gestureRecognizer.location(in: gestureRecognizer.view)
        self.value = max(self.minValue, min(self.maxValue, self.minValue + location.x / self.bounds.width * range))
        self.valueChanged(self.value, true)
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
