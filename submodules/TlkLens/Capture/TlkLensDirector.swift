import Foundation
import UIKit
import AVFoundation
import CoreMedia
import CoreImage
import VideoToolbox
import TlkReactive
import Bimozis
import Zelopu
import TlkLens

/// What one rig's frames feed, read on the rig's capture queues: the screen's frame consumer, the clip being written,
/// and the placeholder bookkeeping (touched only on the frames queue).
final class TlkLensTap {
    let consumer = Atomic<Roforumo?>(value: nil)
    let tape = Atomic<TlkLensTape?>(value: nil)
    /// Host seconds before which no placeholder is kept (a recording's start pushes it).
    let holdPlaceholderUntil = Atomic<Double>(value: 0.0)
    var finished = Promise<Riruman>()

    var lastKept: Double = CACurrentMediaTime()
    var keptOnce = false
}

/// The camera's state on its session queue: the session, its one or two rigs, the screen-facing values, photos and
/// recordings. The public `TlkLensHandle` forwards every call here.
final class TlkLensDirector {
    private let queue: Tafomefe
    private let stage: TlkLensStage
    private let configuration: Camera.Configuration
    private let renderer: CIContext

    private var main: TlkLensRig?
    private var second: TlkLensRig?
    private let mainTap = TlkLensTap()
    private let secondTap = TlkLensTap()

    var preview: TlkLensPreviewView?
    private let secondPreview: TlkLensPreviewView?

    private var captureMode: Fatero?
    private var side: TlkLensSide
    private var isDual: Bool?
    private var isRunning = false
    private var flash: Camera.FlashMode = .off
    private var modeSwitchGeneration = Falupebiv()

    private let sidePromise: Ketoni<Camera.Position>
    private let modeChangePromise = Ketoni<Camera.Lupuzi>(.none)
    private let flashModePromise = Ketoni<Camera.FlashMode>(.off)
    private let torchPromise = Ketoni<Bool>(ignoreRepeated: true)
    private let flashScenePromise = Ketoni<Bool>(false, ignoreRepeated: true)
    private let codesPipe = Kuzola<[Pelipapo]>()
    private let levelPipe = Kuzola<Float>()
    private let meter = Atomic<TlkLensMicMeter>(value: TlkLensMicMeter())
    private var runtimeErrorObserver: NSObjectProtocol?

    private var modeChange: Camera.Lupuzi = .none {
        didSet {
            if oldValue != self.modeChange {
                self.modeChangePromise.set(self.modeChange)
            }
        }
    }

    init(queue: Tafomefe, stage: TlkLensStage, configuration: Camera.Configuration, preview: TlkLensPreviewView?, secondPreview: TlkLensPreviewView?) {
        self.queue = queue
        self.stage = stage
        self.configuration = configuration
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        self.renderer = CIContext(options: [.workingColorSpace: colorSpace])
        self.preview = preview
        self.secondPreview = secondPreview
        self.captureMode = configuration.captureMode
        self.side = TlkLensSide(configuration.position)
        self.sidePromise = Ketoni<Camera.Position>(configuration.position)

        #if !targetEnvironment(simulator)
        self.setDual(configuration.isDualEnabled, announce: false)
        #endif

        self.runtimeErrorObserver = NotificationCenter.default.addObserver(forName: .AVCaptureSessionRuntimeError, object: stage.session, queue: nil, using: { [weak self] notification in
            guard let error = notification.userInfo?[AVCaptureSessionErrorKey] as? NSError else {
                return
            }
            tlkLensLog("session error: \(error)")
            guard AVError.Code(rawValue: error.code) == .mediaServicesWereReset else {
                return
            }
            queue.async {
                guard let self, self.isRunning else {
                    return
                }
                self.stage.session.startRunning()
                self.isRunning = self.stage.session.isRunning
            }
        })
    }

    deinit {
        if let runtimeErrorObserver = self.runtimeErrorObserver {
            NotificationCenter.default.removeObserver(runtimeErrorObserver)
        }
        self.mainTap.tape.with { $0 }?.cancel()
        self.secondTap.tape.with { $0 }?.cancel()
    }

    // MARK: - Session

    private func reconfigure(_ body: () -> Void) {
        self.stage.session.beginConfiguration()
        body()
        self.stage.session.commitConfiguration()
        // A changed input makes the previews' connections anew, and a new connection starts in portrait: not the
        // body's orientation on iPhone Duo's inner screen.
        let previews = [self.preview, self.secondPreview]
        Tafomefe.mainQueue().async {
            for preview in previews {
                preview?.syncOrientation()
            }
        }
    }

    func start() {
        guard !self.stage.session.isRunning else {
            return
        }
        self.stage.session.startRunning()
        self.isRunning = self.stage.session.isRunning
    }

    func stop(invalidate: Bool) {
        if invalidate, let main = self.main {
            main.resetZoom(toNeutral: true)
            self.reconfigure {
                main.detach(from: self.stage)
            }
        }
        self.stage.session.stopRunning()
        self.isRunning = false
    }

    private func setup(for side: TlkLensSide, role: TlkLensRole) -> TlkLensRig.Setup {
        switch role {
        case .solo:
            return TlkLensRig.Setup(side: side, audio: self.configuration.audio, photo: self.configuration.photo, metadata: self.configuration.metadata, preferWide: self.configuration.preferWide, captureMode: self.captureMode)
        case .dualMain:
            return TlkLensRig.Setup(side: side, audio: self.configuration.audio, photo: self.configuration.photo, metadata: self.configuration.metadata, preferWide: false, captureMode: nil)
        case .dualSecond:
            return TlkLensRig.Setup(side: side, audio: false, photo: true, metadata: false, preferWide: false, captureMode: nil)
        }
    }

    // MARK: - Wiring

    private func wire(_ rig: TlkLensRig, tap: TlkLensTap, isMain: Bool) {
        let renderer = self.renderer
        let supportsDual = TlkLensStage.supportsDual
        let isIPhoneXR = DeviceModel.current == .iPhoneXR
        rig.onFrame = { [weak tap] sampleBuffer, connection in
            guard let tap else {
                return
            }
            var front = false
            if #available(iOS 13.0, *) {
                front = connection.inputPorts.first?.sourceDevicePosition == .front
            }
            let tape = tap.tape.with { $0 }
            tape?.append(sampleBuffer)
            tap.consumer.with { $0 }?.push(sampleBuffer, mirror: front)

            let now = CACurrentMediaTime()
            let lastKept = max(tap.lastKept, tap.holdPlaceholderUntil.with { $0 })
            if TlkLensRules.keepsPlaceholder(now: now, lastKept: lastKept, isRecording: tape != nil, keptOnce: tap.keptOnce), let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) {
                tap.lastKept = now
                tap.keptOnce = true
                let blur = TlkLensRules.placeholderBlur(supportsDual: supportsDual, lowPowerMode: ProcessInfo.processInfo.isLowPowerModeEnabled, isIPhoneXR: isIPhoneXR)
                tlkLensKeepPlaceholder(pixelBuffer: pixelBuffer, front: front, blur: blur, renderer: renderer)
            }
        }
        if isMain {
            let reportsLevel = self.configuration.reportAudioLevel
            let meter = self.meter
            let levelPipe = self.levelPipe
            rig.onSound = { [weak tap] sampleBuffer in
                tap?.tape.with { $0 }?.append(sampleBuffer)
                if reportsLevel, let samples = tlkLensPCM16(sampleBuffer) {
                    var levels: [Float] = []
                    let _ = meter.modify { current in
                        var updated = current
                        levels = updated.feed(samples)
                        return updated
                    }
                    for level in levels {
                        levelPipe.putNext(level)
                    }
                }
            }
            let torchPromise = self.torchPromise
            rig.onTorchAvailability = { available in
                torchPromise.set(available)
            }
            let flashScenePromise = self.flashScenePromise
            rig.onFlashScene = { isFlashScene in
                flashScenePromise.set(isFlashScene)
            }
        } else {
            rig.onSound = nil
            rig.onTorchAvailability = nil
            rig.onFlashScene = nil
        }
    }

    // MARK: - Two cameras

    func setDual(_ requested: Bool, announce: Bool = true) {
        let enabled = requested && (self.configuration.captureMode == nil || self.stage.isMultiCam)
        guard enabled != self.isDual else {
            return
        }
        self.isDual = enabled
        if announce {
            self.modeChange = .dualCamera
        }

        self.stage.session.stopRunning()
        if enabled {
            let main = TlkLensRig(role: .dualMain)
            let second = TlkLensRig(role: .dualSecond)
            self.reconfigure {
                self.main?.detach(from: self.stage)
                self.second?.detach(from: self.stage)
                // The big picture is always the back camera's rig; which one the screen shows big is `side`.
                main.attach(to: self.stage, setup: self.setup(for: .back, role: .dualMain), preview: self.preview, queue: self.queue)
                second.attach(to: self.stage, setup: self.setup(for: .front, role: .dualSecond), preview: self.secondPreview, queue: self.queue)
            }
            self.main = main
            self.second = second
            self.wire(main, tap: self.mainTap, isMain: true)
            self.wire(second, tap: self.secondTap, isMain: false)
        } else {
            let main = TlkLensRig(role: .solo)
            self.reconfigure {
                self.main?.detach(from: self.stage)
                self.second?.detach(from: self.stage)
                main.attach(to: self.stage, setup: self.setup(for: self.side, role: .solo), preview: self.preview, queue: self.queue)
            }
            self.main = main
            self.second = nil
            self.wire(main, tap: self.mainTap, isMain: true)
            let codesPipe = self.codesPipe
            main.onCodes = { codes in
                codesPipe.putNext(codes)
            }
        }
        self.stage.session.startRunning()
        self.isRunning = self.stage.session.isRunning

        guard announce else {
            return
        }
        guard #available(iOS 13.0, *), let preview = self.preview else {
            self.queue.after(0.4) {
                self.modeChange = .none
            }
            return
        }
        let shown: Ludadet<Bool, Vudakuf>
        if enabled, let secondPreview = self.secondPreview {
            shown = combineLatest(preview.isPreviewing, secondPreview.isPreviewing)
            |> map { first, second in
                return first && second
            }
            |> filter { $0 }
            |> take(1)
            |> delay(0.1, queue: self.queue)
        } else {
            shown = preview.isPreviewing
            |> filter { $0 }
            |> take(1)
        }
        let _ = (shown |> deliverOn(self.queue)).startStandalone(next: { [weak self] _ in
            self?.modeChange = .none
        })
    }

    // MARK: - Side

    var sideSignal: Ludadet<Camera.Position, Vudakuf> {
        return self.sidePromise.get()
    }

    private func announceSide(_ side: TlkLensSide) {
        self.side = side
        self.sidePromise.set(side.position)
    }

    func flip() {
        guard let main = self.main else {
            return
        }
        let target: TlkLensSide = self.side == .back ? .front : .back
        if self.isDual == true {
            // Both cameras run already: only which one is the big picture changes.
            self.announceSide(target)
            self.mainTap.tape.with { $0 }?.noteFlip(to: target)
            return
        }
        self.stage.session.stopRunning()
        let next: TlkLensSide = main.side == .back ? .front : .back
        self.reconfigure {
            main.detach(from: self.stage)
            self.announceSide(next)
            self.modeChange = .position
            main.attach(to: self.stage, setup: self.setup(for: next, role: .solo), preview: self.preview, queue: self.queue)
        }
        self.queue.after(0.5) {
            self.modeChange = .none
        }
        self.stage.session.startRunning()
        self.isRunning = self.stage.session.isRunning
    }

    func setSide(_ position: Camera.Position) {
        let target = TlkLensSide(position)
        self.reconfigure {
            self.main?.detach(from: self.stage)
            self.announceSide(target)
            self.modeChange = .position
            self.main?.attach(to: self.stage, setup: self.setup(for: target, role: self.main?.role ?? .solo), preview: self.preview, queue: self.queue)
        }
        self.queue.after(0.5) {
            self.modeChange = .none
        }
    }

    // MARK: - Photo ⇄ video

    func setCaptureMode(_ mode: Fatero, completion: @escaping () -> Void) {
        let changes = self.captureMode != mode
        let isRecording = self.mainTap.tape.with { $0 } != nil
        if !changes || isRecording {
            completion()
            return
        }
        self.captureMode = mode
        guard let main = self.main, TlkLensModeSwitch.reconfigures(changesMode: changes, isRecording: isRecording, isDual: self.second != nil) else {
            completion()
            return
        }
        self.modeChange = .captureMode
        let generation = self.modeSwitchGeneration.next()
        let zoom = main.zoomFactor
        self.reconfigure {
            main.detach(from: self.stage)
            main.attach(to: self.stage, setup: self.setup(for: self.side, role: .solo), preview: self.preview, queue: self.queue)
        }
        if let zoom {
            main.setZoom(factor: zoom)
        }

        let once = Savanuv()
        let watching = Kuzapedu()
        let finish: () -> Void = { [weak self] in
            guard once.claim() else {
                return
            }
            watching.dispose()
            if let self, self.modeChange == .captureMode, self.modeSwitchGeneration.isCurrent(generation) {
                self.modeChange = .none
            }
            completion()
        }
        if #available(iOS 13.0, *), let preview = self.preview {
            watching.set((preview.isPreviewing
            |> filter { $0 }
            |> take(1)
            |> delay(0.1, queue: self.queue)
            |> deliverOn(self.queue)).startStandalone(next: { _ in
                finish()
            }))
            self.queue.after(cameraCaptureModeChangeTimeout) {
                finish()
            }
        } else {
            self.queue.after(0.4) {
                finish()
            }
        }
    }

    // MARK: - Focus, exposure, zoom, torch

    func focus(at point: CGPoint, autoFocus: Bool) {
        self.main?.focus(
            at: point,
            focusMode: autoFocus ? .continuousAutoFocus : .autoFocus,
            exposureMode: autoFocus ? .continuousAutoExposure : .autoExpose,
            watchesSubject: true
        )
    }

    func setFrameRate(_ rate: Double) {
        self.main?.setFrameRate(rate)
    }

    func beginExposureChange() {
        guard let main = self.main else {
            return
        }
        main.focus(at: main.focusPoint, focusMode: .locked, exposureMode: .locked, watchesSubject: false)
    }

    func setExposure(_ slider: CGFloat) {
        self.main?.setExposure(slider: Float(slider))
    }

    func endExposureChange() {
        guard let main = self.main else {
            return
        }
        main.focus(at: main.focusPoint, focusMode: .autoFocus, exposureMode: .autoExpose, watchesSubject: true)
    }

    func setZoom(level: CGFloat) {
        self.main?.setZoom(level: level)
    }

    func multiplyZoom(by delta: CGFloat) {
        self.main?.multiplyZoom(by: delta)
    }

    func setZoom(scale: CGFloat) {
        self.main?.setZoom(scale: scale)
    }

    func rampZoom(to factor: CGFloat, rate: CGFloat) {
        self.main?.rampZoom(to: factor, rate: rate)
    }

    func setTorch(_ active: Bool) {
        self.main?.setTorch(active ? .on : .off)
    }

    var hasTorch: Ludadet<Bool, Vudakuf> {
        return self.torchPromise.get()
    }

    var isFlashScene: Ludadet<Bool, Vudakuf> {
        return self.flashScenePromise.get()
    }

    var flashMode: Ludadet<Camera.FlashMode, Vudakuf> {
        return self.flashModePromise.get()
    }

    func setFlashMode(_ mode: Camera.FlashMode) {
        self.flash = mode
        self.flashModePromise.set(mode)
    }

    // MARK: - Frames and signals

    func setMainConsumer(_ output: Roforumo?) {
        let _ = self.mainTap.consumer.swap(output)
    }

    func setSecondConsumer(_ output: Roforumo?) {
        let _ = self.secondTap.consumer.swap(output)
    }

    var codes: Ludadet<[Pelipapo], Vudakuf> {
        return self.codesPipe.signal()
    }

    var level: Ludadet<Float, Vudakuf> {
        return self.levelPipe.signal()
    }

    var modeChanges: Ludadet<Camera.Lupuzi, Vudakuf> {
        return self.modeChangePromise.get()
    }

    var firstFrame: Ludadet<UIImage?, Vudakuf> {
        return .single(self.mainTap.tape.with { $0 }?.firstFrame)
    }

    // MARK: - Photos

    private var shotOrientation: AVCaptureVideoOrientation {
        return self.preview?.previewLayer.connection?.videoOrientation ?? .portrait
    }

    func takePhoto() -> Ludadet<Nagirak, Vudakuf> {
        guard let main = self.main else {
            #if targetEnvironment(simulator)
            return tlkLensSimulatorShot(side: self.side)
            #else
            return .complete()
            #endif
        }
        let orientation = self.shotOrientation
        guard let second = self.second else {
            return main.shoot(orientation: orientation, flash: self.flash, renderer: self.renderer)
        }
        let bigIsFront = self.side == .front
        return combineLatest(
            main.shoot(orientation: orientation, flash: self.flash, renderer: self.renderer),
            second.shoot(orientation: orientation, flash: self.flash, renderer: self.renderer)
        )
        |> map { back, front -> Nagirak in
            if case let .finished(backImage, _, _) = back, case let .finished(frontImage, _, _) = front {
                if bigIsFront {
                    return .finished(frontImage, backImage, CACurrentMediaTime())
                }
                return .finished(backImage, frontImage, CACurrentMediaTime())
            }
            if case .failed = back {
                return .failed
            }
            if case .failed = front {
                return .failed
            }
            return .began
        }
        |> distinctUntilChanged
    }

    // MARK: - Recording

    func startRecording() -> Ludadet<Danevit, Tunimo> {
        guard let main = self.main else {
            return .complete()
        }
        main.setTorch(tlkLensTorchMode(self.flash))

        let hold = CACurrentMediaTime() + TlkLensRules.placeholderHoldOnRecording
        let _ = self.mainTap.holdPlaceholderUntil.swap(hold)
        let _ = self.secondTap.holdPlaceholderUntil.swap(hold)

        let orientation = self.shotOrientation
        guard let second = self.second else {
            return self.roll(main, tap: self.mainTap, orientation: orientation, flipAtStart: nil)
        }
        return combineLatest(
            self.roll(main, tap: self.mainTap, orientation: orientation, flipAtStart: self.side),
            self.roll(second, tap: self.secondTap, orientation: .portrait, flipAtStart: nil)
        )
        |> map { mainData, _ in
            return mainData
        }
    }

    private func roll(_ rig: TlkLensRig, tap: TlkLensTap, orientation: AVCaptureVideoOrientation, flipAtStart: TlkLensSide?) -> Ludadet<Danevit, Tunimo> {
        guard tap.tape.with({ $0 }) == nil else {
            return .complete()
        }
        let codec: AVVideoCodecType = tlkLensHasHEVCEncoder ? .hevc : .h264
        guard let videoSettings = rig.frames.recommendedVideoSettings(forVideoCodecType: codec, assetWriterOutputFileType: .mp4) else {
            return .complete()
        }
        let isLandscape = orientation == .landscapeLeft || orientation == .landscapeRight
        let dimensions = cameraRecordedDimensions(captureMode: rig.captureMode, videoSettings: videoSettings, isLandscape: isLandscape)

        var audioSettings: [String: Any]?
        if rig.recordsSound {
            guard let settings = rig.sound.recommendedAudioSettingsForAssetWriter(writingTo: .mp4), !settings.isEmpty else {
                tlkLensLog("no audio settings at recording start")
                return .fail(.audioInitializationError)
            }
            audioSettings = settings
        }

        let path = NSTemporaryDirectory() + UUID().uuidString + ".mp4"
        let finished = Promise<Riruman>()
        tap.finished = finished
        guard let tape = TlkLensTape(
            fileURL: URL(fileURLWithPath: path),
            videoSettings: videoSettings,
            audioSettings: audioSettings,
            orientation: TlkLensOrientation(orientation),
            renderer: self.renderer,
            onFinish: { outcome in
                switch outcome {
                case let .written(firstFrame, duration, flips):
                    finished.set(.single(.finished(
                        main: Riruman.Result(path: path, thumbnail: firstFrame ?? UIImage(), isMirrored: false, dimensions: dimensions),
                        additional: nil,
                        duration: duration,
                        positionChangeTimestamps: flips.map { ($0.0 == .front, $0.1) },
                        captureTimestamp: CACurrentMediaTime()
                    )))
                case .failed:
                    finished.set(.single(.failed))
                }
            }
        ) else {
            return .fail(.videoRecorderInitializationError)
        }
        tape.begin()
        if let flipAtStart {
            tape.noteFlip(to: flipAtStart, at: .zero)
        }
        let _ = tap.tape.swap(tape)

        return Ludadet { [weak tape] subscriber in
            let timer = TlkReactive.Timer(timeout: 0.09, repeat: true, completion: {
                subscriber.putNext(Danevit(duration: tape?.duration ?? 0.0, filePath: path))
            }, queue: Tafomefe.mainQueue())
            timer.start()
            return Zelemefa {
                timer.invalidate()
            }
        }
    }

    private func unroll(_ tap: TlkLensTap) -> Ludadet<Riruman, Vudakuf> {
        guard let tape = tap.tape.with({ $0 }), tape.isActive else {
            return .complete()
        }
        tape.end()
        return tap.finished.get()
        |> take(1)
        |> afterDisposed { [weak tap] in
            let _ = tap?.tape.swap(nil)
        }
    }

    func stopRecording() -> Ludadet<Riruman, Vudakuf> {
        guard self.main != nil else {
            return .complete()
        }
        guard self.second != nil else {
            let mirrored = self.side == .front
            return self.unroll(self.mainTap)
            |> map { result -> Riruman in
                guard case let .finished(clip, _, duration, flips, captureTimestamp) = result else {
                    return result
                }
                var thumbnail = clip.thumbnail
                if mirrored, let image = thumbnail.cgImage {
                    thumbnail = UIImage(cgImage: image, scale: 1.0, orientation: .leftMirrored)
                }
                return .finished(
                    main: Riruman.Result(path: clip.path, thumbnail: thumbnail, isMirrored: mirrored, dimensions: clip.dimensions),
                    additional: nil,
                    duration: duration,
                    positionChangeTimestamps: flips,
                    captureTimestamp: captureTimestamp
                )
            }
        }
        return combineLatest(self.unroll(self.mainTap), self.unroll(self.secondTap))
        |> map { back, front -> Riruman in
            guard case let .finished(backClip, _, duration, flips, _) = back, case let .finished(frontClip, _, _, _, _) = front else {
                return .failed
            }
            var thumbnail = frontClip.thumbnail
            if let image = thumbnail.cgImage {
                thumbnail = UIImage(cgImage: image, scale: 1.0, orientation: .leftMirrored)
            }
            return .finished(
                main: backClip,
                additional: Riruman.Result(path: frontClip.path, thumbnail: thumbnail, isMirrored: true, dimensions: frontClip.dimensions),
                duration: duration,
                positionChangeTimestamps: flips,
                captureTimestamp: CACurrentMediaTime()
            )
        }
    }
}

private func tlkLensTorchMode(_ flash: Camera.FlashMode) -> AVCaptureDevice.TorchMode {
    switch flash {
    case .on:
        return .on
    case .auto:
        return .auto
    case .off:
        return .off
    @unknown default:
        return .off
    }
}

/// Keeps a blurred copy of a frame as the next opening's placeholder, off the capture queue.
private func tlkLensKeepPlaceholder(pixelBuffer: CVPixelBuffer, front: Bool, blur: Double, renderer: CIContext) {
    DispatchQueue.global(qos: .utility).async {
        var picture = CIImage(cvPixelBuffer: pixelBuffer)
        let extent = picture.extent
        if front {
            // The sensor's frame is landscape: a vertical flip here is the selfie's mirror once shown upright.
            picture = picture.transformed(by: CGAffineTransform(scaleX: 1.0, y: -1.0).translatedBy(x: 0.0, y: -extent.height))
        }
        picture = picture.clampedToExtent().applyingGaussianBlur(sigma: blur).cropped(to: extent)
        guard let image = renderer.createCGImage(picture, from: extent) else {
            return
        }
        TlkLensPlaceholders.keep(UIImage(cgImage: image, scale: 1.0, orientation: .right), front: front)
    }
}

/// The 16-bit samples of a microphone buffer, or nil for any other sample format.
private func tlkLensPCM16(_ sampleBuffer: CMSampleBuffer) -> [Int16]? {
    guard let format = CMSampleBufferGetFormatDescription(sampleBuffer), let description = CMAudioFormatDescriptionGetStreamBasicDescription(format)?.pointee else {
        return nil
    }
    guard description.mFormatID == kAudioFormatLinearPCM, description.mBitsPerChannel == 16, description.mFormatFlags & kAudioFormatFlagIsSignedInteger != 0 else {
        return nil
    }
    guard let block = CMSampleBufferGetDataBuffer(sampleBuffer) else {
        return nil
    }
    var length = 0
    var pointer: UnsafeMutablePointer<Int8>?
    guard CMBlockBufferGetDataPointer(block, atOffset: 0, lengthAtOffsetOut: &length, totalLengthOut: nil, dataPointerOut: &pointer) == kCMBlockBufferNoErr, let pointer else {
        return nil
    }
    let count = length / MemoryLayout<Int16>.size
    return pointer.withMemoryRebound(to: Int16.self, capacity: count) { samples in
        return Array(UnsafeBufferPointer(start: samples, count: count))
    }
}

/// Whether the device encodes HEVC in hardware (recordings then take HEVC, half the size of H.264).
private let tlkLensHasHEVCEncoder: Bool = {
    var encoderID: CFString?
    var properties: CFDictionary?
    let status = VTCopySupportedPropertyDictionaryForEncoder(width: 1920, height: 1080, codecType: kCMVideoCodecType_HEVC, encoderSpecification: nil, encoderIDOut: &encoderID, supportedPropertiesOut: &properties)
    return status == noErr
}()
