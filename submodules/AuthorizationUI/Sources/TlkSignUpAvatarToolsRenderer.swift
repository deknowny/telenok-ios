import Foundation
import UIKit
import Metal
import MetalKit
import TlkLens

/// The avatar editor's tool values: PGPhotoEditor's per-tool `value` (numbers for the simple tools, PGTintToolValue
/// and PGCurvesToolValue for tint and curves; telenok-main 4586e98de3, submodules/LegacyComponents/Sources/PG*.m).
struct TlkSignUpAvatarToolValues: Equatable {
    /// The simple tools' slider values (missing = the tool's default, TlkAvatarToolsRules.defaultValue).
    var numbers: [TlkAvatarToolsRules.Tool: CGFloat] = [:]
    /// PGTintToolValue (nil colour = `[UIColor clearColor]`; the edited mode kept, not compared).
    var tint = TlkAvatarTintRules.Value()
    /// PGCurvesToolValue's four curves.
    var luminanceCurve: TlkAvatarToolsRules.CurveLevels = .default
    var redCurve: TlkAvatarToolsRules.CurveLevels = .default
    var greenCurve: TlkAvatarToolsRules.CurveLevels = .default
    var blueCurve: TlkAvatarToolsRules.CurveLevels = .default
    /// PGCurvesToolValue's `activeType`: the curve the Curves sub-tab edits, kept between its openings.
    var curvesActiveType: TlkAvatarCurvesRules.CurveType = .luminance
    /// PGBlurToolValue (type none until chosen).
    var blur: TlkAvatarBlurRules.Value = .initial

    func number(_ tool: TlkAvatarToolsRules.Tool) -> CGFloat {
        return self.numbers[tool] ?? TlkAvatarToolsRules.defaultValue(tool)
    }

    var tintSkipped: Bool {
        return TlkAvatarToolsRules.tintSkipped(shadowsClear: self.tint.shadowsColor == nil, shadowsIntensity: self.tint.shadowsIntensity, highlightsClear: self.tint.highlightsColor == nil, highlightsIntensity: self.tint.highlightsIntensity)
    }

    /// The four curves and the edited one as PGCurvesToolValue.
    var curves: TlkAvatarCurvesRules.Value {
        get {
            return TlkAvatarCurvesRules.Value(luminance: self.luminanceCurve, red: self.redCurve, green: self.greenCurve, blue: self.blueCurve, activeType: self.curvesActiveType)
        }
        set {
            self.luminanceCurve = newValue.luminance
            self.redCurve = newValue.red
            self.greenCurve = newValue.green
            self.blueCurve = newValue.blue
            self.curvesActiveType = newValue.activeType
        }
    }

    var curvesSkipped: Bool {
        return self.luminanceCurve.isDefault && self.redCurve.isDefault && self.greenCurve.isDefault && self.blueCurve.isDefault
    }

    /// TGPhotoEditorController's «tools applied» (lights the Tools tab, asks before discarding): any tool not skipped.
    var anyApplied: Bool {
        for tool in TlkAvatarToolsRules.Tool.allCases {
            switch tool {
            case .tint:
                if !self.tintSkipped {
                    return true
                }
            case .curves:
                if !self.curvesSkipped {
                    return true
                }
            case .blur:
                if !self.blur.isSkipped {
                    return true
                }
            default:
                if !TlkAvatarToolsRules.shouldBeSkipped(tool, value: self.number(tool)) {
                    return true
                }
            }
        }
        return false
    }
}

/// PGPhotoToolComposer's composed filter on Metal (TlkAvatarTools.metal in TlkAvatarTools.bundle): the image through
/// curves, highlights/shadows, contrast, fade, saturation, tint, exposure, warmth, grain and vignette with the
/// stock's parameters, after the skin, enhance, sharpen and blur passes when they apply (PGPhotoEditor.m:394-401).
final class TlkSignUpAvatarToolsRenderer {
    private let device: MTLDevice
    private let commandQueue: MTLCommandQueue
    private let pipeline: MTLRenderPipelineState
    private let sharpenPipeline: MTLRenderPipelineState
    private let enhanceHsvPipeline: MTLRenderPipelineState
    private let enhancePipeline: MTLRenderPipelineState
    private let gaussianPipeline: MTLRenderPipelineState
    private let radialFocusPipeline: MTLRenderPipelineState
    private let linearFocusPipeline: MTLRenderPipelineState
    /// The skin pass's fragments by name (tlkAvatarSkin*Fragment).
    private let skinPipelines: [String: MTLRenderPipelineState]
    private let textureLoader: MTKTextureLoader

    init?() {
        guard let device = MTLCreateSystemDefaultDevice(), let commandQueue = device.makeCommandQueue() else {
            return nil
        }
        let mainBundle = Bundle(for: TlkSignUpAvatarToolsRenderer.self)
        guard let path = mainBundle.path(forResource: "TlkAvatarTools", ofType: "bundle"), let bundle = Bundle(path: path) else {
            return nil
        }
        guard let library = try? device.makeDefaultLibrary(bundle: bundle) else {
            return nil
        }
        let descriptor = MTLRenderPipelineDescriptor()
        descriptor.vertexFunction = library.makeFunction(name: "tlkAvatarToolsVertex")
        descriptor.fragmentFunction = library.makeFunction(name: "tlkAvatarToolsFragment")
        descriptor.colorAttachments[0].pixelFormat = .rgba8Unorm
        guard let pipeline = try? device.makeRenderPipelineState(descriptor: descriptor) else {
            return nil
        }
        let sharpenDescriptor = MTLRenderPipelineDescriptor()
        sharpenDescriptor.vertexFunction = library.makeFunction(name: "tlkAvatarSharpenVertex")
        sharpenDescriptor.fragmentFunction = library.makeFunction(name: "tlkAvatarSharpenFragment")
        sharpenDescriptor.colorAttachments[0].pixelFormat = .rgba8Unorm
        guard let sharpenPipeline = try? device.makeRenderPipelineState(descriptor: sharpenDescriptor) else {
            return nil
        }
        let enhanceHsvDescriptor = MTLRenderPipelineDescriptor()
        enhanceHsvDescriptor.vertexFunction = library.makeFunction(name: "tlkAvatarToolsVertex")
        enhanceHsvDescriptor.fragmentFunction = library.makeFunction(name: "tlkAvatarEnhanceToHsvFragment")
        enhanceHsvDescriptor.colorAttachments[0].pixelFormat = .rgba8Unorm
        let enhanceDescriptor = MTLRenderPipelineDescriptor()
        enhanceDescriptor.vertexFunction = library.makeFunction(name: "tlkAvatarToolsVertex")
        enhanceDescriptor.fragmentFunction = library.makeFunction(name: "tlkAvatarEnhanceFragment")
        enhanceDescriptor.colorAttachments[0].pixelFormat = .rgba8Unorm
        guard let enhanceHsvPipeline = try? device.makeRenderPipelineState(descriptor: enhanceHsvDescriptor), let enhancePipeline = try? device.makeRenderPipelineState(descriptor: enhanceDescriptor) else {
            return nil
        }
        var blurPipelines: [MTLRenderPipelineState] = []
        for name in ["tlkAvatarGaussianFragment", "tlkAvatarRadialFocusFragment", "tlkAvatarLinearFocusFragment"] {
            let blurDescriptor = MTLRenderPipelineDescriptor()
            blurDescriptor.vertexFunction = library.makeFunction(name: "tlkAvatarToolsVertex")
            blurDescriptor.fragmentFunction = library.makeFunction(name: name)
            blurDescriptor.colorAttachments[0].pixelFormat = .rgba8Unorm
            guard let blurPipeline = try? device.makeRenderPipelineState(descriptor: blurDescriptor) else {
                return nil
            }
            blurPipelines.append(blurPipeline)
        }
        var skinPipelines: [String: MTLRenderPipelineState] = [:]
        for name in ["tlkAvatarSkinOverlayFragment", "tlkAvatarSkinHighPassFragment", "tlkAvatarSkinMaskBoostFragment", "tlkAvatarSkinToneCurveFragment", "tlkAvatarSkinDissolveFragment", "tlkAvatarSkinComposeFragment"] {
            let skinDescriptor = MTLRenderPipelineDescriptor()
            skinDescriptor.vertexFunction = library.makeFunction(name: "tlkAvatarToolsVertex")
            skinDescriptor.fragmentFunction = library.makeFunction(name: name)
            skinDescriptor.colorAttachments[0].pixelFormat = .rgba8Unorm
            guard let skinPipeline = try? device.makeRenderPipelineState(descriptor: skinDescriptor) else {
                return nil
            }
            skinPipelines[name] = skinPipeline
        }
        self.skinPipelines = skinPipelines
        self.gaussianPipeline = blurPipelines[0]
        self.radialFocusPipeline = blurPipelines[1]
        self.linearFocusPipeline = blurPipelines[2]
        self.device = device
        self.commandQueue = commandQueue
        self.pipeline = pipeline
        self.sharpenPipeline = sharpenPipeline
        self.enhanceHsvPipeline = enhanceHsvPipeline
        self.enhancePipeline = enhancePipeline
        self.textureLoader = MTKTextureLoader(device: device)
    }

    /// The uniforms in TlkAvatarToolsUniforms' order (16 floats, then two packed float3): `aspectRatio` from the
    /// texture, `width`/`height` the composer's image size — the crop rect's size (TlkAvatarCropLastRules).
    static func uniforms(_ values: TlkSignUpAvatarToolValues, textureSize: CGSize, imageSize: CGSize) -> [Float] {
        typealias R = TlkAvatarToolsRules
        let shadowsColor = TlkAvatarTintRules.vector(values.tint.shadowsColor)
        let highlightsColor = TlkAvatarTintRules.vector(values.tint.highlightsColor)
        return [
            Float(TlkAvatarCropLastRules.textureAspectRatio(textureSize: textureSize)),
            Float(imageSize.width),
            Float(imageSize.height),
            // PGCurvesTool.updateParameters (:362-372): skipTone 1 when every curve is default.
            values.curvesSkipped ? 1.0 : 0.0,
            R.parameter(.shadows, value: values.number(.shadows)),
            R.parameter(.highlights, value: values.number(.highlights)),
            R.parameter(.contrast, value: values.number(.contrast)),
            R.parameter(.fade, value: values.number(.fade)),
            R.parameter(.saturation, value: values.number(.saturation)),
            R.tintIntensity(isClear: values.tint.shadowsColor == nil, intensity: values.tint.shadowsIntensity),
            R.tintIntensity(isClear: values.tint.highlightsColor == nil, intensity: values.tint.highlightsIntensity),
            R.parameter(.exposure, value: values.number(.exposure)),
            R.parameter(.warmth, value: values.number(.warmth)),
            R.parameter(.grain, value: values.number(.grain)),
            R.parameter(.vignette, value: values.number(.vignette)),
            0.0,
            shadowsColor.x, shadowsColor.y, shadowsColor.z,
            highlightsColor.x, highlightsColor.y, highlightsColor.z
        ]
    }

    static func curves(_ values: TlkSignUpAvatarToolValues) -> [Float] {
        typealias R = TlkAvatarToolsRules
        return R.interpolateCurve(values.luminanceCurve).dataPoints + R.interpolateCurve(values.redCurve).dataPoints + R.interpolateCurve(values.greenCurve).dataPoints + R.interpolateCurve(values.blueCurve).dataPoints
    }

    /// The image through the composed filter at its own pixel size; nil when Metal is unavailable. `imageSize` is the
    /// composer's `width`/`height` (PGPhotoEditor.m:409 `_toolComposer.imageSize = _cropRect.size`).
    func render(_ image: CGImage, values: TlkSignUpAvatarToolValues, imageSize: CGSize) -> CGImage? {
        guard let source = try? self.textureLoader.newTexture(cgImage: image, options: [.SRGB: false, .textureUsage: NSNumber(value: MTLTextureUsage.shaderRead.rawValue)]) else {
            return nil
        }
        let width = image.width
        let height = image.height
        var input: MTLTexture = source
        // The skin pass (PGSkinTool, order 0, listed only when the editor found faces) before enhance (same order,
        // inserted first).
        let skinValue = values.number(.skin)
        if !TlkAvatarToolsRules.shouldBeSkipped(.skin, value: skinValue) {
            guard let smoothed = self.skin(input, width: width, height: height, intensity: Double(TlkAvatarToolsRules.parameter(.skin, value: skinValue))) else {
                return nil
            }
            input = smoothed
        }
        // The enhance pass (PGEnhanceTool, order 0) first: HSV into an 8-bit framebuffer, the LUT on the CPU from its
        // value byte (TlkAvatarEnhanceRules, as PGPhotoEnhanceLUTGenerator), then the interpolation into 8 bits.
        let enhanceValue = values.number(.enhance)
        if !TlkAvatarToolsRules.shouldBeSkipped(.enhance, value: enhanceValue) {
            guard let enhanced = self.enhance(input, width: width, height: height, intensity: TlkAvatarToolsRules.parameter(.enhance, value: enhanceValue)) else {
                return nil
            }
            input = enhanced
        }
        guard let target = self.makeTarget(width: width, height: height), let commandBuffer = self.commandQueue.makeCommandBuffer() else {
            return nil
        }
        // The sharpen pass (PGSharpenTool, order 2) into an 8-bit framebuffer as GPUImage's, then the composer.
        let sharpenValue = values.number(.sharpen)
        if !TlkAvatarToolsRules.shouldBeSkipped(.sharpen, value: sharpenValue) {
            guard let sharpened = self.makeTarget(width: width, height: height), let encoder = TlkSignUpAvatarToolsRenderer.encoder(commandBuffer, target: sharpened) else {
                return nil
            }
            var sharpenUniforms: [Float] = [1.0 / Float(width), 1.0 / Float(height), TlkAvatarToolsRules.parameter(.sharpen, value: sharpenValue)]
            encoder.setRenderPipelineState(self.sharpenPipeline)
            encoder.setVertexBytes(&sharpenUniforms, length: sharpenUniforms.count * MemoryLayout<Float>.size, index: 0)
            encoder.setFragmentTexture(input, index: 0)
            encoder.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
            encoder.endEncoding()
            input = sharpened
        }
        // The blur pass (PGBlurTool, order 3): Gaussian vertical then horizontal, then the focus mix.
        if !values.blur.isSkipped {
            guard let focused = self.encodeBlur(commandBuffer, input: input, width: width, height: height, value: values.blur) else {
                return nil
            }
            input = focused
        }
        guard let encoder = TlkSignUpAvatarToolsRenderer.encoder(commandBuffer, target: target) else {
            return nil
        }
        var uniforms = TlkSignUpAvatarToolsRenderer.uniforms(values, textureSize: CGSize(width: width, height: height), imageSize: imageSize)
        var curves = TlkSignUpAvatarToolsRenderer.curves(values)
        encoder.setRenderPipelineState(self.pipeline)
        encoder.setFragmentTexture(input, index: 0)
        encoder.setFragmentBytes(&uniforms, length: uniforms.count * MemoryLayout<Float>.size, index: 0)
        encoder.setFragmentBytes(&curves, length: curves.count * MemoryLayout<Float>.size, index: 1)
        encoder.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
        encoder.endEncoding()
        commandBuffer.commit()
        commandBuffer.waitUntilCompleted()

        let bytesPerRow = width * 4
        var bytes = [UInt8](repeating: 0, count: bytesPerRow * height)
        target.getBytes(&bytes, bytesPerRow: bytesPerRow, from: MTLRegionMake2D(0, 0, width, height), mipmapLevel: 0)
        guard let provider = CGDataProvider(data: Data(bytes) as CFData) else {
            return nil
        }
        return CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: bytesPerRow, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue), provider: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent)
    }

    /// One full-screen draw of `pipeline` into a new 8-bit target.
    private func draw(_ commandBuffer: MTLCommandBuffer, _ pipeline: MTLRenderPipelineState?, textures: [MTLTexture], bytes: [[Float]] = [], width: Int, height: Int) -> MTLTexture? {
        guard let pipeline = pipeline, let target = self.makeTarget(width: width, height: height), let encoder = TlkSignUpAvatarToolsRenderer.encoder(commandBuffer, target: target) else {
            return nil
        }
        encoder.setRenderPipelineState(pipeline)
        for (index, texture) in textures.enumerated() {
            encoder.setFragmentTexture(texture, index: index)
        }
        for (index, values) in bytes.enumerated() {
            var data = values
            encoder.setFragmentBytes(&data, length: data.count * MemoryLayout<Float>.size, index: index)
        }
        encoder.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
        encoder.endEncoding()
        return target
    }

    /// The Gaussian's vertical then horizontal pass at σ (PGPhotoGaussianBlurFilter / GPUImageGaussianBlurFilter, the
    /// same generated kernel); the input itself for a zero radius (the passthrough shader).
    private func gaussian(_ commandBuffer: MTLCommandBuffer, _ input: MTLTexture, sigma: Int, width: Int, height: Int) -> MTLTexture? {
        typealias B = TlkAvatarBlurRules
        guard let kernel = B.kernel(radius: B.sampleRadius(sigma: sigma), sigma: sigma) else {
            return input
        }
        var taps: [Float] = []
        for tap in kernel.taps {
            taps.append(tap.offset)
            taps.append(tap.weight)
        }
        var blurred = input
        let steps: [(Float, Float)] = [(0.0, B.verticalStep(height: height)), (B.horizontalStep(width: width), 0.0)]
        for step in steps {
            let uniforms: [Float] = [step.0, step.1, kernel.centerWeight, Float(bitPattern: UInt32(kernel.taps.count))]
            guard let pass = self.draw(commandBuffer, self.gaussianPipeline, textures: [blurred], bytes: [uniforms, taps], width: width, height: height) else {
                return nil
            }
            blurred = pass
        }
        return blurred
    }

    /// YUGPUImageHighPassSkinSmoothingFilter at `amount` = 0.75 · intensity.
    private func skin(_ input: MTLTexture, width: Int, height: Int, intensity: Double) -> MTLTexture? {
        typealias S = TlkAvatarSkinRules
        guard let commandBuffer = self.commandQueue.makeCommandBuffer() else {
            return nil
        }
        let amount = S.amount(intensity: intensity)
        var curve = S.toneCurveTexels()
        let curveDescriptor = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rgba8Unorm, width: 256, height: 1, mipmapped: false)
        curveDescriptor.usage = [.shaderRead]
        guard let curveTexture = self.device.makeTexture(descriptor: curveDescriptor) else {
            return nil
        }
        curveTexture.replace(region: MTLRegionMake2D(0, 0, 256, 1), mipmapLevel: 0, withBytes: &curve, bytesPerRow: 256 * 4)

        // The mask generator: overlay → high pass (image − blurred + 0.5) → boost.
        guard let overlay = self.draw(commandBuffer, self.skinPipelines["tlkAvatarSkinOverlayFragment"], textures: [input], width: width, height: height),
              let overlayBlurred = self.gaussian(commandBuffer, overlay, sigma: S.highPassSigma(width: width), width: width, height: height),
              let highPass = self.draw(commandBuffer, self.skinPipelines["tlkAvatarSkinHighPassFragment"], textures: [overlay, overlayBlurred], width: width, height: height),
              let mask = self.draw(commandBuffer, self.skinPipelines["tlkAvatarSkinMaskBoostFragment"], textures: [highPass], width: width, height: height) else {
            return nil
        }
        // Nurose curve → dissolve by amount → compose through the mask → sharpen at 0.4 · amount.
        guard let toneCurved = self.draw(commandBuffer, self.skinPipelines["tlkAvatarSkinToneCurveFragment"], textures: [input, curveTexture], width: width, height: height),
              let dissolved = self.draw(commandBuffer, self.skinPipelines["tlkAvatarSkinDissolveFragment"], textures: [input, toneCurved], bytes: [[Float(amount)]], width: width, height: height),
              let composed = self.draw(commandBuffer, self.skinPipelines["tlkAvatarSkinComposeFragment"], textures: [input, dissolved, mask], width: width, height: height),
              let sharpened = self.makeTarget(width: width, height: height),
              let encoder = TlkSignUpAvatarToolsRenderer.encoder(commandBuffer, target: sharpened) else {
            return nil
        }
        var sharpenUniforms: [Float] = [1.0 / Float(width), 1.0 / Float(height), S.sharpness(amount: amount)]
        encoder.setRenderPipelineState(self.sharpenPipeline)
        encoder.setVertexBytes(&sharpenUniforms, length: sharpenUniforms.count * MemoryLayout<Float>.size, index: 0)
        encoder.setFragmentTexture(composed, index: 0)
        encoder.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
        encoder.endEncoding()
        commandBuffer.commit()
        commandBuffer.waitUntilCompleted()
        return sharpened
    }

    /// PGPhotoBlurFilter: PGPhotoGaussianBlurFilter's two passes at σ for the input's size, then the radial or
    /// linear focus filter with the sharp image first and the blurred second.
    private func encodeBlur(_ commandBuffer: MTLCommandBuffer, input: MTLTexture, width: Int, height: Int, value: TlkAvatarBlurRules.Value) -> MTLTexture? {
        typealias B = TlkAvatarBlurRules
        guard let blurred = self.gaussian(commandBuffer, input, sigma: B.sigma(width: width, height: height), width: width, height: height) else {
            return nil
        }
        guard let focused = self.makeTarget(width: width, height: height), let encoder = TlkSignUpAvatarToolsRenderer.encoder(commandBuffer, target: focused) else {
            return nil
        }
        var uniforms: [Float] = [Float(value.pointX), Float(value.pointY), Float(value.size), Float(value.falloff), Float(Double(height) / Double(width)), B.shaderAngle(value.angle)]
        encoder.setRenderPipelineState(value.type == .linear ? self.linearFocusPipeline : self.radialFocusPipeline)
        encoder.setFragmentTexture(input, index: 0)
        encoder.setFragmentTexture(blurred, index: 1)
        encoder.setFragmentBytes(&uniforms, length: uniforms.count * MemoryLayout<Float>.size, index: 0)
        encoder.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
        encoder.endEncoding()
        return focused
    }

    /// PGPhotoEnhanceFilter: rgb → hsv, the LUT from the readback, the interpolation filter.
    private func enhance(_ input: MTLTexture, width: Int, height: Int, intensity: Float) -> MTLTexture? {
        guard let hsv = self.makeTarget(width: width, height: height), let hsvBuffer = self.commandQueue.makeCommandBuffer(), let hsvEncoder = TlkSignUpAvatarToolsRenderer.encoder(hsvBuffer, target: hsv) else {
            return nil
        }
        hsvEncoder.setRenderPipelineState(self.enhanceHsvPipeline)
        hsvEncoder.setFragmentTexture(input, index: 0)
        hsvEncoder.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
        hsvEncoder.endEncoding()
        hsvBuffer.commit()
        hsvBuffer.waitUntilCompleted()

        let bytesPerRow = width * 4
        var bytes = [UInt8](repeating: 0, count: bytesPerRow * height)
        hsv.getBytes(&bytes, bytesPerRow: bytesPerRow, from: MTLRegionMake2D(0, 0, width, height), mipmapLevel: 0)
        var value = [UInt8](repeating: 0, count: width * height)
        for i in 0 ..< width * height {
            value[i] = bytes[i * 4 + 2]
        }
        var lut = TlkAvatarEnhanceRules.lut(value: value, width: width, height: height)

        let lutWidth = TlkAvatarEnhanceRules.lutWidth
        let lutHeight = TlkAvatarEnhanceRules.lutHeight
        let lutDescriptor = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rgba8Unorm, width: lutWidth, height: lutHeight, mipmapped: false)
        lutDescriptor.usage = [.shaderRead]
        guard let lutTexture = self.device.makeTexture(descriptor: lutDescriptor) else {
            return nil
        }
        lutTexture.replace(region: MTLRegionMake2D(0, 0, lutWidth, lutHeight), mipmapLevel: 0, withBytes: &lut, bytesPerRow: lutWidth * 4)

        guard let enhanced = self.makeTarget(width: width, height: height), let commandBuffer = self.commandQueue.makeCommandBuffer(), let encoder = TlkSignUpAvatarToolsRenderer.encoder(commandBuffer, target: enhanced) else {
            return nil
        }
        var intensityValue = intensity
        encoder.setRenderPipelineState(self.enhancePipeline)
        encoder.setFragmentTexture(hsv, index: 0)
        encoder.setFragmentTexture(lutTexture, index: 1)
        encoder.setFragmentBytes(&intensityValue, length: MemoryLayout<Float>.size, index: 0)
        encoder.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
        encoder.endEncoding()
        commandBuffer.commit()
        commandBuffer.waitUntilCompleted()
        return enhanced
    }

    private func makeTarget(width: Int, height: Int) -> MTLTexture? {
        let descriptor = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rgba8Unorm, width: width, height: height, mipmapped: false)
        descriptor.usage = [.renderTarget, .shaderRead]
        descriptor.storageMode = .shared
        return self.device.makeTexture(descriptor: descriptor)
    }

    private static func encoder(_ commandBuffer: MTLCommandBuffer, target: MTLTexture) -> MTLRenderCommandEncoder? {
        let passDescriptor = MTLRenderPassDescriptor()
        passDescriptor.colorAttachments[0].texture = target
        passDescriptor.colorAttachments[0].loadAction = .dontCare
        passDescriptor.colorAttachments[0].storeAction = .store
        return commandBuffer.makeRenderCommandEncoder(descriptor: passDescriptor)
    }
}
