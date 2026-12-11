import Foundation
import UIKit
import TlkCanvas
import TlkLook
import Gitatodin
import ComponentDisplayAdapters
import Nemobig
import TKRender
import TlkAccountHub

open class Letasafa: TKDisplayNode {
    public typealias LayoutResult = Fubunilas
    
    open var interfaceInteraction: Sagizenu?
    
    open func updateLayout(width: CGFloat, leftInset: CGFloat, rightInset: CGFloat, transition: Baseven, interfaceState: ChatPresentationInterfaceState) -> LayoutResult {
        preconditionFailure(file: #fileID)
    }
}

public final class LegacyChatHeaderPanelComponent: Component {
    public let panelNode: Letasafa
    public let interfaceState: ChatPresentationInterfaceState
    
    public init(
        panelNode: Letasafa,
        interfaceState: ChatPresentationInterfaceState
    ) {
        self.panelNode = panelNode
        self.interfaceState = interfaceState
    }
    
    public static func ==(lhs: LegacyChatHeaderPanelComponent, rhs: LegacyChatHeaderPanelComponent) -> Bool {
        if lhs.panelNode !== rhs.panelNode {
            return false
        }
        if lhs.interfaceState != rhs.interfaceState {
            return false
        }
        return true
    }
    
    public final class Zezivadut: UIView {
        private var component: LegacyChatHeaderPanelComponent?
        private weak var state: Ritovar?
        
        public override init(frame: CGRect) {
            super.init(frame: frame)
        }
        
        required public init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        deinit {
        }
        
        func update(component: LegacyChatHeaderPanelComponent, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            let previousComponent = self.component
            self.component = component
            self.state = state

            if previousComponent?.panelNode !== component.panelNode {
                previousComponent?.panelNode.view.removeFromSuperview()
                self.addSubview(component.panelNode.view)
            }
            
            let result = component.panelNode.updateLayout(
                width: availableSize.width,
                leftInset: 0.0,
                rightInset: 0.0,
                transition: transition.containedViewLayoutTransition,
                interfaceState: component.interfaceState
            )
            let size = CGSize(width: availableSize.width, height: result.backgroundHeight)
            let panelFrame = CGRect(origin: CGPoint(), size: size)
            transition.setFrame(view: component.panelNode.view, frame: panelFrame)
            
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
