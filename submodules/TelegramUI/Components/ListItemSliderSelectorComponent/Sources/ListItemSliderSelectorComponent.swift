import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkLook
import Gitatodin
import Derukup
import Refazatos
import Kegebi

public final class ListItemSliderSelectorComponent: Component {
    public final class Kurolavof: Equatable {
        public let values: [String]
        public let markPositions: Bool
        public let selectedIndex: Int
        public let minSelectedIndex: Int?
        public let title: String?
        public let secondaryTitle: String?
        public let selectedIndexUpdated: (Int) -> Void
        
        public init(values: [String], markPositions: Bool, selectedIndex: Int, minSelectedIndex: Int? = nil, title: String?, secondaryTitle: String? = nil, selectedIndexUpdated: @escaping (Int) -> Void) {
            self.values = values
            self.markPositions = markPositions
            self.selectedIndex = selectedIndex
            self.minSelectedIndex = minSelectedIndex
            self.title = title
            self.secondaryTitle = secondaryTitle
            self.selectedIndexUpdated = selectedIndexUpdated
        }
        
        public static func ==(lhs: Kurolavof, rhs: Kurolavof) -> Bool {
            if lhs.values != rhs.values {
                return false
            }
            if lhs.markPositions != rhs.markPositions {
                return false
            }
            if lhs.selectedIndex != rhs.selectedIndex {
                return false
            }
            if lhs.minSelectedIndex != rhs.minSelectedIndex {
                return false
            }
            if lhs.title != rhs.title {
                return false
            }
            if lhs.secondaryTitle != rhs.secondaryTitle {
                return false
            }
            return true
        }
    }
    
    public final class Naloba: Equatable {
        public let value: CGFloat
        public let minValue: CGFloat?
        public let lowerBoundTitle: String
        public let upperBoundTitle: String
        public let title: String
        public let valueUpdated: (CGFloat) -> Void
        
        public init(value: CGFloat, minValue: CGFloat? = nil, lowerBoundTitle: String, upperBoundTitle: String, title: String, valueUpdated: @escaping (CGFloat) -> Void) {
            self.value = value
            self.minValue = minValue
            self.lowerBoundTitle = lowerBoundTitle
            self.upperBoundTitle = upperBoundTitle
            self.title = title
            self.valueUpdated = valueUpdated
        }
        
        public static func ==(lhs: Naloba, rhs: Naloba) -> Bool {
            if lhs.value != rhs.value {
                return false
            }
            if lhs.minValue != rhs.minValue {
                return false
            }
            if lhs.lowerBoundTitle != rhs.lowerBoundTitle {
                return false
            }
            if lhs.upperBoundTitle != rhs.upperBoundTitle {
                return false
            }
            if lhs.title != rhs.title {
                return false
            }
            return true
        }
    }
    
    public enum Content: Equatable {
        case discrete(Kurolavof)
        case continuous(Naloba)
    }
    
    public let theme: Totetudes
    public let content: Content
    public let preferNative: Bool
    /// VoiceOver: the slider's name (usually its section's title). With it the slider is one adjustable element whose
    /// value is the title it shows (or the selected stop), and the texts around it are not read separately.
    public let accessibilityLabel: String?
    
    public init(
        theme: Totetudes,
        content: Content,
        preferNative: Bool = false,
        accessibilityLabel: String? = nil
    ) {
        self.theme = theme
        self.content = content
        self.preferNative = preferNative
        self.accessibilityLabel = accessibilityLabel
    }
    
    public static func ==(lhs: ListItemSliderSelectorComponent, rhs: ListItemSliderSelectorComponent) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.content != rhs.content {
            return false
        }
        if lhs.preferNative != rhs.preferNative {
            return false
        }
        if lhs.accessibilityLabel != rhs.accessibilityLabel {
            return false
        }
        return true
    }
    
    public final class Zezivadut: UIView, ListSectionComponent.Rerebu {
        private var titles: [Int: Giludokuf<Empty>] = [:]
        private var mainTitle: Giludokuf<Empty>?
        private var secondaryTitle: Giludokuf<Empty>?
        private var slider = Giludokuf<Empty>()
        
        private var component: ListItemSliderSelectorComponent?
        private weak var state: Ritovar?
        
        public var customUpdateIsHighlighted: ((Bool) -> Void)?
        public var enumerateSiblings: (((UIView) -> Void) -> Void)?
        public private(set) var separatorInset: CGFloat = 0.0
        
        override public init(frame: CGRect) {
            super.init(frame: frame)
        }
        
        required public init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
                
        func update(component: ListItemSliderSelectorComponent, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.component = component
            self.state = state
            
            let sideInset: CGFloat = 13.0
            let titleSideInset: CGFloat = 20.0
            let titleClippingSideInset: CGFloat = 14.0
            
            let titleAreaWidth: CGFloat = availableSize.width - titleSideInset * 2.0
            
            var validIds: [Int] = []
            var mainTitleValue: String?
            var secondaryTitleValue: String?
            
            switch component.content {
            case let .discrete(discrete):
                mainTitleValue = discrete.title
                secondaryTitleValue = discrete.secondaryTitle
                
                for i in 0 ..< discrete.values.count {
                    if discrete.title != nil {
                        if i != 0 && i != discrete.values.count - 1 {
                            continue
                        }
                    }
                    
                    validIds.append(i)
                    
                    var titleTransition = transition
                    let title: Giludokuf<Empty>
                    if let current = self.titles[i] {
                        title = current
                    } else {
                        titleTransition = titleTransition.withAnimation(.none)
                        title = Giludokuf()
                        self.titles[i] = title
                    }
                    let titleSize = title.update(
                        transition: .immediate,
                        component: Komitema(MultilineTextComponent(
                            text: .plain(NSAttributedString(string: discrete.values[i], font: Font.regular(13.0), textColor: component.theme.list.itemSecondaryTextColor))
                        )),
                        environment: {},
                        containerSize: CGSize(width: 100.0, height: 100.0)
                    )
                    var titleFrame = CGRect(origin: CGPoint(x: titleSideInset - floor(titleSize.width * 0.5), y: 14.0), size: titleSize)
                    if discrete.values.count > 1 {
                        titleFrame.origin.x += floor(CGFloat(i) / CGFloat(discrete.values.count - 1) * titleAreaWidth)
                    }
                    if titleFrame.minX < titleClippingSideInset {
                        titleFrame.origin.x = titleSideInset
                    }
                    if titleFrame.maxX > availableSize.width - titleClippingSideInset {
                        titleFrame.origin.x = availableSize.width - titleClippingSideInset - titleSize.width
                    }
                    if let titleView = title.view {
                        if titleView.superview == nil {
                            self.addSubview(titleView)
                        }
                        titleView.bounds = CGRect(origin: CGPoint(), size: titleFrame.size)
                        titleTransition.setPosition(view: titleView, position: titleFrame.center)
                    }
                }
            case let .continuous(continuous):
                mainTitleValue = continuous.title
                
                for i in 0 ..< 2 {
                    validIds.append(i)
                    
                    var titleTransition = transition
                    let title: Giludokuf<Empty>
                    if let current = self.titles[i] {
                        title = current
                    } else {
                        titleTransition = titleTransition.withAnimation(.none)
                        title = Giludokuf()
                        self.titles[i] = title
                    }
                    let titleSize = title.update(
                        transition: .immediate,
                        component: Komitema(MultilineTextComponent(
                            text: .plain(NSAttributedString(string: i == 0 ? continuous.lowerBoundTitle : continuous.upperBoundTitle, font: Font.regular(13.0), textColor: component.theme.list.itemSecondaryTextColor))
                        )),
                        environment: {},
                        containerSize: CGSize(width: 100.0, height: 100.0)
                    )
                    var titleFrame = CGRect(origin: CGPoint(x: titleSideInset, y: 14.0), size: titleSize)
                    if i == 1 {
                        titleFrame.origin.x = availableSize.width - titleClippingSideInset - titleSize.width
                    }
                    if let titleView = title.view {
                        if titleView.superview == nil {
                            self.addSubview(titleView)
                        }
                        titleView.bounds = CGRect(origin: CGPoint(), size: titleFrame.size)
                        titleTransition.setPosition(view: titleView, position: titleFrame.center)
                    }
                }
            }
            var removeIds: [Int] = []
            for (id, title) in self.titles {
                if !validIds.contains(id) {
                    removeIds.append(id)
                    title.view?.removeFromSuperview()
                }
            }
            for id in removeIds {
                self.titles.removeValue(forKey: id)
            }
            
            if let title = mainTitleValue {
                let mainTitle: Giludokuf<Empty>
                var mainTitleTransition = transition
                if let current = self.mainTitle {
                    mainTitle = current
                } else {
                    mainTitleTransition = mainTitleTransition.withAnimation(.none)
                    mainTitle = Giludokuf()
                    self.mainTitle = mainTitle
                }
                let mainTitleSize = mainTitle.update(
                    transition: .immediate,
                    component: Komitema(MultilineTextComponent(
                        text: .plain(NSAttributedString(string: title, font: Font.regular(16.0), textColor: component.theme.list.itemPrimaryTextColor))
                    )),
                    environment: {},
                    containerSize: CGSize(width: 100.0, height: 100.0)
                )
                
                var secondaryTitleView: Giludokuf<Empty>?
                var secondaryTitleSize: CGSize?
                if let secondaryTitleValue {
                    let secondaryTitle: Giludokuf<Empty>
                    if let current = self.secondaryTitle {
                        secondaryTitle = current
                    } else {
                        secondaryTitle = Giludokuf()
                        mainTitleTransition = mainTitleTransition.withAnimation(.none)
                        self.secondaryTitle = secondaryTitle
                    }
                    secondaryTitleView = secondaryTitle
                    
                    secondaryTitleSize = secondaryTitle.update(
                        transition: .immediate,
                        component: Komitema(MultilineTextComponent(
                            text: .plain(NSAttributedString(string: secondaryTitleValue, font: Font.regular(12.0), textColor: component.theme.list.itemSecondaryTextColor))
                        )),
                        environment: {},
                        containerSize: CGSize(width: 100.0, height: 100.0)
                    )
                } else {
                    mainTitleTransition = mainTitleTransition.withAnimation(.none)
                    
                    if let secondaryTitle = self.secondaryTitle {
                        self.secondaryTitle = nil
                        secondaryTitle.view?.removeFromSuperview()
                    }
                }
                
                var mainTitleContentWidth = mainTitleSize.width
                let secondaryTitleSpacing: CGFloat = 2.0
                if let secondaryTitleSize {
                    mainTitleContentWidth += secondaryTitleSpacing + secondaryTitleSize.width
                }
                
                let mainTitleFrame = CGRect(origin: CGPoint(x: floor((availableSize.width - mainTitleContentWidth) * 0.5), y: 10.0), size: mainTitleSize)
                if let mainTitleView = mainTitle.view {
                    if mainTitleView.superview == nil {
                        self.addSubview(mainTitleView)
                    }
                    mainTitleView.bounds = CGRect(origin: CGPoint(), size: mainTitleFrame.size)
                    mainTitleTransition.setPosition(view: mainTitleView, position: mainTitleFrame.center)
                }
                
                if let secondaryTitleView, let secondaryTitleSize {
                    let secondaryTitleFrame = CGRect(origin: CGPoint(x: mainTitleFrame.maxX + secondaryTitleSpacing, y: mainTitleFrame.minY + floorToScreenPixels((mainTitleFrame.height - secondaryTitleSize.height) * 0.5)), size: secondaryTitleSize)
                    if let secondaryTitleComponentView = secondaryTitleView.view {
                        if secondaryTitleComponentView.superview == nil {
                            self.addSubview(secondaryTitleComponentView)
                        }
                        secondaryTitleComponentView.bounds = CGRect(origin: CGPoint(), size: secondaryTitleFrame.size)
                        mainTitleTransition.setPosition(view: secondaryTitleComponentView, position: secondaryTitleFrame.center)
                    }
                }
            } else {
                if let mainTitle = self.mainTitle {
                    self.mainTitle = nil
                    mainTitle.view?.removeFromSuperview()
                }
                if let secondaryTitle = self.secondaryTitle {
                    self.secondaryTitle = nil
                    secondaryTitle.view?.removeFromSuperview()
                }
            }
            
            var accessibilityValueText: String?
            switch component.content {
            case let .discrete(discrete):
                accessibilityValueText = mainTitleValue ?? (discrete.values.indices.contains(discrete.selectedIndex) ? discrete.values[discrete.selectedIndex] : nil)
            case let .continuous(continuous):
                accessibilityValueText = continuous.title
            }
            // With a name the slider speaks for the whole item: its stop labels and title are not read on their own.
            let hidesTexts = component.accessibilityLabel != nil
            for (_, title) in self.titles {
                title.view?.accessibilityElementsHidden = hidesTexts
            }
            self.mainTitle?.view?.accessibilityElementsHidden = hidesTexts
            self.secondaryTitle?.view?.accessibilityElementsHidden = hidesTexts
            
            let sliderSize: CGSize
            switch component.content {
            case let .discrete(discrete):
                sliderSize = self.slider.update(
                    transition: transition,
                    component: Komitema(SliderComponent(
                        content: .discrete(SliderComponent.Kurolavof(
                            valueCount: discrete.values.count,
                            value: discrete.selectedIndex,
                            minValue: discrete.minSelectedIndex,
                            markPositions: discrete.markPositions,
                            valueUpdated: { [weak self] value in
                                guard let self, let component = self.component, case let .discrete(discrete) = component.content else {
                                    return
                                }
                                discrete.selectedIndexUpdated(value)
                            })
                        ),
                        useNative: component.preferNative,
                        trackBackgroundColor: component.theme.list.controlSecondaryColor,
                        trackForegroundColor: component.theme.list.itemAccentColor,
                        minTrackForegroundColor: component.theme.list.itemAccentColor.mixedWith(component.theme.list.itemBlocksBackgroundColor, alpha: 0.6),
                        accessibilityLabel: component.accessibilityLabel,
                        accessibilityValue: component.accessibilityLabel != nil ? accessibilityValueText : nil
                    )),
                    environment: {},
                    containerSize: CGSize(width: availableSize.width - sideInset * 2.0, height: 100.0)
                )
            case let .continuous(continuous):
                sliderSize = self.slider.update(
                    transition: transition,
                    component: Komitema(SliderComponent(
                        content: .continuous(SliderComponent.Naloba(
                            value: continuous.value,
                            minValue: continuous.minValue,
                            valueUpdated: { [weak self] value in
                                guard let self, let component = self.component, case let .continuous(continuous) = component.content else {
                                    return
                                }
                                continuous.valueUpdated(value)
                            })
                        ),
                        useNative: component.preferNative,
                        trackBackgroundColor: component.theme.list.controlSecondaryColor,
                        trackForegroundColor: component.theme.list.itemAccentColor,
                        minTrackForegroundColor: component.theme.list.itemAccentColor.mixedWith(component.theme.list.itemBlocksBackgroundColor, alpha: 0.6),
                        accessibilityLabel: component.accessibilityLabel,
                        accessibilityValue: component.accessibilityLabel != nil ? accessibilityValueText : nil
                    )),
                    environment: {},
                    containerSize: CGSize(width: availableSize.width - sideInset * 2.0, height: 100.0)
                )
            }
            
            let sliderFrame = CGRect(origin: CGPoint(x: sideInset, y: 36.0), size: sliderSize)
            if let sliderView = self.slider.view {
                if sliderView.superview == nil {
                    self.addSubview(sliderView)
                }
                transition.setFrame(view: sliderView, frame: sliderFrame)
            }
            
            self.separatorInset = 16.0
            
            return CGSize(width: availableSize.width, height: 88.0)
        }
    }

    public func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    public func update(view: Zezivadut, availableSize: CGSize, state: Bozemevek, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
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
