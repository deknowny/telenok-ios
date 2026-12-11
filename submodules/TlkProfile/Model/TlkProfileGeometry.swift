import Foundation
import CoreGraphics

/// The text styles of a row.
public enum TlkProfileTextStyle: Hashable, Sendable {
    /// The small label over the value (14 pt).
    case label
    /// The value (17 pt).
    case value
    /// The "also @a, @b" line (15 pt).
    case additional
    /// "more" (17 pt).
    case more
}

/// A measured text: its box and how many lines it has.
public struct TlkProfileTextBox: Equatable, Sendable {
    public var size: CGSize
    public var lineCount: Int
    /// Lines were cut (by `maxLines`).
    public var truncated: Bool

    public init(size: CGSize, lineCount: Int, truncated: Bool) {
        self.size = size
        self.lineCount = lineCount
        self.truncated = truncated
    }

    public static let empty = TlkProfileTextBox(size: .zero, lineCount: 0, truncated: false)
}

/// Text measurement (Core Text on the device, a fixed-width stub in tests).
public protocol TlkProfileMeasuring {
    /// One device pixel in points.
    var pixel: CGFloat { get }
    /// `maxLines` 0: no limit.
    func measure(_ text: TlkProfileText, style: TlkProfileTextStyle, width: CGFloat, maxLines: Int) -> TlkProfileTextBox
}

/// Which text the main box shows.
public enum TlkProfileTextSource: Hashable, Sendable {
    case full
    case collapsed
}

/// Where everything of one row sits, in the row's coordinates.
public struct TlkProfileFieldLayout: Equatable, Sendable {
    public var height: CGFloat
    public var label: CGRect
    public var text: CGRect
    public var textSource: TlkProfileTextSource
    public var textMaxLines: Int
    public var additional: CGRect?
    /// The QR icon and its button.
    public var icon: CGRect?
    public var iconButton: CGRect?
    /// "more", its button and the fade under it.
    public var more: CGRect?
    public var moreButton: CGRect?
    public var moreFade: CGRect?
    /// The pressed-row background.
    public var highlight: CGRect
    public var separator: CGRect
}

/// The row's geometry, the old labeled rows' numbers: 16 pt sides (plus the safe area), 15 pt above and below,
/// 3 pt between the label, the value and the second line, a 32 pt column for the QR button, "more" 14 pt from the
/// right edge over a 50 pt fade.
public enum TlkProfileGeometry {
    public static let side: CGFloat = 16.0
    public static let vertical: CGFloat = 15.0
    public static let gap: CGFloat = 3.0
    public static let iconColumn: CGFloat = 32.0
    public static let additionalMaxLines = 10
    public static let moreRight: CGFloat = 14.0
    public static let moreFadeWidth: CGFloat = 50.0
    public static let moreHitInset: CGFloat = 8.0
    public static let separatorRight: CGFloat = 16.0

    public static func layout(
        _ field: TlkProfileField,
        width: CGFloat,
        safeLeft: CGFloat,
        safeRight: CGFloat,
        expanded: Bool,
        hasTopItem: Bool,
        moreText: TlkProfileText,
        iconSize: CGSize,
        measure: TlkProfileMeasuring
    ) -> TlkProfileFieldLayout {
        let pixel = measure.pixel
        let sideLeft = self.side + safeLeft
        let sideRight = self.side + safeRight
        let iconInset: CGFloat = field.hasQrButton ? self.iconColumn : 0.0
        let textWidth = width - sideLeft - sideRight - iconInset

        var source: TlkProfileTextSource = .full
        var maxLines = 1
        var trimmed = false
        switch field.mode {
        case .singleLine:
            maxLines = 1
        case let .multiLine(expandedMaxLines):
            let full = measure.measure(field.text, style: .value, width: textWidth, maxLines: 0)
            maxLines = TlkProfileCollapse.maxLines(fullLineCount: full.lineCount, expanded: expanded, expandedMaxLines: expandedMaxLines)
            if !expanded, field.collapsedText != nil {
                source = .collapsed
                trimmed = true
            }
        }
        let shown = source == .collapsed ? (field.collapsedText ?? field.text) : field.text

        let labelBox = field.label.isEmpty ? .empty : measure.measure(TlkProfileText(field.label), style: .label, width: width - sideLeft - sideRight, maxLines: 0)
        let textBox = shown.isEmpty ? .empty : measure.measure(shown, style: .value, width: textWidth, maxLines: maxLines)
        let additionalBox = field.additional.map { measure.measure($0, style: .additional, width: width - sideLeft - sideRight, maxLines: self.additionalMaxLines) } ?? .empty

        var top = self.vertical
        var height = self.vertical * 2.0
        let labelFrame = CGRect(origin: CGPoint(x: sideLeft, y: top), size: labelBox.size)
        if labelBox.size.height > 0.0 {
            top += labelBox.size.height + self.gap
            height += labelBox.size.height + self.gap
        }
        let textFrame = CGRect(origin: CGPoint(x: sideLeft, y: top), size: textBox.size)
        if textBox.size.height > 0.0 {
            top += textBox.size.height + self.gap
            height += textBox.size.height
        }
        var additionalFrame: CGRect?
        if field.additional != nil {
            additionalFrame = CGRect(origin: CGPoint(x: sideLeft, y: top), size: additionalBox.size)
        }

        var more: CGRect?
        var moreButton: CGRect?
        var moreFade: CGRect?
        if field.isMultiLine, TlkProfileCollapse.showsMore(expanded: expanded, truncated: textBox.truncated, trimmed: trimmed) {
            let moreBox = measure.measure(moreText, style: .more, width: width, maxLines: 1)
            let frame = CGRect(origin: CGPoint(x: width - safeRight - moreBox.size.width - self.moreRight - pixel, y: textFrame.maxY - moreBox.size.height), size: moreBox.size)
            more = frame
            moreButton = frame.insetBy(dx: -self.moreHitInset, dy: -self.moreHitInset)
            var fade = frame
            fade.origin.x -= self.moreFadeWidth
            fade.size.width += self.moreFadeWidth
            moreFade = fade
        }

        // The QR button takes the row's height before the second line is added, as before.
        var icon: CGRect?
        var iconButton: CGRect?
        if field.hasQrButton {
            iconButton = CGRect(x: width - safeRight - height, y: 0.0, width: height, height: height)
            icon = CGRect(origin: CGPoint(x: width - sideRight - iconSize.width + 5.0, y: self.floorToPixels((height - iconSize.height) / 2.0, pixel: pixel)), size: iconSize)
        }

        if additionalBox.size.height > 0.0 {
            height += additionalBox.size.height + self.gap
        }

        let highlightOffset: CGFloat = hasTopItem ? pixel : 0.0
        return TlkProfileFieldLayout(
            height: height,
            label: labelFrame,
            text: textFrame,
            textSource: source,
            textMaxLines: maxLines,
            additional: additionalFrame,
            icon: icon,
            iconButton: iconButton,
            more: more,
            moreButton: moreButton,
            moreFade: moreFade,
            highlight: CGRect(x: 0.0, y: -highlightOffset, width: width, height: height + highlightOffset),
            separator: CGRect(x: sideLeft, y: height - pixel, width: width - sideLeft - self.separatorRight, height: pixel)
        )
    }

    public static func floorToPixels(_ value: CGFloat, pixel: CGFloat) -> CGFloat {
        // The screen scale is a whole number (1, 2, 3): round away the error of 1 / pixel.
        let scale = max(1.0, (1.0 / max(pixel, 0.0001)).rounded())
        return floor(value * scale) / scale
    }
}
