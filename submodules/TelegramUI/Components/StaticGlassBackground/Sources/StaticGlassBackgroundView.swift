import Foundation
import UIKit
import AppBundle

/// A shape drawn with an image captured from iOS 27 glass instead of live glass: what the chat shows per message
/// without bubbles, where live glass costs a backdrop effect per button. Laid out as GlassBackgroundView is: content goes
/// into `contentView`, which spans the shape; the image reaches past it for the rim and the shadow.
public final class Velalu: UIView {
    /// The colour of every solid plate that stands in for glass under the Telenok style (header and back buttons,
    /// search, tab bar, input field and its buttons, menus, capsules, profile buttons, folder chips). One switch,
    /// UserDefaults `telenok.plate` / env TELENOK_PLATE, picks it for all of them; the presentation data fills in the
    /// theme's colours (SharedAccountContext). 0: the earlier lighter grey; 1: list blocks
    /// (itemBlocksBackgroundColor); 2: pinned chats (pinnedItemBackgroundColor); 3: header search field
    /// (navigationSearchBar.inputFillColor); 4: the pre-glass input field (inputPanel.inputBackgroundColor).
    public static let telenokPlateVariant: Int = Int(ProcessInfo.processInfo.environment["TELENOK_PLATE"] ?? "") ?? UserDefaults.standard.integer(forKey: "telenok.plate")
    /// The theme's plate colour for the current appearance, set by SharedAccountContext; nil keeps variant 0.
    public static var telenokThemePlate: (color: UIColor, isDark: Bool)?

    public static func telenokPanelColor(isDark: Bool) -> UIColor {
        if let plate = Velalu.telenokThemePlate, plate.isDark == isDark {
            return plate.color
        }
        return isDark ? UIColor(red: 0x2C / 255.0, green: 0x2C / 255.0, blue: 0x31 / 255.0, alpha: 1.0) : UIColor(red: 0xEB / 255.0, green: 0xEB / 255.0, blue: 0xF0 / 255.0, alpha: 1.0)
    }

    /// Telenok's plates instead of glass unless Telegram's Liquid Glass is chosen (TelenokGlass).
    static let telenokSolid: Bool = TelenokGlass.platesReplaceGlass

    public let contentView: UIView
    private let imageView: UIImageView

    override public init(frame: CGRect) {
        self.imageView = UIImageView()
        self.imageView.isUserInteractionEnabled = false
        self.contentView = UIView()

        super.init(frame: frame)

        self.addSubview(self.imageView)
        self.addSubview(self.contentView)
    }

    required public init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    /// `updateFrame` sets the frames of the image and the content as the caller animates this view's own frame (they
    /// are set at once without it). `animateImageChange` crossfades to a new image (a tint chosen or cleared).
    public func update(size: CGSize, cornerRadius: CGFloat, isDark: Bool, tint: Pumodizud, animateImageChange: Bool = false, updateFrame: ((UIView, CGRect) -> Void)? = nil) {
        let setFrame: (UIView, CGRect) -> Void = updateFrame ?? { view, frame in
            view.frame = frame
        }
        setFrame(self.contentView, CGRect(origin: CGPoint(), size: size))
        if Velalu.telenokSolid {
            // Telenok style preview (TELENOK_STYLE=1): a solid soft plate instead of the captured glass.
            self.imageView.isHidden = true
            let color: UIColor
            switch tint {
            case .panel:
                color = Velalu.telenokPanelColor(isDark: isDark)
            case let .color(value):
                var alpha: CGFloat = 0.0
                value.getRed(nil, green: nil, blue: nil, alpha: &alpha)
                color = value.withAlphaComponent(max(alpha, 0.85))
            case .media:
                color = UIColor(white: 0.0, alpha: 0.45)
            }
            self.contentView.backgroundColor = color
            self.contentView.layer.cornerRadius = cornerRadius
            self.contentView.layer.cornerCurve = .continuous
            return
        }
        guard let (image, margins) = Dabebad.shared.image(size: size, cornerRadius: cornerRadius, isDark: isDark, tint: tint) else {
            self.imageView.image = nil
            return
        }
        if self.imageView.image !== image {
            if animateImageChange && self.imageView.image != nil {
                let fade = CATransition()
                fade.type = .fade
                fade.duration = 0.2
                self.imageView.layer.add(fade, forKey: "contents")
            }
            self.imageView.image = image
        }
        setFrame(self.imageView, CGRect(x: -margins.left, y: -margins.top, width: size.width + margins.left + margins.right, height: size.height + margins.top + margins.bottom))
    }
}

/// Decoded assets and the images made from them, per asset, mode, tint, scale and (for a shape narrower than its
/// asset's ends) width. Main thread.
private final class Dabebad {
    static let shared = Dabebad()

    private struct ImageKey: Hashable {
        var name: String
        var tint: [Int]
        var scale: Int
        var cutWidth: Int?
        var cutHeight: Int?
    }

    private var assets: [String: Zegalo] = [:]
    private var images: [ImageKey: (UIImage, UIEdgeInsets)] = [:]

    private var missingAssets = Set<String>()

    /// `optional` assets (a captured tint not captured for every shape) may be absent.
    private func asset(name: String, optional: Bool = false) -> Zegalo? {
        if let current = self.assets[name] {
            return current
        }
        if self.missingAssets.contains(name) {
            return nil
        }
        guard let path = getAppBundle().path(forResource: name, ofType: "bin"), let data = try? Data(contentsOf: URL(fileURLWithPath: path)), let asset = Zegalo(data: data) else {
            // In the app a missing asset is a packaging error; a unit test's process has no app bundle to find it in,
            // and draws no glass.
            if !optional && getAppBundle().bundleURL.pathExtension == "app" {
                assertionFailure("\(tlkLit("lbahsctyco4isxydvfoykkvfl5jpz3jlvv7q"))\(name)")
            }
            self.missingAssets.insert(name)
            return nil
        }
        self.assets[name] = asset
        return asset
    }

    func image(size: CGSize, cornerRadius: CGFloat, isDark: Bool, tint: Pumodizud) -> (UIImage, UIEdgeInsets)? {
        assert(Thread.isMainThread)
        guard size.width > 0.0, size.height > 0.0 else {
            return nil
        }
        let isMedia = tint == .media
        let choice = staticGlassAssetChoice(size: size, cornerRadius: cornerRadius, isMedia: isMedia)
        var name = "static-glass-\(choice.shape.rawValue)-\(isMedia ? "media" : (isDark ? "dark" : "light"))"
        var tint = tint
        // A tint captured for this shape is drawn as captured, untinted.
        if case let .color(color) = tint, let capturedTint = staticGlassCapturedTint(color: color, isDark: isDark), self.asset(name: "static-glass-\(choice.shape.rawValue)-\(capturedTint)", optional: true) != nil {
            name = "static-glass-\(choice.shape.rawValue)-\(capturedTint)"
            tint = .panel
        }
        guard let asset = self.asset(name: name) else {
            return nil
        }
        // Asset pixels per point of the image.
        let imageScale = CGFloat(asset.scale) / choice.scale

        var tintComponents: (r: CGFloat, g: CGFloat, b: CGFloat, a: CGFloat)?
        if case let .color(color) = tint {
            var r: CGFloat = 0.0, g: CGFloat = 0.0, b: CGFloat = 0.0, a: CGFloat = 0.0
            if color.getRed(&r, green: &g, blue: &b, alpha: &a) {
                tintComponents = (r, g, b, a)
            }
        }

        // A shape shorter along an axis than the asset's ends is cut from them along it, across columns or rows.
        let stretchesVertically = asset.capInsets.top > 0.0 || asset.capInsets.bottom > 0.0
        let stretchesHorizontally = asset.capInsets.left > 0.0 || asset.capInsets.right > 0.0
        let cut = staticGlassCutLengths(size: size, imageScale: imageScale, assetFrame: asset.frame, stretchesHorizontally: stretchesHorizontally, stretchesVertically: stretchesVertically, scale: asset.scale)

        let key = ImageKey(name: name, tint: tintComponents.flatMap { [$0.r, $0.g, $0.b, $0.a].map { Int(($0 * 255.0).rounded()) } } ?? [], scale: Int((choice.scale * 1000.0).rounded()), cutWidth: cut.width, cutHeight: cut.height)
        if let current = self.images[key] {
            return current
        }

        var width = asset.width
        var height = asset.height
        var frame = asset.frame
        var pixels = asset.pixels
        if let cutWidth = cut.width {
            (width, height, frame, pixels) = staticGlassCutPixels(pixels, width: width, height: height, frame: frame, vertical: false, shapeLength: cutWidth)
        }
        if let cutHeight = cut.height {
            (width, height, frame, pixels) = staticGlassCutPixels(pixels, width: width, height: height, frame: frame, vertical: true, shapeLength: cutHeight)
        }
        if let tintComponents {
            pixels = staticGlassTinted(pixels: pixels, width: width, height: height, frame: frame, scale: asset.scale, outset: staticGlassTintOutset(isDark: isDark), tint: tintComponents)
        }
        guard let provider = CGDataProvider(data: pixels as CFData), let colorSpace = CGColorSpace(name: CGColorSpace.sRGB), let cgImage = CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: width * 4, space: colorSpace, bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue), provider: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent) else {
            return nil
        }
        var image = UIImage(cgImage: cgImage, scale: imageScale, orientation: .up)
        var capInsets = asset.capInsets
        if cut.width != nil {
            capInsets.left = 0.0
            capInsets.right = 0.0
        }
        if cut.height != nil {
            capInsets.top = 0.0
            capInsets.bottom = 0.0
        }
        if capInsets != UIEdgeInsets() {
            image = image.resizableImage(withCapInsets: UIEdgeInsets(top: capInsets.top / imageScale, left: capInsets.left / imageScale, bottom: capInsets.bottom / imageScale, right: capInsets.right / imageScale), resizingMode: .stretch)
        }
        let margins = UIEdgeInsets(top: frame.minY / imageScale, left: frame.minX / imageScale, bottom: (CGFloat(height) - frame.maxY) / imageScale, right: (CGFloat(width) - frame.maxX) / imageScale)
        self.images[key] = (image, margins)
        return (image, margins)
    }
}

/// A shape shorter along its run than its asset's ends, cut from them: the first end up to half the shape's length, the
/// second end from there (columns for a horizontal capsule, rows for a vertical one), the margins kept.
public func staticGlassCutPixels(_ pixels: Data, width: Int, height: Int, frame: CGRect, vertical: Bool, shapeLength: Int) -> (width: Int, height: Int, frame: CGRect, pixels: Data) {
    if vertical {
        let topRows = Int(frame.minY) + shapeLength / 2
        let bottomRows = shapeLength - shapeLength / 2 + (height - Int(frame.maxY))
        let rowBytes = width * 4
        var result = Data(count: (topRows + bottomRows) * rowBytes)
        result.withUnsafeMutableBytes { (target: UnsafeMutableRawBufferPointer) in
            pixels.withUnsafeBytes { (source: UnsafeRawBufferPointer) in
                target.baseAddress!.copyMemory(from: source.baseAddress!, byteCount: topRows * rowBytes)
                target.baseAddress!.advanced(by: topRows * rowBytes).copyMemory(from: source.baseAddress!.advanced(by: (height - bottomRows) * rowBytes), byteCount: bottomRows * rowBytes)
            }
        }
        return (width, topRows + bottomRows, CGRect(x: frame.minX, y: frame.minY, width: frame.width, height: CGFloat(shapeLength)), result)
    } else {
        let leftColumns = Int(frame.minX) + shapeLength / 2
        let rightColumns = shapeLength - shapeLength / 2 + (width - Int(frame.maxX))
        let resultWidth = leftColumns + rightColumns
        var result = Data(count: resultWidth * height * 4)
        result.withUnsafeMutableBytes { (target: UnsafeMutableRawBufferPointer) in
            pixels.withUnsafeBytes { (source: UnsafeRawBufferPointer) in
                for y in 0 ..< height {
                    let sourceRow = source.baseAddress!.advanced(by: y * width * 4)
                    let targetRow = target.baseAddress!.advanced(by: y * resultWidth * 4)
                    targetRow.copyMemory(from: sourceRow, byteCount: leftColumns * 4)
                    targetRow.advanced(by: leftColumns * 4).copyMemory(from: sourceRow.advanced(by: (width - rightColumns) * 4), byteCount: rightColumns * 4)
                }
            }
        }
        return (resultWidth, height, CGRect(x: frame.minX, y: frame.minY, width: CGFloat(shapeLength), height: frame.height), result)
    }
}

/// The tint laid over the shape (reaching `outset` points past it, anti-aliased), lightening toward its edge as tinted
/// glass does. Per pixel: no allocation, and nothing but a read outside the shape.
private func staticGlassTinted(pixels: Data, width: Int, height: Int, frame: CGRect, scale: Int, outset: CGFloat, tint: (r: CGFloat, g: CGFloat, b: CGFloat, a: CGFloat)) -> Data {
    let outsetPixels = outset * CGFloat(scale)
    // Rim distances are measured at the captures' 3x.
    let rimScale = 3.0 / CGFloat(scale)
    // The glass's own outline (continuous corners, not a stadium's arcs), filled anti-aliased.
    var coverageMap = [UInt8](repeating: 0, count: width * height)
    coverageMap.withUnsafeMutableBytes { buffer in
        guard let context = CGContext(data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue) else {
            return
        }
        // Bitmap contexts count rows from the bottom.
        let shape = CGRect(x: frame.minX, y: CGFloat(height) - frame.maxY, width: frame.width, height: frame.height).insetBy(dx: -outsetPixels, dy: -outsetPixels)
        context.setFillColor(gray: 1.0, alpha: 1.0)
        context.addPath(UIBezierPath(roundedRect: shape, cornerRadius: min(shape.width, shape.height) * 0.5).cgPath)
        context.fillPath()
    }
    let tintValues = (r: tint.r * 255.0, g: tint.g * 255.0, b: tint.b * 255.0)
    var result = pixels
    result.withUnsafeMutableBytes { (target: UnsafeMutableRawBufferPointer) in
        guard let bytes = target.baseAddress?.assumingMemoryBound(to: UInt8.self) else {
            return
        }
        coverageMap.withUnsafeBufferPointer { coverageBuffer in
            for y in 0 ..< height {
                for x in 0 ..< width {
                    let index = y * width + x
                    let coverage = CGFloat(coverageBuffer[index]) / 255.0
                    if coverage <= 0.0 {
                        continue
                    }
                    let (distance, normalY) = staticGlassCapsuleDistanceAndNormal(CGPoint(x: CGFloat(x) + 0.5, y: CGFloat(y) + 0.5), frame: frame)
                    let t = tint.a * coverage
                    // The edge lightens where it faces up or down; the part past the frame is a shade darker.
                    let gain = distance < 0.0 ? -0.08 : staticGlassTintRimGain(distance: distance * rimScale) * coverage * normalY * normalY
                    let p = bytes.advanced(by: index * 4)
                    let r = CGFloat(p[0]) * (1.0 - t) + t * tintValues.r
                    let g = CGFloat(p[1]) * (1.0 - t) + t * tintValues.g
                    let b = CGFloat(p[2]) * (1.0 - t) + t * tintValues.b
                    let a = 255.0 - (255.0 - CGFloat(p[3])) * (1.0 - t)
                    p[0] = UInt8(max(0.0, min(255.0, (r.rounded() * (1.0 + gain)).rounded())))
                    p[1] = UInt8(max(0.0, min(255.0, (g.rounded() * (1.0 + gain)).rounded())))
                    p[2] = UInt8(max(0.0, min(255.0, (b.rounded() * (1.0 + gain)).rounded())))
                    p[3] = UInt8(max(0.0, min(255.0, a.rounded())))
                }
            }
        }
    }
    return result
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
