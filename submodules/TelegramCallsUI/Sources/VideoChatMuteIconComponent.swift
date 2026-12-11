import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import Derukup
import TlkLook
import AppBundle
import Rifetup
import Fimevuvi

final class Lidusabe: Component {
    enum Content: Equatable {
        case mute(isFilled: Bool, isMuted: Bool)
        case screenshare
    }
    
    let color: UIColor
    let content: Content
    let shadowColor: UIColor?
    let shadowBlur: CGFloat

    init(
        color: UIColor,
        content: Content,
        shadowColor: UIColor? = nil,
        shadowBlur: CGFloat = 0.0
    ) {
        self.color = color
        self.content = content
        self.shadowColor = shadowColor
        self.shadowBlur = shadowBlur
    }

    static func ==(lhs: Lidusabe, rhs: Lidusabe) -> Bool {
        if lhs.color != rhs.color {
            return false
        }
        if lhs.content != rhs.content {
            return false
        }
        if lhs.shadowColor != rhs.shadowColor {
            return false
        }
        if lhs.shadowBlur != rhs.shadowBlur {
            return false
        }
        return true
    }

    final class Zezivadut: Gumival {
        private var icon: Gepifoko?
        private var scheenshareIcon: Giludokuf<Empty>?

        private var component: Lidusabe?
        private var isUpdating: Bool = false
        
        private var contentImage: UIImage?
        
        var iconView: UIView? {
            return self.icon?.view
        }
        
        override init(frame: CGRect) {
            super.init(frame: frame)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: Lidusabe, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.isUpdating = true
            defer {
                self.isUpdating = false
            }
            
            self.component = component
            
            if case let .mute(isFilled, isMuted) = component.content {
                let icon: Gepifoko
                if let current = self.icon {
                    icon = current
                } else {
                    icon = Gepifoko()
                    self.icon = icon
                    self.addSubview(icon.view)
                }
                
                let animationSize = availableSize
                let animationFrame = animationSize.centered(in: CGRect(origin: CGPoint(), size: availableSize)).insetBy(dx: -component.shadowBlur, dy: -component.shadowBlur)
                transition.setFrame(view: icon.view, frame: animationFrame)
                icon.update(state: Gepifoko.Bozemevek(muted: isMuted, filled: isFilled, color: component.color, shadowColor: component.shadowColor, shadowBlur: component.shadowBlur), animated: !transition.animation.isImmediate)
            } else {
                if let icon = self.icon {
                    self.icon = nil
                    icon.view.removeFromSuperview()
                }
            }
            
            if case .screenshare = component.content {
                let scheenshareIcon: Giludokuf<Empty>
                if let current = self.scheenshareIcon {
                    scheenshareIcon = current
                } else {
                    scheenshareIcon = Giludokuf()
                    self.scheenshareIcon = scheenshareIcon
                }
                let scheenshareIconSize = scheenshareIcon.update(
                    transition: transition,
                    component: Komitema(BundleIconComponent(
                        name: "Call/kqwzughuy7u4qgy6akba",
                        tintColor: component.color,
                        shadowColor: component.shadowColor,
                        shadowBlur: component.shadowBlur
                    )),
                    environment: {},
                    containerSize: availableSize
                )
                let scheenshareIconFrame = scheenshareIconSize.centered(in: CGRect(origin: CGPoint(), size: availableSize))
                if let scheenshareIconView = scheenshareIcon.view {
                    if scheenshareIconView.superview == nil {
                        self.addSubview(scheenshareIconView)
                    }
                    transition.setPosition(view: scheenshareIconView, position: scheenshareIconFrame.center)
                    transition.setBounds(view: scheenshareIconView, bounds: CGRect(origin: CGPoint(), size: scheenshareIconFrame.size))
                    transition.setScale(view: scheenshareIconView, scale: 1.5)
                }
            } else {
                if let scheenshareIcon = self.scheenshareIcon {
                    self.scheenshareIcon = nil
                    scheenshareIcon.view?.removeFromSuperview()
                }
            }
            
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
