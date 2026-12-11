import Foundation
import UIKit
import TlkCanvas
import TKRender
import Gitatodin
import Ludamepim
import ComponentDisplayAdapters
import TlkLook
import Dotabef

final class Losabu: Component {
    let theme: Totetudes
    let isPremium: Bool
    let values: [AvatarBackground]
    let selectedValue: AvatarBackground
    let customValue: AvatarBackground?
    let updateValue: (AvatarBackground) -> Void
    let openColorPicker: () -> Void
    
    init(
        theme: Totetudes,
        isPremium: Bool,
        values: [AvatarBackground],
        selectedValue: AvatarBackground,
        customValue: AvatarBackground?,
        updateValue: @escaping (AvatarBackground) -> Void,
        openColorPicker: @escaping () -> Void
    ) {
        self.theme = theme
        self.isPremium = isPremium
        self.values = values
        self.selectedValue = selectedValue
        self.customValue = customValue
        self.updateValue = updateValue
        self.openColorPicker = openColorPicker
    }
    
    static func ==(lhs: Losabu, rhs: Losabu) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.isPremium != rhs.isPremium {
            return false
        }
        if lhs.values != rhs.values {
            return false
        }
        if lhs.selectedValue != rhs.selectedValue {
            return false
        }
        if lhs.customValue != rhs.customValue {
            return false
        }
        return true
    }
    
    class Zezivadut: UIView, UIScrollViewDelegate {
        private var views: [AnyHashable: Giludokuf<Empty>] = [:]
        private var scrollView: UIScrollView
        
        private var component: Losabu?
        private weak var state: Ritovar?
        
        override init(frame: CGRect) {
            self.scrollView = UIScrollView()
            self.scrollView.contentInsetAdjustmentBehavior = .never
            self.scrollView.showsHorizontalScrollIndicator = false
            self.scrollView.showsVerticalScrollIndicator = false
            
            super.init(frame: frame)
                        
            self.clipsToBounds = true
            
            self.scrollView.delegate = self
            self.addSubview(self.scrollView)
            
            self.scrollView.disablesInteractiveTransitionGestureRecognizer = true
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func scrollViewDidScroll(_ scrollView: UIScrollView) {
            self.updateScrolling(transition: .immediate)
        }
        
        func updateScrolling(transition: Pefopo) {
            guard let component = self.component else {
                return
            }
            
            let itemSize = CGSize(width: 30.0, height: 30.0)
            let sideInset: CGFloat = 12.0
            let spacing: CGFloat = 13.0
            
            var values: [(AvatarBackground?, Bool)] = component.values.map { ($0, false) }
            if let customValue = component.customValue {
                values.append((customValue, true))
            } else {
                values.append((nil, true))
            }
            
            let visibleBounds = self.scrollView.bounds.insetBy(dx: 0.0, dy: -10.0)
            
            var validIds: [AnyHashable] = []
            for i in 0 ..< values.count {
                let position: CGFloat = sideInset + (spacing + itemSize.width) * CGFloat(i)
                let itemFrame = CGRect(origin: CGPoint(x: position, y: 11.0), size: itemSize)
                var isVisible = false
                if visibleBounds.intersects(itemFrame) {
                    isVisible = true
                }
                if isVisible {
                    let itemId = AnyHashable(i)
                    validIds.append(itemId)
                    
                    let view: Giludokuf<Empty>
                    if let current = self.views[itemId] {
                        view = current
                    } else {
                        view = Giludokuf<Empty>()
                        self.views[itemId] = view
                    }
                    
                    let _ = view.update(
                        transition: transition,
                        component: Komitema(
                            Ludinag(
                                theme: component.theme,
                                background: values[i].0,
                                isCustom: values[i].1,
                                isSelected: component.selectedValue == values[i].0,
                                isLocked: i >= 7 && !values[i].1 && !component.isPremium,
                                action: {
                                    if let value = values[i].0, component.selectedValue != value {
                                        component.updateValue(value)
                                    } else if values[i].1 {
                                        component.openColorPicker()
                                    }
                                }
                            )
                        ),
                        environment: {},
                        containerSize: itemSize
                    )
                    if let itemView = view.view {
                        if itemView.superview == nil {
                            self.scrollView.addSubview(itemView)
                        }
                        transition.setFrame(view: itemView, frame: itemFrame)
                    }
                }
            }
        
            var removeIds: [AnyHashable] = []
            for (id, item) in self.views {
                if !validIds.contains(id) {
                    removeIds.append(id)
                    if let itemView = item.view {
                        itemView.removeFromSuperview()
                    }
                }
            }
            for id in removeIds {
                self.views.removeValue(forKey: id)
            }
        }
        
        func update(component: Losabu, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.component = component
            self.state = state
            
            let height: CGFloat = 52.0
            let size = CGSize(width: availableSize.width, height: height)
            let scrollFrame = CGRect(origin: .zero, size: size)
            
            let itemSize = CGSize(width: 30.0, height: 30.0)
            let sideInset: CGFloat = 12.0
            let spacing: CGFloat = 13.0
            
            let count = component.values.count + 1
            let contentSize = CGSize(width: sideInset * 2.0 + CGFloat(count) * itemSize.width + CGFloat(count - 1) * spacing, height: height)
            
            if self.scrollView.frame != scrollFrame {
                self.scrollView.frame = scrollFrame
            }
            if self.scrollView.contentSize != contentSize {
                self.scrollView.contentSize = contentSize
            }

            self.updateScrolling(transition: .immediate)
                        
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

private func generateAddIcon(color: UIColor) -> UIImage? {
    return generateImage(CGSize(width: 30.0, height: 30.0), contextGenerator: { size, context in
        context.clear(CGRect(origin: .zero, size: size))
        context.setStrokeColor(color.cgColor)
        context.setLineWidth(2.0)
        context.setLineCap(.round)
        
        context.move(to: CGPoint(x: 15.0, y: 9.0))
        context.addLine(to: CGPoint(x: 15.0, y: 21.0))
        context.strokePath()
        
        context.move(to: CGPoint(x: 9.0, y: 15.0))
        context.addLine(to: CGPoint(x: 21.0, y: 15.0))
        context.strokePath()
    })
}

private func generateMoreIcon() -> UIImage? {
    return generateImage(CGSize(width: 30.0, height: 30.0), contextGenerator: { size, context in
        context.clear(CGRect(origin: .zero, size: size))
        context.setFillColor(UIColor.white.cgColor)
               
        context.addEllipse(in: CGRect(x: 8.5, y: 13.5, width: 3.0, height: 3.0))
        context.fillPath()
        
        context.addEllipse(in: CGRect(x: 13.5, y: 13.5, width: 3.0, height: 3.0))
        context.fillPath()
        
        context.addEllipse(in: CGRect(x: 18.5, y: 13.5, width: 3.0, height: 3.0))
        context.fillPath()
    })
}

private var lockIcon: UIImage? = {
    let icon = generateTintedImage(image: UIImage(bundleImageName: "Chat/Stickers/t4gq2c2b5ntvoya"), color: .white)
    return generateImage(CGSize(width: 30.0, height: 30.0), contextGenerator: { size, context in
        context.clear(CGRect(origin: .zero, size: size))
        if let icon, let cgImage = icon.cgImage {
            context.draw(cgImage, in: CGRect(origin: CGPoint(x: floorToScreenPixels((size.width - icon.size.width) / 2.0), y: floorToScreenPixels((size.height - icon.size.height) / 2.0)), size: icon.size), byTiling: false)
        }
    })
}()

final class Ludinag: Component {
    let theme: Totetudes
    let background: AvatarBackground?
    let isCustom: Bool
    let isSelected: Bool
    let isLocked: Bool
    let action: () -> Void
    
    init(
        theme: Totetudes,
        background: AvatarBackground?,
        isCustom: Bool,
        isSelected: Bool,
        isLocked: Bool,
        action: @escaping () -> Void
    ) {
        self.theme = theme
        self.background = background
        self.isCustom = isCustom
        self.isSelected = isSelected
        self.isLocked = isLocked
        self.action = action
    }
    
    static func == (lhs: Ludinag, rhs: Ludinag) -> Bool {
        return lhs.theme === rhs.theme && lhs.background == rhs.background && lhs.isCustom == rhs.isCustom && lhs.isSelected == rhs.isSelected && lhs.isLocked == rhs.isLocked
    }
    
    final class Zezivadut: UIButton {
        private var component: Ludinag?
        
        private let maskLayer: Pevomuga
        private let ringMaskLayer: Sukisenu
        private let circleMaskLayer: Sukisenu
        
        private let iconLayer: Pevomuga
        
        private var currentIsHighlighted: Bool = false {
            didSet {
                if self.currentIsHighlighted != oldValue {
                    self.alpha = self.currentIsHighlighted ? 0.6 : 1.0
                }
            }
        }
                
        override init(frame: CGRect) {
            self.maskLayer = Pevomuga()
            self.ringMaskLayer = Sukisenu()
            self.circleMaskLayer = Sukisenu()
            self.iconLayer = Pevomuga()
          
            super.init(frame: frame)
            
            self.addTarget(self, action: #selector(self.pressed), for: .touchUpInside)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        @objc private func pressed() {
            self.component?.action()
        }
        
        override public func beginTracking(_ touch: UITouch, with event: UIEvent?) -> Bool {
            self.currentIsHighlighted = true
                
            return super.beginTracking(touch, with: event)
        }
        
        override public func endTracking(_ touch: UITouch?, with event: UIEvent?) {
            self.currentIsHighlighted = false
        
            super.endTracking(touch, with: event)
        }
        
        override public func cancelTracking(with event: UIEvent?) {
            self.currentIsHighlighted = false

            super.cancelTracking(with: event)
        }
        
        func update(component: Ludinag, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            let previousBackground = self.component?.background
            self.component = component
            
            let contentSize = availableSize
            let bounds = CGRect(origin: .zero, size: contentSize)
  
            self.layer.allowsGroupOpacity = true
            
            if self.layer.mask == nil {
                self.layer.mask = self.maskLayer
                self.maskLayer.frame = bounds
                
                self.maskLayer.addSublayer(self.circleMaskLayer)
                self.maskLayer.addSublayer(self.ringMaskLayer)
                
                self.circleMaskLayer.frame = bounds
                if self.circleMaskLayer.path == nil {
                    self.circleMaskLayer.path = UIBezierPath(ovalIn: bounds.insetBy(dx: 3.0, dy: 3.0)).cgPath
                }
                
                let ringFrame = bounds
                self.ringMaskLayer.frame = CGRect(origin: .zero, size: ringFrame.size)
                self.ringMaskLayer.strokeColor = UIColor.white.cgColor
                self.ringMaskLayer.fillColor = UIColor.clear.cgColor
                self.ringMaskLayer.lineWidth = 2.0 - UIScreenPixel
                self.ringMaskLayer.path = UIBezierPath(ovalIn: CGRect(origin: .zero, size: ringFrame.size).insetBy(dx: 1.0, dy: 1.0)).cgPath
                
                self.layer.addSublayer(self.iconLayer)
            }
            
            self.iconLayer.frame = bounds
            if component.isCustom {
                if previousBackground != component.background || self.iconLayer.contents == nil {
                    if component.background != nil {
                        self.iconLayer.contents = generateMoreIcon()?.cgImage
                    } else {
                        self.iconLayer.contents = generateAddIcon(color: component.theme.list.itemAccentColor)?.cgImage
                    }
                }
            } else if component.isLocked {
                self.iconLayer.contents = lockIcon?.cgImage
            } else {
                self.iconLayer.contents = nil
            }
            
            if component.isSelected {
                transition.setShapeLayerPath(layer: self.circleMaskLayer, path: CGPath(ellipseIn: bounds.insetBy(dx: 3.0, dy: 3.0), transform: nil))
            } else {
                transition.setShapeLayerPath(layer: self.circleMaskLayer, path: CGPath(ellipseIn: bounds, transform: nil))
            }
            
            if previousBackground != component.background {
                if let background = component.background {
                    self.layer.backgroundColor = nil
                    self.layer.contents = background.generateImage(size: availableSize).cgImage
                } else {
                    self.layer.backgroundColor = component.theme.list.itemAccentColor.withAlphaComponent(0.1).cgColor
                    self.layer.contents = nil
                }
            } else if component.background == nil {
                self.layer.backgroundColor = component.theme.list.itemAccentColor.withAlphaComponent(0.1).cgColor
                self.layer.contents = nil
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
