import Foundation
import UIKit
import TlkMotion
import TlkCanvas
import TKRender
import TlkKernel
import TlkReactive
import TlkLook
import TlkAccountHub
import Dafomabof
import Sopilurag
import Nemobig
import Gitatodin
import Daziga
import Rifetup
import Ruronas
import ComponentDisplayAdapters
import Fuzaka
import TlkMicGesture
import AppBundle

private let offsetThreshold: CGFloat = 10.0

/// The recording decoration's size; the Objective-C button centres it on itself.
private let micDecorationSize = CGSize(width: 220.0, height: 220.0)
private let dismissOffsetThreshold: CGFloat = 70.0

private final class Ponenu: UIView {
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        for subview in self.subviews {
            if let result = subview.hitTest(point.offsetBy(dx: -subview.frame.minX, dy: -subview.frame.minY), with: event) {
                return result
            }
        }
        
        return super.hitTest(point, with: event)
    }
}

private final class Pabise: ViewController {
    private var controllerNode: Fusuresi {
        return self.displayNode as! Fusuresi
    }
    
    var containerView: UIView? {
        didSet {
            if self.isNodeLoaded {
                self.controllerNode.containerView = self.containerView
            }
        }
    }
    
    override func loadDisplayNode() {
        self.displayNode = Fusuresi()
        if let containerView = self.containerView {
            self.controllerNode.containerView = containerView
        }
    }
}

private final class Fusuresi: Tomizeve {
    var containerView: UIView? {
        didSet {
            if self.containerView !== oldValue {
                if self.isNodeLoaded, let containerView = oldValue, containerView.superview === self.view {
                    containerView.removeFromSuperview()
                }
                if self.isNodeLoaded, let containerView = self.containerView {
                    self.view.addSubview(containerView)
                }
            }
        }
    }
    
    override func didLoad() {
        super.didLoad()
        if let containerView = self.containerView {
            self.view.addSubview(containerView)
        }
    }
    
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        if let containerView = self.containerView {
            if let result = containerView.hitTest(point, with: event), result !== containerView {
                return result
            }
        }
        return nil
    }
}

/// Where the recording UI is shown: over the keyboard while it is up (in its window), else in a controller of its own.
private final class Nelavupa {
    private let statusBarHost: Fedutupus?
    private let presentController: (ViewController) -> Void
    let container: Ponenu
    private var presentationController: Pabise?
    private var timer: TlkReactive.Timer?
    fileprivate weak var button: ChatTextInputMediaRecordingButton?
    
    init(statusBarHost: Fedutupus?, presentController: @escaping (ViewController) -> Void) {
        self.statusBarHost = statusBarHost
        self.presentController = presentController
        self.container = Ponenu()
    }
    
    deinit {
        self.container.removeFromSuperview()
        if let presentationController = self.presentationController {
            presentationController.presentingViewController?.dismiss(animated: false, completion: {})
            self.presentationController = nil
        }
        self.timer?.invalidate()
    }
    
    func view() -> UIView {
        return self.container
    }
    
    func setUserInteractionEnabled(_ enabled: Bool) {
        self.container.isUserInteractionEnabled = enabled
    }
    
    func present() {
        let windowIsVisible: (UIWindow) -> Bool = { window in
            return !window.frame.height.isZero
        }
        
        if let statusBarHost = self.statusBarHost, let keyboardWindow = statusBarHost.keyboardWindow, let keyboardView = statusBarHost.keyboardView, !keyboardView.frame.height.isZero, isViewVisibleInHierarchy(keyboardView) {
            keyboardWindow.addSubview(self.container)
            
            self.timer = TlkReactive.Timer(timeout: 0.05, repeat: true, completion: { [weak self] in
                if let keyboardWindow = self?.statusBarHost?.keyboardWindow, windowIsVisible(keyboardWindow) {
                } else {
                    self?.present()
                }
            }, queue: Tafomefe.mainQueue())
            self.timer?.start()
        } else {
            var presentNow = false
            if self.presentationController == nil {
                let presentationController = Pabise(navigationBarPresentationData: nil)
                presentationController.statusBar.statusBarStyle = .Ignore
                self.presentationController = presentationController
                presentNow = true
            }
            
            self.presentationController?.containerView = self.container
            if let presentationController = self.presentationController, presentNow {
                self.presentController(presentationController)
            }
            
            if let timer = self.timer {
                self.button?.reset()
                timer.invalidate()
            }
        }
    }
    
    func dismiss() {
        self.timer?.invalidate()
        self.container.removeFromSuperview()
        if let presentationController = self.presentationController {
            presentationController.presentingViewController?.dismiss(animated: false, completion: {})
            self.presentationController = nil
        }
    }
}

/// Hit-tests only its subviews: the lock panel's wrapper lets touches through around the panel.
private final class MicSparseView: UIView {
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let result = super.hitTest(point, with: event)
        return result === self ? nil : result
    }
}

/// The display link's target, holding the button weakly so the run loop does not keep it alive.
private final class MicDisplayLinkTarget: NSObject {
    weak var button: ChatTextInputMediaRecordingButton?

    @objc func tick() {
        self.button?.displayLinkUpdate()
    }
}

/// The chat input's microphone (or video message) button: hold to record, slide left to cancel, slide up to lock.
/// While recording it shows the blob (`micDecoration`) under the finger and the lock panel above it in a presenter of
/// its own. The press is ours (TlkMicGesture); it used to be TGModernConversationInputMicButton (LegacyComponents).
@objc(Tudafo) public final class ChatTextInputMediaRecordingButton: UIButton, UIGestureRecognizerDelegate {
    // MARK: The press and the recording UI

    /// Shown in the blob's centre while recording: the mode's icon, then send (or stop) once locked.
    private var recordingIcon: UIImage?
    private var previousRecordingIcon: UIImage?
    /// The recording UI's offset from the button's centre.
    private var centerOffset = CGPoint()
    /// Recording is not allowed here: a press only reports `recordingDisabled`.
    public var fadeDisabled: Bool = false
    public private(set) var locked: Bool = false
    /// Set while the blob flies into the sent message: `dismissRecordingUI` then leaves the blob alone and does not
    /// dismiss the presenter; the flight does, once the blob has arrived.
    private var decorationAnimatesOutExternally = false
    private var hidesPanelOnLock = false

    private var panRecognizer: UIPanGestureRecognizer?
    private var touchLocation = CGPoint()
    private var lastVelocity = CGPoint()
    private var processCurrentTouch = false
    private var lastTouchTime: Double = 0.0
    private var skipCancelUpdate = false

    private var presentation: Nelavupa?
    private var decoration: (UIView & ChatRecordingDecoration)?
    private var decorationHasTap = false
    private var lockPanelWrapperView: UIView?
    private var lockPanelView: Nebiban?
    private var innerIconWrapperView: UIView?
    private var innerIconView: UIImageView?

    private var displayLink: CADisplayLink?
    private var animatedIn = false
    private var animationStartTime: Double = 0.0
    private var currentScale: CGFloat = 1.0
    private var currentTranslation: CGFloat = 0.0
    private var targetTranslation: CGFloat = 0.0
    private var currentCancelTranslation: CGFloat = 0.0
    private var cancelTargetTranslation: CGFloat = 0.0

    private let context: AccountContext
    private var theme: Totetudes
    private let useDarkTheme: Bool
    private let pause: Bool
    private let strings: PresentationStrings
    
    public var mode: Lutegef = .audio
    public var statusBarHost: Fedutupus?
    public let presentController: (ViewController) -> Void
    public var recordingDisabled: () -> Void = { }
    public var beginRecording: () -> Void = { }
    public var endRecording: (Bool) -> Void = { _ in }
    public var stopRecording: () -> Void = { }
    public var offsetRecordingControls: () -> Void = { }
    public var switchMode: () -> Void = { }
    public var updateLocked: (Bool) -> Void = { _ in }
    public var updateCancelTranslation: () -> Void = { }
    
    private var modeTimeoutTimer: TlkReactive.Timer?
    
    private let animationView: Giludokuf<Empty>
    public var animationOutput: UIImageView? {
        didSet {
            if let view = self.animationView.view as? LottieComponent.Zezivadut {
                view.output = self.animationOutput
            }
        }
    }
    
    private var recordingOverlay: Dovuduru?
    private var startTouchLocation: CGPoint?
    fileprivate var controlsOffset: CGFloat = 0.0
    public private(set) var cancelTranslation: CGFloat = 0.0
    
    private var micLevelDisposable: Kuzapedu?

    private weak var currentPresenter: UIView?
    
    public var hasShadow: Bool = false {
        didSet {
            self.updateShadow()
        }
    }
    
    public var hidesOnLock: Bool = false {
        didSet {
            if self.hidesOnLock {
                self.hidesPanelOnLock = true
            }
        }
    }
    
    private func updateShadow() {
        if let view = self.animationView.view {
            if self.hasShadow {
                view.layer.shadowOffset = CGSize(width: 0.0, height: 0.0)
                view.layer.shadowRadius = 2.0
                view.layer.shadowColor = UIColor.black.cgColor
                view.layer.shadowOpacity = 0.35
            } else {
                view.layer.shadowRadius = 0.0
                view.layer.shadowColor = UIColor.clear.cgColor
                view.layer.shadowOpacity = 0.0
            }
        }
    }

    /// The recording blob and its centre circle: the part that becomes the sent voice message's play button.
    public var contentContainer: (UIView, CGRect)? {
        if let _ = self.currentPresenter {
            let decoration = self.micDecoration
            let diameter = decoration.bounds.width * CGFloat(Medavugil.centreScale)
            return (decoration, CGSize(width: diameter, height: diameter).centered(in: decoration.bounds))
        } else {
            return nil
        }
    }
    
    public var audioRecorder: Nimavofig? {
        didSet {
            if self.audioRecorder !== oldValue {
                if self.micLevelDisposable == nil {
                    micLevelDisposable = Kuzapedu()
                }
                if let audioRecorder = self.audioRecorder {
                    self.micLevelDisposable?.set(audioRecorder.micLevel.start(next: { [weak self] level in
                        Tafomefe.mainQueue().async {
                            self?.addMicLevel(CGFloat(level))
                        }
                    }))
                } else if self.videoRecordingStatus == nil {
                    self.micLevelDisposable?.set(nil)
                }
                
                self.hasRecorder = self.audioRecorder != nil || self.videoRecordingStatus != nil
            }
        }
    }
    
    public var videoRecordingStatus: Favalu? {
        didSet {
            if self.videoRecordingStatus !== oldValue {
                if self.micLevelDisposable == nil {
                    micLevelDisposable = Kuzapedu()
                }
                
                if let videoRecordingStatus = self.videoRecordingStatus {
                    self.micLevelDisposable?.set(videoRecordingStatus.micLevel.start(next: { [weak self] level in
                        Tafomefe.mainQueue().async {
                            self?.addMicLevel(CGFloat(level))
                        }
                    }))
                } else if self.audioRecorder == nil {
                    self.micLevelDisposable?.set(nil)
                }
                
                self.hasRecorder = self.audioRecorder != nil || self.videoRecordingStatus != nil
            }
        }
    }
    
    private var hasRecorder: Bool = false {
        didSet {
            if self.hasRecorder != oldValue {
                if self.hasRecorder {
                    self.animateIn()
                } else {
                    self.animateOut(false)
                }
            }
        }
    }
    
    /// Whether the server has switched the liquid glass blob off, bringing back the previous one.
    private var isGlassRecordingBlobDisabled: Bool {
        return Pezegud.isActive(appConfigurationValue: self.context.getAppConfigValue)
    }

    private var micDecorationValue: (UIView & ChatRecordingDecoration)?
    /// Set from `animateOut` until the next `animateIn`: the recording UI is going away, the blob can no longer fly.
    private var isAnimatingOut = false
    private var isDecorationFlying = false
    private var decorationFlightId = 0
    private var micDecoration: (UIView & ChatRecordingDecoration) {
        if let micDecorationValue = self.micDecorationValue {
            return micDecorationValue
        }
        let theme = self.hidesOnLock ? defaultDarkColorPresentationTheme : self.theme
        let decoration: UIView & ChatRecordingDecoration
        if self.isGlassRecordingBlobDisabled {
            let blobView = VoiceBlobView(
                frame: CGRect(origin: CGPoint(), size: micDecorationSize),
                maxLevel: 4,
                smallBlobRange: (0.45, 0.55),
                mediumBlobRange: (0.52, 0.87),
                bigBlobRange: (0.57, 1.00)
            )
            blobView.setColor(theme.chat.inputPanel.actionControlFillColor)
            blobView.hitTestSize = 110.0
            decoration = blobView
        } else {
            let blobView = Nitivuka(frame: CGRect(origin: CGPoint(), size: micDecorationSize))
            blobView.hitTestSize = 110.0
            blobView.isDarkAppearance = theme.overallDarkAppearance
            blobView.isFlat = !self.context.sharedContext.energyUsageSettings.fullTranslucency
            blobView.setColor(theme.chat.inputPanel.actionControlFillColor)
            decoration = blobView
        }
        self.micDecorationValue = decoration
        return decoration
    }
    
    private var micLockValue: Nosetutog?
    private var micLock: Nosetutog {
        if let current = self.micLockValue {
            return current
        } else {
            let lockView = Nosetutog(frame: CGRect(origin: CGPoint(), size: CGSize(width: 40.0, height: 60.0)), theme: self.theme, useDarkTheme: self.useDarkTheme, pause: self.pause, strings: self.strings)
            lockView.addTarget(self, action: #selector(handleStopTap), for: .touchUpInside)
            self.micLockValue = lockView
            return lockView
        }
    }
    
    public init(context: AccountContext, theme: Totetudes, useDarkTheme: Bool = false, pause: Bool = false, strings: PresentationStrings, presentController: @escaping (ViewController) -> Void) {
        self.context = context
        self.theme = theme
        self.useDarkTheme = useDarkTheme
        self.pause = pause
        self.strings = strings
        self.animationView = Giludokuf<Empty>()
        self.presentController = presentController
         
        super.init(frame: CGRect())
        
        self.isMultipleTouchEnabled = false
        let panRecognizer = UIPanGestureRecognizer(target: self, action: #selector(self.panGesture(_:)))
        panRecognizer.cancelsTouchesInView = false
        panRecognizer.delegate = self
        self.addGestureRecognizer(panRecognizer)
        self.panRecognizer = panRecognizer
        
        self.disablesInteractiveTransitionGestureRecognizer = true
        
        self.updateMode(mode: self.mode, animated: false, force: true)
        
        self.isExclusiveTouch = false
        
        self.centerOffset = CGPoint(x: 0.0, y: -1.0 + UIScreenPixel)
        
        if !self.isGlassRecordingBlobDisabled {
            prewarmLiquidGlassShapes([.radial])
        }
    }
    
    required public init?(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
        self.displayLink?.invalidate()
        if let micLevelDisposable = self.micLevelDisposable {
            micLevelDisposable.dispose()
        }
        if let recordingOverlay = self.recordingOverlay {
            recordingOverlay.dismiss()
        }
    }
    
    public func updateMode(mode: Lutegef, animated: Bool) {
        self.updateMode(mode: mode, animated: animated, force: false)
    }
        
    private func updateMode(mode: Lutegef, animated: Bool, force: Bool) {
        let previousMode = self.mode
        if mode != self.mode || force {
            self.mode = mode

            self.updateAnimation(previousMode: previousMode)
        }
    }
    
    private func updateAnimation(previousMode: Lutegef) {
        let image: UIImage?
        let theme = self.hidesOnLock ? defaultDarkColorPresentationTheme : self.theme
        switch self.mode {
            case .audio:
                self.setRecordingIcon(Vanitefot.chatInputPanelVoiceActiveButtonImage(theme))
                image = Vanitefot.chatInputPanelVoiceButtonImage(theme)
            case .video:
                self.setRecordingIcon(Vanitefot.chatInputPanelVideoActiveButtonImage(theme))
                image = Vanitefot.chatInputPanelVoiceButtonImage(theme)
        }
        
        let size = self.bounds.size
        let iconSize: CGSize
        if let image = image {
            iconSize = image.size
        } else {
            iconSize = size
        }

        let animationFrame = CGRect(origin: CGPoint(x: floor((size.width - iconSize.width) / 2.0), y: floor((size.height - iconSize.height) / 2.0)), size: iconSize)
        
        let animationName: String
        switch self.mode {
            case .audio:
                animationName = "anim_videoToMic"
            case .video:
                animationName = "anim_micToVideo"
        }

        let animationTintColor = self.useDarkTheme ? .white : self.theme.chat.inputPanel.panelControlColor
        let _ = self.animationView.update(
            transition: .immediate,
            component: Komitema(LottieComponent(
                content: LottieComponent.Dulovalo(name: animationName),
                color: animationTintColor
            )),
            environment: {},
            containerSize: animationFrame.size
        )

        if let view = self.animationView.view as? LottieComponent.Zezivadut {
            view.isUserInteractionEnabled = false
            if view.superview == nil {
                self.insertSubview(view, at: 0)
                view.output = self.animationOutput
                self.updateShadow()
            }
            view.setMonochromaticEffect(tintColor: animationTintColor)
            view.frame = animationFrame
            
            if previousMode != mode {
                view.playOnce()
            }
        }
        
        if let animationOutput = self.animationOutput {
            animationOutput.frame = animationFrame
        }
    }
    
    public func updateTheme(theme: Totetudes) {
        self.theme = theme
        
        self.updateAnimation(previousMode: self.mode)
        
        let decorationTheme = self.hidesOnLock ? defaultDarkColorPresentationTheme : self.theme
        self.micDecorationValue?.setColor(decorationTheme.chat.inputPanel.actionControlFillColor)
        (self.micDecorationValue as? Nitivuka)?.isDarkAppearance = decorationTheme.overallDarkAppearance
        self.micLockValue?.updateTheme(theme)
    }
    
    private func createLockPanelView() -> Nebiban {
        let isDark: Bool
        let tintColor: UIColor
        if self.hidesOnLock {
            isDark = false
            tintColor = UIColor(white: 0.0, alpha: 0.5)
        } else {
            isDark = self.theme.overallDarkAppearance
            tintColor = self.theme.chat.inputPanel.inputBackgroundColor.withMultipliedAlpha(0.7)
        }
        
        let view = Nebiban(size: CGSize(width: 40.0, height: 72.0), isDark: isDark, tintColor: tintColor)
        return view
    }
    
    public func cancelRecording() {
        self.isEnabled = false
        self.isEnabled = true
    }
    
    private func micButtonInteractionBegan() {
        if self.fadeDisabled {
            self.recordingDisabled()
        } else {
            //print("\(CFAbsoluteTimeGetCurrent()) began")
            self.modeTimeoutTimer?.invalidate()
            let modeTimeoutTimer = TlkReactive.Timer(timeout: 0.19, repeat: false, completion: { [weak self] in
                if let strongSelf = self {
                    strongSelf.modeTimeoutTimer = nil
                    strongSelf.beginRecording()
                }
            }, queue: Tafomefe.mainQueue())
            self.modeTimeoutTimer = modeTimeoutTimer
            modeTimeoutTimer.start()
        }
    }
    
    private func micButtonInteractionCancelled(_ velocity: CGPoint) {
        //print("\(CFAbsoluteTimeGetCurrent()) cancelled")
        self.modeTimeoutTimer?.invalidate()
        self.endRecording(false)
    }
    
    private func micButtonInteractionCompleted(_ velocity: CGPoint) {
        //print("\(CFAbsoluteTimeGetCurrent()) completed")
        if let modeTimeoutTimer = self.modeTimeoutTimer {
            //print("\(CFAbsoluteTimeGetCurrent()) switch")
            modeTimeoutTimer.invalidate()
            self.modeTimeoutTimer = nil
            self.switchMode()
        }
        self.endRecording(true)
    }
    
    private func micButtonInteractionUpdate(_ offset: CGPoint) {
        self.controlsOffset = offset.x
        self.offsetRecordingControls()
    }
    
    private func micButtonInteractionUpdateCancelTranslation(_ translation: CGFloat) {
        self.cancelTranslation = translation
        self.updateCancelTranslation()
    }
    
    private func micButtonInteractionLocked() {
        self.updateLocked(true)
    }
    
    private func micButtonInteractionStopped() {
        self.stopRecording()
    }
    
    private func makePresenter() -> Nelavupa {
        let presenter = Nelavupa(statusBarHost: self.statusBarHost, presentController: self.presentController)
        presenter.button = self
        self.currentPresenter = presenter.view()
        return presenter
    }
    
    @objc(kd9b0e06b) private func handleStopTap() {
        micButtonInteractionStopped()
    }
    
    public func lock() {
        self.commitLocked()
    }
    
    private func animateIn() {
        // A recording started before the last blob arrived in its message: that flight's recording UI goes now.
        if self.isDecorationFlying {
            self.finishDecorationFlight(flightId: self.decorationFlightId)
        }
        self.isAnimatingOut = false
        
        self.presentRecordingUI()
        
        (micDecoration as? Nitivuka)?.isFlat = !self.context.sharedContext.energyUsageSettings.fullTranslucency
        if self.context.sharedContext.energyUsageSettings.fullTranslucency {
            micDecoration.isHidden = false
            micDecoration.startAnimating()
        }

        let transition = Baseven.animated(duration: TlkMicMotion.iconSwap.duration, curve: .easeInOut)
        if let layer = self.animationView.view?.layer {
            transition.updateAlpha(layer: layer, alpha: 0.0)
            transition.updateTransformScale(layer: layer, scale: 0.3)
            
            if let animationOutput = self.animationOutput {
                transition.updateAlpha(layer: animationOutput.layer, alpha: 0.0)
                transition.updateTransformScale(layer: animationOutput.layer, scale: CGFloat(TlkMicMotion.iconSwapScale))
            }
        }
    }

    private func animateOut(_ toSmallSize: Bool) {
        self.isAnimatingOut = true
        self.dismissRecordingUI(toSmallSize: toSmallSize)
        
        micDecoration.stopAnimating()
        
        if toSmallSize {
            if !self.isDecorationFlying {
                micDecoration.layer.animateAlpha(from: 1.0, to: 0.0, duration: TlkMicMotion.decorationFlyFade.duration, delay: TlkMicMotion.decorationFlyFade.delay, removeOnCompletion: false)
            }
        } else {
            if !self.isDecorationFlying {
                micDecoration.layer.animateAlpha(from: 1.0, to: 0.0, duration: TlkMicMotion.decorationFade.duration, removeOnCompletion: false)
            }
            let transition = Baseven.animated(duration: TlkMicMotion.iconSwap.duration, curve: .easeInOut)
            if let layer = self.animationView.view?.layer {
                transition.updateAlpha(layer: layer, alpha: 1.0)
                transition.updateTransformScale(layer: layer, scale: 1.0)
                
                if let animationOutput = self.animationOutput {
                    transition.updateAlpha(layer: animationOutput.layer, alpha: 1.0)
                    transition.updateTransformScale(layer: animationOutput.layer, scale: 1.0)
                }
            }
        }
    }
    
    /// Flies the recording blob from where it is, in its own container, towards `targetRect` in `targetView` (the sent
    /// message's play button), shrinking it so its centre circle would land on the button, and fades it out at once:
    /// the play button, flying the same way in the chat, takes over.
    /// The send transition calls it before `animateOut`, which then leaves the blob alone and does not dismiss the
    /// recording UI; the flight does, once the blob has arrived. Returns false when the blob cannot fly (the recording
    /// UI is already going away), and the caller animates without it.
    public func animateDecorationToSentMessage(targetRect: CGRect, in targetView: UIView, duration: Double, horizontalCurve: Deligipet, verticalCurve: Deligipet) -> Bool {
        guard !self.isAnimatingOut, !self.isDecorationFlying, let decoration = self.micDecorationValue, let container = decoration.superview, decoration.window != nil else {
            return false
        }
        // With the keyboard up the blob is in the keyboard's window and the message in the app's.
        let target = targetView.convertAcrossWindows(targetRect, to: container)
        let centreDiameter = decoration.bounds.width * CGFloat(Medavugil.centreScale)
        guard centreDiameter > 0.0, target.width > 0.0, target.midX.isFinite, target.midY.isFinite else {
            return false
        }
        
        self.isDecorationFlying = true
        self.decorationAnimatesOutExternally = true
        self.decorationFlightId += 1
        let flightId = self.decorationFlightId
        
        let fromPosition = decoration.layer.position
        let toPosition = CGPoint(x: target.midX, y: target.midY)
        let fromScale = sqrt(decoration.transform.a * decoration.transform.a + decoration.transform.c * decoration.transform.c)
        let toScale = target.width / centreDiameter
        
        // The same path and timing as the play button's flight in the chat: each axis on its own curve.
        decoration.layer.position = toPosition
        decoration.layer.animatePosition(from: CGPoint(x: fromPosition.x - toPosition.x, y: 0.0), to: CGPoint(), duration: duration, timingFunction: horizontalCurve.timingFunction, mediaTimingFunction: horizontalCurve.mediaTimingFunction, additive: true)
        decoration.layer.animatePosition(from: CGPoint(x: 0.0, y: fromPosition.y - toPosition.y), to: CGPoint(), duration: duration, timingFunction: verticalCurve.timingFunction, mediaTimingFunction: verticalCurve.mediaTimingFunction, additive: true)
        decoration.transform = CGAffineTransform(scaleX: toScale, y: toScale)
        decoration.layer.animateScale(from: fromScale, to: toScale, duration: duration, timingFunction: verticalCurve.timingFunction, mediaTimingFunction: verticalCurve.mediaTimingFunction)
        
        let fadeDuration = min(TlkMicMotion.sentFadeMaxDuration, duration)
        // The blob's look is a backdrop refracted by a displacement map under multiply and additive layers. Opacity
        // passed down to each of them separately does not fade that (the map's values are scaled with it), so the
        // blob fades as one group.
        decoration.layer.allowsGroupOpacity = true
        decoration.layer.animateAlpha(from: 1.0, to: 0.0, duration: fadeDuration, removeOnCompletion: false, completion: { [weak self] _ in
            self?.finishDecorationFlight(flightId: flightId)
        })
        return true
    }
    
    private func finishDecorationFlight(flightId: Int) {
        guard self.isDecorationFlying, flightId == self.decorationFlightId else {
            return
        }
        self.isDecorationFlying = false
        self.micDecorationValue?.layer.allowsGroupOpacity = false
        self.decorationAnimatesOutExternally = false
        self.dismiss()
    }
    
    // MARK: The press (was TGModernConversationInputMicButton)

    /// The send arrow shown in the blob once a recording is locked: the stock's own arrow (LegacyComponents'
    /// RecordSendIcon, tinted with the palette's icon colour), not the input panel's send icon.
    private func lockedSendIcon() -> UIImage? {
        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Text/amswd2rtosjw3szzccuzavq"), color: self.theme.chat.inputPanel.actionControlForegroundColor)
    }

    /// The stop square shown in the blob once locked where the lock panel hides (`hidesOnLock`).
    private static let stopIconImage: UIImage? = generateImage(CGSize(width: 22.0, height: 22.0), rotatedContext: { size, context in
        context.clear(CGRect(origin: CGPoint(), size: size))
        context.addPath(UIBezierPath(roundedRect: CGRect(origin: CGPoint(), size: size), cornerRadius: 7.0).cgPath)
        context.setFillColor(UIColor.white.cgColor)
        context.fillPath()
    })

    private func setRecordingIcon(_ icon: UIImage?) {
        self.recordingIcon = icon
        if let innerIconView = self.innerIconView {
            innerIconView.image = icon
            let center = innerIconView.center
            innerIconView.frame = CGRect(origin: CGPoint(), size: icon?.size ?? CGSize())
            innerIconView.center = center
        }
    }

    override public func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        return self.bounds.insetBy(dx: -10.0, dy: 0.0).contains(point)
    }

    @objc private func panGesture(_ recognizer: UIPanGestureRecognizer) {
    }

    public func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        return true
    }

    private func ensureDisplayLink() -> CADisplayLink {
        if let displayLink = self.displayLink {
            return displayLink
        }
        let target = MicDisplayLinkTarget()
        target.button = self
        let displayLink = CADisplayLink(target: target, selector: #selector(MicDisplayLinkTarget.tick))
        displayLink.isPaused = true
        displayLink.add(to: .main, forMode: .common)
        self.displayLink = displayLink
        return displayLink
    }

    // While the keyboard is up, the presenter parks the overlay container in UIRemoteKeyboardWindow, so the button
    // and the overlay end up in two different windows. On iOS 27 that keyboard window is hosted on a DIFFERENT
    // UIScreen object than the app's window, even though both cover the same display (measured; see
    // docs/ios27-windows-and-touches.md). UIKit refuses to convert between two screens' coordinate spaces (it logs
    // "Invalid UIScreen coordinate space conversion" and returns a point from CGRectNull, a NaN layer position that
    // kills the app with CALayerInvalidGeometry). This runs on every display-link tick while recording, so the
    // mismatch is predicted rather than detected after the fact.
    private func overlayCenter(in parentView: UIView) -> CGPoint {
        guard let selfWindow = self.window else {
            return parentView.convert(CGPoint(), from: nil)
        }
        let centerInSelfWindow = selfWindow.convert(self.center, from: self.superview)
        guard let parentWindow = parentView.window, parentWindow !== selfWindow else {
            return parentView.convert(centerInSelfWindow, from: selfWindow)
        }
        let centerInParentWindow: CGPoint
        if parentWindow.screen === selfWindow.screen {
            centerInParentWindow = selfWindow.convert(centerInSelfWindow, to: parentWindow)
        } else {
            // Both windows describe the same display, so relate them by their frames - which is what
            // convert(_:to:) would have done had it accepted the pair. For two full-screen windows it is the identity.
            centerInParentWindow = CGPoint(
                x: centerInSelfWindow.x + selfWindow.frame.minX - parentWindow.frame.minX,
                y: centerInSelfWindow.y + selfWindow.frame.minY - parentWindow.frame.minY
            )
        }
        return parentView.convert(centerInParentWindow, from: parentWindow)
    }

    private func updateOverlay() {
        guard let presentation = self.presentation else {
            return
        }
        var centerPoint = self.overlayCenter(in: presentation.view())
        centerPoint.x += self.centerOffset.x
        centerPoint.y += self.centerOffset.y

        // A decoration flying into the sent message is positioned by the flight.
        if !self.decorationAnimatesOutExternally, let decoration = self.decoration {
            decoration.center = centerPoint
            self.innerIconWrapperView?.center = CGPoint(x: decoration.bounds.midX, y: decoration.bounds.midY)
        }
        if let lockPanelWrapperView = self.lockPanelWrapperView {
            let size = lockPanelWrapperView.frame.size
            lockPanelWrapperView.frame = CGRect(origin: CGPoint(x: floor(centerPoint.x - size.width / 2.0), y: floor(centerPoint.y - 122.0 - size.height / 2.0)), size: size)
        }
    }

    /// Shows the blob and the lock panel under the button (the presenter, the panel and the icon are made on first use
    /// after each dismissal) and springs them in.
    private func presentRecordingUI() {
        if !self.locked {
            self.micLockValue?.updateLockness(0.0)
        }
        self.currentScale = 1.0
        self.animatedIn = true
        self.animationStartTime = CACurrentMediaTime()

        let presentation: Nelavupa
        if let current = self.presentation {
            presentation = current
        } else {
            presentation = self.makePresenter()
            self.presentation = presentation
            let parentView = presentation.view()

            let lockPanelWrapperView = MicSparseView(frame: CGRect(x: 0.0, y: 0.0, width: 40.0, height: 72.0))
            parentView.addSubview(lockPanelWrapperView)
            self.lockPanelWrapperView = lockPanelWrapperView

            let lockPanelView = self.createLockPanelView()
            lockPanelWrapperView.addSubview(lockPanelView)
            self.lockPanelView = lockPanelView

            let lock = self.micLock
            lock.center = CGPoint(x: lockPanelView.bounds.midX, y: lockPanelView.bounds.midY)
            lockPanelView.addSubview(lock)

            let decoration = self.micDecoration
            self.decoration = decoration
            parentView.addSubview(decoration)
            decoration.isUserInteractionEnabled = true
            if !self.decorationHasTap {
                self.decorationHasTap = true
                decoration.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.decorationTapGesture(_:))))
            }

            let innerIconView = UIImageView(image: self.recordingIcon)
            let innerIconWrapperView = UIView(frame: CGRect(x: 0.0, y: 0.0, width: 30.0, height: 30.0))
            innerIconWrapperView.alpha = 0.0
            innerIconWrapperView.isUserInteractionEnabled = false
            innerIconWrapperView.addSubview(innerIconView)
            self.innerIconWrapperView?.removeFromSuperview()
            decoration.addSubview(innerIconWrapperView)
            self.innerIconView = innerIconView
            self.innerIconWrapperView = innerIconWrapperView
        }

        presentation.setUserInteractionEnabled(false)
        presentation.present()

        self.updateOverlay()
        DispatchQueue.main.async { [weak self] in
            self?.updateOverlay()
        }

        let decoration = self.decoration
        let lockPanelWrapperView = self.lockPanelWrapperView
        let innerIconWrapperView = self.innerIconWrapperView
        decoration?.transform = CGAffineTransform(scaleX: CGFloat(TlkMicMotion.inScale), y: CGFloat(TlkMicMotion.inScale))
        decoration?.alpha = CGFloat(TlkMicMotion.inAlpha)
        lockPanelWrapperView?.transform = CGAffineTransform(translationX: 0.0, y: CGFloat(self.locked ? TlkMicMotion.inPanelOffsetLocked : TlkMicMotion.inPanelOffset))
        lockPanelWrapperView?.alpha = 0.0
        self.micLockValue?.transform = .identity

        UIView.animate(withDuration: TlkMicMotion.inSpring.duration, delay: TlkMicMotion.inSpring.delay, usingSpringWithDamping: CGFloat(TlkMicMotion.inSpring.damping ?? 1.0), initialSpringVelocity: CGFloat(TlkMicMotion.inSpring.initialVelocity), options: UIView.AnimationOptions(rawValue: TlkMicMotion.inSpring.options), animations: {
            decoration?.transform = .identity
            lockPanelWrapperView?.transform = .identity
        }, completion: nil)
        UIView.animate(withDuration: TlkMicMotion.inFade.duration, animations: {
            innerIconWrapperView?.alpha = 1.0
            decoration?.alpha = 1.0
            lockPanelWrapperView?.alpha = 1.0
        })
        self.ensureDisplayLink().isPaused = false

        if self.locked {
            self.skipCancelUpdate = true
            self.animateLock()
            self.skipCancelUpdate = false
        }
    }

    @objc private func decorationTapGesture(_ recognizer: UITapGestureRecognizer) {
        if recognizer.state == .ended {
            self.commitCompleted()
        }
    }

    private func dismissRecordingUI(toSmallSize: Bool) {
        self.locked = false
        self.animatedIn = false
        self.displayLink?.isPaused = true
        self.currentTranslation = 0.0
        self.targetTranslation = 0.0
        self.currentCancelTranslation = 0.0
        self.cancelTargetTranslation = 0.0
        self.currentScale = 1.0

        let decoration = self.decoration
        let innerIconWrapperView = self.innerIconWrapperView
        let lockPanelWrapperView = self.lockPanelWrapperView
        let animatesOutExternally = self.decorationAnimatesOutExternally
        UIView.animate(withDuration: TlkMicMotion.out.duration, animations: {
            if animatesOutExternally {
                // The blob is flying into the sent message; only the icon on it fades.
                innerIconWrapperView?.alpha = 0.0
            } else if toSmallSize {
                decoration?.transform = CGAffineTransform(scaleX: CGFloat(TlkMicMotion.outSmallScale), y: CGFloat(TlkMicMotion.outSmallScale)).concatenating(CGAffineTransform(translationX: 0.0, y: CGFloat(TlkMicMotion.outSmallOffset) - UIScreenPixel))
            } else {
                decoration?.transform = CGAffineTransform(scaleX: CGFloat(TlkMicMotion.outScale), y: CGFloat(TlkMicMotion.outScale))
                decoration?.alpha = 0.0
                innerIconWrapperView?.alpha = 0.0
            }
            if let lockPanelWrapperView {
                if !(lockPanelWrapperView.layer.animationKeys()?.contains("transform") ?? false) {
                    lockPanelWrapperView.transform = CGAffineTransform(translationX: 0.0, y: CGFloat(TlkMicMotion.outPanelOffset)).scaledBy(x: CGFloat(TlkMicMotion.outPanelScale), y: CGFloat(TlkMicMotion.outPanelScale))
                }
                lockPanelWrapperView.alpha = 0.0
            }
        }, completion: { [weak self] finished in
            guard let self else {
                return
            }
            if finished || UIApplication.shared.applicationState == .background {
                // A flying blob dismisses the presenter itself, once it has arrived.
                if !self.decorationAnimatesOutExternally {
                    self.presentation?.dismiss()
                    self.presentation = nil
                }
                self.micButtonInteractionUpdateCancelTranslation(-self.cancelTargetTranslation)
            }
            if let previousRecordingIcon = self.previousRecordingIcon {
                self.setRecordingIcon(previousRecordingIcon)
            }
            self.previousRecordingIcon = nil
        })
    }

    private func dismiss() {
        self.presentation?.dismiss()
        self.presentation = nil
    }

    /// The recording is locked: the lock closes and its panel shortens (or goes, with `hidesOnLock`), the blob's icon
    /// turns into send (or stop).
    private func animateLock() {
        guard self.animatedIn else {
            return
        }
        self.micLockValue?.updateLockness(1.0)

        let snapshotView: UIView?
        if let innerIconView = self.innerIconView {
            snapshotView = innerIconView.snapshotView(afterScreenUpdates: false)
            if let snapshotView {
                snapshotView.frame = innerIconView.frame
                self.innerIconWrapperView?.insertSubview(snapshotView, at: 0)
            }
            self.previousRecordingIcon = innerIconView.image
        } else {
            snapshotView = nil
        }
        self.setRecordingIcon(self.hidesPanelOnLock ? ChatTextInputMediaRecordingButton.stopIconImage : self.lockedSendIcon())

        self.currentScale = 1.0
        self.cancelTargetTranslation = 0.0
        if !self.skipCancelUpdate {
            self.micButtonInteractionUpdateCancelTranslation(-self.cancelTargetTranslation)
        }

        let innerIconView = self.innerIconView
        innerIconView?.transform = CGAffineTransform(scaleX: CGFloat(TlkMicMotion.lockIconFromScale), y: CGFloat(TlkMicMotion.lockIconFromScale))
        innerIconView?.alpha = 0.0
        UIView.animate(withDuration: TlkMicMotion.lockIcon.duration, delay: TlkMicMotion.lockIcon.delay, options: UIView.AnimationOptions(rawValue: TlkMicMotion.lockIcon.options), animations: {
            innerIconView?.transform = .identity
            snapshotView?.transform = CGAffineTransform(scaleX: CGFloat(TlkMicMotion.lockSnapshotScale), y: CGFloat(TlkMicMotion.lockSnapshotScale))
        }, completion: { _ in
            snapshotView?.removeFromSuperview()
        })

        let lockPanelView = self.lockPanelView
        let lockPanelWrapperView = self.lockPanelWrapperView
        let lock = self.micLockValue
        let hidesPanelOnLock = self.hidesPanelOnLock
        let panel = TlkMicGesture.lockPanel(lockness: 1.0)
        if let lockPanelView {
            lockPanelView.update(CGSize(width: lockPanelView.frame.width, height: panel.height))
        }
        UIView.animate(withDuration: TlkMicMotion.lockPanel.duration, animations: {
            snapshotView?.alpha = 0.0
            innerIconView?.alpha = 1.0
            if let lockPanelView {
                lockPanelView.frame = CGRect(x: lockPanelView.frame.minX, y: panel.originY, width: lockPanelView.frame.width, height: panel.height)
                if hidesPanelOnLock {
                    lockPanelView.transform = lockPanelView.transform.scaledBy(x: CGFloat(TlkMicMotion.lockPanelHideScale), y: CGFloat(TlkMicMotion.lockPanelHideScale))
                    lockPanelView.alpha = 0.0
                }
            }
            lock?.transform = CGAffineTransform(translationX: 0.0, y: panel.lockOffset)
        }, completion: { _ in
            if hidesPanelOnLock {
                lockPanelWrapperView?.removeFromSuperview()
            }
        })
    }

    override public func beginTracking(_ touch: UITouch, with event: UIEvent?) -> Bool {
        guard super.beginTracking(touch, with: event) else {
            return false
        }
        if self.locked {
            // A tap on the locked button sends.
            self.locked = false
            self.processCurrentTouch = false
            self.commitCompleted()
        } else {
            self.lastVelocity = CGPoint()
            let now = CFAbsoluteTimeGetCurrent()
            if TlkMicGesture.isRepeatPress(now: now, previous: self.lastTouchTime) {
                self.processCurrentTouch = false
                return false
            }
            self.processCurrentTouch = true
            self.lastTouchTime = now
            self.micButtonInteractionBegan()
            self.touchLocation = touch.location(in: self)
        }
        return true
    }

    override public func continueTracking(_ touch: UITouch, with event: UIEvent?) -> Bool {
        guard super.continueTracking(touch, with: event) else {
            return false
        }
        let velocity = self.panRecognizer?.velocity(in: self) ?? CGPoint()
        self.lastVelocity = velocity
        guard self.processCurrentTouch else {
            return false
        }

        let drag = TlkMicGesture.drag(from: self.touchLocation, to: touch.location(in: self), isLocked: self.locked)
        if CACurrentMediaTime() > self.animationStartTime {
            self.currentScale = drag.scale
            self.targetTranslation = drag.distance.y
            self.cancelTargetTranslation = drag.distance.x
            let panel = TlkMicGesture.lockPanel(lockness: drag.lockness)
            self.micLockValue?.updateLockness(drag.lockness)
            self.micLockValue?.transform = CGAffineTransform(translationX: 0.0, y: panel.lockOffset)
            if let lockPanelView = self.lockPanelView {
                lockPanelView.frame = CGRect(x: lockPanelView.frame.minX, y: panel.originY, width: lockPanelView.frame.width, height: panel.height)
            }
        }
        self.micButtonInteractionUpdateCancelTranslation(-self.cancelTargetTranslation)

        switch TlkMicGesture.decision(for: drag) {
        case .cancel:
            self.micButtonInteractionCancelled(velocity)
            self.targetTranslation = 0.0
            return false
        case .lock:
            self.commitLocked()
            return false
        case .track:
            self.micButtonInteractionUpdate(drag.value)
            return true
        }
    }

    override public func cancelTracking(with event: UIEvent?) {
        if self.processCurrentTouch {
            self.currentTranslation = 0.0
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0, execute: { [weak self] in
                self?.commitLocked()
            })
        }
        super.cancelTracking(with: event)
    }

    override public func endTracking(_ touch: UITouch?, with event: UIEvent?) {
        if self.processCurrentTouch {
            self.targetTranslation = 0.0
            let point = touch?.location(in: self) ?? self.touchLocation
            switch TlkMicGesture.release(from: self.touchLocation, to: point, velocity: self.lastVelocity) {
            case .cancel:
                self.micButtonInteractionCancelled(self.lastVelocity)
            case .lock:
                self.commitLocked()
            case .complete:
                self.commitCompleted()
            }
        }
        super.endTracking(touch, with: event)
    }

    private func commitLocked() {
        self.micButtonInteractionLocked()
        self.locked = true
        self.targetTranslation = 0.0
        self.animateLock()
    }

    private func commitCompleted() {
        self.micButtonInteractionCompleted(self.lastVelocity)
    }

    fileprivate func displayLinkUpdate() {
        self.currentTranslation = TlkMicGesture.smoothed(self.currentTranslation, towards: self.targetTranslation)
        self.currentCancelTranslation = TlkMicGesture.smoothed(self.currentCancelTranslation, towards: self.cancelTargetTranslation)
        self.updateOverlay()

        if CACurrentMediaTime() > self.animationStartTime {
            let translation = CGAffineTransform(translationX: 0.0, y: self.currentTranslation)
            if let lockPanelWrapperView = self.lockPanelWrapperView, (lockPanelWrapperView.layer.animationKeys() ?? []).isEmpty {
                lockPanelWrapperView.transform = translation
            }
            if !self.decorationAnimatesOutExternally {
                self.decoration?.transform = translation.scaledBy(x: self.currentScale, y: self.currentScale).translatedBy(x: self.currentCancelTranslation, y: 0.0)
            }
        }
    }

    /// Puts the recording UI back under the button (after the keyboard went away under it).
    public func reset() {
        self.targetTranslation = 0.0
        self.updateOverlay()
    }

    private func addMicLevel(_ level: CGFloat) {
        self.decoration?.updateLevel(level)
    }

    private var previousSize = CGSize()
    public func layoutItems() {
        let size = self.bounds.size
        if size != self.previousSize {
            self.previousSize = size
            if let view = self.animationView.view {
                let iconSize = view.bounds.size
                view.bounds = CGRect(origin: .zero, size: iconSize)
                view.center = CGPoint(x: size.width / 2.0, y: size.height / 2.0)
                
                if let animationOutput = self.animationOutput {
                    animationOutput.bounds = view.bounds
                    animationOutput.center = view.center
                }
            }
        }
    }
}

private final class Nebiban: UIView {
    let isDark: Bool
    let glassTintColor: UIColor
    
    let view: Nemelosu
    
    init(size: CGSize, isDark: Bool, tintColor: UIColor) {
        self.isDark = isDark
        self.glassTintColor = tintColor
        
        let view = Nemelosu()
        view.frame = CGRect(origin: CGPoint(), size: size)
        view.update(size: size, cornerRadius: min(size.width, size.height) * 0.5, isDark: self.isDark, tintColor: .init(kind: .panel), transition: .immediate)
        self.view = view

        super.init(frame: CGRect(origin: CGPoint(), size: size))
        
        self.addSubview(view)
    }
    
    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    override var frame: CGRect {
        get {
            return super.frame
        } set {
            super.frame = newValue
            self.view.frame = CGRect(origin: CGPoint(), size: newValue.size)
            self.view.update(size: newValue.size, cornerRadius: min(newValue.width, newValue.height) * 0.5, isDark: self.isDark, tintColor: .init(kind: .panel), transition: .immediate)
        }
    }
    
    func update(_ size: CGSize) {
        let transition = Baseven.animated(duration: TlkMicMotion.modeSwitch.duration, curve: .easeInOut)
        transition.updateFrame(view: self.view, frame: CGRect(origin: CGPoint(), size: size))
        self.view.update(size: size, cornerRadius: min(size.width, size.height) * 0.5, isDark: self.isDark, tintColor: .init(kind: .panel), transition: Pefopo(transition))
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
