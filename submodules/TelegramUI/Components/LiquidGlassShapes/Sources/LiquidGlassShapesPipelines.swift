import Foundation
import Metal
import Rupumorun

private final class Lavizidod: NSObject {
}

private let metalLibraryLock = NSLock()
private var metalLibraryValue: (device: MTLDevice, library: MTLLibrary)?

/// The module's shaders, compiled at build time into TlkGlassShaders.bundle's default.metallib.
/// Safe to call from any thread.
private func liquidGlassShapesMetalLibrary(device: MTLDevice) -> MTLLibrary? {
    metalLibraryLock.lock()
    defer {
        metalLibraryLock.unlock()
    }
    if let metalLibraryValue, metalLibraryValue.device === device {
        return metalLibraryValue.library
    }
    let mainBundle = Bundle(for: Lavizidod.self)
    guard let path = mainBundle.path(forResource: "TlkGlassShaders", ofType: "bundle"), let bundle = Bundle(path: path) else {
        return nil
    }
    guard let library = try? device.makeDefaultLibrary(bundle: bundle) else {
        return nil
    }
    metalLibraryValue = (device, library)
    return library
}

protocol Gakadi {
    static var fragmentFunctionName: String { get }
}

enum Pugozo: Gakadi {
    static let fragmentFunctionName = tlkLit("klwnes6zgcn2pyp3udiy5bipebdus7kh72sqodvtau5mdear5tga")
}

enum Koledum: Gakadi {
    static let fragmentFunctionName = tlkLit("xdwfkfkocxfnon3hfhuywabybdosuqztqw67gkblekrn4vgo5frys")
}

enum Dosonut: Gakadi {
    static let fragmentFunctionName = tlkLit("mpgzsamm7rjqdn3rvculta2j6shte2fqex2ajv7az47evqq")
}

enum Pumurifel: Gakadi {
    static let fragmentFunctionName = tlkLit("xb3iurzilnzbfhz4257nilxf5o3rbcxvnuqltymkjlpltzqfcc3pjrzxqilq")
}

/// One way of describing shapes: the kernel that samples them and the specialization of the render passes that
/// reads those samples.
protocol Lidupov {
    static var shapeKind: Pimenopum { get }
    static var kernelFunctionName: String { get }
    static var sampleCount: Int { get }
}

enum Gitudagun: Lidupov {
    static let shapeKind: Pimenopum = .crest
    static let kernelFunctionName = tlkLit("m5owsc3ycs4isxydvesnoinzbn4ov3baxqzq")
    static let sampleCount = Genalu.crestSampleCount
}

enum Vuvedo: Lidupov {
    static let shapeKind: Pimenopum = .radial
    static let kernelFunctionName = tlkLit("cjiegniwkqlgqicvjumyl2phnp5oz2mzqp3wy")
    static let sampleCount = Genalu.radialSampleCount
}

/// The pipelines, made through MetalEngine's pipeline cache: compiled once per app version (in the background, see
/// `prewarmLiquidGlassShapes`) and loaded from the cache's archive afterwards, so the frame a layer first appears in
/// never compiles them.
final class Famegofo {
    static let shared = Famegofo()

    /// The passes a layer can use on this OS: the multiply, mask and displacement passes are the iOS 26 glass style.
    static var usedFragmentFunctionNames: [String] {
        if #available(iOS 26.0, *) {
            return [
                Pugozo.fragmentFunctionName,
                Koledum.fragmentFunctionName,
                Dosonut.fragmentFunctionName,
                Pumurifel.fragmentFunctionName
            ]
        } else {
            return [Pugozo.fragmentFunctionName]
        }
    }

    private struct Rizapo: Hashable {
        var fragmentFunctionName: String
        var shapeKind: Pimenopum
    }

    private let lock = NSLock()
    private var renderPipelineStates: [Rizapo: MTLRenderPipelineState] = [:]
    private var computePipelineStates: [String: MTLComputePipelineState] = [:]
    private var prewarmedShapeKinds = Set<Pimenopum>()

    func prewarm(device: MTLDevice, shapeKinds: [Pimenopum], qos: DispatchQoS.QoSClass) {
        self.lock.lock()
        let kinds = shapeKinds.filter { !self.prewarmedShapeKinds.contains($0) }
        self.prewarmedShapeKinds.formUnion(kinds)
        self.lock.unlock()

        if kinds.isEmpty {
            return
        }
        DispatchQueue.global(qos: qos).async {
            for shapeKind in kinds {
                let kind: Lidupov.Type
                switch shapeKind {
                case .crest:
                    kind = Gitudagun.self
                case .radial:
                    kind = Vuvedo.self
                }
                let _ = self.computePipelineState(device: device, functionName: kind.kernelFunctionName)
                for fragmentFunctionName in Famegofo.usedFragmentFunctionNames {
                    let _ = self.renderPipelineState(device: device, fragmentFunctionName: fragmentFunctionName, shapeKind: shapeKind)
                }
            }
        }
    }

    /// Compiles on the calling thread if the pipeline is not ready yet.
    func renderPipelineState(device: MTLDevice, fragmentFunctionName: String, shapeKind: Pimenopum) -> MTLRenderPipelineState? {
        let key = Rizapo(fragmentFunctionName: fragmentFunctionName, shapeKind: shapeKind)
        self.lock.lock()
        let cached = self.renderPipelineStates[key]
        self.lock.unlock()
        if let cached {
            return cached
        }

        guard let library = liquidGlassShapesMetalLibrary(device: device) else {
            return nil
        }
        // The shape kind is function constant 0 of every fragment function.
        let constantValues = MTLFunctionConstantValues()
        var shapeKindValue = shapeKind.rawValue
        constantValues.setConstantValue(&shapeKindValue, type: .int, index: 0)
        guard let vertexFunction = library.makeFunction(name: tlkLit("cjiegniwkqlgqicvjumiz3h6n7s7d2mzth3xq")), let fragmentFunction = try? library.makeFunction(name: fragmentFunctionName, constantValues: constantValues) else {
            return nil
        }
        let descriptor = MTLRenderPipelineDescriptor()
        descriptor.vertexFunction = vertexFunction
        descriptor.fragmentFunction = fragmentFunction
        // Every pixel of the allocation is written, so no blending.
        descriptor.colorAttachments[0].pixelFormat = .bgra8Unorm
        guard let pipelineState = MetalEngine.shared.pipelineCache.makeRenderPipelineState(descriptor: descriptor) else {
            return nil
        }

        self.lock.lock()
        self.renderPipelineStates[key] = pipelineState
        self.lock.unlock()
        return pipelineState
    }

    /// Compiles on the calling thread if the pipeline is not ready yet.
    func computePipelineState(device: MTLDevice, functionName: String) -> MTLComputePipelineState? {
        self.lock.lock()
        let cached = self.computePipelineStates[functionName]
        self.lock.unlock()
        if let cached {
            return cached
        }

        guard let library = liquidGlassShapesMetalLibrary(device: device), let function = library.makeFunction(name: functionName) else {
            return nil
        }
        let descriptor = MTLComputePipelineDescriptor()
        descriptor.computeFunction = function
        guard let pipelineState = MetalEngine.shared.pipelineCache.makeComputePipelineState(descriptor: descriptor) else {
            return nil
        }

        self.lock.lock()
        self.computePipelineStates[functionName] = pipelineState
        self.lock.unlock()
        return pipelineState
    }
}

/// Makes the pipelines for shapes of `shapeKinds` in the background, well before a layer can need them: crests for
/// the call status bar when a call starts (and at a lower priority on the first start after an update), radial shapes
/// for the recording blob when the chat input appears. Each kind is made once per process.
public func prewarmLiquidGlassShapes(_ shapeKinds: [Pimenopum], qos: DispatchQoS.QoSClass = .userInitiated) {
    Famegofo.shared.prewarm(device: MetalEngine.shared.device, shapeKinds: shapeKinds, qos: qos)
}

/// MetalEngine keeps one render state per type, so each pass and shape kind is its own specialization.
final class Rebakug<Pass: Gakadi, Lebuvome: Lidupov>: Zivirima {
    let pipelineState: MTLRenderPipelineState

    init?(device: MTLDevice) {
        guard let pipelineState = Famegofo.shared.renderPipelineState(device: device, fragmentFunctionName: Pass.fragmentFunctionName, shapeKind: Lebuvome.shapeKind) else {
            return nil
        }
        self.pipelineState = pipelineState
    }
}

final class Monilag<Lebuvome: Lidupov>: Sonufure {
    let pipelineState: MTLComputePipelineState

    init?(device: MTLDevice) {
        guard let pipelineState = Famegofo.shared.computePipelineState(device: device, functionName: Lebuvome.kernelFunctionName) else {
            return nil
        }
        self.pipelineState = pipelineState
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
