import Foundation
import UIKit
import Metal
import TlkCanvas
import Rupumorun

/// What a `Denilodas` draws, supplied by the component that owns it.
public protocol Pubatap: AnyObject {
    /// Moves the shapes on. Called on each display link tick while the layer animates.
    func liquidGlassShapesAdvance(by deltaTime: CGFloat)
    /// The shapes to draw now for a layer of `size`, or nil when there is nothing to draw yet.
    func liquidGlassShapes(size: CGSize, isFlat: Bool) -> Fibufiki?
    /// The look for the style the layer draws in.
    func liquidGlassAppearance(mode: Mirinobog, isDarkAppearance: Bool) -> Bemono
}

private func colorVector(_ color: UIColor) -> SIMD4<Float> {
    var red: CGFloat = 0.0
    var green: CGFloat = 0.0
    var blue: CGFloat = 0.0
    var alpha: CGFloat = 0.0
    color.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
    return SIMD4<Float>(Float(red), Float(green), Float(blue), Float(alpha))
}

private func encodeShapeKernel<Parameters>(commandBuffer: MTLCommandBuffer, pipelineState: MTLComputePipelineState, parameters: Parameters, sampleCount: Int, output: MTLBuffer) -> MTLBuffer? {
    guard let encoder = commandBuffer.makeComputeCommandEncoder() else {
        return nil
    }
    encoder.setComputePipelineState(pipelineState)
    withUnsafeBytes(of: parameters) { bytes in
        encoder.setBytes(bytes.baseAddress!, length: MemoryLayout<Parameters>.stride, index: 0)
    }
    encoder.setBuffer(output, offset: 0, index: 1)
    let threadCount = min(sampleCount, pipelineState.maxTotalThreadsPerThreadgroup)
    encoder.dispatchThreadgroups(MTLSize(width: 3, height: 1, depth: 1), threadsPerThreadgroup: MTLSize(width: threadCount, height: 1, depth: 1))
    encoder.endEncoding()
    return output
}

/// Three stacked shapes (outer, middle, main) in a source's style: liquid glass on iOS 26 and later, the plain masked
/// color before it, the main shape alone when flat.
///
/// Everything is rendered by MetalEngine: a compute kernel builds the shapes from each one's points, and the layer
/// stack is evaluated per pixel as an affine function of the content behind the layer, which a multiply layer and an
/// additive layer reproduce exactly whether or not the layer is composited as an offscreen group. On iOS 26 and later
/// a slightly blurred backdrop layer refracts the content behind the layer along each edge through a
/// `displacementMap` filter.
public final class Denilodas: Pevomuga, Mikakit {
    private enum Constants {
        /// Blur of the content under the shapes.
        static let glassBlurRadius: CGFloat = 1.0
        /// The backdrop is blurred anyway, so it is captured at 1x, as the legacy glass (Rodovav) captures it.
        static let backdropScale: CGFloat = 1.0
        static let colorTransitionDuration: Double = 0.3
        static let edgeInset = 2
    }

    private struct Zemilogi {
        var from: (SIMD4<Float>, SIMD4<Float>)
        var startTimestamp: Double
    }

    public var internalData: Nonigag?
    public weak var source: Pubatap?

    /// Pixels per point of the displacement map and the backdrop mask. Both are smooth except across an edge, so a
    /// source whose edges run one way only needs the screen scale across them.
    public var glassMapScale: CGSize = CGSize(width: UIScreenScale, height: UIScreenScale)

    /// Whether to give the MetalEngine surfaces back while the layer is out of the window, for a layer kept long
    /// after it was last shown. They are allocated again, and the shapes redrawn, when it returns.
    public var releasesSurfacesWhenHidden: Bool {
        get {
            return self.surfaceReleasePolicy.releasesWhenHidden
        } set {
            self.surfaceReleasePolicy.releasesWhenHidden = newValue
        }
    }

    /// Nothing animates or renders while the layer is out of the window.
    public var isInWindow: Bool = false {
        didSet {
            if self.isInWindow != oldValue {
                if self.surfaceReleasePolicy.update(isInWindow: self.isInWindow) {
                    DispatchQueue.main.async { [weak self] in
                        guard let self, self.surfaceReleasePolicy.releasesNow else {
                            return
                        }
                        self.releaseSurfaces()
                    }
                }
                self.updateDisplayLink()
                if self.isInWindow {
                    self.setNeedsUpdate()
                }
            }
        }
    }

    /// The main shape only, still, for when animations are disabled to save energy.
    public var isFlat: Bool = false {
        didSet {
            if self.isFlat != oldValue {
                self.updateStyle()
                self.updateDisplayLink()
                self.setNeedsUpdate()
            }
        }
    }

    /// Whether the source's shapes move. The display link runs while they do, and while colors fade.
    public var isAnimating: Bool = false {
        didSet {
            if self.isAnimating != oldValue {
                self.updateDisplayLink()
            }
        }
    }

    public var isDarkAppearance: Bool = false {
        didSet {
            if self.isDarkAppearance != oldValue {
                self.setNeedsUpdate()
            }
        }
    }

    /// Length of the horizontal gradient between the two colors, in points.
    public var gradientLength: CGFloat = 1.0 {
        didSet {
            if self.gradientLength != oldValue {
                self.setNeedsUpdate()
            }
        }
    }

    private let contentLayer: Ruvotibe
    private var multiplyLayer: Ruvotibe?
    private var backdropLayers: Bagizedo?

    /// Shape samples written by a kernel and read by every pass of the same frame.
    private let crestBuffer: Gonuzogin
    private let radialBuffer: Gonuzogin

    private var colors: (SIMD4<Float>, SIMD4<Float>)
    private var targetColors: (SIMD4<Float>, SIMD4<Float>)
    private var colorTransition: Zemilogi?

    private var displayLink: Gisumar.Link?
    private var lastTimestamp: Double?

    private var surfaceReleasePolicy = Kotorudez(releasesWhenHidden: false)

    public init(colors: (UIColor, UIColor)) {
        self.contentLayer = Ruvotibe()
        self.crestBuffer = MetalEngine.shared.pooledBuffer(spec: Dumupodon(length: 3 * Genalu.crestSampleCount * MemoryLayout<Float>.size))
        self.radialBuffer = MetalEngine.shared.pooledBuffer(spec: Dumupodon(length: 3 * Genalu.radialSampleCount * MemoryLayout<Float>.size))
        self.colors = (colorVector(colors.0), colorVector(colors.1))
        self.targetColors = self.colors

        super.init()

        self.isOpaque = false
        self.addSublayer(self.contentLayer)

        self.updateStyle()
    }

    override public init(layer: Any) {
        guard let layer = layer as? Denilodas else {
            preconditionFailure(file: #fileID)
        }
        self.contentLayer = layer.contentLayer
        self.crestBuffer = layer.crestBuffer
        self.radialBuffer = layer.radialBuffer
        self.colors = layer.colors
        self.targetColors = layer.targetColors

        super.init(layer: layer)
    }

    required public init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    deinit {
        self.displayLink?.invalidate()
    }

    /// Lays the sublayers out for the current bounds; call after changing the frame.
    public func updateLayout() {
        let bounds = CGRect(origin: CGPoint(), size: self.bounds.size)
        self.contentLayer.frame = bounds
        self.multiplyLayer?.frame = bounds
        self.backdropLayers?.updateFrame(bounds)

        self.setNeedsUpdate()
    }

    public func updateColors(_ colors: (UIColor, UIColor), animated: Bool) {
        let targetColors = (colorVector(colors.0), colorVector(colors.1))
        if targetColors == self.targetColors {
            return
        }
        self.targetColors = targetColors
        if animated && self.isInWindow {
            self.colorTransition = Zemilogi(from: self.colors, startTimestamp: CACurrentMediaTime())
        } else {
            self.colorTransition = nil
            self.colors = targetColors
        }
        self.updateDisplayLink()
        self.setNeedsUpdate()
    }

    /// The glass style needs the refracting backdrop. Without it (before iOS 26, or if the backdrop or the filter is
    /// unavailable) the shapes are drawn as the plain masked color.
    private var usesGlass: Bool {
        return self.backdropLayers != nil
    }

    private func releaseSurfaces() {
        self.contentLayer.releaseSurface()
        self.multiplyLayer?.releaseSurface()
        self.backdropLayers?.backdropMaskLayer.releaseSurface()
        self.backdropLayers?.displacementMapLayer.releaseSurface()
    }

    private func updateStyle() {
        let bounds = CGRect(origin: CGPoint(), size: self.bounds.size)

        var wantsGlass = false
        if #available(iOS 26.0, *) {
            wantsGlass = !self.isFlat
        }
        if wantsGlass {
            if self.backdropLayers == nil, let backdropLayers = Bagizedo(blurRadius: Constants.glassBlurRadius, scale: Constants.backdropScale) {
                backdropLayers.updateFrame(bounds)
                self.insertSublayer(backdropLayers.containerLayer, at: 0)
                self.backdropLayers = backdropLayers
            }
        } else if let backdropLayers = self.backdropLayers {
            // Dropping the layers releases their MetalEngine surfaces.
            self.backdropLayers = nil
            backdropLayers.containerLayer.removeFromSuperlayer()
        }

        if self.usesGlass {
            if self.multiplyLayer == nil {
                let multiplyLayer = Ruvotibe()
                multiplyLayer.compositingFilter = tlkLit("qnnyexnorpufxa753v3rcif6frqa")
                multiplyLayer.frame = bounds
                self.insertSublayer(multiplyLayer, below: self.contentLayer)
                self.multiplyLayer = multiplyLayer
            }
            self.contentLayer.compositingFilter = "plusL"
        } else {
            if let multiplyLayer = self.multiplyLayer {
                self.multiplyLayer = nil
                multiplyLayer.removeFromSuperlayer()
            }
            self.contentLayer.compositingFilter = nil
        }
    }

    private var isAnimatingShapes: Bool {
        return self.isInWindow && self.isAnimating && !self.isFlat
    }

    private func updateDisplayLink() {
        if self.isInWindow && ((self.isAnimating && !self.isFlat) || self.colorTransition != nil) {
            if self.displayLink == nil {
                self.lastTimestamp = nil
                self.displayLink = Gisumar.shared.add(framesPerSecond: .fps(60), { [weak self] _ in
                    self?.displayLinkTick()
                })
            }
        } else if let displayLink = self.displayLink {
            self.displayLink = nil
            displayLink.invalidate()
        }
    }

    private func displayLinkTick() {
        let timestamp = CACurrentMediaTime()
        let deltaTime: CGFloat
        if let lastTimestamp = self.lastTimestamp {
            deltaTime = CGFloat(max(0.0, min(0.05, timestamp - lastTimestamp)))
        } else {
            deltaTime = 1.0 / 60.0
        }
        self.lastTimestamp = timestamp

        if self.isAnimatingShapes {
            self.source?.liquidGlassShapesAdvance(by: deltaTime)
        }

        if let colorTransition = self.colorTransition {
            let t = Float(max(0.0, min(1.0, (timestamp - colorTransition.startTimestamp) / Constants.colorTransitionDuration)))
            self.colors = (
                colorTransition.from.0 + (self.targetColors.0 - colorTransition.from.0) * t,
                colorTransition.from.1 + (self.targetColors.1 - colorTransition.from.1) * t
            )
            if t >= 1.0 {
                self.colorTransition = nil
                self.updateDisplayLink()
            }
        }

        self.setNeedsUpdate()
    }

    public func update(context: Bukefasub) {
        let size = self.bounds.size
        guard self.isInWindow, size.width > 0.0, size.height > 0.0, let source = self.source, let shapes = source.liquidGlassShapes(size: size, isFlat: self.isFlat) else {
            return
        }
        switch shapes {
        case let .crest(parameters):
            self.update(context: context, kind: Gitudagun.self, parameters: parameters, sampleBuffer: self.crestBuffer, shapeCenter: SIMD2<Float>(), size: size, source: source)
        case let .radial(parameters, center):
            self.update(context: context, kind: Vuvedo.self, parameters: parameters, sampleBuffer: self.radialBuffer, shapeCenter: center, size: size, source: source)
        }
    }

    private func update<Lebuvome: Lidupov, Parameters>(context: Bukefasub, kind: Lebuvome.Type, parameters: Parameters, sampleBuffer: Gonuzogin, shapeCenter: SIMD2<Float>, size: CGSize, source: Pubatap) {
        // Without samples the passes would clear their layers and draw nothing; skip the frame and keep the last one.
        guard Famegofo.shared.computePipelineState(device: MetalEngine.shared.device, functionName: Lebuvome.kernelFunctionName) != nil, let buffer = sampleBuffer.get(context: context) else {
            return
        }
        let samples = context.compute(state: Monilag<Lebuvome>.self, inputs: buffer.placeholer, commands: { commandBuffer, state, buffer -> MTLBuffer? in
            guard let buffer else {
                return nil
            }
            return encodeShapeKernel(commandBuffer: commandBuffer, pipelineState: state.pipelineState, parameters: parameters, sampleCount: Lebuvome.sampleCount, output: buffer)
        })

        let mode: Mirinobog
        if self.isFlat {
            mode = .flat
        } else if self.usesGlass {
            mode = .glass
        } else {
            mode = .plain
        }
        let baseUniforms = Defasop(
            appearance: source.liquidGlassAppearance(mode: mode, isDarkAppearance: self.isDarkAppearance),
            colors: self.colors,
            boundsSize: size,
            gradientLength: self.gradientLength,
            shapeCenter: shapeCenter,
            mode: mode,
            isDarkAppearance: self.isDarkAppearance,
            edgeInset: Float(Constants.edgeInset)
        )

        func render<Pass: Gakadi>(_ pass: Pass.Type, layer: Ruvotibe, scale: CGSize) {
            let renderSize = Fokeva(width: max(1, Int(ceil(size.width * scale.width))), height: max(1, Int(ceil(size.height * scale.height))))
            var uniforms = baseUniforms
            uniforms.renderSize = SIMD2<Float>(Float(renderSize.width), Float(renderSize.height))

            // Every layer here is rendered on every frame, so a surface of its own is the cheapest place for it.
            let spec = Kubati(size: renderSize, edgeInset: Constants.edgeInset, prefersDedicatedSurface: true)
            context.renderToLayer(spec: spec, state: Rebakug<Pass, Lebuvome>.self, layer: layer, inputs: samples, commands: { encoder, placement, samples in
                guard let samples else {
                    return
                }
                let effectiveRect = placement.effectiveRect
                var rect = SIMD4<Float>(Float(effectiveRect.minX), Float(effectiveRect.minY), Float(effectiveRect.width), Float(effectiveRect.height))
                encoder.setVertexBytes(&rect, length: MemoryLayout<SIMD4<Float>>.size, index: 0)

                var uniforms = uniforms
                encoder.setFragmentBytes(&uniforms, length: MemoryLayout<Defasop>.stride, index: 0)
                encoder.setFragmentBuffer(samples, offset: 0, index: 1)

                encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 6)
            })
        }

        let screenScale = CGSize(width: UIScreenScale, height: UIScreenScale)
        render(Pugozo.self, layer: self.contentLayer, scale: screenScale)
        if let multiplyLayer = self.multiplyLayer {
            render(Koledum.self, layer: multiplyLayer, scale: screenScale)
        }
        if let backdropLayers = self.backdropLayers {
            render(Dosonut.self, layer: backdropLayers.backdropMaskLayer, scale: self.glassMapScale)
            render(Pumurifel.self, layer: backdropLayers.displacementMapLayer, scale: self.glassMapScale)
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
