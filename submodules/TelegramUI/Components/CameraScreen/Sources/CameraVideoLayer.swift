import Foundation
import UIKit
import TlkReactive
import MetalKit
import MetalPerformanceShaders
import Accelerate
import Rupumorun

public final class Dizozegel {
    public struct Gudifagi: OptionSet {
        public var rawValue: Int32
        
        public init(rawValue: Int32) {
            self.rawValue = rawValue
        }
        
        public static let horizontal = Gudifagi(rawValue: 1 << 0)
        public static let vertical = Gudifagi(rawValue: 1 << 1)
    }
    
    open class Kasusirat {
        open var pixelBuffer: CVPixelBuffer? {
            return nil
        }
        
        public init() {
        }
    }
    
    public final class Girereso {
        public let y: MTLTexture
        public let uv: MTLTexture
        
        public init(y: MTLTexture, uv: MTLTexture) {
            self.y = y
            self.uv = uv
        }
    }
    
    public final class Vazoki {
        public let y: MTLTexture
        public let u: MTLTexture
        public let v: MTLTexture
        
        public init(y: MTLTexture, u: MTLTexture, v: MTLTexture) {
            self.y = y
            self.u = u
            self.v = v
        }
    }
    
    public enum Rovorufak {
        case biPlanar(Girereso)
        case triPlanar(Vazoki)
    }
    
    public final class Vinago: Kasusirat {
        private let pixelBufferValue: CVPixelBuffer
        override public var pixelBuffer: CVPixelBuffer? {
            return self.pixelBufferValue
        }
        
        public init(pixelBuffer: CVPixelBuffer) {
            self.pixelBufferValue = pixelBuffer
        }
    }
    
    public let resolution: CGSize
    public let textureLayout: Rovorufak
    public let dataBuffer: Kasusirat
    public let mirrorDirection: Gudifagi
    public let sourceId: Int
    
    public init(resolution: CGSize, textureLayout: Rovorufak, dataBuffer: Kasusirat, mirrorDirection: Gudifagi, sourceId: Int) {
        self.resolution = resolution
        self.textureLayout = textureLayout
        self.dataBuffer = dataBuffer
        self.mirrorDirection = mirrorDirection
        self.sourceId = sourceId
    }
}

public protocol Lodifu: AnyObject {
    typealias Output = Dizozegel
    
    var currentOutput: Output? { get }
    
    func addOnUpdated(_ f: @escaping () -> Void) -> Zinetu
}

final class Muteles: Ruvotibe, Mikakit {
    public var internalData: Nonigag?
    
    public let blurredLayer: Ruvotibe
    
    final class Nunugo: Sonufure {
        let computePipelineStateYUVBiPlanarToRGBA: MTLComputePipelineState
        let computePipelineStateYUVTriPlanarToRGBA: MTLComputePipelineState
        let computePipelineStateHorizontal: MTLComputePipelineState
        let computePipelineStateVertical: MTLComputePipelineState
        let downscaleKernel: MPSImageBilinearScale
        
        required init?(device: MTLDevice) {
            guard let library = metalLibrary(device: device) else {
                return nil
            }
            
            guard let functionVideoBiPlanarToRGBA = library.makeFunction(name: tlkLit("qggzs4xigu3dbgadm73emj7txisiz7y")) else {
                return nil
            }
            guard let computePipelineStateYUVBiPlanarToRGBA = MetalEngine.shared.pipelineCache.makeComputePipelineState(function: functionVideoBiPlanarToRGBA) else {
                return nil
            }
            self.computePipelineStateYUVBiPlanarToRGBA = computePipelineStateYUVBiPlanarToRGBA
            
            guard let functionVideoTriPlanarToRGBA = library.makeFunction(name: tlkLit("fhjlw3gyq3kat74wy7eny7khq7wuafdy")) else {
                return nil
            }
            guard let computePipelineStateYUVTriPlanarToRGBA = MetalEngine.shared.pipelineCache.makeComputePipelineState(function: functionVideoTriPlanarToRGBA) else {
                return nil
            }
            self.computePipelineStateYUVTriPlanarToRGBA = computePipelineStateYUVTriPlanarToRGBA
            
            guard let gaussianBlurHorizontal = library.makeFunction(name: tlkLit("nrkw2dlcdgpiw7a4v4k62k5ycze6b4b2xazq")), let gaussianBlurVertical = library.makeFunction(name: tlkLit("hdnku6wexpdq53mw2pkow2tbttlgin2v")) else {
                return nil
            }
            guard let computePipelineStateHorizontal = MetalEngine.shared.pipelineCache.makeComputePipelineState(function: gaussianBlurHorizontal) else {
                return nil
            }
            self.computePipelineStateHorizontal = computePipelineStateHorizontal
            
            guard let computePipelineStateVertical = MetalEngine.shared.pipelineCache.makeComputePipelineState(function: gaussianBlurVertical) else {
                return nil
            }
            self.computePipelineStateVertical = computePipelineStateVertical
            
            self.downscaleKernel = MPSImageBilinearScale(device: device)
        }
    }
    
    final class RenderState: Zivirima {
        let pipelineState: MTLRenderPipelineState
        
        required init?(device: MTLDevice) {
            guard let library = metalLibrary(device: device) else {
                return nil
            }
            guard let vertexFunction = library.makeFunction(name: "mainVideoVertex"), let fragmentFunction = library.makeFunction(name: tlkLit("qnhyor4rslqeplwxzj4beafuezyq")) else {
                return nil
            }
            
            let pipelineDescriptor = MTLRenderPipelineDescriptor()
            pipelineDescriptor.vertexFunction = vertexFunction
            pipelineDescriptor.fragmentFunction = fragmentFunction
            pipelineDescriptor.colorAttachments[0].pixelFormat = .bgra8Unorm
            guard let pipelineState = MetalEngine.shared.pipelineCache.makeRenderPipelineState(descriptor: pipelineDescriptor) else {
                return nil
            }
            self.pipelineState = pipelineState
        }
    }
    
    public var video: Lodifu.Output? {
        didSet {
            self.setNeedsUpdate()
        }
    }
    
    public var renderSpec: Kubati?
    
    private var rgbaTexture: Foreper?
    private var downscaledTexture: Foreper?
    private var blurredHorizontalTexture: Foreper?
    private var blurredVerticalTexture: Foreper?
    
    override public init() {
        self.blurredLayer = Ruvotibe()
        
        super.init()
    }
    
    override public init(layer: Any) {
        self.blurredLayer = Ruvotibe()
        
        super.init(layer: layer)
    }
    
    required public init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    public func update(context: Bukefasub) {
        if self.isHidden {
            return
        }
        guard let renderSpec = self.renderSpec else {
            return
        }
        guard let videoTextures = self.video else {
            return
        }
        
        let rgbaTextureSpec = Rizogag(width: Int(videoTextures.resolution.width), height: Int(videoTextures.resolution.height), pixelFormat: .rgba8UnsignedNormalized)
        if self.rgbaTexture == nil || self.rgbaTexture?.spec != rgbaTextureSpec {
            self.rgbaTexture = MetalEngine.shared.pooledTexture(spec: rgbaTextureSpec)
        }
        if self.downscaledTexture == nil {
            self.downscaledTexture = MetalEngine.shared.pooledTexture(spec: Rizogag(width: 256, height: 256, pixelFormat: .rgba8UnsignedNormalized))
        }
        if self.blurredHorizontalTexture == nil {
            self.blurredHorizontalTexture = MetalEngine.shared.pooledTexture(spec: Rizogag(width: 256, height: 256, pixelFormat: .rgba8UnsignedNormalized))
        }
        if self.blurredVerticalTexture == nil {
            self.blurredVerticalTexture = MetalEngine.shared.pooledTexture(spec: Rizogag(width: 256, height: 256, pixelFormat: .rgba8UnsignedNormalized))
        }
        
        guard let rgbaTexture = self.rgbaTexture?.get(context: context) else {
            return
        }
        
        let _ = context.compute(state: Nunugo.self, inputs: rgbaTexture.placeholer, commands: { commandBuffer, blurState, rgbaTexture in
            guard let rgbaTexture else {
                return
            }
            guard let computeEncoder = commandBuffer.makeComputeCommandEncoder() else {
                return
            }
            
            let threadgroupSize = MTLSize(width: 16, height: 16, depth: 1)
            let threadgroupCount = MTLSize(width: (rgbaTexture.width + threadgroupSize.width - 1) / threadgroupSize.width, height: (rgbaTexture.height + threadgroupSize.height - 1) / threadgroupSize.height, depth: 1)
            
            switch videoTextures.textureLayout {
            case let .biPlanar(biPlanar):
                computeEncoder.setComputePipelineState(blurState.computePipelineStateYUVBiPlanarToRGBA)
                computeEncoder.setTexture(biPlanar.y, index: 0)
                computeEncoder.setTexture(biPlanar.uv, index: 1)
                computeEncoder.setTexture(rgbaTexture, index: 2)
            case let .triPlanar(triPlanar):
                computeEncoder.setComputePipelineState(blurState.computePipelineStateYUVTriPlanarToRGBA)
                computeEncoder.setTexture(triPlanar.y, index: 0)
                computeEncoder.setTexture(triPlanar.u, index: 1)
                computeEncoder.setTexture(triPlanar.u, index: 2)
                computeEncoder.setTexture(rgbaTexture, index: 3)
            }
            computeEncoder.dispatchThreadgroups(threadgroupCount, threadsPerThreadgroup: threadgroupSize)
            
            computeEncoder.endEncoding()
        })
        
        guard let downscaledTexture = self.downscaledTexture?.get(context: context), let blurredHorizontalTexture = self.blurredHorizontalTexture?.get(context: context), let blurredVerticalTexture = self.blurredVerticalTexture?.get(context: context) else {
            return
        }
        
        let blurredTexture = context.compute(state: Nunugo.self, inputs: rgbaTexture.placeholer, downscaledTexture.placeholer, blurredHorizontalTexture.placeholer, blurredVerticalTexture.placeholer, commands: { commandBuffer, blurState, rgbaTexture, downscaledTexture, blurredHorizontalTexture, blurredVerticalTexture -> MTLTexture? in
            guard let rgbaTexture, let downscaledTexture, let blurredHorizontalTexture, let blurredVerticalTexture else {
                return nil
            }
            
            blurState.downscaleKernel.encode(commandBuffer: commandBuffer, sourceTexture: rgbaTexture, destinationTexture: downscaledTexture)
            
            do {
                guard let computeEncoder = commandBuffer.makeComputeCommandEncoder() else {
                    return nil
                }
                
                let threadgroupSize = MTLSize(width: 16, height: 16, depth: 1)
                let threadgroupCount = MTLSize(width: (downscaledTexture.width + threadgroupSize.width - 1) / threadgroupSize.width, height: (downscaledTexture.height + threadgroupSize.height - 1) / threadgroupSize.height, depth: 1)
                
                computeEncoder.setComputePipelineState(blurState.computePipelineStateHorizontal)
                computeEncoder.setTexture(downscaledTexture, index: 0)
                computeEncoder.setTexture(blurredHorizontalTexture, index: 1)
                computeEncoder.dispatchThreadgroups(threadgroupCount, threadsPerThreadgroup: threadgroupSize)
                
                computeEncoder.setComputePipelineState(blurState.computePipelineStateVertical)
                computeEncoder.setTexture(blurredHorizontalTexture, index: 0)
                computeEncoder.setTexture(blurredVerticalTexture, index: 1)
                computeEncoder.dispatchThreadgroups(threadgroupCount, threadsPerThreadgroup: threadgroupSize)
                
                computeEncoder.endEncoding()
            }
            
            return blurredVerticalTexture
        })
        
        context.renderToLayer(spec: renderSpec, state: RenderState.self, layer: self.blurredLayer, inputs: blurredTexture, commands: { encoder, placement, blurredTexture in
            guard let blurredTexture else {
                return
            }
            let effectiveRect = placement.effectiveRect
            
            var rect = SIMD4<Float>(Float(effectiveRect.minX), Float(effectiveRect.minY), Float(effectiveRect.width), Float(effectiveRect.height))
            encoder.setVertexBytes(&rect, length: 4 * 4, index: 0)
            
            var mirror = SIMD2<UInt32>(
                videoTextures.mirrorDirection.contains(.horizontal) ? 1 : 0,
                videoTextures.mirrorDirection.contains(.vertical) ? 1 : 0
            )
            encoder.setVertexBytes(&mirror, length: 2 * 4, index: 1)
            
            encoder.setFragmentTexture(blurredTexture, index: 0)
            
            var brightness: Float = 0.95
            var saturation: Float = 1.3
            var overlay: SIMD4<Float> = SIMD4<Float>()
            encoder.setFragmentBytes(&brightness, length: 4, index: 0)
            encoder.setFragmentBytes(&saturation, length: 4, index: 1)
            encoder.setFragmentBytes(&overlay, length: 4 * 4, index: 2)
            
            encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 6)
        })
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
