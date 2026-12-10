import Foundation
import UIKit
import TlkCanvas
import TlkLook
import Tevilun
import Lubupuma

struct Vukikul {
    var identifier: String
    var decorations: Pipitita
    var isHidden: Bool
    var fitAspect: CGFloat?

    init(identifier: String, decorations: Pipitita, isHidden: Bool, fitAspect: CGFloat? = nil) {
        self.identifier = identifier
        self.decorations = decorations
        self.isHidden = isHidden
        self.fitAspect = fitAspect
    }
}

protocol Gipize: AnyObject {
    var cellTheme: Totetudes { get }
    func cellState(at index: Int, isCompact: Bool) -> Vukikul?
    func fitBackground(identifier: String, image: () -> UIImage?) -> UIImage?
}

private let gridCellLeftShadowImage: UIImage? = {
    guard let baseImage = UIImage(bundleImageName: "Peer Info/irablu7hlhxebkyo3ghofsks") else {
        return nil
    }
    return generateImage(baseImage.size, rotatedContext: { size, context in
        context.clear(CGRect(origin: CGPoint(), size: size))
        context.translateBy(x: size.width / 2.0, y: size.height / 2.0)
        context.scaleBy(x: -1.0, y: -1.0)
        context.translateBy(x: -size.width / 2.0, y: -size.height / 2.0)
        UIGraphicsPushContext(context)
        baseImage.draw(in: CGRect(origin: CGPoint(), size: size))
        UIGraphicsPopContext()
    })
}()

private let gridCellRightShadowImage: UIImage? = {
    guard let baseImage = UIImage(bundleImageName: "Peer Info/irablu7hlhxebkyo3ghofsks") else {
        return nil
    }
    return generateImage(baseImage.size, rotatedContext: { size, context in
        context.clear(CGRect(origin: CGPoint(), size: size))
        UIGraphicsPushContext(context)
        baseImage.draw(in: CGRect(origin: CGPoint(), size: size))
        UIGraphicsPopContext()
    })
}()

private let gridCellFavoriteImage: UIImage? = generateTintedImage(image: UIImage(bundleImageName: "Media Grid/k6a5sxw2wz5oq"), color: .white)

private func gridCellTypeIconImage(_ icon: Lapazi) -> UIImage? {
    switch icon {
    case .video:
        return UIImage(bundleImageName: tlkLit("gnofmki6cakgakcske44xqhln374nwucrh3w6"))
    case .slomo:
        return UIImage(bundleImageName: tlkLit("gnofmki6cakgakcske44xqhln374nx4hql7w6"))
    case .timelapse:
        return UIImage(bundleImageName: tlkLit("2c6ydgzu4swvzli4ka2gbhf4vsqz7f2q46odu67uvw4q"))
    case .favorite:
        return gridCellFavoriteImage
    case .livePhoto:
        return UIImage(bundleImageName: "Chat/Message/qaeruat5z5tuaza")
    case .livePhotoOff:
        return UIImage(bundleImageName: "Chat/Message/jmyi2cor3tk56bruagfa")
    }
}

private let gridCellDraftLabelImages = Nivete(fontSize: 12.0, hasShadow: false)

private final class Nivete {
    static let shared = Nivete(fontSize: 11.0, hasShadow: true)

    private let fontSize: CGFloat
    private let hasShadow: Bool
    private var images: [String: UIImage] = [:]

    init(fontSize: CGFloat, hasShadow: Bool) {
        self.fontSize = fontSize
        self.hasShadow = hasShadow
    }

    func image(for text: String) -> UIImage? {
        if let image = self.images[text] {
            return image
        }
        let hasShadow = self.hasShadow
        let string = NSAttributedString(string: text, font: Font.semibold(self.fontSize), textColor: .white)
        let textSize = string.boundingRect(with: CGSize(width: 200.0, height: 100.0), options: .usesLineFragmentOrigin, context: nil).size
        let padding: CGFloat = 4.0
        let size = CGSize(width: ceil(textSize.width) + padding * 2.0, height: ceil(textSize.height) + padding * 2.0)
        let image = generateImage(size, rotatedContext: { size, context in
            context.clear(CGRect(origin: CGPoint(), size: size))
            if hasShadow {
                context.setShadow(offset: CGSize(), blur: 4.0, color: UIColor(white: 0.0, alpha: 0.4).cgColor)
            }
            UIGraphicsPushContext(context)
            string.draw(at: CGPoint(x: padding, y: padding))
            UIGraphicsPopContext()
        })
        if self.images.count > 512 {
            self.images.removeAll()
        }
        if let image {
            self.images[text] = image
        }
        return image
    }
}

private func gridCellImage(of contents: Any?) -> CGImage? {
    guard let contents else {
        return nil
    }
    let object = contents as CFTypeRef
    guard CFGetTypeID(object) == CGImage.typeID else {
        return nil
    }
    return (object as! CGImage)
}

private func gridCellVisibleImage(contents: Any?, contentsRect: CGRect) -> UIImage? {
    guard let image = gridCellImage(of: contents) else {
        return nil
    }
    if contentsRect == CGRect(x: 0.0, y: 0.0, width: 1.0, height: 1.0) {
        return UIImage(cgImage: image)
    }
    let cropRect = CGRect(x: contentsRect.minX * CGFloat(image.width), y: contentsRect.minY * CGFloat(image.height), width: contentsRect.width * CGFloat(image.width), height: contentsRect.height * CGFloat(image.height)).integral
    return image.cropping(to: cropRect).flatMap { UIImage(cgImage: $0) }
}

final class Segide: Movudo {
    static let checkSize = CGSize(width: 29.0, height: 29.0)
    static let durationPadding: CGFloat = 4.0

    weak var provider: Gipize?

    private(set) var identifier: String?
    private(set) var decorations: Pipitita = .none
    private var spoilerLayer: CALayer?
    private var leftShadowLayer: CALayer?
    private var rightShadowLayer: CALayer?
    private var typeIconLayer: CALayer?
    private var durationLayer: CALayer?
    private var checkLayer: Zefezosov?
    private var checkTheme: Kudeta?
    private var draftLabelLayer: CALayer?
    private(set) var fitAspect: CGFloat?
    private var fitBackgroundLayer: CALayer?
    private var fitImageLayer: CALayer?
    private var fitThumbnail: Nasumavu?

    override init() {
        super.init()
    }

    override init(layer: Any) {
        super.init(layer: layer)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    static func checkFrame(in bounds: CGRect) -> CGRect {
        return CGRect(origin: CGPoint(x: bounds.width - Segide.checkSize.width - 3.0, y: 3.0), size: Segide.checkSize)
    }

    override func bind(index: Int, detail: Vukavu) {
        super.bind(index: index, detail: detail)
        let state = self.provider?.cellState(at: index, isCompact: detail == .compact)
        self.apply(state, animated: false)
    }

    override func setSelected(_ selected: Bool) {
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        self.identifier = nil
        self.isHidden = false
        self.opacity = 1.0
        self.applyDecorations(.none, animated: false)
        self.fitThumbnail = nil
        self.fitImageLayer?.contents = nil
        self.fitBackgroundLayer?.contents = nil
    }

    func refresh(isCompact: Bool, animated: Bool) {
        guard self.index >= 0 else {
            return
        }
        let state = self.provider?.cellState(at: self.index, isCompact: isCompact)
        self.apply(state, animated: animated)
    }

    func apply(_ state: Vukikul?, animated: Bool) {
        guard let state else {
            self.identifier = nil
            self.isHidden = false
            self.applyDecorations(.none, animated: false)
            self.updateFitAspect(nil)
            return
        }
        let isSameItem = self.identifier == state.identifier
        let wasHidden = self.isHidden
        self.identifier = state.identifier
        self.isHidden = state.isHidden
        self.applyDecorations(state.decorations, animated: animated && isSameItem)
        if !isSameItem {
            self.fitBackgroundLayer?.contents = nil
        }
        self.updateFitAspect(state.fitAspect)
        if isSameItem && wasHidden && !state.isHidden {
            self.animateFadeIn(animateCheck: true)
        }
    }

    private func makeImageLayer(_ image: UIImage?) -> CALayer {
        let layer = CALayer()
        layer.actions = ["contents": NSNull(), "contentsRect": NSNull(), "contentsScale": NSNull(), "position": NSNull(), "bounds": NSNull(), "opacity": NSNull(), "hidden": NSNull()]
        layer.contents = image?.cgImage
        layer.contentsGravity = .center
        layer.contentsScale = image?.scale ?? UIScreenScale
        return layer
    }

    private func applyDecorations(_ decorations: Pipitita, animated: Bool) {
        let previous = self.decorations
        self.decorations = decorations

        if decorations.showsSpoilerBlur {
            if self.spoilerLayer == nil {
                let spoilerLayer = self.makeImageLayer(nil)
                spoilerLayer.contentsGravity = .resizeAspectFill
                spoilerLayer.masksToBounds = true
                self.insertSublayer(spoilerLayer, at: 0)
                self.spoilerLayer = spoilerLayer
            }
            if !previous.showsSpoilerBlur || self.spoilerLayer?.contents == nil {
                self.updateSpoilerContents()
            }
        } else if let spoilerLayer = self.spoilerLayer {
            self.spoilerLayer = nil
            spoilerLayer.removeFromSuperlayer()
        }

        let typeIconImage = decorations.typeIcon.flatMap { gridCellTypeIconImage($0) }
        if decorations.showsLeftShadow && typeIconImage != nil {
            if self.leftShadowLayer == nil {
                let layer = self.makeImageLayer(gridCellLeftShadowImage)
                layer.contentsGravity = .resize
                self.addSublayer(layer)
                self.leftShadowLayer = layer
            }
        } else if let layer = self.leftShadowLayer {
            self.leftShadowLayer = nil
            layer.removeFromSuperlayer()
        }

        if decorations.showsRightShadow {
            if self.rightShadowLayer == nil {
                let layer = self.makeImageLayer(gridCellRightShadowImage)
                layer.contentsGravity = .resize
                self.addSublayer(layer)
                self.rightShadowLayer = layer
            }
        } else if let layer = self.rightShadowLayer {
            self.rightShadowLayer = nil
            layer.removeFromSuperlayer()
        }

        if let typeIcon = decorations.typeIcon, let image = typeIconImage {
            if let layer = self.typeIconLayer {
                if previous.typeIcon != typeIcon {
                    layer.contents = image.cgImage
                    layer.contentsScale = image.scale
                }
            } else {
                let layer = self.makeImageLayer(image)
                self.addSublayer(layer)
                self.typeIconLayer = layer
            }
        } else if let layer = self.typeIconLayer {
            self.typeIconLayer = nil
            layer.removeFromSuperlayer()
        }

        if let durationText = decorations.durationText {
            let image = Nivete.shared.image(for: durationText)
            if let layer = self.durationLayer {
                if previous.durationText != durationText {
                    layer.contents = image?.cgImage
                    layer.contentsScale = image?.scale ?? UIScreenScale
                    layer.bounds = CGRect(origin: CGPoint(), size: image?.size ?? CGSize())
                }
            } else {
                let layer = self.makeImageLayer(image)
                layer.bounds = CGRect(origin: CGPoint(), size: image?.size ?? CGSize())
                self.addSublayer(layer)
                self.durationLayer = layer
            }
        } else if let layer = self.durationLayer {
            self.durationLayer = nil
            layer.removeFromSuperlayer()
        }

        if let draftLabel = decorations.draftLabel {
            let image = gridCellDraftLabelImages.image(for: draftLabel)
            if let layer = self.draftLabelLayer {
                if previous.draftLabel != draftLabel {
                    layer.contents = image?.cgImage
                    layer.contentsScale = image?.scale ?? UIScreenScale
                    layer.bounds = CGRect(origin: CGPoint(), size: image?.size ?? CGSize())
                }
            } else {
                let layer = self.makeImageLayer(image)
                layer.bounds = CGRect(origin: CGPoint(), size: image?.size ?? CGSize())
                self.addSublayer(layer)
                self.draftLabelLayer = layer
            }
        } else if let layer = self.draftLabelLayer {
            self.draftLabelLayer = nil
            layer.removeFromSuperlayer()
        }

        if let check = decorations.check, let theme = self.provider?.cellTheme {
            let checkTheme = Kudeta(theme: theme, style: .overlay)
            let checkLayer: Zefezosov
            var isNew = false
            if let current = self.checkLayer {
                checkLayer = current
                if self.checkTheme != checkTheme {
                    checkLayer.theme = checkTheme
                }
            } else {
                checkLayer = Zefezosov(theme: checkTheme)
                checkLayer.actions = ["position": NSNull(), "bounds": NSNull(), "opacity": NSNull(), "contents": NSNull(), "hidden": NSNull()]
                checkLayer.frame = Segide.checkFrame(in: self.bounds)
                self.addSublayer(checkLayer)
                self.checkLayer = checkLayer
                isNew = true
            }
            self.checkTheme = checkTheme
            if let number = check.number {
                checkLayer.content = .counter(number)
            }
            checkLayer.setSelected(check.isSelected, animated: animated && !isNew)
            if isNew {
                checkLayer.setNeedsDisplay()
            }
        } else if let layer = self.checkLayer {
            self.checkLayer = nil
            self.checkTheme = nil
            layer.removeFromSuperlayer()
        }

        if let checkLayer = self.checkLayer, checkLayer.superlayer === self, self.sublayers?.last !== checkLayer {
            checkLayer.removeFromSuperlayer()
            self.addSublayer(checkLayer)
        }

        self.setNeedsLayout()
    }

    override func layoutSublayers() {
        super.layoutSublayers()
        let bounds = self.bounds
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        self.spoilerLayer?.frame = bounds
        if let layer = self.leftShadowLayer, let image = gridCellLeftShadowImage {
            layer.frame = CGRect(x: 0.0, y: 0.0, width: min(image.size.width, bounds.width), height: image.size.height)
        }
        if let layer = self.rightShadowLayer, let image = gridCellRightShadowImage {
            let width = min(image.size.width, bounds.width)
            layer.frame = CGRect(x: bounds.width - width, y: bounds.height - image.size.height, width: width, height: image.size.height)
        }
        self.typeIconLayer?.frame = CGRect(x: 0.0, y: 1.0, width: 19.0, height: 19.0)
        if let layer = self.durationLayer {
            let size = layer.bounds.size
            let padding = Segide.durationPadding
            layer.frame = CGRect(origin: CGPoint(x: bounds.width - size.width + padding - 6.0, y: bounds.height - size.height + padding - 6.0), size: size)
        }
        if let layer = self.draftLabelLayer {
            let size = layer.bounds.size
            let padding = Segide.durationPadding
            layer.frame = CGRect(origin: CGPoint(x: 7.0 - padding, y: 5.0 - padding), size: size)
        }
        self.fitImageLayer?.frame = bounds
        if let layer = self.fitBackgroundLayer {
            layer.frame = Segide.fitBackgroundFrame(in: bounds)
        }
        if let checkLayer = self.checkLayer {
            let frame = Segide.checkFrame(in: bounds)
            if checkLayer.frame != frame {
                checkLayer.frame = frame
                checkLayer.setNeedsDisplay()
            }
        }
        CATransaction.commit()
    }

    override func setImage(_ image: UIImage?) {
        super.setImage(image)
        if self.spoilerLayer != nil {
            self.updateSpoilerContents()
        }
        if self.fitAspect != nil {
            if !self.isShowingThumbnail {
                self.fitThumbnail = nil
            }
            self.syncFitContents()
        }
    }

    override func setThumbnail(_ thumbnail: Nasumavu, cellAspect: CGFloat) {
        super.setThumbnail(thumbnail, cellAspect: cellAspect)
        if self.spoilerLayer != nil {
            self.updateSpoilerContents()
        }
        self.fitThumbnail = thumbnail
        if self.fitAspect != nil {
            self.syncFitContents()
        }
    }

    static func fitBackgroundFrame(in bounds: CGRect) -> CGRect {
        let height = floorToScreenPixels(bounds.height / 9.0 * 16.0)
        return CGRect(x: 0.0, y: floorToScreenPixels((bounds.height - height) / 2.0), width: bounds.width, height: height)
    }

    private func updateFitAspect(_ aspect: CGFloat?) {
        if self.fitAspect != aspect {
            self.fitAspect = aspect
            if aspect != nil {
                if self.fitBackgroundLayer == nil {
                    let backgroundLayer = self.makeImageLayer(nil)
                    backgroundLayer.contentsGravity = .resize
                    backgroundLayer.backgroundColor = self.provider?.cellTheme.list.mediaPlaceholderColor.cgColor
                    self.insertSublayer(backgroundLayer, at: 0)
                    self.fitBackgroundLayer = backgroundLayer
                    let imageLayer = self.makeImageLayer(nil)
                    imageLayer.contentsGravity = .resizeAspect
                    self.insertSublayer(imageLayer, above: backgroundLayer)
                    self.fitImageLayer = imageLayer
                    self.setNeedsLayout()
                }
            } else {
                self.fitBackgroundLayer?.removeFromSuperlayer()
                self.fitBackgroundLayer = nil
                self.fitImageLayer?.removeFromSuperlayer()
                self.fitImageLayer = nil
            }
        }
        if aspect != nil {
            self.syncFitContents()
        }
    }

    private func syncFitContents() {
        guard let imageLayer = self.fitImageLayer, let aspect = self.fitAspect else {
            return
        }
        imageLayer.contents = self.contents
        imageLayer.contentsScale = self.contentsScale
        if self.isShowingThumbnail, let thumbnail = self.fitThumbnail {
            imageLayer.contentsRect = thumbnail.contentsRect(fillingAspect: aspect)
        } else {
            imageLayer.contentsRect = self.contentsRect
        }
        if let identifier = self.identifier, let background = self.provider?.fitBackground(identifier: identifier, image: { self.fitBackgroundSource() }) {
            self.setFitBackground(background, identifier: identifier)
        }
    }

    private func fitBackgroundSource() -> UIImage? {
        if let image = self.displayedImage {
            return image
        }
        guard self.isShowingThumbnail, let thumbnail = self.fitThumbnail else {
            return nil
        }
        let rect = thumbnail.contentsRect
        let pixelRect = CGRect(x: rect.minX * CGFloat(thumbnail.image.width), y: rect.minY * CGFloat(thumbnail.image.height), width: rect.width * CGFloat(thumbnail.image.width), height: rect.height * CGFloat(thumbnail.image.height)).integral
        guard let cropped = thumbnail.image.cropping(to: pixelRect) else {
            return nil
        }
        return UIImage(cgImage: cropped)
    }

    func setFitBackground(_ image: UIImage, identifier: String) {
        guard self.identifier == identifier, let layer = self.fitBackgroundLayer else {
            return
        }
        if (layer.contents as AnyObject?) !== image.cgImage {
            layer.contents = image.cgImage
        }
    }

    private func updateSpoilerContents() {
        guard let spoilerLayer = self.spoilerLayer else {
            return
        }
        let source = self.transitionImage
        let blurred = source.flatMap { blurredImage($0) }
        spoilerLayer.contents = blurred?.cgImage
    }

    func animateFadeIn(animateCheck: Bool) {
        if animateCheck {
            self.checkLayer?.animateAlpha(from: 0.0, to: 1.0, duration: 0.3)
        }
        self.leftShadowLayer?.animateAlpha(from: 0.0, to: 1.0, duration: 0.3)
        self.rightShadowLayer?.animateAlpha(from: 0.0, to: 1.0, duration: 0.3)
        self.typeIconLayer?.animateAlpha(from: 0.0, to: 1.0, duration: 0.3)
        self.durationLayer?.animateAlpha(from: 0.0, to: 1.0, duration: 0.3)
        self.draftLabelLayer?.animateAlpha(from: 0.0, to: 1.0, duration: 0.3)
    }

    func makeSnapshotView(frame: CGRect) -> UIView {
        let view = UIView(frame: frame)
        view.clipsToBounds = true
        if let imageLayer = self.fitImageLayer, let backgroundLayer = self.fitBackgroundLayer {
            let backgroundView = UIView(frame: Segide.fitBackgroundFrame(in: view.bounds))
            backgroundView.backgroundColor = backgroundLayer.backgroundColor.flatMap { UIColor(cgColor: $0) }
            backgroundView.layer.contents = backgroundLayer.contents
            backgroundView.layer.contentsGravity = .resize
            view.addSubview(backgroundView)
            let imageView = UIView(frame: view.bounds)
            imageView.layer.contents = imageLayer.contents
            imageView.layer.contentsRect = imageLayer.contentsRect
            imageView.layer.contentsGravity = .resizeAspect
            imageView.layer.contentsScale = imageLayer.contentsScale
            view.addSubview(imageView)
            return view
        }
        view.layer.contents = self.contents
        view.layer.contentsRect = self.contentsRect
        view.layer.contentsGravity = self.contentsGravity
        view.layer.contentsScale = self.contentsScale
        if let spoilerLayer = self.spoilerLayer, let contents = spoilerLayer.contents {
            let blurView = UIView(frame: view.bounds)
            blurView.layer.contents = contents
            blurView.layer.contentsGravity = .resizeAspectFill
            blurView.clipsToBounds = true
            blurView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            view.addSubview(blurView)
        }
        return view
    }

    var transitionImage: UIImage? {
        if self.fitAspect != nil, let image = self.displayedImage, let backgroundImage = gridCellImage(of: self.fitBackgroundLayer?.contents) {
            let size = CGSize(width: self.bounds.width, height: self.bounds.height / 9.0 * 16.0)
            if size.width > 0.0, size.height > 0.0, let cgImage = image.cgImage {
                return generateImage(size, contextGenerator: { size, context in
                    context.draw(backgroundImage, in: CGRect(origin: CGPoint(), size: size))
                    let fittedSize = image.size.fitted(size)
                    context.draw(cgImage, in: CGRect(origin: CGPoint(x: (size.width - fittedSize.width) / 2.0, y: (size.height - fittedSize.height) / 2.0), size: fittedSize))
                })
            }
        }
        if let image = self.displayedImage {
            return image
        }
        return gridCellVisibleImage(contents: self.contents, contentsRect: self.contentsRect)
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
