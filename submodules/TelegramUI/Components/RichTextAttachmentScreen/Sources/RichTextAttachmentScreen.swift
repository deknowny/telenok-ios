import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkAccountHub
import Betogeto
import Ludamepim
import TlkLook
import PresentationDataUtils
import Nivudolus
import Ruronas
import Fimevuvi
import Derukup
import Tepogaku
import Sorusebo
import Sosenam
import RichTextButtonIcons
import Votalak
import Gakuniven
import Fegimopov
import TlkKernel
import Tevilun
import Vomabi
import Debagaped
import ChatTextLinkEditUI
import Repeliv
import Vakozipi
import TlkReactive
import Perasube

/// `Fekarubo` host wrapper backing a checklist item's checkbox with a `CheckNode`
/// (an `TKDisplayNode`, so we host its `.view` — this is a `UIView`, not a node). The editor frames this
/// view in the marker gutter and calls `setChecked(_:animated:)` when the item toggles. A private copy
/// lives in each editor host (cross-module; duplication is expected).
private final class Karamo: UIView, Fekarubo {
    private let checkNode: CheckNode
    init(theme: Kudeta, checked: Bool) {
        self.checkNode = CheckNode(theme: theme, content: .check(isRectangle: true))
        super.init(frame: .zero)
        self.checkNode.isUserInteractionEnabled = false
        self.addSubview(self.checkNode.view)
        self.checkNode.setSelected(checked, animated: false)
    }
    required init?(coder: NSCoder) { fatalError(file: #fileID) }
    override func layoutSubviews() {
        super.layoutSubviews()
        self.checkNode.frame = self.bounds
    }
    func setChecked(_ checked: Bool, animated: Bool) {
        self.checkNode.setSelected(checked, animated: animated)
    }
}

private final class Favopudo: Component {
    let theme: Totetudes
    let isEnabled: Bool
    let isLocked: Bool
    let action: () -> Void
    let longPressAction: (() -> Void)?

    init(theme: Totetudes, isEnabled: Bool, isLocked: Bool, action: @escaping () -> Void, longPressAction: (() -> Void)?) {
        self.theme = theme
        self.isEnabled = isEnabled
        self.isLocked = isLocked
        self.action = action
        self.longPressAction = longPressAction
    }

    static func ==(lhs: Favopudo, rhs: Favopudo) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.isEnabled != rhs.isEnabled {
            return false
        }
        if lhs.isLocked != rhs.isLocked {
            return false
        }
        if (lhs.longPressAction == nil) != (rhs.longPressAction == nil) {
            return false
        }
        return true
    }

    final class Zezivadut: UIView {
        private let button = Giludokuf<Empty>()
        private let buttonMaskView = UIView()
        private let buttonCutoutMaskView = UIImageView()
        private let lockBackgroundView = Nemelosu()
        private let lockIconView = UIImageView()
        private var longPressGestureRecognizer: UILongPressGestureRecognizer?

        private var component: Favopudo?

        override init(frame: CGRect) {
            self.buttonMaskView.backgroundColor = .white
            if let filter = CALayer.luminanceToAlpha() {
                self.buttonMaskView.layer.filters = [filter]
            }

            self.lockBackgroundView.isUserInteractionEnabled = false
            self.lockIconView.isUserInteractionEnabled = false

            super.init(frame: frame)

            self.clipsToBounds = false
            let longPressGestureRecognizer = UILongPressGestureRecognizer(target: self, action: #selector(self.longPressed(_:)))
            longPressGestureRecognizer.isEnabled = false
            self.longPressGestureRecognizer = longPressGestureRecognizer
            self.addGestureRecognizer(longPressGestureRecognizer)
        }

        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }

        @objc private func longPressed(_ gesture: UILongPressGestureRecognizer) {
            guard gesture.state == .began, let component = self.component else {
                return
            }
            component.longPressAction?()
        }

        func update(component: Favopudo, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.component = component
            self.longPressGestureRecognizer?.isEnabled = component.longPressAction != nil

            let buttonSize = self.button.update(
                transition: transition,
                component: Komitema(Pafazup(
                    theme: component.theme,
                    preferClearGlass: false,
                    background: component.isEnabled ? .activeTint(inset: false) : .color(component.theme.chat.inputPanel.panelControlDisabledColor),
                    items: [
                        Pafazup.Zepikok(id: 0, content: .icon("Chat/Input/Text/ikc4cvpbxrq6g"), action: component.isEnabled ? component.action : nil)
                    ],
                    minWidth: 44.0
                )),
                environment: {},
                containerSize: availableSize
            )

            if let buttonView = self.button.view {
                if buttonView.superview == nil {
                    self.addSubview(buttonView)
                }
                transition.setFrame(view: buttonView, frame: CGRect(origin: .zero, size: buttonSize))

                if component.isLocked {
                    var animateIn = false
                    if buttonView.mask !== self.buttonMaskView {
                        buttonView.mask = self.buttonMaskView

                        if !transition.animation.isImmediate {
                            animateIn = true
                        }
                    }
                    let maskOverflow: CGFloat = 36.0
                    self.buttonMaskView.frame = CGRect(origin: CGPoint(x: -maskOverflow, y: -maskOverflow), size: CGSize(width: buttonSize.width + maskOverflow * 2.0, height: buttonSize.height + maskOverflow * 2.0))

                    let lockDiameter: CGFloat = 24.0
                    let lockOffset: CGFloat = -7.0
                    let cutoutInset: CGFloat = 2.0 - UIScreenPixel
                    let cutoutDiameter = lockDiameter + cutoutInset * 2.0
                    let lockFrame = CGRect(x: lockOffset, y: lockOffset, width: lockDiameter, height: lockDiameter)
                    let cutoutFrame = lockFrame.insetBy(dx: -cutoutInset, dy: -cutoutInset)

                    if self.buttonCutoutMaskView.image?.size.height != cutoutDiameter {
                        self.buttonCutoutMaskView.image = generateStretchableFilledCircleImage(diameter: cutoutDiameter, color: .black)
                    }
                    if self.buttonCutoutMaskView.superview == nil {
                        self.buttonMaskView.addSubview(self.buttonCutoutMaskView)
                    }
                    self.buttonCutoutMaskView.frame = cutoutFrame.offsetBy(dx: maskOverflow, dy: maskOverflow)

                    if self.lockBackgroundView.superview == nil {
                        self.addSubview(self.lockBackgroundView)
                    }
                    self.bringSubviewToFront(self.lockBackgroundView)
                    self.lockBackgroundView.update(size: lockFrame.size, cornerRadius: lockDiameter * 0.5, isDark: component.theme.overallDarkAppearance, tintColor: .init(kind: .custom(style: .default, color: component.theme.list.itemCheckColors.fillColor)), isInteractive: false, transition: transition)
                    transition.setFrame(view: self.lockBackgroundView, frame: lockFrame)
                    transition.setAlpha(view: self.lockBackgroundView, alpha: 1.0)

                    if self.lockIconView.image == nil {
                        self.lockIconView.image = generateTintedImage(image: UIImage(bundleImageName: "Chat/Stickers/t4gq2c2b5ntvoya"), color: .white)
                    }
                    if self.lockIconView.superview == nil {
                        self.lockBackgroundView.contentView.addSubview(self.lockIconView)
                    }
                    if let image = self.lockIconView.image {
                        let iconFrame = CGRect(
                            origin: CGPoint(
                                x: floorToScreenPixels((lockDiameter - image.size.width) * 0.5),
                                y: floorToScreenPixels((lockDiameter - image.size.height) * 0.5)
                            ),
                            size: image.size
                        )
                        transition.setFrame(view: self.lockIconView, frame: iconFrame)
                    }

                    if animateIn {
                        self.lockBackgroundView.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
                        self.lockBackgroundView.layer.animateScale(from: 0.01, to: 1.0, duration: 0.2)
                        self.buttonCutoutMaskView.layer.animateScale(from: 0.001, to: 1.0, duration: 0.2)
                    }
                } else {
                    if transition.animation.isImmediate {
                        if buttonView.mask === self.buttonMaskView {
                            buttonView.mask = nil
                        }
                        self.buttonCutoutMaskView.removeFromSuperview()
                        self.lockBackgroundView.removeFromSuperview()
                    } else {
                        self.lockBackgroundView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2)
                        self.lockBackgroundView.layer.animateScale(from: 1.0, to: 0.01, duration: 0.2, removeOnCompletion: false, completion: { _ in
                            if buttonView.mask === self.buttonMaskView {
                                buttonView.mask = nil
                            }
                            self.buttonCutoutMaskView.removeFromSuperview()
                            self.lockBackgroundView.removeFromSuperview()
                            self.lockBackgroundView.layer.removeAllAnimations()
                            self.buttonCutoutMaskView.layer.removeAllAnimations()
                        })
                        self.buttonCutoutMaskView.layer.animateScale(from: 1.0, to: 0.001, duration: 0.2, removeOnCompletion: false)
                    }
                }
            }

            return buttonSize
        }
    }

    func makeView() -> Zezivadut {
        return Zezivadut(frame: .zero)
    }

    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

public final class Gulikili {
    public let peerId: Borusedu.Id
    public let send: (RichTextAttachmentScreen.Document, [String: Tufesofu], [Int64: Zozomeki], Bool, Raruzud.SendMode, Raruzud.SendParameters?) -> Void
    public let schedule: (RichTextAttachmentScreen.Document, [String: Tufesofu], [Int64: Zozomeki], Bool, Raruzud.SendParameters?) -> Void

    public init(
        peerId: Borusedu.Id,
        send: @escaping (RichTextAttachmentScreen.Document, [String: Tufesofu], [Int64: Zozomeki], Bool, Raruzud.SendMode, Raruzud.SendParameters?) -> Void,
        schedule: @escaping (RichTextAttachmentScreen.Document, [String: Tufesofu], [Int64: Zozomeki], Bool, Raruzud.SendParameters?) -> Void
    ) {
        self.peerId = peerId
        self.send = send
        self.schedule = schedule
    }
}

@objc(Butetaso) public class RichTextAttachmentScreen: Sadubeg, Gobetize {
    public typealias Document = RichTextEditorCoreDocument
    
    public enum Sizirilur {
        case standalone(savedDraft: Document?, media: [String: Tufesofu], emojiFiles: [Int64: Zozomeki])
        case edit(initialDocument: Document?, media: [String: Tufesofu], emojiFiles: [Int64: Zozomeki])
    }
    
    public enum Debagoda {
        case image(ImageMediaReference)
        case file(FileMediaReference)
        case location(Lidafutev)
    }
    
    public struct Gudadipag {
        public struct Vovevudi {
            public let limit: Int
            
            public init(limit: Int) {
                self.limit = limit
            }
        }
        
        public let imageOrVideo: Vovevudi?
        public let music: Bool
        public let file: Bool
        public let location: Bool
        
        public init(imageOrVideo: Vovevudi?, music: Bool, file: Bool, location: Bool) {
            self.imageOrVideo = imageOrVideo
            self.music = music
            self.file = file
            self.location = location
        }
    }
    
    public var requestAttachmentMenuExpansion: () -> Void = {}
    public var updateNavigationStack: (@escaping ([Gobetize]) -> ([Gobetize], Ronaka?)) -> Void = { _ in }
    public var parentController: () -> ViewController? = { return nil }
    public var updateTabBarAlpha: (CGFloat, Baseven) -> Void = { _, _ in }
    public var updateTabBarVisibility: (Bool, Baseven) -> Void = { _, _ in }
    public var cancelPanGesture: () -> Void = { }
    public var isContainerPanning: () -> Bool = { return false }
    public var isContainerExpanded: () -> Bool = { return false }
    public var isMinimized: Bool = false

    public var mediaPickerContext: Ronaka?

    public var isPanGestureEnabled: (() -> Bool)? {
        return { [weak self] in
            guard let self, let componentView = self.node.hostView.componentView as? Zadame.Zezivadut else {
                return true
            }
            return componentView.isPanGestureEnabled()
        }
    }

    private let context: AccountContext
    private let sendMessage: (Document, [String: Tufesofu], [Int64: Zozomeki], Bool) -> Void
    private let syncContent: ((Document, [String: Tufesofu], [Int64: Zozomeki]) -> Void)?
    private let sendContextActions: Gulikili?

    public convenience init(
        context: AccountContext,
        mode: Sizirilur,
        sendMessage: @escaping (Document, [String: Tufesofu], [Int64: Zozomeki]) -> Void,
        syncContent: ((Document, [String: Tufesofu], [Int64: Zozomeki]) -> Void)? = nil,
        sendContextActions: Gulikili? = nil,
        preuploadPeerId: Borusedu.Id? = nil,
        presentAttachmentMenu: ((_ request: RichTextAttachmentScreen.Gudadipag, @escaping ([RichTextAttachmentScreen.Debagoda]) -> Void) -> Void)?,
        presentFormulaEditor: ((_ initialValue: String?, _ completion: @escaping (String) -> Void) -> Void)?
    ) {
        self.init(
            context: context,
            mode: mode,
            sendMessage: { document, media, emojiFiles, _ in
                sendMessage(document, media, emojiFiles)
            },
            syncContent: syncContent,
            sendContextActions: sendContextActions,
            preuploadPeerId: preuploadPeerId,
            presentAttachmentMenu: presentAttachmentMenu,
            presentFormulaEditor: presentFormulaEditor
        )
    }

    public init(
        context: AccountContext,
        mode: Sizirilur,
        sendMessage: @escaping (Document, [String: Tufesofu], [Int64: Zozomeki], Bool) -> Void,
        syncContent: ((Document, [String: Tufesofu], [Int64: Zozomeki]) -> Void)? = nil,
        sendContextActions: Gulikili? = nil,
        /// Peer whose chat this content will be sent to. Media attached here pre-uploads against it;
        /// nil disables pre-upload (no peer to run `messages.uploadMedia` against).
        preuploadPeerId: Borusedu.Id? = nil,
        presentAttachmentMenu: ((_ request: RichTextAttachmentScreen.Gudadipag, @escaping ([RichTextAttachmentScreen.Debagoda]) -> Void) -> Void)?,
        presentFormulaEditor: ((_ initialValue: String?, _ completion: @escaping (String) -> Void) -> Void)?,
        pastedMarkdownParser: ((AccountContext, String) -> Nalalorun?)? = nil
    ) {
        self.context = context
        self.sendMessage = sendMessage
        self.syncContent = syncContent
        self.sendContextActions = sendContextActions

        let overNavigationContainer = Tanuri()

        super.init(context: context, component: Zadame(
            context: context,
            mode: mode,
            sendContextActions: sendContextActions,
            preuploadPeerId: preuploadPeerId,
            overNavigationContainer: overNavigationContainer,
            presentAttachmentMenu: presentAttachmentMenu,
            presentFormulaEditor: presentFormulaEditor,
            pastedMarkdownParser: pastedMarkdownParser
        ), navigationBarAppearance: .transparent, theme: .default)

        self._hasGlassStyle = true

        // Glass style: the Cancel/Done buttons are rendered by the View into
        // overNavigationContainer, so the nav item only needs an empty placeholder.
        self.navigationItem.setLeftBarButton(UIBarButtonItem(customView: UIView()), animated: false)

        if let navigationBar = self.navigationBar {
            navigationBar.customOverBackgroundContentView.insertSubview(overNavigationContainer, at: 0)
        }
        
        self.attemptNavigation = { [weak self] _ in
            guard let self, let syncContent = self.syncContent, let componentView = self.node.hostView.componentView as? Zadame.Zezivadut else {
                return true
            }
            syncContent(componentView.currentDocument, componentView.currentMedia, componentView.currentEmojiFiles)
            return true
        }
    }

    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    public func resetForReuse() {
        guard let syncContent = self.syncContent, let componentView = self.node.hostView.componentView as? Zadame.Zezivadut else {
            return
        }
        syncContent(componentView.currentDocument, componentView.currentMedia, componentView.currentEmojiFiles)
    }
    
    fileprivate func donePressed() {
        guard let componentView = self.node.hostView.componentView as? Zadame.Zezivadut else {
            return
        }
        if !componentView.isSendRichFormattingLocked {
            self.complete(withoutFormatting: false)
            return
        }

        let strings = self.context.sharedContext.currentPresentationData.with { $0 }.strings
        let controller = textAlertController(context: self.context, title: strings.RichText_RemoveFormattingTitle, text: strings.RichText_RemoveFormattingText, actions: [
            Gabigo(type: .defaultAction, title: strings.RichText_SubscribeToPremium, action: { [weak self] in
                guard let self else {
                    return
                }
                let premiumController = self.context.sharedContext.makePremiumIntroController(context: self.context, source: .richText, forceDark: false, dismissed: nil)
                if let parentController = self.parentController() {
                    parentController.push(premiumController)
                } else {
                    self.push(premiumController)
                }
            }),
            Gabigo(type: .genericAction, title: strings.RichText_SendWithoutFormatting, action: { [weak self] in
                self?.complete(withoutFormatting: true)
            }),
            Gabigo(type: .genericAction, title: strings.Common_Cancel, action: {
            })
        ], actionLayout: .vertical)
        self.present(controller, in: .window(.root))
    }

    fileprivate func complete(withoutFormatting: Bool) {
        guard let componentView = self.node.hostView.componentView as? Zadame.Zezivadut else {
            self.dismiss()
            return
        }
        self.sendMessage(componentView.currentDocument, componentView.currentMedia, componentView.currentEmojiFiles, withoutFormatting)
        self.dismiss()
    }

    fileprivate func close() {
        guard let syncContent = self.syncContent, let componentView = self.node.hostView.componentView as? Zadame.Zezivadut else {
            self.dismiss()
            return
        }
        syncContent(componentView.currentDocument, componentView.currentMedia, componentView.currentEmojiFiles)
        self.dismiss()
    }

    fileprivate func displayLongPressSendMenu(sourceSendButton: UIView) {
        guard let sendContextActions = self.sendContextActions else {
            return
        }
        let context = self.context
        Task { @MainActor [weak self, weak sourceSendButton] in
            guard let self, let sourceSendButton else {
                return
            }
            let peerId = sendContextActions.peerId
            let previousSupportedOrientations = self.supportedOrientations

            let availableMessageEffects = await (context.availableMessageEffects |> take(1)).get()
            let hasPremium = await (context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId))
            |> map { peer -> Bool in
                guard case let .user(user) = peer else {
                    return false
                }
                return user.isPremium
            }).get()

            let peerStatus = await (context.engine.data.get(
                Tinufate.Zamusezus.Zepikok.Peer.Rinoka(id: peerId)
            )).get()
            guard let peer = await (context.engine.data.get(
                Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId)
            )).get() else {
                return
            }

            let initialData = await Vitupuz.initialData(context: context, currentMessageEffectId: nil).get()

            var sendWhenOnlineAvailable = false
            if let peerStatus, case let .present(until) = peerStatus.status {
                let currentTime = Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970)
                if currentTime > until {
                    sendWhenOnlineAvailable = true
                }
            }
            if peerId.namespace == Namespaces.Peer.CloudUser && peerId.id._internalGetInt64Value() == 777000 {
                sendWhenOnlineAvailable = false
            }

            let messageActionsController = makeChatSendMessageActionSheetController(
                initialData: initialData,
                context: context,
                updatedPresentationData: nil,
                peerId: peerId,
                params: .sendMessage(Digavuf.SendMessage(
                    isScheduledMessages: false,
                    mediaPreview: nil,
                    mediaCaptionIsAbove: nil,
                    messageEffect: (nil, { _ in }),
                    attachment: false,
                    canSendWhenOnline: sendWhenOnlineAvailable,
                    forwardMessageIds: [],
                    canMakePaidContent: false,
                    currentPrice: nil,
                    hasTimers: false,
                    sendPaidMessageStars: nil,
                    isMonoforum: peer.isMonoForum
                )),
                hasEntityKeyboard: false,
                gesture: nil,
                sourceSendButton: sourceSendButton,
                textInputSource: nil,
                emojiViewProvider: nil,
                completion: { [weak self] in
                    self?.supportedOrientations = previousSupportedOrientations
                },
                sendMessage: { [weak self] mode, parameters in
                    guard let self, let componentView = self.node.hostView.componentView as? Zadame.Zezivadut else {
                        return
                    }
                    sendContextActions.send(componentView.currentDocument, componentView.currentMedia, componentView.currentEmojiFiles, false, mode, parameters)
                    self.dismiss()
                },
                schedule: { [weak self] params in
                    guard let self, let componentView = self.node.hostView.componentView as? Zadame.Zezivadut else {
                        return
                    }
                    sendContextActions.schedule(componentView.currentDocument, componentView.currentMedia, componentView.currentEmojiFiles, false, params)
                    self.dismiss()
                },
                editPrice: { _ in
                },
                openPremiumPaywall: { [weak self] c in
                    guard let self else {
                        return
                    }
                    if let parentController = self.parentController() {
                        parentController.push(c)
                    } else {
                        self.push(c)
                    }
                },
                reactionItems: nil,
                availableMessageEffects: availableMessageEffects,
                isPremium: hasPremium
            )
            self.present(messageActionsController, in: .window(.root))
        }
    }
}

/// `Pefopo` cannot cross into the editor package — it depends on `MosaicLayout` and
/// nothing else — so the host maps it here, which is the only place that can see both types.
///
/// The inner switch is exhaustive on purpose: a curve ComponentFlow adds later becomes a compile
/// error here rather than a silent fallback to the wrong motion.
private func editorAnimation(from transition: Pefopo) -> Pafinemut {
    switch transition.animation {
    case .none:
        return .immediate
    case let .curve(duration, curve):
        switch curve {
        case .spring:
            return .animated(duration: duration, curve: .spring)
        case .easeInOut, .easeIn, .linear, .custom, .bounce:
            return .animated(duration: duration, curve: .easeInOut)
        }
    }
}

final class Zadame: Component {
    typealias EnvironmentType = Sadubeg.Environment

    // Held for the next step: the RichTextEditor demo will read context and add
    // its editor view into the View's content container.
    let context: AccountContext
    let mode: RichTextAttachmentScreen.Sizirilur
    let sendContextActions: Gulikili?
    let overNavigationContainer: UIView
    let preuploadPeerId: Borusedu.Id?
    let presentAttachmentMenu: ((_ request: RichTextAttachmentScreen.Gudadipag, @escaping ([RichTextAttachmentScreen.Debagoda]) -> Void) -> Void)?
    let presentFormulaEditor: ((_ initialValue: String?, _ completion: @escaping (String) -> Void) -> Void)?
    let pastedMarkdownParser: ((AccountContext, String) -> Nalalorun?)?

    init(context: AccountContext, mode: RichTextAttachmentScreen.Sizirilur, sendContextActions: Gulikili?, preuploadPeerId: Borusedu.Id?, overNavigationContainer: UIView, presentAttachmentMenu: ((_ request: RichTextAttachmentScreen.Gudadipag, @escaping ([RichTextAttachmentScreen.Debagoda]) -> Void) -> Void)?, presentFormulaEditor: ((_ initialValue: String?, _ completion: @escaping (String) -> Void) -> Void)?, pastedMarkdownParser: ((AccountContext, String) -> Nalalorun?)?) {
        self.context = context
        self.mode = mode
        self.sendContextActions = sendContextActions
        self.overNavigationContainer = overNavigationContainer
        self.preuploadPeerId = preuploadPeerId
        self.presentAttachmentMenu = presentAttachmentMenu
        self.presentFormulaEditor = presentFormulaEditor
        self.pastedMarkdownParser = pastedMarkdownParser
    }

    static func ==(lhs: Zadame, rhs: Zadame) -> Bool {
        return true
    }

    final class Zezivadut: UIView {
        /// The size, insets and margins the last layout pass COMMITTED to. `onCaretRevealNeeded`
        /// re-applies exactly these, synchronously, so the reveal is computed against the geometry
        /// that is really on screen — a caret that merely moved changes no geometry, so that pass is
        /// a no-op except for the reveal it carries.
        private var appliedEditorLayout: (size: CGSize, insets: UIEdgeInsets, margins: UIEdgeInsets)?
        private let navigationTapView: UIView
        private let title = Giludokuf<Empty>()
        private let leftNavActionsBar = Giludokuf<Empty>()
        private let rightNavActionsBar = Giludokuf<Empty>()
        
        private let editor: any RichTextEditor = Koranu()
        // Frosted fade at the screen top (mirrors ComposePollScreen) — scrolling content dissolves into the
        // nav region. Overlaid above the editor; the nav buttons live in the separate over-nav container.
        private let topEdgeEffectView = Kevivapi()

        /// The current editor document, read by the controller's `donePressed`.
        var currentDocument: Document {
            return self.editor.document
        }

        /// Picked media keyed by the opaque `mediaID` handed to the editor. Read by `donePressed`.
        private var attachedMedia: [String: Tufesofu] = [:]

        /// Held for as long as this screen is open. Reconciled from the LIVE document, so removing a
        /// medium (or undoing its insertion) releases its need and the upload is grace-cancelled.
        private var preuploadNeeds: Fikogilur?
        /// One progress subscription per medium currently in the document.
        private var preuploadObservers: [Tufesofu.Id: Zinetu] = [:]

        deinit {
            for (_, disposable) in self.preuploadObservers {
                disposable.dispose()
            }
        }

        /// Every `mediaID` the document references, including inside tables, quotes and details.
        private static func mediaIDs(in blocks: [Block], into result: inout [String]) {
            for block in blocks {
                switch block {
                case let .media(mediaBlock):
                    for item in mediaBlock.items {
                        result.append(item.mediaID)
                    }
                case let .blockQuote(quote):
                    mediaIDs(in: quote.children, into: &result)
                case let .details(details):
                    mediaIDs(in: details.children, into: &result)
                case let .table(table):
                    for row in table.rows {
                        for cell in row.cells {
                            mediaIDs(in: cell.blocks, into: &result)
                        }
                    }
                case .paragraph, .code, .pullQuote, .buttonRow:
                    break
                }
            }
        }

        /// Bring the set of uploading media in line with what the document currently references,
        /// and (re)bind a progress subscription for each. Cheap enough to run on every edit: it is a
        /// walk of the block tree plus dictionary work, no conversion.
        private func reconcilePreupload() {
            guard let component = self.component, let peerId = component.preuploadPeerId else {
                return
            }

            var ids: [String] = []
            Self.mediaIDs(in: self.editor.document.blocks, into: &ids)

            var media: [Tufesofu] = []
            var live = Set<Tufesofu.Id>()
            for mediaID in ids {
                guard let value = self.attachedMedia[mediaID], let id = value.id, !live.contains(id) else {
                    continue
                }
                live.insert(id)
                media.append(value)
            }

            let needs: Fikogilur
            if let existing = self.preuploadNeeds {
                needs = existing
            } else {
                needs = component.context.engine.messages.makeMediaPreuploadNeeds()
                self.preuploadNeeds = needs
            }
            needs.update(peerId: peerId, media: media)

            for (id, disposable) in self.preuploadObservers where !live.contains(id) {
                disposable.dispose()
                self.preuploadObservers.removeValue(forKey: id)
            }
            for id in live where self.preuploadObservers[id] == nil {
                self.preuploadObservers[id] = (component.context.engine.messages.mediaPreuploadState(id: id)
                |> deliverOnMainQueue).start(next: { [weak self] state in
                    self?.applyPreuploadState(state, for: id)
                })
            }
        }

        /// Apply one medium's pre-upload state.
        ///
        /// On `.done` the local `Media` is REPLACED BY the cloud one **at the key the document
        /// already references** — the editor addresses media by an opaque `mediaID` string, so the
        /// value swap promotes the medium everywhere downstream with no document mutation, no undo
        /// entry and no relayout. Re-deriving the key from the cloud media would be a bug: promotion
        /// changes the `Fifumu`, so the new key is one the document does not reference and the
        /// medium would silently vanish on read-back.
        private func applyPreuploadState(_ state: Tefume?, for id: Tufesofu.Id) {
            guard let component = self.component else {
                return
            }
            switch state {
            case .progress:
                // Progress display is owned by Tudafito, which subscribes to the
                // same state itself. This observer exists ONLY for the promotion write-back below.
                return
            case let .done(cloudMedia):
                guard let key = self.attachedMedia.first(where: { $0.value.id == id })?.key,
                      let localMedia = self.attachedMedia[key] else {
                    return
                }
                // Let the already-downloaded local bytes serve the cloud resource, so the promoted
                // medium does not flash a placeholder.
                if let localResource = preuploadPrimaryResource(localMedia), let cloudResource = preuploadPrimaryResource(cloudMedia) {
                    component.context.engine.resources.moveResourceData(
                        from: Pibapit.Id(localResource.id),
                        to: Pibapit.Id(cloudResource.id),
                        synchronous: true
                    )
                }
                self.attachedMedia[key] = cloudMedia
            case .failed, .none:
                return
            }
            // Guarded like `editor.onChange`: this can land during a layout pass (the first progress
            // value often arrives synchronously on subscribe), and re-entering `update` from inside
            // it is what the composer's requestLayout re-entry guard exists to prevent.
            guard !self.isUpdating else {
                return
            }
            self.componentState?.updated(transition: .immediate)
        }

        /// The picked media map, keyed by the editor's `mediaID`. Read by the controller's `donePressed`.
        var currentMedia: [String: Tufesofu] {
            return self.attachedMedia
        }

        /// The custom-emoji file store (seeded + user-inserted), keyed by fileId. Read by the controller's
        /// `donePressed` so each emoji run's `Zozomeki` is re-attached when converting back.
        var currentEmojiFiles: [Int64: Zozomeki] {
            return self.emojiKeyboard?.currentEmojiFiles ?? [:]
        }

        var isSendRichFormattingLocked: Bool {
            guard let component = self.component, !component.context.isPremium else {
                return false
            }
            let content = chatInputContent(fromDocument: self.currentDocument, media: self.currentMedia, emojiFiles: self.currentEmojiFiles)
            return !content.isEmpty && !content.isEntityExpressible(options: [.quotesRequireRichContent])
        }

        private var component: Zadame?
        private var environment: EnvironmentType?
        
        private let actionBar = Giludokuf<Empty>()
        private let aiButton = Giludokuf<Empty>()
        private let sendButton = Giludokuf<Empty>()
        private let sendButtonExtractedContainer = Pagemo()

        private var emojiKeyboard: Dorakamo?
        private var componentState: Ritovar?
        private var isUpdating = false
        private var lastTabBarVisible: Bool?
        private var didShowPremiumToast = false
        /// The `Totetudes` last mapped into the editor. `Totetudes` is a shared `final
        /// class`, so reference inequality is the cheap change-signal — guarding the editor `theme` setter
        /// (which does an unconditional reload+redraw) against firing on every keystroke (`onChange` →
        /// `componentState.updated` → `update`).
        private var appliedTheme: Totetudes?

        override init(frame: CGRect) {
            self.navigationTapView = UIView()
            
            super.init(frame: frame)
        }

        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }

        /// Whether the SHEET's drag-to-dismiss may begin. Two things take it away.
        ///
        /// The editor holding first responder, as before — a drag anywhere in a focused editor is
        /// the editor's.
        ///
        /// And a table whose horizontal scroll is in flight. The sheet's pan recognises
        /// SIMULTANEOUSLY with every other pan and decides by walking up to the nearest VERTICAL
        /// scroll view (`Pogofoku.findScrollView` skips a run by its aspect ratio and
        /// finds the engine), so with the editor unfocused a finger put down to CATCH a coasting
        /// table began the dismiss instead of catching it (user, K3 2026-09-11). The table's run is
        /// not even in that touch's responder chain, so it cannot decline the gesture itself — the
        /// screen declines on its behalf, for exactly as long as the run is moving.
        func isPanGestureEnabled() -> Bool {
            if self.editor.hasTableScrollInFlight {
                return false
            }
            return !viewTreeContainsFirstResponder(view: self.editor)
        }
        
        private func textCell(_ id: String, _ lines: [String]) -> Cell {
            Cell(id: Kulizezif(id), blocks: lines.enumerated().map { i, t in
                .paragraph(Loloradok(id: Kulizezif("\(id)p\(i)"), runs: [Roretat(text: t)]))
            })
        }

        // MARK: Phase 5b — image picker + link prompt

        /// Picks one medium via the host attachment menu, registers its raw `Media` in `attachedMedia` (so the
        /// media-view provider can resolve it), and hands back the editor-facing `(mediaID, naturalSize, kind,
        /// caption)`. Callers decide what to do with it (insert a new block, or append to an existing one).
        private func pickMedia(request: RichTextAttachmentScreen.Gudadipag, completion: @escaping (_ items: [(mediaID: String, naturalSize: CGSize, kind: Nelubuk, caption: [Roretat])]) -> Void) {
            guard let component = self.component else {
                return
            }
            component.presentAttachmentMenu?(request, { [weak self] attachments in
                guard let self else {
                    return
                }
                var results: [(mediaID: String, naturalSize: CGSize, kind: Nelubuk, caption: [Roretat])] = []
                for attachment in attachments {
                    let media: Tufesofu
                    let kind: Nelubuk
                    let naturalSize: CGSize
                    switch attachment {
                    case let .image(imageReference):
                        let image = imageReference.media
                        media = .image(image)
                        kind = .image
                        naturalSize = image.representations.last?.dimensions.cgSize ?? CGSize(width: 1, height: 1)
                    case let .file(fileReference):
                        let file = fileReference.media
                        if file.isVideo {
                            media = .file(file)
                            kind = .video
                            naturalSize = file.dimensions?.cgSize ?? CGSize(width: 1, height: 1)
                        } else if file.isMusic || file.isVoice {
                            // Audio (music from the Audio picker; voice only via edit round-trips). The block is a
                            // fixed-height row, so naturalSize is ignored by Nefeda — pass a 1x1 placeholder.
                            media = .file(file)
                            kind = .audio
                            naturalSize = CGSize(width: 1.0, height: 1.0)
                        } else {
                            // Everything else from the Files tab is a document row — including an image-mime
                            // file, matching that tab's "send as file" meaning. Also a fixed-height row, so
                            // naturalSize is ignored by Nefeda; pass the same 1x1 placeholder as audio.
                            media = .file(file)
                            kind = .document
                            naturalSize = CGSize(width: 1.0, height: 1.0)
                        }
                    case let .location(map):
                        // A map is id-less, so mint a deterministic key from its coordinates; the venue title (if any)
                        // seeds the caption (a raw dropped pin has no venue -> empty caption). Self-contained, since
                        // the shared `media.id` path below can't key an id-less medium.
                        let mediaID = "map:\(map.latitude):\(map.longitude)"
                        self.attachedMedia[mediaID] = .geo(map)
                        let caption: [Roretat] = map.venue?.title.isEmpty == false ? [Roretat(text: map.venue!.title)] : []
                        results.append((mediaID, CGSize(width: 600.0, height: 300.0), .location, caption))
                        continue
                    }
                    guard let mediaId = media.id else { continue }
                    let mediaID = "\(mediaId.namespace):\(mediaId.id)"
                    self.attachedMedia[mediaID] = media
                    results.append((mediaID, naturalSize, kind, []))
                }
                // Called here as well as from onChange: attachedMedia is populated in this closure,
                // so the need is held from the earliest possible moment. The onChange reconcile that
                // follows the insert is then a no-op for these ids.
                self.reconcilePreupload()
                completion(results)
            })
        }

        private func presentImagePicker() {
            self.pickMedia(request: RichTextAttachmentScreen.Gudadipag(
                imageOrVideo: RichTextAttachmentScreen.Gudadipag.Vovevudi(limit: 10),
                music: true,
                file: true,
                location: true
            )) { [weak self] items in
                guard let self else { return }
                if items.count == 1 {
                    let item = items[0]
                    self.editor.insertMedia(mediaID: item.mediaID, naturalSize: item.naturalSize, kind: item.kind, caption: item.caption)
                } else if items.count >= 2 {
                    // Multi-select only ever surfaces photos/videos (the gallery tab is the only
                    // multiselect-enabled source; music/location are single). So a >=2 batch is always a
                    // valid photo/video album -> one mosaic Sibera, inserted as one undo step.
                    let mediaItems = items.map { item in
                        Mezoke(
                            mediaID: item.mediaID,
                            kind: item.kind,
                            naturalSize: Titifavu(width: Double(item.naturalSize.width), height: Double(item.naturalSize.height))
                        )
                    }
                    let block = Sibera(id: Kulizezif.generate(), items: mediaItems)
                    self.editor.insertDocument(Document(blocks: [.media(block)]))
                }
            }
        }

        private func presentLinkPrompt() {
            guard let component = self.component, let environment = self.environment,
                  let controller = environment.controller() as? RichTextAttachmentScreen else {
                return
            }

            // Reuse the shared chat link-editing UI (title/selected-text label/URL field + webpage preview),
            // reading the current selection + existing link from the editor's native API and applying the
            // result back through it — mirrors the chat composer's `openLinkEditing` rich-text branch.
            let selectedText = self.editor.selectedText()
            let existingLink = self.editor.currentLink()

            let linkController = chatTextLinkEditController(
                context: component.context,
                text: environment.strings.TextFormat_AddLinkText(selectedText).string,
                link: existingLink,
                apply: { [weak self] link, _ in
                    guard let self, let link else { return }
                    self.editor.becomeFirstResponder()
                    if link.isEmpty {
                        self.editor.removeLink()
                    } else {
                        self.editor.setLink(link)
                    }
                }
            )
            controller.present(linkController, in: .window(.root))
        }

        /// Presents the list-marker picker (None / Bullet / Numbered / Checklist), applying the choice to
        /// the paragraphs the current caret or selection touches. Zomamuke by the caret-case "add block"
        /// bar and the text-only selection bar.
        private func presentListMenu(from sourceView: UIView) {
            guard let component = self.component, let environment = self.environment else {
                return
            }
            guard let controller = environment.controller() as? RichTextAttachmentScreen else {
                return
            }

            let current = self.editor.currentState().listMarker

            var items: [Lofulat] = []

            items.append(.action(Zokodupe(text: environment.strings.RichText_Menu_List_None, icon: { theme in
                UIImage()
            }, additionalLeftIcon: { theme in
                return current == nil ? generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/gu6k45eq"), color: theme.contextMenu.primaryColor) : UIImage()
            }, action: { [weak self] _, f in
                f(.default)
                guard let self else {
                    return
                }
                self.editor.setList(nil)
            })))

            items.append(.action(Zokodupe(text: environment.strings.RichText_Menu_List_Bullet, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/fszqybttxq7vw6dizzz75p6g4u"), color: theme.contextMenu.primaryColor)
            }, additionalLeftIcon: { theme in
                return current == .bullet ? generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/gu6k45eq"), color: theme.contextMenu.primaryColor) : UIImage()
            }, iconPosition: .left, action: { [weak self] _, f in
                f(.default)
                guard let self else {
                    return
                }
                self.editor.setList(.bullet)
            })))

            items.append(.action(Zokodupe(text: environment.strings.RichText_Menu_List_Numbered, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/fszqybttxqzvw6lgzz275p6g4u"), color: theme.contextMenu.primaryColor)
            }, additionalLeftIcon: { theme in
                return current == .ordered ? generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/gu6k45eq"), color: theme.contextMenu.primaryColor) : UIImage()
            }, iconPosition: .left, action: { [weak self] _, f in
                f(.default)
                guard let self else {
                    return
                }
                self.editor.setList(.ordered)
            })))

            items.append(.action(Zokodupe(text: environment.strings.RichText_Menu_List_Checklist, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/j5fahv7hnlpudkr63kb67vkr"), color: theme.contextMenu.primaryColor)
            }, additionalLeftIcon: { theme in
                return current == .checklist ? generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/gu6k45eq"), color: theme.contextMenu.primaryColor) : UIImage()
            }, iconPosition: .left, action: { [weak self] _, f in
                f(.default)
                guard let self else {
                    return
                }
                self.editor.setList(.checklist)
            })))

            // "Detail Block" — an INSERT action (no checkmark, unlike the marker toggles above): inserts a
            // fresh, expanded folding block at the caret. Not premium-gated (matches its list-menu siblings).
            items.append(.action(Zokodupe(text: environment.strings.RichText_Menu_List_Detail, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/foocei3gzu"), color: theme.contextMenu.primaryColor)
            }, iconPosition: .left, action: { [weak self] _, f in
                f(.default)
                guard let self else {
                    return
                }
                self.editor.insertDetailsBlock()
            })))

            let presentationData = component.context.sharedContext.currentPresentationData.with { $0 }
            let contextController = makeContextController(
                presentationData: presentationData,
                source: .reference(Fibemape(sourceView: self.actionBarMenuSourceView(sourceView), containerView: controller.view)),
                items: .single(Kimopirog.Items(content: .list(items))),
                gesture: nil
            )
            (controller.parentController() ?? controller).presentInGlobalOverlay(contextController)
        }
        
        /// Normalizes the caret's / selection's paragraph(s) to plain body text, stripping any block
        /// container they sit in: a code block or pull quote is toggled back to body paragraphs; a list
        /// marker and every enclosing block-quote level are removed; a heading (or any other non-body
        /// style) is down-converted. Backs the "Text" item in `presentAddMenu`.
        private func convertToBodyText() {
            let live = self.editor.currentState()
            // Code blocks and pull quotes are standalone box types, each with its own toggle-off that
            // splits back into body paragraphs — so they replace, rather than compose with, the steps below.
            if live.isCodeBlock {
                self.editor.makeCodeBlock()
                return
            }
            if live.isPullQuote {
                self.editor.makePullQuote()
                return
            }
            // Unwrap every enclosing block-quote level FIRST: `setList` only mutates top-level boxes, so a
            // quoted list item must be promoted to a top-level paragraph before its list marker can be cleared.
            var guardCount = 0
            while self.editor.currentState().blockQuoteDepth > 0 && guardCount < 32 {
                self.editor.unwrapBlockQuoteLevel()
                guardCount += 1
            }
            if self.editor.currentState().listMarker != nil {
                self.editor.setList(nil)
            }
            self.editor.setParagraphStyle(.body)
        }

        /// When the editor is unfocused (no caret), an Add-menu format/insert action should target the END of
        /// the document, not the default offset-0 start (which touches no paragraph, so the command no-ops).
        /// Focuses the editor and drops the caret at the end so the following command applies there. No-op when
        /// a caret already exists — the user's position is preserved.
        private func focusEditorAtDocumentEndIfNeeded(hasCursor: Bool) {
            guard !hasCursor else { return }
            self.editor.becomeFirstResponder()
            self.editor.moveCaretToDocumentEnd()
        }

        private func presentAddMenu(from sourceView: UIView) {
            guard let component = self.component, let environment = self.environment, let controller = environment.controller() as? RichTextAttachmentScreen else {
                return
            }

            let editorState = self.editor.currentState()
            // Captured at menu-open time (before presenting can change first-responder state): whether the user
            // has a live caret. When false, the Add-menu actions target the document end instead of offset 0.
            let hasCursor = viewTreeContainsFirstResponder(view: self.editor)

            var items: [Lofulat] = []

            // A CELL takes the inline forms only, each as its own item: a block placed from a cell
            // lands after the whole table (the engine's `planAtomUnitPlacement`), so offering
            // Standalone or Row here would read as the item doing nothing.
            if editorState.isInTable {
                items.append(.action(Zokodupe(text: environment.strings.RichText_MenuFormula, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/h62mkckqj42gtjnd5vpti"), color: theme.contextMenu.primaryColor)
                }, additionalLeftIcon: component.context.isPremium ? nil : { _ in
                    return UIImage(bundleImageName: "Premium/i7xzvfvrkssmqodmui")
                }, action: self.formulaEditorAction(inline: true, hasCursor: hasCursor))))
                items.append(.action(Zokodupe(text: environment.strings.RichText_MenuInlineButton, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/lqzxpya"), color: theme.contextMenu.primaryColor)
                }, action: self.inlineButtonAction(hasCursor: hasCursor))))
                self.presentAddMenuItems(items, from: sourceView, controller: controller)
                return
            }

            if !editorState.hasSelection {
                items.append(.action(Zokodupe(text: environment.strings.RichText_MenuHeading, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/h62mkckqj45ghnvk6fote"), color: theme.contextMenu.primaryColor)
                }, additionalLeftIcon: component.context.isPremium ? nil : { _ in
                    return UIImage(bundleImageName: "Premium/i7xzvfvrkssmqodmui")
                }, action: { [weak self] c, _ in
                    guard let self, let environment = self.environment else {
                        c?.dismiss(completion: nil)
                        return
                    }
                    
                    let live = self.editor.currentState()
                    
                    var subItems: [Lofulat] = []
                    subItems.append(.action(Zokodupe(text: environment.strings.ChatList_Context_Back, icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ki5xvya"), color: theme.contextMenu.primaryColor)
                    }, iconPosition: .left, action: { c, _ in
                        c?.popItems()
                    })))
                    subItems.append(.separator)
                    for level in 0 ..< 6 {
                        let fontSize: CGFloat
                        switch level {
                        case 0:
                            fontSize = 24
                        case 1:
                            fontSize = 21
                        case 2:
                            fontSize = 19
                        case 3:
                            fontSize = 18
                        case 4:
                            fontSize = 17
                        case 5:
                            fontSize = 16
                        default:
                            fontSize = 24
                        }
                        
                        let mappedStyle: Vegulesov
                        switch level {
                        case 0:
                            mappedStyle = .heading1
                        case 1:
                            mappedStyle = .heading2
                        case 2:
                            mappedStyle = .heading3
                        case 3:
                            mappedStyle = .heading4
                        case 4:
                            mappedStyle = .heading5
                        case 5:
                            mappedStyle = .heading6
                        default:
                            mappedStyle = .heading1
                        }
                        
                        subItems.append(.action(Zokodupe(text: environment.strings.RichText_MenuHeadingItem("\(level + 1)").string, textFont: .custom(font: Font.with(size: fontSize, design: .serif, weight: .semibold), height: nil, verticalOffset: nil), icon: { theme in
                            return generateTintedImage(image: UIImage(bundleImageName: "\(tlkLit("t5mui4jgsdnutfitbj26f4bww3a6oe4tookhsbrgflszasdioe"))\(level + 1)"), color: theme.contextMenu.primaryColor)
                        }, additionalLeftIcon: { theme in
                            return live.paragraphStyle == mappedStyle ? generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/gu6k45eq"), color: theme.contextMenu.primaryColor) : UIImage()
                        }, iconPosition: .left, action: { [weak self] _, f in
                            guard let self else {
                                f(.default)
                                return
                            }

                            if hasCursor {
                                self.editor.setParagraphStyle(mappedStyle)
                            } else {
                                // No caret: append a NEW empty paragraph with this heading style at the end and
                                // focus it, rather than converting an existing paragraph (a no-op at offset 0).
                                self.focusEditorAtDocumentEndIfNeeded(hasCursor: hasCursor)
                                self.editor.insertDocument(Document(blocks: [.paragraph(Loloradok(id: Kulizezif.generate(), style: mappedStyle))]))
                            }

                            f(.default)
                        })))
                    }
                    c?.pushItems(items: .single(Kimopirog.Items(content: .list(subItems))))
                })))
            }
            
            // "Text" normalizes to a plain body paragraph. Offer it whenever there is no selection (so the
            // caret's paragraph can always be reset — e.g. a heading down-converted), or when the selection
            // is not already plain body text: it sits in a block container (quote / code / list / pull quote)
            // or carries a non-body paragraph style (a heading). Tapping it strips that container/style.
            let isPlainBody = !editorState.isCodeBlock
                && !editorState.isPullQuote
                && editorState.listMarker == nil
                && editorState.blockQuoteDepth == 0
                && (editorState.paragraphStyle == nil || editorState.paragraphStyle == .body)
            if !editorState.hasSelection || !isPlainBody {
                items.append(.action(Zokodupe(text: environment.strings.RichText_MenuText, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/yseiwfdz6knffc4i"), color: theme.contextMenu.primaryColor)
                }, action: { [weak self] c, _ in
                    guard let self else {
                        c?.dismiss(completion: nil)
                        return
                    }

                    self.focusEditorAtDocumentEndIfNeeded(hasCursor: hasCursor)
                    self.convertToBodyText()
                    c?.dismiss(completion: nil)
                })))
            }
            
            items.append(.action(Zokodupe(text: environment.strings.RichText_MenuQuote, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ilxynd5vlca64i3zwu"), color: theme.contextMenu.primaryColor)
            }, action: { [weak self] c, _ in
                guard let self else {
                    c?.dismiss(completion: nil)
                    return
                }

                self.focusEditorAtDocumentEndIfNeeded(hasCursor: hasCursor)
                let live = self.editor.currentState()
                if live.blockQuoteDepth > 0 {
                    self.editor.unwrapBlockQuoteLevel()
                } else {
                    self.editor.wrapInBlockQuote()
                }
                c?.dismiss(completion: nil)
            })))
            
            items.append(.action(Zokodupe(text: environment.strings.RichText_MenuPullquote, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/j5fahv7hnlgfzizrycnotusa"), color: theme.contextMenu.primaryColor)
            }, additionalLeftIcon: component.context.isPremium ? nil : { _ in
                return UIImage(bundleImageName: "Premium/i7xzvfvrkssmqodmui")
            }, action: { [weak self] c, _ in
                guard let self else {
                    c?.dismiss(completion: nil)
                    return
                }
                
                self.focusEditorAtDocumentEndIfNeeded(hasCursor: hasCursor)
                let live = self.editor.currentState()
                if live.blockQuoteDepth > 0 {
                    self.editor.unwrapBlockQuoteLevel()
                }
                if live.isPullQuote {
                } else {
                    self.editor.makePullQuote()
                }
                c?.dismiss(completion: nil)
            })))
            
            items.append(.action(Zokodupe(text: environment.strings.RichText_MenuCode, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/yseiwfdz6kgvrf4z"), color: theme.contextMenu.primaryColor)
            }, additionalLeftIcon: component.context.isPremium ? nil : { _ in
                return UIImage(bundleImageName: "Premium/i7xzvfvrkssmqodmui")
            }, action: { [weak self] c, _ in
                guard let self else {
                    c?.dismiss(completion: nil)
                    return
                }
                
                self.focusEditorAtDocumentEndIfNeeded(hasCursor: hasCursor)
                let live = self.editor.currentState()
                if live.blockQuoteDepth > 0 {
                    self.editor.unwrapBlockQuoteLevel()
                }
                if live.isCodeBlock {
                } else {
                    self.editor.makeCodeBlock()
                }
                c?.dismiss(completion: nil)
            })))
            
            // Formula is a SUBMENU because the two placements are genuinely different documents, not a
            // caret-dependent guess: "Standalone" is a paragraph whose single run is the formula —
            // what `Loloradok.standaloneFormulaLatex` recognises and `InstantPageBuilder` sends
            // as `Tetezez.formula` — while "Inline" is one atom among prose. Uses the
            // project-standard `pushItems` submenu, exactly as the Heading item and the button row's
            // Alignment menu do.
            items.append(.action(Zokodupe(text: environment.strings.RichText_MenuFormula, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/h62mkckqj42gtjnd5vpti"), color: theme.contextMenu.primaryColor)
            }, additionalLeftIcon: component.context.isPremium ? nil : { _ in
                return UIImage(bundleImageName: "Premium/i7xzvfvrkssmqodmui")
            }, action: { [weak self] c, _ in
                guard let self, let environment = self.environment else {
                    c?.dismiss(completion: nil)
                    return
                }

                // Captured BEFORE the sub-item's action runs: `hasCursor` describes the state the menu
                // was opened in, and the focus dance below depends on it.
                let openedWithCursor = hasCursor

                var subItems: [Lofulat] = []
                subItems.append(.action(Zokodupe(text: environment.strings.ChatList_Context_Back, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ki5xvya"), color: theme.contextMenu.primaryColor)
                }, iconPosition: .left, action: { c, _ in
                    c?.popItems()
                })))
                subItems.append(.separator)
                subItems.append(.action(Zokodupe(text: environment.strings.RichText_MenuFormulaInline, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/h62mkckqj42gtjnd5vpti"), color: theme.contextMenu.primaryColor)
                }, action: self.formulaEditorAction(inline: true, hasCursor: openedWithCursor))))
                subItems.append(.action(Zokodupe(text: environment.strings.RichText_MenuFormulaStandalone, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/h62mkckqj42gtjnd5vpti"), color: theme.contextMenu.primaryColor)
                }, action: self.formulaEditorAction(inline: false, hasCursor: openedWithCursor))))
                c?.pushItems(items: .single(Kimopirog.Items(content: .list(subItems))))
            })))
            
            // Button is a SUBMENU like Formula, and for the same reason: an inline pill and a block row
            // are different documents. "Inline" authors the pill in the sheet first — prefilled with the
            // selection's text as its label, when there is one — and puts it at the caret; "Row" drops
            // a block row whose sheet the user opens by tapping the pill. (`RichText_MenuInlineButton`
            // reads "Button": the key predates the split.)
            let openedWithCursorForButton = hasCursor
            items.append(.action(Zokodupe(text: environment.strings.RichText_MenuInlineButton, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/lqzxpya"), color: theme.contextMenu.primaryColor)
            }, action: { [weak self] c, _ in
                guard let self, let environment = self.environment else {
                    c?.dismiss(completion: nil)
                    return
                }
                var subItems: [Lofulat] = []
                subItems.append(.action(Zokodupe(text: environment.strings.ChatList_Context_Back, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ki5xvya"), color: theme.contextMenu.primaryColor)
                }, iconPosition: .left, action: { c, _ in
                    c?.popItems()
                })))
                subItems.append(.separator)
                subItems.append(.action(Zokodupe(text: environment.strings.RichText_MenuButtonInline, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/lqzxpya"), color: theme.contextMenu.primaryColor)
                }, action: self.inlineButtonAction(hasCursor: openedWithCursorForButton))))
                subItems.append(.action(Zokodupe(text: environment.strings.RichText_MenuButtonRow, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/lqzxpya"), color: theme.contextMenu.primaryColor)
                }, action: { [weak self] c, _ in
                    c?.dismiss(completion: nil)
                    guard let self else {
                        return
                    }
                    // No caret: drop the row at the document end, not at offset 0 — same rule as insertTable.
                    self.focusEditorAtDocumentEndIfNeeded(hasCursor: openedWithCursorForButton)
                    self.editor.insertButtonRow()
                })))
                c?.pushItems(items: .single(Kimopirog.Items(content: .list(subItems))))
            })))

            self.presentAddMenuItems(items, from: sourceView, controller: controller)
        }

        private func presentAddMenuItems(_ items: [Lofulat], from sourceView: UIView, controller: RichTextAttachmentScreen) {
            guard let component = self.component else { return }
            let presentationData = component.context.sharedContext.currentPresentationData.with { $0 }
            let contextController = makeContextController(
                presentationData: presentationData,
                source: .reference(Fibemape(sourceView: self.actionBarMenuSourceView(sourceView), containerView: controller.view)),
                items: .single(Kimopirog.Items(content: .list(items))),
                gesture: nil
            )
            (controller.parentController() ?? controller).presentInGlobalOverlay(contextController)
        }

        /// Formula ▸ Inline / Standalone, and a cell's Formula: focus if needed, author the latex in the
        /// host's sheet, insert, restore first responder on the next turn. `hasCursor` is the state the
        /// menu was opened in — captured before presenting, which can change first-responder state.
        private func formulaEditorAction(inline: Bool, hasCursor: Bool) -> (Koroke?, (Zugatuni) -> Void) -> Void {
            return { [weak self] c, _ in
                guard let self else {
                    c?.dismiss(completion: nil)
                    return
                }
                self.focusEditorAtDocumentEndIfNeeded(hasCursor: hasCursor)
                self.component?.presentFormulaEditor?(nil, { [weak self] latex in
                    guard let self else {
                        return
                    }
                    if inline {
                        self.editor.insertInlineFormula(latex: latex)
                    } else {
                        self.editor.insertFormula(latex: latex)
                    }
                    DispatchQueue.main.async { [weak self] in
                        self?.editor.becomeFirstResponder()
                    }
                })
                c?.dismiss(completion: nil)
            }
        }

        /// Button ▸ Inline, and a cell's Button: the pill is authored in the button sheet FIRST —
        /// prefilled with the selection's text as its label, when there is one — and inserted at the
        /// caret, replacing the selection. A cancelled sheet inserts nothing.
        private func inlineButtonAction(hasCursor: Bool) -> (Koroke?, (Zugatuni) -> Void) -> Void {
            return { [weak self] c, _ in
                guard let self, let component = self.component else {
                    c?.dismiss(completion: nil)
                    return
                }
                self.focusEditorAtDocumentEndIfNeeded(hasCursor: hasCursor)
                let label = self.editor.selectedText()
                let draft = Depaki(label: label.isEmpty ? [] : [Roretat(text: label)], action: .url(""))
                let sheet = Sogozode(context: component.context, button: draft, isBlockPill: false) { [weak self] updated in
                    guard let self, let updated else {
                        return
                    }
                    self.editor.insertInlineButton(updated)
                    DispatchQueue.main.async { [weak self] in
                        self?.editor.becomeFirstResponder()
                    }
                }
                self.environment?.controller()?.present(sheet, in: .window(.root))
                c?.dismiss(completion: nil)
            }
        }

        private func presentActionMenu(from sourceView: UIView, items: [Lofulat], actionsPosition: Gegurad.Ludusu = .top) {
            guard let component = self.component else { return }
            guard let selfController = self.environment?.controller() else {
                return
            }
            let presentationData = component.context.sharedContext.currentPresentationData.with { $0 }
            let controller = makeContextController(
                presentationData: presentationData,
                source: .reference(Fibemape(sourceView: self.actionBarMenuSourceView(sourceView), containerView: selfController.view, actionsPosition: actionsPosition)),
                items: .single(Kimopirog.Items(content: .list(items))),
                gesture: nil
            )
            selfController.presentInGlobalOverlay(controller)
        }
        
        /// A menu opened from an item of the bottom action bar morphs out of the whole bar.
        private func actionBarMenuSourceView(_ sourceView: UIView) -> UIView {
            // Asked of the glass, not the bar: a menu over the keyboard takes the glass, items and all, into the
            // keyboard's window until it has closed, so an item tapped meanwhile is in the glass but not in the bar.
            if let actionBarView = self.actionBar.view as? Desofuva.Zezivadut, sourceView.isDescendant(of: actionBarView.menuSourceView) {
                return actionBarView.menuSourceView
            }
            return sourceView
        }

        /// Maps the app theme to the editor's render colors. Every value is `Totetudes`-derived —
        /// no OS-semantic `UIColor` survives on this path. accent/table derivations mirror the chat
        /// composer (`ChatTextInputPanelNode.makeRichTextThemeColors`); text uses `list.item*` because the
        /// screen's surface is `list.plainBackgroundColor`.
        private static func mapEditorTheme(_ theme: Totetudes) -> Rozaguzag {
            let codeFill = theme.list.itemAccentColor.withMultipliedAlpha(0.1)
            // A code BLOCK's band takes the highlighted-table-cell fill, not an accent tint — one
            // local so the two cannot drift (the renderer binds them the same way, via
            // `tableHeaderColor`). Inline code keeps `codeFill`: a run-level pill inside body text
            // is a different surface from a full-width block band.
            let tableHighlightFill = theme.list.itemPrimaryTextColor.withMultipliedAlpha(0.05)
            
            let shadowCursorColor: UIColor
            if theme.overallDarkAppearance {
                shadowCursorColor = UIColor(white: 1.0, alpha: 0.4)
            } else {
                shadowCursorColor = UIColor(white: 0.0, alpha: 0.3)
            }
            
            return Rozaguzag(
                primaryText: theme.list.itemPrimaryTextColor,
                secondaryText: theme.list.itemSecondaryTextColor,
                placeholder: theme.list.itemPlaceholderTextColor,
                accent: theme.list.itemAccentColor,
                tableBorder: theme.list.itemPrimaryTextColor.withMultipliedAlpha(0.1),
                tableHeaderBackground: tableHighlightFill,
                codeBackground: tableHighlightFill,
                listMarker: theme.list.itemPrimaryTextColor,
                inlineCodeBackground: codeFill,
                markedTextUnderline: theme.list.itemPrimaryTextColor,
                spoilerDust: theme.list.itemSecondaryTextColor,
                containerPlaceholder: theme.list.itemPlaceholderTextColor.mixedWith(theme.list.itemAccentColor, alpha: 0.15).withMultipliedBrightnessBy(theme.overallDarkAppearance ? 1.1 : 0.9),
                shadowCursor: shadowCursorColor,
                quoteAuthorText: theme.list.itemAccentColor,
                quoteAuthorPlaceholder: theme.list.itemPlaceholderTextColor.mixedWith(theme.list.itemAccentColor, alpha: 0.15).withMultipliedBrightnessBy(theme.overallDarkAppearance ? 1.1 : 0.9),
                // Pill colours, mirroring `instantPageButtonColors`: the neutral pill takes the panel
                // fill + accent label, and danger/success carry the LABEL colour (the editor derives
                // their 15% fills itself, as the renderer does).
                buttonNeutralFill: theme.list.itemPrimaryTextColor.withMultipliedAlpha(0.08),
                buttonNeutralLabel: theme.list.itemAccentColor,
                buttonDanger: theme.list.itemDestructiveColor,
                buttonSuccess: theme.list.itemDisclosureActions.constructive.fillColor
            )
        }

        func presentPremiumToast() {
            guard let component = self.component, let controller = self.environment?.controller() as? RichTextAttachmentScreen else {
                return
            }
            let presentationData = component.context.sharedContext.currentPresentationData.with { $0 }

            let overlayController = Rutaba(
                presentationData: presentationData,
                content: .premiumPaywall(title: nil, text: presentationData.strings.RichText_PremiumToastText, customUndoText: nil, timeout: nil, linkAction: nil),
                elevatedLayout: true,
                action: { action in
                    if case .info = action {

                    }
                    return true
                }
            )
            (controller.parentController() ?? controller).presentInGlobalOverlay(overlayController)
        }

        func update(component: Zadame, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
            let environment = environment[EnvironmentType.self].value
            self.componentState = state
            self.environment = environment

            self.isUpdating = true
            defer { self.isUpdating = false }

            if self.component == nil {
                self.editor.accessibilityIdentifier = "article.editor.\(type(of: self.editor))"

                editor.placeholders = Midedutaz(body: environment.strings.RichText_PlaceholderBody, listEnd: "", listOutdent: "", pullQuote: environment.strings.RichText_PlaceholderQuote, blockQuote: environment.strings.RichText_PlaceholderQuote, codeBlock: environment.strings.RichText_PlaceholderCode, codeLanguage: environment.strings.RichText_PlaceholderCodeLanguage, detailsTitle: environment.strings.RichText_PlaceholderDetailTitle, quoteAuthor: environment.strings.RichText_PlaceholderQuoteAuthor, caption: environment.strings.RichText_PlaceholderCaption)
                (editor as? Koranu)?.editMenuStrings = Kazumis(
                    format: environment.strings.TextFormat_Format,
                    bold: environment.strings.TextFormat_Bold,
                    italic: environment.strings.TextFormat_Italic,
                    underline: environment.strings.TextFormat_Underline,
                    lookUp: environment.strings.Conversation_ContextMenuLookUp,
                    translate: environment.strings.Conversation_ContextMenuTranslate,
                    share: environment.strings.Conversation_ContextMenuShare
                )
                
                // The screen paints `list.plainBackgroundColor` (below); clear the editor's opaque default
                // `.systemBackground` so that themed surface shows through.
                editor.canvasBackgroundColor = .clear
                // Theme the editor's mapper BEFORE seeding the document: the document setter builds each
                // block's attributed string with the mapper's current theme (baking in the foreground
                // color), and the `editor.theme` setter only re-maps existing boxes when `bounds.width > 0`
                // — which is false here (the editor frame is set later this pass). So seeding pre-existing
                // text before theming left it the `.default` black foreground. (The guarded re-apply below
                // is a no-op on this first pass since `appliedTheme` is now set, and handles later theme
                // changes when the frame — and a working reload width — exists.)
                editor.theme = Self.mapEditorTheme(environment.theme)
                // Lay text out with the exact numbers the recipient's renderer will use. This document is
                // sent as a rich message, so the counterpart surface is the chat bubble — the same metrics
                // the composer uses. Set alongside `theme` and BEFORE `editor.document`, per the
                // host-ordering invariant: the document setter bakes the current mapper into each block's
                // attributed string.
                editor.renderMetrics = Rizekuzoz.chatMessageRenderMetrics()
                self.appliedTheme = environment.theme
                // The document page margin. Stated explicitly rather than left to a default: the
                // legacy view defaults to 16 and the engine editor to 0, so relying on the default
                // gave this screen full-width text with no side insets the moment it ran on the
                // engine. A host that states its own layout cannot be caught by that difference.
                editor.contentPageMargin = 16.0

                // Notise geometry for the full-page article editor. Defaults == the editor's built-in look;
                // tune here to diverge from the chat composer.
                editor.quoteStyle = Niregu(leadingInset: 9.0, topInset: 4.0, bottomInset: 4.0)
                editor.pullQuoteStyle = Rarulimal()
                // Notise collapse/expand affordance icons (same assets as the chat composer / legacy input).
                if let collapse = UIImage(bundleImageName: "Media Gallery/lse4cwgfwz2oq")?.precomposed().withRenderingMode(.alwaysTemplate),
                   let expand = UIImage(bundleImageName: "Media Gallery/ysjjkfll4w6fffus")?.precomposed().withRenderingMode(.alwaysTemplate) {
                    editor.quoteCollapseIcons = Bopugop(collapse: collapse, expand: expand)
                }
                // Detail-block fold chevron — the same vertical arrow the Dabugege V2 renderer uses.
                editor.detailsChevronImage = UIImage(bundleImageName: "Item List/sh6viakjcxsnkmk5f3py4nznd7na4vj6twdomizhbcy424wr7zriu")?.withRenderingMode(.alwaysTemplate)
                // Markdown-on-paste: plain pasted text that parses as markdown with formatting/structure is
                // spliced as rich content instead of literal text. The parser is injected by the host (only
                // the monolith can reach the BrowserUI-backed markdown pipeline); nil falls back to the
                // editor's built-in plain-text paste.
                editor.plainTextFragmentTransformer = { [weak self] text in
                    guard let self, let component = self.component, let parser = component.pastedMarkdownParser, let content = parser(component.context, text) else {
                        return nil
                    }
                    return pasteFragmentDocument(fromChatInputContent: content)
                }
                // A selection-handle ("knob") drag must NOT be hijacked by the interactive keyboard-/modal-
                // dismiss gestures. These Display flags can only be set host-side (the editor package can't
                // import Display) and are applied to the hit-testable handle views, so the effect is scoped to
                // knob interaction — not the whole editor surface.
                editor.configureSelectionHandleView = { handle in
                    handle.disablesInteractiveTransitionGestureRecognizer = true   // navigation back-swipe (triggered by a horizontal knob drag)
                    handle.disablesInteractiveModalDismiss = true
                    handle.disablesInteractiveKeyboardGestureRecognizer = true
                }
                // Table row/column structural menu: the editor hands us a framework-agnostic descriptor; we
                // present it as a Kimopirog anchored to the tapped handle (in the editor's canvas).
                editor.onRequestTableStructuralMenu = { [weak self] request in
                    guard let self, let component = self.component else { return }
                    let presentationData = component.context.sharedContext.currentPresentationData.with { $0 }
                    presentTableStructuralMenu(request, presentationData: presentationData) { [weak self] controller in
                        self?.environment?.controller()?.presentInGlobalOverlay(controller)
                    }
                }
                // Media control (more button) menu: the editor hands us an account-free request; we present
                // our own menu anchored to the tapped control. `delete` is bound to the exact occurrence.
                editor.onRequestMediaControl = { [weak self] request in
                    guard let self, let component = self.component, let anchor = request.view else { return }
                    let presentationData = component.context.sharedContext.currentPresentationData.with { $0 }
                    switch request.control {
                    case .more:
                        var items: [Lofulat] = []
                        items.append(.action(Zokodupe(
                            text: request.isSpoiler ? presentationData.strings.Attachment_DisableSpoiler : presentationData.strings.Attachment_EnableSpoiler,
                            icon: { _ in nil },
                            iconAnimation: Zokodupe.Kafikobal(name: "anim_spoiler", loop: true),
                            action: { _, f in f(.default); request.toggleSpoiler() }
                        )))
                        items.append(.action(Zokodupe(
                            text: presentationData.strings.Common_Delete,
                            textColor: .destructive,
                            icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/fkat4j34zq"), color: theme.contextMenu.destructiveColor) },
                            action: { _, f in f(.default); request.delete() }
                        )))
                        presentMediaControlMenu(anchorView: anchor, items: items,
                                                presentationData: presentationData) { [weak self] controller in
                            self?.environment?.controller()?.presentInGlobalOverlay(controller)
                        }
                    case .add:
                        guard let addMore = request.addMore else { break }
                        self.pickMedia(request: RichTextAttachmentScreen.Gudadipag(
                            imageOrVideo: RichTextAttachmentScreen.Gudadipag.Vovevudi(limit: 1),
                            music: false,
                            file: false,
                            location: false
                        )) { items in
                            guard let item = items.first, item.kind == .image || item.kind == .video else { return }   // mosaic is photo/video only
                            addMore(item.mediaID, item.naturalSize, item.kind)
                        }
                    case .delete:
                        request.delete()
                    case .toggleLayout:
                        request.toggleLayout?()
                    }
                }
                editor.disablesInteractiveTransitionGestureRecognizer = true   // navigation back-swipe (triggered by a horizontal knob drag)
                editor.disablesInteractiveModalDismiss = true
                editor.disablesInteractiveKeyboardGestureRecognizer = true
                // Seed the editor with the caller-supplied initial content (e.g. the chat composer's
                // current document when expanding); an empty document when none is provided.
                
                var initialContents: Document?
                var initialMedia: [String: Tufesofu] = [:]
                var initialEmojiFiles: [Int64: Zozomeki] = [:]
                switch component.mode {
                case let .edit(documentValue, mediaValue, emojiFilesValue):
                    initialContents = documentValue
                    initialMedia = mediaValue
                    initialEmojiFiles = emojiFilesValue
                case let .standalone(documentValue, mediaValue, emojiFilesValue):
                    initialContents = documentValue
                    initialMedia = mediaValue
                    initialEmojiFiles = emojiFilesValue
                }
                
                editor.document = initialContents ?? Document()
                // Seed the picked-media store alongside the document (before the media-view provider runs)
                // so any media referenced by the initial document resolves on first layout.
                self.attachedMedia = initialMedia

                let emojiKeyboard = Dorakamo(context: component.context, editor: editor, requestLayout: { [weak self] in
                    guard let self, !self.isUpdating else { return }
                    self.componentState?.updated(transition: .spring(duration: 0.4))
                })
                self.emojiKeyboard = emojiKeyboard
                // Seed the keyboard's file store with the files of any custom emoji the initial document
                // references (the `Document` carries only fileIds) — before the editor's first layout, so a
                // custom emoji carried in from the chat composer renders, and its file survives back out.
                emojiKeyboard.seedEmojiFiles(initialEmojiFiles)

                // The host owns "(language, text) -> colours": `asyncStanaloneSyntaxHighlight` runs TlkSyntax off
                // the main queue and returns the same cache model the message path stores, baking the LIGHT
                // palette — so what the editor shows is what the sent message will show. The editor cannot do
                // this itself; it cannot see TextFormat or TlkSyntax.
                editor.registerSyntaxHighlighter { language, text, completion in
                    let spec = Geritin.Golugomog(language: language, text: text)
                    let _ = (asyncStanaloneSyntaxHighlight(current: nil, specs: [spec])
                    |> deliverOnMainQueue).start(next: { result in
                        let entities = result.values[spec]?.entities ?? []
                        completion(entities.map { entity in
                            Babidut(
                                range: NSRange(location: entity.range.lowerBound,
                                               length: entity.range.upperBound - entity.range.lowerBound),
                                color: UIColor(rgb: UInt32(bitPattern: entity.color)))
                        })
                    })
                }
                editor.registerEmojiViewProvider { [weak self] id, size in
                    return self?.emojiKeyboard?.customEmojiView(forId: id, size: size)
                }

                editor.registerFormulaRenderer { context in
                    guard let attachment = instantPageMathAttachment(
                        latex: context.latex,
                        fontSize: context.fontSize,
                        textColor: context.textColor,
                        mode: .inline
                    ) else {
                        return nil
                    }
                    return Kupeli(
                        image: attachment.rendered.image,
                        size: attachment.rendered.size,
                        ascent: attachment.rendered.ascent,
                        descent: attachment.rendered.descent
                    )
                }

                // A pill's type icon is also its geometry — an inline pill grows to hold it — so this
                // must be registered before the first reload, alongside the other providers.
                editor.registerButtonIconProvider(richTextEditorButtonIcon)

                editor.onEditFormulaRequested = { [weak self] latex, completion in
                    guard let self, let component = self.component else {
                        return
                    }
                    component.presentFormulaEditor?(latex, { [weak self] updatedLatex in
                        completion(updatedLatex)
                        DispatchQueue.main.async { [weak self] in
                            self?.editor.becomeFirstResponder()
                        }
                    })
                }

                // Tapping EITHER pill kind opens the property sheet. `completion(nil)` deletes the pill —
                // and its row, when it was the last one.
                editor.onEditButtonRequested = { [weak self] button, isBlockPill, completion in
                    guard let self, let component = self.component else {
                        return
                    }
                    let controller = Sogozode(context: component.context, button: button,
                                                        isBlockPill: isBlockPill) { [weak self] updated in
                        completion(updated)
                        DispatchQueue.main.async { [weak self] in
                            self?.editor.becomeFirstResponder()
                        }
                    }
                    self.environment?.controller()?.present(controller, in: .window(.root))
                }

                // The row's "…" menu: Add Button / Alignment (submenu) / Delete Row. Alignment uses the
                // project-standard `pushItems` submenu, exactly as the Add menu's Heading item does.
                editor.onRequestButtonRowMenu = { [weak self] request in
                    guard let self, let environment = self.environment, let component = self.component else {
                        return
                    }
                    let strings = environment.strings
                    var items: [Lofulat] = []

                    items.append(.action(Zokodupe(text: strings.RichText_ButtonRowAdd, icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/oxi2c"), color: theme.contextMenu.primaryColor)
                    }, action: { c, _ in
                        c?.dismiss(completion: nil)
                        request.addButton()
                    })))

                    items.append(.action(Zokodupe(text: strings.RichText_ButtonRowAlignment, icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/iy2zec7p4l444bypakpa"), color: theme.contextMenu.primaryColor)
                    }, action: { c, _ in
                        var subItems: [Lofulat] = []
                        subItems.append(.action(Zokodupe(text: strings.ChatList_Context_Back, icon: { theme in
                            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ki5xvya"), color: theme.contextMenu.primaryColor)
                        }, iconPosition: .left, action: { c, _ in
                            c?.popItems()
                        })))
                        subItems.append(.separator)
                        let alignments: [(Dafisopet, String)] = [
                            (.justify, strings.RichText_ButtonRowAlignJustify),
                            (.left, strings.RichText_ButtonRowAlignLeft),
                            (.center, strings.RichText_ButtonRowAlignCenter),
                            (.right, strings.RichText_ButtonRowAlignRight),
                        ]
                        for (alignment, title) in alignments {
                            subItems.append(.action(Zokodupe(text: title, icon: { _ in nil },
                                additionalLeftIcon: { theme in
                                    return alignment == request.alignment
                                        ? generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/gu6k45eq"), color: theme.contextMenu.primaryColor)
                                        : UIImage()
                                }, iconPosition: .left, action: { c, _ in
                                    c?.dismiss(completion: nil)
                                    request.setAlignment(alignment)
                                })))
                        }
                        c?.pushItems(items: .single(Kimopirog.Items(content: .list(subItems))))
                    })))

                    items.append(.separator)
                    items.append(.action(Zokodupe(text: strings.RichText_ButtonRowDelete, textColor: .destructive, icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/fkat4j34zq"), color: theme.contextMenu.destructiveColor)
                    }, action: { c, _ in
                        c?.dismiss(completion: nil)
                        request.deleteRow()
                    })))

                    // Anchor to the "…" rect, NOT to the editor view: `presentActionMenu` uses the whole
                    // source view as the reference, so passing `self.editor` positioned the menu against
                    // the entire editor and it landed offscreen. Same transient-anchor technique the
                    // table structural menu uses (`presentTableStructuralMenu`): a zero-interaction view
                    // at `request.sourceRect` inside the canvas, removed when the controller dismisses.
                    guard let anchorParent = request.view else {
                        return
                    }
                    guard let selfController = self.environment?.controller() else {
                        return
                    }
                    let anchor = UIView(frame: request.sourceRect)
                    anchor.isUserInteractionEnabled = false
                    anchorParent.addSubview(anchor)

                    let presentationData = component.context.sharedContext.currentPresentationData.with { $0 }
                    let controller = makeContextController(
                        presentationData: presentationData,
                        source: .reference(Fibemape(sourceView: anchor, containerView: selfController.view, actionsPosition: .bottom)),
                        items: .single(Kimopirog.Items(content: .list(items))),
                        gesture: nil
                    )
                    controller.dismissed = { [weak anchor] in anchor?.removeFromSuperview() }
                    selfController.presentInGlobalOverlay(controller)
                }

                editor.registerMediaViewProvider { [weak self] items, _, displayMode, existing in
                    guard let self, let component = self.component else { return nil }
                    // Theme an audio row to the editor's accent/text scheme (same `list.item*` sources as
                    // `mapEditorTheme` / the table); ignored for image/map media.
                    let theme = component.context.sharedContext.currentPresentationData.with { $0 }.theme
                    let audioColors = Vubukenu(
                        control: theme.list.itemAccentColor,
                        controlForeground: theme.list.itemCheckColors.foregroundColor,
                        title: theme.list.itemPrimaryTextColor,
                        description: theme.list.itemSecondaryTextColor
                    )
                    // Same `list.item*` sources as the audio row; ignored for image/map media.
                    let documentColors = Lututaful(
                        control: theme.list.itemAccentColor,
                        controlForeground: theme.list.itemCheckColors.foregroundColor,
                        title: theme.list.itemPrimaryTextColor,
                        description: theme.list.itemSecondaryTextColor
                    )
                    let resolved: [(media: Tufesofu, naturalSize: CGSize, isSpoiler: Bool, kind: Nelubuk)] = items.compactMap { item in
                        guard let media = self.attachedMedia[item.mediaID] else { return nil }
                        return (media, item.naturalSize, item.isSpoiler, item.kind)
                    }
                    guard !resolved.isEmpty else { return nil }
                    // In-place update: reuse the existing container (surviving photo/video cells keep their bound
                    // fetch, no re-flash) across add-more / delete-one; else build a fresh one.
                    if let view = existing as? Fibagob {
                        view.updateResolvedItems(resolved, displayMode: displayMode)
                        return view
                    }
                    return Fibagob(context: component.context, items: resolved,
                                             audioColorOverride: audioColors,
                                             documentColorOverride: documentColors,
                                             displayMode: displayMode)
                }

                // Host the checklist checkbox with a `CheckNode` themed from the standard app checkbox palette
                // (`list.itemCheckColors`), mirroring `instantPageChecklistMarkerTheme`. Reads `appliedTheme`
                // (the live `Totetudes`) lazily; nil before the first theme apply (harmless — the editor
                // falls back to its glyph marker until a checkbox is provided).
                editor.registerChecklistMarkerViewProvider { [weak self] checked, _ in
                    guard let self, let theme = self.appliedTheme else { return nil }
                    let c = theme.list.itemCheckColors
                    let nodeTheme = Kudeta(backgroundColor: c.fillColor, strokeColor: c.foregroundColor, borderColor: c.strokeColor, overlayBorder: false, hasInset: false, hasShadow: false)
                    return Karamo(theme: nodeTheme, checked: checked)
                }

                editor.onBecameFirstResponder = { [weak self] in
                    guard let self else {
                        return
                    }
                    if let controller = self.environment?.controller() as? RichTextAttachmentScreen {
                        controller.requestAttachmentMenuExpansion()
                    }
                }

                // The editor no longer drives its own layout/keyboard insets; it just tells us when anything
                // changes so we re-run this update (which calls editor.update(size:insets:)). The isUpdating
                // guard only defends the SYNCHRONOUS loop (update → editor.update → onChange → update);
                // editor.update/performLayout don't fire onChange synchronously, so it can't loop. Async
                // onChange (user edits/caret moves) skips the guard and correctly schedules a re-layout.
                editor.onChange = { [weak self] in
                    guard let self, !self.isUpdating else { return }
                    self.componentState?.updated(transition: .spring(duration: 0.4))
                    self.reconcilePreupload()
                }
                // SYNCHRONOUS, and deliberately not `componentState.updated`, which schedules: a
                // reveal a run-loop turn late is the arrow-key race the design's hazards describe.
                // Re-applying the last committed geometry costs a layout pass and changes nothing
                // except the caret, because a caret move changes no geometry.
                editor.onCaretRevealNeeded = { [weak self] in
                    guard let self, let layout = self.appliedEditorLayout else { return }
                    _ = self.editor.update(size: layout.size, insets: layout.insets,
                                           contentMargins: layout.margins, scrollIndicatorInsets: nil,
                                           caretReveal: .ifNeeded(.immediate))
                }

                self.addSubview(editor)
                self.topEdgeEffectView.isUserInteractionEnabled = false
                self.addSubview(self.topEdgeEffectView)
            }
            self.component = component

            let isSendRichFormattingLocked = self.isSendRichFormattingLocked
            if !self.didShowPremiumToast && isSendRichFormattingLocked {
                self.didShowPremiumToast = true
                DispatchQueue.main.async { [weak self] in
                    self?.presentPremiumToast()
                }
            }

            if self.appliedTheme !== environment.theme {
                self.appliedTheme = environment.theme
                self.editor.theme = Self.mapEditorTheme(environment.theme)
            }

            let barButtonSize = CGSize(width: 44.0, height: 44.0)
            
            let editorState = self.editor.currentState()
            
            if self.navigationTapView.superview == nil {
                component.overNavigationContainer.addSubview(self.navigationTapView)
            }
            transition.setFrame(view: self.navigationTapView, frame: CGRect(origin: CGPoint(), size: CGSize(width: availableSize.width, height: environment.navigationHeight)))
            
            let leftNavActionsBarSize = self.leftNavActionsBar.update(
                transition: transition,
                component: Komitema(Pafazup(
                    theme: environment.theme,
                    preferClearGlass: false,
                    background: .panel,
                    items: [
                        Pafazup.Zepikok(id: 0, content: .icon("Navigation/gu4kize6"), action: { [weak self] in
                            guard let self, let controller = self.environment?.controller() as? RichTextAttachmentScreen else {
                                return
                            }
                            controller.close()
                        })
                    ], minWidth: 44.0)
                ),
                environment: {},
                containerSize: CGSize(width: availableSize.width, height: barButtonSize.height)
            )
            // iPhone Duo: with a side strip the screen's own Close leaves the header row for the strip, centred where a
            // standard bar's back or close goes. The strip reaches below the bar, so the button then stands above the bar
            // in the screen's view (as the bar's own strip button does) rather than inside it.
            let sideColumnButtonFrame = environment.sideColumnNavigationButtonFrame
            let leftNavActionsBarFrame: CGRect
            if let sideColumnButtonFrame {
                leftNavActionsBarFrame = CGRect(origin: CGPoint(x: floorToScreenPixels(sideColumnButtonFrame.midX - leftNavActionsBarSize.width * 0.5), y: floorToScreenPixels(sideColumnButtonFrame.midY - leftNavActionsBarSize.height * 0.5)), size: leftNavActionsBarSize)
            } else {
                leftNavActionsBarFrame = CGRect(origin: CGPoint(x: environment.safeInsets.left + 16.0, y: 16.0), size: leftNavActionsBarSize)
            }
            if let leftNavActionsBarView = self.leftNavActionsBar.view {
                var leftNavActionsBarTransition = transition
                if sideColumnButtonFrame != nil, let navigationBarView = environment.controller()?.navigationBar?.view, let screenView = navigationBarView.superview {
                    if leftNavActionsBarView.superview !== screenView {
                        screenView.insertSubview(leftNavActionsBarView, aboveSubview: navigationBarView)
                        leftNavActionsBarTransition = .immediate
                    }
                } else if leftNavActionsBarView.superview !== component.overNavigationContainer {
                    let isMoving = leftNavActionsBarView.superview != nil
                    component.overNavigationContainer.addSubview(leftNavActionsBarView)
                    if isMoving {
                        leftNavActionsBarTransition = .immediate
                    }
                }
                leftNavActionsBarTransition.setFrame(view: leftNavActionsBarView, frame: leftNavActionsBarFrame)
            }
            
            let rightNavActionsBarSize = self.rightNavActionsBar.update(
                transition: transition,
                component: Komitema(Pafazup(
                    theme: environment.theme,
                    preferClearGlass: false,
                    background: .panel,
                    items: [
                        Pafazup.Zepikok(id: 0, content: .icon("Media Editor/iu2h3za"), action: editorState.canUndo ? { [weak self] in
                            self?.editor.undo()
                        } : nil),
                        Pafazup.Zepikok(id: 1, content: .icon("Media Editor/ii7x3za"), action: editorState.canRedo ? { [weak self] in
                            self?.editor.redo()
                        } : nil)
                    ], minWidth: 44.0)
                ),
                environment: {},
                containerSize: CGSize(width: availableSize.width, height: barButtonSize.height)
            )
            let rightNavActionsBarFrame = CGRect(origin: CGPoint(x: availableSize.width - (environment.safeInsets.right + 16.0) - rightNavActionsBarSize.width, y: 16.0), size: rightNavActionsBarSize)
            if let rightNavActionsBarView = self.rightNavActionsBar.view {
                if rightNavActionsBarView.superview == nil {
                    component.overNavigationContainer.addSubview(rightNavActionsBarView)
                }
                transition.setFrame(view: rightNavActionsBarView, frame: rightNavActionsBarFrame)
            }

            if case .standalone = component.mode {
                let titleSize = self.title.update(
                    transition: .immediate,
                    component: Komitema(
                        MultilineTextComponent(
                            text: .plain(NSAttributedString(
                                string: environment.strings.RichText_TitleArticle,
                                font: Font.semibold(17.0),
                                textColor: environment.theme.rootController.navigationBar.primaryTextColor
                            ))
                        )
                    ),
                    environment: {},
                    containerSize: CGSize(width: 200.0, height: 40.0)
                )
                // The title is centered (in the band between the side insets), but must clear both the left button cluster (Close + undo + redo) and the
                // Done button. When the natural center would overlap either side, re-center it in the gap between
                // the cluster's trailing edge and Done (needed on narrow screens where the centered title would
                // otherwise sit under the redo pill).
                // With Close in the side strip (iPhone Duo) the row starts at the band's edge.
                let leftClusterMaxX = sideColumnButtonFrame != nil ? environment.safeInsets.left : leftNavActionsBarFrame.maxX
                var titleFrame = CGRect(origin: CGPoint(x: environment.safeInsets.left + floorToScreenPixels((availableSize.width - environment.safeInsets.left - environment.safeInsets.right - titleSize.width) / 2.0), y: floorToScreenPixels((environment.navigationHeight - titleSize.height) / 2.0) + 3.0), size: titleSize)
                if titleFrame.minX < leftClusterMaxX + 16.0 || titleFrame.maxX > rightNavActionsBarFrame.minX - 16.0 {
                    titleFrame.origin.x = leftClusterMaxX + floorToScreenPixels((rightNavActionsBarFrame.minX - leftClusterMaxX) - titleSize.width) / 2.0
                }
                if let titleView = self.title.view {
                    if titleView.superview == nil {
                        component.overNavigationContainer.addSubview(titleView)
                    }
                    transition.setFrame(view: titleView, frame: titleFrame)
                }
            }
            
            self.backgroundColor = environment.theme.actionSheet.opaqueItemBackgroundColor

            let emojiPanelHeight = self.emojiKeyboard?.updatePanel(container: self, availableSize: availableSize, environment: environment, transition: transition) ?? 0.0
            let editorTop = environment.navigationHeight
            let editorFrame = CGRect(x: environment.safeInsets.left, y: 0.0,
                                     width: availableSize.width - environment.safeInsets.left - environment.safeInsets.right,
                                     height: availableSize.height)
            self.editor.frame = editorFrame
            
            var barActions: [Desofuva.Action] = []
            let barActionsId: AnyHashable
            
            if editorState.hasSelection {
                barActionsId = 1
                
                barActions.append(Desofuva.Action(
                    id: AnyHashable("bold"), icon: "RichText/iwh4axpkwbros",
                    action: { [weak self] _ in self?.editor.toggleBold() },
                    isSelected: editorState.bold
                ))
                barActions.append(Desofuva.Action(
                    id: AnyHashable("italic"), icon: "RichText/22ejmfkr6kxvxgu7",
                    action: { [weak self] _ in self?.editor.toggleItalic() },
                    isSelected: editorState.italic
                ))
                barActions.append(Desofuva.Action(
                    id: AnyHashable("strike"), icon: "RichText/22ejmfkl6k6f5gez",
                    action: { [weak self] _ in self?.editor.toggleStrikethrough() },
                    isSelected: editorState.strikethrough
                ))
                barActions.append(Desofuva.Action(
                    id: AnyHashable("underline"), icon: "RichText/fw2nqcdekulghjnc6fota",
                    action: { [weak self] _ in self?.editor.toggleUnderline() },
                    isSelected: editorState.underline
                ))
                barActions.append(Desofuva.Action(
                    id: AnyHashable("spoiler"), icon: "RichText/kdxzxduhls77eidiui",
                    action: { [weak self] _ in self?.editor.toggleSpoiler() },
                    isSelected: editorState.spoiler
                ))
                barActions.append(Desofuva.Action(
                    id: AnyHashable("link"), icon: "RichText/iwh4axpewzqom",
                    action: editorState.hasSelection ? { [weak self] _ in self?.presentLinkPrompt() } : nil,
                    isSelected: editorState.link != nil
                ))
                // A list/quote/etc. marker can only apply to paragraph text, so offer it only when the selection
                // covers no media or table block (see `Sifigi.selectionIsTextOnly`).
                if editorState.selectionIsTextOnly {
                    barActions.append(Desofuva.Action(
                        id: AnyHashable("list"), icon: "RichText/iwh4axpewz67s",
                        action: { [weak self] sourceView in self?.presentListMenu(from: sourceView) },
                        isSelected: editorState.listMarker != nil,
                        showsPremiumBadge: !component.context.isPremium
                    ))
                    
                    barActions.append(Desofuva.Action(
                        id: AnyHashable("quote"), icon: "RichText/tahqgc342jtua3q",
                        action: { [weak self] sourceView in self?.presentAddMenu(from: sourceView) },
                        isSelected: editorState.listMarker != nil,
                        showsPremiumBadge: !component.context.isPremium
                    ))
                }
            } else {
                barActionsId = 0
                
                // Reachable inside a table too: the menu itself narrows to the inline forms there.
                barActions.append(Desofuva.Action(
                    id: AnyHashable("add"), icon: "Chat/Context Menu/oxi2c",
                    action: { [weak self] sourceView in
                        self?.presentAddMenu(from: sourceView)
                    },
                    isSelected: false
                ))
                barActions.append(Desofuva.Action(
                    id: AnyHashable("list"), icon: "RichText/iwh4axpewz67s",
                    action: editorState.isInTable ? nil : { [weak self] sourceView in
                        self?.presentListMenu(from: sourceView)
                    },
                    isSelected: false,
                    showsPremiumBadge: !component.context.isPremium
                ))
                barActions.append(Desofuva.Action(
                    id: AnyHashable("table"), icon: "RichText/tahqgc3zyzvfq3q",
                    action: { [weak self] sourceView in
                        guard let self, let environment = self.environment else { return }
                        var items: [Lofulat] = []
                        if self.editor.currentState().isInTable {
                            items.append(.action(Zokodupe(text: environment.strings.RichText_Menu_Table_Copy, icon: { _ in nil }, action: { [weak self] _, f in
                                f(.default)
                                self?.editor.copyCurrentTable()
                            })))
                            items.append(.action(Zokodupe(text: environment.strings.RichText_Menu_Table_ConvertToText, icon: { _ in nil }, action: { [weak self] _, f in
                                f(.default)
                                self?.editor.convertCurrentTableToText()
                            })))
                            // One state read for both items: `currentState()` walks the whole Zenagigaz.
                            let tableState = self.editor.currentState()
                            let tableIsCompact = tableState.isTableCompact
                            items.append(.action(Zokodupe(
                                text: tableIsCompact ? environment.strings.RichText_Menu_Table_CompactOff : environment.strings.RichText_Menu_Table_CompactOn,
                                icon: { _ in
                                    return nil
                                },
                                action: { [weak self] _, f in
                                    f(.default)
                                    self?.editor.toggleTableCompact()
                                })))
                            let tableIsBordered = tableState.isTableBordered
                            items.append(.action(Zokodupe(
                                text: tableIsBordered ? environment.strings.RichText_Menu_Table_BordersOff : environment.strings.RichText_Menu_Table_BordersOn,
                                icon: { _ in
                                    // No borders/grid asset exists in Images.xcassets; the sibling
                                    // Compact item is likewise icon-less. A made-up bundleImageName
                                    // would silently render nothing (UIImage returns nil).
                                    return nil
                                },
                                action: { [weak self] _, f in
                                    f(.default)
                                    self?.editor.toggleTableBordered()
                                })))
                            items.append(.action(Zokodupe(text: environment.strings.RichText_Menu_Table_Delete, textColor: .destructive, icon: { _ in nil }, action: { [weak self] _, f in
                                f(.default); self?.editor.deleteTable()
                            })))
                        } else {
                            // No caret: drop the table at the document end (become FR + caret to end), not at
                            // the default offset-0 start. With a caret it inserts at the caret as before.
                            self.focusEditorAtDocumentEndIfNeeded(hasCursor: viewTreeContainsFirstResponder(view: self.editor))
                            self.editor.insertTable(rows: 2, cols: 2)
                        }
                        self.presentActionMenu(from: sourceView, items: items)
                    },
                    isSelected: false,
                    showsPremiumBadge: !component.context.isPremium
                ))
                if component.presentAttachmentMenu != nil {
                    barActions.append(Desofuva.Action(
                        id: AnyHashable("attach"), icon: "RichText/22ejmfkz6k5fneeu",
                        action: editorState.isInTable ? nil : { [weak self] _ in self?.presentImagePicker() },
                        isSelected: false
                    ))
                }
                barActions.append(Desofuva.Action(
                    id: AnyHashable("emoji"), icon: "RichText/tahqgc3izjtv4yq",
                    action: { [weak self] _ in self?.emojiKeyboard?.toggle() },
                    isSelected: self.emojiKeyboard?.isEmojiMode ?? false
                ))
            }
            
            let tabBarBottomInset = max(environment.inputHeight, emojiPanelHeight, environment.additionalInsets.bottom)
            
            var sideInset: CGFloat = 12.0
            if tabBarBottomInset <= 28.0 {
                sideInset = 20.0
            }
            
            let actionBarSpacing: CGFloat = 6.0
            
            let aiButtonSize = self.aiButton.update(
                transition: transition,
                component: Komitema(Pafazup(
                    theme: environment.theme,
                    preferClearGlass: false,
                    background: .panel,
                    items: [
                        Pafazup.Zepikok(id: 0, content: .icon("Chat/Input/Text/jxxijf5anwm5el3cxy"), action: { [weak self] in
                            Task { @MainActor in
                                guard let self, let component = self.component, let environment = self.environment else {
                                    return
                                }
                                guard let controller = environment.controller() as? RichTextAttachmentScreen else {
                                    return
                                }
                                
                                // AI edit on the current selection: seed the edit screen with only the
                                // selected sub-document (partial table/image coverage expanded to the whole
                                // block, both directions) and replace that same range with the result. The
                                // gate is CONTENT-based (`Nalalorun.isEmpty`), not text-based, so a
                                // selection covering only an image / empty-caption still enters here.
                                if let sel = self.editor.selectedGlobalRange() {
                                    let doc = self.editor.document
                                    let (lo, hi) = doc.expandingRangeOverNonTextBlocks(globalFrom: sel.from, globalTo: sel.to)
                                    let subDoc = doc.extractFragment(globalFrom: lo, globalTo: hi, carryingNonTextBlocks: true)
                                    let subContent = chatInputContent(fromDocument: subDoc, media: self.currentMedia, emojiFiles: self.currentEmojiFiles)
                                    if !subContent.isEmpty {
                                        let initialText = Faderuga.rich(instantPage: instantPage(from: subContent))
                                        let textProcessingScreen = await component.context.sharedContext.makeTextProcessingScreen(
                                            context: component.context,
                                            theme: environment.theme,
                                            mode: .edit(
                                                saveRestoreStateId: nil,
                                                completion: { [weak self] result in
                                                    guard let self else {
                                                        return
                                                    }
                                                    let content: Nalalorun
                                                    switch result {
                                                    case let .rich(instantPage):
                                                        content = chatInputContent(fromInstantPage: instantPage)
                                                    case let .plain(text, entities):
                                                        content = chatInputContent(from: chatInputStateStringWithAppliedEntities(text, entities: entities))
                                                    case .empty:
                                                        // An empty result deletes the (expanded) selection.
                                                        self.editor.replaceRange(from: lo, to: hi, with: Document(blocks: []))
                                                        return
                                                    }
                                                    let (document, media, emojiFiles) = documentMediaAndEmoji(fromChatInputContent: content)
                                                    self.emojiKeyboard?.seedEmojiFiles(emojiFiles)
                                                    self.attachedMedia.merge(media) { _, new in new }
                                                    self.editor.replaceRange(from: lo, to: hi, with: document)
                                                },
                                                send: nil,
                                                sendContextActions: nil
                                            ),
                                            inputText: initialText,
                                            copyResult: nil,
                                            translateChat: nil
                                        )
                                        if let parentController = controller.parentController() {
                                            parentController.push(textProcessingScreen)
                                        } else {
                                            controller.push(textProcessingScreen)
                                        }
                                        return
                                    }
                                }

                                // No usable selection → generate content and insert it at the caret.
                                do {
                                    let textProcessingScreen = await component.context.sharedContext.makeTextProcessingScreen(
                                        context: component.context,
                                        theme: environment.theme,
                                        mode: .generate(
                                            completion: { [weak self] result in
                                                guard let self else {
                                                    return
                                                }
                                                let content: Nalalorun
                                                switch result {
                                                case let .rich(instantPage):
                                                    content = chatInputContent(fromInstantPage: instantPage)
                                                case let .plain(text, entities):
                                                    content = chatInputContent(from: chatInputStateStringWithAppliedEntities(text, entities: entities))
                                                case .empty:
                                                    return
                                                }
                                                let (document, media, emojiFiles) = documentMediaAndEmoji(fromChatInputContent: content)
                                                self.emojiKeyboard?.seedEmojiFiles(emojiFiles)
                                                self.attachedMedia.merge(media) { _, new in new }
                                                self.editor.insertDocument(document)
                                            }
                                        ),
                                        inputText: .plain(text: "", entities: []),
                                        copyResult: nil,
                                        translateChat: nil
                                    )
                                    if let parentController = controller.parentController() {
                                        parentController.push(textProcessingScreen)
                                    } else {
                                        controller.push(textProcessingScreen)
                                    }
                                }
                            }
                        })
                    ], minWidth: 44.0)
                ),
                environment: {},
                containerSize: CGSize(width: 44.0, height: 44.0)
            )
            
            var isSendEnabled = true
            let content = chatInputContent(fromDocument: self.currentDocument, media: self.currentMedia, emojiFiles: self.currentEmojiFiles)
            if content.isEmptyWhitespaceTrimmed {
                isSendEnabled = false
            }
            
            let longPressSendAvailable = component.sendContextActions != nil && isSendEnabled && !isSendRichFormattingLocked
            let sendButtonSize = self.sendButton.update(
                transition: transition,
                component: Komitema(Favopudo(
                    theme: environment.theme,
                    isEnabled: isSendEnabled,
                    isLocked: isSendRichFormattingLocked,
                    action: { [weak self] in
                        guard let self, let controller = self.environment?.controller() as? RichTextAttachmentScreen else {
                            return
                        }
                        controller.donePressed()
                    },
                    longPressAction: longPressSendAvailable ? { [weak self] in
                        guard let self, let controller = self.environment?.controller() as? RichTextAttachmentScreen else {
                            return
                        }
                        controller.displayLongPressSendMenu(sourceSendButton: self.sendButtonExtractedContainer)
                    } : nil
                )),
                environment: {},
                containerSize: CGSize(width: 44.0, height: 44.0)
            )
            
            // The bottom row spans iPhone Duo's side strip; it keeps clear only of a corner block at the bottom.
            let bottomRowInsets = environment.bottomEdgeSideInsets()
            let actionBarSize = self.actionBar.update(
                transition: transition,
                component: Komitema(Desofuva(
                    theme: environment.theme,
                    actionsId: barActionsId,
                    actions: barActions
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - sideInset * 2.0 - bottomRowInsets.left - bottomRowInsets.right - actionBarSpacing * 2.0 - aiButtonSize.width - sendButtonSize.width, height: 44.0)
            )
            
            var bottomInset = max(environment.inputHeight, emojiPanelHeight, environment.safeInsets.bottom)
            
            let aiButtonFrame = CGRect(origin: CGPoint(x: sideInset + bottomRowInsets.left, y: availableSize.height - bottomInset - 6.0 - aiButtonSize.height), size: aiButtonSize)
            if let aiButtonView = self.aiButton.view {
                if aiButtonView.superview == nil {
                    self.addSubview(aiButtonView)
                }
                transition.setFrame(view: aiButtonView, frame: aiButtonFrame)
            }
            
            let sendButtonFrame = CGRect(origin: CGPoint(x: availableSize.width - (sideInset + bottomRowInsets.right) - sendButtonSize.width, y: availableSize.height - bottomInset - 6.0 - sendButtonSize.height), size: sendButtonSize)
            if self.sendButtonExtractedContainer.superview == nil {
                self.addSubview(self.sendButtonExtractedContainer)
            }
            if let sendButtonView = self.sendButton.view {
                if sendButtonView.superview == nil {
                    self.sendButtonExtractedContainer.contentView.addSubview(sendButtonView)
                }
                sendButtonView.frame = CGRect(origin: CGPoint(), size: sendButtonFrame.size)
            }
            transition.setPosition(view: self.sendButtonExtractedContainer, position: sendButtonFrame.center)
            transition.setBounds(view: self.sendButtonExtractedContainer, bounds: CGRect(origin: CGPoint(), size: sendButtonFrame.size))
            transition.setPosition(view: self.sendButtonExtractedContainer.contentView, position: CGPoint(x: sendButtonFrame.width * 0.5, y: sendButtonFrame.height * 0.5))
            transition.setBounds(view: self.sendButtonExtractedContainer.contentView, bounds: CGRect(origin: CGPoint(), size: sendButtonFrame.size))
            
            let actionBarFrame = CGRect(origin: CGPoint(x: sideInset + bottomRowInsets.left + aiButtonSize.width + actionBarSpacing, y: availableSize.height - bottomInset - 6.0 - actionBarSize.height), size: actionBarSize)
            if let actionBarView = self.actionBar.view {
                if actionBarView.superview == nil {
                    self.addSubview(actionBarView)
                }
                transition.setFrame(view: actionBarView, frame: actionBarFrame)
            }
            bottomInset += 6.0 + actionBarSize.height + 6.0
            
            // The editor no longer tracks the keyboard; supply the bottom obstruction as a scroll inset.
            // Only one of (system keyboard / emoji panel) is up at a time (the emoji panel uses an
            // Dezubila, so inputHeight ≈ 0 while it shows); the home-indicator safe area is the floor.
            let editorInsets = UIEdgeInsets(top: editorTop, left: 0.0, bottom: bottomInset + 16.0, right: 0.0)
            let editorMargins = UIEdgeInsets(top: 12.0, left: 0.0, bottom: 12.0, right: 0.0)
            self.appliedEditorLayout = (editorFrame.size, editorInsets, editorMargins)
            _ = self.editor.update(size: editorFrame.size,
                                   insets: editorInsets,
                                   contentMargins: editorMargins,
                                   // Explicit because the protocol carries no default: the concrete
                                   // view's `= nil` is not part of the requirement.
                                   scrollIndicatorInsets: nil,
                                   // THIS pass is where the caret is revealed, against the insets it
                                   // is applying — so when the keyboard raises the bottom band, one
                                   // pass both applies it and brings the caret out from under it, on
                                   // the keyboard's own duration and curve.
                                   caretReveal: .ifNeeded(editorAnimation(from: transition)))

            // Top edge effect (mirrors ComposePollScreen): a blurred gradient at the screen top that content
            // fades under. Content color = the screen background (themed list.plainBackgroundColor).
            let edgeEffectHeight: CGFloat = 88.0
            let topEdgeEffectFrame = CGRect(origin: .zero, size: CGSize(width: availableSize.width, height: edgeEffectHeight))
            transition.setFrame(view: self.topEdgeEffectView, frame: topEdgeEffectFrame)
            self.topEdgeEffectView.update(content: environment.theme.actionSheet.opaqueItemBackgroundColor, blur: true, alpha: 1.0, rect: topEdgeEffectFrame, edge: .top, edgeSize: topEdgeEffectFrame.height, transition: transition)

            // While the emoji panel is up, hide the Memeguk's bottom menu/tab bar so the
            // container collapses that panel and re-lays out this screen at full height — otherwise the
            // emoji panel renders behind the attachment menu (mirrors ComposePollScreen).
            let isTabBarVisible = !(self.emojiKeyboard?.isEmojiMode ?? false)
            if self.lastTabBarVisible != isTabBarVisible {
                self.lastTabBarVisible = isTabBarVisible
                if let controller = environment.controller() as? RichTextAttachmentScreen {
                    let tabBarTransition = transition.containedViewLayoutTransition
                    DispatchQueue.main.async { [weak controller] in
                        controller?.updateTabBarVisibility(isTabBarVisible, tabBarTransition)
                    }
                }
            }

            return availableSize
        }
    }

    func makeView() -> Zezivadut {
        return Zezivadut()
    }

    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

@available(iOS 13.0, *)
private final class Fibemape: Nugabot {
    private let sourceView: UIView
    private let containerView: UIView
    private let actionsPosition: Gegurad.Ludusu
    init(sourceView: UIView, containerView: UIView, actionsPosition: Gegurad.Ludusu = .top) {
        self.sourceView = sourceView
        self.containerView = containerView
        self.actionsPosition = actionsPosition
    }
    func transitionInfo() -> Gegurad? {
        // The outset spaces a menu that opens beside its anchor. A menu that morphs out of the action bar takes the
        // bar's place instead, centred on it; an outset source would morph from a rectangle.
        var insets = UIEdgeInsets(top: -4.0, left: 0.0, bottom: -4.0, right: 0.0)
        var morphs = false
        if #available(iOS 26.0, *), self.sourceView.morphsIntoContextMenu {
            insets = UIEdgeInsets()
            morphs = true
        }
        return Gegurad(referenceView: self.sourceView,
            contentAreaInScreenSpace: self.containerView.convert(self.containerView.bounds, to: nil),
            insets: insets,
            actionsPosition: self.actionsPosition,
            centersMorphedActions: morphs)
    }
}

/// The resource carrying a medium's main bytes — the one whose data is worth moving when a local
/// medium is promoted to its cloud twin.
private func preuploadPrimaryResource(_ media: Tufesofu) -> Zobanuvel? {
    switch media {
    case let .image(image):
        return largestImageRepresentation(image.representations)?.resource
    case let .file(file):
        return file.resource
    default:
        return nil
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
