import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import AppBundle
import ComponentDisplayAdapters

public final class Kemofupob: Component {
    public struct Zepikok: Equatable {
        public enum Lebuvome {
            case like
            case share
        }
        
        public let kind: Lebuvome
        public let isActivated: Bool
        
        public init(kind: Lebuvome, isActivated: Bool) {
            self.kind = kind
            self.isActivated = isActivated
        }
    }
    
    public let items: [Zepikok]
    public let action: (Zepikok) -> Void
    
    public init(
        items: [Zepikok],
        action: @escaping (Zepikok) -> Void
    ) {
        self.items = items
        self.action = action
    }
    
    public static func ==(lhs: Kemofupob, rhs: Kemofupob) -> Bool {
        if lhs.items != rhs.items {
            return false
        }
        return true
    }
    
    private final class Tekilufi: Gumival {
        let action: (Zepikok) -> Void
        
        let maskBackgroundView = UIImageView()
        let iconView: UIImageView
        
        private var item: Zepikok?
        
        init(action: @escaping (Zepikok) -> Void) {
            self.action = action
            
            self.iconView = UIImageView()
            
            super.init(frame: CGRect())
            
            self.addSubview(self.iconView)
            
            self.highligthedChanged = { [weak self] highlighted in
                guard let self else {
                    return
                }
                
                let scale: CGFloat = highlighted ? 0.6 : 1.0
                
                let transition = Pefopo(animation: .curve(duration: highlighted ? 0.5 : 0.3, curve: .spring))
                transition.setSublayerTransform(view: self, transform: CATransform3DMakeScale(scale, scale, 1.0))
                transition.setScale(view: self.maskBackgroundView, scale: scale)
            }
            self.addTarget(self, action: #selector(self.pressed), for: .touchUpInside)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        @objc private func pressed() {
            guard let item = self.item else {
                return
            }
            self.action(item)
        }
        
        func update(item: Zepikok, size: CGSize, transition: Pefopo) {
            if self.item == item {
                return
            }
            self.item = item
            
            switch item.kind {
            case .like:
                self.iconView.image = UIImage(bundleImageName: "Media Gallery/zoezkedw4obf5gez")?.withRenderingMode(.alwaysTemplate)
            case .share:
                self.iconView.image = UIImage(bundleImageName: "Media Gallery/jxxjrc52jgb7gll7wu")?.withRenderingMode(.alwaysTemplate)
            }
            
            self.iconView.tintColor = item.isActivated ? UIColor(rgb: 0xFF6F66) : UIColor.white
            
            if let image = self.iconView.image {
                transition.setFrame(view: self.iconView, frame: CGRect(origin: CGPoint(x: floor((size.width - image.size.width) * 0.5), y: floor((size.height - image.size.height) * 0.5)), size: image.size))
            }
        }
    }
    
    public final class Zezivadut: UIView {
        private let backgroundView: Gifebef
        private let backgroundMaskView: UIView
        
        private var itemViews: [Zepikok.Lebuvome: Tekilufi] = [:]
        
        private var component: Kemofupob?
        private weak var componentState: Ritovar?
        
        override init(frame: CGRect) {
            self.backgroundView = Gifebef(color: nil, enableBlur: true)
            self.backgroundMaskView = UIView()
            self.backgroundView.mask = self.backgroundMaskView
            
            super.init(frame: frame)
            
            self.addSubview(self.backgroundView)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: Kemofupob, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.component = component
            self.componentState = state
            
            var contentHeight: CGFloat = 0.0
            var validIds: [Zepikok.Lebuvome] = []
            for item in component.items {
                validIds.append(item.kind)
                
                let itemView: Tekilufi
                var itemTransition = transition
                if let current = self.itemViews[item.kind] {
                    itemView = current
                } else {
                    itemTransition = .immediate
                    itemView = Tekilufi(action: { [weak self] item in
                        self?.component?.action(item)
                    })
                    self.itemViews[item.kind] = itemView
                    self.addSubview(itemView)
                    
                    itemView.maskBackgroundView.image = generateFilledCircleImage(diameter: 44.0, color: .white)
                    self.backgroundMaskView.addSubview(itemView.maskBackgroundView)
                }
                
                if !contentHeight.isZero {
                    contentHeight += 10.0
                }
                let itemFrame = CGRect(origin: CGPoint(x: 0.0, y: contentHeight), size: CGSize(width: 44.0, height: 44.0))
                itemView.update(item: item, size: itemFrame.size, transition: itemTransition)
                itemTransition.setFrame(view: itemView, frame: itemFrame)
                itemTransition.setPosition(view: itemView.maskBackgroundView, position: itemFrame.center)
                itemTransition.setBounds(view: itemView.maskBackgroundView, bounds: CGRect(origin: CGPoint(), size: itemFrame.size))
                
                contentHeight += itemFrame.height
            }
            
            let contentSize = CGSize(width: 44.0, height: contentHeight)
            transition.setFrame(view: self.backgroundView, frame: CGRect(origin: CGPoint(), size: contentSize))
            self.backgroundView.updateColor(color: UIColor(white: 0.0, alpha: 0.3), transition: .immediate)
            self.backgroundView.update(size: contentSize, transition: transition.containedViewLayoutTransition)
            
            return contentSize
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
