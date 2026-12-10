import Foundation
import UIKit
import CoreText
import TlkProfile

/// The rows' colours (the list colours of the current theme).
public struct TlkProfilePalette: Equatable {
    public var background: UIColor
    public var primary: UIColor
    public var accent: UIColor
    public var separator: UIColor

    public init(background: UIColor, primary: UIColor, accent: UIColor, separator: UIColor) {
        self.background = background
        self.primary = primary
        self.accent = accent
        self.separator = separator
    }
}

/// One laid-out line: where its baseline is and what it covers.
public struct TlkProfileLine {
    public let line: CTLine
    /// Left edge and baseline, from the text box's top-left.
    public let origin: CGPoint
    public let width: CGFloat
    /// UTF-16 range of the text it shows.
    public let location: Int
    public let length: Int
    /// "…" drawn after the line when the text was cut at a line break.
    public let trailingToken: CTLine?
}

/// A text laid out in lines, the way the old text nodes did it.
public final class TlkProfileTextLayout {
    public let text: TlkProfileText
    public let attributed: NSAttributedString
    public let lines: [TlkProfileLine]
    public let size: CGSize
    public let truncated: Bool
    public let lineHeight: CGFloat
    public let underlines: [(rect: CGRect, color: UIColor)]

    init(text: TlkProfileText, attributed: NSAttributedString, lines: [TlkProfileLine], size: CGSize, truncated: Bool, lineHeight: CGFloat, underlines: [(rect: CGRect, color: UIColor)]) {
        self.text = text
        self.attributed = attributed
        self.lines = lines
        self.size = size
        self.truncated = truncated
        self.lineHeight = lineHeight
        self.underlines = underlines
    }

    /// The UTF-16 offset under `point` (in the box's coordinates), if a glyph is there.
    public func index(at point: CGPoint) -> Int? {
        for line in self.lines {
            let top = line.origin.y - (self.lineHeight - self.descent)
            if point.y < top || point.y >= top + self.lineHeight {
                continue
            }
            let x = point.x - line.origin.x
            if x < 0.0 || x > line.width {
                return nil
            }
            let index = CTLineGetStringIndexForPosition(line.line, CGPoint(x: x, y: 0.0))
            if index == kCFNotFound {
                return nil
            }
            // The index is the caret position; the glyph under the finger may be the one before it.
            let caret = CTLineGetOffsetForStringIndex(line.line, index, nil)
            if caret > x, index > line.location {
                return index - 1
            }
            return min(index, line.location + max(0, line.length - 1))
        }
        return nil
    }

    /// The boxes of a UTF-16 range, one per line it touches (for the press highlight and the loading shimmer).
    public func rects(location: Int, length: Int) -> [CGRect] {
        var result: [CGRect] = []
        let end = location + length
        for line in self.lines {
            let lineEnd = line.location + line.length
            let start = max(location, line.location)
            let stop = min(end, lineEnd)
            if start >= stop {
                continue
            }
            let lower = floor(CTLineGetOffsetForStringIndex(line.line, start, nil))
            let upper = ceil(CTLineGetOffsetForStringIndex(line.line, stop, nil))
            let top = line.origin.y - (self.lineHeight - self.descent)
            result.append(CGRect(x: line.origin.x + min(lower, upper), y: top, width: abs(upper - lower), height: self.lineHeight))
        }
        return result
    }

    var descent: CGFloat = 0.0
}

/// Lays text out with Core Text the way the old text nodes did: lines from the typesetter, one line height of
/// floor(ascent + descent), baselines on pixel boundaries, the last allowed line cut with "…" (or "…" after it when
/// the text goes on past a line break). Main thread only (its cache is not locked).
public final class TlkProfileTypeset: TlkProfileMeasuring {
    public let pixel: CGFloat
    private var fonts: [TlkProfileTextStyle: UIFont] = [:]
    private var cache: [String: TlkProfileTextLayout] = [:]
    private var cacheOrder: [String] = []
    private static let cacheLimit = 64

    public init(scale: CGFloat) {
        self.pixel = 1.0 / max(1.0, scale)
    }

    public func font(_ style: TlkProfileTextStyle) -> UIFont {
        if let font = self.fonts[style] {
            return font
        }
        let size: CGFloat
        switch style {
        case .label:
            size = 14.0
        case .value, .more:
            size = 17.0
        case .additional:
            size = 15.0
        }
        let font = UIFont.systemFont(ofSize: size)
        self.fonts[style] = font
        return font
    }

    public func measure(_ text: TlkProfileText, style: TlkProfileTextStyle, width: CGFloat, maxLines: Int) -> TlkProfileTextBox {
        let layout = self.layout(text, style: style, width: width, maxLines: maxLines, color: .black, linkColor: .black)
        return TlkProfileTextBox(size: layout.size, lineCount: layout.lines.count, truncated: layout.truncated)
    }

    public func layout(_ text: TlkProfileText, style: TlkProfileTextStyle, width: CGFloat, maxLines: Int, color: UIColor, linkColor: UIColor) -> TlkProfileTextLayout {
        let key = "\(style)|\(width)|\(maxLines)|\(color.hashValue)|\(linkColor.hashValue)|\(text.hashValue)"
        if let cached = self.cache[key], cached.text == text {
            return cached
        }
        let attributed = self.attributed(text, style: style, color: color, linkColor: linkColor)
        let layout = self.typeset(text, attributed: attributed, font: self.font(style), width: width, maxLines: maxLines)
        self.cache[key] = layout
        self.cacheOrder.append(key)
        if self.cacheOrder.count > TlkProfileTypeset.cacheLimit {
            let old = self.cacheOrder.removeFirst()
            self.cache.removeValue(forKey: old)
        }
        return layout
    }

    private func attributed(_ text: TlkProfileText, style: TlkProfileTextStyle, color: UIColor, linkColor: UIColor) -> NSAttributedString {
        let string = NSMutableAttributedString(string: text.string, attributes: [.font: self.font(style), .foregroundColor: color])
        let length = string.length
        for link in text.links {
            guard link.location >= 0, link.length > 0, link.end <= length else {
                continue
            }
            let range = NSRange(location: link.location, length: link.length)
            string.addAttribute(.foregroundColor, value: linkColor, range: range)
            if link.underlined {
                string.addAttribute(.underlineStyle, value: NSUnderlineStyle.single.rawValue as NSNumber, range: range)
            }
        }
        return string
    }

    private func floorToPixels(_ value: CGFloat) -> CGFloat {
        return TlkProfileGeometry.floorToPixels(value, pixel: self.pixel)
    }

    private func typeset(_ text: TlkProfileText, attributed: NSAttributedString, font: UIFont, width: CGFloat, maxLines: Int) -> TlkProfileTextLayout {
        let ctFont = font as CTFont
        let ascent = CTFontGetAscent(ctFont)
        let descent = CTFontGetDescent(ctFont)
        let lineHeight = floor(ascent + descent)
        let length = attributed.length
        if length == 0 {
            let empty = TlkProfileTextLayout(text: text, attributed: attributed, lines: [], size: .zero, truncated: false, lineHeight: lineHeight, underlines: [])
            empty.descent = descent
            return empty
        }

        let typesetter = CTTypesetterCreateWithAttributedString(attributed as CFAttributedString)
        let source = attributed.string as NSString
        var lines: [TlkProfileLine] = []
        var height: CGFloat = 0.0
        var boxWidth: CGFloat = 0.0
        var truncated = false
        var start = 0

        while true {
            let baseline = self.floorToPixels(height + ascent)
            let count = CTTypesetterSuggestLineBreak(typesetter, start, Double(width))
            let isLast = maxLines != 0 && lines.count == maxLines - 1 && count > 0
            if isLast {
                var lineLength = length - start
                var clippedAtBreak = false
                for i in start ..< length where source.character(at: i) == 0x0a {
                    lineLength = max(0, i - start)
                    clippedAtBreak = true
                    break
                }
                if lineLength == 0 && !clippedAtBreak {
                    break
                }
                let original = CTTypesetterCreateLine(typesetter, CFRange(location: start, length: lineLength))
                let tokenColor = attributed.attribute(.foregroundColor, at: max(0, min(length - 1, start + max(0, lineLength - 1))), effectiveRange: nil) as? UIColor ?? UIColor.black
                let token = CTLineCreateWithAttributedString(NSAttributedString(string: "\u{2026}", attributes: [.font: font, .foregroundColor: tokenColor]) as CFAttributedString)
                let tokenWidth = CGFloat(CTLineGetTypographicBounds(token, nil, nil, nil) - CTLineGetTrailingWhitespaceWidth(token))
                let fitWidth = CGFloat(CTLineGetTypographicBounds(original, nil, nil, nil) - CTLineGetTrailingWhitespaceWidth(original))

                var line = original
                var trailing: CTLine?
                var shownLength = lineLength
                var extraWidth: CGFloat = 0.0
                if lineLength == 0 || fitWidth < width {
                    if clippedAtBreak {
                        if lineLength == 0 {
                            line = CTLineCreateWithAttributedString(NSAttributedString() as CFAttributedString)
                        }
                        trailing = token
                        extraWidth = tokenWidth
                        truncated = true
                    }
                } else {
                    line = CTLineCreateTruncatedLine(original, max(1.0, Double(width)), .end, token) ?? token
                    shownLength = min(lineLength, max(0, count))
                    truncated = true
                }
                let lineWidth = min(width, ceil(CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil) - CTLineGetTrailingWhitespaceWidth(line))))
                lines.append(TlkProfileLine(line: line, origin: CGPoint(x: 0.0, y: baseline), width: lineWidth, location: start, length: shownLength, trailingToken: trailing))
                height += lineHeight
                boxWidth = max(boxWidth, lineWidth + extraWidth)
                break
            }
            if count <= 0 {
                break
            }
            var lineLength = count
            if start + lineLength > length {
                lineLength = length - start
            }
            let line = CTTypesetterCreateLine(typesetter, CFRange(location: start, length: lineLength))
            let lineWidth = ceil(CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil) - CTLineGetTrailingWhitespaceWidth(line)))
            lines.append(TlkProfileLine(line: line, origin: CGPoint(x: 0.0, y: baseline), width: lineWidth, location: start, length: lineLength, trailingToken: nil))
            height += lineHeight
            boxWidth = max(boxWidth, lineWidth)
            start += count
        }

        // Underlines as the old text nodes drew them: a 1 pt bar 1 pt under the baseline, in the text's colour.
        var underlines: [(rect: CGRect, color: UIColor)] = []
        for link in text.links where link.underlined {
            for line in lines {
                let from = max(link.location, line.location)
                let to = min(link.end, line.location + line.length)
                if from >= to {
                    continue
                }
                let lower = floor(CTLineGetOffsetForStringIndex(line.line, from, nil))
                let upper = ceil(CTLineGetOffsetForStringIndex(line.line, to, nil))
                let color = attributed.attribute(.foregroundColor, at: from, effectiveRange: nil) as? UIColor ?? UIColor.black
                underlines.append((CGRect(x: line.origin.x + min(lower, upper), y: line.origin.y + 1.0, width: abs(upper - lower), height: 1.0), color))
            }
        }

        let layout = TlkProfileTextLayout(text: text, attributed: attributed, lines: lines, size: CGSize(width: ceil(boxWidth), height: ceil(height)), truncated: truncated, lineHeight: lineHeight, underlines: underlines)
        layout.descent = descent
        return layout
    }
}
