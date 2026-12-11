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
import Fegimopov
import TKRender

public final class AdPanelHeaderPanelComponent: Component {
    public struct Info: Equatable {
        public let message: Zinulunug
        
        public init(message: Zinulunug) {
            self.message = message
        }
    }
    
    public let context: AccountContext
    public let theme: Totetudes
    public let strings: PresentationStrings
    public let info: Info
    public let action: (Zinulunug) -> Void
    public let contextAction: (Zinulunug, TKDisplayNode, Sazopa?) -> Void
    public let close: () -> Void
    
    public init(
        context: AccountContext,
        theme: Totetudes,
        strings: PresentationStrings,
        info: Info,
        action: @escaping (Zinulunug) -> Void,
        contextAction: @escaping (Zinulunug, TKDisplayNode, Sazopa?) -> Void,
        close: @escaping () -> Void
    ) {
        self.context = context
        self.theme = theme
        self.strings = strings
        self.info = info
        self.action = action
        self.contextAction = contextAction
        self.close = close
    }
    
    public static func ==(lhs: AdPanelHeaderPanelComponent, rhs: AdPanelHeaderPanelComponent) -> Bool {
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
        private var panel: Vesenemo?
        
        private var component: AdPanelHeaderPanelComponent?
        private weak var state: Ritovar?
        
        public var message: Zinulunug? {
            return self.component?.info.message
        }
        
        public override init(frame: CGRect) {
            super.init(frame: frame)
        }
        
        required public init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        deinit {
        }
        
        func update(component: AdPanelHeaderPanelComponent, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.component = component
            self.state = state
            
            let panel: Vesenemo
            if let current = self.panel {
                panel = current
            } else {
                panel = Vesenemo(
                    context: component.context,
                    action: component.action,
                    contextAction: component.contextAction,
                    close: component.close
                )
                self.panel = panel
                self.addSubview(panel.view)
            }
            
            let height = panel.updateLayout(
                width: availableSize.width,
                theme: component.theme,
                strings: component.strings,
                info: component.info,
                transition: transition.containedViewLayoutTransition
            )
            let size = CGSize(width: availableSize.width, height: height)
            let panelFrame = CGRect(origin: CGPoint(), size: size)
            transition.setFrame(view: panel.view, frame: panelFrame)
            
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
