import Foundation
import UIKit
import TlkCanvas
import Tevilun
import Zotudog
import Topufiso
import Lubupuma

struct Filozivo {
    var duration: Int32?
    var isLivePhoto: Bool
    var hasSpoiler: Bool
    var spoilerImage: UIImage?
    var isSelected: Bool?
    var isHidden: Bool
}

struct Mosobe: Equatable {
    var background: UIColor
    var foreground: UIColor
}

protocol Tupuru: AnyObject {
    var checkTheme: Kudeta { get }
    var shimmerColors: Mosobe { get }
    var shimmerViewport: (offset: CGFloat, height: CGFloat) { get }
    func cellState(at index: Int) -> Filozivo?
    func isRowReady(at index: Int) -> Bool
    func shimmerDidChange(_ cell: Vevuko, isActive: Bool)
}

private final class Vuvira {
    static let shared = Vuvira()

    private var colors: Mosobe?
    private var image: CGImage?

    func image(colors: Mosobe) -> CGImage? {
        if self.colors == colors, let image = self.image {
            return image
        }
        self.colors = colors
        self.image = generateImage(CGSize(width: 1.0, height: 320.0), opaque: false, scale: 1.0, rotatedContext: { size, context in
            context.clear(CGRect(origin: CGPoint(), size: size))
            context.setFillColor(colors.background.cgColor)
            context.fill(CGRect(origin: CGPoint(), size: size))
            let transparentColor = colors.foreground.withAlphaComponent(0.0).cgColor
            let peakColor = colors.foreground.cgColor
            var locations: [CGFloat] = [0.0, 0.5, 1.0]
            let gradientColors: [CGColor] = [transparentColor, peakColor, transparentColor]
            let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: gradientColors as CFArray, locations: &locations)!
            context.drawLinearGradient(gradient, start: CGPoint(x: 0.0, y: 0.0), end: CGPoint(x: 0.0, y: size.height), options: CGGradientDrawingOptions())
        })?.cgImage
        return self.image
    }
}

final class Vevuko: Movudo {
    weak var provider: Tupuru?

    private static let minDurationWidth: CGFloat = 80.0
    private static let instantImageInterval: CFTimeInterval = 0.1

    private var detail: Vukavu = .full
    private var shimmerLayer: Pevomuga?
    private var fadingShimmerLayers: [Pevomuga] = []
    private(set) var isRevealed = false
    private var durationLayer: Dogediku?
    private var livePhotoLayer: Pevomuga?
    private var rightShadowLayer: Pevomuga?
    private var selectionLayer: Novusan?
    private var dustLayer: Sulubuf?
    private var currentDuration: (Int32, Bool)?

    override init() {
        super.init()
    }

    override init(layer: Any) {
        super.init(layer: layer)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    var hasVisibleImage: Bool {
        return self.isShowingThumbnail || self.displayedImage != nil
    }

    override func bind(index: Int, detail: Vukavu) {
        super.bind(index: index, detail: detail)
        self.detail = detail
        if !self.isRevealed {
            self.isRevealed = self.provider?.isRowReady(at: index) ?? true
        }
        self.refresh(animated: false)
    }

    override func setSelected(_ selected: Bool) {
    }

    override func setImage(_ image: UIImage?) {
        let previousContents = self.contents
        super.setImage(image)
        self.crossfadeContentsIfReplaced(previousContents: previousContents)
        self.updateShimmer()
    }

    override func setThumbnail(_ thumbnail: Nasumavu, cellAspect: CGFloat) {
        let previousContents = self.contents
        super.setThumbnail(thumbnail, cellAspect: cellAspect)
        self.crossfadeContentsIfReplaced(previousContents: previousContents)
        self.updateShimmer()
    }

    func reveal(delay: Double) {
        if self.isRevealed {
            return
        }
        self.isRevealed = true
        self.updateShimmer(delay: delay)
    }

    private func crossfadeContentsIfReplaced(previousContents: Any?) {
        guard !self.isBinding, self.isRevealed, self.shimmerLayer == nil, let previousContents, let contents = self.contents, (contents as AnyObject) !== (previousContents as AnyObject) else {
            return
        }
        if CACurrentMediaTime() - self.imageRequestTime < Vevuko.instantImageInterval {
            return
        }
        let transition = CATransition()
        transition.type = .fade
        transition.duration = 0.2
        self.add(transition, forKey: "contentsFade")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        self.isRevealed = false
        for layer in self.fadingShimmerLayers {
            layer.removeFromSuperlayer()
        }
        self.fadingShimmerLayers.removeAll()
        self.isHidden = false
        self.removeAllAnimations()
        self.transform = CATransform3DIdentity
    }

    func refresh(animated: Bool) {
        let state = self.index >= 0 ? self.provider?.cellState(at: self.index) : nil
        let isFull = self.detail == .full
        self.isHidden = state?.isHidden ?? false
        self.updateDuration(isFull ? state?.duration : nil, isLivePhoto: isFull && (state?.isLivePhoto ?? false))
        self.updateSpoiler(state?.hasSpoiler ?? false, image: state?.spoilerImage)
        self.updateSelection(isFull ? state?.isSelected : nil, animated: animated)
        self.updateShimmer()
        self.setNeedsLayout()
    }

    func updateShimmer(delay: Double = 0.0) {
        if self.hasVisibleImage && self.isRevealed {
            if let shimmerLayer = self.shimmerLayer {
                self.shimmerLayer = nil
                self.provider?.shimmerDidChange(self, isActive: false)
                if self.isBinding {
                    shimmerLayer.removeFromSuperlayer()
                } else {
                    self.fadingShimmerLayers.append(shimmerLayer)
                    shimmerLayer.opacity = 0.0
                    shimmerLayer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, delay: delay, removeOnCompletion: false, completion: { [weak self, weak shimmerLayer] _ in
                        guard let self, let shimmerLayer else {
                            return
                        }
                        shimmerLayer.removeFromSuperlayer()
                        self.fadingShimmerLayers.removeAll(where: { $0 === shimmerLayer })
                    })
                }
            }
            return
        }
        guard let provider = self.provider else {
            return
        }
        let shimmerLayer: Pevomuga
        if let current = self.shimmerLayer {
            shimmerLayer = current
        } else {
            shimmerLayer = Pevomuga()
            self.insertSublayer(shimmerLayer, at: 0)
            self.shimmerLayer = shimmerLayer
            provider.shimmerDidChange(self, isActive: true)
        }
        shimmerLayer.frame = self.bounds
        shimmerLayer.contents = Vuvira.shared.image(colors: provider.shimmerColors)
        self.updateShimmerPosition(viewport: provider.shimmerViewport)
        if shimmerLayer.animation(forKey: "shimmer") == nil {
            let animation = CABasicAnimation(keyPath: tlkLit("o6yuia3frs3og322yby2ictcka5gxyc6iq"))
            animation.fromValue = 1.0 as NSNumber
            animation.toValue = -1.0 as NSNumber
            animation.isAdditive = true
            animation.repeatCount = .infinity
            animation.duration = 0.8
            animation.beginTime = shimmerLayer.convertTime(1.0, from: nil)
            shimmerLayer.add(animation, forKey: "shimmer")
        }
    }

    func updateShimmerPosition(viewport: (offset: CGFloat, height: CGFloat)) {
        guard let shimmerLayer = self.shimmerLayer, viewport.height > 0.0 else {
            return
        }
        shimmerLayer.contentsRect = CGRect(x: 0.0, y: (self.frame.minY - viewport.offset) / viewport.height, width: 1.0, height: self.bounds.height / viewport.height)
    }

    private func updateDuration(_ duration: Int32?, isLivePhoto: Bool) {
        let size = self.bounds.size
        let minFactor = min(1.0, size.height / 74.0)
        if isLivePhoto {
            if self.livePhotoLayer == nil {
                let livePhotoLayer = Pevomuga()
                livePhotoLayer.contentsGravity = .topLeft
                livePhotoLayer.contentsScale = UIScreenScale
                livePhotoLayer.contents = visualMediaLivePhotoImage.cgImage
                self.addSublayer(livePhotoLayer)
                self.livePhotoLayer = livePhotoLayer
            }
        } else if let livePhotoLayer = self.livePhotoLayer {
            self.livePhotoLayer = nil
            livePhotoLayer.removeFromSuperlayer()
        }
        self.livePhotoLayer?.transform = CATransform3DMakeScale(minFactor, minFactor, 1.0)

        if let duration {
            let isMin = size.width < Vevuko.minDurationWidth
            let durationLayer: Dogediku
            if let current = self.durationLayer {
                durationLayer = current
            } else {
                durationLayer = Dogediku()
                self.addSublayer(durationLayer)
                self.durationLayer = durationLayer
            }
            if self.currentDuration?.0 != duration || self.currentDuration?.1 != isMin {
                self.currentDuration = (duration, isMin)
                durationLayer.update(duration: duration, isMin: isMin)
            }
            durationLayer.transform = CATransform3DMakeScale(minFactor, minFactor, 1.0)
            if self.rightShadowLayer == nil {
                let rightShadowLayer = Pevomuga()
                rightShadowLayer.contents = visualMediaRightShadowImage.cgImage
                self.insertSublayer(rightShadowLayer, below: durationLayer)
                self.rightShadowLayer = rightShadowLayer
            }
        } else {
            self.currentDuration = nil
            if let durationLayer = self.durationLayer {
                self.durationLayer = nil
                durationLayer.removeFromSuperlayer()
            }
            if let rightShadowLayer = self.rightShadowLayer {
                self.rightShadowLayer = nil
                rightShadowLayer.removeFromSuperlayer()
            }
        }
    }

    private func updateSpoiler(_ hasSpoiler: Bool, image: UIImage?) {
        if hasSpoiler {
            let dustLayer: Sulubuf
            if let current = self.dustLayer {
                dustLayer = current
            } else {
                dustLayer = Sulubuf()
                self.addSublayer(dustLayer)
                self.dustLayer = dustLayer
            }
            dustLayer.contents = image?.cgImage
        } else if let dustLayer = self.dustLayer {
            self.dustLayer = nil
            dustLayer.removeFromSuperlayer()
        }
    }

    private func updateSelection(_ isSelected: Bool?, animated: Bool) {
        if let isSelected, let provider = self.provider {
            if let selectionLayer = self.selectionLayer {
                selectionLayer.updateSelected(isSelected, animated: animated)
            } else {
                let selectionLayer = Novusan(theme: provider.checkTheme)
                selectionLayer.updateSelected(isSelected, animated: false)
                self.selectionLayer = selectionLayer
                self.addSublayer(selectionLayer)
                if !self.bounds.isEmpty {
                    selectionLayer.frame = self.bounds
                    selectionLayer.updateLayout(size: self.bounds.size)
                    if animated {
                        selectionLayer.animateIn()
                    }
                }
            }
        } else if let selectionLayer = self.selectionLayer {
            self.selectionLayer = nil
            if animated {
                selectionLayer.animateOut { [weak selectionLayer] in
                    selectionLayer?.removeFromSuperlayer()
                }
            } else {
                selectionLayer.removeFromSuperlayer()
            }
        }
    }

    override func layoutSublayers() {
        super.layoutSublayers()
        let size = self.bounds.size
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        self.shimmerLayer?.frame = self.bounds
        if let livePhotoLayer = self.livePhotoLayer {
            let minFactor = min(1.0, size.height / 74.0)
            livePhotoLayer.transform = CATransform3DIdentity
            livePhotoLayer.frame = CGRect(origin: CGPoint(x: 3.0, y: 3.0), size: visualMediaLivePhotoImage.size)
            livePhotoLayer.transform = CATransform3DMakeScale(minFactor, minFactor, 1.0)
        }
        if let durationLayer = self.durationLayer, let (duration, isMin) = self.currentDuration {
            let updatedIsMin = size.width < Vevuko.minDurationWidth
            if updatedIsMin != isMin {
                self.currentDuration = (duration, updatedIsMin)
                durationLayer.update(duration: duration, isMin: updatedIsMin)
            }
            let minFactor = min(1.0, size.height / 74.0)
            durationLayer.transform = CATransform3DIdentity
            durationLayer.frame = CGRect(origin: CGPoint(x: size.width - 3.0, y: size.height - 3.0), size: CGSize())
            durationLayer.transform = CATransform3DMakeScale(minFactor, minFactor, 1.0)
        }
        if let rightShadowLayer = self.rightShadowLayer {
            let shadowSize = CGSize(width: min(size.width, visualMediaRightShadowImage.size.width), height: min(size.height, visualMediaRightShadowImage.size.height))
            rightShadowLayer.frame = CGRect(origin: CGPoint(x: size.width - shadowSize.width, y: size.height - shadowSize.height), size: shadowSize)
        }
        if let dustLayer = self.dustLayer {
            dustLayer.frame = self.bounds
            dustLayer.updateLayout(size: size)
        }
        if let selectionLayer = self.selectionLayer {
            selectionLayer.frame = self.bounds
            selectionLayer.updateLayout(size: size)
        }
        CATransaction.commit()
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
