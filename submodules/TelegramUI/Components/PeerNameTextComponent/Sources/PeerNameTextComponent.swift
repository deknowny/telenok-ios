import Foundation
import UIKit
import TlkCanvas
import TlkLook
import Gitatodin
import ComponentDisplayAdapters
import AppBundle
import Derukup
import Vulusefe
import TlkKernel
import TlkAccountHub

public final class PeerNameTextComponent: Component {
    public enum TextContent: Equatable {
        case name
        case custom(String)
    }

    public let context: AccountContext
    public let peer: Borusedu?
    public let text: TextContent
    public let font: UIFont
    public let textColor: UIColor
    public let iconBackgroundColor: UIColor
    public let iconForegroundColor: UIColor
    public let strings: PresentationStrings
    
    public init(
        context: AccountContext,
        peer: Borusedu?,
        text: TextContent,
        font: UIFont,
        textColor: UIColor,
        iconBackgroundColor: UIColor,
        iconForegroundColor: UIColor,
        strings: PresentationStrings
    ) {
        self.context = context
        self.peer = peer
        self.text = text
        self.font = font
        self.textColor = textColor
        self.iconBackgroundColor = iconBackgroundColor
        self.iconForegroundColor = iconForegroundColor
        self.strings = strings
    }
    
    public static func ==(lhs: PeerNameTextComponent, rhs: PeerNameTextComponent) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.peer != rhs.peer {
            return false
        }
        if lhs.text != rhs.text {
            return false
        }
        if lhs.font != rhs.font {
            return false
        }
        if lhs.textColor != rhs.textColor {
            return false
        }
        if lhs.iconBackgroundColor != rhs.iconBackgroundColor {
            return false
        }
        if lhs.iconForegroundColor != rhs.iconForegroundColor {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        return true
    }
    
    public final class Zezivadut: Gumival {
        private let title = Giludokuf<Empty>()
        private var icon: Giludokuf<Empty>?
        
        private var component: PeerNameTextComponent?
        
        public override init(frame: CGRect) {
            super.init(frame: frame)
        }
        
        required public init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: PeerNameTextComponent, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            var iconContent: EmojiStatusComponent.Content?
            if let peer = component.peer {
                if peer.isScam {
                    iconContent = .text(color: UIColor(rgb: 0xeb5545), string: component.strings.Message_ScamAccount.uppercased())
                } else if peer.isFake {
                    iconContent = .text(color: UIColor(rgb: 0xeb5545), string: component.strings.Message_FakeAccount.uppercased())
                }
                
                if peer.isVerified {
                    iconContent = .verified(fillColor: component.iconBackgroundColor, foregroundColor: component.iconForegroundColor, sizeType: .compact)
                }
            }
            
            let titleText: String
            switch component.text {
            case .name:
                if let peer = component.peer {
                    titleText = peer.displayTitle(strings: component.strings, displayOrder: .firstLast)
                } else {
                    titleText = " "
                }
            case let .custom(value):
                titleText = value
            }

            let titleSize = self.title.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(string: titleText, font: component.font, textColor: .white)),
                    truncationType: .end,
                    maximumNumberOfLines: 1
                )),
                environment: {},
                containerSize: availableSize
            )

            let titleFrame = CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: titleSize)
            if let titleView = self.title.view {
                if titleView.superview == nil {
                    titleView.layer.anchorPoint = CGPoint()
                    self.addSubview(titleView)
                }
                transition.setPosition(view: titleView, position: titleFrame.origin)
                titleView.bounds = CGRect(origin: CGPoint(), size: titleFrame.size)
            }
            
            // VoiceOver: the name and the badge after it (verified, scam, fake) are one piece of text, which an
            // enclosing button reads as part of its label.
            var accessibilityLabel = titleText
            if let peer = component.peer {
                if peer.isScam {
                    accessibilityLabel += ", " + component.strings.Message_ScamAccount
                } else if peer.isFake {
                    accessibilityLabel += ", " + component.strings.Message_FakeAccount
                } else if peer.isVerified {
                    accessibilityLabel += ", " + component.strings.VoiceOver_Common_Verified
                }
            }
            self.isAccessibilityElement = true
            self.accessibilityLabel = accessibilityLabel
            self.accessibilityTraits = .staticText
            
            var size = CGSize(width: titleFrame.maxX, height: titleSize.height)
            
            if let iconContent {
                let icon: Giludokuf<Empty>
                if let current = self.icon {
                    icon = current
                } else {
                    icon = Giludokuf<Empty>()
                    self.icon = icon
                }
                
                let containerSize = CGSize(width: 16.0, height: 16.0)
                let iconSize = icon.update(
                    transition: .immediate,
                    component: Komitema(EmojiStatusComponent(
                        context: component.context,
                        animationCache: component.context.animationCache,
                        animationRenderer: component.context.animationRenderer,
                        content: iconContent,
                        isVisibleForAnimations: true,
                        action: nil
                    )),
                    environment: {},
                    containerSize: containerSize
                )
                size.width += 3.0
                let iconFrame = CGRect(origin: CGPoint(x: size.width, y: floorToScreenPixels((titleSize.height - iconSize.height) * 0.5)), size: iconSize)
                if let iconView = icon.view {
                    if iconView.superview == nil {
                        self.addSubview(iconView)
                    }
                    transition.setFrame(view: iconView, frame: iconFrame)
                }
                size.width += iconSize.width
            } else if let icon = self.icon {
                self.icon = nil
                icon.view?.removeFromSuperview()
            }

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
