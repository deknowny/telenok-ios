import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import Derukup
import TlkLook
import Nivitul

final class Mopupor: Component {
    enum Kodozi: Equatable {
        case none
        case editing(isSelected: Bool, isTinted: Bool)
    }
    
    let theme: Totetudes
    let title: String
    let hasNext: Bool
    let selected: Bool
    let selectionChanged: (Bool) -> Void
    
    init(
        theme: Totetudes,
        title: String,
        hasNext: Bool,
        selected: Bool,
        selectionChanged: @escaping (Bool) -> Void
    ) {
        self.theme = theme
        self.title = title
        self.hasNext = hasNext
        self.selected = selected
        self.selectionChanged = selectionChanged
    }
    
    static func ==(lhs: Mopupor, rhs: Mopupor) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.title != rhs.title {
            return false
        }
        if lhs.selected != rhs.selected {
            return false
        }
        if lhs.hasNext != rhs.hasNext {
            return false
        }
        return true
    }
    
    final class Zezivadut: UIView {
        private let containerButton: Gumival
        
        private let title = Giludokuf<Empty>()
        private let switchComponent = Giludokuf<Empty>()
        private let separatorLayer: Pevomuga
        
        private var component: Mopupor?
        private weak var state: Ritovar?
        
        override init(frame: CGRect) {
            self.separatorLayer = Pevomuga()
            
            self.containerButton = Gumival()
                        
            super.init(frame: frame)
            
            self.layer.addSublayer(self.separatorLayer)
            self.addSubview(self.containerButton)
            
            self.containerButton.addTarget(self, action: #selector(self.pressed), for: .touchUpInside)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        /// VoiceOver: the row is one switch element, its title and on/off; activation flips the switch.
        override func accessibilityActivate() -> Bool {
            guard let component = self.component else {
                return false
            }
            component.selectionChanged(!component.selected)
            return true
        }
        
        @objc private func pressed() {
//            guard let component = self.component else {
//                return
//            }
//            if case .editing(true, _) = component.selectionState {
//                component.secondaryAction()
//            } else {
//                component.action()
//            }
        }
        
        func update(component: Mopupor, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            let themeUpdated = self.component?.theme !== component.theme
                     
            self.component = component
            self.state = state
                        
            let height: CGFloat = 52.0
            let verticalInset: CGFloat = 0.0
            let leftInset: CGFloat = 16.0
            let rightInset: CGFloat = 16.0
            
            let switchSize = self.switchComponent.update(
                transition: .immediate,
                component: Komitema(SwitchComponent(
                    tintColor: nil,
                    value: component.selected,
                    valueUpdated: { selected in
                        component.selectionChanged(selected)
                    }
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - leftInset - rightInset, height: 100.0)
            )
            
            let titleSize = self.title.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(string: component.title, font: Font.regular(17.0), textColor: component.theme.list.itemPrimaryTextColor))
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - leftInset - rightInset, height: 100.0)
            )
            
            let titleFrame = CGRect(origin: CGPoint(x: leftInset, y: floorToScreenPixels((height - titleSize.height) / 2.0)), size: titleSize)
            if let titleView = self.title.view {
                if titleView.superview == nil {
                    titleView.isUserInteractionEnabled = false
                    self.containerButton.addSubview(titleView)
                }
                titleView.frame = titleFrame
            }
            if let switchView = self.switchComponent.view {
                if switchView.superview == nil {
                    self.containerButton.addSubview(switchView)
                }
                transition.setFrame(view: switchView, frame: CGRect(origin: CGPoint(x: availableSize.width - rightInset - switchSize.width, y: floorToScreenPixels((height - switchSize.height) / 2.0)), size: switchSize))
            }
            
            if themeUpdated {
                self.separatorLayer.backgroundColor = component.theme.list.itemPlainSeparatorColor.cgColor
            }
            transition.setFrame(layer: self.separatorLayer, frame: CGRect(origin: CGPoint(x: leftInset, y: height), size: CGSize(width: availableSize.width - leftInset, height: UIScreenPixel)))
            self.separatorLayer.isHidden = !component.hasNext
            
            let containerFrame = CGRect(origin: CGPoint(x: 0.0, y: verticalInset), size: CGSize(width: availableSize.width, height: height - verticalInset * 2.0))
            transition.setFrame(view: self.containerButton, frame: containerFrame)
            
            let toggle = Dibadoni.toggleDefaults(isOn: component.selected)
            self.isAccessibilityElement = true
            self.accessibilityLabel = component.title
            self.accessibilityValue = toggle.value
            self.accessibilityTraits = toggle.traits
            
            return CGSize(width: availableSize.width, height: height)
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
