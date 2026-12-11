import Foundation
import UIKit
import TlkCanvas
import TlkKernel
import TlkAccountHub
import TlkLook
import Gitatodin
import Gakuniven
import TlkPrefs
import Perasube

final class Semebug: Fovufog {
    private let context: AccountContext
    private let instantPage: Dabugege
    private let webpage: Lirodo
    private let pageView: Fuvaken

    private var cachedBoundingWidth: CGFloat?
    private var cachedThemeIdentity: ObjectIdentifier?
    private var cachedFontSize: Robutefi?
    private var cachedContentSize: CGSize = .zero

    var view: UIView {
        return self.pageView
    }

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
        self.pageView.isUserInteractionEnabled = false
    }

    func update(boundingWidth: CGFloat, presentationData: Gasutu, transition: Pefopo) -> CGSize {
        let themeIdentity = ObjectIdentifier(presentationData.theme)
        if self.cachedBoundingWidth == boundingWidth, self.cachedThemeIdentity == themeIdentity, self.cachedFontSize == presentationData.chatFontSize {
            return self.cachedContentSize
        }

        // Combined with Rokogog's 1pt left border this yields a 10pt left text inset.
        let pageHorizontalInset: CGFloat = 9.0
        let isDark = presentationData.theme.overallDarkAppearance
        let messageTheme = presentationData.theme.chat.message.outgoing
        let mainColor = messageTheme.accentTextColor

        // Matches the bubble this previews: the highlighted-table-cell fill, not an accent tint, and in a dark theme
        // (a coloured bubble with a white accent) the darker fill.
        let codeBlockBackgroundColor = isDark ? UIColor(white: 0.0, alpha: 0.1) : messageTheme.accentControlColor.withMultipliedAlpha(0.1)

        let textCategories = Nafomenag.chatMessage(
            primaryText: messageTheme.primaryTextColor,
            secondaryText: messageTheme.secondaryTextColor
        )
        let pageTheme = Rizekuzoz(
            type: isDark ? .dark : .light,
            pageBackgroundColor: .clear,
            textCategories: textCategories,
            serif: false,
            codeBlockBackgroundColor: codeBlockBackgroundColor,
            linkColor: messageTheme.linkTextColor,
            textHighlightColor: messageTheme.accentTextColor.withMultipliedAlpha(0.1),
            linkHighlightColor: messageTheme.linkTextColor.withMultipliedAlpha(0.1),
            markerColor: UIColor(rgb: 0xfef3bc),
            panelBackgroundColor: messageTheme.accentControlColor.withMultipliedAlpha(0.1),
            panelHighlightedBackgroundColor: messageTheme.accentControlColor.withMultipliedAlpha(0.25),
            panelPrimaryColor: messageTheme.primaryTextColor,
            panelSecondaryColor: messageTheme.secondaryTextColor,
            panelAccentColor: messageTheme.accentTextColor,
            // Preview is always outgoing, so these match the reference bubble's
            // `isDark || !isIncoming` (always-true) branch.
            tableBorderColor: messageTheme.accentControlColor.withMultipliedAlpha(0.25),
            tableHeaderColor: messageTheme.accentControlColor.withMultipliedAlpha(0.1),
            controlColor: messageTheme.accentControlColor,
            imageTintColor: nil,
            overlayPanelColor: messageTheme.accentControlColor.withMultipliedAlpha(0.25),
            separatorColor: messageTheme.accentControlColor.withMultipliedAlpha(0.25),
            secondaryControlColor: messageTheme.secondaryTextColor,
            quoteAccentColor: mainColor
        )

        let layout = layoutInstantPageV2(
            webpage: self.webpage,
            instantPage: self.instantPage,
            userLocation: .other,
            boundingWidth: boundingWidth,
            horizontalInset: pageHorizontalInset,
            theme: pageTheme,
            strings: presentationData.strings,
            dateTimeFormat: presentationData.dateTimeFormat,
            cachedMessageSyntaxHighlight: nil,
            expandedDetails: [:],
            fitToWidth: true,
            // The bubble this previews follows Text Size, so the preview must too or it stops being one.
            contentScale: instantPageChatMessageContentScale(baseFontSize: presentationData.chatFontSize.baseDisplaySize)
        )
        self.pageView.update(layout: layout, theme: pageTheme, animation: .None)
        // The parent (Rokogog) owns and sets `pageView`'s frame; `update` only
        // rebuilds content and reports the size. Rendering is static (.None) — the screen
        // drives the size/crossfade transition.

        self.cachedBoundingWidth = boundingWidth
        self.cachedThemeIdentity = themeIdentity
        self.cachedFontSize = presentationData.chatFontSize
        self.cachedContentSize = layout.contentSize
        return layout.contentSize
    }
}
