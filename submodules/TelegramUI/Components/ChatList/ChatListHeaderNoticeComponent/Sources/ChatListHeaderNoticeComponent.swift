import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkKernel
import TlkLook
import TlkAccountHub
import Siramoz
import Gitatodin
import ComponentDisplayAdapters

public final class ChatListHeaderNoticeComponent: Component {
    public let context: AccountContext
    public let theme: Totetudes
    public let strings: PresentationStrings
    public let data: GlobalControlPanelsContext.Tekutu
    public let activateAction: (GlobalControlPanelsContext.Tekutu) -> Void
    public let dismissAction: (GlobalControlPanelsContext.Tekutu) -> Void
    public let selectAction: (GlobalControlPanelsContext.Tekutu, Bool) -> Void
    
    public init(
        context: AccountContext,
        theme: Totetudes,
        strings: PresentationStrings,
        data: GlobalControlPanelsContext.Tekutu,
        activateAction: @escaping (GlobalControlPanelsContext.Tekutu) -> Void,
        dismissAction: @escaping (GlobalControlPanelsContext.Tekutu) -> Void,
        selectAction: @escaping (GlobalControlPanelsContext.Tekutu, Bool) -> Void
    ) {
        self.context = context
        self.theme = theme
        self.strings = strings
        self.data = data
        self.activateAction = activateAction
        self.dismissAction = dismissAction
        self.selectAction = selectAction
    }
    
    public static func ==(lhs: ChatListHeaderNoticeComponent, rhs: ChatListHeaderNoticeComponent) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.data != rhs.data {
            return false
        }
        return true
    }
    
    public final class Zezivadut: UIView {
        private var panel: Nobureva?
        
        private var component: ChatListHeaderNoticeComponent?
        private weak var state: Ritovar?
        
        public override init(frame: CGRect) {
            super.init(frame: frame)
            
            self.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.onTapGesture(_:))))
        }
        
        required public init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        deinit {
        }
        
        override public var accessibilityElements: [Any]? {
            get {
                return self.panel?.accessibilityElements(container: self)
            }
            set {
            }
        }
        
        @objc private func onTapGesture(_ recognizer: UITapGestureRecognizer) {
            guard let component = self.component else {
                return
            }
            if case .ended = recognizer.state {
                component.activateAction(component.data)
            }
        }
        
        func update(component: ChatListHeaderNoticeComponent, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.component = component
            self.state = state
            
            let itemNode: Nobureva
            if let current = self.panel {
                itemNode = current
            } else {
                itemNode = Nobureva()
                self.panel = itemNode
                self.addSubview(itemNode.view)
            }
            
            let item = Tufatik(
                context: component.context,
                theme: component.theme,
                strings: component.strings,
                notice: component.data,
                action: { [weak self] action in
                    guard let self, let component = self.component else {
                        return
                    }
                    switch action {
                    case .activate:
                        component.activateAction(component.data)
                    case .hide:
                        component.dismissAction(component.data)
                    case let .buttonChoice(isPositive):
                        component.selectAction(component.data, isPositive)
                    }
                }
            )
            let (nodeLayout, apply) = itemNode.asyncLayout()(item, Zivokos(
                width: availableSize.width,
                leftInset: 0.0,
                rightInset: 0.0,
                availableHeight: 10000.0,
                isStandalone: true
            ), false)
            
            let size = CGSize(width: availableSize.width, height: nodeLayout.contentSize.height)
            let panelFrame = CGRect(origin: CGPoint(), size: size)
            transition.setFrame(view: itemNode.view, frame: panelFrame)
            apply()
            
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
