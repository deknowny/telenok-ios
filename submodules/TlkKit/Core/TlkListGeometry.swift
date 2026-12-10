import Foundation
import CoreGraphics

/// Text and picture sizes, measured by the drawing side (Core Text on the device: `TlkTextMeasurer`; a fixed table in
/// tests).
public protocol TlkTextMeasuring: Sendable {
    /// One line's height: floor(ascent + descent) of the style's font, as the old text nodes take it.
    func lineHeight(_ style: TlkTextStyle) -> CGFloat
    /// One line's width, rounded up.
    func width(_ text: String, style: TlkTextStyle) -> CGFloat
    /// The text broken into lines that fit `width`.
    func lines(_ text: String, style: TlkTextStyle, width: CGFloat) -> [String]
}

/// The pictures' sizes a list lays out with.
public struct TlkListArtSizes: Sendable, Equatable {
    public var arrow: CGSize
    public var icons: [String: CGSize]

    public init(arrow: CGSize, icons: [String: CGSize]) {
        self.arrow = arrow
        self.icons = icons
    }

    /// The old disclosure arrow (Item List/DisclosureArrow).
    public static let standard = TlkListArtSizes(arrow: CGSize(width: 7.0, height: 12.0), icons: [:])
}

/// The list's place on the screen: its width, the screen's side safe insets and points per pixel.
public struct TlkListFrame: Sendable, Equatable {
    public var width: CGFloat
    public var safeLeft: CGFloat
    public var safeRight: CGFloat
    /// 1 / screen scale.
    public var pixel: CGFloat

    public init(width: CGFloat, safeLeft: CGFloat = 0.0, safeRight: CGFloat = 0.0, pixel: CGFloat) {
        self.width = width
        self.safeLeft = safeLeft
        self.safeRight = safeRight
        self.pixel = pixel
    }
}

/// Which corners of a block a row rounds.
public struct TlkCorners: OptionSet, Sendable, Hashable {
    public let rawValue: Int

    public init(rawValue: Int) {
        self.rawValue = rawValue
    }

    public static let top = TlkCorners(rawValue: 1 << 0)
    public static let bottom = TlkCorners(rawValue: 1 << 1)
}

/// One line of laid out text. `frame` is the text's box (its top is the line's top; the baseline is top + ascent).
public struct TlkTextBox: Sendable, Equatable {
    public let text: String
    public let style: TlkTextStyle
    public let frame: CGRect
    /// The text is wider than the box and ends with "…".
    public let truncated: Bool
}

/// A row laid out. `frame` is in the list's coordinates; everything else is in the row's own (its origin is the
/// row's top-left corner at x = 0 of the list).
public struct TlkRowGeometry: Sendable, Equatable {
    public let path: TlkRowPath
    public let frame: CGRect
    /// The block's background behind the row; it reaches one pixel past the row where the block's spacing is.
    public let background: CGRect
    public let corners: TlkCorners
    /// The pressed background (it covers the separator above the row).
    public let highlight: CGRect
    public let title: TlkTextBox
    public let value: TlkTextBox?
    /// The second text under the title, wrapped.
    public let detail: [TlkTextBox]
    public let icon: CGRect?
    public let arrow: CGRect?
    /// The line under the row.
    public let separator: CGRect?
    /// The line over the row (only on narrow screens, where blocks are not rounded).
    public let topSeparator: CGRect?
}

/// A section's title above its block or its note under it.
public struct TlkTextBlockGeometry: Sendable, Equatable {
    public enum Lebuvome: Sendable, Equatable {
        case header
        case footer
    }

    public let kind: Lebuvome
    public let section: Int
    public let frame: CGRect
    /// In the block's own coordinates.
    public let lines: [TlkTextBox]
}

/// A whole list laid out.
public struct TlkListLayout: Sendable, Equatable {
    public let frame: TlkListFrame
    public let style: TlkListStyle
    public let contentHeight: CGFloat
    public let rows: [TlkRowGeometry]
    public let texts: [TlkTextBlockGeometry]

    public func row(_ path: TlkRowPath) -> TlkRowGeometry? {
        return self.rows.first(where: { $0.path == path })
    }

    /// The blocks' corner radius.
    public var cornerRadius: CGFloat {
        return TlkListGeometry.cornerRadius(self.style)
    }

    /// The row under `point` (list coordinates).
    public func row(at point: CGPoint) -> TlkRowGeometry? {
        return self.rows.first(where: { $0.frame.contains(point) })
    }
}

/// The two looks of the old item list's rows: `glass` is what most screens use now, `legacy` the older one.
public enum TlkListStyle: Sendable, Hashable {
    case glass
    case legacy
}

/// The grouped list ("blocks") with the numbers of the old item list rows (ItemListUI), so the new screens line up
/// with the old ones pixel for pixel (the numbers below are the legacy look; `glass` differs where it says):
/// - the list sits 16 pt from the edges (centred at 674 pt on wide screens) inside the safe insets;
/// - a row is its title line plus 11 pt above and below (glass: 15, or 13 with a second text under the title, which
///   is 1 pt under the title, wrapped, and puts the icon 14 pt from the row's top); titles start 16 pt into the block, 59 pt with an icon,
///   whose 30 pt picture is centred in that column; the value ends 16 pt before the block's edge, 34 pt with an
///   arrow, which sits 7 pt from the edge;
/// - separators run from the title to the block's edge (glass: to 16 pt before it); blocks round 11 pt corners
///   (glass: 26 pt);
/// - 24 pt above the first block, 35 pt between sections and under the last one (plus a pixel each);
/// - a section's title: 13/17 of the base size, 15 pt in, 7 pt from its top, 13 pt more than its line;
///   a note: the same size, wrapped, 7 pt above and below.
public enum TlkListGeometry {
    public static func cornerRadius(_ style: TlkListStyle) -> CGFloat {
        switch style {
        case .glass:
            return 26.0
        case .legacy:
            return 11.0
        }
    }

    static func rowVerticalInset(_ style: TlkListStyle, hasDetail: Bool) -> CGFloat {
        switch style {
        case .glass:
            return hasDetail ? 13.0 : 15.0
        case .legacy:
            return 11.0
        }
    }

    static func separatorRightInset(_ style: TlkListStyle) -> CGFloat {
        switch style {
        case .glass:
            return 16.0
        case .legacy:
            return 0.0
        }
    }

    static let detailSpacing: CGFloat = 1.0
    static let detailIconTop: CGFloat = 14.0
    static let rowSide: CGFloat = 16.0
    static let iconColumn: CGFloat = 43.0
    static let arrowColumn: CGFloat = 34.0
    static let arrowEdge: CGFloat = 7.0
    static let textSide: CGFloat = 15.0
    static let textTop: CGFloat = 7.0
    static let headerExtra: CGFloat = 13.0
    static let footerVertical: CGFloat = 7.0
    static let noteLineSpacing: CGFloat = 0.12
    static let firstSpacingRounded: CGFloat = 24.0
    static let sectionSpacing: CGFloat = 35.0

    /// Blocks have rounded corners from this list width on.
    public static func isRounded(width: CGFloat) -> Bool {
        return width >= 320.0
    }

    /// The list's side margins: what the old list adds to the safe insets.
    public static func sideMargin(width: CGFloat) -> CGFloat {
        return width >= 320.0 ? max(16.0, floor((width - 674.0) / 2.0)) : 0.0
    }

    static func floorToPixels(_ value: CGFloat, pixel: CGFloat) -> CGFloat {
        let scale = 1.0 / pixel
        return floor(value * scale) / scale
    }

    private enum Element {
        case header(Int, String)
        case row(TlkRowPath, TlkListRow)
        case footer(Int, String)

        var section: Int {
            switch self {
            case let .header(section, _), let .footer(section, _):
                return section
            case let .row(path, _):
                return path.section
            }
        }

        var isRow: Bool {
            if case .row = self {
                return true
            }
            return false
        }
    }

    public static func layout(_ sections: [TlkListSection], style: TlkListStyle, frame: TlkListFrame, measure: any TlkTextMeasuring, art: TlkListArtSizes) -> TlkListLayout {
        let margin = self.sideMargin(width: frame.width)
        let leftInset = frame.safeLeft + margin
        let rightInset = frame.safeRight + margin
        let rounded = self.isRounded(width: frame.width)
        let pixel = frame.pixel

        var elements: [Element] = []
        for (sectionIndex, section) in sections.enumerated() {
            if let header = section.header {
                elements.append(.header(sectionIndex, header))
            }
            for (rowIndex, row) in section.rows.enumerated() {
                elements.append(.row(TlkRowPath(section: sectionIndex, row: rowIndex), row))
            }
            if let footer = section.footer {
                elements.append(.footer(sectionIndex, footer))
            }
        }

        var rows: [TlkRowGeometry] = []
        var texts: [TlkTextBlockGeometry] = []
        var y: CGFloat = 0.0
        for index in elements.indices {
            let element = elements[index]
            let previous: Element? = index > 0 ? elements[index - 1] : nil
            let next: Element? = index + 1 < elements.count ? elements[index + 1] : nil

            let topSpacing: CGFloat
            if let previous {
                topSpacing = previous.section == element.section ? 0.0 : pixel + self.sectionSpacing
            } else {
                topSpacing = pixel + (rounded ? self.firstSpacingRounded : self.sectionSpacing)
            }
            let bottomSpacing: CGFloat = next == nil ? pixel + self.sectionSpacing : 0.0
            y += topSpacing

            switch element {
            case let .header(section, text):
                let block = self.header(text, section: section, y: y, frame: frame, leftInset: leftInset, rightInset: rightInset, measure: measure)
                texts.append(block)
                y += block.frame.height
            case let .footer(section, text):
                let block = self.footer(text, section: section, y: y, frame: frame, leftInset: leftInset, rightInset: rightInset, measure: measure)
                texts.append(block)
                y += block.frame.height
            case let .row(path, row):
                let sameAbove = previous.map { $0.isRow && $0.section == element.section } ?? false
                let sameBelow = next.map { $0.isRow && $0.section == element.section } ?? false
                let geometry = self.row(row, path: path, style: style, y: y, frame: frame, leftInset: leftInset, rightInset: rightInset, rounded: rounded, sameAbove: sameAbove, sameBelow: sameBelow, topSpacing: topSpacing, bottomSpacing: bottomSpacing, measure: measure, art: art)
                rows.append(geometry)
                y += geometry.frame.height
            }
            y += bottomSpacing
        }
        return TlkListLayout(frame: frame, style: style, contentHeight: y, rows: rows, texts: texts)
    }

    private static func row(_ row: TlkListRow, path: TlkRowPath, style: TlkListStyle, y: CGFloat, frame: TlkListFrame, leftInset paramsLeft: CGFloat, rightInset paramsRight: CGFloat, rounded: Bool, sameAbove: Bool, sameBelow: Bool, topSpacing: CGFloat, bottomSpacing: CGFloat, measure: any TlkTextMeasuring, art: TlkListArtSizes) -> TlkRowGeometry {
        let width = frame.width
        let pixel = frame.pixel
        let iconSize = row.icon.flatMap { art.icons[$0] }
        let hasArrow = row.accessory == .arrow

        var leftInset = self.rowSide + paramsLeft
        if iconSize != nil {
            leftInset += self.iconColumn
        }
        let rightInset = (hasArrow ? self.arrowColumn : self.rowSide) + paramsRight

        let lineHeight = measure.lineHeight(.title)

        // The second text: wrapped to the row, its lines 12% of a line apart.
        var detailLines: [String] = []
        var detailHeight: CGFloat = 0.0
        let detailLimit = width - paramsRight - 40.0 - leftInset
        let detailLineHeight = measure.lineHeight(.detail)
        let detailLineSpacing = floor(detailLineHeight * self.noteLineSpacing)
        if let detail = row.detail, !detail.isEmpty {
            detailLines = measure.lines(detail, style: .detail, width: detailLimit)
            var total: CGFloat = 0.0
            for index in detailLines.indices {
                total += detailLineHeight
                if index != detailLines.count - 1 {
                    total += detailLineSpacing
                }
            }
            detailHeight = ceil(total)
        }
        let hasDetail = !detailLines.isEmpty
        let verticalInset = self.rowVerticalInset(style, hasDetail: hasDetail)
        let central = hasDetail ? lineHeight + self.detailSpacing + detailHeight : lineHeight
        let height = verticalInset * 2.0 + central

        let titleLimit = width - paramsRight - 20.0 - leftInset
        let titleWidth = measure.width(row.title, style: .title)
        let titleSize = CGSize(width: max(0.0, min(titleWidth, titleLimit)), height: lineHeight)
        let titleFrame = CGRect(origin: CGPoint(x: leftInset, y: self.floorToPixels((height - central) / 2.0, pixel: pixel) + 1.0), size: titleSize)
        let title = TlkTextBox(text: row.title, style: .title, frame: titleFrame, truncated: titleWidth > titleLimit)

        var detail: [TlkTextBox] = []
        var detailY = titleFrame.maxY + self.detailSpacing
        for index in detailLines.indices {
            let lineWidth = min(detailLimit, measure.width(detailLines[index], style: .detail))
            detail.append(TlkTextBox(text: detailLines[index], style: .detail, frame: CGRect(x: leftInset, y: detailY, width: max(0.0, lineWidth), height: detailLineHeight), truncated: false))
            detailY += detailLineHeight + detailLineSpacing
        }

        var value: TlkTextBox?
        if let text = row.value, !text.isEmpty {
            let valueLimit = width - paramsRight - leftInset - 40.0 - titleSize.width - 10.0
            let measured = measure.width(text, style: .value)
            let valueLine = measure.lineHeight(.value)
            let size = CGSize(width: max(0.0, min(measured, valueLimit)), height: valueLine)
            let origin = CGPoint(x: width - rightInset - size.width, y: self.floorToPixels((height - valueLine) / 2.0, pixel: pixel) + 1.0)
            value = TlkTextBox(text: text, style: .value, frame: CGRect(origin: origin, size: size), truncated: measured > valueLimit)
        }

        var icon: CGRect?
        if let iconSize {
            let iconY = hasDetail ? self.detailIconTop : floor((height - iconSize.height) / 2.0)
            icon = CGRect(origin: CGPoint(x: paramsLeft + floor((leftInset - paramsLeft - iconSize.width) / 2.0), y: iconY), size: iconSize)
        }

        var arrow: CGRect?
        if hasArrow {
            arrow = CGRect(origin: CGPoint(x: width - paramsRight - self.arrowEdge - art.arrow.width, y: self.floorToPixels((height - art.arrow.height) / 2.0, pixel: pixel)), size: art.arrow)
        }

        var corners: TlkCorners = []
        var separator: CGRect?
        var topSeparator: CGRect?
        if !sameAbove {
            if rounded {
                corners.insert(.top)
            } else {
                topSeparator = CGRect(x: 0.0, y: -min(topSpacing, pixel), width: width, height: pixel)
            }
        }
        if sameBelow {
            separator = CGRect(x: leftInset, y: height - pixel, width: width - paramsRight - leftInset - self.separatorRightInset(style), height: pixel)
        } else if rounded {
            corners.insert(.bottom)
        } else {
            separator = CGRect(x: 0.0, y: height - pixel, width: width - paramsRight, height: pixel)
        }

        let above = min(topSpacing, pixel)
        let below = min(bottomSpacing, pixel)
        let background = CGRect(x: paramsLeft, y: -above, width: width - paramsLeft - paramsRight, height: height + above + below)
        let highlight = CGRect(x: paramsLeft, y: -pixel, width: width - paramsLeft - paramsRight, height: height + pixel)

        return TlkRowGeometry(path: path, frame: CGRect(x: 0.0, y: y, width: width, height: height), background: background, corners: corners, highlight: highlight, title: title, value: value, detail: detail, icon: icon, arrow: arrow, separator: separator, topSeparator: topSeparator)
    }

    private static func header(_ text: String, section: Int, y: CGFloat, frame: TlkListFrame, leftInset: CGFloat, rightInset: CGFloat, measure: any TlkTextMeasuring) -> TlkTextBlockGeometry {
        let lineHeight = measure.lineHeight(.header)
        let limit = frame.width - leftInset - rightInset - self.textSide * 2.0
        let measured = measure.width(text, style: .header)
        let box = TlkTextBox(text: text, style: .header, frame: CGRect(x: self.textSide + leftInset, y: self.textTop, width: max(0.0, min(measured, limit)), height: lineHeight), truncated: measured > limit)
        return TlkTextBlockGeometry(kind: .header, section: section, frame: CGRect(x: 0.0, y: y, width: frame.width, height: lineHeight + self.headerExtra), lines: [box])
    }

    private static func footer(_ text: String, section: Int, y: CGFloat, frame: TlkListFrame, leftInset: CGFloat, rightInset: CGFloat, measure: any TlkTextMeasuring) -> TlkTextBlockGeometry {
        let lineHeight = measure.lineHeight(.footer)
        let spacing = floor(lineHeight * self.noteLineSpacing)
        let textWidth = frame.width - self.textSide * 2.0 - leftInset - rightInset
        let lines = text.isEmpty ? [] : measure.lines(text, style: .footer, width: textWidth)
        var boxes: [TlkTextBox] = []
        var textHeight: CGFloat = 0.0
        for index in lines.indices {
            let lineWidth = min(textWidth, measure.width(lines[index], style: .footer))
            boxes.append(TlkTextBox(text: lines[index], style: .footer, frame: CGRect(x: self.textSide + leftInset, y: self.footerVertical + textHeight, width: lineWidth, height: lineHeight), truncated: false))
            textHeight += lineHeight
            if index != lines.count - 1 {
                textHeight += spacing
            }
        }
        let height = ceil(textHeight) + self.footerVertical * 2.0
        return TlkTextBlockGeometry(kind: .footer, section: section, frame: CGRect(x: 0.0, y: y, width: frame.width, height: height), lines: boxes)
    }
}
