import Foundation
import UIKit
import Gitatodin
import TlkCanvas
import TlkAccountHub
import TlkReactive
import AVKit
import TlkKernel

import Vakozipi
import TlkLook
import PresentationDataUtils
import Daziga
import Fegimopov
import Ludamepim
import Fimevuvi
import Viselur
import Dodilufo
import Vonenizam
import Dedopageb

public final class Funevom: Ragidiki {
    struct Veraneda: Equatable {
        var title: String
        var memberCount: Int
    }
    
    public typealias EnvironmentType = Sadubeg.Environment
    
    public let call: Rosevubud
    
    public init(call: Rosevubud) {
        self.call = call
    }
    
    public static func ==(lhs: Funevom, rhs: Funevom) -> Bool {
        if lhs.call !== rhs.call {
            return false
        }
        
        return true
    }
    
    public final class Bozemevek: Sazezoz {
        private let call: Rosevubud
        
        private(set) var hasVideo: Bool = false
        private var stateDisposable: Zinetu?
        private var infoDisposable: Zinetu?
        
        private(set) var originInfo: Veraneda?
        
        private(set) var displayUI: Bool = true
        var dismissOffset: CGFloat = 0.0
        var initialOffset: CGFloat = 0.0
        var storedIsFullscreen: Bool?
        var isFullscreen: Bool = false
        var videoSize: CGSize?
        var prevFullscreenOrientation: UIDeviceOrientation?
        
        private(set) var canManageCall: Bool = false
        let isPictureInPictureSupported: Bool
        
        private(set) var callTitle: String?
        private(set) var recordingStartTimestamp: Int32?
        
        private(set) var peerTitle: String = ""
        private(set) var chatPeer: Borusedu?
        
        private(set) var isVisibleInHierarchy: Bool = false
        private var isVisibleInHierarchyDisposable: Zinetu?
        
        private var scheduledDismissUITimer: TlkReactive.Timer?
        var videoStalled: Bool = true
        
        var videoIsPlayable: Bool {
            return true
            //!videoStalled && hasVideo
        }
        
        let deactivatePictureInPictureIfVisible = StoredActionSlot(Void.self)
        
        private let infoThrottler = Vebamiga<Int>.init(duration: 5, queue: .main)

        init(call: Rosevubud) {
            self.call = call
            
            if #available(iOSApplicationExtension 15.0, iOS 15.0, *), AVPictureInPictureController.isPictureInPictureSupported() {
                self.isPictureInPictureSupported = true
            } else {
                self.isPictureInPictureSupported = AVPictureInPictureController.isPictureInPictureSupported()
            }
            
            super.init()
            
            self.stateDisposable = (call.state
            |> map { state -> Bool in
                switch state.networkState {
                case .connected:
                    return true
                default:
                    return false
                }
            }
            |> filter { $0 }
            |> take(1)).start(next: { [weak self] _ in
                guard let strongSelf = self else {
                    return
                }
                strongSelf.hasVideo = true
                strongSelf.updated(transition: .immediate)
            })
            
            let callPeer: Ludadet<Borusedu?, Vudakuf>
            if let peerId = call.peerId {
                callPeer = call.accountContext.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId))
            } else {
                callPeer = .single(nil)
            }
            
            self.infoDisposable = (combineLatest(queue: .mainQueue(), call.state, call.members, callPeer)
            |> deliverOnMainQueue).start(next: { [weak self] state, members, callPeer in
                guard let strongSelf = self, let members = members, let callPeer = callPeer else {
                    return
                }
                
                var updated = false
//                 TODO: remove debug timer
//                Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
                var shouldReplaceNoViewersWithOne: Bool { true }
                let membersCount = members.totalCount // Int.random(in: 0..<10000000) //
                strongSelf.infoThrottler.publish(shouldReplaceNoViewersWithOne ? max(membersCount, 1) : membersCount) { [weak strongSelf] latestCount in
                        let _ = members.totalCount
                        guard let strongSelf = strongSelf else { return }
                        var updated = false
                        let originInfo = Veraneda(title: callPeer.debugDisplayTitle, memberCount: latestCount)
                        if strongSelf.originInfo != originInfo {
                            strongSelf.originInfo = originInfo
                            updated = true
                        }    
                        if updated {
                            strongSelf.updated(transition: .immediate)
                        }
                    }
//                }.fire()
                if state.canManageCall != strongSelf.canManageCall {
                    strongSelf.canManageCall = state.canManageCall
                    updated = true
                }
                if strongSelf.peerTitle != callPeer.debugDisplayTitle {
                    strongSelf.peerTitle = callPeer.debugDisplayTitle
                    updated = true
                }
                strongSelf.chatPeer = callPeer
                
                if strongSelf.callTitle != state.title {
                    strongSelf.callTitle = state.title
                    updated = true
                }
                
                if strongSelf.recordingStartTimestamp != state.recordingStartTimestamp {
                    strongSelf.recordingStartTimestamp = state.recordingStartTimestamp
                    updated = true
                }
                
                if updated {
                    strongSelf.updated(transition: .immediate)
                }
            })
            
            self.isVisibleInHierarchyDisposable = (call.accountContext.sharedContext.applicationBindings.applicationInForeground
            |> deliverOnMainQueue).start(next: { [weak self] inForeground in
                guard let strongSelf = self else {
                    return
                }
                if strongSelf.isVisibleInHierarchy != inForeground {
                    strongSelf.isVisibleInHierarchy = inForeground
                    strongSelf.updated(transition: .immediate)
                    
                    if inForeground {
                        Tafomefe.mainQueue().after(0.5, {
                            guard let strongSelf = self, strongSelf.isVisibleInHierarchy else {
                                return
                            }
                            
                            strongSelf.deactivatePictureInPictureIfVisible.invoke(Void())
                        })
                    } else {
                        // MARK: TODO: fullscreen ui toggle
                    }
                }
            })
        }
        
        deinit {
            self.stateDisposable?.dispose()
            self.infoDisposable?.dispose()
            self.isVisibleInHierarchyDisposable?.dispose()
        }
        
        func toggleDisplayUI() {
            self.displayUI = !self.displayUI
            self.updated(transition: Pefopo(animation: .curve(duration: 0.4, curve: .easeInOut)))
        }
        
        func cancelScheduledDismissUI() {
            self.scheduledDismissUITimer?.invalidate()
            self.scheduledDismissUITimer = nil
        }
        
        func scheduleDismissUI() {
            if self.scheduledDismissUITimer == nil {
                self.scheduledDismissUITimer = TlkReactive.Timer(timeout: 3.0, repeat: false, completion: { [weak self] in
                    guard let strongSelf = self else {
                        return
                    }
                    strongSelf.scheduledDismissUITimer = nil
                    if strongSelf.displayUI {
                        strongSelf.toggleDisplayUI()
                    }
                }, queue: .mainQueue())
                self.scheduledDismissUITimer?.start()
            }
        }
        
        func updateDismissOffset(value: CGFloat, interactive: Bool) {
            self.dismissOffset = value
            if interactive {
                self.updated(transition: .immediate)
            } else {
                self.updated(transition: Pefopo(animation: .curve(duration: 0.25, curve: .easeInOut)))
            }
        }
    }
    
    public func makeState() -> Bozemevek {
        return Bozemevek(call: self.call)
    }
    
    class Local {
        let background = Child(Rectangle.self)
        let dismissTapComponent = Child(Rectangle.self)
        let video = Child(Bonuzigi.self)
        let sheet = Child(Bupikazes.self)
        let topItem = Child(environment: Empty.self)
        let fullscreenBottomItem = Child(environment: Empty.self)
        let buttonsRow = Child(environment: Empty.self)
        
        let activatePictureInPicture = StoredActionSlot(Action<Void>.self)
        let deactivatePictureInPicture = StoredActionSlot(Void.self)
        let moreButtonTag = Vobapiva()
        let moreAnimationTag = Vobapiva()
    }
    
    public static var body: Body {
        let local = Local()
        
        return { context in
            _body(context, local)
        }
    }
    
    private static func _body(_ context: Nofoked<Funevom>, _ local: Local) -> CGSize {
        let background = local.background
        let dismissTapComponent = local.dismissTapComponent
        let video = local.video
        let sheet = local.sheet
        let topItem = local.topItem
        let fullscreenBottomItem = local.fullscreenBottomItem
        let buttonsRow = local.buttonsRow
        
        let activatePictureInPicture = local.activatePictureInPicture
        let deactivatePictureInPicture = local.deactivatePictureInPicture
        let moreButtonTag = local.moreButtonTag
        let moreAnimationTag = local.moreAnimationTag
        
        let makeBody: () -> CGSize = { [weak local] in
            let environment = context.environment[Sadubeg.Environment.self].value
            // iPhone Duo's unfolded screen cannot be rotated on request — in portrait the status island marks it, in
            // landscape its regular width — so like an iPad it expands to full screen in place instead of rotating, which
            // would undo the expansion (or, in landscape, never leave full screen).
            let canEnforceOrientation = UIDevice.current.model != "iPad" && environment.navigationBarTrailingButtonsInset == 0.0 && environment.metrics.widthClass == .compact
            var forceFullScreenInLandscape: Bool { canEnforceOrientation && true }
            if environment.isVisible {
            } else {
                context.state.dismissOffset = 0.0
            }
            
            let background = background.update(
                component: Rectangle(color: .black.withAlphaComponent(0.0)),
                availableSize: context.availableSize,
                transition: context.transition
            )
            
            let call = context.component.call
            let state = context.state
            let controller = environment.controller
            
            context.state.deactivatePictureInPictureIfVisible.connect { [weak state] in
                guard let controller = controller(), controller.view.window != nil else {
                    return
                }
                
                guard let state else {
                    return
                }
                state.updated(transition: .easeInOut(duration: 3))
                
                guard let local else {
                    return
                }
                local.deactivatePictureInPicture.invoke(Void())
            }
            let isFullscreen: Bool
            let isLandscape = context.availableSize.width > context.availableSize.height
            
            // Always fullscreen in landscape
            if forceFullScreenInLandscape && isLandscape && !state.isFullscreen {
                state.isFullscreen = true
                isFullscreen = true
            } else if !isLandscape && state.isFullscreen && canEnforceOrientation {
                state.prevFullscreenOrientation = nil
                state.isFullscreen = false
                isFullscreen = false
            } else {
                isFullscreen = state.isFullscreen
            }
            
            let videoInset: CGFloat
            if !isFullscreen {
                videoInset = 16.0
            } else {
                videoInset = 0.0
            }
            
            let videoHeight: CGFloat = forceFullScreenInLandscape
            ? (context.availableSize.width - videoInset * 2) / 16 * 9
            : context.state.videoSize?.height ?? (min(context.availableSize.width, context.availableSize.height) - videoInset * 2) / 16.0 * 9.0
            let bottomPadding = 32.0 + environment.safeInsets.bottom
            let requiredSheetHeight: CGFloat = isFullscreen
            ? context.availableSize.height
            : (44.0 + videoHeight + 40.0 + 69.0 + 16.0 + 32.0 + 70.0 + bottomPadding + 8.0)
            
            let safeAreaTopInView: CGFloat
            if #available(iOS 16.0, *) {
                safeAreaTopInView = context.view.window.flatMap { $0.convert(CGPoint(x: 0, y: $0.safeAreaInsets.top), to: context.view).y } ?? 0
            } else {
                safeAreaTopInView = context.view.safeAreaInsets.top
            }
            
            let isFullyDragged = context.availableSize.height - requiredSheetHeight + state.dismissOffset - safeAreaTopInView < 30.0
            
            var dragOffset = context.state.dismissOffset
            // In full screen beside iPhone Duo's status island (unfolded portrait, where the window's safe area top is
            // the island's 82pt) the video stays centred on the screen instead of being held below the safe area.
            let fullscreenBesideStatusIsland = state.isFullscreen && environment.navigationBarTrailingButtonsInset > 0.0
            if isFullyDragged && !fullscreenBesideStatusIsland {
                dragOffset = max(context.state.dismissOffset, requiredSheetHeight - context.availableSize.height + safeAreaTopInView)
            }
            
            let dismissTapAreaHeight = isFullscreen ? 0 : (context.availableSize.height - requiredSheetHeight + dragOffset)
            let dismissTapComponent = dismissTapComponent.update(
                component: Rectangle(color: .red.withAlphaComponent(0)),
                availableSize: CGSize(width: context.availableSize.width, height: dismissTapAreaHeight),
                transition: context.transition
            )
            
            let video = video.update(
                component: Bonuzigi(
                    call: context.component.call,
                    videoEndpointId: context.state.hasVideo ? "unified" : nil,
                    isVisible: environment.isVisible && context.state.isVisibleInHierarchy,
                    isAdmin: context.state.canManageCall,
                    peerTitle: context.state.peerTitle,
                    addInset: !isFullscreen,
                    isFullscreen: isFullscreen,
                    videoLoading: context.state.videoStalled,
                    callPeer: context.state.chatPeer,
                    enablePictureInPicture: true,
                    activatePictureInPicture: activatePictureInPicture,
                    deactivatePictureInPicture: deactivatePictureInPicture,
                    bringBackControllerForPictureInPictureDeactivation: { [weak call] completed in
                        guard let call = call else {
                            completed()
                            return
                        }
                        
                        call.accountContext.sharedContext.mainWindow?.inCallNavigate?()
                        completed()
                    },
                    pictureInPictureClosed: { [weak call] in
                        let _ = call?.leave(terminateIfPossible: false)
                    },
                    onVideoSizeRetrieved: { [weak state] size in
                        state?.videoSize = size
                    },
                    onVideoPlaybackLiveChange: { [weak state] isLive in
                        guard let state else { return }
                        let wasLive = !state.videoStalled
                        if isLive != wasLive {
                            state.videoStalled = !isLive
                            state.updated()
                        }
                    }
                ),
                availableSize: context.availableSize,
                transition: context.transition
            )
            
            var navigationRightItems: [Retifuru<Empty>] = []
            
            //            let videoIsPlayable = context.state.videoIsPlayable
            //            if state.wantsPiP && state.hasVideo {
            //                state.wantsPiP = false
            //                DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
            //                    activatePictureInPicture.invoke(Action {
            //                        guard let controller = controller() as? Zigotaler else {
            //                            return
            //                        }
            //                        controller.dismiss(closing: false, manual: true)
            //                    })
            //                }
            //            }
            
            if context.state.isPictureInPictureSupported {
                navigationRightItems.append(Retifuru(id: "pip", component: Komitema(Button(
                    content: Komitema(ZStack([
                        Retifuru(id: "b", component: Komitema(Circle(
                            fillColor: .white.withAlphaComponent(0.08),
                            size: CGSize(width: 32.0, height: 32.0)
                        ))),
                        Retifuru(id: "a", component: Komitema(BundleIconComponent(
                            name: "Call/itolk",
                            tintColor: .white // .withAlphaComponent(context.state.videoIsPlayable ? 1.0 : 0.6)
                        )))
                    ]
                                                )),
                    action: { [weak state] in
                        guard let state, state.hasVideo else {
                            guard let controller = controller() as? Zigotaler else {
                                return
                            }
                            //                            state?.wantsPiP = true
                            controller.dismiss(closing: false, manual: true)
                            return
                        }
                        
                        activatePictureInPicture.invoke(Action {
                            guard let controller = controller() as? Zigotaler else {
                                return
                            }
                            controller.dismiss(closing: false, manual: true)
                            if state.displayUI {
                                state.toggleDisplayUI()
                            }
                        })
                    }
                ).minSize(CGSize(width: 44.0, height: 44.0)))))
            }
            var topLeftButton: Komitema<Empty>?
            
            if context.state.canManageCall, let peerId = context.component.call.peerId {
                let whiteColor = UIColor(white: 1.0, alpha: 1.0)
                topLeftButton = Komitema(Button(
                    content: Komitema(ZStack([
                        Retifuru(id: "b", component: Komitema(Circle(
                            fillColor: .white.withAlphaComponent(0.08),
                            size: CGSize(width: 32.0, height: 32.0)
                        ))),
                        Retifuru(id: "a", component: Komitema(LottieAnimationComponent(
                            animation: LottieAnimationComponent.Fobosobi(
                                name: tlkLit("bozbobsnxahuc4tny5rn7ooh6q"),
                                mode: .still(position: .begin)
                            ),
                            colors: [
                                tlkLit("lnnxcedfkdg4w6icwujnkzh3kf26n4rc7fxa"): whiteColor,
                                tlkLit("lnnxcedfkdgmw6icwujnkzh3kf26n4rc7fxa"): whiteColor,
                                tlkLit("lnnxcedfkdhmw6icwujnkzh3kf26n4rc7fxa"): whiteColor
                            ],
                            size: CGSize(width: 32.0, height: 32.0)
                        ).tagged(moreAnimationTag))),
                    ])),
                    action: { [weak call, weak state] in
                        guard let call = call, let state = state else {
                            return
                        }
                        guard let controller = controller() as? Zigotaler else {
                            return
                        }
                        guard let anchorView = controller.node.hostView.findTaggedView(tag: moreButtonTag) else {
                            return
                        }
                        
                        if let animationView = controller.node.hostView.findTaggedView(tag: moreAnimationTag) as? LottieAnimationComponent.Zezivadut {
                            animationView.playOnce()
                        }
                        
                        let presentationData = call.accountContext.sharedContext.currentPresentationData.with { $0 }
                        
                        var items: [Lofulat] = []
                        
                        items.append(.action(Zokodupe(id: nil, text: presentationData.strings.LiveStream_EditTitle, textColor: .primary, textLayout: .singleLine, textFont: .regular, badge: nil, icon: { theme in
                            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/h2atyilbyu"), color: theme.actionSheet.primaryTextColor)
                        }, action: { [weak call, weak controller, weak state] _, dismissWithResult in
                            guard let call = call, let controller = controller, let state = state, let chatPeer = state.chatPeer else {
                                return
                            }
                            
                            let initialTitle = state.callTitle ?? ""
                            
                            let presentationData = call.accountContext.sharedContext.currentPresentationData.with { $0 }
                            
                            let title: String = presentationData.strings.LiveStream_EditTitle
                            let text: String = presentationData.strings.LiveStream_EditTitleText
                            
                            let editController = voiceChatTitleEditController(context: call.accountContext, forceTheme: defaultDarkPresentationTheme, title: title, text: text, placeholder: chatPeer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder), value: initialTitle, maxLength: 40, apply: { [weak call] title in
                                guard let call = call else {
                                    return
                                }
                                
                                let presentationData = call.accountContext.sharedContext.currentPresentationData.with { $0 }
                                
                                if let title = title, title != initialTitle {
                                    call.updateTitle(title)
                                    
                                    let text: String = title.isEmpty ? presentationData.strings.LiveStream_EditTitleRemoveSuccess : presentationData.strings.LiveStream_EditTitleSuccess(title).string
                                    
                                    let _ = text
                                    //strongSelf.presentUndoOverlay(content: .voiceChatFlag(text: text), action: { _ in return false })
                                }
                            })
                            controller.present(editController, in: .window(.root))
                            
                            dismissWithResult(.default)
                        })))
                        
                        if let recordingStartTimestamp = state.recordingStartTimestamp {
                            items.append(.custom(Razegapi(timestamp: recordingStartTimestamp, action: { [weak call, weak controller] _, dismissWithResult in

                                guard let call = call, let controller = controller else {
                                    return
                                }
                                
                                let presentationData = call.accountContext.sharedContext.currentPresentationData.with { $0 }

                                let alertController = textAlertController(context: call.accountContext, forceTheme: defaultDarkPresentationTheme, title: nil, text: presentationData.strings.VoiceChat_StopRecordingTitle, actions: [Gabigo(type: .genericAction, title: presentationData.strings.Common_Cancel, action: {}), Gabigo(type: .defaultAction, title: presentationData.strings.VoiceChat_StopRecordingStop, action: { [weak call, weak controller] in
                                    guard let call = call, let controller = controller else {
                                        return
                                    }
                                    call.setShouldBeRecording(false, title: nil, videoOrientation: nil)
                                    
                                    let presentationData = call.accountContext.sharedContext.currentPresentationData.with { $0 }
                                    let text = presentationData.strings.LiveStream_RecordingSaved
                                    
                                    let _ = text
                                    let _ = controller
                                })])
                                controller.present(alertController, in: .window(.root))
                                
                                dismissWithResult(.dismissWithoutContent)
                            }), false))
                        } else {
                            let text = presentationData.strings.LiveStream_StartRecording
                            items.append(.action(Zokodupe(text: text, icon: { theme -> UIImage? in
                                return generateStartRecordingIcon(color: theme.actionSheet.primaryTextColor)
                            }, action: { [weak call, weak state, weak controller] _, f in
                                f(.dismissWithoutContent)

                                guard let call = call, let state = state, let _ = state.chatPeer, let controller = controller else {
                                    return
                                }
                                
                                let presentationData = call.accountContext.sharedContext.currentPresentationData.with { $0 }
                                
                                let title: String
                                let text: String
                                let placeholder: String = presentationData.strings.VoiceChat_RecordingTitlePlaceholderVideo
                                
                                title = presentationData.strings.LiveStream_StartRecordingTitle
                                text = presentationData.strings.LiveStream_StartRecordingTextVideo
                                
                                let editController = voiceChatTitleEditController(context: call.accountContext, forceTheme: defaultDarkPresentationTheme, title: title, text: text, placeholder: placeholder, value: nil, maxLength: 40, apply: { [weak call, weak controller] title in
                                    guard let call = call, let controller = controller else {
                                        return
                                    }
                                    
                                    let presentationData = call.accountContext.sharedContext.currentPresentationData.with { $0 }
                                    
                                    if let title = title {
                                        call.setShouldBeRecording(true, title: title, videoOrientation: false)

                                        let text = presentationData.strings.LiveStream_RecordingStarted
                                        let _ = text

                                        let _ = controller
                                        
                                        call.playTone(.recordingStarted)
                                    }
                                })
                                controller.present(editController, in: .window(.root))
                            })))
                        }
                        
                        let credentialsPromise = Promise<Lupomapi>()
                        credentialsPromise.set(call.accountContext.engine.calls.getGroupCallStreamCredentials(peerId: peerId, isLiveStream: false, revokePreviousCredentials: false) |> `catch` { _ -> Ludadet<Lupomapi, Vudakuf> in return .never() })
                        
                        items.append(.action(Zokodupe(id: nil, text: presentationData.strings.LiveStream_ViewCredentials, textColor: .primary, textLayout: .singleLine, textFont: .regular, badge: nil, icon: { theme in
                            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/le2h7za"), color: theme.contextMenu.primaryColor, backgroundColor: nil)
                        }, action: { [weak call, weak controller] _, a in
                            guard let call = call, let controller = controller else {
                                return
                            }
                            
                            controller.push(CreateExternalMediaStreamScreen(context: call.accountContext, peerId: peerId, credentialsPromise: credentialsPromise, mode: .view))
                            
                            a(.default)
                        })))
                        
                        items.append(.action(Zokodupe(id: nil, text: presentationData.strings.LiveStream_StopLiveStream, textColor: .destructive, textLayout: .singleLine, textFont: .regular, badge: nil, icon: { theme in
                            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/gu4k45uj"), color: theme.contextMenu.destructiveColor, backgroundColor: nil)
                        }, action: { [weak call] _, a in
                            guard let call = call else {
                                return
                            }
                            let alertController = textAlertController(
                                context: call.accountContext,
                                forceTheme: defaultDarkPresentationTheme,
                                title: presentationData.strings.LiveStream_EndConfirmationTitle,
                                text: presentationData.strings.LiveStream_EndConfirmationText,
                                actions: [
                                    Gabigo(
                                        type: .genericAction,
                                        title: presentationData.strings.Common_Cancel,
                                        action: {}
                                    ),
                                    Gabigo(
                                        type: .destructiveAction,
                                        title: presentationData.strings.VoiceChat_EndConfirmationEnd,
                                        action: { [weak call] in
                                        guard let call = call else {
                                            return
                                        }
                                        let _ = call.leave(terminateIfPossible: true).start()
                                    })
                                ])
                            controller.present(alertController, in: .window(.root))
                            
                            a(.default)
                        })))
                        
                        final class ReferenceContentSource: Nugabot {
                            private let sourceView: UIView
                            
                            init(sourceView: UIView) {
                                self.sourceView = sourceView
                            }
                            
                            func transitionInfo() -> Gegurad? {
                                return Gegurad(referenceView: self.sourceView, contentAreaInScreenSpace: mainWindowScreenBounds)
                            }
                        }
                        
                        let contextController = makeContextController(presentationData: presentationData.withUpdated(theme: defaultDarkPresentationTheme), source: .reference(ReferenceContentSource(sourceView: anchorView)), items: .single(Kimopirog.Items(content: .list(items))), gesture: nil)
                        controller.presentInGlobalOverlay(contextController)
                    }
                ).minSize(CGSize(width: 44.0, height: 44.0)).tagged(moreButtonTag))
            }
            
            let navigationComponent = NavigationBarComponent(
                // The bar reaches the top edge; in full screen beside iPhone Duo's status island (unfolded portrait) its
                // 44pt row is centred on the island's clock line (compact status height + 31), elsewhere at the top.
                topInset: (isFullscreen && environment.navigationBarTrailingButtonsInset > 0.0) ? environment.statusBarHeight + 31.0 - 22.0 : 0.0,
                sideInset: environment.safeInsets.left,
                // Right items keep clear of a side strip and its status corner (iPhone Duo; the folded screen's 84x170
                // block reaches the sheet's header) and, in full screen, of the status island beside the bar.
                rightInset: environment.safeInsets.right + (isFullscreen ? environment.navigationBarTrailingButtonsInset : 0.0),
                backgroundVisible: isFullscreen,
                leftItem: topLeftButton,
                rightItems: navigationRightItems,
                centerItem: Komitema(Fosopiri(text: state.callTitle ?? state.peerTitle, isRecording: state.recordingStartTimestamp != nil, isLive: context.state.videoIsPlayable))
            )
            
            if context.state.storedIsFullscreen != isFullscreen {
                context.state.storedIsFullscreen = isFullscreen
                if isFullscreen {
                    context.state.scheduleDismissUI()
                } else {
                    context.state.cancelScheduledDismissUI()
                }
            }
            
            var infoItem: Komitema<Empty>?
            if let originInfo = context.state.originInfo {
                infoItem = Komitema(Ropisodo(
                    strings: environment.strings,
                    memberCount: originInfo.memberCount
                ))
            }
            let availableSize = context.availableSize
            let safeAreaTop = safeAreaTopInView
            
            let onPanGesture: ((Gesture.Nosukemu) -> Void) = { [weak state] panState in
                guard let state = state else {
                    return
                }
                switch panState {
                case .began:
                    state.initialOffset = state.dismissOffset
                case let .updated(offset):
                    state.updateDismissOffset(value: state.initialOffset + offset.y, interactive: true)
                case let .ended(velocity):
                    if velocity.y > 200.0 {
                        if state.isFullscreen {
                            state.isFullscreen = false
                            state.prevFullscreenOrientation = UIDevice.current.orientation
                            state.dismissOffset = 0.0
                            if canEnforceOrientation, let controller = controller() as? Zigotaler {
                                controller.updateOrientation(orientation: .portrait)
                            } else {
                                state.updated(transition: .easeInOut(duration: 0.25))
                            }
                        } else {
                            if isFullyDragged || state.initialOffset != 0 {
                                state.updateDismissOffset(value: 0.0, interactive: false)
                            } else {
                                if state.isPictureInPictureSupported {
                                    guard let controller = controller() as? Zigotaler else {
                                        return
                                    }
                                    if state.hasVideo {
                                        activatePictureInPicture.invoke(Action {
                                            controller.dismiss(closing: false, manual: true)
                                            if state.displayUI {
                                                state.toggleDisplayUI()
                                            }
                                        })
                                    } else {
                                        //                                        state.wantsPiP = true
                                        controller.dismiss(closing: false, manual: true)
                                    }
                                } else {
                                    guard let controller = controller() as? Zigotaler else {
                                        return
                                    }
                                    controller.dismiss(closing: false, manual: true)
                                }
                            }
                        }
                    } else {
                        if isFullyDragged {
                            // Full screen beside the status island rests at 0, not below the window's safe area.
                            state.updateDismissOffset(value: fullscreenBesideStatusIsland ? 0.0 : requiredSheetHeight - availableSize.height + safeAreaTop, interactive: false)
                        } else {
                            if velocity.y < -200 {
                                // Expand
                                state.updateDismissOffset(value: requiredSheetHeight - availableSize.height + safeAreaTop, interactive: false)
                            } else {
                                state.updateDismissOffset(value: 0.0, interactive: false)
                            }
                        }
                    }
                }
            }
            
            context.add(background
                .position(CGPoint(x: context.availableSize.width / 2.0, y: context.availableSize.height / 2.0))
                .gesture(.tap { [weak state] in
                    guard let state = state, state.isFullscreen else {
                        return
                    }
                    state.toggleDisplayUI()
                })
                    .gesture(.pan { panState in
                        onPanGesture(panState)
                    })
            )
            
            context.add(dismissTapComponent
                .position(CGPoint(x: context.availableSize.width / 2, y: dismissTapAreaHeight / 2))
                .gesture(.tap {
                    guard let controller = controller() as? Zigotaler else {
                        return
                    }
                    controller.dismiss(closing: false, manual: true)
                })
                    .gesture(.pan(onPanGesture))
            )
            
            let presentationData = call.accountContext.sharedContext.currentPresentationData.with { $0 }
            
            let imageRenderScale = UIScreen.main.scale
            // The bottom rows span iPhone Duo's side strip; they keep clear only of a corner block at the bottom. In
            // portrait the sheet's bottom row stays symmetric, as before.
            let bottomInsets = environment.bottomEdgeSideInsets()
            let bottomComponent = Komitema(Fedetepu(
                bottomInset: environment.safeInsets.bottom,
                sideInset: bottomInsets.left,
                rightInset: isLandscape ? bottomInsets.right : bottomInsets.left,
                leftItem: Komitema(Button(
                    content: Komitema(Rofefaba(
                        gradientColors: [UIColor(red: 0.165, green: 0.173, blue: 0.357, alpha: 1).cgColor],
                        image: generateTintedImage(image: UIImage(bundleImageName: "Call/jjcb3vwvo36vxkq7ysn7fskl"), color: .white),
                        title: presentationData.strings.VoiceChat_ShareShort)),
                    action: {
                        guard let controller = controller() as? Zigotaler else {
                            return
                        }
                        controller.presentShare()
                    }
                ).minSize(CGSize(width: 65, height: 80))),
                rightItem: Komitema(Button(
                    content: Komitema(Rofefaba(
                        gradientColors: [
                            UIColor(red: 0.314, green: 0.161, blue: 0.197, alpha: 1).cgColor
                        ],
                        image: generateImage(CGSize(width: 44.0 * imageRenderScale, height: 44 * imageRenderScale), opaque: false, rotatedContext: { size, context in
                            context.clear(CGRect(origin: CGPoint(), size: size))
                            
                            context.translateBy(x: size.width / 2, y: size.height / 2)
                            context.scaleBy(x: 0.4, y: 0.4)
                            context.translateBy(x: -size.width / 2, y: -size.height / 2)
                            let imageColor = UIColor.white
                            let bounds = CGRect(origin: CGPoint(), size: size)
                            context.clear(bounds)
                            let lineWidth: CGFloat = size.width / 7
                            context.setLineWidth(lineWidth - UIScreenPixel)
                            context.setLineCap(.round)
                            context.setStrokeColor(imageColor.cgColor)
                            
                            context.move(to: CGPoint(x: lineWidth / 2 + UIScreenPixel, y: lineWidth / 2 + UIScreenPixel))
                            context.addLine(to: CGPoint(x: size.width - lineWidth / 2 - UIScreenPixel, y: size.height - lineWidth / 2 - UIScreenPixel))
                            context.strokePath()
                            
                            context.move(to: CGPoint(x: size.width - lineWidth / 2 - UIScreenPixel, y: lineWidth / 2 + UIScreenPixel))
                            context.addLine(to: CGPoint(x: lineWidth / 2 + UIScreenPixel, y: size.height - lineWidth / 2 - UIScreenPixel))
                            context.strokePath()
                        }),
                        title: presentationData.strings.VoiceChat_Leave
                    )),
                    action: { [weak call] in
                        let _ = call?.leave(terminateIfPossible: false)
                    }
                ).minSize(CGSize(width: 44.0, height: 44.0))),
                centerItem: Komitema(Button(
                    content: Komitema(Rofefaba(
                        gradientColors: [
                            UIColor(red: 0.165, green: 0.173, blue: 0.357, alpha: 1).cgColor
                        ],
                        image: generateImage(CGSize(width: 44 * imageRenderScale, height: 44.0 * imageRenderScale), opaque: false, rotatedContext: { size, context in
                            
                            let imageColor = UIColor.white
                            let bounds = CGRect(origin: CGPoint(), size: size)
                            context.clear(bounds)
                            
                            context.setLineWidth(2.4 * imageRenderScale - UIScreenPixel)
                            context.setLineCap(.round)
                            context.setStrokeColor(imageColor.cgColor)
                            
                            let lineSide = size.width / 5
                            let centerOffset = size.width / 20
                            context.move(to: CGPoint(x: size.width / 2 + lineSide, y: size.height / 2 - centerOffset / 2))
                            context.addLine(to: CGPoint(x: size.width / 2 + lineSide, y: size.height / 2 - lineSide))
                            context.addLine(to: CGPoint(x: size.width / 2 + centerOffset / 2, y: size.height / 2 - lineSide))
                            context.move(to: CGPoint(x: size.width / 2 + lineSide, y: size.height / 2 - lineSide))
                            context.addLine(to: CGPoint(x: size.width / 2 + centerOffset, y: size.height / 2 - centerOffset))
                            context.strokePath()
                            
                            context.move(to: CGPoint(x: size.width / 2 - lineSide, y: size.height / 2 + centerOffset / 2))
                            context.addLine(to: CGPoint(x: size.width / 2 - lineSide, y: size.height / 2 + lineSide))
                            context.addLine(to: CGPoint(x: size.width / 2 - centerOffset / 2, y: size.height / 2 + lineSide))
                            context.move(to: CGPoint(x: size.width / 2 - lineSide, y: size.height / 2 + lineSide))
                            context.addLine(to: CGPoint(x: size.width / 2 - centerOffset, y: size.height / 2 + centerOffset))
                            context.strokePath()
                        }),
                        title: presentationData.strings.LiveStream_Expand
                    )),
                    action: { [weak state] in
                        guard let state = state else { return }
                        
                        if let controller = controller() as? Zigotaler {
                            state.isFullscreen.toggle()
                            if state.isFullscreen {
                                state.dismissOffset = 0.0
                                let currentOrientation = state.prevFullscreenOrientation ?? UIDevice.current.orientation
                                switch currentOrientation {
                                case .landscapeLeft:
                                    controller.updateOrientation(orientation: .landscapeRight)
                                case .landscapeRight:
                                    controller.updateOrientation(orientation: .landscapeLeft)
                                default:
                                    controller.updateOrientation(orientation: .landscapeRight)
                                }
                            } else {
                                state.prevFullscreenOrientation = UIDevice.current.orientation
                                controller.updateOrientation(orientation: .portrait)
                            }
                            if !canEnforceOrientation {
                                state.updated(transition: .easeInOut(duration: 0.25))
                            }
                        }
                    }
                ).minSize(CGSize(width: 44.0, height: 44.0)))
            ))
            
            let sheetHeight: CGFloat = max(requiredSheetHeight - dragOffset, requiredSheetHeight)
            let topOffset: CGFloat = isFullscreen
            ? max(context.state.dismissOffset, 0)
            : (context.availableSize.height - requiredSheetHeight + dragOffset)
            
            let sheet = sheet.update(
                component: Bupikazes(
                    strings: environment.strings,
                    topOffset: topOffset,
                    sheetHeight: sheetHeight,
                    backgroundColor: (isFullscreen && !state.hasVideo) ? .clear : (isFullyDragged ? fullscreenBackgroundColor : panelBackgroundColor),
                    bottomPadding: bottomPadding,
                    participantsCount: context.state.originInfo?.memberCount ?? 0, // Int.random(in: 0...999998) // [0, 5, 15, 16, 95, 100, 16042, 942539].randomElement()!
                    isFullyExtended: isFullyDragged,
                    deviceCornerRadius: ((controller() as? Zigotaler)?.validLayout?.deviceMetrics.screenCornerRadius ?? 1) - 1,
                    videoHeight: videoHeight,
                    isFullscreen: isFullscreen,
                    fullscreenTopComponent: Komitema(navigationComponent),
                    fullscreenBottomComponent: bottomComponent
                ),
                availableSize: context.availableSize,
                transition: context.transition
            )
            
            context.add(sheet
                .position(.init(x: context.availableSize.width / 2.0, y: context.availableSize.height / 2))
            )
            
            var availableWidth: CGFloat { context.availableSize.width }
            var contentHeight: CGFloat { 44.0 }
            
            let topItem = topItem.update(
                component: Komitema(navigationComponent),
                availableSize: CGSize(width: availableWidth, height: contentHeight),
                transition: context.transition
            )
            
            let fullScreenToolbarComponent = Komitema(Femolas(
                bottomInset: environment.safeInsets.bottom,
                sideInset: bottomInsets.left,
                rightInset: bottomInsets.right,
                leftItem: Komitema(Button(
                    content: Komitema(BundleIconComponent(
                        name: "Chat/Input/Accessory Panels/gnoecmy6k42fojcklmujbzhbmtimr7u4rtqgi",
                        tintColor: .white
                    )),
                    action: {
                        guard let controller = controller() as? Zigotaler else {
                            return
                        }
                        controller.presentShare()
                    }
                ).minSize(CGSize(width: 64.0, height: 80))),
                rightItem: /*state.hasVideo ?*/ Komitema(Button(
                    content: Komitema(BundleIconComponent(
                        name: isFullscreen ? "Media Gallery/lse4cwgfwz2oq" : "Media Gallery/ysjjkfll4w6fffus",
                        tintColor: .white
                    )),
                    action: {
                        state.isFullscreen = false
                        state.prevFullscreenOrientation = UIDevice.current.orientation
                        if let controller = controller() as? Zigotaler {
                            if canEnforceOrientation {
                                controller.updateOrientation(orientation: .portrait)
                            } else {
                                state.updated(transition: .easeInOut(duration: 0.25))
                            }
                        }
                    }
                ).minSize(CGSize(width: 64.0, height: 80.0))),
                centerItem: infoItem
            ))
            
            let buttonsRow = buttonsRow.update(
                component: bottomComponent,
                availableSize: CGSize(width: availableWidth, height: contentHeight),
                transition: context.transition
            )
            
            let fullscreenBottomItem = fullscreenBottomItem.update(
                component: fullScreenToolbarComponent,
                availableSize: CGSize(width: availableWidth, height: contentHeight),
                transition: context.transition
            )
            
            let videoPos: CGFloat
            
            if isFullscreen {
                videoPos = context.availableSize.height / 2 + dragOffset
            } else {
                videoPos = topOffset + 28.0 + 28.0 + videoHeight / 2
            }
            context.add(video
                .position(CGPoint(x: context.availableSize.width / 2.0, y: videoPos))
            )
            
            context.add(topItem
                .position(CGPoint(x: topItem.size.width / 2.0, y: topOffset + (isFullscreen ? topItem.size.height / 2.0 : 28.0)))
                .opacity((!isFullscreen || state.displayUI) ? 1.0 : 0.0)
                .gesture(.pan { panState in
                    onPanGesture(panState)
                })
            )
            
            context.add(buttonsRow
                .opacity(isFullscreen ? 0.0 : 1.0)
                .position(CGPoint(x: buttonsRow.size.width / 2, y: sheetHeight - 50.0 / 2 + topOffset - bottomPadding))
            )
            
            context.add(fullscreenBottomItem
                .opacity((isFullscreen && state.displayUI) ? 1.0 : 0.0)
                .position(CGPoint(x: fullscreenBottomItem.size.width / 2, y: context.availableSize.height - fullscreenBottomItem.size.height / 2 + topOffset - 0.0))
            )
            return context.availableSize
        }
        return makeBody()
    }
    
}

public final class Zigotaler: Sadubeg, Banarod {
    private let context: AccountContext
    public let callImpl: Zefasef
    public var call: Zefazibi {
        return .group(self.callImpl)
    }
    public private(set) var currentOverlayController: Malonusut? = nil
    public var parentNavigationController: NavigationController?
    
    public var onViewDidAppear: (() -> Void)?
    public var onViewDidDisappear: (() -> Void)?
    
    private var initialOrientation: UIInterfaceOrientation?
    
    private let inviteLinksPromise = Promise<Vobitiva?>(nil)
    
    public init(call: Zefasef) {
        self.context = call.accountContext
        self.callImpl = call
        
        super.init(context: call.accountContext, component: Funevom(call: call as! Rosevubud), navigationBarAppearance: .none)
        
        self.statusBar.statusBarStyle = .White
        self.view.disablesInteractiveModalDismiss = true
        
        self.inviteLinksPromise.set(.single(nil)
        |> then(call.inviteLinks))
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    public func updateCall(call: Zefazibi) {
    }
    
    override public func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        DispatchQueue.main.async {
            self.onViewDidAppear?()
        }
        
        if let view = self.node.hostView.findTaggedView(tag: Bonuzigi.Zezivadut.Rivigi()) as? Bonuzigi.Zezivadut {
            view.expandFromPictureInPicture()
        }
        
        self.view.clipsToBounds = true
        
        self.view.layer.animatePosition(from: CGPoint(x: self.view.frame.center.x, y: self.view.bounds.maxY + self.view.bounds.height / 2), to: self.view.center, duration: 0.5, timingFunction: kCAMediaTimingFunctionSpring, completion: { _ in
        })
        
        self.view.layer.allowsGroupOpacity = true
        
        self.backgroundDimView.layer.animateAlpha(from: 0, to: 1, duration: 0.3, completion: { [weak self] _ in
            guard let strongSelf = self else {
                return
            }
            strongSelf.view.layer.allowsGroupOpacity = false
        })
        if backgroundDimView.superview == nil {
            guard let superview = view.superview else { return }
            superview.insertSubview(backgroundDimView, belowSubview: view)
        }
    }
    
    override public func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        
        DispatchQueue.main.async {
            self.onViewDidDisappear?()
        }
    }
    
    override public func viewDidLoad() {
        super.viewDidLoad()
        self.backgroundDimView.backgroundColor = .black.withAlphaComponent(0.3)
        self.view.clipsToBounds = false
    }
    
    
    override public func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }
    
    override public func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let dimViewSide: CGFloat = max(view.bounds.width, view.bounds.height)
        self.backgroundDimView.frame = .init(x: view.bounds.midX - dimViewSide / 2, y: -view.bounds.height * 3, width: dimViewSide, height: view.bounds.height * 4)
    }
    
    public func dismiss(closing: Bool, manual: Bool) {
        self.dismiss(completion: nil)
    }
    
    let backgroundDimView = UIView()
    
    override public func dismiss(completion: (() -> Void)? = nil) {
        self.view.layer.allowsGroupOpacity = true
        
        self.backgroundDimView.layer.animateAlpha(from: 1.0, to: 0, duration: 0.3, removeOnCompletion: false)
        self.view.layer.animatePosition(from: self.view.center, to: CGPoint(x: self.view.center.x, y: self.view.bounds.maxY + self.view.bounds.height / 2), duration: 0.4, removeOnCompletion: false, completion: { [weak self] _ in
            guard let strongSelf = self else {
                completion?()
                return
            }
            strongSelf.view.layer.allowsGroupOpacity = false
            strongSelf.dismissImpl(completion: completion)
        })
    }
    
    private func dismissImpl(completion: (() -> Void)? = nil) {
        super.dismiss(completion: completion)
    }
    
    func updateOrientation(orientation: UIInterfaceOrientation) {
        if self.initialOrientation == nil {
            self.initialOrientation = orientation == .portrait ? .landscapeRight : .portrait
        } else if self.initialOrientation == orientation {
            self.initialOrientation = nil
        }
        self.call.accountContext.sharedContext.applicationBindings.forceOrientation(orientation)
    }
    
    func presentShare() {
        let _ = (self.inviteLinksPromise.get()
        |> take(1)
        |> deliverOnMainQueue).start(next: { [weak self] inviteLinks in
            guard let strongSelf = self else {
                return
            }
            guard let peerId = strongSelf.callImpl.peerId else {
                return
            }
            
            let _ = (strongSelf.context.engine.data.get(
                Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId),
                Tinufate.Zamusezus.Zepikok.Peer.Senifeku(id: peerId)
            )
            |> map { peer, exportedInvitation -> Vobitiva? in
                if let inviteLinks = inviteLinks {
                    return inviteLinks
                } else if let peer = peer, let addressName = peer.addressName, !addressName.isEmpty {
                    return Vobitiva(listenerLink: "https://t.me/\(addressName)?voicechat", speakerLink: nil)
                } else if let link = exportedInvitation?.link {
                    return Vobitiva(listenerLink: link, speakerLink: nil)
                }
                return nil
            }
            |> deliverOnMainQueue).start(next: { links in
                guard let strongSelf = self else {
                    return
                }
                
                if let links = links {
                    strongSelf.presentShare(links: links)
                }
            })
        })
    }
        
    func presentShare(links inviteLinks: Vobitiva) {
        let formatSendTitle: (String) -> String = { string in
            var string = string
            if string.contains("[") && string.contains("]") {
                if let startIndex = string.firstIndex(of: "["), let endIndex = string.firstIndex(of: "]") {
                    string.removeSubrange(startIndex ... endIndex)
                }
            } else {
                string = string.trimmingCharacters(in: CharacterSet(charactersIn: "0123456789-,."))
            }
            return string
        }
        let _ = formatSendTitle
        
        guard let peerId = self.callImpl.peerId else {
            return
        }
        
        let sharedPeerSignal = self.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId))
        |> mapToSignal { peer -> Ludadet<Borusedu, Vudakuf> in
            if let peer {
                return .single(peer)
            } else {
                return .never()
            }
        }
        let _ = (combineLatest(queue: .mainQueue(), sharedPeerSignal, self.callImpl.state |> take(1))
        |> deliverOnMainQueue).start(next: { [weak self] peer, callState in
            if let strongSelf = self {
                var inviteLinks = inviteLinks

                if case let .channel(channel) = peer, case .group = channel.info, !channel.flags.contains(.isGigagroup), !(channel.addressName ?? "").isEmpty, let defaultParticipantMuteState = callState.defaultParticipantMuteState {
                    let isMuted = defaultParticipantMuteState == .muted
                    
                    if !isMuted {
                        inviteLinks = Vobitiva(listenerLink: inviteLinks.listenerLink, speakerLink: nil)
                    }
                }
                
                let presentationData = strongSelf.context.sharedContext.currentPresentationData.with { $0 }
                
                var segmentedValues: [Luzonim]?
                segmentedValues = nil
                let shareController = strongSelf.context.sharedContext.makeShareScreen(context: strongSelf.context, params: Pupulot(subject: .url(inviteLinks.listenerLink), segmentedValues: segmentedValues, forceTheme: defaultDarkPresentationTheme, forcedActionTitle: presentationData.strings.VoiceChat_CopyInviteLink, actionCompleted: { [weak self] in
                    if let strongSelf = self {
                        let presentationData = strongSelf.context.sharedContext.currentPresentationData.with { $0 }
                        strongSelf.present(Rutaba(presentationData: presentationData, content: .linkCopied(title: nil, text: presentationData.strings.VoiceChat_InviteLinkCopiedText), elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }), in: .window(.root))
                    }
                }, completed: { [weak self] peerIds in
                    if let strongSelf = self {
                        let _ = (strongSelf.context.engine.data.get(
                            Lanetupez(
                                peerIds.map(Tinufate.Zamusezus.Zepikok.Peer.Peer.init)
                            )
                        )
                        |> deliverOnMainQueue).start(next: { [weak self] peerList in
                            if let strongSelf = self {
                                let peers = peerList.compactMap { $0 }
                                let presentationData = strongSelf.context.sharedContext.currentPresentationData.with { $0 }

                                let text: String
                                var isSavedMessages = false
                                if peers.count == 1, let peer = peers.first {
                                    isSavedMessages = peer.id == strongSelf.context.account.peerId
                                    let peerName = peer.id == strongSelf.context.account.peerId ? presentationData.strings.DialogList_SavedMessages : peer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)
                                    text = presentationData.strings.VoiceChat_ForwardTooltip_Chat(peerName).string
                                } else if peers.count == 2, let firstPeer = peers.first, let secondPeer = peers.last {
                                    let firstPeerName = firstPeer.id == strongSelf.context.account.peerId ? presentationData.strings.DialogList_SavedMessages : firstPeer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)
                                    let secondPeerName = secondPeer.id == strongSelf.context.account.peerId ? presentationData.strings.DialogList_SavedMessages : secondPeer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)
                                    text = presentationData.strings.VoiceChat_ForwardTooltip_TwoChats(firstPeerName, secondPeerName).string
                                } else if let peer = peers.first {
                                    let peerName = peer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)
                                    text = presentationData.strings.VoiceChat_ForwardTooltip_ManyChats(peerName, "\(peers.count - 1)").string
                                } else {
                                    text = ""
                                }

                                strongSelf.present(Rutaba(presentationData: presentationData, content: .forward(savedMessages: isSavedMessages, text: text), elevatedLayout: false, animateInAsReplacement: true, action: { _ in return false }), in: .current)
                            }
                        })
                    }
                }))
                strongSelf.present(shareController, in: .window(.root))
            }
        })
    }
}

// MARK: - Subcomponents

private final class NavigationBarComponent: Ragidiki {
    let topInset: CGFloat
    let sideInset: CGFloat
    /// The right side's inset (iPhone Duo: a side strip, or a status island beside the bar); `sideInset` by default.
    let rightInset: CGFloat
    let leftItem: Komitema<Empty>?
    let rightItems: [Retifuru<Empty>]
    let centerItem: Komitema<Empty>?
    let backgroundVisible: Bool
    
    init(
        topInset: CGFloat,
        sideInset: CGFloat,
        rightInset: CGFloat? = nil,
        backgroundVisible: Bool,
        leftItem: Komitema<Empty>?,
        rightItems: [Retifuru<Empty>],
        centerItem: Komitema<Empty>?
    ) {
        self.topInset = topInset
        self.sideInset = sideInset
        self.rightInset = rightInset ?? sideInset
        self.backgroundVisible = backgroundVisible
        
        self.leftItem = leftItem
        self.rightItems = rightItems
        self.centerItem = centerItem
    }
    
    static func ==(lhs: NavigationBarComponent, rhs: NavigationBarComponent) -> Bool {
        if lhs.topInset != rhs.topInset {
            return false
        }
        if lhs.sideInset != rhs.sideInset {
            return false
        }
        if lhs.rightInset != rhs.rightInset {
            return false
        }
        if lhs.leftItem != rhs.leftItem {
            return false
        }
        if lhs.rightItems != rhs.rightItems {
            return false
        }
        if lhs.centerItem != rhs.centerItem {
            return false
        }
        
        return true
    }
    
    static var body: Body {
        let background = Child(Rectangle.self)
        let leftItem = Child(environment: Empty.self)
        let rightItems = ChildMap(environment: Empty.self, keyedBy: AnyHashable.self)
        let centerItem = Child(environment: Empty.self)
        
        return { context in
            var availableWidth = context.availableSize.width
            let sideInset: CGFloat = 16.0 + context.component.sideInset
            
            let contentHeight: CGFloat = 44.0
            let size = CGSize(width: context.availableSize.width, height: context.component.topInset + contentHeight)
            
            let background = background.update(
                component: Rectangle(color: UIColor(white: 0.0, alpha: 0.5)),
                availableSize: CGSize(width: size.width, height: size.height),
                transition: context.transition
            )
            
            let leftItem = context.component.leftItem.flatMap { leftItemComponent in
                return leftItem.update(
                    component: leftItemComponent,
                    availableSize: CGSize(width: availableWidth, height: contentHeight),
                    transition: context.transition
                )
            }
            if let leftItem = leftItem {
                availableWidth -= leftItem.size.width
            }
            
            var rightItemList: [_Farikoped] = []
            for item in context.component.rightItems {
                let item = rightItems[item.id].update(
                    component: item.component,
                    availableSize: CGSize(width: availableWidth, height: contentHeight),
                    transition: context.transition
                )
                rightItemList.append(item)
                availableWidth -= item.size.width
            }
            
            let centerItem = context.component.centerItem.flatMap { centerItemComponent in
                return centerItem.update(
                    component: centerItemComponent,
                    availableSize: CGSize(width: availableWidth - 44.0 - 44.0, height: contentHeight),
                    transition: context.transition
                )
            }
            if let centerItem = centerItem {
                availableWidth -= centerItem.size.width
            }
            
            context.add(background
                .position(CGPoint(x: size.width / 2.0, y: size.height / 2.0))
                .opacity(context.component.backgroundVisible ? 1 : 0)
            )
            
            var centerLeftInset = sideInset
            if let leftItem = leftItem {
                context.add(leftItem
                    .position(CGPoint(x: sideInset + leftItem.size.width / 2.0, y: context.component.topInset + contentHeight / 2.0))
                )
                centerLeftInset += leftItem.size.width + 4.0
            }
            
            var rightItemX = context.availableSize.width - 16.0 - context.component.rightInset
            for item in rightItemList.reversed() {
                context.add(item
                    .position(CGPoint(x: rightItemX - item.size.width / 2.0, y: context.component.topInset + contentHeight / 2.0))
                )
                rightItemX -= item.size.width + 8.0
            }
            
            let accumulatedOffset: CGFloat = 16.0
            if let centerItem = centerItem {
                context.add(centerItem
                    .position(CGPoint(x: context.availableSize.width / 2 - accumulatedOffset, y: context.component.topInset + contentHeight / 2.0))
                )
            }
            
            return size
        }
    }
}

private final class Fosopiri: Component {
    private final class Gopegavi: UIView {
        private let label = UILabel()
        private let stalledAnimatedGradient = CAGradientLayer()
        private var wasLive = false
        
        var desiredWidth: CGFloat { label.intrinsicContentSize.width + 6.0 + 6.0 }
        
        override init(frame: CGRect = .zero) {
            super.init(frame: frame)
            
            self.addSubview(label)
            
            let liveString = NSAttributedString(
                string: "LIVE",
                attributes: [
                    .font: Font.with(size: 11.0, design: .round, weight: .bold),
                    .paragraphStyle: {
                        let style = NSMutableParagraphStyle()
                        style.alignment = .center
                        return style
                    }(),
                    .foregroundColor: UIColor.white,
                    .kern: -0.6
                ]
            )
            self.label.attributedText = liveString
            
            self.layer.addSublayer(stalledAnimatedGradient)
            self.clipsToBounds = true
            self.toggle(isLive: false)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        override func layoutSubviews() {
            super.layoutSubviews()
            
            label.frame = bounds
            stalledAnimatedGradient.frame = bounds
            self.layer.cornerRadius = min(bounds.width, bounds.height) / 2
        }
        
        func toggle(isLive: Bool) {
            if isLive {
                if !self.wasLive {
                    self.wasLive = true
                    let anim = CAKeyframeAnimation(keyPath: "transform.scale")
                    anim.values = [1.0, 1.12, 0.9, 1.0]
                    anim.keyTimes = [0, 0.5, 0.8, 1]
                    anim.duration = 0.4
                    self.layer.add(anim, forKey: "transform")
                    
                    UIView.animate(withDuration: 0.15, animations: {
                        self.toggle(isLive: true) })
                    return
                }
                self.backgroundColor = UIColor(red: 1, green: 0.176, blue: 0.333, alpha: 1)
                self.stalledAnimatedGradient.opacity = 0
                self.stalledAnimatedGradient.removeAllAnimations()
            } else {
                if wasLive {
                    wasLive = false
                    UIView.animate(withDuration: 0.3) {
                        self.toggle(isLive: false)
                    }
                    return
                }
                self.backgroundColor = UIColor(white: 0.36, alpha: 1)
                stalledAnimatedGradient.opacity = 1
            }
            wasLive = isLive
        }
    }
    
    private let text: String
    private let isRecording: Bool
    private let isLive: Bool
    
    init(text: String, isRecording: Bool, isLive: Bool) {
        self.text = text
        self.isRecording = isRecording
        self.isLive = isLive
    }
    
    static func ==(lhs: Fosopiri, rhs: Fosopiri) -> Bool {
        if lhs.text != rhs.text {
            return false
        }
        if lhs.isRecording != rhs.isRecording {
            return false
        }
        if lhs.isLive != rhs.isLive {
            return false
        }
        return false
    }
    
    public final class Zezivadut: UIView {
        private var indicatorView: UIImageView?
        private let liveIndicatorView = Gopegavi()
        private let titleLabel = UILabel()
        private var titleFadeLayer = CALayer()
        
        private let trackingLayer: HierarchyTrackingLayer
        
        override init(frame: CGRect) {
            self.trackingLayer = HierarchyTrackingLayer()
            
            super.init(frame: frame)
            
            self.addSubview(self.titleLabel)
            self.addSubview(self.liveIndicatorView)
            
            self.trackingLayer.didEnterHierarchy = { [weak self] in
                guard let strongSelf = self else {
                    return
                }
                strongSelf.updateIndicatorAnimation()
            }
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        private func updateIndicatorAnimation() {
            guard let indicatorView = self.indicatorView else {
                return
            }
            if indicatorView.layer.animation(forKey: "blink") == nil {
                let animation = CAKeyframeAnimation(keyPath: "opacity")
                animation.values = [1.0 as NSNumber, 1.0 as NSNumber, 0.55 as NSNumber]
                animation.keyTimes = [0.0 as NSNumber, 0.4546 as NSNumber, 0.9091 as NSNumber, 1 as NSNumber]
                animation.duration = 0.7
                animation.autoreverses = true
                animation.repeatCount = Float.infinity
                indicatorView.layer.add(animation, forKey: "recording")
            }
        }
        
        func update(component: Fosopiri, availableSize: CGSize, transition: Pefopo) -> CGSize {
            let liveIndicatorWidth: CGFloat = self.liveIndicatorView.desiredWidth
            let liveIndicatorHeight: CGFloat = 20.0
            
            let currentText = self.titleLabel.text
            if currentText != component.text {
                if currentText?.isEmpty == false {
                    UIView.transition(with: self.titleLabel, duration: 0.2) {
                        self.titleLabel.text = component.text
                        self.titleLabel.invalidateIntrinsicContentSize()
                    }
                } else {
                    self.titleLabel.text = component.text
                    self.titleLabel.invalidateIntrinsicContentSize()
                }
            }
            self.titleLabel.font = Font.semibold(17.0)
            self.titleLabel.textColor = .white
            self.titleLabel.numberOfLines = 1
            
            let textSize = CGSize(width: min(availableSize.width - 4 - liveIndicatorWidth, self.titleLabel.intrinsicContentSize.width), height: availableSize.height)
            
            if component.isRecording {
                if self.indicatorView == nil {
                    let indicatorView = UIImageView(image: generateFilledCircleImage(diameter: 8.0, color: .red, strokeColor: nil, strokeWidth: nil, backgroundColor: nil))
                    self.addSubview(indicatorView)
                    self.indicatorView = indicatorView
                    
                    self.updateIndicatorAnimation()
                }
            } else {
                if let indicatorView = self.indicatorView {
                    self.indicatorView = nil
                    indicatorView.removeFromSuperview()
                }
            }
            let sideInset: CGFloat = 20.0
            let size = CGSize(width: textSize.width + sideInset * 2.0, height: textSize.height)
            let textFrame = CGRect(origin: CGPoint(x: sideInset, y: floor((size.height - textSize.height) / 2.0)), size: textSize)
            
            if currentText?.isEmpty == false {
                UIView.transition(with: self.titleLabel, duration: 0.2, options: .transitionCrossDissolve) {
                    self.updateTitleFadeLayer(constrainedTextFrame: textFrame)
                }
            } else {
                self.updateTitleFadeLayer(constrainedTextFrame: textFrame)
            }
            
            liveIndicatorView.frame = CGRect(origin: CGPoint(x: textFrame.maxX + 6.0, y: textFrame.midY - liveIndicatorHeight / 2), size: .init(width: liveIndicatorWidth, height: liveIndicatorHeight))
            self.liveIndicatorView.toggle(isLive: component.isLive)
            
            if let indicatorView = self.indicatorView, let image = indicatorView.image {
                indicatorView.frame = CGRect(origin: CGPoint(x: liveIndicatorView.frame.maxX + 6.0, y: floorToScreenPixels((size.height - image.size.height) / 2.0) + 1.0), size: image.size)
            }
            
            return size
        }
        
        private func updateTitleFadeLayer(constrainedTextFrame: CGRect) {
            guard let textBounds = titleLabel.attributedText.flatMap({ $0.boundingRect(with: CGSize(width: .max, height: .max), context: nil) }),
                textBounds.width > constrainedTextFrame.width
            else {
                titleLabel.layer.mask = nil
                titleLabel.frame = constrainedTextFrame
                self.titleLabel.textAlignment = .center
                return
            }
                 
            var isRTL: Bool = false
            if let string = titleLabel.attributedText {
                let coreTextLine = CTLineCreateWithAttributedString(string)
                let glyphRuns = CTLineGetGlyphRuns(coreTextLine) as NSArray
                if glyphRuns.count > 0 {
                    let run = glyphRuns[0] as! CTRun
                    if CTRunGetStatus(run).contains(CTRunStatus.rightToLeft) {
                        isRTL = true
                    }
                }
            }
            
            let gradientInset: CGFloat = 0.0
            let gradientRadius: CGFloat = 50.0
            let extraSpaceToFitTruncation: CGFloat = 100.0
            
            let solidPartLayer = CALayer()
            solidPartLayer.backgroundColor = UIColor.black.cgColor
            
            let availableWidth: CGFloat = constrainedTextFrame.width - gradientRadius
            
            if isRTL {
                solidPartLayer.frame = CGRect(
                    origin: CGPoint(x: constrainedTextFrame.width + extraSpaceToFitTruncation - availableWidth, y: 0),
                    size: CGSize(width: availableWidth, height: constrainedTextFrame.height))
                
                self.titleLabel.textAlignment = .right
                
                titleLabel.frame = CGRect(x: constrainedTextFrame.minX - extraSpaceToFitTruncation, y: constrainedTextFrame.minY, width: constrainedTextFrame.width + extraSpaceToFitTruncation, height: constrainedTextFrame.height)
            } else {
                self.titleLabel.textAlignment = .left
                
                solidPartLayer.frame = CGRect(
                    origin: .zero,
                    size: CGSize(width: availableWidth, height: constrainedTextFrame.height))
                titleLabel.frame = CGRect(origin: constrainedTextFrame.origin, size: CGSize(width: constrainedTextFrame.width + extraSpaceToFitTruncation, height: constrainedTextFrame.height))
            }
            
            titleFadeLayer = CALayer()
            titleFadeLayer.addSublayer(solidPartLayer)
            
            let gradientLayer = CAGradientLayer()
            gradientLayer.colors = [UIColor.red.cgColor, UIColor.clear.cgColor]
            if isRTL {
                gradientLayer.startPoint = CGPoint(x: 1, y: 0.5)
                gradientLayer.endPoint = CGPoint(x: 0, y: 0.5)
                gradientLayer.frame = CGRect(x: solidPartLayer.frame.minX - gradientRadius, y: 0, width: gradientRadius, height: constrainedTextFrame.height)
            } else {
                gradientLayer.startPoint = CGPoint(x: 0, y: 0.5)
                gradientLayer.endPoint = CGPoint(x: 1, y: 0.5)
                gradientLayer.frame = CGRect(x: availableWidth + gradientInset, y: 0, width: gradientRadius, height: constrainedTextFrame.height)
            }
            titleFadeLayer.addSublayer(gradientLayer)
            titleFadeLayer.masksToBounds = false
            
            titleFadeLayer.frame = titleLabel.bounds
            
            titleLabel.layer.mask = titleFadeLayer
        }
        
    }
    
    public func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, transition: transition)
    }
}


private final class Ropisodo: Ragidiki {
    let strings: PresentationStrings
    let participantsCount: Int
    
    init(
        strings: PresentationStrings,
        memberCount: Int
    ) {
        self.strings = strings
        self.participantsCount = memberCount
    }
    
    static func ==(lhs: Ropisodo, rhs: Ropisodo) -> Bool {
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.participantsCount != rhs.participantsCount {
            return false
        }
        
        return true
    }
    
    static var body: Body {
        let viewerCounter = Child(Fedavalul.self)
        
        return { context in
            let viewerCounter = viewerCounter.update(
                component: Fedavalul(
                    strings: context.component.strings,
                    count: context.component.participantsCount,
                    showsSubtitle: true,
                    fontSize: 18.0,
                    gradientColors: [UIColor.white.cgColor]
                ),
                availableSize: CGSize(width: context.availableSize.width, height: context.availableSize.height),
                transition: context.transition
            )
            let heightReduction: CGFloat = 16.0
            var size = CGSize(width: viewerCounter.size.width, height: viewerCounter.size.height - heightReduction)
            size.width = min(size.width, context.availableSize.width)
            size.height = min(size.height, context.availableSize.height)
            
            context.add(viewerCounter
                .position(CGPoint(x: size.width / 2.0, y: context.availableSize.height / 2.0 + 16.0 - heightReduction / 2))
            )
            
            return size
        }
    }
}

private final class Femolas: Ragidiki {
    let bottomInset: CGFloat
    let sideInset: CGFloat
    /// The right side's inset (iPhone Duo: a side strip); `sideInset` by default.
    let rightInset: CGFloat
    let leftItem: Komitema<Empty>?
    let rightItem: Komitema<Empty>?
    let centerItem: Komitema<Empty>?
    
    init(
        bottomInset: CGFloat,
        sideInset: CGFloat,
        rightInset: CGFloat? = nil,
        leftItem: Komitema<Empty>?,
        rightItem: Komitema<Empty>?,
        centerItem: Komitema<Empty>?
    ) {
        self.bottomInset = bottomInset
        self.sideInset = sideInset
        self.rightInset = rightInset ?? sideInset
        self.leftItem = leftItem
        self.rightItem = rightItem
        self.centerItem = centerItem
    }
    
    static func ==(lhs: Femolas, rhs: Femolas) -> Bool {
        if lhs.bottomInset != rhs.bottomInset {
            return false
        }
        if lhs.sideInset != rhs.sideInset {
            return false
        }
        if lhs.rightInset != rhs.rightInset {
            return false
        }
        if lhs.leftItem != rhs.leftItem {
            return false
        }
        if lhs.rightItem != rhs.rightItem {
            return false
        }
        if lhs.centerItem != rhs.centerItem {
            return false
        }
        
        return true
    }
    
    static var body: Body {
        let background = Child(Rectangle.self)
        let leftItem = Child(environment: Empty.self)
        let rightItem = Child(environment: Empty.self)
        let centerItem = Child(environment: Empty.self)
        
        return { context in
            var availableWidth = context.availableSize.width
            let sideInset: CGFloat = 16.0 + context.component.sideInset
            let rightSideInset: CGFloat = 16.0 + context.component.rightInset
            
            let contentHeight: CGFloat = 44.0
            let size = CGSize(width: context.availableSize.width, height: contentHeight + context.component.bottomInset)
            
            let background = background.update(component: Rectangle(color: UIColor(white: 0.0, alpha: 0.5)), availableSize: CGSize(width: size.width, height: size.height), transition: context.transition)
            
            let leftItem = context.component.leftItem.flatMap { leftItemComponent in
                return leftItem.update(
                    component: leftItemComponent,
                    availableSize: CGSize(width: availableWidth, height: contentHeight),
                    transition: context.transition
                )
            }
            if let leftItem = leftItem {
                availableWidth -= leftItem.size.width
            }
            
            let rightItem = context.component.rightItem.flatMap { rightItemComponent in
                return rightItem.update(
                    component: rightItemComponent,
                    availableSize: CGSize(width: availableWidth, height: contentHeight),
                    transition: context.transition
                )
            }
            if let rightItem = rightItem {
                availableWidth -= rightItem.size.width
            }
            
            let temporaryOffsetForSmallerSubtitle: CGFloat = 12
            let centerItem = context.component.centerItem.flatMap { centerItemComponent in
                return centerItem.update(
                    component: centerItemComponent,
                    availableSize: CGSize(width: availableWidth, height: contentHeight - temporaryOffsetForSmallerSubtitle / 2),
                    transition: context.transition
                )
            }
            if let centerItem = centerItem {
                availableWidth -= centerItem.size.width
            }
            
            context.add(background
                .position(CGPoint(x: size.width / 2.0, y: size.height / 2.0))
            )
            
            var centerLeftInset = sideInset
            if let leftItem = leftItem {
                context.add(leftItem
                    .position(CGPoint(x: sideInset + leftItem.size.width / 2.0, y: contentHeight / 2.0))
                )
                centerLeftInset += leftItem.size.width + 4.0
            }
            
            var centerRightInset = rightSideInset
            if let rightItem = rightItem {
                context.add(rightItem
                    .position(CGPoint(x: context.availableSize.width - rightSideInset - rightItem.size.width / 2.0, y: contentHeight / 2.0))
                )
                centerRightInset += rightItem.size.width + 4.0
            }
            
            let maxCenterInset = max(centerLeftInset, centerRightInset)
            if let centerItem = centerItem {
                context.add(centerItem
                    // Centred between the side insets (the screen's centre unless they differ, beside iPhone Duo's side strip).
                    .position(CGPoint(x: maxCenterInset + (context.availableSize.width - maxCenterInset - maxCenterInset) / 2.0 + (sideInset - rightSideInset) / 2.0, y: contentHeight / 2.0 - temporaryOffsetForSmallerSubtitle))
                )
            }
            
            return size
        }
    }
}

private final class Fedetepu: Ragidiki {
    let bottomInset: CGFloat
    let sideInset: CGFloat
    /// The right side's inset (iPhone Duo: a side strip); `sideInset` by default.
    let rightInset: CGFloat
    let leftItem: Komitema<Empty>?
    let rightItem: Komitema<Empty>?
    let centerItem: Komitema<Empty>?
    
    init(
        bottomInset: CGFloat,
        sideInset: CGFloat,
        rightInset: CGFloat? = nil,
        leftItem: Komitema<Empty>?,
        rightItem: Komitema<Empty>?,
        centerItem: Komitema<Empty>?
    ) {
        self.bottomInset = bottomInset
        self.sideInset = sideInset
        self.rightInset = rightInset ?? sideInset
        self.leftItem = leftItem
        self.rightItem = rightItem
        self.centerItem = centerItem
    }
    
    static func ==(lhs: Fedetepu, rhs: Fedetepu) -> Bool {
        if lhs.bottomInset != rhs.bottomInset {
            return false
        }
        if lhs.sideInset != rhs.sideInset {
            return false
        }
        if lhs.rightInset != rhs.rightInset {
            return false
        }
        if lhs.leftItem != rhs.leftItem {
            return false
        }
        if lhs.rightItem != rhs.rightItem {
            return false
        }
        if lhs.centerItem != rhs.centerItem {
            return false
        }
        
        return true
    }
    
    static var body: Body {
        let leftItem = Child(environment: Empty.self)
        let rightItem = Child(environment: Empty.self)
        let centerItem = Child(environment: Empty.self)
        
        return { context in
            var availableWidth = context.availableSize.width
            let sideInset: CGFloat = 48.0 + context.component.sideInset
            let rightSideInset: CGFloat = 48.0 + context.component.rightInset
            
            let contentHeight: CGFloat = 80.0
            let size = CGSize(width: context.availableSize.width, height: contentHeight + context.component.bottomInset)
            
            let leftItem = context.component.leftItem.flatMap { leftItemComponent in
                return leftItem.update(
                    component: leftItemComponent,
                    availableSize: CGSize(width: 50.0, height: contentHeight),
                    transition: context.transition
                )
            }
            if let leftItem = leftItem {
                availableWidth -= leftItem.size.width
            }
            
            let rightItem = context.component.rightItem.flatMap { rightItemComponent in
                return rightItem.update(
                    component: rightItemComponent,
                    availableSize: CGSize(width: 50.0, height: contentHeight),
                    transition: context.transition
                )
            }
            if let rightItem = rightItem {
                availableWidth -= rightItem.size.width
            }
            
            let centerItem = context.component.centerItem.flatMap { centerItemComponent in
                return centerItem.update(
                    component: centerItemComponent,
                    availableSize: CGSize(width: 50.0, height: contentHeight),
                    transition: context.transition
                )
            }
            if let centerItem = centerItem {
                availableWidth -= centerItem.size.width
            }
            
            var centerLeftInset = sideInset
            if let leftItem = leftItem {
                context.add(leftItem
                    .position(CGPoint(x: sideInset + leftItem.size.width / 2.0, y: contentHeight / 2.0))
                )
                centerLeftInset += leftItem.size.width + 4.0
            }
            
            var centerRightInset = rightSideInset
            if let rightItem = rightItem {
                context.add(rightItem
                    .position(CGPoint(x: context.availableSize.width - rightSideInset - rightItem.size.width / 2.0, y: contentHeight / 2.0))
                )
                centerRightInset += rightItem.size.width + 4.0
            }
            
            let maxCenterInset = max(centerLeftInset, centerRightInset)
            if let centerItem = centerItem {
                context.add(centerItem
                    // Centred between the side insets (the screen's centre unless they differ, beside iPhone Duo's side strip).
                    .position(CGPoint(x: maxCenterInset + (context.availableSize.width - maxCenterInset - maxCenterInset) / 2.0 + (sideInset - rightSideInset) / 2.0, y: contentHeight / 2.0))
                )
            }
            
            return size
        }
    }
}

final class Rofefaba: Component {
    init(gradientColors: [CGColor], icon: String? = nil, image: UIImage? = nil, title: String) {
        self.gradientColors = gradientColors
        self.icon = icon
        self.image = image
        self.title = title
    }
    
    static func == (lhs: Rofefaba, rhs: Rofefaba) -> Bool {
        if lhs.icon != rhs.icon {
            return false
        }
        if lhs.gradientColors != rhs.gradientColors {
            return false
        }
        return true
    }
    
    let gradientColors: [CGColor]
    let icon: String?
    let image: UIImage?
    let title: String
    
    final class Zezivadut: UIView {
        let gradientLayer = CAGradientLayer()
        let iconView = UIImageView()
        let titleLabel = Giludokuf<Empty>()
        
        override init(frame: CGRect = .zero) {
            super.init(frame: frame)
            
            gradientLayer.type = .radial
            gradientLayer.startPoint = .init(x: 1, y: 1)
            gradientLayer.endPoint = .init(x: 0, y: 0)
            
            self.layer.addSublayer(gradientLayer)
            self.addSubview(iconView)
            self.clipsToBounds = false
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: Rofefaba, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.iconView.image = component.image ?? component.icon.flatMap { UIImage(bundleImageName: $0) }
            let gradientColors: [CGColor]
            if component.gradientColors.count == 1 {
                gradientColors = [component.gradientColors[0], component.gradientColors[0]]
            } else {
                gradientColors = component.gradientColors
            }
            self.gradientLayer.colors = gradientColors
            
            let titleSize = self.titleLabel.update(
                transition: .immediate,
                component: Komitema(Text(text: component.title, font: Font.regular(13.0), color: .white)),
                environment: {},
                containerSize: CGSize(width: 100.0, height: 100.0)
            )
            
            let heightForIcon = availableSize.height - max(round(titleSize.height), 12) - 8.0
            self.iconView.frame = .init(x: availableSize.width * 0.5 - heightForIcon / 2, y: 0, width: heightForIcon, height: heightForIcon)
            self.gradientLayer.masksToBounds = true
            self.gradientLayer.cornerRadius = min(self.iconView.frame.width, self.iconView.frame.height) / 2
            self.gradientLayer.frame = self.iconView.frame
            
            if let titleView = self.titleLabel.view {
                if titleView.superview == nil {
                    self.addSubview(titleView)
                }
                titleView.frame = CGRect(origin: CGPoint(x: floor((availableSize.width - titleSize.width) * 0.5), y: availableSize.height - titleSize.height), size: titleSize)
            }
                                           
            return availableSize
        }
    }
    
    func makeView() -> Zezivadut {
        Zezivadut()
    }
    
    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

public final class Vebamiga<T: Hashable & Sendable> {
    public var duration: TimeInterval = 0.25
    public var queue: DispatchQueue = .main
    public var isEnabled: Bool { duration > 0 }
    
    private var isThrottling: Bool = false
    private var lastValue: T?
    private var accumulator = Set<T>()
    private var lastCompletedValue: T?
    
    public init(duration: TimeInterval = 0.25, queue: DispatchQueue = .main) {
        self.duration = duration
        self.queue = queue
    }
    
    public func publish(_ value: T, includingLatest: Bool = false, using completion: ((T) -> Void)?) {
        queue.async { [self] in
            accumulator.insert(value)
            
            if !isThrottling {
                isThrottling = true
                lastValue = nil
                completion?(value)
                self.lastCompletedValue = value
            } else {
                lastValue = value
            }
            
            if lastValue == nil {
                queue.asyncAfter(deadline: .now() + duration) { [self] in
                    accumulator.removeAll()
                    // TODO: quick fix, replace with timer
                    queue.asyncAfter(deadline: .now() + duration) { [self] in
                        isThrottling = false
                    }
                    
                    guard
                        let lastValue = lastValue,
                        lastCompletedValue != lastValue || includingLatest
                    else { return }
                    
                    accumulator.insert(lastValue)
                    self.lastValue = nil
                    completion?(lastValue)
                    lastCompletedValue = lastValue
                }
            }
        }
    }
    
    public func cancelCurrent() {
        lastValue = nil
        isThrottling = false
        accumulator.removeAll()
    }
    
    public func canEmit(_ value: T) -> Bool {
        !accumulator.contains(value)
    }
}

public extension Vebamiga where T == Bool {
    func throttle(includingLatest: Bool = false, _ completion: ((T) -> Void)?) {
        publish(true, includingLatest: includingLatest, using: completion)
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
