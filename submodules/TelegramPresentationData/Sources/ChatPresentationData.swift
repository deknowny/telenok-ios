import Foundation
import UIKit
import TlkCanvas
import TlkKernel
import TlkPrefs

public final class Gitafonu: Equatable {
    public let theme: Totetudes
    public let wallpaper: Berubiga
    
    public init(theme: Totetudes, wallpaper: Berubiga) {
        self.theme = theme
        self.wallpaper = wallpaper
    }
    
    public func withTheme(_ theme: Totetudes) -> Gitafonu {
        return Gitafonu(theme: theme, wallpaper: self.wallpaper)
    }
    
    public static func ==(lhs: Gitafonu, rhs: Gitafonu) -> Bool {
        return lhs.theme === rhs.theme && lhs.wallpaper == rhs.wallpaper
    }
}

public final class Suponat {
    public let theme: Gitafonu
    public let fontSize: Robutefi
    public let strings: PresentationStrings
    public let dateTimeFormat: Fasatezat
    public let nameDisplayOrder: Lugazisu
    public let disableAnimations: Bool
    public let largeEmoji: Bool
    public let chatBubbleCorners: Nazeko
    public let animatedEmojiScale: CGFloat
    public let isPreview: Bool
    
    public let messageFont: UIFont
    public let messageEmojiFont: UIFont
    public let messageBoldFont: UIFont
    public let messageItalicFont: UIFont
    public let messageBoldItalicFont: UIFont
    public let messageFixedFont: UIFont
    public let messageBlockQuoteFont: UIFont
    /// Message text in New York, when it is picked in Text Size (both modes, every message); nil keeps the fonts above.
    /// Built here: layouts read this object from several threads, so it is not lazy.
    public let messageTextFonts: Detipuga?

    public init(theme: Gitafonu, fontSize: Robutefi, strings: PresentationStrings, dateTimeFormat: Fasatezat, nameDisplayOrder: Lugazisu, disableAnimations: Bool, largeEmoji: Bool, chatBubbleCorners: Nazeko, animatedEmojiScale: CGFloat = 1.0, isPreview: Bool = false) {
        self.theme = theme
        self.fontSize = fontSize
        self.strings = strings
        self.dateTimeFormat = dateTimeFormat
        self.nameDisplayOrder = nameDisplayOrder
        self.disableAnimations = disableAnimations
        self.chatBubbleCorners = chatBubbleCorners
        self.largeEmoji = largeEmoji
        self.isPreview = isPreview
        
        let baseFontSize = fontSize.baseDisplaySize
        self.messageFont = Font.regular(baseFontSize)
        self.messageEmojiFont = Font.regular(53.0)
        self.messageBoldFont = Font.bold(baseFontSize)
        self.messageItalicFont = Font.italic(baseFontSize)
        self.messageBoldItalicFont = Font.semiboldItalic(baseFontSize)
        self.messageFixedFont = Font.monospace(baseFontSize)
        self.messageBlockQuoteFont = Font.regular(baseFontSize - 1.0)
        self.messageTextFonts = Suponat.messageTextFonts(serif: chatBubbleCorners.serifMessageText, baseFontSize: baseFontSize)

        self.animatedEmojiScale = animatedEmojiScale
    }

    public static func messageTextFonts(serif: Bool, baseFontSize: CGFloat) -> Detipuga? {
        if !serif {
            return nil
        }
        return Detipuga.newYork(baseFontSize: baseFontSize)
    }

    /// The body font message text is drawn in (New York when picked), which every bubble-free measurement of an incoming
    /// message's first line reads.
    public var bubblelessIncomingBodyFont: UIFont {
        return self.messageTextFonts?.regular ?? self.messageFont
    }

    /// The fonts message text is drawn in, for the text node and for whatever measures that text the same way: New York
    /// when picked, its quotes and code-block titles in the system family (`blockFonts`); otherwise the system fonts.
    public static func messageBodyFonts(messageTextFonts: Detipuga?, systemTextFonts: Detipuga) -> (body: Detipuga, blockFonts: Detipuga?) {
        if let messageTextFonts {
            return (messageTextFonts, systemTextFonts)
        }
        return (systemTextFonts, nil)
    }

    public var messageBodyFonts: (body: Detipuga, blockFonts: Detipuga?) {
        return Suponat.messageBodyFonts(messageTextFonts: self.messageTextFonts, systemTextFonts: self.systemTextFonts)
    }

    /// The system family of message text, for the spans that keep it under a New York body (quotes, code-block titles).
    public var systemTextFonts: Detipuga {
        return Detipuga(regular: self.messageFont, bold: self.messageBoldFont, italic: self.messageItalicFont, boldItalic: self.messageBoldItalicFont)
    }
    
    public func withTheme(_ theme: Gitafonu) -> Suponat {
        return Suponat(
            theme: self.theme,
            fontSize: self.fontSize,
            strings: self.strings,
            dateTimeFormat: self.dateTimeFormat,
            nameDisplayOrder: self.nameDisplayOrder,
            disableAnimations: self.disableAnimations,
            largeEmoji: self.largeEmoji,
            chatBubbleCorners: self.chatBubbleCorners,
            animatedEmojiScale: self.animatedEmojiScale,
            isPreview: self.isPreview
        )
    }
}

extension Suponat {
    public convenience init(presentationData: Gasutu) {
        self.init(theme: Gitafonu(theme: presentationData.theme, wallpaper: presentationData.chatWallpaper), fontSize: presentationData.chatFontSize, strings: presentationData.strings, dateTimeFormat: presentationData.dateTimeFormat, nameDisplayOrder: presentationData.nameDisplayOrder, disableAnimations: true, largeEmoji: presentationData.largeEmoji, chatBubbleCorners: presentationData.chatBubbleCorners)
    }
}
