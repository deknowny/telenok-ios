import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import Gitatodin
import TlkKernel
import TlkLook
import TlkPrefs
import TlkAccountHub
import Zezepati
import UIKitRuntimeUtils
import Ramakolag
import Vizuzive
import Sagufufa
import Fifiduzan
import Perasube
import Nanemenum
import Gitatodin
import Ruronas
import Repeliv

public enum Mivipe: Equatable {
    case gallery
    case file
    case location
    case todo
    case quickReply
    case contact
    case poll
    case app(Tukoluz)
    case gift
    case sticker
    case emoji
    case audio
    case link
    case richText
    case standalone

    public var key: String {
        switch self {
        case .gallery:
            return "gallery"
        case .file:
            return "file"
        case .location:
            return "location"
        case .todo:
            return "todo"
        case .quickReply:
            return "quickReply"
        case .contact:
            return "contact"
        case .poll:
            return "poll"
        case let .app(bot):
            return "app_\(bot.shortName)"
        case .gift:
            return "gift"
        case .sticker:
            return "sticker"
        case .emoji:
            return "emoji"
        case .audio:
            return "audio"
        case .link:
            return "link"
        case .richText:
            return "richText"
        case .standalone:
            return "standalone"
        }
    }

    public static func ==(lhs: Mivipe, rhs: Mivipe) -> Bool {
        switch lhs {
        case .gallery:
            if case .gallery = rhs {
                return true
            } else {
                return false
            }
        case .file:
            if case .file = rhs {
                return true
            } else {
                return false
            }
        case .location:
            if case .location = rhs {
                return true
            } else {
                return false
            }
        case .todo:
            if case .todo = rhs {
                return true
            } else {
                return false
            }
        case .quickReply:
            if case .quickReply = rhs {
                return true
            } else {
                return false
            }
        case .contact:
            if case .contact = rhs {
                return true
            } else {
                return false
            }
        case .poll:
            if case .poll = rhs {
                return true
            } else {
                return false
            }
        case let .app(lhsBot):
            if case let .app(rhsBot) = rhs, lhsBot.peer.id == rhsBot.peer.id {
                return true
            } else {
                return false
            }
        case .gift:
            if case .gift = rhs {
                return true
            } else {
                return false
            }
        case .sticker:
            if case .sticker = rhs {
                return true
            } else {
                return false
            }
        case .emoji:
            if case .emoji = rhs {
                return true
            } else {
                return false
            }
        case .audio:
            if case .audio = rhs {
                return true
            } else {
                return false
            }
        case .link:
            if case .link = rhs {
                return true
            } else {
                return false
            }
        case .richText:
            if case .richText = rhs {
                return true
            } else {
                return false
            }
        case .standalone:
            if case .standalone = rhs {
                return true
            } else {
                return false
            }
        }
    }
}

public protocol Gobetize: ViewController, Pogota {
    var requestAttachmentMenuExpansion: () -> Void { get set }
    var updateNavigationStack: (@escaping ([Gobetize]) -> ([Gobetize], Ronaka?)) -> Void { get set }
    var parentController: () -> ViewController? { get set }
    var updateTabBarAlpha: (CGFloat, Baseven) -> Void { get set }
    var updateTabBarVisibility: (Bool, Baseven) -> Void { get set }
    var cancelPanGesture: () -> Void { get set }
    var isContainerPanning: () -> Bool { get set }
    var isContainerExpanded: () -> Bool { get set }
    var allowsCollapsing: Bool { get }
    var isPanGestureEnabled: (() -> Bool)? { get }
    var isInnerPanGestureEnabled: (() -> Bool)? { get }
    var ignoresInputHeightInRegularLayout: Bool { get }
    // The tab embeds a view drawn and hit-tested in another process (the system PHPicker): no ancestor may carry a
    // scale, or the picture and the touch area part (owner 03.12, hub 16222). The sheet then draws its half-open
    // card inset by frame, not by transform.
    var hostsOutOfProcessContent: Bool { get }
    var mediaPickerContext: Ronaka? { get }
    var getCurrentSendMessageContextMediaPreview: (() -> Sofori?)? { get }

    func isContainerPanningUpdated(_ panning: Bool)

    func resetForReuse()
    func prepareForReuse()

    func requestDismiss(completion: @escaping () -> Void)
    func shouldDismissImmediately() -> Bool

    func beforeMaximize(navigationController: NavigationController, completion: @escaping () -> Void)
}

public extension Gobetize {
    func isContainerPanningUpdated(_ panning: Bool) {

    }

    func resetForReuse() {

    }

    func prepareForReuse() {

    }

    func requestDismiss(completion: @escaping () -> Void) {
        completion()
    }

    func shouldDismissImmediately() -> Bool {
         return true
    }

    func beforeMaximize(navigationController: NavigationController, completion: @escaping () -> Void) {
        completion()
    }

    var minimizedBounds: CGRect? {
        return nil
    }

    var isFullscreen: Bool {
        return false
    }

    var minimizedTopEdgeOffset: CGFloat? {
        return nil
    }

    var minimizedIcon: UIImage? {
        return nil
    }

    var minimizedProgress: Float? {
        return nil
    }

    var allowsCollapsing: Bool {
        return true
    }

    var isPanGestureEnabled: (() -> Bool)? {
        return nil
    }

    var isInnerPanGestureEnabled: (() -> Bool)? {
        return nil
    }

    var ignoresInputHeightInRegularLayout: Bool {
        return false
    }

    var hostsOutOfProcessContent: Bool {
        return false
    }

    var getCurrentSendMessageContextMediaPreview: (() -> Sofori?)? {
        return nil
    }
}

public enum Rufofug {
    case generic
    case silently
    case whenOnline
}

public enum Takabubo {
    case media
    case files
}

public protocol Ronaka {
    var selectionCount: Ludadet<Int, Vudakuf> { get }
    var caption: Ludadet<NSAttributedString?, Vudakuf> { get }

    var hasCaption: Bool { get }
    var captionIsAboveMedia: Ludadet<Bool, Vudakuf> { get }
    func setCaptionIsAboveMedia(_ captionIsAboveMedia: Bool) -> Void

    var canMakePaidContent: Bool { get }
    var price: Int64? { get }
    func setPrice(_ price: Int64) -> Void

    var hasTimers: Bool { get }

    var loadingProgress: Ludadet<CGFloat?, Vudakuf> { get }
    var mainButtonState: Ludadet<Tefapof?, Vudakuf> { get }
    var secondaryButtonState: Ludadet<Tefapof?, Vudakuf> { get }
    var bottomPanelBackgroundColor: Ludadet<UIColor?, Vudakuf> { get }

    func mainButtonAction()
    func secondaryButtonAction()

    func setCaption(_ caption: NSAttributedString)
    func send(mode: Rufofug, attachmentMode: Takabubo, parameters: Raruzud.SendParameters?)
    func schedule(parameters: Raruzud.SendParameters?)
}

public extension Ronaka {
    var selectionCount: Ludadet<Int, Vudakuf> {
        return .single(0)
    }

    var caption: Ludadet<NSAttributedString?, Vudakuf> {
        return .single(nil)
    }

    var captionIsAboveMedia: Ludadet<Bool, Vudakuf> {
        return .single(false)
    }

    var hasCaption: Bool {
        return false
    }

    func setCaptionIsAboveMedia(_ captionIsAboveMedia: Bool) -> Void {
    }

    var canMakePaidContent: Bool {
        return false
    }

    var price: Int64? {
        return nil
    }

    func setPrice(_ price: Int64) -> Void {
    }

    var hasTimers: Bool {
        return false
    }

    var loadingProgress: Ludadet<CGFloat?, Vudakuf> {
        return .single(nil)
    }

    var mainButtonState: Ludadet<Tefapof?, Vudakuf> {
        return .single(nil)
    }

    var secondaryButtonState: Ludadet<Tefapof?, Vudakuf> {
        return .single(nil)
    }

    var bottomPanelBackgroundColor: Ludadet<UIColor?, Vudakuf> {
        return .single(nil)
    }

    func setCaption(_ caption: NSAttributedString) {
    }

    func send(mode: Rufofug, attachmentMode: Takabubo, parameters: Raruzud.SendParameters?) {
    }

    func schedule(parameters: Raruzud.SendParameters?) {
    }

    func mainButtonAction() {
    }

    func secondaryButtonAction() {
    }
}

private func generateShadowImage(glass: Bool) -> UIImage? {
    let shadowInset: CGFloat = 60.0
    let middle: CGFloat = 10.0
    let innerSide = glass ? 62.0 * 2.0 : 10.0 * 2.0
    let side = innerSide + middle + shadowInset * 2.0
    return generateImage(CGSize(width: side, height: side), rotatedContext: { size, context in
        context.clear(CGRect(origin: CGPoint(), size: size))

        context.saveGState()
        context.setShadow(offset: CGSize(), blur: glass ? 80.0 : 60.0, color: UIColor(white: 0.0, alpha: glass ? 0.3 : 0.4).cgColor)

        if glass {
            let firstPath = UIBezierPath(roundedRect: CGRect(x: shadowInset, y: shadowInset, width: innerSide + middle, height: innerSide + middle), cornerRadius: 62.0).cgPath
            let secondPath = UIBezierPath(roundedRect: CGRect(x: shadowInset, y: shadowInset, width: innerSide + middle, height: innerSide * 0.65), cornerRadius: 38.0).cgPath
            context.addPath(firstPath)
            context.addPath(secondPath)
            context.fillPath()

            context.restoreGState()

            context.setBlendMode(.clear)
            context.addPath(firstPath)
            context.addPath(secondPath)
            context.fillPath()
        } else {
            let path = UIBezierPath(roundedRect: CGRect(x: shadowInset, y: shadowInset, width: innerSide, height: innerSide), cornerRadius: 10.0).cgPath
            context.addPath(path)
            context.fillPath()

            context.restoreGState()

            context.setBlendMode(.clear)
            context.addPath(path)
            context.fillPath()
        }
    })?.stretchableImage(withLeftCapWidth: Int(side / 2.0), topCapHeight: Int(side / 2.0))
}

private func generateMaskImage(glass: Bool) -> UIImage? {
    return generateImage(CGSize(width: 390.0, height: 220.0), rotatedContext: { size, context in
        context.clear(CGRect(origin: CGPoint(), size: size))

        context.setFillColor(UIColor.white.cgColor)

        if glass {
            let firstPath = UIBezierPath(roundedRect: CGRect(x: 0.0, y: 0.0, width: 390.0, height: 209.0), cornerRadius: 62.0).cgPath
            let secondPath = UIBezierPath(roundedRect: CGRect(x: 0.0, y: 0.0, width: 390.0, height: 130.0), cornerRadius: 38.0).cgPath
            context.addPath(firstPath)
            context.addPath(secondPath)
            context.fillPath()
        } else {
            let path = UIBezierPath(roundedRect: CGRect(x: 0.0, y: 0.0, width: 390.0, height: 209.0), cornerRadius: 10.0).cgPath
            context.addPath(path)
            context.fillPath()
        }
        try? drawSvgPath(context, path: TlkDrawBlobs.b6a1735339989)
    })?.stretchableImage(withLeftCapWidth: 195, topCapHeight: 110)
}

public class Memeguk: ViewController, Pogota {
    public enum Style {
        case glass
        case legacy
    }

    private let context: AccountContext
    private let updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)?
    private let style: Style
    private let chatLocation: Virulome?
    private let isScheduledMessages: Bool
    private let isEditingMessage: Bool
    private var buttons: [Mivipe]
    private let initialButton: Mivipe
    private let fromMenu: Bool
    private var hasTextInput: Bool
    private let isFullSize: Bool
    private let roundsTopCornersInRegularLayout: Bool
    private let customEmojiAvailable: Bool
    public var animateAppearance: Bool = false

    public var willDismiss: () -> Void = {}
    public var didDismiss: () -> Void = {}

    public var mediaPickerContext: Ronaka? {
        get {
            return self.node.mediaPickerContext
        }
        set {
            self.node.mediaPickerContext = newValue
        }
    }

    private let _ready = Promise<Bool>()
    override public var ready: Promise<Bool> {
        return self._ready
    }

    public private(set) var minimizedTopEdgeOffset: CGFloat?
    public private(set) var minimizedBounds: CGRect?
    public var minimizedIcon: UIImage? {
        return self.mainController.minimizedIcon
    }

    public var isFullscreen: Bool {
        return self.mainController.isFullscreen
    }

    public weak var attachmentButton: UIView?
    public var attachmentButtonContentSnapshot: (() -> UIView?)?

    private final class Pidonufik: TKDisplayNode {
        private weak var controller: Memeguk?
        fileprivate let dim: TKDisplayNode
        private let shadowNode: TKImageNode
        fileprivate let container: Pogofoku
        let panel: Kudozuv

        fileprivate var currentType: Mivipe?
        fileprivate var currentControllers: [Gobetize] = []

        private var validLayout: Vilenilo?
        private var modalProgress: CGFloat = 0.0
        fileprivate var isDismissing = false

        private let captionDisposable = Kuzapedu()
        private let mediaSelectionCountDisposable = Kuzapedu()

        private let loadingProgressDisposable = Kuzapedu()
        private let mainButtonStateDisposable = Kuzapedu()
        private let secondaryButtonStateDisposable = Kuzapedu()
        private let bottomPanelBackgroundColorDisposable = Kuzapedu()

        private var selectionCount: Int = 0

        var mediaPickerContext: Ronaka? {
            didSet {
                if let mediaPickerContext = self.mediaPickerContext {
                    self.captionDisposable.set((mediaPickerContext.caption
                    |> deliverOnMainQueue).startStrict(next: { [weak self] caption in
                        if let strongSelf = self {
                            strongSelf.panel.updateCaption(caption ?? NSAttributedString())
                        }
                    }))
                    self.mediaSelectionCountDisposable.set((mediaPickerContext.selectionCount
                    |> deliverOnMainQueue).startStrict(next: { [weak self] count in
                        if let strongSelf = self {
                            strongSelf.updateSelectionCount(count)
                        }
                    }))
                    self.loadingProgressDisposable.set((mediaPickerContext.loadingProgress
                    |> deliverOnMainQueue).startStrict(next: { [weak self] progress in
                        if let strongSelf = self {
                            strongSelf.panel.updateLoadingProgress(progress)
                            if let layout = strongSelf.validLayout {
                                strongSelf.containerLayoutUpdated(layout, transition: .animated(duration: 0.5, curve: .spring))
                            }
                        }
                    }))
                    self.mainButtonStateDisposable.set((mediaPickerContext.mainButtonState
                    |> deliverOnMainQueue).startStrict(next: { [weak self] mainButtonState in
                        if let strongSelf = self {
                            let _ = (strongSelf.panel.animatingTransitionPromise.get()
                            |> filter { value in
                                return !value
                            }
                            |> take(1)).startStandalone(next: { [weak self] _ in
                                if let strongSelf = self {
                                    strongSelf.panel.updateMainButtonState(mainButtonState)
                                    if let layout = strongSelf.validLayout {
                                        strongSelf.containerLayoutUpdated(layout, transition: .animated(duration: 0.5, curve: .spring))
                                    }
                                }
                            })
                        }
                    }))
                    self.secondaryButtonStateDisposable.set((mediaPickerContext.secondaryButtonState
                    |> deliverOnMainQueue).startStrict(next: { [weak self] mainButtonState in
                        if let strongSelf = self {
                            let _ = (strongSelf.panel.animatingTransitionPromise.get()
                            |> filter { value in
                                return !value
                            }
                            |> take(1)).startStandalone(next: { [weak self] _ in
                                if let strongSelf = self {
                                    strongSelf.panel.updateSecondaryButtonState(mainButtonState)
                                    if let layout = strongSelf.validLayout {
                                        strongSelf.containerLayoutUpdated(layout, transition: .animated(duration: 0.5, curve: .spring))
                                    }
                                }
                            })
                        }
                    }))
                    self.bottomPanelBackgroundColorDisposable.set((mediaPickerContext.bottomPanelBackgroundColor
                    |> deliverOnMainQueue).startStrict(next: { [weak self] color in
                        if let strongSelf = self {
                            let _ = (strongSelf.panel.animatingTransitionPromise.get()
                            |> filter { value in
                                return !value
                            }
                            |> take(1)).startStandalone(next: { [weak self] _ in
                                if let strongSelf = self {
                                    strongSelf.panel.updateCustomBottomPanelBackgroundColor(color)
                                }
                            })
                        }
                    }))
                } else {
                    self.updateSelectionCount(0)
                    self.mediaSelectionCountDisposable.set(nil)
                    self.loadingProgressDisposable.set(nil)
                    self.mainButtonStateDisposable.set(nil)
                    self.secondaryButtonStateDisposable.set(nil)
                    self.bottomPanelBackgroundColorDisposable.set(nil)
                }
            }
        }

        private let wrapperNode: TKDisplayNode
        // The sheet's container hangs in this plain view inside `wrapperNode`, not as a subnode: the glass morph moves the
        // container into its morph view and back, and a node moved between nodes leaves the window for a moment (its
        // view is removed, then added), while a view moved between plain views stays in it. Leaving the window made the
        // system photo picker's remote scene drop what it drew: its grid was blank for a frame or two at every open and
        // close (owner hub 16662).
        private let containerHost = AttachmentContainerHostView()
        private var isContainerInWrapper: Bool {
            return self.container.isNodeLoaded && self.container.view.superview === self.containerHost
        }

        private var presentationData: Gasutu
        private var presentationDataDisposable: Zinetu?

        private var isMinimizing = false

        init(controller: Memeguk) {
            self.controller = controller

            if let updatedPresentationData = controller.updatedPresentationData {
                self.presentationData = updatedPresentationData.initial
            } else {
                self.presentationData = controller.context.sharedContext.currentPresentationData.with { $0 }
            }

            self.dim = TKDisplayNode()
            self.dim.alpha = 0.0
            self.dim.backgroundColor = UIColor(white: 0.0, alpha: 0.25)

            self.shadowNode = TKImageNode()
            self.shadowNode.isUserInteractionEnabled = false

            self.wrapperNode = TKDisplayNode()
            self.wrapperNode.clipsToBounds = true

            self.container = Pogofoku(presentationData: self.presentationData, isFullSize: controller.isFullSize, glass: controller._hasGlassStyle, hasPill: controller.style == .glass, roundsTopCornersInRegularLayout: controller.roundsTopCornersInRegularLayout)
            self.container.canHaveKeyboardFocus = true

            let panelStyle: Kudozuv.Style
            switch controller.style {
            case .glass:
                panelStyle = .glass
            case .legacy:
                panelStyle = .legacy
            }

            self.panel = Kudozuv(controller: controller, style: panelStyle, context: controller.context, chatLocation: controller.chatLocation, isScheduledMessages: controller.isScheduledMessages, isEditingMessage: controller.isEditingMessage, customEmojiAvailable: controller.customEmojiAvailable, updatedPresentationData: controller.updatedPresentationData)
            self.panel.fromMenu = controller.fromMenu
            self.panel.isStandalone = controller.isStandalone

            super.init()

            self.clipsToBounds = false

            self.addSubnode(self.dim)
            self.addSubnode(self.shadowNode)
            self.addSubnode(self.wrapperNode)

            self.container.controllerRemoved = { [weak self] controller in
                if let strongSelf = self, let layout = strongSelf.validLayout, !strongSelf.isDismissing {
                    strongSelf.currentControllers = strongSelf.currentControllers.filter { $0 !== controller }
                    strongSelf.containerLayoutUpdated(layout, transition: .immediate)
                }
            }

            self.container.updateModalProgress = { [weak self] progress, topInset, bounds, transition in
                if let strongSelf = self, let controller = strongSelf.controller,  let layout = strongSelf.validLayout, !strongSelf.isDismissing {
                    var transition = transition
                    if !strongSelf.isContainerInWrapper {
                        transition = .animated(duration: 0.5, curve: .spring)
                    }

                    strongSelf.modalProgress = progress
                    strongSelf.controller?.minimizedTopEdgeOffset = topInset
                    strongSelf.controller?.minimizedBounds = bounds

                    if !strongSelf.isMinimizing {
                        if controller.style != .glass || strongSelf.didMaximizeOnce {
                            strongSelf.controller?.updateModalStyleOverlayTransitionFactor(progress, transition: transition)
                        }
                        strongSelf.containerLayoutUpdated(layout, transition: transition)
                    }
                }
            }
            self.container.isReadyUpdated = { [weak self] in
                if let strongSelf = self, let layout = strongSelf.validLayout {
                    strongSelf.containerLayoutUpdated(layout, transition: .animated(duration: 0.5, curve: .spring))
                }
            }

            self.container.interactivelyDismissed = { [weak self] velocity in
                guard let self, let controller = self.controller, let layout = self.validLayout else {
                    return true
                }
                let damping: CGFloat = 180.0
                var delta = layout.size.height
                if let minimizedTopEdgeOffset = controller.minimizedTopEdgeOffset {
                    delta -= minimizedTopEdgeOffset
                }
                let initialVelocity: CGFloat = delta > 0.0 ? velocity / delta : 0.0

                if controller.shouldMinimizeOnSwipe?(self.currentType) == true {
                    self.minimize(damping: damping, initialVelocity: initialVelocity)
                    return false
                } else {
                    controller.willDismiss()
                    self.animateOut(damping: damping, initialVelocity: initialVelocity, completion: {
                        self.controller?.dismiss(animated: false)
                    })
                }
                return true
            }

            self.container.isPanningUpdated = { [weak self] value in
                if let strongSelf = self, let currentController = strongSelf.currentControllers.last, !value {
                    currentController.isContainerPanningUpdated(value)
                }
            }

            self.container.isPanGestureEnabled = { [weak self] in
                guard let self, let currentController = self.currentControllers.last else {
                    return true
                }
                if let isPanGestureEnabled = currentController.isPanGestureEnabled {
                    return isPanGestureEnabled()
                } else {
                    return true
                }
            }

            self.container.isInnerPanGestureEnabled = { [weak self] in
                guard let self, let currentController = self.currentControllers.last else {
                    return true
                }
                if let isInnerPanGestureEnabled = currentController.isInnerPanGestureEnabled {
                    return isInnerPanGestureEnabled()
                } else {
                    return true
                }
            }

            self.container.shouldCancelPanGesture = { [weak self] in
                if let strongSelf = self, let currentController = strongSelf.currentControllers.last {
                    if !currentController.shouldDismissImmediately() {
                        return true
                    } else {
                        return false
                    }
                } else {
                    return false
                }
            }

            self.container.requestDismiss = { [weak self] in
                if let strongSelf = self, let currentController = strongSelf.currentControllers.last {
                    currentController.requestDismiss { [weak self] in
                        if let strongSelf = self {
                            strongSelf.controller?.dismiss(animated: true)
                        }
                    }
                }
            }

            self.panel.selectionChanged = { [weak self] type in
                if let strongSelf = self {
                    return strongSelf.switchToController(type)
                } else {
                    return false
                }
            }

            self.panel.longPressed = { [weak self] _ in
                if let strongSelf = self, let currentController = strongSelf.currentControllers.last {
                    currentController.longTapWithTabBar?()
                }
            }

            self.panel.beganTextEditing = { [weak self] in
                if let strongSelf = self {
                    strongSelf.container.update(isExpanded: true, transition: .animated(duration: 0.5, curve: .spring))
                }
            }

            self.panel.textUpdated = { [weak self] text in
                if let strongSelf = self {
                    strongSelf.mediaPickerContext?.setCaption(text)
                }
            }

            self.panel.sendMessagePressed = { [weak self] mode, parameters in
                if let strongSelf = self {
                    switch mode {
                    case .generic:
                        strongSelf.mediaPickerContext?.send(mode: .generic, attachmentMode: .media, parameters: parameters)
                    case .silent:
                        strongSelf.mediaPickerContext?.send(mode: .silently, attachmentMode: .media, parameters: parameters)
                    case .schedule:
                        strongSelf.mediaPickerContext?.schedule(parameters: parameters)
                    case .whenOnline:
                        strongSelf.mediaPickerContext?.send(mode: .whenOnline, attachmentMode: .media, parameters: parameters)
                    }
                }
            }
            self.panel.invokeAICompose = { [weak self] in
                Task { @MainActor in
                    guard let self, let controller = self.controller, let mediaPickerContext = self.mediaPickerContext else {
                        return
                    }

                    guard let caption = await mediaPickerContext.caption.get() else {
                        return
                    }
                    if caption.length == 0 {
                        return
                    }

                    let textProcessingScreen = await controller.context.sharedContext.makeTextProcessingScreen(
                        context: controller.context,
                        theme: self.presentationData.theme,
                        mode: .edit(
                            saveRestoreStateId: nil,
                            completion: { [weak self] text in
                                guard let self, let mediaPickerContext = self.mediaPickerContext else {
                                    return
                                }
                                // Captions are plain text with entities; the API only returns a rich result for rich input.
                                guard case let .plain(text, entities) = text else {
                                    return
                                }
                                self.panel.updateCaption(chatInputStateStringWithAppliedEntities(text, entities: entities))
                                mediaPickerContext.setCaption(chatInputStateStringWithAppliedEntities(text, entities: entities))
                            },
                            send: { [weak self] text in
                                guard let self, let mediaPickerContext = self.mediaPickerContext else {
                                    return
                                }
                                // Captions are plain text with entities; the API only returns a rich result for rich input.
                                guard case let .plain(text, entities) = text else {
                                    return
                                }
                                mediaPickerContext.setCaption(chatInputStateStringWithAppliedEntities(text, entities: entities))
                                mediaPickerContext.send(mode: .generic, attachmentMode: .media, parameters: nil)
                            },
                            sendContextActions: nil
                        ),
                        inputText: .plain(text: caption.string, entities: []),
                        copyResult: nil,
                        translateChat: nil
                    )
                    self.controller?.push(textProcessingScreen)
                }
            }

            self.panel.onMainButtonPressed = { [weak self] in
                if let strongSelf = self {
                    strongSelf.mediaPickerContext?.mainButtonAction()
                }
            }

            self.panel.onSecondaryButtonPressed = { [weak self] in
                if let strongSelf = self {
                    strongSelf.mediaPickerContext?.secondaryButtonAction()
                }
            }

            self.panel.requestLayout = { [weak self] in
                if let strongSelf = self, let layout = strongSelf.validLayout {
                    strongSelf.containerLayoutUpdated(layout, transition: .animated(duration: 0.2, curve: .easeInOut))
                }
            }

            self.panel.present = { [weak self] c in
                if let strongSelf = self {
                    strongSelf.controller?.present(c, in: .window(.root))
                }
            }

            self.panel.presentInGlobalOverlay = { [weak self] c in
                if let strongSelf = self {
                    strongSelf.controller?.presentInGlobalOverlay(c, with: nil)
                }
            }
            self.panel.getNavigationController = { [weak self] in
                guard let controller = self?.controller else {
                    return nil
                }
                return controller.navigationController as? NavigationController
            }

            self.panel.getCurrentSendMessageContextMediaPreview = { [weak self] in
                guard let self, let currentController = self.currentControllers.last else {
                    return nil
                }

                return currentController.getCurrentSendMessageContextMediaPreview?()
            }

            if let updatedPresentationData = controller.updatedPresentationData {
                self.presentationDataDisposable = (updatedPresentationData.signal
                |> deliverOnMainQueue).start(next: { [weak self] presentationData in
                    guard let self else {
                        return
                    }
                    self.presentationData = presentationData
                    self.container.presentationData = presentationData
                })
            }
        }

        deinit {
            self.captionDisposable.dispose()
            self.mediaSelectionCountDisposable.dispose()
            self.loadingProgressDisposable.dispose()
            self.mainButtonStateDisposable.dispose()
            self.secondaryButtonStateDisposable.dispose()
            self.bottomPanelBackgroundColorDisposable.dispose()
            self.presentationDataDisposable?.dispose()
        }

        private var inputContainerHeight: CGFloat?
        private var inputContainerNode: TKDisplayNode?
        override func didLoad() {
            super.didLoad()

            self.view.disablesInteractiveModalDismiss = true

            self.containerHost.frame = self.wrapperNode.view.bounds
            self.containerHost.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            self.wrapperNode.view.addSubview(self.containerHost)

            self.dim.view.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.dimTapGesture(_:))))

            if let controller = self.controller {
                let _ = self.switchToController(controller.initialButton)
                if case let .app(bot) = controller.initialButton {
                    if let index = controller.buttons.firstIndex(where: {
                        if case let .app(otherBot) = $0, otherBot.peer.id == bot.peer.id {
                            return true
                        } else {
                            return false
                        }
                    }) {
                        self.panel.updateSelectedIndex(index)
                    }
                } else if controller.initialButton != .standalone {
                    if let index = controller.buttons.firstIndex(where: {
                        if $0 == controller.initialButton {
                            return true
                        } else {
                            return false
                        }
                    }) {
                        self.panel.updateSelectedIndex(index)
                    }
                }
            }

            if let (inputContainerHeight, inputContainerNode, _) = self.controller?.getInputContainerNode() {
                self.inputContainerHeight = inputContainerHeight
                self.inputContainerNode = inputContainerNode
                self.addSubnode(inputContainerNode)
            }
        }

        private var didMaximizeOnce = false
        fileprivate func minimize(damping: CGFloat? = nil, initialVelocity: CGFloat? = nil) {
            guard let controller = self.controller, let navigationController = controller.navigationController as? NavigationController else {
                return
            }
            // The minimized card captures the sheet where it belongs, not half-grown inside the appearance's views.
            self.finishGlassAppearance()
            navigationController.minimizeViewController(controller, damping: damping, velocity: initialVelocity, beforeMaximize: { [weak self, weak controller] navigationController, completion in
                self?.didMaximizeOnce = true
                controller?.mainController.beforeMaximize(navigationController: navigationController, completion: completion)
            }, setupContainer: { [weak self] current in
                let minimizedContainer: Sanako?
                if let current = current as? Sanako {
                    minimizedContainer = current
                } else if let context = self?.controller?.context {
                    minimizedContainer = Sanako(sharedContext: context.sharedContext)
                } else {
                    minimizedContainer = nil
                }
                return minimizedContainer
            }, animated: true)

            self.dim.isHidden = true

            self.isMinimizing = true
            self.container.update(isExpanded: true, force: true, transition: .immediate)
            self.isMinimizing = false

            Tafomefe.mainQueue().after(0.45, {
                self.dim.isHidden = false
            })
        }

        fileprivate func updateSelectionCount(_ count: Int, animated: Bool = true) {
            self.selectionCount = count
            if let layout = self.validLayout {
                self.containerLayoutUpdated(layout, transition: animated ? .animated(duration: 0.5, curve: .spring) : .immediate)
            }
        }

        @objc(k33c41eaf:) func dimTapGesture(_ recognizer: UITapGestureRecognizer) {
            guard !self.isDismissing else {
                return
            }
            if case .ended = recognizer.state {
                if let lastController = self.currentControllers.last {
                    if let controller = self.controller, let layout = self.validLayout, !layout.metrics.isTablet, controller.shouldMinimizeOnSwipe?(self.currentType) == true {
                        self.minimize()
                        return
                    }
                    lastController.requestDismiss(completion: { [weak self] in
                        self?.controller?.dismiss(animated: true)
                    })
                } else {
                    self.controller?.dismiss(animated: true)
                }
            }
        }

        func switchToController(_ type: Mivipe, animated: Bool = true) -> Bool {
            guard self.currentType != type else {
                if self.isAnimating {
                    return false
                }
                if let controller = self.currentControllers.last {
                    controller.scrollToTopWithTabBar?()
                    controller.requestAttachmentMenuExpansion()
                }
                return true
            }
            let previousType = self.currentType
            let shouldSwitch = self.controller?.requestController(type, { [weak self] controller, mediaPickerContext in
                if let strongSelf = self {
                    if let controller = controller  {
                        if strongSelf.controller?._hasGlassStyle == true {
                            controller._hasGlassStyle = true
                        }
                        strongSelf.controller?._ready.set(controller.ready.get())
                        controller._presentedInModal = true
                        controller.navigation_setPresenting(strongSelf.controller)
                        controller.requestAttachmentMenuExpansion = { [weak self] in
                            if let strongSelf = self, !strongSelf.container.isTracking {
                                strongSelf.container.update(isExpanded: true, transition: .animated(duration: 0.5, curve: .spring))
                            }
                        }
                        controller.updateNavigationStack = { [weak self] f in
                            if let strongSelf = self {
                                let (controllers, mediaPickerContext) = f(strongSelf.currentControllers)
                                strongSelf.currentControllers = controllers
                                strongSelf.mediaPickerContext = mediaPickerContext
                                if let layout = strongSelf.validLayout {
                                    strongSelf.containerLayoutUpdated(layout, transition: .animated(duration: 0.5, curve: .spring))
                                }
                            }
                        }
                        controller.parentController = { [weak self] in
                            guard let self else {
                                return nil
                            }
                            return self.controller
                        }
                        controller.updateTabBarAlpha = { [weak self, weak controller] alpha, transition in
                            if let strongSelf = self, strongSelf.currentControllers.contains(where: { $0 === controller }) {
                                strongSelf.panel.updateBackgroundAlpha(alpha, transition: transition)
                            }
                        }
                        controller.updateTabBarVisibility = { [weak self, weak controller] isVisible, transition in
                            if let strongSelf = self, strongSelf.currentControllers.contains(where: { $0 === controller }) {
                                strongSelf.updateIsPanelVisible(isVisible, transition: transition)
                            }
                        }

                        controller.cancelPanGesture = { [weak self] in
                            if let strongSelf = self {
                                strongSelf.container.cancelPanGesture()
                            }
                        }

                        controller.isContainerPanning = { [weak self] in
                            if let strongSelf = self {
                                return strongSelf.container.isPanning
                            } else {
                                return false
                            }
                        }

                        controller.isContainerExpanded = { [weak self] in
                            if let strongSelf = self {
                                return strongSelf.container.isExpanded
                            } else {
                                return false
                            }
                        }

                        let previousController = strongSelf.currentControllers.last
                        strongSelf.currentControllers = [controller]

                        if previousType != nil && animated {
                            strongSelf.animateSwitchTransition(controller, previousController: previousController)
                        }

                        if let layout = strongSelf.validLayout {
                            strongSelf.switchingController = true
                            strongSelf.containerLayoutUpdated(layout, transition: animated ? .animated(duration: 0.3, curve: .spring) : .immediate)
                            strongSelf.switchingController = false
                        }
                    }
                    strongSelf.mediaPickerContext = mediaPickerContext
                }
            }) ?? true
            if shouldSwitch {
                self.currentType = type
            }
            return shouldSwitch
        }

        private func animateSwitchTransition(_ controller: Gobetize, previousController: Gobetize?) {
            guard let snapshotView = self.container.container.view.snapshotView(afterScreenUpdates: false) else {
                return
            }
            snapshotView.alpha = 0.0
            snapshotView.frame = self.container.container.frame
            self.container.bottomClipNode.view.insertSubview(snapshotView, at: self.container.bottomClipNode.view.subviews.count)

            let _ = (controller.ready.get()
            |> filter {
                $0
            }
            |> take(1)
            |> deliverOnMainQueue).startStandalone(next: { [weak self, weak snapshotView] _ in
                guard let strongSelf = self, let layout = strongSelf.validLayout else {
                    return
                }
                let _ = layout
                if case .compact = layout.metrics.widthClass {
                    let offset = 10.0

                    let initialPosition = strongSelf.container.wrappingNode.layer.position
                    let targetPosition = initialPosition.offsetBy(dx: 0.0, dy: offset)
                    var startPosition = initialPosition
                    if let presentation = strongSelf.container.wrappingNode.layer.presentation() {
                        startPosition = presentation.position
                    }

                    strongSelf.container.wrappingNode.layer.animatePosition(from: startPosition, to: targetPosition, duration: 0.2, removeOnCompletion: false, completion: { [weak self] finished in
                        if let strongSelf = self, finished {
                            strongSelf.container.wrappingNode.layer.animateSpring(from: NSValue(cgPoint: targetPosition), to: NSValue(cgPoint: initialPosition), keyPath: "position", duration: 0.3, delay: 0.0, initialVelocity: 0.0, damping: 70.0, removeOnCompletion: false, completion: { [weak self] finished in
                                if finished {
                                    self?.container.wrappingNode.layer.removeAllAnimations()
                                }
                            })
                        }
                    })
                }

                snapshotView?.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.23, removeOnCompletion: false, completion: { [weak snapshotView] _ in
                    snapshotView?.removeFromSuperview()
                    previousController?.resetForReuse()
                })
            })
        }

        private var isAnimating = false
        private var pendingRegularLayoutAnimateIn = false

        /// The attach-button morph of a glass appearance while it runs. Every dismissal that starts before it
        /// ends takes its views over (`takeOverGlassAppearance`) and moves them from where they are, instead of
        /// leaving them to finish growing to the full sheet on top of the dismissal.
        private final class Tuzopo {
            let containerView: Gatemo
            let localGlassView: Nemelosu
            let buttonIcon: UIView
            let sourceGlassView: Nemelosu
            let targetFrame: CGRect
            let initialContainerBounds: CGRect
            let initialContainerFrame: CGRect
            let startTime: Double

            init(containerView: Gatemo, localGlassView: Nemelosu, buttonIcon: UIView, sourceGlassView: Nemelosu, targetFrame: CGRect, initialContainerBounds: CGRect, initialContainerFrame: CGRect, startTime: Double) {
                self.containerView = containerView
                self.localGlassView = localGlassView
                self.buttonIcon = buttonIcon
                self.sourceGlassView = sourceGlassView
                self.targetFrame = targetFrame
                self.initialContainerBounds = initialContainerBounds
                self.initialContainerFrame = initialContainerFrame
                self.startTime = startTime
            }
        }
        private var glassAppearanceTransition: Tuzopo?

        // The glass appearance's curves, which a dismissal that takes it over reverses (`reversalSpringVelocity`).
        private static let glassAppearancePositionCurve: Deligipet = .customSpring(damping: 110.0, initialVelocity: 1.1)
        private static let glassAppearancePositionDuration: Double = 0.4
        private static let glassAppearanceScaleCurve: Deligipet = .customSpring(damping: 110.0, initialVelocity: 0.0)
        private static let glassAppearanceScaleDuration: Double = 0.45
        private static let glassAppearanceCornersCurve: Deligipet = .easeInOut
        private static let glassAppearanceCornersDuration: Double = 0.2
        
        // The glass dismissal's springs (`.customSpring(damping:initialVelocity:)`), whose initial velocity a reversal computes.
        private static let glassDismissalPositionDamping: CGFloat = 110.0
        private static let glassDismissalPositionDuration: Double = 0.4
        private static let glassDismissalCornersDamping: CGFloat = 124.0
        private static let glassDismissalCornersDuration: Double = 0.2
        private static let glassDismissalScaleDamping: CGFloat = 124.0
        private static let glassDismissalScaleDuration: Double = 0.3
        
        /// Stops a running glass appearance where it is on screen, for an animated dismissal: its completion no longer
        /// puts the sheet back and the attach button's own glass shows again. Its views hold the sheet until the
        /// dismissal ends (`restoreAfterGlassAppearance`). `elapsed` is how long it has been on screen.
        private func takeOverGlassAppearance() -> (transition: Tuzopo, elapsed: Double)? {
            guard let appearanceTransition = self.glassAppearanceTransition else {
                return nil
            }
            self.glassAppearanceTransition = nil
            
            // Its animations begin at the commit after `animateIn`, which a heavy first layout delays.
            let layer = appearanceTransition.containerView.layer
            var elapsed = CACurrentMediaTime() - appearanceTransition.startTime
            for key in layer.animationKeys() ?? [] {
                if let animation = layer.animation(forKey: key), animation.beginTime > 0.0 {
                    elapsed = layer.convertTime(CACurrentMediaTime(), from: nil) - animation.beginTime
                    break
                }
            }
            
            self.container.suppressesBottomCorners = false
            appearanceTransition.containerView.pinToPresentation()
            appearanceTransition.sourceGlassView.isHidden = false
            return (appearanceTransition, elapsed)
        }
        
        /// What a glass appearance's completion does: the sheet back in place at its full size, the appearance's views
        /// gone, the attach button's glass shown. A dismissal that ends with the sheet off screen does not put it back
        /// (`reattach`): the controller removes it, and the next layout adds it again.
        private func restoreAfterGlassAppearance(_ appearanceTransition: Tuzopo, reattach: Bool = true) {
            self.container.suppressesBottomCorners = false
            self.container.bounds = appearanceTransition.initialContainerBounds
            self.container.frame = appearanceTransition.initialContainerFrame
            if reattach {
                self.containerHost.addSubnode(self.container)
            }
            appearanceTransition.containerView.removeFromSuperview()
            appearanceTransition.sourceGlassView.isHidden = false
            self.isAnimating = false
        }
        
        /// Ends a running glass appearance at once, as its completion would: for a minimize and a dismissal without
        /// animation, which both need the sheet where it belongs.
        fileprivate func finishGlassAppearance() {
            guard let appearanceTransition = self.glassAppearanceTransition else {
                return
            }
            self.glassAppearanceTransition = nil
            self.restoreAfterGlassAppearance(appearanceTransition)
        }

        override func didEnterHierarchy() {
            super.didEnterHierarchy()

            if self.pendingRegularLayoutAnimateIn {
                self.pendingRegularLayoutAnimateIn = false
                if !self.isDismissing {
                    self.animateIn()
                }
            }
        }

        func animateIn() {
            guard let layout = self.validLayout, let controller = self.controller else {
                return
            }

            if layout.metrics.widthClass == .regular, controller.animateAppearance, controller.roundsTopCornersInRegularLayout, !self.isInHierarchy {
                self.pendingRegularLayoutAnimateIn = true
                return
            }

            self.isAnimating = true
            self.container.isUserInteractionEnabled = true
            if case .regular = layout.metrics.widthClass {
                if controller.animateAppearance {
                    let transition = Baseven.animated(duration: 0.4, curve: .spring)
                    if controller.roundsTopCornersInRegularLayout {
                        // Navigation owns the root node's frame. Animate the panel layers
                        // additively so subsequent layout updates preserve the entrance.
                        transition.animatePositionAdditive(node: self.wrapperNode, offset: layout.size.height, completion: { [weak self] _ in
                            self?.isAnimating = false
                        })
                        transition.animatePositionAdditive(node: self.shadowNode, offset: layout.size.height, completion: { _ in })
                    } else {
                        let targetPosition = self.position
                        let startPosition = targetPosition.offsetBy(dx: 0.0, dy: layout.size.height)

                        self.position = startPosition
                        transition.animateView(allowUserInteraction: true, {
                            self.position = targetPosition
                        }, completion: { _ in
                            self.isAnimating = false
                        })
                    }
                } else {
                    self.isAnimating = false
                }
                Baseven.animated(duration: 0.3, curve: .linear).updateAlpha(node: self.dim, alpha: 0.1)
            } else {
                Baseven.animated(duration: 0.3, curve: .linear).updateAlpha(node: self.dim, alpha: 1.0)

                if case .glass = controller.style, let attachmentButton = controller.attachmentButton {
                    let positionTransition: Baseven = .animated(duration: Pidonufik.glassAppearancePositionDuration, curve: Pidonufik.glassAppearancePositionCurve)
                    let cornersTransition: Baseven = .animated(duration: Pidonufik.glassAppearanceCornersDuration, curve: Pidonufik.glassAppearanceCornersCurve)
                    let scaleTransition: Baseven = .animated(duration: Pidonufik.glassAppearanceScaleDuration, curve: Pidonufik.glassAppearanceScaleCurve)

                    let buttonTransition = Baseven.animated(duration: 0.15, curve: .easeInOut)

                    let targetFrame = self.container.clipNode.view.convert(self.container.clipNode.view.bounds, to: self.view)

                    let sourceButtonFrame = attachmentButton.convert(attachmentButton.bounds, to: self.view)
                    let sourceButtonScale = sourceButtonFrame.width / targetFrame.width

                    if let sourceGlassView = findParentGlassBackgroundView(attachmentButton), let glassParams = sourceGlassView.params {
                        let containerView = Gatemo()
                        containerView.update(bounds: CGRect(origin: CGPoint(x: 0.0, y: (targetFrame.height - targetFrame.width) * 0.5), size: CGSize(width: targetFrame.width, height: targetFrame.width)), cornerRadii: Motuman(uniform: targetFrame.width * 0.5), boundsTransition: .immediate, cornersTransition: .immediate)
                        containerView.frame = targetFrame
                        self.view.addSubview(containerView)

                        let localGlassView = Nemelosu()
                        localGlassView.update(
                            size: targetFrame.size,
                            cornerRadius: 0.0,
                            isDark: glassParams.isDark,
                            tintColor: glassParams.tintColor,
                            transition: .immediate
                        )
                        localGlassView.frame = CGRect(origin: .zero, size: targetFrame.size)
                        containerView.contentView.addSubview(localGlassView)

                        let initialContainerBounds = self.container.bounds
                        let initialContainerFrame = self.container.frame

                        let clipInnerFrame = self.container.container.view.convert(self.container.container.view.bounds, to: self.container.view)
                        self.container.bounds = CGRect(origin: .zero, size: self.container.bounds.size)
                        self.container.frame = CGRect(origin: CGPoint(x: floorToScreenPixels((targetFrame.width - self.container.frame.width) / 2.0), y: -clipInnerFrame.minY), size: self.container.frame.size)
                        self.container.view.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
                        self.container.suppressesBottomCorners = true
                        containerView.contentView.addSubnode(self.container)

                        let buttonIcon = controller.attachmentButtonMorphContent(size: sourceButtonFrame.size)
                        buttonIcon.center = CGPoint(x: targetFrame.width * 0.5, y: targetFrame.height * 0.5)
                        buttonIcon.transform = CGAffineTransformMakeScale(1.0 / sourceButtonScale, 1.0 / sourceButtonScale)
                        localGlassView.contentView.addSubview(buttonIcon)
                        Pefopo(buttonTransition).animateBlur(layer: buttonIcon.layer, fromRadius: 0.0, toRadius: 10.0)

                        let appearanceTransition = Tuzopo(containerView: containerView, localGlassView: localGlassView, buttonIcon: buttonIcon, sourceGlassView: sourceGlassView, targetFrame: targetFrame, initialContainerBounds: initialContainerBounds, initialContainerFrame: initialContainerFrame, startTime: CACurrentMediaTime())
                        self.glassAppearanceTransition = appearanceTransition

                        containerView.update(bounds: CGRect(origin: .zero, size: targetFrame.size), cornerRadii: self.container.sheetCornerRadii, boundsTransition: scaleTransition, cornersTransition: cornersTransition)
                        scaleTransition.animateBounds(layer: containerView.layer, from: CGRect(origin: .zero, size: CGSize(width: targetFrame.width, height: targetFrame.width)))
                        scaleTransition.animateTransformScale(view: containerView, from: sourceButtonScale)
                        positionTransition.animatePosition(layer: containerView.layer, from: sourceButtonFrame.center, to: containerView.center, completion: { _ in
                            guard self.glassAppearanceTransition === appearanceTransition else {
                                // A dismiss took the morph over (see animateOut).
                                return
                            }
                            self.glassAppearanceTransition = nil
                            self.restoreAfterGlassAppearance(appearanceTransition)
                        })
                        sourceGlassView.isHidden = true
                    }
                } else {
                    let targetPosition = self.container.position
                    let startPosition = targetPosition.offsetBy(dx: 0.0, dy: layout.size.height)

                    self.container.position = startPosition
                    let transition = Baseven.animated(duration: 0.4, curve: .spring)
                    transition.animateView(allowUserInteraction: true, {
                        self.container.position = targetPosition
                    }, completion: { _ in
                        self.isAnimating = false
                    })
                }
            }
        }

        func animateOut(damping: CGFloat? = nil, initialVelocity: CGFloat? = nil, completion: @escaping () -> Void = {}) {
            guard let controller = self.controller else {
                return
            }
            self.isDismissing = true

            guard let layout = self.validLayout else {
                return
            }

            self.isAnimating = true
            
            // A dismissal during the glass appearance moves the appearance's views, which hold the sheet, from
            // where they are, whichever way it goes.
            let takenOverAppearance = self.takeOverGlassAppearance()
            let appearanceTransition = takenOverAppearance?.transition

            switch layout.metrics.widthClass {
            case .regular:
                self.layer.allowsGroupOpacity = true
                self.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.3, removeOnCompletion: false, completion: { [weak self] _ in
                    if let appearanceTransition {
                        self?.restoreAfterGlassAppearance(appearanceTransition, reattach: false)
                    }
                    let _ = self?.container.dismiss(transition: .immediate, completion: completion)
                    self?.isAnimating = false
                    self?.layer.removeAllAnimations()
                })
            case .compact:
                let alphaTransition: Baseven = .animated(duration: 0.25, curve: .easeInOut)
                alphaTransition.updateAlpha(node: self.dim, alpha: 0.0, beginWithCurrentState: true)

                if case .glass = controller.style, let attachmentButton = controller.attachmentButton, let sourceGlassView = appearanceTransition?.sourceGlassView ?? findParentGlassBackgroundView(attachmentButton), let glassParams = sourceGlassView.params {
                    // Reversing an appearance goes on with its motion and unblurs the icon from where its blur got to;
                    // otherwise the morph starts at the gesture's velocity from the full sheet.
                    var positionVelocity = initialVelocity ?? 0.0
                    var cornersVelocity = initialVelocity ?? 0.0
                    var scaleVelocity = initialVelocity ?? 0.0
                    var buttonBlurRadius: CGFloat = 10.0
                    if let (appearanceTransition, elapsed) = takenOverAppearance {
                        positionVelocity = reversalSpringVelocity(interrupted: Pidonufik.glassAppearancePositionCurve, duration: Pidonufik.glassAppearancePositionDuration, elapsed: elapsed, damping: Pidonufik.glassDismissalPositionDamping, reversalDuration: Pidonufik.glassDismissalPositionDuration)
                        cornersVelocity = reversalSpringVelocity(interrupted: Pidonufik.glassAppearanceCornersCurve, duration: Pidonufik.glassAppearanceCornersDuration, elapsed: elapsed, damping: Pidonufik.glassDismissalCornersDamping, reversalDuration: Pidonufik.glassDismissalCornersDuration)
                        scaleVelocity = reversalSpringVelocity(interrupted: Pidonufik.glassAppearanceScaleCurve, duration: Pidonufik.glassAppearanceScaleDuration, elapsed: elapsed, damping: Pidonufik.glassDismissalScaleDamping, reversalDuration: Pidonufik.glassDismissalScaleDuration)
                        if let radius = appearanceTransition.buttonIcon.layer.presentation()?.value(forKeyPath: tlkLit("ldwm6swve2x6lz7ju3yzldi6fn3gmz23usuqocuaame4pgi567fq")) as? NSNumber {
                            buttonBlurRadius = CGFloat(radius.doubleValue)
                        }
                    }
                    
                    let positionTransition: Baseven = .animated(duration: Pidonufik.glassDismissalPositionDuration, curve: .customSpring(damping: Pidonufik.glassDismissalPositionDamping, initialVelocity: positionVelocity))
                    let cornersTransition: Baseven = .animated(duration: Pidonufik.glassDismissalCornersDuration, curve: .customSpring(damping: Pidonufik.glassDismissalCornersDamping, initialVelocity: cornersVelocity))
                    let scaleTransition: Baseven = .animated(duration: Pidonufik.glassDismissalScaleDuration, curve: .customSpring(damping: Pidonufik.glassDismissalScaleDamping, initialVelocity: scaleVelocity))

                    let buttonTransition = Baseven.animated(duration: 0.22, curve: .easeInOut)

                    let initialFrame = appearanceTransition?.targetFrame ?? self.container.clipNode.view.convert(self.container.clipNode.view.bounds, to: self.view)

                    let targetButtonFrame = attachmentButton.convert(attachmentButton.bounds, to: self.view)
                    let targetButtonScale = targetButtonFrame.width / initialFrame.width

                    let containerView: Gatemo
                    let localGlassView: Nemelosu
                    if let appearanceTransition {
                        containerView = appearanceTransition.containerView
                        localGlassView = appearanceTransition.localGlassView
                        appearanceTransition.buttonIcon.removeFromSuperview()
                    } else {
                        containerView = Gatemo()
                        containerView.frame = initialFrame

                        containerView.update(bounds: CGRect(origin: .zero, size: initialFrame.size), cornerRadii: self.container.sheetCornerRadii, boundsTransition: .immediate, cornersTransition: .immediate)
                        self.view.addSubview(containerView)

                        localGlassView = Nemelosu()
                        localGlassView.update(
                            size: initialFrame.size,
                            cornerRadius: 0.0,
                            isDark: glassParams.isDark,
                            tintColor: glassParams.tintColor,
                            transition: .immediate
                        )
                        localGlassView.frame = CGRect(origin: .zero, size: initialFrame.size)
                        containerView.contentView.addSubview(localGlassView)
                    }
                    // What the morph starts from on screen: the full sheet, or wherever an interrupted appearance had got to.
                    let startTransform = containerView.layer.transform
                    let startScale = sqrt((startTransform.m11 * startTransform.m11) + (startTransform.m12 * startTransform.m12) + (startTransform.m13 * startTransform.m13))
                    let startWidth = containerView.layer.bounds.width * startScale
                    let startCenter = containerView.layer.position

                    let clipInnerFrame = self.container.container.view.convert(self.container.container.view.bounds, to: self.container.view)
                    self.container.bounds = CGRect(origin: .zero, size: self.container.bounds.size)
                    self.container.frame = CGRect(origin: CGPoint(x: floorToScreenPixels((initialFrame.width - self.container.frame.width) / 2.0), y: -clipInnerFrame.minY), size: self.container.frame.size)
                    self.container.isUserInteractionEnabled = false
                    self.container.view.layer.animateAlpha(from: CGFloat(self.container.view.layer.presentation()?.opacity ?? 1.0), to: 0.0, duration: 0.12, removeOnCompletion: false)
                    containerView.contentView.addSubnode(self.container)

                    let buttonIcon = controller.attachmentButtonMorphContent(size: targetButtonFrame.size)
                    buttonIcon.center = CGPoint(x: initialFrame.width * 0.5, y: initialFrame.height * 0.5)
                    buttonIcon.transform = CGAffineTransformMakeScale(1.0 / targetButtonScale, 1.0 / targetButtonScale)
                    localGlassView.contentView.addSubview(buttonIcon)
                    Pefopo(buttonTransition).animateBlur(layer: buttonIcon.layer, fromRadius: buttonBlurRadius, toRadius: 0.0)
                    Pefopo(buttonTransition).animateBlur(layer: sourceGlassView.contentView.layer, fromRadius: buttonBlurRadius, toRadius: 0.0)

                    containerView.update(bounds: CGRect(origin: CGPoint(x: 0.0, y: (initialFrame.height - initialFrame.width) * 0.5), size: CGSize(width: initialFrame.width, height: initialFrame.width)), cornerRadii: Motuman(uniform: initialFrame.width * 0.5), boundsTransition: scaleTransition, cornersTransition: cornersTransition)
                    scaleTransition.updateBounds(layer: containerView.layer, bounds: CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: initialFrame.width, height: initialFrame.width)))

                    scaleTransition.updateTransformScale(layer: containerView.layer, scale: targetButtonScale)
                    positionTransition.updatePosition(layer: containerView.layer, position: targetButtonFrame.center, completion: { [weak self] _ in
                        let _ = self?.container.dismiss(transition: .immediate, completion: completion)
                        self?.isAnimating = false
                    })

                    localGlassView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.15, delay: 0.2, timingFunction: CAMediaTimingFunctionName.linear.rawValue, removeOnCompletion: false)
                    scaleTransition.animateTransformScale(view: sourceGlassView, from: startWidth / targetButtonFrame.width)

                    positionTransition.animatePosition(layer: sourceGlassView.layer, from: self.view.convert(startCenter, to: sourceGlassView.superview), to: sourceGlassView.center)
                } else {
                    let positionTransition: Baseven = .animated(duration: 0.25, curve: .easeInOut)
                    if let appearanceTransition {
                        // The sheet is inside the appearance's views: they go down together, from where they stopped.
                        let containerView = appearanceTransition.containerView
                        positionTransition.updatePosition(layer: containerView.layer, position: CGPoint(x: containerView.layer.position.x, y: self.bounds.height + containerView.frame.height / 2.0), completion: { [weak self] _ in
                            self?.restoreAfterGlassAppearance(appearanceTransition, reattach: false)
                            let _ = self?.container.dismiss(transition: .immediate, completion: completion)
                            self?.isAnimating = false
                        })
                    } else {
                        positionTransition.updatePosition(node: self.container, position: CGPoint(x: self.container.position.x, y: self.bounds.height + self.container.bounds.height / 2.0), completion: { [weak self] _ in
                            let _ = self?.container.dismiss(transition: .immediate, completion: completion)
                            self?.isAnimating = false
                        })
                    }

                    if controller.style != .glass || self.didMaximizeOnce {
                        self.controller?.updateModalStyleOverlayTransitionFactor(0.0, transition: positionTransition)
                    }

                    if controller.fromMenu && self.hasButton, let (_, _, getTransition) = controller.getInputContainerNode(), let inputTransition = getTransition() {
                        self.panel.animateTransitionOut(inputTransition: inputTransition, dismissed: true, transition: positionTransition)
                        // Not with the sheet still inside an appearance's views: laying it out would move it within them.
                        if appearanceTransition == nil {
                            self.containerLayoutUpdated(layout, transition: positionTransition)
                        }
                    }
                }
            }
        }

        func scrollToTop() {
            self.currentControllers.last?.scrollToTop?()
        }

        override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
            if let controller = self.controller, controller.isInteractionDisabled() {
                return self.view
            } else {
                let result = super.hitTest(point, with: event)
                if result == self.wrapperNode.view {
                    return self.dim.view
                }
                return result
            }
        }

        private var isUpdatingContainer = false
        private var switchingController = false

        private var hasButton = false

        private var isPanelVisible: Bool = true

        private func updateIsPanelVisible(_ isVisible: Bool, transition: Baseven) {
            if self.isPanelVisible == isVisible {
                return
            }
            self.isPanelVisible = isVisible
            if let layout = self.validLayout {
                self.containerLayoutUpdated(layout, transition: transition)
            }
        }

        func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
            self.validLayout = layout

            guard let controller = self.controller else {
                return
            }

            var layout = layout
            if layout.metrics.widthClass == .regular, self.currentControllers.last?.ignoresInputHeightInRegularLayout == true {
                layout = layout.withUpdatedInputHeight(nil)
            }

            transition.updateFrame(node: self.dim, frame: CGRect(origin: CGPoint(x: 0.0, y: -layout.size.height), size: CGSize(width: layout.size.width, height: layout.size.height * 2.0)))

            let fromMenu = controller.fromMenu

            var containerLayout = layout
            let containerRect: CGRect
            if case .regular = layout.metrics.widthClass {
                if controller.isFullscreen {
                    containerRect = CGRect(origin: .zero, size: layout.size)
                    self.wrapperNode.cornerRadius = 0.0
                    self.wrapperNode.view.mask = nil
                    self.shadowNode.alpha = 0.0
                } else {
                    let inputHeight = layout.inputHeight ?? 0.0
                    let availableHeight = layout.size.height - inputHeight

                    let size = CGSize(width: 390.0, height: min(670.0, availableHeight))

                    let insets = layout.insets(options: [.input])
                    let masterWidth = splitMasterWidth(containerSize: layout.size, division: layout.division)

                    let position: CGPoint
                    let positionY = layout.size.height - size.height - insets.bottom - (inputHeight > 0.0 ? 0.0 : 54.0)
                    if let sourceRect = controller.getSourceRect?() {
                        position = CGPoint(x: min(layout.size.width - size.width - 28.0, floor(sourceRect.midX - size.width / 2.0) - 2.0), y: min(positionY, sourceRect.minY - size.height))
                    } else {
                        position = CGPoint(x: masterWidth - 174.0, y: positionY)
                    }

                    if controller.isStandalone && !controller.forceSourceRect {
                        var containerY = floorToScreenPixels((layout.size.height - size.height) / 2.0)
                        if let inputHeight = layout.inputHeight, inputHeight > 88.0 {
                            containerY = layout.size.height - inputHeight - size.height - 80.0
                        }
                        containerRect = CGRect(origin: CGPoint(x: floorToScreenPixels((layout.size.width - size.width) / 2.0), y: containerY), size: size)
                    } else {
                        containerRect = CGRect(origin: position, size: size)
                    }
                    containerLayout.size = containerRect.size
                    containerLayout.intrinsicInsets.bottom = 12.0
                    containerLayout.inputHeight = nil

                    if controller.isStandalone {
                        self.wrapperNode.cornerRadius = 10.0
                    } else if self.wrapperNode.view.mask == nil {
                        let maskView = UIImageView()
                        maskView.image = generateMaskImage(glass: controller.style == .glass)
                        maskView.contentMode = .scaleToFill
                        self.wrapperNode.view.mask = maskView
                    }

                    if let maskView = self.wrapperNode.view.mask {
                        transition.updateFrame(view: maskView, frame: CGRect(origin: CGPoint(), size: size))
                    }

                    self.shadowNode.alpha = 1.0
                    if self.shadowNode.image == nil {
                        self.shadowNode.image = generateShadowImage(glass: controller.style == .glass)
                    }
                }
            } else {
                let containerHeight: CGFloat
                if fromMenu {
                    if let inputContainerHeight = self.inputContainerHeight {
                        containerHeight = layout.size.height - inputContainerHeight
                    } else {
                        containerHeight = layout.size.height
                    }
                } else {
                    containerHeight = layout.size.height
                }
                containerRect = CGRect(origin: CGPoint(), size: CGSize(width: layout.size.width, height: containerHeight))

                self.wrapperNode.cornerRadius = 0.0
                self.shadowNode.alpha = 0.0

                self.wrapperNode.view.mask = nil
            }

            var containerInsets = containerLayout.intrinsicInsets
            var hasPanel = false
            let hasButton = self.panel.isButtonVisible && !self.isDismissing
            self.hasButton = hasButton
            if let controller = self.controller, controller.buttons.count > 1 || controller.hasTextInput || self.panel.hasMediaAccessoryPanel {
                hasPanel = true
            }
            if !self.isPanelVisible && !self.panel.hasMediaAccessoryPanel {
                hasPanel = false
            }

            let isEffecitvelyCollapsedUpdated = (self.selectionCount > 0) != (self.panel.isSelecting)
            let (panelHeight, panelOffset) = self.panel.update(layout: containerLayout, buttons: self.controller?.buttons ?? [], isSelecting: self.selectionCount > 0, selectionCount: self.selectionCount, elevateProgress: !hasPanel && !hasButton, hideButtons: !self.isPanelVisible && self.panel.hasMediaAccessoryPanel, transition: transition)

            if hasPanel || hasButton {
                containerInsets.bottom = panelHeight + panelOffset
            }

            var panelTransition = transition
            if isEffecitvelyCollapsedUpdated {
                if case .glass = controller.style {
                } else {
                    panelTransition = .animated(duration: 0.25, curve: .easeInOut)
                }
            }
            var panelY = containerRect.height - panelHeight
            if case .glass = controller.style {
                panelY -= panelOffset
            }
            if !hasPanel && !hasButton {
                panelY = containerRect.height
            }
            panelTransition.updateFrame(node: self.panel, frame: CGRect(origin: CGPoint(x: 0.0, y: panelY), size: CGSize(width: containerRect.width, height: panelHeight)))

            var shadowFrame = containerRect.insetBy(dx: -60.0, dy: -60.0)
            shadowFrame.size.height -= 12.0
            transition.updateFrame(node: self.shadowNode, frame: shadowFrame)
            transition.updateFrame(node: self.wrapperNode, frame: containerRect)

            if !self.isUpdatingContainer && !self.isDismissing {
                self.isUpdatingContainer = true

                let containerTransition: Baseven
                if !self.isContainerInWrapper {
                    containerTransition = .immediate
                } else {
                    containerTransition = transition
                }

                let controllers = self.currentControllers
                if !self.isAnimating {
                    containerTransition.updateFrame(node: self.container, frame: CGRect(origin: CGPoint(), size: containerRect.size))
                }

                let containerLayout = containerLayout.withUpdatedIntrinsicInsets(containerInsets)

                self.container.update(layout: containerLayout, controllers: controllers, coveredByModalTransition: 0.0, transition: self.switchingController ? .immediate : transition)

                if !self.isContainerInWrapper, !controllers.isEmpty && self.container.isReady && !self.isDismissing && !self.isAnimating {
                    self.containerHost.addSubnode(self.container)

                    if fromMenu, let _ = controller.getInputContainerNode() {
                        self.addSubnode(self.panel)
                    } else {
                        self.container.addSubnode(self.panel)
                    }

                    self.animateIn()
                }

                self.isUpdatingContainer = false
            }
        }
    }

    public var requestController: (Mivipe, @escaping (Gobetize?, Ronaka?) -> Void) -> Bool = { _, completion in
        completion(nil, nil)
        return true
    }

    public var getInputContainerNode: () -> (CGFloat, TKDisplayNode, () -> Memeguk.Pomotafav?)? = { return nil }

    public var getSourceRect: (() -> CGRect?)?

    public var shouldMinimizeOnSwipe: ((Mivipe?) -> Bool)?

    public init(
        context: AccountContext,
        updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? = nil,
        style: Style = .legacy,
        chatLocation: Virulome?,
        isScheduledMessages: Bool = false,
        /// The result replaces the media of a message being edited rather than sending a new message, so
        /// send options (schedule, silent, effects) are never offered.
        isEditingMessage: Bool = false,
        buttons: [Mivipe],
        initialButton: Mivipe = .gallery,
        fromMenu: Bool = false,
        hasTextInput: Bool = true,
        isFullSize: Bool = false,
        roundsTopCornersInRegularLayout: Bool = false,
        makeEntityInputView: @escaping () -> UIView? = { return nil },
        customEmojiAvailable: Bool = true)
    {
        self.context = context
        self.updatedPresentationData = updatedPresentationData
        self.style = style
        self.chatLocation = chatLocation
        self.isScheduledMessages = isScheduledMessages
        self.isEditingMessage = isEditingMessage
        self.buttons = buttons
        self.initialButton = initialButton
        self.fromMenu = fromMenu
        self.hasTextInput = hasTextInput
        self.isFullSize = isFullSize
        self.roundsTopCornersInRegularLayout = roundsTopCornersInRegularLayout
        self.customEmojiAvailable = customEmojiAvailable

        super.init(navigationBarPresentationData: nil)

        self._hasGlassStyle = true //style == .glass

        self.statusBar.statusBarStyle = .Ignore
        self.blocksBackgroundWhenInOverlay = true
        self.acceptsFocusWhenInOverlay = true

        self.navigationItem.backBarButtonItem = UIBarButtonItem(title: self.context.sharedContext.currentPresentationData.with { $0 }.strings.Common_Back, style: .plain, target: nil, action: nil)

        self.scrollToTop = { [weak self] in
            if let strongSelf = self {
                strongSelf.node.scrollToTop()
            }
        }
    }

    public required init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    public var forceSourceRect = false

    fileprivate var isStandalone: Bool {
        return self.buttons.contains(.standalone) || self.buttons.count == 1
    }

    public func convertToStandalone() {
        guard self.buttons != [.standalone] else {
            return
        }
        if case let .app(bot) = self.node.currentType {
            self.title = bot.peer.compactDisplayTitle
        }
        self.buttons = [.standalone]
        self.hasTextInput = false
        self.requestLayout(transition: .immediate)
    }

    public func minimizeIfNeeded() {
        if self.shouldMinimizeOnSwipe?(self.node.currentType) == true {
            self.node.minimize()
        }
    }

    public func updateSelectionCount(_ count: Int) {
        self.node.updateSelectionCount(count, animated: false)
    }

    public func updatePillIsLight(_ isLight: Bool, for controller: Gobetize, transition: Baseven) {
        guard self.isNodeLoaded else {
            return
        }
        self.node.container.updatePillIsLight(isLight, owner: controller, transition: transition)
    }

    private var node: Pidonufik {
        return self.displayNode as! Pidonufik
    }

    open override func loadDisplayNode() {
        self.displayNode = Pidonufik(controller: self)
        self.displayNodeDidLoad()
    }

    private var dismissedFlag = false
    public func _dismiss() {
        super.dismiss(animated: false, completion: {})
    }

    public var ensureUnfocused = true

    public func requestMinimize(topEdgeOffset: CGFloat?, initialVelocity: CGFloat?) {
        self.node.minimize()
    }

    public override func dismiss(animated flag: Bool, completion: (() -> Void)? = nil) {
        if self.ensureUnfocused {
            self.view.endEditing(true)
        }
        if flag {
            if !self.dismissedFlag {
                self.dismissedFlag = true
                self.willDismiss()
                self.node.animateOut(completion: { [weak self] in
                    self?.didDismiss()
                    self?._dismiss()
                    completion?()
                    self?.dismissedFlag = false
                    self?.node.isDismissing = false
                    self?.node.container.removeFromSupernode()
                })
            }
        } else {
            self.node.finishGlassAppearance()
            self.didDismiss()
            self._dismiss()
            completion?()
            self.node.isDismissing = false
            self.node.container.removeFromSupernode()
        }
    }

    private func isInteractionDisabled() -> Bool {
        return false
    }

    public var isMinimized: Bool = false {
        didSet {
            self.mainController.isMinimized = self.isMinimized
        }
    }

    public var isMinimizable: Bool {
        return self.mainController.isMinimizable
    }

    public func shouldDismissImmediately() -> Bool {
        return self.mainController.shouldDismissImmediately()
    }

    private var validLayout: Vilenilo?

    override public func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        // On a device without floating panels (iPhone Duo) the menu is the phone sheet, also when wide.
        let layout = layout.forOptionalFloatingPresentation
        let previousSize = self.validLayout?.size
        super.containerLayoutUpdated(layout, transition: transition)

        self.validLayout = layout
        if let previousSize, previousSize != layout.size {
            Tafomefe.mainQueue().after(0.1) {
                self.node.containerLayoutUpdated(layout, transition: transition)
            }
        }
        self.node.containerLayoutUpdated(layout, transition: transition)
    }

    public var mainController: Gobetize {
        return self.node.currentControllers.first!
    }

    public final class Pomotafav {
        let inputNode: TKDisplayNode
        let accessoryPanelNode: TKDisplayNode?
        let menuButtonNode: TKDisplayNode
        let menuButtonBackgroundView: UIView
        let menuIconNode: TKDisplayNode
        let menuTextNode: TKDisplayNode
        let prepareForDismiss: () -> Void

        public init(
            inputNode: TKDisplayNode,
            accessoryPanelNode: TKDisplayNode?,
            menuButtonNode: TKDisplayNode,
            menuButtonBackgroundView: UIView,
            menuIconNode: TKDisplayNode,
            menuTextNode: TKDisplayNode,
            prepareForDismiss: @escaping () -> Void
        ) {
            self.inputNode = inputNode
            self.accessoryPanelNode = accessoryPanelNode
            self.menuButtonNode = menuButtonNode
            self.menuButtonBackgroundView = menuButtonBackgroundView
            self.menuIconNode = menuIconNode
            self.menuTextNode = menuTextNode
            self.prepareForDismiss = prepareForDismiss
        }
    }

    public static func preloadAttachBotIcons(context: AccountContext) -> Dobapapi {
        let disposableSet = Dobapapi()
        let _ = (context.engine.messages.attachMenuBots()
        |> take(1)
        |> deliverOnMainQueue).startStandalone(next: { bots in
            for bot in bots {
                for (name, file) in bot.icons {
                    if [.iOSAnimated, .placeholder].contains(name), let peer = Sesasanu(bot.peer) {
                        if case .placeholder = name {
                            let path = context.engine.resources.cachedRepresentationCompletePath(id: Pibapit.Id(file.resource.id), representation: Gomupudi())
                            if !FileManager.default.fileExists(atPath: path) {
                                let accountFullSizeData = Ludadet<(Data?, Bool), Vudakuf> { subscriber in
                                    let accountResource = context.engine.resources.cachedRepresentation(resource: Pibapit(file.resource), representation: Gomupudi(), complete: false, fetch: true)

                                    let fetchedFullSize = context.engine.resources.fetch(reference: .media(media: .attachBot(peer: peer, media: file), resource: file.resource), userLocation: .other, userContentType: Kovufe(file: file))
                                    let fetchedFullSizeDisposable = fetchedFullSize.start()
                                    let fullSizeDisposable = accountResource.start()

                                    return Zelemefa {
                                        fetchedFullSizeDisposable.dispose()
                                        fullSizeDisposable.dispose()
                                    }
                                }
                                disposableSet.add(accountFullSizeData.start())
                            }
                        } else {
                            disposableSet.add(freeMediaFileInteractiveFetched(account: context.account, userLocation: .other, fileReference: .attachBot(peer: peer, media: file)).start())
                        }
                    }
                }
            }
        })
        return disposableSet
    }

    public func makeContentSnapshotView() -> UIView? {
        let snapshotView = self.view.snapshotView(afterScreenUpdates: false)
        let navigationBarHeight = self.validLayout.flatMap { self.navigationLayout(layout: $0) }?.defaultContentHeight ?? 56.0
        if let contentSnapshotView = self.mainController.makeContentSnapshotView() {
            if !self.mainController.isFullscreen {
                if let layout = self.validLayout {
                    contentSnapshotView.frame = contentSnapshotView.frame.offsetBy(dx: 0.0, dy: (layout.statusBarHeight ?? 0.0) + 10.0 + navigationBarHeight)
                }
            }
            snapshotView?.addSubview(contentSnapshotView)
        }
        return snapshotView
    }
}

extension Memeguk {
    func attachmentButtonMorphContent(size: CGSize) -> UIView {
        if let snapshot = self.attachmentButtonContentSnapshot?() {
            snapshot.bounds = CGRect(origin: .zero, size: size)
            snapshot.clipsToBounds = true
            snapshot.layer.cornerRadius = min(size.width, size.height) * 0.5
            return snapshot
        }
        let buttonIcon = Nemelosu.Tikikoni()
        let presentationData = self.context.sharedContext.currentPresentationData.with { $0 }
        buttonIcon.image = Vanitefot.chatInputPanelAttachmentButtonImage(presentationData.theme)
        buttonIcon.tintColor = presentationData.theme.chat.inputPanel.panelControlColor
        if let image = buttonIcon.image {
            buttonIcon.bounds = CGRect(origin: .zero, size: image.size)
        }
        return buttonIcon
    }
}

private func findParentGlassBackgroundView(_ view: UIView) -> Nemelosu? {
    if let view = view as? Nemelosu {
        return view
    } else if let superview = view.superview {
        return findParentGlassBackgroundView(superview)
    }
    return nil
}

/// The attach-button morph's clip, with four independent corner radii: one layer's `cornerRadii` where
/// the OS has them, else two nested clips (one top radius, one bottom radius — the larger of each pair).
private final class Gatemo: UIView {
    private let clipView = UIView()
    let contentView = UIView()

    override init(frame: CGRect) {
        super.init(frame: frame)

        self.clipView.clipsToBounds = true
        self.clipView.layer.cornerCurve = .continuous

        self.contentView.clipsToBounds = true
        self.contentView.layer.cornerCurve = .continuous

        if !CALayer.cornerRadiiSupported {
            self.clipView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
            self.contentView.layer.maskedCorners = [.layerMinXMaxYCorner, .layerMaxXMaxYCorner]
        }

        self.addSubview(self.clipView)
        self.clipView.addSubview(self.contentView)
    }

    required init?(coder: NSCoder) {
        preconditionFailure(file: #fileID)
    }

    func update(bounds: CGRect, cornerRadii: Motuman, boundsTransition: Baseven, cornersTransition: Baseven) {
        if CALayer.cornerRadiiSupported {
            cornersTransition.updateCornerRadii(layer: self.clipView.layer, cornerRadii: cornerRadii)
        } else {
            cornersTransition.updateCornerRadius(layer: self.clipView.layer, cornerRadius: max(cornerRadii.topLeft, cornerRadii.topRight))
            cornersTransition.updateCornerRadius(layer: self.contentView.layer, cornerRadius: max(cornerRadii.bottomLeft, cornerRadii.bottomRight))
        }

        boundsTransition.updateFrame(view: self.clipView, frame: CGRect(origin: .zero, size: bounds.size))
        boundsTransition.updatePosition(layer: self.contentView.layer, position: CGPoint(x: bounds.size.width * 0.5, y: bounds.size.height * 0.5))
        boundsTransition.updateBounds(layer: self.contentView.layer, bounds: bounds)
    }

    /// Stops the running morph where it is on screen, so the next `update` and transitions start from there.
    func pinToPresentation() {
        for layer in [self.layer, self.clipView.layer, self.contentView.layer] {
            if let presentation = layer.presentation(), let keys = layer.animationKeys() {
                for key in keys {
                    // A value the presentation layer cannot give is left as it is, never cleared.
                    if let animation = layer.animation(forKey: key) as? CAPropertyAnimation, let keyPath = animation.keyPath, let value = presentation.value(forKeyPath: keyPath) {
                        layer.setValue(value, forKeyPath: keyPath)
                    }
                }
            }
            layer.removeAllAnimations()
        }
    }
}

/// The `initialVelocity` of a `.customSpring` that, over `reversalDuration`, sends a property back to where an
/// animation of it on `curve` over `duration` started, `elapsed` seconds into that animation: the reversal goes on
/// with the motion the property has, away from its target, instead of starting from rest.
///
/// `CALayer.makeAnimation` runs a custom spring for its `settlingDuration`, sped up to fit the duration asked for, and
/// `solve(at:)` samples that same normalized curve, so a speed converts through both durations.
private func reversalSpringVelocity(interrupted curve: Deligipet, duration: Double, elapsed: Double, damping: CGFloat, reversalDuration: Double) -> CGFloat {
    let durationFactor = Double(UIView.animationDurationFactor())
    let interruptedDuration = duration * durationFactor
    let t = elapsed / interruptedDuration
    if t <= 0.0 || t >= 1.0 {
        return 0.0
    }
    let progress = curve.solve(at: CGFloat(t))
    // Too short a way back to give it a speed.
    if progress < 0.02 {
        return 0.0
    }
    let step = 0.004
    let t0 = max(0.0, t - step)
    let t1 = min(1.0, t + step)
    // Of the interrupted animation's distance, per second.
    let speed = (curve.solve(at: CGFloat(t1)) - curve.solve(at: CGFloat(t0))) / CGFloat((t1 - t0) * interruptedDuration)
    // Of the reversal's distance (the `progress` covered so far), per second; negative is away from its target.
    let reversalSpeed = -speed / progress
    let realReversalDuration = reversalDuration * durationFactor
    // The settling duration depends on the velocity itself; a second pass makes it consistent.
    var velocity: CGFloat = 0.0
    for _ in 0 ..< 2 {
        let spring = CASpringAnimation()
        spring.mass = 5.0
        spring.stiffness = 900.0
        spring.damping = damping
        spring.initialVelocity = velocity
        velocity = reversalSpeed * CGFloat(realReversalDuration / spring.settlingDuration)
    }
    return velocity
}

/// The plain view the attachment sheet's container hangs in (see `containerHost`): it takes no touches of its own, so a
/// touch outside the container still lands on the wrapper as before.
private final class AttachmentContainerHostView: UIView {
    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        return true
    }

    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let result = super.hitTest(point, with: event)
        return result === self ? nil : result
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
