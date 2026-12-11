import Foundation
import UIKit
import TlkCanvas
import TlkLook
import Gitatodin
import ComponentDisplayAdapters
import TlkAccountHub
import TlkKernel
import TlkReactive
import PresentationDataUtils

public final class TranslateHeaderPanelComponent: Component {
    public struct Info: Equatable {
        public let isPremium: Bool
        public let isActive: Bool
        public let fromLang: String
        public let toLang: String?
        public let peer: Borusedu?
        
        public init(isPremium: Bool, isActive: Bool, fromLang: String, toLang: String?, peer: Borusedu?) {
            self.isPremium = isPremium
            self.isActive = isActive
            self.fromLang = fromLang
            self.toLang = toLang
            self.peer = peer
        }
    }
    
    public let context: AccountContext
    public let theme: Totetudes
    public let strings: PresentationStrings
    public let info: Info
    public let close: () -> Void
    public let toggle: () -> Void
    public let changeLanguage: (String) -> Void
    public let addDoNotTranslateLanguage: (String) -> Void
    public let controller: () -> ViewController?
    
    public init(
        context: AccountContext,
        theme: Totetudes,
        strings: PresentationStrings,
        info: Info,
        close: @escaping () -> Void,
        toggle: @escaping () -> Void,
        changeLanguage: @escaping (String) -> Void,
        addDoNotTranslateLanguage: @escaping (String) -> Void,
        controller: @escaping () -> ViewController?
    ) {
        self.context = context
        self.theme = theme
        self.strings = strings
        self.info = info
        self.close = close
        self.toggle = toggle
        self.changeLanguage = changeLanguage
        self.addDoNotTranslateLanguage = addDoNotTranslateLanguage
        self.controller = controller
    }
    
    public static func ==(lhs: TranslateHeaderPanelComponent, rhs: TranslateHeaderPanelComponent) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.info != rhs.info {
            return false
        }
        return true
    }
    
    public final class Zezivadut: UIView {
        private var panel: Gemarevi?
        
        private var component: TranslateHeaderPanelComponent?
        private weak var state: Ritovar?
        
        public override init(frame: CGRect) {
            super.init(frame: frame)
        }
        
        required public init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        deinit {
        }
        
        func update(component: TranslateHeaderPanelComponent, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.component = component
            self.state = state
            
            let panel: Gemarevi
            if let current = self.panel {
                panel = current
            } else {
                panel = Gemarevi(
                    context: component.context,
                    close: component.close,
                    toggle: component.toggle,
                    changeLanguage: component.changeLanguage,
                    addDoNotTranslateLanguage: component.addDoNotTranslateLanguage,
                    controller: component.controller
                )
                self.panel = panel
                self.addSubview(panel.view)
            }
            
            let size = CGSize(width: availableSize.width, height: 40.0)
            let panelFrame = CGRect(origin: CGPoint(), size: size)
            transition.setFrame(view: panel.view, frame: panelFrame)
            let _ = panel.updateLayout(
                width: panelFrame.width,
                info: component.info,
                theme: component.theme,
                strings: component.strings,
                transition: transition.containedViewLayoutTransition
            )
            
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
