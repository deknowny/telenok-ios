import Foundation
import CoreGraphics
import CoreText

/// Measures and shapes list text with Core Text, the way the old text nodes do: a line is floor(ascent + descent)
/// high, widths are rounded up, long single lines end with "…". Immutable, so one measurer serves every thread.
public final class TlkTextMeasurer: TlkTextMeasuring, @unchecked Sendable {
    public let typography: TlkTypography
    private let fonts: [TlkTextStyle: CTFont]

    /// `fonts` must have a font for every style; the drawing side passes the app's (UIFont.systemFont on iOS).
    public init(typography: TlkTypography, fonts: [TlkTextStyle: CTFont]) {
        self.typography = typography
        self.fonts = fonts
    }

    /// The system UI font at the typography's sizes.
    public static func system(_ typography: TlkTypography) -> TlkTextMeasurer {
        var fonts: [TlkTextStyle: CTFont] = [:]
        for style in TlkTextStyle.allCases {
            if let font = CTFontCreateUIFontForLanguage(.system, typography.size(style), nil) {
                fonts[style] = font
            }
        }
        return TlkTextMeasurer(typography: typography, fonts: fonts)
    }

    public func font(_ style: TlkTextStyle) -> CTFont {
        if let font = self.fonts[style] {
            return font
        }
        return CTFontCreateWithName("Helvetica" as CFString, self.typography.size(style), nil)
    }

    public func lineHeight(_ style: TlkTextStyle) -> CGFloat {
        let font = self.font(style)
        return floor(CTFontGetAscent(font) + CTFontGetDescent(font))
    }

    /// The baseline's distance from the top of a line's box.
    public func ascent(_ style: TlkTextStyle) -> CGFloat {
        return CTFontGetAscent(self.font(style))
    }

    public func width(_ text: String, style: TlkTextStyle) -> CGFloat {
        if text.isEmpty {
            return 0.0
        }
        let line = CTLineCreateWithAttributedString(self.attributed(text, style: style, color: nil))
        return ceil(CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil)))
    }

    public func lines(_ text: String, style: TlkTextStyle, width: CGFloat) -> [String] {
        let string = self.attributed(text, style: style, color: nil)
        let typesetter = CTTypesetterCreateWithAttributedString(string)
        let nsText = text as NSString
        let length = nsText.length
        var result: [String] = []
        var start = 0
        while start < length {
            var count = CTTypesetterSuggestLineBreak(typesetter, start, Double(max(1.0, width)))
            if count <= 0 {
                count = 1
            }
            let piece = nsText.substring(with: NSRange(location: start, length: min(count, length - start)))
            result.append(piece.trimmingCharacters(in: .newlines).replacingOccurrences(of: "\u{2028}", with: ""))
            start += count
        }
        return result.map { $0.hasSuffix(" ") ? String($0.dropLast()) : $0 }
    }

    /// One line of text ready to draw: cut to `width` with "…" if it is longer.
    public func line(_ text: String, style: TlkTextStyle, color: CGColor, width: CGFloat) -> CTLine {
        let string = self.attributed(text, style: style, color: color)
        let line = CTLineCreateWithAttributedString(string)
        let full = CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil))
        if full <= width + 0.5 {
            return line
        }
        let token = CTLineCreateWithAttributedString(self.attributed("\u{2026}", style: style, color: color))
        return CTLineCreateTruncatedLine(line, Double(width), .end, token) ?? line
    }

    private func attributed(_ text: String, style: TlkTextStyle, color: CGColor?) -> NSAttributedString {
        // kCTFontAttributeName and kCTForegroundColorAttributeName, by value.
        var attributes: [NSAttributedString.Key: Any] = [
            NSAttributedString.Key("NSFont"): self.font(style)
        ]
        if let color {
            attributes[NSAttributedString.Key("CTForegroundColor")] = color
        }
        return NSAttributedString(string: text, attributes: attributes)
    }
}
