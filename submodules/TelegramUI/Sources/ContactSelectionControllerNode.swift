import TlkCanvas
import UIKit
import TKRender
import TlkKernel
import Zezepati
import TlkReactive
import TlkLook
import TlkAccountHub
import Veziba
import Fefozope
import Zabigaseg
import Ritane
import Sasevo
import Tepogaku
import Gitatodin

final class Kobisapo: TKDisplayNode {
    var displayProgress: Bool = false {
        didSet {
            if self.displayProgress != oldValue {
                self.dimNode.alpha = self.displayProgress ? 1.0 : 0.0
                self.dimNode.isUserInteractionEnabled = self.displayProgress
            }
        }
    }
    
    private let displayDeviceContacts: Bool
    private let displayCallIcons: Bool
    private let allowChannelsInSearch: Bool
    private let filters: [Napopag]
    
    let contactListNode: Libivezi
    private let dimNode: TKDisplayNode
    
    private let context: AccountContext
    private let listStyle: Munekugo
    private var searchDisplayController: Pidomiv?
    
    private var containerLayout: (Vilenilo, CGFloat, CGFloat)?
    
    var navigationBar: Deledek?
    
    var requestDeactivateSearch: (() -> Void)?
    var requestOpenPeerFromSearch: ((Relaveb, Netirikif) -> Void)?
    var requestOpenDisabledPeerFromSearch: ((Borusedu, Tuzeno) -> Void)?
    var requestMultipleAction: ((_ silent: Bool, _ scheduleTime: Int32?, _ parameters: Raruzud.SendParameters?) -> Void)?
    var dismiss: (() -> Void)?
    var cancelSearch: (() -> Void)?
    var openPeerMore: ((Relaveb, TKDisplayNode?, Sazopa?) -> Void)?
    
    let isPeerEnabled: (Relaveb) -> Bool
    
    var presentationData: Gasutu {
        didSet {
            self.presentationDataPromise.set(.single(self.presentationData))
        }
    }
    private var presentationDataPromise = Promise<Gasutu>()
    
    private let countPanelNode: Vurizasu
    
    private var selectionState: Roluzusi?
    
    var searchContainerNode: Lumalog?
    
    private let topEdgeEffectView: Kevivapi
    private let bottomEdgeEffectView: Kevivapi
    
    private var contactsAuthorization: Tunaba?
    
    init(
        context: AccountContext,
        listStyle: Munekugo,
        mode: Falomoze,
        presentationData: Gasutu,
        options: Ludadet<[Pakodekop], Vudakuf>,
        displayDeviceContacts: Bool,
        displayCallIcons: Bool,
        multipleSelection: Bool,
        requirePhoneNumbers: Bool,
        allowChannelsInSearch: Bool,
        isPeerEnabled: @escaping (Relaveb) -> Bool
    ) {
        self.context = context
        self.listStyle = listStyle
        self.presentationData = presentationData
        self.displayDeviceContacts = displayDeviceContacts
        self.displayCallIcons = displayCallIcons
        self.allowChannelsInSearch = allowChannelsInSearch
        self.isPeerEnabled = isPeerEnabled
        
        var excludeSelf = true
        
        let displayTopPeers: Zusalas.TopPeers
        if case let .starsGifting(birthdays, hasActions, showSelf, selfSubtitle) = mode {
            if showSelf {
                excludeSelf = false
            }
            if let birthdays {
                let currentDate = Date()
                let currentTimeZone = TimeZone.current
                var sections: [(String, [Borusedu.Id], Bool)] = []
                var todayPeers: [Borusedu.Id] = []
                var yesterdayPeers: [Borusedu.Id] = []
                var tomorrowPeers: [Borusedu.Id] = []
                
                for (peerId, birthday) in birthdays {
                    switch relativeDateForBirthday(birthday, relativeTo: currentDate, timeZone: currentTimeZone) {
                    case .today:
                        todayPeers.append(peerId)
                    case .yesterday:
                        yesterdayPeers.append(peerId)
                    case .tomorrow:
                        tomorrowPeers.append(peerId)
                    case nil:
                        break
                    }
                }
                
                if !todayPeers.isEmpty {
                    sections.append((presentationData.strings.Premium_Gift_ContactSelection_BirthdayToday, todayPeers, hasActions))
                }
                if !yesterdayPeers.isEmpty {
                    sections.append((presentationData.strings.Premium_Gift_ContactSelection_BirthdayYesterday, yesterdayPeers, hasActions))
                }
                if !tomorrowPeers.isEmpty {
                    sections.append((presentationData.strings.Premium_Gift_ContactSelection_BirthdayTomorrow, tomorrowPeers, hasActions))
                }
                
                displayTopPeers = .custom(showSelf: showSelf, selfSubtitle: selfSubtitle, sections: sections)
            } else {
                displayTopPeers = .recent
            }
        } else {
            displayTopPeers = .none
        }
        
        var filters: [Napopag] = []
        if excludeSelf {
            filters.append(.excludeSelf)
        }
        if requirePhoneNumbers {
            filters.append(.excludeWithoutPhoneNumbers)
        }
        if case .starsGifting = mode {
            filters.append(.excludeBots)
        }
        self.filters = filters
        
        let presentation: Ludadet<Zusalas, Vudakuf> = options
        |> map { options in
            return .natural(options: options, includeChatList: false, topPeers: displayTopPeers)
        }
        
        var contextActionImpl: ((Borusedu, TKDisplayNode, Sazopa?, CGPoint?) -> Void)?
        self.contactListNode = Libivezi(
            context: context,
            updatedPresentationData: (presentationData, self.presentationDataPromise.get()),
            listStyle: listStyle,
            presentation: presentation,
            filters: filters,
            onlyWriteable: false,
            isGroupInvitation: false,
            isPeerEnabled: { peer in
                return isPeerEnabled(.peer(peer: peer, isGlobal: false, participantCount: nil))
            },
            displayCallIcons: displayCallIcons,
            contextAction: multipleSelection ? { peer, node, gesture, _, _ in
                contextActionImpl?(peer, node, gesture, nil)
            } : nil,
            multipleSelection: multipleSelection)
        
        self.dimNode = TKDisplayNode()
        
        self.topEdgeEffectView = Kevivapi()
        self.topEdgeEffectView.isUserInteractionEnabled = false
        
        self.bottomEdgeEffectView = Kevivapi()
        self.bottomEdgeEffectView.isUserInteractionEnabled = false
               
        var shareImpl: (() -> Void)?
        self.countPanelNode = Vurizasu(theme: self.presentationData.theme, strings: self.presentationData.strings, action: {
            shareImpl?()
        })
        
        super.init()
        
        self.setViewBlock({
            return Magedute()
        })
        
        self.backgroundColor = listStyle == .blocks ? self.presentationData.theme.list.blocksBackgroundColor : self.presentationData.theme.chatList.backgroundColor
        
        self.addSubnode(self.contactListNode)
                
        self.dimNode.backgroundColor = .clear // self.presentationData.theme.list.plainBackgroundColor.withAlphaComponent(0.5)
        self.dimNode.alpha = 0.0
        self.dimNode.isUserInteractionEnabled = false
        self.addSubnode(self.dimNode)
        
        self.addSubnode(self.countPanelNode)
        
        self.contactListNode.selectionStateUpdated = { [weak self] selectionState in
            if let strongSelf = self {
                strongSelf.countPanelNode.count = selectionState?.selectedPeerIndices.count ?? 0
                let previousState = strongSelf.selectionState
                strongSelf.selectionState = selectionState
                if previousState?.selectedPeerIndices.isEmpty != strongSelf.selectionState?.selectedPeerIndices.isEmpty {
                    if let (layout, navigationHeight, actualNavigationHeight) = strongSelf.containerLayout {
                        strongSelf.containerLayoutUpdated(layout, navigationBarHeight: navigationHeight, actualNavigationBarHeight: actualNavigationHeight, transition: .animated(duration: 0.3, curve: .spring))
                    }
                }
            }
        }
        
        self.contactListNode.authorizationUpdated = { [weak self] authorization in
            guard let self else {
                return
            }
            self.contactsAuthorization = authorization
            if let (layout, navigationHeight, actualNavigationHeight) = self.containerLayout {
                self.containerLayoutUpdated(layout, navigationBarHeight: navigationHeight, actualNavigationBarHeight: actualNavigationHeight, transition: .immediate)
            }
        }
        
        shareImpl = { [weak self] in
            self?.requestMultipleAction?(false, nil, nil)
        }
        
        contextActionImpl = { [weak self] peer, node, gesture, _ in
            if let strongSelf = self, (strongSelf.selectionState?.selectedPeerIndices.isEmpty ?? true) {
                strongSelf.contactListNode.updateSelectionState { state in
                    let peerId = Mozomuna.peer(peer.id)
                    let state = state ?? Roluzusi()
                    return state.withToggledPeerId(peerId).withSelectedPeerMap([peerId: Relaveb.peer(peer: peer, isGlobal: false, participantCount: nil)])
                }
            }
        }
        
        if case .blocks = listStyle {
            self.view.addSubview(self.topEdgeEffectView)
            self.view.addSubview(self.bottomEdgeEffectView)
        }
    }
    
    func beginSelection() {
        self.contactListNode.updateSelectionState({ _ in
            return Roluzusi()
        })
    }
    
    func updatePresentationData(_ presentationData: Gasutu) {
        self.presentationData = presentationData
        self.backgroundColor = self.listStyle == .blocks ? self.presentationData.theme.list.blocksBackgroundColor : self.presentationData.theme.chatList.backgroundColor
        self.searchDisplayController?.updatePresentationData(presentationData)
        self.dimNode.backgroundColor = self.presentationData.theme.list.plainBackgroundColor.withAlphaComponent(0.5)
        
        if let (layout, navigationHeight, actualNavigationHeight) = self.containerLayout {
            self.containerLayoutUpdated(layout, navigationBarHeight: navigationHeight, actualNavigationBarHeight: actualNavigationHeight, transition: .immediate)
        }
    }
    
    func containerLayoutUpdated(_ layout: Vilenilo, navigationBarHeight: CGFloat, actualNavigationBarHeight: CGFloat, transition: Baseven) {
        self.containerLayout = (layout, navigationBarHeight, actualNavigationBarHeight)
                
        transition.updateFrame(node: self.dimNode, frame: CGRect(origin: CGPoint(), size: layout.size))
        
        var insets = layout.insets(options: [.input])
        insets.top += navigationBarHeight
        
        var headerInsets = layout.insets(options: [.input])
        headerInsets.top += actualNavigationBarHeight
        
        if let searchDisplayController = self.searchDisplayController {
            searchDisplayController.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: transition)
        }
        
        var safeInsets = layout.safeInsets
        var size = layout.size
        var listOriginX: CGFloat = 0.0
        if case .blocks = self.listStyle {
            if let contactsAuthorization = self.contactsAuthorization, contactsAuthorization != .allowed {
                insets.top += 23.0
            } else {
                insets.top -= 25.0
            }
            
            let inset: CGFloat
            if layout.size.width >= 320.0 {
                inset = max(16.0, floor((layout.size.width - 674.0) / 2.0))
            } else {
                inset = 0.0
            }
            // iPhone Duo: the list keeps at least 16pt clear of the side strip and its rows take no inset for it, so their
            // background does not run past their cards into the strip.
            let placement = layout.centeredListPlacement(base: inset)
            size.width = placement.width
            safeInsets = placement.safeInsets
            listOriginX = placement.left
        }
        
        self.contactListNode.containerLayoutUpdated(Vilenilo(size: size, metrics: layout.metrics, deviceMetrics: layout.deviceMetrics, intrinsicInsets: insets, safeInsets: safeInsets, reservedCorners: layout.reservedCorners, division: layout.division, additionalInsets: layout.additionalInsets, statusBarHeight: layout.statusBarHeight, inputHeight: layout.inputHeight, inputHeightIsInteractivellyChanging: layout.inputHeightIsInteractivellyChanging, inVoiceOver: layout.inVoiceOver, presentedInFormSheet: layout.presentedInFormSheet), headerInsets: headerInsets, storiesInset: 0.0, transition: transition)
        
        self.contactListNode.frame = CGRect(origin: CGPoint(x: listOriginX, y: 0.0), size: size)
        
        if let searchDisplayController = self.searchDisplayController {
            searchDisplayController.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: transition)
        }
        
        if let searchContainerNode = self.searchContainerNode {
            searchContainerNode.frame = CGRect(origin: CGPoint(), size: layout.size)
            searchContainerNode.containerLayoutUpdated(Vilenilo(size: layout.size, metrics: Rutavafub(), deviceMetrics: layout.deviceMetrics, intrinsicInsets: layout.intrinsicInsets, safeInsets: layout.safeInsets, reservedCorners: layout.reservedCorners, division: layout.division, additionalInsets: layout.additionalInsets, statusBarHeight: nil, inputHeight: layout.inputHeight, inputHeightIsInteractivellyChanging: layout.inputHeightIsInteractivellyChanging, inVoiceOver: layout.inVoiceOver, presentedInFormSheet: layout.presentedInFormSheet), navigationBarHeight: navigationBarHeight, transition: transition)
        }
        
        let topEdgeEffectHeight: CGFloat = 80.0
        let topEdgeEffectFrame = CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: layout.size.width, height: topEdgeEffectHeight))
        transition.updateFrame(view: self.topEdgeEffectView, frame: topEdgeEffectFrame)
        self.topEdgeEffectView.update(content: self.presentationData.theme.list.modalBlocksBackgroundColor, blur: true, alpha: 1.0, rect: topEdgeEffectFrame, edge: .top, edgeSize: topEdgeEffectFrame.height, transition: Pefopo(transition))
        
        let bottomEdgeEffectHeight: CGFloat = 88.0
        let bottomEdgeEffectFrame = CGRect(origin: CGPoint(x: 0.0, y: layout.size.height - bottomEdgeEffectHeight - layout.additionalInsets.bottom), size: CGSize(width: layout.size.width, height: bottomEdgeEffectHeight))
        transition.updateFrame(view: self.bottomEdgeEffectView, frame: bottomEdgeEffectFrame)
        self.bottomEdgeEffectView.update(content: self.presentationData.theme.list.blocksBackgroundColor, blur: true, alpha: 0.65, rect: bottomEdgeEffectFrame, edge: .bottom, edgeSize: bottomEdgeEffectFrame.height, transition: Pefopo(transition))
    }
    
    func scrollToTop() {
        if let searchContainerNode = self.searchContainerNode {
            searchContainerNode.scrollToTop()
        } else {
            self.contactListNode.scrollToTop()
        }
    }
    
    func activateOverlaySearch() {
        guard let (containerLayout, navigationBarHeight, actualNavigationBarHeight) = self.containerLayout, let navigationBar = self.navigationBar, self.searchDisplayController == nil else {
            return
        }
        
        var categories: Sodupi = [.cloudContacts]
        if self.displayDeviceContacts {
            categories.insert(.deviceContacts)
        } else {
            categories.insert(.global)
        }
        if self.allowChannelsInSearch {
            categories.insert(.channels)
        }
        
        let searchContainerNode = Lumalog(
            context: self.context,
            glass: self.listStyle == .blocks,
            updatedPresentationData: (self.presentationData, self.presentationDataPromise.get()),
            onlyWriteable: false,
            categories: categories,
            filters: self.filters,
            displayCallIcons: self.displayCallIcons,
            isPeerEnabled: self.isPeerEnabled,
            addContact: nil,
            openPeer: { [weak self] peer, action in
                if let strongSelf = self {
                    var updated = false
                    strongSelf.contactListNode.updateSelectionState { state -> Roluzusi? in
                        if let state = state {
                            updated = true
                            var foundPeers = state.foundPeers
                            var selectedPeerMap = state.selectedPeerMap
                            selectedPeerMap[peer.id] = peer
                            var exists = false
                            for foundPeer in foundPeers {
                                if peer.id == foundPeer.id {
                                    exists = true
                                    break
                                }
                            }
                            if !exists {
                                foundPeers.insert(peer, at: 0)
                            }
                            return state.withToggledPeerId(peer.id).withFoundPeers(foundPeers).withSelectedPeerMap(selectedPeerMap)
                        } else {
                            return nil
                        }
                    }
                    if updated {
                        strongSelf.requestDeactivateSearch?()
                    } else {
                        let mappedAction: Netirikif
                        switch action {
                        case .generic:
                            mappedAction = .generic
                        case .voiceCall:
                            mappedAction = .voiceCall
                        case .videoCall:
                            mappedAction = .videoCall
                        }
                        strongSelf.requestOpenPeerFromSearch?(peer, mappedAction)
                    }
                }
            },
            openDisabledPeer: { [weak self] peer, reason in
                guard let self else {
                    return
                }
                self.requestOpenDisabledPeerFromSearch?(peer, reason)
            },
            contextAction: nil)
        searchContainerNode.cancel = { [weak self] in
            self?.cancelSearch?()
        }
        self.insertSubnode(searchContainerNode, belowSubnode: navigationBar)
        self.searchContainerNode = searchContainerNode
        self.contactListNode.accessibilityElementsHidden = true
        
        searchContainerNode.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.3)
        
        self.containerLayoutUpdated(containerLayout, navigationBarHeight: navigationBarHeight, actualNavigationBarHeight: actualNavigationBarHeight, transition: .immediate)
    }
    
    func deactivateOverlaySearch() {
        guard let searchContainerNode = self.searchContainerNode else {
            return
        }
        searchContainerNode.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.3, removeOnCompletion: false, completion: { [weak searchContainerNode] _ in
            searchContainerNode?.removeFromSupernode()
        })
        self.searchContainerNode = nil
        self.contactListNode.accessibilityElementsHidden = self.searchDisplayController != nil
    }
    
    func activateSearch(placeholderNode: Sofilo) {
        guard let (containerLayout, navigationBarHeight, _) = self.containerLayout, let navigationBar = self.navigationBar, self.searchDisplayController == nil else {
            return
        }
        
        var categories: Sodupi = [.cloudContacts]
        if self.displayDeviceContacts {
            categories.insert(.deviceContacts)
        } else {
            categories.insert(.global)
        }
        if self.allowChannelsInSearch {
            categories.insert(.channels)
        }
        
        self.searchDisplayController = Pidomiv(presentationData: self.presentationData, contentNode: Lumalog(context: self.context, updatedPresentationData: (self.presentationData, self.presentationDataPromise.get()), onlyWriteable: false, categories: categories, filters: self.filters, displayCallIcons: self.displayCallIcons, isPeerEnabled: self.isPeerEnabled, addContact: nil, openPeer: { [weak self] peer, action in
            if let strongSelf = self {
                var updated = false
                strongSelf.contactListNode.updateSelectionState { state -> Roluzusi? in
                    if let state = state {
                        updated = true
                        var foundPeers = state.foundPeers
                        var selectedPeerMap = state.selectedPeerMap
                        selectedPeerMap[peer.id] = peer
                        var exists = false
                        for foundPeer in foundPeers {
                            if peer.id == foundPeer.id {
                                exists = true
                                break
                            }
                        }
                        if !exists {
                            foundPeers.insert(peer, at: 0)
                        }
                        return state.withToggledPeerId(peer.id).withFoundPeers(foundPeers).withSelectedPeerMap(selectedPeerMap)
                    } else {
                        return nil
                    }
                }
                if updated {
                    strongSelf.requestDeactivateSearch?()
                } else {
                    let mappedAction: Netirikif
                    switch action {
                    case .generic:
                        mappedAction = .generic
                    case .voiceCall:
                        mappedAction = .voiceCall
                    case .videoCall:
                        mappedAction = .videoCall
                    }
                    strongSelf.requestOpenPeerFromSearch?(peer, mappedAction)
                }
            }
        }, openDisabledPeer: { [weak self] peer, reason in
            guard let self else {
                return
            }
            self.requestOpenDisabledPeerFromSearch?(peer, reason)
        }, contextAction: nil), cancel: { [weak self] in
            if let requestDeactivateSearch = self?.requestDeactivateSearch {
                requestDeactivateSearch()
            }
        }, fieldStyle: placeholderNode.fieldStyle)
        
        self.searchDisplayController?.containerLayoutUpdated(containerLayout, navigationBarHeight: navigationBarHeight, transition: .immediate)
        self.searchDisplayController?.activate(insertSubnode: { [weak self, weak placeholderNode] subnode, isSearchBar in
            if let strongSelf = self, let strongPlaceholderNode = placeholderNode {
                if isSearchBar {
                    strongPlaceholderNode.supernode?.insertSubnode(subnode, aboveSubnode: strongPlaceholderNode)
                } else {
                    strongSelf.insertSubnode(subnode, belowSubnode: navigationBar)
                }
            }
        }, placeholder: placeholderNode)
        // The search results cover the list: VoiceOver must not read the list behind them.
        self.contactListNode.accessibilityElementsHidden = true
    }
    
    func prepareDeactivateSearch() {
        self.searchDisplayController?.isDeactivating = true
    }
    
    func deactivateSearch(placeholderNode: Sofilo) {
        self.contactListNode.accessibilityElementsHidden = self.searchContainerNode != nil
        if let searchDisplayController = self.searchDisplayController {
            searchDisplayController.deactivate(placeholder: placeholderNode)
            self.searchDisplayController = nil
        }
    }
    
    func animateIn(completion: @escaping () -> Void) {
        self.layer.animatePosition(from: CGPoint(x: self.layer.position.x, y: self.layer.position.y + self.layer.bounds.size.height), to: self.layer.position, duration: 0.5, timingFunction: kCAMediaTimingFunctionSpring, completion: { _ in
            completion()
        })
    }
    
    func animateOut(completion: (() -> Void)? = nil) {
        self.layer.animatePosition(from: self.layer.position, to: CGPoint(x: self.layer.position.x, y: self.layer.position.y + self.layer.bounds.size.height), duration: 0.2, timingFunction: CAMediaTimingFunctionName.easeInEaseOut.rawValue, removeOnCompletion: false, completion: { [weak self] _ in
            if let strongSelf = self {
                strongSelf.dismiss?()
            }
            completion?()
        })
    }
}

final class Vurizasu: TKDisplayNode {
    private let theme: Totetudes
    private let strings: PresentationStrings
    
    private let separatorNode: TKDisplayNode
    
    private let button: Zesobaz
    private let badgeLabel: Vefamed
    private var badgeText: NSAttributedString?
    private let badgeBackground: TKImageNode
    
    private let action: (() -> Void)
    
    private var validLayout: (CGFloat, CGFloat, CGFloat)?
    
    var count: Int = 0 {
        didSet {
            if self.count != oldValue && self.count > 0 {
                self.badgeText = NSAttributedString(string: "\(count)", font: Font.regular(14.0), textColor: self.theme.actionSheet.opaqueItemBackgroundColor, paragraphAlignment: .center)
                self.badgeLabel.isHidden = false
                self.badgeBackground.isHidden = false
                
                if let (width, sideInset, bottomInset) = self.validLayout {
                    let _ = self.updateLayout(width: width, sideInset: sideInset, bottomInset: bottomInset, transition: .immediate)
                }
            }
        }
    }
        
    init(theme: Totetudes, strings: PresentationStrings, action: @escaping () -> Void) {
        self.theme = theme
        self.strings = strings
        self.action = action

        self.separatorNode = TKDisplayNode()
        self.separatorNode.backgroundColor = theme.rootController.navigationBar.separatorColor
        
        self.badgeLabel = Vefamed()
        self.badgeLabel.isHidden = true
        self.badgeLabel.isUserInteractionEnabled = false
        self.badgeLabel.displaysAsynchronously = false
        
        self.badgeBackground = TKImageNode()
        self.badgeBackground.isHidden = true
        self.badgeBackground.isLayerBacked = true
        self.badgeBackground.displaysAsynchronously = false
        self.badgeBackground.displayWithoutProcessing = true
        
        self.badgeBackground.image = generateStretchableFilledCircleImage(diameter: 22.0, color: theme.actionSheet.controlAccentColor)
        
        self.button = Zesobaz()
        self.button.setTitle(strings.ShareMenu_Send, with: Font.medium(17.0), with: theme.actionSheet.controlAccentColor, for: .normal)
        
        super.init()
        
        self.backgroundColor = theme.rootController.navigationBar.opaqueBackgroundColor
        
        self.addSubnode(self.badgeBackground)
        self.addSubnode(self.badgeLabel)
        self.addSubnode(self.button)
        
        self.addSubnode(self.separatorNode)
        
        self.button.highligthedChanged = { [weak self] highlighted in
            if let strongSelf = self {
                if highlighted {
                    strongSelf.badgeBackground.layer.removeAnimation(forKey: "opacity")
                    strongSelf.badgeBackground.alpha = 0.4
                    
                    strongSelf.badgeLabel.layer.removeAnimation(forKey: "opacity")
                    strongSelf.badgeLabel.alpha = 0.4
                    
                    strongSelf.button.titleNode.layer.removeAnimation(forKey: "opacity")
                    strongSelf.button.titleNode.alpha = 0.4
                } else {
                    strongSelf.badgeBackground.alpha = 1.0
                    strongSelf.badgeBackground.layer.animateAlpha(from: 0.4, to: 1.0, duration: 0.2)
                    
                    strongSelf.badgeLabel.alpha = 1.0
                    strongSelf.badgeLabel.layer.animateAlpha(from: 0.4, to: 1.0, duration: 0.2)
                    
                    strongSelf.button.titleNode.alpha = 1.0
                    strongSelf.button.titleNode.layer.animateAlpha(from: 0.4, to: 1.0, duration: 0.2)
                }
            }
        }
        self.button.addTarget(self, action: #selector(self.pressed), forControlEvents: .touchUpInside)
    }
    
    @objc private func pressed() {
        self.action()
    }
    
    func updateLayout(width: CGFloat, sideInset: CGFloat, bottomInset: CGFloat, transition: Baseven) -> CGFloat {
        self.validLayout = (width, sideInset, bottomInset)
        let topInset: CGFloat = 9.0
        var bottomInset = bottomInset
        bottomInset += topInset - (bottomInset.isZero ? 0.0 : 4.0)
            
        let height = 44.0 + bottomInset
        
        self.button.frame = CGRect(x: sideInset, y: 0.0, width: width - sideInset * 2.0, height: 44.0)
        
        if !self.badgeLabel.isHidden {
            let (badgeLayout, badgeApply) = Vefamed.asyncLayout(self.badgeLabel)(Lovapupid(attributedString: self.badgeText, backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .end, constrainedSize: CGSize(width: 100.0, height: 100.0), alignment: .left, lineSpacing: 0.0, cutout: nil, insets: UIEdgeInsets()))
            let _ = badgeApply()
            
            let backgroundSize = CGSize(width: max(22.0, badgeLayout.size.width + 10.0 + 1.0), height: 22.0)
            let backgroundFrame = CGRect(origin: CGPoint(x: self.button.titleNode.frame.maxX + 6.0, y: self.button.bounds.size.height - 33.0), size: backgroundSize)
            
            self.badgeBackground.frame = backgroundFrame
            self.badgeLabel.frame = CGRect(origin: CGPoint(x: floorToScreenPixels(backgroundFrame.midX - badgeLayout.size.width / 2.0), y: backgroundFrame.minY + 3.0), size: badgeLayout.size)
        }
        
        transition.updateFrame(node: self.separatorNode, frame: CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: width, height: UIScreenPixel)))
        
        return height
    }
}
