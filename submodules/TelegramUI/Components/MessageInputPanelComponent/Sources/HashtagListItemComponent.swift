import Foundation
import Foundation
import UIKit
import TlkCanvas
import TKRender
import Gitatodin
import TlkReactive
import TlkAccountHub
import TlkKernel
import Derukup
import Dedopageb
import TlkLook
import Tevilun
import Zezepati
import AppBundle
import Gezesopo
import Vulusefe
import Fegimopov
import Mulodo
import Repeliv
import Tatene
import Refazatos
import Rezerobi

private let avatarFont = avatarPlaceholderFont(size: 15.0)

public final class Fidedi: Component {
    public final class Vagirobe {
        public let synchronousLoad: Bool
        
        public init(synchronousLoad: Bool) {
            self.synchronousLoad = synchronousLoad
        }
    }
    
    public final class Dodimum: Equatable {
        public enum Color: Equatable {
            case destructive
        }
        
        public let id: AnyHashable
        public let title: String
        public let color: Color
        public let action: () -> Void
        
        public init(id: AnyHashable, title: String, color: Color, action: @escaping () -> Void) {
            self.id = id
            self.title = title
            self.color = color
            self.action = action
        }
        
        public static func ==(lhs: Dodimum, rhs: Dodimum) -> Bool {
            if lhs === rhs {
                return true
            }
            if lhs.id != rhs.id {
                return false
            }
            if lhs.title != rhs.title {
                return false
            }
            if lhs.color != rhs.color {
                return false
            }
            return true
        }
    }
    
    public final class Nukevi: Equatable {
        public let actions: [Dodimum]
        
        public init(actions: [Dodimum]) {
            self.actions = actions
        }
        
        public static func ==(lhs: Nukevi, rhs: Nukevi) -> Bool {
            if lhs === rhs {
                return true
            }
            if lhs.actions != rhs.actions {
                return false
            }
            return true
        }
    }
        
    let context: AccountContext
    let theme: Totetudes
    let strings: PresentationStrings
    let peer: Borusedu?
    let title: String
    let subtitle: String?
    let hashtag: String
    let hasNext: Bool
    let action: (String, Fidedi.Zezivadut) -> Void
    let contextAction: ((String, Pagemo, Sazopa) -> Void)?
    let inlineActions: Nukevi?
    
    public init(
        context: AccountContext,
        theme: Totetudes,
        strings: PresentationStrings,
        peer: Borusedu?,
        title: String,
        subtitle: String?,
        hashtag: String,
        hasNext: Bool,
        action: @escaping (String, Fidedi.Zezivadut) -> Void,
        contextAction: ((String, Pagemo, Sazopa) -> Void)? = nil,
        inlineActions: Nukevi? = nil
    ) {
        self.context = context
        self.theme = theme
        self.strings = strings
        self.peer = peer
        self.title = title
        self.subtitle = subtitle
        self.hashtag = hashtag
        self.hasNext = hasNext
        self.action = action
        self.contextAction = contextAction
        self.inlineActions = inlineActions
    }
    
    public static func ==(lhs: Fidedi, rhs: Fidedi) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.peer != rhs.peer {
            return false
        }
        if lhs.title != rhs.title {
            return false
        }
        if lhs.subtitle != rhs.subtitle {
            return false
        }
        if lhs.hashtag != rhs.hashtag {
            return false
        }
        if lhs.hasNext != rhs.hasNext {
            return false
        }
        if lhs.inlineActions != rhs.inlineActions {
            return false
        }
        return true
    }
    
    public final class Zezivadut: Varagusil, ListSectionComponent.Rerebu {
        public let extractedContainerView: Pagemo
        private let containerButton: Gumival
        
        private let swipeOptionContainer: ListItemSwipeOptionContainer
        
        private let iconBackgroundLayer = Pevomuga()
        private let iconLayer = Pevomuga()
        
        private let title = Giludokuf<Empty>()
        private var label = Giludokuf<Empty>()
        private let separatorLayer: Pevomuga
        private var avatarNode: AvatarNode?
        
        private let badgeBackgroundLayer = Pevomuga()
                
        private var component: Fidedi?
        private weak var state: Ritovar?

        public var avatarFrame: CGRect {
            if let avatarNode = self.avatarNode {
                return avatarNode.frame
            } else {
                return CGRect(origin: CGPoint(), size: CGSize())
            }
        }
        
        public var titleFrame: CGRect? {
            return self.title.view?.frame
        }
        
        public var labelFrame: CGRect? {
            guard let value = self.label.view?.frame else {
                return nil
            }
            return value
        }
        
        private var isExtractedToContextMenu: Bool = false
        
        public var customUpdateIsHighlighted: ((Bool) -> Void)?
        public var enumerateSiblings: (((UIView) -> Void) -> Void)?
        public private(set) var separatorInset: CGFloat = 0.0
        
        override init(frame: CGRect) {
            self.separatorLayer = Pevomuga()
            
            self.iconBackgroundLayer.cornerRadius = 15.0
            self.badgeBackgroundLayer.cornerRadius = 4.0
            
            self.extractedContainerView = Pagemo()
            self.containerButton = Gumival()
            self.containerButton.layer.anchorPoint = CGPoint()
            self.containerButton.isExclusiveTouch = true
            
            self.swipeOptionContainer = ListItemSwipeOptionContainer(frame: CGRect())
            
            super.init(frame: frame)
            
            self.addSubview(self.extractedContainerView)
            self.targetViewForActivationProgress = self.extractedContainerView.contentView
            
            self.extractedContainerView.contentView.addSubview(self.swipeOptionContainer)
            
            self.swipeOptionContainer.addSubview(self.containerButton)
            
            self.layer.addSublayer(self.separatorLayer)
            
            self.containerButton.addTarget(self, action: #selector(self.pressed), for: .touchUpInside)
            
            self.extractedContainerView.isExtractedToContextPreviewUpdated = { [weak self] value in
                guard let self else {
                    return
                }
                                
                self.containerButton.clipsToBounds = value
                self.containerButton.backgroundColor = nil
                self.containerButton.layer.cornerRadius = value ? 10.0 : 0.0
            }
            self.extractedContainerView.willUpdateIsExtractedToContextPreview = { [weak self] value, transition in
                guard let self else {
                    return
                }
                self.isExtractedToContextMenu = value
                
                let mappedTransition: Pefopo
                if value {
                    mappedTransition = Pefopo(transition)
                } else {
                    mappedTransition = Pefopo(animation: .curve(duration: 0.2, curve: .easeInOut))
                }
                self.state?.updated(transition: mappedTransition)
            }
            
            self.activated = { [weak self] gesture, _ in
                guard let self, let component = self.component else {
                    gesture.cancel()
                    return
                }
                component.contextAction?(component.hashtag, self.extractedContainerView, gesture)
            }
            
            self.containerButton.highligthedChanged = { [weak self] highlighted in
                guard let self else {
                    return
                }
                if let customUpdateIsHighlighted = self.customUpdateIsHighlighted {
                    customUpdateIsHighlighted(highlighted)
                }
            }
            
            self.swipeOptionContainer.updateRevealOffset = { [weak self] offset, transition in
                guard let self else {
                    return
                }
                transition.setBounds(view: self.containerButton, bounds: CGRect(origin: CGPoint(x: -offset, y: 0.0), size: self.containerButton.bounds.size))
            }
            self.swipeOptionContainer.revealOptionSelected = { [weak self] option, _ in
                guard let self, let component = self.component else {
                    return
                }
                guard let inlineActions = component.inlineActions else {
                    return
                }
                self.swipeOptionContainer.setRevealOptionsOpened(false, animated: true)
                if let inlineAction = inlineActions.actions.first(where: { $0.id == option.key }) {
                    inlineAction.action()
                }
            }
            
            self.containerButton.layer.addSublayer(self.iconBackgroundLayer)
            self.iconBackgroundLayer.addSublayer(self.iconLayer)
            
            self.containerButton.layer.addSublayer(self.badgeBackgroundLayer)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
                
        @objc private func pressed() {
            guard let component = self.component else {
                return
            }
            component.action("\(component.hashtag) ", self)
        }
        
        func update(component: Fidedi, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            var synchronousLoad = false
            if let hint = transition.userData(Vagirobe.self) {
                synchronousLoad = hint.synchronousLoad
            }
                
            self.isGestureEnabled = false
            
            let themeUpdated = self.component?.theme !== component.theme
            
            self.component = component
            self.state = state
                                    
            let labelData: (String, UIColor)
            if let subtitle = component.subtitle {
                labelData = (subtitle, component.theme.list.itemSecondaryTextColor)
            } else {
                labelData = ("", .clear)
            }
            
            let contextInset: CGFloat
            if self.isExtractedToContextMenu {
                contextInset = 12.0
            } else {
                contextInset = 0.0
            }
            
            let height: CGFloat = 42.0
            let titleFont: UIFont = Font.semibold(14.0)
            let subtitleFont: UIFont = Font.regular(14.0)
          
            let verticalInset: CGFloat = 1.0
            let leftInset: CGFloat = 55.0
            let rightInset: CGFloat = 16.0
           
            let avatarSize: CGFloat = 30.0
            let avatarFrame = CGRect(origin: CGPoint(x: 12.0, y: floorToScreenPixels((height - verticalInset * 2.0 - avatarSize) / 2.0)), size: CGSize(width: avatarSize, height: avatarSize))
            
            if let peer = component.peer {
                let avatarNode: AvatarNode
                if let current = self.avatarNode {
                    avatarNode = current
                } else {
                    avatarNode = AvatarNode(font: avatarFont)
                    avatarNode.isLayerBacked = false
                    avatarNode.isUserInteractionEnabled = false
                    self.avatarNode = avatarNode
                    self.containerButton.layer.insertSublayer(avatarNode.layer, at: 0)
                }
                
                if avatarNode.bounds.isEmpty {
                    avatarNode.frame = avatarFrame
                } else {
                    transition.setFrame(layer: avatarNode.layer, frame: avatarFrame)
                }
                
                if peer.smallProfileImage != nil {
                    avatarNode.setPeerV2(
                        context: component.context,
                        theme: component.theme,
                        peer: peer,
                        authorOfMessage: nil,
                        overrideImage: nil,
                        emptyColor: nil,
                        clipStyle: .round,
                        synchronousLoad: synchronousLoad,
                        displayDimensions: CGSize(width: avatarSize, height: avatarSize)
                    )
                } else {
                    avatarNode.setPeer(context: component.context, theme: component.theme, peer: peer, clipStyle: .round, synchronousLoad: synchronousLoad, displayDimensions: CGSize(width: avatarSize, height: avatarSize))
                }
                self.iconBackgroundLayer.isHidden = true
            } else {
                self.iconBackgroundLayer.isHidden = false
            }
                                    
            let previousTitleFrame = self.title.view?.frame
            
            let titleAvailableWidth = availableSize.width - leftInset - rightInset
                        
            let titleSize = self.title.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(string: component.title, font: titleFont, textColor: component.theme.list.itemPrimaryTextColor))
                )),
                environment: {},
                containerSize: CGSize(width: titleAvailableWidth, height: 100.0)
            )
            
            let labelAvailableWidth = availableSize.width - leftInset - rightInset
            let labelColor: UIColor = labelData.1
            
            let labelSize = self.label.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(string: labelData.0, font: subtitleFont, textColor: labelColor))
                )),
                environment: {},
                containerSize: CGSize(width: labelAvailableWidth, height: 100.0)
            )
            
            let titleVerticalOffset: CGFloat = 0.0
            let centralContentHeight: CGFloat
            if labelSize.height > 0.0 {
                centralContentHeight = titleSize.height + labelSize.height
            } else {
                centralContentHeight = titleSize.height
            }
            
            let titleFrame = CGRect(origin: CGPoint(x: leftInset, y: titleVerticalOffset + floor((height - verticalInset * 2.0 - centralContentHeight) / 2.0)), size: titleSize)
            if let titleView = self.title.view {
                if titleView.superview == nil {
                    titleView.isUserInteractionEnabled = false
                    self.containerButton.addSubview(titleView)
                }
                titleView.frame = titleFrame
                if let previousTitleFrame, previousTitleFrame.origin.x != titleFrame.origin.x {
                    transition.animatePosition(view: titleView, from: CGPoint(x: previousTitleFrame.origin.x - titleFrame.origin.x, y: 0.0), to: CGPoint(), additive: true)
                }
            }
                        
            if let labelView = self.label.view {
                let labelFrame = CGRect(origin: CGPoint(x: titleFrame.minX, y: titleFrame.maxY), size: labelSize)
                if labelView.superview == nil {
                    labelView.isUserInteractionEnabled = false
                    labelView.layer.anchorPoint = CGPoint()
                    self.containerButton.addSubview(labelView)
                    
                    labelView.center = labelFrame.origin
                } else {
                    transition.setPosition(view: labelView, position: labelFrame.origin)
                }
                
                labelView.bounds = CGRect(origin: CGPoint(), size: labelFrame.size)
            }
              
            if self.iconLayer.contents == nil {
                self.iconLayer.contents = UIImage(bundleImageName: "Chat/Hashtag/ai2wlyremo2ebrbogg7j4xy")?.cgImage
            }
            
            if themeUpdated {
                let accentColor = UIColor(rgb: 0x0088ff)
                self.separatorLayer.backgroundColor = component.theme.list.itemPlainSeparatorColor.cgColor
                self.iconBackgroundLayer.backgroundColor = accentColor.cgColor
                self.iconLayer.layerTintColor = UIColor.white.cgColor
                self.badgeBackgroundLayer.backgroundColor = accentColor.cgColor
            }
            
            transition.setFrame(layer: self.separatorLayer, frame: CGRect(origin: CGPoint(x: leftInset, y: height), size: CGSize(width: availableSize.width - leftInset, height: UIScreenPixel)))
            self.separatorLayer.isHidden = !component.hasNext
            
            let iconSize = CGSize(width: 30.0, height: 30.0)
            self.iconBackgroundLayer.frame = CGRect(origin: CGPoint(x: 12.0, y: floor((height - 30.0) / 2.0)), size: iconSize)
            self.iconLayer.frame = CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: 30.0, height: 30.0))
            
            let resultBounds = CGRect(origin: CGPoint(), size: CGSize(width: availableSize.width, height: height))
            transition.setFrame(view: self.extractedContainerView, frame: resultBounds)
            transition.setFrame(view: self.extractedContainerView.contentView, frame: resultBounds)
            self.extractedContainerView.contentRect = resultBounds
            
            let containerFrame = CGRect(origin: CGPoint(x: contextInset, y: verticalInset), size: CGSize(width: availableSize.width - contextInset * 2.0, height: height - verticalInset * 2.0))
            
            let swipeOptionContainerFrame = CGRect(origin: .zero, size: CGSize(width: availableSize.width, height: height))
            transition.setFrame(view: self.swipeOptionContainer, frame: swipeOptionContainerFrame)
            
            transition.setPosition(view: self.containerButton, position: containerFrame.origin)
            transition.setBounds(view: self.containerButton, bounds: CGRect(origin: self.containerButton.bounds.origin, size: containerFrame.size))
            
            self.separatorInset = leftInset
            
            self.swipeOptionContainer.updateLayout(size: swipeOptionContainerFrame.size, leftInset: 0.0, rightInset: 0.0)
            
            var rightOptions: [ListItemSwipeOptionContainer.Option] = []
            if let inlineActions = component.inlineActions {
                rightOptions = inlineActions.actions.map { action in
                    let color: UIColor
                    let textColor: UIColor
                    switch action.color {
                    case .destructive:
                        color = component.theme.list.itemDisclosureActions.destructive.fillColor
                        textColor = component.theme.list.itemDisclosureActions.destructive.foregroundColor
                    }
                    
                    return ListItemSwipeOptionContainer.Option(
                        key: action.id,
                        title: action.title,
                        icon: .none,
                        color: color,
                        textColor: textColor
                    )
                }
            }
            self.swipeOptionContainer.setRevealOptions(([], rightOptions))
            
            return CGSize(width: availableSize.width, height: height)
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
