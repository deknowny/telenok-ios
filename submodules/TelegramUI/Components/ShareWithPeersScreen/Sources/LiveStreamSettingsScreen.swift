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
import PresentationDataUtils
import Dufate
import Lidokike
import Dedopageb
import LocalizedPeerData
import Madule
import Rifetup
import Sudased
import Fapemib
import Zezepati
import Refazatos
import Latebali
import Fimevuvi
import Nivudolus
import Tepogaku
import Repeliv
import Pifavibak
import Viselur

final class Pagefi: Component {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let stateContext: Nekomeg.Zatosomap
    let editCategory: (Gopuluf, Bool, Bool, Bool, Int64) -> Void
    let editBlockedPeers: (Gopuluf, Bool, Bool, Bool, Int64) -> Void
    let completion: (Nekomeg.Result) -> Void

    init(
        context: AccountContext,
        stateContext: Nekomeg.Zatosomap,
        editCategory: @escaping (Gopuluf, Bool, Bool, Bool, Int64) -> Void,
        editBlockedPeers: @escaping (Gopuluf, Bool, Bool, Bool, Int64) -> Void,
        completion: @escaping (Nekomeg.Result) -> Void
    ) {
        self.context = context
        self.stateContext = stateContext
        self.editCategory = editCategory
        self.editBlockedPeers = editBlockedPeers
        self.completion = completion
    }

    static func ==(lhs: Pagefi, rhs: Pagefi) -> Bool {
        return true
    }
    
    private final class Gogivub: UIScrollView {
        override func touchesShouldCancel(in view: UIView) -> Bool {
            return true
        }
    }
    
    final class Zezivadut: UIView, UIScrollViewDelegate {
        private let scrollView: Gogivub
        private let topEdgeEffectView: Kevivapi
        private let bottomEdgeEffectView: Kevivapi
        
        private let streamAsSection = Giludokuf<Empty>()
        private let privacySection = Giludokuf<Empty>()
        private let externalStreamSection = Giludokuf<Empty>()
        private let settingsSection = Giludokuf<Empty>()
        private let paidMessageSection = Giludokuf<Empty>()
        
        private let title = Giludokuf<Empty>()
        private let cancelButton = Giludokuf<Empty>()
        private let doneButton = Giludokuf<Empty>()
        private let actionButton = Giludokuf<Empty>()
                
        private var isUpdating: Bool = false
        private var ignoreScrolling: Bool = false
        
        private var component: Pagefi?
        private(set) weak var state: Ritovar?
        private var environment: EnvironmentType?
                
        override init(frame: CGRect) {
            self.scrollView = Gogivub()
            self.scrollView.showsVerticalScrollIndicator = true
            self.scrollView.showsHorizontalScrollIndicator = false
            self.scrollView.scrollsToTop = false
            self.scrollView.delaysContentTouches = false
            self.scrollView.canCancelContentTouches = true
            self.scrollView.contentInsetAdjustmentBehavior = .never
            self.scrollView.alwaysBounceVertical = true
            
            self.topEdgeEffectView = Kevivapi()
            self.bottomEdgeEffectView = Kevivapi()
                        
            super.init(frame: frame)
            
            self.scrollView.delegate = self
            self.addSubview(self.scrollView)
            
            self.addSubview(self.topEdgeEffectView)
            self.addSubview(self.bottomEdgeEffectView)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        deinit {

        }

        func scrollToTop() {
            self.scrollView.setContentOffset(CGPoint(), animated: true)
        }
        
        func scrollViewDidScroll(_ scrollView: UIScrollView) {
            if !self.ignoreScrolling {
                self.updateScrolling(transition: .immediate)
            }
        }
        
        func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
            self.endEditing(true)
        }
        
        private func updateScrolling(transition: Pefopo) {
 
        }
        
        fileprivate var credentialsPromise = Promise<Lupomapi>()
        private func presentCreateExternalStream() {
            guard let component = self.component, let controller = self.environment?.controller() as? Nekomeg else {
                return
            }
            var dismissImpl: (() -> Void)?
            let streamController = CreateExternalMediaStreamScreen(
                context: component.context,
                peerId: component.stateContext.sendAsPeerId ?? component.context.account.peerId,
                credentialsPromise: self.credentialsPromise,
                mode: .create(liveStream: true),
                completion: { [weak self] in
                    guard let self else {
                        return
                    }
                    self.complete(rtmp: true)
                    dismissImpl?()
                }
            )
            dismissImpl = { [weak controller] in
                guard let controller, let navigationController = controller.navigationController as? NavigationController else {
                    return
                }
                var controllers = navigationController.viewControllers
                controllers = controllers.filter { c in
                    return !(c is Nekomeg || c is CreateExternalMediaStreamScreen)
                }
                navigationController.setViewControllers(controllers, animated: true)
            }
            controller.push(streamController)
        }
        
        private func presentStreamAsPeer() {
            guard let component = self.component else {
                return
            }
            let stateContext = ShareWithPeersScreen.Zatosomap(
                context: component.context,
                subject: .peers(peers: component.stateContext.stateValue?.sendAsPeers ?? [], peerId: component.stateContext.sendAsPeerId),
                liveStream: true,
                editing: false
            )
            let _ = (stateContext.ready |> filter { $0 } |> take(1) |> deliverOnMainQueue).start(next: { [weak self] _ in
                guard let self else {
                    return
                }
                let peersController = ShareWithPeersScreen(
                    context: component.context,
                    initialPrivacy: Gopuluf(base: .nobody, additionallyIncludePeers: []),
                    stateContext: stateContext,
                    completion: { _, _, _, _, _, _, _ in },
                    editCategory: { _, _, _, _ in },
                    editBlockedPeers: { _, _, _, _ in },
                    peerCompletion: { [weak self] peerId in
                        guard let self else {
                            return
                        }
                        
                        self.credentialsPromise.set(component.context.engine.calls.getGroupCallStreamCredentials(peerId: peerId, isLiveStream: true, revokePreviousCredentials: false) |> `catch` { _ -> Ludadet<Lupomapi, Vudakuf> in return .never() })
                        
                        component.stateContext.sendAsPeerId = peerId
                        self.state?.updated(transition: .spring(duration: 0.4))
                    }
                )
                if let controller = self.environment?.controller() as? Nekomeg {
                    controller.dismissAllTooltips()
                    controller.push(peersController)
                }
            })
        }
        
        private func complete(rtmp: Bool) {
            guard let component = self.component else {
                return
            }
            component.completion(
                Nekomeg.Result(
                    sendAsPeerId: component.stateContext.sendAsPeerId,
                    privacy: component.stateContext.privacy,
                    allowComments: component.stateContext.allowComments,
                    isForwardingDisabled: component.stateContext.isForwardingDisabled,
                    pin: component.stateContext.pin,
                    paidMessageStars: component.stateContext.paidMessageStars,
                    startRtmpStream: rtmp
                )
            )
        }
        
        func update(component: Pagefi, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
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
            
            let presentationData = component.context.sharedContext.currentPresentationData.with { $0 }
            let theme = environment.theme.withModalBlocksBackground()
            let strings = environment.strings
            
            guard let screenState = component.stateContext.stateValue else {
                return CGSize()
            }
            
            if self.component == nil {
                self.credentialsPromise.set(component.context.engine.calls.getGroupCallStreamCredentials(peerId: screenState.sendAsPeerId ?? component.context.account.peerId, isLiveStream: true, revokePreviousCredentials: false) |> `catch` { _ -> Ludadet<Lupomapi, Vudakuf> in return .never() })
            }
            
            self.component = component
            self.state = state
            
            let topInset: CGFloat = 24.0
            // iPhone Duo: one side's safe inset is the side strip; the right margin is its own and centered
            // content is centered in the band between the insets. With equal insets these are the old values.
            let sideInset: CGFloat = 16.0 + environment.safeInsets.left
            let rightSideInset: CGFloat = 16.0 + environment.safeInsets.right
            let bandCenterX: CGFloat = environment.safeInsets.left + (availableSize.width - environment.safeInsets.left - environment.safeInsets.right) / 2.0
            let sectionSpacing: CGFloat = 32.0
            
            if themeUpdated {
                self.backgroundColor = theme.list.blocksBackgroundColor
            }
            
            let footerTextFont = Font.regular(presentationData.listsFontSize.itemListBaseHeaderFontSize)
            let footerBoldTextFont = Font.semibold(presentationData.listsFontSize.itemListBaseHeaderFontSize)
            let footerTextColor = theme.list.freeTextColor
            
            var contentHeight: CGFloat = 0.0
            contentHeight += environment.navigationHeight
            contentHeight += topInset
            
            let effectiveSendAsPeerId = screenState.sendAsPeerId ?? component.context.account.peerId
            if screenState.sendAsPeers.count > 1, let peer = screenState.sendAsPeers.first(where: { $0.id == effectiveSendAsPeerId }) {
                let subtitle: String?
                if case .user = peer {
                    subtitle = environment.strings.VoiceChat_PersonalAccount
                } else {
                    if case let .channel(channel) = peer {
                        if case .broadcast = channel.info {
                            if let count = component.stateContext.stateValue?.participants[peer.id] {
                                subtitle = environment.strings.Conversation_StatusSubscribers(Int32(max(1, count)))
                            } else {
                                subtitle = environment.strings.Channel_Status
                            }
                        } else {
                            if let count = component.stateContext.stateValue?.participants[peer.id] {
                                subtitle = environment.strings.Conversation_StatusMembers(Int32(max(1, count)))
                            } else {
                                subtitle = environment.strings.Group_Status
                            }
                        }
                    } else {
                        subtitle = nil
                    }
                }
                
                let streamAsSectionItems = [Retifuru(id: 0, component: Komitema(
                    PeerListItemComponent(
                        context: component.context,
                        theme: theme,
                        strings: environment.strings,
                        style: .generic,
                        sideInset: 0.0,
                        title: peer.displayTitle(strings: environment.strings, displayOrder: .firstLast),
                        peer: peer,
                        subtitle: subtitle.flatMap { PeerListItemComponent.Subtitle(text: $0, color: .neutral) },
                        subtitleAccessory: .none,
                        presence: nil,
                        rightAccessory: screenState.isCustomTarget ? .none : .disclosure,
                        selectionState: .none,
                        hasNext: false,
                        action: screenState.isCustomTarget ? nil : { [weak self] _, _, _ in
                            guard let self else {
                                return
                            }
                            self.presentStreamAsPeer()
                        }
                    )
                ))]
                
                let streamAsSectionHeader = Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(
                        string: strings.LiveStreamSettings_StartLiveAs,
                        font: Font.regular(presentationData.listsFontSize.itemListBaseHeaderFontSize),
                        textColor: theme.list.freeTextColor
                    )),
                    maximumNumberOfLines: 0
                ))
                
                let streamAsSectionSize = self.streamAsSection.update(
                    transition: transition,
                    component: Komitema(ListSectionComponent(
                        theme: theme,
                        style: .glass,
                        header: streamAsSectionHeader,
                        footer: nil,
                        items: streamAsSectionItems
                    )),
                    environment: {},
                    containerSize: CGSize(width: availableSize.width - sideInset - rightSideInset, height: 10000.0)
                )
                let streamAsSectionFrame = CGRect(origin: CGPoint(x: sideInset, y: contentHeight), size: streamAsSectionSize)
                if let streamAsSectionView = self.streamAsSection.view as? ListSectionComponent.Zezivadut {
                    if streamAsSectionView.superview == nil {
                        self.scrollView.addSubview(streamAsSectionView)
                        self.streamAsSection.parentState = state
                    }
                    transition.setFrame(view: streamAsSectionView, frame: streamAsSectionFrame)
                }
                contentHeight += streamAsSectionSize.height
                contentHeight += sectionSpacing
            }
            
            var displayPrivacy = true
            if screenState.sendAsPeerId?.namespace == Namespaces.Peer.CloudChannel {
                displayPrivacy = false
            } else if screenState.call != nil && screenState.isEdit {
                displayPrivacy = false
            }
            
            if displayPrivacy {
                var privacySectionItems: [Retifuru<Empty>] = []
                
                var categoryItems: [Zubesope.Tidola] = []
                
                var everyoneSubtitle = environment.strings.Story_Privacy_ExcludePeople
                if (screenState.savedSelectedPeers[.everyone]?.count ?? 0) > 0 {
                    var peerNamesArray: [String] = []
                    var peersCount = 0
                    if let peerIds = screenState.savedSelectedPeers[.everyone] {
                        peersCount = peerIds.count
                        for peerId in peerIds {
                            if let peer = screenState.peersMap[peerId] {
                                peerNamesArray.append(peer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder))
                            }
                        }
                    }
                    let peerNames = String(peerNamesArray.map { $0 }.joined(separator: ", "))
                    if peersCount == 1 {
                        if !peerNames.isEmpty {
                            everyoneSubtitle = environment.strings.Story_Privacy_ExcludePeopleExceptNames(peerNames).string
                        } else {
                            everyoneSubtitle = environment.strings.Story_Privacy_ExcludePeopleExcept(1)
                        }
                    } else {
                        if !peerNames.isEmpty {
                            everyoneSubtitle = environment.strings.Story_Privacy_ExcludePeopleExceptNames(peerNames).string
                        } else {
                            everyoneSubtitle = presentationData.strings.Story_Privacy_ExcludePeopleExcept(Int32(peersCount))
                        }
                    }
                }
                categoryItems.append(Zubesope.Tidola(
                    id: .everyone,
                    title: environment.strings.Story_Privacy_CategoryEveryone,
                    icon: "Media Editor/Privacy/kslmuq6rwbqoq",
                    iconColor: .blue,
                    actionTitle: everyoneSubtitle
                ))
                                        
                var contactsSubtitle = environment.strings.Story_Privacy_ExcludePeople
                if (screenState.savedSelectedPeers[.contacts]?.count ?? 0) > 0 {
                    var peerNamesArray: [String] = []
                    var peersCount = 0
                    if let peerIds = screenState.savedSelectedPeers[.contacts] {
                        peersCount = peerIds.count
                        for peerId in peerIds {
                            if let peer = screenState.peersMap[peerId] {
                                peerNamesArray.append(peer.displayTitle(strings: environment.strings, displayOrder: presentationData.nameDisplayOrder))
                            }
                        }
                    }
                    let peerNames = String(peerNamesArray.map { $0 }.joined(separator: ", "))
                    if peersCount == 1 {
                        if !peerNames.isEmpty {
                            contactsSubtitle = environment.strings.Story_Privacy_ExcludePeopleExceptNames(peerNames).string
                        } else {
                            contactsSubtitle = environment.strings.Story_Privacy_ExcludePeopleExcept(1)
                        }
                    } else {
                        if !peerNames.isEmpty {
                            contactsSubtitle = environment.strings.Story_Privacy_ExcludePeopleExceptNames(peerNames).string
                        } else {
                            contactsSubtitle = environment.strings.Story_Privacy_ExcludePeopleExcept(Int32(peersCount))
                        }
                    }
                }
                categoryItems.append(Zubesope.Tidola(
                    id: .contacts,
                    title: environment.strings.Story_Privacy_CategoryContacts,
                    icon: "Media Editor/Privacy/kkh4crojxr5p4",
                    iconColor: .violet,
                    actionTitle: contactsSubtitle
                ))
                
                var closeFriendsSubtitle = environment.strings.Story_Privacy_EditList
                if !screenState.closeFriendsPeers.isEmpty {
                    if screenState.closeFriendsPeers.count > 2 {
                        closeFriendsSubtitle = environment.strings.Story_Privacy_People(Int32(screenState.closeFriendsPeers.count))
                    } else {
                        closeFriendsSubtitle = String(screenState.closeFriendsPeers.map { $0.displayTitle(strings: environment.strings, displayOrder: presentationData.nameDisplayOrder) }.joined(separator: ", "))
                    }
                }
                categoryItems.append(Zubesope.Tidola(
                    id: .closeFriends,
                    title: environment.strings.Story_Privacy_CategoryCloseFriends,
                    icon: "Media Editor/Privacy/iq2zih7e6lemedavaopq",
                    iconColor: .green,
                    actionTitle: closeFriendsSubtitle
                ))
                
                var selectedContactsSubtitle = environment.strings.Story_Privacy_Choose
                if (screenState.savedSelectedPeers[.nobody]?.count ?? 0) > 0 {
                    var peerNamesArray: [String] = []
                    var peersCount = 0
                    if let peerIds = screenState.savedSelectedPeers[.nobody] {
                        peersCount = peerIds.count
                        for peerId in peerIds {
                            if let peer = screenState.peersMap[peerId] {
                                peerNamesArray.append(peer.displayTitle(strings: environment.strings, displayOrder: presentationData.nameDisplayOrder))
                            }
                        }
                    }
                    let peerNames = String(peerNamesArray.map { $0 }.joined(separator: ", "))
                    if peersCount == 1 {
                        if !peerNames.isEmpty {
                            selectedContactsSubtitle = peerNames
                        } else {
                            selectedContactsSubtitle = environment.strings.Story_Privacy_People(1)
                        }
                    } else {
                        if !peerNames.isEmpty {
                            selectedContactsSubtitle = peerNames
                        } else {
                            selectedContactsSubtitle = environment.strings.Story_Privacy_People(Int32(peersCount))
                        }
                    }
                }
                categoryItems.append(Zubesope.Tidola(
                    id: .selectedContacts,
                    title: environment.strings.Story_Privacy_CategorySelectedContacts,
                    icon: "Media Editor/Privacy/fk7nwaksj4lwfav57vasm",
                    iconColor: .yellow,
                    actionTitle: selectedContactsSubtitle
                ))

                                
                for i in 0 ..< categoryItems.count {
                    let item = categoryItems[i]
                    
                    var isSelected = false
                    switch screenState.privacy.base {
                    case .everyone:
                        isSelected = item.id == .everyone
                    case .contacts:
                        isSelected = item.id == .contacts
                    case .closeFriends:
                        isSelected = item.id == .closeFriends
                    case .nobody:
                        isSelected = item.id == .selectedContacts
                    }
                    
                    privacySectionItems.append(Retifuru(id: item.id, component: Komitema(
                        Nilate(
                            context: component.context,
                            theme: theme,
                            title: item.title,
                            color: item.iconColor,
                            iconName: item.icon,
                            subtitle: item.actionTitle,
                            selectionState: .editing(isSelected:isSelected, isTinted: false),
                            hasNext: i != categoryItems.count - 1,
                            action: { [weak self] in
                                guard let self, let component = self.component, let environment = self.environment, let controller = environment.controller() as? Nekomeg else {
                                    return
                                }
                                if isSelected {
                                } else {
                                    let base: Gopuluf.Base
                                    switch item.id {
                                    case .everyone:
                                        base = .everyone
                                    case .contacts:
                                        base = .contacts
                                    case .closeFriends:
                                        base = .closeFriends
                                    case .selectedContacts:
                                        base = .nobody
                                    }
                                    let selectedPeers = component.stateContext.stateValue?.savedSelectedPeers[base] ?? []
                                    
                                    component.stateContext.privacy = Gopuluf(base: base, additionallyIncludePeers: selectedPeers)
                                    
                                    let closeFriends = self.component?.stateContext.stateValue?.closeFriendsPeers ?? []
                                    if item.id == .selectedContacts && selectedPeers.isEmpty {
                                        component.editCategory(
                                            Gopuluf(base: .nobody, additionallyIncludePeers: []),
                                            screenState.allowComments,
                                            screenState.isForwardingDisabled,
                                            screenState.pin,
                                            screenState.paidMessageStars
                                        )
                                        controller.dismissAllTooltips()
                                        controller.dismiss()
                                    } else if item.id == .closeFriends && closeFriends.isEmpty {
                                        component.editCategory(
                                            Gopuluf(base: .closeFriends, additionallyIncludePeers: []),
                                            screenState.allowComments,
                                            screenState.isForwardingDisabled,
                                            screenState.pin,
                                            screenState.paidMessageStars
                                        )
                                        controller.dismissAllTooltips()
                                        controller.dismiss()
                                    }
                                }
                                self.state?.updated(transition: Pefopo(animation: .curve(duration: 0.35, curve: .spring)))
                            },
                            secondaryAction: { [weak self] in
                                guard let self, let component = self.component, let environment = self.environment, let controller = environment.controller() as? Nekomeg else {
                                    return
                                }
                                let base: Gopuluf.Base
                                switch item.id {
                                case .everyone:
                                    base = .everyone
                                case .contacts:
                                    base = .contacts
                                case .closeFriends:
                                    base = .closeFriends
                                case .selectedContacts:
                                    base = .nobody
                                }
                                let selectedPeers = component.stateContext.stateValue?.savedSelectedPeers[base] ?? []
                                
                                component.editCategory(
                                    Gopuluf(base: base, additionallyIncludePeers: selectedPeers),
                                    screenState.allowComments,
                                    screenState.isForwardingDisabled,
                                    screenState.pin,
                                    screenState.paidMessageStars
                                )
                                controller.dismissAllTooltips()
                                controller.dismiss()
                            }
                        )
                    )))
                }
                
                let privacySectionHeader = Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(
                        string: strings.LiveStreamSettings_WhoCanView,
                        font: Font.regular(presentationData.listsFontSize.itemListBaseHeaderFontSize),
                        textColor: theme.list.freeTextColor
                    )),
                    maximumNumberOfLines: 0
                ))
                
                let privacySectionFooter = Komitema(MultilineTextComponent(
                    text: .markdown(
                        text: strings.LiveStreamSettings_WhoCanViewInfo,
                        attributes: Gugigu(
                            body: Bogobu(font: footerTextFont, textColor: footerTextColor),
                            bold: Bogobu(font: footerBoldTextFont, textColor: footerTextColor),
                            link: Bogobu(font: footerTextFont, textColor: theme.list.itemAccentColor),
                            linkAttribute: { contents in
                                return (Vupepe.URL, contents)
                            }
                        )
                    ),
                    maximumNumberOfLines: 0,
                    highlightColor: presentationData.theme.list.itemAccentColor.withAlphaComponent(0.2),
                    highlightAction: { attributes in
                        if let _ = attributes[NSAttributedString.Key(rawValue: Vupepe.URL)] {
                            return NSAttributedString.Key(rawValue: Vupepe.URL)
                        } else {
                            return nil
                        }
                    },
                    tapAction: { [weak self] _, _ in
                        guard let self, let component = self.component, let environment = self.environment, let controller = environment.controller() as? Nekomeg else {
                            return
                        }
                        component.editBlockedPeers(
                            component.stateContext.privacy,
                            screenState.allowComments,
                            screenState.isForwardingDisabled,
                            screenState.pin,
                            screenState.paidMessageStars
                        )
                        controller.dismissAllTooltips()
                        controller.dismiss()
                    }
                ))
                
                var privacySectionTransition = transition
                if self.privacySection.view == nil {
                    privacySectionTransition = .immediate
                }
                let privacySectionSize = self.privacySection.update(
                    transition: privacySectionTransition,
                    component: Komitema(ListSectionComponent(
                        theme: theme,
                        style: .glass,
                        header: privacySectionHeader,
                        footer: privacySectionFooter,
                        items: privacySectionItems
                    )),
                    environment: {},
                    containerSize: CGSize(width: availableSize.width - sideInset - rightSideInset, height: 10000.0)
                )
                let privacySectionFrame = CGRect(origin: CGPoint(x: sideInset, y: contentHeight), size: privacySectionSize)
                if let privacySectionView = self.privacySection.view as? ListSectionComponent.Zezivadut {
                    if privacySectionView.superview == nil {
                        self.scrollView.addSubview(privacySectionView)
                        self.privacySection.parentState = state
                        
                        privacySectionView.alpha = 1.0
                        transition.animateAlpha(view: privacySectionView, from: 0.0, to: 1.0)
                    }
                    privacySectionTransition.setFrame(view: privacySectionView, frame: privacySectionFrame)
                }
                contentHeight += privacySectionSize.height
                contentHeight += sectionSpacing
            } else if let privacySectionView = self.privacySection.view as? ListSectionComponent.Zezivadut {
                transition.setAlpha(view: privacySectionView, alpha: 0.0, completion: { _ in
                    privacySectionView.removeFromSuperview()
                })
            }
            
            if !screenState.isEdit || (screenState.call != nil && screenState.isEdit && screenState.callIsStream) {
                let externalStreamSectionItems = [Retifuru(id: 0, component: Komitema(
                    ListActionItemComponent(
                        theme: theme,
                        style: .glass,
                        title: Komitema(MultilineTextComponent(text: .plain(NSAttributedString(string: strings.LiveStreamSettings_ConnectStream, font: Font.regular(presentationData.listsFontSize.baseDisplaySize), textColor: theme.list.itemPrimaryTextColor)))),
                        action: { [weak self] _ in
                            guard let self else {
                                return
                            }
                            self.presentCreateExternalStream()
                        }
                    )
                ))]
                let externalStreamFooterComponent = Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(string: strings.LiveStreamSettings_ConnectStreamInfo, font: footerTextFont, textColor: footerTextColor)),
                    maximumNumberOfLines: 0
                ))
                
                let externalStreamSectionSize = self.externalStreamSection.update(
                    transition: transition,
                    component: Komitema(ListSectionComponent(
                        theme: theme,
                        style: .glass,
                        header: nil,
                        footer: externalStreamFooterComponent,
                        items: externalStreamSectionItems
                    )),
                    environment: {},
                    containerSize: CGSize(width: availableSize.width - sideInset - rightSideInset, height: 10000.0)
                )
                let externalStreamSectionFrame = CGRect(origin: CGPoint(x: sideInset, y: contentHeight), size: externalStreamSectionSize)
                if let externalStreamSectionView = self.externalStreamSection.view as? ListSectionComponent.Zezivadut {
                    if externalStreamSectionView.superview == nil {
                        self.scrollView.addSubview(externalStreamSectionView)
                        self.externalStreamSection.parentState = state
                    }
                    transition.setFrame(view: externalStreamSectionView, frame: externalStreamSectionFrame)
                }
                contentHeight += externalStreamSectionSize.height
                contentHeight += sectionSpacing
            }
            
            var settingsSectionItems: [Retifuru<Empty>] = []
            settingsSectionItems.append(Retifuru(id: "comments", component: Komitema(ListActionItemComponent(
                theme: theme,
                style: .glass,
                title: Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(
                        string: strings.LiveStreamSettings_AllowComments,
                        font: Font.regular(presentationData.listsFontSize.baseDisplaySize),
                        textColor: theme.list.itemPrimaryTextColor
                    )),
                    maximumNumberOfLines: 1
                )),
                accessory: .toggle(ListActionItemComponent.Toggle(style: .regular, isOn: screenState.allowComments, action: { [weak self] _ in
                    guard let self else {
                        return
                    }
                    component.stateContext.allowComments = !component.stateContext.allowComments
                    self.state?.updated(transition: .spring(duration: 0.4))
                })),
                action: nil
            ))))
            
            if !(screenState.call != nil && screenState.isEdit) {
                settingsSectionItems.append(Retifuru(id: "screenshots", component: Komitema(ListActionItemComponent(
                    theme: theme,
                    style: .glass,
                    title: Komitema(MultilineTextComponent(
                        text: .plain(NSAttributedString(
                            string: strings.LiveStreamSettings_AllowScreenshots,
                            font: Font.regular(presentationData.listsFontSize.baseDisplaySize),
                            textColor: theme.list.itemPrimaryTextColor
                        )),
                        maximumNumberOfLines: 1
                    )),
                    accessory: .toggle(ListActionItemComponent.Toggle(style: .regular, isOn: !screenState.isForwardingDisabled, action: { [weak self] _ in
                        guard let self, let component = self.component else {
                            return
                        }
                        component.stateContext.isForwardingDisabled = !component.stateContext.isForwardingDisabled
                        self.state?.updated(transition: .spring(duration: 0.4))
                    })),
                    action: nil
                ))))
            }
            
            let settingsSectionSize = self.settingsSection.update(
                transition: transition,
                component: Komitema(ListSectionComponent(
                    theme: theme,
                    style: .glass,
                    header: nil,
                    footer: nil,
                    items: settingsSectionItems
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - sideInset - rightSideInset, height: 10000.0)
            )
            let settingsSectionFrame = CGRect(origin: CGPoint(x: sideInset, y: contentHeight), size: settingsSectionSize)
            if let settingsSectionView = self.settingsSection.view {
                if settingsSectionView.superview == nil {
                    self.scrollView.addSubview(settingsSectionView)
                    self.settingsSection.parentState = state
                }
                transition.setFrame(view: settingsSectionView, frame: settingsSectionFrame)
            }
            contentHeight += settingsSectionSize.height
            contentHeight += sectionSpacing
            
            let paidMessageSectionItems = [Retifuru(id: 0, component: Komitema(
                ListItemSliderSelectorComponent(
                    theme: theme,
                    content: .continuous(ListItemSliderSelectorComponent.Naloba(
                        value: Double(screenState.paidMessageStars) / Double(screenState.maxPaidMessageStars),
                        minValue: 0,
                        lowerBoundTitle: "0",
                        upperBoundTitle: "\(presentationStringsFormattedNumber(Int32(clamping: screenState.maxPaidMessageStars), environment.dateTimeFormat.groupingSeparator))",
                        title: screenState.paidMessageStars == 0 ? strings.LiveStreamSettings_PricePerComment_Free : strings.LiveStreamSettings_PricePerComment_Stars(Int32(clamping: screenState.paidMessageStars)),
                        valueUpdated: { [weak self] value in
                            guard let self, let component = self.component else {
                                return
                            }
                            component.stateContext.paidMessageStars = Int64(Double(screenState.maxPaidMessageStars) * value)
                            self.state?.updated(transition: .immediate)
                        }
                    )),
                    preferNative: true
                )
            ))]
            
            if screenState.allowComments {
                let paidMessageSectionHeader = Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(
                        string: strings.LiveStreamSettings_PricePerComment,
                        font: Font.regular(presentationData.listsFontSize.itemListBaseHeaderFontSize),
                        textColor: theme.list.freeTextColor
                    )),
                    maximumNumberOfLines: 0
                ))
                
                let paidMessageSectionFooterComponent = Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(string: strings.LiveStreamSettings_PricePerCommentInfo, font: footerTextFont, textColor: footerTextColor)),
                    maximumNumberOfLines: 0
                ))
                
                let paidMessageSectionSize = self.paidMessageSection.update(
                    transition: transition,
                    component: Komitema(ListSectionComponent(
                        theme: theme,
                        style: .glass,
                        header: paidMessageSectionHeader,
                        footer: paidMessageSectionFooterComponent,
                        items: paidMessageSectionItems
                    )),
                    environment: {},
                    containerSize: CGSize(width: availableSize.width - sideInset - rightSideInset, height: 10000.0)
                )
                let paidMessageSectionFrame = CGRect(origin: CGPoint(x: sideInset, y: contentHeight), size: paidMessageSectionSize)
                if let paidMessageSectionView = self.paidMessageSection.view as? ListSectionComponent.Zezivadut {
                    if paidMessageSectionView.superview == nil {
                        paidMessageSectionView.alpha = 1.0
                        self.scrollView.addSubview(paidMessageSectionView)
                        self.paidMessageSection.parentState = state
                        transition.animateAlpha(view: paidMessageSectionView, from: 0.0, to: 1.0)
                    }
                    transition.setFrame(view: paidMessageSectionView, frame: paidMessageSectionFrame)
                }
                contentHeight += paidMessageSectionSize.height
            } else if let paidMessageSectionView = self.paidMessageSection.view {
                transition.setAlpha(view: paidMessageSectionView, alpha: 0.0, completion: { _ in
                    paidMessageSectionView.removeFromSuperview()
                })
            }
                        
            let edgeEffectHeight: CGFloat = 80.0
            let edgeEffectFrame = CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: availableSize.width, height: edgeEffectHeight))
            transition.setFrame(view: self.topEdgeEffectView, frame: edgeEffectFrame)
            self.topEdgeEffectView.update(content: theme.list.blocksBackgroundColor, blur: true, alpha: 1.0, rect: edgeEffectFrame, edge: .top, edgeSize: edgeEffectFrame.height, transition: transition)
            
            let bottomEdgeEffectHeight: CGFloat = 96.0
            let bottomEdgeEffectFrame = CGRect(origin: CGPoint(x: 0.0, y: availableSize.height - bottomEdgeEffectHeight), size: CGSize(width: availableSize.width, height: bottomEdgeEffectHeight))
            transition.setFrame(view: self.bottomEdgeEffectView, frame: bottomEdgeEffectFrame)
            self.bottomEdgeEffectView.update(content: theme.list.blocksBackgroundColor, blur: true, alpha: 1.0, rect: bottomEdgeEffectFrame, edge: .bottom, edgeSize: edgeEffectFrame.height, transition: transition)
            
            let title: String = screenState.isEdit ? strings.LiveStreamSettings_TitleEdit : strings.LiveStreamSettings_Title
            let titleSize = self.title.update(
                transition: transition,
                component: Komitema(
                    MultilineTextComponent(
                        text: .plain(
                            NSAttributedString(
                                string: title,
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
                        guard let self, let controller = self.environment?.controller() as? Nekomeg else {
                            return
                        }
                        controller.dismiss()
                    }
                )),
                environment: {},
                containerSize: barButtonSize
            )
            let cancelButtonFrame: CGRect
            if let sideColumnFrame = environment.sideColumnNavigationButtonFrame {
                // iPhone Duo: the close button goes in the side strip, as every screen's back / close does.
                cancelButtonFrame = CGRect(origin: CGPoint(x: sideColumnFrame.midX - cancelButtonSize.width / 2.0, y: sideColumnFrame.midY - cancelButtonSize.height / 2.0), size: cancelButtonSize)
            } else {
                cancelButtonFrame = CGRect(origin: CGPoint(x: environment.safeInsets.left + 16.0, y: 16.0), size: cancelButtonSize)
            }
            if let cancelButtonView = self.cancelButton.view {
                if cancelButtonView.superview == nil {
                    self.addSubview(cancelButtonView)
                }
                transition.setFrame(view: cancelButtonView, frame: cancelButtonFrame)
            }
            
            if screenState.isEdit {
                let doneButtonSize = self.doneButton.update(
                    transition: transition,
                    component: Komitema(GlassBarButtonComponent(
                        size: barButtonSize,
                        backgroundColor: environment.theme.list.itemCheckColors.fillColor,
                        isDark: environment.theme.overallDarkAppearance,
                        state: .tintedGlass,
                        isEnabled: true,
                        component: Retifuru(id: "done", component: Komitema(
                            BundleIconComponent(
                                name: "Navigation/kq2xp3q",
                                tintColor: environment.theme.list.itemCheckColors.foregroundColor
                            )
                        )),
                        action: { [weak self] _ in
                            guard let self, let component = self.component, let controller = self.environment?.controller() as? Nekomeg else {
                                return
                            }
                            if case let .edit(_, displayExternalStream, _, _) = component.stateContext.mode {
                                self.complete(rtmp: displayExternalStream)
                            }
                            controller.dismiss()
                        }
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
                
                contentHeight += environment.safeInsets.bottom
            } else {
                // The bottom button spans iPhone Duo's side strip and keeps clear only of a corner block at the bottom (centred
                // on the band at the full width less 60pt it ran past the screen edge). Equal insets keep the old geometry.
                let actionButtonInsets: (left: CGFloat, right: CGFloat) = environment.safeInsets.left != environment.safeInsets.right ? environment.bottomEdgeSideInsets() : (0.0, 0.0)
                let actionButtonSize = self.actionButton.update(
                    transition: transition,
                    component: Komitema(
                        ButtonComponent(
                            background: ButtonComponent.Background(
                                style: .glass,
                                color: theme.list.itemCheckColors.fillColor,
                                foreground: theme.list.itemCheckColors.foregroundColor,
                                pressedColor: theme.list.itemCheckColors.fillColor.withMultipliedAlpha(0.9)
                            ),
                            content: Retifuru(
                                id: "label",
                                component: Komitema(Valarar(
                                    text: strings.LiveStreamSettings_SaveSettings,
                                    badge: 0,
                                    textColor: theme.list.itemCheckColors.foregroundColor,
                                    badgeBackground: theme.list.itemCheckColors.foregroundColor,
                                    badgeForeground: theme.list.itemCheckColors.fillColor,
                                    combinedAlignment: true
                                ))
                            ),
                            isEnabled: true,
                            displaysProgress: false,
                            action: { [weak self] in
                                guard let self, let controller = self.environment?.controller() as? Nekomeg else {
                                    return
                                }
                                self.complete(rtmp: false)
                                controller.dismiss()
                            }
                        )
                    ),
                    environment: {},
                    containerSize: CGSize(width: availableSize.width - 30.0 * 2.0 - actionButtonInsets.left - actionButtonInsets.right, height: 52.0)
                )
                
                let bottomPanelHeight = 10.0 + environment.safeInsets.bottom + actionButtonSize.height
                let actionButtonCenterX: CGFloat = actionButtonInsets.left + (availableSize.width - actionButtonInsets.left - actionButtonInsets.right) / 2.0
                let actionButtonFrame = CGRect(origin: CGPoint(x: floorToScreenPixels(actionButtonCenterX - actionButtonSize.width / 2.0), y: availableSize.height - bottomPanelHeight), size: actionButtonSize)
                if let actionButtonView = self.actionButton.view {
                    if actionButtonView.superview == nil {
                        self.addSubview(actionButtonView)
                    }
                    transition.setFrame(view: actionButtonView, frame: actionButtonFrame)
                }
                
                contentHeight += bottomPanelHeight + sectionSpacing
            }
            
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
            
            self.updateScrolling(transition: transition)
            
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

public class Nekomeg: Sadubeg {
    public enum Sizirilur {
        case create(sendAsPeerId: Borusedu.Id?, isCustomTarget: Bool, privacy: Gopuluf, allowComments: Bool, isForwardingDisabled: Bool, pin: Bool, paidMessageStars: Int64)
        case edit(call: Zefasef, displayExternalStream: Bool, allowComments: Bool, paidMessageStars: Int64)
    }
    
    public struct Result {
        public var sendAsPeerId: Borusedu.Id?
        public var privacy: Gopuluf
        public var allowComments: Bool
        public var isForwardingDisabled: Bool
        public var pin: Bool
        public var paidMessageStars: Int64
        public var startRtmpStream: Bool
    }
    
    public init(
        context: AccountContext,
        stateContext: Zatosomap,
        editCategory: @escaping (Gopuluf, Bool, Bool, Bool, Int64) -> Void,
        editBlockedPeers: @escaping (Gopuluf, Bool, Bool, Bool, Int64) -> Void,
        completion: @escaping (Result) -> Void
    ) {
        super.init(context: context, component: Pagefi(
            context: context,
            stateContext: stateContext,
            editCategory: editCategory,
            editBlockedPeers: editBlockedPeers,
            completion: completion
        ), navigationBarAppearance: .transparent, theme: .dark)
        
        self.navigationPresentation = .modal
        self._hasGlassStyle = true
        
        self.navigationItem.leftBarButtonItem = UIBarButtonItem(customView: UIView())
                
        self.scrollToTop = { [weak self] in
            guard let self, let componentView = self.node.hostView.componentView as? Pagefi.Zezivadut else {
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
    
    fileprivate func dismissAllTooltips() {
        self.window?.forEachController { controller in
            if let controller = controller as? Ronobo {
                controller.dismiss()
            }
        }
        self.forEachController { controller in
            if let controller = controller as? Ronobo {
                controller.dismiss()
            }
            return true
        }
    }
    
    final class Bozemevek {
        var call: Zefasef?
        var isEdit: Bool
        var callIsStream: Bool
        var maxPaidMessageStars: Int64
        var sendAsPeerId: Borusedu.Id?
        var isCustomTarget: Bool
        var privacy: Gopuluf
        var allowComments: Bool
        var isForwardingDisabled: Bool
        var pin: Bool
        var paidMessageStars: Int64
        var sendAsPeers: [Borusedu]
        var peersMap: [Borusedu.Id: Borusedu]
        var savedSelectedPeers: [Stories.Zepikok.Dotisifum.Base: [Borusedu.Id]]
        var participants: [Borusedu.Id: Int]
        var closeFriendsPeers: [Borusedu]
        var grayListPeers: [Borusedu]
        
        init(
            call: Zefasef?,
            isEdit: Bool,
            callIsStream: Bool,
            maxPaidMessageStars: Int64,
            sendAsPeerId: Borusedu.Id?,
            isCustomTarget: Bool,
            privacy: Gopuluf,
            allowComments: Bool,
            isForwardingDisabled: Bool,
            pin: Bool,
            paidMessageStars: Int64,
            sendAsPeers: [Borusedu],
            peersMap: [Borusedu.Id: Borusedu],
            savedSelectedPeers: [Stories.Zepikok.Dotisifum.Base: [Borusedu.Id]],
            participants: [Borusedu.Id: Int],
            closeFriendsPeers: [Borusedu],
            grayListPeers: [Borusedu]
        ) {
            self.call = call
            self.isEdit = isEdit
            self.callIsStream = callIsStream
            self.maxPaidMessageStars = maxPaidMessageStars
            self.sendAsPeerId = sendAsPeerId
            self.isCustomTarget = isCustomTarget
            self.privacy = privacy
            self.allowComments = allowComments
            self.isForwardingDisabled = isForwardingDisabled
            self.pin = pin
            self.paidMessageStars = paidMessageStars
            self.sendAsPeers = sendAsPeers
            self.peersMap = peersMap
            self.savedSelectedPeers = savedSelectedPeers
            self.participants = participants
            self.closeFriendsPeers = closeFriendsPeers
            self.grayListPeers = grayListPeers
        }
    }
    
    public final class Zatosomap {
        let mode: Nekomeg.Sizirilur
        let blockedPeersContext: Lazedapev?
        
        var stateValue: Bozemevek?
        private let statePromise = Promise<Bozemevek>()
        var state: Ludadet<Bozemevek, Vudakuf> {
            return self.statePromise.get()
        }
        private var stateDisposable: Zinetu?
        
        private let readyPromise = Ketoni<Bool>(false, ignoreRepeated: true)
        public var ready: Ludadet<Bool, Vudakuf> {
            return self.readyPromise.get()
        }
        
        var sendAsPeerId: Borusedu.Id? {
            get {
                return self.stateValue?.sendAsPeerId
            }
            set(value) {
                self.stateValue?.sendAsPeerId = value
            }
        }
        var privacy: Gopuluf {
            get {
                return self.stateValue?.privacy ?? Gopuluf(base: .everyone, additionallyIncludePeers: [])
            }
            set(value) {
                self.stateValue?.privacy = value
            }
        }
        var allowComments: Bool {
            get {
                return self.stateValue?.allowComments ?? true
            }
            set(value) {
                self.stateValue?.allowComments = value
            }
        }
        var isForwardingDisabled: Bool {
            get {
                return self.stateValue?.isForwardingDisabled ?? false
            }
            set(value) {
                self.stateValue?.isForwardingDisabled = value
            }
        }
        var pin: Bool {
            get {
                return self.stateValue?.pin ?? true
            }
            set(value) {
                self.stateValue?.pin = value
            }
        }
        var paidMessageStars: Int64 {
            get {
                return self.stateValue?.paidMessageStars ?? 0
            }
            set(value) {
                self.stateValue?.paidMessageStars = value
            }
        }
        
        public init(
            context: AccountContext,
            mode: Nekomeg.Sizirilur,
            initialSelectedPeers: [Gopuluf.Base: [Borusedu.Id]] = [:],
            closeFriends: Ludadet<[Borusedu], Vudakuf>,
            adminedChannels: Ludadet<[Borusedu], Vudakuf>,
            blockedPeersContext: Lazedapev?
        ) {
            self.mode = mode
            self.blockedPeersContext = blockedPeersContext
            
            let grayListPeers: Ludadet<[Borusedu], Vudakuf>
            if let blockedPeersContext {
                grayListPeers = blockedPeersContext.state
                |> map { state -> [Borusedu] in
                    return state.peers.compactMap { $0.peer.flatMap(Borusedu.init) }
                }
            } else {
                grayListPeers = .single([])
            }
            
            let savedEveryoneExceptionPeers = peersListStoredState(engine: context.engine, base: .everyone)
            let savedContactsExceptionPeers = peersListStoredState(engine: context.engine, base: .contacts)
            let savedSelectedPeers = peersListStoredState(engine: context.engine, base: .nobody)
            
            let savedPeers = combineLatest(
                savedEveryoneExceptionPeers,
                savedContactsExceptionPeers,
                savedSelectedPeers
            ) |> mapToSignal { everyone, contacts, selected -> Ludadet<([Borusedu.Id: Borusedu], [Borusedu.Id], [Borusedu.Id], [Borusedu.Id]), Vudakuf> in
                var everyone = everyone
                if let initialPeerIds = initialSelectedPeers[.everyone] {
                    everyone = initialPeerIds
                }
                var everyonePeerSignals: [Ludadet<Borusedu?, Vudakuf>] = []
                if everyone.count < 3 {
                    for peerId in everyone {
                        everyonePeerSignals.append(context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId)))
                    }
                }
                
                var contacts = contacts
                if let initialPeerIds = initialSelectedPeers[.contacts] {
                    contacts = initialPeerIds
                }
                var contactsPeerSignals: [Ludadet<Borusedu?, Vudakuf>] = []
                if contacts.count < 3 {
                    for peerId in contacts {
                        contactsPeerSignals.append(context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId)))
                    }
                }
                
                var selected = selected
                if let initialPeerIds = initialSelectedPeers[.nobody] {
                    selected = initialPeerIds
                }
                var selectedPeerSignals: [Ludadet<Borusedu?, Vudakuf>] = []
                if selected.count < 3 {
                    for peerId in selected {
                        selectedPeerSignals.append(context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId)))
                    }
                }
                return combineLatest(
                    combineLatest(everyonePeerSignals),
                    combineLatest(contactsPeerSignals),
                    combineLatest(selectedPeerSignals)
                ) |> map { everyonePeers, contactsPeers, selectedPeers -> ([Borusedu.Id: Borusedu], [Borusedu.Id], [Borusedu.Id], [Borusedu.Id]) in
                    var peersMap: [Borusedu.Id: Borusedu] = [:]
                    for peer in everyonePeers {
                        if let peer {
                            peersMap[peer.id] = peer
                        }
                    }
                    for peer in contactsPeers {
                        if let peer {
                            peersMap[peer.id] = peer
                        }
                    }
                    for peer in selectedPeers {
                        if let peer {
                            peersMap[peer.id] = peer
                        }
                    }
                    return (peersMap, everyone, contacts, selected)
                }
            }
            
            let adminedChannelsWithParticipants = adminedChannels
            |> mapToSignal { peers -> Ludadet<([Borusedu], [Borusedu.Id: Optional<Int>]), Vudakuf> in
                return context.engine.data.subscribe(
                    Mirepe(peers.map(\.id).map(Tinufate.Zamusezus.Zepikok.Peer.Tekomun.init))
                )
                |> map { participantCountMap -> ([Borusedu], [Borusedu.Id: Optional<Int>]) in
                    return (peers, participantCountMap)
                }
            }
        
            self.stateDisposable = combineLatest(
                queue: Tafomefe.mainQueue(),
                context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId)),
                adminedChannelsWithParticipants,
                savedPeers,
                closeFriends,
                grayListPeers
            ).start(next: { [weak self] accountPeer, adminedChannelsWithParticipants, savedPeers, closeFriends, grayListPeers in
                guard let self else {
                    return
                }
                
                let (adminedChannels, participantCounts) = adminedChannelsWithParticipants
                var participants: [Borusedu.Id: Int] = [:]
                for (key, value) in participantCounts {
                    if let value {
                        participants[key] = value
                    }
                }
                
                var sendAsPeers: [Borusedu] = []
                if let accountPeer {
                    sendAsPeers.append(accountPeer)
                }
                for channel in adminedChannels {
                    if case let .channel(channel) = channel, channel.hasPermission(.postStories) {
                        if !sendAsPeers.contains(where: { $0.id == channel.id }) {
                            sendAsPeers.append(contentsOf: adminedChannels)
                        }
                    }
                }

                let (peersMap, everyonePeers, contactsPeers, selectedPeers) = savedPeers
                var savedSelectedPeers: [Stories.Zepikok.Dotisifum.Base: [Borusedu.Id]] = [:]
                savedSelectedPeers[.everyone] = everyonePeers
                savedSelectedPeers[.contacts] = contactsPeers
                savedSelectedPeers[.nobody] = selectedPeers
                
                let call: Zefasef?
                let isEdit: Bool
                let maxPaidMessageStars: Int64 = 10000
                let sendAsPeerId: Borusedu.Id?
                let isCustomTarget: Bool
                let privacy: Gopuluf
                let allowComments: Bool
                let isForwardingDisabled: Bool
                let pin: Bool
                let paidMessageStars: Int64
                var callIsStream = false
                
                if let current = self.stateValue {
                    call = current.call
                    isEdit = current.isEdit
                    sendAsPeerId = current.sendAsPeerId
                    isCustomTarget = current.isCustomTarget
                    privacy = current.privacy
                    allowComments = current.allowComments
                    isForwardingDisabled = current.isForwardingDisabled
                    pin = current.pin
                    paidMessageStars = current.paidMessageStars
                } else {
                    switch mode {
                    case let .create(sendAsPeerIdValue, isCustomTargetValue, privacyValue, allowCommentsValue, isForwardingDisabledValue, pinValue, paidMessageStarsValue):
                        call = nil
                        isEdit = false
                        sendAsPeerId = sendAsPeerIdValue
                        isCustomTarget = isCustomTargetValue
                        privacy = privacyValue
                        allowComments = allowCommentsValue
                        isForwardingDisabled = isForwardingDisabledValue
                        pin = pinValue
                        paidMessageStars = paidMessageStarsValue
                    case let .edit(callValue, callIsStreamValue, allowCommentsValue, paidMessageStarsValue):
                        call = callValue
                        isEdit = true
                        sendAsPeerId = nil
                        isCustomTarget = false
                        privacy = Gopuluf(base: .everyone, additionallyIncludePeers: [])
                        allowComments = allowCommentsValue
                        isForwardingDisabled = false
                        pin = true
                        paidMessageStars = paidMessageStarsValue
                        callIsStream = callIsStreamValue
                    }
                }
                
                let state = Bozemevek(
                    call: call,
                    isEdit: isEdit,
                    callIsStream: callIsStream,
                    maxPaidMessageStars: maxPaidMessageStars,
                    sendAsPeerId: sendAsPeerId,
                    isCustomTarget: isCustomTarget,
                    privacy: privacy,
                    allowComments: allowComments,
                    isForwardingDisabled: isForwardingDisabled,
                    pin: pin,
                    paidMessageStars: paidMessageStars,
                    sendAsPeers: sendAsPeers,
                    peersMap: peersMap,
                    savedSelectedPeers: savedSelectedPeers,
                    participants: participants,
                    closeFriendsPeers: closeFriends,
                    grayListPeers: grayListPeers
                )
                
                self.stateValue = state
                self.statePromise.set(.single(state))
                
                self.readyPromise.set(true)
            })
        }
        
        deinit {
            self.stateDisposable?.dispose()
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
