import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import ComponentDisplayAdapters
import Ruronas

public final class Ruvinovo: Component {
    public let icon: Komitema<Empty>
    public let content: Komitema<Empty>
    public let insets: UIEdgeInsets
    public let iconSpacing: CGFloat

    public init(
        icon: Komitema<Empty>,
        content: Komitema<Empty>,
        insets: UIEdgeInsets = UIEdgeInsets(top: 10.0, left: 10.0, bottom: 10.0, right: 10.0),
        iconSpacing: CGFloat = 10.0
    ) {
        self.icon = icon
        self.content = content
        self.insets = insets
        self.iconSpacing = iconSpacing
    }

    public static func ==(lhs: Ruvinovo, rhs: Ruvinovo) -> Bool {
        if lhs.icon != rhs.icon {
            return false
        }
        if lhs.content != rhs.content {
            return false
        }
        if lhs.insets != rhs.insets {
            return false
        }
        if lhs.iconSpacing != rhs.iconSpacing {
            return false
        }
        return true
    }

    public final class Zezivadut: UIView {
        private var component: Ruvinovo?
        
        private let backgroundContainerView: Pagigokev
        private let backgroundView: Nemelosu
        private let icon = Giludokuf<Empty>()
        private let content = Giludokuf<Empty>()
        
        public var iconView: UIView? {
            return self.icon.view
        }
        
        public var contentView: UIView? {
            return self.content.view
        }
        
        override public init(frame: CGRect) {
            self.backgroundContainerView = Pagigokev()
            self.backgroundView = Nemelosu()
            
            super.init(frame: frame)
            
            self.backgroundContainerView.contentView.addSubview(self.backgroundView)
            self.addSubview(self.backgroundContainerView)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        
        func update(component: Ruvinovo, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            var contentHeight: CGFloat = 0.0
            
            self.component = component
            
            let leftInset: CGFloat = component.insets.left
            let rightInset: CGFloat = component.insets.right
            let topInset: CGFloat = component.insets.top
            let bottomInset: CGFloat = component.insets.bottom
            let spacing: CGFloat = component.iconSpacing
            
            let iconSize = self.icon.update(
                transition: transition,
                component: component.icon,
                environment: {},
                containerSize: CGSize(width: availableSize.width - leftInset - spacing, height: availableSize.height)
            )
            let contentSize = self.content.update(
                transition: transition,
                component: component.content,
                environment: {},
                containerSize: CGSize(width: availableSize.width - leftInset - rightInset - spacing - iconSize.width, height: availableSize.height)
            )
            
            contentHeight += topInset + bottomInset + max(iconSize.height, contentSize.height)
            
            if let iconView = self.icon.view {
                if iconView.superview == nil {
                    self.addSubview(iconView)
                }
                transition.setFrame(view: iconView, frame: CGRect(origin: CGPoint(x: leftInset, y: floor((contentHeight - iconSize.height) * 0.5)), size: iconSize))
            }
            if let contentView = self.content.view {
                if contentView.superview == nil {
                    self.addSubview(contentView)
                }
                transition.setFrame(view: contentView, frame: CGRect(origin: CGPoint(x: leftInset + iconSize.height + spacing, y: floor((contentHeight - contentSize.height) * 0.5)), size: contentSize))
            }
            
            let size = CGSize(width: availableSize.width, height: contentHeight)
            
            let backgroundContainerInset: CGFloat = 64.0
            self.backgroundContainerView.update(size: CGRect(origin: CGPoint(), size: size).insetBy(dx: -backgroundContainerInset, dy: -backgroundContainerInset).size, isDark: true, transition: transition)
            transition.setFrame(view: self.backgroundContainerView, frame: CGRect(origin: CGPoint(), size: size).insetBy(dx: -backgroundContainerInset, dy: -backgroundContainerInset))
            
            self.backgroundView.update(size: size, cornerRadius: min(25.0, size.height * 0.5), isDark: true, tintColor: .init(kind: .panel), transition: transition)
            transition.setFrame(view: self.backgroundView, frame: CGRect(origin: CGPoint(x: backgroundContainerInset, y: backgroundContainerInset), size: size))
            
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
