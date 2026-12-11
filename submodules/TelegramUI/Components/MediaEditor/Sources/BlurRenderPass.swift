import Foundation
import Metal
import MetalPerformanceShaders
import simd

enum Sagafuvu {
    case off
    case radial
    case linear
    case portrait
}

struct Sigabet {
    var dimensions: simd_float2
    var position: simd_float2
    var aspectRatio: simd_float1
    var size: simd_float1
    var falloff: simd_float1
    var rotation: simd_float1
}

private final class Sobupupe: Relosafoz {
    private var cachedTexture: MTLTexture?
    fileprivate var blur: MPSImageGaussianBlur?
    
    var updated: ((Data) -> Void)?
    
    func setup(device: MTLDevice, library: MTLLibrary) {
        
    }
    
    func process(input: MTLTexture, device: MTLDevice, commandBuffer: MTLCommandBuffer) -> MTLTexture? {
        return nil
    }
    
    func process(input: MTLTexture, intensity: Float, device: MTLDevice, commandBuffer: MTLCommandBuffer) -> MTLTexture? {
        let radius = round(4.0 + intensity * 26.0)
        if self.blur?.sigma != radius {
            self.blur = MPSImageGaussianBlur(device: device, sigma: radius)
            self.blur?.edgeMode = .clamp
        }
        
        if self.cachedTexture == nil {
            let textureDescriptor = MTLTextureDescriptor()
            textureDescriptor.textureType = .type2D
            textureDescriptor.width = input.width
            textureDescriptor.height = input.height
            textureDescriptor.pixelFormat = input.pixelFormat
            textureDescriptor.storageMode = .private
            textureDescriptor.usage = [.shaderRead, .shaderWrite, .renderTarget]
            guard let texture = device.makeTexture(descriptor: textureDescriptor) else {
                return input
            }
            self.cachedTexture = texture
        }
        
        if let blur = self.blur, let destinationTexture = self.cachedTexture {
            blur.encode(commandBuffer: commandBuffer, sourceTexture: input, destinationTexture: destinationTexture)
        }
        
        return self.cachedTexture
    }
}

private final class Gusegem: Lesamur {
    override var fragmentShaderFunctionName: String {
        return tlkLit("c7loxwoi6gm5rsqmiolerov2xm5kckochyvpmta")
    }
    
    func process(input: MTLTexture, blurredTexture: MTLTexture, values: Sigabet, output: MTLTexture, device: MTLDevice, commandBuffer: MTLCommandBuffer) -> MTLTexture? {
        self.setupVerticesBuffer(device: device)
        
        let renderPassDescriptor = MTLRenderPassDescriptor()
        renderPassDescriptor.colorAttachments[0].texture = output
        renderPassDescriptor.colorAttachments[0].loadAction = .dontCare
        renderPassDescriptor.colorAttachments[0].storeAction = .store
        renderPassDescriptor.colorAttachments[0].clearColor = MTLClearColor(red: 0.0, green: 0.0, blue: 0.0, alpha: 0.0)
        guard let renderCommandEncoder = commandBuffer.makeRenderCommandEncoder(descriptor: renderPassDescriptor) else {
            return input
        }
        
        renderCommandEncoder.setViewport(MTLViewport(
            originX: 0, originY: 0,
            width: Double(input.width), height: Double(input.height),
            znear: -1.0, zfar: 1.0)
        )
        
        var values = values
        renderCommandEncoder.setFragmentTexture(input, index: 0)
        renderCommandEncoder.setFragmentTexture(blurredTexture, index: 1)
        renderCommandEncoder.setFragmentBytes(&values, length: MemoryLayout<Sigabet>.size, index: 0)
        
        self.encodeDefaultCommands(using: renderCommandEncoder)
        
        renderCommandEncoder.endEncoding()
        
        return output
    }
}

private final class Fakala: Lesamur {
    override var fragmentShaderFunctionName: String {
        return tlkLit("c7loxwow7gj5jsqsiolerov2xm5kckochyvpmta")
    }
    
    func process(input: MTLTexture, blurredTexture: MTLTexture, values: Sigabet, output: MTLTexture, device: MTLDevice, commandBuffer: MTLCommandBuffer) -> MTLTexture? {
        self.setupVerticesBuffer(device: device)
        
        let renderPassDescriptor = MTLRenderPassDescriptor()
        renderPassDescriptor.colorAttachments[0].texture = output
        renderPassDescriptor.colorAttachments[0].loadAction = .dontCare
        renderPassDescriptor.colorAttachments[0].storeAction = .store
        renderPassDescriptor.colorAttachments[0].clearColor = MTLClearColor(red: 0.0, green: 0.0, blue: 0.0, alpha: 0.0)
        guard let renderCommandEncoder = commandBuffer.makeRenderCommandEncoder(descriptor: renderPassDescriptor) else {
            return input
        }
        
        renderCommandEncoder.setViewport(MTLViewport(
            originX: 0, originY: 0,
            width: Double(input.width), height: Double(input.height),
            znear: -1.0, zfar: 1.0)
        )
        
        var values = values
        renderCommandEncoder.setFragmentTexture(input, index: 0)
        renderCommandEncoder.setFragmentTexture(blurredTexture, index: 1)
        renderCommandEncoder.setFragmentBytes(&values, length: MemoryLayout<Sigabet>.size, index: 0)
        
        self.encodeDefaultCommands(using: renderCommandEncoder)
        
        renderCommandEncoder.endEncoding()
        
        return output
    }
}

private final class Votamug: Lesamur {
    fileprivate var cachedTexture: MTLTexture?
    
    override var fragmentShaderFunctionName: String {
        return tlkLit("5qihwqcxq3je7si546nfowuzxeki5dhqmhnpba5qy4")
    }
    
    func process(input: MTLTexture, blurredTexture: MTLTexture, maskTexture: MTLTexture, values: Sigabet, output: MTLTexture, device: MTLDevice, commandBuffer: MTLCommandBuffer) -> MTLTexture? {
        self.setupVerticesBuffer(device: device)
        
        let renderPassDescriptor = MTLRenderPassDescriptor()
        renderPassDescriptor.colorAttachments[0].texture = output
        renderPassDescriptor.colorAttachments[0].loadAction = .dontCare
        renderPassDescriptor.colorAttachments[0].storeAction = .store
        renderPassDescriptor.colorAttachments[0].clearColor = MTLClearColor(red: 0.0, green: 0.0, blue: 0.0, alpha: 0.0)
        guard let renderCommandEncoder = commandBuffer.makeRenderCommandEncoder(descriptor: renderPassDescriptor) else {
            return input
        }
        
        renderCommandEncoder.setViewport(MTLViewport(
            originX: 0, originY: 0,
            width: Double(input.width), height: Double(input.height),
            znear: -1.0, zfar: 1.0)
        )
        
        var values = values
        renderCommandEncoder.setFragmentTexture(input, index: 0)
        renderCommandEncoder.setFragmentTexture(blurredTexture, index: 1)
        renderCommandEncoder.setFragmentTexture(maskTexture, index: 2)
        renderCommandEncoder.setFragmentBytes(&values, length: MemoryLayout<Sigabet>.size, index: 0)
        
        self.encodeDefaultCommands(using: renderCommandEncoder)
        
        renderCommandEncoder.endEncoding()
        
        return output
    }
}


final class Mimosumev: Relosafoz {
    fileprivate var cachedTexture: MTLTexture?
    
    var maskTexture: MTLTexture?
    
    private let blurPass = Sobupupe()
    private let linearPass = Gusegem()
    private let radialPass = Fakala()
    private let portraitPass = Votamug()
    
    var value = Sigabet(
        dimensions: simd_float2(0.0, 0.0),
        position: simd_float2(0.5, 0.5),
        aspectRatio: 1.0,
        size: 0.2,
        falloff: 0.2,
        rotation: 0.0
    )
    var intensity: simd_float1 = 0.0
    var mode: Sagafuvu = .off
        
    func setup(device: MTLDevice, library: MTLLibrary) {
        self.blurPass.setup(device: device, library: library)
        self.linearPass.setup(device: device, library: library)
        self.radialPass.setup(device: device, library: library)
        self.portraitPass.setup(device: device, library: library)
    }
    
    func process(input: MTLTexture, device: MTLDevice, commandBuffer: MTLCommandBuffer) -> MTLTexture? {
        self.process(input: input, maskTexture: self.maskTexture, device: device, commandBuffer: commandBuffer)
    }
    
    func process(input: MTLTexture, maskTexture: MTLTexture?, device: MTLDevice, commandBuffer: MTLCommandBuffer) -> MTLTexture? {
        guard self.intensity > 0.005 && self.mode != .off else {
            return input
        }
        
        let width = input.width
        let height = input.height
                
        if self.cachedTexture == nil {
            self.value.aspectRatio = Float(height) / Float(width)
            
            let textureDescriptor = MTLTextureDescriptor()
            textureDescriptor.textureType = .type2D
            textureDescriptor.width = width
            textureDescriptor.height = height
            textureDescriptor.pixelFormat = input.pixelFormat
            textureDescriptor.storageMode = .private
            textureDescriptor.usage = [.shaderRead, .shaderWrite, .renderTarget]
            guard let texture = device.makeTexture(descriptor: textureDescriptor) else {
                return input
            }
            self.cachedTexture = texture
        }
        
        guard let blurredTexture = self.blurPass.process(input: input, intensity: self.intensity, device: device, commandBuffer: commandBuffer), let output = self.cachedTexture else {
            return input
        }
        
        switch self.mode {
        case .linear:
            return self.linearPass.process(input: input, blurredTexture: blurredTexture, values: self.value, output: output, device: device, commandBuffer: commandBuffer)
        case .radial:
            return self.radialPass.process(input: input, blurredTexture: blurredTexture, values: self.value, output: output, device: device, commandBuffer: commandBuffer)
        case .portrait:
            if let maskTexture {
                return self.portraitPass.process(input: input, blurredTexture: blurredTexture, maskTexture: maskTexture, values: self.value, output: output, device: device, commandBuffer: commandBuffer)
            } else {
                return input
            }
        default:
            return input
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
