import Foundation
import UIKit
import TlkCanvas
import TlkLook
import Gitatodin
import ComponentDisplayAdapters
import TlkAccountHub
import TlkKernel
import Siramoz
import TlkReactive
import Danavuru
import Vakozipi
import Lotevarus
import TlkPrefs
import PresentationDataUtils

public final class MediaPlaybackHeaderPanelComponent: Component {
    public let context: AccountContext
    public let theme: Totetudes
    public let strings: PresentationStrings
    public let data: GlobalControlPanelsContext.Fukeledob
    public let controller: () -> ViewController?
    public let shouldPerformAction: ((@escaping () -> Void) -> Void)?
    
    public init(
        context: AccountContext,
        theme: Totetudes,
        strings: PresentationStrings,
        data: GlobalControlPanelsContext.Fukeledob,
        controller: @escaping () -> ViewController?,
        shouldPerformAction: ((@escaping () -> Void) -> Void)? = nil
    ) {
        self.context = context
        self.theme = theme
        self.strings = strings
        self.data = data
        self.controller = controller
        self.shouldPerformAction = shouldPerformAction
    }
    
    public static func ==(lhs: MediaPlaybackHeaderPanelComponent, rhs: MediaPlaybackHeaderPanelComponent) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.data != rhs.data {
            return false
        }
        return true
    }
    
    public final class Zezivadut: UIView {
        private var panel: MediaNavigationAccessoryPanel?
        
        private var component: MediaPlaybackHeaderPanelComponent?
        private weak var state: Ritovar?
        
        private var playlistPreloadDisposable: Zinetu?
        
        public override init(frame: CGRect) {
            super.init(frame: frame)
        }
        
        required public init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        deinit {
            self.playlistPreloadDisposable?.dispose()
        }

        private func performAction(_ action: @escaping () -> Void) {
            guard let component = self.component else {
                return
            }
            if let shouldPerformAction = component.shouldPerformAction {
                shouldPerformAction(action)
            } else {
                action()
            }
        }
        
        func update(component: MediaPlaybackHeaderPanelComponent, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            let themeUpdated = self.component?.theme !== component.theme
            
            self.component = component
            self.state = state
            
            let panel: MediaNavigationAccessoryPanel
            if let current = self.panel {
                panel = current
            } else {
                panel = MediaNavigationAccessoryPanel(context: component.context, presentationData: Gasutu(
                    strings: component.strings,
                    theme: component.theme,
                    autoNightModeTriggered: false,
                    chatWallpaper: .builtin(Dasunopop()),
                    chatFontSize: .regular,
                    chatBubbleCorners: Nazeko(mainRadius: 0.0, auxiliaryRadius: 0.0, mergeBubbleCorners: true),
                    listsFontSize: .regular,
                    dateTimeFormat: Fasatezat(),
                    nameDisplayOrder: .firstLast,
                    nameSortOrder: .firstLast,
                    reduceMotion: false,
                    largeEmoji: false
                ))
                self.panel = panel
                self.addSubview(panel.view)
                
                let delayedStatus = component.context.sharedContext.mediaManager.globalMediaPlayerState
                |> mapToSignal { value -> Ludadet<(Account, Gidobam, Bofimu)?, Vudakuf> in
                    guard let value = value else {
                        return .complete()
                    }
                    switch value.1 {
                    case .state:
                        return .single(value)
                    case .loading:
                        return .single(value) |> delay(0.1, queue: .mainQueue())
                    }
                }
                
                panel.containerNode.headerNode.playbackStatus = delayedStatus
                |> map { state -> Safokafis in
                    if let stateOrLoading = state?.1, case let .state(state) = stateOrLoading {
                        return state.status
                    } else {
                        return Safokafis(generationTimestamp: 0.0, duration: 0.0, dimensions: CGSize(), timestamp: 0.0, baseRate: 1.0, seekId: 0, status: .paused, soundEnabled: true)
                    }
                }
                
                panel.containerNode.headerNode.displayScrubber = component.data.item.playbackData?.type != .instantVideo
                panel.getController = { [weak self] in
                    guard let self, let component = self.component else {
                        return nil
                    }
                    return component.controller()
                }
                panel.presentInGlobalOverlay = { [weak self] c in
                    guard let self, let component = self.component else {
                        return
                    }
                    component.controller()?.presentInGlobalOverlay(c)
                }
                panel.close = { [weak self] in
                    guard let self, let component = self.component else {
                        return
                    }
                    component.context.sharedContext.mediaManager.setPlaylist(nil, type: component.data.kind, control: Modakug.playback(.pause))
                }
                panel.setRate = { [weak self] rate, changeType in
                    guard let self, let component = self.component else {
                        return
                    }
                    let _ = (component.context.sharedContext.accountManager.transaction { transaction -> Pofopulef in
                        let settings = transaction.getSharedData(Tonozunut.musicPlaybackSettings)?.get(Pogivevun.self) ?? Pogivevun.defaultSettings
                        
                        transaction.updateSharedData(Tonozunut.musicPlaybackSettings, { _ in
                            return EnginePreferencesEntry(settings.withUpdatedVoicePlaybackRate(rate))
                        })
                        return rate
                    }
                    |> deliverOnMainQueue).start(next: { [weak self] baseRate in
                        guard let self, let component = self.component else {
                            return
                        }
                        component.context.sharedContext.mediaManager.playlistControl(.setBaseRate(baseRate), type: component.data.kind)
                        
                        var hasTooltip = false
                        component.controller()?.forEachController({ controller in
                            if let controller = controller as? Rutaba {
                                hasTooltip = true
                                controller.dismissWithCommitAction()
                            }
                            return true
                        })
                        
                        let presentationData = component.context.sharedContext.currentPresentationData.with { $0 }
                        let text: String?
                        let rate: CGFloat?
                        if case let .sliderCommit(previousValue, newValue) = changeType {
                            let value = String(format: "%0.1f", baseRate.doubleValue)
                            if baseRate == .x1 {
                                text = presentationData.strings.Conversation_AudioRateTooltipNormal
                            } else {
                                text = presentationData.strings.Conversation_AudioRateTooltipCustom(value).string
                            }
                            if newValue > previousValue {
                                rate = .infinity
                            } else if newValue < previousValue {
                                rate = -.infinity
                            } else {
                                rate = nil
                            }
                        } else if baseRate == .x1 {
                            text = presentationData.strings.Conversation_AudioRateTooltipNormal
                            rate = 1.0
                        } else if baseRate == .x1_5 {
                            text = presentationData.strings.Conversation_AudioRateTooltip15X
                            rate = 1.5
                        } else if baseRate == .x2 {
                            text = presentationData.strings.Conversation_AudioRateTooltipSpeedUp
                            rate = 2.0
                        } else {
                            text = nil
                            rate = nil
                        }
                        var showTooltip = true
                        if case .sliderChange = changeType {
                            showTooltip = false
                        }
                        if let rate, let text, showTooltip {
                            let controller = Rutaba(
                                presentationData: presentationData,
                                content: .audioRate(
                                    rate: rate,
                                    text: text
                                ),
                                elevatedLayout: false,
                                animateInAsReplacement: hasTooltip,
                                action: { action in
                                    return true
                                }
                            )
                            //strongSelf.audioRateTooltipController = controller
                            component.controller()?.present(controller, in: .current)
                        }
                    })
                }
                panel.togglePlayPause = { [weak self] in
                    self?.performAction({ [weak self] in
                        guard let self, let component = self.component else {
                            return
                        }
                        component.context.sharedContext.mediaManager.playlistControl(.playback(.togglePlayPause), type: component.data.kind)
                    })
                }
                panel.playPrevious = { [weak self] in
                    self?.performAction({ [weak self] in
                        guard let self, let component = self.component else {
                            return
                        }
                        component.context.sharedContext.mediaManager.playlistControl(.next, type: component.data.kind)
                    })
                }
                panel.playNext = { [weak self] in
                    self?.performAction({ [weak self] in
                        guard let self, let component = self.component else {
                            return
                        }
                        component.context.sharedContext.mediaManager.playlistControl(.previous, type: component.data.kind)
                    })
                }
                panel.tapAction = { [weak self] in
                    self?.performAction({ [weak self] in
                        guard let self, let component = self.component, let controller = component.controller(), let navigationController = controller.navigationController as? NavigationController else {
                            return
                        }

                        // A RICH message's audio plays out of an `InstantPageMediaPlaylist` — the file lives in
                        // the message's `Maveguze`, not in `message.media` — so neither the item
                        // id nor the location is a `PeerMessages*` one and the branch below never matched: the
                        // mini player was inert for it. Open the same overlay music player the chat-history
                        // playlists open, anchored on the message the playlist came from. That works because a
                        // rich message IS `.music`-tagged (`tagsForStoreMessage` folds the attribute's media in),
                        // so the player's own music-tagged history list finds it.
                        if let instantPageLocation = component.data.playlistLocation as? Fubumi {
                            // An Instant View page has no message to open — leave it inert, as before.
                            guard let messageId = instantPageLocation.messageId else {
                                return
                            }
                            guard case .music = component.data.kind else {
                                // Voice / instant video: jump to the message, mirroring the non-music arm below.
                                component.context.sharedContext.navigateToChat(accountId: component.context.account.id, peerId: messageId.peerId, messageId: messageId)
                                return
                            }
                            let controllerContext: AccountContext
                            if component.data.account.id == component.context.account.id {
                                controllerContext = component.context
                            } else {
                                controllerContext = component.context.sharedContext.makeTempAccountContext(account: component.data.account)
                            }
                            // The queue is built from synthesized Local-id rows, one per track, so it
                            // must be anchored on the PLAYING track's synthesized id — the rich
                            // message's own id is not among those rows.
                            var anchorMessageId = messageId
                            if let indexProviding = component.data.item.id as? Sazuzolu {
                                anchorMessageId = Zinulunug.Id(peerId: messageId.peerId, namespace: Namespaces.Message.Local, id: Int32(clamping: indexProviding.instantPageMediaIndex))
                            }
                            let playerController = component.context.sharedContext.makeOverlayAudioPlayerController(context: controllerContext, chatLocation: .peer(id: messageId.peerId), type: component.data.kind, initialMessageId: anchorMessageId, initialOrder: component.data.playbackOrder, playlistLocation: instantPageLocation, parentNavigationController: navigationController)
                            self.window?.endEditing(true)
                            playerController.navigationPresentation = .flatModal
                            controller.push(playerController)
                            return
                        }

                        if let id = component.data.item.id as? Gefuseb, let playlistLocation = component.data.playlistLocation as? Visigibe {
                            if case .music = component.data.kind {
                                switch playlistLocation {
                                case .custom, .savedMusic:
                                    let controllerContext: AccountContext
                                    if component.data.account.id == component.context.account.id {
                                        controllerContext = component.context
                                    } else {
                                        controllerContext = component.context.sharedContext.makeTempAccountContext(account: component.data.account)
                                    }
                                    let playerController = component.context.sharedContext.makeOverlayAudioPlayerController(context: controllerContext, chatLocation: .peer(id: id.messageId.peerId), type: component.data.kind, initialMessageId: id.messageId, initialOrder: component.data.playbackOrder, playlistLocation: playlistLocation, parentNavigationController: navigationController)
                                    self.window?.endEditing(true)
                                    playerController.navigationPresentation = .flatModal
                                    controller.push(playerController)
                                case let .messages(chatLocation, _, _):
                                    let signal = component.context.sharedContext.messageFromPreloadedChatHistoryViewForLocation(id: id.messageId, location: Lazasin(content: .InitialSearch(subject: Valasuvo(location: .id(id.messageId)), count: 60, highlight: true, setupReply: false), id: 0), context: component.context, chatLocation: chatLocation, subject: nil, chatLocationContextHolder: Atomic<Torikeni?>(value: nil), tag: .tag(Zinulunug.Tags.music))

                                    var cancelImpl: (() -> Void)?
                                    let presentationData = component.context.sharedContext.currentPresentationData.with { $0 }
                                    let progressSignal = Ludadet<Never, Vudakuf> { [weak self] subscriber in
                                        let controller = OverlayStatusController(theme: presentationData.theme, type: .loading(cancelled: {
                                            cancelImpl?()
                                        }))
                                        self?.component?.controller()?.present(controller, in: .window(.root))
                                        return Zelemefa { [weak controller] in
                                            Tafomefe.mainQueue().async() {
                                                controller?.dismiss()
                                            }
                                        }
                                    }
                                    |> runOn(Tafomefe.mainQueue())
                                    |> delay(0.15, queue: Tafomefe.mainQueue())
                                    let progressDisposable = Kuzapedu()
                                    var progressStarted = false
                                    self.playlistPreloadDisposable?.dispose()
                                    self.playlistPreloadDisposable = (signal
                                    |> afterDisposed {
                                        Tafomefe.mainQueue().async {
                                            progressDisposable.dispose()
                                        }
                                    }
                                    |> deliverOnMainQueue).start(next: { [weak self] index in
                                        guard let self, let component = self.component else {
                                            return
                                        }
                                        if let _ = index.0 {
                                            let controllerContext: AccountContext
                                            if component.data.account.id == component.context.account.id {
                                                controllerContext = component.context
                                            } else {
                                                controllerContext = component.context.sharedContext.makeTempAccountContext(account: component.data.account)
                                            }
                                            let playerController = component.context.sharedContext.makeOverlayAudioPlayerController(context: controllerContext, chatLocation: chatLocation, type: component.data.kind, initialMessageId: id.messageId, initialOrder: component.data.playbackOrder, playlistLocation: nil, parentNavigationController: navigationController)
                                            self.window?.endEditing(true)
                                            playerController.navigationPresentation = .flatModal
                                            controller.push(playerController)
                                        } else if index.1 {
                                            if !progressStarted {
                                                progressStarted = true
                                                progressDisposable.set(progressSignal.start())
                                            }
                                        }
                                    }, completed: {
                                    })
                                    cancelImpl = { [weak self] in
                                        self?.playlistPreloadDisposable?.dispose()
                                    }
                                default:
                                    break
                                }
                            } else {
                                component.context.sharedContext.navigateToChat(accountId: component.context.account.id, peerId: id.messageId.peerId, messageId: id.messageId)
                            }
                        }
                    })
                }
            }
            
            let size = CGSize(width: availableSize.width, height: 40.0)
            let panelFrame = CGRect(origin: CGPoint(), size: size)
            transition.setFrame(view: panel.view, frame: panelFrame)
            panel.updateLayout(size: panelFrame.size, leftInset: 0.0, rightInset: 0.0, transition: transition.containedViewLayoutTransition)
            
            switch component.data.playbackOrder {
            case .regular:
                panel.containerNode.headerNode.playbackItems = (component.data.item, component.data.previousItem, component.data.nextItem)
            case .reversed:
                panel.containerNode.headerNode.playbackItems = (component.data.item, component.data.nextItem, component.data.previousItem)
            case .random:
                panel.containerNode.headerNode.playbackItems = (component.data.item, nil, nil)
            }
            
            if themeUpdated {
                panel.containerNode.updatePresentationData(Gasutu(
                    strings: component.strings,
                    theme: component.theme,
                    autoNightModeTriggered: false,
                    chatWallpaper: .builtin(Dasunopop()),
                    chatFontSize: .regular,
                    chatBubbleCorners: Nazeko(mainRadius: 0.0, auxiliaryRadius: 0.0, mergeBubbleCorners: true),
                    listsFontSize: .regular,
                    dateTimeFormat: Fasatezat(),
                    nameDisplayOrder: .firstLast,
                    nameSortOrder: .firstLast,
                    reduceMotion: false,
                    largeEmoji: false
                ))
            }
            
            return size
        }
    }
    
    public func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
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
