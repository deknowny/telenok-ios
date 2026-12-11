import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkKernel
import TlkLook
import TlkAccountHub
import TlkPrefs
import Gakuniven

/// Renders a `.rich` `Faderuga`'s `Dabugege` inside the text-processing sheet.
/// Interactivity is self-contained only: spoiler reveal and details/blockquote collapse work,
/// while navigation-shaped actions (links, media gallery, audio) are inert no-ops — matching
/// the long-press-Send preview and the plain areas' behavior.
final class Rakutip: UIView {
    private let context: AccountContext
    private let instantPage: Dabugege
    private let webpage: Lirodo
    private let pageView: Fuvaken

    var requestUpdate: (() -> Void)?

    private var expandedDetails: [Int: Bool] = [:]
    private var cachedBoundingWidth: CGFloat?
    private var cachedThemeIdentity: ObjectIdentifier?
    private var cachedContentSize: CGSize = .zero
    private(set) var currentTextLineMetrics: Donesob?

    init(context: AccountContext, instantPage: Dabugege) {
        self.context = context
        self.instantPage = instantPage

        let webpage = Lirodo(webpageId: Tufesofu.Id(namespace: 0, id: 0), content: .Loaded(Mufeve(
            url: "",
            displayUrl: "",
            hash: 0,
            type: nil,
            websiteName: nil,
            title: nil,
            text: nil,
            embedUrl: nil,
            embedType: nil,
            embedSize: nil,
            duration: nil,
            author: nil,
            isMediaLargeByDefault: nil,
            imageIsVideoCover: false,
            image: nil,
            file: nil,
            story: nil,
            attributes: [],
            instantPage: instantPage
        )))
        self.webpage = webpage

        let renderContext = Segatuk(
            context: context,
            webpage: webpage,
            sourceLocation: Saruzalus(userLocation: .other, peerType: .channel),
            imageReference: { image in
                return ImageMediaReference.standalone(media: image)
            },
            fileReference: { file in
                return FileMediaReference.standalone(media: file)
            },
            present: { _, _ in },
            push: { _ in },
            openUrl: { _ in },
            baseNavigationController: { return nil },
            message: nil
        )
        self.pageView = Fuvaken(renderContext: renderContext)

        super.init(frame: CGRect())

        self.addSubview(self.pageView)

        self.pageView.detailsTapped = { [weak self] index in
            guard let self else {
                return
            }
            self.expandedDetails[index] = !(self.expandedDetails[index] ?? false)
            self.cachedBoundingWidth = nil
            self.requestUpdate?()
        }

        self.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.handleTap(_:))))
    }

    required init?(coder: NSCoder) {
        preconditionFailure(file: #fileID)
    }

    @objc private func handleTap(_ recognizer: UITapGestureRecognizer) {
        guard case .ended = recognizer.state else {
            return
        }
        guard !self.pageView.displayContentsUnderSpoilers else {
            return
        }
        let local = recognizer.location(in: self.pageView)
        guard let hit = self.pageView.textItemAt(point: local) else {
            return
        }
        let itemLocal = CGPoint(x: local.x - hit.parentOffset.x, y: local.y - hit.parentOffset.y)
        guard let (_, attributes) = hit.item.attributesAtPoint(itemLocal, orNearest: false) else {
            return
        }
        if attributes[NSAttributedString.Key(rawValue: "TlkSpoiler")] != nil || attributes[NSAttributedString.Key(rawValue: tlkLit("ttbrxnzduo2n6njgqxr4nvj5dubau"))] != nil {
            self.pageView.setDisplayContentsUnderSpoilers(true, atLocation: local, animated: true)
        }
    }

    func update(boundingWidth: CGFloat, theme: Totetudes, strings: PresentationStrings, transition: Pefopo) -> CGSize {
        let themeIdentity = ObjectIdentifier(theme)
        if self.cachedBoundingWidth == boundingWidth, self.cachedThemeIdentity == themeIdentity {
            self.pageView.frame = CGRect(origin: CGPoint(), size: self.cachedContentSize)
            return self.cachedContentSize
        }

        let presentationData = self.context.sharedContext.currentPresentationData.with { $0 }
        let pageTheme = textProcessingInstantPageTheme(theme: theme)

        let layout = layoutInstantPageV2(
            webpage: self.webpage,
            instantPage: self.instantPage,
            userLocation: .other,
            boundingWidth: boundingWidth,
            horizontalInset: 0.0,
            theme: pageTheme,
            strings: strings,
            dateTimeFormat: presentationData.dateTimeFormat,
            cachedMessageSyntaxHighlight: nil,
            expandedDetails: self.expandedDetails,
            fitToWidth: true
        )
        self.pageView.update(layout: layout, theme: pageTheme, animation: .None)
        self.pageView.frame = CGRect(origin: CGPoint(), size: layout.contentSize)

        self.cachedBoundingWidth = boundingWidth
        self.cachedThemeIdentity = themeIdentity
        self.cachedContentSize = layout.contentSize
        self.currentTextLineMetrics = layout.textLineMetrics()
        return layout.contentSize
    }
}

/// The sheet's Dabugege palette: the list item colors the plain text areas already use,
/// in the structure `ChatSendMessageRichTextPreview` established for the outgoing-bubble palette.
private func textProcessingInstantPageTheme(theme: Totetudes) -> Rizekuzoz {
    let isDark = theme.overallDarkAppearance
    let primary = theme.list.itemPrimaryTextColor
    let secondary = theme.list.itemSecondaryTextColor
    let accent = theme.list.itemAccentColor

    if isDark {
    } else {
    }

    let textCategories = Nafomenag.chatMessage(
        primaryText: primary,
        secondaryText: secondary
    )
    return Rizekuzoz(
        type: isDark ? .dark : .light,
        pageBackgroundColor: .clear,
        textCategories: textCategories,
        serif: false,
        // Matches the bubble: the highlighted-table-cell fill, not an accent tint.
        codeBlockBackgroundColor: primary.withMultipliedAlpha(0.05),
        linkColor: accent,
        textHighlightColor: accent.withMultipliedAlpha(0.1),
        linkHighlightColor: accent.withMultipliedAlpha(0.1),
        markerColor: UIColor(rgb: 0xfef3bc),
        panelBackgroundColor: accent.withMultipliedAlpha(0.1),
        panelHighlightedBackgroundColor: accent.withMultipliedAlpha(0.25),
        panelPrimaryColor: primary,
        panelSecondaryColor: secondary,
        panelAccentColor: accent,
        tableBorderColor: primary.withMultipliedAlpha(0.1),
        tableHeaderColor: primary.withMultipliedAlpha(0.05),
        controlColor: accent,
        imageTintColor: nil,
        overlayPanelColor: accent.withMultipliedAlpha(0.25),
        separatorColor: accent.withMultipliedAlpha(0.25),
        secondaryControlColor: secondary,
        quoteAccentColor: accent
    )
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
