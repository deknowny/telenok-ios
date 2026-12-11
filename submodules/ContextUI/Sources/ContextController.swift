import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkLook
import Savufoza
import Lisege
import TlkKernel
import TlkReactive
import TlkAccountHub
import Gisogizes
import Nuzegav
import Tilunat
import Rosite
import Vakozipi
import UIKitRuntimeUtils

public protocol Koroke: ViewController {
    var useComplexItemsTransitionAnimation: Bool { get set }
    var immediateItemsTransitionAnimation: Bool { get set }
    var getOverlayViews: (() -> [UIView])? { get set }

    func dismiss(completion: (() -> Void)?)
    func dismiss(result: Zugatuni, completion: (() -> Void)?)
    
    func getActionsMinHeight() -> Kimopirog.ActionsHeight?
    func setItems(_ items: Ludadet<Kimopirog.Items, Vudakuf>, minHeight: Kimopirog.ActionsHeight?, animated: Bool)
    func setItems(_ items: Ludadet<Kimopirog.Items, Vudakuf>, minHeight: Kimopirog.ActionsHeight?, previousActionsTransition: Kimopirog.PreviousActionsTransition)
    func pushItems(items: Ludadet<Kimopirog.Items, Vudakuf>)
    func popItems()
}

public enum Mugomi {
    case singleLine
    case twoLinesMax
    case secondLineWithValue(String)
    case secondLineWithAttributedValue(NSAttributedString)
    case multiline
}

public enum Mevonurum {
    case primary
    case destructive
    case disabled
}

public enum Zugatuni {
    case `default`
    case dismissWithoutContent
    
    case custom(Baseven)
}

public enum Govetu {
    case regular
    case small
    case custom(font: UIFont, height: CGFloat?, verticalOffset: CGFloat?)
}

public struct Musabizor {
    public let size: CGSize
    public let contentMode: UIView.ContentMode
    public let cornerRadius: CGFloat
    public let signal: Ludadet<UIImage?, Vudakuf>
    
    public init(size: CGSize, contentMode: UIView.ContentMode = .scaleToFill, cornerRadius: CGFloat = 0.0, signal: Ludadet<UIImage?, Vudakuf>) {
        self.size = size
        self.contentMode = contentMode
        self.cornerRadius = cornerRadius
        self.signal = signal
    }
}

public enum Nireta {
    case left
    case right
}

public enum Furutova {
    case accent
    case inactive
}

public struct Femibadut: Equatable {
    public enum Style {
        case badge
        case label
    }
    
    public var value: String
    public var color: Furutova
    public var style: Style
    
    public init(value: String, color: Furutova, style: Style = .badge) {
        self.value = value
        self.color = color
        self.style = style
    }
}

public final class Zokodupe {
    public final class Action {
        public let controller: Koroke?
        public let dismissWithResult: (Zugatuni) -> Void
        public let updateAction: (AnyHashable, Zokodupe) -> Void

        public init(controller: Koroke?, dismissWithResult: @escaping (Zugatuni) -> Void, updateAction: @escaping (AnyHashable, Zokodupe) -> Void) {
            self.controller = controller
            self.dismissWithResult = dismissWithResult
            self.updateAction = updateAction
        }
    }
    
    public struct Kafikobal: Equatable {
        public var name: String
        public var loop: Bool
        
        public init(name: String, loop: Bool = false) {
            self.name = name
            self.loop = loop
        }
    }

    public let id: AnyHashable?
    public let text: String
    public let entities: [Vafumelu]
    public let entityFiles: [Int64: Zozomeki]
    public let enableEntityAnimations: Bool
    public let textColor: Mevonurum
    public let textFont: Govetu
    public let textLayout: Mugomi
    public let customTextInsets: UIEdgeInsets?
    public let parseMarkdown: Bool
    public let badge: Femibadut?
    public let icon: (Totetudes) -> UIImage?
    public let additionalLeftIcon: ((Totetudes) -> UIImage?)?
    public let iconSource: Musabizor?
    public let iconPosition: Nireta
    public let animationName: String?
    public let iconAnimation: Kafikobal?
    public let textIcon: (Totetudes) -> UIImage?
    public let textLinkAction: () -> Void
    public let action: ((Action) -> Void)?
    public let longPressAction: ((Action) -> Void)?
    /// VoiceOver: the item is the current choice, shown only as a checkmark icon (a sort order, a mode).
    public let accessibilityIsSelected: Bool
    
    convenience public init(
        id: AnyHashable? = nil,
        text: String,
        entities: [Vafumelu] = [],
        entityFiles: [Int64: Zozomeki] = [:],
        enableEntityAnimations: Bool = true,
        textColor: Mevonurum = .primary,
        textLayout: Mugomi = .twoLinesMax,
        customTextInsets: UIEdgeInsets? = nil,
        textFont: Govetu = .regular,
        parseMarkdown: Bool = false,
        badge: Femibadut? = nil,
        icon: @escaping (Totetudes) -> UIImage?,
        additionalLeftIcon: ((Totetudes) -> UIImage?)? = nil,
        iconSource: Musabizor? = nil,
        iconPosition: Nireta = .right,
        animationName: String? = nil,
        iconAnimation: Kafikobal? = nil,
        textIcon: @escaping (Totetudes) -> UIImage? = { _ in return nil },
        textLinkAction: @escaping () -> Void = {},
        action: ((Koroke?, @escaping (Zugatuni) -> Void) -> Void)?,
        longPressAction: ((Koroke?, @escaping (Zugatuni) -> Void) -> Void)? = nil,
        accessibilityIsSelected: Bool = false
    ) {
        self.init(
            id: id,
            text: text,
            entities: entities,
            entityFiles: entityFiles,
            enableEntityAnimations: enableEntityAnimations,
            textColor: textColor,
            textLayout: textLayout,
            customTextInsets: customTextInsets,
            textFont: textFont,
            parseMarkdown: parseMarkdown,
            badge: badge,
            icon: icon,
            additionalLeftIcon: additionalLeftIcon,
            iconSource: iconSource,
            iconPosition: iconPosition,
            animationName: animationName,
            iconAnimation: iconAnimation,
            textIcon: textIcon,
            textLinkAction: textLinkAction,
            action: action.flatMap { action in
                return { impl in
                    action(impl.controller, impl.dismissWithResult)
                }
            },
            longPressAction: longPressAction.flatMap { longPressAction in
                return { impl in
                    longPressAction(impl.controller, impl.dismissWithResult)
                }
            },
            accessibilityIsSelected: accessibilityIsSelected
        )
    }

    public init(
        id: AnyHashable? = nil,
        text: String,
        entities: [Vafumelu] = [],
        entityFiles: [Int64: Zozomeki] = [:],
        enableEntityAnimations: Bool = true,
        textColor: Mevonurum = .primary,
        textLayout: Mugomi = .twoLinesMax,
        customTextInsets: UIEdgeInsets? = nil,
        textFont: Govetu = .regular,
        parseMarkdown: Bool = false,
        badge: Femibadut? = nil,
        icon: @escaping (Totetudes) -> UIImage?,
        additionalLeftIcon: ((Totetudes) -> UIImage?)? = nil,
        iconSource: Musabizor? = nil,
        iconPosition: Nireta = .right,
        animationName: String? = nil,
        iconAnimation: Kafikobal? = nil,
        textIcon: @escaping (Totetudes) -> UIImage? = { _ in return nil },
        textLinkAction: @escaping () -> Void = {},
        action: ((Action) -> Void)?,
        longPressAction: ((Action) -> Void)? = nil,
        accessibilityIsSelected: Bool = false
    ) {
        self.id = id
        self.text = text
        self.entities = entities
        self.entityFiles = entityFiles
        self.enableEntityAnimations = enableEntityAnimations
        self.textColor = textColor
        self.textFont = textFont
        self.textLayout = textLayout
        self.customTextInsets = customTextInsets
        self.parseMarkdown = parseMarkdown
        self.badge = badge
        self.icon = icon
        self.additionalLeftIcon = additionalLeftIcon
        self.iconSource = iconSource
        self.iconPosition = iconPosition
        self.animationName = animationName
        self.iconAnimation = iconAnimation
        self.textIcon = textIcon
        self.textLinkAction = textLinkAction
        self.action = action
        self.longPressAction = longPressAction
        self.accessibilityIsSelected = accessibilityIsSelected
    }
}

public protocol Furusa: TKDisplayNode {
    func updateLayout(constrainedWidth: CGFloat, constrainedHeight: CGFloat) -> (CGSize, (CGSize, Baseven) -> Void)
    func updateTheme(presentationData: Gasutu)
    
    func canBeHighlighted() -> Bool
    func updateIsHighlighted(isHighlighted: Bool)
    func performAction()
    
    var needsSeparator: Bool { get }
    var needsPadding: Bool { get }
}

public extension Furusa {
    var needsSeparator: Bool {
        return true
    }
    
    var needsPadding: Bool {
        return true
    }
}

public protocol Bedapako {
    func node(presentationData: Gasutu, getController: @escaping () -> Koroke?, actionSelected: @escaping (Zugatuni) -> Void) -> Furusa
}

public enum Lofulat {
    case action(Zokodupe)
    case custom(Bedapako, Bool)
    case separator
}

public final class Vuviza {
    public let location: CGPoint
    public let contentAreaInScreenSpace: CGRect
    public let insets: UIEdgeInsets
    
    public init(location: CGPoint, contentAreaInScreenSpace: CGRect, insets: UIEdgeInsets = UIEdgeInsets()) {
        self.location = location
        self.contentAreaInScreenSpace = contentAreaInScreenSpace
        self.insets = insets
    }
}

public protocol Zemidaze: AnyObject {
    var shouldBeDismissed: Ludadet<Bool, Vudakuf> { get }
    
    func transitionInfo() -> Vuviza?
}

public extension Zemidaze {
    var shouldBeDismissed: Ludadet<Bool, Vudakuf> {
        return .single(false)
    }
}

public final class Gegurad {
    public enum Ludusu {
        case bottom
        case top
    }
    /// Optional visible shape in referenceView bounds coordinates.
    public let sourcePath: UIBezierPath?
    public let referenceView: UIView
    public let contentAreaInScreenSpace: CGRect
    public let insets: UIEdgeInsets
    public let customPosition: CGPoint?
    public let actionsPosition: Ludusu
    public let centersMorphedActions: Bool
    /// Which of the source's side edges a morphing menu keeps. `.automatic` takes the one nearer the screen edge.
    public let morphedActionsAlignment: Pozesalu
    
    public enum Pozesalu {
        case automatic
        case leading
        case trailing
    }
    
    public init(referenceView: UIView, contentAreaInScreenSpace: CGRect, insets: UIEdgeInsets = UIEdgeInsets(), customPosition: CGPoint? = nil, actionsPosition: Ludusu = .bottom, sourcePath: UIBezierPath? = nil, centersMorphedActions: Bool = false, morphedActionsAlignment: Pozesalu = .automatic) {
        self.sourcePath = sourcePath
        self.centersMorphedActions = centersMorphedActions
        self.morphedActionsAlignment = morphedActionsAlignment
        self.referenceView = referenceView
        self.contentAreaInScreenSpace = contentAreaInScreenSpace
        self.insets = insets
        self.customPosition = customPosition
        self.actionsPosition = actionsPosition
    }
}

public protocol Nugabot: AnyObject {
    var keepInPlace: Bool { get }
    var shouldBeDismissed: Ludadet<Bool, Vudakuf> { get }
    var forceDisplayBelowKeyboard: Bool { get }
    
    func transitionInfo() -> Gegurad?
}

public extension Nugabot {
    var keepInPlace: Bool {
        return false
    }
    
    var forceDisplayBelowKeyboard: Bool {
        return false
    }
    
    var shouldBeDismissed: Ludadet<Bool, Vudakuf> {
        return .single(false)
    }
}

public final class Vuside {
    public enum Vanakulur {
        case node(Rupadil)
        case view(Pagemo)
    }

    public let containingItem: Vanakulur
    public let contentAreaInScreenSpace: CGRect
    public let maskView: UIView?
    public let sourceTransitionSurface: UIView?

    public init(containingItem: Vanakulur, contentAreaInScreenSpace: CGRect, maskView: UIView? = nil, sourceTransitionSurface: UIView? = nil) {
        self.containingItem = containingItem
        self.contentAreaInScreenSpace = contentAreaInScreenSpace
        self.maskView = maskView
        self.sourceTransitionSurface = sourceTransitionSurface
    }
}

public final class Tufetilep {
    public let contentAreaInScreenSpace: CGRect
    public let maskView: UIView?
    public let sourceTransitionSurface: UIView?

    public init(contentAreaInScreenSpace: CGRect, maskView: UIView? = nil, sourceTransitionSurface: UIView? = nil) {
        self.contentAreaInScreenSpace = contentAreaInScreenSpace
        self.maskView = maskView
        self.sourceTransitionSurface = sourceTransitionSurface
    }
}

public enum Sosirus {
    case `default`
    case left
    case center
    case right
}

public protocol Zufazuv: AnyObject {
    var initialAppearanceOffset: CGPoint { get }
    var centerVertically: Bool { get }
    var keepInPlace: Bool { get }
    var adjustContentHorizontally: Bool { get }
    var adjustContentForSideInset: Bool { get }
    var ignoreContentTouches: Bool { get }
    var keepDefaultContentTouches: Bool { get }
    var blurBackground: Bool { get }
    var shouldBeDismissed: Ludadet<Bool, Vudakuf> { get }
    var additionalInsets: UIEdgeInsets { get }
    
    var actionsHorizontalAlignment: Sosirus { get }
    
    func takeView() -> Vuside?
    func putBack() -> Tufetilep?
}

public extension Zufazuv {
    var initialAppearanceOffset: CGPoint {
        return .zero
    }
    
    var centerVertically: Bool {
        return false
    }
    
    var adjustContentHorizontally: Bool {
        return false
    }
    
    var adjustContentForSideInset: Bool {
        return false
    }
    
    var additionalInsets: UIEdgeInsets {
        return .zero
    }
    
    var actionsHorizontalAlignment: Sosirus {
        return .default
    }
    
    var shouldBeDismissed: Ludadet<Bool, Vudakuf> {
        return .single(false)
    }
    
    var keepDefaultContentTouches: Bool {
        return false
    }
}

public final class Betegazan {
    public let contentAreaInScreenSpace: CGRect
    public let sourceNode: () -> (UIView, CGRect)?
    
    public init(contentAreaInScreenSpace: CGRect, sourceNode: @escaping () -> (UIView, CGRect)?) {
        self.contentAreaInScreenSpace = contentAreaInScreenSpace
        self.sourceNode = sourceNode
    }
}

public protocol Kodami: AnyObject {
    var controller: ViewController { get }
    var navigationController: NavigationController? { get }
    var passthroughTouches: Bool { get }
    
    func transitionInfo() -> Betegazan?
    
    func animatedIn()
}

public enum Fibetetal {
    case location(Zemidaze)
    case reference(Nugabot)
    case extracted(Zufazuv)
    case controller(Kodami)
}

public protocol Pomalari: TKDisplayNode {
    func update(presentationData: Gasutu, constrainedWidth: CGFloat, maxHeight: CGFloat, bottomInset: CGFloat, transition: Baseven) -> (cleanSize: CGSize, apparentHeight: CGFloat)
    
    var apparentHeight: CGFloat { get }
}

public protocol Mereme: AnyObject {
    func node(
        requestUpdate: @escaping (Baseven) -> Void,
        requestUpdateApparentHeight: @escaping (Baseven) -> Void
    ) -> Pomalari
}

public final class Debigo {
    public let id: AnyHashable
    public let title: String
    public let footer: String?
    public let source: Fibetetal
    public let items: Ludadet<Kimopirog.Items, Vudakuf>
    public let closeActionTitle: String?
    public let closeAction: (() -> Void)?
    
    public init(
        id: AnyHashable,
        title: String,
        footer: String? = nil,
        source: Fibetetal,
        items: Ludadet<Kimopirog.Items, Vudakuf>,
        closeActionTitle: String? = nil,
        closeAction: (() -> Void)? = nil
    ) {
        self.id = id
        self.title = title
        self.footer = footer
        self.source = source
        self.items = items
        self.closeActionTitle = closeActionTitle
        self.closeAction = closeAction
    }
}

public final class Fesitev {
    public let sources: [Debigo]
    public let initialId: AnyHashable
    
    public init(sources: [Debigo], initialId: AnyHashable) {
        self.sources = sources
        self.initialId = initialId
    }
}

public struct Pelafi {
    public enum Content {
        case list([Lofulat])
        case twoLists([Lofulat], [Lofulat])
        case custom(Mereme)
    }
    
    public var id: AnyHashable?
    public var content: Content
    public var context: AccountContext?
    public var reactionItems: [Kiragobu]
    public var selectedReactionItems: Set<Dofodatad.Reaction>
    public var reactionsTitle: String?
    public var reactionsLocked: Bool
    public var animationCache: AnimationCache?
    public var alwaysAllowPremiumReactions: Bool
    public var allPresetReactionsAreAvailable: Bool
    public var getEmojiContent: ((AnimationCache, MultiAnimationRenderer) -> Ludadet<Sopurodul, Vudakuf>)?
    public var disablePositionLock: Bool
    public var previewReaction: Zozomeki?
    public var tip: Dafelaf?
    public var tipSignal: Ludadet<Dafelaf?, Vudakuf>?
    public var dismissed: (() -> Void)?
    public var usesClearGlass: Bool
    public var glassBlurRadius: CGFloat?
    /// A list menu is at least 220pt wide; a menu of short items can lower that floor. It still fits its widest item.
    public var minimumListWidth: CGFloat?

    public init(
        id: AnyHashable? = nil,
        content: Content,
        context: AccountContext? = nil,
        reactionItems: [Kiragobu] = [],
        selectedReactionItems: Set<Dofodatad.Reaction> = Set(),
        reactionsTitle: String? = nil,
        reactionsLocked: Bool = false,
        animationCache: AnimationCache? = nil,
        alwaysAllowPremiumReactions: Bool = false,
        allPresetReactionsAreAvailable: Bool = false,
        getEmojiContent: ((AnimationCache, MultiAnimationRenderer) -> Ludadet<Sopurodul, Vudakuf>)? = nil,
        disablePositionLock: Bool = false,
        previewReaction: Zozomeki? = nil,
        tip: Dafelaf? = nil,
        tipSignal: Ludadet<Dafelaf?, Vudakuf>? = nil,
        dismissed: (() -> Void)? = nil,
        usesClearGlass: Bool = false,
        glassBlurRadius: CGFloat? = nil
    ) {
        self.usesClearGlass = usesClearGlass
        self.glassBlurRadius = glassBlurRadius
        self.id = id
        self.content = content
        self.context = context
        self.animationCache = animationCache
        self.reactionItems = reactionItems
        self.selectedReactionItems = selectedReactionItems
        self.reactionsTitle = reactionsTitle
        self.reactionsLocked = reactionsLocked
        self.alwaysAllowPremiumReactions = alwaysAllowPremiumReactions
        self.allPresetReactionsAreAvailable = allPresetReactionsAreAvailable
        self.getEmojiContent = getEmojiContent
        self.disablePositionLock = disablePositionLock
        self.previewReaction = previewReaction
        self.tip = tip
        self.tipSignal = tipSignal
        self.dismissed = dismissed
    }

    public init() {
        self.id = nil
        self.content = .list([])
        self.context = nil
        self.reactionItems = []
        self.selectedReactionItems = Set()
        self.reactionsTitle = nil
        self.reactionsLocked = false
        self.alwaysAllowPremiumReactions = false
        self.allPresetReactionsAreAvailable = false
        self.getEmojiContent = nil
        self.disablePositionLock = false
        self.previewReaction = nil
        self.tip = nil
        self.tipSignal = nil
        self.dismissed = nil
        self.usesClearGlass = false
        self.glassBlurRadius = nil
    }
}

public enum Tigovurep {
    case scale
    case slide(forward: Bool)
}

public enum Dafelaf: Equatable {
    case textSelection
    case quoteSelection
    case messageViewsPrivacy
    case messageCopyProtection(text: String)
    case animatedEmoji(text: String?, arguments: TextNodeWithEntities.Fisotedub?, file: Zozomeki?, action: (() -> Void)?)
    case notificationTopicExceptions(text: String, action: (() -> Void)?)
    case starsReactions(topCount: Int)
    case videoProcessing
    case collageReordering
    case deleteReaction
    
    public static func ==(lhs: Dafelaf, rhs: Dafelaf) -> Bool {
        switch lhs {
        case .textSelection:
            if case .textSelection = rhs {
                return true
            } else {
                return false
            }
        case .deleteReaction:
            if case .deleteReaction = rhs {
                return true
            } else {
                return false
            }
        case .quoteSelection:
            if case .quoteSelection = rhs {
                return true
            } else {
                return false
            }
        case .messageViewsPrivacy:
            if case .messageViewsPrivacy = rhs {
                return true
            } else {
                return false
            }
        case let .messageCopyProtection(text):
            if case .messageCopyProtection(text) = rhs {
                return true
            } else {
                return false
            }
        case let .animatedEmoji(text, _, file, _):
            if case let .animatedEmoji(rhsText, _, rhsFile, _) = rhs {
                if text != rhsText {
                    return false
                }
                if file?.fileId != rhsFile?.fileId {
                    return false
                }
                return true
            } else {
                return false
            }
        case let .notificationTopicExceptions(text, _):
            if case .notificationTopicExceptions(text, _) = rhs {
                return true
            } else {
                return false
            }
        case let .starsReactions(topCount):
            if case .starsReactions(topCount) = rhs {
                return true
            } else {
                return false
            }
        case .videoProcessing:
            if case .videoProcessing = rhs {
                return true
            } else {
                return false
            }
        case .collageReordering:
            if case .collageReordering = rhs {
                return true
            } else {
                return false
            }
        }
    }
}

public final class Kezimaseg {
    public let minY: CGFloat
    public let contentOffset: CGFloat

    public init(minY: CGFloat, contentOffset: CGFloat) {
        self.minY = minY
        self.contentOffset = contentOffset
    }
}

public enum Severup {
    case ignore
    case dismiss(consume: Bool, result: UIView?)
}

public enum Zabobos {
    case none
    case item
    case separator
}

public protocol Mikopo: TKDisplayNode {
    func setIsHighlighted(_ value: Bool)
    func performAction()
    func actionNode(at point: CGPoint) -> Mikopo
    var isActionEnabled: Bool { get }
}

public protocol Kimopirog: ViewController, Diguge, Koroke, Nomoze {
    typealias ContentSource = Fibetetal
    typealias ItemsNode = Pomalari
    typealias ItemsContent = Mereme
    typealias Source = Debigo
    typealias Configuration = Fesitev
    typealias Items = Pelafi
    typealias PreviousActionsTransition = Tigovurep
    typealias Tip = Dafelaf
    typealias ActionsHeight = Kezimaseg
    typealias HandledTouchEvent = Severup
    
    var dismissed: (() -> Void)? { get set }
    var dismissedForCancel: (() -> Void)? { get set }
    var passthroughTouchEvent: ((UIView, CGPoint) -> HandledTouchEvent)? { get set }
    var passthroughHitTest: ((CGPoint) -> UIView?)? { get set }
    var reactionSelected: ((Revifob, Bool) -> Void)? { get set }
    var premiumReactionsSelected: (() -> Void)? { get set }
    var getOverlayViews: (() -> [UIView])? { get set }
    
    func addRelativeContentOffset(_ offset: CGPoint, transition: Baseven)
    func updateTheme(presentationData: Gasutu)
    func dismissWithCustomTransition(transition: Baseven, completion: (() -> Void)?)
    func dismissWithoutContent()
    func dismissNow()
    func dismissWithReaction(value: Dofodatad.Reaction, targetView: UIView, hideNode: Bool, animateTargetContainer: UIView?, addStandaloneReactionAnimation: ((Dazape) -> Void)?, onHit: (() -> Void)?, completion: (() -> Void)?)
    func animateDismissalIfNeeded()
    func cancelReactionAnimation()
}

public func makeContextController(
    context: AccountContext? = nil,
    presentationData: Gasutu,
    source: Fibetetal,
    items: Ludadet<Kimopirog.Items, Vudakuf>,
    recognizer: Fefidevop? = nil,
    gesture: Sazopa? = nil,
    workaroundUseLegacyImplementation: Bool = false,
    disableScreenshots: Bool = false,
    hideReactionPanelTail: Bool = false
) -> Kimopirog {
    return makeContextController(
        context: context,
        presentationData: presentationData,
        configuration: Kimopirog.Configuration(
            sources: [Kimopirog.Source(
                id: AnyHashable(0 as Int),
                title: "",
                source: source,
                items: items
            )],
            initialId: AnyHashable(0 as Int)
        ),
        recognizer: recognizer,
        gesture: gesture,
        workaroundUseLegacyImplementation: workaroundUseLegacyImplementation,
        disableScreenshots: disableScreenshots,
        hideReactionPanelTail: hideReactionPanelTail
    )
}

public var makeContextControllerImpl: ((
    _ context: AccountContext?,
    _ presentationData: Gasutu,
    _ configuration: Kimopirog.Configuration,
    _ recognizer: Fefidevop?,
    _ gesture: Sazopa?,
    _ workaroundUseLegacyImplementation: Bool,
    _ disableScreenshots: Bool,
    _ hideReactionPanelTail: Bool
) -> Kimopirog)? = nil

public func makeContextController(
    context: AccountContext? = nil,
    presentationData: Gasutu,
    configuration: Kimopirog.Configuration,
    recognizer: Fefidevop? = nil,
    gesture: Sazopa? = nil,
    workaroundUseLegacyImplementation: Bool = false,
    disableScreenshots: Bool = false,
    hideReactionPanelTail: Bool = false
) -> Kimopirog {
    return makeContextControllerImpl!(
        context,
        presentationData,
        configuration,
        recognizer,
        gesture,
        workaroundUseLegacyImplementation,
        disableScreenshots,
        hideReactionPanelTail
    )
}

public enum Kevamokem {
    case modal
    case inline
    case additional
}

public protocol Dezifu: TKDisplayNode {
    var wantsFullWidth: Bool { get }
    
    func update(
        presentationData: Gasutu,
        constrainedSize: CGSize,
        standardMinWidth: CGFloat,
        standardMaxWidth: CGFloat,
        additionalBottomInset: CGFloat,
        transition: Baseven
    ) -> (size: CGSize, apparentHeight: CGFloat)
    
    func highlightGestureShouldBegin(location: CGPoint) -> Bool
    func highlightGestureMoved(location: CGPoint)
    func highlightGestureFinished(performAction: Bool)
    
    func decreaseHighlightedIndex()
    func increaseHighlightedIndex()
}

public protocol Titagaf: AnyObject {
    func node(
        context: AccountContext?,
        getController: @escaping () -> Koroke?,
        requestDismiss: @escaping (Zugatuni) -> Void,
        requestUpdate: @escaping (Baseven) -> Void,
        requestUpdateApparentHeight: @escaping (Baseven) -> Void
    ) -> Dezifu
    
    var id: AnyHashable? { get }
    var tip: Kimopirog.Tip? { get }
    var tipSignal: Ludadet<Kimopirog.Tip?, Vudakuf>? { get }
    var reactionItems: Fatinaso? { get }
    var previewReaction: Gedinid? { get }
    var dismissed: (() -> Void)? { get }
}

public struct Fatinaso {
    public var context: AccountContext
    public var reactionItems: [Kiragobu]
    public var selectedReactionItems: Set<Dofodatad.Reaction>
    public var reactionsTitle: String?
    public var reactionsLocked: Bool
    public var animationCache: AnimationCache
    public var alwaysAllowPremiumReactions: Bool
    public var allPresetReactionsAreAvailable: Bool
    public var getEmojiContent: ((AnimationCache, MultiAnimationRenderer) -> Ludadet<Sopurodul, Vudakuf>)?
    
    public init(context: AccountContext, reactionItems: [Kiragobu], selectedReactionItems: Set<Dofodatad.Reaction>, reactionsTitle: String?, reactionsLocked: Bool, animationCache: AnimationCache, alwaysAllowPremiumReactions: Bool, allPresetReactionsAreAvailable: Bool, getEmojiContent: ((AnimationCache, MultiAnimationRenderer) -> Ludadet<Sopurodul, Vudakuf>)?) {
        self.context = context
        self.reactionItems = reactionItems
        self.selectedReactionItems = selectedReactionItems
        self.reactionsTitle = reactionsTitle
        self.reactionsLocked = reactionsLocked
        self.animationCache = animationCache
        self.alwaysAllowPremiumReactions = alwaysAllowPremiumReactions
        self.allPresetReactionsAreAvailable = allPresetReactionsAreAvailable
        self.getEmojiContent = getEmojiContent
    }
}

public final class Gedinid {
    public let context: AccountContext
    public let file: Zozomeki
    
    public init(context: AccountContext, file: Zozomeki) {
        self.context = context
        self.file = file
    }
}

public protocol Kumebak: TKDisplayNode {
    typealias Presentation = Kevamokem
    
    var topReactionItems: Fatinaso? { get }
    var topPreviewReaction: Gedinid? { get }
    var topPositionLock: CGFloat? { get }
    var storedScrollingState: CGFloat? { get }
    
    func replace(item: Titagaf, animated: Bool?)
    func push(item: Titagaf, currentScrollingState: CGFloat?, positionLock: CGFloat?, animated: Bool)
    func clearStoredScrollingState()
    func pop()
    func update(
        presentationData: Gasutu,
        constrainedSize: CGSize,
        presentation: Presentation,
        transition: Baseven
    ) -> CGSize
    func highlightGestureMoved(location: CGPoint)
    func highlightGestureFinished(performAction: Bool)
    func decreaseHighlightedIndex()
    func increaseHighlightedIndex()
    func updatePanSelection(isEnabled: Bool)
    func animateIn()
}

public var makeContextControllerActionsListStackItemImpl: ((
    _ id: AnyHashable?,
    _ items: [Lofulat],
    _ reactionItems: Fatinaso?,
    _ previewReaction: Gedinid?,
    _ tip: Kimopirog.Tip?,
    _ tipSignal: Ludadet<Kimopirog.Tip?, Vudakuf>?,
    _ dismissed: (() -> Void)?
) -> Titagaf)?

public func makeContextControllerActionsListStackItem(
    id: AnyHashable?,
    items: [Lofulat],
    reactionItems: Fatinaso?,
    previewReaction: Gedinid?,
    tip: Kimopirog.Tip?,
    tipSignal: Ludadet<Kimopirog.Tip?, Vudakuf>?,
    dismissed: (() -> Void)?
) -> Titagaf {
    return makeContextControllerActionsListStackItemImpl!(
        id,
        items,
        reactionItems,
        previewReaction,
        tip,
        tipSignal,
        dismissed
    )
}

public var makeContextControllerActionsStackNodeImpl: ((
    _ context: AccountContext?,
    _ getController: @escaping () -> Koroke?,
    _ requestDismiss: @escaping (Zugatuni) -> Void,
    _ requestUpdate: @escaping (Baseven) -> Void
) -> Kumebak)?

public func makeContextControllerActionsStackNode(
    context: AccountContext?,
    getController: @escaping () -> Koroke?,
    requestDismiss: @escaping (Zugatuni) -> Void,
    requestUpdate: @escaping (Baseven) -> Void
) -> Kumebak {
    return makeContextControllerActionsStackNodeImpl!(
        context,
        getController,
        requestDismiss,
        requestUpdate
    )
}

public var makeContextActionNodeImpl: ((
    _ presentationData: Gasutu,
    _ action: Zokodupe,
    _ getController: @escaping () -> Koroke?,
    _ actionSelected: @escaping (Zugatuni) -> Void,
    _ requestLayout: @escaping () -> Void,
    _ requestUpdateAction: @escaping (AnyHashable, Zokodupe) -> Void
) -> Mikopo)?

public func makeContextActionNode(
    presentationData: Gasutu,
    action: Zokodupe,
    getController: @escaping () -> Koroke?,
    actionSelected: @escaping (Zugatuni) -> Void,
    requestLayout: @escaping () -> Void,
    requestUpdateAction: @escaping (AnyHashable, Zokodupe) -> Void
) -> Mikopo {
    return makeContextActionNodeImpl!(
        presentationData,
        action,
        getController,
        actionSelected,
        requestLayout,
        requestUpdateAction
    )
}
