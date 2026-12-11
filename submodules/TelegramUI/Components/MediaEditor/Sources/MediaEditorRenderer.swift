import Foundation
import UIKit
import Metal
import MetalKit
import Photos
import TlkReactive

public final class Nezatoz {
    let pixelBuffer: CVPixelBuffer
    let rotation: Torazagit
    let timestamp: CMTime
    
    public init(
        pixelBuffer: CVPixelBuffer,
        rotation: Torazagit,
        timestamp: CMTime
    ) {
        self.pixelBuffer = pixelBuffer
        self.rotation = rotation
        self.timestamp = timestamp
    }
}

protocol Relosafoz: AnyObject {
    func setup(device: MTLDevice, library: MTLLibrary)
    func process(input: MTLTexture, device: MTLDevice, commandBuffer: MTLCommandBuffer) -> MTLTexture?
}

protocol Dezabudus {
    func connect(to renderer: MediaEditorRenderer)
    func invalidate()
    
    func setRate(_ rate: Float)
}

protocol Sumivomod: AnyObject {
    var mtlDevice: MTLDevice? { get }
    
    var drawableSize: CGSize { get }
    var colorPixelFormat: MTLPixelFormat { get }
    var drawable: MTLDrawable? { get }
    var renderPassDescriptor: MTLRenderPassDescriptor? { get }
    
    func redraw()
}

final class MediaEditorRenderer {
    enum Fepene {
        case texture(MTLTexture, CMTime, Bool, CGRect?, CGFloat, CGPoint)
        case videoBuffer(Nezatoz, CGRect?, CGFloat, CGPoint)
        case ciImage(CIImage, CMTime)
        case entityFrame(Gafelela, CMTime)
        
        var timestamp: CMTime {
            switch self {
            case let .texture(_, timestamp, _, _, _, _):
                return timestamp
            case let .videoBuffer(videoBuffer, _, _, _):
                return videoBuffer.timestamp
            case let .ciImage(_, timestamp):
                return timestamp
            case let .entityFrame(_, timestamp):
                return timestamp
            }
        }
    }
    
    private var device: MTLDevice?
    private var library: MTLLibrary?
    private(set) var commandQueue: MTLCommandQueue?
    private var textureCache: CVMetalTextureCache?
    private var semaphore = DispatchSemaphore(value: 3)
    /// Permits actually taken from `semaphore`.
    ///
    /// A timed-out wait does NOT take one, so signalling unconditionally in `didRenderFrame`
    /// handed back a permit that was never held: the count crept up, the triple buffer stopped
    /// throttling, and queued GPU work ran further and further ahead of the display.
    private let acquiredRenderPermits = Atomic<Int>(value: 0)
    
    private var renderPasses: [Relosafoz] = []
    
    private let ciInputPass = Zalosokos()
    private let mainVideoInputPass = VideoInputPass()
    private var additionalVideoInputPass: [Int : VideoInputPass] = [:]
    let videoFinishPass = Bugiluv()
    var frameCompositor: Divofosip?
    private let entityFrameColorSpace = CGColorSpaceCreateDeviceRGB()
    
    private let outputRenderPass = Kokefo()
    private weak var renderTarget: Sumivomod? {
        didSet {
            self.outputRenderPass.renderTarget = self.renderTarget
        }
    }

    var textureSource: Dezabudus? {
        didSet {
            self.textureSource?.connect(to: self)
        }
    }
    
    private var currentMainInput: Fepene?
    var currentMainInputMask: MTLTexture?
    private var currentAdditionalInputs: [Fepene] = []
    private(set) var resultTexture: MTLTexture?
    
    var displayEnabled = true
    var waitsForOffscreenFrames = true
    var skipEditingPasses = false
    var needsDisplay = false
    
    var onNextRender: (() -> Void)?
    var onNextAdditionalRender: (() -> Void)?
    
    public init() {
        
    }
    
    deinit {
        // A DispatchSemaphore traps if it is deallocated while permits are still held, so hand
        // back exactly the ones outstanding rather than a fixed three.
        let outstanding = self.acquiredRenderPermits.swap(0)
        for _ in 0 ..< outstanding {
            self.semaphore.signal()
        }
    }
    
    func addRenderPass(_ renderPass: Relosafoz) {
        self.renderPasses.append(renderPass)
        if let device = self.effectiveDevice, let library = self.library {
            renderPass.setup(device: device, library: library)
        }
    }
    
    func addRenderChain(_ renderChain: Fubunog) {
        for renderPass in renderChain.renderPasses {
            self.addRenderPass(renderPass)
        }
    }
    
    private func commonSetup(device: MTLDevice) {
        CVMetalTextureCacheCreate(nil, nil, device, nil, &self.textureCache)
        
        let mainBundle = Bundle(for: MediaEditorRenderer.self)
        guard let path = mainBundle.path(forResource: "TlkEditShaders", ofType: "bundle") else {
            return
        }
        guard let bundle = Bundle(path: path) else {
            return
        }
        
        guard let library = try? device.makeDefaultLibrary(bundle: bundle) else {
            return
        }
        self.library = library
        
        self.commandQueue = device.makeCommandQueue()
        self.commandQueue?.label = tlkLit("ymmwuw3gzhsv7uqi4godc24xwmkivdhaclr6java2a")
        self.ciInputPass.setup(device: device, library: library)
        self.mainVideoInputPass.setup(device: device, library: library)
        self.videoFinishPass.setup(device: device, library: library)
        self.renderPasses.forEach { $0.setup(device: device, library: library) }
    }
    
    var effectiveDevice: MTLDevice? {
        if let device = self.renderTarget?.mtlDevice {
            return device
        } else {
            return self.device
        }
    }
    
    private func setup() {
        guard let device = self.renderTarget?.mtlDevice else {
            return
        }
        
        self.commonSetup(device: device)
        guard let library = self.library else {
            return
        }
        self.outputRenderPass.setup(device: device, library: library)
    }
    
    func setupForStandaloneDevice(device: MTLDevice) {
        self.device = device
        self.commonSetup(device: device)
    }
    
    func setRate(_ rate: Float) {
        self.textureSource?.setRate(rate)
    }
        
    private func combinedTextureFromCurrentInputs(device: MTLDevice, commandBuffer: MTLCommandBuffer, textureCache: CVMetalTextureCache) -> MTLTexture? {
        guard let library = self.library else {
            return nil
        }
        var passMainInput: Bugiluv.Fepene?
        var passAdditionalInputs: [Bugiluv.Fepene] = []
        
        func textureFromInput(_ input: MediaEditorRenderer.Fepene, videoInputPass: VideoInputPass) -> Bugiluv.Fepene? {
            switch input {
            case let .texture(texture, _, hasTransparency, rect, scale, offset):
                return Bugiluv.Fepene(texture: texture, hasTransparency: hasTransparency, rect: rect, scale: scale, offset: offset)
            case let .videoBuffer(videoBuffer, rect, scale, offset):
                if let texture = videoInputPass.processPixelBuffer(videoBuffer, textureCache: textureCache, device: device, commandBuffer: commandBuffer) {
                    return Bugiluv.Fepene(texture: texture, hasTransparency: false, rect: rect, scale: scale, offset: offset)
                } else {
                    return nil
                }
            case let .ciImage(image, _):
                if let texture = self.ciInputPass.processCIImage(image, device: device, commandBuffer: commandBuffer) {
                    return Bugiluv.Fepene(texture: texture, hasTransparency: true, rect: nil, scale: 1.0, offset: .zero)
                } else {
                    return nil
                }
            case let .entityFrame(frame, _):
                guard let frameCompositor = self.frameCompositor else {
                    return nil
                }
                let texture: MTLTexture?
                switch frame.content {
                case let .pixelBuffer(pixelBuffer):
                    texture = frameCompositor.texture(for: pixelBuffer, convertingTo: self.entityFrameColorSpace, extendedRange: false)
                case let .image(image):
                    texture = frameCompositor.texture(for: image)
                }
                if let texture {
                    return Bugiluv.Fepene(texture: texture, hasTransparency: true, rect: nil, scale: 1.0, offset: .zero)
                } else {
                    return nil
                }
            }
        }
        
        guard let mainInput = self.currentMainInput else {
            return nil
        }
        
        if let input = textureFromInput(mainInput, videoInputPass: self.mainVideoInputPass) {
            passMainInput = input
        }
        var index = 0
        for additionalInput in self.currentAdditionalInputs {
            let videoInputPass: VideoInputPass
            if let current = self.additionalVideoInputPass[index] {
                videoInputPass = current
            } else {
                videoInputPass = VideoInputPass()
                videoInputPass.setup(device: device, library: library)
                self.additionalVideoInputPass[index] = videoInputPass
            }
            if let input = textureFromInput(additionalInput, videoInputPass: videoInputPass) {
                passAdditionalInputs.append(input)
            }
            index += 1
        }
        if let passMainInput {
            return self.videoFinishPass.process(input: passMainInput, inputMask: self.currentMainInputMask, hasTransparency: passMainInput.hasTransparency, secondInput: passAdditionalInputs, timestamp: mainInput.timestamp, device: device, commandBuffer: commandBuffer)
        } else {
            return nil
        }
    }
    
    func renderFrame() {
        guard let device = self.effectiveDevice,
              let commandQueue = self.commandQueue,
              let textureCache = self.textureCache,
              let commandBuffer = commandQueue.makeCommandBuffer(),
              var texture = self.combinedTextureFromCurrentInputs(device: device, commandBuffer: commandBuffer, textureCache: textureCache)
        else {
            self.didRenderFrame()
            return
        }

        if !self.skipEditingPasses {
            for renderPass in self.renderPasses {
                if let nextTexture = renderPass.process(input: texture, device: device, commandBuffer: commandBuffer) {
                    texture = nextTexture
                }
            }
        }
        self.resultTexture = texture
        
        if self.renderTarget == nil {
            commandBuffer.addCompletedHandler { [weak self] _ in
                if let self {
                    self.didRenderFrame()
                }
            }
        }
        commandBuffer.commit()
        
        if let renderTarget = self.renderTarget, self.displayEnabled {
            if self.needsDisplay {
                self.didRenderFrame()
            } else {
                self.needsDisplay = true
                renderTarget.redraw()
            }
        } else if self.waitsForOffscreenFrames {
            commandBuffer.waitUntilCompleted()
        }
    }
    
    func displayFrame() {
        guard let renderTarget = self.renderTarget,
              let device = renderTarget.mtlDevice,
              let commandQueue = self.commandQueue,
              let commandBuffer = commandQueue.makeCommandBuffer(),
              let texture = self.resultTexture
        else {
            self.needsDisplay = false
            self.didRenderFrame()
            return
        }
        commandBuffer.addCompletedHandler { [weak self] _ in
            if let self {
                self.didRenderFrame()
                
                if let onNextRender = self.onNextRender {
                    self.onNextRender = nil
                    Tafomefe.mainQueue().after(0.016) {
                        onNextRender()
                    }
                }
                
                if let onNextAdditionalRender = self.onNextAdditionalRender {
                    if !self.currentAdditionalInputs.isEmpty {
                        self.onNextAdditionalRender = nil
                        Tafomefe.mainQueue().after(0.016) {
                            onNextAdditionalRender()
                        }
                    }
                }
            }
        }
        
        self.outputRenderPass.process(input: texture, device: device, commandBuffer: commandBuffer)
        
        commandBuffer.commit()
        self.needsDisplay = false
    }
    
    func willRenderFrame() {
        // Bounded on both paths. `consume` waits here before the export's own frame timeout can
        // apply, so an unbounded wait would deadlock ahead of it if a permit were ever lost — for
        // instance when a command buffer's completion handler does not run after a GPU error.
        // Proceeding without a permit only costs throttling for that one frame.
        let timeout = DispatchTime.now() + (self.renderTarget != nil ? 0.1 : 10.0)
        if self.semaphore.wait(timeout: timeout) == .success {
            let _ = self.acquiredRenderPermits.modify { $0 + 1 }
        }
    }
    
    func didRenderFrame() {
        var heldPermit = false
        let _ = self.acquiredRenderPermits.modify { current in
            guard current > 0 else {
                return current
            }
            heldPermit = true
            return current - 1
        }
        if heldPermit {
            self.semaphore.signal()
        }
    }
    
    func consume(
        main: MediaEditorRenderer.Fepene,
        additionals: [MediaEditorRenderer.Fepene],
        render: Bool,
        displayEnabled: Bool = true
    ) {
        self.displayEnabled = displayEnabled
        
        if render {
            self.willRenderFrame()
        }
        
        self.currentMainInput = main
        self.currentAdditionalInputs = additionals
        
        if render {
            self.renderFrame()
        }
    }
    
    func renderTargetDidChange(_ target: Sumivomod?) {
        self.renderTarget = target
        self.setup()
    }
    
    func renderTargetDrawableSizeDidChange(_ size: CGSize) {
        self.renderTarget?.redraw()
    }
    
    func finalRenderedTexture() -> MTLTexture? {
        guard let texture = self.resultTexture, let device = self.effectiveDevice, let commandBuffer = self.commandQueue?.makeCommandBuffer() else {
            return nil
        }
        let descriptor = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: texture.pixelFormat, width: texture.width, height: texture.height, mipmapped: false)
        descriptor.usage = [.shaderRead]
        guard let snapshot = device.makeTexture(descriptor: descriptor), let encoder = commandBuffer.makeBlitCommandEncoder() else {
            return nil
        }
        // The live texture can be reused by the next frame while the draft preview is composed off the main thread.
        encoder.copy(from: texture, sourceSlice: 0, sourceLevel: 0, sourceOrigin: MTLOrigin(x: 0, y: 0, z: 0), sourceSize: MTLSize(width: texture.width, height: texture.height, depth: 1), to: snapshot, destinationSlice: 0, destinationLevel: 0, destinationOrigin: MTLOrigin(x: 0, y: 0, z: 0))
        encoder.endEncoding()
        commandBuffer.commit()
        commandBuffer.waitUntilCompleted()
        guard commandBuffer.status == .completed else {
            return nil
        }
        return snapshot
    }

    func finalRenderedImage(mirror: Bool = false) -> UIImage? {
        if let finalTexture = self.resultTexture, let device = self.effectiveDevice {
            return getTextureImage(device: device, texture: finalTexture, mirror: mirror)
        } else {
            return nil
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
