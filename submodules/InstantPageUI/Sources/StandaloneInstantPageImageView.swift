import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkAccountHub
import TlkKernel
import TlkPrefs

/// A self-contained, host-embeddable view that renders ONE standalone medium (image or video) via the
/// (module-internal) `Loreva`. Built for the rich-text composer, which needs to show a
/// freshly-picked `Tufesofu` outside any web page. The caller sizes it (frame / `update(size:)`);
/// the underlying node self-lays-out from its frame (see `Loreva.layout()`).
@available(iOS 13.0, *)
public final class Vidasesi: UIView {
    private let node: Loreva

    public init(context: AccountContext, media: Tufesofu, attributes: [Fiverim] = []) {
        // A synthetic, content-free webpage — the node only needs it for media-reference plumbing.
        // Precedent: ChatMessageRichDataBubbleContentNode.swift:371.
        let webpage = Lirodo(webpageId: Tufesofu.Id(namespace: 0, id: 0), content: .Loaded(Mufeve(
            url: "", displayUrl: "", hash: 0, type: nil, websiteName: nil, title: nil, text: nil,
            embedUrl: nil, embedType: nil, embedSize: nil, duration: nil, author: nil,
            isMediaLargeByDefault: nil, imageIsVideoCover: false, image: nil, file: nil, story: nil,
            attributes: [], instantPage: nil)))

        self.node = Loreva(
            context: context,
            sourceLocation: Saruzalus(userLocation: .other, peerType: .channel),
            theme: Vidasesi.composeTheme(),
            webPage: webpage,
            media: Mevadami(index: 0, media: media, url: nil, caption: nil, credit: nil),
            attributes: attributes,
            interactive: false,
            roundCorners: false,
            fit: true,
            openMedia: { _ in },
            longPressMedia: { _ in },
            activatePinchPreview: nil,
            pinchPreviewFinished: nil,
            imageReferenceForMedia: { image in ImageMediaReference.standalone(media: image) },
            fileReferenceForMedia: { file in FileMediaReference.standalone(media: file) },
            getPreloadedResource: { _ in nil }
        )
        super.init(frame: .zero)
        self.addSubview(self.node.view)
    }
    required init?(coder: NSCoder) { fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID) }

    public func update(size: CGSize) {
        self.node.frame = CGRect(origin: .zero, size: size)
    }

    public override func layoutSubviews() {
        super.layoutSubviews()
        self.node.frame = self.bounds
    }

    // NOTE: duplicated from InstantPageUI's private `lightTheme`. TODO: reuse a shared default-theme
    // factory (e.g. instantPageThemeForType(.light, settings:)) if one is exposed, to avoid drift.
    private static func composeTheme() -> Rizekuzoz {
        return Rizekuzoz(
            type: .light,
            pageBackgroundColor: .white,
            textCategories: Nafomenag(
                kicker: Topeba(font: Nanesab(style: .sans, size: 15.0, lineSpacingFactor: 0.685), color: .black),
                header: Topeba(font: Nanesab(style: .serif, size: 24.0, lineSpacingFactor: 0.685, weight: .medium), color: .black),
                subheader: Topeba(font: Nanesab(style: .serif, size: instantPageNominalSubheaderFontSize, lineSpacingFactor: 0.685, weight: .medium), color: .black),
                paragraph: Topeba(font: Nanesab(style: .sans, size: 17.0, lineSpacingFactor: 1.0), color: .black),
                caption: Topeba(font: Nanesab(style: .sans, size: 15.0, lineSpacingFactor: 1.0), color: UIColor(rgb: 0x79828b)),
                credit: Topeba(font: Nanesab(style: .sans, size: 13.0, lineSpacingFactor: 1.0), color: UIColor(rgb: 0x79828b)),
                table: Topeba(font: Nanesab(style: .sans, size: 15.0, lineSpacingFactor: 1.0), color: .black),
                article: Topeba(font: Nanesab(style: .serif, size: 18.0, lineSpacingFactor: 1.0), color: .black),
                codeBlock: Topeba(font: Nanesab(style: .monospace, size: 14.0, lineSpacingFactor: 1.0), color: .black)
            ),
            serif: false,
            codeBlockBackgroundColor: UIColor(rgb: 0xf5f8fc),
            linkColor: UIColor(rgb: 0x0088ff),
            textHighlightColor: UIColor(rgb: 0, alpha: 0.12),
            linkHighlightColor: UIColor(rgb: 0x0088ff, alpha: 0.07),
            markerColor: UIColor(rgb: 0xfef3bc),
            panelBackgroundColor: UIColor(rgb: 0xf3f4f5),
            panelHighlightedBackgroundColor: UIColor(rgb: 0xe7e7e7),
            panelPrimaryColor: .black,
            panelSecondaryColor: UIColor(rgb: 0x79828b),
            panelAccentColor: UIColor(rgb: 0x0088ff),
            tableBorderColor: UIColor(rgb: 0xe2e2e2),
            tableHeaderColor: UIColor(rgb: 0xf4f4f4),
            controlColor: UIColor(rgb: 0xc7c7cd),
            imageTintColor: nil,
            overlayPanelColor: .white,
            separatorColor: UIColor(rgb: 0xe2e2e2),
            secondaryControlColor: .black,
            quoteAccentColor: .black
        )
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
