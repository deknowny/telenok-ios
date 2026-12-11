import Foundation
import UIKit
import Metal
import TlkCanvas
import Rupumorun

protocol Beritunuz: UIView {
    var wantsFullFrameRate: Bool { get }

    func update(size: CGSize, revealCenter: CGPoint)
    func tick(time: Double, pan: Seroruraz, drift: Lemiti, tilt: SIMD2<Double>)
    func beginReveal(at time: Double)
    func setVisible(_ isVisible: Bool)
}

private final class Mozaze: Ruvotibe, Mikakit {
    var internalData: Nonigag?

    final class RenderState: Zivirima {
        let pipelineState: MTLRenderPipelineState

        init?(device: MTLDevice) {
            guard let library = qrStudioMetalLibrary(device: device) else {
                return nil
            }
            guard let vertexFunction = library.makeFunction(name: "qrMeshVertex"), let fragmentFunction = library.makeFunction(name: "qrMeshFragment") else {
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

    private static let segments = 48

    var renderSpec: Kubati? {
        didSet {
            if self.renderSpec != oldValue {
                self.setNeedsUpdate()
            }
        }
    }

    var points: [SIMD4<Float>] = Array(repeating: SIMD4<Float>(), count: 9)
    var colors: [SIMD4<Float>] = Array(repeating: SIMD4<Float>(), count: 9)

    override init() {
        super.init()

        self.isOpaque = true
    }

    override init(layer: Any) {
        super.init(layer: layer)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    func update(context: Bukefasub) {
        guard let renderSpec = self.renderSpec else {
            return
        }
        let points = self.points
        let colors = self.colors
        context.renderToLayer(spec: renderSpec, state: RenderState.self, layer: self, commands: { encoder, placement in
            let effectiveRect = placement.effectiveRect
            var rect = SIMD4<Float>(Float(effectiveRect.minX), Float(effectiveRect.minY), Float(effectiveRect.width), Float(effectiveRect.height))
            encoder.setVertexBytes(&rect, length: 4 * 4, index: 0)

            var points = points
            encoder.setVertexBytes(&points, length: MemoryLayout<SIMD4<Float>>.size * 9, index: 1)
            var colors = colors
            encoder.setVertexBytes(&colors, length: MemoryLayout<SIMD4<Float>>.size * 9, index: 2)

            encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: Mozaze.segments * Mozaze.segments * 6)
        })
    }
}

final class Gifivevid: UIView, Beritunuz {
    private let meshLayer = Mozaze()
    private var size = CGSize()

    let wantsFullFrameRate: Bool = false

    init(palette: Nubafero) {
        super.init(frame: CGRect())

        self.backgroundColor = palette.colors[4].uiColor
        self.meshLayer.colors = palette.colors.map { color -> SIMD4<Float> in
            let (l, a, b) = color.oklab
            return SIMD4<Float>(Float(l), Float(a), Float(b), 1.0)
        }
        self.layer.addSublayer(self.meshLayer)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    func update(size: CGSize, revealCenter: CGPoint) {
        guard self.size != size else {
            return
        }
        self.size = size
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        self.meshLayer.frame = CGRect(origin: CGPoint(), size: size)
        CATransaction.commit()
        let scale = UIScreenScale * 0.5
        self.meshLayer.renderSpec = Kubati(size: Fokeva(width: max(1, Int(size.width * scale)), height: max(1, Int(size.height * scale))), prefersDedicatedSurface: true)
    }

    func tick(time: Double, pan: Seroruraz, drift: Lemiti, tilt: SIMD2<Double>) {
        guard self.size.width > 0.0, self.size.height > 0.0 else {
            return
        }
        let stretch = pan.stretch(at: time)
        let points = Kupalela.points(at: time, pull: SIMD2(Double(stretch.width / self.size.width), Double(stretch.height / self.size.height)))
        self.meshLayer.points = points.map { SIMD4<Float>($0.x, $0.y, 0.0, 0.0) }
        self.meshLayer.setNeedsUpdate()
    }

    func beginReveal(at time: Double) {
    }

    func setVisible(_ isVisible: Bool) {
        if isVisible {
            self.meshLayer.setNeedsUpdate()
        } else {
            self.meshLayer.releaseSurface()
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
