import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkLook
import ComponentDisplayAdapters

final class BottomPanelComponent: Component {
    let theme: Totetudes
    let content: Retifuru<Empty>
    let insets: UIEdgeInsets
    
    init(
        theme: Totetudes,
        content: Retifuru<Empty>,
        insets: UIEdgeInsets
    ) {
        self.theme = theme
        self.content = content
        self.insets = insets
    }

    static func ==(lhs: BottomPanelComponent, rhs: BottomPanelComponent) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.content != rhs.content {
            return false
        }
        if lhs.insets != rhs.insets {
            return false
        }
        return true
    }

    final class Zezivadut: UIView {
        private let separatorLayer: Pevomuga
        private let backgroundView: Gifebef
        private var content = Giludokuf<Empty>()

        private var component: BottomPanelComponent?
        private weak var componentState: Ritovar?
        
        override init(frame: CGRect) {
            self.separatorLayer = Pevomuga()
            self.backgroundView = Gifebef(color: .clear, enableBlur: true)

            super.init(frame: frame)

            self.addSubview(self.backgroundView)
            self.layer.addSublayer(self.separatorLayer)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: BottomPanelComponent, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            let previousComponent = self.component
            self.component = component
            self.componentState = state
            
            let themeUpdated = previousComponent?.theme !== component.theme

            var contentHeight: CGFloat = 0.0

            contentHeight += component.insets.top
            
            var contentTransition = transition
            if let previousComponent, previousComponent.content.id != component.content.id {
                contentTransition = contentTransition.withAnimation(.none)
                self.content.view?.removeFromSuperview()
                self.content = Giludokuf<Empty>()
            }
            
            let contentSize = self.content.update(
                transition: contentTransition,
                component: component.content.component,
                environment: {},
                containerSize: CGSize(width: availableSize.width - component.insets.left - component.insets.right, height: availableSize.height - component.insets.top - component.insets.bottom)
            )
            // Centred in the band it is measured for: the side insets differ beside iPhone Duo's side strip.
            let contentFrame = CGRect(origin: CGPoint(x: floor(component.insets.left + (availableSize.width - component.insets.left - component.insets.right - contentSize.width) * 0.5), y: contentHeight), size: contentSize)
            if let contentView = self.content.view {
                if contentView.superview == nil {
                    self.addSubview(contentView)
                }
                contentTransition.setFrame(view: contentView, frame: contentFrame)
            }
            contentHeight += contentSize.height
                
            contentHeight += component.insets.bottom
            
            let size = CGSize(width: availableSize.width, height: contentHeight)
            
            if themeUpdated {
                self.backgroundView.updateColor(color: component.theme.rootController.navigationBar.blurredBackgroundColor, transition: .immediate)
                self.separatorLayer.backgroundColor = component.theme.rootController.navigationBar.separatorColor.cgColor
            }
            
            let backgroundFrame = CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: size)
            transition.setFrame(view: self.backgroundView, frame: backgroundFrame)
            self.backgroundView.update(size: backgroundFrame.size, transition: transition.containedViewLayoutTransition)
            
            transition.setFrame(layer: self.separatorLayer, frame: CGRect(origin: CGPoint(x: 0.0, y: -UIScreenPixel), size: CGSize(width: availableSize.width, height: UIScreenPixel)))
            
            return size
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
