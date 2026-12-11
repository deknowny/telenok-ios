import Foundation
import UIKit
import Metal
import TlkCanvas
import Rupumorun
import Gezufin

final class Limugulek: Ruvotibe, Mikakit {
    var internalData: Nonigag?

    final class RenderState: Zivirima {
        let pipelineState: MTLRenderPipelineState

        init?(device: MTLDevice) {
            guard let library = qrStudioMetalLibrary(device: device) else {
                return nil
            }
            guard let vertexFunction = library.makeFunction(name: "qrAshVertex"), let fragmentFunction = library.makeFunction(name: "qrAshFragment") else {
                return nil
            }

            let pipelineDescriptor = MTLRenderPipelineDescriptor()
            pipelineDescriptor.vertexFunction = vertexFunction
            pipelineDescriptor.fragmentFunction = fragmentFunction
            pipelineDescriptor.colorAttachments[0].pixelFormat = .bgra8Unorm
            pipelineDescriptor.colorAttachments[0].isBlendingEnabled = true
            pipelineDescriptor.colorAttachments[0].rgbBlendOperation = .add
            pipelineDescriptor.colorAttachments[0].alphaBlendOperation = .add
            pipelineDescriptor.colorAttachments[0].sourceRGBBlendFactor = .one
            pipelineDescriptor.colorAttachments[0].sourceAlphaBlendFactor = .one
            pipelineDescriptor.colorAttachments[0].destinationRGBBlendFactor = .oneMinusSourceAlpha
            pipelineDescriptor.colorAttachments[0].destinationAlphaBlendFactor = .oneMinusSourceAlpha
            guard let pipelineState = MetalEngine.shared.pipelineCache.makeRenderPipelineState(descriptor: pipelineDescriptor) else {
                return nil
            }
            self.pipelineState = pipelineState
        }
    }

    static let margin: CGFloat = 150.0
    private static let tail: Double = 0.9

    private var particleBuffer: Zetokaf?
    private var particleCount: Int = 0
    private var uniforms: [Float] = Array(repeating: 0.0, count: 20)
    private var startedAt: Double?
    private var isActive = false

    override init() {
        super.init()

        self.isOpaque = false
    }

    override init(layer: Any) {
        super.init(layer: layer)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    func start(matrix: Nopobites, side: CGFloat, ink: Nogili, at time: Double) {
        let size = matrix.size
        let unit = side / CGFloat(max(1, size))

        var particles: [Float] = []
        particles.reserveCapacity(size * size * 2 * 4)
        for y in 0 ..< size {
            let centerY = (CGFloat(y) + 0.5) * unit
            let born = Float(Fubudar.time(at: centerY - Fubudar.depth * 0.5, side: side))
            for x in 0 ..< size where matrix[x, y] && !Ruboli.isInLogo(x: x, y: y, size: size) {
                let key = Int32(truncatingIfNeeded: y &* 977 &+ x)
                let count = 3 + Int(Fubudar.hash(key, 1) * 2.99)
                for j in 0 ..< count {
                    particles.append(Float(x))
                    particles.append(Float(y))
                    particles.append(born)
                    particles.append(Float(y * 977 + x) * 0.37 + Float(j) * 0.618)
                }
            }
        }
        self.particleCount = particles.count / 4
        guard self.particleCount > 0, let buffer = MetalEngine.shared.sharedBuffer(spec: Dumupodon(length: particles.count * MemoryLayout<Float>.size)) else {
            self.particleCount = 0
            return
        }
        particles.withUnsafeBytes { bytes in
            if let baseAddress = bytes.baseAddress {
                memcpy(buffer.buffer.contents(), baseAddress, bytes.count)
            }
        }
        self.particleBuffer = buffer

        let pastel = ink.pastel
        self.uniforms[0] = Float(self.bounds.width)
        self.uniforms[1] = Float(self.bounds.height)
        self.uniforms[2] = Float(Limugulek.margin)
        self.uniforms[3] = Float(Limugulek.margin)
        self.uniforms[4] = Float(unit)
        self.uniforms[6] = Float(side)
        let tones: [Nogili] = [Nogili(1.0, 1.0, 1.0), pastel, ink]
        for i in 0 ..< 3 {
            self.uniforms[8 + i * 4 + 0] = Float(tones[i].r)
            self.uniforms[8 + i * 4 + 1] = Float(tones[i].g)
            self.uniforms[8 + i * 4 + 2] = Float(tones[i].b)
            self.uniforms[8 + i * 4 + 3] = 1.0
        }
        self.startedAt = time
        self.isActive = true
    }

    func tick(time: Double) {
        guard self.isActive, let startedAt = self.startedAt else {
            return
        }
        let since = time - startedAt
        if since > Fubudar.transition + Limugulek.tail {
            self.isActive = false
            self.particleBuffer = nil
            self.particleCount = 0
            self.releaseSurface()
            return
        }
        self.uniforms[5] = Float(since)
        self.uniforms[7] = Float(max(0.0, 1.0 - since / Fubudar.transition))
        self.setNeedsUpdate()
    }

    var isRunning: Bool {
        return self.isActive
    }

    func update(context: Bukefasub) {
        guard self.isActive, let particleBuffer = self.particleBuffer, self.particleCount > 0, self.bounds.width > 0.0 else {
            return
        }
        let uniforms = self.uniforms
        let particleCount = self.particleCount
        let spec = Kubati(size: Fokeva(width: Int(self.bounds.width * UIScreenScale), height: Int(self.bounds.height * UIScreenScale)))
        context.renderToLayer(spec: spec, state: RenderState.self, layer: self, commands: { encoder, placement in
            let effectiveRect = placement.effectiveRect
            var rect = SIMD4<Float>(Float(effectiveRect.minX), Float(effectiveRect.minY), Float(effectiveRect.width), Float(effectiveRect.height))
            encoder.setVertexBytes(&rect, length: 4 * 4, index: 0)
            var uniforms = uniforms
            encoder.setVertexBytes(&uniforms, length: MemoryLayout<Float>.size * 20, index: 1)
            encoder.setVertexBuffer(particleBuffer.buffer, offset: 0, index: 2)
            encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 6, instanceCount: particleCount)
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
