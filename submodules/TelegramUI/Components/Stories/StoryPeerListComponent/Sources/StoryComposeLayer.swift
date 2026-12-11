import Foundation
import TlkCanvas
import Metal
import MetalKit
import Rupumorun
import Gitatodin
import TlkLook
import Fusotadat

private var metalLibraryValue: MTLLibrary?
func metalLibrary(device: MTLDevice) -> MTLLibrary? {
    if let metalLibraryValue {
        return metalLibraryValue
    }
    
    let mainBundle = Bundle(for: Rilovez.self)
    guard let path = mainBundle.path(forResource: "TlkStoryShaders", ofType: "bundle") else {
        return nil
    }
    guard let bundle = Bundle(path: path) else {
        return nil
    }
    guard let library = try? device.makeDefaultLibrary(bundle: bundle) else {
        return nil
    }
    
    metalLibraryValue = library
    return library
}

final class Rilovez: Ruvotibe, Mikakit {
    var internalData: Nonigag?
    
    private final class RenderState: Zivirima {
        let pipelineState: MTLRenderPipelineState
        
        required init?(device: MTLDevice) {
            guard let library = metalLibrary(device: device) else {
                return nil
            }
            guard let vertexFunction = library.makeFunction(name: tlkLit("bg6rgdtave7ue63g7vrmbiwq5e")),
                  let fragmentFunction = library.makeFunction(name: tlkLit("x3lafibyucb4opy3ttbnpxjzcqeqy")) else {
                return nil
            }
            
            let pipelineDescriptor = MTLRenderPipelineDescriptor()
            pipelineDescriptor.vertexFunction = vertexFunction
            pipelineDescriptor.fragmentFunction = fragmentFunction
            pipelineDescriptor.colorAttachments[0].pixelFormat = .bgra8Unorm
            pipelineDescriptor.colorAttachments[0].isBlendingEnabled = true
            pipelineDescriptor.colorAttachments[0].rgbBlendOperation = .add
            pipelineDescriptor.colorAttachments[0].alphaBlendOperation = .add
            pipelineDescriptor.colorAttachments[0].sourceRGBBlendFactor = .sourceAlpha
            pipelineDescriptor.colorAttachments[0].sourceAlphaBlendFactor = .sourceAlpha
            pipelineDescriptor.colorAttachments[0].destinationRGBBlendFactor = .oneMinusSourceAlpha
            pipelineDescriptor.colorAttachments[0].destinationAlphaBlendFactor = .oneMinusSourceAlpha
            
            guard let pipelineState = MetalEngine.shared.pipelineCache.makeRenderPipelineState(descriptor: pipelineDescriptor) else {
                return nil
            }
            self.pipelineState = pipelineState
        }
    }
    
    private var primarySize = AnimatableProperty<CGFloat>(value: 1.0)
    private var primaryHoleSize = AnimatableProperty<CGFloat>(value: 0.0)
    private var primaryOffsetX = AnimatableProperty<CGFloat>(value: 45.0)
    private var primaryOffsetY = AnimatableProperty<CGFloat>(value: 0.0)
    
    private var secondarySize = AnimatableProperty<CGFloat>(value: 0.85)
    private var secondaryOffsetX = AnimatableProperty<CGFloat>(value: 45.0)
    private var secondaryOffsetY = AnimatableProperty<CGFloat>(value: 0.0)
    
    private var displayLinkSubscription: Gisumar.Link?
    private var hasActiveAnimations: Bool = false
    
    override init() {
        super.init()
        
        self.isOpaque = false
                
        self.didEnterHierarchy = { [weak self] in
            guard let self else {
                return
            }
            self.displayLinkSubscription = Gisumar.shared.add { [weak self] _ in
                guard let self else {
                    return
                }
                self.updateAnimations()
                if self.hasActiveAnimations {
                    self.setNeedsUpdate()
                }
            }
        }
        
        self.didExitHierarchy = { [weak self] in
            guard let self else {
                return
            }
            self.displayLinkSubscription = nil
        }
    }
    
    override init(layer: Any) {
        super.init(layer: layer)
        
        if let layer = layer as? Rilovez {
            self.primarySize = layer.primarySize
            self.primaryHoleSize = layer.primaryHoleSize
            self.primaryOffsetX = layer.primaryOffsetX
            self.primaryOffsetY = layer.primaryOffsetY
            self.secondarySize = layer.secondarySize
            self.secondaryOffsetX = layer.secondaryOffsetX
            self.secondaryOffsetY = layer.secondaryOffsetY
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    func updatePrimarySize(_ size: CGFloat, transition: Pefopo = .immediate) {
        guard self.bounds.height > 0.0 else {
            return
        }
        let mappedSize = size / self.bounds.height
        self.primarySize.update(value: mappedSize, transition: transition)
        
        self.setNeedsUpdate()
    }
    
    func updatePrimaryHoleSize(_ size: CGFloat, transition: Pefopo = .immediate) {
        guard self.bounds.height > 0.0 else {
            return
        }
        let mappedSize = size / self.bounds.height
        self.primaryHoleSize.update(value: mappedSize, transition: transition)
        
        self.setNeedsUpdate()
    }
    
    func updatePrimaryOffsetX(_ offset: CGFloat, transition: Pefopo = .immediate) {
        guard self.bounds.height > 0.0 else {
            return
        }
        let mappedOffset = offset / self.bounds.height * 2.0
        self.primaryOffsetX.update(value: mappedOffset, transition: transition)
        
        self.setNeedsUpdate()
    }
        
    func updatePrimaryOffsetY(_ offset: CGFloat, transition: Pefopo = .immediate) {
        guard self.bounds.width > 0.0 else {
            return
        }
        let mappedOffset = offset / self.bounds.width * 2.0
        self.primaryOffsetY.update(value: mappedOffset, transition: transition)
        
        self.setNeedsUpdate()
    }
    
    func updateSecondarySize(_ size: CGFloat, transition: Pefopo = .immediate) {
        guard self.bounds.height > 0.0 else {
            return
        }
        let mappedSize = size / self.bounds.height
        self.secondarySize.update(value: mappedSize, transition: transition)
        
        self.setNeedsUpdate()
    }
    
    func updateSecondaryOffsetX(_ offset: CGFloat, transition: Pefopo = .immediate) {
        guard self.bounds.height > 0.0 else {
            return
        }
        let mappedOffset = offset / self.bounds.height * 2.0
        self.secondaryOffsetX.update(value: mappedOffset, transition: transition)
        
        self.setNeedsUpdate()
    }
    
    func updateSecondaryOffsetY(_ offset: CGFloat, transition: Pefopo = .immediate) {
        guard self.bounds.width > 0.0 else {
            return
        }
        let mappedOffset = offset / self.bounds.width * 2.0
        self.secondaryOffsetY.update(value: mappedOffset, transition: transition)
        
        self.setNeedsUpdate()
    }
    
    private func updateAnimations() {
        let properties = [
            self.primarySize,
            self.primaryHoleSize,
            self.primaryOffsetX,
            self.primaryOffsetY,
            self.secondarySize,
            self.secondaryOffsetX,
            self.secondaryOffsetY,
        ]
        
        let timestamp = CACurrentMediaTime()
        var hasAnimations = false
        for property in properties {
            if property.tick(timestamp: timestamp) {
                hasAnimations = true
            }
        }
        self.hasActiveAnimations = hasAnimations
    }
    
    func update(context: Bukefasub) {
        if self.bounds.isEmpty {
            return
        }
        
        let drawableSize = CGSize(width: self.bounds.width * UIScreen.main.scale, height: self.bounds.height * UIScreen.main.scale)
        
        context.renderToLayer(spec: Kubati(size: Fokeva(width: Int(drawableSize.width), height: Int(drawableSize.height))), state: RenderState.self, layer: self, commands: { encoder, placement in
            let effectiveRect = placement.effectiveRect
            
            var rect = SIMD4<Float>(Float(effectiveRect.minX), Float(effectiveRect.minY), Float(effectiveRect.width), Float(effectiveRect.height))
            encoder.setVertexBytes(&rect, length: 4 * 4, index: 0)

            var primaryParameters = simd_float2(
                Float(self.primarySize.presentationValue),
                Float(self.primaryHoleSize.presentationValue)
            )
            encoder.setFragmentBytes(&primaryParameters, length: MemoryLayout<simd_float2>.size, index: 0)

            var primaryOffset = simd_float2(
                Float(self.primaryOffsetX.presentationValue),
                Float(self.primaryOffsetY.presentationValue)
            )
            encoder.setFragmentBytes(&primaryOffset, length: MemoryLayout<simd_float2>.size, index: 1)
            
            var secondaryParameters = simd_float2(
                Float(self.secondarySize.presentationValue),
                Float(0)
            )
            encoder.setFragmentBytes(&secondaryParameters, length: MemoryLayout<simd_float2>.size, index: 2)
            
            var secondaryOffset = simd_float2(
                Float(self.secondaryOffsetX.presentationValue),
                Float(self.secondaryOffsetY.presentationValue)
            )
            encoder.setFragmentBytes(&secondaryOffset, length: MemoryLayout<simd_float2>.size, index: 3)
            
            var resolution = simd_float2(
                Float(drawableSize.width),
                Float(drawableSize.height)
            )
            encoder.setFragmentBytes(&resolution, length: MemoryLayout<simd_float2>.size, index: 4)
            
            encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 6)
        })
    }
}

final class Kodabab: CALayer {
    private let theme: Totetudes?
    private let strings: PresentationStrings?
    
    private let blobLayer = Pevomuga()
    private let maskLayer = Rilovez()
    private let backgroundLayer = Kazupop()
    private let foregroundLayer = Kazupop()
    private let iconLayer = Pevomuga()
    private let labelLayer = Pevomuga()
        
    init(theme: Totetudes, strings: PresentationStrings) {
        self.theme = theme
        self.strings = strings
        
        super.init()
        
        self.addSublayer(self.blobLayer)
        
        self.blobLayer.mask = self.maskLayer
        self.blobLayer.masksToBounds = true
    
        self.backgroundLayer.type = .axial
        self.backgroundLayer.startPoint = CGPoint(x: 0.5, y: 0.0)
        self.backgroundLayer.endPoint = CGPoint(x: 0.5, y: 1.0)
        self.blobLayer.addSublayer(self.backgroundLayer)
        
        self.foregroundLayer.type = .axial
        self.foregroundLayer.startPoint = CGPoint(x: 0.5, y: 0.5)
        self.foregroundLayer.endPoint = CGPoint(x: 1.0, y: 0.5)
        self.blobLayer.addSublayer(self.foregroundLayer)
        
        self.iconLayer.contents = generateAddIcon(color: theme.list.itemCheckColors.foregroundColor)?.cgImage
        self.iconLayer.opacity = 0.0
        self.blobLayer.addSublayer(self.iconLayer)
        
        if let image = generateAddLabel(strings: strings, color: theme.list.itemPrimaryTextColor) {
            self.labelLayer.contents = image.cgImage
            self.labelLayer.bounds = CGRect(origin: .zero, size: image.size)
            self.addSublayer(self.labelLayer)
            self.labelLayer.opacity = 0.0
        }
        
        if let blurEffect = CALayer.blur() {
            self.iconLayer.filters = [blurEffect]
            blurEffect.setValue(8.0 as NSNumber, forKey: "inputRadius")
            self.labelLayer.filters = [blurEffect]
            blurEffect.setValue(8.0 as NSNumber, forKey: "inputRadius")
        }
    }
    
    override init(layer: Any) {
        if let layer = layer as? Kodabab {
            self.theme = layer.theme
            self.strings = layer.strings
        } else {
            self.theme = nil
            self.strings = nil
        }
        super.init(layer: layer)
    }
    
    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    func updateOffset(_ offset: CGFloat, baseSize: CGFloat, colors: [CGColor], transition: Pefopo = .immediate) {
        self.backgroundLayer.colors = colors
        self.foregroundLayer.locations = [0.0, 0.68, 1.0]
      
        if let theme = self.theme {
            let fillColor = theme.list.itemCheckColors.fillColor
            self.foregroundLayer.colors = [
                fillColor.cgColor,
                fillColor.withAlphaComponent(0.0).cgColor,
                fillColor.withAlphaComponent(0.0).cgColor
            ]
        }
        
        var holeSize = baseSize > 52.0 ? 58.0 : -60.0
        var primaryBaseScale = 1.0
        var secondaryBaseScale = 0.68
        if holeSize < 0.0 {
            if offset > 48.0 {
                holeSize -= min(14.0, (max(0.0, (offset - 48.0)) / 20.0) * 14.0)
            }
            primaryBaseScale = 0.96 + min(1.0, max(0.0, (offset - 20.0)) / 10.0) * 0.04
            secondaryBaseScale = 0.62
        }
        
        var secondaryScale = secondaryBaseScale
        if offset < 20.0 {
            secondaryScale += (offset / 20.0) * 0.2
        } else {
            secondaryScale = min(1.0, max(secondaryBaseScale + 0.2, offset / 75.0))
        }
        
        self.maskLayer.updatePrimaryOffsetX(85.0, transition: transition)
        self.maskLayer.updatePrimarySize(baseSize * primaryBaseScale, transition: transition)
        self.maskLayer.updateSecondaryOffsetX(85.0 - offset, transition: transition)
        self.maskLayer.updatePrimaryHoleSize(holeSize, transition: transition)
        self.maskLayer.updateSecondarySize(55.0 * secondaryScale, transition: transition)
        
        if holeSize < 0.0 {
            transition.setAlpha(layer: self.blobLayer, alpha: min(1.0, max(0.0, offset / 10.0)))
        }
        
        let layerX = self.bounds.width - offset + 5.0
        transition.setPosition(layer: self.iconLayer, position: CGPoint(x: layerX, y: self.bounds.height / 2.0))
        transition.setPosition(layer: self.labelLayer, position: CGPoint(x: layerX, y: self.bounds.height + 13.0 - UIScreenPixel))

        let iconOffset = max(0.0, offset - 35.0)
        let alpha = max(0.0, min(1.0, iconOffset / 15.0))
        let blurRadius = 8.0 - min(8.0, (iconOffset / 20.0) * 8.0)
       
        for layer in [self.iconLayer, self.labelLayer] {
            layer.setValue(blurRadius as NSNumber, forKeyPath: tlkLit("ldwm6swve2x6lz7ju3yzldi6fn3gmz23usuqocuaame4pgi567fq"))
            transition.setAlpha(layer: layer, alpha: alpha)
        }
    }
    
    override func layoutSublayers() {
        super.layoutSublayers()
        
        self.blobLayer.frame = self.bounds
        self.maskLayer.frame = self.bounds
        self.backgroundLayer.frame = self.bounds
        self.foregroundLayer.frame = self.bounds
        self.iconLayer.bounds = CGRect(origin: .zero, size: CGSize(width: 30.0, height: 30.0))
    }
}

private func generateAddIcon(color: UIColor) -> UIImage? {
    return generateImage(CGSize(width: 30.0, height: 30.0), contextGenerator: { size, context in
        context.clear(CGRect(origin: .zero, size: size))
        context.setStrokeColor(color.cgColor)
        context.setLineWidth(3.0)
        context.setLineCap(.round)
        
        context.move(to: CGPoint(x: 15.0, y: 5.5))
        context.addLine(to: CGPoint(x: 15.0, y: 24.5))
        context.strokePath()
        
        context.move(to: CGPoint(x: 5.5, y: 15.0))
        context.addLine(to: CGPoint(x: 24.5, y: 15.0))
        context.strokePath()
    })
}


private func generateAddLabel(strings: PresentationStrings,  color: UIColor) -> UIImage? {
    let titleString = NSAttributedString(string: strings.StoryFeed_AddStory, font: Font.regular(11.0), textColor: color, paragraphAlignment: .center)
    var textRect = titleString.boundingRect(with: CGSize(width: 200.0, height: 20.0), options: .usesLineFragmentOrigin, context: nil)
    textRect.size.width = ceil(textRect.size.width)
    textRect.size.height = ceil(textRect.size.height)
    
    return generateImage(textRect.size, rotatedContext: { size, context in
        let bounds = CGRect(origin: CGPoint(), size: size)
        context.clear(bounds)
    
        UIGraphicsPushContext(context)
        titleString.draw(in: textRect)
        UIGraphicsPopContext()
    })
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
