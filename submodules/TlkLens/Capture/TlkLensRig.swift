import Foundation
import UIKit
import AVFoundation
import CoreMedia
import TlkReactive
import Bimozis
import Zelopu
import TlkLens

/// The capture session a camera runs, and whether it can run two cameras at once.
final class TlkLensStage {
    let session: AVCaptureSession
    let isMultiCam: Bool

    init(multiCam: Bool) {
        if #available(iOS 13.0, *), multiCam {
            self.session = AVCaptureMultiCamSession()
            self.isMultiCam = true
        } else {
            self.session = AVCaptureSession()
            self.isMultiCam = false
        }
        self.session.sessionPreset = .inputPriority
        self.session.automaticallyConfiguresApplicationAudioSession = false
        self.session.automaticallyConfiguresCaptureDeviceForWideColor = false
        self.session.usesApplicationAudioSession = true
    }

    /// Whether this device can run the back and front cameras at once (never on an iPad, where the second camera's
    /// picture-in-picture has no room).
    static var supportsDual: Bool {
        if #available(iOS 13.0, *) {
            return AVCaptureMultiCamSession.isMultiCamSupported && !DeviceModel.current.isIpad
        }
        return false
    }

    func contains(_ output: AVCaptureOutput) -> Bool {
        return self.session.outputs.contains(where: { $0 === output })
    }

    func contains(_ input: AVCaptureInput) -> Bool {
        return self.session.inputs.contains(where: { $0 === input })
    }

    func contains(_ connection: AVCaptureConnection) -> Bool {
        return self.session.connections.contains(where: { $0 === connection })
    }
}

extension TlkLensSide {
    init(_ position: AVCaptureDevice.Position) {
        self = position == .front ? .front : .back
    }

    var position: AVCaptureDevice.Position {
        switch self {
        case .back:
            return .back
        case .front:
            return .front
        }
    }
}

extension TlkLensKind {
    @available(iOS 13.0, *)
    var deviceType: AVCaptureDevice.DeviceType {
        switch self {
        case .triple:
            return .builtInTripleCamera
        case .dualWide:
            return .builtInDualWideCamera
        case .dual:
            return .builtInDualCamera
        case .wide:
            return .builtInWideAngleCamera
        case .telephoto:
            return .builtInTelephotoCamera
        case .ultraWide:
            return .builtInUltraWideCamera
        case .trueDepth:
            return .builtInTrueDepthCamera
        }
    }

    @available(iOS 13.0, *)
    init?(_ deviceType: AVCaptureDevice.DeviceType) {
        switch deviceType {
        case .builtInTripleCamera:
            self = .triple
        case .builtInDualWideCamera:
            self = .dualWide
        case .builtInDualCamera:
            self = .dual
        case .builtInWideAngleCamera:
            self = .wide
        case .builtInTelephotoCamera:
            self = .telephoto
        case .builtInUltraWideCamera:
            self = .ultraWide
        case .builtInTrueDepthCamera:
            self = .trueDepth
        default:
            return nil
        }
    }
}

extension TlkLensOrientation {
    init(_ orientation: AVCaptureVideoOrientation) {
        switch orientation {
        case .portrait:
            self = .portrait
        case .portraitUpsideDown:
            self = .portraitUpsideDown
        case .landscapeLeft:
            self = .landscapeLeft
        case .landscapeRight:
            self = .landscapeRight
        @unknown default:
            self = .portrait
        }
    }

    var captureOrientation: Kavesos {
        switch self {
        case .portrait:
            return .portrait
        case .portraitUpsideDown:
            return .portraitUpsideDown
        case .landscapeLeft:
            return .landscapeLeft
        case .landscapeRight:
            return .landscapeRight
        }
    }
}

/// One camera of a session: its device and input, its outputs and (in a multi-camera session) the connections between
/// them, and the device's controls. Lives on the camera's session queue; the outputs call back on their own queues.
final class TlkLensRig: NSObject {
    let role: TlkLensRole
    private(set) var side: TlkLensSide = .back

    private(set) var device: AVCaptureDevice?
    private(set) var microphone: AVCaptureDevice?
    private var videoInput: AVCaptureDeviceInput?
    private var audioInput: AVCaptureDeviceInput?

    let frames = AVCaptureVideoDataOutput()
    let sound = AVCaptureAudioDataOutput()
    let stills = AVCapturePhotoOutput()
    let codes = AVCaptureMetadataOutput()

    private var ownConnections: [AVCaptureConnection] = []
    private let shots = Atomic<[Int64: TlkLensShot]>(value: [:])
    private(set) var captureMode: Fatero?
    /// The photo size a photo-mode format allows, chosen with the format.
    private var photoSize: CMVideoDimensions?
    private var hasFullSizePhotos = false
    /// Whether sound reaches this rig's audio output (and so its recordings).
    private(set) var recordsSound = false

    private let framesQueue = DispatchQueue(label: "me.telenok.lens.frames", qos: .userInitiated)
    private let soundQueue = DispatchQueue(label: "me.telenok.lens.sound")
    private let codesQueue = DispatchQueue(label: "me.telenok.lens.codes")

    /// Every video frame and audio sample, on the outputs' queues.
    var onFrame: ((CMSampleBuffer, AVCaptureConnection) -> Void)?
    var onSound: ((CMSampleBuffer) -> Void)?
    var onCodes: (([Pelipapo]) -> Void)?
    /// The device's flash availability and the photo output's "a flash would fire" flag, on any queue.
    var onTorchAvailability: ((Bool) -> Void)?
    var onFlashScene: ((Bool) -> Void)?

    private var torchObservation: NSKeyValueObservation?
    private var flashSceneObservation: NSKeyValueObservation?
    private var subjectAreaObserver: NSObjectProtocol?
    /// Where the camera focuses and meters, in the device's unit coordinates.
    private(set) var focusPoint = CGPoint(x: 0.5, y: 0.5)

    init(role: TlkLensRole) {
        self.role = role
        super.init()

        if #available(iOS 13.0, *) {
            self.stills.maxPhotoQualityPrioritization = .balanced
        }
        self.frames.alwaysDiscardsLateVideoFrames = false
        self.frames.videoSettings = [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_420YpCbCr8BiPlanarFullRange]
        self.flashSceneObservation = self.stills.observe(\.isFlashScene, options: [.initial, .new], changeHandler: { [weak self] output, _ in
            self?.onFlashScene?(output.isFlashScene)
        })
    }

    deinit {
        self.frames.setSampleBufferDelegate(nil, queue: nil)
        self.sound.setSampleBufferDelegate(nil, queue: nil)
        self.torchObservation?.invalidate()
        self.flashSceneObservation?.invalidate()
        if let subjectAreaObserver = self.subjectAreaObserver {
            NotificationCenter.default.removeObserver(subjectAreaObserver)
        }
    }

    // MARK: - Configuration (inside the session's begin/commit)

    struct Setup {
        var side: TlkLensSide
        var audio: Bool
        var photo: Bool
        var metadata: Bool
        var preferWide: Bool
        var captureMode: Fatero?
        /// Whether this configuration may take or drop the microphone (a flip of the round camera keeps it).
        var touchesAudio: Bool = true
    }

    func attach(to stage: TlkLensStage, setup: Setup, preview: TlkLensPreviewView?, queue: Tafomefe) {
        self.side = setup.side
        let captureMode = self.role == .solo ? setup.captureMode : nil
        self.captureMode = captureMode
        let audio = cameraAttachesAudio(captureMode: captureMode, configuredAudio: setup.audio) && setup.touchesAudio

        self.useDevice(self.pickDevice(side: setup.side), queue: queue)
        if setup.touchesAudio {
            self.microphone = AVCaptureDevice.default(for: .audio)
        }
        self.chooseFormat(preferWide: setup.preferWide, captureMode: captureMode)

        // Inputs.
        if let device = self.device, let input = try? AVCaptureDeviceInput(device: device), stage.session.canAddInput(input) {
            if stage.isMultiCam {
                stage.session.addInputWithNoConnections(input)
            } else {
                stage.session.addInput(input)
            }
            self.videoInput = input
        } else {
            tlkLensLog("no video input for \(setup.side)")
        }
        if audio, let microphone = self.microphone, let input = try? AVCaptureDeviceInput(device: microphone), stage.session.canAddInput(input) {
            stage.session.addInput(input)
            self.audioInput = input
        }

        // Outputs.
        if stage.session.canAddOutput(self.frames) {
            if stage.isMultiCam {
                stage.session.addOutputWithNoConnections(self.frames)
            } else {
                stage.session.addOutput(self.frames)
            }
            self.frames.setSampleBufferDelegate(self, queue: self.framesQueue)
        } else {
            tlkLensLog("no video output")
        }
        if audio, stage.session.canAddOutput(self.sound) {
            stage.session.addOutput(self.sound)
            self.sound.setSampleBufferDelegate(self, queue: self.soundQueue)
        }
        var soundIsWired = false
        if let audioInput = self.audioInput {
            soundIsWired = stage.contains(audioInput as AVCaptureInput) && stage.contains(self.sound as AVCaptureOutput)
        }
        self.recordsSound = audio && soundIsWired
        if setup.photo, stage.session.canAddOutput(self.stills) {
            if stage.isMultiCam {
                stage.session.addOutputWithNoConnections(self.stills)
            } else {
                stage.session.addOutput(self.stills)
            }
        }
        if setup.metadata, stage.session.canAddOutput(self.codes) {
            stage.session.addOutput(self.codes)
            self.codes.setMetadataObjectsDelegate(self, queue: self.codesQueue)
            if self.codes.availableMetadataObjectTypes.contains(.qr) {
                self.codes.metadataObjectTypes = [.qr]
            }
        }

        // A multi-camera session connects nothing by itself: the lens's port goes to the preview, the frames and the
        // stills by hand.
        if #available(iOS 13.0, *), stage.isMultiCam, let device = self.device, let input = self.videoInput {
            let ports = input.ports(for: .video, sourceDeviceType: device.deviceType, sourceDevicePosition: device.position)
            if let port = ports.first {
                if let preview {
                    let connection = AVCaptureConnection(inputPort: port, videoPreviewLayer: preview.previewLayer)
                    self.connect(connection, on: stage)
                }
                self.connect(AVCaptureConnection(inputPorts: ports, output: self.frames), on: stage)
                if setup.photo {
                    self.connect(AVCaptureConnection(inputPorts: ports, output: self.stills), on: stage)
                }
            } else {
                tlkLensLog("no video port")
            }
        }

        if setup.photo, case .photo = captureMode {
            self.useFullSizePhotos(on: stage)
        } else if self.hasFullSizePhotos {
            self.useVideoSizePhotos()
        }

        if let connection = self.frames.connection(with: .video), connection.isVideoStabilizationSupported {
            connection.preferredVideoStabilizationMode = .standard
        }

        self.resetZoom(toNeutral: self.role != .dualSecond)
    }

    private func connect(_ connection: AVCaptureConnection, on stage: TlkLensStage) {
        if stage.session.canAddConnection(connection) {
            stage.session.addConnection(connection)
            self.ownConnections.append(connection)
        } else {
            tlkLensLog("connection refused")
        }
    }

    /// Takes the rig out of the session; `keepAudio` leaves the microphone and its output in place.
    func detach(from stage: TlkLensStage, keepAudio: Bool = false) {
        for connection in self.ownConnections where stage.contains(connection) {
            stage.session.removeConnection(connection)
        }
        self.ownConnections.removeAll()

        for output in [self.frames, self.stills, self.codes] as [AVCaptureOutput] where stage.contains(output) {
            stage.session.removeOutput(output)
        }
        if let input = self.videoInput, stage.contains(input) {
            stage.session.removeInput(input)
        }
        self.videoInput = nil
        if !keepAudio {
            if stage.contains(self.sound) {
                stage.session.removeOutput(self.sound)
            }
            if let input = self.audioInput, stage.contains(input) {
                stage.session.removeInput(input)
            }
            self.audioInput = nil
            self.recordsSound = false
        }
    }

    // MARK: - Device

    private func pickDevice(side: TlkLensSide) -> AVCaptureDevice? {
        let position = side.position
        guard #available(iOS 13.0, *) else {
            return AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: position)
        }
        for kind in TlkLensRules.devicePreference(side: side, role: self.role) {
            if let device = AVCaptureDevice.default(kind.deviceType, for: .video, position: position) {
                return device
            }
        }
        tlkLensLog("no camera at the \(side)")
        return nil
    }

    private func useDevice(_ device: AVCaptureDevice?, queue: Tafomefe) {
        guard device !== self.device else {
            return
        }
        self.torchObservation?.invalidate()
        self.torchObservation = nil
        if let subjectAreaObserver = self.subjectAreaObserver {
            NotificationCenter.default.removeObserver(subjectAreaObserver)
            self.subjectAreaObserver = nil
        }

        self.device = device

        if let device {
            self.torchObservation = device.observe(\.isFlashAvailable, options: [.initial, .new], changeHandler: { [weak self] device, _ in
                self?.onTorchAvailability?(device.isFlashAvailable)
            })
            // The subject moved away from where the user tapped: back to watching the whole frame.
            self.subjectAreaObserver = NotificationCenter.default.addObserver(forName: .AVCaptureDeviceSubjectAreaDidChange, object: device, queue: nil, using: { [weak self] _ in
                queue.async {
                    self?.focus(at: CGPoint(x: 0.5, y: 0.5), focusMode: .continuousAutoFocus, exposureMode: .continuousAutoExposure, watchesSubject: false)
                }
            })
        } else {
            self.onTorchAvailability?(false)
        }
    }

    private func change(_ body: (AVCaptureDevice) -> Void) {
        guard let device = self.device else {
            return
        }
        do {
            try device.lockForConfiguration()
        } catch {
            tlkLensLog("device locked: \(error)")
            return
        }
        body(device)
        device.unlockForConfiguration()
    }

    private func chooseFormat(preferWide: Bool, captureMode: Fatero?) {
        self.photoSize = nil
        self.change { device in
            var candidates: [AVCaptureDevice.Format] = []
            var descriptors: [Tilorut] = []
            for format in device.formats {
                // Photo-only formats (no video frames at the format's size) are not for a live camera.
                if format.mediaType != .video || (format.value(forKey: "isPhotoFormat") as? Bool) == true {
                    continue
                }
                descriptors.append(tlkLensDescribe(format, index: candidates.count))
                candidates.append(format)
            }
            let limit = TlkLensRules.videoFrameLimit(role: self.role, preferWide: preferWide)
            let rule = cameraFormatRule(captureMode: captureMode, legacyMaxDimensions: Tilorut.Dimensions(width: limit.width, height: limit.height))
            if let chosen = cameraPreferredFormat(formats: descriptors, rule: rule, maxFramerate: TlkLensRules.frameRate) {
                device.activeFormat = candidates[chosen.index]
                if case .photo = rule, let size = cameraPreferredPhotoDimensions(for: chosen) {
                    self.photoSize = CMVideoDimensions(width: size.width, height: size.height)
                }
            } else {
                tlkLensLog("no format fits")
            }

            if let duration = tlkLensFrameDuration(device: device, rate: TlkLensRules.frameRate) {
                device.activeVideoMinFrameDuration = duration
                device.activeVideoMaxFrameDuration = duration
            }
            if device.isLowLightBoostSupported {
                device.automaticallyEnablesLowLightBoostWhenAvailable = true
            }
            if device.isExposureModeSupported(.continuousAutoExposure) {
                device.exposureMode = .continuousAutoExposure
            }
        }
    }

    private func useFullSizePhotos(on stage: TlkLensStage) {
        guard stage.contains(self.stills) else {
            return
        }
        if #available(iOS 16.0, *) {
            guard let size = self.photoSize, let format = self.device?.activeFormat else {
                return
            }
            if format.supportedMaxPhotoDimensions.contains(where: { $0.width == size.width && $0.height == size.height }) {
                self.stills.maxPhotoDimensions = size
                self.hasFullSizePhotos = true
            }
        } else {
            self.stills.isHighResolutionCaptureEnabled = true
            self.hasFullSizePhotos = true
        }
    }

    private func useVideoSizePhotos() {
        self.hasFullSizePhotos = false
        if #available(iOS 16.0, *) {
            guard let format = self.device?.activeFormat else {
                return
            }
            let frame = CMVideoFormatDescriptionGetDimensions(format.formatDescription)
            let sizes = format.supportedMaxPhotoDimensions
            if let same = sizes.first(where: { $0.width == frame.width && $0.height == frame.height }) {
                self.stills.maxPhotoDimensions = same
            } else if let smallest = sizes.min(by: { Int64($0.width) * Int64($0.height) < Int64($1.width) * Int64($1.height) }) {
                self.stills.maxPhotoDimensions = smallest
            }
        } else if self.stills.isHighResolutionCaptureEnabled {
            self.stills.isHighResolutionCaptureEnabled = false
        }
    }

    // MARK: - Controls

    func setFrameRate(_ rate: Double) {
        self.change { device in
            if let duration = tlkLensFrameDuration(device: device, rate: rate) {
                device.activeVideoMinFrameDuration = duration
                device.activeVideoMaxFrameDuration = duration
            }
        }
    }

    func focus(at point: CGPoint, focusMode: AVCaptureDevice.FocusMode, exposureMode: AVCaptureDevice.ExposureMode, watchesSubject: Bool) {
        self.focusPoint = point
        self.change { device in
            if device.isExposurePointOfInterestSupported && device.isExposureModeSupported(exposureMode) {
                device.exposurePointOfInterest = point
                device.exposureMode = exposureMode
            }
            if device.isFocusPointOfInterestSupported && device.isFocusModeSupported(focusMode) {
                device.focusPointOfInterest = point
                device.focusMode = focusMode
            }
            device.isSubjectAreaChangeMonitoringEnabled = watchesSubject
            if device.exposureTargetBias != 0.0 {
                device.setExposureTargetBias(0.0, completionHandler: nil)
            }
        }
    }

    func setExposure(slider: Float) {
        self.change { device in
            let bias = TlkLensRules.exposureBias(slider: slider, lowestBias: device.minExposureTargetBias, highestBias: device.maxExposureTargetBias)
            device.setExposureTargetBias(bias, completionHandler: nil)
        }
    }

    func setTorch(_ mode: AVCaptureDevice.TorchMode) {
        self.change { device in
            if device.isTorchModeSupported(mode) {
                device.torchMode = mode
            }
        }
    }

    var zoomFactor: CGFloat? {
        return self.device?.videoZoomFactor
    }

    private func neutralZoom(_ device: AVCaptureDevice) -> CGFloat {
        guard #available(iOS 13.0, *) else {
            return 1.0
        }
        let kinds = device.constituentDevices.compactMap { TlkLensKind($0.deviceType) }
        guard kinds.count == device.constituentDevices.count else {
            return 1.0
        }
        let factors = device.virtualDeviceSwitchOverVideoZoomFactors.map { CGFloat($0.doubleValue) }
        return TlkLensRules.neutralZoom(constituents: kinds, switchOverFactors: factors)
    }

    private func clamped(_ value: CGFloat, _ device: AVCaptureDevice) -> CGFloat {
        return TlkLensRules.clampZoom(value, lowest: device.minAvailableVideoZoomFactor, highest: device.maxAvailableVideoZoomFactor)
    }

    func setZoom(factor: CGFloat) {
        self.change { device in
            device.videoZoomFactor = self.clamped(factor, device)
        }
    }

    func setZoom(level: CGFloat) {
        self.change { device in
            device.videoZoomFactor = self.clamped(TlkLensRules.zoomForLevel(level, neutral: self.neutralZoom(device)), device)
        }
    }

    func setZoom(scale: CGFloat) {
        self.change { device in
            device.videoZoomFactor = self.clamped(TlkLensRules.zoomForScale(scale, neutral: self.neutralZoom(device)), device)
        }
    }

    func multiplyZoom(by delta: CGFloat) {
        self.change { device in
            device.videoZoomFactor = self.clamped(device.videoZoomFactor * delta, device)
        }
    }

    func rampZoom(to factor: CGFloat, rate: CGFloat) {
        self.change { device in
            device.ramp(toVideoZoomFactor: self.clamped(factor, device), withRate: Float(rate))
        }
    }

    func resetZoom(toNeutral: Bool) {
        self.change { device in
            let target = toNeutral ? self.neutralZoom(device) : device.minAvailableVideoZoomFactor
            device.videoZoomFactor = self.clamped(target, device)
        }
    }

    // MARK: - Stills

    /// Takes a photo; the shot reports on any queue. The output holds its delegate weakly, so the rig keeps the shot
    /// until its result is no longer watched.
    func shoot(orientation: AVCaptureVideoOrientation, flash: AVCaptureDevice.FlashMode, renderer: CIContext) -> Ludadet<Nagirak, Vudakuf> {
        var mirrored = false
        if let connection = self.stills.connection(with: .video) {
            if connection.isVideoOrientationSupported {
                connection.videoOrientation = orientation
            }
            if #available(iOS 13.0, *) {
                mirrored = connection.inputPorts.first?.sourceDevicePosition == .front
            }
        }

        let encoded = self.captureMode == .photo
        let settings: AVCapturePhotoSettings
        if encoded {
            let codec: AVVideoCodecType = self.stills.availablePhotoCodecTypes.contains(.hevc) ? .hevc : .jpeg
            settings = AVCapturePhotoSettings(format: [AVVideoCodecKey: codec])
            if #available(iOS 16.0, *) {
                settings.maxPhotoDimensions = self.stills.maxPhotoDimensions
            } else {
                settings.isHighResolutionPhotoEnabled = self.stills.isHighResolutionCaptureEnabled
            }
        } else {
            settings = AVCapturePhotoSettings(format: [kCVPixelBufferPixelFormatTypeKey as String: Int(kCVPixelFormatType_32BGRA)])
        }
        let flashAllowed = TlkLensRules.usesFlash(side: mirrored ? .front : .back)
        let flashMode: AVCaptureDevice.FlashMode = flashAllowed ? flash : .off
        if self.stills.supportedFlashModes.contains(flashMode) {
            settings.flashMode = flashMode
        }
        if let previewFormat = settings.availablePreviewPhotoPixelFormatTypes.first {
            settings.previewPhotoFormat = [kCVPixelBufferPixelFormatTypeKey as String: previewFormat]
        }
        if #available(iOS 13.0, *) {
            settings.photoQualityPrioritization = self.stills.maxPhotoQualityPrioritization == .speed ? .speed : .balanced
        }

        let shot = TlkLensShot(renderer: renderer, orientation: TlkLensOrientation(orientation), mirrored: mirrored, encoded: encoded)
        let id = settings.uniqueID
        let shots = self.shots
        let _ = shots.modify { current in
            var updated = current
            updated[id] = shot
            return updated
        }
        let result = shot.result
        self.stills.capturePhoto(with: settings, delegate: shot)
        return result
        |> afterDisposed {
            let _ = shots.modify { current in
                var updated = current
                updated.removeValue(forKey: id)
                return updated
            }
        }
    }
}

extension TlkLensRig: AVCaptureVideoDataOutputSampleBufferDelegate, AVCaptureAudioDataOutputSampleBufferDelegate {
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard CMSampleBufferDataIsReady(sampleBuffer) else {
            return
        }
        if output === self.sound {
            self.onSound?(sampleBuffer)
        } else {
            self.onFrame?(sampleBuffer, connection)
        }
    }
}

extension TlkLensRig: AVCaptureMetadataOutputObjectsDelegate {
    func metadataOutput(_ output: AVCaptureMetadataOutput, didOutput metadataObjects: [AVMetadataObject], from connection: AVCaptureConnection) {
        var found: [Pelipapo] = []
        for object in metadataObjects {
            guard object.type == .qr, let code = object as? AVMetadataMachineReadableCodeObject, let text = code.stringValue, !text.isEmpty else {
                continue
            }
            #if targetEnvironment(simulator)
            let corners = [CGPoint(), CGPoint(), CGPoint(), CGPoint()]
            #else
            let corners = code.corners
            #endif
            found.append(Pelipapo(type: .qr, message: text, corners: corners))
        }
        self.onCodes?(found)
    }
}

/// The frame duration a device runs at for `rate` frames per second, from its active format's ranges.
func tlkLensFrameDuration(device: AVCaptureDevice, rate: Double) -> CMTime? {
    let ranges = device.activeFormat.videoSupportedFrameRateRanges.map { TlkLensRateRange(lower: $0.minFrameRate, upper: $0.maxFrameRate) }
    guard let achievable = TlkLensRules.achievableFrameRate(target: rate, ranges: ranges), achievable > 0.0 else {
        return nil
    }
    return CMTime(value: 1000, timescale: CMTimeScale((achievable * 1000.0).rounded()))
}

private func tlkLensDescribe(_ format: AVCaptureDevice.Format, index: Int) -> Tilorut {
    let size = CMVideoFormatDescriptionGetDimensions(format.formatDescription)
    let subtype = CMFormatDescriptionGetMediaSubType(format.formatDescription)
    var hasSecondaryZoomLevels = false
    var photoSizes: [Tilorut.Dimensions]
    if #available(iOS 16.0, *) {
        hasSecondaryZoomLevels = !format.secondaryNativeResolutionZoomFactors.isEmpty
        photoSizes = format.supportedMaxPhotoDimensions.map { Tilorut.Dimensions(width: $0.width, height: $0.height) }
    } else {
        let still = format.highResolutionStillImageDimensions
        photoSizes = [Tilorut.Dimensions(width: still.width, height: still.height)]
    }
    return Tilorut(
        index: index,
        dimensions: Tilorut.Dimensions(width: size.width, height: size.height),
        isVideoRange420: subtype == kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange,
        maxFrameRates: format.videoSupportedFrameRateRanges.map { $0.maxFrameRate },
        hasSecondaryZoomLevels: hasSecondaryZoomLevels,
        isHighPhotoQualitySupported: format.isHighPhotoQualitySupported,
        maxPhotoDimensions: photoSizes
    )
}

func tlkLensLog(_ text: @autoclosure () -> String) {
    #if DEBUG
    NSLog("[TlkLens] %@", text())
    #endif
}
