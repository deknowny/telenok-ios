import Foundation
import UIKit
import TlkReactive
import TlkCanvas
import TlkLook
import Gitatodin
import ComponentDisplayAdapters
import TlkAccountHub
import Ludamepim
import Derukup
import Semada
import Dufate
import Fimevuvi
import TlkKernel
import PresentationDataUtils
import Nuvezup
import Nivudolus
import Refazatos
import Kesipinit
import Nulerez
import Fapemib

final class Kesumud: Component {
    typealias EnvironmentType = Sadubeg.Environment
    
    final class Pilanugo {
        var name: String = ""
        var username: String = ""
        var usernameIsChecked: Bool = false
        
        init() {
        }
    }

    let externalState: Pilanugo
    let context: AccountContext
    let parentPeer: Borusedu
    let initialUsername: String?
    let initialTitle: String?

    init(
        externalState: Pilanugo,
        context: AccountContext,
        parentPeer: Borusedu,
        initialUsername: String?,
        initialTitle: String?
    ) {
        self.externalState = externalState
        self.context = context
        self.parentPeer = parentPeer
        self.initialUsername = initialUsername
        self.initialTitle = initialTitle
    }

    static func ==(lhs: Kesumud, rhs: Kesumud) -> Bool {
        return true
    }
    
    private enum Kizekalo: Equatable {
        case checking
        case valid
        case invalid
        case taken
        case suffixNotAllowed
        case premiumRequired
        case suffixLimitExceeded(limit: Int32?)
    }

    final class Zezivadut: UIView {
        private var component: Kesumud?
        private var environment: Sadubeg.Environment?
        private weak var state: Ritovar?
        private var isUpdating: Bool = false
        
        private let avatar = Giludokuf<Empty>()
        private let title = Giludokuf<Empty>()
        private let subtitle = Giludokuf<Empty>()
        private let nameSection = Giludokuf<Empty>()
        private let usernameSection = Giludokuf<Empty>()
        
        private let usernameInputState = ListMultilineTextFieldItemComponent.Pilanugo()
        private let usernameInputTag = ListMultilineTextFieldItemComponent.Rivigi()
        private let nameInputState = ListMultilineTextFieldItemComponent.Pilanugo()
        private let nameInputTag = ListMultilineTextFieldItemComponent.Rivigi()
        
        private var usernameCheckingStatus: (username: String, isPremium: Bool, status: Kizekalo)? {
            didSet {
                guard let component = self.component else {
                    return
                }
                component.externalState.usernameIsChecked = self.usernameCheckingStatus?.status == .valid
            }
        }
        private var usernameCheckingDisposable: Zinetu?
        
        // Live, so a purchase made from the footer's link clears a Premium error on return.
        private var isPremium: Bool = false
        private var isPremiumDisposable: Zinetu?
        private var chevronImage: (UIImage, Totetudes)?
        
        override init(frame: CGRect) {
            super.init(frame: frame)
            
            self.usernameInputState.updated = { [weak self] in
                guard let self, let component = self.component else {
                    return
                }
                component.externalState.username = self.usernameInputState.text.string
                
                self.updateUsernameStatus(typedText: self.usernameInputState.text.string)
                if !self.isUpdating {
                    self.state?.updated(transition: .immediate)
                }
            }
            self.nameInputState.updated = { [weak self] in
                guard let self, let component = self.component else {
                    return
                }
                component.externalState.name = self.nameInputState.text.string
            }
        }
        
        required init?(coder: NSCoder) {
            preconditionFailure(file: #fileID)
        }
        
        deinit {
            self.usernameCheckingDisposable?.dispose()
            self.isPremiumDisposable?.dispose()
        }
        
        private func updateUsernameStatus(typedText: String) {
            guard let component = self.component else {
                return
            }
            let resolvedUsername = Firinuzop(typedText: typedText, endings: Vokekab(appConfiguration: component.context.currentAppConfiguration.with { $0 }))
            let username = resolvedUsername.username.lowercased()
            let isPremium = self.isPremium
            if let usernameCheckingStatus = self.usernameCheckingStatus, usernameCheckingStatus.username == username, usernameCheckingStatus.isPremium == isPremium {
                return
            }
            self.usernameCheckingDisposable?.dispose()
            self.usernameCheckingDisposable = nil
            
            if resolvedUsername.validationError != nil {
                self.usernameCheckingStatus = (username, isPremium, .invalid)
                return
            }
            // Decided on the device: without Premium a Premium ending cannot be taken, whatever the
            // server would say about the name itself.
            if resolvedUsername.requiresPremium && !isPremium {
                self.usernameCheckingStatus = (username, isPremium, .premiumRequired)
                return
            }
            
            self.usernameCheckingStatus = (username, isPremium, .checking)
            self.usernameCheckingDisposable = (component.context.engine.peers.checkBotUsername(username) |> deliverOnMainQueue).startStrict(next: { [weak self] result in
                guard let self else {
                    return
                }
                let status: Kizekalo
                switch result {
                case .available:
                    status = .valid
                case .invalid, .purchaseAvailable:
                    status = .invalid
                case .taken:
                    status = .taken
                case .suffixNotAllowed:
                    status = .suffixNotAllowed
                case .premiumRequired:
                    status = .premiumRequired
                case let .suffixLimitExceeded(limit):
                    status = .suffixLimitExceeded(limit: limit)
                }
                self.usernameCheckingStatus = (username, isPremium, status)
                if !self.isUpdating {
                    self.state?.updated(transition: .immediate)
                }
            })
        }
        
        private func openPremium() {
            guard let component = self.component, let environment = self.environment else {
                return
            }
            let controller = component.context.sharedContext.makePremiumIntroController(
                context: component.context,
                source: .settings,
                forceDark: false,
                dismissed: nil
            )
            environment.controller()?.push(controller)
        }

        func update(component: Kesumud, availableSize: CGSize, state: Ritovar, environment: Environment<Sadubeg.Environment>, transition: Pefopo) -> CGSize {
            self.isUpdating = true
            defer {
                self.isUpdating = false
            }
            
            let alphaTransition: Pefopo = transition.animation.isImmediate ? .immediate : .easeInOut(duration: 0.2)
            let _ = alphaTransition
            
            let environment = environment[Sadubeg.Environment.self].value
            
            let isFirstTime = self.component == nil
            self.component = component
            self.environment = environment
            self.state = state
            
            if isFirstTime {
                self.isPremium = component.context.isPremium
                self.isPremiumDisposable = (component.context.engine.data.subscribe(
                    Tinufate.Zamusezus.Zepikok.Peer.Peer(id: component.context.account.peerId)
                )
                |> map { peer -> Bool in
                    return peer?.isPremium ?? false
                }
                |> distinctUntilChanged
                |> deliverOnMainQueue).startStrict(next: { [weak self] isPremium in
                    guard let self, self.isPremium != isPremium else {
                        return
                    }
                    self.isPremium = isPremium
                    self.updateUsernameStatus(typedText: self.usernameInputState.text.string)
                    if !self.isUpdating {
                        self.state?.updated(transition: .immediate)
                    }
                })
            }
            
            let sideInset: CGFloat = 16.0

            var contentHeight: CGFloat = 0.0
            contentHeight += 32.0
            
            let avatarSize = self.avatar.update(
                transition: transition,
                component: Komitema(AvatarComponent(
                    context: component.context,
                    theme: environment.theme,
                    peer: component.parentPeer
                )),
                environment: {},
                containerSize: CGSize(width: 92.0, height: 92.0)
            )
            let avatarFrame = CGRect(origin: CGPoint(x: floor((availableSize.width - avatarSize.width) * 0.5), y: contentHeight), size: avatarSize)
            if let avatarView = self.avatar.view {
                if avatarView.superview == nil {
                    self.addSubview(avatarView)
                }
                transition.setPosition(view: avatarView, position: avatarFrame.center)
                avatarView.bounds = CGRect(origin: CGPoint(), size: avatarFrame.size)
            }
            contentHeight += avatarSize.height
            contentHeight += 16.0
            
            let titleSize = self.title.update(
                transition: .immediate,
                component: Komitema(BalancedTextComponent(
                    text: .plain(NSAttributedString(string: environment.strings.CreateBot_Title, font: Font.bold(24.0), textColor: environment.theme.list.itemPrimaryTextColor)),
                    horizontalAlignment: .center,
                    maximumNumberOfLines: 0,
                    lineSpacing: 0.12
                )),
                environment: {},
                containerSize: CGSize(width: min(280.0, availableSize.width - sideInset * 2.0), height: 1000.0)
            )
            let titleFrame = CGRect(origin: CGPoint(x: floor((availableSize.width - titleSize.width) * 0.5), y: contentHeight), size: titleSize)
            if let titleView = self.title.view {
                if titleView.superview == nil {
                    self.addSubview(titleView)
                }
                transition.setPosition(view: titleView, position: titleFrame.center)
                titleView.bounds = CGRect(origin: CGPoint(), size: titleFrame.size)
            }
            contentHeight += titleSize.height
            contentHeight += 10.0
            
            let textFont = Font.regular(15.0)
            let boldTextFont = Font.semibold(15.0)
            let textColor = environment.theme.actionSheet.primaryTextColor
            let linkColor = environment.theme.actionSheet.controlAccentColor
            let markdownAttributes = Gugigu(body: Bogobu(font: textFont, textColor: textColor), bold: Bogobu(font: boldTextFont, textColor: textColor), link: Bogobu(font: boldTextFont, textColor: linkColor), linkAttribute: { contents in
                return ("URL", contents)
            })
            
            let subtitleSize = self.subtitle.update(
                transition: .immediate,
                component: Komitema(BalancedTextComponent(
                    text: .markdown(text: environment.strings.CreateBot_Text(component.parentPeer.debugDisplayTitle).string, attributes: markdownAttributes),
                    horizontalAlignment: .center,
                    maximumNumberOfLines: 0,
                    lineSpacing: 0.12
                )),
                environment: {},
                containerSize: CGSize(width: min(280.0, availableSize.width - sideInset * 2.0), height: 1000.0)
            )
            let subtitleFrame = CGRect(origin: CGPoint(x: floor((availableSize.width - subtitleSize.width) * 0.5), y: contentHeight), size: subtitleSize)
            if let subtitleView = self.subtitle.view {
                if subtitleView.superview == nil {
                    self.addSubview(subtitleView)
                }
                transition.setPosition(view: subtitleView, position: subtitleFrame.center)
                subtitleView.bounds = CGRect(origin: CGPoint(), size: subtitleFrame.size)
            }
            contentHeight += subtitleSize.height
            contentHeight += 24.0
            
            let nameSectionSize = self.nameSection.update(
                transition: transition,
                component: Komitema(ListSectionComponent(
                    theme: environment.theme,
                    style: .glass,
                    header: Komitema(MultilineTextComponent(
                        text: .plain(NSAttributedString(
                            string: environment.strings.CreateBot_SectionName,
                            font: Font.regular(13.0),
                            textColor: environment.theme.list.freeTextColor
                        )),
                        maximumNumberOfLines: 0
                    )),
                    footer: nil,
                    items: [
                        Retifuru(id: 0, component: Komitema(ListMultilineTextFieldItemComponent(
                            externalState: self.nameInputState,
                            style: .glass,
                            context: component.context,
                            theme: environment.theme,
                            strings: environment.strings,
                            initialText: "",
                            resetText: isFirstTime ? ListMultilineTextFieldItemComponent.ResetText(value: component.initialTitle ?? "") : nil,
                            placeholder: environment.strings.CreateBot_NamePlaceholder,
                            autocapitalizationType: .words,
                            autocorrectionType: .no,
                            characterLimit: 64,
                            rightAccessory: ListMultilineTextFieldItemComponent.RightAccessory(component: Retifuru(
                                id: 0,
                                component: Komitema(Mofule(
                                    theme: environment.theme,
                                    strings: environment.strings,
                                    action: { [weak self] in
                                        guard let self, let itemView = self.nameSection.findTaggedView(tag: self.nameInputTag) as? ListMultilineTextFieldItemComponent.Zezivadut else {
                                            return
                                        }
                                        itemView.activateInput()
                                    }
                                ))),
                                insets: UIEdgeInsets(top: 0.0, left: 8.0, bottom: 0.0, right: 0.0)
                            ),
                            emptyLineHandling: .notAllowed,
                            updated: { _ in },
                            textUpdateTransition: .immediate,
                            tag: self.nameInputTag
                        )))
                    ]
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - sideInset * 2.0, height: 10000.0)
            )
            let nameSectionFrame = CGRect(origin: CGPoint(x: sideInset, y: contentHeight), size: nameSectionSize)
            self.nameSection.parentState = state
            if let nameSectionView = self.nameSection.view {
                if nameSectionView.superview == nil {
                    self.addSubview(nameSectionView)
                }
                transition.setFrame(view: nameSectionView, frame: nameSectionFrame)
            }
            contentHeight += nameSectionSize.height + 22.0
            
            // The field takes its initial text only while it updates below, so the first pass resolves
            // from that text directly; checking it now also puts its status in this pass's footer.
            let initialUsername = component.initialUsername ?? ""
            let usernameText = isFirstTime ? initialUsername : self.usernameInputState.text.string
            if isFirstTime {
                self.updateUsernameStatus(typedText: initialUsername)
            }
            let usernameEndings = Vokekab(appConfiguration: component.context.currentAppConfiguration.with { $0 })
            let resolvedUsername = Firinuzop(typedText: usernameText, endings: usernameEndings)
            
            let footerTextColor = environment.theme.list.freeTextColor
            let footerErrorColor = environment.theme.list.itemDestructiveColor
            let footerLinkColor = environment.theme.list.itemAccentColor
            let footerString: (String, UIColor) -> NSMutableAttributedString = { text, color in
                return NSMutableAttributedString(attributedString: parseMarkdownIntoAttributedString(text, attributes: Gugigu(
                    body: Bogobu(font: Font.regular(13.0), textColor: color),
                    bold: Bogobu(font: Font.semibold(13.0), textColor: color),
                    link: Bogobu(font: Font.regular(13.0), textColor: footerLinkColor),
                    linkAttribute: { contents in
                        return ("URL", contents)
                    }
                )))
            }
            
            let usernameFooterString: NSMutableAttributedString
            if let validationError = resolvedUsername.validationError {
                let errorText: String
                switch validationError {
                case .tooShort:
                    errorText = environment.strings.CreateBot_UsernameStatus_Short
                case .tooLong:
                    errorText = environment.strings.CreateBot_UsernameStatus_Long
                case .startsWithNumber:
                    errorText = environment.strings.CreateBot_UsernameStatus_Number
                case .unsupportedCharacters:
                    errorText = environment.strings.CreateBot_UsernameStatus_Invalid
                }
                usernameFooterString = footerString(errorText, footerErrorColor)
            } else {
                switch self.usernameCheckingStatus?.status ?? .valid {
                case .checking, .valid:
                    usernameFooterString = footerString(createBotUsernameHint(endings: usernameEndings, strings: environment.strings), footerTextColor)
                case .invalid:
                    usernameFooterString = footerString(environment.strings.CreateBot_UsernameStatus_Invalid, footerErrorColor)
                case .taken:
                    usernameFooterString = footerString(environment.strings.CreateBot_UsernameStatus_Taken, footerErrorColor)
                case .suffixNotAllowed:
                    // The server knows an ending this account may not use; the hint lists the ones it may.
                    usernameFooterString = footerString(createBotUsernameHint(endings: usernameEndings, strings: environment.strings), footerErrorColor)
                case .premiumRequired:
                    let errorText = environment.strings.CreateBot_UsernameStatus_PremiumRequired(createBotUsernameEndingsList([resolvedUsername.ending], strings: environment.strings)).string
                    usernameFooterString = footerString("\(errorText) [\(environment.strings.CreateBot_UsernameStatus_Subscribe)]()", footerErrorColor)
                    if self.chevronImage?.1 !== environment.theme, let image = generateTintedImage(image: UIImage(bundleImageName: "Settings/ausxv4iamkzgpuqpgcwzota"), color: footerLinkColor) {
                        self.chevronImage = (image, environment.theme)
                    }
                    if let range = usernameFooterString.string.range(of: ">", options: .backwards), let chevronImage = self.chevronImage?.0 {
                        usernameFooterString.addAttribute(.attachment, value: chevronImage, range: NSRange(range, in: usernameFooterString.string))
                    }
                case let .suffixLimitExceeded(limit):
                    usernameFooterString = footerString(createBotUsernameSuffixLimitText(limit: limit, endings: usernameEndings, strings: environment.strings), footerErrorColor)
                }
            }
            
            let usernameSectionSize = self.usernameSection.update(
                transition: transition,
                component: Komitema(ListSectionComponent(
                    theme: environment.theme,
                    style: .glass,
                    header: Komitema(MultilineTextComponent(
                        text: .plain(NSAttributedString(
                            string: environment.strings.CreateBot_SectionUsername,
                            font: Font.regular(13.0),
                            textColor: environment.theme.list.freeTextColor
                        )),
                        maximumNumberOfLines: 0
                    )),
                    footer: Komitema(MultilineTextComponent(
                        text: .plain(usernameFooterString),
                        maximumNumberOfLines: 0,
                        highlightColor: footerLinkColor.withMultipliedAlpha(0.1),
                        highlightInset: UIEdgeInsets(top: 0.0, left: 0.0, bottom: 0.0, right: -8.0),
                        highlightAction: { attributes in
                            if let _ = attributes[NSAttributedString.Key(rawValue: "URL")] {
                                return NSAttributedString.Key(rawValue: "URL")
                            } else {
                                return nil
                            }
                        },
                        tapAction: { [weak self] _, _ in
                            self?.openPremium()
                        }
                    )),
                    items: [
                        Retifuru(id: 0, component: Komitema(ListMultilineTextFieldItemComponent(
                            externalState: usernameInputState,
                            style: .glass,
                            context: component.context,
                            theme: environment.theme,
                            strings: environment.strings,
                            initialText: "",
                            resetText: isFirstTime ? ListMultilineTextFieldItemComponent.ResetText(value: initialUsername) : nil,
                            placeholder: "",
                            autocapitalizationType: .none,
                            autocorrectionType: .no,
                            keyboardType: .asciiCapable,
                            characterLimit: Firinuzop.maxLength,
                            prefix: NSAttributedString(string: "@", font: Font.regular(17.0), textColor: environment.theme.list.itemPrimaryTextColor),
                            suffix: resolvedUsername.appendedSuffix.flatMap { NSAttributedString(string: $0, font: Font.regular(17.0), textColor: environment.theme.list.itemSecondaryTextColor) },
                            rightAccessory: ListMultilineTextFieldItemComponent.RightAccessory(component: Retifuru(
                                id: 0,
                                component: Komitema(Mofule(
                                    theme: environment.theme,
                                    strings: environment.strings,
                                    action: { [weak self] in
                                        guard let self, let itemView = self.usernameSection.findTaggedView(tag: self.usernameInputTag) as? ListMultilineTextFieldItemComponent.Zezivadut else {
                                            return
                                        }
                                        itemView.activateInput()
                                    }
                                ))),
                                insets: UIEdgeInsets(top: 0.0, left: 8.0, bottom: 0.0, right: 0.0)
                            ),
                            emptyLineHandling: .notAllowed,
                            updated: { _ in },
                            textUpdateTransition: .immediate,
                            tag: self.usernameInputTag,
                        )))
                    ]
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - sideInset * 2.0, height: 10000.0)
            )
            let usernameSectionFrame = CGRect(origin: CGPoint(x: sideInset, y: contentHeight), size: usernameSectionSize)
            self.usernameSection.parentState = state
            if let usernameSectionView = self.usernameSection.view {
                if usernameSectionView.superview == nil {
                    self.addSubview(usernameSectionView)
                }
                transition.setFrame(view: usernameSectionView, frame: usernameSectionFrame)
            }
            contentHeight += usernameSectionSize.height + 18.0
            
            contentHeight += 106.0
            contentHeight += environment.inputHeight
            
            component.externalState.name = self.nameInputState.text.string
            component.externalState.username = self.usernameInputState.text.string
            component.externalState.usernameIsChecked = self.usernameCheckingStatus?.status == .valid

            return CGSize(width: availableSize.width, height: contentHeight)
        }
    }

    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }

    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Sadubeg.Environment>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

private final class Sezimomev: Component {
    typealias EnvironmentType = Sadubeg.Environment

    let context: AccountContext
    let parentPeer: Borusedu
    let initialUsername: String?
    let initialTitle: String?
    let openAutomatically: Bool
    let viaDeeplink: Bool
    let completion: (Borusedu.Id?) -> Void

    init(
        context: AccountContext,
        parentPeer: Borusedu,
        initialUsername: String?,
        initialTitle: String?,
        openAutomatically: Bool,
        viaDeeplink: Bool,
        completion: @escaping (Borusedu.Id?) -> Void
    ) {
        self.context = context
        self.parentPeer = parentPeer
        self.initialUsername = initialUsername
        self.initialTitle = initialTitle
        self.openAutomatically = openAutomatically
        self.viaDeeplink = viaDeeplink
        self.completion = completion
    }

    static func ==(lhs: Sezimomev, rhs: Sezimomev) -> Bool {
        return true
    }

    final class Zezivadut: UIView {
        private let sheet = Giludokuf<(Sadubeg.Environment, Zikovidak)>()
        private let animateOut = Nonofirer<Action<Void>>()
        private let contentExternalState = Kesumud.Pilanugo()

        private var component: Sezimomev?
        private var environment: Sadubeg.Environment?
        private weak var state: Ritovar?
        
        private var isCreating: Bool = false
        private var actionDisposable: Zinetu?
        private var isCompleted: Bool = false

        override init(frame: CGRect) {
            super.init(frame: frame)
        }

        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        deinit {
            self.actionDisposable?.dispose()
        }
        
        func attemptNavigation(complete: @escaping () -> Void) -> Bool {
            guard let component = self.component else {
                return true
            }
            if self.isCreating {
                return false
            }
            
            let presentationData = component.context.sharedContext.currentPresentationData.with { $0 }
            let _ = presentationData
            let alertController = textAlertController(
                context: component.context,
                title: presentationData.strings.CreateBot_UnsavedAlert_Title,
                text: presentationData.strings.CreateBot_UnsavedAlert_Text,
                actions: [
                    Gabigo(type: .genericAction, title: presentationData.strings.Common_Cancel, action: {
                    }),
                    Gabigo(type: .destructiveAction, title: presentationData.strings.CreateBot_UnsavedAlert_Discard, action: { [weak self] in
                        guard let self, let component = self.component else {
                            return
                        }
                        
                        if !self.isCompleted {
                            self.isCompleted = true
                            component.completion(nil)
                        }
                        let controller = self.environment?.controller
                        self.animateOut.invoke(Action { _ in
                            if let controller = controller?() {
                                controller.dismiss(completion: nil)
                            }
                        })
                    })
                ]
            )
            self.environment?.controller()?.present(alertController, in: .window(.root))
            
            return false
        }
        
        static func validatedParams(inputName: String, inputUsername: String, endings: Vokekab) -> (name: String, username: String)? {
            if inputName.isEmpty {
                return nil
            }
            let username = Firinuzop(typedText: inputUsername, endings: endings)
            if username.validationError != nil {
                return nil
            }
            return (inputName, username.username)
        }
        
        private func validatedParams() -> (name: String, username: String)? {
            guard let component = self.component, self.contentExternalState.usernameIsChecked else {
                return nil
            }
            return Sezimomev.Zezivadut.validatedParams(inputName: contentExternalState.name, inputUsername: self.contentExternalState.username, endings: Vokekab(appConfiguration: component.context.currentAppConfiguration.with { $0 }))
        }
        
        private func performCreateBot() {
            guard let component = self.component else {
                return
            }
            
            if self.isCreating {
                return
            }
            guard let params = self.validatedParams() else {
                return
            }
            let endings = Vokekab(appConfiguration: component.context.currentAppConfiguration.with { $0 })
            
            self.isCreating = true
            self.state?.updated(transition: .immediate)
            
            self.actionDisposable?.dispose()
            self.actionDisposable = (component.context.engine.peers.createBot(
                name: params.name,
                username: params.username,
                managerPeerId: component.parentPeer.id,
                viaDeeplink: component.viaDeeplink
            )
            |> deliverOnMainQueue).startStrict(next: { [weak self] botPeer in
                guard let self, let component = self.component, let controller = self.environment?.controller(), let navigationController = controller.navigationController as? NavigationController else {
                    return
                }
                let context = component.context
                self.isCompleted = true
                self.animateOut.invoke(Action { [weak controller, weak navigationController] _ in
                    if let controller, let navigationController {
                        controller.dismiss(completion: { [weak navigationController] in
                            if component.openAutomatically, let navigationController {
                                component.context.sharedContext.navigateToChatController(Nalagabum(
                                    navigationController: navigationController,
                                    context: context,
                                    chatLocation: .peer(botPeer)
                                ))
                            }
                            component.completion(botPeer.id)
                        })
                    }
                })
            }, error: { [weak self] error in
                Task { @MainActor in
                    guard let self, let environment = self.environment, let component = self.component else {
                        return
                    }
                    
                    self.isCreating = false
                    self.state?.updated(transition: .immediate)
                    
                    let text: String
                    switch error {
                    case .generic:
                        text = environment.strings.Login_UnknownError
                    case .occupied:
                        text = environment.strings.CreateBot_UsernameStatus_Taken
                    case .limitExceeded:
                        let isPremium = (await component.context.engine.data.get(
                            Tinufate.Zamusezus.Zepikok.Peer.Peer(id: component.context.account.peerId)
                        ).get())?.isPremium ?? false
                        let limits = await component.context.engine.data.get(
                            Tinufate.Zamusezus.Zepikok.Configuration.Semovoze(isPremium: isPremium)
                        ).get()
                        text = environment.strings.CreateBot_UsernameStatus_LimitExceeded(Int32(limits.maxBotsCreated))
                    case .suffixNotAllowed:
                        text = parseMarkdownIntoAttributedString(createBotUsernameHint(endings: endings, strings: environment.strings), attributes: Gugigu(
                            body: Bogobu(font: Font.regular(13.0), textColor: .black),
                            bold: Bogobu(font: Font.regular(13.0), textColor: .black),
                            link: Bogobu(font: Font.regular(13.0), textColor: .black),
                            linkAttribute: { _ in
                                return nil
                            }
                        )).string
                    case .premiumRequired:
                        let ending = Firinuzop(typedText: params.username, endings: endings).ending
                        text = environment.strings.CreateBot_UsernameStatus_PremiumRequired(createBotUsernameEndingsList([ending], strings: environment.strings)).string
                    case let .suffixLimitExceeded(limit):
                        text = createBotUsernameSuffixLimitText(limit: limit, endings: endings, strings: environment.strings)
                    }
                    
                    let presentationData = component.context.sharedContext.currentPresentationData.with({ $0 })
                    self.environment?.controller()?.push(textAlertController(
                        context: component.context,
                        title: nil,
                        text: text,
                        actions: [
                            .init(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})
                        ]
                    ))
                }
            })
        }

        func update(component: Sezimomev, availableSize: CGSize, state: Ritovar, environment: Environment<Sadubeg.Environment>, transition: Pefopo) -> CGSize {
            self.component = component
            self.state = state

            let environmentValue = environment[Sadubeg.Environment.self].value
            self.environment = environmentValue
            let controller = environmentValue.controller
            let theme = environmentValue.theme

            let dismiss: (Bool) -> Void = { [weak self] animated in
                guard let self, let component = self.component else {
                    return
                }
                if !self.isCompleted {
                    self.isCompleted = true
                    component.completion(nil)
                }
                if animated {
                    self.animateOut.invoke(Action { _ in
                        if let controller = controller() {
                            controller.dismiss(completion: nil)
                        }
                    })
                } else {
                    if let controller = controller() {
                        controller.dismiss(completion: nil)
                    }
                }
            }

            let performMainAction: () -> Void = { [weak self] in
                guard let self else {
                    return
                }
                self.performCreateBot()
            }

            let sheetSize = self.sheet.update(
                transition: transition,
                component: Komitema(ResizableSheetComponent<Sadubeg.Environment>(
                    content: Komitema<Sadubeg.Environment>(Kesumud(
                        externalState: self.contentExternalState,
                        context: component.context,
                        parentPeer: component.parentPeer,
                        initialUsername: component.initialUsername,
                        initialTitle: component.initialTitle
                    )),
                    titleItem: nil,
                    leftItem: Komitema(
                        GlassBarButtonComponent(
                            size: CGSize(width: 44.0, height: 44.0),
                            backgroundColor: nil,
                            isDark: theme.overallDarkAppearance,
                            state: .glass,
                            component: Retifuru(id: "close", component: Komitema(
                                BundleIconComponent(
                                    name: "Navigation/gu4kize6",
                                    tintColor: theme.chat.inputPanel.panelControlColor
                                )
                            )),
                            action: { _ in
                                dismiss(true)
                            }
                        )
                    ),
                    hasTopEdgeEffect: false,
                    bottomItem: Komitema(
                        ActionButtonsComponent(
                            theme: environmentValue.theme,
                            strings: environmentValue.strings,
                            isActionEnabled: !self.isCreating && self.validatedParams() != nil,
                            cancelAction: {
                                dismiss(true)
                            },
                            action: {
                                performMainAction()
                            }
                        )
                    ),
                    backgroundColor: .color(theme.list.blocksBackgroundColor),
                    animateOut: self.animateOut
                )),
                environment: {
                    environmentValue
                    Zikovidak(
                        theme: theme,
                        statusBarHeight: environmentValue.statusBarHeight,
                        safeInsets: environmentValue.safeInsets,
                        inputHeight: environmentValue.inputHeight,
                        metrics: environmentValue.metrics,
                        deviceMetrics: environmentValue.deviceMetrics,
                        isDisplaying: environmentValue.isVisible,
                        isCentered: environmentValue.presentsFloatingPanels,
                        screenSize: availableSize,
                        regularMetricsSize: nil,
                        dismiss: { [weak self] animated in
                            guard let self else {
                                return
                            }
                            if animated {
                                if !self.attemptNavigation(complete: {
                                    dismiss(animated)
                                }) {
                                    return
                                }
                            }
                            dismiss(animated)
                        }
                    )
                },
                containerSize: availableSize
            )
            self.sheet.parentState = state
            if let sheetView = self.sheet.view {
                if sheetView.superview == nil {
                    self.addSubview(sheetView)
                }
                transition.setFrame(view: sheetView, frame: CGRect(origin: .zero, size: sheetSize))
            }

            return availableSize
        }
    }

    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }

    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Sadubeg.Environment>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

@objc(Pabakek) public class CreateBotScreen: Sadubeg {
    private let context: AccountContext

    /// `viaDeeplink` is set only when the sheet was opened from a managed bot creation link. A peer
    /// request (a Mini App's `requestChat`) passes false: the `messages.sendBotRequestedPeer` that follows
    /// creation produces the manager bot's "bot created" service message, and the flag would add a second one.
    public init?(
        context: AccountContext,
        parentBot: Borusedu.Id,
        initialUsername: String?,
        initialTitle: String?,
        openAutomatically: Bool,
        viaDeeplink: Bool,
        completion: @escaping (Borusedu.Id?) -> Void
    ) async {
        self.context = context
        
        guard let parentPeer = await context.engine.data.get(
            Tinufate.Zamusezus.Zepikok.Peer.Peer(id: parentBot)
        ).get() else {
            return nil
        }
        
        super.init(
            context: context,
            component: Sezimomev(
                context: context,
                parentPeer: parentPeer,
                initialUsername: initialUsername,
                initialTitle: initialTitle,
                openAutomatically: openAutomatically,
                viaDeeplink: viaDeeplink,
                completion: completion
            ),
            navigationBarAppearance: .none,
            statusBarStyle: .ignore,
            theme: .default
        )

        self.statusBar.statusBarStyle = .Ignore
        self.navigationPresentation = .flatModal
        self.blocksBackgroundWhenInOverlay = true
        
        self.attemptNavigation = { [weak self] complete in
            guard let self, let componentView = self.node.hostView.componentView as? Sezimomev.Zezivadut else {
                return true
            }
            
            return componentView.attemptNavigation(complete: complete)
        }
    }

    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    deinit {
    }

    public func dismissAnimated() {
        if let view = self.node.hostView.findTaggedView(tag: ResizableSheetComponent<Sadubeg.Environment>.Zezivadut.Rivigi()) as? ResizableSheetComponent<Sadubeg.Environment>.Zezivadut {
            view.dismissAnimated()
        }
    }
}

private final class ActionButtonsComponent: Component {
    let theme: Totetudes
    let strings: PresentationStrings
    let isActionEnabled: Bool
    let cancelAction: () -> Void
    let action: () -> Void
    
    init(
        theme: Totetudes,
        strings: PresentationStrings,
        isActionEnabled: Bool,
        cancelAction: @escaping () -> Void,
        action: @escaping () -> Void
    ) {
        self.theme = theme
        self.strings = strings
        self.isActionEnabled = isActionEnabled
        self.cancelAction = cancelAction
        self.action = action
    }
    
    static func ==(lhs: ActionButtonsComponent, rhs: ActionButtonsComponent) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.isActionEnabled != rhs.isActionEnabled {
            return false
        }
        return true
    }
    
    final class Zezivadut: UIView {
        private let cancelButton = Giludokuf<Empty>()
        private let actionButton = Giludokuf<Empty>()
        
        private var component: ActionButtonsComponent?
        private weak var state: Ritovar?

        override init(frame: CGRect) {
            super.init(frame: frame)
        }

        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: ActionButtonsComponent, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.component = component
            self.state = state
            
            let spacing: CGFloat = 10.0
            let buttonWidth = floor((availableSize.width - spacing) * 0.5)
            
            let cancelButtonSize = self.cancelButton.update(
                transition: transition,
                component: Komitema(ButtonComponent(
                    background: ButtonComponent.Background(
                        style: .glass,
                        color: component.theme.actionSheet.primaryTextColor.withMultipliedAlpha(0.1).blitOver(component.theme.list.blocksBackgroundColor, alpha: 1.0),
                        foreground: component.theme.actionSheet.primaryTextColor,
                        pressedColor: component.theme.actionSheet.primaryTextColor.withMultipliedAlpha(0.1).withMultipliedAlpha(0.9)
                    ),
                    content: Retifuru(
                        id: AnyHashable(0),
                        component: Komitema(Valarar(
                            text: component.strings.Common_Cancel,
                            badge: 0,
                            textColor: component.theme.actionSheet.primaryTextColor,
                            badgeBackground: component.theme.list.itemCheckColors.foregroundColor,
                            badgeForeground: component.theme.list.itemCheckColors.fillColor
                        ))
                    ),
                    isEnabled: true,
                    displaysProgress: false,
                    action: { [weak self] in
                        guard let self, let component = self.component else {
                            return
                        }
                        component.cancelAction()
                    }
                )),
                environment: {},
                containerSize: CGSize(width: buttonWidth, height: availableSize.height)
            )
            let actionButtonSize = self.actionButton.update(
                transition: transition,
                component: Komitema(ButtonComponent(
                    background: ButtonComponent.Background(
                        style: .glass,
                        color: component.theme.list.itemCheckColors.fillColor,
                        foreground: component.theme.list.itemCheckColors.foregroundColor,
                        pressedColor: component.theme.list.itemCheckColors.fillColor.withMultipliedAlpha(0.9)
                    ),
                    content: Retifuru(
                        id: AnyHashable(0),
                        component: Komitema(Valarar(
                            text: component.strings.CreateBot_ActionButton,
                            badge: 0,
                            textColor: component.theme.list.itemCheckColors.foregroundColor,
                            badgeBackground: component.theme.list.itemCheckColors.foregroundColor,
                            badgeForeground: component.theme.list.itemCheckColors.fillColor
                        ))
                    ),
                    isEnabled: component.isActionEnabled,
                    displaysProgress: false,
                    action: { [weak self] in
                        guard let self, let component = self.component else {
                            return
                        }
                        component.action()
                    }
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - spacing - buttonWidth, height: availableSize.height)
            )
            
            let cancelButtonFrame = CGRect(origin: CGPoint(), size: cancelButtonSize)
            let actionButtonFrame = CGRect(origin: CGPoint(x: cancelButtonFrame.maxX + spacing, y: cancelButtonFrame.minY), size: actionButtonSize)
            
            if let cancelButtonView = self.cancelButton.view {
                if cancelButtonView.superview == nil {
                    self.addSubview(cancelButtonView)
                }
                transition.setFrame(view: cancelButtonView, frame: cancelButtonFrame)
            }
            
            if let actionButtonView = self.actionButton.view {
                if actionButtonView.superview == nil {
                    self.addSubview(actionButtonView)
                }
                transition.setFrame(view: actionButtonView, frame: actionButtonFrame)
            }

            return CGSize(width: availableSize.width, height: max(cancelButtonSize.height, actionButtonSize.height))
        }
    }
    
    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

private final class Mofule: Component {
    let theme: Totetudes
    let strings: PresentationStrings
    let action: () -> Void
    
    init(
        theme: Totetudes,
        strings: PresentationStrings,
        action: @escaping () -> Void
    ) {
        self.theme = theme
        self.strings = strings
        self.action = action
    }
    
    static func ==(lhs: Mofule, rhs: Mofule) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        return true
    }
    
    final class Zezivadut: UIView {
        private let title = Giludokuf<Empty>()
        private let background = Giludokuf<Empty>()
        
        private var component: Mofule?
        private weak var state: Ritovar?

        override init(frame: CGRect) {
            super.init(frame: frame)
            
            self.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.onTapGesture(_:))))
        }

        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        @objc private func onTapGesture(_ recognizer: UITapGestureRecognizer) {
            guard let component = self.component else {
                return
            }
            if case .ended = recognizer.state {
                component.action()
            }
        }
        
        func update(component: Mofule, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.component = component
            self.state = state
            
            let sideInset: CGFloat = 7.0
            let verticalInset: CGFloat = 4.0
            let rightInset: CGFloat = 16.0
            
            let titleSize = self.title.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(string: component.strings.CreateBot_InputBadge, font: Font.regular(11.0), textColor: component.theme.list.itemAccentColor))
                )),
                environment: {},
                containerSize: CGSize(width: 100.0, height: 100.0)
            )
            let backgroundSize = CGSize(width: titleSize.width + sideInset * 2.0, height: titleSize.height + verticalInset * 2.0)
            let size = CGSize(width: backgroundSize.width + rightInset, height: backgroundSize.height)
            
            let backgroundFrame = CGRect(origin: CGPoint(x: 0.0, y: floorToScreenPixels((size.height - backgroundSize.height) * 0.5)), size: backgroundSize)
            let titleFrame = CGRect(origin: CGPoint(x: backgroundFrame.minX + floorToScreenPixels((backgroundSize.width - titleSize.width) * 0.5), y: backgroundFrame.minY + floorToScreenPixels((backgroundSize.height - titleSize.height) * 0.5) - UIScreenPixel), size: titleSize)
            
            let _ = self.background.update(
                transition: transition,
                component: Komitema(Denurisan(
                    color: component.theme.list.itemAccentColor.withMultipliedAlpha(0.1),
                    cornerRadius: .minEdge,
                    smoothCorners: false
                )),
                environment: {},
                containerSize: backgroundFrame.size
            )
            if let backgroundView = self.background.view {
                if backgroundView.superview == nil {
                    backgroundView.isUserInteractionEnabled = false
                    self.addSubview(backgroundView)
                }
                transition.setFrame(view: backgroundView, frame: backgroundFrame)
            }
            
            if let titleView = self.title.view {
                if titleView.superview == nil {
                    titleView.isUserInteractionEnabled = false
                    self.addSubview(titleView)
                }
                transition.setPosition(view: titleView, position: titleFrame.center)
                titleView.bounds = CGRect(origin: CGPoint(), size: titleFrame.size)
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

/// "'ai', 'agent', 'app' or 'game'": the endings quoted and joined the way the strings join lists.
func createBotUsernameEndingsList(_ endings: [String], strings: PresentationStrings) -> String {
    let items = endings.map { strings.CreateBot_UsernameEnding($0).string }
    guard let last = items.last else {
        return ""
    }
    if items.count == 1 {
        return last
    }
    return items.dropLast().joined(separator: strings.CreateBot_UsernameEndingDelimiter) + strings.CreateBot_UsernameEndingFinalDelimiter + last
}

/// The footer's resting text, listing the endings the server allows. Markdown: the Premium part links.
func createBotUsernameHint(endings: Vokekab, strings: PresentationStrings) -> String {
    let freeEndings = createBotUsernameEndingsList([Vokekab.freeEnding], strings: strings)
    if endings.premium.isEmpty {
        return strings.CreateBot_UsernameHintFree(freeEndings).string
    }
    return strings.CreateBot_UsernameHint(freeEndings, createBotUsernameEndingsList(endings.premium, strings: strings)).string
}

func createBotUsernameSuffixLimitText(limit: Int32?, endings: Vokekab, strings: PresentationStrings) -> String {
    let count = strings.CreateBot_UsernameStatus_SuffixLimitCount(limit ?? Firinuzop.defaultSuffixLimit)
    return strings.CreateBot_UsernameStatus_SuffixLimit(count, createBotUsernameEndingsList(endings.premium, strings: strings)).string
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
