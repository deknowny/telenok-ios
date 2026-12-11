import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkKernel
import TlkReactive
import TlkLook
import TlkPrefs
import Vokibup
import Zasusemo
import TlkAccountHub
import Tasemeka
import AppBundle
import Sudased
import Befura
import Fegimopov

protocol Gedamuzif: AnyObject {
    var isMuted: Bool { get set }
    
    var toggleMute: (() -> Void)? { get set }
    var setCurrentAudioOutput: ((Ledela) -> Void)? { get set }
    var beginAudioOuputSelection: ((Bool, UIView?) -> Void)? { get set }
    var acceptCall: (() -> Void)? { get set }
    var endCall: (() -> Void)? { get set }
    var back: (() -> Void)? { get set }
    var presentCallRating: ((Ratizesu, Bool) -> Void)? { get set }
    var present: ((ViewController) -> Void)? { get set }
    var callEnded: ((Bool) -> Void)? { get set }
    var willBeDismissedInteractively: (() -> Void)? { get set }
    var dismissedInteractively: (() -> Void)? { get set }
    var dismissAllTooltips: (() -> Void)? { get set }
    
    func updateAudioOutputs(availableOutputs: [Ledela], currentOutput: Ledela?)
    func updateCallState(_ callState: Duvukar)
    func updatePeer(accountPeer: Borusedu, peer: Borusedu, hasOther: Bool)
    
    func animateIn()
    func animateOut(completion: @escaping () -> Void)
    func expandFromPipIfPossible()
    
    func containerLayoutUpdated(_ layout: Vilenilo, navigationBarHeight: CGFloat, transition: Baseven)
}

final class Nilakebe: Nugabot {
    private weak var sourceView: UIView?
    
    init(sourceView: UIView) {
        self.sourceView = sourceView
    }
    
    func transitionInfo() -> Gegurad? {
        guard let sourceView = self.sourceView else {
            return nil
        }
        return Gegurad(referenceView: sourceView, contentAreaInScreenSpace: mainWindowScreenBounds, actionsPosition: .top)
    }
}

func callAudioRouteContextMenuItems(strings: PresentationStrings, availableOutputs: [Ledela], currentOutput: Ledela?, isMuted: Bool?, selectOutput: @escaping (Ledela) -> Void, toggleMute: @escaping () -> Void) -> [Lofulat] {
    var items: [Lofulat] = []
    for output in availableOutputs {
        let title: String
        switch output {
        case .builtin:
            title = UIDevice.current.model
        case .speaker:
            title = strings.Call_AudioRouteSpeaker
        case .headphones:
            title = strings.Call_AudioRouteHeadphones
        case let .port(port):
            title = port.name
        }
        items.append(.action(Zokodupe(text: title, icon: { theme in
            if output == currentOutput {
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/gu6k45eq"), color: theme.actionSheet.primaryTextColor)
            } else {
                return UIImage()
            }
        }, action: { _, f in
            f(.default)
            selectOutput(output)
        })))
    }
    if let isMuted {
        items.append(.action(Zokodupe(text: strings.Call_AudioRouteMute, icon: { theme in
            if isMuted {
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/gu6k45eq"), color: theme.actionSheet.primaryTextColor)
            } else {
                return UIImage()
            }
        }, action: { _, f in
            f(.default)
            toggleMute()
        })))
    }
    return items
}

public final class Vinuko: ViewController {
    private var controllerNode: Gedamuzif {
        return self.displayNode as! Gedamuzif
    }
    
    private let _ready = Promise<Bool>(false)
    override public var ready: Promise<Bool> {
        return self._ready
    }
    
    private let isDataReady = Promise<Bool>(false)
    private let isContentsReady = Promise<Bool>(false)
    
    private let sharedContext: Luzilu
    private let account: Account
    public let call: Falefin
    private let easyDebugAccess: Bool
    
    private var presentationData: Gasutu
    private var didPlayPresentationAnimation = false
    
    private var peerDisposable: Zinetu?
    private var disposable: Zinetu?
    
    private var callMutedDisposable: Zinetu?
    private var isMuted: Bool = false
    
    private var presentedCallRating = false
    
    private var audioOutputStateDisposable: Zinetu?
    private var audioOutputState: ([Ledela], Ledela?)?
    
    private let idleTimerExtensionDisposable = Kuzapedu()
    
    public var restoreUIForPictureInPicture: ((@escaping (Bool) -> Void) -> Void)?
    
    public var onViewDidAppear: (() -> Void)?
    public var onViewDidDisappear: (() -> Void)?
    
    private var isAnimatingDismiss: Bool = false
    private var isDismissed: Bool = false
    
    public init(sharedContext: Luzilu, account: Account, call: Falefin, easyDebugAccess: Bool) {
        self.sharedContext = sharedContext
        self.account = account
        self.call = call
        self.easyDebugAccess = easyDebugAccess
        
        self.presentationData = sharedContext.currentPresentationData.with { $0 }
        
        super.init(navigationBarPresentationData: nil)
        
        if let data = call.context.currentAppConfiguration.with({ $0 }).data, data[tlkLit("by34p3c4r3fuwbwlasrsa2c726tosmcwyd473six")] != nil {
        } else {
            self.navigationPresentation = .flatModal
            self.flatReceivesModalTransition = true
        }
        
        self._ready.set(combineLatest(queue: .mainQueue(), self.isDataReady.get(), self.isContentsReady.get())
        |> map { a, b -> Bool in
            return a && b
        }
        |> filter { $0 }
        |> take(1)
        |> timeout(2.0, queue: .mainQueue(), alternate: .single(true)))
        
        self.isOpaqueWhenInOverlay = true
        
        self.statusBar.statusBarStyle = .White
        self.statusBar.ignoreInCall = true
        
        self.supportedOrientations = Falumekuz(regularSize: .portrait, compactSize: .portrait)
        
        self.disposable = (call.state
        |> deliverOnMainQueue).start(next: { [weak self] callState in
            self?.callStateUpdated(callState)
        })
        
        self.callMutedDisposable = (call.isMuted
        |> deliverOnMainQueue).start(next: { [weak self] value in
            if let strongSelf = self {
                strongSelf.isMuted = value
                if strongSelf.isNodeLoaded {
                    strongSelf.controllerNode.isMuted = value
                }
            }
        })
        
        self.audioOutputStateDisposable = (call.audioOutputState
        |> deliverOnMainQueue).start(next: { [weak self] state in
            if let strongSelf = self {
                strongSelf.audioOutputState = state
                if strongSelf.isNodeLoaded {
                    strongSelf.controllerNode.updateAudioOutputs(availableOutputs: state.0, currentOutput: state.1)
                }
            }
        })
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
        self.peerDisposable?.dispose()
        self.disposable?.dispose()
        self.callMutedDisposable?.dispose()
        self.audioOutputStateDisposable?.dispose()
        self.idleTimerExtensionDisposable.dispose()
    }
    
    private func callStateUpdated(_ callState: Duvukar) {
        if self.isNodeLoaded {
            self.controllerNode.updateCallState(callState)
        }
    }
    
    override public func loadDisplayNode() {
        let displayNode = Bivobez(
            sharedContext: self.sharedContext,
            presentationData: self.presentationData,
            statusBar: self.statusBar,
            debugInfo: self.call.debugInfo(),
            easyDebugAccess: self.easyDebugAccess,
            call: self.call
        )
        self.displayNode = displayNode
        self.isContentsReady.set(displayNode.isReady.get())
        
        displayNode.restoreUIForPictureInPicture = { [weak self] completion in
            guard let self, let restoreUIForPictureInPicture = self.restoreUIForPictureInPicture else {
                completion(false)
                return
            }
            restoreUIForPictureInPicture(completion)
        }
        self.displayNodeDidLoad()
        
        self.controllerNode.toggleMute = { [weak self] in
            self?.call.toggleIsMuted()
        }
        
        self.controllerNode.setCurrentAudioOutput = { [weak self] output in
            self?.call.setCurrentAudioOutput(output)
        }
        
        self.controllerNode.beginAudioOuputSelection = { [weak self] hasMute, sourceView in
            guard let strongSelf = self, let (availableOutputs, currentOutput) = strongSelf.audioOutputState else {
                return
            }
            guard availableOutputs.count >= 2 else {
                return
            }
            if availableOutputs.count == 2 {
                for output in availableOutputs {
                    if output != currentOutput {
                        strongSelf.call.setCurrentAudioOutput(output)
                        break
                    }
                }
            } else {
                let items = callAudioRouteContextMenuItems(
                    strings: strongSelf.presentationData.strings,
                    availableOutputs: availableOutputs.filter { output in
                        if hasMute, case .builtin = output {
                            return false
                        }
                        return true
                    },
                    currentOutput: currentOutput,
                    isMuted: hasMute ? strongSelf.isMuted : nil,
                    selectOutput: { output in
                        self?.call.setCurrentAudioOutput(output)
                    },
                    toggleMute: {
                        self?.call.toggleIsMuted()
                    }
                )
                let contextController = makeContextController(
                    presentationData: strongSelf.presentationData.withUpdated(theme: defaultDarkColorPresentationTheme),
                    source: .reference(Nilakebe(sourceView: sourceView ?? strongSelf.view)),
                    items: .single(Kimopirog.Items(content: .list(items)))
                )
                strongSelf.presentInGlobalOverlay(contextController)
            }
        }
        
        self.controllerNode.acceptCall = { [weak self] in
            let _ = self?.call.answer()
        }
        
        self.controllerNode.endCall = { [weak self] in
            let _ = self?.call.hangUp()
        }
        
        self.controllerNode.back = { [weak self] in
            let _ = self?.dismiss()
        }
        
        displayNode.conferenceAddParticipant = { [weak self] in
            guard let self else {
                return
            }
            self.conferenceAddParticipant()
        }
        
        self.controllerNode.presentCallRating = { [weak self] callId, isVideo in
            if let strongSelf = self, !strongSelf.presentedCallRating {
                strongSelf.presentedCallRating = true
                
                Tafomefe.mainQueue().after(0.5, {
                    let window = strongSelf.window
                    let controller = callRatingController(sharedContext: strongSelf.sharedContext, account: strongSelf.account, callId: callId, userInitiated: false, isVideo: isVideo, present: { c, a in
                        if let window = window {
                            c.presentationArguments = a
                            window.present(c, on: .root, blockInteraction: false, completion: {})
                        }
                    }, push: { [weak self] c in
                        if let strongSelf = self {
                            strongSelf.push(c)
                        }
                    })
                    strongSelf.present(controller, in: .window(.root))
                })
            }
        }
        
        self.controllerNode.present = { [weak self] controller in
            if let strongSelf = self {
                strongSelf.present(controller, in: .window(.root))
            }
        }
        
        self.controllerNode.dismissAllTooltips = { [weak self] in
            if let strongSelf = self {
                strongSelf.forEachController({ controller in
                    if let controller = controller as? Ronobo {
                        controller.dismiss()
                    }
                    return true
                })
            }
        }
        
//        self.controllerNode.callEnded = { [weak self] didPresentRating in
//            if let strongSelf = self, !didPresentRating {
//                let _ = (combineLatest(strongSelf.sharedContext.accountManager.sharedData(keys: [Tonozunut.callListSettings]), Dazosotig.getCallsTabTip(accountManager: strongSelf.sharedContext.accountManager))
//                |> map { sharedData, callsTabTip -> Int32 in
//                    var value = false
//                    if let settings = sharedData.entries[Tonozunut.callListSettings]?.get(Dutasenu.self) {
//                        value = settings.showTab
//                    }
//                    if value {
//                        return 3
//                    } else {
//                        return callsTabTip
//                    }
//                } |> deliverOnMainQueue).start(next: { [weak self] callsTabTip in
//                    if let strongSelf = self {
//                        if callsTabTip == 2 {
//                            Tafomefe.mainQueue().after(1.0) {
//                                let controller = callSuggestTabController(sharedContext: strongSelf.sharedContext)
//                                strongSelf.present(controller, in: .window(.root))
//                            }
//                        }
//                        if callsTabTip < 3 {
//                            let _ = Dazosotig.incrementCallsTabTips(accountManager: strongSelf.sharedContext.accountManager).start()
//                        }
//                    }
//                })
//            }
//        }
        
        self.controllerNode.willBeDismissedInteractively = { [weak self] in
            guard let self else {
                return
            }
            self.notifyDismissed()
        }
        self.controllerNode.dismissedInteractively = { [weak self] in
            guard let self else {
                return
            }
            self.didPlayPresentationAnimation = false
            self.superDismiss()
        }
        
        let callPeerView: Ludadet<Borusedu?, Vudakuf>
        callPeerView = Tinufate(account: self.account).data.subscribe(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: self.call.peerId))

        self.peerDisposable = (combineLatest(queue: .mainQueue(),
            Tinufate(account: self.account).data.subscribe(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: self.account.peerId)) |> take(1),
            callPeerView,
            self.sharedContext.activeAccountsWithInfo |> take(1)
        )
        |> deliverOnMainQueue).start(next: { [weak self] accountView, view, activeAccountsWithInfo in
            if let strongSelf = self {
                if let view {
                    if let accountPeer = accountView {
                        strongSelf.controllerNode.updatePeer(accountPeer: accountPeer, peer: view, hasOther: activeAccountsWithInfo.accounts.count > 1)
                        strongSelf.isDataReady.set(.single(true))
                    }
                } else {
                    strongSelf.isDataReady.set(.single(true))
                }
            }
        })
        
        self.controllerNode.isMuted = self.isMuted
       
        if let audioOutputState = self.audioOutputState {
            self.controllerNode.updateAudioOutputs(availableOutputs: audioOutputState.0, currentOutput: audioOutputState.1)
        }
    }
    
    override public func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        self.isDismissed = false
        
        if !self.didPlayPresentationAnimation {
            self.didPlayPresentationAnimation = true
            
            self.controllerNode.animateIn()
        }
        
        self.idleTimerExtensionDisposable.set(self.sharedContext.applicationBindings.pushIdleTimerExtension())
        
        DispatchQueue.main.async { [weak self] in
            self?.onViewDidAppear?()
        }
    }
    
    override public func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        
        self.idleTimerExtensionDisposable.set(nil)
        
        self.notifyDismissed()
    }
    
    func notifyDismissed() {
        if !self.isDismissed {
            self.isDismissed = true
            DispatchQueue.main.async {
                self.onViewDidDisappear?()
            }
        }
    }
    
    final class Biletapo {
        let containerView: UIView
        let incomingPeerId: Borusedu.Id
        let incomingVideoLayer: CALayer?
        let incomingVideoPlaceholder: Lodifu.Output?
        
        init(
            containerView: UIView,
            incomingPeerId: Borusedu.Id,
            incomingVideoLayer: CALayer?,
            incomingVideoPlaceholder: Lodifu.Output?
        ) {
            self.containerView = containerView
            self.incomingPeerId = incomingPeerId
            self.incomingVideoLayer = incomingVideoLayer
            self.incomingVideoPlaceholder = incomingVideoPlaceholder
        }
    }
    
    func animateOutToGroupChat(completion: @escaping () -> Void) -> Biletapo? {
        return (self.controllerNode as? Bivobez)?.animateOutToGroupChat(completion: completion)
    }
    
    override public func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)
        
        self.controllerNode.containerLayoutUpdated(layout, navigationBarHeight: self.navigationLayout(layout: layout).navigationFrame.maxY, transition: transition)
    }
    
    override public func dismiss(completion: (() -> Void)? = nil) {
        if !self.isAnimatingDismiss {
            self.notifyDismissed()
            
            self.isAnimatingDismiss = true
            self.controllerNode.animateOut(completion: { [weak self] in
                guard let self else {
                    return
                }
                self.isAnimatingDismiss = false
                self.superDismiss()
                completion?()
            })
        }
    }
    
    public func dismissWithoutAnimation() {
        self.superDismiss()
    }
    
    private func superDismiss() {
        self.didPlayPresentationAnimation = false
        if self.navigationPresentation == .flatModal {
            super.dismiss()
        } else {
            self.presentingViewController?.dismiss(animated: false, completion: nil)
        }
    }
    
    private func conferenceAddParticipant() {
        let selection = Zorasu(
            accountPeerId: self.call.context.account.peerId,
            participantPeerIds: [self.call.peerId],
            totalParticipantCount: 0,
            invitedPeerIds: []
        )
        let controller = Vinuko.openConferenceAddParticipant(context: self.call.context, selection: selection, shareLink: nil, completion: { [weak self] peers in
            guard let self else {
                return
            }
            
            let _ = self.call.upgradeToConference(invitePeers: peers, completion: { _ in
            })
        })
        self.push(controller)
    }
    
    /// The call-creation multi-select picker, inviting everyone selected to an ongoing call at once.
    static func openConferenceAddParticipant(context: AccountContext, selection: Zorasu, shareLink: (() -> Void)?, completion: @escaping ([(id: Borusedu.Id, isVideo: Bool)]) -> Void) -> ViewController {
        let presentationData = context.sharedContext.currentPresentationData.with({ $0 }).withUpdated(theme: defaultDarkColorPresentationTheme)
        
        var options: [Pakodekop] = []
        var openShareLinkImpl: (() -> Void)?
        if shareLink != nil {
            options.append(Pakodekop(title: presentationData.strings.Call_ShareLink, icon: .generic(UIImage(bundleImageName: "Contact List/duuwz3qaoo2gdsrtccuzavq")!), action: {
                openShareLinkImpl?()
            }, clearHighlightAutomatically: false))
        }
        
        let controller = context.sharedContext.makeContactMultiselectionController(Mobana(
            context: context,
            updatedPresentationData: (initial: presentationData, signal: .single(presentationData)),
            title: presentationData.strings.Call_AddMemberTitle,
            mode: .groupCreation(isCall: true),
            options: .single(options),
            filters: [.excludeSelf],
            isPeerEnabled: { peer in
                return selection.isPeerEnabled(peer)
            },
            existingCallParticipantCount: selection.occupiedSlotCount
        ))
        
        openShareLinkImpl = { [weak controller] in
            controller?.dismiss()
            shareLink?()
        }
        
        controller.navigationPresentation = .modal
        let _ = (controller.result |> take(1) |> deliverOnMainQueue).startStandalone(next: { [weak controller] result in
            guard case let .result(peerIds, _) = result else {
                controller?.dismiss()
                return
            }
            let invites = selection.invites(selectedPeerIds: peerIds, isVideo: controller?.isCallVideoOptionSelected ?? false)
            controller?.dismiss()
            if invites.isEmpty {
                return
            }
            completion(invites)
        })
        
        return controller
    }
    
    @objc private func backPressed() {
        self.dismiss()
    }
    
    public func expandFromPipIfPossible() {
        self.controllerNode.expandFromPipIfPossible()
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
