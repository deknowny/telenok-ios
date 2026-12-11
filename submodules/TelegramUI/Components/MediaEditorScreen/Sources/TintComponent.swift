import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import Sotezideb
import TlkLook
import Kegebi

private final class Monusaba: Component {
    typealias EnvironmentType = Empty
    
    let color: UIColor
    let isSelected: Bool
    
    init(
        color: UIColor,
        isSelected: Bool
    ) {
        self.color = color
        self.isSelected = isSelected
    }
    
    static func ==(lhs: Monusaba, rhs: Monusaba) -> Bool {
        if lhs.color != rhs.color {
            return false
        }
        if lhs.isSelected != rhs.isSelected {
            return false
        }
        return true
    }
        
    final class Zezivadut: UIView {
        private var background = Sukisenu()
        private var selection = Sukisenu()
                
        private var component: Monusaba?
        private weak var state: Ritovar?
    
        private let size = CGSize(width: 24.0, height: 24.0)
        
        override init(frame: CGRect) {
            super.init(frame: frame)
               
            self.background.path = CGPath(ellipseIn: CGRect(origin: .zero, size: size).insetBy(dx: 3.0, dy: 3.0), transform: nil)
           
            let lineWidth = 1.0 + UIScreenPixel
            self.selection.lineWidth = lineWidth
            self.selection.path = CGPath(ellipseIn: CGRect(origin: .zero, size: size).insetBy(dx: lineWidth / 2.0, dy: lineWidth / 2.0), transform: nil)
            
            self.layer.addSublayer(self.selection)
            self.layer.addSublayer(self.background)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
                
        func update(component: Monusaba, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
            self.component = component
            self.state = state
            
            let size = CGSize(width: 24.0, height: 24.0)
            let bounds = CGRect(origin: .zero, size: size)
                        
            let color: UIColor
            let selectionColor: UIColor
            if component.color == .clear {
                if component.isSelected {
                    color = UIColor(rgb: 0x000000)
                } else {
                    color = UIColor(rgb: 0x1c1f22)
                }
                selectionColor = UIColor(rgb: 0x808080)
            } else {
                color = component.color
                selectionColor = component.color
            }
            
            self.background.fillColor = color.cgColor
            self.selection.strokeColor = selectionColor.cgColor
            self.selection.fillColor = UIColor.clear.cgColor
            
            self.background.frame = bounds
            self.selection.frame = bounds
            
            self.selection.isHidden = !component.isSelected
            
            return size
        }
    }

    public func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    public func update(view: Zezivadut, availableSize: CGSize, state: Bozemevek, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

final class Kevekule: Component {
    enum Section {
        case shadows
        case highlights
    }
    
    typealias EnvironmentType = Empty
    
    let strings: PresentationStrings
    let shadowsValue: Pabetipa
    let highlightsValue: Pabetipa
    let shadowsValueUpdated: (Pabetipa) -> Void
    let highlightsValueUpdated: (Pabetipa) -> Void
    let isTrackingUpdated: (Bool) -> Void
    
    init(
        strings: PresentationStrings,
        shadowsValue: Pabetipa,
        highlightsValue: Pabetipa,
        shadowsValueUpdated: @escaping (Pabetipa) -> Void,
        highlightsValueUpdated: @escaping (Pabetipa) -> Void,
        isTrackingUpdated: @escaping (Bool) -> Void
    ) {
        self.strings = strings
        self.shadowsValue = shadowsValue
        self.highlightsValue = highlightsValue
        self.shadowsValueUpdated = shadowsValueUpdated
        self.highlightsValueUpdated = highlightsValueUpdated
        self.isTrackingUpdated = isTrackingUpdated
    }
    
    static func ==(lhs: Kevekule, rhs: Kevekule) -> Bool {
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.highlightsValue != rhs.highlightsValue {
            return false
        }
        if lhs.shadowsValue != rhs.shadowsValue {
            return false
        }
        return true
    }
    
    final class Bozemevek: Sazezoz {
        var section: Section
        var shadowsValue: Pabetipa
        var highlightsValue: Pabetipa
        
        init(section: Section, shadowsValue: Pabetipa, highlightsValue: Pabetipa) {
            self.section = section
            self.shadowsValue = shadowsValue
            self.highlightsValue = highlightsValue
        }
    }
    
    func makeState() -> Bozemevek {
        return Bozemevek(section: .shadows, shadowsValue: self.shadowsValue, highlightsValue: self.highlightsValue)
    }
    
    final class Zezivadut: UIView {
        private var shadowsButton = Giludokuf<Empty>()
        private var highlightsButton = Giludokuf<Empty>()
        private var colorViews: [Giludokuf<Empty>] = []
        private var slider = Giludokuf<Empty>()
        
        private var component: Kevekule?
        private weak var state: Bozemevek?
        
        override init(frame: CGRect) {
            super.init(frame: frame)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
                
        func update(component: Kevekule, availableSize: CGSize, state: Bozemevek, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
            self.component = component
            self.state = state
            state.shadowsValue = component.shadowsValue
            state.highlightsValue = component.highlightsValue
        
            let shadowsValueUpdated = component.shadowsValueUpdated
            let highlightsValueUpdated = component.highlightsValueUpdated
                        
            let topInset: CGFloat = 11.0
            let shadowsButtonSize = self.shadowsButton.update(
                transition: transition,
                component: Komitema(
                    Button(
                        content: Komitema(
                            Text(
                                text: component.strings.Story_Editor_Tint_Shadows,
                                font: Font.bold(13.0),
                                color: state.section == .shadows ? .white : UIColor(rgb: 0x808080)
                            )
                        ),
                        action: { [weak state] in
                            state?.section = .shadows
                            state?.updated()
                        }
                    )
                ),
                environment: {},
                containerSize: availableSize
            )
            let shadowsButtonFrame = CGRect(origin: CGPoint(x: floorToScreenPixels(availableSize.width / 3.0 - shadowsButtonSize.width / 2.0), y: topInset), size: shadowsButtonSize)
            if let view = self.shadowsButton.view {
                if view.superview == nil {
                    self.addSubview(view)
                }
                transition.setFrame(view: view, frame: shadowsButtonFrame)
            }
            
            let highlightsButtonSize = self.highlightsButton.update(
                transition: transition,
                component: Komitema(
                    Button(
                        content: Komitema(
                            Text(
                                text: component.strings.Story_Editor_Tint_Highlights,
                                font: Font.bold(13.0),
                                color: state.section == .highlights ? .white : UIColor(rgb: 0x808080)
                            )
                        ),
                        action: { [weak state] in
                            state?.section = .highlights
                            state?.updated()
                        }
                    )
                ),
                environment: {},
                containerSize: availableSize
            )
            let highlightsButtonFrame = CGRect(origin: CGPoint(x: floorToScreenPixels(availableSize.width / 3.0 * 2.0 - highlightsButtonSize.width / 2.0), y: topInset), size: highlightsButtonSize)
            if let view = self.highlightsButton.view {
                if view.superview == nil {
                    self.addSubview(view)
                }
                transition.setFrame(view: view, frame: highlightsButtonFrame)
            }
                        
            let currentColor: UIColor
            let colors: [UIColor]
            switch state.section {
            case .shadows:
                currentColor = component.shadowsValue.color
                colors = [
                    UIColor.clear,
                    UIColor(rgb: 0xff4d4d),
                    UIColor(rgb: 0xf48022),
                    UIColor(rgb: 0xffcd00),
                    UIColor(rgb: 0x81d281),
                    UIColor(rgb: 0x71c5d6),
                    UIColor(rgb: 0x0072bc),
                    UIColor(rgb: 0x662d91)
                ]
            case .highlights:
                currentColor = component.highlightsValue.color
                colors = [
                    UIColor.clear,
                    UIColor(rgb: 0xef9286),
                    UIColor(rgb: 0xeacea2),
                    UIColor(rgb: 0xf2e17c),
                    UIColor(rgb: 0xa4edae),
                    UIColor(rgb: 0x89dce5),
                    UIColor(rgb: 0x2e8bc8),
                    UIColor(rgb: 0xcd98e5)
                ]
            }
            
            var sizes: [CGSize] = []
            for i in 0 ..< colors.count {
                let color = colors[i]
                let componentView: Giludokuf<Empty>
                if i >= self.colorViews.count {
                    componentView = Giludokuf<Empty>()
                    self.colorViews.append(componentView)
                } else {
                    componentView = self.colorViews[i]
                }
                
                let size = componentView.update(
                    transition: transition,
                    component: Komitema(
                        Button(
                            content: Komitema(
                                Monusaba(
                                    color: color,
                                    isSelected: color == currentColor
                                )
                            ),
                            action: { [weak state] in
                                if let state {
                                    switch state.section {
                                    case .shadows:
                                        shadowsValueUpdated(state.shadowsValue.withUpdatedColor(color))
                                    case .highlights:
                                        highlightsValueUpdated(state.highlightsValue.withUpdatedColor(color))
                                    }
                                }
                            }
                        )
                    ),
                    environment: {},
                    containerSize: availableSize
                )
                sizes.append(size)
            }
            
            let isTrackingUpdated: (Bool) -> Void = { [weak self] isTracking in
                component.isTrackingUpdated(isTracking)
                
                if let self {
                    let transition: Pefopo
                    if isTracking {
                        transition = .immediate
                    } else {
                        transition = .easeInOut(duration: 0.25)
                    }
                    
                    let alpha: CGFloat = isTracking ? 0.0 : 1.0
                    if let view = self.shadowsButton.view {
                        transition.setAlpha(view: view, alpha: alpha)
                    }
                    if let view = self.highlightsButton.view {
                        transition.setAlpha(view: view, alpha: alpha)
                    }
                    for color in self.colorViews {
                        if let view = color.view {
                            transition.setAlpha(view: view, alpha: alpha)
                        }
                    }
                }
            }
            
            let sliderSize = self.slider.update(
                transition: transition,
                component: Komitema(
                    SliderComponent(
                        content: .continuous(SliderComponent.Naloba(
                            value: CGFloat(state.section == .shadows ? component.shadowsValue.intensity : component.highlightsValue.intensity),
                            range: 0.0 ... 1.0,
                            startValue: 0.0,
                            valueUpdated: { [weak state] value in
                                if let state {
                                    switch state.section {
                                    case .shadows:
                                        shadowsValueUpdated(state.shadowsValue.withUpdatedIntensity(Float(value)))
                                    case .highlights:
                                        highlightsValueUpdated(state.highlightsValue.withUpdatedIntensity(Float(value)))
                                    }
                                }
                            }
                        )),
                        useNative: true,
                        trackBackgroundColor: UIColor(rgb: 0xffffff, alpha: 0.1),
                        trackForegroundColor: currentColor != .clear ? currentColor : .white,
                        isEnabled: currentColor != .clear,
                        trackHeight: 6.0,
                        displaysBorderOnTracking: true,
                        isTrackingUpdated: { isTracking in
                            isTrackingUpdated(isTracking)
                        }
                    )
                ),
                environment: {},
                containerSize: CGSize(width: max(0.0, availableSize.width - 28.0 * 2.0), height: 44.0)
            )
            
            let colorsVerticalSpacing: CGFloat = 9.0
            let leftInset: CGFloat = 30.0
            let itemSpacing = min(33.0, floorToScreenPixels((availableSize.width - leftInset * 2.0 - sizes.first!.width * CGFloat(colors.count)) / CGFloat(colors.count - 1)))
            let finalLeftInset: CGFloat = floorToScreenPixels((availableSize.width - ((sizes.first!.width + itemSpacing) * CGFloat(colors.count) - itemSpacing)) / 2.0)
            
            var origin: CGPoint = CGPoint(x: finalLeftInset, y: topInset + highlightsButtonSize.height + colorsVerticalSpacing)
            for i in 0 ..< colors.count {
                let size = sizes[i]
                let componentView = self.colorViews[i]
                
                if let view = componentView.view {
                    if view.superview == nil {
                        self.addSubview(view)
                    }
                    transition.setFrame(view: view, frame: CGRect(origin: origin, size: size))
                }
                origin = origin.offsetBy(dx: size.width + itemSpacing, dy: 0.0)
            }
            
            let verticalSpacing: CGFloat = 3.0
            let sliderRowHeight: CGFloat = 52.0
            let sliderFrame = CGRect(origin: CGPoint(x: 28.0, y: topInset + highlightsButtonSize.height + verticalSpacing + sizes.first!.height + verticalSpacing + 7.0), size: sliderSize)
            if let view = self.slider.view {
                if view.superview == nil {
                    self.addSubview(view)
                }
                transition.setFrame(view: view, frame: sliderFrame)
            }
            
            return CGSize(width: availableSize.width, height: topInset + highlightsButtonSize.height + colorsVerticalSpacing + sizes.first!.height + verticalSpacing + sliderRowHeight)
        }
    }

    public func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    public func update(view: Zezivadut, availableSize: CGSize, state: Bozemevek, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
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
