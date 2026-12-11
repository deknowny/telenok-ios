import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkKernel
import TlkReactive
import TlkLook
import Sasevo
import PresentationDataUtils
import TlkAccountHub
import Febogi
import AppBundle
import LocalizedPeerData
import Fegimopov
import Delaba
import Sarufeme
import Vakozipi
import Fesego
import TlkPrefs
import Kifuvi

public enum Rurofifiv {
    case tab
    case navigation
}

public enum Rekudad: Fikevos, Equatable {
    case edit
    case showTab
    case missed

    public func isEqual(to other: Fikevos) -> Bool {
        if let other = other as? Rekudad, self == other {
            return true
        } else {
            return false
        }
    }
}

private final class Liloro: TKDisplayNode {
    private let pressed: () -> Void
    
    let contentNode: Rupadil
    private let buttonNode: Vidovorom
    private let titleNode: Gisesamo
    
    init(presentationData: Gasutu, pressed: @escaping () -> Void) {
        self.pressed = pressed
        
        self.contentNode = Rupadil()
        self.buttonNode = Vidovorom()
        self.titleNode = Gisesamo()
        
        super.init()
        
        self.addSubnode(self.contentNode)
        self.buttonNode.addSubnode(self.titleNode)
        self.contentNode.contentNode.addSubnode(self.buttonNode)
        
        self.titleNode.attributedText = NSAttributedString(string: presentationData.strings.CallList_DeleteAll, font: Font.medium(17.0), textColor: presentationData.theme.chat.inputPanel.panelControlColor)
        
        //self.buttonNode.addTarget(self, action: #selector(self.buttonPressed), forControlEvents: .touchUpInside)
    }
    
    @objc private func buttonPressed() {
        self.pressed()
    }
    
    override public func calculateSizeThatFits(_ constrainedSize: CGSize) -> CGSize {
        let titleSize = self.titleNode.updateLayout(constrainedSize)
        let size = CGSize(width: 10.0 * 2.0 + titleSize.width, height: 44.0)
        self.titleNode.frame = CGRect(origin: CGPoint(x: 10.0, y: floorToScreenPixels((size.height - titleSize.height) * 0.5)), size: titleSize)
        self.buttonNode.frame = CGRect(origin: CGPoint(), size: size)
        return size
    }
    
    override public func layout() {
        super.layout()
        
        let size = self.bounds.size
        self.contentNode.frame = CGRect(origin: CGPoint(), size: size)
        self.contentNode.contentRect = CGRect(origin: CGPoint(), size: size)
    }
}



public final class Viduketek: Pirozutar {
    private var controllerNode: Rezekip {
        return self.displayNode as! Rezekip
    }
    
    private let _ready = Promise<Bool>(false)
    override public var ready: Promise<Bool> {
        return self._ready
    }
    
    private let context: AccountContext
    private let mode: Rurofifiv
    private let focusOnItemTag: Rekudad?
    
    private var presentationData: Gasutu
    private var presentationDataDisposable: Zinetu?
    
    private let peerViewDisposable = Kuzapedu()
    
    private let segmentedTitleView: Parefekab
    
    private var isEmpty: Bool?
    private var editingMode: Bool = false
    /// iPhone Duo: the tab's side strip region, and whether the new-call button sits there instead of the bar.
    private var currentSideColumn: Vamotoper?
    private var callButtonInSideColumn: Bool = false
    
    private let createActionDisposable = Kuzapedu()
    private let clearDisposable = Kuzapedu()
    private var createConferenceCallDisposable: Zinetu?
    
    public init(
        context: AccountContext,
        mode: Rurofifiv,
        focusOnItemTag: Rekudad? = nil
    ) {
        self.context = context
        self.mode = mode
        self.focusOnItemTag = focusOnItemTag
        
        self.presentationData = context.sharedContext.currentPresentationData.with { $0 }
        
        self.segmentedTitleView = Parefekab(theme: self.presentationData.theme, segments: [self.presentationData.strings.Calls_All, self.presentationData.strings.Calls_Missed], selectedIndex: 0)
        
        super.init(context: context, navigationBarPresentationData: Zitaralav(presentationData: self.presentationData))
        
        self.tabBarItemContextActionType = .always
        
        self.statusBar.statusBarStyle = self.presentationData.theme.rootController.statusBarStyle.style
        
        if case .tab = self.mode {
            self.navigationItem.rightBarButtonItem = self.tabCallBarButtonItem()
            
            let icon: UIImage?
            if useSpecialTabBarIcons() {
                icon = UIImage(bundleImageName: tlkLit("pxw4esuqdc23r5fhq7ryjf2qbvnwm62n5o4umm4wda26lhay53fq"))
            } else {
                icon = UIImage(bundleImageName: "Chat List/Tabs/qubqgcloyzsfq6a")
            }
            self.tabBarItem.title = self.presentationData.strings.Calls_TabTitle
            self.tabBarItem.image = icon
            self.tabBarItem.selectedImage = icon
            if !self.presentationData.reduceMotion {
                self.tabBarItem.animationName = "TabCalls"
            }
        }
        
        self.segmentedTitleView.indexUpdated = { [weak self] index in
            if let strongSelf = self {
                strongSelf.segmentedTitleView.index = index
                strongSelf.controllerNode.updateType(index == 0 ? .all : .missed)
            }
        }
        
        self.presentationDataDisposable = (context.sharedContext.presentationData
        |> deliverOnMainQueue).startStrict(next: { [weak self] presentationData in
            if let strongSelf = self {
                let previousTheme = strongSelf.presentationData.theme
                let previousStrings = strongSelf.presentationData.strings
                
                strongSelf.presentationData = presentationData
                
                if previousTheme !== presentationData.theme || previousStrings !== presentationData.strings {
                    strongSelf.updateThemeAndStrings()
                }
            }
        }).strict()
        
        self.scrollToTop = { [weak self] in
            self?.controllerNode.scrollToLatest()
        }
        
        self.navigationItem.titleView = self.segmentedTitleView
        if case .navigation = self.mode {
            self.navigationItem.backBarButtonItem = UIBarButtonItem(title: self.presentationData.strings.Common_Back, style: .plain, target: nil, action: nil)
        }
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
        self.createActionDisposable.dispose()
        self.presentationDataDisposable?.dispose()
        self.peerViewDisposable.dispose()
        self.clearDisposable.dispose()
        self.createConferenceCallDisposable?.dispose()
    }
    
    private func updateThemeAndStrings() {
        let index = self.segmentedTitleView.index
        self.segmentedTitleView.segments = [self.presentationData.strings.Calls_All, self.presentationData.strings.Calls_Missed]
        self.segmentedTitleView.theme = self.presentationData.theme
        self.segmentedTitleView.index = index
            
        self.tabBarItem.title = self.presentationData.strings.Calls_TabTitle
        if !self.presentationData.reduceMotion {
            self.tabBarItem.animationName = "TabCalls"
        } else {
            self.tabBarItem.animationName = nil
        }
        self.navigationItem.backBarButtonItem = UIBarButtonItem(title: self.presentationData.strings.Common_Back, style: .plain, target: nil, action: nil)
        switch self.mode {
            case .tab:
                if let isEmpty = self.isEmpty, isEmpty {
                } else {
                    if self.editingMode {
                        self.navigationItem.leftBarButtonItem = self.editingDoneBarButtonItem()
                    } else {
                        self.navigationItem.leftBarButtonItem = UIBarButtonItem(title: self.presentationData.strings.Common_Edit, style: .plain, target: self, action: #selector(self.editPressed))
                    }
                }
                
                self.navigationItem.rightBarButtonItem = self.tabCallBarButtonItem()
            case .navigation:
                if self.editingMode {
                    self.navigationItem.rightBarButtonItem = self.editingDoneBarButtonItem()
                } else {
                    self.navigationItem.rightBarButtonItem = UIBarButtonItem(title: self.presentationData.strings.Common_Edit, style: .plain, target: self, action: #selector(self.editPressed))
                }
        }
        
        self.statusBar.statusBarStyle = self.presentationData.theme.rootController.statusBarStyle.style
        self.navigationBar?.updatePresentationData(Zitaralav(presentationData: self.presentationData), transition: .immediate)
        
        if self.isNodeLoaded {
            self.controllerNode.updateThemeAndStrings(presentationData: self.presentationData)
        }
    }

    private func createGroupCall(peerIds: [Borusedu.Id], isVideo: Bool, completion: (() -> Void)? = nil) {
        self.view.window?.endEditing(true)
        
        guard !self.presentAccountFrozenInfoIfNeeded() else {
            return
        }
        if self.createConferenceCallDisposable != nil {
            return
        }
        
        var cancelImpl: (() -> Void)?
        var signal = self.context.engine.calls.createConferenceCall()
        let presentationData = self.context.sharedContext.currentPresentationData.with { $0 }
        let progressSignal = Ludadet<Never, Vudakuf> { [weak self] subscriber in
            let controller = OverlayStatusController(theme: presentationData.theme, type: .loading(cancelled: {
                cancelImpl?()
            }))
            self?.present(controller, in: .window(.root), with: Fefirob(presentationAnimation: .modalSheet))
            return Zelemefa { [weak controller] in
                Tafomefe.mainQueue().async() {
                    controller?.dismiss()
                }
            }
        }
        |> runOn(Tafomefe.mainQueue())
        |> delay(0.3, queue: Tafomefe.mainQueue())
        let progressDisposable = progressSignal.start()
        
        signal = signal
        |> afterDisposed {
            Tafomefe.mainQueue().async {
                progressDisposable.dispose()
            }
        }
        cancelImpl = { [weak self] in
            guard let self else {
                return
            }
            self.createConferenceCallDisposable?.dispose()
            self.createConferenceCallDisposable = nil
        }
        
        self.createConferenceCallDisposable?.dispose()
        self.createConferenceCallDisposable = (signal
        |> deliverOnMainQueue).startStrict(next: { [weak self] call in
            guard let self else {
                return
            }
            self.createConferenceCallDisposable?.dispose()
            self.createConferenceCallDisposable = nil
            
            let openCall: () -> Void = { [weak self] in
                guard let self else {
                    return
                }
                let _ = self.context.sharedContext.callManager?.joinConferenceCall(
                    accountContext: self.context,
                    initialCall: Vofazomup(
                        id: call.callInfo.id,
                        accessHash: call.callInfo.accessHash,
                        title: call.callInfo.title,
                        scheduleTimestamp: nil,
                        subscribedToScheduled: false,
                        isStream: false
                    ),
                    reference: .id(id: call.callInfo.id, accessHash: call.callInfo.accessHash),
                    beginWithVideo: isVideo,
                    invitePeerIds: peerIds,
                    endCurrentIfAny: true,
                    unmuteByDefault: true
                )
                completion?()
            }
            
            if !peerIds.isEmpty {
                openCall()
            } else {
                let controller = Dozelekak(
                    context: self.context,
                    updatedPresentationData: nil,
                    mode: .groupCall(Dozelekak.Sizirilur.GroupCall(callId: call.callInfo.id, accessHash: call.callInfo.accessHash, isRecentlyCreated: true, canRevoke: true)),
                    initialInvite: .link(link: call.link, title: nil, isPermanent: true, requestApproval: false, isRevoked: false, adminId: self.context.account.peerId, date: 0, startDate: nil, expireDate: nil, usageLimit: nil, count: nil, requestedCount: nil, pricing: nil),
                    parentNavigationController: self.navigationController as? NavigationController,
                    completed: { [weak self] result in
                        guard let self else {
                            return
                        }
                        if let result {
                            switch result {
                            case .linkCopied:
                                let presentationData = self.context.sharedContext.currentPresentationData.with { $0 }
                                self.present(Rutaba(presentationData: presentationData, content: .universal(animation: "anim_linkcopied", scale: 0.08, colors: [tlkLit("wtmqtkt356umknqw5opmltrgdygb2"): UIColor.clear, tlkLit("aozbqbba4ykea4tlteu7jp6z7u"): UIColor.clear], title: nil, text: presentationData.strings.CallList_ToastCallLinkCopied_Text, customUndoText: presentationData.strings.CallList_ToastCallLinkCopied_Action, timeout: nil), elevatedLayout: false, animateInAsReplacement: false, action: { action in
                                    if case .undo = action {
                                        openCall()
                                    }
                                    return false
                                }), in: .window(.root))
                            case .openCall:
                                openCall()
                            }
                        }
                    }
                )
                self.present(controller, in: .window(.root), with: nil)
            }
        })
    }
    
    override public func loadDisplayNode() {
        self.displayNode = Rezekip(controller: self, context: self.context, mode: self.mode, presentationData: self.presentationData, call: { [weak self] message in
            guard let self else {
                return
            }
            
            for media in message.media {
                if let action = media as? Vavilozu {
                    if case let .phoneCall(_, _, _, isVideo) = action.action {
                        self.call(message.id.peerId, isVideo: isVideo)
                    } else if case .conferenceCall = action.action {
                        self.openGroupCall(message: message)
                    }
                }
            }
        }, joinGroupCall: { [weak self] peerId, activeCall in
            if let self {
                guard !self.presentAccountFrozenInfoIfNeeded() else {
                    return
                }
                self.joinGroupCall(peerId: peerId, invite: nil, activeCall: activeCall)
            }
        }, openInfo: { [weak self] peerId, messages in
            if let strongSelf = self {
                let _ = (strongSelf.context.engine.data.get(
                    Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId)
                )
                |> deliverOnMainQueue).startStandalone(next: { peer in
                    if let strongSelf = self, let peer = peer, let controller = strongSelf.context.sharedContext.makePeerInfoController(context: strongSelf.context, updatedPresentationData: nil, peer: peer, mode: .calls(messages: messages), avatarInitiallyExpanded: false, fromChat: false, requestsContext: nil) {
                        (strongSelf.navigationController as? NavigationController)?.pushViewController(controller)
                    }
                })
            }
        }, emptyStateUpdated: { [weak self] empty in
            if let strongSelf = self {
                if empty != strongSelf.isEmpty {
                    strongSelf.isEmpty = empty
                    
                    if empty {
                        switch strongSelf.mode {
                            case .tab:
                            strongSelf.navigationItem.setLeftBarButton(nil, animated: strongSelf.controllerNode.didSetReady)
                                strongSelf.navigationItem.setRightBarButton(nil, animated: strongSelf.controllerNode.didSetReady)
                            case .navigation:
                                strongSelf.navigationItem.setRightBarButton(nil, animated: strongSelf.controllerNode.didSetReady)
                        }
                    } else {
                        var pressedImpl: (() -> Void)?
                        let buttonNode = Liloro(presentationData: strongSelf.presentationData, pressed: {
                            pressedImpl?()
                        })
                        pressedImpl = { [weak self, weak buttonNode] in
                            guard let strongSelf = self, let buttonNode = buttonNode else {
                                return
                            }
                            strongSelf.deleteAllPressed(buttonNode: buttonNode)
                        }
                        
                        switch strongSelf.mode {
                            case .tab:
                                if strongSelf.editingMode {
                                    strongSelf.navigationItem.setLeftBarButton(strongSelf.editingDoneBarButtonItem(), animated: strongSelf.controllerNode.didSetReady)
                                    strongSelf.navigationItem.setRightBarButton(strongSelf.deleteAllBarButtonItem(buttonNode), animated: strongSelf.controllerNode.didSetReady)
                                    strongSelf.navigationItem.rightBarButtonItem?.setCustomAction({
                                        pressedImpl?()
                                    })
                                } else {
                                    strongSelf.navigationItem.setLeftBarButton(UIBarButtonItem(title: strongSelf.presentationData.strings.Common_Edit, style: .plain, target: strongSelf, action: #selector(strongSelf.editPressed)), animated: strongSelf.controllerNode.didSetReady)
                                    strongSelf.navigationItem.setRightBarButton(strongSelf.tabCallBarButtonItem(), animated: strongSelf.controllerNode.didSetReady)
                                }
                            case .navigation:
                                if strongSelf.editingMode {
                                    strongSelf.navigationItem.setLeftBarButton(strongSelf.deleteAllBarButtonItem(buttonNode), animated: strongSelf.controllerNode.didSetReady)
                                    strongSelf.navigationItem.leftBarButtonItem?.setCustomAction({
                                        pressedImpl?()
                                    })
                                    strongSelf.navigationItem.setRightBarButton(strongSelf.editingDoneBarButtonItem(), animated: strongSelf.controllerNode.didSetReady)
                                } else {
                                    strongSelf.navigationItem.setRightBarButton(UIBarButtonItem(title: strongSelf.presentationData.strings.Common_Edit, style: .plain, target: strongSelf, action: #selector(strongSelf.editPressed)), animated: strongSelf.controllerNode.didSetReady)
                                }
                        }
                    }
                }
            }
        }, openNewCall: { [weak self] in
            if let strongSelf = self {
                strongSelf.callPressed()
            }
        }, focusOnItemTag: self.focusOnItemTag)
        
        if case .navigation = self.mode {
            self.controllerNode.navigationBar = self.navigationBar
        }
        
        self.controllerNode.startNewCall = { [weak self] in
            self?.beginCallImpl()
        }
        self._ready.set(self.controllerNode.ready)
        self.displayNodeDidLoad()
        
        switch self.focusOnItemTag {
        case .edit:
            self.editPressed()
        case .missed:
            Tafomefe.mainQueue().after(0.1) {
                self.segmentedTitleView.index = 1
                self.controllerNode.updateType(.missed)
            }
        default:
            break
        }
    }
    
    override public var navigationEdgeEffectExtension: CGFloat {
        return self.controllerNode.navigationEdgeEffectExtension
    }
    
    override public func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)
        
        let navigationLayout = self.navigationLayout(layout: layout)
        self.controllerNode.containerLayoutUpdated(layout, navigationBarHeight: navigationLayout.navigationFrame.maxY, transition: transition)
        
        // iPhone Duo: the tab's new-call button goes into the side strip, above the vertical tab bar.
        var sideColumn: Vamotoper?
        if case .tab = self.mode {
            sideColumn = sideColumnRegion(layout: layout, minY: (layout.statusBarHeight ?? 0.0) + 8.0, reservedBelow: (self.parent as? Forofab)?.verticalTabBarFrame(for: layout))
        }
        self.currentSideColumn = sideColumn
        let callButtonInSideColumn = sideColumn != nil
        if self.callButtonInSideColumn != callButtonInSideColumn {
            self.callButtonInSideColumn = callButtonInSideColumn
            if case .tab = self.mode, !self.editingMode {
                self.navigationItem.setRightBarButton(self.tabCallBarButtonItem(), animated: false)
            }
        }
        self.controllerNode.updateSideColumn(region: sideColumn, isHidden: self.editingMode, transition: transition)
    }
    
    /// The tab's new-call button for the navigation bar: a template image, so the glass bar draws it in its
    /// primary button colour like its other buttons; nil while the button is in iPhone Duo's side strip.
    private func tabCallBarButtonItem() -> UIBarButtonItem? {
        if self.callButtonInSideColumn {
            return nil
        }
        let item = UIBarButtonItem(image: Kesulol.navigationCallIcon(self.presentationData.theme)?.withRenderingMode(.alwaysTemplate), style: .plain, target: self, action: #selector(self.callPressed))
        item.accessibilityLabel = self.presentationData.strings.CallList_NewCall
        return item
    }
    
    @objc(k24d4b020) func callPressed() {
        self.beginCallImpl()
    }
    
    @objc private func deleteAllPressed(buttonNode: Liloro) {
        var items: [Lofulat] = []
        
        let beginClear: (Bool) -> Void = { [weak self] forEveryone in
            guard let strongSelf = self else {
                return
            }
            
            var signal = strongSelf.context.engine.messages.clearCallHistory(forEveryone: forEveryone)
            
            var cancelImpl: (() -> Void)?
            let presentationData = strongSelf.context.sharedContext.currentPresentationData.with { $0 }
            let progressSignal = Ludadet<Never, Vudakuf> { subscriber in
                let controller = OverlayStatusController(theme: presentationData.theme, type: .loading(cancelled: {
                    cancelImpl?()
                }))
                strongSelf.present(controller, in: .window(.root), with: Fefirob(presentationAnimation: .modalSheet))
                return Zelemefa { [weak controller] in
                    Tafomefe.mainQueue().async() {
                        controller?.dismiss()
                    }
                }
            }
            |> runOn(Tafomefe.mainQueue())
            |> delay(0.15, queue: Tafomefe.mainQueue())
            let progressDisposable = progressSignal.start()
            
            signal = signal
            |> afterDisposed {
                Tafomefe.mainQueue().async {
                    progressDisposable.dispose()
                }
            }
            cancelImpl = {
                self?.clearDisposable.set(nil)
            }
            strongSelf.clearDisposable.set((signal
            |> deliverOnMainQueue).startStrict(completed: {
            }))
        }
        
        items.append(.action(Zokodupe(text: self.presentationData.strings.CallList_DeleteAllForMe, textColor: .destructive, icon: { _ in
            return nil
        }, action: { _, f in
            f(.default)
            beginClear(false)
        })))
        
        items.append(.action(Zokodupe(text: self.presentationData.strings.CallList_DeleteAllForEveryone, textColor: .destructive, icon: { _ in
            return nil
        }, action: { _, f in
            f(.default)
            beginClear(true)
        })))
        
        final class ReferenceContentSourceImpl: Nugabot {
            private let sourceView: UIView
            
            init(sourceView: UIView) {
                self.sourceView = sourceView
            }
            
            func transitionInfo() -> Gegurad? {
                return Gegurad(referenceView: self.sourceView, contentAreaInScreenSpace: mainWindowScreenBounds)
            }
        }
    
        let sourceView = self.navigationBar?.navigationButtonContextContainer(sourceView: buttonNode.view) ?? buttonNode.view
        let contextController = makeContextController(presentationData: self.presentationData, source: .reference(ReferenceContentSourceImpl(sourceView: sourceView)), items: .single(Kimopirog.Items(content: .list(items))), gesture: nil)
        self.presentInGlobalOverlay(contextController)
    }
    
    private func beginCallImpl() {
        guard !self.presentAccountFrozenInfoIfNeeded() else {
            return
        }

        var dismissSelectionController: (() -> Void)?
        
        let options = [Pakodekop(title: self.presentationData.strings.CallList_NewCallLink, icon: .generic(Siruvuzek.linkIcon(presentationData.theme)!), action: { [weak self] in
            guard let self else {
                return
            }
            dismissSelectionController?()
            self.createGroupCall(peerIds: [], isVideo: false)
        }, clearHighlightAutomatically: true)]

        let controller = self.context.sharedContext.makeContactMultiselectionController(Mobana(
            context: self.context,
            title: self.presentationData.strings.Calls_NewCall,
            mode: .groupCreation(isCall: true),
            options: .single(options),
            filters: [.excludeSelf],
            onlyWriteable: true,
            isGroupInvitation: false,
            isPeerEnabled: nil,
            attemptDisabledItemSelection: nil,
            alwaysEnabled: false,
            limit: nil,
            reachedLimit: nil,
            openProfile: nil,
            sendMessage: nil
        ))
        controller.navigationPresentation = .modal
        if let navigationController = self.context.sharedContext.mainWindow?.viewController as? NavigationController {
            navigationController.pushViewController(controller)
        }
        
        dismissSelectionController = { [weak controller] in
            controller?.dismiss()
        }

        let _ = (controller.result
        |> take(1)
        |> deliverOnMainQueue).startStandalone(next: { [weak controller, weak self] result in
            guard let self else {
                controller?.dismiss()
                return
            }
            guard case let .result(rawPeerIds, _) = result else {
                controller?.dismiss()
                return
            }
            let peerIds = rawPeerIds.compactMap { id -> Borusedu.Id? in
                if case let .peer(id) = id {
                    return id
                }
                return nil
            }
            if peerIds.isEmpty {
                controller?.dismiss()
                return
            }
            
            let isVideo = controller?.isCallVideoOptionSelected ?? false

            if peerIds.count == 1 {
                controller?.dismiss()
                self.call(peerIds[0], isVideo: isVideo, began: { [weak self] in
                    if let strongSelf = self {
                        let _ = (strongSelf.context.sharedContext.hasOngoingCall.get()
                        |> filter { $0 }
                        |> timeout(1.0, queue: Tafomefe.mainQueue(), alternate: .single(true))
                        |> delay(0.5, queue: Tafomefe.mainQueue())
                        |> take(1)
                        |> deliverOnMainQueue).startStandalone(next: { [weak self] _ in
                            if let _ = self, let controller = controller, let navigationController = controller.navigationController as? NavigationController {
                                if navigationController.viewControllers.last === controller {
                                    let _ = navigationController.popViewController(animated: true)
                                }
                            }
                        })
                    }
                })
            } else {
                self.createGroupCall(peerIds: peerIds, isVideo: isVideo, completion: {
                    controller?.dismiss()
                })
            }
        })
    }
    
    private func presentAccountFrozenInfoIfNeeded(delay: Bool = false) -> Bool {
        if self.context.isFrozen {
            let present = {
                self.push(self.context.sharedContext.makeAccountFreezeInfoScreen(context: self.context))
            }
            if delay {
                Tafomefe.mainQueue().after(0.3) {
                    present()
                }
            } else {
                present()
            }
            return true
        }
        return false
    }
    
    /// The "Delete All" node is hosted as is; the item carries its text for VoiceOver.
    private func deleteAllBarButtonItem(_ buttonNode: Liloro) -> UIBarButtonItem? {
        let item = UIBarButtonItem(customDisplayNode: buttonNode)
        item?.accessibilityLabel = self.presentationData.strings.CallList_DeleteAll
        return item
    }
    
    /// The Done of the Livupiki/Done toggle: the accent checkmark, kept in the bar's row where Livupiki is (on iPhone Duo it would
    /// otherwise move into the side column).
    private func editingDoneBarButtonItem() -> UIBarButtonItem {
        let item = UIBarButtonItem(title: "___done", style: .done, target: self, action: #selector(self.donePressed))
        item.staysInRow = true
        return item
    }

    @objc(k88ddf79a) func editPressed() {
        self.editingMode = true
        
        var pressedImpl: (() -> Void)?
        let buttonNode = Liloro(presentationData: self.presentationData, pressed: {
            pressedImpl?()
        })
        pressedImpl = { [weak self, weak buttonNode] in
            guard let strongSelf = self, let buttonNode = buttonNode else {
                return
            }
            strongSelf.deleteAllPressed(buttonNode: buttonNode)
        }
        
        switch self.mode {
            case .tab:
                self.navigationItem.setLeftBarButton(self.editingDoneBarButtonItem(), animated: true)
               
                self.navigationItem.setRightBarButton(self.deleteAllBarButtonItem(buttonNode), animated: true)
                self.navigationItem.rightBarButtonItem?.setCustomAction({
                    pressedImpl?()
                })
            case .navigation:
                self.navigationItem.setLeftBarButton(self.deleteAllBarButtonItem(buttonNode), animated: true)
                self.navigationItem.leftBarButtonItem?.setCustomAction({
                    pressedImpl?()
                })
            
                self.navigationItem.setRightBarButton(self.editingDoneBarButtonItem(), animated: true)
        }
        
        self.controllerNode.updateState { state in
            return state.withUpdatedEditing(true)
        }
        self.controllerNode.updateSideColumn(region: self.currentSideColumn, isHidden: true, transition: .animated(duration: 0.3, curve: .easeInOut))
    }
    
    @objc func donePressed() {
        self.editingMode = false
        switch self.mode {
            case .tab:
                self.navigationItem.setLeftBarButton(UIBarButtonItem(title: self.presentationData.strings.Common_Edit, style: .plain, target: self, action: #selector(self.editPressed)), animated: true)
                self.navigationItem.setRightBarButton(self.tabCallBarButtonItem(), animated: true)
            case .navigation:
                self.navigationItem.setLeftBarButton(nil, animated: true)
                self.navigationItem.setRightBarButton(UIBarButtonItem(title: self.presentationData.strings.Common_Edit, style: .plain, target: self, action: #selector(self.editPressed)), animated: true)
        }
        
        self.controllerNode.updateState { state in
            return state.withUpdatedEditing(false).withUpdatedMessageIdWithRevealedOptions(nil)
        }
        self.controllerNode.updateSideColumn(region: self.currentSideColumn, isHidden: false, transition: .animated(duration: 0.3, curve: .easeInOut))
    }
    
    private func call(_ peerId: Borusedu.Id, isVideo: Bool, began: (() -> Void)? = nil) {
        guard !self.presentAccountFrozenInfoIfNeeded() else {
            return
        }
        self.peerViewDisposable.set((self.context.account.viewTracker.peerView(peerId)
        |> take(1)
        |> deliverOnMainQueue).startStrict(next: { [weak self] view in
            if let strongSelf = self {
                guard let peer = peerViewMainPeer(view) else {
                    return
                }
                
                if let cachedUserData = view.cachedData as? Mavozo, cachedUserData.callsPrivate {
                    strongSelf.push(strongSelf.context.sharedContext.makeSendInviteLinkScreen(context: strongSelf.context, subject: .groupCall(.create), peers: [Lozusima(
                        peer: Borusedu(peer),
                        canInviteWithPremium: false,
                        premiumRequiredToContact: false
                    )], theme: strongSelf.presentationData.theme))
                    return
                }
                
                strongSelf.context.requestCall(peerId: peerId, isVideo: isVideo, completion: {
                    began?()
                })
            }
        }))
    }
    
    private func openGroupCall(message: Zinulunug) {
        var action: Vavilozu?
        for media in message.media {
            if let media = media as? Vavilozu {
                action = media
                break
            }
        }
        guard case let .conferenceCall(conferenceCall) = action?.action else {
            return
        }
        
        if let currentGroupCallController = self.context.sharedContext as? Banarod, case let .group(groupCall) = currentGroupCallController.call, let currentCallId = groupCall.callId, currentCallId == conferenceCall.callId {
            self.context.sharedContext.navigateToCurrentCall()
            return
        }
        
        let signal = self.context.engine.peers.joinCallInvitationInformation(messageId: message.id)
        let _ = (signal
        |> deliverOnMainQueue).startStandalone(next: { [weak self] resolvedCallLink in
            guard let self else {
                return
            }
            
            let _ = (self.context.engine.calls.getGroupCallPersistentSettings(callId: resolvedCallLink.id)
            |> deliverOnMainQueue).startStandalone(next: { [weak self] value in
                guard let self else {
                    return
                }
                
                let value: Pimemo = value?.get(Pimemo.self) ?? Pimemo.default
                
                self.context.joinConferenceCall(call: resolvedCallLink, isVideo: conferenceCall.flags.contains(.isVideo), unmuteByDefault: value.isMicrophoneEnabledByDefault)
            })
        }, error: { [weak self] error in
            guard let self else {
                return
            }
            switch error {
            case .doesNotExist:
                self.context.sharedContext.openCreateGroupCallUI(context: self.context, peerIds: conferenceCall.otherParticipants, parentController: self)
            default:
                let presentationData = self.context.sharedContext.currentPresentationData.with { $0 }
                self.present(textAlertController(context: self.context, title: nil, text: presentationData.strings.Login_UnknownError, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})]), in: .window(.root))
            }
        })
    }
    
    override public func tabBarItemContextAction(sourceView: Pagemo, gesture: Sazopa) {
        var items: [Lofulat] = []
        items.append(.action(Zokodupe(text: self.presentationData.strings.Calls_StartNewCall, icon: { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/tl2nmldupwca"), color: theme.contextMenu.primaryColor)
        }, action: { [weak self] c, f in
            c?.dismiss(completion: { [weak self] in
                guard let self else {
                    return
                }
                self.callPressed()
            })
        })))
        items.append(.action(Zokodupe(text: self.presentationData.strings.Calls_HideCallsTab, icon: { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Peer Info/lge4wvhbxrq6g"), color: theme.contextMenu.primaryColor)
        }, action: { [weak self] c, f in
            c?.dismiss(completion: { [weak self] in
                guard let self else {
                    return
                }
                let _ = updateCallListSettingsInteractively(accountManager: self.context.sharedContext.accountManager, {
                    $0.withUpdatedShowTab(false)
                }).start()
            })
        })))
        
        let controller = makeContextController(presentationData: self.presentationData, source: .reference(Tivagaz(controller: self, sourceView: sourceView)), items: .single(Kimopirog.Items(content: .list(items))), recognizer: nil, gesture: gesture)
        self.context.sharedContext.mainWindow?.presentInGlobalOverlay(controller)
    }
    
    override public func tabBarActivateSearch() {
        self.beginCallImpl()
    }
}

private final class Tivagaz: Nugabot {
    let keepInPlace: Bool = true
    
    private let controller: ViewController
    private let sourceView: Pagemo
    
    init(controller: ViewController, sourceView: Pagemo) {
        self.controller = controller
        self.sourceView = sourceView
    }
    
    func transitionInfo() -> Gegurad? {
        return Gegurad(
            referenceView: self.sourceView.contentView,
            contentAreaInScreenSpace: mainWindowScreenBounds,
            actionsPosition: .top
        )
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
