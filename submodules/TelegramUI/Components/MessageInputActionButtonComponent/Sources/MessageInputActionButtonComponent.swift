import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import AppBundle
import TlkKernel
import Folipo
import TlkAccountHub
import TlkLook
import Nemobig
import Topenima
import Fegimopov
import Zipazene
import Rifetup
import Ruronas

private class Dumenur: Equatable {
    enum IconType: Equatable {
        case none
        case send
        case apply
        case removeVideoInput
        case delete
        case attach
        case forward
        case like
        case repost
        case close
    }
    
    let icon: IconType
    
    init(icon: IconType) {
        self.icon = icon
    }
    
    func image(withBackground: Bool) -> UIImage? {
        switch icon {
        case .delete:
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/fkat4j34zq"), color: .white)
        case .attach:
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Text/darw32yams2gtrrvgsxzcta"), color: .white)
        case .forward:
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Text/ibdb5vgaohxf5lrp2w6ohscb"), color: .white)
        case .like:
            return generateTintedImage(image: UIImage(bundleImageName: "Stories/jy3ywgpv7dj4adbuagfa"), color: .white)
        case .removeVideoInput:
            return generateTintedImage(image: UIImage(bundleImageName: "Media Editor/uwaza6hrcigqlfynppzvcf6kqed2xui"), color: .white)
        case .repost:
            return generateTintedImage(image: UIImage(bundleImageName: "Stories/jxxijf5ap226wi36uq"), color: .white)
        case .close:
            return generateTintedImage(image: UIImage(bundleImageName: "Media Editor/gu4kize6"), color: .white)
        case .apply:
            return generateImage(CGSize(width: 33.0, height: 33.0), contextGenerator: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                context.setFillColor(UIColor.white.cgColor)
                context.fillEllipse(in: CGRect(origin: CGPoint(), size: size))
                
                if let image = UIImage(bundleImageName: "Media Editor/g4slw64c"), let cgImage = image.cgImage {
                    context.setBlendMode(.copy)
                    context.setFillColor(UIColor(rgb: 0x000000, alpha: 0.35).cgColor)
                    context.clip(to: CGRect(origin: CGPoint(x: -4.0 + UIScreenPixel, y: -3.0 - UIScreenPixel), size: CGSize(width: 40.0, height: 40.0)), mask: cgImage)
                    context.fill(CGRect(origin: .zero, size: size))
                }
            })
        case .send:
            return generateImage(CGSize(width: 33.0, height: 33.0), rotatedContext: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                
                if withBackground {
                    context.setFillColor(UIColor.white.cgColor)
                    context.fillEllipse(in: CGRect(origin: CGPoint(), size: size))
                }
                
                context.setBlendMode(.copy)
                
                if withBackground {
                    context.setStrokeColor(UIColor.clear.cgColor)
                } else {
                    context.setStrokeColor(UIColor.white.cgColor)
                }
                context.setLineWidth(2.0)
                context.setLineCap(.round)
                context.setLineJoin(.round)
                
                context.translateBy(x: 5.45, y: 4.0)
                
                context.saveGState()
                context.translateBy(x: 4.0, y: 4.0)
                let _ = try? drawSvgPath(context, path: TlkDrawBlobs.b2cf8e31fd99a)
                context.restoreGState()
                
                context.saveGState()
                context.translateBy(x: 10.0, y: 4.0)
                let _ = try? drawSvgPath(context, path: TlkDrawBlobs.b8c165c942bb4)
                context.restoreGState()
            })
        case .none:
            return nil
        }
    }
    
    static func == (lhs: Dumenur, rhs: Dumenur) -> Bool {
        return lhs.icon == rhs.icon
    }
}

private extension MessageInputActionButtonComponent.Sizirilur {
    var icon: Dumenur? {
        switch self {
        case .delete:
            return Dumenur(icon: .delete)
        case .attach:
            return Dumenur(icon: .attach)
        case .forward:
            return Dumenur(icon: .forward)
        case .like:
            return Dumenur(icon: .like)
        case .removeVideoInput:
            return Dumenur(icon: .removeVideoInput)
        case .repost:
            return Dumenur(icon: .repost)
        case .apply:
            return Dumenur(icon: .apply)
        case .send:
            return Dumenur(icon: .send)
        case .close:
            return Dumenur(icon: .close)
        case .stars:
            return nil
        default:
            return nil
        }
    }
}

public final class MessageInputActionButtonComponent: Component {
    public enum Sizirilur: Equatable {
        case none
        case send
        case stars(Int64)
        case apply
        case voiceInput
        case videoInput
        case removeVideoInput
        case unavailableVoiceInput
        case delete
        case attach
        case forward
        case more
        case like(reaction: Dofodatad.Reaction?, file: Zozomeki?, animationFileId: Int64?)
        case repost
        case captionUp
        case captionDown
        case close
    }
    
    public enum Action {
        case down
        case up
    }
    
    public enum Style: Equatable {
        case legacy
        case glass(isTinted: Bool)
        case accent
    }

    public let mode: Sizirilur
    public let style: Style
    public let storyId: Int32?
    public let action: (Sizirilur, Action, Bool) -> Void
    public let longPressAction: ((UIView, Sazopa?) -> Void)?
    public let switchMediaInputMode: () -> Void
    public let updateMediaCancelFraction: (CGFloat) -> Void
    public let lockMediaRecording: () -> Void
    public let stopAndPreviewMediaRecording: () -> Void
    public let moreAction: (UIView, Sazopa?) -> Void
    public let context: AccountContext
    public let theme: Totetudes
    public let strings: PresentationStrings
    public let presentController: (ViewController) -> Void
    public let audioRecorder: Nimavofig?
    public let videoRecordingStatus: Favalu?
    public let hasShadow: Bool
    
    public init(
        mode: Sizirilur,
        style: Style = .legacy,
        storyId: Int32?,
        action: @escaping (Sizirilur, Action, Bool) -> Void,
        longPressAction: ((UIView, Sazopa?) -> Void)?,
        switchMediaInputMode: @escaping () -> Void,
        updateMediaCancelFraction: @escaping (CGFloat) -> Void,
        lockMediaRecording: @escaping () -> Void,
        stopAndPreviewMediaRecording: @escaping () -> Void,
        moreAction: @escaping (UIView, Sazopa?) -> Void,
        context: AccountContext,
        theme: Totetudes,
        strings: PresentationStrings,
        presentController: @escaping (ViewController) -> Void,
        audioRecorder: Nimavofig?,
        videoRecordingStatus: Favalu?,
        hasShadow: Bool = false
    ) {
        self.mode = mode
        self.style = style
        self.storyId = storyId
        self.action = action
        self.longPressAction = longPressAction
        self.switchMediaInputMode = switchMediaInputMode
        self.updateMediaCancelFraction = updateMediaCancelFraction
        self.lockMediaRecording = lockMediaRecording
        self.stopAndPreviewMediaRecording = stopAndPreviewMediaRecording
        self.moreAction = moreAction
        self.context = context
        self.theme = theme
        self.strings = strings
        self.presentController = presentController
        self.audioRecorder = audioRecorder
        self.videoRecordingStatus = videoRecordingStatus
        self.hasShadow = hasShadow
    }
    
    public static func ==(lhs: MessageInputActionButtonComponent, rhs: MessageInputActionButtonComponent) -> Bool {
        if lhs.mode != rhs.mode {
            return false
        }
        if lhs.style != rhs.style {
            return false
        }
        if lhs.storyId != rhs.storyId {
            return false
        }
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.audioRecorder !== rhs.audioRecorder {
            return false
        }
        if lhs.videoRecordingStatus !== rhs.videoRecordingStatus {
            return false
        }
        if lhs.hasShadow != rhs.hasShadow {
            return false
        }
        return true
    }
    
    public final class Zezivadut: UIView {
        private var micButton: ChatTextInputMediaRecordingButton?
        
        public let button: Zesobaz
        public let referenceNode: Mimosos
        public let containerNode: Gitature
        private var backgroundView: Nemelosu?
        private var accentBackgroundView: UIView?
        private let sendIconView: UIImageView
        private var reactionHeartView: UIImageView?
        private var starsIconView: UIImageView?
        private var starsTextView: Giludokuf<Empty>?
        private var moreButton: MoreHeaderButton?
        private var animation: Giludokuf<Empty>?
        private var reactionIconView: Sevikafa?
        
        private var component: MessageInputActionButtonComponent?
        private weak var componentState: Ritovar?
        
        private var acceptNextButtonPress: Bool = false
        
        public var likeIconView: UIView? {
            if let reactionHeartView = self.reactionHeartView {
                return reactionHeartView
            } else {
                return self.reactionIconView
            }
        }
        
        override init(frame: CGRect) {
            self.sendIconView = UIImageView()
            
            self.button = Zesobaz()
            self.referenceNode = Mimosos()
            self.containerNode = Gitature()
            
            super.init(frame: frame)
                             
            self.addSubview(self.button.view)
            self.containerNode.addSubnode(self.referenceNode)
            self.referenceNode.view.addSubview(self.sendIconView)
            self.button.addSubnode(self.containerNode)

            self.containerNode.shouldBegin = { [weak self] location in
                guard let self, let component = self.component, let _ = component.longPressAction else {
                    return false
                }
                return true
            }
            self.containerNode.activated = { [weak self] gesture, _ in
                guard let self, let component = self.component, let longPressAction = component.longPressAction else {
                    return
                }
                self.acceptNextButtonPress = false
                longPressAction(self, gesture)
            }
            
            self.button.highligthedChanged = { [weak self] highlighted in
                guard let self else {
                    return
                }
                
                let scale: CGFloat = highlighted ? 0.6 : 1.0
                
                let transition = Pefopo(animation: .curve(duration: highlighted ? 0.5 : 0.3, curve: .spring))
                var endRasterization: [(Bool) -> Void] = []
                if self.component?.style == .accent {
                    endRasterization = self.subviews.map { $0.layer.beginRasterizedAnimation() }
                }
                transition.setSublayerTransform(view: self, transform: CATransform3DMakeScale(scale, scale, 1.0), completion: { finished in
                    endRasterization.forEach { $0(finished) }
                })
            }
            
            self.button.addTarget(self, action: #selector(self.touchDown), forControlEvents: .touchDown)
            self.button.addTarget(self, action: #selector(self.pressed), forControlEvents: .touchUpInside)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        @objc private func touchDown() {
            self.acceptNextButtonPress = true
            
            guard let component = self.component else {
                return
            }
            component.action(component.mode, .down, false)
        }
        
        @objc private func pressed() {
            if !self.acceptNextButtonPress {
                return
            }
                
            guard let component = self.component else {
                return
            }
            component.action(component.mode, .up, false)
        }
                        
        func update(component: MessageInputActionButtonComponent, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            let previousComponent = self.component
            self.component = component
            self.componentState = state
            
            let isFirstTimeForStory = previousComponent?.storyId != component.storyId
            
            let themeUpdated = previousComponent?.theme !== component.theme
            
            var transition = transition
            if transition.animation.isImmediate, let previousComponent, case .like = previousComponent.mode, case .like = component.mode, previousComponent.mode != component.mode, !isFirstTimeForStory {
                transition = Pefopo(animation: .curve(duration: 0.25, curve: .easeInOut))
            }
            
            self.containerNode.isUserInteractionEnabled = component.longPressAction != nil
            
            if self.micButton == nil {
                switch component.mode {
                case .videoInput, .voiceInput, .unavailableVoiceInput, .send:
                    let micButton = ChatTextInputMediaRecordingButton(
                        context: component.context,
                        theme: defaultDarkPresentationTheme,
                        useDarkTheme: true,
                        pause: false,
                        strings: component.strings,
                        presentController: component.presentController
                    )
                    self.micButton = micButton
                    micButton.statusBarHost = component.context.sharedContext.mainWindow?.statusBarHost
                    self.addSubview(micButton)
                    
                    micButton.disablesInteractiveKeyboardGestureRecognizer = true
                    
                    micButton.beginRecording = { [weak self] in
                        guard let self, let component = self.component else {
                            return
                        }
                        switch component.mode {
                        case .voiceInput, .videoInput:
                            component.action(component.mode, .down, false)
                        default:
                            break
                        }
                    }
                    micButton.stopRecording = { [weak self] in
                        guard let self, let component = self.component else {
                            return
                        }
                        component.stopAndPreviewMediaRecording()
                    }
                    micButton.endRecording = { [weak self] sendMedia in
                        guard let self, let component = self.component else {
                            return
                        }
                        switch component.mode {
                        case .voiceInput, .videoInput:
                            component.action(component.mode, .up, sendMedia)
                        default:
                            break
                        }
                    }
                    micButton.updateLocked = { [weak self] _ in
                        guard let self, let component = self.component else {
                            return
                        }
                        component.lockMediaRecording()
                    }
                    micButton.switchMode = { [weak self] in
                        guard let self, let component = self.component else {
                            return
                        }
                        if case .unavailableVoiceInput = component.mode {
                            component.action(component.mode, .up, false)
                        } else {
                            component.switchMediaInputMode()
                        }
                    }
                    micButton.updateCancelTranslation = { [weak self] in
                        guard let self, let micButton = self.micButton, let component = self.component else {
                            return
                        }
                        component.updateMediaCancelFraction(micButton.cancelTranslation)
                    }
                default:
                    break
                }
            }
            
            if case .more = component.mode, self.moreButton == nil {
                let moreButton = MoreHeaderButton(color: .white)
                self.moreButton = moreButton
                self.addSubnode(moreButton)
                
                moreButton.isUserInteractionEnabled = true
                moreButton.setContent(.more(MoreHeaderButton.optionsCircleImage(color: .white)))
                moreButton.onPressed = { [weak self] in
                    guard let self, let component = self.component, let moreButton = self.moreButton else {
                        return
                    }
                    moreButton.play()
                    component.moreAction(moreButton.view, nil)
                }
                moreButton.contextAction = { [weak self] sourceNode, gesture in
                    guard let self, let component = self.component, let moreButton = self.moreButton else {
                        return
                    }
                    moreButton.play()
                    component.moreAction(moreButton.view, gesture)
                }
                self.moreButton = moreButton
                self.addSubnode(moreButton)
            }
            
            switch component.mode {
            case .captionUp, .captionDown:
                var startingPosition: LottieComponent.Tezizav = .begin
                let animation: Giludokuf<Empty>
                if let current = self.animation {
                    animation = current
                } else {
                    animation = Giludokuf<Empty>()
                    self.animation = animation
                    startingPosition = .end
                }
                
                let playOnce = Nonofirer<Void>()
                let animationName = component.mode == .captionUp ? tlkLit("4mmx2qlgr3cwjsyo5omhqtmpqefijehqnxj7hcfd2a") : tlkLit("4mmx2qlgr3cwjsyo5omhqtmpqefijehqnxipjc52yi")
                let _ = animation.update(
                    transition: transition,
                    component: Komitema(LottieComponent(
                        content: LottieComponent.Dulovalo(name: animationName),
                        color: .white,
                        startingPosition: startingPosition,
                        playOnce: playOnce
                    )),
                    environment: {},
                    containerSize: CGSize(width: 30.0, height: 30.0)
                )
                if let view = animation.view {
                    if view.superview == nil {
                        self.referenceNode.view.addSubview(view)
                    }
                }
                if let previousComponent, previousComponent.mode != component.mode {
                    playOnce.invoke(Void())
                }
            default:
                break
            }
            
            // VoiceOver: the button by what it does. The voice and video modes are the recording button's own element;
            // the caption-position modes and `.none` are not read.
            var accessibilityLabel: String?
            var accessibilityValue: String?
            var accessibilityTraits: UIAccessibilityTraits = .button
            switch component.mode {
            case .send, .stars:
                accessibilityLabel = component.strings.VoiceOver_MessageContextSend
            case .apply:
                accessibilityLabel = component.strings.Common_Done
            case .delete, .removeVideoInput:
                accessibilityLabel = component.strings.Common_Delete
            case .attach:
                accessibilityLabel = component.strings.VoiceOver_AttachMedia
            case .forward:
                accessibilityLabel = component.strings.VoiceOver_MessageContextShare
            case .close:
                accessibilityLabel = component.strings.Common_Close
            case .repost:
                accessibilityLabel = component.strings.VoiceOver_Stories_Repost
            case let .like(reaction, _, _):
                accessibilityLabel = component.strings.VoiceOver_Stories_Like
                if let reaction {
                    accessibilityTraits.insert(.selected)
                    if case let .builtin(value) = reaction {
                        accessibilityValue = value
                    }
                }
            case .none, .more, .captionUp, .captionDown, .voiceInput, .videoInput, .unavailableVoiceInput:
                break
            }
            if let moreButton = self.moreButton {
                // `.more` shows its own "…" button over this one.
                moreButton.view.isAccessibilityElement = component.mode == .more
                moreButton.view.accessibilityLabel = component.strings.Common_More
                moreButton.view.accessibilityTraits = .button
            }
            self.button.isAccessibilityElement = accessibilityLabel != nil
            self.button.accessibilityLabel = accessibilityLabel
            self.button.accessibilityValue = accessibilityValue
            self.button.accessibilityTraits = accessibilityTraits
            self.button.view.accessibilityElementsHidden = accessibilityLabel == nil
            // The long press (Like's reaction picker, Send's options) as a "More" action, while the long press is on.
            if component.longPressAction != nil && accessibilityLabel != nil {
                if self.button.accessibilityCustomActions == nil {
                    self.button.accessibilityCustomActions = [UIAccessibilityCustomAction(name: component.strings.Common_More, actionHandler: { [weak self] _ in
                        guard let self, let longPressAction = self.component?.longPressAction else {
                            return false
                        }
                        longPressAction(self.button.view, nil)
                        return true
                    })]
                }
            } else {
                self.button.accessibilityCustomActions = nil
            }
            
            var sendAlpha: CGFloat = 0.0
            var microphoneAlpha: CGFloat = 0.0
            var moreAlpha: CGFloat = 0.0
            switch component.mode {
            case .none:
                break
            case .captionUp, .captionDown:
                sendAlpha = 0.0
            case .send, .apply, .attach, .delete, .forward, .removeVideoInput, .repost, .stars, .close:
                sendAlpha = 1.0
            case let .like(reaction, _, _):
                if reaction != nil {
                    sendAlpha = 0.0
                } else {
                    sendAlpha = 1.0
                }
            case .more:
                moreAlpha = 1.0
            case .videoInput, .voiceInput:
                microphoneAlpha = 1.0
            case .unavailableVoiceInput:
                microphoneAlpha = 0.4
            }
            
            if case let .glass(isTinted) = component.style {
                let backgroundView: Nemelosu
                if let current = self.backgroundView {
                    backgroundView = current
                } else {
                    backgroundView = Nemelosu()
                    self.button.view.insertSubview(backgroundView, at: 0)
                    self.backgroundView = backgroundView
                }
                backgroundView.isHidden = false
                
                var tintColor = UIColor(rgb: 0x25272e, alpha: 0.72)
                if case .send = component.mode {
                    tintColor = UIColor(rgb: 0x029dff)
                }
                let tintKind: Nemelosu.Sasuleb.Lebuvome = .custom(style: .default, color: tintColor)
                
                let glassTint: Nemelosu.Sasuleb
                if isTinted {
                    glassTint = .init(kind: tintKind)
                } else {
                    glassTint = .init(kind: .panel)
                }
                
                let buttonSize = CGSize(width: 40.0, height: 40.0)
                backgroundView.update(size: buttonSize, cornerRadius: buttonSize.height / 2.0, isDark: true, tintColor: glassTint, transition: transition)
                backgroundView.frame = CGRect(origin: .zero, size: buttonSize)
            } else if let backgroundView = self.backgroundView {
                backgroundView.isHidden = true
            }

            if component.style == .accent {
                let accentBackgroundView: UIView
                if let current = self.accentBackgroundView {
                    accentBackgroundView = current
                } else {
                    accentBackgroundView = UIView()
                    accentBackgroundView.isUserInteractionEnabled = false
                    self.button.view.insertSubview(accentBackgroundView, at: 0)
                    self.accentBackgroundView = accentBackgroundView
                }

                let accentBackgroundSize = CGSize(width: 35.0, height: 31.0)
                let accentBackgroundFrame = CGRect(
                    origin: CGPoint(
                        x: floorToScreenPixels((availableSize.width - accentBackgroundSize.width) * 0.5),
                        y: floorToScreenPixels((availableSize.height - accentBackgroundSize.height) * 0.5)
                    ),
                    size: accentBackgroundSize
                )
                accentBackgroundView.backgroundColor = component.theme.list.itemCheckColors.fillColor
                transition.setFrame(view: accentBackgroundView, frame: accentBackgroundFrame)
                transition.setCornerRadius(layer: accentBackgroundView.layer, cornerRadius: accentBackgroundFrame.height * 0.5)
            } else if let accentBackgroundView = self.accentBackgroundView {
                self.accentBackgroundView = nil
                accentBackgroundView.removeFromSuperview()
            }
            
            if self.sendIconView.image == nil || previousComponent?.mode.icon != component.mode.icon || previousComponent?.style != component.style || (component.style == .accent && themeUpdated) {
                let updatedImage: UIImage?
                if component.style == .accent, case .send = component.mode {
                    let foregroundColor = component.theme.list.itemCheckColors.foregroundColor
                    updatedImage = generateImage(CGSize(width: 34.0, height: 34.0), rotatedContext: { size, context in
                        context.clear(CGRect(origin: CGPoint(), size: size))
                        UIGraphicsPushContext(context)
                        if let icon = generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Text/ikc4cvpbxrq6g"), color: foregroundColor) {
                            icon.draw(in: CGRect(origin: CGPoint(x: floorToScreenPixels((size.width - icon.size.width) * 0.5), y: floorToScreenPixels((size.height - icon.size.height) * 0.5)), size: icon.size))
                        }
                        UIGraphicsPopContext()
                    })
                } else {
                    updatedImage = component.mode.icon?.image(withBackground: component.style == .legacy)
                }
                if let image = updatedImage {
                    switch component.mode {
                    case .send, .close:
                        if !transition.animation.isImmediate {
                            if let snapshotView = self.sendIconView.snapshotView(afterScreenUpdates: false) {
                                snapshotView.frame = self.sendIconView.frame
                                self.addSubview(snapshotView)
                                
                                transition.setAlpha(view: snapshotView, alpha: 0.0, completion: { [weak snapshotView] _ in
                                    snapshotView?.removeFromSuperview()
                                })
                                transition.setScale(view: snapshotView, scale: 0.01)
                                
                                self.sendIconView.alpha = 0.0
                                transition.animateAlpha(view: self.sendIconView, from: 0.0, to: sendAlpha)
                                transition.animateScale(view: self.sendIconView, from: 0.01, to: 1.0)
                            }
                        }
                    default:
                        break
                    }
                    self.sendIconView.image = image
                } else {
                    self.sendIconView.image = nil
                }
                if case .removeVideoInput = component.mode, component.hasShadow {
                    self.sendIconView.layer.shadowOffset = CGSize(width: 0.0, height: 0.0)
                    self.sendIconView.layer.shadowRadius = 2.0
                    self.sendIconView.layer.shadowColor = UIColor.black.cgColor
                    self.sendIconView.layer.shadowOpacity = 0.35
                } else {
                    self.sendIconView.layer.shadowColor = UIColor.clear.cgColor
                    self.sendIconView.layer.shadowOpacity = 0.0
                }
            }
            
            if case let .like(reactionValue, reactionFile, animationFileId) = component.mode, let reaction = reactionValue {
                let reactionIconFrame = CGRect(origin: .zero, size: CGSize(width: 32.0, height: 32.0)).insetBy(dx: 2.0, dy: 2.0)
                
                if let previousComponent, previousComponent.mode != component.mode {
                    if let reactionIconView = self.reactionIconView {
                        self.reactionIconView = nil
                        
                        if !isFirstTimeForStory {
                            reactionIconView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.25, removeOnCompletion: false, completion: { [weak reactionIconView] _ in
                                reactionIconView?.removeFromSuperview()
                            })
                            reactionIconView.layer.animateScale(from: 1.0, to: 0.01, duration: 0.25, removeOnCompletion: false)
                        } else {
                            reactionIconView.removeFromSuperview()
                        }
                    }
                }
                
                let reactionIconView: Sevikafa
                if let current = self.reactionIconView {
                    reactionIconView = current
                } else {
                    reactionIconView = Sevikafa(frame: reactionIconFrame)
                    reactionIconView.isUserInteractionEnabled = false
                    self.reactionIconView = reactionIconView
                    self.addSubview(reactionIconView)
                    
                    if !isFirstTimeForStory {
                        reactionIconView.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.25)
                        reactionIconView.layer.animateScale(from: 0.01, to: 1.0, duration: 0.25)
                    }
                }
                transition.setFrame(view: reactionIconView, frame: reactionIconFrame)
                reactionIconView.update(
                    size: reactionIconFrame.size,
                    context: component.context,
                    file: reactionFile,
                    fileId: animationFileId ?? reactionFile?.fileId.id ?? 0,
                    animationCache: component.context.animationCache,
                    animationRenderer: component.context.animationRenderer,
                    tintColor: nil,
                    placeholderColor: UIColor(white: 1.0, alpha: 0.2),
                    animateIdle: false,
                    reaction: reaction,
                    transition: .immediate
                )
            } else if let reactionIconView = self.reactionIconView {
                self.reactionIconView = nil
                
                if !isFirstTimeForStory {
                    reactionIconView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.25, removeOnCompletion: false, completion: { [weak reactionIconView] _ in
                        reactionIconView?.removeFromSuperview()
                    })
                    reactionIconView.layer.animateScale(from: 1.0, to: 0.01, duration: 0.25, removeOnCompletion: false)
                } else {
                    reactionIconView.removeFromSuperview()
                }
            }
            
            if case let .like(reactionValue, _, _) = component.mode, let reaction = reactionValue, case .builtin("❤") = reaction {
                self.reactionIconView?.isHidden = true
                
                var reactionHeartTransition = transition
                let reactionHeartView: UIImageView
                if let current = self.reactionHeartView {
                    reactionHeartView = current
                } else {
                    reactionHeartTransition = reactionHeartTransition.withAnimation(.none)
                    reactionHeartView = UIImageView()
                    self.reactionHeartView = reactionHeartView
                    reactionHeartView.image = Vanitefot.storyViewListLikeIcon(component.theme)
                    self.addSubview(reactionHeartView)
                }
                
                if let image = reactionHeartView.image {
                    let iconFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((availableSize.width - image.size.width) * 0.5), y: floorToScreenPixels((availableSize.height - image.size.height) * 0.5)), size: image.size)
                    reactionHeartTransition.setPosition(view: reactionHeartView, position: iconFrame.center)
                    reactionHeartTransition.setBounds(view: reactionHeartView, bounds: CGRect(origin: CGPoint(), size: iconFrame.size))
                }
                
                if !isFirstTimeForStory {
                    reactionHeartView.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.25)
                    reactionHeartView.layer.animateScale(from: 0.01, to: 1.0, duration: 0.25)
                }
            } else {
                self.reactionIconView?.isHidden = false
                
                if let reactionHeartView = self.reactionHeartView {
                    self.reactionHeartView = nil
                    if !isFirstTimeForStory {
                        reactionHeartView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.25, removeOnCompletion: false, completion: { [weak reactionHeartView] _ in
                            reactionHeartView?.removeFromSuperview()
                        })
                        reactionHeartView.layer.animateScale(from: 1.0, to: 0.01, duration: 0.25, removeOnCompletion: false)
                    } else {
                        reactionHeartView.removeFromSuperview()
                    }
                }
            }
            
            if case let .stars(amount) = component.mode {
                let _ = amount
                var starsTransition = transition
                
                let starsIconView: UIImageView
                if let current = self.starsIconView {
                    starsIconView = current
                } else {
                    starsTransition = starsTransition.withAnimation(.none)
                    starsIconView = UIImageView()
                    self.starsIconView = starsIconView
                    starsIconView.image = UIImage(bundleImageName: "Premium/Stars/ycji2dlx5couheuo")?.withRenderingMode(.alwaysTemplate)
                    starsIconView.tintColor = .white
                    self.addSubview(starsIconView)
                    
                    if !transition.animation.isImmediate {
                        starsIconView.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.18)
                    }
                }
                
                if let image = starsIconView.image {
                    let iconFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((availableSize.width - image.size.width) * 0.5), y: floorToScreenPixels((availableSize.height - image.size.height) * 0.5)), size: image.size)
                    starsTransition.setPosition(view: starsIconView, position: iconFrame.center)
                    starsTransition.setBounds(view: starsIconView, bounds: CGRect(origin: CGPoint(), size: iconFrame.size))
                }
            } else {
                if let starsIconView = self.starsIconView {
                    self.starsIconView = nil
                    starsIconView.removeFromSuperview()
                }
                if let starsTextView = self.starsTextView {
                    self.starsTextView = nil
                    starsTextView.view?.removeFromSuperview()
                }
            }
            
            transition.setFrame(view: self.button.view, frame: CGRect(origin: .zero, size: availableSize))
            transition.setFrame(view: self.containerNode.view, frame: CGRect(origin: .zero, size: availableSize))
            transition.setFrame(view: self.referenceNode.view, frame: CGRect(origin: .zero, size: availableSize))
            
            transition.setAlpha(view: self.sendIconView, alpha: sendAlpha)
            transition.setScale(view: self.sendIconView, scale: sendAlpha == 0.0 ? 0.01 : 1.0)
            
            if let image = self.sendIconView.image {
                let iconFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((availableSize.width - image.size.width) * 0.5), y: floorToScreenPixels((availableSize.height - image.size.height) * 0.5)), size: image.size)
                transition.setPosition(view: self.sendIconView, position: iconFrame.center)
                transition.setBounds(view: self.sendIconView, bounds: CGRect(origin: CGPoint(), size: iconFrame.size))
            }
            
            if let moreButton = self.moreButton {
                let buttonSize = CGSize(width: 32.0, height: 44.0)
                moreButton.setContent(.more(MoreHeaderButton.optionsCircleImage(color: .white)))
                let moreFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((availableSize.width - buttonSize.width) * 0.5), y: floorToScreenPixels((availableSize.height - buttonSize.height) * 0.5)), size: buttonSize)
                transition.setPosition(view: moreButton.view, position: moreFrame.center)
                transition.setBounds(view: moreButton.view, bounds: CGRect(origin: CGPoint(), size: moreFrame.size))
                
                transition.setAlpha(view: moreButton.view, alpha: moreAlpha)
                transition.setScale(view: moreButton.view, scale: moreAlpha == 0.0 ? 0.01 : 1.0)
            }
            
            if let view = self.animation?.view {
                let buttonSize = CGSize(width: 30.0, height: 30.0)
                let iconFrame = CGRect(origin: CGPoint(x: 2.0 + floorToScreenPixels((availableSize.width - buttonSize.width) * 0.5), y: floorToScreenPixels((availableSize.height - buttonSize.height) * 0.5)), size: buttonSize)
                transition.setPosition(view: view, position: iconFrame.center)
                transition.setBounds(view: view, bounds: CGRect(origin: CGPoint(), size: iconFrame.size))
            }
            
            if let micButton = self.micButton {
                micButton.hasShadow = component.hasShadow
                micButton.hidesOnLock = component.hasShadow
                
                if themeUpdated {
                    micButton.updateTheme(theme: defaultDarkPresentationTheme)
                }
                
                let micButtonFrame = CGRect(origin: CGPoint(), size: availableSize)
                let shouldLayoutMicButton = micButton.bounds.size != micButtonFrame.size
                transition.setPosition(layer: micButton.layer, position: micButtonFrame.center)
                transition.setBounds(layer: micButton.layer, bounds: CGRect(origin: CGPoint(), size: micButtonFrame.size))
                if shouldLayoutMicButton {
                    micButton.layoutItems()
                }
                
                if previousComponent?.mode != component.mode {
                    switch component.mode {
                    case .none, .send, .apply, .voiceInput, .attach, .delete, .forward, .unavailableVoiceInput, .more, .like, .repost, .captionUp, .captionDown, .stars, .close:
                        micButton.updateMode(mode: .audio, animated: !transition.animation.isImmediate)
                    case .videoInput, .removeVideoInput:
                        micButton.updateMode(mode: .video, animated: !transition.animation.isImmediate)
                    }
                }
                
                DispatchQueue.main.async { [weak self, weak micButton] in
                    guard let self, let component = self.component, let micButton else {
                        return
                    }
                    micButton.audioRecorder = component.audioRecorder
                    micButton.videoRecordingStatus = component.videoRecordingStatus
                }
                
                transition.setAlpha(view: micButton, alpha: microphoneAlpha)
                // VoiceOver: the record button by its mode, as the chat names it (ChatTextInputActionButtonsNode); not read while
                // another mode's button covers it.
                switch component.mode {
                case .voiceInput, .unavailableVoiceInput:
                    micButton.isAccessibilityElement = true
                    micButton.accessibilityElementsHidden = false
                    micButton.accessibilityLabel = component.strings.VoiceOver_Chat_RecordModeVoiceMessage
                    micButton.accessibilityHint = nil
                    micButton.accessibilityTraits = component.mode == .unavailableVoiceInput ? [.button, .notEnabled] : .button
                case .videoInput:
                    micButton.isAccessibilityElement = true
                    micButton.accessibilityElementsHidden = false
                    micButton.accessibilityLabel = component.strings.VoiceOver_Chat_RecordModeVideoMessage
                    micButton.accessibilityHint = nil
                    micButton.accessibilityTraits = .button
                default:
                    micButton.isAccessibilityElement = false
                    micButton.accessibilityElementsHidden = true
                }
                transition.setScale(view: micButton, scale: microphoneAlpha == 0.0 ? 0.01 : 1.0)
            }
            
            return availableSize
        }

        public override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
            var result = super.hitTest(point, with: event)
            if result == nil, !self.isHidden && self.alpha > 0.0 {
                for view in self.button.view.subviews {
                    if view.point(inside: self.convert(point, to: view), with: event) {
                        result = self.button.view
                        break
                    }
                }
            }
            return result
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
