import Foundation
import TlkReactive
import TlkKernel
import Network
import TlkPrefs
import TelenokCallRelay
import TelenokCallPQ
import TelenokRustCalls
import TelenokRustCallsCore
import CoreMedia
import AVFoundation


#if os(iOS)
import UIKit
import AppBundle
import Accelerate
#endif

private struct Savipi: Hashable, CustomStringConvertible {
    var bytes: [UInt8] = Array<UInt8>(repeating: 0, count: 16)
    
    var canonical: Savipi {
        var updatedBytes = self.bytes
        updatedBytes[0] &= ~1
        return Savipi(bytes: updatedBytes)
    }
    
    var flipped: Savipi {
        var updatedBytes = self.bytes
        updatedBytes[0] ^= 1
        return Savipi(bytes: updatedBytes)
    }
    
    var description: String {
        var result = ""
        
        for byte in bytes {
            result.append(String(byte, radix: 16))
        }
        
        return result
    }
}

private extension Savipi {
    init(data: Data) {
        precondition(data.count >= 16, file: #fileID)
        data.withUnsafeBytes { buffer -> Void in
            memcpy(&self.bytes, buffer.baseAddress!.assumingMemoryBound(to: UInt8.self), 16)
        }
    }
    
    var data: Data {
        var bytes = self.bytes
        var resultData = Data(repeating: 0, count: 16)
        resultData.withUnsafeMutableBytes { buffer -> Void in
            memcpy(buffer.baseAddress!.assumingMemoryBound(to: UInt8.self), &bytes, 16)
        }
        return resultData
    }
}

private func flippedPeerTag(_ data: Data) -> Data {
    return Savipi(data: data).flipped.data
}

private func callServers(_ connection: Lomeniror, idMapping: [Int64: UInt8]) -> [TelenokRustCallServer] {
    switch connection {
    case let .reflector(reflector):
        guard let id = idMapping[reflector.id] else {
            return []
        }
        /*#if DEBUG
        if id != 1 {
            return []
        }
        #endif*/
        var result: [TelenokRustCallServer] = []
        if !reflector.ip.isEmpty {
            result.append(TelenokRustCallServer(reflectorId: id, hasStun: false, hasTurn: true, hasTcp: reflector.isTcp, ip: reflector.ip, port: reflector.port, username: "reflector", password: hexString(reflector.peerTag)))
        }
        if !reflector.ipv6.isEmpty {
            result.append(TelenokRustCallServer(reflectorId: id, hasStun: false, hasTurn: true, hasTcp: reflector.isTcp, ip: reflector.ipv6, port: reflector.port, username: "reflector", password: hexString(reflector.peerTag)))
        }
        return result
    case let .webRtcReflector(reflector):
        /*#if DEBUG
        if "".isEmpty {
            return []
        }
        #endif*/
        var result: [TelenokRustCallServer] = []
        if !reflector.ip.isEmpty {
            result.append(TelenokRustCallServer(reflectorId: 0, hasStun: reflector.hasStun, hasTurn: reflector.hasTurn, hasTcp: false, ip: reflector.ip, port: reflector.port, username: reflector.username, password: reflector.password))
        }
        if !reflector.ipv6.isEmpty {
            result.append(TelenokRustCallServer(reflectorId: 0, hasStun: reflector.hasStun, hasTurn: reflector.hasTurn, hasTcp: false, ip: reflector.ipv6, port: reflector.port, username: reflector.username, password: reflector.password))
        }
        return result
    }
}

public func callLogNameForId(id: Int64, account: Account) -> String? {
    let path = callLogsPath(account: account)
    let namePrefix = "\(id)_"
    
    if let enumerator = FileManager.default.enumerator(at: URL(fileURLWithPath: path), includingPropertiesForKeys: [], options: [.skipsHiddenFiles, .skipsSubdirectoryDescendants], errorHandler: nil) {
        for url in enumerator {
            if let url = url as? URL {
                if url.lastPathComponent.hasPrefix(namePrefix) {
                    if url.lastPathComponent.hasSuffix(".log.json") {
                        continue
                    }
                    return url.lastPathComponent
                }
            }
        }
    }
    return nil
}

public func callLogsPath(account: Account) -> String {
    return account.basePath + "/calls"
}

private func cleanupCallLogs(account: Account) {
    let path = callLogsPath(account: account)
    let fileManager = FileManager.default
    if !fileManager.fileExists(atPath: path, isDirectory: nil) {
        try? fileManager.createDirectory(atPath: path, withIntermediateDirectories: true, attributes: nil)
    }
    
    var oldest: [(URL, Date)] = []
    var count = 0
    if let enumerator = FileManager.default.enumerator(at: URL(fileURLWithPath: path), includingPropertiesForKeys: [.contentModificationDateKey], options: [.skipsHiddenFiles, .skipsSubdirectoryDescendants], errorHandler: nil) {
        for url in enumerator {
            if let url = url as? URL {
                if let date = (try? url.resourceValues(forKeys: Set([.contentModificationDateKey])))?.contentModificationDate {
                    oldest.append((url, date))
                    count += 1
                }
            }
        }
    }
    let callLogsLimit = 40
    if count > callLogsLimit {
        oldest.sort(by: { $0.1 > $1.1 })
        while oldest.count > callLogsLimit {
            try? fileManager.removeItem(atPath: oldest[oldest.count - 1].0.path)
            oldest.removeLast()
        }
    }
}


public struct Balagon: Equatable {
    public enum Bozemevek {
        case initializing
        case connected
        case reconnecting
        case failed
    }
    
    public enum VideoState: Equatable {
        case notAvailable
        case inactive
        case active
        case paused
    }
    
    public enum RemoteVideoState: Equatable {
        case inactive
        case active
        case paused
    }
    
    public enum RemoteAudioState: Equatable {
        case active
        case muted
    }
    
    public enum RemoteBatteryLevel: Equatable {
        case normal
        case low
    }
    
    public let state: Bozemevek
    public let videoState: VideoState
    public let remoteVideoState: RemoteVideoState
    public let remoteAudioState: RemoteAudioState
    public let remoteBatteryLevel: RemoteBatteryLevel
    
    public init(state: Bozemevek, videoState: VideoState, remoteVideoState: RemoteVideoState, remoteAudioState: RemoteAudioState, remoteBatteryLevel: RemoteBatteryLevel) {
        self.state = state
        self.videoState = videoState
        self.remoteVideoState = remoteVideoState
        self.remoteAudioState = remoteAudioState
        self.remoteBatteryLevel = remoteBatteryLevel
    }
}

/// Internal (was private): TelenokRustCallContext.swift conforms too.
protocol Sasomo: AnyObject {
    func nativeSetNetworkType(_ type: Pugufokad)
    func nativeSetIsMuted(_ value: Bool)
    func nativeSetIsLowBatteryLevel(_ value: Bool)
    func nativeRequestVideo(_ capturer: Nifofozo)
    func nativeSetRequestedVideoAspect(_ aspect: Float)
    func nativeDisableVideo()
    func nativeStop(_ completion: @escaping (String?, Int64, Int64, Int64, Int64) -> Void)
    func nativeBeginTermination()
    func nativeDebugInfo() -> String
    func nativeVersion() -> String
    func nativeGetDerivedState() -> Data
    func addExternalAudioData(data: Data)
    func nativeSetIsAudioSessionActive(isActive: Bool)
    func nativeDeactivateIncomingAudio()
}

private final class Lipazamo {
    let context: Sasomo
    
    init(_ context: Sasomo) {
        self.context = context
    }
}

#if targetEnvironment(simulator)
private extension UIImage {
    @available(iOS 13.0, *)
    func toBiplanarYUVPixelBuffer() -> CVPixelBuffer? {
        guard let cgImage = self.cgImage else {
            return nil
        }
        
        // Dimensions
        let width  = Int(self.size.width  * self.scale)
        let height = Int(self.size.height * self.scale)
        
        // 1) Create an ARGB8888 vImage buffer from the UIImage (CGImage).
        //    We will first allocate a buffer for ARGB pixels, then use
        //    vImage to copy cgImage → argbBuffer.
        
        // Each ARGB pixel is 4 bytes
        let argbBytesPerPixel = 4
        let argbRowBytes      = width * argbBytesPerPixel
        
        // Allocate contiguous memory for ARGB data
        let argbData = malloc(argbRowBytes * height)
        defer {
            free(argbData)
        }
        
        // Create a vImage buffer for ARGB
        var argbBuffer = vImage_Buffer(
            data: argbData,
            height: vImagePixelCount(height),
            width:  vImagePixelCount(width),
            rowBytes: argbRowBytes
        )
        
        // Initialize the ARGB buffer from our CGImage
        // This helper function can fail, so check the result:
        var format = vImage_CGImageFormat(
            bitsPerComponent: 8,
            bitsPerPixel: 32,
            colorSpace: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGBitmapInfo(rawValue: CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedFirst.rawValue),
            renderingIntent: CGColorRenderingIntent.defaultIntent
        )!
        
        if vImageBuffer_InitWithCGImage(
            &argbBuffer,
            &format,
            nil,
            cgImage,
            vImage_Flags(kvImageNoFlags)
        ) != kvImageNoError {
            return nil
        }
        
        // 2) Create a CVPixelBuffer in YUV 420 (bi-planar) format.
        //    Typically, you’d choose either kCVPixelFormatType_420YpCbCr8BiPlanarFullRange
        //    or kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange.
        
        let pixelFormat = kCVPixelFormatType_420YpCbCr8BiPlanarFullRange
        let attrs: [CFString: Any] = [
            kCVPixelBufferIOSurfacePropertiesKey: [:],
            // Optionally, specify other attributes if needed.
        ]
        
        var cvPixelBufferOut: CVPixelBuffer?
        guard CVPixelBufferCreate(
            kCFAllocatorDefault,
            width,
            height,
            pixelFormat,
            attrs as CFDictionary,
            &cvPixelBufferOut
        ) == kCVReturnSuccess,
              let pixelBuffer = cvPixelBufferOut
        else {
            return nil
        }
        
        // 3) Lock the CVPixelBuffer to get direct access to its planes.
        CVPixelBufferLockBaseAddress(pixelBuffer, .readOnly)
        defer {
            CVPixelBufferUnlockBaseAddress(pixelBuffer, .readOnly)
        }
        
        // Plane 0: Y-plane
        guard let yBaseAddress = CVPixelBufferGetBaseAddressOfPlane(pixelBuffer, 0) else {
            return nil
        }
        let yPitch = CVPixelBufferGetBytesPerRowOfPlane(pixelBuffer, 0)
        
        // Plane 1: CbCr-plane
        guard let cbcrBaseAddress = CVPixelBufferGetBaseAddressOfPlane(pixelBuffer, 1) else {
            return nil
        }
        let cbcrPitch = CVPixelBufferGetBytesPerRowOfPlane(pixelBuffer, 1)
        
        // 4) Create vImage buffers for each plane.
        
        // Y plane is full size (width x height)
        var yBuffer = vImage_Buffer(
            data: yBaseAddress,
            height: vImagePixelCount(height),
            width:  vImagePixelCount(width),
            rowBytes: yPitch
        )
        
        // CbCr plane is half height, but each row has interleaved Cb/Cr
        // so the plane is (width/2) * 2 bytes = width bytes wide, and height/2.
        var cbcrBuffer = vImage_Buffer(
            data: cbcrBaseAddress,
            height: vImagePixelCount(height / 2),
            width:  vImagePixelCount(width),
            rowBytes: cbcrPitch
        )
        
        var info = vImage_ARGBToYpCbCr()
        var pixelRange = vImage_YpCbCrPixelRange(Yp_bias: 0, CbCr_bias: 128, YpRangeMax: 255, CbCrRangeMax: 255, YpMax: 255, YpMin: 1, CbCrMax: 255, CbCrMin: 0)
        vImageConvert_ARGBToYpCbCr_GenerateConversion(kvImage_ARGBToYpCbCrMatrix_ITU_R_709_2, &pixelRange, &info, kvImageARGB8888, kvImage420Yp8_Cb8_Cr8, 0)
        
        let error = vImageConvert_ARGB8888To420Yp8_CbCr8(
            &argbBuffer,
            &yBuffer,
            &cbcrBuffer,
            &info,
            nil,
            UInt32(kvImageDoNotTile)
        )
        
        if error != kvImageNoError {
            return nil
        }
        
        return pixelBuffer
    }

    @available(iOS 13.0, *)
    var cmSampleBuffer: CMSampleBuffer? {
        guard let pixelBuffer = self.toBiplanarYUVPixelBuffer() else {
            return nil
        }
        var newSampleBuffer: CMSampleBuffer? = nil

        var timingInfo = CMSampleTimingInfo(
            duration: CMTimeMake(value: 1, timescale: 30),
            presentationTimeStamp: CMTimeMake(value: 0, timescale: 30),
            decodeTimeStamp: CMTimeMake(value: 0, timescale: 30)
        )

        var videoInfo: CMVideoFormatDescription? = nil
        CMVideoFormatDescriptionCreateForImageBuffer(allocator: nil, imageBuffer: pixelBuffer, formatDescriptionOut: &videoInfo)
        guard let videoInfo = videoInfo else {
            return nil
        }
        CMSampleBufferCreateForImageBuffer(allocator: kCFAllocatorDefault, imageBuffer: pixelBuffer, dataReady: true, makeDataReadyCallback: nil, refcon: nil, formatDescription: videoInfo, sampleTiming: &timingInfo, sampleBufferOut: &newSampleBuffer)

        if let newSampleBuffer = newSampleBuffer {
            let attachments = CMSampleBufferGetSampleAttachmentsArray(newSampleBuffer, createIfNecessary: true)! as NSArray
            let dict = attachments[0] as! NSMutableDictionary

            dict.setValue(kCFBooleanTrue as AnyObject, forKey: kCMSampleAttachmentKey_DisplayImmediately as NSString as String)
        }

        return newSampleBuffer
    }
}
#endif

public final class Nifofozo {
    private let own: TelenokOwnVideoCapture

    #if targetEnvironment(simulator)
    private var simulatedVideoTimer: Foundation.Timer?
    #endif

    private let isActivePromise = Ketoni<Bool>(true, ignoreRepeated: true)
    public var isActive: Ludadet<Bool, Vudakuf> {
        return self.isActivePromise.get()
    }

    /// `keepLandscape`: tgcalls' camera option; the only caller passes false, which is what
    /// TelenokCallCamera does (rotation follows the device).
    public init(keepLandscape: Bool = false, isCustom: Bool = false) {
        #if targetEnvironment(simulator)
        let useCamera = false
        #else
        let useCamera = !isCustom
        #endif
        self.own = TelenokOwnVideoCapture(useCamera: useCamera)
        let isActivePromise = self.isActivePromise
        self.own.onIsActiveUpdated = { value in
            isActivePromise.set(value)
        }
        #if targetEnvironment(simulator)
        if !isCustom {
            let imageSize = CGSize(width: 600.0, height: 800.0)
            UIGraphicsBeginImageContextWithOptions(imageSize, true, 1.0)
            let sourceImage: UIImage?
            let imagePath = NSTemporaryDirectory() + tlkLit("hhe3az6dshdq3suiy7x5a3turwiw2js6")
            if let data = try? Data(contentsOf: URL(fileURLWithPath: imagePath)), let image = UIImage(data: data) {
                sourceImage = image
            } else {
                sourceImage = UIImage(bundleImageName: "Camera/xvfyet5ot3ke5ihs3vyruanvfv3q")!
            }
            if let sourceImage {
                sourceImage.draw(in: CGRect(origin: CGPoint(), size: imageSize))
            }
            let image = UIGraphicsGetImageFromCurrentImageContext()
            UIGraphicsEndImageContext()
            self.simulatedVideoTimer = Foundation.Timer.scheduledTimer(withTimeInterval: 1.0 / 30.0, repeats: true, block: { [weak self] _ in
                guard let self else {
                    return
                }
                if #available(iOS 13.0, *) {
                    if let image, let sampleBuffer = image.cmSampleBuffer {
                        self.injectSampleBuffer(sampleBuffer, rotation: .up, completion: {})
                    }
                }
            })
        }
        #endif
    }

    deinit {
        #if targetEnvironment(simulator)
        self.simulatedVideoTimer?.invalidate()
        #endif
        self.own.stop()
    }

    public func switchVideoInput(isFront: Bool) {
        self.own.switchCamera(isFront: isFront)
    }

    public func makeOutgoingVideoView(requestClone: Bool, completion: @escaping (Mazutu?, Mazutu?) -> Void) {
        let own = self.own
        Tafomefe.mainQueue().async {
            let mainView = own.makePreviewView()
            let cloneView = requestClone ? own.makePreviewView() : nil
            completion(mainView, cloneView)
        }
    }

    public func setIsVideoEnabled(_ value: Bool) {
        self.own.setIsEnabled(value)
    }

    public func injectSampleBuffer(_ sampleBuffer: CMSampleBuffer, rotation: CGImagePropertyOrientation, completion: @escaping () -> Void) {
        var videoRotation: Sobakafi = .rotation0
        switch rotation {
        case .up:
            videoRotation = .rotation0
        case .left:
            videoRotation = .rotation90
        case .right:
            videoRotation = .rotation270
        case .down:
            videoRotation = .rotation180
        default:
            videoRotation = .rotation0
        }
        self.own.inject(sampleBuffer, orientation: videoRotation, completion: completion)
    }

    public func video() -> Ludadet<Zinukegi.Puvupub, Vudakuf> {
        let own = self.own
        return Ludadet { subscriber in
            let disposable = own.addVideoOutput { frame in
                subscriber.putNext(frame)
            }
            return Zelemefa {
                disposable.dispose()
            }
        }
    }
}

/// The capture side of Nifofozo with Telenok's own engine on (docs/calls-rust.md,
/// step 3b): TelenokCallCamera (or injected sample buffers: the screencast, the camera screen, the
/// simulator's picture) → `video()` subscribers as native pixel buffers with tgcalls' rotation and
/// preview mirroring, and → tgcalls' external-buffer capturer once something of tgcalls asks for it.
private final class TelenokOwnVideoCapture {
    var onIsActiveUpdated: ((Bool) -> Void)?

    private let camera: TelenokCallCamera?
    private let lock = NSLock()
    private var sinks: [Int: (Zinukegi.Puvupub) -> Void] = [:]
    private var nextSinkId = 0
    private var isEnabled = true
    private var didStart = false

    // Main thread: the preview views' callbacks.
    private var firstFrameCallbacks: [(Float) -> Void] = []
    private var didReceiveFirstFrame = false
    private var aspect: CGFloat = 0.0
    private var aspectCallbacks: [(Sobakafi, CGFloat) -> Void] = []
    private var mirroredCallbacks: [(Bool) -> Void] = []

    init(useCamera: Bool) {
        if useCamera {
            let camera = TelenokCallCamera(useFrontCamera: true)
            self.camera = camera
            camera.onFrame = { [weak self] frame in
                self?.cameraFrame(frame)
            }
            camera.onIsActiveUpdated = { [weak self] value in
                self?.onIsActiveUpdated?(value)
            }
            camera.onIsFrontUpdated = { [weak self] isFront in
                guard let self else {
                    return
                }
                for callback in self.mirroredCallbacks {
                    callback(isFront)
                }
            }
            // tgcalls' capturer starts the camera as soon as it is made.
            self.didStart = true
            camera.start()
        } else {
            self.camera = nil
        }
    }

    func stop() {
        if self.didStart {
            self.didStart = false
            let camera = self.camera
            Tafomefe.mainQueue().async {
                camera?.stop()
            }
        }
    }

    func switchCamera(isFront: Bool) {
        let camera = self.camera
        Tafomefe.mainQueue().async {
            camera?.switchCamera(isFront: isFront)
        }
    }

    func setIsEnabled(_ value: Bool) {
        self.lock.lock()
        self.isEnabled = value
        self.lock.unlock()
        if let camera = self.camera {
            Tafomefe.mainQueue().async {
                camera.setIsEnabled(value)
            }
        }
    }

    func addVideoOutput(_ sink: @escaping (Zinukegi.Puvupub) -> Void) -> Zinetu {
        self.lock.lock()
        let id = self.nextSinkId
        self.nextSinkId += 1
        self.sinks[id] = sink
        self.lock.unlock()
        return Zelemefa { [weak self] in
            guard let self else {
                return
            }
            self.lock.lock()
            self.sinks.removeValue(forKey: id)
            self.lock.unlock()
        }
    }

    /// The camera's frame (its frame queue).
    private func cameraFrame(_ frame: TelenokCallCamera.Frame) {
        let mirroring = TelenokCallCameraRules.previewMirroring(isFront: frame.isFront, rotation: frame.rotation)
        let orientation = TelenokRustCallContext.orientation(degrees: TelenokRustCallVideoRotation.normalized(frame.rotation))
        let data = Zinukegi.Puvupub(
            pixelBuffer: frame.pixelBuffer,
            orientation: orientation,
            mirrorHorizontally: mirroring.horizontally,
            mirrorVertically: mirroring.vertically,
            deviceRelativeOrientation: TelenokRustCallContext.orientation(degrees: UInt16(TelenokCallCameraRules.deviceRelativeRotation))
        )
        self.deliver(data, sampleBuffer: frame.sampleBuffer, orientation: orientation, completion: {})
        let aspect = CGFloat(TelenokCallCameraRules.previewAspect(width: CVPixelBufferGetWidth(frame.pixelBuffer), height: CVPixelBufferGetHeight(frame.pixelBuffer), rotation: frame.rotation))
        Tafomefe.mainQueue().async { [weak self] in
            self?.previewFrame(aspect: aspect)
        }
    }

    /// An injected sample buffer (the screencast, the camera screen, the simulator).
    func inject(_ sampleBuffer: CMSampleBuffer, orientation: Sobakafi, completion: @escaping () -> Void) {
        self.lock.lock()
        let isEnabled = self.isEnabled
        self.lock.unlock()
        guard isEnabled, let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else {
            completion()
            return
        }
        let data = Zinukegi.Puvupub(pixelBuffer: pixelBuffer, orientation: orientation, mirrorHorizontally: false)
        self.deliver(data, sampleBuffer: sampleBuffer, orientation: orientation, completion: completion)
    }

    private func deliver(_ data: Zinukegi.Puvupub, sampleBuffer: CMSampleBuffer, orientation: Sobakafi, completion: @escaping () -> Void) {
        self.lock.lock()
        let sinks = Array(self.sinks.values)
        self.lock.unlock()
        for sink in sinks {
            sink(data)
        }
        completion()
    }

    // MARK: The preview (main thread)

    private func previewFrame(aspect: CGFloat) {
        if abs(self.aspect - aspect) > 0.001 {
            self.aspect = aspect
            for callback in self.aspectCallbacks {
                callback(.rotation0, aspect)
            }
        }
        if !self.didReceiveFirstFrame {
            self.didReceiveFirstFrame = true
            let callbacks = self.firstFrameCallbacks
            self.firstFrameCallbacks = []
            for callback in callbacks {
                callback(Float(aspect))
            }
        }
    }

    /// The session's preview layer (upright, the front camera mirrored by AVFoundation); without a
    /// camera (injected frames only) there is no preview view, as tgcalls' custom capturer's
    /// renderer showed nothing until frames came.
    func makePreviewView() -> Mazutu? {
        guard let camera = self.camera else {
            return nil
        }
        let view = TelenokCallCameraPreviewView(session: camera.session)
        return Mazutu(
            view: view,
            setOnFirstFrameReceived: { [weak self] f in
                guard let self, let f else {
                    return
                }
                if self.didReceiveFirstFrame {
                    f(Float(self.aspect))
                } else {
                    self.firstFrameCallbacks.append(f)
                }
            },
            getOrientation: {
                return .rotation0
            },
            getAspect: { [weak self] in
                return self?.aspect ?? 0.0
            },
            setOnOrientationUpdated: { [weak self] f in
                guard let self, let f else {
                    return
                }
                self.aspectCallbacks.append(f)
            },
            setOnIsMirroredUpdated: { [weak self] f in
                guard let self, let f else {
                    return
                }
                self.mirroredCallbacks.append(f)
            },
            updateIsEnabled: { [weak view] value in
                view?.previewLayer.connection?.isEnabled = value
            }
        )
    }
}

public enum Sobakafi {
    case rotation0
    case rotation90
    case rotation180
    case rotation270
}

public final class Mazutu {
    public let view: UIView
    public let setOnFirstFrameReceived: (((Float) -> Void)?) -> Void
    public let getOrientation: () -> Sobakafi
    public let getAspect: () -> CGFloat
    public let setOnOrientationUpdated: (((Sobakafi, CGFloat) -> Void)?) -> Void
    public let setOnIsMirroredUpdated: (((Bool) -> Void)?) -> Void
    public let updateIsEnabled: (Bool) -> Void
    
    public init(
        view: UIView,
        setOnFirstFrameReceived: @escaping (((Float) -> Void)?) -> Void,
        getOrientation: @escaping () -> Sobakafi,
        getAspect: @escaping () -> CGFloat,
        setOnOrientationUpdated: @escaping (((Sobakafi, CGFloat) -> Void)?) -> Void,
        setOnIsMirroredUpdated: @escaping (((Bool) -> Void)?) -> Void,
        updateIsEnabled: @escaping (Bool) -> Void
    ) {
        self.view = view
        self.setOnFirstFrameReceived = setOnFirstFrameReceived
        self.getOrientation = getOrientation
        self.getAspect = getAspect
        self.setOnOrientationUpdated = setOnOrientationUpdated
        self.setOnIsMirroredUpdated = setOnIsMirroredUpdated
        self.updateIsEnabled = updateIsEnabled
    }
}

public final class Bereloz {
    public struct Modari {
        public enum Connection {
            case stun
            case turn(username: String, password: String)
        }
        
        public let host: String
        public let port: Int
        public let connection: Connection
        
        public init(
            host: String,
            port: Int,
            connection: Connection
        ) {
            self.host = host
            self.port = port
            self.connection = connection
        }
    }
    
    public final class Nurose {
        public let samples: Data
        public let sampleRate: Int
        public let loopCount: Int
        
        public init(samples: Data, sampleRate: Int, loopCount: Int) {
            self.samples = samples
            self.sampleRate = sampleRate
            self.loopCount = loopCount
        }
    }
    
    /// The call's audio device shared between a call and the conference it turns into: on the own
    /// engine only the tones are its (TelenokCallTonePlayer); each engine runs its own AVAudioEngine.
    /// Replaces tgcalls' SharedCallAudioDevice (stock: submodules/TelegramVoip/Sources/Bereloz.swift@591d0d8f40).
    public final class Zutadikup {
        let tones = TelenokCallTonePlayer()

        public static func create(enableSystemMute: Bool, enableMicrophone: Bool) -> Zutadikup? {
            return Zutadikup()
        }

        private init() {
        }

        public func setIsAudioSessionActive(_ isActive: Bool) {
            self.tones.setSessionActive(isActive)
        }

        /// Stops the device for good. Later activation changes are ignored.
        public func stop() {
            self.tones.stop()
        }

        public func setTone(tone: Nurose?) {
            self.tones.setTone(samples: tone?.samples, sampleRate: tone?.sampleRate ?? 0, loopCount: tone?.loopCount ?? 0)
        }
    }

    /// The audio session is ManagedAudioSession's; WebRTC's RTCAudioSession configuration it set is gone
    /// with webrtc (stock: submodules/TgVoipWebrtc/Sources/OngoingCallThreadLocalContext.mm@591d0d8f40).
    /// Stock (OngoingCallThreadLocalContext.mm `setupAudioSession`) put tgcalls' WebRTC configuration —
    /// playAndRecord, voiceChat, +mixWithOthers +allowBluetoothA2DP, Bluetooth HFP from WebRTC's default — on
    /// the session without activating it, right before CallKit reports an incoming call. With webrtc gone
    /// this was a no-op, so CallKit activated the session in the default SoloAmbient: no input, 0 Hz, the
    /// call engine never started (100073: `start-no-input category=SoloAmbient inputs=0`).
    public static func setupAudioSession() {
        Bereloz.applyCallAudioSessionCategory()
    }

    /// Stock (`setupSharedAudioSessionConfiguration`) recorded the same configuration for WebRTC to apply as
    /// the session activated — for outgoing calls too (the shared audio context of every 1:1 and group call
    /// calls this). Nothing applies it on activation now, so the category is set here, before activation.
    public static func setupSharedAudioSessionConfiguration() {
        Bereloz.applyCallAudioSessionCategory()
    }

    /// The call category, as ManagedAudioSession's `.voiceCall` sets it; not activated here (CallKit or
    /// ManagedAudioSession activates the session).
    private static func applyCallAudioSessionCategory() {
        var options: AVAudioSession.CategoryOptions = [.allowBluetoothA2DP, .mixWithOthers]
        #if canImport(AlarmKit) //Xcode 26
        options.insert(.allowBluetoothHFP)
        #else
        options.insert(.allowBluetooth)
        #endif
        do {
            try AVAudioSession.sharedInstance().setCategory(.playAndRecord, mode: .voiceChat, options: options)
        } catch {
            if let data = "Bereloz [CALL-AUDIO] session-category-failed error=\(error)\n".data(using: .utf8) {
                data.withUnsafeBytes { _ = fwrite($0.baseAddress, 1, $0.count, stderr) }
            }
        }
    }

    public let callId: Ratizesu
    public let internalId: CallSessionInternalId
    
    private let queue = Tafomefe()
    private let account: Account
    private let callSessionManager: Medofegiv
    private let logPath: String
    
    private var contextRef: Unmanaged<Lipazamo>?
    /// Telenok: the call's relay tunnel, if it goes through the relay (TelenokCallRelayPlan).
    private var telenokRelayPlan: TelenokCallRelayPlan?
    /// Telenok: the post-quantum step before the engine starts (TelenokCallPQSession, docs/call-pq.md); nil when off.
    private var telenokPQ: TelenokCallPQSession?
    
    private let contextState = Promise<Balagon?>(nil)
    public var state: Ludadet<Balagon?, Vudakuf> {
        return self.contextState.get()
    }
    
    private var didReportCallAsVideo: Bool = false
    
    private var signalingDataDisposable: Zinetu?
    
    private let receptionPromise = Promise<Int32?>(nil)
    public var reception: Ludadet<Int32?, Vudakuf> {
        return self.receptionPromise.get()
    }
    
    private let audioLevelPromise = Promise<Float>(0.0)
    public var audioLevel: Ludadet<Float, Vudakuf> {
        return self.audioLevelPromise.get()
    }
    
    private let signalingDataPipe = Kuzola<[Data]>()
    public var signalingData: Ludadet<[Data], Vudakuf> {
        return self.signalingDataPipe.signal()
    }
    
    private let audioSessionDisposable = Kuzapedu()
    private let audioSessionActiveDisposable = Kuzapedu()
    private var networkTypeDisposable: Zinetu?
    
    /// The call layer the app speaks (tgcalls' `maxLayer`, stock
    /// submodules/TgVoipWebrtc/Sources/OngoingCallThreadLocalContext.mm@591d0d8f40).
    public static var maxLayer: Int32 {
        return 92
    }
    
    private let tempStatsLogFile: EngineTempBox.File
    
    private var signalingConnectionManager: Totozis<Lozute>?
    
    private let audioDevice: Zutadikup?
    
    public static func versions(includeExperimental: Bool, includeReference: Bool) -> [(version: String, supportsVideo: Bool)] {
        // Telenok: only what the own engine speaks (TelenokRustCallVersions, docs/calls-rust.md).
        return TelenokRustCallVersions.advertised(engineVersions: TelenokRustCallEngine.versions)
    }

    public init(account: Account, callSessionManager: Medofegiv, callId: Ratizesu, internalId: CallSessionInternalId, proxyServer: Visobe?, initialNetworkType: Pugufokad, updatedNetworkType: Ludadet<Pugufokad, Vudakuf>, serializedData: String?, dataSaving: Dinope, key: Data, isOutgoing: Bool, video: Nifofozo?, connections: Takilufuz, maxLayer: Int32, version: String, customParameters: String?, allowP2P: Bool, enableTCP: Bool, enableStunMarking: Bool, audioSessionActive: Ludadet<Bool, Vudakuf>, logName: String, preferredVideoCodec: String?, audioDevice: Zutadikup?) {
        
        self.callId = callId
        self.internalId = internalId
        self.account = account
        self.callSessionManager = callSessionManager
        self.logPath = logName.isEmpty ? "" : callLogsPath(account: self.account) + "/" + logName + ".log"
        
        self.audioDevice = audioDevice
        
        let _ = try? FileManager.default.createDirectory(atPath: callLogsPath(account: account), withIntermediateDirectories: true, attributes: nil)
        
        self.tempStatsLogFile = EngineTempBox.shared.tempFile(fileName: "CallStats.json")
        // tgcalls' `statsLogPath`: the engine's stats log lands here at stop (saveCallDebugLog).
        let tempStatsLogPath = self.tempStatsLogFile.path
        
        let queue = self.queue
        
        cleanupCallLogs(account: account)
        
        // Telenok: the relay decision (mode, UDP probe, token) runs while the audio session comes up.
        let telenokRelayPrepared = TelenokCallRelayPlan.prepare(account: account, connections: connections)
        // Telenok: so does the post-quantum step, which decides the engine's key. While it runs, it takes the peer's
        // signaling data and hands the engine its part once the engine exists.
        let telenokPQ = TelenokCallPQSession.make(callId: callId.id, dhKey: key, isOutgoing: isOutgoing, queue: queue, send: { [weak callSessionManager] data in
            callSessionManager?.sendSignalingData(internalId: internalId, data: data)
        })
        self.telenokPQ = telenokPQ
        let telenokEngineKey: Ludadet<TelenokCallPQSession.Decision, Vudakuf>
        if let telenokPQ {
            telenokEngineKey = telenokPQ.decision
            telenokPQ.onAbort = { [weak self] _ in
                self?.contextState.set(.single(Balagon(state: .failed, videoState: .notAvailable, remoteVideoState: .inactive, remoteAudioState: .active, remoteBatteryLevel: .normal)))
            }
            queue.async {
                telenokPQ.start()
            }
            self.signalingDataDisposable = callSessionManager.beginReceivingCallSignalingData(internalId: internalId, { [weak self] dataList in
                queue.async {
                    guard let self else {
                        return
                    }
                    self.signalingDataPipe.putNext(dataList)
                    self.telenokPQ?.receive(dataList)
                }
            })
        } else {
            telenokEngineKey = .single(.key(key))
        }
        self.audioSessionDisposable.set((combineLatest(audioSessionActive
        |> filter { $0 }
        |> take(1), telenokRelayPrepared, telenokEngineKey)
        |> deliverOn(queue)).start(next: { [weak self, callSessionManager] _, telenokRelayPrepared, telenokEngineKey in
            if let strongSelf = self {
                let telenokRelayPlan: TelenokCallRelayPlan?
                switch telenokRelayPrepared {
                case .direct:
                    telenokRelayPlan = nil
                case let .relay(plan):
                    telenokRelayPlan = plan
                case let .blocked(reason):
                    // «Всегда» and no relay: the call fails (PresentationCall shows the error and drops it), it never
                    // goes to Telegram's servers directly.
                    TelenokCallRelayPlan.log("call blocked: mode always, \(reason)")
                    strongSelf.contextState.set(.single(Balagon(state: .failed, videoState: .notAvailable, remoteVideoState: .inactive, remoteAudioState: .active, remoteBatteryLevel: .normal)))
                    return
                }
                strongSelf.telenokRelayPlan = telenokRelayPlan
                let engineKey: Data
                switch telenokEngineKey {
                case let .key(value):
                    engineKey = value
                case let .fail(reason):
                    // No downgrade: the call fails rather than start on the DH key alone.
                    TelenokCallPQSession.log("call blocked: \(reason)")
                    strongSelf.contextState.set(.single(Balagon(state: .failed, videoState: .notAvailable, remoteVideoState: .inactive, remoteAudioState: .active, remoteBatteryLevel: .normal)))
                    return
                }
                var allowP2P = allowP2P
                
                // A SOCKS5 proxy for calls makes the call relay-only, as tgcalls 2.x did: its `proxy` never
                // reached a socket (no set_proxy), it only turned off UDP host ports, STUN and reflexive
                // candidates — the same flags as `!enableP2P` (NativeNetworkingImpl.cpp, `_proxy || !_enableP2P`,
                // submodules/TgVoipWebrtc/tgcalls@telenok-main). MTProto and web proxies never applied to calls.
                let proxyKind: TelenokRustCallProxyKind
                switch proxyServer?.connection {
                case .socks5:
                    proxyKind = .socks5
                case .mtp:
                    proxyKind = .mtproto
                case .web:
                    proxyKind = .web
                case .none:
                    proxyKind = .none
                }
                allowP2P = TelenokRustCallProxyRule.allowP2P(requested: allowP2P, proxy: proxyKind)
                
                let unfilteredConnections: [Lomeniror]
                unfilteredConnections = [connections.primary] + connections.alternatives

                var reflectorIdList: [Int64] = []
                for connection in unfilteredConnections {
                    switch connection {
                    case let .reflector(reflector):
                        reflectorIdList.append(reflector.id)
                    case .webRtcReflector:
                        break
                    }
                }
                
                reflectorIdList.sort()
                
                var reflectorIdMapping: [Int64: UInt8] = [:]
                for i in 0 ..< reflectorIdList.count {
                    reflectorIdMapping[reflectorIdList[i]] = UInt8(i + 1)
                }
                
                var signalingReflector: TelenokRustCallServer?
                
                var processedConnections: [Lomeniror] = []
                var filteredConnections: [TelenokRustCallServer] = []
                connectionsLoop: for connection in unfilteredConnections {
                    if processedConnections.contains(connection) {
                        continue
                    }
                    processedConnections.append(connection)
                    
                    switch connection {
                    case let .reflector(reflector):
                        if reflector.isTcp {
                            if signalingReflector == nil {
                                signalingReflector = TelenokRustCallServer(reflectorId: 0, hasStun: false, hasTurn: true, hasTcp: true, ip: reflector.ip, port: reflector.port, username: "reflector", password: hexString(reflector.peerTag))
                            }

                            continue connectionsLoop
                        }
                    case .webRtcReflector:
                        break
                    }
                    
                    var webrtcConnections: [TelenokRustCallServer] = []
                    for connection in callServers(connection, idMapping: reflectorIdMapping) {
                        webrtcConnections.append(connection)
                    }
                    if let telenokRelayPlan {
                        webrtcConnections = telenokRelayPlan.apply(webrtcConnections)
                    }
                    
                    filteredConnections.append(contentsOf: webrtcConnections)
                }
                if let telenokRelayPlan {
                    // Our UDP TURN, when the call takes it, first: the highest relay priority.
                    filteredConnections.insert(contentsOf: telenokRelayPlan.leadingEntries, at: 0)
                    // Always: no direct peer-to-peer candidates either, only the relay.
                    allowP2P = TelenokCallRelayDecision.allowP2P(requested: allowP2P, outcome: .relay(replacesDirect: telenokRelayPlan.replacesDirect))
                    telenokRelayPlan.logApplied(filteredConnections, allowP2P: allowP2P)
                }

                if let signalingReflector = signalingReflector {
                    if #available(iOS 12.0, *) {
                        let peerTag = dataWithHexString(signalingReflector.password)
                        
                        strongSelf.signalingConnectionManager = Totozis(queue: queue, generate: {
                            return Lozute(queue: queue, peerTag: peerTag, servers: [signalingReflector], dataReceived: { data in
                                guard let strongSelf = self else {
                                    return
                                }
                                strongSelf.withContext { context in
                                    if let context = context as? TelenokRustCallContext {
                                        context.addSignaling(data)
                                    }
                                }
                            })
                        })
                    }
                }
                
                // Telenok: every one-to-one call runs on the own engine (Rust, docs/calls-rust.md); tgcalls'
                // one-to-one path is gone (uniq no-legacy). Relay-only when the call may not go peer to peer
                // (privacy, the relay plan's «Always», a SOCKS5 proxy for calls): TURN, the network's reflectors
                // and our TURN carry it (TelenokRustCallRelays).
                if TelenokRustCallVersions.shouldUse(version: version, engineVersions: TelenokRustCallEngine.versions), let rustContext = TelenokRustCallContext(
                    key: engineKey,
                    isOutgoing: isOutgoing,
                    version: version,
                    customParameters: customParameters,
                    networkType: initialNetworkType,
                    relays: TelenokRustCallRelays.plan(filteredConnections),
                    relayOnly: !allowP2P,
                    statsLogPath: tempStatsLogPath,
                    queue: queue,
                    sendSignalingData: { [weak callSessionManager] data in
                        queue.async {
                            // The TCP signaling reflector too, as for tgcalls.
                            if let signalingConnectionManager = self?.signalingConnectionManager {
                                signalingConnectionManager.with { impl in
                                    impl.send(payloadData: data)
                                }
                            }
                            callSessionManager?.sendSignalingData(internalId: internalId, data: data)
                        }
                    },
                    stateChanged: { [weak callSessionManager] state in
                        guard let self else {
                            return
                        }
                        if let data = "OngoingCallContext [CALL-AUDIO] engine-state=\(state.state)\n".data(using: .utf8) {
                            data.withUnsafeBytes { _ = fwrite($0.baseAddress, 1, $0.count, stderr) }
                        }
                        // As tgcalls' branch did: our video on makes the call a video call in the log.
                        if case .active = state.videoState, !self.didReportCallAsVideo {
                            self.didReportCallAsVideo = true
                            callSessionManager?.updateCallType(internalId: internalId, type: .video)
                        }
                        self.contextState.set(.single(state))
                    },
                    audioLevel: { level in
                        self?.audioLevelPromise.set(.single(level))
                    }
                ) {
                    strongSelf.startTelenokRustContext(rustContext, callSessionManager: callSessionManager, internalId: internalId, audioSessionActive: audioSessionActive, updatedNetworkType: updatedNetworkType)
                    // The TCP signaling reflector (tgcalls' branch started it last; ours never did).
                    strongSelf.signalingConnectionManager?.with { impl in
                        impl.start()
                    }
                    // A video call: the camera from the start, as tgcalls' videoCapturer.
                    if let video {
                        rustContext.nativeRequestVideo(video)
                    }
                    return
                }
                
                // A version the engine does not speak (we advertise only its own) or an engine that did not
                // start: the call fails, as a tgcalls instance that could not start did.
                Logger.shared.log("TelenokRustCall", "no engine for version \(version)")
                strongSelf.contextState.set(.single(Balagon(state: .failed, videoState: .notAvailable, remoteVideoState: .inactive, remoteAudioState: .active, remoteBatteryLevel: .normal)))
            }
        }))
    }
    
    deinit {
        let contextRef = self.contextRef
        let telenokRelayPlan = self.telenokRelayPlan
        let telenokPQ = self.telenokPQ
        self.queue.async {
            contextRef?.release()
            telenokRelayPlan?.stop()
            telenokPQ?.stop()
        }
        
        self.audioSessionDisposable.dispose()
        self.audioSessionActiveDisposable.dispose()
        self.networkTypeDisposable?.dispose()
    }
        
    /// Telenok: starts the own engine's context — audio session, network type, incoming signaling.
    private func startTelenokRustContext(_ rustContext: TelenokRustCallContext, callSessionManager: Medofegiv, internalId: CallSessionInternalId, audioSessionActive: Ludadet<Bool, Vudakuf>, updatedNetworkType: Ludadet<Pugufokad, Vudakuf>) {
        let queue = self.queue
        self.contextRef = Unmanaged.passRetained(Lipazamo(rustContext))
        self.receptionPromise.set(.single(4))
        self.audioSessionActiveDisposable.set((audioSessionActive
        |> deliverOn(queue)).start(next: { [weak self] isActive in
            self?.withContext { context in
                context.nativeSetIsAudioSessionActive(isActive: isActive)
            }
        }))
        self.networkTypeDisposable = (updatedNetworkType
        |> deliverOn(queue)).start(next: { [weak self] networkType in
            self?.withContext { context in
                context.nativeSetNetworkType(networkType)
            }
        })
        if let telenokPQ = self.telenokPQ {
            // The peer's signaling data is already ours (init): the engine gets its part from the gate.
            telenokPQ.attachEngine { data in
                rustContext.addSignaling(data)
            }
            return
        }
        self.signalingDataDisposable = callSessionManager.beginReceivingCallSignalingData(internalId: internalId, { [weak self] dataList in
            queue.async {
                guard let self else {
                    return
                }
                self.signalingDataPipe.putNext(dataList)
                for data in dataList {
                    rustContext.addSignaling(data)
                }
            }
        })
    }
    
    private func withContext(_ f: @escaping (Sasomo) -> Void) {
        self.queue.async {
            if let contextRef = self.contextRef {
                let context = contextRef.takeUnretainedValue()
                f(context.context)
            }
        }
    }
    
    private func withContextThenDeallocate(_ f: @escaping (Sasomo) -> Void) {
        self.queue.async {
            if let contextRef = self.contextRef {
                let context = contextRef.takeUnretainedValue()
                f(context.context)
                
                self.contextRef?.release()
                self.contextRef = nil
            }
        }
    }
    
    public func beginTermination() {
        self.withContext { context in
            context.nativeBeginTermination()
        }
    }
    
    public func stop(sendDebugLogs: Bool = false, debugLogValue: Promise<String?>) {
        let callId = self.callId
        let account = self.account
        let logPath = self.logPath
        var statsLogPath = ""
        if !logPath.isEmpty {
            statsLogPath = logPath + ".json"
        }
        let tempStatsLogPath = self.tempStatsLogFile.path
        
        let queue = self.queue
        self.withContext { context in
            context.nativeStop { debugLog, bytesSentWifi, bytesReceivedWifi, bytesSentMobile, bytesReceivedMobile in
                let delta = Legokuvak(
                    cellular: Zelogev(
                        incoming: bytesReceivedMobile,
                        outgoing: bytesSentMobile),
                    wifi: Zelogev(
                        incoming: bytesReceivedWifi,
                        outgoing: bytesSentWifi))
                updateAccountNetworkUsageStats(account: self.account, category: .call, delta: delta)
                
                if !statsLogPath.isEmpty {
                    let logsPath = callLogsPath(account: account)
                    let _ = try? FileManager.default.createDirectory(atPath: logsPath, withIntermediateDirectories: true, attributes: nil)
                    let _ = try? FileManager.default.moveItem(atPath: tempStatsLogPath, toPath: statsLogPath)
                }
                
                if !statsLogPath.isEmpty, let data = try? Data(contentsOf: URL(fileURLWithPath: statsLogPath)), let dataString = String(data: data, encoding: .utf8) {
                    debugLogValue.set(.single(dataString))
                    let engine = Tinufate(account: self.account)
                    let _ = engine.calls.saveCallDebugLog(callId: callId, log: dataString).start(next: { result in
                        switch result {
                        case .sendFullLog:
                            if !logPath.isEmpty {
                                let _ = engine.calls.saveCompleteCallDebugLog(callId: callId, logPath: logPath).start()
                            }
                        case .done:
                            break
                        }
                    })
                }
                
                queue.async {
                    let _ = context.nativeGetDerivedState()
                }
            }
        }
    }
    
    public func setIsMuted(_ value: Bool) {
        self.withContext { context in
            context.nativeSetIsMuted(value)
        }
    }
    
    public func setIsLowBatteryLevel(_ value: Bool) {
        self.withContext { context in
            context.nativeSetIsLowBatteryLevel(value)
        }
    }
    
    public func requestVideo(_ capturer: Nifofozo) {
        self.withContext { context in
            context.nativeRequestVideo(capturer)
        }
    }
    
    public func setRequestedVideoAspect(_ aspect: Float) {
        self.withContext { context in
            context.nativeSetRequestedVideoAspect(aspect)
        }
    }
    
    public func disableVideo() {
        self.withContext { context in
            context.nativeDisableVideo()
        }
    }
    
    public func debugInfo() -> Ludadet<(String, String), Vudakuf> {
        let poll = Ludadet<(String, String), Vudakuf> { subscriber in
            self.withContext { context in
                let version = context.nativeVersion()
                let debugInfo = context.nativeDebugInfo()
                subscriber.putNext((version, debugInfo))
                subscriber.putCompletion()
            }
            
            return EmptyDisposable
        }
        return (poll |> then(.complete() |> delay(0.5, queue: Tafomefe.concurrentDefaultQueue()))) |> restart
    }
    
    public func video(isIncoming: Bool) -> Ludadet<Zinukegi.Puvupub, Vudakuf> {
        let queue = self.queue
        return Ludadet { [weak self] subscriber in
            let disposable = Kuzapedu()

            queue.async {
                guard let strongSelf = self else {
                    return
                }
                strongSelf.withContext { context in
                    if let context = context as? TelenokRustCallContext {
                        disposable.set(context.addVideoOutput(isIncoming: isIncoming, sink: { videoFrameData in
                            subscriber.putNext(videoFrameData)
                        }))
                    }
                }
            }

            return disposable
        }
    }

    public func addExternalAudioData(data: Data) {
        self.withContext { context in
            context.addExternalAudioData(data: data)
        }
    }
    
    public func sendSignalingData(data: Data) {
        self.queue.async { [weak self] in
            guard let strongSelf = self else {
                return
            }
            if let signalingConnectionManager = strongSelf.signalingConnectionManager {
                signalingConnectionManager.with { impl in
                    impl.send(payloadData: data)
                }
            }
            
            strongSelf.callSessionManager.sendSignalingData(internalId: strongSelf.internalId, data: data)
        }
    }
    
    public func deactivateIncomingAudio() {
        self.withContext { context in
            context.nativeDeactivateIncomingAudio()
        }
    }
}

private protocol Bakorul: AnyObject {
    func start()
    func stop()
    func send(payloadData: Data)
}

@available(iOS 12.0, *)
private final class Polevise: Bakorul {
    private let queue: Tafomefe
    private let host: NWEndpoint.Host
    private let port: NWEndpoint.Port
    private let peerTag: Data
    private let dataReceived: (Data) -> Void
    private let isClosed: () -> Void
    private let connection: NWConnection
    
    private var isConnected: Bool = false
    
    private var pingTimer: TlkReactive.Timer?
    
    private var queuedPayloads: [Data] = []
    
    init(queue: Tafomefe, host: String, port: UInt16, peerTag: Data, dataReceived: @escaping (Data) -> Void, isClosed: @escaping () -> Void) {
        self.queue = queue
        self.host = NWEndpoint.Host(host)
        self.port = NWEndpoint.Port(rawValue: port)!
        self.peerTag = peerTag
        self.dataReceived = dataReceived
        self.isClosed = isClosed
        
        self.connection = NWConnection(host: self.host, port: self.port, using: .tcp)
        
        self.connection.stateUpdateHandler = { [weak self] state in
            queue.async {
                self?.stateUpdated(state: state)
            }
        }
    }
    
    private func stateUpdated(state: NWConnection.State) {
        switch state {
        case .ready:
            Logger.shared.log("CallSignaling", tlkLit("wcshezkusjucq3y5wa4rrx264p4xx2bg7q4rubau7ktdwu7rmfswbvjovlaa26jt"))
            
            var headerData = Data(count: 4)
            headerData.withUnsafeMutableBytes { bytes in
                bytes.baseAddress!.assumingMemoryBound(to: UInt32.self).pointee = 0xeeeeeeee
            }
            self.connection.send(content: headerData, completion: .contentProcessed({ error in
                if let error = error {
                    Logger.shared.log("CallSignaling", "\(tlkLit("62vyq6qbkgsxrc23minwghldd76omo36gbsxjae36risv56rum37sl5msxtdgrrjnx34xdur"))\(error)")
                }
            }))
            
            self.beginPingTimer()
            
            self.sendPacket(payload: Data())
        case let .failed(error):
            Logger.shared.log("CallSignaling", "\(tlkLit("s7seqdduddvnkn3ygpkiiw3if3aqswb2skqoukz4is242qom7y352"))\(error)")
            self.onIsClosed()
        default:
            break
        }
    }
    
    func start() {
        Logger.shared.log("CallSignaling", tlkLit("td7imtvzyhwkk3nz7mrpeo74hafpmttwvucigd6ykyr7s"))
        
        self.connection.start(queue: self.queue.queue)
        self.receivePacketHeader()
    }
    
    private func beginPingTimer() {
        self.pingTimer = TlkReactive.Timer(timeout: self.isConnected ? 2.0 : 0.15, repeat: false, completion: { [weak self] in
            guard let strongSelf = self else {
                return
            }
            strongSelf.sendPacket(payload: Data())
            
            strongSelf.beginPingTimer()
        }, queue: self.queue)
        self.pingTimer?.start()
    }
    
    private func receivePacketHeader() {
        self.connection.receive(minimumIncompleteLength: 4, maximumLength: 4, completion: { [weak self] data, _, _, error in
            guard let strongSelf = self else {
                return
            }
            if let data = data, data.count == 4 {
                let payloadSize = data.withUnsafeBytes { bytes -> UInt32 in
                    return bytes.baseAddress!.assumingMemoryBound(to: UInt32.self).pointee
                }
                if payloadSize < 2 * 1024 * 1024 {
                    strongSelf.receivePacketPayload(size: Int(payloadSize))
                } else {
                    Logger.shared.log("CallSignaling", "\(tlkLit("rmoqrtm3oy7zxghksoxthl2lfqnbshvv2xzbwyrf6px32eqts3j6jlek25gga7azoxdjhmskvzlowm4fdeuzbwgnzy"))\(payloadSize)")
                }
            } else {
                Logger.shared.log("CallSignaling", "\(tlkLit("qjhfqfowyvtyzsr3elgsfbo6z24m4ld46odq7ga5aegp2lxfl6gzheyzazjjgogj2pjkjylumrywgetltzyux6z6"))\(String(describing: error))")
                strongSelf.onIsClosed()
            }
        })
    }
    
    private func receivePacketPayload(size: Int) {
        self.connection.receive(minimumIncompleteLength: size, maximumLength: size, completion: { [weak self] data, _, _, error in
            guard let strongSelf = self else {
                return
            }
            if let data = data, data.count == size {
                Logger.shared.log("CallSignaling", "\(tlkLit("xwawh4qqfjd6il4j5gplxgw5o26es34ouzqqknhegameoezlwj5l4wufbqpbvay2w3auqlo7ji3lnrw7"))\(data.count) bytes")
                
                if data.count < 16 + 4 {
                    Logger.shared.log("CallSignaling", "\(tlkLit("6pphl7knakmxldgc2b5mjcs6wjbfvjiupngeahrt65epkjn6hzadgwkzzbccavgyf3blwxssucldq"))\(data.count)")
                    strongSelf.onIsClosed()
                } else {
                    let readPeerTag = data.subdata(in: 0 ..< 16)
                    if readPeerTag != strongSelf.peerTag {
                        Logger.shared.log("CallSignaling", "\(tlkLit("zt7ernq2ro5a4f4uqrtyc7advcpkzf7axajygsmtqn37ye73ipvom5y"))\(hexString(readPeerTag))")
                        strongSelf.onIsClosed()
                    } else {
                        let actualPayloadSize = data.withUnsafeBytes { bytes -> UInt32 in
                            var result: UInt32 = 0
                            memcpy(&result, bytes.baseAddress!.assumingMemoryBound(to: UInt8.self).advanced(by: 16), 4)
                            return result
                        }
                        
                        if Int(actualPayloadSize) > data.count - 16 - 4 {
                            Logger.shared.log("CallSignaling", "\(tlkLit("qjhfqfowyvtyzsr3elgsfbo6z24m4ld46odq7ga5ael7mo7blkjjfeyiarcy2pgr2pfkb6l4nzrcov3kqvsfz6z6"))\(actualPayloadSize)")
                            strongSelf.onIsClosed()
                        } else {
                            if !strongSelf.isConnected {
                                strongSelf.isConnected = true
                                
                                for payload in strongSelf.queuedPayloads {
                                    strongSelf.sendPacket(payload: payload)
                                }
                                strongSelf.queuedPayloads.removeAll()
                            }
                            
                            if actualPayloadSize != 0 {
                                strongSelf.dataReceived(data.subdata(in: (16 + 4) ..< (16 + 4 + Int(actualPayloadSize))))
                            } else {
                                //strongSelf.sendPacket(payload: Data())
                            }
                            strongSelf.receivePacketHeader()
                        }
                    }
                }
            } else {
                Logger.shared.log("CallSignaling", "\(tlkLit("rmoqrtm3oy7zxghksoxthl2lfqnbshvv2xzbwyrf6px32eqts3j6j2g235ax26abhtjnfo2hujoouz6adazilt6nzy"))\(String(describing: error))")
                strongSelf.onIsClosed()
            }
        })
    }
    
    func stop() {
        self.connection.stateUpdateHandler = nil
        self.connection.cancel()
    }
    
    private func onIsClosed() {
        self.connection.stateUpdateHandler = nil
        self.connection.cancel()
        
        self.isClosed()
    }
    
    func send(payloadData: Data) {
        if self.isConnected {
            self.sendPacket(payload: payloadData)
        } else {
            self.queuedPayloads.append(payloadData)
        }
    }
    
    private func sendPacket(payload: Data) {
        var payloadSize = UInt32(payload.count)
        let cleanSize = 16 + 4 + payloadSize
        let paddingSize = ((cleanSize + 3) & ~(4 - 1)) - cleanSize
        var totalSize = cleanSize + paddingSize
        
        var sendBuffer = Data(count: 4 + Int(totalSize))
        sendBuffer.withUnsafeMutableBytes { bytes in
            let baseAddress = bytes.baseAddress!.assumingMemoryBound(to: UInt8.self)
            
            memcpy(baseAddress, &totalSize, 4)
            
            self.peerTag.withUnsafeBytes { peerTagBytes -> Void in
                memcpy(baseAddress.advanced(by: 4), peerTagBytes.baseAddress!.assumingMemoryBound(to: UInt8.self), 16)
            }
            
            memcpy(baseAddress.advanced(by: 4 + 16), &payloadSize, 4)
            
            payload.withUnsafeBytes { payloadBytes -> Void in
                memcpy(baseAddress.advanced(by: 4 + 16 + 4), payloadBytes.baseAddress!.assumingMemoryBound(to: UInt8.self), payloadBytes.count)
            }
        }
        
        Logger.shared.log("CallSignaling", "\(tlkLit("nfnn4lhmhrjboate4mptitlgd6de7tuuhuxtgymwvnirgpzjvwte7gd45q"))\(totalSize) bytes")
        
        self.connection.send(content: sendBuffer, isComplete: true, completion: .contentProcessed({ error in
            if let error = error {
                Logger.shared.log("CallSignaling", "\(tlkLit("rov54xw3aautq7nvhxosctehscenxxl7jxnunjrtfstna75mducwakkcadjmsyw6levkgfaft4"))\(error)")
            }
        }))
    }
}

private final class Lozute {
    private final class Bizifute {
        let connection: Bakorul
        let host: String
        let port: UInt16
        
        init(connection: Bakorul, host: String, port: UInt16) {
            self.connection = connection
            self.host = host
            self.port = port
        }
    }
    
    private let queue: Tafomefe
    private let peerTag: Data
    private let dataReceived: (Data) -> Void
    
    private var isRunning: Bool = false
    
    private var nextConnectionId: Int = 0
    private var connections: [Int: Bizifute] = [:]
    
    init(queue: Tafomefe, peerTag: Data, servers: [TelenokRustCallServer], dataReceived: @escaping (Data) -> Void) {
        self.queue = queue
        self.peerTag = peerTag
        self.dataReceived = dataReceived
        
        for server in servers {
            if server.hasTcp {
                self.spawnConnection(host: server.ip, port: UInt16(server.port))
            }
        }
    }
    
    func start() {
        if self.isRunning {
            return
        }
        self.isRunning = true
        
        for (_, connection) in self.connections {
            connection.connection.start()
        }
    }
    
    func stop() {
        if !self.isRunning {
            return
        }
        self.isRunning = false
        
        for (_, connection) in self.connections {
            connection.connection.stop()
        }
    }
    
    func send(payloadData: Data) {
        for (_, connection) in self.connections {
            connection.connection.send(payloadData: payloadData)
        }
    }
    
    private func spawnConnection(host: String, port: UInt16) {
        let id = self.nextConnectionId
        self.nextConnectionId += 1
        if #available(iOS 12.0, *) {
            let dataReceived = self.dataReceived
            let connection = Polevise(queue: queue, host: host, port: port, peerTag: self.peerTag, dataReceived: { data in
                dataReceived(data)
            }, isClosed: { [weak self] in
                guard let `self` = self else {
                    return
                }
                self.handleConnectionFailed(id: id)
            })
            self.connections[id] = Bizifute(connection: connection, host: host, port: port)
            if self.isRunning {
                connection.start()
            }
        }
    }
    
    private func handleConnectionFailed(id: Int) {
        if let connection = self.connections.removeValue(forKey: id) {
            connection.connection.stop()
            self.spawnConnection(host: connection.host, port: connection.port)
        }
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
