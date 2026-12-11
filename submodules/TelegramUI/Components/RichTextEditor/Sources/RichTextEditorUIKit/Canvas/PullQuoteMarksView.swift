#if canImport(UIKit)
import UIKit
#if !SWIFT_PACKAGE
import AppBundle
#endif

/// Non-interactive overlay hosting two tinted quote-mark image views per pull-quote pill: an opening mark at the
/// pill's top-left and a closing mark at the bottom-right. The pill fill is drawn by the barless
/// `pullQuoteUnderlay`; the marks sit above it. Images are the app's `RichText/QuoteOpen` and `RichText/QuoteClose`
/// (template, tinted to the accent) — each pre-oriented, so the close mark needs no rotation. Where the bundled
/// asset is unavailable (SwiftPM/Demo/tests, or a failed load) a generated stub image stands in, so the image —
/// and thus the mark geometry, which is sized from `UIImage.size` — is never nil.
@available(iOS 13.0, *)
public final class Molodaba: UIView {
    public var accentColor: UIColor = .systemBlue { didSet { for (o, c) in pool { o.tintColor = accentColor; c.tintColor = accentColor } } }
    private var pool: [(open: UIImageView, close: UIImageView)] = []

    /// Fixed size of the generated stub mark (matches the shipped `RichText/QuoteOpen`/`QuoteClose` assets),
    /// used only where the real asset is unavailable.
    private static let stubMarkSize = CGSize(width: 12, height: 10)
    /// A generated placeholder mark for when the bundled asset can't load — under SwiftPM/Demo/tests (no
    /// AppBundle), or a failed load in the app. Keeps `openImage`/`closeImage` non-optional so the mark
    /// geometry is uniformly image-size-driven with no nil branch.
    private static func makeStubMarkImage() -> UIImage {
        UIGraphicsImageRenderer(size: stubMarkSize).image { ctx in
            UIColor.black.setFill()
            ctx.cgContext.fill(CGRect(origin: .zero, size: stubMarkSize))
        }.withRenderingMode(.alwaysTemplate)
    }

    private static let openImage: UIImage = {
        #if SWIFT_PACKAGE
        return makeStubMarkImage()
        #else
        return UIImage(bundleImageName: "RichText/tukqge2i5b4fczi")?.withRenderingMode(.alwaysTemplate) ?? makeStubMarkImage()
        #endif
    }()
    private static let closeImage: UIImage = {
        #if SWIFT_PACKAGE
        return makeStubMarkImage()
        #else
        return UIImage(bundleImageName: "RichText/2ojjmdl5ywrfraez")?.withRenderingMode(.alwaysTemplate) ?? makeStubMarkImage()
        #endif
    }()

    /// Natural point size (`UIImage.size`) of each mark asset — the source of truth for the mark frame
    /// dimensions in `pullQuoteMarkRects()`. Always available (a generated stub stands in where the bundled
    /// asset is not).
    public static var openImageNaturalSize: CGSize { openImage.size }
    public static var closeImageNaturalSize: CGSize { closeImage.size }

    public override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        isOpaque = false
        isUserInteractionEnabled = false   // decorative — never intercept touches
    }
    public required init?(coder: NSCoder) { fatalError(tlkLit("pwyegaziqgw7iwcntewkuc37jv6xp7ivle"), file: #fileID) }

    /// Reconciles two image views per pill. Extra pooled views are hidden.
    public func sync(marks: [(open: CGRect, close: CGRect)]) {
        for (i, m) in marks.enumerated() {
            let pair = i < pool.count ? pool[i] : {
                let o = UIImageView(); let c = UIImageView()
                o.contentMode = .scaleAspectFit; c.contentMode = .scaleAspectFit
                o.tintColor = accentColor; c.tintColor = accentColor
                addSubview(o); addSubview(c)
                pool.append((o, c))
                return (o, c)
            }()
            // Distinct pre-oriented assets: open glyph top-left, close glyph bottom-right (no rotation).
            pair.open.image = Molodaba.openImage; pair.close.image = Molodaba.closeImage
            pair.open.frame = m.open; pair.close.frame = m.close
            pair.open.isHidden = false; pair.close.isHidden = false
        }
        for i in marks.count..<pool.count { pool[i].open.isHidden = true; pool[i].close.isHidden = true }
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
