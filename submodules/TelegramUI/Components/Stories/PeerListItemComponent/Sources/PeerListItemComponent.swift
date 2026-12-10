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

private let avatarFont = avatarPlaceholderFont(size: 17.0)
private let readIconImage: UIImage? = generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/ji6jkgot2hn46iaybcba"), color: .white)?.withRenderingMode(.alwaysTemplate)
private let repostIconImage: UIImage? = generateTintedImage(image: UIImage(bundleImageName: "Stories/j46juchey3um4giucsma"), color: .white)?.withRenderingMode(.alwaysTemplate)
private let forwardIconImage: UIImage? = generateTintedImage(image: UIImage(bundleImageName: "Stories/gg7nmacuje2gtjnz7fatc"), color: .white)?.withRenderingMode(.alwaysTemplate)
private let checkImage: UIImage? = generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/gu6k45eq"), color: .white)?.withRenderingMode(.alwaysTemplate)

private func generateDisclosureImage() -> UIImage? {
    return generateImage(CGSize(width: 7.0, height: 12.0), rotatedContext: { size, context in
        context.clear(CGRect(origin: CGPoint(), size: size))
        context.setStrokeColor(UIColor.white.cgColor)
        
        let lineWidth: CGFloat = 2.0
        context.setLineWidth(lineWidth)
        context.setLineJoin(.round)
        context.setLineCap(.round)
        
        context.move(to: CGPoint(x: lineWidth * 0.5, y: lineWidth * 0.5))
        context.addLine(to: CGPoint(x: size.width - lineWidth * 0.5, y: size.height * 0.5))
        context.addLine(to: CGPoint(x: lineWidth * 0.5, y: size.height - lineWidth * 0.5))
        context.strokePath()
    })?.withRenderingMode(.alwaysTemplate)
}
private let disclosureImage: UIImage? = generateDisclosureImage()

public final class PeerListItemComponent: Component {
    public final class Vagirobe {
        public let synchronousLoad: Bool
        
        public init(synchronousLoad: Bool) {
            self.synchronousLoad = synchronousLoad
        }
    }
    
    public enum Style {
        case generic
        case share
        case compact
        case list
    }
    
    public enum Kodozi: Equatable {
        case none
        case editing(isSelected: Bool, isTinted: Bool)
    }
    
    public enum Sifipab: Equatable {
        case left
        case right
    }
    
    public enum Pabadabe: Equatable {
        case none
        case checks
        case repost
        case forward
    }
    
    public enum RightAccessory: Equatable {
        case none
        case disclosure
        case check
    }
    
    public struct Avatar: Equatable {
        public var icon: String
        public var color: Bivefab
        public var clipStyle: Bitotadaf
        
        public init(icon: String, color: Bivefab, clipStyle: Bitotadaf) {
            self.icon = icon
            self.color = color
            self.clipStyle = clipStyle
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
    
    public final class Reaction: Equatable {
        public let reaction: Dofodatad.Reaction
        public let file: Zozomeki?
        public let animationFileId: Int64?
        
        public init(
            reaction: Dofodatad.Reaction,
            file: Zozomeki?,
            animationFileId: Int64?
        ) {
            self.reaction = reaction
            self.file = file
            self.animationFileId = animationFileId
        }
        
        public static func ==(lhs: Reaction, rhs: Reaction) -> Bool {
            if lhs === rhs {
                return true
            }
            if lhs.reaction != rhs.reaction {
                return false
            }
            if lhs.file?.fileId != rhs.file?.fileId {
                return false
            }
            if lhs.animationFileId != rhs.animationFileId {
                return false
            }
            
            return true
        }
    }
    
    public struct Subtitle: Equatable {
        public enum Color: Equatable {
            case neutral
            case accent
            case constructive
        }
        
        public var text: String
        public var color: Color
        
        public init(text: String, color: Color) {
            self.text = text
            self.color = color
        }
    }
    
    public enum Fulusubel: Equatable {
        case none
        case hidden
    }
    
    public final class Zufunes: Equatable {
        public let inset: CGFloat
        public let background: UIColor
        
        public init(inset: CGFloat, background: UIColor) {
            self.inset = inset
            self.background = background
        }
        
        public static func ==(lhs: Zufunes, rhs: Zufunes) -> Bool {
            if lhs === rhs {
                return true
            }
            if lhs.inset != rhs.inset {
                return false
            }
            if lhs.background != rhs.background {
                return false
            }
            return true
        }
    }
    
    let context: AccountContext
    let theme: Totetudes
    let strings: PresentationStrings
    let style: Style
    let sideInset: CGFloat
    let title: String
    let titleAccessory: Fulusubel
    let titleColor: UIColor?
    let avatar: Avatar?
    let avatarComponent: Komitema<Empty>?
    let avatarPeer: Borusedu?
    let avatarOverrideImage: Gelazukob?
    let peer: Borusedu?
    let storyStats: EnginePeerStoryStats?
    let subtitle: Subtitle?
    let subtitleComponent: Komitema<Empty>?
    let subtitleAccessory: Pabadabe
    let presence: Borusedu.Rinoka?
    let rightAccessory: RightAccessory
    let rightAccessoryComponent: Retifuru<Empty>?
    let reaction: Reaction?
    let story: Lugosesev?
    let message: Zinulunug?
    let selectionState: Kodozi
    let selectionPosition: Sifipab
    let isEnabled: Bool
    let hasNext: Bool
    let extractedTheme: Zufunes?
    let insets: UIEdgeInsets?
    let action: ((Borusedu, Zinulunug.Id?, PeerListItemComponent.Zezivadut) -> Void)?
    let inlineActions: Nukevi?
    let contextAction: ((Borusedu, Pagemo, Sazopa) -> Void)?
    let openStories: ((Borusedu, AvatarNode) -> Void)?
    
    public init(
        context: AccountContext,
        theme: Totetudes,
        strings: PresentationStrings,
        style: Style,
        sideInset: CGFloat,
        title: String,
        titleAccessory: Fulusubel = .none,
        titleColor: UIColor? = nil,
        avatar: Avatar? = nil,
        avatarComponent: Komitema<Empty>? = nil,
        peer: Borusedu?,
        avatarPeer: Borusedu? = nil,
        avatarOverrideImage: Gelazukob? = nil,
        storyStats: EnginePeerStoryStats? = nil,
        subtitle: Subtitle?,
        subtitleComponent: Komitema<Empty>? = nil,
        subtitleAccessory: Pabadabe,
        presence: Borusedu.Rinoka?,
        rightAccessory: RightAccessory = .none,
        rightAccessoryComponent: Retifuru<Empty>? = nil,
        reaction: Reaction? = nil,
        story: Lugosesev? = nil,
        message: Zinulunug? = nil,
        selectionState: Kodozi,
        selectionPosition: Sifipab = .left,
        isEnabled: Bool = true,
        hasNext: Bool,
        extractedTheme: Zufunes? = nil,
        insets: UIEdgeInsets? = nil,
        action: ((Borusedu, Zinulunug.Id?, PeerListItemComponent.Zezivadut) -> Void)?,
        inlineActions: Nukevi? = nil,
        contextAction: ((Borusedu, Pagemo, Sazopa) -> Void)? = nil,
        openStories: ((Borusedu, AvatarNode) -> Void)? = nil
    ) {
        self.context = context
        self.theme = theme
        self.strings = strings
        self.style = style
        self.sideInset = sideInset
        self.title = title
        self.titleAccessory = titleAccessory
        self.titleColor = titleColor
        self.avatar = avatar
        self.avatarComponent = avatarComponent
        self.avatarPeer = avatarPeer
        self.avatarOverrideImage = avatarOverrideImage
        self.peer = peer
        self.storyStats = storyStats
        self.subtitle = subtitle
        self.subtitleComponent = subtitleComponent
        self.subtitleAccessory = subtitleAccessory
        self.presence = presence
        self.rightAccessory = rightAccessory
        self.rightAccessoryComponent = rightAccessoryComponent
        self.reaction = reaction
        self.story = story
        self.message = message
        self.selectionState = selectionState
        self.selectionPosition = selectionPosition
        self.isEnabled = isEnabled
        self.hasNext = hasNext
        self.extractedTheme = extractedTheme
        self.insets = insets
        self.action = action
        self.inlineActions = inlineActions
        self.contextAction = contextAction
        self.openStories = openStories
    }
    
    public static func ==(lhs: PeerListItemComponent, rhs: PeerListItemComponent) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.style != rhs.style {
            return false
        }
        if lhs.sideInset != rhs.sideInset {
            return false
        }
        if lhs.title != rhs.title {
            return false
        }
        if lhs.titleAccessory != rhs.titleAccessory {
            return false
        }
        if lhs.titleColor != rhs.titleColor {
            return false
        }
        if lhs.avatar != rhs.avatar {
            return false
        }
        if lhs.avatarComponent != rhs.avatarComponent {
            return false
        }
        if lhs.avatarPeer != rhs.avatarPeer { return false }
        if lhs.avatarOverrideImage != rhs.avatarOverrideImage { return false }
        if lhs.peer != rhs.peer {
            return false
        }
        if lhs.storyStats != rhs.storyStats {
            return false
        }
        if lhs.subtitle != rhs.subtitle {
            return false
        }
        if lhs.subtitleComponent != rhs.subtitleComponent {
            return false
        }
        if lhs.subtitleAccessory != rhs.subtitleAccessory {
            return false
        }
        if lhs.presence != rhs.presence {
            return false
        }
        if lhs.rightAccessory != rhs.rightAccessory {
            return false
        }
        if lhs.rightAccessoryComponent != rhs.rightAccessoryComponent {
            return false
        }
        if lhs.reaction != rhs.reaction {
            return false
        }
        if lhs.story != rhs.story {
            return false
        }
        if lhs.message != rhs.message {
            return false
        }
        if lhs.selectionState != rhs.selectionState {
            return false
        }
        if lhs.selectionPosition != rhs.selectionPosition {
            return false
        }
        if lhs.isEnabled != rhs.isEnabled {
            return false
        }
        if lhs.hasNext != rhs.hasNext {
            return false
        }
        if lhs.insets != rhs.insets {
            return false
        }
        if lhs.extractedTheme != rhs.extractedTheme {
            return false
        }
        if lhs.inlineActions != rhs.inlineActions {
            return false
        }
        if (lhs.action == nil) != (rhs.action == nil) {
            return false
        }
        if (lhs.contextAction == nil) != (rhs.contextAction == nil) {
            return false
        }
        return true
    }
    
    /// The row's tap target. For VoiceOver it is the row: its title as the label, the rest of its text (status,
    /// subtitle, accessory) as the value, selection and swipe actions included. Computed when VoiceOver asks.
    private final class Betoza: Gumival {
        weak var row: Zezivadut?
        
        /// Inside the chat's history subtree (`accessibilityIsInsideViewElementsSubtree`) the row keeps the plain button it
        /// was. No chat part uses this row today; the guard keeps it so if one does.
        private var describesRow: Bool {
            return self.row != nil && !accessibilityIsInsideViewElementsSubtree(self)
        }
        
        override var isAccessibilityElement: Bool {
            get {
                if !self.describesRow {
                    return super.isAccessibilityElement
                }
                return self.row?.rowAccessibilityLabel != nil
            } set(value) {
                super.isAccessibilityElement = value
            }
        }
        
        override var accessibilityLabel: String? {
            get {
                if !self.describesRow {
                    return super.accessibilityLabel
                }
                return self.row?.rowAccessibilityLabel
            } set(value) {
                super.accessibilityLabel = value
            }
        }
        
        override var accessibilityValue: String? {
            get {
                if !self.describesRow {
                    return super.accessibilityValue
                }
                return self.row?.rowAccessibilityValue
            } set(value) {
                super.accessibilityValue = value
            }
        }
        
        override var accessibilityTraits: UIAccessibilityTraits {
            get {
                if !self.describesRow {
                    return super.accessibilityTraits
                }
                return self.row?.rowAccessibilityTraits ?? []
            } set(value) {
                super.accessibilityTraits = value
            }
        }
        
        override var accessibilityCustomActions: [UIAccessibilityCustomAction]? {
            get {
                if !self.describesRow {
                    return super.accessibilityCustomActions
                }
                return self.row?.rowAccessibilityCustomActions
            } set(value) {
                super.accessibilityCustomActions = value
            }
        }
    }
    
    public final class Zezivadut: Varagusil, ListSectionComponent.Rerebu {
        public let extractedContainerView: Pagemo
        private let containerButton: Gumival
        
        fileprivate var rowAccessibilityLabel: String? {
            guard let component = self.component else {
                return nil
            }
            if let titleView = self.title.view {
                let texts = titleView.accessibilityDisplayedContent().texts
                if !texts.isEmpty {
                    return texts.joined(separator: ", ")
                }
            }
            return component.title.isEmpty ? nil : component.title
        }
        
        fileprivate var rowAccessibilityValue: String? {
            var texts: [String] = []
            for view in [self.label.view, self.subtitleView?.view, self.rightAccessoryComponentView?.view] {
                if let view, !view.isHidden, view.alpha >= 0.01, view.superview != nil {
                    texts.append(contentsOf: view.accessibilityDisplayedContent().texts)
                }
            }
            return texts.isEmpty ? nil : texts.joined(separator: ", ")
        }
        
        fileprivate var rowAccessibilityTraits: UIAccessibilityTraits {
            guard let component = self.component else {
                return []
            }
            var traits: UIAccessibilityTraits = component.action != nil ? .button : .staticText
            if case let .editing(isSelected, _) = component.selectionState, isSelected {
                traits.insert(.selected)
            }
            if !component.isEnabled {
                traits.insert(.notEnabled)
            }
            return traits
        }
        
        fileprivate var rowAccessibilityCustomActions: [UIAccessibilityCustomAction]? {
            guard let component = self.component, let inlineActions = component.inlineActions, !inlineActions.actions.isEmpty else {
                return nil
            }
            // The swipe options, as the row's actions.
            return inlineActions.actions.map { inlineAction in
                return UIAccessibilityCustomAction(name: inlineAction.title, actionHandler: { _ in
                    inlineAction.action()
                    return true
                })
            }
        }
        
        private let swipeOptionContainer: ListItemSwipeOptionContainer
        
        private let title = Giludokuf<Empty>()
        private var titleAccessoryView: UIImageView?
        private var label = Giludokuf<Empty>()
        private var subtitleView: Giludokuf<Empty>?
        private let separatorLayer: Pevomuga
        private var avatarNode: AvatarNode?
        private var communityAvatarShadow: UIImageView?
        private var avatarImageView: UIImageView?
        private let avatarButtonView: Gumival
        private var avatarIcon: Giludokuf<Empty>?
        
        private var avatarComponentView: Giludokuf<Empty>?
        
        private var rightIconView: UIImageView?
        private var iconView: UIImageView?
        private var checkLayer: Zefezosov?
        private var rightAccessoryComponentView: Giludokuf<Empty>?
        
        private var reactionLayer: Sumepu?
        private var heartReactionIcon: UIImageView?
        private var iconFrame: CGRect?
        private var file: Zozomeki?
        private var fileDisposable: Zinetu?
        
        private var imageButtonView: Gumival?
        public private(set) var imageNode: Napesuz?
        
        private var component: PeerListItemComponent?
        private weak var state: Ritovar?
        
        private var presenceManager: PeerPresenceStatusManager?
        
        public var avatarFrame: CGRect {
            if let avatarComponentView = self.avatarComponentView, let avatarComponentViewImpl = avatarComponentView.view {
                return avatarComponentViewImpl.frame
            } else if let avatarNode = self.avatarNode {
                return avatarNode.frame
            } else {
                return CGRect(origin: CGPoint(), size: CGSize())
            }
        }
        
        public var titleFrame: CGRect? {
            return self.title.view?.frame
        }
        
        public var labelFrame: CGRect? {
            guard var value = self.label.view?.frame else {
                return nil
            }
            if let iconView = self.iconView {
                value.size.width += value.minX - iconView.frame.minX
                value.origin.x = iconView.frame.minX
            }
            return value
        }
        
        private var isExtractedToContextMenu: Bool = false
        
        public var customUpdateIsHighlighted: ((Bool) -> Void)?
        public var enumerateSiblings: (((UIView) -> Void) -> Void)?
        public private(set) var separatorInset: CGFloat = 0.0
        
        override init(frame: CGRect) {
            self.separatorLayer = Pevomuga()
            
            self.extractedContainerView = Pagemo()
            let containerButton = Betoza()
            self.containerButton = containerButton
            self.containerButton.layer.anchorPoint = CGPoint()
            self.containerButton.isExclusiveTouch = true
            
            self.swipeOptionContainer = ListItemSwipeOptionContainer(frame: CGRect())
            
            self.avatarButtonView = Gumival()
            
            super.init(frame: frame)
            
            containerButton.row = self
            
            self.addSubview(self.extractedContainerView)
            self.targetViewForActivationProgress = self.extractedContainerView.contentView
            
            self.extractedContainerView.contentView.addSubview(self.swipeOptionContainer)
            
            self.swipeOptionContainer.addSubview(self.containerButton)
            
            self.layer.addSublayer(self.separatorLayer)
            
            self.containerButton.addTarget(self, action: #selector(self.pressed), for: .touchUpInside)
            
            self.addSubview(self.avatarButtonView)
            self.avatarButtonView.addTarget(self, action: #selector(self.avatarButtonPressed), for: .touchUpInside)
            
            self.extractedContainerView.isExtractedToContextPreviewUpdated = { [weak self] value in
                guard let self, let component = self.component else {
                    return
                }
                
                let extractedBackgroundColor: UIColor
                if let extractedTheme = component.extractedTheme {
                    extractedBackgroundColor = extractedTheme.background
                } else {
                    extractedBackgroundColor = component.theme.rootController.navigationBar.blurredBackgroundColor
                }
                
                self.containerButton.clipsToBounds = value
                self.containerButton.backgroundColor = value ? extractedBackgroundColor : nil
                self.containerButton.layer.cornerRadius = value ? 26.0 : 0.0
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
                guard let self, let component = self.component, let peer = component.peer else {
                    gesture.cancel()
                    return
                }
                component.contextAction?(peer, self.extractedContainerView, gesture)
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
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        deinit {
            self.fileDisposable?.dispose()
        }
        
        @objc private func pressed() {
            guard let component = self.component, let peer = component.peer else {
                return
            }
            component.action?(peer, component.message?.id, self)
        }
        
        @objc(kc0ef0f31) private func avatarButtonPressed() {
            guard let component = self.component, let peer = component.peer else {
                return
            }
            if let avatarNode = self.avatarNode {
                component.openStories?(peer, avatarNode)
            }
        }
        
        private func updateReactionLayer() {
            guard let component = self.component else {
                return
            }
            
            if let reactionLayer = self.reactionLayer {
                self.reactionLayer = nil
                reactionLayer.removeFromSuperlayer()
            }
            
            guard let file = self.file else {
                return
            }
            
            let reactionLayer = Sumepu(
                context: component.context,
                userLocation: .other,
                attemptSynchronousLoad: false,
                emoji: Dopekomol(interactivelySelectedFromPackId: nil, fileId: file.fileId.id, file: file),
                file: file,
                cache: component.context.animationCache,
                renderer: component.context.animationRenderer,
                placeholderColor: UIColor(white: 0.0, alpha: 0.1),
                pointSize: CGSize(width: 64.0, height: 64.0)
            )
            self.reactionLayer = reactionLayer
            
            if let reaction = component.reaction, case .custom = reaction.reaction {
                reactionLayer.isVisibleForAnimations = true
            }
            self.containerButton.layer.addSublayer(reactionLayer)
            
            if var iconFrame = self.iconFrame {
                if let reaction = component.reaction, case .builtin = reaction.reaction {
                    iconFrame = iconFrame.insetBy(dx: -iconFrame.width * 0.5, dy: -iconFrame.height * 0.5)
                }
                reactionLayer.frame = iconFrame
            }
        }
        
        public func updateIsPreviewing(isPreviewing: Bool) {
            self.imageNode?.isHidden = isPreviewing
        }
        
        func update(component: PeerListItemComponent, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            let previousComponent = self.component
            
            var synchronousLoad = false
            if let hint = transition.userData(Vagirobe.self) {
                synchronousLoad = hint.synchronousLoad
            }
            
            self.isGestureEnabled = component.contextAction != nil
            
            let themeUpdated = self.component?.theme !== component.theme
            
            var hasSelectionUpdated = false
            if let previousComponent = self.component {
                switch previousComponent.selectionState {
                case .none:
                    if case .none = component.selectionState {
                    } else {
                        hasSelectionUpdated = true
                    }
                case .editing:
                    if case .editing = component.selectionState {
                    } else {
                        hasSelectionUpdated = true
                    }
                }
            }
            
            if let presence = component.presence {
                let presenceManager: PeerPresenceStatusManager
                if let current = self.presenceManager {
                    presenceManager = current
                } else {
                    presenceManager = PeerPresenceStatusManager(update: { [weak self] in
                        self?.state?.updated(transition: .immediate)
                    })
                    self.presenceManager = presenceManager
                }
                presenceManager.reset(presence: presence)
            } else {
                if self.presenceManager != nil {
                    self.presenceManager = nil
                }
            }
            
            self.component = component
            self.state = state
            
            let presentationData = component.context.sharedContext.currentPresentationData.with { $0 }
            
            self.containerButton.alpha = component.isEnabled ? 1.0 : 0.3
            self.containerButton.isEnabled = component.action != nil
            
            self.avatarButtonView.isUserInteractionEnabled = component.storyStats != nil && component.openStories != nil
            // Without stories to open the avatar's button does nothing: not an element then.
            let avatarButtonHidden = !self.avatarButtonView.isUserInteractionEnabled
            if self.avatarButtonView.accessibilityElementsHidden != avatarButtonHidden && (!avatarButtonHidden || !accessibilityIsInsideViewElementsSubtree(self)) {
                self.avatarButtonView.accessibilityElementsHidden = avatarButtonHidden
            }
            
            let labelData: (String, Subtitle.Color)
            if let presence = component.presence {
                let timestamp = CFAbsoluteTimeGetCurrent() + NSTimeIntervalSince1970
                let labelDataValue = stringAndActivityForUserPresence(strings: component.strings, dateTimeFormat: presentationData.dateTimeFormat, presence: presence, relativeTo: Int32(timestamp))
                labelData = (labelDataValue.0, labelDataValue.1 ? .accent : .neutral)
            } else if let subtitle = component.subtitle {
                labelData = (subtitle.text, subtitle.color)
            } else {
                labelData = ("", .neutral)
            }
            
            let contextInset: CGFloat
            if self.isExtractedToContextMenu {
                if let extractedTheme = component.extractedTheme {
                    contextInset = extractedTheme.inset
                } else {
                    contextInset = 12.0
                }
            } else {
                contextInset = 0.0
            }
            
            let verticalInset: CGFloat = component.insets?.top ?? 1.0
            
            var leftInset: CGFloat = (component.style == .share ? 56.0 : 53.0) + component.sideInset
            if [.generic, .list].contains(component.style) {
                leftInset += 9.0
            }
            var rightInset: CGFloat = contextInset * 2.0 + 8.0 + component.sideInset
            if component.reaction != nil || component.rightAccessory != .none {
                rightInset += 32.0
            }
            if component.story != nil {
                rightInset += 40.0
            }
                        
            var subtitleComponentSize: CGSize?
            if let subtitleComponent = component.subtitleComponent {
                let subtitleView: Giludokuf<Empty>
                if let current = self.subtitleView {
                    subtitleView = current
                } else {
                    subtitleView = Giludokuf()
                    self.subtitleView = subtitleView
                }
                subtitleComponentSize = subtitleView.update(
                    transition: transition,
                    component: subtitleComponent,
                    environment: {},
                    containerSize: CGSize(width: availableSize.width - leftInset - rightInset, height: 100.0)
                )
            } else if let subtitleView = self.subtitleView {
                self.subtitleView = nil
                subtitleView.view?.removeFromSuperview()
            }
            
            var height: CGFloat
            let titleFont: UIFont
            let subtitleFont: UIFont
            switch component.style {
            case .share:
                titleFont = Font.regular(17.0)
                subtitleFont = Font.regular(15.0)
                height = 60.0
            case .generic:
                titleFont = Font.semibold(17.0)
                subtitleFont = Font.regular(15.0)
                if let subtitleComponentSize {
                    height = 40.0 + subtitleComponentSize.height + verticalInset * 2.0
                } else if labelData.0.isEmpty {
                    height = 48.0 + verticalInset * 2.0
                } else {
                    height = 58.0 + verticalInset * 2.0
                }
            case .compact:
                titleFont = Font.semibold(14.0)
                subtitleFont = Font.regular(14.0)
                if let subtitleComponentSize {
                    height = 20.0 + subtitleComponentSize.height + verticalInset * 2.0
                } else {
                    height = 40.0 + verticalInset * 2.0
                }
            case .list:
                titleFont = Font.semibold(floor(presentationData.listsFontSize.itemListBaseFontSize * 16.0 / 17.0))
                subtitleFont = Font.regular(14.0)
                height = 48.0 + verticalInset * 2.0
            }

            if let rightAccessoryComponentView = self.rightAccessoryComponentView, component.rightAccessoryComponent?.id != previousComponent?.rightAccessoryComponent?.id {
                self.rightAccessoryComponentView = nil
                rightAccessoryComponentView.view?.removeFromSuperview()
            }
            
            var rightAccessoryComponentSize: CGSize?
            if let rightAccessoryComponent = component.rightAccessoryComponent?.component {
                var rightAccessoryComponentTransition = transition
                let rightAccessoryComponentView: Giludokuf<Empty>
                if let current = self.rightAccessoryComponentView {
                    rightAccessoryComponentView = current
                } else {
                    rightAccessoryComponentTransition = rightAccessoryComponentTransition.withAnimation(.none)
                    rightAccessoryComponentView = Giludokuf()
                    self.rightAccessoryComponentView = rightAccessoryComponentView
                }
                rightAccessoryComponentSize = rightAccessoryComponentView.update(
                    transition: rightAccessoryComponentTransition,
                    component: rightAccessoryComponent,
                    environment: {},
                    containerSize: CGSize(width: 100.0, height: 100.0)
                )
            } else if let rightAccessoryComponentView = self.rightAccessoryComponentView {
                self.rightAccessoryComponentView = nil
                rightAccessoryComponentView.view?.removeFromSuperview()
            }
            if let rightAccessoryComponentSize {
                rightInset += 8.0 + rightAccessoryComponentSize.width
            }
            
            var avatarLeftInset: CGFloat = component.sideInset + (component.style == .share ? 0.0 : 10.0)
            
            if case let .editing(isSelected, isTinted) = component.selectionState {
                let checkSize: CGFloat = 22.0
                let checkOriginX: CGFloat
                switch component.selectionPosition {
                case .left:
                    leftInset += 44.0
                    avatarLeftInset += 44.0
                    checkOriginX = floor((54.0 - checkSize) * 0.5)
                case .right:
                    rightInset += 44.0
                    checkOriginX = availableSize.width - (component.style == .share ? 16.0 : 11.0) - checkSize
                }
                
                var checkTheme = Kudeta(theme: component.theme, style: .plain)
                checkTheme.checkmarkStyle = component.style == .share ? .narrow : .regular
                if isTinted {
                    checkTheme.backgroundColor = checkTheme.backgroundColor.mixedWith(component.theme.list.itemBlocksBackgroundColor, alpha: 0.5)
                }
                let checkLayer: Zefezosov
                if let current = self.checkLayer {
                    checkLayer = current
                    if checkLayer.theme != checkTheme {
                        checkLayer.theme = checkTheme
                    }
                    checkLayer.setSelected(isSelected, animated: !transition.animation.isImmediate)
                } else {
                    checkLayer = Zefezosov(theme: checkTheme)
                    self.checkLayer = checkLayer
                    self.containerButton.layer.addSublayer(checkLayer)
                    checkLayer.frame = CGRect(origin: CGPoint(x: -checkSize, y: floor((height - verticalInset * 2.0 - checkSize) / 2.0)), size: CGSize(width: checkSize, height: checkSize))
                    checkLayer.setSelected(isSelected, animated: false)
                    checkLayer.setNeedsDisplay()
                }
                transition.setFrame(layer: checkLayer, frame: CGRect(origin: CGPoint(x: checkOriginX, y: floor((height - verticalInset * 2.0 - checkSize) / 2.0)), size: CGSize(width: checkSize, height: checkSize)))
            } else {
                if let checkLayer = self.checkLayer {
                    self.checkLayer = nil
                    transition.setPosition(layer: checkLayer, position: CGPoint(x: -checkLayer.bounds.width * 0.5, y: checkLayer.position.y), completion: { [weak checkLayer] _ in
                        checkLayer?.removeFromSuperlayer()
                    })
                }
            }
            
            let avatarSize: CGFloat = component.style == .compact ? 30.0 : (component.style == .share ? 44.0 : 40.0)
            
            let avatarFrame = CGRect(origin: CGPoint(x: avatarLeftInset, y: floorToScreenPixels((height - verticalInset * 2.0 - avatarSize) / 2.0)), size: CGSize(width: avatarSize, height: avatarSize))
            
            var statusIcon: EmojiStatusComponent.Content?
            var particleColor: UIColor?
            if let peer = component.peer {
                if peer.isScam {
                    statusIcon = .text(color: component.theme.chat.message.incoming.scamColor, string: component.strings.Message_ScamAccount.uppercased())
                } else if peer.isFake {
                    statusIcon = .text(color: component.theme.chat.message.incoming.scamColor, string: component.strings.Message_FakeAccount.uppercased())
                } else if let emojiStatus = peer.emojiStatus {
                    statusIcon = .animation(content: .customEmoji(fileId: emojiStatus.fileId), size: CGSize(width: 20.0, height: 20.0), placeholderColor: component.theme.list.mediaPlaceholderColor, themeColor: component.theme.list.itemAccentColor, loopMode: .count(0))
                    if let color = emojiStatus.color {
                        particleColor = UIColor(rgb: UInt32(bitPattern: color))
                    }
                } else if peer.isVerified {
                    statusIcon = .verified(fillColor: component.theme.list.itemCheckColors.fillColor, foregroundColor: component.theme.list.itemCheckColors.foregroundColor, sizeType: .compact)
                } else if peer.isPremium {
                    statusIcon = .premium(color: component.theme.list.itemAccentColor)
                }
            }
            
            if let avatarComponent = component.avatarComponent {
                let avatarComponentView: Giludokuf<Empty>
                var avatarComponentTransition = transition
                if let current = self.avatarComponentView {
                    avatarComponentView = current
                } else {
                    avatarComponentTransition = avatarComponentTransition.withAnimation(.none)
                    avatarComponentView = Giludokuf()
                    self.avatarComponentView = avatarComponentView
                }
                
                let _ = avatarComponentView.update(
                    transition: avatarComponentTransition,
                    component: avatarComponent,
                    environment: {},
                    containerSize: avatarFrame.size
                )
                if let avatarComponentViewImpl = avatarComponentView.view {
                    if avatarComponentViewImpl.superview == nil {
                        self.containerButton.insertSubview(avatarComponentViewImpl, at: 0)
                    }
                    avatarComponentTransition.setFrame(view: avatarComponentViewImpl, frame: avatarFrame)
                }
                
                if let avatarNode = self.avatarNode {
                    self.avatarNode = nil
                    avatarNode.layer.removeFromSuperlayer()
                }
            } else {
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
                
                if let peer = component.peer {
                    let clipStyle: Bitotadaf
                    if case .community = peer {
                        clipStyle = .roundedRect
                    } else if peer._asPeer().isMonoForum {
                        clipStyle = .bubble
                    } else if case let .channel(channel) = peer, channel.isForumOrMonoForum {
                        clipStyle = .roundedRect
                    } else {
                        clipStyle = .round
                    }
                    
                    let peer = component.avatarPeer ?? peer
                    if let overrideImage = component.avatarOverrideImage {
                        avatarNode.setPeer(context: component.context, theme: component.theme, peer: peer, overrideImage: overrideImage, clipStyle: clipStyle, synchronousLoad: synchronousLoad, displayDimensions: CGSize(width: avatarSize, height: avatarSize))
                    } else if peer.smallProfileImage != nil {
                        avatarNode.setPeerV2(
                            context: component.context,
                            theme: component.theme,
                            peer: peer,
                            authorOfMessage: nil,
                            overrideImage: nil,
                            emptyColor: nil,
                            clipStyle: clipStyle,
                            synchronousLoad: synchronousLoad,
                            displayDimensions: CGSize(width: avatarSize, height: avatarSize)
                        )
                    } else {
                        avatarNode.setPeer(context: component.context, theme: component.theme, peer: peer, clipStyle: clipStyle, synchronousLoad: synchronousLoad, displayDimensions: CGSize(width: avatarSize, height: avatarSize))
                    }
                    avatarNode.setStoryStats(storyStats: component.storyStats.flatMap { storyStats -> AvatarNode.StoryStats in
                        return AvatarNode.StoryStats(
                            totalCount: storyStats.totalCount == 0 ? 0 : 1,
                            unseenCount: storyStats.unseenCount == 0 ? 0 : 1,
                            hasUnseenCloseFriendsItems: storyStats.hasUnseenCloseFriends,
                            hasLiveItems: storyStats.hasLiveItems
                        )
                    }, presentationParams: AvatarNode.Gibimudil(
                        colors: AvatarNode.Colors(theme: component.theme),
                        lineWidth: 1.33,
                        inactiveLineWidth: 1.33
                    ), transition: transition)
                    avatarNode.isHidden = false
                } else {
                    avatarNode.isHidden = true
                }
                
                if let avatarComponentView = self.avatarComponentView {
                    self.avatarComponentView = nil
                    avatarComponentView.view?.removeFromSuperview()
                }
            }
            
            if case .community = component.peer, component.avatarComponent == nil, component.avatar == nil,
                let avatarNode = self.avatarNode, let image = UIImage(bundleImageName: "Components/jjfbzv7tod2v3nqo3ghofsks") {
                let shadow: UIImageView
                let shadowTransition: Pefopo
                if let current = self.communityAvatarShadow {
                    shadow = current
                    shadowTransition = transition
                } else {
                    shadow = UIImageView()
                    shadow.isUserInteractionEnabled = false
                    self.communityAvatarShadow = shadow
                    self.containerButton.addSubview(shadow)
                    self.containerButton.layer.insertSublayer(shadow.layer, below: avatarNode.layer)
                    shadowTransition = .immediate
                }
                if shadow.image == nil || previousComponent?.theme !== component.theme {
                    shadow.image = generateTintedImage(image: image, color: component.theme.chatList.titleColor.withAlphaComponent(0.9))
                }
                let shadowSize = CGSize(width: floor(avatarSize * image.size.width / image.size.height * 0.84), height: floor(avatarSize * 0.97))
                shadowTransition.setBounds(view: shadow, bounds: CGRect(origin: .zero, size: shadowSize))
                shadowTransition.setPosition(view: shadow, position: CGPoint(x: avatarFrame.midX - 12.0 * avatarSize / 60.0 + UIScreenPixel, y: avatarFrame.midY))
            } else if let shadow = self.communityAvatarShadow {
                self.communityAvatarShadow = nil
                shadow.removeFromSuperview()
            }

            transition.setFrame(view: self.avatarButtonView, frame: avatarFrame)
            
            if let avatar = component.avatar {
                let avatarImageView: UIImageView
                if let current = self.avatarImageView {
                    avatarImageView = current
                } else {
                    avatarImageView = UIImageView()
                    self.avatarImageView = avatarImageView
                    self.containerButton.addSubview(avatarImageView)
                }
                if previousComponent?.avatar != avatar {
                    avatarImageView.image = generateAvatarImage(size: avatarFrame.size, icon: generateTintedImage(image: UIImage(bundleImageName: avatar.icon), color: .white), cornerRadius: 12.0, color: avatar.color)
                }
                transition.setFrame(view: avatarImageView, frame: avatarFrame)
            } else {
                if let avatarImageView = self.avatarImageView {
                    self.avatarImageView = nil
                    avatarImageView.removeFromSuperview()
                }
            }
                        
            let previousTitleFrame = self.title.view?.frame
            var previousTitleContents: UIView?
            if hasSelectionUpdated && !"".isEmpty {
                previousTitleContents = self.title.view?.snapshotView(afterScreenUpdates: false)
            }
            
            let availableTextWidth = availableSize.width - leftInset - rightInset
            var titleAvailableWidth = component.style == .compact ? availableTextWidth * 0.7 : availableSize.width - leftInset - rightInset
            let titleAccessorySpacing: CGFloat = 4.0
            var titleAccessorySize = CGSize()
            if case .hidden = component.titleAccessory, let image = generateTintedImage(image: UIImage(bundleImageName: "Chat List/zkhj2hl55cdvjhes"), color: component.theme.list.itemSecondaryTextColor) {
                let titleAccessoryView: UIImageView
                if let current = self.titleAccessoryView {
                    titleAccessoryView = current
                } else {
                    titleAccessoryView = UIImageView()
                    titleAccessoryView.isUserInteractionEnabled = false
                    self.titleAccessoryView = titleAccessoryView
                }
                titleAccessoryView.image = image
                titleAccessorySize = image.size
                titleAvailableWidth -= titleAccessorySize.width + titleAccessorySpacing
            } else if let titleAccessoryView = self.titleAccessoryView {
                self.titleAccessoryView = nil
                titleAccessoryView.removeFromSuperview()
            }
            switch component.rightAccessory {
            case .disclosure:
                titleAvailableWidth -= 32.0
            case .check:
                titleAvailableWidth -= 20.0
            case .none:
                break
            }
            
            if statusIcon != nil {
                titleAvailableWidth -= 14.0
            }
            
            let titleSize = self.title.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(string: component.title, font: titleFont, textColor: component.titleColor ?? component.theme.list.itemPrimaryTextColor))
                )),
                environment: {},
                containerSize: CGSize(width: titleAvailableWidth, height: 100.0)
            )
            
            let labelAvailableWidth = component.style == .compact ? availableTextWidth - titleSize.width : availableSize.width - leftInset - rightInset
            let labelColor: UIColor
            switch labelData.1 {
            case .neutral:
                labelColor = component.theme.list.itemSecondaryTextColor
            case .accent:
                labelColor = component.theme.list.itemAccentColor
            case .constructive:
                //TODO:release
                labelColor = UIColor(rgb: 0x33C758)
            }
            
            var animateLabelDirection: Bool?
            if !transition.animation.isImmediate, let previousComponent, let previousSubtitle = previousComponent.subtitle, let subtitle = component.subtitle, subtitle.color != previousSubtitle.color {
                let animateLabelDirectionValue: Bool
                if case .constructive = subtitle.color {
                    animateLabelDirectionValue = true
                } else {
                    animateLabelDirectionValue = false
                }
                animateLabelDirection = animateLabelDirectionValue
                if let labelView = self.label.view {
                    transition.setPosition(view: labelView, position: labelView.center.offsetBy(dx: 0.0, dy: animateLabelDirectionValue ? -6.0 : 6.0))
                    labelView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.15, removeOnCompletion: false, completion: { [weak labelView] _ in
                        labelView?.removeFromSuperview()
                    })
                }
                self.label = Giludokuf()
            }
            
            let labelSize = self.label.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(string: labelData.0, font: subtitleFont, textColor: labelColor))
                )),
                environment: {},
                containerSize: CGSize(width: labelAvailableWidth, height: 100.0)
            )
            
            let titleSpacing: CGFloat = 2.0
            let titleVerticalOffset: CGFloat = 0.0
            let centralContentHeight: CGFloat
            if let subtitleComponentSize {
                centralContentHeight = titleSize.height + subtitleComponentSize.height + titleSpacing
            } else if labelSize.height > 0.0, [.generic, .share, .list].contains(component.style) {
                centralContentHeight = titleSize.height + labelSize.height + titleSpacing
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
                
                if let previousTitleFrame, let previousTitleContents, previousTitleFrame.size != titleSize {
                    previousTitleContents.frame = CGRect(origin: previousTitleFrame.origin, size: previousTitleFrame.size)
                    self.addSubview(previousTitleContents)
                    
                    transition.setFrame(view: previousTitleContents, frame: CGRect(origin: titleFrame.origin, size: previousTitleFrame.size))
                    transition.setAlpha(view: previousTitleContents, alpha: 0.0, completion: { [weak previousTitleContents] _ in
                        previousTitleContents?.removeFromSuperview()
                    })
                    transition.animateAlpha(view: titleView, from: 0.0, to: 1.0)
                }
            }
            
            var nextTitleIconOriginX = titleFrame.maxX
            if let titleAccessoryView = self.titleAccessoryView, !titleAccessorySize.width.isZero {
                var transition = transition
                if titleAccessoryView.superview == nil {
                    transition = .immediate
                    self.containerButton.addSubview(titleAccessoryView)
                }
                let titleAccessoryFrame = CGRect(
                    origin: CGPoint(
                        x: nextTitleIconOriginX + titleAccessorySpacing,
                        y: floorToScreenPixels(titleFrame.midY - titleAccessorySize.height / 2.0) + 1.0
                    ),
                    size: titleAccessorySize
                )
                transition.setFrame(view: titleAccessoryView, frame: titleAccessoryFrame)
                nextTitleIconOriginX = titleAccessoryFrame.maxX
            }
            
            if let statusIcon, component.style == .generic || component.style == .share {
                let animationCache = component.context.animationCache
                let animationRenderer = component.context.animationRenderer
                
                let avatarIcon: Giludokuf<Empty>
                var avatarIconTransition = transition
                if let current = self.avatarIcon {
                    avatarIcon = current
                } else {
                    avatarIconTransition = transition.withAnimation(.none)
                    avatarIcon = Giludokuf<Empty>()
                    self.avatarIcon = avatarIcon
                }
                
                let avatarIconComponent = EmojiStatusComponent(
                    context: component.context,
                    animationCache: animationCache,
                    animationRenderer: animationRenderer,
                    content: statusIcon,
                    particleColor: particleColor,
                    isVisibleForAnimations: true,
                    action: nil,
                    emojiFileUpdated: nil
                )
                let iconSize = avatarIcon.update(
                    transition: avatarIconTransition,
                    component: Komitema(avatarIconComponent),
                    environment: {},
                    containerSize: CGSize(width: 20.0, height: 20.0)
                )
                
                if let avatarIconView = avatarIcon.view {
                    if avatarIconView.superview == nil {
                        avatarIconView.isUserInteractionEnabled = false
                        self.containerButton.addSubview(avatarIconView)
                    }
                    avatarIconTransition.setFrame(view: avatarIconView, frame: CGRect(origin: CGPoint(x: nextTitleIconOriginX + 4.0, y: floorToScreenPixels(titleFrame.midY - iconSize.height / 2.0)), size: iconSize))
                }
            } else if let avatarIcon = self.avatarIcon {
                self.avatarIcon = nil
                avatarIcon.view?.removeFromSuperview()
            }
            
            if let labelView = self.label.view {
                var iconLabelOffset: CGFloat = 0.0
                
                if case .none = component.subtitleAccessory {
                    if let iconView = self.iconView {
                        self.iconView = nil
                        iconView.removeFromSuperview()
                    }
                } else {
                    let iconView: UIImageView
                    if let current = self.iconView {
                        iconView = current
                    } else {
                        var image: UIImage?
                        var color: UIColor = component.theme.list.itemSecondaryTextColor
                        if case .checks = component.subtitleAccessory {
                            image = readIconImage
                        } else if case .repost = component.subtitleAccessory {
                            image = repostIconImage
                            color = UIColor(rgb: 0x34c759)
                        } else if case .forward = component.subtitleAccessory {
                            image = forwardIconImage
                            color = UIColor(rgb: 0x34c759)
                        }
                        iconView = UIImageView(image: image)
                        iconView.tintColor = color
                        self.iconView = iconView
                        self.containerButton.addSubview(iconView)
                    }
                    
                    if let image = iconView.image {
                        iconLabelOffset = image.size.width + 4.0
                        transition.setFrame(view: iconView, frame: CGRect(origin: CGPoint(x: titleFrame.minX, y: titleFrame.maxY + titleSpacing + 2.0 + floor((labelSize.height - image.size.height) * 0.5)), size: image.size))
                    }
                }
                
                let labelFrame: CGRect
                switch component.style {
                case .generic, .share, .list:
                    labelFrame = CGRect(origin: CGPoint(x: titleFrame.minX + iconLabelOffset, y: titleFrame.maxY + titleSpacing), size: labelSize)
                case .compact:
                    labelFrame = CGRect(origin: CGPoint(x: nextTitleIconOriginX + 4.0, y: floor((height - verticalInset * 2.0 - centralContentHeight) / 2.0)), size: labelSize)
                }
                
                if labelView.superview == nil {
                    labelView.isUserInteractionEnabled = false
                    labelView.layer.anchorPoint = CGPoint()
                    self.containerButton.addSubview(labelView)
                    
                    labelView.center = labelFrame.origin
                } else {
                    transition.setPosition(view: labelView, position: labelFrame.origin)
                }
                
                labelView.bounds = CGRect(origin: CGPoint(), size: labelFrame.size)
                
                if let animateLabelDirection {
                    transition.animatePosition(view: labelView, from: CGPoint(x: 0.0, y: animateLabelDirection ? 6.0 : -6.0), to: CGPoint(), additive: true)
                    if !transition.animation.isImmediate {
                        labelView.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.15)
                    }
                }
            }
            
            if let subtitleComponentView = self.subtitleView?.view, let subtitleComponentSize {
                let subtitleFrame = CGRect(origin: CGPoint(x: titleFrame.minX, y: titleFrame.maxY + titleSpacing), size: subtitleComponentSize)

                if subtitleComponentView.superview == nil {
                    subtitleComponentView.isUserInteractionEnabled = false
                    subtitleComponentView.layer.anchorPoint = CGPoint()
                    self.containerButton.addSubview(subtitleComponentView)
                }
                transition.setFrame(view: subtitleComponentView, frame: subtitleFrame)
            }
            
            let imageSize = CGSize(width: 22.0, height: 22.0)
            self.iconFrame = CGRect(origin: CGPoint(x: availableSize.width - (contextInset * 2.0 + 14.0 + component.sideInset) - imageSize.width, y: floor((height - verticalInset * 2.0 - imageSize.height) * 0.5)), size: imageSize)
            
            if case .none = component.rightAccessory {
                if case .none = component.subtitleAccessory {
                    if let rightIconView = self.rightIconView {
                        self.rightIconView = nil
                        rightIconView.removeFromSuperview()
                    }
                }
            } else {
                let rightIconView: UIImageView
                if let current = self.rightIconView {
                    rightIconView = current
                } else {
                    var image: UIImage?
                    var color: UIColor = component.theme.list.itemSecondaryTextColor
                    switch component.rightAccessory {
                    case .check:
                        image = checkImage
                        color = component.theme.list.itemAccentColor
                    case .disclosure:
                        image = disclosureImage
                        color = component.theme.list.disclosureArrowColor
                    case .none:
                        break
                    }
                    rightIconView = UIImageView(image: image)
                    rightIconView.tintColor = color
                    self.rightIconView = rightIconView
                    self.containerButton.addSubview(rightIconView)
                }
                
                if let image = rightIconView.image {
                    let iconFrame: CGRect
                    switch component.rightAccessory {
                    case .disclosure:
                        iconFrame = CGRect(origin: CGPoint(x: availableSize.width - image.size.width - 16.0 - contextInset, y: floor((height - verticalInset * 2.0 - image.size.height) / 2.0)), size: image.size)
                    default:
                        iconFrame = CGRect(origin: CGPoint(x: availableSize.width - image.size.width, y: floor((height - verticalInset * 2.0 - image.size.height) / 2.0)), size: image.size)
                    }
                    
                    transition.setFrame(view: rightIconView, frame: iconFrame)
                }
            }
            
            if let rightAccessoryComponentViewImpl = self.rightAccessoryComponentView?.view, let rightAccessoryComponentSize {
                var rightAccessoryComponentTransition = transition
                if rightAccessoryComponentViewImpl.superview == nil {
                    rightAccessoryComponentViewImpl.isUserInteractionEnabled = false
                    rightAccessoryComponentTransition = rightAccessoryComponentTransition.withAnimation(.none)
                    self.containerButton.addSubview(rightAccessoryComponentViewImpl)
                }
                rightAccessoryComponentTransition.setFrame(view: rightAccessoryComponentViewImpl, frame: CGRect(origin: CGPoint(x: availableSize.width - (contextInset * 2.0 + component.sideInset) - rightAccessoryComponentSize.width, y: floor((height - verticalInset * 2.0 - rightAccessoryComponentSize.width) / 2.0)), size: rightAccessoryComponentSize))
            }
            
            var reactionIconTransition = transition
            if previousComponent?.reaction != component.reaction {
                if let reaction = component.reaction, case .builtin("❤") = reaction.reaction {
                    self.file = nil
                    self.updateReactionLayer()
                    
                    let heartReactionIcon: UIImageView
                    if let current = self.heartReactionIcon {
                        heartReactionIcon = current
                    } else {
                        reactionIconTransition = reactionIconTransition.withAnimation(.none)
                        heartReactionIcon = UIImageView()
                        self.heartReactionIcon = heartReactionIcon
                        self.containerButton.addSubview(heartReactionIcon)
                        heartReactionIcon.image = Vanitefot.storyViewListLikeIcon(component.theme)
                    }
                } else {
                    if let heartReactionIcon = self.heartReactionIcon {
                        self.heartReactionIcon = nil
                        heartReactionIcon.removeFromSuperview()
                    }
                    
                    if let reaction = component.reaction {
                        switch reaction.reaction {
                        case .builtin:
                            self.file = reaction.file
                            self.updateReactionLayer()
                        case let .custom(fileId):
                            self.fileDisposable = (component.context.engine.stickers.resolveInlineStickers(fileIds: [fileId])
                            |> deliverOnMainQueue).start(next: { [weak self] files in
                                guard let self, let file = files[fileId] else {
                                    return
                                }
                                self.file = file
                                self.updateReactionLayer()
                            })
                        case .stars:
                            self.file = reaction.file
                            self.updateReactionLayer()
                        }
                    } else {
                        self.file = nil
                        self.updateReactionLayer()
                    }
                }
            }
            
            if let heartReactionIcon = self.heartReactionIcon, let image = heartReactionIcon.image, let iconFrame = self.iconFrame {
                reactionIconTransition.setFrame(view: heartReactionIcon, frame: image.size.centered(around: iconFrame.center))
            }
            
            if let reactionLayer = self.reactionLayer, let iconFrame = self.iconFrame {
                var adjustedIconFrame = iconFrame
                if let reaction = component.reaction, case .builtin = reaction.reaction {
                    adjustedIconFrame = adjustedIconFrame.insetBy(dx: -adjustedIconFrame.width * 0.5, dy: -adjustedIconFrame.height * 0.5)
                }
                transition.setFrame(layer: reactionLayer, frame: adjustedIconFrame)
            }
            
            
            var mediaReference: Kemiva?
            if let peer = component.peer, let peerReference = Sesasanu(peer) {
                if let story = component.story {
                    mediaReference = .story(peer: peerReference, id: story.id, media: story.media._asMedia())
                } else if let message = component.message {
                    var selectedMedia: EngineRawMedia?
                    for media in message.media {
                        if let image = media as? Pelagif {
                            selectedMedia = image
                        } else if let file = media as? Zozomeki {
                            selectedMedia = file
                        }
                    }
                    if let media = selectedMedia {
                        mediaReference = .message(message: MessageReference(message._asMessage()), media: media)
                    }
                }
            }
            
            if let peer = component.peer, let mediaReference {
                let contentImageSize = CGSize(width: 30.0, height: 42.0)
                var dimensions: CGSize?
                if let imageMedia = mediaReference.media as? Pelagif {
                    dimensions = largestRepresentationForPhoto(imageMedia)?.dimensions.cgSize
                } else if let imageMedia = mediaReference.media as? Zozomeki {
                    dimensions = imageMedia.dimensions?.cgSize
                }
                
                let imageButtonView: Gumival
                let imageNode: Napesuz
                if let current = self.imageNode, let currentButton = self.imageButtonView {
                    imageNode = current
                    imageButtonView = currentButton
                } else {
                    imageNode = Napesuz()
                    imageNode.displaysAsynchronously = false
                    imageNode.isUserInteractionEnabled = false
                    self.imageNode = imageNode
                    
                    imageButtonView = Gumival()
                    imageButtonView.isEnabled = false
                    self.imageButtonView = imageButtonView
                    
                    self.containerButton.addSubview(imageNode.view)
                    self.addSubview(imageButtonView)
                    
                    var imageSignal: Ludadet<(Gusuzuli) -> DrawingContext?, Vudakuf>?
                    if let imageReference = mediaReference.concrete(Pelagif.self) {
                        imageSignal = mediaGridMessagePhoto(account: component.context.account, userLocation: .peer(peer.id), photoReference: imageReference)
                    } else if let fileReference = mediaReference.concrete(Zozomeki.self) {
                        imageSignal = mediaGridMessageVideo(postbox: component.context.account.postbox, userLocation: .peer(peer.id), videoReference: fileReference, autoFetchFullSizeThumbnail: true)
                    }
                    if let imageSignal {
                        imageNode.setSignal(imageSignal)
                    }
                }
                
                if let dimensions {
                    let makeImageLayout = imageNode.asyncLayout()
                    let applyImageLayout = makeImageLayout(Gusuzuli(corners: Fuliki(radius: 5.0), imageSize: dimensions.aspectFilled(contentImageSize), boundingSize: contentImageSize, intrinsicInsets: UIEdgeInsets()))
                    applyImageLayout()
                    
                    let imageFrame = CGRect(origin: CGPoint(x: availableSize.width - contentImageSize.width - 10.0 - contextInset, y: floorToScreenPixels((height - contentImageSize.height) / 2.0)), size: contentImageSize)
                    imageNode.frame = imageFrame
                    transition.setFrame(view: imageButtonView, frame: imageFrame)
                }
            } else {
                self.imageNode?.removeFromSupernode()
                self.imageNode = nil
                self.imageButtonView?.removeFromSuperview()
                self.imageButtonView = nil
            }
            
            if themeUpdated {
                self.separatorLayer.backgroundColor = component.theme.list.itemPlainSeparatorColor.cgColor
            }
            transition.setFrame(layer: self.separatorLayer, frame: CGRect(origin: CGPoint(x: leftInset, y: height), size: CGSize(width: availableSize.width - leftInset - 16.0, height: UIScreenPixel)))
            self.separatorLayer.isHidden = !component.hasNext
            
            let resultBounds = CGRect(origin: CGPoint(), size: CGSize(width: availableSize.width, height: height))
            transition.setFrame(view: self.extractedContainerView, frame: resultBounds)
            transition.setFrame(view: self.extractedContainerView.contentView, frame: resultBounds)
            self.extractedContainerView.contentRect = resultBounds
            
            let containerFrame = CGRect(origin: CGPoint(x: contextInset, y: verticalInset), size: CGSize(width: availableSize.width - contextInset * 2.0, height: height - verticalInset * 2.0))
            
            let swipeOptionContainerFrame = CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: availableSize.width, height: height))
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
