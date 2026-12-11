import Foundation
import CoreGraphics

// The editable text node's arithmetic and decisions, moved out of AsyncDisplayKit's Objective-C++
// (ASEditableTextNode.mm, ASTextKitComponents.mm, ASTextNodeWordKerner.mm @591d0d8f40 telenok-main) so the host can
// test them. The views (Display's ASEditableTextNode.swift) only feed TextKit's numbers in and apply the answers.
public enum TlkEditableTextRules {
    /// The line height used when neither the typing attributes nor `baseFont` give a font.
    public static let fallbackLineHeight: CGFloat = 20.0
    /// Extra height of every line fragment over the font's line height.
    public static let lineFragmentExtraHeight: CGFloat = 2.0
    /// The line height multiplier (stock: `fontLineHeight * 1.0`).
    public static let lineHeightMultiplier: CGFloat = 1.0
    /// The share of the extra line height that moves the baseline down (stock: `0.6f`).
    public static let baselineNudgeFactor: CGFloat = 0.6
    /// Extra height added below the caret rect scrolled into view after layout.
    public static let caretScrollExtraHeight: CGFloat = 4.0
    /// The width taken from the first line of a block quote (room for the quote's bar and icon).
    public static let blockquoteFirstLineInset: CGFloat = 100.0

    public struct LineFragment: Equatable, Sendable {
        public var rect: CGRect
        public var usedRect: CGRect
        public var baselineOffset: CGFloat

        public init(rect: CGRect, usedRect: CGRect, baselineOffset: CGFloat) {
            self.rect = rect
            self.usedRect = usedRect
            self.baselineOffset = baselineOffset
        }
    }

    /// `layoutManager:shouldSetLineFragmentRect:…`: every line is as tall as the font (ascender + |descender|, floored)
    /// plus 2 pt; the used rect is at least the font's height. `fontMetrics` is nil when there is no font.
    public static func lineFragment(_ fragment: LineFragment, fontMetrics: (ascender: CGFloat, descender: CGFloat)?) -> LineFragment {
        let fontLineHeight: CGFloat
        if let fontMetrics {
            fontLineHeight = (fontMetrics.ascender + abs(fontMetrics.descender)).rounded(.down)
        } else {
            fontLineHeight = fallbackLineHeight
        }
        let lineHeight = fontLineHeight * lineHeightMultiplier
        let baselineNudge = (lineHeight - fontLineHeight) * baselineNudgeFactor

        var result = fragment
        result.rect.size.height = lineHeight + lineFragmentExtraHeight
        result.usedRect.size.height = max(lineHeight, fragment.usedRect.size.height)
        result.baselineOffset = fragment.baselineOffset + baselineNudge
        return result
    }

    /// `calculateSizeThatFits:`: the whole constrained width, the text's height plus the vertical insets, both
    /// rounded up and capped by the constraint.
    public static func nodeSize(constrainedSize: CGSize, textHeight: CGFloat, insetTop: CGFloat, insetBottom: CGFloat) -> CGSize {
        let width = constrainedSize.width.rounded(.up)
        let height = (textHeight + insetTop + insetBottom).rounded(.up)
        return CGSize(width: min(width, constrainedSize.width), height: min(height, constrainedSize.height))
    }

    /// `sizeForConstrainedWidth:`: the width of a temporary text container when the text view's width differs from
    /// the constraint (the view's horizontal insets come off), nil when the view's own stack can be measured.
    public static func measuringContainerWidth(viewWidth: CGFloat, constrainedWidth: CGFloat, insetLeft: CGFloat, insetRight: CGFloat) -> CGFloat? {
        if viewWidth != constrainedWidth {
            return constrainedWidth - insetLeft - insetRight
        }
        return nil
    }

    /// `sizeForConstrainedWidth:forMaxNumberOfLines:`: the height of the first `maxNumberOfLines` lines from the
    /// line fragment rects in glyph order (fragments sharing a minY are one line). Rounded up.
    public static func heightForMaxLines(lineFragmentRects: [CGRect], maxNumberOfLines: Int) -> CGFloat {
        var rect = CGRect.zero
        var height: CGFloat = 0.0
        var lastOriginY: CGFloat = -1.0
        var numberOfLines = 0
        for fragment in lineFragmentRects {
            rect = fragment
            if rect.minY > lastOriginY {
                numberOfLines += 1
                if numberOfLines == maxNumberOfLines {
                    height = rect.origin.y + rect.size.height
                    break
                }
            }
            lastOriginY = rect.minY
        }
        let fragmentHeight = rect.origin.y + rect.size.height
        return max(height, fragmentHeight).rounded(.up)
    }

    /// `_layoutTextView`: the character whose caret is scrolled into view — the last character of the selection.
    public static func caretCharacterIndex(selectedRange: NSRange) -> Int {
        return selectedRange.location + selectedRange.length - 1
    }

    /// `_layoutTextView`: the caret rect grown by the content insets and 4 pt before `scrollRectToVisible`.
    public static func caretScrollRect(caretRect: CGRect, contentInsetTop: CGFloat, contentInsetBottom: CGFloat) -> CGRect {
        var result = caretRect
        result.origin.y -= contentInsetTop
        result.size.height += contentInsetTop + contentInsetBottom + caretScrollExtraHeight
        return result
    }

    /// `setAttributedText:`: the selection is put back after the text is replaced unless the cursor stood at the end.
    public static func preservesSelection(selectedRange: NSRange, textLength: Int) -> Bool {
        return selectedRange.location != textLength
    }

    /// `dropAutocorrection`: the selection is moved one character back and returned, which drops the inline prompt.
    public static func autocorrectionDropRange(_ selectedRange: NSRange) -> NSRange {
        var range = selectedRange
        if range.location != 0 {
            range.location -= 1
        }
        return range
    }

    /// `ASTextNodeWordKerner`: the width of a space with `kerning` added; a space that would cross the container's
    /// right edge only fills the rest of the line (trailing whitespace must not wrap the line early).
    public static func kernedSpaceWidth(ordinarySpaceWidth: CGFloat, kerning: CGFloat, glyphX: CGFloat, containerWidth: CGFloat) -> CGFloat {
        let total = ordinarySpaceWidth + kerning
        if glyphX + total > containerWidth {
            return containerWidth - glyphX
        }
        return total
    }

    /// `ASCustomTextContainer`: the first line of a block quote — the text starts there, the previous character is
    /// not quoted, or it belongs to another quote.
    public static func isBlockquoteFirstLine(characterIndex: Int, previousIsQuoted: Bool, sameQuoteAsPrevious: Bool) -> Bool {
        if characterIndex == 0 {
            return true
        }
        if !previousIsQuoted {
            return true
        }
        return !sameQuoteAsPrevious
    }

    /// The edit menu's answer for an action (`ASPanningOverriddenUITextView canPerformAction:withSender:`).
    public enum ActionDecision: Equatable, Sendable {
        case allow
        case deny
        case system
    }

    /// The stock order: the delegate's target decides first (a target allows, an empty answer denies); paste is
    /// refused only while the formatting menu (first item `toggleBoldface:`) is shown; the replace prompt and
    /// underline are never offered; everything else is the system's.
    public static func actionDecision(action: String, delegateHasAnswer: Bool, delegateTargetIsSet: Bool, firstMenuItemAction: String?) -> ActionDecision {
        if delegateHasAnswer {
            return delegateTargetIsSet ? .allow : .deny
        }
        if action == "paste:" {
            return firstMenuItemAction == "toggleBoldface:" ? .deny : .allow
        }
        if action == tlkLit("qldr3krhwg262pylrdk4nvrvcibee") {
            return .deny
        }
        if action == tlkLit("d2zrsdd6vuuea4db3fv5xogqvm") {
            return .deny
        }
        return .system
    }

    /// `isCurrentlyEmoji`: the keyboard is the emoji one.
    public static func isEmojiInputLanguage(_ primaryLanguage: String?) -> Bool {
        return primaryLanguage == "emoji"
    }

    /// `textInputMode`: the input mode the text view starts with — the first active mode whose primary language is
    /// `initialPrimaryLanguage`, only on the first ask; nil means the system's current mode.
    public static func initialInputModeIndex(activePrimaryLanguages: [String?], initialPrimaryLanguage: String?, alreadyInitialized: Bool) -> Int? {
        if alreadyInitialized {
            return nil
        }
        guard let initialPrimaryLanguage else {
            return nil
        }
        return activePrimaryLanguages.firstIndex(where: { $0 == initialPrimaryLanguage })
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
