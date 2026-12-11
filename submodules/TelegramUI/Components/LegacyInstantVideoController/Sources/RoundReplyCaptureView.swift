import Foundation
import UIKit
import AVFoundation
import TlkReactive
import TlkCanvas
import Bimozis
import Duzoron
import AppBundle
import TlkLens
import TlkLensCapture

/// What a finished recording hands to Zafugav (the stock's `finishedWithVideo` block arguments).
struct RoundReplyCaptureResult {
    let path: String
    let thumbnail: UIImage?
    let duration: Double
    let dimensions: CGSize
    let trimRange: Range<Double>?
    let liveUploadPath: String?
}

/// The story's round video reply: TGVideoMessageCaptureController (forStory: true) +
/// TGVideoMessageControls (story path) at telenok-main 4586e98de3,
/// submodules/LegacyComponents/Sources/TGVideoMessageCaptureController.m / TGVideoMessageControls.m, in Swift.
/// Capture is CameraNeo (the chat's round video camera) instead of TGVideoCameraPipeline; geometry, timings and
/// curves are TlkRoundReplyRules' (the stock's literals, host-tested). The view passes touches through except on
/// the circle, the switch button and the controls, as TGPhotoEditorSparseView did.
final class RoundReplyCaptureView: UIView {
    var micLevel: ((CGFloat) -> Void)?
    var onDuration: ((Double) -> Void)?
    var onDismiss: ((Bool, Bool) -> Void)?
    var onStop: (() -> Void)?
    var didStop: (() -> Void)?
    var didDismiss: (() -> Void)?
    var finishedWithVideo: ((RoundReplyCaptureResult?, Bool, Int32) -> Void)?
    var recordingStarted: ((String) -> Void)?
    var recordingStoppedForPreview: (() -> Void)?
    var requestAudioSession: ((@escaping () -> Void, @escaping () -> Void) -> Zinetu)?
    var pushIdleTimerExtension: (() -> Zinetu)?

    private let controlsFrame: CGRect
    private let safeInsets: UIEdgeInsets
    private let buttonColor: UIColor
    private let palette: RoundReplyScrubberPalette

    private let cameraImpl: Perole
    private var camera: Gikodog?
    private let previewView: Sezonina

    private let wrapperView: UIView
    private let circleWrapperView: UIView
    private let circleView: UIView
    private let placeholderView: UIImageView
    private let shimmerView: TlkRoundReplyShimmerView
    private let ringView: TlkRoundReplyRingView
    private let switchButton: UIButton
    private let controlsView: UIView
    private var circleBand: (minX: CGFloat, width: CGFloat) = (0.0, 0.0)

    private var alreadyStarted = false
    private var stopped = false
    private var dismissed = false
    private var automaticDismiss = false
    private var positionChangeLocked = false
    private var isRecording = false
    private var zoomLevel: CGFloat = 0.0

    private var recordingDuration: Double = 0.0
    private var recordingFilePath: String?
    private var previousDuration: Double = 0.0
    private var durationSeconds: Int = 0
    private var durationHundredths: Int = 0
    private var recordingTimer: TlkReactive.Timer?

    private var duration: Double = 0.0
    private var resultPath: String?
    private var resultThumbnail: UIImage?
    private var resultDimensions = CGSize(width: TlkRoundReplyRules.outputSide, height: TlkRoundReplyRules.outputSide)
    private var scrubberView: RoundReplyScrubberView?
    /// The trim lives in the scrubber, as in the stock (`_controlsView.scrubberView.trimStartValue/trimEndValue`).
    var trimStart: Double {
        return self.scrubberView?.trimStartValue ?? 0.0
    }
    var trimEnd: Double {
        return self.scrubberView?.trimEndValue ?? self.duration
    }

    private var player: AVPlayer?
    private var videoView: RoundReplyPlayerView?
    private var muteView: UIImageView?
    private var muted = true
    private var didPlayToEndObserver: NSObjectProtocol?
    private var didEnterBackgroundObserver: NSObjectProtocol?

    private let previewReadyDisposable = Kuzapedu()
    private let recordingDisposable = Kuzapedu()
    private let stopDisposable = Kuzapedu()
    private let audioLevelDisposable = Kuzapedu()
    private let audioSessionDisposable = Kuzapedu()
    private let idleTimerDisposable = Kuzapedu()

    init(frame: CGRect, controlsFrame: CGRect, safeInsets: UIEdgeInsets, palette: RoundReplyScrubberPalette) {
        self.controlsFrame = controlsFrame
        self.safeInsets = safeInsets
        self.palette = palette
        self.buttonColor = palette.buttonColor

        self.cameraImpl = Bomifu(roundVideoMode: .hdBilinear)
        self.previewView = self.cameraImpl.makeCameraSimplePreviewView(frame: .zero, main: true, roundVideo: true)

        // loadView :260-370.
        let wrapperFrame = TlkRoundReplyRules.wrapperFrame(viewSize: frame.size, controlsFrame: controlsFrame)
        self.wrapperView = RoundReplySparseView(frame: wrapperFrame)
        self.wrapperView.clipsToBounds = true

        self.circleBand = TlkRoundReplyRules.circleBand(wrapperWidth: wrapperFrame.width, safeLeft: safeInsets.left, safeRight: safeInsets.right)
        let diameter = TlkRoundReplyRules.diameter(wrapperSize: wrapperFrame.size, bandWidth: self.circleBand.width)
        self.circleWrapperView = UIView(frame: TlkRoundReplyRules.circleWrapperInitialFrame(diameter: diameter, bandMinX: self.circleBand.minX, bandWidth: self.circleBand.width, wrapperHeight: wrapperFrame.height))
        self.circleWrapperView.alpha = 0.0
        self.circleWrapperView.clipsToBounds = false

        let shadowSize = TlkRoundReplyRules.shadowSize
        self.circleView = UIView(frame: self.circleWrapperView.bounds.insetBy(dx: shadowSize, dy: shadowSize))
        self.circleView.clipsToBounds = true
        self.circleView.layer.cornerRadius = self.circleView.frame.width / 2.0

        self.placeholderView = UIImageView(frame: self.circleView.bounds)
        self.placeholderView.backgroundColor = .black
        self.placeholderView.image = RoundReplyStartImage.current()
        self.placeholderView.accessibilityIgnoresInvertColors = true

        self.shimmerView = TlkRoundReplyShimmerView(frame: self.circleView.bounds)
        self.shimmerView.updateAbsoluteRect(self.circleView.bounds, containerSize: self.circleView.bounds.size)

        let ringLength = TlkRoundReplyRules.ringLength(diameter: diameter)
        self.ringView = TlkRoundReplyRingView(frame: CGRect(x: (self.circleWrapperView.bounds.width - ringLength) / 2.0, y: (self.circleWrapperView.bounds.height - ringLength) / 2.0, width: ringLength, height: ringLength))
        self.ringView.accentColor = UIColor(white: TlkRoundReplyRules.ringWhite, alpha: TlkRoundReplyRules.ringAlpha)

        // The story's controls show only the trim scrubber (TGVideoMessageControls.m: the dot, timer, slide-to-cancel,
        // delete and send are not added for a story; the cancel button stays at alpha 0 since a story never locks).
        self.controlsView = RoundReplySparseView(frame: controlsFrame)
        self.controlsView.clipsToBounds = true

        self.switchButton = UIButton(type: .custom)
        self.switchButton.frame = CGRect(x: 0.0, y: 0.0, width: 44.0, height: 44.0)
        self.switchButton.alpha = 0.0
        // The stock's adjustsImageWhenHighlighted/WhenDisabled = NO, set by key: both are deprecated (warnings are
        // errors here) and still honoured by a button without a UIButtonConfiguration.
        self.switchButton.setValue(false, forKey: "adjustsImageWhenHighlighted")
        self.switchButton.setValue(false, forKey: "adjustsImageWhenDisabled")
        self.switchButton.setImage(generateTintedImage(image: UIImage(bundleImageName: "Camera/hczqwblwtimf46d57bynxiww7e"), color: buttonColor), for: .normal)

        super.init(frame: frame)

        self.backgroundColor = .clear

        self.addSubview(self.wrapperView)
        self.wrapperView.addSubview(self.circleWrapperView)
        self.circleWrapperView.addSubview(self.circleView)
        self.circleView.addSubview(self.placeholderView)
        self.circleView.addSubview(self.shimmerView)
        self.circleWrapperView.addSubview(self.ringView)
        self.addSubview(self.controlsView)
        self.addSubview(self.switchButton)

        self.previewView.frame = self.circleView.bounds
        self.previewView.accessibilityIgnoresInvertColors = true
        self.circleView.insertSubview(self.previewView, belowSubview: self.placeholderView)

        self.switchButton.addTarget(self, action: #selector(self.changeCameraPosition), for: .touchUpInside)

        let pinchGestureRecognizer = UIPinchGestureRecognizer(target: self, action: #selector(self.handlePinch(_:)))
        self.addGestureRecognizer(pinchGestureRecognizer)

        self.didEnterBackgroundObserver = NotificationCenter.default.addObserver(forName: UIApplication.didEnterBackgroundNotification, object: nil, queue: .main, using: { [weak self] _ in
            guard let self, !self.stopped else {
                return
            }
            self.automaticDismiss = true
            self.dismiss(cancelled: true)
        })
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    deinit {
        if let didEnterBackgroundObserver = self.didEnterBackgroundObserver {
            NotificationCenter.default.removeObserver(didEnterBackgroundObserver)
        }
        if let didPlayToEndObserver = self.didPlayToEndObserver {
            NotificationCenter.default.removeObserver(didPlayToEndObserver)
        }
        self.recordingTimer?.invalidate()
        self.previewReadyDisposable.dispose()
        self.recordingDisposable.dispose()
        self.stopDisposable.dispose()
        self.audioLevelDisposable.dispose()
        self.audioSessionDisposable.dispose()
        self.idleTimerDisposable.dispose()
    }

    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let result = super.hitTest(point, with: event)
        if result === self || result === self.wrapperView || result === self.controlsView {
            return nil
        }
        return result
    }

    // MARK: - Appearance (viewWillAppear :564-577, viewDidAppear :579-652)

    func willAppear() {
        if let pushIdleTimerExtension = self.pushIdleTimerExtension {
            self.idleTimerDisposable.set(pushIdleTimerExtension())
        }
        self.beginAudioSession()
    }

    func didAppear() {
        self.circleWrapperView.transform = CGAffineTransform(scaleX: TlkRoundReplyRules.circleWrapperInitialScale, y: TlkRoundReplyRules.circleWrapperInitialScale)
        let isPad = UIDevice.current.userInterfaceIdiom == .pad
        let isPortrait = self.bounds.height >= self.bounds.width
        let targetPosition = TlkRoundReplyRules.circleTargetCenter(
            bandMinX: self.circleBand.minX,
            bandWidth: self.circleBand.width,
            wrapperSize: self.wrapperView.frame.size,
            viewSize: self.bounds.size,
            controlsHeight: self.controlsView.frame.height,
            circleWrapperLength: self.circleWrapperView.bounds.height,
            isPortrait: isPortrait
        )
        if isPad {
            self.circleWrapperView.center = targetPosition
        }
        let spring = TlkRoundReplyRules.circleInSpring
        UIView.animate(withDuration: spring.duration, delay: 0.0, usingSpringWithDamping: spring.damping, initialSpringVelocity: spring.initialVelocity, options: [], animations: {
            if !isPad {
                self.circleWrapperView.center = targetPosition
            }
            self.circleWrapperView.transform = .identity
        }, completion: nil)
        RoundReplyAnimation.animate(TlkRoundReplyRules.circleInFade, {
            self.circleWrapperView.alpha = 1.0
        })
    }

    // MARK: - Camera (configureCamera :1244-1262, captureStarted :1218-1240)

    private func setupCamera() {
        guard self.camera == nil else {
            return
        }
        let camera = self.cameraImpl.makeCamera(
            configuration: Camera.Configuration(
                preset: .hd1920x1080,
                position: .front,
                isDualEnabled: false,
                audio: true,
                photo: false,
                metadata: false,
                reportAudioLevel: true,
                isRoundVideo: true
            ),
            previewView: self.previewView,
            secondaryPreviewView: nil
        )
        camera.focus(at: CGPoint(x: 0.5, y: 0.5), autoFocus: true)
        camera.startCapture()
        self.camera = camera

        self.audioLevelDisposable.set((camera.audioLevel
        |> deliverOnMainQueue).startStrict(next: { [weak self] level in
            self?.micLevel?(CGFloat(level))
        }))

        self.previewReadyDisposable.set((self.previewView.isPreviewing
        |> filter { $0 }
        |> take(1)
        |> deliverOnMainQueue).startStrict(next: { [weak self] _ in
            self?.captureStarted()
        }))
    }

    private func captureStarted() {
        let firstTime = !self.alreadyStarted
        self.alreadyStarted = true

        self.switchButton.frame = TlkRoundReplyRules.switchButtonFrame(controlsMinY: self.controlsFrame.minY)
        RoundReplyAnimation.animate(TlkRoundReplyRules.captureStartedFade(firstTime: firstTime), {
            self.placeholderView.alpha = 0.0
            self.shimmerView.alpha = 0.0
            self.switchButton.alpha = 1.0
        }, completion: { _ in
            self.shimmerView.isHidden = true
            self.placeholderView.isHidden = true
            self.placeholderView.alpha = 1.0
        })

        if firstTime {
            Tafomefe.mainQueue().after(TlkRoundReplyRules.recordingStartDelay, { [weak self] in
                self?.startRecording()
            })
        }
    }

    private func stopCapture() {
        self.camera?.stopCapture(invalidate: true)
    }

    @objc private func handlePinch(_ gestureRecognizer: UIPinchGestureRecognizer) {
        switch gestureRecognizer.state {
        case .changed:
            self.zoomLevel = TlkRoundReplyRules.zoomLevel(current: self.zoomLevel, pinchScale: gestureRecognizer.scale)
            self.camera?.setZoomLevel(self.zoomLevel)
            gestureRecognizer.scale = 1.0
        default:
            break
        }
    }

    @objc(kae502f7b) private func changeCameraPosition() {
        if self.positionChangeLocked {
            return
        }
        self.ringView.alpha = 0.0
        DispatchQueue.main.async { [self] in
            let flip = TlkRoundReplyRules.flipTransition
            UIView.transition(with: self.circleWrapperView, duration: flip.duration, options: [.transitionFlipFromLeft, .curveEaseOut], animations: {
                self.placeholderView.isHidden = false
            }, completion: { _ in
                self.ringView.alpha = 1.0
                self.captureStarted()
            })
            self.camera?.togglePosition()
            self.positionChangeLocked = true
            Tafomefe.mainQueue().after(TlkRoundReplyRules.flipLock, { [weak self] in
                self?.positionChangeLocked = false
            })
        }
    }

    // MARK: - Recording (startRecording :1036-1041, timerEvent :1164-1200)

    private func startRecording() {
        guard let camera = self.camera, !self.dismissed else {
            return
        }
        self.isRecording = true
        self.recordingDisposable.set((camera.startRecording()
        |> deliverOnMainQueue).startStrict(next: { [weak self] data in
            guard let self else {
                return
            }
            self.recordingDuration = data.duration
            if self.recordingFilePath == nil {
                self.recordingFilePath = data.filePath
                self.recordingStarted?(data.filePath)
            }
        }, error: { [weak self] _ in
            guard let self else {
                return
            }
            self.isRecording = false
            if !self.dismissed {
                self.finishedWithVideo?(nil, false, 0)
            }
        }))
        self.startRecordingTimer()
    }

    private func startRecordingTimer() {
        self.onDuration?(0.0)
        self.durationSeconds = 0
        self.durationHundredths = 0
        self.scheduleTimer(TlkRoundReplyRules.timerInterval)
    }

    private func scheduleTimer(_ interval: Double) {
        self.recordingTimer?.invalidate()
        let timer = TlkReactive.Timer(timeout: interval, repeat: false, completion: { [weak self] in
            self?.timerEvent()
        }, queue: Tafomefe.mainQueue())
        self.recordingTimer = timer
        timer.start()
    }

    private func stopRecordingTimer() {
        self.recordingTimer?.invalidate()
        self.recordingTimer = nil
    }

    private func timerEvent() {
        self.stopRecordingTimer()

        let recordingDuration = TlkRoundReplyRules.monotonicDuration(self.recordingDuration, previous: self.previousDuration)
        self.previousDuration = recordingDuration
        self.ringView.value = TlkRoundReplyRules.ringValue(recordingDuration: recordingDuration)

        let parts = TlkRoundReplyRules.durationParts(recordingDuration)
        if parts.seconds == self.durationSeconds && parts.hundredths == self.durationHundredths {
            self.scheduleTimer(TlkRoundReplyRules.unchangedTickInterval(seconds: self.durationSeconds, mediaTime: CACurrentMediaTime()))
        } else {
            self.onDuration?(recordingDuration)
            self.durationSeconds = parts.seconds
            self.durationHundredths = parts.hundredths
            self.scheduleTimer(TlkRoundReplyRules.timerInterval)
        }

        if recordingDuration >= TlkRoundReplyRules.maximumDuration {
            self.stopRecordingTimer()
            self.automaticDismiss = true
            let _ = self.stop()
            self.onStop?()
        }
    }

    private func stopRecording(_ completed: @escaping (Double) -> Void) {
        guard let camera = self.camera else {
            return
        }
        self.isRecording = false
        self.stopRecordingTimer()
        self.stopDisposable.set((camera.stopRecording()
        |> deliverOnMainQueue).startStrict(next: { [weak self] result in
            guard let self else {
                return
            }
            if case let .finished(main, _, duration, _, _) = result {
                self.resultPath = main.path
                self.resultThumbnail = main.thumbnail
                self.resultDimensions = main.dimensions
                completed(duration)
            } else if !self.dismissed {
                self.finishedWithVideo?(nil, false, 0)
            }
        }))
    }

    /// :1293-1311 — a stopped recording turns into the preview; otherwise (complete) it is sent at once.
    private func recordingDidStop(duration: Double) {
        if self.stopped && duration > TlkRoundReplyRules.minimumStopDuration {
            self.duration = duration
            self.stopCapture()
            self.showStopped()
            self.setupVideoView()
            self.recordingStoppedForPreview?()
        } else {
            self.duration = duration
            self.finish(isSilent: false, scheduleTimestamp: 0)
        }
    }

    // MARK: - Public actions (:689-800)

    func complete() {
        if self.stopped {
            return
        }
        self.stopRecording({ [weak self] duration in
            self?.recordingDidStop(duration: duration)
        })
    }

    func stop() -> Bool {
        if !self.isRecording {
            return false
        }
        if self.recordingDuration < TlkRoundReplyRules.minimumStopDuration {
            return false
        }
        self.stopped = true
        self.switchButton.isUserInteractionEnabled = false
        self.stopRecording({ [weak self] duration in
            self?.recordingDidStop(duration: duration)
        })
        self.didStop?()
        return true
    }

    func send() {
        self.finish(isSilent: false, scheduleTimestamp: 0)
        self.automaticDismiss = true
        self.dismiss(cancelled: false)
    }

    func dismiss(cancelled: Bool) {
        self.dismissed = cancelled
        self.onDismiss?(self.automaticDismiss, cancelled)
        self.player?.pause()

        self.backgroundColor = .clear
        self.isUserInteractionEnabled = false

        self.circleWrapperView.layer.allowsGroupOpacity = true
        RoundReplyAnimation.animate(TlkRoundReplyRules.dismissFade, {
            self.circleWrapperView.alpha = 0.0
            self.switchButton.alpha = 0.0
        })
        self.hideControls()

        Tafomefe.mainQueue().after(TlkRoundReplyRules.dismissRemovalDelay, { [weak self] in
            self?.dismissImmediately()
        })
    }

    /// willRotateToInterfaceOrientation: on iPad (:662-669).
    func dismissForRotation() {
        self.automaticDismiss = true
        self.dismiss(cancelled: true)
    }

    /// extractVideoContent (:1626-1630).
    func extractVideoContent() -> UIView? {
        guard let result = self.circleView.snapshotView(afterScreenUpdates: false) else {
            return nil
        }
        result.frame = self.circleView.convert(self.circleView.bounds, to: nil)
        return result
    }

    /// hideVideoContent (:1632-1634).
    func hideVideoContent() {
        self.circleWrapperView.alpha = TlkRoundReplyRules.hiddenContentAlpha
    }

    private func dismissImmediately() {
        self.idleTimerDisposable.set(nil)
        if self.isRecording {
            self.isRecording = false
            self.stopRecordingTimer()
            self.recordingDisposable.set(nil)
            let _ = self.camera?.stopRecording().startStandalone()
        }
        self.stopCapture()
        self.audioSessionDisposable.set(nil)
        self.didDismiss?()
    }

    // MARK: - Controls (TGVideoMessageControls.m setShowRecordingInterface:false :229-287, setStopped :427-483)

    private func hideControls() {
        let timing = TlkRoundReplyRules.hideControls(velocity: 0.0)
        RoundReplyAnimation.animate(timing, {
            for subview in self.controlsView.subviews {
                subview.transform = CGAffineTransform(scaleX: TlkRoundReplyRules.controlsHiddenScale, y: TlkRoundReplyRules.controlsHiddenScale)
                subview.alpha = 0.0
            }
        })
    }

    /// The scrubber's host: the stopped recording's trim control goes into the controls (story frame).
    private func installScrubber(_ scrubberView: UIView) {
        scrubberView.frame = TlkRoundReplyRules.storyScrubberFrame(controlsSize: self.controlsView.bounds.size)
        scrubberView.alpha = 0.0
        self.controlsView.addSubview(scrubberView)
    }

    /// showScrubberView :486-500.
    private func showScrubberView(_ scrubberView: UIView) {
        scrubberView.transform = CGAffineTransform(scaleX: TlkRoundReplyRules.controlsHiddenScale, y: TlkRoundReplyRules.controlsHiddenScale)
        RoundReplyAnimation.animate(TlkRoundReplyRules.scrubberInScale, {
            scrubberView.transform = .identity
        })
        RoundReplyAnimation.animate(TlkRoundReplyRules.scrubberInFade, {
            scrubberView.alpha = 1.0
        })
    }

    // MARK: - Stopped: playback (_stop :882-894, setupVideoView :912-947, _updateMuted :949-974)

    private func showStopped() {
        // TGVideoMessageControls setStopped (:427-436): the story's scrubber, hidden until its thumbnails arrive.
        let scrubberView = RoundReplyScrubberView(palette: self.palette)
        scrubberView.didBeginEditing = { [weak self] in
            self?.trimDidBeginEditing()
        }
        scrubberView.didEndEditing = { [weak self] start, end, endValueChanged in
            self?.trimDidEndEditing(start: start, end: end, endValueChanged: endValueChanged)
        }
        scrubberView.editingStartChanged = { [weak self] value in
            self?.trimEditingStartChanged(value)
        }
        scrubberView.editingEndChanged = { [weak self] value in
            self?.trimEditingEndChanged(value)
        }
        scrubberView.thumbnailsArrived = { [weak self, weak scrubberView] in
            guard let self, let scrubberView else {
                return
            }
            self.showScrubberView(scrubberView)
        }
        self.scrubberView = scrubberView
        self.installScrubber(scrubberView)

        RoundReplyAnimation.animate(TlkRoundReplyRules.stopFade, {
            self.switchButton.alpha = 0.0
            self.ringView.alpha = 0.0
        }, completion: { _ in
            self.ringView.isHidden = true
            self.switchButton.isHidden = true
        })
    }

    private func setupVideoView() {
        guard let path = self.resultPath else {
            return
        }
        // :919-922 — the trim reset, then the thumbnails.
        if let scrubberView = self.scrubberView {
            scrubberView.resetTrim(end: self.duration)
            scrubberView.reloadData(duration: self.duration, path: path, rotation: self.thumbnailRotation())
        }
        let player = AVPlayer(url: URL(fileURLWithPath: path))
        player.actionAtItemEnd = .none
        player.isMuted = true
        self.player = player

        self.didPlayToEndObserver = NotificationCenter.default.addObserver(forName: .AVPlayerItemDidPlayToEndTime, object: player.currentItem, queue: .main, using: { [weak self] _ in
            self?.playerItemDidPlayToEndTime()
        })

        let outset = TlkRoundReplyRules.playbackOutset
        let videoView = RoundReplyPlayerView(frame: self.previewView.frame.insetBy(dx: -outset, dy: -outset), player: player)
        self.circleView.insertSubview(videoView, belowSubview: self.previewView)
        videoView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.unmutePressed)))
        self.videoView = videoView

        self.muted = true
        let muteView = UIImageView(image: RoundReplyCaptureView.systemUnmuteButton())
        muteView.frame = TlkRoundReplyRules.muteBadgeFrame(circleBounds: self.circleView.bounds)
        self.circleView.addSubview(muteView)
        self.muteView = muteView

        player.play()

        let fade = TlkRoundReplyRules.previewOutFade
        UIView.animate(withDuration: fade.duration, delay: fade.delay, options: [], animations: {
            self.previewView.alpha = 0.0
        }, completion: nil)
    }

    private static var unmuteButtonImage: UIImage?
    private static func systemUnmuteButton() -> UIImage? {
        if let image = RoundReplyCaptureView.unmuteButtonImage {
            return image
        }
        let side = TlkRoundReplyRules.muteBadgeSide
        // UIGraphicsBeginImageContextWithOptions(24×24, NO, 0): the screen's scale, UIKit's flipped space.
        let format = UIGraphicsImageRendererFormat()
        format.opaque = false
        let image = UIGraphicsImageRenderer(size: CGSize(width: side, height: side), format: format).image { rendererContext in
            let context = rendererContext.cgContext
            context.setFillColor(UIColor(white: 0.0, alpha: TlkRoundReplyRules.muteBadgeFillAlpha).cgColor)
            context.fillEllipse(in: CGRect(x: 0.0, y: 0.0, width: side, height: side))
            if let icon = UIImage(bundleImageName: "Chat/Message/eoza2h3tuyexq7lazzup7i6b6q") {
                icon.draw(at: CGPoint(x: floor((side - icon.size.width) / 2.0), y: floor((side - icon.size.height) / 2.0)))
            }
        }
        RoundReplyCaptureView.unmuteButtonImage = image
        return image
    }

    @objc(k7f17e8fd) private func unmutePressed() {
        self.updateMuted(false)
        self.player?.isMuted = false
        self.seek(to: self.trimStart)
    }

    private func updateMuted(_ muted: Bool) {
        if muted == self.muted {
            return
        }
        self.muted = muted
        guard let muteView = self.muteView else {
            return
        }
        muteView.layer.removeAllAnimations()
        let hidden = TlkRoundReplyRules.muteHiddenScale
        if TlkRoundReplyRules.muteBadgeNeedsReset(scale: muteView.transform.a, alpha: muteView.alpha) {
            muteView.transform = CGAffineTransform(scaleX: hidden, y: hidden)
            muteView.alpha = 0.0
        }
        RoundReplyAnimation.animate(TlkRoundReplyRules.muteScale, {
            muteView.transform = muted ? .identity : CGAffineTransform(scaleX: hidden, y: hidden)
        })
        RoundReplyAnimation.animate(TlkRoundReplyRules.muteAlpha, {
            muteView.alpha = muted ? 1.0 : 0.0
        })
    }

    private func seek(to position: Double) {
        let target = CMTime(seconds: TlkRoundReplyRules.seekPosition(position, duration: self.duration), preferredTimescale: CMTimeScale(NSEC_PER_SEC))
        self.player?.currentItem?.seek(to: target, toleranceBefore: .zero, toleranceAfter: .zero, completionHandler: nil)
    }

    private func playerItemDidPlayToEndTime() {
        self.seek(to: self.trimStart)
        self.updateMuted(true)
        self.player?.isMuted = true
    }

    // MARK: - Trimming (videoScrubber* :1471-1497)

    /// videoScrubberOriginalSize:cropRect:cropOrientation: (:1601-1620) with TGRotationForOrientation: portrait — up,
    /// landscape left — right (π/2), landscape right — left (−π/2).
    private func thumbnailRotation() -> CGFloat {
        switch self.window?.windowScene?.interfaceOrientation {
        case .landscapeLeft:
            return CGFloat.pi / 2.0
        case .landscapeRight:
            return -CGFloat.pi / 2.0
        default:
            return 0.0
        }
    }

    func trimDidBeginEditing() {
        self.player?.pause()
    }

    func trimDidEndEditing(start: Double, end: Double, endValueChanged: Bool) {
        self.player?.currentItem?.forwardPlaybackEndTime = CMTime(seconds: end, preferredTimescale: CMTimeScale(NSEC_PER_SEC))
        if endValueChanged {
            self.seek(to: start)
        }
        self.player?.play()
    }

    func trimEditingStartChanged(_ value: Double) {
        self.seek(to: value)
    }

    func trimEditingEndChanged(_ value: Double) {
        self.seek(to: value)
    }

    var recordedDuration: Double {
        return self.duration
    }

    var recordedPath: String? {
        return self.resultPath
    }

    // MARK: - Finish (finishWithURL :1060-1120)

    private func finish(isSilent: Bool, scheduleTimestamp: Int32) {
        var duration = self.duration
        if duration < TlkRoundReplyRules.minimumSendDuration {
            self.dismissed = true
        }
        let path = self.resultPath

        var image: UIImage?
        if let thumbnail = self.resultThumbnail {
            image = RoundReplyStartImage.squareThumbnail(thumbnail)
        }
        if let image {
            RoundReplyStartImage.save(blurredFrom: image)
        }

        var trimRange: Range<Double>?
        if self.stopped, let trim = TlkRoundReplyRules.appliedTrim(start: self.trimStart, end: self.trimEnd, duration: self.duration) {
            trimRange = trim.start ..< trim.end
            duration = trim.end - trim.start
            if trim.start > Double.ulpOfOne, let path {
                let generator = AVAssetImageGenerator(asset: AVURLAsset(url: URL(fileURLWithPath: path)))
                generator.maximumSize = self.resultDimensions
                generator.appliesPreferredTrackTransform = true
                if let cgImage = try? generator.copyCGImage(at: CMTime(seconds: trim.start, preferredTimescale: 24), actualTime: nil) {
                    image = UIImage(cgImage: cgImage)
                }
            }
        }

        if !self.dismissed, let path {
            self.finishedWithVideo?(RoundReplyCaptureResult(path: path, thumbnail: image, duration: duration, dimensions: self.resultDimensions, trimRange: trimRange, liveUploadPath: self.recordingFilePath), isSilent, scheduleTimestamp)
        } else {
            if let path {
                let _ = try? FileManager.default.removeItem(atPath: path)
            }
            self.finishedWithVideo?(nil, false, 0)
        }
    }

    // MARK: - Audio session (_beginAudioSession :1315-1345)

    private func beginAudioSession() {
        guard let requestAudioSession = self.requestAudioSession else {
            self.setupCamera()
            return
        }
        self.audioSessionDisposable.set(requestAudioSession({ [weak self] in
            Tafomefe.mainQueue().async {
                self?.setupCamera()
            }
        }, { [weak self] in
            Tafomefe.mainQueue().async {
                guard let self else {
                    return
                }
                self.automaticDismiss = true
                self.complete()
            }
        }))
    }
}

/// TGPhotoEditorSparseView: touches fall through where there is no subview.
private final class RoundReplySparseView: UIView {
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let result = super.hitTest(point, with: event)
        if result === self {
            return nil
        }
        return result
    }
}

/// TGModernGalleryVideoView: an AVPlayerLayer filling the view.
final class RoundReplyPlayerView: UIView {
    override class var layerClass: AnyClass {
        return AVPlayerLayer.self
    }

    init(frame: CGRect, player: AVPlayer) {
        super.init(frame: frame)
        if let playerLayer = self.layer as? AVPlayerLayer {
            playerLayer.player = player
            playerLayer.videoGravity = .resizeAspectFill
        }
        self.accessibilityIgnoresInvertColors = true
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
}

/// UIView animations with the stock's curves (TlkRoundReplyRules.Curve): `.keyboard` is the private curve 7
/// (`7 << 16`), as the ObjC passed it.
enum RoundReplyAnimation {
    static func options(_ timing: TlkRoundReplyRules.Timing) -> UIView.AnimationOptions {
        var options: UIView.AnimationOptions = []
        switch timing.curve {
        case .uiKitDefault:
            break
        case .easeOut:
            options.insert(.curveEaseOut)
        case .keyboard:
            options.insert(UIView.AnimationOptions(rawValue: 7 << 16))
        }
        if timing.beginFromCurrentState {
            options.insert(.beginFromCurrentState)
        }
        return options
    }

    static func animate(_ timing: TlkRoundReplyRules.Timing, _ animations: @escaping () -> Void, completion: ((Bool) -> Void)? = nil) {
        UIView.animate(withDuration: timing.duration, delay: timing.delay, options: RoundReplyAnimation.options(timing), animations: animations, completion: completion)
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
