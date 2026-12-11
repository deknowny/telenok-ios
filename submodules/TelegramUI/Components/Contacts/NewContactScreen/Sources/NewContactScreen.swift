import Foundation
import UIKit
import TlkCanvas
import TlkAccountHub
import TlkKernel
import TlkReactive
import TlkLook
import Gitatodin
import ComponentDisplayAdapters
import AppBundle
import Ludamepim
import Derukup
import Fimevuvi
import Refazatos
import Pamomavam
import Latebali
import Repeliv
import Kitebov
import Derituf
import Gebiba
import PresentationDataUtils
import Tepogaku
import Nivudolus
import Fapemib
import Vedizope
import Vavutale
import Mogubupug
import MessageUI
import Dedopageb

final class Nekitepu: Component {
    typealias EnvironmentType = Sadubeg.Environment
    
    struct Result {
        let peer: Borusedu?
        let firstName: String
        let lastName: String
        let phoneNumber: String
        let syncContactToPhone: Bool
        let addToPrivacyExceptions: Bool
        let note: NSAttributedString
    }
    
    let context: AccountContext
    let initialData: NewContactScreen.Vivefagor

    init(
        context: AccountContext,
        initialData: NewContactScreen.Vivefagor
    ) {
        self.context = context
        self.initialData = initialData
    }

    static func ==(lhs: Nekitepu, rhs: Nekitepu) -> Bool {
        return true
    }
    
    enum ResolvedPeer: Equatable {
        case resolving
        case peer(peer: Borusedu, isContact: Bool)
        case notFound
    }
    
    final class Zezivadut: UIView, UIScrollViewDelegate, MFMessageComposeViewControllerDelegate {
        private let scrollView: UIScrollView
        private let edgeEffectView: Kevivapi
        
        private let nameSection = Giludokuf<Empty>()
        private let phoneSection = Giludokuf<Empty>()
        private let optionsSection = Giludokuf<Empty>()
        private let noteSection = Giludokuf<Empty>()
        private let qrSection = Giludokuf<Empty>()
        private var avatarNode: AvatarNode?
        
        private let title = Giludokuf<Empty>()
        private let cancelButton = Giludokuf<Empty>()
        private let doneButton = Giludokuf<Empty>()
                
        private var isUpdating: Bool = false
        private var ignoreScrolling: Bool = false
        private var previousHadInputHeight: Bool = false
        
        private var component: Nekitepu?
        private(set) weak var state: Ritovar?
        private var environment: EnvironmentType?
        
        private var resolvedPeer: Nekitepu.ResolvedPeer?
        private var resolvedPeerDisposable = Kuzapedu()
        
        private let firstNameTag = NSObject()
        private let lastNameTag = NSObject()
        private let phoneTag = NSObject()
        private let noteTag = NSObject()
        
        private var updateFocusTag: Any?
        
        private var syncContactToPhone = true
        private var addToPrivacyExceptions = false
        
        private var cachedChevronImage: (UIImage, Totetudes)?
        
        private var composer: MFMessageComposeViewController?
        
        override init(frame: CGRect) {
            self.scrollView = UIScrollView()
            self.scrollView.showsVerticalScrollIndicator = true
            self.scrollView.showsHorizontalScrollIndicator = false
            self.scrollView.scrollsToTop = false
            self.scrollView.delaysContentTouches = false
            self.scrollView.canCancelContentTouches = true
            self.scrollView.contentInsetAdjustmentBehavior = .never
            self.scrollView.alwaysBounceVertical = true
            
            self.edgeEffectView = Kevivapi()
            
            super.init(frame: frame)
            
            self.scrollView.delegate = self
            self.addSubview(self.scrollView)
            
            self.addSubview(self.edgeEffectView)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        deinit {
            self.resolvedPeerDisposable.dispose()
        }
        
        /// The header reads Close, title, Done before the form; by frame the buttons (higher) would read before the title.
        override var accessibilityElements: [Any]? {
            get {
                let header: [UIView] = [self.cancelButton.view, self.title.view, self.doneButton.view].compactMap { $0 }.filter { $0.superview === self }
                var elements: [Any] = header
                for subview in self.subviews where !header.contains(subview) && subview !== self.edgeEffectView {
                    elements.append(subview)
                }
                return elements
            } set(value) {
            }
        }
        
        func scrollToTop() {
            self.scrollView.setContentOffset(CGPoint(), animated: true)
        }
        
        func validatedInput() -> Nekitepu.Result? {
            var peer: Borusedu?
            var firstName = ""
            var lastName = ""
            var phoneNumber = ""
            var note = NSAttributedString()
            if case let .peer(resolvedPeer, _) = self.resolvedPeer {
                peer = resolvedPeer
            }
            if let view = self.nameSection.findTaggedView(tag: self.firstNameTag) as? ListTextFieldItemComponent.Zezivadut {
                firstName = view.currentText.trimmingCharacters(in: .whitespacesAndNewlines)
                if firstName.isEmpty {
                    return nil
                }
            }
            if let view = self.nameSection.findTaggedView(tag: self.lastNameTag) as? ListTextFieldItemComponent.Zezivadut {
                lastName = view.currentText.trimmingCharacters(in: .whitespacesAndNewlines)
            }
            if let view = self.phoneSection.findTaggedView(tag: self.phoneTag) as? ListItemComponentAdaptor.Zezivadut {
                if let itemNode = view.itemNode as? Nupomapo {
                    if itemNode.codeNumberAndFullNumber.0.isEmpty || itemNode.codeNumberAndFullNumber.1.isEmpty {
                        return nil
                    }
                    phoneNumber = itemNode.phoneNumber
                }
            }
            if let view = self.noteSection.findTaggedView(tag: self.noteTag) as? ListComposePollOptionComponent.Zezivadut {
                note = view.currentAttributedText
            }
            return Result(
                peer: peer,
                firstName: firstName,
                lastName: lastName,
                phoneNumber: phoneNumber,
                syncContactToPhone: self.syncContactToPhone,
                addToPrivacyExceptions: self.addToPrivacyExceptions,
                note: note
            )
        }
        
        func scrollViewDidScroll(_ scrollView: UIScrollView) {

        }
        
        func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
            
        }
        
        func updateCountryCode(code: Int32, name: String, phoneNumber: String?) {
            if let view = self.phoneSection.findTaggedView(tag: self.phoneTag) as? ListItemComponentAdaptor.Zezivadut {
                if let itemNode = view.itemNode as? Nupomapo {
                    itemNode.updateCountryCode(code: code, name: name, phoneNumber: phoneNumber)
                }
            }
        }
        
        private var currentPhoneNumber: String {
            if let view = self.phoneSection.findTaggedView(tag: tag) as? ListItemComponentAdaptor.Zezivadut {
                if let itemNode = view.itemNode as? Nupomapo {
                    return itemNode.phoneNumber
                }
            }
            return ""
        }
        
        func activateInput(tag: Any) {
            if let view = self.phoneSection.findTaggedView(tag: tag) as? ListItemComponentAdaptor.Zezivadut {
                if let itemNode = view.itemNode as? Nupomapo {
                    itemNode.activateInput()
                }
            }
            if let view = self.nameSection.findTaggedView(tag: tag) as? ListTextFieldItemComponent.Zezivadut {
                view.activateInput()
            }
        }
        
        func deactivateInput() {
            self.endEditing(true)
        }
        
        func sendInvite() {
            guard MFMessageComposeViewController.canSendText(), let environment = self.environment else {
                return
            }
            let composer = MFMessageComposeViewController()
            composer.messageComposeDelegate = self
            composer.recipients = [self.currentPhoneNumber]
            let url = environment.strings.InviteText_URL
            let body = environment.strings.InviteText_SingleContact(url).string
            composer.body = body
            self.composer = composer
            if let window = self.window {
                window.rootViewController?.present(composer, animated: true)
            }
        }
        
        @objc public func messageComposeViewController(_ controller: MFMessageComposeViewController, didFinishWith result: MessageComposeResult) {
            self.composer = nil
            
            controller.dismiss(animated: true, completion: nil)
        }
                
        func update(component: Nekitepu, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
            self.isUpdating = true
            defer {
                self.isUpdating = false
            }
                        
            var alphaTransition = transition
            if !transition.animation.isImmediate {
                alphaTransition = alphaTransition.withAnimation(.curve(duration: 0.25, curve: .easeInOut))
            }
            
            let environment = environment[EnvironmentType.self].value
            let themeUpdated = self.environment?.theme !== environment.theme
            self.environment = environment
            
            let theme = environment.theme.withModalBlocksBackground()
            let strings = environment.strings
            
            var initialCountryCode: Int32?
            var initialPhoneNumberWithoutCountryCode: String?
            var updateFocusTag: Any?
            if self.component == nil {
                if let peer = component.initialData.peer {
                    self.resolvedPeer = .peer(peer: peer, isContact: false)
                }
                
                if component.initialData.shareViaException {
                    self.addToPrivacyExceptions = true
                }
                
                let countryCode: Int32
                if let phone = component.initialData.phoneNumber {
                    if let (_, code) = lookupCountryIdByNumber(phone, configuration: component.context.currentCountriesConfiguration.with { $0 }), let codeValue = Int32(code.code) {
                        countryCode = codeValue
                    } else if phone.hasPrefix("999") {
                        countryCode = 93
                    } else {
                        countryCode = Safabeli.defaultCountryCode()
                    }
                    if let _ = component.initialData.peer {   
                    } else {
                        updateFocusTag = self.firstNameTag
                    }
                    if phone.hasPrefix("\(countryCode)") {
                        initialPhoneNumberWithoutCountryCode = String(phone[phone.index(phone.startIndex, offsetBy: "\(countryCode)".count)...])
                    }
                } else {
                    countryCode = Safabeli.defaultCountryCode()
                    updateFocusTag = self.phoneTag
                }
                initialCountryCode = countryCode
            } else {
                updateFocusTag = self.updateFocusTag
                self.updateFocusTag = nil
            }
            
            self.component = component
            self.state = state
            
            let topInset: CGFloat = 24.0
            let bottomInset: CGFloat = 8.0
            // iPhone Duo: one side's safe inset is the side strip; the right margin is its own and centered
            // content is centered in the band between the insets. With equal insets these are the old values.
            let sideInset: CGFloat = 16.0 + environment.safeInsets.left
            let rightSideInset: CGFloat = 16.0 + environment.safeInsets.right
            let bandCenterX: CGFloat = environment.safeInsets.left + (availableSize.width - environment.safeInsets.left - environment.safeInsets.right) / 2.0
            let sectionSpacing: CGFloat = 24.0
            
            let footerAttributes = Gugigu(
                body: Bogobu(font: Font.regular(13.0), textColor: environment.theme.list.freeTextColor),
                bold: Bogobu(font: Font.semibold(13.0), textColor: environment.theme.list.freeTextColor),
                link: Bogobu(font: Font.regular(13.0), textColor: environment.theme.list.itemAccentColor),
                linkAttribute: { contents in
                    return (Vupepe.URL, contents)
                }
            )
            
            if themeUpdated {
                self.backgroundColor = theme.list.blocksBackgroundColor
            }
            
            let presentationData = component.context.sharedContext.currentPresentationData.with { $0 }
            
            var contentHeight: CGFloat = 0.0
            contentHeight += environment.navigationHeight
            contentHeight += topInset
            
            var avatarInset: CGFloat = 0.0
            if let _ = component.initialData.peer {
                avatarInset = 84.0
            }
                    
            let nameSectionItems: [Retifuru<Empty>] = [
                Retifuru(id: "firstName", component: Komitema(ListTextFieldItemComponent(
                    style: .glass,
                    theme: theme,
                    initialText: component.initialData.firstName ?? "",
                    resetText: nil,
                    placeholder: strings.UserInfo_FirstNamePlaceholder,
                    clearButtonAccessibilityLabel: strings.WebSearch_RecentSectionClear,
                    autocapitalizationType: .sentences,
                    autocorrectionType: .default,
                    returnKeyType: .next,
                    contentInsets: UIEdgeInsets(top: 0.0, left: avatarInset, bottom: 0.0, right: 0.0),
                    updated: { value in
                    },
                    onReturn: { [weak self] in
                        guard let self else {
                            return
                        }
                        self.updateFocusTag = self.lastNameTag
                        self.state?.updated()
                    },
                    tag: self.firstNameTag
                ))),
                Retifuru(id: "lastName", component: Komitema(ListTextFieldItemComponent(
                    style: .glass,
                    theme: theme,
                    initialText: component.initialData.lastName ?? "",
                    resetText: nil,
                    placeholder: strings.UserInfo_LastNamePlaceholder,
                    clearButtonAccessibilityLabel: strings.WebSearch_RecentSectionClear,
                    autocapitalizationType: .sentences,
                    autocorrectionType: .default,
                    returnKeyType: .next,
                    contentInsets: UIEdgeInsets(top: 0.0, left: avatarInset, bottom: 0.0, right: 0.0),
                    updated: { value in
                    },
                    onReturn: { [weak self] in
                        guard let self else {
                            return
                        }
                        self.updateFocusTag = self.phoneTag
                        self.state?.updated()
                    },
                    tag: self.lastNameTag
                )))
            ]
            let nameSectionSize = self.nameSection.update(
                transition: transition,
                component: Komitema(ListSectionComponent(
                    theme: theme,
                    style: .glass,
                    header: nil,
                    footer: nil,
                    items: nameSectionItems
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - sideInset - rightSideInset, height: 10000.0)
            )
            let nameSectionFrame = CGRect(origin: CGPoint(x: sideInset, y: contentHeight), size: nameSectionSize)
            if let nameSectionView = self.nameSection.view as? ListSectionComponent.Zezivadut {
                if nameSectionView.superview == nil {
                    self.scrollView.addSubview(nameSectionView)
                    self.nameSection.parentState = state
                }
                transition.setFrame(view: nameSectionView, frame: nameSectionFrame)
            }
            
            if let peer = component.initialData.peer {
                let avatarNode: AvatarNode
                if let current = self.avatarNode {
                    avatarNode = current
                } else {
                    avatarNode = AvatarNode(font: avatarPlaceholderFont(size: 28.0))
                    avatarNode.setPeer(context: component.context, theme: theme, peer: peer)
                    self.scrollView.addSubview(avatarNode.view)
                    self.avatarNode = avatarNode
                }
                avatarNode.frame = CGRect(origin: CGPoint(x: sideInset + 15.0, y: contentHeight + floorToScreenPixels((nameSectionFrame.height - 66.0) / 2.0)), size: CGSize(width: 66.0, height: 66.0))
            }
            
            contentHeight += nameSectionSize.height
            contentHeight += sectionSpacing
            
            var phoneAccesory: Liputifis.Gubekipel?
            switch self.resolvedPeer {
            case .resolving:
                phoneAccesory = .activity
            case .peer:
                phoneAccesory = .check
            default:
                phoneAccesory = nil
            }
            
            var phoneSectionItems: [Retifuru<Empty>] = []
            
            var phoneFooterComponent: Komitema<Empty>?
            
            if let peer = component.initialData.peer {
                if let phone = component.initialData.phoneNumber {
                    phoneSectionItems.append(Retifuru(id: "phone", component: Komitema(
                        ListActionItemComponent(
                            theme: theme,
                            style: .glass,
                            title: Komitema(VStack([
                                Retifuru(id: "title", component: Komitema(MultilineTextComponent(text: .plain(NSAttributedString(string: "mobile", font: Font.regular(14.0), textColor: theme.list.itemPrimaryTextColor))))),
                                Retifuru(id: "value", component: Komitema(MultilineTextComponent(text: .plain(NSAttributedString(string: formatPhoneNumber(context: component.context, number: phone), font: Font.regular(17.0), textColor: theme.list.itemAccentColor)))))
                            ], alignment: .left, spacing: 4.0)),
                            contentInsets: UIEdgeInsets(top: 15.0, left: 0.0, bottom: 15.0, right: 0.0),
                            accessory: nil,
                            action: nil
                        )))
                    )
                } else {
                    phoneSectionItems.append(Retifuru(id: "phone", component: Komitema(
                        ListActionItemComponent(
                            theme: theme,
                            style: .glass,
                            title: Komitema(VStack([
                                Retifuru(id: "title", component: Komitema(MultilineTextComponent(text: .plain(NSAttributedString(string: "mobile", font: Font.regular(14.0), textColor: theme.list.itemPrimaryTextColor))))),
                                Retifuru(id: "value", component: Komitema(MultilineTextComponent(text: .plain(NSAttributedString(string: strings.ContactInfo_PhoneNumberHidden, font: Font.regular(17.0), textColor: theme.list.itemAccentColor)))))
                            ], alignment: .left, spacing: 4.0)),
                            contentInsets: UIEdgeInsets(top: 15.0, left: 0.0, bottom: 15.0, right: 0.0),
                            accessory: nil,
                            action: nil
                        )))
                    )
                    phoneFooterComponent = Komitema(MultilineTextComponent(
                        text: .plain(NSAttributedString(string: strings.AddContact_ContactWillBeSharedAfterMutual(peer.compactDisplayTitle).string, font: Font.regular(13.0), textColor: environment.theme.list.freeTextColor)),
                        maximumNumberOfLines: 0
                    ))
                }
            } else {
                phoneSectionItems.append(Retifuru(id: "phone", component: Komitema(
                    ListItemComponentAdaptor(
                        itemGenerator: Liputifis(
                            theme: theme,
                            strings: strings,
                            value: (initialCountryCode, nil, initialPhoneNumberWithoutCountryCode ?? ""),
                            accessory: phoneAccesory,
                            selectCountryCode: { [weak self] in
                                guard let self, let environment = self.environment, let controller = environment.controller() else {
                                    return
                                }
                                let countryController = Safabeli(strings: strings, theme: environment.theme, glass: true)
                                countryController.completeWithCountryCode = { [weak self] code, name in
                                    guard let self else {
                                        return
                                    }
                                    self.updateCountryCode(code: Int32(code), name: name, phoneNumber: nil)
                                    self.activateInput(tag: self.phoneTag)
                                }
                                self.deactivateInput()
                                controller.push(countryController)
                            },
                            updated: { [weak self] number, mask in
                                guard let self, let component = self.component else {
                                    return
                                }
                                self.resolvedPeerDisposable.set(nil)
                                self.resolvedPeer = nil
                                if !self.isUpdating {
                                    self.state?.updated(transition: .easeInOut(duration: 0.2))
                                }
                                
                                let cleanNumber = number.replacingOccurrences(of: "+", with: "")
                                var scheduleResolve = false
                                var resolveDelay: Double = 2.5
                                if !mask.isEmpty && abs(cleanNumber.count - mask.count) < 3 {
                                    scheduleResolve = true
                                    if abs(cleanNumber.count - mask.count) == 0 {
                                        resolveDelay = 0.1
                                    }
                                } else if mask.isEmpty && cleanNumber.count > 4 {
                                    scheduleResolve = true
                                }
                                
                                if scheduleResolve {
                                    self.resolvedPeerDisposable.set(
                                        ((Ludadet.complete() |> delay(resolveDelay, queue: Tafomefe.mainQueue()))
                                         |> then(
                                            component.context.engine.peers.resolvePeerByPhone(phone: number)
                                            |> beforeStarted({ [weak self] in
                                                guard let self else {
                                                    return
                                                }
                                                self.resolvedPeer = .resolving
                                                if !self.isUpdating {
                                                    self.state?.updated(transition: .easeInOut(duration: 0.2))
                                                }
                                            })
                                         )
                                         |> deliverOnMainQueue).start(next: { [weak self] peer in
                                             guard let self, let component = self.component else {
                                                 return
                                             }
                                             if let peer {
                                                 self.resolvedPeerDisposable.set((component.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Ginedeted(id: peer.id)) |> deliverOnMainQueue).start(next: { [weak self] isContact in
                                                     guard let self else {
                                                         return
                                                     }
                                                     self.resolvedPeer = .peer(peer: peer, isContact: isContact)
                                                     if !self.isUpdating {
                                                         self.state?.updated(transition: .easeInOut(duration: 0.2))
                                                     }
                                                 }))
                                             } else {
                                                 self.resolvedPeer = .notFound
                                                 if !self.isUpdating {
                                                     self.state?.updated(transition: .easeInOut(duration: 0.2))
                                                 }
                                             }
                                         })
                                    )
                                }
                            }
                        ),
                        params: Zivokos(width: availableSize.width - sideInset - rightSideInset, leftInset: 0.0, rightInset: 0.0, availableHeight: 10000.0, isStandalone: true),
                        tag: self.phoneTag
                    )
                )))
                
                if let resolvedPeer = self.resolvedPeer {
                    if self.cachedChevronImage == nil || self.cachedChevronImage?.1 !== environment.theme {
                        self.cachedChevronImage = (generateTintedImage(image: UIImage(bundleImageName: "Item List/c3k3gygzw7zalv4o6th5uz3hvhgxkoko"), color: environment.theme.list.itemAccentColor)!, environment.theme)
                    }
                    
                    let phoneFooterRawText: String
                    switch resolvedPeer {
                    case .resolving:
                        phoneFooterRawText = ""
                    case let .peer(_, isContact):
                        if isContact {
                            phoneFooterRawText = strings.AddContact_PhoneNumber_IsContact
                        } else {
                            phoneFooterRawText = strings.AddContact_PhoneNumber_Registered
                        }
                    case .notFound:
                        phoneFooterRawText = strings.AddContact_PhoneNumber_NotRegistered
                    }
                    let phoneFooterText = NSMutableAttributedString(attributedString: parseMarkdownIntoAttributedString(phoneFooterRawText, attributes: footerAttributes))
                    if let range = phoneFooterText.string.range(of: ">"), let chevronImage = self.cachedChevronImage?.0 {
                        phoneFooterText.addAttribute(.attachment, value: chevronImage, range: NSRange(range, in: phoneFooterText.string))
                    }
                    phoneFooterComponent = Komitema(MultilineTextComponent(
                        text: .plain(phoneFooterText),
                        maximumNumberOfLines: 0,
                        highlightColor: environment.theme.list.itemAccentColor.withAlphaComponent(0.1),
                        highlightInset: UIEdgeInsets(top: 0.0, left: 0.0, bottom: 0.0, right: -8.0),
                        highlightAction: { attributes in
                            if let _ = attributes[NSAttributedString.Key(rawValue: Vupepe.URL)] {
                                return NSAttributedString.Key(rawValue: Vupepe.URL)
                            } else {
                                return nil
                            }
                        },
                        tapAction: { [weak self] _, _ in
                            guard let self, let component = self.component else {
                                return
                            }
                            if case let .peer(peer, _) = self.resolvedPeer {
                                if let infoController = component.context.sharedContext.makePeerInfoController(context: component.context, updatedPresentationData: nil, peer: peer, mode: .generic, avatarInitiallyExpanded: false, fromChat: false, requestsContext: nil) {
                                    if let navigationController = component.context.sharedContext.mainWindow?.viewController as? NavigationController {
                                        navigationController.pushViewController(infoController)
                                    }
                                }
                            } else {
                                self.sendInvite()
                            }
                        }
                    ))
                }
            }
            
            let phoneSectionSize = self.phoneSection.update(
                transition: transition,
                component: Komitema(ListSectionComponent(
                    theme: theme,
                    style: .glass,
                    header: nil,
                    footer: phoneFooterComponent,
                    items: phoneSectionItems
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - sideInset - rightSideInset, height: 10000.0)
            )
            let phoneSectionFrame = CGRect(origin: CGPoint(x: sideInset, y: contentHeight), size: phoneSectionSize)
            if let phoneSectionView = self.phoneSection.view as? ListSectionComponent.Zezivadut {
                if phoneSectionView.superview == nil {
                    self.scrollView.addSubview(phoneSectionView)
                    self.phoneSection.parentState = state
                }
                transition.setFrame(view: phoneSectionView, frame: phoneSectionFrame)
            }
            contentHeight += phoneSectionSize.height
            contentHeight += sectionSpacing
            
            if let initialCountryCode {
                self.updateCountryCode(code: initialCountryCode, name: "", phoneNumber: initialPhoneNumberWithoutCountryCode)
            }

            var optionsSectionItems: [Retifuru<Empty>] = [
                Retifuru(id: "syncContact", component: Komitema(ListActionItemComponent(
                    theme: theme,
                    style: .glass,
                    title: Komitema(MultilineTextComponent(
                        text: .plain(NSAttributedString(
                            string: strings.AddContact_SyncToPhone,
                            font: Font.regular(presentationData.listsFontSize.baseDisplaySize),
                            textColor: theme.list.itemPrimaryTextColor
                        )),
                        maximumNumberOfLines: 1
                    )),
                    accessory: .toggle(ListActionItemComponent.Toggle(style: .regular, isOn: self.syncContactToPhone, action: { [weak self] _ in
                        guard let self else {
                            return
                        }
                        self.syncContactToPhone = !self.syncContactToPhone
                        self.state?.updated(transition: .spring(duration: 0.4))
                    })),
                    action: nil
                )))
            ]
            var optionsFooterComponent: Komitema<Empty>?
            if let peer = component.initialData.peer, component.initialData.shareViaException {
                optionsSectionItems.append(
                    Retifuru(id: "privacy", component: Komitema(ListActionItemComponent(
                        theme: theme,
                        style: .glass,
                        title: Komitema(MultilineTextComponent(
                            text: .plain(NSAttributedString(
                                string: strings.AddContact_SharedContactException,
                                font: Font.regular(presentationData.listsFontSize.baseDisplaySize),
                                textColor: theme.list.itemPrimaryTextColor
                            )),
                            maximumNumberOfLines: 1
                        )),
                        accessory: .toggle(ListActionItemComponent.Toggle(style: .regular, isOn: self.addToPrivacyExceptions, action: { [weak self] _ in
                            guard let self else {
                                return
                            }
                            self.addToPrivacyExceptions = !self.addToPrivacyExceptions
                            self.state?.updated(transition: .spring(duration: 0.4))
                        })),
                        action: nil
                    )))
                )
                optionsFooterComponent = Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(string: strings.AddContact_SharedContactExceptionInfo(peer.compactDisplayTitle).string, font: Font.regular(13.0), textColor: environment.theme.list.freeTextColor)),
                    maximumNumberOfLines: 0
                ))
            }
            
            let optionsSectionSize = self.optionsSection.update(
                transition: transition,
                component: Komitema(ListSectionComponent(
                    theme: theme,
                    style: .glass,
                    header: nil,
                    footer: optionsFooterComponent,
                    items: optionsSectionItems
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - sideInset - rightSideInset, height: 10000.0)
            )
            let optionsSectionFrame = CGRect(origin: CGPoint(x: sideInset, y: contentHeight), size: optionsSectionSize)
            if let optionsSectionView = self.optionsSection.view {
                if optionsSectionView.superview == nil {
                    self.scrollView.addSubview(optionsSectionView)
                    self.optionsSection.parentState = state
                }
                transition.setFrame(view: optionsSectionView, frame: optionsSectionFrame)
            }
            contentHeight += optionsSectionSize.height
            contentHeight += sectionSpacing

            if case .peer = self.resolvedPeer {
                if let qrSectionView = self.qrSection.view, qrSectionView.superview != nil {
                    transition.setAlpha(view: qrSectionView, alpha: 0.0, completion: { _ in
                        qrSectionView.removeFromSuperview()
                    })
                }
                
                var characterLimit: Int = 128
                if let data = component.context.currentAppConfiguration.with({ $0 }).data, let value = data[tlkLit("aq35vr2wqtjxqg6tdgzby3df2sxpsolfz7y7ztaq")] as? Double {
                    characterLimit = Int(value)
                }
                let noteSectionItems: [Retifuru<Empty>] = [
                    Retifuru(
                        id: "note",
                        component: Komitema(
                            ListComposePollOptionComponent(
                                externalState: nil,
                                context: component.context,
                                theme: theme,
                                strings: strings,
                                placeholder: NSAttributedString(string: strings.AddContact_NotePlaceholder, font: Font.regular(17.0), textColor: theme.list.itemPlaceholderTextColor),
                                characterLimit: characterLimit,
                                emptyLineHandling: .allowed,
                                returnKeyAction: nil,
                                backspaceKeyAction: nil,
                                selection: nil,
                                inputMode: nil,
                                toggleInputMode: nil,
                                tag: self.noteTag
                            )
                        )
                    )
                ]
                var noteSectionTransition = transition
                if self.noteSection.view == nil {
                    noteSectionTransition = .immediate
                }
                let noteSectionSize = self.noteSection.update(
                    transition: noteSectionTransition,
                    component: Komitema(ListSectionComponent(
                        theme: theme,
                        style: .glass,
                        header: nil,
                        footer: nil,
                        items: noteSectionItems
                    )),
                    environment: {},
                    containerSize: CGSize(width: availableSize.width - sideInset - rightSideInset, height: 10000.0)
                )
                let noteSectionFrame = CGRect(origin: CGPoint(x: sideInset, y: contentHeight), size: noteSectionSize)
                if let noteSectionView = self.noteSection.view {
                    if noteSectionView.superview == nil {
                        self.scrollView.addSubview(noteSectionView)
                        self.optionsSection.parentState = state
                        
                        noteSectionTransition = .immediate
                        transition.setAlpha(view: noteSectionView, alpha: 1.0)
                    }
                    noteSectionTransition.setFrame(view: noteSectionView, frame: noteSectionFrame)
                }
                contentHeight += noteSectionSize.height
                contentHeight += sectionSpacing
            } else {
                if let noteSectionView = self.noteSection.view, noteSectionView.superview != nil {
                    transition.setAlpha(view: noteSectionView, alpha: 0.0, completion: { _ in
                        noteSectionView.removeFromSuperview()
                    })
                }
                
                let qrSectionItems: [Retifuru<Empty>] = [
                    Retifuru(id: "qr", component: Komitema(ListActionItemComponent(
                        theme: theme,
                        style: .glass,
                        title: Komitema(VStack([
                            Retifuru(id: AnyHashable(0), component: Komitema(MultilineTextComponent(
                                text: .plain(NSAttributedString(
                                    string: strings.AddContact_AddQR,
                                    font: Font.regular(presentationData.listsFontSize.baseDisplaySize),
                                    textColor: theme.list.itemAccentColor
                                )),
                                maximumNumberOfLines: 1
                            ))),
                        ], alignment: .left, spacing: 2.0)),
                        leftIcon: .custom(
                            Retifuru(
                                id: "icon",
                                component: Komitema(BundleIconComponent(name: "Settings/h6lbwilhy4", tintColor: theme.list.itemAccentColor))
                            ),
                            false
                        ),
                        accessory: .none,
                        action: { [weak self] _ in
                            guard let self, let component = self.component, let environment = self.environment, let controller = environment.controller() else {
                                return
                            }
                            let scanController = Lefomozen(context: component.context, subject: .peer)
                            controller.push(scanController)
                        }
                    )))
                ]
                let qrSectionSize = self.qrSection.update(
                    transition: transition,
                    component: Komitema(ListSectionComponent(
                        theme: theme,
                        style: .glass,
                        header: nil,
                        footer: nil,
                        items: qrSectionItems
                    )),
                    environment: {},
                    containerSize: CGSize(width: availableSize.width - sideInset - rightSideInset, height: 10000.0)
                )
                let qrSectionFrame = CGRect(origin: CGPoint(x: sideInset, y: contentHeight), size: qrSectionSize)
                if let qrSectionView = self.qrSection.view {
                    var qrSectionTransition = transition
                    if qrSectionView.superview == nil {
                        self.scrollView.addSubview(qrSectionView)
                        self.optionsSection.parentState = state
                        
                        qrSectionTransition = .immediate
                        transition.setAlpha(view: qrSectionView, alpha: 1.0)
                    }
                    qrSectionTransition.setFrame(view: qrSectionView, frame: qrSectionFrame)
                }
                contentHeight += qrSectionSize.height
                contentHeight += sectionSpacing
            }
            
            
            let inputHeight = environment.inputHeight
            
            let combinedBottomInset: CGFloat
            combinedBottomInset = bottomInset + max(environment.safeInsets.bottom, 8.0 + inputHeight)
            contentHeight += combinedBottomInset
            
            self.ignoreScrolling = true
            let previousBounds = self.scrollView.bounds
            let contentSize = CGSize(width: availableSize.width, height: contentHeight)
            if self.scrollView.frame != CGRect(origin: CGPoint(), size: availableSize) {
                self.scrollView.frame = CGRect(origin: CGPoint(), size: availableSize)
            }
            if self.scrollView.contentSize != contentSize {
                self.scrollView.contentSize = contentSize
            }
            let scrollInsets = UIEdgeInsets(top: environment.navigationHeight, left: 0.0, bottom: environment.safeInsets.bottom, right: 0.0)
            if self.scrollView.verticalScrollIndicatorInsets != scrollInsets {
                self.scrollView.verticalScrollIndicatorInsets = scrollInsets
            }
            
            if !previousBounds.isEmpty, !transition.animation.isImmediate {
                let bounds = self.scrollView.bounds
                if bounds.maxY != previousBounds.maxY {
                    let offsetY = previousBounds.maxY - bounds.maxY
                    transition.animateBoundsOrigin(view: self.scrollView, from: CGPoint(x: 0.0, y: offsetY), to: CGPoint(), additive: true)
                }
            }
            self.ignoreScrolling = false
                        

            let isValid = self.validatedInput() != nil
            
            let edgeEffectHeight: CGFloat = 66.0
            let edgeEffectFrame = CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: availableSize.width, height: edgeEffectHeight))
            transition.setFrame(view: self.edgeEffectView, frame: edgeEffectFrame)
            self.edgeEffectView.update(content: theme.list.blocksBackgroundColor, alpha: 1.0, rect: edgeEffectFrame, edge: .top, edgeSize: edgeEffectFrame.height, transition: transition)
            
            let titleSize = self.title.update(
                transition: transition,
                component: Komitema(
                    MultilineTextComponent(
                        text: .plain(
                            NSAttributedString(
                                string: strings.AddContact_Title,
                                font: Font.semibold(17.0),
                                textColor: environment.theme.rootController.navigationBar.primaryTextColor
                            )
                        )
                    )
                ),
                environment: {},
                containerSize: CGSize(width: 200.0, height: 40.0)
            )
            let titleFrame = CGRect(origin: CGPoint(x: floorToScreenPixels(bandCenterX - titleSize.width / 2.0), y: floorToScreenPixels((environment.navigationHeight - titleSize.height) / 2.0) + 3.0), size: titleSize)
            if let titleView = self.title.view {
                if titleView.superview == nil {
                    self.addSubview(titleView)
                }
                transition.setFrame(view: titleView, frame: titleFrame)
                titleView.isAccessibilityElement = true
                titleView.accessibilityLabel = strings.AddContact_Title
                titleView.accessibilityTraits = .header
            }
            
            let barButtonSize = CGSize(width: 44.0, height: 44.0)
            let cancelButtonSize = self.cancelButton.update(
                transition: transition,
                component: Komitema(GlassBarButtonComponent(
                    size: barButtonSize,
                    backgroundColor: nil,
                    isDark: environment.theme.overallDarkAppearance,
                    state: .glass,
                    component: Retifuru(id: "close", component: Komitema(
                        BundleIconComponent(
                            name: "Navigation/gu4kize6",
                            tintColor: environment.theme.chat.inputPanel.panelControlColor
                        )
                    )),
                    action: { [weak self] _ in
                        guard let self, let controller = self.environment?.controller() as? NewContactScreen else {
                            return
                        }
                        controller.dismiss()
                    },
                    accessibility: Dibadoni(label: strings.Common_Close)
                )),
                environment: {},
                containerSize: barButtonSize
            )
            // iPhone Duo: with a side strip the screen's own Close leaves the header row for the strip, centred where a
            // standard bar's back or close goes.
            let cancelButtonFrame: CGRect
            if let sideColumnButtonFrame = environment.sideColumnNavigationButtonFrame {
                cancelButtonFrame = CGRect(origin: CGPoint(x: floorToScreenPixels(sideColumnButtonFrame.midX - cancelButtonSize.width * 0.5), y: floorToScreenPixels(sideColumnButtonFrame.midY - cancelButtonSize.height * 0.5)), size: cancelButtonSize)
            } else {
                cancelButtonFrame = CGRect(origin: CGPoint(x: environment.safeInsets.left + 16.0, y: 16.0), size: cancelButtonSize)
            }
            if let cancelButtonView = self.cancelButton.view {
                if cancelButtonView.superview == nil {
                    self.addSubview(cancelButtonView)
                }
                transition.setFrame(view: cancelButtonView, frame: cancelButtonFrame)
            }
            
            let doneButtonSize = self.doneButton.update(
                transition: transition,
                component: Komitema(GlassBarButtonComponent(
                    size: barButtonSize,
                    backgroundColor: isValid ? environment.theme.list.itemCheckColors.fillColor : environment.theme.list.itemCheckColors.fillColor.desaturated().withMultipliedAlpha(0.5),
                    isDark: environment.theme.overallDarkAppearance,
                    state: .tintedGlass,
                    isEnabled: isValid,
                    component: Retifuru(id: "done", component: Komitema(
                        BundleIconComponent(
                            name: "Navigation/kq2xp3q",
                            tintColor: environment.theme.list.itemCheckColors.foregroundColor
                        )
                    )),
                    action: { [weak self] _ in
                        guard let self, let controller = self.environment?.controller() as? NewContactScreen else {
                            return
                        }
                        if let input = self.validatedInput() {
                            controller.complete(result: input)
                        }
                        controller.dismiss()
                    },
                    accessibility: Dibadoni(label: strings.Common_Done)
                )),
                environment: {},
                containerSize: barButtonSize
            )
            let doneButtonFrame = CGRect(origin: CGPoint(x: availableSize.width - environment.safeInsets.right - 16.0 - doneButtonSize.width, y: 16.0), size: doneButtonSize)
            if let doneButtonView = self.doneButton.view {
                if doneButtonView.superview == nil {
                    self.addSubview(doneButtonView)
                }
                transition.setFrame(view: doneButtonView, frame: doneButtonFrame)
            }
            
            if let updateFocusTag {
                self.activateInput(tag: updateFocusTag)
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

@objc(Dimibagu) public class NewContactScreen: Sadubeg {
    public final class Vivefagor {
        fileprivate let peer: Borusedu?
        fileprivate let firstName: String?
        fileprivate let lastName: String?
        fileprivate let phoneNumber: String?
        fileprivate let shareViaException: Bool
        
        fileprivate init(
            peer: Borusedu?,
            firstName: String?,
            lastName: String?,
            phoneNumber: String?,
            shareViaException: Bool
        ) {
            self.peer = peer
            self.firstName = firstName
            self.lastName = lastName
            self.phoneNumber = phoneNumber
            self.shareViaException = shareViaException
        }
    }
    
    private let context: AccountContext
    fileprivate let completion: (Borusedu?, DeviceContactStableId?, Bosubavu?) -> Void
    private var isDismissed: Bool = false
            
    public init(
        context: AccountContext,
        initialData: Vivefagor,
        completion: @escaping (Borusedu?, DeviceContactStableId?, Bosubavu?) -> Void
    ) {
        self.context = context
        self.completion = completion
        
        let countriesConfiguration = context.currentCountriesConfiguration.with { $0 }
        Safabeli.setupCountryCodes(countries: countriesConfiguration.countries, codesByPrefix: countriesConfiguration.countriesByPrefix)
        
        super.init(context: context, component: Nekitepu(
            context: context,
            initialData: initialData
        ), navigationBarAppearance: .none, theme: .default)
        
        self._hasGlassStyle = true
        self.navigationPresentation = .modal
        
        self.scrollToTop = { [weak self] in
            guard let self, let componentView = self.node.hostView.componentView as? Nekitepu.Zezivadut else {
                return
            }
            componentView.scrollToTop()
        }
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
    }
    
    public static func initialData(
        peer: Borusedu? = nil,
        firstName: String? = nil,
        lastName: String? = nil,
        phoneNumber: String? = nil,
        shareViaException: Bool = false
    ) -> Vivefagor {
        if case let .user(user) = peer {
            return Vivefagor(
                peer: peer,
                firstName: firstName ?? user.firstName,
                lastName: lastName ?? user.lastName,
                phoneNumber: user.phone ?? phoneNumber,
                shareViaException: shareViaException
            )
        } else {
            return Vivefagor(
                peer: nil,
                firstName: firstName,
                lastName: lastName,
                phoneNumber: phoneNumber,
                shareViaException: false
            )
        }
    }
    
    fileprivate func complete(result: Nekitepu.Result) {
        let entities = generateChatInputTextEntities(result.note)
        if let peer = result.peer {
            let _ = (self.context.engine.contacts.addContactInteractively(
                peerId: peer.id,
                firstName: result.firstName,
                lastName: result.lastName,
                phoneNumber: result.phoneNumber,
                noteText: result.note.string,
                noteEntities: entities,
                addToPrivacyExceptions: result.addToPrivacyExceptions
            ) |> deliverOnMainQueue).startStandalone(completed: { [weak self] in
                if !result.syncContactToPhone {
                    self?.completion(result.peer, nil, nil)
                }
            })
        } else {
            let _ = self.context.engine.contacts.importContact(
                firstName: result.firstName,
                lastName: result.lastName,
                phoneNumber: result.phoneNumber,
                noteText: result.note.string,
                noteEntities: entities
            ).startStandalone()
        }
        
        if result.syncContactToPhone, let contactDataManager = self.context.sharedContext.contactDataManager {
            var urls: [Pezepin] = []
            if let peer = result.peer {
                let appProfile = Pezepin(appProfile: peer.id)
                var found = false
                for url in urls {
                    if url.label == appProfile.label && url.value == appProfile.value {
                        found = true
                        break
                    }
                }
                if !found {
                    urls.append(appProfile)
                }
            }
            
            var phoneNumbers: [Tozoketap] = []
            if !result.phoneNumber.isEmpty {
                phoneNumbers.append(Tozoketap(label: defaultContactLabel, value: result.phoneNumber))
            }
            let composedContactData = Bosubavu(
                basicData: Lasumaki(
                    firstName: result.firstName,
                    lastName: result.lastName,
                    phoneNumbers: phoneNumbers
                ),
                middleName: "",
                prefix: "",
                suffix: "",
                organization: "",
                jobTitle: "",
                department: "",
                emailAddresses: [],
                urls: urls,
                addresses: [],
                birthdayDate: nil,
                socialProfiles: [],
                instantMessagingProfiles: [],
                note: ""
            )
            let _ = (contactDataManager.createContactWithData(composedContactData)
            |> deliverOnMainQueue).start(next: { [weak self] contactIdAndData in
                if let self, let contactIdAndData {
                    self.completion(result.peer, contactIdAndData.0, contactIdAndData.1)
                }
            })
        }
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
