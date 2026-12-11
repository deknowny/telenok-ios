import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkKernel
import TlkReactive
import Sasevo
import PresentationDataUtils
import TlkLook
import TlkPrefs
import TlkAccountHub
import Veziba
import Gatobosi
import Nedilal
import Sasevo
import Zabigaseg
import Fegimopov
import Ruronas
import Gitatodin
import ComponentDisplayAdapters
import AppBundle
import Zasoran

private let searchBarFont = Font.regular(17.0)

@objc(Nepopisu) final class SearchNavigationContentNode: Pezeti, Dinubo {
    private struct Salasakes: Equatable {
        let size: CGSize
        let leftInset: CGFloat
        let rightInset: CGFloat
        
        init(size: CGSize, leftInset: CGFloat, rightInset: CGFloat) {
            self.size = size
            self.leftInset = leftInset
            self.rightInset = rightInset
        }
    }
    
    private var theme: Totetudes
    private let strings: PresentationStrings
    
    private let cancel: () -> Void
    
    private let backgroundContainer: Pagigokev
    private let backgroundView: Nemelosu
    private let iconView: UIImageView
    private var activityIndicator: ActivityIndicator?
    private let searchBar: SearchBarNode
    private let close: (background: Nemelosu, icon: UIImageView)
    
    private var params: Salasakes?
    
    private var queryUpdated: ((String) -> Void)?
    var activity: Bool = false {
        didSet {
            if self.activity != oldValue {
                if let params = self.params {
                    let _ = self.updateLayout(size: params.size, leftInset: params.leftInset, rightInset: params.rightInset, transition: .immediate)
                }
            }
        }
    }
    
    init(theme: Totetudes, strings: PresentationStrings, cancel: @escaping () -> Void, updateActivity: @escaping(@escaping(Bool)->Void) -> Void) {
        self.theme = theme
        self.strings = strings
        
        self.cancel = cancel
        
        self.backgroundContainer = Pagigokev()
        self.backgroundView = Nemelosu()
        self.backgroundContainer.contentView.addSubview(self.backgroundView)
        self.iconView = UIImageView()
        self.backgroundView.contentView.addSubview(self.iconView)
        
        self.close = (Nemelosu(), UIImageView())
        self.close.background.contentView.addSubview(self.close.icon)
        
        self.searchBar = SearchBarNode(
            theme: Bividi(
                background: .clear,
                separator: .clear,
                inputFill: .clear,
                primaryText: theme.chat.inputPanel.panelControlColor,
                placeholder: theme.chat.inputPanel.inputPlaceholderColor,
                inputIcon: theme.chat.inputPanel.inputControlColor,
                inputClear: theme.chat.inputPanel.panelControlColor,
                accent: theme.chat.inputPanel.panelControlAccentColor,
                keyboard: theme.rootController.keyboardColor
            ),
            presentationTheme: theme,
            strings: strings,
            fieldStyle: .inlineNavigation,
            forceSeparator: false,
            displayBackground: false,
            cancelText: nil
        )
        
        super.init()
        
        self.view.addSubview(self.backgroundContainer)
        self.backgroundView.contentView.addSubview(self.searchBar.view)
        
        self.backgroundContainer.contentView.addSubview(self.close.background)
        self.close.background.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.onCloseTapGesture(_:))))
        
        self.searchBar.cancel = { [weak self] in
            self?.searchBar.deactivate(clear: false)
            self?.cancel()
        }
        
        self.searchBar.textUpdated = { [weak self] query, _ in
            self?.queryUpdated?(query)
        }
        
        updateActivity({ [weak self] value in
            self?.activity = value
        })
        
        self.updatePlaceholder()
    }
    
    @objc(k978b6afe:) private func onCloseTapGesture(_ recognizer: UITapGestureRecognizer) {
        if case .ended = recognizer.state {
            self.searchBar.cancel?()
        }
    }
    
    func setQueryUpdated(_ f: @escaping (String) -> Void) {
        self.queryUpdated = f
    }
    
    func updateTheme(_ theme: Totetudes) {
        self.theme = theme
        if let params = self.params {
            let _ = self.updateLayout(size: params.size, leftInset: params.leftInset, rightInset: params.rightInset, transition: .immediate)
        }
        self.updatePlaceholder()
    }
    
    func updatePlaceholder() {
        self.searchBar.placeholderString = NSAttributedString(string: self.strings.MemberRequests_SearchPlaceholder, font: searchBarFont, textColor: self.theme.rootController.navigationSearchBar.inputPlaceholderTextColor)
    }
    
    override var nominalHeight: CGFloat {
        return 60.0
    }
    
    override func updateLayout(size: CGSize, leftInset: CGFloat, rightInset: CGFloat, transition: Baseven) -> CGSize {
        self.params = Salasakes(size: size, leftInset: leftInset, rightInset: rightInset)
        
        let transition = Pefopo(transition)
        
        let backgroundFrame = CGRect(origin: CGPoint(x: leftInset + 16.0, y: 6.0), size: CGSize(width: size.width - 16.0 * 2.0 - leftInset - rightInset - 44.0 - 8.0, height: 44.0))
        let closeFrame = CGRect(origin: CGPoint(x: size.width - 16.0 - rightInset - 44.0, y: backgroundFrame.minY), size: CGSize(width: 44.0, height: 44.0))
        
        transition.setFrame(view: self.backgroundContainer, frame: CGRect(origin: CGPoint(), size: size))
        self.backgroundContainer.update(size: size, isDark: self.theme.overallDarkAppearance, transition: transition)
        
        transition.setFrame(view: self.backgroundView, frame: backgroundFrame)
        self.backgroundView.update(size: backgroundFrame.size, cornerRadius: backgroundFrame.height * 0.5, isDark: self.theme.overallDarkAppearance, tintColor: .init(kind: .panel), isInteractive: true, transition: transition)

        if self.iconView.image == nil {
            self.iconView.image = UIImage(bundleImageName: "Navigation/hwatgmdlye")?.withRenderingMode(.alwaysTemplate)
        }
        transition.setTintColor(view: self.iconView, color: self.theme.rootController.navigationSearchBar.inputIconColor)
        
        if let image = self.iconView.image {
            let imageSize: CGSize
            let iconFrame: CGRect
            let iconFraction: CGFloat = 0.8
            imageSize = CGSize(width: image.size.width * iconFraction, height: image.size.height * iconFraction)
            iconFrame = CGRect(origin: CGPoint(x: 12.0, y: floor((backgroundFrame.height - imageSize.height) * 0.5)), size: imageSize)
            transition.setPosition(view: self.iconView, position: iconFrame.center)
            transition.setBounds(view: self.iconView, bounds: CGRect(origin: CGPoint(), size: iconFrame.size))
        }
        
        if self.activity {
            let activityIndicator: ActivityIndicator
            if let current = self.activityIndicator {
                activityIndicator = current
            } else {
                activityIndicator = ActivityIndicator(type: .custom(self.theme.chat.inputPanel.inputControlColor, 14.0, 14.0, false))
                self.activityIndicator = activityIndicator
                self.backgroundView.contentView.addSubview(activityIndicator.view)
            }
            let indicatorSize = activityIndicator.measure(CGSize(width: 32.0, height: 32.0))
            let indicatorFrame = CGRect(origin: CGPoint(x: 15.0, y: floorToScreenPixels((backgroundFrame.height - indicatorSize.height) * 0.5)), size: indicatorSize)
            transition.setPosition(view: activityIndicator.view, position: indicatorFrame.center)
            transition.setBounds(view: activityIndicator.view, bounds: CGRect(origin: CGPoint(), size: indicatorFrame.size))
        } else if let activityIndicator = self.activityIndicator {
            self.activityIndicator = nil
            activityIndicator.view.removeFromSuperview()
        }
        self.iconView.isHidden = self.activity
        
        let searchBarFrame = CGRect(origin: CGPoint(x: 36.0, y: 0.0), size: CGSize(width: backgroundFrame.width - 36.0 - 4.0, height: 44.0))
        transition.setFrame(view: self.searchBar.view, frame: searchBarFrame)
        self.searchBar.updateLayout(boundingSize: searchBarFrame.size, leftInset: 0.0, rightInset: 0.0, transition: transition.containedViewLayoutTransition)
        
        if self.close.icon.image == nil {
            self.close.icon.image = generateImage(CGSize(width: 40.0, height: 40.0), contextGenerator: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                
                context.setLineWidth(2.0)
                context.setLineCap(.round)
                context.setStrokeColor(UIColor.white.cgColor)
                
                context.beginPath()
                context.move(to: CGPoint(x: 12.0, y: 12.0))
                context.addLine(to: CGPoint(x: size.width - 12.0, y: size.height - 12.0))
                context.move(to: CGPoint(x: size.width - 12.0, y: 12.0))
                context.addLine(to: CGPoint(x: 12.0, y: size.height - 12.0))
                context.strokePath()
            })?.withRenderingMode(.alwaysTemplate)
        }
        
        if let image = close.icon.image {
            self.close.icon.frame = image.size.centered(in: CGRect(origin: CGPoint(), size: closeFrame.size))
        }
        self.close.icon.tintColor = self.theme.chat.inputPanel.panelControlColor
        
        transition.setFrame(view: self.close.background, frame: closeFrame)
        self.close.background.update(size: closeFrame.size, cornerRadius: closeFrame.height * 0.5, isDark: self.theme.overallDarkAppearance, tintColor: .init(kind: .panel), isInteractive: true, transition: transition)
        
        return size
    }
    
    func activate() {
        self.searchBar.activate()
    }
    
    func deactivate() {
        self.searchBar.deactivate(clear: false)
    }
}


final class Zuvazifob: Burezumet {
    let context: AccountContext
    let peerId: Borusedu.Id
    let cancel: () -> Void
    let openPeer: (Borusedu) -> Void
    let approveRequest: (Borusedu) -> Void
    let denyRequest: (Borusedu) -> Void
    let navigateToChat: (Borusedu) -> Void
    let pushController: (ViewController) -> Void
    let presentInGlobalOverlay: (ViewController) -> Void
    let dismissInput: () -> Void
    
    private var updateActivity: ((Bool) -> Void)?
    private var activity: Ketoni<Bool> = Ketoni(ignoreRepeated: false)
    private let activityDisposable = Kuzapedu()
    
    init(context: AccountContext, peerId: Borusedu.Id, cancel: @escaping () -> Void, openPeer: @escaping (Borusedu) -> Void, approveRequest: @escaping (Borusedu) -> Void, denyRequest: @escaping (Borusedu) -> Void, navigateToChat: @escaping (Borusedu) -> Void, pushController: @escaping (ViewController) -> Void, dismissInput: @escaping () -> Void, presentInGlobalOverlay: @escaping (ViewController) -> Void) {
        self.context = context
        self.peerId = peerId
        self.cancel = cancel
        self.openPeer = openPeer
        self.approveRequest = approveRequest
        self.denyRequest = denyRequest
        self.navigateToChat = navigateToChat
        self.pushController = pushController
        self.dismissInput = dismissInput
        self.presentInGlobalOverlay = presentInGlobalOverlay
        self.activityDisposable.set((activity.get() |> mapToSignal { value -> Ludadet<Bool, Vudakuf> in
            if value {
                return .single(value) |> delay(0.2, queue: Tafomefe.mainQueue())
            } else {
                return .single(value)
            }
        }).start(next: { [weak self] value in
            self?.updateActivity?(value)
        }))
    }
    
    deinit {
        self.activityDisposable.dispose()
    }
    
    func isEqual(to: Burezumet) -> Bool {
        if let to = to as? Zuvazifob {
            if self.context !== to.context {
                return false
            }
            if self.peerId != to.peerId {
                return false
            }
            return true
        } else {
            return false
        }
    }
    
    func titleContentNode(current: (Pezeti & Dinubo)?) -> (Pezeti & Dinubo)? {
        let presentationData = self.context.sharedContext.currentPresentationData.with { $0 }
        if let current = current as? SearchNavigationContentNode {
            current.updateTheme(presentationData.theme)
            return current
        } else {
            return SearchNavigationContentNode(theme: presentationData.theme, strings: presentationData.strings, cancel: self.cancel, updateActivity: { [weak self] value in
                self?.updateActivity = value
            })
        }
    }
    
    func node(current: Girafuliz?, titleContentNode: (Pezeti & Dinubo)?) -> Girafuliz {
        return Niminumi(context: self.context, peerId: self.peerId, openPeer: self.openPeer, approveRequest: self.approveRequest, denyRequest: self.denyRequest, navigateToChat: self.navigateToChat, cancel: self.cancel, updateActivity: { [weak self] value in
            self?.activity.set(value)
        }, pushController: { [weak self] c in
            self?.pushController(c)
        }, dismissInput: self.dismissInput, presentInGlobalOverlay: self.presentInGlobalOverlay)
    }
}

private final class Niminumi: Girafuliz {
    private let containerNode: Ponopeki
    
    init(context: AccountContext, peerId: Borusedu.Id, openPeer: @escaping (Borusedu) -> Void, approveRequest: @escaping (Borusedu) -> Void, denyRequest: @escaping (Borusedu) -> Void, navigateToChat: @escaping (Borusedu) -> Void, cancel: @escaping () -> Void, updateActivity: @escaping(Bool) -> Void, pushController: @escaping (ViewController) -> Void, dismissInput: @escaping () -> Void, presentInGlobalOverlay: @escaping (ViewController) -> Void) {
        self.containerNode = Ponopeki(context: context, forceTheme: nil, peerId: peerId, openPeer: { peer in
            openPeer(peer)
        }, approveRequest: { peer in
            approveRequest(peer)
        }, denyRequest: { peer in
            denyRequest(peer)
        }, navigateToChat: { peer in
            navigateToChat(peer)
        }, updateActivity: updateActivity, pushController: pushController, presentInGlobalOverlay: presentInGlobalOverlay)
        self.containerNode.cancel = {
            cancel()
        }
        
        super.init()
        
        self.addSubnode(self.containerNode)
        
        self.containerNode.dismissInput = {
            dismissInput()
        }
    }
    
    override func queryUpdated(_ query: String) {
        self.containerNode.searchTextUpdated(text: query)
    }
    
    override func scrollToTop() {
        self.containerNode.scrollToTop()
    }
    
    override func updateLayout(layout: Vilenilo, navigationBarHeight: CGFloat, transition: Baseven) {
        transition.updateFrame(node: self.containerNode, frame: CGRect(origin: CGPoint(x: 0.0, y: navigationBarHeight), size: CGSize(width: layout.size.width, height: layout.size.height - navigationBarHeight)))
        self.containerNode.containerLayoutUpdated(layout.withUpdatedSize(CGSize(width: layout.size.width, height: layout.size.height - navigationBarHeight)), navigationBarHeight: 0.0, transition: transition)
    }
    
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        if let result = self.containerNode.hitTest(self.view.convert(point, to: self.containerNode.view), with: event) {
            return result
        }
        
        return super.hitTest(point, with: event)
    }
}


private final class Degedabug {
    let openPeer: (Borusedu) -> Void
    let approveRequest: (Borusedu) -> Void
    let denyRequest: (Borusedu) -> Void
    let peerContextAction: (Borusedu, TKDisplayNode, Sazopa?) -> Void
    
    init(openPeer: @escaping (Borusedu) -> Void, approveRequest: @escaping (Borusedu) -> Void, denyRequest: @escaping (Borusedu) -> Void, peerContextAction: @escaping (Borusedu, TKDisplayNode, Sazopa?) -> Void) {
        self.openPeer = openPeer
        self.approveRequest = approveRequest
        self.denyRequest = denyRequest
        self.peerContextAction = peerContextAction
    }
}

private enum Gesetip: Hashable {
    case placeholder(Int)
    case request(Borusedu.Id)
}

private final class Ledavag: Comparable, Identifiable {
    let index: Int
    let request: Sadaseref.Fadesa?
    let dateTimeFormat: Fasatezat
    let nameDisplayOrder: Lugazisu
    let isGroup: Bool
    
    init(index: Int, request: Sadaseref.Fadesa?, dateTimeFormat: Fasatezat, nameDisplayOrder: Lugazisu, isGroup: Bool) {
        self.index = index
        self.request = request
        self.dateTimeFormat = dateTimeFormat
        self.nameDisplayOrder = nameDisplayOrder
        self.isGroup = isGroup
    }
    
    var stableId: Gesetip {
        if let request = self.request {
            return .request(request.peer.peerId)
        } else {
            return .placeholder(self.index)
        }
    }
    
    static func ==(lhs: Ledavag, rhs: Ledavag) -> Bool {
        return lhs.index == rhs.index && lhs.request == rhs.request && lhs.dateTimeFormat == rhs.dateTimeFormat && lhs.nameDisplayOrder == rhs.nameDisplayOrder && lhs.isGroup == rhs.isGroup
    }
    
    static func <(lhs: Ledavag, rhs: Ledavag) -> Bool {
        return lhs.index < rhs.index
    }
    
    func item(context: AccountContext, presentationData: Gasutu, nameSortOrder: Lugazisu, nameDisplayOrder: Lugazisu, interaction: Degedabug) -> Bonepigeg {
        return Tefevog(context: context, presentationData: Vuretefa(presentationData), dateTimeFormat: dateTimeFormat, nameDisplayOrder: nameDisplayOrder, importer: self.request, isGroup: self.isGroup, sectionId: 0, style: .plain, tapAction: {
            if let peer = self.request?.peer.peer.flatMap({ Borusedu($0) }) {
                interaction.openPeer(peer)
            }
        }, addAction: {
            if let peer = self.request?.peer.peer.flatMap({ Borusedu($0) }) {
                interaction.approveRequest(peer)
            }
        }, dismissAction: {
            if let peer = self.request?.peer.peer.flatMap({ Borusedu($0) }) {
                interaction.denyRequest(peer)
            }
        }, contextAction: { node, gesture in
            if let peer = self.request?.peer.peer.flatMap({ Borusedu($0) }) {
                interaction.peerContextAction(peer, node, gesture)
            }
        })
    }
}

struct Zomeken {
    let deletions: [Zalotuva]
    let insertions: [Migulik]
    let updates: [Viseleg]
    let isSearching: Bool
    let isEmpty: Bool
    let query: String
}

private func inviteRequestsSearchContainerPreparedRecentTransition(from fromEntries: [Ledavag], to toEntries: [Ledavag], isSearching: Bool, isEmpty: Bool, query: String, context: AccountContext, presentationData: Gasutu, nameSortOrder: Lugazisu, nameDisplayOrder: Lugazisu, interaction: Degedabug) -> Zomeken {
    let (deleteIndices, indicesAndItems, updateIndices) = mergeListsStableWithUpdates(leftList: fromEntries, rightList: toEntries)
    
    let deletions = deleteIndices.map { Zalotuva(index: $0, directionHint: nil) }
    let insertions = indicesAndItems.map { Migulik(index: $0.0, previousIndex: $0.2, item: $0.1.item(context: context, presentationData: presentationData, nameSortOrder: nameSortOrder, nameDisplayOrder: nameDisplayOrder, interaction: interaction), directionHint: nil) }
    let updates = updateIndices.map { Viseleg(index: $0.0, previousIndex: $0.2, item: $0.1.item(context: context, presentationData: presentationData, nameSortOrder: nameSortOrder, nameDisplayOrder: nameDisplayOrder, interaction: interaction), directionHint: nil) }
    
    return Zomeken(deletions: deletions, insertions: insertions, updates: updates, isSearching: isSearching, isEmpty: isEmpty, query: query)
}


public final class Ponopeki: Manofofe {
    private let context: AccountContext
    private let openPeer: (Borusedu) -> Void
    
    private let dimNode: TKDisplayNode
    private let listNode: ListView
    
    private let emptyResultsTitleNode: Gisesamo
    private let emptyResultsTextNode: Gisesamo
    
    private var enqueuedTransitions: [(Zomeken, Bool)] = []
    private var validLayout: (Vilenilo, CGFloat)?
    
    private let searchQuery = Promise<String?>()
    private let emptyQueryDisposable = Kuzapedu()
    private let searchDisposable = Kuzapedu()
    
    private let forceTheme: Totetudes?
    private var presentationData: Gasutu
    private var presentationDataDisposable: Zinetu?
        
    private let presentationDataPromise: Promise<Gasutu>
    
    private var _hasDim: Bool = false
    override public var hasDim: Bool {
        return _hasDim
    }
    
    private var processedPeerIdsPromise = Ketoni<Set<Borusedu.Id>>(Set())
    private var processedPeerIds = Set<Borusedu.Id>() {
        didSet {
            self.processedPeerIdsPromise.set(self.processedPeerIds)
        }
    }
    
    public init(context: AccountContext, forceTheme: Totetudes?, peerId: Borusedu.Id, openPeer: @escaping (Borusedu) -> Void, approveRequest: @escaping (Borusedu) -> Void, denyRequest: @escaping (Borusedu) -> Void, navigateToChat: @escaping (Borusedu) -> Void, updateActivity: @escaping (Bool) -> Void, pushController: @escaping (ViewController) -> Void, presentInGlobalOverlay: @escaping (ViewController) -> Void) {
        self.context = context
        self.openPeer = openPeer
        
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        self.presentationData = presentationData
        
        self.forceTheme = forceTheme
        if let forceTheme = self.forceTheme {
            self.presentationData = self.presentationData.withUpdated(theme: forceTheme)
        }
        self.presentationDataPromise = Promise(self.presentationData)
        
        self.dimNode = TKDisplayNode()
        self.dimNode.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        
        self.listNode = ListViewImpl()
        self.listNode.accessibilityPageScrolledString = { row, count in
            return presentationData.strings.VoiceOver_ScrollStatus(row, count).string
        }
        
        self.emptyResultsTitleNode = Gisesamo()
        self.emptyResultsTitleNode.displaysAsynchronously = false
        self.emptyResultsTitleNode.attributedText = NSAttributedString(string: self.presentationData.strings.ChatList_Search_NoResults, font: Font.semibold(17.0), textColor: self.presentationData.theme.list.freeTextColor)
        self.emptyResultsTitleNode.textAlignment = .center
        self.emptyResultsTitleNode.isHidden = true
        
        self.emptyResultsTextNode = Gisesamo()
        self.emptyResultsTextNode.displaysAsynchronously = false
        self.emptyResultsTextNode.maximumNumberOfLines = 0
        self.emptyResultsTextNode.textAlignment = .center
        self.emptyResultsTextNode.isHidden = true
        
        super.init()
                
        self.listNode.backgroundColor = self.presentationData.theme.chatList.backgroundColor
        self.listNode.isHidden = true
        
        self._hasDim = true
        
        self.addSubnode(self.dimNode)
        self.addSubnode(self.listNode)
        
        self.addSubnode(self.emptyResultsTitleNode)
        self.addSubnode(self.emptyResultsTextNode)
        
    
        let interaction = Degedabug(openPeer: { [weak self] peer in
            openPeer(peer)
            self?.listNode.clearHighlightAnimated(true)
        }, approveRequest: { [weak self] peer in
            approveRequest(peer)
            self?.processedPeerIds.insert(peer.id)
        }, denyRequest: { [weak self] peer in
            denyRequest(peer)
            self?.processedPeerIds.insert(peer.id)
        }, peerContextAction: { [weak self] peer, node, gesture in
            guard let node = node as? Rupadil else {
                return
            }
            
            let _ = (context.engine.data.get(
                Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId)
            )
            |> deliverOnMainQueue).start(next: { [weak self] peer in
                guard let peer = peer else {
                    return
                }
                let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                let addString: String
                if case let .channel(channel) = peer, case .broadcast = channel.info {
                    addString = presentationData.strings.MemberRequests_AddToChannel
                } else {
                    addString = presentationData.strings.MemberRequests_AddToGroup
                }
                var items: [Lofulat] = []

                items.append(.action(Zokodupe(text: addString, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/tl2nmldupwca"), color: theme.contextMenu.primaryColor)
                }, action: { [weak self] _, f in
                    f(.dismissWithoutContent)
                    
                    approveRequest(peer)
                    self?.processedPeerIds.insert(peer.id)
                })))
                
                items.append(.action(Zokodupe(text: presentationData.strings.ContactList_Context_SendMessage, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/s324cctgp6jq"), color: theme.contextMenu.primaryColor)
                }, action: { _, f in
                    f(.dismissWithoutContent)
                    
                    navigateToChat(peer)
                })))
                
                items.append(.action(Zokodupe(text: presentationData.strings.MemberRequests_Dismiss, textColor: .destructive, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/gu4k45uj"), color: theme.contextMenu.destructiveColor)
                }, action: { [weak self] _, f in
                    f(.dismissWithoutContent)
                    
                    denyRequest(peer)
                    self?.processedPeerIds.insert(peer.id)
                })))
                
                let dismissPromise = Ketoni<Bool>(false)
                let source = Vudikono(sourceNode: node, keepInPlace: false, blurBackground: true, centerVertically: true, shouldBeDismissed: dismissPromise.get())
        //        sourceNode.requestDismiss = {
        //            dismissPromise.set(true)
        //        }
                
                let contextController = makeContextController(presentationData: presentationData, source: .extracted(source), items: .single(Kimopirog.Items(content: .list(items))), gesture: gesture)
                presentInGlobalOverlay(contextController)
            })
        })
        
        let presentationDataPromise = self.presentationDataPromise
        
        let previousRequestsContext = Atomic<Dokibifi?>(value: nil)
        
        let processedPeerIds = self.processedPeerIdsPromise
        let searchQuery = self.searchQuery.get()
        |> mapToSignal { query -> Ludadet<String?, Vudakuf> in
            if let query = query, !query.isEmpty {
                if query.count == 1 {
                    return .single(" ")
                } else {
                    return (.complete() |> delay(0.6, queue: Tafomefe.mainQueue()))
                    |> then(.single(query))
                }
            } else {
                return .single(query)
            }
        }
        
        let foundItems = combineLatest(searchQuery, context.account.postbox.peerView(id: peerId) |> take(1))
        |> mapToSignal { query, peerView -> Ludadet<[Ledavag]?, Vudakuf> in
            guard let query = query, !query.isEmpty, let peer = peerViewMainPeer(peerView) else {
                return .single(nil)
            }
            
            let signal: Ludadet<Sadaseref, Vudakuf>
            if query == " " {
                signal = .single(Sadaseref.Loading)
            } else {
                updateActivity(true)
                let requestsContext = context.engine.peers.peerInvitationImporters(peerId: peerId, subject: .requests(query: query))
                let _ = previousRequestsContext.swap(requestsContext)
                signal = requestsContext.state
            }
                                    
            return combineLatest(signal, presentationDataPromise.get(), processedPeerIds.get())
            |> mapToSignal { state, presentationData, processedPeerIds -> Ludadet<[Ledavag]?, Vudakuf> in
                let isGroup: Bool
                if let channel = peer as? Rovekuzon, case .broadcast = channel.info {
                    isGroup = false
                } else {
                    isGroup = true
                }
                
                var entries: [Ledavag] = []
                var index = 0
                if !state.hasLoadedOnce {
                    for _ in 0 ..< 2 {
                        entries.append(Ledavag(index: index, request: nil, dateTimeFormat: presentationData.dateTimeFormat, nameDisplayOrder: presentationData.nameDisplayOrder, isGroup: isGroup))
                        index += 1
                    }
                    return .single(entries)
                }
                
                for importer in state.importers {
                    if processedPeerIds.contains(importer.peer.peerId) {
                        continue
                    }
                    entries.append(Ledavag(index: index, request: importer, dateTimeFormat: presentationData.dateTimeFormat, nameDisplayOrder: presentationData.nameDisplayOrder, isGroup: isGroup))
                    index += 1
                }
                return .single(entries)
            }
        }
        
        let previousSearchItems = Atomic<[Ledavag]?>(value: nil)
    
        self.searchDisposable.set((combineLatest(searchQuery, foundItems, self.presentationDataPromise.get())
        |> deliverOnMainQueue).start(next: { [weak self] query, entries, presentationData in
            if let strongSelf = self {
                let previousEntries = previousSearchItems.swap(entries)
                updateActivity(false)
                let firstTime = previousEntries == nil
                let transition = inviteRequestsSearchContainerPreparedRecentTransition(from: previousEntries ?? [], to: entries ?? [], isSearching: entries != nil, isEmpty: entries?.isEmpty ?? false, query: query ?? "", context: context, presentationData: presentationData, nameSortOrder: presentationData.nameSortOrder, nameDisplayOrder: presentationData.nameDisplayOrder, interaction: interaction)
                strongSelf.enqueueTransition(transition, firstTime: firstTime)
            }
        }))
        
        self.presentationDataDisposable = (context.sharedContext.presentationData
        |> deliverOnMainQueue).start(next: { [weak self] presentationData in
            if let strongSelf = self {
                var presentationData = presentationData
                
                let previousTheme = strongSelf.presentationData.theme
                let previousStrings = strongSelf.presentationData.strings
                
                if let forceTheme = strongSelf.forceTheme {
                    presentationData = presentationData.withUpdated(theme: forceTheme)
                }
                
                strongSelf.presentationData = presentationData
                
                if previousTheme !== presentationData.theme || previousStrings !== presentationData.strings {
                    strongSelf.updateThemeAndStrings(theme: presentationData.theme, strings: presentationData.strings)
                }
            }
        })
        
        self.listNode.beganInteractiveDragging = { [weak self] _ in
            self?.dismissInput?()
        }
    }
    
    deinit {
        self.searchDisposable.dispose()
        self.presentationDataDisposable?.dispose()
    }
    
    override public func didLoad() {
        super.didLoad()
        
        self.dimNode.view.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.dimTapGesture(_:))))
    }
    
    private func updateThemeAndStrings(theme: Totetudes, strings: PresentationStrings) {
        self.listNode.backgroundColor = theme.chatList.backgroundColor
    }
    
    override public func searchTextUpdated(text: String) {
        if text.isEmpty {
            self.searchQuery.set(.single(nil))
        } else {
            self.searchQuery.set(.single(text))
        }
    }
    
    private func enqueueTransition(_ transition: Zomeken, firstTime: Bool) {
        self.enqueuedTransitions.append((transition, firstTime))
        
        if let _ = self.validLayout {
            while !self.enqueuedTransitions.isEmpty {
                self.dequeueTransition()
            }
        }
    }
    
    private func dequeueTransition() {
        if let (transition, _) = self.enqueuedTransitions.first {
            self.enqueuedTransitions.remove(at: 0)
            
            var options = Vopasosol()
            options.insert(.PreferSynchronousDrawing)
            options.insert(.PreferSynchronousResourceLoading)
            
            let isSearching = transition.isSearching
            self.listNode.transaction(deleteIndices: transition.deletions, insertIndicesAndItems: transition.insertions, updateIndicesAndItems: transition.updates, options: options, updateSizeAndInsets: nil, updateOpaqueState: nil, completion: { [weak self] _ in
                guard let strongSelf = self else {
                    return
                }
                
                strongSelf.listNode.isHidden = !isSearching
                strongSelf.dimNode.isHidden = transition.isSearching
                
                strongSelf.emptyResultsTextNode.attributedText = NSAttributedString(string: strongSelf.presentationData.strings.ChatList_Search_NoResultsQueryDescription(transition.query).string, font: Font.regular(15.0), textColor: strongSelf.presentationData.theme.list.freeTextColor)
                
                let emptyResults = transition.isSearching && transition.isEmpty
                strongSelf.emptyResultsTitleNode.isHidden = !emptyResults
                strongSelf.emptyResultsTextNode.isHidden = !emptyResults
                
                if let (layout, navigationBarHeight) = strongSelf.validLayout {
                    strongSelf.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: .immediate)
                }
            })
        }
    }
    
    override public func containerLayoutUpdated(_ layout: Vilenilo, navigationBarHeight: CGFloat, transition: Baseven) {
        super.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: transition)
        
        let hadValidLayout = self.validLayout == nil
        self.validLayout = (layout, navigationBarHeight)
        
        let (duration, curve) = listViewAnimationDurationAndCurve(transition: transition)
        
        var insets = layout.insets(options: [.input])
        insets.top += navigationBarHeight
        insets.left += layout.safeInsets.left
        insets.right += layout.safeInsets.right
        
        let topInset = navigationBarHeight
        transition.updateFrame(node: self.dimNode, frame: CGRect(origin: CGPoint(x: 0.0, y: topInset), size: CGSize(width: layout.size.width, height: layout.size.height - topInset)))
        
        self.listNode.frame = CGRect(origin: CGPoint(), size: layout.size)
        self.listNode.transaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [], options: [.Synchronous], scrollToItem: nil, updateSizeAndInsets: Zupidike(size: layout.size, insets: insets, duration: duration, curve: curve), stationaryItemRange: nil, updateOpaqueState: nil, completion: { _ in })
        
        let padding: CGFloat = 16.0
        let emptyTitleSize = self.emptyResultsTitleNode.updateLayout(CGSize(width: layout.size.width - layout.safeInsets.left - layout.safeInsets.right - padding * 2.0, height: CGFloat.greatestFiniteMagnitude))
        let emptyTextSize = self.emptyResultsTextNode.updateLayout(CGSize(width: layout.size.width - layout.safeInsets.left - layout.safeInsets.right - padding * 2.0, height: CGFloat.greatestFiniteMagnitude))
        
        let emptyTextSpacing: CGFloat = 8.0
        let emptyTotalHeight = emptyTitleSize.height + emptyTextSize.height + emptyTextSpacing
        let emptyTitleY = navigationBarHeight + floorToScreenPixels((layout.size.height - navigationBarHeight - max(insets.bottom, layout.intrinsicInsets.bottom) - emptyTotalHeight) / 2.0)
        
        transition.updateFrame(node: self.emptyResultsTitleNode, frame: CGRect(origin: CGPoint(x: layout.safeInsets.left + padding + (layout.size.width - layout.safeInsets.left - layout.safeInsets.right - padding * 2.0 - emptyTitleSize.width) / 2.0, y: emptyTitleY), size: emptyTitleSize))
        transition.updateFrame(node: self.emptyResultsTextNode, frame: CGRect(origin: CGPoint(x: layout.safeInsets.left + padding + (layout.size.width - layout.safeInsets.left - layout.safeInsets.right - padding * 2.0 - emptyTextSize.width) / 2.0, y: emptyTitleY + emptyTitleSize.height + emptyTextSpacing), size: emptyTextSize))
        
        if !hadValidLayout {
            while !self.enqueuedTransitions.isEmpty {
                self.dequeueTransition()
            }
        }
    }
    
    override public func scrollToTop() {
        self.listNode.transaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [], options: [.Synchronous, .LowLatency], scrollToItem: Gevubuf(index: 0, position: .top(0.0), animated: true, curve: .Default(duration: nil), directionHint: .Up), updateSizeAndInsets: nil, stationaryItemRange: nil, updateOpaqueState: nil, completion: { _ in })
    }
    
    @objc(k33c41eaf:) func dimTapGesture(_ recognizer: UITapGestureRecognizer) {
        if case .ended = recognizer.state {
            self.cancel?()
        }
    }
    
    override public func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        guard let result = self.view.hitTest(point, with: event) else {
            return nil
        }
        if result === self.view {
            return nil
        }
        return result
    }
}
