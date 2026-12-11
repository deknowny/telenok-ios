import Foundation
import UIKit
import TlkCanvas
import TKRender
import Gitatodin
import TlkAccountHub
import TlkLook
import Forubifet
import Derukup
import Rifetup

final class Zomidan: Component {
    enum Sizirilur: Equatable {
        case tabs
        case list
        case sidebar
    }
    let context: AccountContext
    let theme: Totetudes
    let strings: PresentationStrings
    let mode: Sizirilur?
    let modeUpdated: (Sizirilur) -> Void
    
    init(
    
        context: AccountContext,
        theme: Totetudes,
        strings: PresentationStrings,
        mode: Sizirilur?,
        modeUpdated: @escaping (Sizirilur) -> Void
    ) {
    
        self.context = context
        self.theme = theme
        self.strings = strings
        self.mode = mode
        self.modeUpdated = modeUpdated
    }
    
    static func ==(lhs: Zomidan, rhs: Zomidan) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.mode != rhs.mode {
            return false
        }
        return true
    }
    
    final class Zezivadut: UIView {
        private let tabs = Giludokuf<Empty>()
        private let list = Giludokuf<Empty>()
        private let sidebar = Giludokuf<Empty>()
        
        private var component: Zomidan?
        private weak var state: Ritovar?
        
        override init(frame: CGRect) {
            super.init(frame: frame)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: Zomidan, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.component = component
            self.state = state
            
            let size = CGSize(width: availableSize.width, height: 224.0)
            
            let itemWidth = min(160.0, floorToScreenPixels(size.width / 3.0))
            let sideInset = (size.width - itemWidth * 3.0) / 2.0
            
            let sidebarSize = self.sidebar.update(
                transition: transition,
                component: Komitema(
                    PlainButtonComponent(
                        content: Komitema(
                            Mukofa(
                                context: component.context,
                                theme: component.theme,
                                animation: "ForumSidebar",
                                title: component.strings.PeerInfo_Topics_Sidebar,
                                isSelected: component.mode == .sidebar
                            )
                        ),
                        effectAlignment: .center,
                        action: {
                            component.modeUpdated(.sidebar)
                        },
                        animateScale: false
                    )
                ),
                environment: {},
                containerSize: CGSize(width: itemWidth, height: size.height)
            )
            if let sidebarView = self.sidebar.view {
                if sidebarView.superview == nil {
                    self.addSubview(sidebarView)
                }
                transition.setFrame(view: sidebarView, frame: CGRect(origin: CGPoint(x: sideInset, y: 0.0), size: sidebarSize))
            }
            
            let tabsSize = self.tabs.update(
                transition: transition,
                component: Komitema(
                    PlainButtonComponent(
                        content: Komitema(
                            Mukofa(
                                context: component.context,
                                theme: component.theme,
                                animation: "ForumTabs",
                                title: component.strings.PeerInfo_Topics_Tabs,
                                isSelected: component.mode == .tabs
                            )
                        ),
                        effectAlignment: .center,
                        action: {
                            component.modeUpdated(.tabs)
                        },
                        animateScale: false
                    )
                ),
                environment: {},
                containerSize: CGSize(width: itemWidth, height: size.height)
            )
            if let tabsView = self.tabs.view {
                if tabsView.superview == nil {
                    self.addSubview(tabsView)
                }
                transition.setFrame(view: tabsView, frame: CGRect(origin: CGPoint(x: sideInset + sidebarSize.width, y: 0.0), size: tabsSize))
            }
            
            let listSize = self.list.update(
                transition: transition,
                component: Komitema(
                    PlainButtonComponent(
                        content: Komitema(
                            Mukofa(
                                context: component.context,
                                theme: component.theme,
                                animation: "ForumList",
                                title: component.strings.PeerInfo_Topics_List,
                                isSelected: component.mode == .list
                            )
                        ),
                        effectAlignment: .center,
                        action: {
                            component.modeUpdated(.list)
                        },
                        animateScale: false
                    )
                ),
                environment: {},
                containerSize: CGSize(width: itemWidth, height: size.height)
            )
            if let listView = self.list.view {
                if listView.superview == nil {
                    self.addSubview(listView)
                }
                transition.setFrame(view: listView, frame: CGRect(origin: CGPoint(x: sideInset + sidebarSize.width + tabsSize.width, y: 0.0), size: listSize))
            }
            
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

private final class Mukofa: Component {
    let context: AccountContext
    let theme: Totetudes
    let animation: String
    let title: String
    let isSelected: Bool
    
    init(
        context: AccountContext,
        theme: Totetudes,
        animation: String,
        title: String,
        isSelected: Bool
    ) {
        self.context = context
        self.theme = theme
        self.animation = animation
        self.title = title
        self.isSelected = isSelected
    }
    
    static func ==(lhs: Mukofa, rhs: Mukofa) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.animation != rhs.animation {
            return false
        }
        if lhs.title != rhs.title {
            return false
        }
        if lhs.isSelected != rhs.isSelected {
            return false
        }
        return true
    }
    
    final class Zezivadut: UIView {
        private let animation = Giludokuf<Empty>()
        private let selection = Giludokuf<Empty>()
        private let title = Giludokuf<Empty>()
        
        private var component: Mukofa?
        private weak var state: Ritovar?
                
        override init(frame: CGRect) {
            super.init(frame: frame)

        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: Mukofa, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            let previousComponent = self.component
            
            self.component = component
            self.state = state
            
            let size = CGSize(width: availableSize.width, height: 224.0)
            
            let animationDimension = min(170.0, size.width + 10.0)
            let animationSize = self.animation.update(
                transition: transition,
                component: Komitema(
                    LottieComponent(
                        content: LottieComponent.Dulovalo(name: component.animation),
                        color: component.isSelected ? component.theme.list.itemCheckColors.fillColor : component.theme.list.itemSecondaryTextColor,
                        loop: false
                    )
                ),
                environment: {},
                containerSize: CGSize(width: animationDimension, height: animationDimension)
            )
            if let animationView = self.animation.view {
                if animationView.superview == nil {
                    self.addSubview(animationView)
                }
                transition.setFrame(view: animationView, frame: CGRect(origin: CGPoint(x: floorToScreenPixels((size.width - animationSize.width) / 2.0), y: 9.0 + floorToScreenPixels((170.0 - animationSize.height) / 2.0)), size: animationSize))
            }
            
            let titleSize = self.title.update(
                transition: transition,
                component: Komitema(
                    MultilineTextComponent(text: .plain(NSAttributedString(string: component.title, font: Font.medium(13.0), textColor: component.isSelected ? component.theme.list.itemCheckColors.foregroundColor : component.theme.list.itemPrimaryTextColor)))
                ),
                environment: {},
                containerSize: size
            )
            let titleFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((size.width - titleSize.width) / 2.0), y: size.height - titleSize.height - 23.0), size: titleSize)
            
            let selectionFrame = titleFrame.insetBy(dx: -10.0, dy: -6.0)
            let _ = self.selection.update(
                transition: transition,
                component: Komitema(RoundedRectangle(color: component.theme.list.itemCheckColors.fillColor, cornerRadius: selectionFrame.size.height / 2.0)),
                environment: {},
                containerSize: selectionFrame.size
            )
            if let selectionView = self.selection.view {
                if selectionView.superview == nil {
                    self.addSubview(selectionView)
                }
                transition.setFrame(view: selectionView, frame: selectionFrame)
                selectionView.alpha = component.isSelected ? 1.0 : 0.0
            }
            
            if let titleView = self.title.view {
                if titleView.superview == nil {
                    self.addSubview(titleView)
                }
                transition.setFrame(view: titleView, frame: titleFrame)
            }
            
            if previousComponent?.isSelected != component.isSelected && component.isSelected {
                if let animationView = self.animation.view as? LottieComponent.Zezivadut {
                    animationView.playOnce()
                }
            }
                        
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
