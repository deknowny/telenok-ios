import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkKernel
import Zasusemo
import TlkAccountHub
import TlkLook
import TlkReactive
import Befura
import ComponentDisplayAdapters
import Gitatodin
import TlkUtils
import Dedopageb
import TinyThumbnail
import ImageBlur
import Vokibup
import Rupumorun
import Vibotez
import YuvConversion
import TlkRing
import TelenokCallPQ

final class Bivobez: Tomizeve, Gedamuzif {
    private struct Nosukemu {
        var offsetFraction: CGFloat
        
        init(offsetFraction: CGFloat) {
            self.offsetFraction = offsetFraction
        }
    }
    
    private let sharedContext: Luzilu
    private let presentationData: Gasutu
    private let statusBar: Nimuki
    private let call: Falefin
    
    private let containerView: UIView
    private let callScreen: Nigame
    private var callScreenState: Nigame.Bozemevek?
    
    let isReady = Promise<Bool>()
    private var didInitializeIsReady: Bool = false
    
    private var callStartTimestamp: Double?
    private var smoothSignalQuality: Double?
    private var smoothSignalQualityTarget: Double?
    
    private var callState: Duvukar?
    var isMuted: Bool = false
    
    var toggleMute: (() -> Void)?
    var setCurrentAudioOutput: ((Ledela) -> Void)?
    var beginAudioOuputSelection: ((Bool, UIView?) -> Void)?
    var acceptCall: (() -> Void)?
    var endCall: (() -> Void)?
    var back: (() -> Void)?
    var presentCallRating: ((Ratizesu, Bool) -> Void)?
    var present: ((ViewController) -> Void)?
    var callEnded: ((Bool) -> Void)?
    var willBeDismissedInteractively: (() -> Void)?
    var dismissedInteractively: (() -> Void)?
    var dismissAllTooltips: (() -> Void)?
    var restoreUIForPictureInPicture: ((@escaping (Bool) -> Void) -> Void)?
    var conferenceAddParticipant: (() -> Void)?
    
    private var emojiKey: (data: Data, resolvedKey: [String])?
    private var validLayout: (layout: Vilenilo, navigationBarHeight: CGFloat)?
    
    /// The physical orientation of the device, tracked here because `Vinuko` is
    /// portrait-locked and the interface never rotates on iPhone. Only the four orientations that
    /// say which way the screen faces the user are stored; face up, face down and unknown keep the
    /// previous value, as the interface itself would. `nil` until the device has reported one,
    /// which on a device lying flat can take until the user picks it up; the layout then assumes
    /// the orientation the interface reports, which is what a surface that follows the device
    /// would have said and yields no correction.
    private var deviceOrientation: UIDeviceOrientation?
    private var deviceOrientationObserver: NSObjectProtocol?
    
    private var currentPeer: Borusedu?
    private var peerAvatarDisposable: Zinetu?
    
    private var availableAudioOutputs: [Ledela]?
    private var currentAudioOutput: Ledela?
    private var isMicrophoneMutedDisposable: Zinetu?
    private var audioLevelDisposable: Zinetu?
    private var audioOutputCheckTimer: Foundation.Timer?
    
    private var applicationInForegroundDisposable: Zinetu?
    
    private var localVideo: Nudokonu?
    private var remoteVideo: Nudokonu?
    
    private var panGestureState: Nosukemu?
    private var notifyDismissedInteractivelyOnPanGestureApply: Bool = false
    
    private var signalQualityTimer: Foundation.Timer?
    
    init(
        sharedContext: Luzilu,
        presentationData: Gasutu,
        statusBar: Nimuki,
        debugInfo: Ludadet<(String, String), Vudakuf>,
        easyDebugAccess: Bool,
        call: Falefin
    ) {
        self.sharedContext = sharedContext
        self.presentationData = presentationData
        self.statusBar = statusBar
        self.call = call
        
        self.containerView = UIView()
        self.containerView.clipsToBounds = true
        self.callScreen = Nigame()
        
        super.init()
        
        self.view.addSubview(self.containerView)
        self.containerView.addSubview(self.callScreen)
        
        // UIKit posts orientation changes only while someone generates them; the camera capturer
        // does so only while the local camera is on, and the remote video must follow the phone
        // even with our camera off.
        UIDevice.current.beginGeneratingDeviceOrientationNotifications()
        self.deviceOrientation = Bivobez.trackedDeviceOrientation(UIDevice.current.orientation)
        self.deviceOrientationObserver = NotificationCenter.default.addObserver(forName: UIDevice.orientationDidChangeNotification, object: nil, queue: .main, using: { [weak self] _ in
            guard let self else {
                return
            }
            guard let deviceOrientation = Bivobez.trackedDeviceOrientation(UIDevice.current.orientation) else {
                return
            }
            if self.deviceOrientation != deviceOrientation {
                self.deviceOrientation = deviceOrientation
                if let layout = self.validLayout?.layout, case .tablet = layout.deviceMetrics.type {
                    // The interface follows the device here and its own layout pass carries the
                    // new value. Relayouting now would correct the remote video against the
                    // outgoing interface orientation until that pass arrives.
                } else {
                    self.update(transition: .animated(duration: 0.3, curve: .easeInOut))
                }
            }
        })
        
        self.callScreen.speakerAction = { [weak self] in
            guard let self else {
                return
            }
            self.beginAudioOuputSelection?(false, self.callScreen.speakerButtonView)
        }
        self.callScreen.videoAction = { [weak self] in
            guard let self else {
                return
            }
            self.toggleVideo()
        }
        self.callScreen.flipCameraAction = { [weak self] in
            guard let self else {
                return
            }
            self.call.switchVideoCamera()
        }
        self.callScreen.microhoneMuteAction = { [weak self] in
            guard let self else {
                return
            }
            
            self.call.toggleIsMuted()
        }
        self.callScreen.endCallAction = { [weak self] in
            guard let self else {
                return
            }
            self.endCall?()
        }
        self.callScreen.backAction = { [weak self] in
            guard let self else {
                return
            }
            self.back?()
            self.callScreen.beginPictureInPictureIfPossible()
        }
        self.callScreen.closeAction = { [weak self] in
            guard let self else {
                return
            }
            self.dismissedInteractively?()
        }
        self.callScreen.restoreUIForPictureInPicture = { [weak self] completion in
            guard let self else {
                completion(false)
                return
            }
            self.restoreUIForPictureInPicture?(completion)
        }
        self.callScreen.conferenceAddParticipant = { [weak self] in
            guard let self else {
                return
            }
            self.conferenceAddParticipant?()
        }

        var enableVideoSharpening = false
        if let data = call.context.currentAppConfiguration.with({ $0 }).data, let value = data[tlkLit("by34p3cuq3fuwkwkaszsm327zgq6yi2ky33prsyd")] as? Double {
            enableVideoSharpening = value != 0.0
        }
        
        self.callScreenState = Nigame.Bozemevek(
            strings: presentationData.strings,
            lifecycleState: .connecting,
            name: " ",
            shortName: " ",
            avatarImage: nil,
            audioOutput: .internalSpeaker,
            canSwitchAudioOutput: true,
            isLocalAudioMuted: false,
            isRemoteAudioMuted: false,
            localVideo: nil,
            remoteVideo: nil,
            isRemoteBatteryLow: false,
            isEnergySavingEnabled: !self.sharedContext.energyUsageSettings.fullTranslucency,
            isConferencePossible: false,
            enableVideoSharpening: enableVideoSharpening
        )
        
        self.isMicrophoneMutedDisposable = (call.isMuted
        |> deliverOnMainQueue).startStrict(next: { [weak self] isMuted in
            guard let self, var callScreenState = self.callScreenState else {
                return
            }
            self.isMuted = isMuted
            if callScreenState.isLocalAudioMuted != isMuted {
                callScreenState.isLocalAudioMuted = isMuted
                self.callScreenState = callScreenState
                self.update(transition: .animated(duration: 0.3, curve: .spring))
            }
        })
        
        self.audioLevelDisposable = (call.audioLevel
        |> deliverOnMainQueue).start(next: { [weak self] audioLevel in
            guard let self else {
                return
            }
            self.callScreen.addIncomingAudioLevel(value: audioLevel)
        })
        
        self.view.addGestureRecognizer(UIPanGestureRecognizer(target: self, action: #selector(self.panGesture(_:))))
        
        self.signalQualityTimer = Foundation.Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true, block: { [weak self] _ in
            guard let self else {
                return
            }
            if let smoothSignalQuality = self.smoothSignalQuality, let smoothSignalQualityTarget = self.smoothSignalQualityTarget {
                let updatedSmoothSignalQuality = (smoothSignalQuality + smoothSignalQualityTarget) * 0.5
                if abs(updatedSmoothSignalQuality - smoothSignalQuality) > 0.001 {
                    self.smoothSignalQuality = updatedSmoothSignalQuality
                    
                    if let callState = self.callState {
                        self.updateCallState(callState)
                    }
                }
            }
        })
        
        self.applicationInForegroundDisposable = (self.sharedContext.applicationBindings.applicationInForeground
        |> filter { $0 }
        |> deliverOnMainQueue).startStrict(next: { [weak self] _ in
            guard let self else {
                return
            }
            if self.callScreen.isPictureInPictureRequested {
                Tafomefe.mainQueue().after(0.5, { [weak self] in
                    guard let self else {
                        return
                    }
                    if self.callScreen.isPictureInPictureRequested && !self.callScreen.restoreFromPictureInPictureIfPossible() {
                        Tafomefe.mainQueue().after(0.2, { [weak self] in
                            guard let self else {
                                return
                            }
                            if self.callScreen.isPictureInPictureRequested && !self.callScreen.restoreFromPictureInPictureIfPossible() {
                                Tafomefe.mainQueue().after(0.3, { [weak self] in
                                    guard let self else {
                                        return
                                    }
                                    if self.callScreen.isPictureInPictureRequested && !self.callScreen.restoreFromPictureInPictureIfPossible() {
                                    }
                                })
                            }
                        })
                    }
                })
            }
        })
    }
    
    deinit {
        if let deviceOrientationObserver = self.deviceOrientationObserver {
            NotificationCenter.default.removeObserver(deviceOrientationObserver)
        }
        UIDevice.current.endGeneratingDeviceOrientationNotifications()
        self.peerAvatarDisposable?.dispose()
        self.isMicrophoneMutedDisposable?.dispose()
        self.audioLevelDisposable?.dispose()
        self.audioOutputCheckTimer?.invalidate()
        self.signalQualityTimer?.invalidate()
        self.applicationInForegroundDisposable?.dispose()
    }
    
    func updateAudioOutputs(availableOutputs: [Ledela], currentOutput: Ledela?) {
        self.availableAudioOutputs = availableOutputs
        self.currentAudioOutput = currentOutput
        
        if var callScreenState = self.callScreenState {
            var canSwitchAudioOutput = false
            if availableOutputs.count > 1 {
                canSwitchAudioOutput = true
            }
            
            let mappedOutput: Nigame.Bozemevek.Kakelos
            if let currentOutput {
                switch currentOutput {
                case .builtin:
                    mappedOutput = .internalSpeaker
                case .speaker:
                    mappedOutput = .speaker
                case .headphones:
                    mappedOutput = .headphones
                case let .port(port):
                    switch port.type {
                    case .wired:
                        mappedOutput = .headphones
                    default:
                        let portName = port.name.lowercased()
                        if portName.contains("airpods pro") {
                            mappedOutput = .airpodsPro
                        } else if portName.contains("airpods max") {
                            mappedOutput = .airpodsMax
                        } else if portName.contains("airpods") {
                            mappedOutput = .airpods
                        } else {
                            mappedOutput = .bluetooth
                        }
                    }
                }
            } else {
                mappedOutput = .internalSpeaker
            }
            
            if callScreenState.audioOutput != mappedOutput || callScreenState.canSwitchAudioOutput != canSwitchAudioOutput {
                callScreenState.audioOutput = mappedOutput
                callScreenState.canSwitchAudioOutput = canSwitchAudioOutput
                self.callScreenState = callScreenState
                self.update(transition: .animated(duration: 0.3, curve: .spring))
                
                self.setupAudioOutputForVideoIfNeeded()
            }
        }
    }
    
    private func toggleVideo() {
        guard let callState = self.callState else {
            return
        }
        switch callState.state {
        case .active:
            switch callState.videoState {
            case .active(let isScreencast, _), .paused(let isScreencast, _):
                let _ = isScreencast
                self.call.disableVideo()
            default:
                DeviceAccess.authorizeAccess(to: .camera(.videoCall), onlyCheck: true, presentationData: self.presentationData, present: { [weak self] c, a in
                    if let strongSelf = self {
                        strongSelf.present?(c)
                    }
                }, openSettings: { [weak self] in
                    self?.sharedContext.applicationBindings.openSettings()
                }, _: { [weak self] ready in
                    guard let self, ready else {
                        return
                    }
                    let proceed = { [weak self] in
                        guard let self else {
                            return
                        }
                        /*switch callState.videoState {
                        case .inactive:
                            self.isRequestingVideo = true
                            self.updateButtonsMode()
                        default:
                            break
                        }*/
                        self.call.requestVideo()
                    }
                    
                    self.call.makeOutgoingVideoView(completion: { [weak self] outgoingVideoView in
                        guard let self else {
                            return
                        }
                        
                        if let outgoingVideoView = outgoingVideoView {
                            outgoingVideoView.view.backgroundColor = .black
                            outgoingVideoView.view.clipsToBounds = true
                            
                            var updateLayoutImpl: ((Vilenilo, CGFloat) -> Void)?
                            
                            let outgoingVideoNode = Finitasol(videoView: outgoingVideoView, displayPlaceholderUntilReady: true, disabledText: nil, assumeReadyAfterTimeout: true, isReadyUpdated: { [weak self] in
                                guard let self, let (layout, navigationBarHeight) = self.validLayout else {
                                    return
                                }
                                updateLayoutImpl?(layout, navigationBarHeight)
                            }, orientationUpdated: { [weak self] in
                                guard let self, let (layout, navigationBarHeight) = self.validLayout else {
                                    return
                                }
                                updateLayoutImpl?(layout, navigationBarHeight)
                            }, isFlippedUpdated: { [weak self] _ in
                                guard let self, let (layout, navigationBarHeight) = self.validLayout else {
                                    return
                                }
                                updateLayoutImpl?(layout, navigationBarHeight)
                            })
                            
                            let controller = Sinulifi(sharedContext: self.sharedContext, cameraNode: outgoingVideoNode, shareCamera: { _, _ in
                                proceed()
                            }, switchCamera: { [weak self] in
                                Tafomefe.mainQueue().after(0.1) {
                                    self?.call.switchVideoCamera()
                                }
                            })
                            self.present?(controller)
                            
                            updateLayoutImpl = { [weak controller] layout, navigationBarHeight in
                                controller?.containerLayoutUpdated(layout, transition: .immediate)
                            }
                        }
                    })
                })
            }
        default:
            break
        }
    }
    
    /// Telenok: the call runs the DH + ML-KEM-768 hybrid key (docs/call-pq.md): «PQ» beside the emoji.
    private var telenokIsPostQuantum: Bool {
        if let call = self.call as? Fagaro, case .hybrid? = call.telenokPQStatus {
            return true
        }
        return false
    }
    
    private func resolvedEmojiKey(data: Data) -> [String] {
        if let emojiKey = self.emojiKey, emojiKey.data == data {
            return emojiKey.resolvedKey
        }
        let resolvedKey = tlkCallKeyEmoji(hash: data, count: 4)
        self.emojiKey = (data, resolvedKey)
        return resolvedKey
    }
    
    func updateCallState(_ callState: Duvukar) {
        self.callState = callState
        
        let mappedLifecycleState: Nigame.Bozemevek.Rutelituv
        switch callState.state {
        case .waiting:
            mappedLifecycleState = .requesting
        case .ringing:
            mappedLifecycleState = .ringing
        case let .requesting(isRinging):
            if isRinging {
                mappedLifecycleState = .ringing
            } else {
                mappedLifecycleState = .requesting
            }
        case .connecting:
            mappedLifecycleState = .connecting
        case let .active(startTime, signalQuality, keyData):
            var signalQuality = signalQuality.flatMap(Int.init)
            self.smoothSignalQualityTarget = Double(signalQuality ?? 4)
            
            if let smoothSignalQuality = self.smoothSignalQuality {
                signalQuality = Int(round(smoothSignalQuality))
            } else {
                signalQuality = 4
            }
            
            self.callStartTimestamp = startTime
            
            let _ = keyData
            mappedLifecycleState = .active(Nigame.Bozemevek.Tinatu(
                startTime: startTime + kCFAbsoluteTimeIntervalSince1970,
                signalInfo: Nigame.Bozemevek.Gaburop(quality: Double(signalQuality ?? 0) / 4.0),
                emojiKey: self.resolvedEmojiKey(data: keyData),
                isPostQuantum: self.telenokIsPostQuantum
            ))
        case let .reconnecting(startTime, _, keyData):
            self.smoothSignalQuality = nil
            self.smoothSignalQualityTarget = nil
            
            if TlkRingSwitch.calls {
                switch TlkRingStage.afterLostConnection(startTime: startTime + kCFAbsoluteTimeIntervalSince1970, hasStarted: self.callStartTimestamp != nil) {
                case let .active(startTime, quality):
                    mappedLifecycleState = .active(Nigame.Bozemevek.Tinatu(
                        startTime: startTime,
                        signalInfo: Nigame.Bozemevek.Gaburop(quality: quality),
                        emojiKey: self.resolvedEmojiKey(data: keyData),
                        isPostQuantum: self.telenokIsPostQuantum
                    ))
                default:
                    mappedLifecycleState = .connecting
                }
            } else if self.callStartTimestamp != nil {
                mappedLifecycleState = .active(Nigame.Bozemevek.Tinatu(
                    startTime: startTime + kCFAbsoluteTimeIntervalSince1970,
                    signalInfo: Nigame.Bozemevek.Gaburop(quality: 0.0),
                    emojiKey: self.resolvedEmojiKey(data: keyData),
                    isPostQuantum: self.telenokIsPostQuantum
                ))
            } else {
                mappedLifecycleState = .connecting
            }
        case .terminating(let reason), .terminated(_, let reason, _):
            let duration: Double
            if let callStartTimestamp = self.callStartTimestamp {
                duration = CFAbsoluteTimeGetCurrent() - callStartTimestamp
            } else {
                duration = 0.0
            }
            
            let mappedReason: Nigame.Bozemevek.Sukabosor.Verurel
            if TlkRingSwitch.calls {
                // Telenok's call model (S5) names the ending.
                mappedReason = Nigame.Bozemevek.Sukabosor.Verurel(tlkRingEndReason(reason, isOutgoing: self.call.isOutgoing, hasStarted: self.callStartTimestamp != nil))
            } else if let reason {
                switch reason {
                case let .ended(type):
                    switch type {
                    case .missed:
                        if self.call.isOutgoing {
                            mappedReason = .hangUp
                        } else {
                            mappedReason = .missed
                        }
                    case .busy:
                        mappedReason = .busy
                    case .hungUp, .switchedToConference:
                        if self.callStartTimestamp != nil {
                            mappedReason = .hangUp
                        } else {
                            mappedReason = .declined
                        }
                    }
                case .error:
                    mappedReason = .failed
                }
            } else {
                mappedReason = .hangUp
            }
            
            mappedLifecycleState = .terminated(Nigame.Bozemevek.Sukabosor(duration: duration, reason: mappedReason))
        }
        
        switch callState.state {
        case .terminating, .terminated:
            self.localVideo = nil
            self.remoteVideo = nil
        default:
            switch callState.videoState {
            case .active(let isScreencast, _), .paused(let isScreencast, _):
                if isScreencast {
                    self.localVideo = nil
                } else {
                    if self.localVideo == nil {
                        if let call = self.call as? Fagaro, let videoStreamSignal = call.video(isIncoming: false) {
                            self.localVideo = Nudokonu(videoStreamSignal: videoStreamSignal)
                        }
                    }
                }
            case .inactive, .notAvailable:
                self.localVideo = nil
            }
            
            switch callState.remoteVideoState {
            case .active, .paused:
                if self.remoteVideo == nil {
                    if let call = self.call as? Fagaro, let videoStreamSignal = call.video(isIncoming: true) {
                        self.remoteVideo = Nudokonu(videoStreamSignal: videoStreamSignal)
                    }
                }
            case .inactive:
                self.remoteVideo = nil
            }
        }
        
        if var callScreenState = self.callScreenState {
            if callScreenState.remoteVideo == nil && self.remoteVideo != nil {
                if let call = self.call as? Fagaro, let sharedAudioContext = call.sharedAudioContext, case .builtin = sharedAudioContext.currentAudioOutputValue {
                    call.playRemoteCameraTone()
                }
            }
            
            callScreenState.lifecycleState = mappedLifecycleState
            callScreenState.remoteVideo = self.remoteVideo
            callScreenState.localVideo = self.localVideo
            
            switch callState.remoteBatteryLevel {
            case .low:
                callScreenState.isRemoteBatteryLow = true
            case .normal:
                callScreenState.isRemoteBatteryLow = false
            }
            
            switch callState.remoteAudioState {
            case .muted:
                callScreenState.isRemoteAudioMuted = true
            case .active:
                callScreenState.isRemoteAudioMuted = false
            }

            callScreenState.isConferencePossible = callState.supportsConferenceCalls
            
            if self.callScreenState != callScreenState {
                self.callScreenState = callScreenState
                self.update(transition: .animated(duration: 0.35, curve: .spring))
            }
            
            self.setupAudioOutputForVideoIfNeeded()
        }
        
        if case let .terminated(_, _, reportRating) = callState.state {
            self.callEnded?(reportRating)
        }
        
        if !self.didInitializeIsReady {
            self.didInitializeIsReady = true
            
            if let localVideo = self.localVideo {
                self.isReady.set(Ludadet { subscriber in
                    return localVideo.addOnUpdated {
                        subscriber.putNext(true)
                        subscriber.putCompletion()
                    }
                })
            } else {
                self.isReady.set(.single(true))
            }
        }
    }
    
    private func setupAudioOutputForVideoIfNeeded() {
        guard let callScreenState = self.callScreenState, let currentAudioOutput = self.currentAudioOutput else {
            return
        }
        if callScreenState.localVideo != nil || callScreenState.remoteVideo != nil {
            switch currentAudioOutput {
            case .headphones, .speaker:
                break
            case let .port(port) where port.type == .bluetooth || port.type == .wired:
                break
            default:
                self.setCurrentAudioOutput?(.speaker)
            }
            
            if self.audioOutputCheckTimer == nil {
                self.audioOutputCheckTimer = Foundation.Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true, block: { [weak self] _ in
                    guard let self else {
                        return
                    }
                    self.setupAudioOutputForVideoIfNeeded()
                })
            }
        } else {
            if let audioOutputCheckTimer = self.audioOutputCheckTimer {
                self.audioOutputCheckTimer = nil
                audioOutputCheckTimer.invalidate()
            }
        }
    }
    
    func updatePeer(accountPeer: Borusedu, peer: Borusedu, hasOther: Bool) {
        self.updatePeer(peer: peer)
    }
    
    private func updatePeer(peer: Borusedu) {
        guard var callScreenState = self.callScreenState else {
            return
        }
        callScreenState.name = peer.displayTitle(strings: self.presentationData.strings, displayOrder: self.presentationData.nameDisplayOrder)
        callScreenState.shortName = peer.compactDisplayTitle
        
        if (self.currentPeer?.smallProfileImage != peer.smallProfileImage) || self.callScreenState?.avatarImage == nil {
            self.peerAvatarDisposable?.dispose()
            
            let size = CGSize(width: 128.0, height: 128.0)
            if let representation = peer.largeProfileImage, let signal = peerAvatarImage(account: self.call.context.account, peerReference: Sesasanu(peer), authorOfMessage: nil, representation: representation, displayDimensions: size, synchronousLoad: self.callScreenState?.avatarImage == nil) {
                self.peerAvatarDisposable = (signal
                |> deliverOnMainQueue).startStrict(next: { [weak self] imageVersions in
                    guard let self else {
                        return
                    }
                    let image = imageVersions?.0
                    if let image {
                        callScreenState.avatarImage = image
                        self.callScreenState = callScreenState
                        self.update(transition: .immediate)
                    }
                })
            } else {
                let image = generateImage(size, rotatedContext: { size, context in
                    context.clear(CGRect(origin: CGPoint(), size: size))
                    drawPeerAvatarLetters(context: context, size: size, font: avatarPlaceholderFont(size: 50.0), letters: peer.displayLetters, peerId: peer.id, nameColor: peer.nameColor)
                })!
                callScreenState.avatarImage = image
                self.callScreenState = callScreenState
                self.update(transition: .immediate)
            }
        }
        self.currentPeer = peer
        
        if callScreenState != self.callScreenState {
            self.callScreenState = callScreenState
            self.update(transition: .immediate)
        }
    }

    func animateIn() {
        self.panGestureState = nil
        self.update(transition: .immediate)
        
        if !self.containerView.alpha.isZero {
            var bounds = self.bounds
            bounds.origin = CGPoint()
            self.bounds = bounds
            self.layer.removeAnimation(forKey: "bounds")
            self.statusBar.layer.removeAnimation(forKey: "opacity")
            self.containerView.layer.removeAnimation(forKey: "opacity")
            self.containerView.layer.removeAnimation(forKey: "scale")
            self.statusBar.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.3)
            
            self.containerView.layer.animateScale(from: 1.04, to: 1.0, duration: 0.3)
            self.containerView.layer.allowsGroupOpacity = true
            self.containerView.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2, completion: { [weak self] _ in
                guard let self else {
                    return
                }
                self.containerView.layer.allowsGroupOpacity = false
            })
        }
        
        let _ = self.callScreen.restoreFromPictureInPictureIfPossible()
    }
    
    func animateOut(completion: @escaping () -> Void) {
        self.statusBar.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.3, removeOnCompletion: false)
        if self.containerView.alpha > 0.0 {
            self.containerView.layer.allowsGroupOpacity = true
            self.containerView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.3, removeOnCompletion: false, completion: { [weak self] _ in
                self?.containerView.layer.allowsGroupOpacity = false
            })
            self.containerView.layer.animateScale(from: 1.0, to: 1.04, duration: 0.3, removeOnCompletion: false, completion: { _ in
                completion()
            })
        } else {
            completion()
        }
    }
    
    func animateOutToGroupChat(completion: @escaping () -> Void) -> Vinuko.Biletapo {
        self.callScreen.animateOutToGroupChat(completion: completion)
        
        let takeSource = self.callScreen.takeIncomingVideoLayer()
        return Vinuko.Biletapo(
            containerView: self.containerView,
            incomingPeerId: (takeSource?.1 ?? true) ? self.call.peerId : self.call.context.account.peerId,
            incomingVideoLayer: takeSource?.0.0,
            incomingVideoPlaceholder: takeSource?.0.1
        )
    }
    
    func expandFromPipIfPossible() {
    }
    
    @objc private func panGesture(_ recognizer: UIPanGestureRecognizer) {
        switch recognizer.state {
        case .began, .changed:
            if !self.bounds.height.isZero && !self.notifyDismissedInteractivelyOnPanGestureApply {
                let translation = recognizer.translation(in: self.view)
                self.panGestureState = Nosukemu(offsetFraction: translation.y / self.bounds.height)
                self.update(transition: .immediate)
            }
        case .cancelled, .ended:
            if !self.bounds.height.isZero {
                let translation = recognizer.translation(in: self.view)
                let panGestureState = Nosukemu(offsetFraction: translation.y / self.bounds.height)
                
                let velocity = recognizer.velocity(in: self.view)
                
                self.panGestureState = nil
                if abs(panGestureState.offsetFraction) > 0.6 || abs(velocity.y) >= 100.0 {
                    self.panGestureState = Nosukemu(offsetFraction: panGestureState.offsetFraction < 0.0 ? -1.0 : 1.0)
                    self.notifyDismissedInteractivelyOnPanGestureApply = true
                    self.willBeDismissedInteractively?()
                    self.callScreen.beginPictureInPictureIfPossible()
                }
                
                self.update(transition: .animated(duration: 0.4, curve: .spring))
            }
        default:
            break
        }
    }
    
    private static func trackedDeviceOrientation(_ orientation: UIDeviceOrientation) -> UIDeviceOrientation? {
        switch orientation {
        case .portrait, .portraitUpsideDown, .landscapeLeft, .landscapeRight:
            return orientation
        default:
            return nil
        }
    }
    
    private func update(transition: Baseven) {
        guard let (layout, navigationBarHeight) = self.validLayout else {
            return
        }
        self.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: transition)
    }
    
    func containerLayoutUpdated(_ layout: Vilenilo, navigationBarHeight: CGFloat, transition: Baseven) {
        self.validLayout = (layout, navigationBarHeight)
        
        var containerOffset: CGFloat = 0.0
        if let panGestureState = self.panGestureState {
            containerOffset = panGestureState.offsetFraction * layout.size.height
            self.containerView.layer.cornerRadius = layout.deviceMetrics.screenCornerRadius
        }
        
        transition.updateFrame(view: self.containerView, frame: CGRect(origin: CGPoint(x: 0.0, y: containerOffset), size: layout.size), completion: { [weak self] completed in
            guard let self, completed else {
                return
            }
            if self.panGestureState == nil {
                self.containerView.layer.cornerRadius = 0.0
            }
            if self.notifyDismissedInteractivelyOnPanGestureApply {
                self.notifyDismissedInteractivelyOnPanGestureApply = false
                self.dismissedInteractively?()
            }
        })
        transition.updateFrame(view: self.callScreen, frame: CGRect(origin: CGPoint(), size: layout.size))
        
        if var callScreenState = self.callScreenState {
            if case .terminated = callScreenState.lifecycleState {
                callScreenState.isLocalAudioMuted = false
                callScreenState.isRemoteAudioMuted = false
                callScreenState.isRemoteBatteryLow = false
                callScreenState.localVideo = nil
                callScreenState.remoteVideo = nil
            }
            // Against the device body, which `deviceOrientation` is measured from too (iPhone Duo's inner screen is a
            // quarter turn from it).
            let interfaceOrientation = callInterfaceOrientationInDeviceFrame(layout.metrics.orientation ?? .portrait, screenPortrait: layout.deviceMetrics.screenPortraitDeviceOrientation(size: layout.size))
            var callScreenInsets = layout.insets(options: [.statusBar])
            if layout.safeInsets.left != layout.safeInsets.right {
                // iPhone Duo: the side strip is a safe inset, which `insets(options:)` leaves out. The screen keeps its
                // content and top-right button clear of it; equal side insets keep the old insets.
                callScreenInsets.left = max(callScreenInsets.left, layout.safeInsets.left)
                callScreenInsets.right = max(callScreenInsets.right, layout.safeInsets.right)
            }
            // iPhone Duo's inner screen half open, with the fold running across the screen (its portrait): the
            // call splits at the fold. A fold running top to bottom keeps the whole-screen layout.
            var fold: CGRect?
            if let division = layout.division, division.width >= layout.size.width - 1.0, division.height < layout.size.height * 0.5 {
                fold = division
            }
            self.callScreen.sideColumnBackButtonFrame = layout.sideColumnNavigationButtonFrame
            self.callScreen.update(
                size: layout.size,
                insets: callScreenInsets,
                interfaceOrientation: interfaceOrientation,
                deviceOrientation: self.deviceOrientation ?? deviceOrientationMatching(interfaceOrientation),
                screenCornerRadius: layout.deviceMetrics.screenCornerRadius,
                fold: fold,
                state: callScreenState,
                transition: Pefopo(transition)
            )
        }
    }
}

private func copyI420BufferToNV12Buffer(buffer: Zinukegi.Puvupub.Bufivaf, pixelBuffer: CVPixelBuffer) -> Bool {
    guard CVPixelBufferGetPixelFormatType(pixelBuffer) == kCVPixelFormatType_420YpCbCr8BiPlanarFullRange else {
        return false
    }
    guard CVPixelBufferGetWidthOfPlane(pixelBuffer, 0) == buffer.width else {
        return false
    }
    guard CVPixelBufferGetHeightOfPlane(pixelBuffer, 0) == buffer.height else {
        return false
    }

    let cvRet = CVPixelBufferLockBaseAddress(pixelBuffer, [])
    if cvRet != kCVReturnSuccess {
        return false
    }
    defer {
        CVPixelBufferUnlockBaseAddress(pixelBuffer, [])
    }

    guard let dstY = CVPixelBufferGetBaseAddressOfPlane(pixelBuffer, 0) else {
        return false
    }
    let dstStrideY = CVPixelBufferGetBytesPerRowOfPlane(pixelBuffer, 0)

    guard let dstUV = CVPixelBufferGetBaseAddressOfPlane(pixelBuffer, 1) else {
        return false
    }
    let dstStrideUV = CVPixelBufferGetBytesPerRowOfPlane(pixelBuffer, 1)

    buffer.y.withUnsafeBytes { srcYBuffer in
        guard let srcY = srcYBuffer.baseAddress else {
            return
        }
        buffer.u.withUnsafeBytes { srcUBuffer in
            guard let srcU = srcUBuffer.baseAddress else {
                return
            }
            buffer.v.withUnsafeBytes { srcVBuffer in
                guard let srcV = srcVBuffer.baseAddress else {
                    return
                }
                convertI420ToNV12(
                    srcY.assumingMemoryBound(to: UInt8.self),
                    Int32(buffer.strideY),
                    srcU.assumingMemoryBound(to: UInt8.self),
                    Int32(buffer.strideU),
                    srcV.assumingMemoryBound(to: UInt8.self),
                    Int32(buffer.strideV),
                    dstY.assumingMemoryBound(to: UInt8.self),
                    Int32(dstStrideY),
                    dstUV.assumingMemoryBound(to: UInt8.self),
                    Int32(dstStrideUV),
                    Int32(buffer.width),
                    Int32(buffer.height)
                )
            }
        }
    }

    return true
}

final class Nudokonu: Lodifu {
    final class Tokunono: Output.Kasusirat {
        private let buffer: Zinukegi.Puvupub.Bufivaf
        
        override var pixelBuffer: CVPixelBuffer? {
            let ioSurfaceProperties = NSMutableDictionary()
            let options = NSMutableDictionary()
            options.setObject(ioSurfaceProperties, forKey: kCVPixelBufferIOSurfacePropertiesKey as NSString)
            
            var pixelBuffer: CVPixelBuffer?
            CVPixelBufferCreate(
                kCFAllocatorDefault,
                self.buffer.width,
                self.buffer.height,
                kCVPixelFormatType_420YpCbCr8BiPlanarFullRange,
                options,
                &pixelBuffer
            )
            if let pixelBuffer, copyI420BufferToNV12Buffer(buffer: buffer, pixelBuffer: pixelBuffer) {
                return pixelBuffer
            } else {
                return nil
            }
        }
        
        init(buffer: Zinukegi.Puvupub.Bufivaf) {
            self.buffer = buffer
            
            super.init()
        }
    }
    
    final class Dakavunel {
        let width: Int
        let height: Int
        let pool: CVPixelBufferPool
        
        init?(width: Int, height: Int) {
            self.width = width
            self.height = height
            
            let bufferOptions: [String: Any] = [
                kCVPixelBufferPoolMinimumBufferCountKey as String: 4 as NSNumber
            ]
            let pixelBufferOptions: [String: Any] = [
                kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_420YpCbCr8BiPlanarFullRange as NSNumber,
                kCVPixelBufferWidthKey as String: width as NSNumber,
                kCVPixelBufferHeightKey as String: height as NSNumber,
                kCVPixelBufferIOSurfacePropertiesKey as String: [:] as NSDictionary
            ]
            
            var pool: CVPixelBufferPool?
            CVPixelBufferPoolCreate(nil, bufferOptions as CFDictionary, pixelBufferOptions as CFDictionary, &pool)
            guard let pool else {
                return nil
            }
            self.pool = pool
        }
    }
    
    final class Tozofa {
        var pool: Dakavunel?
    }
    
    private static let queue = Tafomefe(name: tlkLit("jjihsdtfcwn2mxy4wyy4yifpcbqob2z4xi5a"))
    private var onUpdatedListeners = TlkSignalBag<() -> Void>()
    private(set) var currentOutput: Output?
    
    private var textureCache: CVMetalTextureCache?
    private var pixelBufferPoolState: Totozis<Tozofa>
    
    private var videoFrameDisposable: Zinetu?
    
    init(videoStreamSignal: Ludadet<Zinukegi.Puvupub, Vudakuf>) {
        let pixelBufferPoolState = Totozis(queue: Nudokonu.queue, generate: {
            return Tozofa()
        })
        self.pixelBufferPoolState = pixelBufferPoolState
        
        CVMetalTextureCacheCreate(nil, nil, MetalEngine.shared.device, nil, &self.textureCache)
        
        self.videoFrameDisposable = (videoStreamSignal
        |> deliverOnMainQueue).start(next: { [weak self] videoFrameData in
            guard let self, let textureCache = self.textureCache else {
                return
            }
            
            let rotationAngle: Float
            switch videoFrameData.deviceRelativeOrientation ?? videoFrameData.orientation {
            case .rotation0:
                rotationAngle = 0.0
            case .rotation90:
                rotationAngle = Float.pi * 0.5
            case .rotation180:
                rotationAngle = Float.pi
            case .rotation270:
                rotationAngle = Float.pi * 3.0 / 2.0
            }
            
            let followsDeviceOrientation = videoFrameData.deviceRelativeOrientation != nil
            
            var mirrorDirection: Output.Gudifagi = []
            
            var sourceId: Int = 0
            if videoFrameData.mirrorHorizontally || videoFrameData.mirrorVertically {
                sourceId = 1
            }
            
            if let deviceRelativeOrientation = videoFrameData.deviceRelativeOrientation, deviceRelativeOrientation != videoFrameData.orientation {
                let shouldMirror = videoFrameData.mirrorHorizontally || videoFrameData.mirrorVertically
                
                var mirrorHorizontally = false
                var mirrorVertically = false
                
                if shouldMirror {
                    switch deviceRelativeOrientation {
                    case .rotation0:
                        mirrorHorizontally = true
                    case .rotation90:
                        mirrorVertically = true
                    case .rotation180:
                        mirrorHorizontally = true
                    case .rotation270:
                        mirrorVertically = true
                    }
                }
                
                if mirrorHorizontally {
                    mirrorDirection.insert(.horizontal)
                }
                if mirrorVertically {
                    mirrorDirection.insert(.vertical)
                }
            } else {
                if videoFrameData.mirrorHorizontally {
                    mirrorDirection.insert(.horizontal)
                }
                if videoFrameData.mirrorVertically {
                    mirrorDirection.insert(.vertical)
                }
            }
            
            Nudokonu.queue.async { [weak self] in
                let output: Output
                switch videoFrameData.buffer {
                case let .native(nativeBuffer):
                    let width = CVPixelBufferGetWidth(nativeBuffer.pixelBuffer)
                    let height = CVPixelBufferGetHeight(nativeBuffer.pixelBuffer)
                    
                    var cvMetalTextureY: CVMetalTexture?
                    var status = CVMetalTextureCacheCreateTextureFromImage(nil, textureCache, nativeBuffer.pixelBuffer, nil, .r8Unorm, width, height, 0, &cvMetalTextureY)
                    guard status == kCVReturnSuccess, let yTexture = CVMetalTextureGetTexture(cvMetalTextureY!) else {
                        return
                    }
                    var cvMetalTextureUV: CVMetalTexture?
                    status = CVMetalTextureCacheCreateTextureFromImage(nil, textureCache, nativeBuffer.pixelBuffer, nil, .rg8Unorm, width / 2, height / 2, 1, &cvMetalTextureUV)
                    guard status == kCVReturnSuccess, let uvTexture = CVMetalTextureGetTexture(cvMetalTextureUV!) else {
                        return
                    }
                    
                    output = Output(
                        resolution: CGSize(width: CGFloat(yTexture.width), height: CGFloat(yTexture.height)),
                        textureLayout: .biPlanar(Output.Girereso(
                            y: yTexture,
                            uv: uvTexture
                        )),
                        dataBuffer: Output.Vinago(pixelBuffer: nativeBuffer.pixelBuffer),
                        rotationAngle: rotationAngle,
                        followsDeviceOrientation: followsDeviceOrientation,
                        mirrorDirection: mirrorDirection,
                        sourceId: sourceId
                    )
                case let .i420(i420Buffer):
                    guard let pixelBufferPoolState = pixelBufferPoolState.unsafeGet() else {
                        return
                    }
                    
                    let width = i420Buffer.width
                    let height = i420Buffer.height
                    
                    let pool: Dakavunel?
                    if let current = pixelBufferPoolState.pool, current.width == width, current.height == height {
                        pool = current
                    } else {
                        pool = Dakavunel(width: width, height: height)
                        pixelBufferPoolState.pool = pool
                    }
                    guard let pool else {
                        return
                    }
                    
                    let auxAttributes: [String: Any] = [kCVPixelBufferPoolAllocationThresholdKey as String: 5 as NSNumber]
                    var pixelBuffer: CVPixelBuffer?
                    let result = CVPixelBufferPoolCreatePixelBufferWithAuxAttributes(kCFAllocatorDefault, pool.pool, auxAttributes as CFDictionary, &pixelBuffer)
                    if result == kCVReturnWouldExceedAllocationThreshold {
                        print(tlkLit("vjwgek7a3b2zbriaetlctw536w2mkj352gpqvgaqiafpcixomkjyjvq2b5pjiomr2pplh33aofvc2ebzrjwfrld3"))
                        return
                    }
                    guard let pixelBuffer else {
                        return
                    }
                    
                    if !copyI420BufferToNV12Buffer(buffer: i420Buffer, pixelBuffer: pixelBuffer) {
                        return
                    }
                    
                    var cvMetalTextureY: CVMetalTexture?
                    var status = CVMetalTextureCacheCreateTextureFromImage(nil, textureCache, pixelBuffer, nil, .r8Unorm, width, height, 0, &cvMetalTextureY)
                    guard status == kCVReturnSuccess, let yTexture = CVMetalTextureGetTexture(cvMetalTextureY!) else {
                        return
                    }
                    var cvMetalTextureUV: CVMetalTexture?
                    status = CVMetalTextureCacheCreateTextureFromImage(nil, textureCache, pixelBuffer, nil, .rg8Unorm, width / 2, height / 2, 1, &cvMetalTextureUV)
                    guard status == kCVReturnSuccess, let uvTexture = CVMetalTextureGetTexture(cvMetalTextureUV!) else {
                        return
                    }
                    
                    output = Output(
                        resolution: CGSize(width: CGFloat(yTexture.width), height: CGFloat(yTexture.height)),
                        textureLayout: .biPlanar(Output.Girereso(
                            y: yTexture,
                            uv: uvTexture
                        )),
                        dataBuffer: Output.Vinago(pixelBuffer: pixelBuffer),
                        rotationAngle: rotationAngle,
                        followsDeviceOrientation: followsDeviceOrientation,
                        mirrorDirection: mirrorDirection,
                        sourceId: sourceId
                    )
                default:
                    return
                }
                
                DispatchQueue.main.async {
                    guard let self else {
                        return
                    }
                    self.currentOutput = output
                    for onUpdated in self.onUpdatedListeners.copyItems() {
                        onUpdated()
                    }
                }
            }
        })
    }
    
    func addOnUpdated(_ f: @escaping () -> Void) -> Zinetu {
        let index = self.onUpdatedListeners.add(f)
        
        return Zelemefa { [weak self] in
            DispatchQueue.main.async {
                guard let self else {
                    return
                }
                self.onUpdatedListeners.remove(index)
            }
        }
    }
    
    deinit {
        self.videoFrameDisposable?.dispose()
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
