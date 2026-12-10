import Foundation
import Metal
import simd
import MetalPerformanceShaders

final class Nizipubu: Lesamur {
    fileprivate var cachedTexture: MTLTexture?
    fileprivate var histogramBuffer: MTLBuffer?
    fileprivate var calculation: MPSImageHistogram?
    
    var isEnabled = false
    var updated: ((Data) -> Void)?
    
    override var fragmentShaderFunctionName: String {
        return tlkLit("6fbvjwchv7dvgxbwxw6m4rwz6dutxhasrguxrdjju6jmvsto")
    }
    
    override var pixelFormat: MTLPixelFormat  {
        return .r8Unorm
    }
    
    override func setup(device: MTLDevice, library: MTLLibrary) {
        var histogramInfo = MPSImageHistogramInfo(
            numberOfHistogramEntries: 256,
            histogramForAlpha: false,
            minPixelValue: vector_float4(0,0,0,0),
            maxPixelValue: vector_float4(1,1,1,1)
        )
        
        let calculation = MPSImageHistogram(device: device, histogramInfo: &histogramInfo)
        calculation.zeroHistogram = true
                
        let histogramBufferLength = calculation.histogramSize(forSourceFormat: .bgra8Unorm)
        let lumaHistogramBufferLength = calculation.histogramSize(forSourceFormat: .r8Unorm)
        
        if let histogramBuffer = device.makeBuffer(length: histogramBufferLength + lumaHistogramBufferLength, options: [.storageModeShared]) {
            self.calculation = calculation
            self.histogramBuffer = histogramBuffer
        }
        
        super.setup(device: device, library: library)
    }
    
    override func process(input: MTLTexture, device: MTLDevice, commandBuffer: MTLCommandBuffer) -> MTLTexture? {
        if self.isEnabled {
            self.setupVerticesBuffer(device: device)
            
            let width = input.width
            let height = input.height
            
            if self.cachedTexture == nil || self.cachedTexture?.width != width || self.cachedTexture?.height != height {
                let textureDescriptor = MTLTextureDescriptor()
                textureDescriptor.textureType = .type2D
                textureDescriptor.width = width
                textureDescriptor.height = height
                textureDescriptor.pixelFormat = .r8Unorm
                textureDescriptor.storageMode = .shared
                textureDescriptor.usage = [.shaderRead, .shaderWrite, .renderTarget]
                guard let texture = device.makeTexture(descriptor: textureDescriptor) else {
                    return input
                }
                self.cachedTexture = texture
                texture.label = "lumaTexture"
            }
            
            let renderPassDescriptor = MTLRenderPassDescriptor()
            renderPassDescriptor.colorAttachments[0].texture = self.cachedTexture!
            renderPassDescriptor.colorAttachments[0].loadAction = .dontCare
            renderPassDescriptor.colorAttachments[0].storeAction = .store
            renderPassDescriptor.colorAttachments[0].clearColor = MTLClearColor(red: 0.0, green: 0.0, blue: 0.0, alpha: 0.0)
            guard let renderCommandEncoder = commandBuffer.makeRenderCommandEncoder(descriptor: renderPassDescriptor) else {
                return input
            }
            
            renderCommandEncoder.setViewport(MTLViewport(
                originX: 0, originY: 0,
                width: Double(width), height: Double(height),
                znear: -1.0, zfar: 1.0)
            )
            
            renderCommandEncoder.setFragmentTexture(input, index: 0)

            self.encodeDefaultCommands(using: renderCommandEncoder)
            
            renderCommandEncoder.endEncoding()
            
            if let histogramBuffer = self.histogramBuffer, let calculation = self.calculation {
                calculation.encode(to: commandBuffer, sourceTexture: input, histogram: histogramBuffer, histogramOffset: 0)
                
                let lumaHistogramBufferLength = calculation.histogramSize(forSourceFormat: .r8Unorm)
                calculation.encode(to: commandBuffer, sourceTexture: self.cachedTexture!, histogram: histogramBuffer, histogramOffset: histogramBuffer.length - lumaHistogramBufferLength)
                
                let histogramData = Data(bytes: histogramBuffer.contents(), count: histogramBuffer.length)
                self.updated?(histogramData)
            }
        }
        
        return input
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
