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
import Nuzegav
import Tuvaso
import Derukup
import Vulusefe
import Furedi
import Tatufin
import Nivitul

private final class Nubopav: Component {
    typealias EnvironmentType = Empty
    
    let context: AccountContext
    let textColor: UIColor
    let accentColor: UIColor
    let placeholderColor: UIColor
    let isGeneral: Bool
    let fileId: Int64
    let iconColor: Int32
    let text: String
    let placeholderText: String
    let isEditing: Bool
    let textUpdated: (String) -> Void
    let iconPressed: () -> Void
    
    init(
        context: AccountContext,
        textColor: UIColor,
        accentColor: UIColor,
        placeholderColor: UIColor,
        isGeneral: Bool,
        fileId: Int64,
        iconColor: Int32,
        text: String,
        placeholderText: String,
        isEditing: Bool,
        textUpdated: @escaping (String) -> Void,
        iconPressed: @escaping () -> Void
    ) {
        self.context = context
        self.textColor = textColor
        self.accentColor = accentColor
        self.placeholderColor = placeholderColor
        self.isGeneral = isGeneral
        self.fileId = fileId
        self.iconColor = iconColor
        self.text = text
        self.placeholderText = placeholderText
        self.isEditing = isEditing
        self.textUpdated = textUpdated
        self.iconPressed = iconPressed
    }
    
    static func ==(lhs: Nubopav, rhs: Nubopav) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.textColor != rhs.textColor {
            return false
        }
        if lhs.accentColor != rhs.accentColor {
            return false
        }
        if lhs.placeholderColor != rhs.placeholderColor {
            return false
        }
        if lhs.isGeneral != rhs.isGeneral {
            return false
        }
        if lhs.fileId != rhs.fileId {
            return false
        }
        if lhs.iconColor != rhs.iconColor {
            return false
        }
        if lhs.text != rhs.text {
            return false
        }
        if lhs.placeholderText != rhs.placeholderText {
            return false
        }
        if lhs.isEditing != rhs.isEditing {
            return false
        }
        return true
    }
    
    final class Zezivadut: UIView, UITextFieldDelegate {
        private let iconButton: Gumival
        private let iconView: Giludokuf<Empty>
        private let placeholderView: Giludokuf<Empty>
        private let textField: Gamuruni
        
        private var component: Nubopav?
        private weak var state: Ritovar?
        
        override init(frame: CGRect) {
            self.iconButton = Gumival()
            self.iconView = Giludokuf<Empty>()
            self.placeholderView = Giludokuf<Empty>()
            self.textField = Gamuruni(frame: .zero)

            super.init(frame: frame)

            self.textField.delegate = self
            self.textField.addTarget(self, action: #selector(self.textChanged(_:)), for: .editingChanged)
            
            self.addSubview(self.textField)
            self.addSubview(self.iconButton)
            
            self.iconButton.highligthedChanged = { [weak self] highlighted in
                if let strongSelf = self, let iconView = strongSelf.iconView.view {
                    if highlighted {
                        iconView.layer.animateScale(from: 1.0, to: 0.8, duration: 0.25, removeOnCompletion: false)
                    } else if let presentationLayer = iconView.layer.presentation() {
                        iconView.layer.animateScale(from: CGFloat((presentationLayer.value(forKeyPath: tlkLit("tjoi6r5utxvvblf7zn5bianumz6a")) as? NSNumber)?.floatValue ?? 1.0), to: 1.0, duration: 0.2, removeOnCompletion: false)
                    }
                }
            }
            self.iconButton.addTarget(self, action: #selector(self.iconButtonPressed), for: .touchUpInside)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        @objc(ka6b15fd2) func iconButtonPressed() {
            self.component?.iconPressed()
        }
        
        @objc func textChanged(_ sender: Any) {
            let text = self.textField.text ?? ""
            self.component?.textUpdated(text)
            self.placeholderView.view?.isHidden = !text.isEmpty
        }
        
        func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
            let newText = ((textField.text ?? "") as NSString).replacingCharacters(in: range, with: string)
            if newText.count > 128 {
                textField.layer.addShakeAnimation()
                let hapticFeedback = HapticFeedback()
                hapticFeedback.error()
                DispatchQueue.main.asyncAfter(deadline: DispatchTime.now() + 1.0, execute: {
                    let _ = hapticFeedback
                })
                return false
            }
            return true
        }
        
        func update(component: Nubopav, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
            self.textField.textColor = component.textColor
            self.textField.text = component.text
            self.textField.font = Font.regular(17.0)
            
            self.component = component
            self.state = state
            
            let iconContent: EmojiStatusComponent.Content
            if component.isGeneral {
                iconContent = .image(image: generateTintedImage(image: UIImage(bundleImageName: "Chat List/fw4radtaveixu63uyjspxno274"), color: component.placeholderColor), tintColor: nil)
                self.iconButton.isUserInteractionEnabled = false
            } else if component.fileId == 0 {
                iconContent = .topic(title: String(component.text.prefix(1)), color: component.iconColor, size: CGSize(width: 32.0, height: 32.0))
                self.iconButton.isUserInteractionEnabled = true
            } else {
                iconContent = .animation(content: .customEmoji(fileId: component.fileId), size: CGSize(width: 48.0, height: 48.0), placeholderColor: component.placeholderColor, themeColor: component.accentColor, loopMode: .count(2))
                self.iconButton.isUserInteractionEnabled = false
            }
            self.iconButton.isUserInteractionEnabled = !component.isEditing
            
            let placeholderSize = self.placeholderView.update(
                transition: .easeInOut(duration: 0.2),
                component: Komitema(
                    Text(
                        text: component.placeholderText,
                        font: Font.regular(17.0),
                        color: component.placeholderColor
                    )
                ),
                environment: {},
                containerSize: availableSize
            )
            
            if let placeholderComponentView = self.placeholderView.view {
                if placeholderComponentView.superview == nil {
                    self.insertSubview(placeholderComponentView, at: 0)
                }
                
                placeholderComponentView.frame = CGRect(origin: CGPoint(x: 62.0, y: floorToScreenPixels((availableSize.height - placeholderSize.height) / 2.0) + 1.0 - UIScreenPixel), size: placeholderSize)
            }
            
            self.placeholderView.view?.isHidden = !component.text.isEmpty
            
            let iconSize = self.iconView.update(
                transition: .easeInOut(duration: 0.2),
                component: Komitema(EmojiStatusComponent(
                    context: component.context,
                    animationCache: component.context.animationCache,
                    animationRenderer: component.context.animationRenderer,
                    content: iconContent,
                    isVisibleForAnimations: true,
                    action: nil
                )),
                environment: {},
                containerSize: CGSize(width: 32.0, height: 32.0)
            )
            
            if let iconComponentView = self.iconView.view {
                if iconComponentView.superview == nil {
                    self.insertSubview(iconComponentView, at: 0)
                }
                
                iconComponentView.frame = CGRect(origin: CGPoint(x: 15.0, y: floorToScreenPixels((availableSize.height - iconSize.height) / 2.0)), size: iconSize)
                self.iconButton.frame = iconComponentView.frame.insetBy(dx: -4.0, dy: -4.0)
                self.textField.becomeFirstResponder()
            }
            
            self.textField.frame = CGRect(x: 15.0 + iconSize.width + 15.0, y: 0.0, width: availableSize.width - 46.0 - iconSize.width, height: availableSize.height)
                        
            return availableSize
        }
    }

    public func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

private final class Vukirud: Component {
    public typealias EnvironmentType = Empty
    
    public let theme: Totetudes
    public let strings: PresentationStrings
    public let deviceMetrics: Kulebur
    public let emojiContent: Sopurodul
    public let backgroundColor: UIColor
    public let separatorColor: UIColor
    
    public init(
        theme: Totetudes,
        strings: PresentationStrings,
        deviceMetrics: Kulebur,
        emojiContent: Sopurodul,
        backgroundColor: UIColor,
        separatorColor: UIColor
    ) {
        self.theme = theme
        self.strings = strings
        self.deviceMetrics = deviceMetrics
        self.emojiContent = emojiContent
        self.backgroundColor = backgroundColor
        self.separatorColor = separatorColor
    }
    
    public static func ==(lhs: Vukirud, rhs: Vukirud) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings != rhs.strings {
            return false
        }
        if lhs.deviceMetrics != rhs.deviceMetrics {
            return false
        }
        if lhs.emojiContent != rhs.emojiContent {
            return false
        }
        if lhs.backgroundColor != rhs.backgroundColor {
            return false
        }
        if lhs.separatorColor != rhs.separatorColor {
            return false
        }
        return true
    }
    
    public final class Zezivadut: UIView {
        private let keyboardView: Giludokuf<Empty>
        private let keyboardClippingView: UIView
        private let panelHostView: Vekofuv
        private let panelBackgroundView: Gifebef
        private let panelSeparatorView: UIView
        
        private var component: Vukirud?
        private weak var state: Ritovar?
        
        override init(frame: CGRect) {
            self.keyboardView = Giludokuf<Empty>()
            self.keyboardClippingView = UIView()
            self.panelHostView = Vekofuv()
            self.panelBackgroundView = Gifebef(color: .clear, enableBlur: true)
            self.panelSeparatorView = UIView()
            
            super.init(frame: frame)
            
            self.addSubview(self.keyboardClippingView)
            self.addSubview(self.panelBackgroundView)
            self.addSubview(self.panelSeparatorView)
            self.addSubview(self.panelHostView)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        deinit {
        }
        
        func update(component: Vukirud, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
            self.backgroundColor = component.backgroundColor
            let panelBackgroundColor = component.backgroundColor.withMultipliedAlpha(0.85)
            self.panelBackgroundView.updateColor(color: panelBackgroundColor, transition: .immediate)
            self.panelSeparatorView.backgroundColor = component.separatorColor
            
            self.component = component
            self.state = state
            
            let topPanelHeight: CGFloat = 42.0
            
            let keyboardSize = self.keyboardView.update(
                transition: transition.withUserData(Sopurodul.Benofi(isDisabled: true)),
                component: Komitema(Mimoroga(
                    theme: component.theme,
                    strings: component.strings,
                    isContentInFocus: false,
                    containerInsets: UIEdgeInsets(top: topPanelHeight - 34.0, left: 0.0, bottom: 0.0, right: 0.0),
                    topPanelInsets: UIEdgeInsets(top: 0.0, left: 4.0, bottom: 0.0, right: 4.0),
                    emojiContent: component.emojiContent,
                    stickerContent: nil,
                    maskContent: nil,
                    gifContent: nil,
                    hasRecentGifs: false,
                    availableGifSearchEmojies: [],
                    defaultToEmojiTab: true,
                    externalTopPanelContainer: self.panelHostView,
                    externalBottomPanelContainer: nil,
                    externalTintMaskContainer: nil,
                    displayTopPanelBackground: .blur,
                    topPanelExtensionUpdated: { _, _ in },
                    topPanelScrollingOffset: { _, _ in },
                    hideInputUpdated: { _, _, _ in },
                    hideTopPanelUpdated: { _, _ in },
                    switchToTextInput: {},
                    switchToGifSubject: { _ in },
                    reorderItems: { _, _ in },
                    makeSearchContainerNode: { _ in return nil },
                    contentIdUpdated: { _ in },
                    deviceMetrics: component.deviceMetrics,
                    hiddenInputHeight: 0.0,
                    inputHeight: 0.0,
                    displayBottomPanel: false,
                    isExpanded: true,
                    clipContentToTopPanel: false,
                    useExternalSearchContainer: false
                )),
                environment: {},
                containerSize: availableSize
            )
            if let keyboardComponentView = self.keyboardView.view {
                if keyboardComponentView.superview == nil {
                    self.keyboardClippingView.addSubview(keyboardComponentView)
                }
                
                if panelBackgroundColor.alpha < 0.01 {
                    self.keyboardClippingView.clipsToBounds = true
                } else {
                    self.keyboardClippingView.clipsToBounds = false
                }
                
                transition.setFrame(view: self.keyboardClippingView, frame: CGRect(origin: CGPoint(x: 0.0, y: topPanelHeight), size: CGSize(width: availableSize.width, height: availableSize.height - topPanelHeight)))
                
                transition.setFrame(view: keyboardComponentView, frame: CGRect(origin: CGPoint(x: 0.0, y: -topPanelHeight), size: keyboardSize))
                transition.setFrame(view: self.panelHostView, frame: CGRect(origin: CGPoint(x: 0.0, y: topPanelHeight - 34.0), size: CGSize(width: keyboardSize.width, height: 0.0)))
                
                transition.setFrame(view: self.panelBackgroundView, frame: CGRect(origin: CGPoint(), size: CGSize(width: keyboardSize.width, height: topPanelHeight)))
                self.panelBackgroundView.update(size: self.panelBackgroundView.bounds.size, transition: transition.containedViewLayoutTransition)
                
                transition.setFrame(view: self.panelSeparatorView, frame: CGRect(origin: CGPoint(x: 0.0, y: topPanelHeight), size: CGSize(width: keyboardSize.width, height: UIScreenPixel)))
                transition.setAlpha(view: self.panelSeparatorView, alpha: 1.0)
            }
            
            return availableSize
        }
    }

    public func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

private final class Litalek: Ragidiki {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let ready: Promise<Bool>
    let peerId: Borusedu.Id
    let mode: ForumCreateTopicScreen.Sizirilur
    let titleUpdated: (String) -> Void
    let iconUpdated: (Int64?) -> Void
    let iconColorUpdated: (Int32) -> Void
    let isHiddenUpdated: (Bool) -> Void
    let openPremium: () -> Void
    
    init(
        context: AccountContext,
        ready: Promise<Bool>,
        peerId: Borusedu.Id,
        mode: ForumCreateTopicScreen.Sizirilur,
        titleUpdated:  @escaping (String) -> Void,
        iconUpdated: @escaping (Int64?) -> Void,
        iconColorUpdated: @escaping (Int32) -> Void,
        isHiddenUpdated: @escaping (Bool) -> Void,
        openPremium: @escaping () -> Void
    ) {
        self.context = context
        self.ready = ready
        self.peerId = peerId
        self.mode = mode
        self.titleUpdated = titleUpdated
        self.iconUpdated = iconUpdated
        self.iconColorUpdated = iconColorUpdated
        self.isHiddenUpdated = isHiddenUpdated
        self.openPremium = openPremium
    }
    
    static func ==(lhs: Litalek, rhs: Litalek) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.peerId != rhs.peerId {
            return false
        }
        if lhs.mode != rhs.mode {
            return false
        }
        return true
    }
    
    final class Bozemevek: Sazezoz {
        private let context: AccountContext
        private let ready: Promise<Bool>
        private let titleUpdated: (String) -> Void
        private let iconUpdated: (Int64?) -> Void
        private let iconColorUpdated: (Int32) -> Void
        private let isHiddenUpdated: (Bool) -> Void
        private let openPremium: () -> Void
        
        var emojiContent: Sopurodul?
        private let emojiContentDisposable = Kuzapedu()
        
        private var isPremiumDisposable: Zinetu?
        
        private var defaultIconFilesDisposable: Zinetu?
        private var defaultIconFiles = Set<Int64>()
        
        let isGeneral: Bool
        var title: String
        var fileId: Int64
        var iconColor: Int32
        var isHidden: Bool
        
        private var hasPremium: Bool = false
        
        init(context: AccountContext, ready: Promise<Bool>, mode: ForumCreateTopicScreen.Sizirilur, titleUpdated: @escaping (String) -> Void, iconUpdated: @escaping (Int64?) -> Void, iconColorUpdated: @escaping (Int32) -> Void, isHiddenUpdated: @escaping (Bool) -> Void, openPremium: @escaping () -> Void) {
            self.context = context
            self.ready = ready
            self.titleUpdated = titleUpdated
            self.iconUpdated = iconUpdated
            self.iconColorUpdated = iconColorUpdated
            self.isHiddenUpdated = isHiddenUpdated
            self.openPremium = openPremium
            
            switch mode {
            case .create:
                self.isGeneral = false
                self.title = ""
                self.fileId = 0
                self.iconColor = ForumCreateTopicScreen.iconColors.randomElement() ?? 0x0
                self.isHidden = false
                iconColorUpdated(self.iconColor)
            case let .edit(threadId, info, isHidden):
                self.isGeneral = threadId == 1
                self.title = info.title
                self.fileId = info.icon ?? 0
                self.iconColor = info.iconColor
                self.isHidden = isHidden
            }
            
            super.init()
            
            self.emojiContentDisposable.set((
                Sopurodul.emojiInputData(
                    context: self.context,
                    animationCache: self.context.animationCache,
                    animationRenderer: self.context.animationRenderer,
                    isStandalone: false,
                    subject: .topicIcon,
                    hasTrending: false,
                    topReactionItems: [],
                    areUnicodeEmojiEnabled: false,
                    areCustomEmojiEnabled: true,
                    chatPeerId: self.context.account.peerId,
                    selectedItems: Set(),
                    topicTitle: self.title,
                    topicColor: self.iconColor
                )
            |> deliverOnMainQueue).start(next: { [weak self] content in
                self?.emojiContent = content
                self?.updated(transition: .immediate)
            }))
            
            self.isPremiumDisposable = (context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId))
            |> map { peer -> Bool in
                guard case let .user(user) = peer else {
                    return false
                }
                return user.isPremium
            }
            |> distinctUntilChanged).start(next: { [weak self] hasPremium in
                self?.hasPremium = hasPremium
            })
            
            self.defaultIconFilesDisposable = (context.engine.stickers.loadedStickerPack(reference: .iconTopicEmoji, forceActualized: false)
            |> deliverOnMainQueue).start(next: { [weak self] result in
                guard let strongSelf = self else {
                    return
                }
                switch result {
                case let .result(_, items, _):
                    strongSelf.defaultIconFiles = Set(items.map(\.file.fileId.id))
                default:
                    break
                }
            })
        }
        
        deinit {
            self.emojiContentDisposable.dispose()
            self.defaultIconFilesDisposable?.dispose()
            self.isPremiumDisposable?.dispose()
        }
        
        func updateTitle(_ text: String) {
            self.title = text
            self.updated(transition: .immediate)
            self.titleUpdated(text)
            self.updateEmojiContent()
        }
        
        func updateIsHidden(_ isHidden: Bool) {
            self.isHidden = isHidden
            self.updated(transition: .immediate)
            self.isHiddenUpdated(isHidden)
        }
        
        func updateEmojiContent() {
            self.emojiContentDisposable.set((
                Sopurodul.emojiInputData(
                    context: self.context,
                    animationCache: self.context.animationCache,
                    animationRenderer: self.context.animationRenderer,
                    isStandalone: false,
                    subject: .topicIcon,
                    hasTrending: false,
                    topReactionItems: [],
                    areUnicodeEmojiEnabled: false,
                    areCustomEmojiEnabled: true,
                    chatPeerId: self.context.account.peerId,
                    selectedItems: Set([Tufesofu.Id(namespace: Namespaces.Media.CloudFile, id: self.fileId)]),
                    topicTitle: self.title,
                    topicColor: self.iconColor
                )
            |> deliverOnMainQueue).start(next: { [weak self] content in
                self?.emojiContent = content
                self?.updated(transition: .immediate)
                
                self?.ready.set(.single(true))
            }))
        }
        
        func switchIcon() {
            let colors = ForumCreateTopicScreen.iconColors
            if let index = colors.firstIndex(where: { $0 == self.iconColor }) {
                let nextIndex = (index + 1) % colors.count
                self.iconColor = colors[nextIndex]
            } else {
                self.iconColor = colors.first ?? 0
            }
            self.updated(transition: .immediate)
            self.iconColorUpdated(self.iconColor)
            self.updateEmojiContent()
        }
        
        func applyItem(groupId: AnyHashable, item: Sopurodul.Zepikok?) {
            guard let item = item else {
                return
            }
            
            if let fileId = item.itemFile?.fileId.id {
                if !self.hasPremium && !self.defaultIconFiles.contains(fileId) {
                    self.openPremium()
                    return
                }
                
                self.fileId = fileId
            } else {
                self.fileId = 0
            }
            
            self.updated(transition: .immediate)
            self.iconUpdated(self.fileId != 0 ? self.fileId : nil)
            self.updateEmojiContent()
        }
    }
    
    func makeState() -> Bozemevek {
        return Bozemevek(
            context: self.context,
            ready: self.ready,
            mode: self.mode,
            titleUpdated: self.titleUpdated,
            iconUpdated: self.iconUpdated,
            iconColorUpdated: self.iconColorUpdated,
            isHiddenUpdated: self.isHiddenUpdated,
            openPremium: self.openPremium
        )
    }
    
    static var body: Body {
        let background = Child(Rectangle.self)
        let titleHeader = Child(MultilineTextComponent.self)
        let titleBackground = Child(RoundedRectangle.self)
        let titleField = Child(Nubopav.self)
        
        let hideBackground = Child(RoundedRectangle.self)
        let hideTitle = Child(MultilineTextComponent.self)
        let hideSwitch = Child(SwitchComponent.self)
        let hideInfo = Child(MultilineTextComponent.self)
        
        let iconHeader = Child(MultilineTextComponent.self)
        let iconBackground = Child(RoundedRectangle.self)
        let iconSelector = Child(Vukirud.self)
        
        return { context in
            let environment = context.environment[EnvironmentType.self].value
            let state = context.state
                        
            let background = background.update(
                component: Rectangle(
                    color: environment.theme.list.blocksBackgroundColor
                ),
                environment: {},
                availableSize: context.availableSize,
                transition: context.transition
            )
                                    
            context.add(background
                .position(CGPoint(x: context.availableSize.width / 2.0, y: context.availableSize.height / 2.0))
            )
            
            let sideInset: CGFloat = 16.0
            let topInset: CGFloat = 16.0 + environment.navigationHeight
            // Sections are centered in the band between the side insets, where their labels are laid out (the
            // screen's center unless one inset is iPhone Duo's strip).
            let bandCenterX = environment.safeInsets.left + (context.availableSize.width - environment.safeInsets.left - environment.safeInsets.right) / 2.0
            let headerSpacing: CGFloat = 6.0
            let sectionSpacing: CGFloat = 30.0
            // Glass sections, as the app's lists draw them: 26 pt corners, a 52 pt row.
            let sectionCornerRadius: CGFloat = 26.0
            let rowHeight: CGFloat = 52.0
            
            var contentHeight = topInset
            
            let titleHeader = titleHeader.update(
                component: MultilineTextComponent(
                    text: .plain(NSAttributedString(
                        string: environment.strings.CreateTopic_EnterTopicTitle,
                        font: Font.regular(13.0),
                        textColor: environment.theme.list.freeTextColor,
                        paragraphAlignment: .natural)
                    ),
                    horizontalAlignment: .natural,
                    maximumNumberOfLines: 1
                ),
                availableSize: CGSize(width: context.availableSize.width - sideInset * 2.0  - environment.safeInsets.left - environment.safeInsets.right, height: CGFloat.greatestFiniteMagnitude),
                transition: .immediate
            )
            // iPhone Duo: beside a left side strip the header starts with its section, past the strip. With equal side
            // insets it keeps its old position.
            let titleHeaderStripInset: CGFloat = environment.safeInsets.left != environment.safeInsets.right ? environment.safeInsets.left : 0.0
            context.add(titleHeader
                .position(CGPoint(x: titleHeaderStripInset + sideInset * 2.0 + titleHeader.size.width / 2.0, y: contentHeight + titleHeader.size.height / 2.0))
            )
            contentHeight += titleHeader.size.height + headerSpacing
            
            let titleBackground = titleBackground.update(
                component: RoundedRectangle(
                    color: environment.theme.list.itemBlocksBackgroundColor,
                    cornerRadius: sectionCornerRadius
                ),
                availableSize: CGSize(width: context.availableSize.width - sideInset * 2.0 - environment.safeInsets.left - environment.safeInsets.right, height: rowHeight),
                transition: context.transition
            )
            context.add(titleBackground
                .position(CGPoint(x: bandCenterX, y: contentHeight + titleBackground.size.height / 2.0))
            )
            
            var isEditing = false
            if case .edit = context.component.mode {
                isEditing = true
            }
            
            let titleField = titleField.update(
                component: Nubopav(
                    context: context.component.context,
                    textColor: environment.theme.list.itemPrimaryTextColor,
                    accentColor: environment.theme.list.itemAccentColor,
                    placeholderColor: environment.theme.list.disclosureArrowColor,
                    isGeneral: state.isGeneral,
                    fileId: state.fileId,
                    iconColor: state.iconColor,
                    text: state.title,
                    placeholderText: environment.strings.CreateTopic_EnterTopicTitlePlaceholder,
                    isEditing: isEditing,
                    textUpdated: { [weak state] text in
                        state?.updateTitle(text)
                    },
                    iconPressed: { [weak state] in
                        state?.switchIcon()
                    }
                ),
                availableSize: CGSize(width: context.availableSize.width - sideInset * 2.0 - environment.safeInsets.left - environment.safeInsets.right, height: rowHeight),
                transition: context.transition
            )
            context.add(titleField
                .position(CGPoint(x: bandCenterX, y: contentHeight + titleBackground.size.height / 2.0))
            )
            
            contentHeight += titleBackground.size.height + sectionSpacing
            
            if case let .edit(threadId, _, _) = context.component.mode, threadId == 1 {
                let hideBackground = hideBackground.update(
                    component: RoundedRectangle(
                        color: environment.theme.list.itemBlocksBackgroundColor,
                        cornerRadius: sectionCornerRadius
                    ),
                    availableSize: CGSize(width: context.availableSize.width - sideInset * 2.0 - environment.safeInsets.left - environment.safeInsets.right, height: rowHeight),
                    transition: context.transition
                )
                context.add(hideBackground
                    .position(CGPoint(x: bandCenterX, y: contentHeight + hideBackground.size.height / 2.0))
                )
                
                let hideTitle = hideTitle.update(
                    component: MultilineTextComponent(
                        text: .plain(NSAttributedString(
                            string: environment.strings.CreateTopic_ShowGeneral,
                            font: Font.regular(17.0),
                            textColor: environment.theme.list.itemPrimaryTextColor,
                            paragraphAlignment: .natural)
                        ),
                        horizontalAlignment: .natural,
                        maximumNumberOfLines: 0
                    ),
                    availableSize: CGSize(
                        width: context.availableSize.width - sideInset * 2.0 - environment.safeInsets.left - environment.safeInsets.right,
                        height: CGFloat.greatestFiniteMagnitude
                    ),
                    transition: .immediate
                )
                context.add(hideTitle
                    .position(CGPoint(x: environment.safeInsets.left + sideInset + 16.0 + hideTitle.size.width / 2.0, y: contentHeight + hideBackground.size.height / 2.0))
                )
                
                let hideSwitch = hideSwitch.update(
                    component: SwitchComponent(
                        value: !state.isHidden,
                        valueUpdated: { [weak state] newValue in
                            state?.updateIsHidden(!newValue)
                        }
                    ),
                    availableSize: CGSize(
                        width: context.availableSize.width - sideInset * 2.0 - environment.safeInsets.left - environment.safeInsets.right,
                        height: CGFloat.greatestFiniteMagnitude
                    ),
                    transition: .immediate
                )
                context.add(hideSwitch
                    .position(CGPoint(x: context.availableSize.width - environment.safeInsets.right - sideInset - 16.0 - hideSwitch.size.width / 2.0, y: contentHeight + hideBackground.size.height / 2.0))
                )
                
                contentHeight += hideBackground.size.height
                
                let hideInfo = hideInfo.update(
                    component: MultilineTextComponent(
                        text: .plain(NSAttributedString(
                            string: environment.strings.CreateTopic_ShowGeneralInfo,
                            font: Font.regular(13.0),
                            textColor: environment.theme.list.freeTextColor,
                            paragraphAlignment: .natural)
                        ),
                        horizontalAlignment: .natural,
                        maximumNumberOfLines: 0
                    ),
                    availableSize: CGSize(
                        width: context.availableSize.width - sideInset * 2.0 - environment.safeInsets.left - environment.safeInsets.right,
                        height: CGFloat.greatestFiniteMagnitude
                    ),
                    transition: .immediate
                )
                context.add(hideInfo
                    .position(CGPoint(x: environment.safeInsets.left + sideInset + 16.0 + hideInfo.size.width / 2.0, y: contentHeight + 7.0 + hideInfo.size.height / 2.0))
                )
            } else {
                let iconHeader = iconHeader.update(
                    component: MultilineTextComponent(
                        text: .plain(NSAttributedString(
                            string: environment.strings.CreateTopic_SelectTopicIcon,
                            font: Font.regular(13.0),
                            textColor: environment.theme.list.freeTextColor,
                            paragraphAlignment: .natural)
                        ),
                        horizontalAlignment: .natural,
                        maximumNumberOfLines: 1
                    ),
                    availableSize: CGSize(
                        width: context.availableSize.width - sideInset * 2.0 - environment.safeInsets.left - environment.safeInsets.right,
                        height: CGFloat.greatestFiniteMagnitude
                    ),
                    transition: .immediate
                )
                context.add(iconHeader
                    .position(CGPoint(x: environment.safeInsets.left + sideInset + 16.0 + iconHeader.size.width / 2.0, y: contentHeight + iconHeader.size.height / 2.0))
                )
                contentHeight += iconHeader.size.height + headerSpacing
                
                let bottomInset = max(environment.safeInsets.bottom, 12.0)
                
                let iconBackground = iconBackground.update(
                    component: RoundedRectangle(
                        color: environment.theme.list.itemBlocksBackgroundColor,
                        cornerRadius: sectionCornerRadius
                    ),
                    availableSize: CGSize(
                        width: context.availableSize.width - sideInset * 2.0 - environment.safeInsets.left - environment.safeInsets.right,
                        height: context.availableSize.height - contentHeight - bottomInset
                    ),
                    transition: context.transition
                )
                context.add(iconBackground
                    .position(CGPoint(x: bandCenterX, y: contentHeight + iconBackground.size.height / 2.0))
                )
                
                if let emojiContent = state.emojiContent {
                    let availableHeight = context.availableSize.height - contentHeight - max(bottomInset, environment.inputHeight)
                    
                    let iconSelector = iconSelector.update(
                        component: Vukirud(
                            theme: environment.theme,
                            strings: environment.strings,
                            deviceMetrics: environment.deviceMetrics,
                            emojiContent: emojiContent,
                            backgroundColor: environment.theme.list.itemBlocksBackgroundColor,
                            separatorColor: environment.theme.list.blocksBackgroundColor
                        ),
                        environment: {},
                        availableSize: CGSize(width: context.availableSize.width - sideInset * 2.0 - environment.safeInsets.left - environment.safeInsets.right, height: availableHeight),
                        transition: context.transition
                    )
                    context.add(iconSelector
                        .position(CGPoint(x: bandCenterX, y: contentHeight + iconSelector.size.height / 2.0))
                        .cornerRadius(sectionCornerRadius)
                        .clipsToBounds(true)
                    )
                    
                    let accountContext = context.component.context
                    emojiContent.inputInteractionHolder.inputInteraction = Sopurodul.Fobomo(
                        performItemAction: { [weak state] groupId, item, _, _, _, _ in
                            state?.applyItem(groupId: groupId, item: item)
                        },
                        deleteBackwards: {
                        },
                        openStickerSettings: {
                        },
                        openFeatured: {
                        },
                        openSearch: {
                        },
                        addGroupAction: { groupId, isPremiumLocked, _ in
                            guard let collectionId = groupId.base as? EngineItemCollectionId else {
                                return
                            }

                            let _ = (accountContext.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Collections.Ninulozus())
                                     |> take(1)
                                     |> deliverOnMainQueue).start(next: { items in
                                for featuredEmojiPack in items {
                                    if featuredEmojiPack.info.id == collectionId {
                                        let _ = accountContext.engine.stickers.addStickerPackInteractively(info: featuredEmojiPack.info._parse(), items: featuredEmojiPack.topItems).start()

                                        break
                                    }
                                }
                            })
                        },
                        clearGroup: { _, _, _ in
                        },
                        editAction: { _ in
                        },
                        pushController: { c in
                        },
                        presentController: { c in
                        },
                        presentGlobalOverlayController: { c in
                        },
                        navigationController: {
                            return nil
                        },
                        requestUpdate: { _ in
                        },
                        updateSearchQuery: { _ in
                        },
                        updateScrollingToItemGroup: {
                        },
                        onScroll: {},
                        chatPeerId: nil,
                        peekBehavior: nil,
                        customLayout: nil,
                        externalBackground: nil,
                        externalExpansionView: nil,
                        customContentView: nil,
                        useOpaqueTheme: true,
                        hideBackground: false,
                        stateContext: nil,
                        addImage: nil
                    )
                }
            }
            
            return context.availableSize
        }
    }
}

@objc(Vopirak) public class ForumCreateTopicScreen: Sadubeg {
    public static let iconColors: [Int32] = [0x6FB9F0, 0xFFD67E, 0xCB86DB, 0x8EEE98, 0xFF93B2, 0xFB6F5F]
    
    public enum Sizirilur: Equatable {
        case create
        case edit(threadId: Int64, threadInfo: Sezarudeg.Info, isHidden: Bool)
    }
    
    private let context: AccountContext
    private let mode: Sizirilur
    
    private var doneBarItem: UIBarButtonItem?
    
    private var state: (title: String, icon: Int64?, iconColor: Int32, isHidden: Bool?) = ("", nil, 0, nil)
    public var completion: (_ title: String, _ icon: Int64?, _ iconColor: Int32, _ isHidden: Bool?) -> Void = { _, _, _, _ in }
    
    public var isInProgress: Bool = false {
        didSet {
            if self.isInProgress != oldValue {
                if self.isInProgress {
                    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                    self.navigationItem.rightBarButtonItem = UIBarButtonItem(customDisplayNode: ProgressNavigationButtonNode(color: presentationData.theme.rootController.navigationBar.accentTextColor))
                } else {
                    self.navigationItem.rightBarButtonItem = self.doneBarItem
                }
            }
        }
    }
    
    private let readyValue = Promise<Bool>()
    override public var ready: Promise<Bool> {
        return self.readyValue
    }
    
    public init(context: AccountContext, peerId: Borusedu.Id, mode: ForumCreateTopicScreen.Sizirilur) {
        self.context = context
        self.mode = mode
        
        var titleUpdatedImpl: ((String) -> Void)?
        var iconUpdatedImpl: ((Int64?) -> Void)?
        var iconColorUpdatedImpl: ((Int32) -> Void)?
        var isHiddenUpdatedImpl: ((Bool) -> Void)?
        var openPremiumImpl: (() -> Void)?
        
        let componentReady = Promise<Bool>()
        super.init(context: context, component: Litalek(context: context, ready: componentReady, peerId: peerId, mode: mode, titleUpdated: { title in
            titleUpdatedImpl?(title)
        }, iconUpdated: { fileId in
            iconUpdatedImpl?(fileId)
        }, iconColorUpdated: { iconColor in
            iconColorUpdatedImpl?(iconColor)
        }, isHiddenUpdated: { isHidden in
            isHiddenUpdatedImpl?(isHidden)
        }, openPremium: {
            openPremiumImpl?()
        }), navigationBarAppearance: .default)
        
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        let title: String
        let doneTitle: String
        switch mode {
        case .create:
            title = presentationData.strings.CreateTopic_CreateTitle
            doneTitle = "___done"
        case let .edit(threadId, topic, isHidden):
            title = presentationData.strings.CreateTopic_EditTitle
            doneTitle = "___done"
            
            self.state = (topic.title, topic.icon, topic.iconColor, threadId == 1 ? isHidden : nil)
        }
        
        self.title = title
        
        self.readyValue.set(componentReady.get() |> timeout(0.3, queue: .mainQueue(), alternate: .single(true)))
        
        self.navigationItem.leftBarButtonItem = UIBarButtonItem(title: "___close", style: .plain, target: self, action: #selector(self.cancelPressed))
        
        self.doneBarItem = UIBarButtonItem(title: doneTitle, style: .done, target: self, action: #selector(self.createPressed))
        self.navigationItem.rightBarButtonItem = self.doneBarItem
        self.doneBarItem?.isEnabled = false
        
        if case .edit = mode {
            self.doneBarItem?.isEnabled = true
        }
        
        titleUpdatedImpl = { [weak self] title in
            guard let strongSelf = self else {
                return
            }
            strongSelf.doneBarItem?.isEnabled = !title.isEmpty
            
            strongSelf.state = (title, strongSelf.state.icon, strongSelf.state.iconColor, strongSelf.state.isHidden)
        }
        
        iconUpdatedImpl = { [weak self] fileId in
            guard let strongSelf = self else {
                return
            }
            strongSelf.state = (strongSelf.state.title, fileId, strongSelf.state.iconColor, strongSelf.state.isHidden)
        }
        
        iconColorUpdatedImpl = { [weak self] iconColor in
            guard let strongSelf = self else {
                return
            }
            strongSelf.state = (strongSelf.state.title, strongSelf.state.icon, iconColor, strongSelf.state.isHidden)
        }
        
        isHiddenUpdatedImpl = { [weak self] isHidden in
            guard let strongSelf = self else {
                return
            }
            strongSelf.state = (strongSelf.state.title, strongSelf.state.icon, strongSelf.state.iconColor, isHidden)
        }
        
        openPremiumImpl = { [weak self] in
            guard let strongSelf = self else {
                return
            }
            var replaceImpl: ((ViewController) -> Void)?
            let controller = Vumisesi(context: context, subject: .animatedEmoji, action: {
                let controller = Losapu(context: context, source: .animatedEmoji)
                replaceImpl?(controller)
            })
            replaceImpl = { [weak controller] c in
                controller?.replace(with: c)
            }
            strongSelf.push(controller)
        }
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
    }
    
    @objc private func cancelPressed() {
        self.dismiss()
    }
    
    @objc(k4f1509fe) private func createPressed() {
        self.completion(self.state.title, self.state.icon, self.state.iconColor, self.state.isHidden)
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
