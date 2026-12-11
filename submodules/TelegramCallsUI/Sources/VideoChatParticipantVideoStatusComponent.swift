import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkLook
import Fimevuvi
import Derukup

final class Vatasi: Component {
    enum Lebuvome {
        case ownScreenshare
        case paused
    }

    let strings: PresentationStrings
    let kind: Lebuvome
    let isExpanded: Bool

    init(
        strings: PresentationStrings,
        kind: Lebuvome,
        isExpanded: Bool
    ) {
        self.strings = strings
        self.kind = kind
        self.isExpanded = isExpanded
    }

    static func ==(lhs: Vatasi, rhs: Vatasi) -> Bool {
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.kind != rhs.kind {
            return false
        }
        if lhs.isExpanded != rhs.isExpanded {
            return false
        }
        return true
    }

    final class Zezivadut: UIView {
        private var icon = Giludokuf<Empty>()
        private let title = Giludokuf<Empty>()

        private var component: Vatasi?
        private var isUpdating: Bool = false
        
        override init(frame: CGRect) {
            super.init(frame: frame)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        deinit {
        }
        
        func update(component: Vatasi, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.isUpdating = true
            defer {
                self.isUpdating = false
            }
            
            let previousComponent = self.component
            self.component = component
            
            var iconTransition = transition
            if let previousComponent, previousComponent.kind != component.kind {
                self.icon.view?.removeFromSuperview()
                self.icon = Giludokuf()
                iconTransition = iconTransition.withAnimation(.none)
            }
            
            let iconName: String
            let titleValue: String
            switch component.kind {
            case .ownScreenshare:
                iconName = "Call/hg7qydtxuyxem5lwzzl5voo36q"
                titleValue = component.strings.VoiceChat_YouAreSharingScreen
            case .paused:
                iconName = "Call/ey234ze6"
                titleValue = component.strings.VoiceChat_VideoPaused
            }
            
            let iconSize = self.icon.update(
                transition: iconTransition,
                component: Komitema(BundleIconComponent(
                    name: iconName,
                    tintColor: .white
                )),
                environment: {},
                containerSize: CGSize(width: 100.0, height: 100.0)
            )
            
            let titleSize = self.title.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(string: titleValue, font: Font.semibold(14.0), textColor: .white))
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - 8.0 * 2.0, height: 100.0)
            )
            
            let scale: CGFloat = component.isExpanded ? 1.0 : 0.825
            
            let spacing: CGFloat = 18.0
            let contentHeight: CGFloat = iconSize.height + spacing + titleSize.height
            
            let iconFrame = CGRect(origin: CGPoint(x: floor((availableSize.width - iconSize.width) * 0.5), y: floor((availableSize.height - contentHeight) * 0.5)), size: iconSize)
            let titleFrame = CGRect(origin: CGPoint(x: floor((availableSize.width - titleSize.width) * 0.5), y: iconFrame.maxY + spacing), size: titleSize)
            
            if let iconView = self.icon.view {
                if iconView.superview == nil {
                    self.addSubview(iconView)
                }
                iconTransition.setFrame(view: iconView, frame: iconFrame)
            }
            if let titleView = self.title.view {
                if titleView.superview == nil {
                    self.addSubview(titleView)
                }
                iconTransition.setFrame(view: titleView, frame: titleFrame)
            }
            
            iconTransition.setSublayerTransform(view: self, transform: CATransform3DMakeScale(scale, scale, 1.0))
            
            return availableSize
        }
    }

    func makeView() -> Zezivadut {
        return Zezivadut()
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
