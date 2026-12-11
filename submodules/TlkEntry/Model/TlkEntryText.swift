import Foundation
import CoreGraphics
import CoreText

/// The font attribute (`NSAttributedString.Key.font`, which UIKit and AppKit declare; Core Text's name is the same).
public var tlkEntryFontKey: NSAttributedString.Key {
    return NSAttributedString.Key(kCTFontAttributeName as String)
}

/// One typeset line: the Core Text line, its width without trailing spaces and where its baseline sits below the
/// text's top.
public struct TlkEntryLine {
    public let line: CTLine
    public let range: NSRange
    public let width: CGFloat
    public let baseline: CGFloat
}

/// The vertical metrics of a text in one font: whole-point line heights, the gap between lines a fraction of the
/// line height (rounded down), baselines on whole pixels. The same numbers the app's text has always used.
public struct TlkEntryLineMetrics: Equatable, Sendable {
    public let ascent: CGFloat
    public let lineHeight: CGFloat
    public let spacing: CGFloat
    public let pixel: CGFloat

    public init(ascent: CGFloat, descent: CGFloat, spacingFactor: CGFloat, pixel: CGFloat) {
        self.ascent = ascent
        self.lineHeight = floor(ascent + descent)
        self.spacing = floor(self.lineHeight * spacingFactor)
        self.pixel = pixel
    }

    /// The baseline of line `index` below the text's top.
    public func baseline(_ index: Int) -> CGFloat {
        let scale = self.pixel > 0.0 ? 1.0 / self.pixel : 1.0
        if index == 0 {
            return floor(self.ascent * scale) / scale
        }
        let above = CGFloat(index) * self.lineHeight + CGFloat(index - 1) * self.spacing
        return floor((above + self.ascent) * scale) / scale + self.spacing
    }

    /// The height of `count` lines.
    public func height(lines count: Int) -> CGFloat {
        if count == 0 {
            return 0.0
        }
        return CGFloat(count) * self.lineHeight + CGFloat(count - 1) * self.spacing
    }
}

/// A text typeset for a sign-in screen: lines broken to a width, measured like the app's other text (widths and
/// height rounded up). Plain text in one font, with optional link ranges.
public struct TlkEntryText {
    public let string: NSAttributedString
    public let lines: [TlkEntryLine]
    public let size: CGSize
    public let centered: Bool

    init(string: NSAttributedString, lines: [TlkEntryLine], size: CGSize, centered: Bool) {
        self.string = string
        self.lines = lines
        self.size = size
        self.centered = centered
    }

    /// Typesets `string` (its first character's font sets the metrics) to `width`. `spacingFactor` is the gap
    /// between lines as a fraction of the line height.
    public static func typeset(_ string: NSAttributedString, width: CGFloat, spacingFactor: CGFloat, centered: Bool, pixel: CGFloat) -> TlkEntryText {
        let length = string.length
        if length == 0 {
            return TlkEntryText(string: string, lines: [], size: .zero, centered: centered)
        }
        let font: CTFont
        if let value = string.attribute(tlkEntryFontKey, at: 0, effectiveRange: nil) {
            font = value as! CTFont
        } else {
            font = CTFontCreateUIFontForLanguage(.system, 12.0, nil) ?? CTFontCreateWithName("Helvetica" as CFString, 12.0, nil)
        }
        let metrics = TlkEntryLineMetrics(ascent: CTFontGetAscent(font), descent: CTFontGetDescent(font), spacingFactor: spacingFactor, pixel: pixel)
        let typesetter = CTTypesetterCreateWithAttributedString(string as CFAttributedString)

        var lines: [TlkEntryLine] = []
        var start = 0
        var widest: CGFloat = 0.0
        while start < length {
            let count = CTTypesetterSuggestLineBreak(typesetter, start, Double(width))
            if count <= 0 {
                break
            }
            var range = NSRange(location: start, length: count)
            if range.location + range.length > length {
                range.length = length - range.location
            }
            let line = CTTypesetterCreateLineWithOffset(typesetter, CFRange(location: range.location, length: range.length), 100.0)
            let lineWidth = ceil(CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil) - CTLineGetTrailingWhitespaceWidth(line)))
            lines.append(TlkEntryLine(line: line, range: range, width: lineWidth, baseline: metrics.baseline(lines.count)))
            widest = max(widest, lineWidth)
            start += count
        }
        let size = CGSize(width: ceil(widest), height: ceil(metrics.height(lines: lines.count)))
        return TlkEntryText(string: string, lines: lines, size: size, centered: centered)
    }

    /// Typesets `string` on one line (a button title), cut with an ellipsis when it is wider than `width`.
    public static func typesetLine(_ string: NSAttributedString, width: CGFloat, pixel: CGFloat) -> TlkEntryText {
        let length = string.length
        if length == 0 {
            return TlkEntryText(string: string, lines: [], size: .zero, centered: false)
        }
        let font = string.attribute(tlkEntryFontKey, at: 0, effectiveRange: nil).map { $0 as! CTFont } ?? CTFontCreateWithName("Helvetica" as CFString, 12.0, nil)
        let metrics = TlkEntryLineMetrics(ascent: CTFontGetAscent(font), descent: CTFontGetDescent(font), spacingFactor: 0.0, pixel: pixel)
        var line = CTLineCreateWithAttributedString(string as CFAttributedString)
        var lineWidth = ceil(CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil) - CTLineGetTrailingWhitespaceWidth(line)))
        if lineWidth > width {
            let attributes = string.attributes(at: 0, effectiveRange: nil)
            let token = CTLineCreateWithAttributedString(NSAttributedString(string: "\u{2026}", attributes: attributes) as CFAttributedString)
            if let truncated = CTLineCreateTruncatedLine(line, Double(width), .end, token) {
                line = truncated
                lineWidth = min(width, ceil(CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil) - CTLineGetTrailingWhitespaceWidth(line))))
            }
        }
        let entry = TlkEntryLine(line: line, range: NSRange(location: 0, length: length), width: lineWidth, baseline: metrics.baseline(0))
        return TlkEntryText(string: string, lines: [entry], size: CGSize(width: lineWidth, height: ceil(metrics.lineHeight)), centered: false)
    }

    /// The baseline-to-top distance and line height of the text's first font (for link highlights).
    public var firstLineMetrics: (ascent: CGFloat, lineHeight: CGFloat) {
        guard self.string.length > 0, let value = self.string.attribute(tlkEntryFontKey, at: 0, effectiveRange: nil) else {
            return (0.0, 0.0)
        }
        let font = value as! CTFont
        let ascent = CTFontGetAscent(font)
        return (ascent, floor(ascent + CTFontGetDescent(font)))
    }

    /// Where line `index` starts within a box `boxWidth` wide.
    public func lineMinX(_ index: Int, boxWidth: CGFloat) -> CGFloat {
        if self.centered {
            return floor((boxWidth - self.lines[index].width) / 2.0)
        }
        return 0.0
    }

    /// The rectangles (in the text's box) covering the characters in `range`, one per line it touches. The line
    /// height spans from the baseline's ascent to its descent.
    public func rects(for range: NSRange, boxWidth: CGFloat, ascent: CGFloat, lineHeight: CGFloat) -> [CGRect] {
        var result: [CGRect] = []
        for index in 0 ..< self.lines.count {
            let line = self.lines[index]
            let lower = max(range.location, line.range.location)
            let upper = min(range.location + range.length, line.range.location + line.range.length)
            if lower >= upper {
                continue
            }
            let left = floor(CTLineGetOffsetForStringIndex(line.line, lower, nil))
            let right = ceil(CTLineGetOffsetForStringIndex(line.line, upper, nil))
            let x = self.lineMinX(index, boxWidth: boxWidth)
            result.append(CGRect(x: x + min(left, right), y: line.baseline - ascent, width: abs(right - left), height: lineHeight))
        }
        return result
    }
}
