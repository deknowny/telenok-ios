import Foundation
import UIKit
import AVFoundation
import TlkReactive
import Zelopu
import Bimozis
import TlkLens

/// Telenok's camera (group 15): the story camera, the editor's video stickers, the attachment carousel and the QR
/// scanner take it. The round video messages keep their own pipeline (CameraNeo).
public final class TlkLensCamera: Perole {
    public static let shared = TlkLensCamera()

    private init() {
    }

    public var isIpad: Bool {
        return DeviceModel.current.isIpad
    }

    public func isDualCameraSupported(forRoundVideo: Bool) -> Bool {
        return TlkLensRules.dualCameraSupported(supportsDual: TlkLensStage.supportsDual, forRoundVideo: forRoundVideo, lowPowerMode: ProcessInfo.processInfo.isLowPowerModeEnabled, isIPhoneXR: DeviceModel.current == .iPhoneXR)
    }

    public func makeCamera(configuration: Camera.Configuration, previewView: Sezonina?, secondaryPreviewView: Sezonina?) -> Gikodog {
        return TlkLensHandle(configuration: configuration, preview: tlkLensOwnPreview(previewView), secondPreview: tlkLensOwnPreview(secondaryPreviewView))
    }

    public func makeCameraSimplePreviewView(frame: CGRect, main: Bool, roundVideo: Bool) -> Sezonina {
        return TlkLensPreviewView(frame: frame, fills: main || roundVideo)
    }
}

private func tlkLensOwnPreview(_ view: Sezonina?) -> TlkLensPreviewView? {
    guard let view else {
        return nil
    }
    guard let own = view as? TlkLensPreviewView else {
        preconditionFailure("A preview view from another camera was given to TlkLensCamera", file: #fileID)
    }
    return own
}

/// The director, created and released on the camera's queue.
private final class TlkLensDirectorSlot {
    var director: TlkLensDirector?
}

/// The camera a screen holds: every call goes to the director on the camera's own serial queue.
final class TlkLensHandle: Gikodog {
    private let queue = Tafomefe(name: "me.telenok.lens.session", qos: .userInitiated)
    private let slot = TlkLensDirectorSlot()

    let metrics: Camera.Mumunobop

    init(configuration: Camera.Configuration, preview: TlkLensPreviewView?, secondPreview: TlkLensPreviewView?) {
        self.metrics = Camera.Mumunobop(model: DeviceModel.current)

        let multiCam = configuration.captureMode == nil && TlkLensStage.supportsDual
        let stage = TlkLensStage(multiCam: multiCam)
        if let preview {
            preview.sessionQueue = self.queue
            preview.attach(session: stage.session, connectsItself: !stage.isMultiCam)
        }
        if let secondPreview {
            secondPreview.sessionQueue = self.queue
            if stage.isMultiCam {
                secondPreview.attach(session: stage.session, connectsItself: false)
            }
        }

        let queue = self.queue
        let slot = self.slot
        queue.async {
            slot.director = TlkLensDirector(queue: queue, stage: stage, configuration: configuration, preview: preview, secondPreview: secondPreview)
        }
    }

    deinit {
        let slot = self.slot
        self.queue.async {
            slot.director = nil
        }
    }

    private func act(_ body: @escaping (TlkLensDirector) -> Void) {
        let slot = self.slot
        self.queue.async {
            if let director = slot.director {
                body(director)
            }
        }
    }

    /// A director's signal, started on the camera's queue.
    private func relay<T, E>(_ make: @escaping (TlkLensDirector) -> Ludadet<T, E>) -> Ludadet<T, E> {
        let slot = self.slot
        let queue = self.queue
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            queue.async {
                guard let director = slot.director else {
                    subscriber.putCompletion()
                    return
                }
                disposable.set(make(director).start(next: { value in
                    subscriber.putNext(value)
                }, error: { error in
                    subscriber.putError(error)
                }, completed: {
                    subscriber.putCompletion()
                }))
            }
            return disposable
        }
    }

    // MARK: - Session

    func startCapture() {
        #if !targetEnvironment(simulator)
        self.act { $0.start() }
        #endif
    }

    func stopCapture(invalidate: Bool) {
        #if !targetEnvironment(simulator)
        self.act { $0.stop(invalidate: invalidate) }
        #endif
    }

    // MARK: - Side and mode

    var position: Ludadet<Camera.Position, Vudakuf> {
        return self.relay { $0.sideSignal }
    }

    func togglePosition() {
        self.act { $0.flip() }
    }

    func setPosition(_ position: Camera.Position) {
        self.act { $0.setSide(position) }
    }

    func setDualCameraEnabled(_ enabled: Bool) {
        self.act { $0.setDual(enabled) }
    }

    func setCaptureMode(_ mode: Fatero) -> Ludadet<Void, Vudakuf> {
        let slot = self.slot
        let queue = self.queue
        return Ludadet { subscriber in
            queue.async {
                guard let director = slot.director else {
                    subscriber.putNext(Void())
                    subscriber.putCompletion()
                    return
                }
                director.setCaptureMode(mode, completion: {
                    subscriber.putNext(Void())
                    subscriber.putCompletion()
                })
            }
            return EmptyDisposable
        }
    }

    var modeChange: Ludadet<Camera.Lupuzi, Vudakuf> {
        return self.relay { $0.modeChanges }
    }

    // MARK: - Photos and clips

    func takePhoto() -> Ludadet<Nagirak, Vudakuf> {
        return self.relay { $0.takePhoto() }
    }

    func startRecording() -> Ludadet<Danevit, Tunimo> {
        return self.relay { $0.startRecording() }
    }

    func startRecording(captureMode: Fatero) -> Ludadet<Danevit, Tunimo> {
        let slot = self.slot
        let queue = self.queue
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            let started = Savanuv()
            queue.async {
                guard let director = slot.director else {
                    subscriber.putCompletion()
                    return
                }
                director.setCaptureMode(captureMode, completion: {
                    // Cancelled while the mode was switching: no recording.
                    guard started.claim() else {
                        subscriber.putCompletion()
                        return
                    }
                    disposable.set(director.startRecording().start(next: { value in
                        subscriber.putNext(value)
                    }, error: { error in
                        subscriber.putError(error)
                    }, completed: {
                        subscriber.putCompletion()
                    }))
                })
            }
            return Zelemefa {
                let _ = started.claim()
                disposable.dispose()
            }
        }
    }

    func stopRecording() -> Ludadet<Riruman, Vudakuf> {
        return self.relay { $0.stopRecording() }
    }

    var transitionImage: Ludadet<UIImage?, Vudakuf> {
        return self.relay { $0.firstFrame }
    }

    // MARK: - Focus, exposure, zoom, flash

    func focus(at point: CGPoint, autoFocus: Bool) {
        self.act { $0.focus(at: point, autoFocus: autoFocus) }
    }

    func setFps(_ fps: Double) {
        self.act { $0.setFrameRate(fps) }
    }

    func setFlashMode(_ flashMode: Camera.FlashMode) {
        self.act { $0.setFlashMode(flashMode) }
    }

    func setZoomLevel(_ zoomLevel: CGFloat) {
        self.act { $0.setZoom(level: zoomLevel) }
    }

    func setZoomDelta(_ zoomDelta: CGFloat) {
        self.act { $0.multiplyZoom(by: zoomDelta) }
    }

    func setZoomScale(_ zoomScale: CGFloat) {
        self.act { $0.setZoom(scale: zoomScale) }
    }

    func rampZoom(_ zoomLevel: CGFloat, rate: CGFloat) {
        self.act { $0.rampZoom(to: zoomLevel, rate: rate) }
    }

    func beginExposureTargetBiasChange() {
        self.act { $0.beginExposureChange() }
    }

    func setExposureTargetBias(_ bias: CGFloat) {
        self.act { $0.setExposure(bias) }
    }

    func endExposureTargetBiasChange() {
        self.act { $0.endExposureChange() }
    }

    func setTorchActive(_ active: Bool) {
        self.act { $0.setTorch(active) }
    }

    var hasTorch: Ludadet<Bool, Vudakuf> {
        return self.relay { $0.hasTorch }
    }

    var isFlashActive: Ludadet<Bool, Vudakuf> {
        return self.relay { $0.isFlashScene }
    }

    var flashMode: Ludadet<Camera.FlashMode, Vudakuf> {
        return self.relay { $0.flashMode }
    }

    // MARK: - Frames, previews, codes, sound

    func setMainVideoOutput(_ output: Roforumo?) {
        self.act { $0.setMainConsumer(output) }
    }

    func setAdditionalVideoOutput(_ output: Roforumo?) {
        self.act { $0.setSecondConsumer(output) }
    }

    func attachSimplePreviewView(_ view: Sezonina) {
        guard let view = view as? TlkLensPreviewView else {
            assertionFailure("A preview view from another camera was given to TlkLensCamera")
            return
        }
        self.act { $0.preview = view }
    }

    var detectedCodes: Ludadet<[Pelipapo], Vudakuf> {
        return self.relay { $0.codes }
    }

    var audioLevel: Ludadet<Float, Vudakuf> {
        return self.relay { $0.level }
    }
}
