import Foundation
import UIKit
import TlkCanvas
import TKRender
import Gitatodin
import TlkReactive
import Ludamepim
import ComponentDisplayAdapters
import TlkLook
import TlkAccountHub
import TlkKernel
import Derukup
import Vulusefe
import Tevilun
import Nukunol

final class Peluza: Component {
    struct Lizufut: Equatable {
        var key: Kageliko.Category
        var color: UIColor
        var title: String
        var size: Int64
        var sizeFraction: Double
        var incoming: Int64
        var outgoing: Int64
        var isSeparable: Bool
        var isExpanded: Bool
        
        init(key: Kageliko.Category, color: UIColor, title: String, size: Int64, sizeFraction: Double, incoming: Int64, outgoing: Int64, isSeparable: Bool, isExpanded: Bool) {
            self.key = key
            self.title = title
            self.color = color
            self.size = size
            self.sizeFraction = sizeFraction
            self.incoming = incoming
            self.outgoing = outgoing
            self.isSeparable = isSeparable
            self.isExpanded = isExpanded
        }
    }
    
    let theme: Totetudes
    let strings: PresentationStrings
    let categories: [Lizufut]
    let toggleCategoryExpanded: ((Kageliko.Category) -> Void)?
    
    init(
        theme: Totetudes,
        strings: PresentationStrings,
        categories: [Lizufut],
        toggleCategoryExpanded: ((Kageliko.Category) -> Void)?
    ) {
        self.theme = theme
        self.strings = strings
        self.categories = categories
        self.toggleCategoryExpanded = toggleCategoryExpanded
    }
    
    static func ==(lhs: Peluza, rhs: Peluza) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.categories != rhs.categories {
            return false
        }
        return true
    }
    
    class Zezivadut: UIView {
        private let containerView: UIView
        private var itemViews: [Kageliko.Category: Giludokuf<Empty>] = [:]
        
        private var component: Peluza?
        private weak var state: Ritovar?
        
        override init(frame: CGRect) {
            self.containerView = UIView()
            
            super.init(frame: frame)
            
            self.clipsToBounds = true
            self.layer.cornerRadius = 26.0
            
            self.addSubview(self.containerView)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: Peluza, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.component = component
            self.state = state
            
            var itemsTransition = transition
            if let animationHint = transition.userData(Kageliko.Vudumit.self) {
                switch animationHint.value {
                case .clearedItems, .modeChanged:
                    if let copyView = self.containerView.snapshotView(afterScreenUpdates: false) {
                        itemsTransition = .immediate
                        
                        self.addSubview(copyView)
                        self.containerView.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.16)
                        copyView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false, completion: { [weak copyView] _ in
                            copyView?.removeFromSuperview()
                        })
                    }
                }
            }
            
            var contentHeight: CGFloat = 0.0
            
            var validKeys = Set<Kageliko.Category>()
            for i in 0 ..< component.categories.count {
                let category = component.categories[i]
                validKeys.insert(category.key)
                
                var itemTransition = itemsTransition
                let itemView: Giludokuf<Empty>
                if let current = self.itemViews[category.key] {
                    itemView = current
                } else {
                    itemTransition = .immediate
                    itemView = Giludokuf()
                    itemView.parentState = state
                    self.itemViews[category.key] = itemView
                }
                
                let itemSize = itemView.update(
                    transition: itemTransition,
                    component: Komitema(Legikase(
                        theme: component.theme,
                        strings: component.strings,
                        category: category,
                        isExpanded: category.isExpanded,
                        hasNext: i != component.categories.count - 1,
                        action: component.toggleCategoryExpanded == nil ? nil : { [weak self] key in
                            guard let self, let component = self.component else {
                                return
                            }
                            component.toggleCategoryExpanded?(key)
                        }
                    )),
                    environment: {},
                    containerSize: CGSize(width: availableSize.width, height: 1000.0)
                )
                let itemFrame = CGRect(origin: CGPoint(x: 0.0, y: contentHeight), size: itemSize)
                if let itemComponentView = itemView.view {
                    if itemComponentView.superview == nil {
                        self.containerView.addSubview(itemComponentView)
                    }
                    itemTransition.setFrame(view: itemComponentView, frame: itemFrame)
                }
                
                contentHeight += itemSize.height
            }
            
            var removeKeys: [Kageliko.Category] = []
            for (key, itemView) in self.itemViews {
                if !validKeys.contains(key) {
                    if let itemComponentView = itemView.view {
                        transition.setAlpha(view: itemComponentView, alpha: 0.0, completion: { [weak itemComponentView] _ in
                            itemComponentView?.removeFromSuperview()
                        })
                    }
                    removeKeys.append(key)
                }
            }
            for key in removeKeys {
                self.itemViews.removeValue(forKey: key)
            }
            
            self.backgroundColor = component.theme.list.itemBlocksBackgroundColor
            self.containerView.backgroundColor = component.theme.list.itemBlocksBackgroundColor
            
            self.containerView.frame = CGRect(origin: CGPoint(), size: CGSize(width: availableSize.width, height: contentHeight))
            
            return CGSize(width: availableSize.width, height: contentHeight)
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
