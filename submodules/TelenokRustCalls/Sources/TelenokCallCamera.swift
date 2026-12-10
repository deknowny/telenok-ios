import Foundation
import UIKit
import AVFoundation
import CoreMedia
import CoreVideo
import TelenokRustCallsCore

/// The call camera on AVFoundation only (OD-350; docs/calls-rust.md, step 3b), in place of tgcalls'
/// VideoCameraCapturer for calls on Telenok's own engine. It behaves as tgcalls' did
/// (TelenokCallCameraRules: the same format, 30 fps, input-priority preset, the app's audio
/// session, rotation from the device's orientation, front camera mirrored in the preview, 11
/// warm-up frames dropped after a restart, one retry after a fatal session error).
///
/// Threads: create, start, stop, switch and enable on the main thread; `onFrame` is called on the
/// camera's frame queue; `onIsActiveUpdated` and `onIsFrontUpdated` on the main thread.
public final class TelenokCallCamera: NSObject, AVCaptureVideoDataOutputSampleBufferDelegate {
    public struct Frame {
        public let sampleBuffer: CMSampleBuffer
        public let pixelBuffer: CVPixelBuffer
        /// Clockwise degrees: 0, 90, 180 or 270.
        public let rotation: Int
        public let isFront: Bool
    }

    /// Set before `start()`; frames while the camera is enabled and warmed up.
    public var onFrame: ((Frame) -> Void)?
    public var onIsActiveUpdated: ((Bool) -> Void)?
    /// The camera in use changed (`switchCamera`), for the preview's mirroring.
    public var onIsFrontUpdated: ((Bool) -> Void)?

    /// For AVCaptureVideoPreviewLayer.
    public let session = AVCaptureSession()

    private let output = AVCaptureVideoDataOutput()
    private let sessionQueue = DispatchQueue(label: "me.telenok.calls.camera.session")
    private let frameQueue = DispatchQueue(label: "me.telenok.calls.camera.video", qos: .userInteractive)

    // Main thread.
    public private(set) var isFront: Bool
    private var activity = TelenokCallCameraActivity()
    private var observers: [NSObjectProtocol] = []
    private var generatesOrientation = false

    // Session queue.
    private var isRunning = false
    private var hasRetriedOnFatalError = false

    // Shared by the main thread and the frame queue.
    private let lock = NSLock()
    private var orientation: TelenokCallCameraRules.DeviceOrientation
    private var rotation: Int
    private var isPaused = false
    private var warmup = TelenokCallCameraWarmup()

    public init(useFrontCamera: Bool = true) {
        self.isFront = useFrontCamera
        let interface: TelenokCallCameraRules.InterfaceOrientation
        switch UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first?.interfaceOrientation {
        case .portrait?:
            interface = .portrait
        case .portraitUpsideDown?:
            interface = .portraitUpsideDown
        case .landscapeLeft?:
            interface = .landscapeLeft
        case .landscapeRight?:
            interface = .landscapeRight
        default:
            interface = .unknown
        }
        let orientation = TelenokCallCameraRules.deviceOrientation(interface: interface)
        self.orientation = orientation
        self.rotation = TelenokCallCameraRules.rotation(orientation: orientation, isFront: useFrontCamera, current: TelenokCallCameraRules.initialRotation)

        super.init()

        self.session.sessionPreset = .inputPriority
        self.session.usesApplicationAudioSession = true
        if #available(iOS 16.0, *) {
            if self.session.isMultitaskingCameraAccessSupported {
                self.session.isMultitaskingCameraAccessEnabled = true
            }
        }
        let supported: [OSType] = [
            kCVPixelFormatType_420YpCbCr8BiPlanarFullRange,
            kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange,
            kCVPixelFormatType_32BGRA,
            kCVPixelFormatType_32ARGB
        ]
        // The output lists its formats most efficient first; the first one the encoder takes.
        if let pixelFormat = self.output.availableVideoPixelFormatTypes.first(where: { supported.contains($0) }) {
            self.output.videoSettings = [kCVPixelBufferPixelFormatTypeKey as String: pixelFormat]
        }
        self.output.alwaysDiscardsLateVideoFrames = false
        self.output.setSampleBufferDelegate(self, queue: self.frameQueue)
        if self.session.canAddOutput(self.output) {
            self.session.addOutput(self.output)
        }

        self.observe()
    }

    deinit {
        for observer in self.observers {
            NotificationCenter.default.removeObserver(observer)
        }
        if self.generatesOrientation {
            UIDevice.current.endGeneratingDeviceOrientationNotifications()
        }
    }

    /// The camera for `isFront`, as tgcalls picks it: the built-in wide-angle camera on that side,
    /// else the back one.
    static func device(isFront: Bool) -> AVCaptureDevice? {
        let devices = AVCaptureDevice.DiscoverySession(deviceTypes: [.builtInWideAngleCamera], mediaType: .video, position: .unspecified).devices
        let front = devices.last(where: { $0.position == .front })
        let back = devices.last(where: { $0.position == .back })
        if isFront, let front {
            return front
        }
        return back
    }

    static func format(for device: AVCaptureDevice) -> AVCaptureDevice.Format? {
        let formats = device.formats
        let described = formats.map { format -> TelenokCallCameraRules.Format in
            let dimensions = CMVideoFormatDescriptionGetDimensions(format.formatDescription)
            return TelenokCallCameraRules.Format(
                width: dimensions.width,
                height: dimensions.height,
                fieldOfView: format.videoFieldOfView,
                lastRangeMaxFrameRate: format.videoSupportedFrameRateRanges.last?.maxFrameRate ?? 0.0,
                mediaSubtype: CMFormatDescriptionGetMediaSubType(format.formatDescription)
            )
        }
        guard let index = TelenokCallCameraRules.chooseFormat(described) else {
            return nil
        }
        return formats[index]
    }

    public func start() {
        if !self.generatesOrientation {
            self.generatesOrientation = true
            UIDevice.current.beginGeneratingDeviceOrientationNotifications()
        }
        let isFront = self.isFront
        self.sessionQueue.async {
            self.configure(isFront: isFront)
            self.session.startRunning()
            self.isRunning = true
        }
    }

    public func stop() {
        self.onIsActiveUpdated = nil
        if self.generatesOrientation {
            self.generatesOrientation = false
            UIDevice.current.endGeneratingDeviceOrientationNotifications()
        }
        self.sessionQueue.async {
            for input in self.session.inputs {
                self.session.removeInput(input)
            }
            self.session.stopRunning()
            self.isRunning = false
        }
    }

    public func switchCamera(isFront: Bool) {
        guard isFront != self.isFront else {
            return
        }
        self.isFront = isFront
        self.onIsFrontUpdated?(isFront)
        self.sessionQueue.async {
            guard self.isRunning else {
                return
            }
            self.configure(isFront: isFront)
        }
    }

    /// Video paused (false): no frames go out, «is active» turns false.
    public func setIsEnabled(_ value: Bool) {
        self.lock.lock()
        self.isPaused = !value
        self.lock.unlock()
        if let changed = self.activity.setEnabled(value) {
            self.onIsActiveUpdated?(changed)
        }
    }

    /// Session queue: the input for the camera on `isFront`, its format and 30 fps.
    private func configure(isFront: Bool) {
        guard let device = TelenokCallCamera.device(isFront: isFront) else {
            return
        }
        guard let input = try? AVCaptureDeviceInput(device: device) else {
            return
        }
        self.session.beginConfiguration()
        for old in self.session.inputs {
            self.session.removeInput(old)
        }
        if self.session.canAddInput(input) {
            self.session.addInput(input)
        }
        self.session.commitConfiguration()
        if (try? device.lockForConfiguration()) != nil {
            if let format = TelenokCallCamera.format(for: device) {
                device.activeFormat = format
                device.activeVideoMinFrameDuration = CMTime(value: 1, timescale: TelenokCallCameraRules.framesPerSecond)
            }
            device.unlockForConfiguration()
        }
    }

    // MARK: AVCaptureVideoDataOutputSampleBufferDelegate (frame queue)

    public func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        self.lock.lock()
        let admitted = self.warmup.admit()
        self.lock.unlock()
        guard admitted else {
            return
        }
        guard CMSampleBufferGetNumSamples(sampleBuffer) == 1, CMSampleBufferIsValid(sampleBuffer), CMSampleBufferDataIsReady(sampleBuffer) else {
            return
        }
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else {
            return
        }
        let input = connection.inputPorts.first?.input as? AVCaptureDeviceInput
        let isFront = input?.device.position == .front

        self.lock.lock()
        let rotation = TelenokCallCameraRules.rotation(orientation: self.orientation, isFront: isFront, current: self.rotation)
        self.rotation = rotation
        let isPaused = self.isPaused
        self.lock.unlock()

        guard !isPaused else {
            return
        }
        self.onFrame?(Frame(sampleBuffer: sampleBuffer, pixelBuffer: pixelBuffer, rotation: rotation, isFront: isFront))
    }

    // MARK: Notifications (main thread)

    private func observe() {
        let center = NotificationCenter.default
        let main = OperationQueue.main
        self.observers.append(center.addObserver(forName: UIDevice.orientationDidChangeNotification, object: nil, queue: main) { [weak self] _ in
            self?.deviceOrientationChanged()
        })
        self.observers.append(center.addObserver(forName: .AVCaptureSessionRuntimeError, object: self.session, queue: main) { [weak self] notification in
            let error = notification.userInfo?[AVCaptureSessionErrorKey] as? AVError
            self?.sessionFailed(isMediaServicesReset: error?.code == .mediaServicesWereReset)
        })
        self.observers.append(center.addObserver(forName: .AVCaptureSessionDidStartRunning, object: self.session, queue: main) { [weak self] _ in
            guard let self else {
                return
            }
            self.sessionQueue.async {
                self.hasRetriedOnFatalError = false
            }
            if let changed = self.activity.setRunning(true) {
                self.onIsActiveUpdated?(changed)
            }
        })
        self.observers.append(center.addObserver(forName: .AVCaptureSessionDidStopRunning, object: self.session, queue: main) { [weak self] _ in
            guard let self else {
                return
            }
            if let changed = self.activity.setRunning(false) {
                self.onIsActiveUpdated?(changed)
            }
        })
        self.observers.append(center.addObserver(forName: UIApplication.didBecomeActiveNotification, object: nil, queue: main) { [weak self] _ in
            guard let self else {
                return
            }
            self.sessionQueue.async {
                if self.isRunning && !self.session.isRunning {
                    self.resetWarmup()
                    self.session.startRunning()
                }
            }
        })
        self.observers.append(center.addObserver(forName: UIApplication.willEnterForegroundNotification, object: nil, queue: main) { [weak self] _ in
            self?.resetWarmup()
        })
    }

    private func deviceOrientationChanged() {
        let value: TelenokCallCameraRules.DeviceOrientation
        switch UIDevice.current.orientation {
        case .portrait:
            value = .portrait
        case .portraitUpsideDown:
            value = .portraitUpsideDown
        case .landscapeLeft:
            value = .landscapeLeft
        case .landscapeRight:
            value = .landscapeRight
        case .faceUp:
            value = .faceUp
        case .faceDown:
            value = .faceDown
        default:
            value = .unknown
        }
        self.lock.lock()
        self.orientation = value
        self.lock.unlock()
    }

    private func resetWarmup() {
        self.lock.lock()
        self.warmup.reset()
        self.lock.unlock()
    }

    /// A runtime error: restart; after anything but a media-services reset only once until the
    /// session runs again (tgcalls' handleFatalError / handleNonFatalError).
    private func sessionFailed(isMediaServicesReset: Bool) {
        self.sessionQueue.async {
            if !isMediaServicesReset {
                if self.hasRetriedOnFatalError {
                    return
                }
                self.hasRetriedOnFatalError = true
            }
            if self.isRunning {
                self.session.startRunning()
            }
        }
    }
}

/// The local preview of TelenokCallCamera: the session's own preview layer (upright, the front
/// camera mirrored by AVFoundation), aspect-fill.
public final class TelenokCallCameraPreviewView: UIView {
    override public class var layerClass: AnyClass {
        return AVCaptureVideoPreviewLayer.self
    }

    public var previewLayer: AVCaptureVideoPreviewLayer {
        return self.layer as! AVCaptureVideoPreviewLayer
    }

    public init(session: AVCaptureSession) {
        super.init(frame: CGRect())
        self.previewLayer.videoGravity = .resizeAspectFill
        self.previewLayer.session = session
    }

    required init?(coder: NSCoder) {
        preconditionFailure(file: #fileID)
    }
}
