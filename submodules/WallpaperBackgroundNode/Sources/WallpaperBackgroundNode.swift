import Foundation
import UIKit
import TKRender
import TlkCanvas
import Narivikin
import TlkLook
import TlkKernel
import TlkAccountHub
import TlkReactive
import Nopile
import StickerResources
import FastBlur
import Gupudog
import TlkUtils
import TlkWallpaperDim
import AppBundle
import Punasan
import Pumegozo
import Dodilufo
import Tepogaku

private let motionAmount: CGFloat = 32.0

private func generateBlurredContents(image: UIImage, dimColor: UIColor?) -> UIImage? {
    let size = image.size.aspectFitted(CGSize(width: 64.0, height: 64.0))
    guard let context = DrawingContext(size: size, scale: 1.0, opaque: true, clear: false) else {
        return nil
    }
    context.withFlippedContext { c in
        c.draw(image.cgImage!, in: CGRect(origin: CGPoint(), size: size))
    }

    telegramFastBlurMore(Int32(context.size.width), Int32(context.size.height), Int32(context.bytesPerRow), context.bytes)
    telegramFastBlurMore(Int32(context.size.width), Int32(context.size.height), Int32(context.bytesPerRow), context.bytes)

    adjustSaturationInContext(context: context, saturation: 1.7)

    if let dimColor {
        context.withFlippedContext { c in
            c.setFillColor(dimColor.cgColor)
            c.fill(CGRect(origin: CGPoint(), size: size))
        }
    }

    return context.generateImage()
}

private func calculateWallpaperBrightness(from colors: [UInt32]) -> CGFloat {
    guard !colors.isEmpty else {
        return 1.0
    }
    return UIColor.average(of: colors.map(UIColor.init(rgb:))).hsb.b
}

private func calculateWallpaperSaturation(from colors: [UInt32]) -> CGFloat {
    guard !colors.isEmpty else {
        return 0.0
    }

    var hsbValues: [(h: CGFloat, s: CGFloat, b: CGFloat)] = []
    for color in colors {
        hsbValues.append(UIColor(rgb: color).hsb)
    }

    // Check if any two colors have different hues (>60° apart)
    var colorsAreDiverse = false
    outer: for i in 0 ..< hsbValues.count {
        for j in (i + 1) ..< hsbValues.count {
            let hueDiff = abs(hsbValues[i].h - hsbValues[j].h)
            let angularDiff = min(hueDiff, 1.0 - hueDiff)
            if angularDiff > 0.167 {
                colorsAreDiverse = true
                break outer
            }
        }
    }

    var maxSaturation: CGFloat = 0.0
    for hsb in hsbValues {
        let saturation: CGFloat
        if colorsAreDiverse {
            // Diverse colors: only penalize darkness, not brightness
            saturation = hsb.s * min(hsb.b * 2.0, 1.0)
        } else {
            // Similar colors: original formula
            saturation = hsb.s * min(hsb.b, 1.0 - hsb.b) * 2.0
        }
        maxSaturation = max(maxSaturation, saturation)
    }
    return maxSaturation
}

private func calculateWallpaperBrightness(from image: UIImage) -> CGFloat {
    guard let cgImage = image.cgImage else {
        return 1.0
    }

    let sourceWidth = cgImage.width
    let sourceHeight = cgImage.height
    let topRegionHeight = max(1, Int(CGFloat(sourceHeight) * 0.1))
    let cropRect = CGRect(x: 0, y: 0, width: sourceWidth, height: topRegionHeight)

    guard let croppedImage = cgImage.cropping(to: cropRect) else {
        return 1.0
    }

    let targetSize = CGSize(width: 10.0, height: 10.0)
    let width = Int(targetSize.width)
    let height = Int(targetSize.height)
    let bytesPerPixel = 4
    let bytesPerRow = bytesPerPixel * width
    let bitsPerComponent = 8

    var pixelData = [UInt8](repeating: 0, count: width * height * bytesPerPixel)

    guard let context = CGContext(
        data: &pixelData,
        width: width,
        height: height,
        bitsPerComponent: bitsPerComponent,
        bytesPerRow: bytesPerRow,
        space: CGColorSpaceCreateDeviceRGB(),
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ) else {
        return 1.0
    }

    context.draw(croppedImage, in: CGRect(origin: .zero, size: targetSize))

    var totalLuminance: CGFloat = 0.0
    let pixelCount = width * height

    for i in 0 ..< pixelCount {
        let offset = i * bytesPerPixel
        let r = CGFloat(pixelData[offset]) / 255.0
        let g = CGFloat(pixelData[offset + 1]) / 255.0
        let b = CGFloat(pixelData[offset + 2]) / 255.0
        totalLuminance += 0.299 * r + 0.587 * g + 0.114 * b
    }

    return totalLuminance / CGFloat(pixelCount)
}

private func calculateWallpaperSaturation(from image: UIImage) -> CGFloat {
    guard let cgImage = image.cgImage else {
        return 0.0
    }

    let targetSize = CGSize(width: 10.0, height: 10.0)
    let width = Int(targetSize.width)
    let height = Int(targetSize.height)
    let bytesPerPixel = 4
    let bytesPerRow = bytesPerPixel * width
    let bitsPerComponent = 8

    var pixelData = [UInt8](repeating: 0, count: width * height * bytesPerPixel)

    guard let context = CGContext(
        data: &pixelData,
        width: width,
        height: height,
        bitsPerComponent: bitsPerComponent,
        bytesPerRow: bytesPerRow,
        space: CGColorSpaceCreateDeviceRGB(),
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ) else {
        return 0.0
    }

    context.draw(cgImage, in: CGRect(origin: .zero, size: targetSize))

    var totalWeightedSaturation: CGFloat = 0.0
    let pixelCount = width * height

    for i in 0 ..< pixelCount {
        let offset = i * bytesPerPixel
        let r = CGFloat(pixelData[offset]) / 255.0
        let g = CGFloat(pixelData[offset + 1]) / 255.0
        let b = CGFloat(pixelData[offset + 2]) / 255.0

        let hsb = UIColor(red: r, green: g, blue: b, alpha: 1.0).hsb
        let weightedSaturation = hsb.s * min(hsb.b, 1.0 - hsb.b) * 2.0
        totalWeightedSaturation += weightedSaturation
    }

    return totalWeightedSaturation / CGFloat(pixelCount)
}

public enum Zirovike {
    case incoming
    case outgoing
    case free
}

public protocol Tepetagan: TKDisplayNode {
    var frame: CGRect { get set }
    
    var implicitContentUpdate: Bool { get set }
    
    // No absolute-rect surface. A portal view mirrors its source, so a bubble background follows the
    // wallpaper without being told where it is or how far it just travelled. The `update(rect:within:)`
    // overloads and `offset`/`offsetSpring` that used to live here existed only for the pre-portal
    // `contentsRect` implementation.
    //
    // NOTE `Sokosa` keeps its own `update(rect:within:transition:)` as a concrete
    // method: `Donavotat` renders three of them OFF-SCREEN as the portal sources, and
    // that call is what sets the `contentsRect` each source draws. It is not part of this protocol
    // because no bubble consumes it.
    func reloadBindings()
}

public enum Dediki {
    case aspectFill
    case aspectFit
    case halfAspectFill
    
    var argumentsDisplayMode: Kivefon.Kunori {
        switch self {
        case .aspectFill:
            return .aspectFill
        case .aspectFit:
            return .aspectFit
        case .halfAspectFill:
            return .halfAspectFill
        }
    }
}

public struct Somevamut: Equatable {
    public enum Edge {
        case top
        case bottom
    }
    
    public var edge: Edge
    public var size: CGFloat
    
    public init(edge: Edge, size: CGFloat) {
        self.edge = edge
        self.size = size
    }
}

public protocol Zivalemud: TKDisplayNode {
    func update(rect: CGRect, edge: Somevamut, alpha: CGFloat, blur: Bool, containerSize: CGSize, transition: Baseven)
}

/// How strongly a chat's top and bottom edges show its wallpaper over the history (the chat, and Telenok's comments
/// laid out as the chat).
public func wallpaperEdgeEffectAlpha(wallpaper: Berubiga) -> CGFloat {
    if case .image = wallpaper {
        return 0.7
    }
    return wallpaper.singleColor != nil ? 0.85 : 0.75
}

public struct Sevolapu: Equatable {
    public let isDark: Bool
    public let isSaturated: Bool
    
    public init(isDark: Bool, isSaturated: Bool) {
        self.isDark = isDark
        self.isSaturated = isSaturated
    }
}

public protocol WallpaperBackgroundNode: TKDisplayNode {
    var isReady: Ludadet<Bool, Vudakuf> { get }
    var rotation: CGFloat { get set }
    var contentStats: Sevolapu? { get }
    var contentStatsUpdated: (() -> Void)? { get set }

    func update(wallpaper: Berubiga, animated: Bool)
    func update(wallpaper: Berubiga, starGift: StarGift?, animated: Bool)
    func _internalUpdateIsSettingUpWallpaper()
    func updateLayout(size: CGSize, displayMode: Dediki, transition: Baseven)
    func updateIsLooping(_ isLooping: Bool)
    func animateEvent(transition: Baseven, extendAnimation: Bool)
    func updateBubbleTheme(bubbleTheme: Totetudes, bubbleCorners: Nazeko)
    func hasBubbleBackground(for type: Zirovike) -> Bool
    func makeBubbleBackground(for type: Zirovike) -> Tepetagan?
    func makeFreeBackground() -> Tedoliga?
    
    func hasExtraBubbleBackground() -> Bool
    
    func makeDimmedNode() -> TKDisplayNode?
    
    func makeEdgeEffectNode() -> Zivalemud?
}

final class Vazanaduz: Pevomuga, Lisuro {
    @objc(Sunuza) final class CloneLayer: Pevomuga {
        private weak var parentLayer: Vazanaduz?
        private var index: Babedikit<Burotuta<CloneLayer>>.Index?

        init(parentLayer: Vazanaduz) {
            self.parentLayer = parentLayer

            super.init()
            
            self.index = parentLayer.cloneLayers.add(Burotuta(self))

            self.backgroundColor = parentLayer.backgroundColor
            self.contents = parentLayer.contents
            self.compositingFilter = parentLayer.compositingFilter
            self.opacity = parentLayer.opacity
            self.isOpaque = parentLayer.isOpaque
        }
        
        override init(layer: Any) {
            super.init(layer: layer)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        deinit {
            if let parentLayer = self.parentLayer, let index = self.index {
                parentLayer.cloneLayers.remove(index)
            }
        }
    }
    
    enum Gavetin {
        case whileAnimating
        case always
        case never
    }
    
    var fillWithColorUntilLoaded: UIColor? {
        didSet {
            if self.fillWithColorUntilLoaded != oldValue {
                if let fillWithColorUntilLoaded = self.fillWithColorUntilLoaded {
                    if self.currentContents == nil {
                        self.backgroundColor = fillWithColorUntilLoaded.cgColor
                    } else {
                        self.backgroundColor = nil
                    }
                } else {
                    self.backgroundColor = nil
                }
                
                for cloneLayer in self.cloneLayers {
                    if let value = cloneLayer.value {
                        value.backgroundColor = self.backgroundColor
                    }
                }
            }
        }
    }
    
    var patternContentImage: UIImage? {
        didSet {
            if self.patternContentImage !== oldValue {
                self.updateComposedImage()
                self.updateContents()
            }
        }
    }
    
    var composedContentImage: UIImage? {
        didSet {
            if self.composedContentImage !== oldValue {
                self.updateContents()
            }
        }
    }
    
    var softlightMode: Gavetin = .whileAnimating {
        didSet {
            if self.softlightMode != oldValue {
                self.updateFilters()
            }
        }
    }
    
    var isAnimating: Bool = false {
        didSet {
            if self.isAnimating != oldValue {
                self.updateFilters()
            }
        }
    }
    
    private var isUsingSoftlight: Bool = false
    private var useFilter: Bool = false
    
    var suspendCompositionUpdates: Bool = false
    private var needsCompositionUpdate: Bool = false
    
    fileprivate let cloneLayers = Babedikit<Burotuta<CloneLayer>>()
    
    private func updateFilters() {
        let useSoftlight: Bool
        let useFilter: Bool
        switch self.softlightMode {
        case .whileAnimating:
            useSoftlight = self.isAnimating
            useFilter = useSoftlight
        case .always:
            useSoftlight = true
            useFilter = useSoftlight
        case .never:
            useSoftlight = true
            useFilter = false
        }
        if self.isUsingSoftlight != useSoftlight || self.useFilter != useFilter {
            self.isUsingSoftlight = useSoftlight
            self.useFilter = useFilter
            
            if self.isUsingSoftlight && self.useFilter {
                self.compositingFilter = tlkLit("v3matmigvctmgjb3w3k5rxqzdybr2")
            } else {
                self.compositingFilter = nil
            }
            
            for cloneLayer in self.cloneLayers {
                if let value = cloneLayer.value {
                    value.compositingFilter = self.compositingFilter
                }
            }
            
            self.updateContents()
            self.updateOpacity()
        }
    }
    
    private var allowSettingContents: Bool = false
    private var currentContents: UIImage?
    
    override var contents: Any? {
        get {
            return super.contents
        } set(value) {
            if self.allowSettingContents {
                super.contents = value
            } else {
                assert(false)
            }
        }
    }
    
    private var allowSettingOpacity: Bool = false
    var compositionOpacity: Float = 1.0 {
        didSet {
            if self.compositionOpacity != oldValue {
                self.updateOpacity()
                self.updateComposedImage()
            }
        }
    }
    
    override var opacity: Float {
        get {
            return super.opacity
        } set(value) {
            if self.allowSettingOpacity {
                super.opacity = value
            } else {
                assert(false)
            }
        }
    }
    
    private var compositionData: (size: CGSize, backgroundImage: UIImage, backgroundImageHash: String)?
    
    func updateCompositionData(size: CGSize, backgroundImage: UIImage, backgroundImageHash: String) {
        if self.compositionData?.size == size && self.compositionData?.backgroundImage === backgroundImage {
            return
        }
        self.compositionData = (size, backgroundImage, backgroundImageHash)
        
        self.updateComposedImage()
    }
    
    func updateCompositionIfNeeded() {
        if self.needsCompositionUpdate {
            self.needsCompositionUpdate = false
            self.updateComposedImage()
        }
    }
    
    private static var cachedComposedImage: (size: CGSize, patternContentImage: UIImage, backgroundImageHash: String, image: UIImage)?

    /// Equivalent to stretching `backgroundImage` to `size` and drawing `patternImage` over it with
    /// `.softLight` at `opacity` — the composition this layer has always produced — but with the blend
    /// run by `composeSoftLightOverBackground` instead of CoreGraphics.
    ///
    /// Returns nil if any step is unavailable, so the caller falls back to the CoreGraphics path.
    private static func composeSoftLightImage(size: CGSize, scale: CGFloat, backgroundImage: UIImage, patternImage: UIImage, opacity: Float) -> UIImage? {
        guard let backgroundCgImage = backgroundImage.cgImage, let patternCgImage = patternImage.cgImage else {
            return nil
        }
        guard let output = DrawingContext(size: size, scale: scale, opaque: true, clear: false) else {
            return nil
        }
        // TRANSPARENT and CLEARED, both load-bearing. The pattern is a mask drawn over a `.clear`
        // background (WallpaperResources.swift builds it with `clear: true` and no `opaque:`), so its
        // alpha carries which pixels participate in the blend at all. Composing it into an opaque
        // buffer throws that away and leaves the untouched regions reading whatever `malloc` returned.
        guard let patternBuffer = DrawingContext(size: size, scale: scale, opaque: false, clear: true) else {
            return nil
        }

        let pixelWidth = Int(output.scaledSize.width)
        let pixelHeight = Int(output.scaledSize.height)
        guard pixelWidth > 0, pixelHeight > 0 else {
            return nil
        }

        // The gradient stretch stays on CoreGraphics deliberately. `vImageScale_ARGB8888` does it 5.5x
        // faster, but its resampler is not CoreGraphics' — measured against this exact pipeline it moved
        // the composed result by up to 5/255 (mean 0.46), which is the only term that was visible. The
        // blend below is within 1/255, so keeping this draw makes the whole compose indistinguishable
        // from what it replaces.
        let rect = CGRect(origin: CGPoint(), size: size)
        output.withFlippedContext { context in
            context.draw(backgroundCgImage, in: rect)
        }
        patternBuffer.withFlippedContext { context in
            context.draw(patternCgImage, in: rect)
        }

        // Lives in GradientBackground because that module is built `-O` even in debug. See the comment
        // on the function: here it would be roughly 300x slower with no build error.
        composeSoftLightOverBackground(
            destination: output.bytes,
            destinationBytesPerRow: output.bytesPerRow,
            pattern: patternBuffer.bytes,
            patternBytesPerRow: patternBuffer.bytesPerRow,
            width: pixelWidth,
            height: pixelHeight,
            opacity: opacity
        )

        return output.generateImage()
    }

    private func updateComposedImage() {
        switch self.softlightMode {
        case .always, .never:
            return
        default:
            break
        }
        
        if self.suspendCompositionUpdates {
            self.needsCompositionUpdate = true
            return
        }
        
        guard let (size, backgroundImage, backgroundImageHash) = self.compositionData, let patternContentImage = self.patternContentImage else {
            return
        }
        
        if let cachedComposedImage = Vazanaduz.cachedComposedImage, cachedComposedImage.size == size, cachedComposedImage.backgroundImageHash == backgroundImageHash, cachedComposedImage.patternContentImage === patternContentImage {
            self.composedContentImage = cachedComposedImage.image
            return
        }
        
        #if DEBUG
        let startTime = CFAbsoluteTimeGetCurrent()
        #endif
        
        let compositionScale = min(UIScreenScale, patternContentImage.scale)
        let composedContentImage = Vazanaduz.composeSoftLightImage(
            size: size,
            scale: compositionScale,
            backgroundImage: backgroundImage,
            patternImage: patternContentImage,
            opacity: self.compositionOpacity
        ) ?? generateImage(size, contextGenerator: { size, context in
            context.draw(backgroundImage.cgImage!, in: CGRect(origin: CGPoint(), size: size))
            context.setBlendMode(.softLight)
            context.setAlpha(CGFloat(self.compositionOpacity))
            context.draw(patternContentImage.cgImage!, in: CGRect(origin: CGPoint(), size: size))
        }, opaque: true, scale: compositionScale)
        self.composedContentImage = composedContentImage
        
        #if DEBUG
        print("Wallpaper composed image updated in \((CFAbsoluteTimeGetCurrent() - startTime) * 1000.0) ms")
        #endif
        
        if self.softlightMode == .whileAnimating, let composedContentImage = composedContentImage {
            Vazanaduz.cachedComposedImage = (size, patternContentImage, backgroundImageHash, composedContentImage)
        }
    }
    
    private func updateContents() {
        var contents: UIImage?
        
        if self.isUsingSoftlight {
            contents = self.patternContentImage
        } else {
            contents = self.composedContentImage
        }
        
        if self.currentContents !== contents {
            self.currentContents = contents
            
            self.allowSettingContents = true
            self.contents = contents?.cgImage
            self.allowSettingContents = false
            
            self.backgroundColor = nil
            
            for cloneLayer in self.cloneLayers {
                if let value = cloneLayer.value {
                    value.contents = self.contents
                    value.backgroundColor = self.backgroundColor
                }
            }
        }
    }
    
    private func updateOpacity() {
        if self.isUsingSoftlight {
            self.allowSettingOpacity = true
            self.opacity = self.compositionOpacity
            self.allowSettingOpacity = false
            self.isOpaque = false
        } else {
            self.allowSettingOpacity = true
            self.opacity = 1.0
            self.allowSettingOpacity = false
            self.isOpaque = true
        }
        
        for cloneLayer in self.cloneLayers {
            if let value = cloneLayer.value {
                value.opacity = self.opacity
                value.isOpaque = self.isOpaque
            }
        }
    }
}

public final class Donavotat: TKDisplayNode, WallpaperBackgroundNode {
    final class Sokosa: TKDisplayNode, Tepetagan {
        var implicitContentUpdate: Bool = true
        
        private let bubbleType: Zirovike
        private let contentNode: TKImageNode

        private var cleanWallpaperNode: TKDisplayNode?
        private var gradientWallpaperNode: Zakusaf.Zugokar?
        private var overlayNode: TKDisplayNode?
        private weak var backgroundNode: Donavotat?
        private var index: Babedikit<Sokosa>.Index?

        private var currentLayout: (rect: CGRect, containerSize: CGSize)?

        override var frame: CGRect {
            didSet {
                if oldValue.size != self.bounds.size {
                    if self.implicitContentUpdate  {
                        self.contentNode.frame = self.bounds
                        if let cleanWallpaperNode = self.cleanWallpaperNode {
                            cleanWallpaperNode.frame = self.bounds
                        }
                        if let gradientWallpaperNode = self.gradientWallpaperNode {
                            gradientWallpaperNode.frame = self.bounds
                        }
                    }
                }
            }
        }

        init(backgroundNode: Donavotat, bubbleType: Zirovike) {
            self.backgroundNode = backgroundNode
            self.bubbleType = bubbleType

            self.contentNode = TKImageNode()
            self.contentNode.displaysAsynchronously = false
            self.contentNode.isUserInteractionEnabled = false

            super.init()

            self.addSubnode(self.contentNode)

            self.index = backgroundNode.bubbleBackgroundNodeReferences.add(Viladu(node: self))
        }

        deinit {
            if let index = self.index, let backgroundNode = self.backgroundNode {
                backgroundNode.bubbleBackgroundNodeReferences.remove(index)
            }
        }

        func updateContents() {
            guard let backgroundNode = self.backgroundNode else {
                return
            }
            
            var overlayColor: UIColor?

            if let bubbleTheme = backgroundNode.bubbleTheme, let bubbleCorners = backgroundNode.bubbleCorners {
                let wallpaper = backgroundNode.wallpaper ?? bubbleTheme.chat.defaultWallpaper

                let graphics = Vanitefot.principalGraphics(theme: bubbleTheme, wallpaper: wallpaper, bubbleCorners: bubbleCorners)
                
                var needsCleanBackground = false
                switch self.bubbleType {
                case .incoming:
                    self.contentNode.image = graphics.incomingBubbleGradientImage
                    if graphics.incomingBubbleGradientImage == nil {
                        self.contentNode.backgroundColor = bubbleTheme.chat.message.incoming.bubble.withWallpaper.fill[0]
                    } else {
                        self.contentNode.backgroundColor = nil
                    }
                    needsCleanBackground = bubbleTheme.chat.message.incoming.bubble.withWallpaper.fill.contains(where: { $0.alpha <= 0.99 })
                case .outgoing:
                    if backgroundNode.outgoingBubbleGradientBackgroundNode != nil {
                        self.contentNode.image = nil
                        self.contentNode.backgroundColor = nil
                    } else {
                        self.contentNode.image = graphics.outgoingBubbleGradientImage
                        if graphics.outgoingBubbleGradientImage == nil {
                            self.contentNode.backgroundColor = bubbleTheme.chat.message.outgoing.bubble.withWallpaper.fill[0]
                        } else {
                            self.contentNode.backgroundColor = nil
                        }
                        needsCleanBackground = bubbleTheme.chat.message.outgoing.bubble.withWallpaper.fill.contains(where: { $0.alpha <= 0.99 })
                    }
                case .free:
                    self.contentNode.image = nil
                    self.contentNode.backgroundColor = nil
                    needsCleanBackground = true
                    
                    //if wallpaper.isBuiltin {
                        overlayColor = selectDateFillStaticColor(theme: bubbleTheme, wallpaper: wallpaper)
                    //}
                }

                var isInvertedGradient = false
                var hasComplexGradient = false
                switch wallpaper {
                case let .file(file):
                    hasComplexGradient = file.settings.colors.count >= 3
                    if let intensity = file.settings.intensity, intensity < 0 {
                        isInvertedGradient = true
                    }
                case let .gradient(gradient):
                    hasComplexGradient = gradient.colors.count >= 3
                default:
                    break
                }

                var needsGradientBackground = false
                var needsWallpaperBackground = false

                if isInvertedGradient {
                    switch self.bubbleType {
                    case .free:
                        self.contentNode.backgroundColor = bubbleTheme.chat.message.incoming.bubble.withWallpaper.fill[0]
//                        needsCleanBackground = false
                    case .incoming, .outgoing:
                        break
                    }
                }

                if needsCleanBackground {
                    if hasComplexGradient {
                        needsGradientBackground = backgroundNode.gradientBackgroundNode != nil
                    } else {
                        needsWallpaperBackground = true
                    }
                }

                var gradientBackgroundSource: Zakusaf? = backgroundNode.gradientBackgroundNode

                if case .outgoing = self.bubbleType {
                    if let outgoingBubbleGradientBackgroundNode = backgroundNode.outgoingBubbleGradientBackgroundNode {
                        gradientBackgroundSource = outgoingBubbleGradientBackgroundNode
                        needsWallpaperBackground = false
                        needsGradientBackground = true
                    }
                }

                if needsWallpaperBackground {
                    if self.cleanWallpaperNode == nil {
                        let cleanWallpaperNode = TKImageNode()
                        cleanWallpaperNode.displaysAsynchronously = false
                        self.cleanWallpaperNode = cleanWallpaperNode
                        cleanWallpaperNode.frame = self.bounds
                        self.insertSubnode(cleanWallpaperNode, at: 0)
                    }
                    if let blurredBackgroundContents = backgroundNode.blurredBackgroundContents {
                        self.cleanWallpaperNode?.contents = blurredBackgroundContents.cgImage
                        self.cleanWallpaperNode?.backgroundColor = backgroundNode.contentNode.backgroundColor
                    } else {
                        self.cleanWallpaperNode?.contents = backgroundNode.contentNode.contents
                        self.cleanWallpaperNode?.backgroundColor = backgroundNode.contentNode.backgroundColor
                    }
                } else {
                    if let cleanWallpaperNode = self.cleanWallpaperNode {
                        self.cleanWallpaperNode = nil
                        cleanWallpaperNode.removeFromSupernode()
                    }
                }

                if needsGradientBackground, let gradientBackgroundNode = gradientBackgroundSource {
                    if self.gradientWallpaperNode == nil {
                        let gradientWallpaperNode = Zakusaf.Zugokar(parentNode: gradientBackgroundNode, isDimmed: true)
                        gradientWallpaperNode.frame = self.bounds
                        self.gradientWallpaperNode = gradientWallpaperNode
                        self.insertSubnode(gradientWallpaperNode, at: 0)
                    }
                } else {
                    if let gradientWallpaperNode = self.gradientWallpaperNode {
                        self.gradientWallpaperNode = nil
                        gradientWallpaperNode.removeFromSupernode()
                    }
                }
            } else {
                self.contentNode.image = nil
                if let cleanWallpaperNode = self.cleanWallpaperNode {
                    self.cleanWallpaperNode = nil
                    cleanWallpaperNode.removeFromSupernode()
                }
            }
            
            if let overlayColor {
                let overlayNode: TKDisplayNode
                if let current = self.overlayNode {
                    overlayNode = current
                } else {
                    overlayNode = TKDisplayNode()
                    overlayNode.frame = self.bounds
                    self.overlayNode = overlayNode
                    self.addSubnode(overlayNode)
                }
                overlayNode.backgroundColor = overlayColor
            } else if let overlayNode = self.overlayNode {
                self.overlayNode = nil
                overlayNode.removeFromSupernode()
            }

            if let (rect, containerSize) = self.currentLayout {
                self.update(rect: rect, within: containerSize)
            }
        }
        
        func update(rect: CGRect, within containerSize: CGSize, transition: Baseven = .immediate) {
            self.update(rect: rect, within: containerSize, delay: 0.0, transition: transition)
        }

        func update(rect: CGRect, within containerSize: CGSize, delay: Double = 0.0, transition: Baseven = .immediate) {
            self.currentLayout = (rect, containerSize)

            let shiftedContentsRect = CGRect(origin: CGPoint(x: rect.minX / containerSize.width, y: rect.minY / containerSize.height), size: CGSize(width: rect.width / containerSize.width, height: rect.height / containerSize.height))

            transition.updateFrame(layer: self.contentNode.layer, frame: self.bounds, delay: delay)
            transition.animateView(delay: delay) {
                self.contentNode.layer.contentsRect = shiftedContentsRect
            }
            if let cleanWallpaperNode = self.cleanWallpaperNode {
                transition.updateFrame(layer: cleanWallpaperNode.layer, frame: self.bounds, delay: delay)
                transition.animateView(delay: delay) {
                    cleanWallpaperNode.layer.contentsRect = shiftedContentsRect
                }
            }
            if let gradientWallpaperNode = self.gradientWallpaperNode {
                transition.updateFrame(layer: gradientWallpaperNode.layer, frame: self.bounds, delay: delay)
                transition.animateView(delay: delay) {
                    gradientWallpaperNode.layer.contentsRect = shiftedContentsRect
                }
            }
            if let overlayNode = self.overlayNode {
                transition.updateFrame(layer: overlayNode.layer, frame: self.bounds, delay: delay)
            }
        }
        
        func update(rect: CGRect, within containerSize: CGSize, animator: Vilibiluf) {
            self.currentLayout = (rect, containerSize)

            let shiftedContentsRect = CGRect(origin: CGPoint(x: rect.minX / containerSize.width, y: rect.minY / containerSize.height), size: CGSize(width: rect.width / containerSize.width, height: rect.height / containerSize.height))

            animator.updateFrame(layer: self.contentNode.layer, frame: self.bounds, completion: nil)
            animator.updateContentsRect(layer: self.contentNode.layer, contentsRect: shiftedContentsRect, completion: nil)
            if let cleanWallpaperNode = self.cleanWallpaperNode {
                animator.updateFrame(layer: cleanWallpaperNode.layer, frame: self.bounds, completion: nil)
                animator.updateContentsRect(layer: cleanWallpaperNode.layer, contentsRect: shiftedContentsRect, completion: nil)
            }
            if let gradientWallpaperNode = self.gradientWallpaperNode {
                animator.updateFrame(layer: gradientWallpaperNode.layer, frame: self.bounds, completion: nil)
                animator.updateContentsRect(layer: gradientWallpaperNode.layer, contentsRect: shiftedContentsRect, completion: nil)
            }
            if let overlayNode = self.overlayNode {
                animator.updateFrame(layer: overlayNode.layer, frame: self.bounds, completion: nil)
            }
        }

        func update(rect: CGRect, within containerSize: CGSize, transition: Nurimorar) {
            self.currentLayout = (rect, containerSize)

            let shiftedContentsRect = CGRect(origin: CGPoint(x: rect.minX / containerSize.width, y: rect.minY / containerSize.height), size: CGSize(width: rect.width / containerSize.width, height: rect.height / containerSize.height))

            transition.updateFrame(layer: self.contentNode.layer, frame: self.bounds)
            self.contentNode.layer.contentsRect = shiftedContentsRect
            if let cleanWallpaperNode = self.cleanWallpaperNode {
                transition.updateFrame(layer: cleanWallpaperNode.layer, frame: self.bounds)
                cleanWallpaperNode.layer.contentsRect = shiftedContentsRect
            }
            if let gradientWallpaperNode = self.gradientWallpaperNode {
                transition.updateFrame(layer: gradientWallpaperNode.layer, frame: self.bounds)
                gradientWallpaperNode.layer.contentsRect = shiftedContentsRect
            }
            if let overlayNode = self.overlayNode {
                transition.updateFrame(layer: overlayNode.layer, frame: self.bounds)
            }
        }

        func offset(value: CGPoint, animationCurve: Deligipet, duration: Double) {
            guard let (_, containerSize) = self.currentLayout else {
                return
            }
            let transition: Baseven = .animated(duration: duration, curve: animationCurve)

            let scaledOffset = CGPoint(x: value.x / containerSize.width, y: value.y / containerSize.height)
            transition.animateContentsRectPositionAdditive(layer: self.contentNode.layer, offset: scaledOffset)

            if let cleanWallpaperNode = self.cleanWallpaperNode {
                transition.animateContentsRectPositionAdditive(layer: cleanWallpaperNode.layer, offset: scaledOffset)
            }
            if let gradientWallpaperNode = self.gradientWallpaperNode {
                transition.animateContentsRectPositionAdditive(layer: gradientWallpaperNode.layer, offset: scaledOffset)
            }
        }

        func offsetSpring(value: CGFloat, duration: Double, damping: CGFloat) {
            guard let (_, containerSize) = self.currentLayout else {
                return
            }

            let scaledOffset = CGPoint(x: 0.0, y: -value / containerSize.height)

            self.contentNode.layer.animateSpring(from: NSValue(cgPoint: scaledOffset), to: NSValue(cgPoint: CGPoint()), keyPath: tlkLit("o6yuia3frs3og322yby2ifl7ji2hnzy7km"), duration: duration, initialVelocity: 0.0, damping: damping, additive: true)
            if let cleanWallpaperNode = self.cleanWallpaperNode {
                cleanWallpaperNode.layer.animateSpring(from: NSValue(cgPoint: scaledOffset), to: NSValue(cgPoint: CGPoint()), keyPath: tlkLit("o6yuia3frs3og322yby2ifl7ji2hnzy7km"), duration: duration, initialVelocity: 0.0, damping: damping, additive: true)
            }
            if let gradientWallpaperNode = self.gradientWallpaperNode {
                gradientWallpaperNode.layer.animateSpring(from: NSValue(cgPoint: scaledOffset), to: NSValue(cgPoint: CGPoint()), keyPath: tlkLit("o6yuia3frs3og322yby2ifl7ji2hnzy7km"), duration: duration, initialVelocity: 0.0, damping: damping, additive: true)
            }
        }
        
        func reloadBindings() {
        }
    }
    
    final class Novogelid: TKDisplayNode, Tepetagan {
        private let portalView: Tedoliga
        
        var implicitContentUpdate: Bool = true
        
        init(portalView: Tedoliga) {
            self.portalView = portalView
            
            super.init()
            
            self.view.addSubview(portalView.view)
            self.clipsToBounds = true
        }

        deinit {
        }
        
        func update(rect: CGRect, within containerSize: CGSize, transition: Baseven = .immediate) {
            if self.portalView.view.bounds.size != rect.size {
                transition.updateFrame(view: self.portalView.view, frame: CGRect(origin: CGPoint(), size: rect.size))
            }
        }

        func update(rect: CGRect, within containerSize: CGSize, delay: Double = 0.0, transition: Baseven = .immediate) {
            if self.portalView.view.bounds.size != rect.size {
                transition.updateFrame(view: self.portalView.view, frame: CGRect(origin: CGPoint(), size: rect.size), delay: delay)
            }
        }
        
        func update(rect: CGRect, within containerSize: CGSize, animator: Vilibiluf) {
            if self.portalView.view.bounds.size != rect.size {
                animator.updateFrame(layer: self.portalView.view.layer, frame: CGRect(origin: CGPoint(), size: rect.size), completion: nil)
            }
        }

        func update(rect: CGRect, within containerSize: CGSize, transition: Nurimorar) {
            if self.portalView.view.bounds.size != rect.size {
                transition.updateFrame(layer: self.portalView.view.layer, frame: CGRect(origin: CGPoint(), size: rect.size))
            }
        }

        func offset(value: CGPoint, animationCurve: Deligipet, duration: Double) {
        }

        func offsetSpring(value: CGFloat, duration: Double, damping: CGFloat) {
        }
        
        func reloadBindings() {
            self.portalView.reloadPortal()
        }
    }

    private final class Viladu {
        weak var node: Sokosa?

        init(node: Sokosa) {
            self.node = node
        }
    }

    private let context: AccountContext
    private let useSharedAnimationPhase: Bool
    
    let contentNode: TKDisplayNode
    
    let edgeEffectNodes = Babedikit<Burotuta<Tegenog>>()
    
    private var blurredBackgroundContents: UIImage?
    
    private var freeBackgroundPortalSourceView: Fosodol?
    private var freeBackgroundNode: Donavotat.Sokosa? {
        didSet {
            if self.freeBackgroundNode !== oldValue {
                if let oldValue {
                    oldValue.view.removeFromSuperview()
                }
                if let freeBackgroundNode = self.freeBackgroundNode, let freeBackgroundPortalSourceView = self.freeBackgroundPortalSourceView {
                    freeBackgroundPortalSourceView.addSubview(freeBackgroundNode.view)
                    freeBackgroundNode.frame = CGRect(origin: CGPoint(), size: freeBackgroundPortalSourceView.bounds.size)
                }
            }
        }
    }
    
    private var incomingBackgroundPortalSourceView: Fosodol?
    private var incomingBackgroundNode: Donavotat.Sokosa? {
        didSet {
            if self.incomingBackgroundNode !== oldValue {
                if let oldValue {
                    oldValue.view.removeFromSuperview()
                }
                if let incomingBackgroundNode = self.incomingBackgroundNode, let incomingBackgroundPortalSourceView = self.incomingBackgroundPortalSourceView {
                    incomingBackgroundPortalSourceView.addSubview(incomingBackgroundNode.view)
                    incomingBackgroundNode.frame = CGRect(origin: CGPoint(), size: incomingBackgroundPortalSourceView.bounds.size)
                }
            }
        }
    }
    
    private var outgoingBackgroundPortalSourceView: Fosodol?
    private var outgoingBackgroundNode: Donavotat.Sokosa? {
        didSet {
            if self.outgoingBackgroundNode !== oldValue {
                if let oldValue {
                    oldValue.view.removeFromSuperview()
                }
                if let outgoingBackgroundNode = self.outgoingBackgroundNode, let outgoingBackgroundPortalSourceView = self.outgoingBackgroundPortalSourceView {
                    outgoingBackgroundPortalSourceView.addSubview(outgoingBackgroundNode.view)
                    outgoingBackgroundNode.frame = CGRect(origin: CGPoint(), size: outgoingBackgroundPortalSourceView.bounds.size)
                }
            }
        }
    }

    var gradientBackgroundNode: Zakusaf?
    private var outgoingBubbleGradientBackgroundNode: Zakusaf?
    let patternImageLayer: Vazanaduz
    private let dimLayer: Pevomuga
    var edgeDimOpacity: Float { return self.dimLayer.opacity }
    private var isGeneratingPatternImage: Bool = false
    private var patternImageGeneration: UInt64 = 0

    private var validLayout: (CGSize, Dediki)?
    private var wallpaper: Berubiga?
    private var starGift: StarGift?
    private var modelRectIndex: Int32?
    
    private var modelStickerNode: Gotabon?
    
    private var isSettingUpWallpaper: Bool = false

    private struct Nubonek {
        let generate: (Gusuzuli) -> DrawingContext?
        let generated: Tosone
        let rects: [Danafedu]
        let starGift: StarGift?
        let symbolImage: UIImage?
        let modelRectIndex: Int32?
        let image: UIImage
    }

    private static var cachedValidPatternImage: Nubonek?

    private struct Tuzalo {
        let wallpaper: Berubiga
        let invertPattern: Bool
        let rects: [Danafedu]
        let starGift: StarGift?
        let symbolImage: UIImage?
        let modelRectIndex: Int32?
        let generate: (Gusuzuli) -> DrawingContext?
    }
    private var validPatternImage: Tuzalo?

    private struct Tosone: Equatable {
        let wallpaper: Berubiga
        let size: CGSize
        let displayMode: Dediki
        let patternColor: UInt32
        let backgroundColor: UInt32
        let invertPattern: Bool
        let starGift: StarGift?
        let modelRectIndex: Int32?
        
        public static func ==(lhs: Tosone, rhs: Tosone) -> Bool {
            if lhs.wallpaper != rhs.wallpaper {
                return false
            }
            if lhs.size != rhs.size {
                return false
            }
            if lhs.displayMode != rhs.displayMode {
                return false
            }
            if lhs.patternColor != rhs.patternColor {
                return false
            }
            if lhs.backgroundColor != rhs.backgroundColor {
                return false
            }
            if lhs.invertPattern != rhs.invertPattern {
                return false
            }
            if lhs.starGift?.slug != rhs.starGift?.slug {
                return false
            }
            if lhs.modelRectIndex != rhs.modelRectIndex {
                return false
            }
            return true
        }
    }
    private var validPatternGeneratedImage: Tosone?

    private let patternImageDisposable = Kuzapedu()
    private let symbolImageDisposable = Kuzapedu()

    private var bubbleTheme: Totetudes?
    private var bubbleCorners: Nazeko?
    private var bubbleBackgroundNodeReferences = Babedikit<Viladu>()

    private let wallpaperDisposable = Kuzapedu()

    private let imageDisposable = Kuzapedu()
    
    private var motionEnabled: Bool = false {
        didSet {
            if oldValue != self.motionEnabled {
                if self.motionEnabled {
                    let horizontal = UIInterpolatingMotionEffect(keyPath: "center.x", type: .tiltAlongHorizontalAxis)
                    horizontal.minimumRelativeValue = motionAmount
                    horizontal.maximumRelativeValue = -motionAmount
                    
                    let vertical = UIInterpolatingMotionEffect(keyPath: "center.y", type: .tiltAlongVerticalAxis)
                    vertical.minimumRelativeValue = motionAmount
                    vertical.maximumRelativeValue = -motionAmount
                    
                    let group = UIMotionEffectGroup()
                    group.motionEffects = [horizontal, vertical]
                    self.contentNode.view.addMotionEffect(group)
                } else {
                    for effect in self.contentNode.view.motionEffects {
                        self.contentNode.view.removeMotionEffect(effect)
                    }
                }
                if !self.frame.isEmpty {
                    self.updateScale()
                }
            }
        }
    }
    
    public var rotation: CGFloat = 0.0 {
        didSet {
            var fromValue: CGFloat = 0.0
            if let value = (self.layer.value(forKeyPath: tlkLit("fpe34z6ewterfqwu2te4s3thqhigs6cd")) as? NSNumber)?.floatValue {
                fromValue = CGFloat(value)
            }
            self.contentNode.layer.transform = CATransform3DMakeRotation(self.rotation, 0.0, 0.0, 1.0)
            self.contentNode.layer.animateRotation(from: fromValue, to: self.rotation, duration: 0.3)
        }
    }
    
    private var imageContentMode: UIView.ContentMode {
        didSet {
            self.contentNode.contentMode = self.imageContentMode
        }
    }
    
    private func updateScale() {
        if self.motionEnabled {
            let scale = (self.frame.width + motionAmount * 2.0) / self.frame.width
            self.contentNode.transform = CATransform3DMakeScale(scale, scale, 1.0)
        } else {
            self.contentNode.transform = CATransform3DIdentity
        }
    }

    private struct Zafopi: Equatable {
        var mediaId: Tufesofu.Id
        var isLight: Bool
    }
    private static var cachedSharedPattern: (Zafopi, UIImage)?
    
    public private(set) var contentStats: Sevolapu?
    public var contentStatsUpdated: (() -> Void)?

    private func updateContentStats(_ contentStats: Sevolapu?) {
        if self.contentStats != contentStats {
            self.contentStats = contentStats
            self.contentStatsUpdated?()
        }
    }

    private let _isReady = Ketoni<Bool>(false, ignoreRepeated: true)
    public var isReady: Ludadet<Bool, Vudakuf> {
        return self._isReady.get()
    }

    init(context: AccountContext, useSharedAnimationPhase: Bool) {
        self.context = context
        self.useSharedAnimationPhase = useSharedAnimationPhase
        self.imageContentMode = .scaleAspectFill
        
        self.contentNode = TKDisplayNode()
        self.contentNode.contentMode = self.imageContentMode

        self.patternImageLayer = Vazanaduz()

        self.dimLayer = Pevomuga()
        self.dimLayer.opacity = 0.0
        self.dimLayer.backgroundColor = UIColor.black.cgColor
        
        super.init()
        
        if #available(iOS 12.0, *) {
            let freeBackgroundPortalSourceView = Fosodol()
            self.freeBackgroundPortalSourceView = freeBackgroundPortalSourceView
            freeBackgroundPortalSourceView.alpha = 0.0
            self.view.addSubview(freeBackgroundPortalSourceView)
            
            let incomingBackgroundPortalSourceView = Fosodol()
            self.incomingBackgroundPortalSourceView = incomingBackgroundPortalSourceView
            incomingBackgroundPortalSourceView.alpha = 0.0
            self.view.addSubview(incomingBackgroundPortalSourceView)
            
            let outgoingBackgroundPortalSourceView = Fosodol()
            self.outgoingBackgroundPortalSourceView = outgoingBackgroundPortalSourceView
            outgoingBackgroundPortalSourceView.alpha = 0.0
            self.view.addSubview(outgoingBackgroundPortalSourceView)
        }
        
        self.clipsToBounds = true
        self.contentNode.frame = self.bounds
        self.addSubnode(self.contentNode)
        self.layer.addSublayer(self.patternImageLayer)
        
        self.layer.addSublayer(self.dimLayer)
    }

    deinit {
        self.patternImageDisposable.dispose()
        self.wallpaperDisposable.dispose()
        self.imageDisposable.dispose()
    }
    
    private func updateDimming() {
        guard let wallpaper = self.wallpaper, let theme = self.bubbleTheme else {
            return
        }
        var intensity: Int32?
        switch wallpaper {
        case let .image(_, settings):
            intensity = settings.intensity
        case let .file(file):
            if !file.isPattern {
                intensity = file.settings.intensity
            }
        default:
            break
        }
        let dimAlpha = TlkWallpaperDim.opacity(isDarkAppearance: theme.overallDarkAppearance == true, intensity: intensity)
        self.dimLayer.opacity = dimAlpha
        for edgeEffectNode in self.edgeEffectNodes {
            edgeEffectNode.value?.updateDim(opacity: dimAlpha)
        }
    }

    public func update(wallpaper: Berubiga, animated: Bool) {
        self.update(wallpaper: wallpaper, starGift: nil, animated: animated)
    }
    
    public func update(wallpaper: Berubiga, starGift: StarGift?, animated: Bool) {
        if self.wallpaper == wallpaper && self.starGift == starGift {
            return
        }
        self.invalidatePatternImageGeneration()
        let previousWallpaper = self.wallpaper
        let previousStarGift = self.starGift
        
        self.wallpaper = wallpaper
        self.starGift = starGift
                
        if previousWallpaper != wallpaper || previousStarGift?.slug != starGift?.slug {
            if let _ = starGift {
                self.modelRectIndex = Int32.random(in: 0 ..< 10)
            } else {
                self.modelRectIndex = nil
            }
        }
        
        if let _ = previousWallpaper, animated {
            if let snapshotView = self.view.snapshotView(afterScreenUpdates: false) {
                self.view.addSubview(snapshotView)
                snapshotView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.3, removeOnCompletion: false, completion: { _ in
                    snapshotView.removeFromSuperview()
                })
            }
        }
        
        var gradientColors: [UInt32] = []
        var gradientAngle: Int32 = 0
        
        let wallpaperDimColor: UIColor? = nil

        if case let .color(color) = wallpaper {
            gradientColors = [color]
            self._isReady.set(true)
        } else if case let .gradient(gradient) = wallpaper {
            gradientColors = gradient.colors
            gradientAngle = gradient.settings.rotation ?? 0
            self._isReady.set(true)
        } else if case let .file(file) = wallpaper, file.isPattern {
            gradientColors = file.settings.colors
            gradientAngle = file.settings.rotation ?? 0
        }
        
        var scheduleLoopingEvent = false
        if gradientColors.count >= 3 {
            let mappedColors = gradientColors.map { color -> UIColor in
                return UIColor(rgb: color)
            }
            if self.gradientBackgroundNode == nil {
                let gradientBackgroundNode = createGradientBackgroundNode(colors: mappedColors, useSharedAnimationPhase: self.useSharedAnimationPhase)
                self.gradientBackgroundNode = gradientBackgroundNode
                self.insertSubnode(gradientBackgroundNode, aboveSubnode: self.contentNode)
                gradientBackgroundNode.setPatternOverlay(layer: self.patternImageLayer)
                
                if self.isLooping {
                    scheduleLoopingEvent = true
                }
                
                for edgeEffectNode in self.edgeEffectNodes {
                    if let edgeEffectNode = edgeEffectNode.value {
                        edgeEffectNode.updateGradientNode()
                    }
                }
            }
            self.gradientBackgroundNode?.updateColors(colors: mappedColors)

            self.contentNode.backgroundColor = nil
            self.contentNode.contents = nil
            self.blurredBackgroundContents = nil
            self.motionEnabled = false
            self.wallpaperDisposable.set(nil)
            
            if case let .file(file) = wallpaper, file.isPattern {
                self.updateContentStats(nil)
            } else {
                self.updateContentStats(Sevolapu(isDark: calculateWallpaperBrightness(from: gradientColors) <= 0.34, isSaturated: calculateWallpaperSaturation(from: gradientColors) > 0.35))
            }
        } else {
            if let gradientBackgroundNode = self.gradientBackgroundNode {
                self.gradientBackgroundNode = nil
                gradientBackgroundNode.removeFromSupernode()
                gradientBackgroundNode.setPatternOverlay(layer: nil)
                self.layer.insertSublayer(self.patternImageLayer, above: self.contentNode.layer)
            }

            self.motionEnabled = wallpaper.settings?.motion ?? false

            if gradientColors.count >= 2 {
                self.contentNode.backgroundColor = nil
                let image = generateImage(CGSize(width: 100.0, height: 200.0), rotatedContext: { size, context in
                    let gradientColors = [UIColor(rgb: gradientColors[0]).cgColor, UIColor(rgb: gradientColors[1]).cgColor] as CFArray

                    var locations: [CGFloat] = [0.0, 1.0]
                    let colorSpace = CGColorSpaceCreateDeviceRGB()
                    let gradient = CGGradient(colorsSpace: colorSpace, colors: gradientColors, locations: &locations)!

                    context.translateBy(x: size.width / 2.0, y: size.height / 2.0)
                    context.rotate(by: CGFloat(gradientAngle) * CGFloat.pi / 180.0)
                    context.translateBy(x: -size.width / 2.0, y: -size.height / 2.0)

                    context.drawLinearGradient(gradient, start: CGPoint(x: 0.0, y: 0.0), end: CGPoint(x: 0.0, y: size.height), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
                })
                self.contentNode.contents = image?.cgImage
                self.blurredBackgroundContents = image
                self.wallpaperDisposable.set(nil)
                updateContentStats(Sevolapu(isDark: calculateWallpaperBrightness(from: gradientColors) <= 0.3, isSaturated: calculateWallpaperSaturation(from: gradientColors) > 0.35))
            } else if gradientColors.count >= 1 {
                self.contentNode.backgroundColor = UIColor(rgb: gradientColors[0])
                self.contentNode.contents = nil
                self.blurredBackgroundContents = nil
                self.wallpaperDisposable.set(nil)
                updateContentStats(Sevolapu(isDark: calculateWallpaperBrightness(from: gradientColors) <= 0.3, isSaturated: calculateWallpaperSaturation(from: gradientColors) > 0.35))
            } else {
                self.contentNode.backgroundColor = .white
                if let image = chatControllerBackgroundImage(theme: nil, wallpaper: wallpaper, mediaBox: self.context.sharedContext.accountManager.mediaBox, knockoutMode: false) {
                    self.contentNode.contents = image.cgImage
                    self.blurredBackgroundContents = generateBlurredContents(image: image, dimColor: wallpaperDimColor)
                    self.wallpaperDisposable.set(nil)
                    updateContentStats(Sevolapu(isDark: calculateWallpaperBrightness(from: image) <= 0.55, isSaturated: calculateWallpaperSaturation(from: image) > 0.35))
                    Tafomefe.mainQueue().justDispatch {
                        self._isReady.set(true)
                    }
                } else if let image = chatControllerBackgroundImage(theme: nil, wallpaper: wallpaper, mediaBox: self.context.account.postbox.mediaBox, knockoutMode: false) {
                    self.contentNode.contents = image.cgImage
                    self.blurredBackgroundContents = generateBlurredContents(image: image, dimColor: wallpaperDimColor)
                    self.wallpaperDisposable.set(nil)
                    self.updateContentStats(Sevolapu(isDark: calculateWallpaperBrightness(from: image) <= 0.55, isSaturated: calculateWallpaperSaturation(from: image) > 0.35))
                    Tafomefe.mainQueue().justDispatch {
                        self._isReady.set(true)
                    }
                } else {
                    self.wallpaperDisposable.set((chatControllerBackgroundImageSignal(wallpaper: wallpaper, mediaBox: self.context.sharedContext.accountManager.mediaBox, accountMediaBox: self.context.account.postbox.mediaBox)
                    |> deliverOnMainQueue).start(next: { [weak self] image in
                        guard let strongSelf = self else {
                            return
                        }
                        strongSelf.contentNode.contents = image?.0?.cgImage
                        if let image = image?.0 {
                            strongSelf.blurredBackgroundContents = generateBlurredContents(image: image, dimColor: wallpaperDimColor)
                            strongSelf.updateContentStats(Sevolapu(isDark: calculateWallpaperBrightness(from: image) <= 0.55, isSaturated: calculateWallpaperSaturation(from: image) > 0.35))
                        } else {
                            strongSelf.blurredBackgroundContents = nil
                        }
                        strongSelf.updateBubbles()
                        for edgeEffectNode in strongSelf.edgeEffectNodes {
                            if let edgeEffectNode = edgeEffectNode.value {
                                edgeEffectNode.updateContents()
                            }
                        }
                        strongSelf._isReady.set(true)
                    }))
                }
                self.contentNode.isHidden = false
            }
        }
        
        if self.hasBubbleBackground(for: .free) {
            self.freeBackgroundNode = Donavotat.Sokosa(backgroundNode: self, bubbleType: .free)
        } else {
            self.freeBackgroundNode = nil
        }
        
        if self.hasBubbleBackground(for: .incoming) {
            self.incomingBackgroundNode = Donavotat.Sokosa(backgroundNode: self, bubbleType: .incoming)
        } else {
            self.incomingBackgroundNode = nil
        }
        
        if self.hasBubbleBackground(for: .outgoing) {
            self.outgoingBackgroundNode = Donavotat.Sokosa(backgroundNode: self, bubbleType: .outgoing)
        } else {
            self.outgoingBackgroundNode = nil
        }

        if let (size, displayMode) = self.validLayout {
            self.updateLayout(size: size, displayMode: displayMode, transition: .immediate)
            
            if scheduleLoopingEvent {
                self.animateEvent(transition: .animated(duration: 0.7, curve: .linear), extendAnimation: false)
            }
        }
        self.updateBubbles()
        self.updateDimming()
        
        for edgeEffectNode in self.edgeEffectNodes {
            if let edgeEffectNode = edgeEffectNode.value {
                edgeEffectNode.updateContents()
            }
        }
    }

    public func _internalUpdateIsSettingUpWallpaper() {
        self.isSettingUpWallpaper = true
    }

    private func invalidatePatternImageGeneration() {
        self.patternImageGeneration &+= 1
        self.validPatternGeneratedImage = nil
        self.isGeneratingPatternImage = false
    }

    private func updatePatternPresentation() {
        guard let wallpaper = self.wallpaper else {
            return
        }

        switch wallpaper {
        case let .file(file) where file.isPattern:
            let brightness = UIColor.average(of: file.settings.colors.map(UIColor.init(rgb:))).hsb.b
            let patternIsBlack = brightness <= 0.01

            let intensity = CGFloat(file.settings.intensity ?? 50) / 100.0
            if intensity < 0 {
                self.patternImageLayer.compositionOpacity = 1.0
                self.patternImageLayer.softlightMode = .never
            } else {
                self.patternImageLayer.compositionOpacity = Float(intensity)
                if patternIsBlack {
                    self.patternImageLayer.softlightMode = .never
                } else {
                    if self.useSharedAnimationPhase && file.settings.colors.count > 2 {
                        self.patternImageLayer.softlightMode = .whileAnimating
                    } else {
                        self.patternImageLayer.softlightMode = .always
                    }
                }
            }
            
            self.patternImageLayer.isHidden = false
            let invertPattern = intensity < 0
            
            self.patternImageLayer.fillWithColorUntilLoaded = invertPattern ? .black : nil
            
            if invertPattern {
                self.backgroundColor = .black
                let contentAlpha = abs(intensity)
                self.gradientBackgroundNode?.contentView.alpha = contentAlpha
                self.contentNode.alpha = contentAlpha
            } else {
                self.backgroundColor = nil
                self.gradientBackgroundNode?.contentView.alpha = 1.0
                self.contentNode.alpha = 1.0
                self.patternImageLayer.backgroundColor = nil
            }
            
            for edgeEffectNode in self.edgeEffectNodes {
                if let edgeEffectNode = edgeEffectNode.value {
                    edgeEffectNode.updatePattern(isInverted: invertPattern)
                }
            }
        default:
            self.patternImageDisposable.set(nil)
            self.symbolImageDisposable.set(nil)
            self.invalidatePatternImageGeneration()
            self.validPatternImage = nil
            self.patternImageLayer.isHidden = true
            self.patternImageLayer.fillWithColorUntilLoaded = nil
            self.patternImageLayer.backgroundColor = nil
            self.backgroundColor = nil
            self.gradientBackgroundNode?.contentView.alpha = 1.0
            self.contentNode.alpha = 1.0
            
            for edgeEffectNode in self.edgeEffectNodes {
                if let edgeEffectNode = edgeEffectNode.value {
                    edgeEffectNode.updatePattern(isInverted: false)
                }
            }
        }
    }

    private func loadPatternForSizeIfNeeded(size: CGSize, displayMode: Dediki, transition: Baseven) {
        guard let wallpaper = self.wallpaper else {
            return
        }
        
        let starGift = self.starGift
        let modelRectIndex = self.modelRectIndex

        var invertPattern: Bool = false
        var patternIsLight: Bool = false

        switch wallpaper {
        case let .file(file) where file.isPattern:
            var updated = true
            let brightness = UIColor.average(of: file.settings.colors.map(UIColor.init(rgb:))).hsb.b
            patternIsLight = brightness > 0.3
            
            let intensity = CGFloat(file.settings.intensity ?? 50) / 100.0
            invertPattern = intensity < 0
            
            if let previousWallpaper = self.validPatternImage?.wallpaper {
                switch previousWallpaper {
                case let .file(previousFile):
                    if file.file.id == previousFile.file.id && self.validPatternImage?.invertPattern == invertPattern {
                        updated = false
                    }
                default:
                    break
                }
            }
            
            if let previousStarGift = self.validPatternImage?.starGift, !updated {
                updated = true
                if previousStarGift.slug == starGift?.slug {
                    updated = false
                }
            }

            if updated {
                self.invalidatePatternImageGeneration()
                self.validPatternImage = nil

                if let cachedValidPatternImage = Donavotat.cachedValidPatternImage, cachedValidPatternImage.generated.wallpaper == wallpaper && cachedValidPatternImage.generated.invertPattern == invertPattern && cachedValidPatternImage.starGift == starGift && cachedValidPatternImage.modelRectIndex == modelRectIndex {
                    self.validPatternImage = Tuzalo(wallpaper: cachedValidPatternImage.generated.wallpaper, invertPattern: invertPattern, rects: cachedValidPatternImage.rects, starGift: cachedValidPatternImage.starGift, symbolImage: cachedValidPatternImage.symbolImage, modelRectIndex: cachedValidPatternImage.modelRectIndex, generate: cachedValidPatternImage.generate)
                } else {
                    func reference(for resource: Pibapit, media: Tufesofu) -> Gizelok {
                        return .wallpaper(wallpaper: .slug(file.slug), resource: resource._asResource())
                    }

                    var convertedRepresentations: [Rologiz] = []
                    for representation in file.file.previewRepresentations {
                        convertedRepresentations.append(Rologiz(representation: representation, reference: reference(for: Pibapit(representation.resource), media: Tufesofu(file.file))))
                    }
                    let dimensions = file.file.dimensions ?? Vomigeto(width: 2000, height: 4000)
                    convertedRepresentations.append(Rologiz(representation: .init(dimensions: dimensions, resource: file.file.resource, progressiveSizes: [], immediateThumbnailData: nil, hasVideo: false, isPersonal: false), reference: reference(for: Pibapit(file.file.resource), media: Tufesofu(file.file))))

                    let signal = patternWallpaperImage(account: self.context.account, accountManager: self.context.sharedContext.accountManager, representations: convertedRepresentations, mode: .screen, autoFetchFullSize: true)
                    var symbolImage: Ludadet<UIImage?, Vudakuf> = .single(nil)
                    if let starGift = self.starGift, case let .unique(uniqueGift) = starGift {
                        for attribute in uniqueGift.attributes {
                            if case let .pattern(_, file, _) = attribute, let dimensions = file.dimensions {
                                let size = dimensions.cgSize.aspectFitted(CGSize(width: 160.0, height: 160.0))
                                symbolImage = chatMessageAnimatedSticker(postbox: self.context.account.postbox, userLocation: .other, file: file, small: false, size: size)
                                |> map { generator -> UIImage? in
                                    return generator(Gusuzuli(corners: Fuliki(), imageSize: size, boundingSize: size, intrinsicInsets: .zero))?.generateImage()
                                }
                                break
                            }
                        }
                    }
                    self.patternImageDisposable.set(combineLatest(queue: Tafomefe.mainQueue(), signal, symbolImage).start(next: { [weak self] generator, symbolImage in
                        guard let self else {
                            return
                        }
                        if let (generator, rects) = generator {
                            self.invalidatePatternImageGeneration()
                            self.validPatternImage = Tuzalo(wallpaper: wallpaper, invertPattern: invertPattern, rects: rects, starGift: starGift, symbolImage: symbolImage, modelRectIndex: modelRectIndex, generate: generator)
                            if let (size, displayMode) = self.validLayout {
                                self.loadPatternForSizeIfNeeded(size: size, displayMode: displayMode, transition: .immediate)
                            } else {
                                self._isReady.set(true)
                            }
                        } else {
                            self._isReady.set(true)
                        }
                    }))
                }
            }
        default:
            self.updatePatternPresentation()
        }

        if let validPatternImage = self.validPatternImage {
            let patternBackgroundColor: UIColor
            let patternColor: UIColor
            if invertPattern {
                patternColor = .clear
                patternBackgroundColor = .clear
            } else {
                if patternIsLight {
                    patternColor = .black
                } else {
                    patternColor = .white
                }
                patternBackgroundColor = .clear
                self.patternImageLayer.backgroundColor = nil
            }

            let updatedGeneratedImage = Tosone(wallpaper: validPatternImage.wallpaper, size: size, displayMode: displayMode, patternColor: patternColor.rgb, backgroundColor: patternBackgroundColor.rgb, invertPattern: invertPattern, starGift: starGift, modelRectIndex: modelRectIndex)
            
            if self.validPatternGeneratedImage != updatedGeneratedImage {
                // Cached and synchronous replacements must also reject pending renders for an older layout.
                self.invalidatePatternImageGeneration()
                self.validPatternGeneratedImage = updatedGeneratedImage
                if let cachedValidPatternImage = Donavotat.cachedValidPatternImage, cachedValidPatternImage.generated == updatedGeneratedImage {
                    self.patternImageLayer.suspendCompositionUpdates = true
                    self.updatePatternPresentation()
                    self.patternImageLayer.patternContentImage = cachedValidPatternImage.image
                    self.patternImageLayer.suspendCompositionUpdates = false
                    self.patternImageLayer.updateCompositionIfNeeded()
                } else {
                    let patternArguments = Gusuzuli(corners: Fuliki(), imageSize: size, boundingSize: size, intrinsicInsets: UIEdgeInsets(), custom: Kivefon(colors: [patternBackgroundColor], rotation: nil, customPatternColor: patternColor, preview: false, displayMode: displayMode.argumentsDisplayMode, symbolImage: generateTintedImage(image: validPatternImage.symbolImage, color: .white), modelRectIndex: self.modelRectIndex), scale: min(2.0, UIScreenScale))
                    if self.useSharedAnimationPhase || self.patternImageLayer.contents == nil {
                        if let drawingContext = validPatternImage.generate(patternArguments) {
                            if let image = drawingContext.generateImage() {
                                self.patternImageLayer.suspendCompositionUpdates = true
                                self.updatePatternPresentation()
                                self.patternImageLayer.patternContentImage = image
                                self.patternImageLayer.suspendCompositionUpdates = false
                                self.patternImageLayer.updateCompositionIfNeeded()

                                if self.useSharedAnimationPhase {
                                    Donavotat.cachedValidPatternImage = Nubonek(generate: validPatternImage.generate, generated: updatedGeneratedImage, rects: validPatternImage.rects, starGift: validPatternImage.starGift, symbolImage: validPatternImage.symbolImage, modelRectIndex: validPatternImage.modelRectIndex, image: image)
                                }
                            } else {
                                self.updatePatternPresentation()
                            }
                        } else {
                            self.updatePatternPresentation()
                        }
                    } else {
                        let generation = self.patternImageGeneration
                        self.isGeneratingPatternImage = true
                        DispatchQueue.global(qos: .userInteractive).async { [weak self] in
                            let image = validPatternImage.generate(patternArguments)?.generateImage()
                            Tafomefe.mainQueue().async {
                                guard let strongSelf = self, strongSelf.patternImageGeneration == generation else {
                                    return
                                }
                                strongSelf.isGeneratingPatternImage = false
                                strongSelf.patternImageLayer.patternContentImage = image
                                strongSelf.updatePatternPresentation()

                                if let image = image, strongSelf.useSharedAnimationPhase {
                                    Donavotat.cachedValidPatternImage = Nubonek(generate: validPatternImage.generate, generated: updatedGeneratedImage, rects: validPatternImage.rects, starGift: validPatternImage.starGift, symbolImage: validPatternImage.symbolImage, modelRectIndex: validPatternImage.modelRectIndex, image: image)
                                }
                            }
                        }
                    }
                }

                self._isReady.set(true)
            } else {
                if !self.isGeneratingPatternImage {
                    self.updatePatternPresentation()
                }
            }
        } else {
            if !self.isGeneratingPatternImage {
                self.updatePatternPresentation()
            }
        }
        
        var modelFile: Zozomeki?
        if let validPatternImage = self.validPatternImage, !validPatternImage.rects.isEmpty, let starGift = validPatternImage.starGift {
            if case let .unique(uniqueGift) = starGift {
                for attribute in uniqueGift.attributes {
                    if case let .model(_, file, _, _) = attribute {
                        modelFile = file
                    }
                }
            }
        }
        if let validPatternImage = self.validPatternImage, !validPatternImage.rects.isEmpty, var modelRectIndex = self.modelRectIndex, let modelFile {
            let filteredRects = validPatternImage.rects.filter { $0.center.y > $0.containerSize.height * 0.1 && $0.center.y < $0.containerSize.height * 0.9 }
            modelRectIndex = modelRectIndex % Int32(filteredRects.count);
            
            let rect = filteredRects[Int(modelRectIndex)]
            
            let modelStickerNode: Gotabon
            if let current = self.modelStickerNode {
                modelStickerNode = current
            } else {
                modelStickerNode = Gotabon()
                modelStickerNode.setup(source: Bikifage(account: self.context.account, resource: modelFile.resource, isVideo: false), width: 96, height: 96, playbackMode: .once, mode: .direct(cachePathPrefix: nil))
                modelStickerNode.visibility = true
                self.modelStickerNode = modelStickerNode
                self.addSubnode(modelStickerNode)
            }
            
            let targetSize: CGSize = self.bounds.size
            let containerSize: CGSize = rect.containerSize
            
            let isAspectFit: Bool = (displayMode == .aspectFit || displayMode == .halfAspectFill)
            
            let renderScale: CGFloat = isAspectFit
            ? min(targetSize.width / containerSize.width, targetSize.height / containerSize.height)
            : max(targetSize.width / containerSize.width, targetSize.height / containerSize.height)
            
            let drawingSize = CGSize(width: containerSize.width * renderScale, height: containerSize.height * renderScale)
            
            let offsetX: CGFloat
            let offsetY: CGFloat
            if isAspectFit {
                offsetX = 0.0
                offsetY = (targetSize.height - drawingSize.height) * 0.5
            } else {
                offsetX = (targetSize.width  - drawingSize.width)  * 0.5
                offsetY = (targetSize.height - drawingSize.height) * 0.5
            }
            
            let onScreenCenter = CGPoint(x: offsetX + rect.center.x * renderScale, y: offsetY + rect.center.y * renderScale)
            
            let side = rect.side * rect.scale * renderScale
            modelStickerNode.bounds = CGRect(origin: .zero, size: CGSize(width: side, height: side))
            modelStickerNode.position = onScreenCenter
            modelStickerNode.updateLayout(size: modelStickerNode.bounds.size)
            modelStickerNode.alpha = 0.5
            
            modelStickerNode.layer.transform = CATransform3DMakeRotation(rect.rotation, 0, 0, 1)
        } else {
            if let modelStickerNode = self.modelStickerNode {
                self.modelStickerNode = nil
                if transition.isAnimated {
                    modelStickerNode.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.25, removeOnCompletion: false, completion: { [weak modelStickerNode] _ in
                        modelStickerNode?.removeFromSupernode()
                    })
                } else {
                    modelStickerNode.removeFromSupernode()
                }
            }
        }

        transition.updateFrame(layer: self.patternImageLayer, frame: CGRect(origin: CGPoint(), size: size))
    }
    
    public func updateLayout(size: CGSize, displayMode: Dediki, transition: Baseven) {
        let isFirstLayout = self.validLayout == nil
        self.validLayout = (size, displayMode)
        
        if let freeBackgroundPortalSourceView = self.freeBackgroundPortalSourceView {
            transition.updateFrame(view: freeBackgroundPortalSourceView, frame: CGRect(origin: CGPoint(), size: size))
        }
        
        if let incomingBackgroundPortalSourceView = self.incomingBackgroundPortalSourceView {
            transition.updateFrame(view: incomingBackgroundPortalSourceView, frame: CGRect(origin: CGPoint(), size: size))
        }
        
        if let outgoingBackgroundPortalSourceView = self.outgoingBackgroundPortalSourceView {
            transition.updateFrame(view: outgoingBackgroundPortalSourceView, frame: CGRect(origin: CGPoint(), size: size))
        }

        transition.updatePosition(node: self.contentNode, position: CGPoint(x: size.width / 2.0, y: size.height / 2.0))
        transition.updateBounds(node: self.contentNode, bounds: CGRect(origin: CGPoint(), size: size))

        if let gradientBackgroundNode = self.gradientBackgroundNode {
            transition.updateFrame(node: gradientBackgroundNode, frame: CGRect(origin: CGPoint(), size: size))
            gradientBackgroundNode.updateLayout(size: size, transition: transition, extendAnimation: false, backwards: false, completion: {})
        }

        if let outgoingBubbleGradientBackgroundNode = self.outgoingBubbleGradientBackgroundNode {
            transition.updateFrame(node: outgoingBubbleGradientBackgroundNode, frame: CGRect(origin: CGPoint(), size: size))
            outgoingBubbleGradientBackgroundNode.updateLayout(size: size, transition: transition, extendAnimation: false, backwards: false, completion: {})
        }
        
        if let freeBackgroundNode = self.freeBackgroundNode {
            transition.updateFrame(node: freeBackgroundNode, frame: CGRect(origin: CGPoint(), size: size))
            freeBackgroundNode.update(rect: CGRect(origin: CGPoint(), size: size), within: size, transition: transition)
        }
        
        if let incomingBackgroundNode = self.incomingBackgroundNode {
            transition.updateFrame(node: incomingBackgroundNode, frame: CGRect(origin: CGPoint(), size: size))
            incomingBackgroundNode.update(rect: CGRect(origin: CGPoint(), size: size), within: size, transition: transition)
        }
        
        if let outgoingBackgroundNode = self.outgoingBackgroundNode {
            transition.updateFrame(node: outgoingBackgroundNode, frame: CGRect(origin: CGPoint(), size: size))
            outgoingBackgroundNode.update(rect: CGRect(origin: CGPoint(), size: size), within: size, transition: transition)
        }
        
        transition.updateFrame(layer: self.dimLayer, frame: CGRect(origin: CGPoint(), size: size))

        self.loadPatternForSizeIfNeeded(size: size, displayMode: displayMode, transition: transition)
                
        if isFirstLayout && !self.frame.isEmpty {
            self.updateScale()
        }
    }

    private var isAnimating = false
    private var isLooping = false
    
    public func animateEvent(transition: Baseven, extendAnimation: Bool) {
        guard !(self.isLooping && self.isAnimating) else {
            return
        }
        self.isAnimating = true
        self.gradientBackgroundNode?.animateEvent(transition: transition, extendAnimation: extendAnimation, backwards: false, completion: { [weak self] in
            if let strongSelf = self {
                strongSelf.isAnimating = false
                if strongSelf.isLooping && strongSelf.validLayout != nil {
                    strongSelf.animateEvent(transition: transition, extendAnimation: extendAnimation)
                }
            }
        })
        self.outgoingBubbleGradientBackgroundNode?.animateEvent(transition: transition, extendAnimation: extendAnimation, backwards: false, completion: {})
    }

    public func updateIsLooping(_ isLooping: Bool) {
        let wasLooping = self.isLooping
        self.isLooping = isLooping
        
        if isLooping && !wasLooping {
            self.animateEvent(transition: .animated(duration: 0.7, curve: .linear), extendAnimation: false)
        }
    }
    
    public func updateBubbleTheme(bubbleTheme: Totetudes, bubbleCorners: Nazeko) {
        if self.bubbleTheme !== bubbleTheme || self.bubbleCorners != bubbleCorners {
            self.bubbleTheme = bubbleTheme
            self.bubbleCorners = bubbleCorners

            if bubbleTheme.chat.message.outgoing.bubble.withoutWallpaper.fill.count >= 3 && bubbleTheme.chat.animateMessageColors {
                if self.outgoingBubbleGradientBackgroundNode == nil {
                    let outgoingBubbleGradientBackgroundNode = Zakusaf(adjustSaturation: false)
                    if let (size, _) = self.validLayout {
                        outgoingBubbleGradientBackgroundNode.frame = CGRect(origin: CGPoint(), size: size)
                        outgoingBubbleGradientBackgroundNode.updateLayout(size: size, transition: .immediate, extendAnimation: false, backwards: false, completion: {})
                    }
                    self.outgoingBubbleGradientBackgroundNode = outgoingBubbleGradientBackgroundNode
                }
                self.outgoingBubbleGradientBackgroundNode?.updateColors(colors: bubbleTheme.chat.message.outgoing.bubble.withoutWallpaper.fill)
            } else if let _ = self.outgoingBubbleGradientBackgroundNode {
                self.outgoingBubbleGradientBackgroundNode = nil
            }
            
            if self.hasBubbleBackground(for: .free) {
                self.freeBackgroundNode = Donavotat.Sokosa(backgroundNode: self, bubbleType: .free)
            } else {
                self.freeBackgroundNode = nil
            }
            
            if self.hasBubbleBackground(for: .incoming) {
                self.incomingBackgroundNode = Donavotat.Sokosa(backgroundNode: self, bubbleType: .incoming)
            } else {
                self.incomingBackgroundNode = nil
            }
            
            if self.hasBubbleBackground(for: .outgoing) {
                self.outgoingBackgroundNode = Donavotat.Sokosa(backgroundNode: self, bubbleType: .outgoing)
            } else {
                self.outgoingBackgroundNode = nil
            }

            self.updateBubbles()
            self.updateDimming()
        }
    }

    private func updateBubbles() {
        for reference in self.bubbleBackgroundNodeReferences {
            reference.node?.updateContents()
        }
    }

    public func hasBubbleBackground(for type: Zirovike) -> Bool {
        guard let bubbleTheme = self.bubbleTheme, let bubbleCorners = self.bubbleCorners else {
            return false
        }
        if self.wallpaper == nil && !self.isSettingUpWallpaper {
            return false
        }

        var hasPlainWallpaper = false
        let graphicsWallpaper: Berubiga
        if let wallpaper = self.wallpaper {
            switch wallpaper {
            case .color:
                hasPlainWallpaper = true
            default:
                break
            }
            graphicsWallpaper = wallpaper
        } else {
            graphicsWallpaper = bubbleTheme.chat.defaultWallpaper
        }

        let graphics = Vanitefot.principalGraphics(theme: bubbleTheme, wallpaper: graphicsWallpaper, bubbleCorners: bubbleCorners)
        switch type {
        case .incoming:
            if graphics.incomingBubbleGradientImage != nil {
                return true
            }
            if bubbleTheme.chat.message.incoming.bubble.withWallpaper.fill.contains(where: { $0.alpha <= 0.99 }) {
                return !hasPlainWallpaper
            }
        case .outgoing:
            if graphics.outgoingBubbleGradientImage != nil {
                return true
            }
            if bubbleTheme.chat.message.outgoing.bubble.withWallpaper.fill.contains(where: { $0.alpha <= 0.99 }) {
                return !hasPlainWallpaper
            }
        case .free:
            return true
        }

        return false
    }
    
    public func makeBubbleBackground(for type: Zirovike) -> Tepetagan? {
        if !self.hasBubbleBackground(for: type) {
            return nil
        }
        
        let sourceView: Fosodol?
        switch type {
        case .free:
            sourceView = self.freeBackgroundPortalSourceView
        case .incoming:
            sourceView = self.incomingBackgroundPortalSourceView
        case .outgoing:
            sourceView = self.outgoingBackgroundPortalSourceView
        }

        // Portal only. This used to fall back to `Sokosa`, the pre-portal
        // implementation that renders a `contentsRect` window onto the shared wallpaper and therefore
        // positions itself entirely from `update(rect:within:)` / `offset(...)` — the plumbing every
        // consumer is being relieved of. Returning it without that plumbing would draw the whole
        // wallpaper squashed into each bubble, with no counter-motion while the bubble travels.
        //
        // A nil return is already a supported answer here: it is what a `hasBubbleBackground` miss
        // returns, and every caller degrades to the flat themed bubble colour.
        //
        // Neither half of this guard can fail on a shipping OS. The three portal source views are
        // created unconditionally in `init` under `if #available(iOS 12.0, *)`, which is always true at
        // this deployment target. `Tedoliga(matchPosition:)` fails only when `makePortalView`
        // (UIKitUtils.m:211) cannot resolve the PRIVATE `_UIPortalView` class — so the fallback removed
        // here was the private-API safety net, and its loss is visible only on a future OS where Apple
        // drops that class. Bubbles would then render flat rather than falling back to the pre-portal
        // `contentsRect` implementation.
        guard let sourceView, let portalView = Tedoliga(matchPosition: true) else {
            return nil
        }
        sourceView.addPortal(view: portalView)
        return Donavotat.Novogelid(portalView: portalView)
    }
    
    public func makeFreeBackground() -> Tedoliga? {
        if !self.hasBubbleBackground(for: .free) {
            return nil
        }
        
        if let sourceView = self.freeBackgroundPortalSourceView, let portalView = Tedoliga(matchPosition: true) {
            sourceView.addPortal(view: portalView)
            return portalView
        } else {
            return nil
        }
    }
    
    public func hasExtraBubbleBackground() -> Bool {
        var isInvertedGradient = false
        switch self.wallpaper {
        case let .file(file):
            if let intensity = file.settings.intensity, intensity < 0 {
                isInvertedGradient = true
            }
        default:
            break
        }
        return isInvertedGradient
    }
    
    public func makeDimmedNode() -> TKDisplayNode? {
        if let gradientBackgroundNode = self.gradientBackgroundNode {
            return Zakusaf.Zugokar(parentNode: gradientBackgroundNode, isDimmed: true)
        } else {
            return nil
        }
    }
    
    public func makeEdgeEffectNode() -> Zivalemud? {
        let node = Tegenog(parentNode: self)
        return node
    }
}

private protocol Lubavus: AnyObject {
    var view: UIView { get }

    func update(size: CGSize, transition: Baseven)
}

public func createWallpaperBackgroundNode(context: AccountContext, forChatDisplay: Bool, useSharedAnimationPhase: Bool = false) -> WallpaperBackgroundNode {
    return Donavotat(context: context, useSharedAnimationPhase: useSharedAnimationPhase)
}

private extension StarGift {
    var slug: String? {
        switch self {
        case let .unique(uniqueGift):
            return uniqueGift.slug
        default:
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
