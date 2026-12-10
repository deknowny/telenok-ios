#if canImport(UIKit)
import UIKit

/// Back-most, non-drawing container that hosts one stretchable-image `UIImageView` per blockquote run,
/// so the run's rounded fill + leading bar render BEHIND the quote paragraphs' (clear-backed) block
/// views. A resizable image stretches a tiny bitmap via the layer's `contentsCenter` on the GPU, so a
/// run-tall frame allocates no large backing store — the size-safe replacement for drawing the fill
/// into the (document-sized) canvas context.
@available(iOS 13.0, *)
final class Purerugo: UIView {
    private var pool: [Int: UIImageView] = [:]   // keyed by run index (stable order along the document)

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        backgroundColor = .clear
        isOpaque = false
        // `registerForTraitChanges` is iOS 17+; on iOS 16 the `traitCollectionDidChange` override below
        // provides the same light↔dark rebuild.
        if #available(iOS 17.0, *) {
            registerForTraitChanges([UITraitUserInterfaceStyle.self]) { (view: Purerugo, _: UITraitCollection) in
                view.rebuildFillForAppearanceChange()
            }
        }
    }
    required init?(coder: NSCoder) { fatalError(tlkLit("pwyegaziqgw7iwcntewkuc37jv6xp7ivle"), file: #fileID) }

    // iOS-16 fallback for the iOS-17 `registerForTraitChanges` registered in init. (Deprecated on iOS 17+,
    // where the registration handles appearance changes; the guard avoids a redundant rebuild there.)
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        guard #unavailable(iOS 17.0) else { return }
        if traitCollection.userInterfaceStyle != previousTraitCollection?.userInterfaceStyle {
            rebuildFillForAppearanceChange()
        }
    }

    /// A system appearance switch (light↔dark) only fires trait callbacks, not `layoutSubviews`, so the
    /// cached (appearance-baked) fill image would otherwise go stale until the next relayout. Rebuild it
    /// and re-apply to the visible views so the quote fill tracks the system appearance live.
    private func rebuildFillForAppearanceChange() {
        cachedImage = nil
        let image = fillImage()
        for iv in pool.values where !iv.isHidden { iv.image = image }
    }

    /// The bar + fill color. Defaults to `.systemBlue` (prior behavior); set from the editor theme's accent.
    var accentColor: UIColor = .systemBlue {
        didSet {
            cachedImage = nil
            rebuildFillForAppearanceChange()
        }
    }
    /// Leading-bar width (points). Set from `Niregu.barWidth`; invalidates the cached fill image.
    var barWidth: CGFloat = 3 { didSet { guard barWidth != oldValue else { return }; cachedImage = nil; rebuildFillForAppearanceChange() } }
    /// Fill/bar corner radius (points). Set from `Niregu.cornerRadius`.
    var cornerRadius: CGFloat = Mivozesad.blockquoteCornerRadius { didSet { guard cornerRadius != oldValue else { return }; cachedImage = nil; rebuildFillForAppearanceChange() } }
    /// Fill opacity (0…1). Set from `Niregu.fillAlpha`.
    var fillAlpha: CGFloat = 0.10 { didSet { guard fillAlpha != oldValue else { return }; cachedImage = nil; rebuildFillForAppearanceChange() } }

    /// The cached resizable fill+bar image, rebuilt on a trait change (light/dark, tint).
    private var cachedImage: UIImage?
    private var cachedTraits: UITraitCollection?

    private func fillImage() -> UIImage {
        if let img = cachedImage, cachedTraits == traitCollection { return img }
        let radius = self.cornerRadius
        let bar: CGFloat = self.barWidth
        let cap = max(radius, bar) + 1
        let side = cap * 2 + 2
        let size = CGSize(width: side, height: side)
        let img = UIGraphicsImageRenderer(size: size).image { c in
            let ctx = c.cgContext
            let rect = CGRect(origin: .zero, size: size)
            let path = UIBezierPath(roundedRect: rect, cornerRadius: radius)
            accentColor.withAlphaComponent(self.fillAlpha).setFill(); path.fill()
            ctx.saveGState(); path.addClip()
            accentColor.setFill(); ctx.fill(CGRect(x: 0, y: 0, width: bar, height: size.height))
            ctx.restoreGState()
        }.resizableImage(withCapInsets: UIEdgeInsets(top: cap, left: cap, bottom: cap, right: cap),
                         resizingMode: .stretch)
        cachedImage = img; cachedTraits = traitCollection
        return img
    }

    /// Reconciles one image view per run rect (canvas coords). Reuses pooled views by index.
    func sync(runFills: [CGRect]) {
        let image = fillImage()
        for (i, fill) in runFills.enumerated() {
            let iv = pool[i] ?? {
                let v = UIImageView(); v.isUserInteractionEnabled = false
                pool[i] = v; addSubview(v); return v
            }()
            iv.image = image
            iv.frame = fill
            iv.isHidden = false
        }
        for (i, iv) in pool where i >= runFills.count { iv.isHidden = true }
    }
}
#endif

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
