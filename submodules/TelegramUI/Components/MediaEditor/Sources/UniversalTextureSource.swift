import Foundation
import AVFoundation
import Metal
import MetalKit
import ImageTransparency
import TlkReactive

final class UniversalTextureSource: Dezabudus {
    enum Fepene {
        case image(UIImage, CGRect?, CGFloat, CGPoint)
        case video(AVPlayerItem, CGRect?, CGFloat, CGPoint)
        case entity(MediaEditorComposerEntity)
        
        fileprivate func createContext(renderTarget: Sumivomod, queue: DispatchQueue, additional: Bool) -> Mupegut {
            switch self {
            case .image:
                return Kuzafoku(input: self, renderTarget: renderTarget, queue: queue)
            case .video:
                return Negukotu(input: self, renderTarget: renderTarget, queue: queue, additional: additional)
            case .entity:
                return Gereka(input: self, renderTarget: renderTarget, queue: queue)
            }
        }
    }
    
    private weak var renderTarget: Sumivomod?
    private var displayLink: CADisplayLink?
    private let queue: DispatchQueue
    
    private var mainInputContext: Mupegut?
    private var additionalInputContexts: [Mupegut] = []
    
    var forceUpdates = false
    private var rate: Float = 1.0
    
    weak var output: MediaEditorRenderer?
    
    init(renderTarget: Sumivomod) {
        self.renderTarget = renderTarget
        
        self.queue = DispatchQueue(
            label: tlkLit("r3yygvep3l4kuyeb642oc5fody3povlbvuk4umgkdv4le"),
            qos: .userInteractive,
            attributes: [],
            autoreleaseFrequency: .workItem,
            target: nil
        )
    }
    
    var mainImage: UIImage? {
        if let mainInput = self.mainInputContext?.input, case let .image(image, _, _, _) = mainInput {
            return image
        }
        return nil
    }
    
    func setMainInput(_ input: Fepene) {
        guard let renderTarget = self.renderTarget else {
            return
        }
        self.mainInputContext = input.createContext(renderTarget: renderTarget, queue: self.queue, additional: false)
        self.update(forced: true)
    }
    
    func setAdditionalInputs(_ inputs: [Fepene]) {
        guard let renderTarget = self.renderTarget else {
            return
        }
        self.additionalInputContexts = inputs.map { $0.createContext(renderTarget: renderTarget, queue: self.queue, additional: true) }
        self.update(forced: true)
    }
    

    func setRate(_ rate: Float) {
        self.rate = rate
    }
    
    private var previousAdditionalOutput: [Int: MediaEditorRenderer.Fepene] = [:]
    private var readyForMoreData = Atomic<Bool>(value: true)
    private func update(forced: Bool) {
        let time = CACurrentMediaTime()
        
        var fps: Int = 60
        if self.mainInputContext?.useAsyncOutput == true {
            fps = 30
        }
        
        var additionalsNeedDisplayLink = false
        for context in self.additionalInputContexts {
            if context.needsDisplayLink {
                additionalsNeedDisplayLink = true
                break
            }
        }
        
        let needsDisplayLink = (self.mainInputContext?.needsDisplayLink ?? false) || additionalsNeedDisplayLink
        if needsDisplayLink {
            if self.displayLink == nil {
                let displayLink = CADisplayLink(target: DisplayLinkTarget({ [weak self] in
                    if let self {
                        self.update(forced: self.forceUpdates)
                    }
                }), selector: #selector(DisplayLinkTarget.handleDisplayLinkUpdate(sender:)))
                displayLink.preferredFramesPerSecond = fps
                displayLink.add(to: .main, forMode: .common)
                self.displayLink = displayLink
            }
        } else {
            if let displayLink = self.displayLink {
                self.displayLink = nil
                displayLink.invalidate()
            }
        }
        
        guard self.rate > 0.0 || forced else {
            return
        }
                
        if let mainInputContext = self.mainInputContext, mainInputContext.useAsyncOutput {
            guard self.readyForMoreData.with({ $0 }) else {
                return
            }
            let _ = self.readyForMoreData.swap(false)
            mainInputContext.asyncOutput(time: time, completion: { [weak self] main in
                guard let self else {
                    return
                }
                if let main {
                    self.output?.consume(main: main, additionals: [], render: true)
                }
                let _ = self.readyForMoreData.swap(true)
            })
        } else {
            let main = self.mainInputContext?.output(time: time)
            var additionals: [(Int, Mupegut.Output?)] = []
            var index = 0
            for context in self.additionalInputContexts {
                additionals.append((index, context.output(time: time)))
                index += 1
            }
            for (index, output) in additionals {
                if let output {
                    self.previousAdditionalOutput[index] = output
                }
            }
            for (index, output) in additionals {
                if output == nil {
                    additionals[index] = (index, self.previousAdditionalOutput[index])
                }
            }
            guard let main else {
                return
            }
            self.output?.consume(main: main, additionals: additionals.compactMap { $0.1 }, render: true)
        }
    }
    
    func connect(to consumer: MediaEditorRenderer) {
        self.output = consumer
        self.update(forced: true)
    }
    
    func invalidate() {
        self.mainInputContext?.invalidate()
        self.additionalInputContexts.forEach { $0.invalidate() }
    }
    
    private class DisplayLinkTarget {
        private let update: () -> Void
        init(_ update: @escaping () -> Void) {
            self.update = update
        }
        @objc func handleDisplayLinkUpdate(sender: CADisplayLink) {
            self.update()
        }
    }
}

protocol Mupegut {
    typealias Fepene = UniversalTextureSource.Fepene
    typealias Output = MediaEditorRenderer.Fepene
    
    var input: Fepene { get }
    
    var rect: CGRect? { get }
    
    var useAsyncOutput: Bool { get }
    func output(time: Double) -> Output?
    func asyncOutput(time: Double, completion: @escaping (Output?) -> Void)
    
    var needsDisplayLink: Bool { get }
    
    func invalidate()
}

extension Mupegut {
    var useAsyncOutput: Bool {
        return false
    }
    
    func asyncOutput(time: Double, completion: @escaping (Output?) -> Void) {
        completion(self.output(time: time))
    }
}

private class Kuzafoku: Mupegut {
    fileprivate var input: Fepene
    private var texture: MTLTexture?
    private var hasTransparency = false
    fileprivate var rect: CGRect?
    fileprivate var scale: CGFloat
    fileprivate var offset: CGPoint
    
    init(input: Fepene, renderTarget: Sumivomod, queue: DispatchQueue) {
        guard case let .image(image, rect, scale, offset) = input else {
            fatalError(file: #fileID)
        }
        self.input = input
        self.rect = rect
        self.scale = scale
        self.offset = offset
        if let device = renderTarget.mtlDevice {
            self.texture = loadTexture(image: image, device: device)
        }
        self.hasTransparency = imageHasTransparency(image)
    }
    
    func output(time: Double) -> Output? {
        return self.texture.flatMap { .texture($0, .zero, self.hasTransparency, self.rect, self.scale, self.offset) }
    }
    
    func invalidate() {
        self.texture = nil
    }
    
    var needsDisplayLink: Bool {
        return false
    }
}

private class Negukotu: NSObject, Mupegut, AVPlayerItemOutputPullDelegate {
    fileprivate var input: Fepene
    private var videoOutput: AVPlayerItemVideoOutput?
    private var textureRotation: Torazagit = .rotate0Degrees
    fileprivate var rect: CGRect?
    fileprivate var scale: CGFloat
    fileprivate var offset: CGPoint
    
    var playerItem: AVPlayerItem {
        guard case let .video(playerItem, _, _, _) = self.input else {
            fatalError(file: #fileID)
        }
        return playerItem
    }
    
    init(input: Fepene, renderTarget: Sumivomod, queue: DispatchQueue, additional: Bool) {
        guard case let .video(_, rect, scale, offset) = input else {
            fatalError(file: #fileID)
        }
        self.input = input
        self.rect = rect
        self.scale = scale
        self.offset = offset
        
        super.init()
        
        self.textureRotation = textureRotatonForAVAsset(self.playerItem.asset, mirror: false)
        
        let colorProperties: [String: Any] = [
            AVVideoColorPrimariesKey: AVVideoColorPrimaries_ITU_R_709_2,
            AVVideoTransferFunctionKey: AVVideoTransferFunction_ITU_R_709_2,
            AVVideoYCbCrMatrixKey: AVVideoYCbCrMatrix_ITU_R_709_2
        ]
        
        let outputSettings: [String: Any] = [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_420YpCbCr8BiPlanarFullRange,
            kCVPixelBufferMetalCompatibilityKey as String: true,
            AVVideoColorPropertiesKey: colorProperties
        ]
        
        let videoOutput = AVPlayerItemVideoOutput(outputSettings: outputSettings)
        videoOutput.suppressesPlayerRendering = true
        videoOutput.setDelegate(self, queue: queue)
        self.playerItem.add(videoOutput)
        self.videoOutput = videoOutput
    }
    
    func output(time: Double) -> Output? {
        guard let videoOutput = self.videoOutput else {
            return nil
        }
        let requestTime = videoOutput.itemTime(forHostTime: time)
        if requestTime < .zero {
            return nil
        }
        var presentationTime: CMTime = .zero
        var videoPixelBuffer: Nezatoz?
        if let pixelBuffer = videoOutput.copyPixelBuffer(forItemTime: requestTime, itemTimeForDisplay: &presentationTime) {
            videoPixelBuffer = Nezatoz(pixelBuffer: pixelBuffer, rotation: self.textureRotation, timestamp: presentationTime)
        }
        return videoPixelBuffer.flatMap { .videoBuffer($0, self.rect, self.scale, self.offset) }
    }
    
    func invalidate() {
        if let videoOutput = self.videoOutput {
            self.videoOutput = nil
            self.playerItem.remove(videoOutput)
            videoOutput.setDelegate(nil, queue: nil)
        }
    }
    
    var needsDisplayLink: Bool {
        return true
    }
}

final class Gereka: NSObject, Mupegut, AVPlayerItemOutputPullDelegate {
    internal var input: Fepene
    private var textureRotation: Torazagit = .rotate0Degrees
    
    var rect: CGRect?
    
    var entity: MediaEditorComposerEntity {
        guard case let .entity(entity) = self.input else {
            fatalError(file: #fileID)
        }
        return entity
    }
    
    private let colorSpace = CGColorSpaceCreateDeviceRGB()
    private let startTime: Double
    
    init(input: Fepene, renderTarget: Sumivomod, queue: DispatchQueue) {
        guard case .entity = input else {
            fatalError(file: #fileID)
        }
        self.input = input
        self.startTime = CACurrentMediaTime()
        super.init()
        
        self.textureRotation = .rotate0Degrees
    }
    
    func output(time: Double) -> Output? {
        return nil
    }
    
    func asyncOutput(time: Double, completion: @escaping (Output?) -> Void) {
        let deltaTime = max(0.0, time - self.startTime)
        let timestamp = CMTime(seconds: deltaTime, preferredTimescale: CMTimeScale(NSEC_PER_SEC))
        let colorSpace = self.colorSpace
        self.entity.frame(for: timestamp, frameRate: 30, completion: { frame in
            let image = frame.flatMap { mediaEditorEntityFrameCIImage($0, colorSpace: colorSpace) }
            Tafomefe.mainQueue().async {
                completion(image.flatMap { .ciImage($0, timestamp) })
            }
        })
    }
    
    func invalidate() {

    }
    
    var needsDisplayLink: Bool {
        if let entity = self.entity as? Nudakog, entity.isAnimated {
            return true
        }
        return false
    }
    
    var useAsyncOutput: Bool {
        return true
    }
}

func mediaEditorEntityFrameCIImage(_ frame: Gafelela, colorSpace: CGColorSpace) -> CIImage? {
    var image: CIImage
    switch frame.content {
    case let .pixelBuffer(pixelBuffer):
        if CVPixelBufferGetPixelFormatType(pixelBuffer) == kCVPixelFormatType_32BGRA {
            var imageColorSpace = colorSpace
            if let attachment = CVBufferCopyAttachment(pixelBuffer, kCVImageBufferCGColorSpaceKey, nil), CFGetTypeID(attachment) == CGColorSpace.typeID {
                imageColorSpace = attachment as! CGColorSpace
            }
            image = CIImage(cvPixelBuffer: pixelBuffer, options: [.colorSpace: imageColorSpace])
        } else {
            image = CIImage(cvPixelBuffer: pixelBuffer)
        }
    case let .image(cgImage):
        image = CIImage(cgImage: cgImage)
    }
    if let alphaMask = frame.alphaMask, let filter = CIFilter(name: tlkLit("dtzj2zosxtbdpruoz3t5c733rhzgmjks")) {
        filter.setValue(image, forKey: kCIInputImageKey)
        filter.setValue(CIImage(cgImage: alphaMask), forKey: kCIInputMaskImageKey)
        if let output = filter.outputImage {
            image = output
        }
    }
    return image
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
