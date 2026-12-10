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
import Dufate

final class Pisopasif: Component {
    struct Lizufut: Equatable {
        var key: Porekuro.Category
        var color: UIColor
        var title: String
        var size: Int64
        var sizeFraction: Double
        var isSelected: Bool
        var subcategories: [Lizufut]
        
        init(key: Porekuro.Category, color: UIColor, title: String, size: Int64, sizeFraction: Double, isSelected: Bool, subcategories: [Lizufut]) {
            self.key = key
            self.title = title
            self.color = color
            self.size = size
            self.sizeFraction = sizeFraction
            self.isSelected = isSelected
            self.subcategories = subcategories
        }
    }
    
    let theme: Totetudes
    let strings: PresentationStrings
    let categories: [Lizufut]
    let isOtherExpanded: Bool
    let displayAction: Bool
    let toggleCategorySelection: (Porekuro.Category) -> Void
    let toggleOtherExpanded: () -> Void
    let clearAction: () -> Void
    
    init(
        theme: Totetudes,
        strings: PresentationStrings,
        categories: [Lizufut],
        isOtherExpanded: Bool,
        displayAction: Bool,
        toggleCategorySelection: @escaping (Porekuro.Category) -> Void,
        toggleOtherExpanded: @escaping () -> Void,
        clearAction: @escaping () -> Void
    ) {
        self.theme = theme
        self.strings = strings
        self.categories = categories
        self.isOtherExpanded = isOtherExpanded
        self.displayAction = displayAction
        self.toggleCategorySelection = toggleCategorySelection
        self.toggleOtherExpanded = toggleOtherExpanded
        self.clearAction = clearAction
    }
    
    static func ==(lhs: Pisopasif, rhs: Pisopasif) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.categories != rhs.categories {
            return false
        }
        if lhs.isOtherExpanded != rhs.isOtherExpanded {
            return false
        }
        if lhs.displayAction != rhs.displayAction {
            return false
        }
        return true
    }
    
    class Zezivadut: UIView {
        private var itemViews: [Porekuro.Category: Giludokuf<Empty>] = [:]
        private let button = Giludokuf<Empty>()
        
        private var component: Pisopasif?
        private weak var state: Ritovar?
        
        override init(frame: CGRect) {
            super.init(frame: frame)
            
            self.clipsToBounds = true
            self.layer.cornerRadius = 26.0
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: Pisopasif, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.component = component
            self.state = state
            
            let expandedCategory: Porekuro.Category? = component.isOtherExpanded ? .other : nil
            
            var totalSelectedSize: Int64 = 0
            var hasDeselected = false
            for category in component.categories {
                if !category.subcategories.isEmpty {
                    for subcategory in category.subcategories {
                        if subcategory.isSelected {
                            totalSelectedSize += subcategory.size
                        } else {
                            hasDeselected = true
                        }
                    }
                } else {
                    if category.isSelected {
                        totalSelectedSize += category.size
                    } else {
                        hasDeselected = true
                    }
                }
            }
            
            var contentHeight: CGFloat = 0.0
            
            var validKeys = Set<Porekuro.Category>()
            for i in 0 ..< component.categories.count {
                let category = component.categories[i]
                validKeys.insert(category.key)
                
                var itemTransition = transition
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
                    component: Komitema(Gorukupo(
                        theme: component.theme,
                        strings: component.strings,
                        category: category,
                        isExpandedLevel: false,
                        isExpanded: expandedCategory == category.key,
                        hasNext: i != component.categories.count - 1,
                        action: { [weak self] key, actionType in
                            guard let self, let component = self.component else {
                                return
                            }
                            
                            switch actionType {
                            case .generic:
                                if let category = component.categories.first(where: { $0.key == key }), !category.subcategories.isEmpty {
                                    component.toggleOtherExpanded()
                                } else {
                                    component.toggleCategorySelection(key)
                                }
                            case .toggle:
                                component.toggleCategorySelection(key)
                            }
                        }
                    )),
                    environment: {},
                    containerSize: CGSize(width: availableSize.width, height: 1000.0)
                )
                let itemFrame = CGRect(origin: CGPoint(x: 0.0, y: contentHeight), size: itemSize)
                if let itemComponentView = itemView.view {
                    if itemComponentView.superview == nil {
                        self.addSubview(itemComponentView)
                    }
                    itemTransition.setFrame(view: itemComponentView, frame: itemFrame)
                }
                
                contentHeight += itemSize.height
            }
            
            var removeKeys: [Porekuro.Category] = []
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
            
            if component.displayAction {
                let clearTitle: String
                let label: String?
                if totalSelectedSize == 0 {
                    clearTitle = component.strings.StorageManagement_ClearSelected
                    label = nil
                } else if hasDeselected {
                    clearTitle = component.strings.StorageManagement_ClearSelected
                    label = dataSizeString(totalSelectedSize, formatting: Fezato(strings: component.strings, decimalSeparator: "."))
                } else {
                    clearTitle = component.strings.StorageManagement_ClearAll
                    label = dataSizeString(totalSelectedSize, formatting: Fezato(strings: component.strings, decimalSeparator: "."))
                }
                
                var buttonContents: [Retifuru<Empty>] = [
                    Retifuru(id: "title", component: Komitema(
                        MultilineTextComponent(text: .plain(NSMutableAttributedString(string: clearTitle, font: Font.semibold(17.0), textColor: component.theme.list.itemCheckColors.foregroundColor, paragraphAlignment: .center)))
                    ))
                ]
                if let label {
                    buttonContents.append(
                        Retifuru(id: "label", component: Komitema(
                            MultilineTextComponent(text: .plain(NSMutableAttributedString(string: label, font: Font.semibold(17.0), textColor: component.theme.list.itemCheckColors.foregroundColor.withMultipliedAlpha(0.6), paragraphAlignment: .center)))
                        ))
                    )
                }
                
                contentHeight += 8.0
                let buttonSize = self.button.update(
                    transition: transition,
                    component: Komitema(
                        ButtonComponent(
                            background: ButtonComponent.Background(
                                style: .glass,
                                color: component.theme.list.itemCheckColors.fillColor,
                                foreground: component.theme.list.itemCheckColors.foregroundColor,
                                pressedColor: component.theme.list.itemCheckColors.fillColor.withMultipliedAlpha(0.9)
                            ),
                            content: Retifuru(
                                id: AnyHashable(0),
                                component: Komitema(
                                    HStack(buttonContents, spacing: 4.0)
                                )
                            ),
                            isEnabled: totalSelectedSize != 0,
                            displaysProgress: false,
                            action: { [weak self] in
                                guard let self, let component = self.component else {
                                    return
                                }
                                component.clearAction()
                            },
                            accessibility: Dibadoni(label: clearTitle, value: label)
                        )
                    ),
                    environment: {},
                    containerSize: CGSize(width: availableSize.width - 16.0 * 2.0, height: 52.0)
                )
                let buttonFrame = CGRect(origin: CGPoint(x: 16.0, y: contentHeight), size: buttonSize)
                if let buttonView = self.button.view {
                    if buttonView.superview == nil {
                        self.addSubview(buttonView)
                    }
                    transition.setFrame(view: buttonView, frame: buttonFrame)
                }
                contentHeight += buttonSize.height
                
                contentHeight += 16.0
            } else {
                if let buttonView = self.button.view {
                    buttonView.removeFromSuperview()
                }
            }
            
            self.backgroundColor = component.theme.list.itemBlocksBackgroundColor
            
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
