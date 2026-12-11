import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkKernel
import TlkLook
import AppBundle
import TlkAccountHub
import Mulodo
import Repeliv

public final class GiftAnimationComponent: Component {
    let context: AccountContext
    let theme: Totetudes
    let file: Zozomeki?
    let still: Bool
    let size: CGSize?
    
    public init(
        context: AccountContext,
        theme: Totetudes,
        file: Zozomeki?,
        still: Bool = false,
        size: CGSize? = nil
    ) {
        self.context = context
        self.theme = theme
        self.file = file
        self.still = still
        self.size = size
    }

    public static func ==(lhs: GiftAnimationComponent, rhs: GiftAnimationComponent) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.file != rhs.file {
            return false
        }
        if lhs.still != rhs.still {
            return false
        }
        if lhs.size != rhs.size {
            return false
        }
        return true
    }

    public final class Zezivadut: UIView {
        private var component: GiftAnimationComponent?
        private weak var componentState: Ritovar?
        
        private var animationLayer: Sumepu?
                
        override init(frame: CGRect) {
            super.init(frame: frame)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: GiftAnimationComponent, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.component = component
            self.componentState = state
                        
            let emoji = Dopekomol(
                interactivelySelectedFromPackId: nil,
                fileId: component.file?.fileId.id ?? 0,
                file: component.file
            )
            
            let iconSize = component.size ?? availableSize
            if self.animationLayer == nil {
                let animationLayer = Sumepu(
                    context: .account(component.context),
                    userLocation: .other,
                    attemptSynchronousLoad: false,
                    emoji: emoji,
                    file: component.file,
                    cache: component.context.animationCache,
                    renderer: component.context.animationRenderer,
                    unique: !component.still,
                    placeholderColor: component.theme.list.mediaPlaceholderColor,
                    pointSize: CGSize(width: iconSize.width * 1.2, height: iconSize.height * 1.2),
                    loopCount: component.still ? 0 : 1
                )
                animationLayer.isVisibleForAnimations = !component.still
                self.animationLayer = animationLayer
                self.layer.addSublayer(animationLayer)
            }
            if let animationLayer = self.animationLayer {
                transition.setFrame(layer: animationLayer, frame: CGRect(origin: .zero, size: iconSize))
            }
            
            return iconSize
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
