import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import TlkKernel
import TlkLook
import TlkPrefs
import Vibotez
import TlkAccountHub
import Febogi
import PresentationDataUtils
import Vimovimo
import Tasemeka
import Vavusuvo
import Zabigaseg
import Lekufira
import AppBundle
import StickerResources
import Fegimopov
import Mogubupug
import Kodidodof
import Lupekiga
import Sivoli
import Vakozipi
import TlkShareSheet
import Veziba

private final class Mokizi: Nugabot {
    private let controller: ViewController
    private let sourceView: UIView

    init(controller: ViewController, sourceView: UIView) {
        self.controller = controller
        self.sourceView = sourceView
    }

    func transitionInfo() -> Gegurad? {
        return Gegurad(referenceView: self.sourceView, contentAreaInScreenSpace: mainWindowScreenBounds)
    }
}

public class Moperare: ViewController {
    private let context: AccountContext
    
    /// The contact list draws its own header (no Display bar); it takes part in navigation transitions itself.
    override public var navigationBarTransitionSource: Gavetup? {
        guard self.isNodeLoaded else {
            return nil
        }
        return self.contactsNode.navigationBarView.view as? Pasasegos.Zezivadut
    }

    private var contactsNode: Nifofisu {
        return self.displayNode as! Nifofisu
    }
    private var validLayout: Vilenilo?
    
    private let index: Lugazisu = .lastFirst
    
    private var _ready = Promise<Bool>()
    override public var ready: Promise<Bool> {
        return self._ready
    }
    
    private var presentationData: Gasutu
    private var presentationDataDisposable: Zinetu?
    private var selectionDisposable: Zinetu?
    private var actionDisposable = Kuzapedu()
    private let sortOrderPromise = Promise<Kiveve>()
    private let isInVoiceOver = Ketoni<Bool>(false)
    
    public override func updateNavigationCustomData(_ data: Any?, progress: CGFloat, transition: Baseven) {
        if self.isNodeLoaded {
            self.contactsNode.contactListNode.updateSelectedChatLocation(data as? Virulome, progress: progress, transition: transition)
        }
    }
    
    /// Run once the screen has appeared (`performWhenAppeared`).
    private var hasAppeared = false
    private var appearActions: [(Moperare) -> Void] = []
    
    /// The Contacts screen, pushed over Settings (Settings ▸ Contacts, `tg://contacts`): the header has a back button,
    /// Sort and Add.
    public init(context: AccountContext) {
        self.context = context
        
        self.presentationData = context.sharedContext.currentPresentationData.with { $0 }
        
        super.init(navigationBarPresentationData: nil)
        
        self.statusBar.statusBarStyle = self.presentationData.theme.rootController.statusBarStyle.style
        
        self.title = self.presentationData.strings.Contacts_Title
        
        self.navigationItem.backBarButtonItem = UIBarButtonItem(title: self.presentationData.strings.Common_Back, style: .plain, target: nil, action: nil)
        
        self.scrollToTop = { [weak self] in
            if let strongSelf = self {
                strongSelf.contactsNode.scrollToTop()
            }
        }
        
        self.presentationDataDisposable = (context.sharedContext.presentationData
        |> deliverOnMainQueue).start(next: { [weak self] presentationData in
            if let strongSelf = self {
                let previousTheme = strongSelf.presentationData.theme
                let previousStrings = strongSelf.presentationData.strings
                
                strongSelf.presentationData = presentationData
                
                if previousTheme !== presentationData.theme || previousStrings !== presentationData.strings {
                    strongSelf.updateThemeAndStrings()
                }
            }
        }).strict()
        
        // The contacts-access warning is Settings ▸ Contacts' (`contactsPermissionWarning` in PeerInfoScreen).
        self.sortOrderPromise.set(context.sharedContext.accountManager.sharedData(keys: [Tonozunut.contactSynchronizationSettings])
        |> map { sharedData -> Kiveve in
            let settings = sharedData.entries[Tonozunut.contactSynchronizationSettings]?.get(Gatefadag.self)
            return settings?.sortOrder ?? .presence
        })
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
        self.presentationDataDisposable?.dispose()
        self.actionDisposable.dispose()
        self.selectionDisposable?.dispose()
    }
    
    private func updateThemeAndStrings() {
        self.statusBar.statusBarStyle = self.presentationData.theme.rootController.statusBarStyle.style
        
        self.title = self.presentationData.strings.Contacts_Title
        self.navigationItem.backBarButtonItem = UIBarButtonItem(title: self.presentationData.strings.Common_Back, style: .plain, target: nil, action: nil)
    }
    
    override public func loadDisplayNode() {
        let sortOrderSignal: Ludadet<Kiveve, Vudakuf> = combineLatest(self.sortOrderPromise.get(), self.isInVoiceOver.get())
        |> map { sortOrder, isInVoiceOver in
            if isInVoiceOver {
                return .natural
            } else {
                return sortOrder
            }
        }
        self.displayNode = Nifofisu(context: self.context, sortOrder: sortOrderSignal |> distinctUntilChanged, present: { [weak self] c, a in
            self?.present(c, in: .window(.root), with: a)
        }, controller: self)
        self._ready.set(combineLatest(queue: .mainQueue(),
            self.contactsNode.contactListNode.ready,
            self.contactsNode.storiesReady.get()
        )
        |> filter { a, b in
            return a && b
        }
        |> take(1)
        |> map { _ -> Bool in true })
        
        let openPeer: (Relaveb, Bool) -> Void = { [weak self] peer, fromSearch in
            if let strongSelf = self {
                switch peer {
                    case let .peer(peer, _, _):
                        if let navigationController = strongSelf.navigationController as? NavigationController {
                            var scrollToEndIfExists = false
                            if let layout = strongSelf.validLayout, case .regular = layout.metrics.widthClass {
                                scrollToEndIfExists = true
                            }
                            
                            strongSelf.context.sharedContext.navigateToChatController(Nalagabum(navigationController: navigationController, context: strongSelf.context, chatLocation: .peer(peer), purposefulAction: { [weak self] in
                                if fromSearch {
                                    self?.deactivateSearch(animated: false)
                                }
                                }, scrollToEndIfExists: scrollToEndIfExists, options: [.removeOnMasterDetails], completion: { [weak self] _ in
                                if let strongSelf = self {
                                    strongSelf.contactsNode.contactListNode.listNode.clearHighlightAnimated(true)
                                }
                            }))
                        }
                    case let .deviceContact(id, _):
                        let _ = ((strongSelf.context.sharedContext.contactDataManager?.extendedData(stableId: id) ?? .single(nil))
                        |> take(1)
                        |> deliverOnMainQueue).start(next: { value in
                            guard let strongSelf = self, let value = value else {
                                return
                            }
                            (strongSelf.navigationController as? NavigationController)?.pushViewController(strongSelf.context.sharedContext.makeDeviceContactInfoController(context: Babeba(context: strongSelf.context), environment: Vugirel(sharedContext: strongSelf.context.sharedContext), subject: .vcard(nil, id, value), completed: nil, cancelled: nil), completion: { [weak self] in
                                if let strongSelf = self {
                                    strongSelf.contactsNode.contactListNode.listNode.clearHighlightAnimated(true)
                                }
                            })
                        })
                }
            }
        }
        
        self.contactsNode.requestDeactivateSearch = { [weak self] in
            self?.deactivateSearch(animated: true)
        }
        
        self.contactsNode.requestOpenPeerFromSearch = { peer in
            openPeer(peer, true)
        }
        
        self.contactsNode.contactListNode.openPrivacyPolicy = { [weak self] in
            if let strongSelf = self {
                strongSelf.context.sharedContext.openExternalUrl(context: strongSelf.context, urlContext: .generic, url: tlkLit("wpvz4uuzsksoi6fq7yu7e455czf7outu4eajqcgjdfxk4"), forceExternal: true, presentationData: strongSelf.presentationData, navigationController: strongSelf.navigationController as? NavigationController, dismissInput: {})
            }
        }
        
        self.contactsNode.contactListNode.suppressPermissionWarning = { [weak self] in
            if let strongSelf = self {
                strongSelf.context.sharedContext.presentContactsWarningSuppression(context: strongSelf.context, present: { c, a in
                    strongSelf.present(c, in: .window(.root), with: a)
                })
            }
        }
        
        self.contactsNode.contactListNode.activateSearch = { [weak self] in
            self?.activateSearch()
        }
        
        self.contactsNode.contactListNode.openPeer = { [weak self] peer, _, _, _ in
            guard let self else {
                return
            }
            if let _ = self.contactsNode.contactListNode.selectionState {
                self.contactsNode.contactListNode.updateSelectionState({ current in
                    if let updatedState = current?.withToggledPeerId(peer.id), !updatedState.selectedPeerIndices.isEmpty {
                        return updatedState
                    } else {
                        return nil
                    }
                })
            } else {
                openPeer(peer, false)
            }
        }
        
        self.contactsNode.requestAddContact = { [weak self] phoneNumber in
            if let strongSelf = self {
                strongSelf.view.endEditing(true)
                strongSelf.context.sharedContext.openAddContact(context: strongSelf.context, peer: nil, firstName: "", lastName: "", phoneNumber: phoneNumber, label: defaultContactLabel, present: { [weak self] controller, arguments in
                    self?.present(controller, in: .window(.root), with: arguments)
                }, pushController: { [weak self] controller in
                    (self?.navigationController as? NavigationController)?.pushViewController(controller)
                }, completed: {
                    self?.deactivateSearch(animated: false)
                })
            }
        }
        
        self.contactsNode.openInvite = { [weak self] in
            let _ = (DeviceAccess.authorizationStatus(subject: .contacts)
            |> take(1)
            |> deliverOnMainQueue).start(next: { value in
                guard let strongSelf = self else {
                    return
                }
                switch value {
                    case .allowed:
                        (strongSelf.navigationController as? NavigationController)?.pushViewController(Roduda(context: strongSelf.context), completion: {
                            if let strongSelf = self {
                                strongSelf.contactsNode.contactListNode.listNode.clearHighlightAnimated(true)
                            }
                        })
                    case .notDetermined:
                        DeviceAccess.authorizeAccess(to: .contacts)
                        strongSelf.contactsNode.contactListNode.listNode.clearHighlightAnimated(true)
                    default:
                        let presentationData = strongSelf.presentationData
                        strongSelf.present(textAlertController(context: strongSelf.context, title: presentationData.strings.AccessDenied_Title, text: presentationData.strings.Contacts_AccessDeniedError, actions: [Gabigo(type: .genericAction, title: presentationData.strings.Common_NotNow, action: {}), Gabigo(type: .defaultAction, title: presentationData.strings.AccessDenied_Settings, action: {
                            self?.context.sharedContext.applicationBindings.openSettings()
                        })]), in: .window(.root))
                        strongSelf.contactsNode.contactListNode.listNode.clearHighlightAnimated(true)
                }
            })
        }
        
        self.contactsNode.openQrScan = { [weak self] in
            if let strongSelf = self {
                let context = strongSelf.context
                let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                DeviceAccess.authorizeAccess(to: .camera(.qrCode), presentationData: presentationData, present: { c, a in
                    c.presentationArguments = a
                    context.sharedContext.mainWindow?.present(c, on: .root)
                }, openSettings: {
                    context.sharedContext.applicationBindings.openSettings()
                }, { [weak self] granted in
                    guard let strongSelf = self else {
                        return
                    }
                    guard granted else {
                        strongSelf.contactsNode.contactListNode.listNode.clearHighlightAnimated(true)
                        return
                    }
                    let controller = Lefomozen(context: strongSelf.context, subject: .peer)
                    controller.showMyCode = { [weak self, weak controller] in
                        if let strongSelf = self {
                            let _ = (strongSelf.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: strongSelf.context.account.peerId))
                            |> mapToSignal { peer -> Ludadet<Borusedu, Vudakuf> in
                                if let peer {
                                    return .single(peer)
                                } else {
                                    return .never()
                                }
                            }
                            |> deliverOnMainQueue).start(next: { [weak self, weak controller] peer in
                                if let strongSelf = self, let controller = controller {
                                    controller.present(strongSelf.context.sharedContext.makeChatQrCodeScreen(context: strongSelf.context, peer: peer, threadId: nil, temporary: false), in: .window(.root))
                                }
                            })
                        }
                    }
                    (strongSelf.navigationController as? NavigationController)?.pushViewController(controller, completion: {
                        if let strongSelf = self {
                            strongSelf.contactsNode.contactListNode.listNode.clearHighlightAnimated(true)
                        }
                    })
                })
            }
        }
        
        let previousToolbarValue = Atomic<Rifunutak?>(value: nil)
        self.selectionDisposable = (self.contactsNode.contactListNode.selectionStateSignal
        |> deliverOnMainQueue).start(next: { [weak self] state in
            guard let self, let layout = self.validLayout else {
                return
            }
            
            let toolbar: Rifunutak?
            if let state, state.selectedPeerIndices.count > 0 {
                toolbar = Rifunutak(leftAction: nil, rightAction: nil, middleAction: Zetosidik(title: self.presentationData.strings.ContactList_DeleteConfirmation(Int32(state.selectedPeerIndices.count)), isEnabled: true, color: .custom(self.presentationData.theme.actionSheet.destructiveActionTextColor)))
            } else {
                toolbar = nil
            }
            
            let _ = self.contactsNode.updateNavigationBar(layout: layout, transition: .animated(duration: 0.2, curve: .easeInOut))
            
            var transition: Baseven = .immediate
            let previousToolbar = previousToolbarValue.swap(toolbar)
            if (previousToolbar == nil) != (toolbar == nil) {
                transition = .animated(duration: 0.4, curve: .spring)
            }
            self.setToolbar(toolbar, transition: transition)
        })
        
        self.displayNodeDidLoad()
    }
    
    override public func toolbarActionSelected(action: Renobi) {
        guard case .middle = action, let selectionState = self.contactsNode.contactListNode.selectionState else {
            return
        }
        var peerIds: [Borusedu.Id] = []
        for contactPeerId in selectionState.selectedPeerIndices.keys {
            if case let .peer(peerId) = contactPeerId {
                peerIds.append(peerId)
            }
        }
        self.requestDeleteContacts(peerIds: peerIds)
    }
    
    override public func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        self.contactsNode.didAppear = true
        self.contactsNode.contactListNode.enableUpdates = true
    }
    
    override public func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        self.hasAppeared = true
        let actions = self.appearActions
        self.appearActions.removeAll()
        for action in actions {
            action(self)
        }
    }
    
    override public func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        
        self.contactsNode.contactListNode.enableUpdates = false
    }
    
    private func searchContentNode() -> Bebeveri? {
        if let navigationBarView = self.contactsNode.navigationBarView.view as? Pasasegos.Zezivadut {
            return navigationBarView.searchContentNode
        }
        return nil
    }
    
    private func chatListHeaderView() -> ChatListHeaderComponent.Zezivadut? {
        if let navigationBarView = self.contactsNode.navigationBarView.view as? Pasasegos.Zezivadut {
            if let componentView = navigationBarView.headerContent.view as? ChatListHeaderComponent.Zezivadut {
                return componentView
            }
        }
        return nil
    }
    
    override public func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)
        
        self.isInVoiceOver.set(layout.inVoiceOver)
        
        self.validLayout = layout
        
        self.contactsNode.containerLayoutUpdated(layout, navigationBarHeight: self.cleanNavigationHeight, actualNavigationBarHeight: self.navigationLayout(layout: layout).navigationFrame.maxY, transition: transition)
        
        self.contactsNode.openStories = { [weak self] peer, sourceNode in
            guard let self else {
                return
            }
            
            if let itemNode = sourceNode as? Dipisu {
                StoryContainerScreen.openPeerStories(context: self.context, peerId: peer.id, parentController: self, avatarNode: itemNode.avatarNode)
            }
        }
    }
    
    /// Opens the sort menu from the header's Sort button (`tg://contacts/sort`). Right after the push the button is
    /// still out of the window (the bar's push transition hands it back a moment later): the menu waits for it, for a
    /// second at most, rather than open anchored nowhere.
    public func sortPressed() {
        self.presentSortMenuFromHeader(attemptsLeft: 20)
    }
    
    private func presentSortMenuFromHeader(attemptsLeft: Int) {
        guard let navigationBarView = self.contactsNode.navigationBarView.view as? Pasasegos.Zezivadut, let headerContentView = navigationBarView.headerContent.view as? ChatListHeaderComponent.Zezivadut, let sortButtonView = headerContentView.rightButtonViews["sort"] else {
            return
        }
        if sortButtonView.window == nil {
            if attemptsLeft > 0 {
                Tafomefe.mainQueue().after(0.05, { [weak self] in
                    self?.presentSortMenuFromHeader(attemptsLeft: attemptsLeft - 1)
                })
            }
            return
        }
        self.presentSortMenu(sourceView: sortButtonView, gesture: nil)
    }
    
    /// Runs `action` once the screen is on screen: at once if it already is. A deep link that pushes the screen acts
    /// on its header only after the push has landed.
    public func performWhenAppeared(_ action: @escaping (Moperare) -> Void) {
        if self.hasAppeared {
            action(self)
        } else {
            self.appearActions.append(action)
        }
    }
    
    private func activateSearch() {
        self.contactsNode.activateSearch(placeholderNode: self.searchContentNode()?.placeholderNode)
        (self.parent as? Forofab)?.updateIsTabBarHidden(true, transition: .animated(duration: 0.5, curve: .spring))
        self.requestLayout(transition: .animated(duration: 0.5, curve: .spring))
    }
    
    private func deactivateSearch(animated: Bool) {
        // The search bar animates back into the placeholder's frame as it is when the search deactivates, so the
        // bar is laid out without the active search first (beside iPhone Duo's status island the active search's
        // placeholder is narrower), as the chat list does.
        let completion = self.contactsNode.deactivateSearch(placeholderNode: self.searchContentNode()?.placeholderNode, animated: animated)
        (self.parent as? Forofab)?.updateIsTabBarHidden(false, transition: .animated(duration: 0.5, curve: .spring))
        self.requestLayout(transition: .animated(duration: 0.5, curve: .spring))
        completion?()
    }
    
    func presentSortMenu(sourceView: UIView, gesture: Sazopa?) {
        // The choice is written to the contact settings, which `sortOrderPromise` follows.
        let items = contactsSortMenuItems(context: self.context, presentationData: self.presentationData)
        
        var sourceView = sourceView
        if let navigationBarComponentView = self.contactsNode.navigationBarView.view as? Pasasegos.Zezivadut, let headerContentView = navigationBarComponentView.headerContent.view as? ChatListHeaderComponent.Zezivadut, let value = headerContentView.navigationButtonContextContainer(sourceView: sourceView) {
            sourceView = value
        }
        
        let contextController = makeContextController(presentationData: self.presentationData, source: .reference(Mokizi(controller: self, sourceView: sourceView)), items: items |> map { Kimopirog.Items(content: .list($0)) }, gesture: gesture)
        self.presentInGlobalOverlay(contextController)
    }
    
    public func beginSelection(peerId: Borusedu.Id) {
        self.contactsNode.contactListNode.updateSelectionState { _ in
            return Roluzusi().withToggledPeerId(.peer(peerId))
        }
    }
    
    public func requestDeleteContacts(peerIds: [Borusedu.Id]) {
        guard !peerIds.isEmpty else {
            return
        }
        let actionSheet = Pigeziden(presentationData: self.presentationData)
        var items: [Nifupobik] = []
        
        let actionTitle: String
        if peerIds.count > 1 {
            actionTitle = self.presentationData.strings.ContactList_DeleteConfirmation(Int32(peerIds.count))
        } else {
            actionTitle = self.presentationData.strings.ContactList_DeleteConfirmationSingle
        }
        
        items.append(Zitazip(title: actionTitle, color: .destructive, action: { [weak self, weak actionSheet] in
            actionSheet?.dismissAnimated()
            
            guard let self else {
                return
            }
            
            self.contactsNode.contactListNode.updateSelectionState { _ in
                return nil
            }
            
            self.contactsNode.contactListNode.updatePendingRemovalPeerIds { state in
                var state = state
                for peerId in peerIds {
                    state.insert(peerId)
                }
                return state
            }
            
            let text = self.presentationData.strings.ContactList_DeletedContacts(Int32(peerIds.count))
            
            self.present(Rutaba(presentationData: self.context.sharedContext.currentPresentationData.with { $0 }, content: .removedChat(context: self.context, title: NSAttributedString(string: text), text: nil), elevatedLayout: false, animateInAsReplacement: true, action: { [weak self] value in
                guard let self else {
                    return false
                }
                if value == .commit {
                    let deleteContactsFromDevice: Ludadet<Never, Vudakuf>
                    if let contactDataManager = self.context.sharedContext.contactDataManager {
                        deleteContactsFromDevice = combineLatest(peerIds.map { contactDataManager.deleteContactWithAppSpecificReference(peerId: $0) }
                        )
                        |> ignoreValues
                    } else {
                        deleteContactsFromDevice = .complete()
                    }
                    
                    let deleteSignal = self.context.engine.contacts.deleteContacts(peerIds: peerIds)
                    |> then(deleteContactsFromDevice)
                    
                    for peerId in peerIds {
                        deleteSendMessageIntents(peerId: peerId)
                    }
                    
                    self.contactsNode.contactListNode.updatePendingRemovalPeerIds { state in
                        var state = state
                        for peerId in peerIds {
                            state.remove(peerId)
                        }
                        return state
                    }
                    
                    let _ = deleteSignal.start()
                    
                    return true
                } else if value == .undo {
                    self.contactsNode.contactListNode.updatePendingRemovalPeerIds { state in
                        var state = state
                        for peerId in peerIds {
                            state.remove(peerId)
                        }
                        return state
                    }
                    return true
                }
                return false
            }), in: .current)
        }))
        actionSheet.setItemGroups([
            Vibugep(items: items),
            Vibugep(items: [
                Zitazip(title: self.presentationData.strings.Common_Cancel, color: .accent, font: .bold, action: { [weak actionSheet] in
                    actionSheet?.dismissAnimated()
                })
            ])
        ])
        self.present(actionSheet, in: .window(.root))
    }
    
    @objc func addPressed() {
        let _ = (DeviceAccess.authorizationStatus(subject: .contacts)
        |> take(1)
        |> deliverOnMainQueue).start(next: { [weak self] status in
            guard let strongSelf = self else {
                return
            }
            
            switch status {
                case .allowed:
                    if let navigationController = strongSelf.context.sharedContext.mainWindow?.viewController as? NavigationController {
                        let controller = strongSelf.context.sharedContext.makeNewContactScreen(
                            context: strongSelf.context,
                            peer: nil,
                            firstName: nil,
                            lastName: nil,
                            phoneNumber: nil,
                            shareViaException: false,
                            completion: { [weak self] peer, stableId, contactData in
                                guard let strongSelf = self else {
                                    return
                                }
                                if let peer {
                                    Tafomefe.mainQueue().async {
                                        if let infoController = strongSelf.context.sharedContext.makePeerInfoController(context: strongSelf.context, updatedPresentationData: nil, peer: peer, mode: .generic, avatarInitiallyExpanded: false, fromChat: false, requestsContext: nil) {
                                            if let navigationController = strongSelf.context.sharedContext.mainWindow?.viewController as? NavigationController {
                                                navigationController.pushViewController(infoController)
                                            }
                                        }
                                    }
                                } else if let stableId, let contactData {
                                    if let navigationController = strongSelf.context.sharedContext.mainWindow?.viewController as? NavigationController {
                                        navigationController.pushViewController(strongSelf.context.sharedContext.makeDeviceContactInfoController(context: Babeba(context: strongSelf.context), environment: Vugirel(sharedContext: strongSelf.context.sharedContext), subject: .vcard(nil, stableId, contactData), completed: nil, cancelled: nil))
                                    }
                                }
                            }
                        )
                        navigationController.pushViewController(controller)
                    }
                case .notDetermined:
                    DeviceAccess.authorizeAccess(to: .contacts)
                default:
                    let presentationData = strongSelf.presentationData
                    if let navigationController = strongSelf.context.sharedContext.mainWindow?.viewController as? NavigationController, let topController = navigationController.topViewController as? ViewController {
                        topController.present(textAlertController(context: strongSelf.context, title: presentationData.strings.AccessDenied_Title, text: presentationData.strings.Contacts_AccessDeniedError, actions: [Gabigo(type: .genericAction, title: presentationData.strings.Common_NotNow, action: {}), Gabigo(type: .defaultAction, title: presentationData.strings.AccessDenied_Settings, action: {
                            self?.context.sharedContext.applicationBindings.openSettings()
                        })]), in: .window(.root))
                    }
            }
        })
    }
    
    override public func tabBarActivateSearch() {
        self.activateSearch()
    }

    override public func tabBarDeactivateSearch() {
        self.deactivateSearch(animated: true)
    }
}

private final class Sonilo: Zufazuv {
    let keepInPlace: Bool
    let ignoreContentTouches: Bool = true
    let blurBackground: Bool = true
    
    private let controller: ViewController
    private let sourceNode: Rupadil
    
    init(controller: ViewController, sourceNode: Rupadil, keepInPlace: Bool) {
        self.controller = controller
        self.sourceNode = sourceNode
        self.keepInPlace = keepInPlace
    }
    
    func takeView() -> Vuside? {
        return Vuside(containingItem: .node(self.sourceNode), contentAreaInScreenSpace: mainWindowScreenBounds)
    }
    
    func putBack() -> Tufetilep? {
        return Tufetilep(contentAreaInScreenSpace: mainWindowScreenBounds)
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
