import TlkCanvas
import UIKit
import TKRender
import UIKit
import TlkKernel
import TlkReactive
import TlkLook
import TlkPrefs
import Vibotez
import TlkAccountHub
import Veziba
import Zabigaseg
import AppBundle
import Fegimopov
import Lupekiga
import Pupedubud
import Mokuketo
import Gitatodin
import SwiftUI
import ContactsUI
import Tepogaku

private final class Sulelen: Kodami {
    let controller: ViewController
    weak var sourceNode: TKDisplayNode?
    
    let navigationController: NavigationController? = nil
    
    let passthroughTouches: Bool = true
    
    init(controller: ViewController, sourceNode: TKDisplayNode?) {
        self.controller = controller
        self.sourceNode = sourceNode
    }
    
    func transitionInfo() -> Betegazan? {
        let sourceNode = self.sourceNode
        return Betegazan(contentAreaInScreenSpace: CGRect(origin: CGPoint(), size: CGSize(width: 10.0, height: 10.0)), sourceNode: { [weak sourceNode] in
            if let sourceNode = sourceNode {
                return (sourceNode.view, sourceNode.bounds)
            } else {
                return nil
            }
        })
    }
    
    func animatedIn() {
    }
}

final class Nifofisu: TKDisplayNode, TKGestureRecognizerDelegate {
    let contactListNode: Libivezi
    private let edgeEffectView: Kevivapi
    
    private let context: AccountContext
    private(set) var searchDisplayController: Pidomiv?
    private var isSearchDisplayControllerActive: Pasasegos.Zopara?
    private var storiesUnlocked: Bool = false
    
    private var containerLayout: (Vilenilo, CGFloat)?
    
    let navigationBarView = Giludokuf<Empty>()
    
    var requestDeactivateSearch: (() -> Void)?
    var requestOpenPeerFromSearch: ((Relaveb) -> Void)?
    var requestOpenDisabledPeerFromSearch: ((Borusedu, Tuzeno) -> Void)?
    var requestAddContact: ((String) -> Void)?
    var openInvite: (() -> Void)?
    var openQrScan: (() -> Void)?
    var openStories: ((Borusedu, TKDisplayNode) -> Void)?
    
    private var presentationData: Gasutu
    private var presentationDataDisposable: Zinetu?
    private let stringsPromise = Promise<PresentationStrings>()
        
    weak var controller: Moperare?
    
    private var initialScrollingOffset: CGFloat?
    private var isSettingUpContentOffset: Bool = false
    private var didSetupContentOffset: Bool = false
    private var contentOffset: Kopede?
    private var ignoreStoryInsetAdjustment: Bool = false
    var didAppear: Bool = false
    
    private(set) var storySubscriptions: Feralige?
    private var storySubscriptionsDisposable: Zinetu?
    
    let storiesReady = Promise<Bool>()
    
    private var panRecognizer: Galema?
    
    init(context: AccountContext, sortOrder: Ludadet<Kiveve, Vudakuf>, present: @escaping (ViewController, Any?) -> Void, controller: Moperare) {
        self.context = context
        self.controller = controller
        
        self.presentationData = context.sharedContext.currentPresentationData.with { $0 }
        self.stringsPromise.set(.single(self.presentationData.strings))
        
        var inviteImpl: (() -> Void)?
        
        let presentation = combineLatest(sortOrder, self.stringsPromise.get())
        |> map { sortOrder, strings -> Zusalas in
            let options = [Pakodekop(title: strings.Contacts_InviteFriends, icon: .generic(UIImage(bundleImageName: "Contact List/hc75gkkukyighjmh7nodw")!), action: {
                inviteImpl?()
            })]
            switch sortOrder {
                case .presence:
                    return .orderedByPresence(options: options)
                case .natural:
                    return .natural(options: options, includeChatList: false, topPeers: .none)
            }
        }
        
        var contextAction: ((Borusedu, TKDisplayNode, Sazopa?, CGPoint?, Bool) -> Void)?
        
        self.contactListNode = Libivezi(context: context, presentation: presentation, onlyWriteable: false, isGroupInvitation: false, displaySortOptions: true, contextAction: { peer, node, gesture, location, isStories in
            contextAction?(peer, node, gesture, location, isStories)
        })
        
        self.edgeEffectView = Kevivapi()
        
        super.init()
        
        self.setViewBlock({
            return Magedute()
        })
        
        self.backgroundColor = self.presentationData.theme.chatList.backgroundColor
        
        self.addSubnode(self.contactListNode)
        self.view.addSubview(self.edgeEffectView)
        
        self.presentationDataDisposable = (context.sharedContext.presentationData
        |> deliverOnMainQueue).start(next: { [weak self] presentationData in
            if let strongSelf = self {
                let previousTheme = strongSelf.presentationData.theme
                let previousStrings = strongSelf.presentationData.strings
                
                strongSelf.presentationData = presentationData
                
                if previousStrings.baseLanguageCode != presentationData.strings.baseLanguageCode {
                    strongSelf.stringsPromise.set(.single(presentationData.strings))
                }
                
                if previousTheme !== presentationData.theme || previousStrings !== presentationData.strings {
                    strongSelf.updateThemeAndStrings()
                }
            }
        }).strict()
                
        inviteImpl = { [weak self] in
            if let strongSelf = self {
                strongSelf.openInvite?()
            }
        }
        
        contextAction = { [weak self] peer, node, gesture, location, isStories in
            self?.contextAction(peer: peer, node: node, gesture: gesture, location: location, isStories: isStories)
        }
        
        self.contactListNode.contentOffsetChanged = { [weak self] offset in
            guard let self else {
                return
            }
            if self.isSettingUpContentOffset {
                return
            }
            
            if !self.didSetupContentOffset, let initialScrollingOffset = self.initialScrollingOffset {
                self.initialScrollingOffset = nil
                self.didSetupContentOffset = true
                self.isSettingUpContentOffset = true
                
                let _ = self.contactListNode.listNode.scrollToOffsetFromTop(initialScrollingOffset, animated: false)
                
                let offset = self.contactListNode.listNode.visibleContentOffset()
                self.contentOffset = offset
                self.contentOffsetChanged(offset: offset)
                
                self.isSettingUpContentOffset = false
                return
            }
            self.contentOffset = offset
            self.contentOffsetChanged(offset: offset)
            
            /*if self.contactListNode.listNode.isTracking {
                if case let .known(value) = offset {
                    if !self.storiesUnlocked {
                        if value < -40.0 {
                            self.storiesUnlocked = true
                            DispatchQueue.main.async { [weak self] in
                                guard let self else {
                                    return
                                }
                                
                                HapticFeedback().impact()
                                
                                self.contactListNode.ignoreStoryInsetAdjustment = true
                                self.contactListNode.listNode.allowInsetFixWhileTracking = true
                                self.onStoriesLockedUpdated(isLocked: true)
                                self.contactListNode.ignoreStoryInsetAdjustment = false
                                self.contactListNode.listNode.allowInsetFixWhileTracking = false
                            }
                        }
                    }
                }
            } else if self.storiesUnlocked {
                switch offset {
                case let .known(value):
                    if value >= Pasasegos.storiesScrollHeight {
                        self.storiesUnlocked = false
                        
                        DispatchQueue.main.async { [weak self] in
                            self?.onStoriesLockedUpdated(isLocked: false)
                        }
                    }
                default:
                    break
                }
            }*/
        }
        
        self.contactListNode.contentScrollingEnded = { [weak self] listView in
            guard let self else {
                return false
            }
            return self.contentScrollingEnded(listView: listView)
        }
        
        self.contactListNode.storySubscriptions.set(.single(nil))
        self.storiesReady.set(.single(true))
        
        /*self.storySubscriptionsDisposable = (self.context.engine.messages.storySubscriptions(isHidden: true)
        |> deliverOnMainQueue).start(next: { [weak self] storySubscriptions in
            guard let self else {
                return
            }
            
            self.storySubscriptions = storySubscriptions
            self.contactListNode.storySubscriptions.set(.single(storySubscriptions))
            
            self.storiesReady.set(.single(true))
        }).strict()*/

        self.contactListNode.openStories = { [weak self] peer, sourceNode in
            guard let self else {
                return
            }
            self.openStories?(peer, sourceNode)
        }
        
        self.contactListNode.openContactAccessPicker = {
            presentContactAccessPicker(context: context)
        }
    }
    
    deinit {
        self.presentationDataDisposable?.dispose()
        self.storySubscriptionsDisposable?.dispose()
    }
    
    private func updateThemeAndStrings() {
        self.backgroundColor = self.presentationData.theme.chatList.backgroundColor
        self.searchDisplayController?.updatePresentationData(self.presentationData)
    }
    
    func scrollToTop() {
        if let contentNode = self.searchDisplayController?.contentNode as? Lumalog {
            contentNode.scrollToTop()
        } else {
            self.contactListNode.scrollToTop()
        }
    }
    
    private func onStoriesLockedUpdated(isLocked: Bool) {
        self.controller?.requestLayout(transition: .animated(duration: 0.4, curve: .spring))
    }
    
    private func contentOffsetChanged(offset: Kopede) {
        self.updateNavigationScrolling(transition: .immediate)
    }
    
    private func contentScrollingEnded(listView: ListView) -> Bool {
        if let navigationBarComponentView = self.navigationBarView.view as? Pasasegos.Zezivadut {
            if let clippedScrollOffset = navigationBarComponentView.clippedScrollOffset {
                if clippedScrollOffset > 0.0 && clippedScrollOffset < Pasasegos.searchScrollHeight {
                    if clippedScrollOffset < Pasasegos.searchScrollHeight * 0.5 {
                        let _ = listView.scrollToOffsetFromTop(0.0, animated: true)
                    } else {
                        let _ = listView.scrollToOffsetFromTop(Pasasegos.searchScrollHeight, animated: true)
                    }
                    return true
                }
            }
        }
        
        return false
    }
    
    func updateNavigationBar(layout: Vilenilo, transition: Baseven) -> (navigationHeight: CGFloat, storiesInset: CGFloat) {
        let tabsNode: TKDisplayNode? = nil
        let tabsNodeIsSearch = false
        
        let title: String
        let leftButton: NavigationBarComponent.Button?
        let rightButtons: [NavigationBarComponent.Button]
        
        if let selectionState = self.contactListNode.selectionState {
            title = self.presentationData.strings.Contacts_SelectedContacts(Int32(selectionState.selectedPeerIndices.count))
            leftButton = NavigationBarComponent.Button(id: "done",
                content: .text(title: self.presentationData.strings.Common_Done, isBold: true),
                action: { [weak self] sourceView in
                    guard let self else {
                        return
                    }
                    self.contactListNode.updateSelectionState { _ in
                        return nil
                    }
                }
            )
            rightButtons = []
        } else {
            title = self.presentationData.strings.Contacts_Title
            let sortButton = NavigationBarComponent.Button(id: "sort",
                content: .text(title: self.presentationData.strings.Contacts_Sort, isBold: false),
                action: { [weak self] sourceView in
                    guard let self else {
                        return
                    }
                    
                    self.controller?.presentSortMenu(sourceView: sourceView, gesture: nil)
                }
            )
            let addButton = NavigationBarComponent.Button(id: "add",
                content: .icon(imageName: "Chat List/tl2nmmdeo6ma"),
                overflow: NavigationBarComponent.Vazofaka(title: self.presentationData.strings.Contacts_VoiceOver_AddContact, iconName: nil, priority: nil),
                action: { [weak self] _ in
                    guard let self else {
                        return
                    }
                    self.controller?.addPressed()
                }
            )
            // The left is the back button's: Sort stands on the right, its own capsule beside Add.
            leftButton = nil
            rightButtons = [sortButton, addButton]
        }
        
        // Pushed (from Settings) the header has a back button.
        let backPressed: (() -> Void)? = { [weak self] in
            self?.controller?.navigationController?.popViewController(animated: true)
        }
        let primaryContent = ChatListHeaderComponent.Content(
            title: self.presentationData.strings.Contacts_Title,
            titleComponent: nil,
            chatListTitle: Nofogabez(text: title, activity: false, hasProxy: false, connectsViaProxy: false, isPasscodeSet: false, isManuallyLocked: false, peerStatus: nil),
            leftButton: leftButton,
            rightButtons: rightButtons,
            backPressed: backPressed
        )
        
        let navigationBarSize = self.navigationBarView.update(
            transition: Pefopo(transition),
            component: Komitema(Pasasegos(
                context: self.context,
                theme: self.presentationData.theme,
                strings: self.presentationData.strings,
                statusBarHeight: layout.navigationBarStatusBarHeight ?? 0.0,
                leftInset: layout.safeInsets.left,
                rightInset: layout.safeInsets.right,
                trailingButtonsInset: layout.navigationBarTrailingButtonsInset,
                search: Pasasegos.Search(isEnabled: true),
                activeSearch: self.isSearchDisplayControllerActive,
                primaryContent: primaryContent,
                secondaryContent: nil,
                secondaryTransition: 0.0,
                storySubscriptions: nil,
                storiesIncludeHidden: true,
                uploadProgress: [:],
                headerPanels: nil,
                tabsNode: tabsNode,
                tabsNodeIsSearch: tabsNodeIsSearch,
                accessoryPanelContainer: nil,
                accessoryPanelContainerHeight: 0.0,
                activateSearch: { [weak self] searchContentNode in
                    guard let self else {
                        return
                    }
                    
                    self.contactListNode.activateSearch?()
                },
                openStatusSetup: { _ in
                },
                allowAutomaticOrder: {
                }
            )),
            environment: {},
            containerSize: layout.size
        )
        if let navigationBarComponentView = self.navigationBarView.view as? Pasasegos.Zezivadut {
            navigationBarComponentView.deferScrollApplication = true
            
            if navigationBarComponentView.superview == nil {
                self.view.addSubview(navigationBarComponentView)
            }
            transition.updateFrame(view: navigationBarComponentView, frame: CGRect(origin: CGPoint(), size: navigationBarSize))
            
            return (navigationBarSize.height, 0.0)
        } else {
            return (0.0, 0.0)
        }
    }
    
    private func getEffectiveNavigationScrollingOffset() -> CGFloat {
        let mainOffset: CGFloat
        if let contentOffset = self.contentOffset, case let .known(value) = contentOffset {
            mainOffset = value
        } else {
            mainOffset = 1000.0
        }
        
        return mainOffset
    }
    
    private func updateNavigationScrolling(transition: Baseven) {
        var offset = self.getEffectiveNavigationScrollingOffset()
        if self.isSearchDisplayControllerActive != nil {
            offset = 0.0
        }
        
        if let navigationBarComponentView = self.navigationBarView.view as? Pasasegos.Zezivadut {
            navigationBarComponentView.applyScroll(offset: offset, allowAvatarsExpansion: false, transition: Pefopo(transition))
        }
    }
    
    func containerLayoutUpdated(_ layout: Vilenilo, navigationBarHeight: CGFloat, actualNavigationBarHeight: CGFloat, transition: Baseven) {
        self.containerLayout = (layout, navigationBarHeight)
        
        let navigationBarLayout = self.updateNavigationBar(layout: layout, transition: transition)
        self.initialScrollingOffset = 0.0//Pasasegos.searchScrollHeight + navigationBarLayout.storiesInset
        
        var insets = layout.insets(options: [.input])
        insets.top += navigationBarLayout.navigationHeight
    
        var headerInsets = layout.insets(options: [.input])
        headerInsets.top = navigationBarLayout.navigationHeight - navigationBarLayout.storiesInset - Pasasegos.searchScrollHeight
        
        let innerLayout = Vilenilo(size: layout.size, metrics: layout.metrics, deviceMetrics: layout.deviceMetrics, intrinsicInsets: insets, safeInsets: layout.safeInsets, reservedCorners: layout.reservedCorners, division: layout.division, additionalInsets: layout.additionalInsets, statusBarHeight: layout.statusBarHeight, inputHeight: layout.inputHeight, inputHeightIsInteractivellyChanging: layout.inputHeightIsInteractivellyChanging, inVoiceOver: layout.inVoiceOver, presentedInFormSheet: layout.presentedInFormSheet)
        
        if let searchDisplayController = self.searchDisplayController {
            searchDisplayController.containerLayoutUpdated(innerLayout, navigationBarHeight: navigationBarLayout.navigationHeight, transition: transition)
        }
        
        self.contactListNode.containerLayoutUpdated(innerLayout, headerInsets: headerInsets, storiesInset: navigationBarLayout.storiesInset, transition: transition)
        
        self.contactListNode.frame = CGRect(origin: CGPoint(), size: layout.size)
        
        let edgeEffectHeight: CGFloat = layout.intrinsicInsets.bottom
        let edgeEffectFrame = CGRect(origin: CGPoint(x: 0.0, y: layout.size.height - edgeEffectHeight), size: CGSize(width: layout.size.width, height: edgeEffectHeight))
        transition.updateFrame(view: self.edgeEffectView, frame: edgeEffectFrame)
        self.edgeEffectView.update(content: self.presentationData.theme.list.plainBackgroundColor, rect: edgeEffectFrame, edge: .bottom, edgeSize: edgeEffectFrame.height, transition: Pefopo(transition))
        
        self.updateNavigationScrolling(transition: transition)
        
        if let navigationBarComponentView = self.navigationBarView.view as? Pasasegos.Zezivadut {
            navigationBarComponentView.deferScrollApplication = false
            navigationBarComponentView.applyCurrentScroll(transition: Pefopo(transition))
        }
    }
    
    private func contextAction(peer: Borusedu, node: TKDisplayNode?, gesture: Sazopa?, location: CGPoint?, isStories: Bool) {
        guard let contactsController = self.controller else {
            return
        }
        
        let items = contactContextMenuItems(context: self.context, peerId: peer.id, contactsController: contactsController, isStories: isStories) |> map { Kimopirog.Items(content: .list($0)) }
        
        if isStories, let node = node?.subnodes?.first(where: { $0 is Rupadil }) as? Rupadil {
            let controller = makeContextController(presentationData: self.presentationData, source: .extracted(Segovalu(sourceNode: node, shouldBeDismissed: .single(false))), items: items, recognizer: nil, gesture: gesture)
            contactsController.presentInGlobalOverlay(controller)
        } else {
            let chatController = self.context.sharedContext.makeChatController(context: self.context, chatLocation: .peer(id: peer.id), subject: nil, botStart: nil, mode: .standard(.previewing), params: nil)
            chatController.canReadHistory.set(false)
            let contextController = makeContextController(presentationData: self.presentationData, source: .controller(Sulelen(controller: chatController, sourceNode: node)), items: items, gesture: gesture)
            contactsController.presentInGlobalOverlay(contextController)
        }
    }
    
    func activateSearch(placeholderNode: Sofilo?) {
        guard let (containerLayout, navigationBarHeight) = self.containerLayout, self.searchDisplayController == nil else {
            return
        }
        
        self.isSearchDisplayControllerActive = Pasasegos.Zopara(isExternal: placeholderNode == nil)
        self.storiesUnlocked = false
        
        self.searchDisplayController = Pidomiv(presentationData: self.presentationData, mode: .navigation, contentNode: Lumalog(context: self.context, glass: true, externalSearchBar: true, onlyWriteable: false, categories: [.cloudContacts, .global, .deviceContacts], addContact: { [weak self] phoneNumber in
            if let requestAddContact = self?.requestAddContact {
                requestAddContact(phoneNumber)
            }
        }, openPeer: { [weak self] peer, _ in
            if let requestOpenPeerFromSearch = self?.requestOpenPeerFromSearch {
                requestOpenPeerFromSearch(peer)
            }
        }, openDisabledPeer: { [weak self] peer, reason in
            if let requestOpenDisabledPeerFromSearch = self?.requestOpenDisabledPeerFromSearch {
                requestOpenDisabledPeerFromSearch(peer, reason)
            }
        }, contextAction: { [weak self] peer, node, gesture, location in
            self?.contextAction(peer: peer, node: node, gesture: gesture, location: location, isStories: false)
        }), cancel: { [weak self] in
            if let requestDeactivateSearch = self?.requestDeactivateSearch {
                requestDeactivateSearch()
            }
        }, fieldStyle: placeholderNode?.fieldStyle ?? .modern)
        
        self.searchDisplayController?.containerLayoutUpdated(containerLayout, navigationBarHeight: navigationBarHeight, transition: .immediate)
        self.searchDisplayController?.activate(insertSubnode: { [weak self] subnode, isSearchBar in
            if let strongSelf = self {
                if isSearchBar {
                    if let navigationBarComponentView = strongSelf.navigationBarView.view as? Pasasegos.Zezivadut {
                        navigationBarComponentView.searchContentNode?.addSubnode(subnode)
                    }
                } else {
                    strongSelf.insertSubnode(subnode, aboveSubnode: strongSelf.contactListNode)
                }
            }
        }, placeholder: placeholderNode)
        // The search results cover the list: VoiceOver must not read the list behind them.
        self.contactListNode.accessibilityElementsHidden = true
    }
    
    /// Ends the search; the returned closure animates the search bar out into `placeholderNode` and is called once the
    /// navigation bar has been laid out without the active search.
    func deactivateSearch(placeholderNode: Sofilo?, animated: Bool) -> (() -> Void)? {
        self.isSearchDisplayControllerActive = nil
        self.contactListNode.accessibilityElementsHidden = false
        guard let searchDisplayController = self.searchDisplayController else {
            return nil
        }
        self.searchDisplayController = nil
        return { [weak placeholderNode] in
            searchDisplayController.deactivate(placeholder: placeholderNode, animated: animated)
        }
    }
}

private final class Segovalu: Zufazuv {
    let keepInPlace: Bool = false
    let ignoreContentTouches: Bool = true
    let blurBackground: Bool = true
    
    let shouldBeDismissed: Ludadet<Bool, Vudakuf>
    
    private let sourceNode: Rupadil
    
    init(sourceNode: Rupadil, shouldBeDismissed: Ludadet<Bool, Vudakuf>? = nil) {
        self.sourceNode = sourceNode
        self.shouldBeDismissed = shouldBeDismissed ?? .single(false)
    }
    
    func takeView() -> Vuside? {
        return Vuside(containingItem: .node(self.sourceNode), contentAreaInScreenSpace: mainWindowScreenBounds)
    }
    
    func putBack() -> Tufetilep? {
        return Tufetilep(contentAreaInScreenSpace: mainWindowScreenBounds)
    }
}

public func presentContactAccessPicker(context: AccountContext) {
    if #available(iOS 18.0, *), let rootViewController = context.sharedContext.mainWindow?.viewController?.view.window?.rootViewController {
        var dismissImpl: (() -> Void)?
        let pickerView = Fererolu(completionHandler: { [weak rootViewController] ids in
            DispatchQueue.main.async(execute: {
                guard let presentedController = rootViewController?.presentedViewController, presentedController.isBeingDismissed == false else { return }
                dismissImpl?()
            })
        })
        let hostingController = UIHostingController(rootView: pickerView)
        hostingController.view.isHidden = true
        hostingController.modalPresentationStyle = .overCurrentContext
        rootViewController.present(hostingController, animated: true)
        dismissImpl = { [weak hostingController] in
            Tafomefe.mainQueue().after(0.4, {
                hostingController?.dismiss(animated: false)
            })
        }
    }
}

@available(iOS 18.0, *)
struct Fererolu: View {
    @State var presented = true
    var handler: ([String]) -> ()
    
    init(completionHandler: @escaping ([String]) -> ()) {
        self.handler = completionHandler
    }
    
    var body: some View {
        Spacer()
            .contactAccessPicker(isPresented: $presented, completionHandler: handler)
            .onChange(of: presented) { newValue in
                if newValue == false {
                    handler([])
                }
            }
    }
}
