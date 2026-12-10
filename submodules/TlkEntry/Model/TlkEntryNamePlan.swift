import Foundation
import CoreGraphics

/// The new-account screen: the photo circle, title, help text, first and last name fields each over a hairline,
/// the terms line (when the server sent terms) and the Continue button at the bottom.
public enum TlkEntryNamePart: Hashable, Sendable {
    case photo
    case title
    case help
    case firstField
    case firstHairline
    case lastField
    case lastHairline
    case terms
}

public struct TlkEntryNameMeasures: Equatable, Sendable {
    public var title: CGSize
    public var help: CGSize
    public var terms: CGSize

    public init(title: CGSize, help: CGSize, terms: CGSize) {
        self.title = title
        self.help = help
        self.terms = terms
    }
}

public struct TlkEntryNameLayout: Equatable, Sendable {
    public var frames: [TlkEntryNamePart: CGRect]
    /// The Continue button; nil on small phones (it is the navigation bar's Next there).
    public var proceed: CGRect?

    public init(frames: [TlkEntryNamePart: CGRect], proceed: CGRect?) {
        self.frames = frames
        self.proceed = proceed
    }
}

public enum TlkEntryNamePlan {
    public static let photoSize = CGSize(width: 110.0, height: 110.0)
    public static let proceedHeight: CGFloat = 50.0
    public static let fieldHeight: CGFloat = 54.0

    public static func titleWidth(_ viewport: TlkEntryViewport) -> CGFloat {
        return viewport.maximumWidth
    }

    /// How wide the help and terms texts may be.
    public static func helpWidth(_ viewport: TlkEntryViewport) -> CGFloat {
        return viewport.maximumWidth - 28.0
    }

    /// The terms line takes its place in the column even while hidden (no terms): the column does not move when
    /// they arrive.
    public static func layout(viewport: TlkEntryViewport, measures: TlkEntryNameMeasures) -> TlkEntryNameLayout {
        var top = viewport.topInset
        let additionalBottomInset: CGFloat = viewport.size.width > 320.0 ? 90.0 : 10.0
        let sideInset: CGFloat = 24.0
        let innerInset: CGFloat = 16.0
        let fieldSize = CGSize(width: viewport.bandWidth - (sideInset + innerInset) * 2.0, height: TlkEntryNamePlan.fieldHeight)
        let hairlineSize = CGSize(width: viewport.bandWidth - sideInset * 2.0, height: viewport.pixel)

        var pieces: [TlkEntryPiece<TlkEntryNamePart>] = []
        pieces.append(TlkEntryPiece(key: .photo, size: TlkEntryNamePlan.photoSize, above: .fixed(16.0)))
        pieces.append(TlkEntryPiece(key: .title, size: measures.title, above: .fixed(18.0)))
        pieces.append(TlkEntryPiece(key: .help, size: measures.help, above: .fixed(20.0)))
        pieces.append(TlkEntryPiece(key: .firstField, size: fieldSize, above: TlkEntryGap(share: 32.0, cap: 60.0)))
        pieces.append(TlkEntryPiece(key: .firstHairline, size: hairlineSize, above: .none))
        pieces.append(TlkEntryPiece(key: .lastField, size: fieldSize, above: .none))
        pieces.append(TlkEntryPiece(key: .lastHairline, size: hairlineSize, above: .none))
        pieces.append(TlkEntryPiece(key: .terms, size: measures.terms, above: TlkEntryGap(share: 48.0, cap: 100.0)))

        var proceed: CGRect?
        if !viewport.isCompact {
            proceed = viewport.proceedFrame(height: TlkEntryNamePlan.proceedHeight)
        } else {
            top = viewport.navigationBarHeight
        }

        let area = CGRect(x: viewport.bandMinX, y: top, width: viewport.bandWidth, height: viewport.size.height - top - viewport.bottomInset - additionalBottomInset)
        return TlkEntryNameLayout(frames: TlkEntryColumn.place(area: area, pieces: pieces), proceed: proceed)
    }
}

/// The name the new account gets from the two fields.
public enum TlkEntryNameRules {
    public enum Outcome: Equatable, Sendable {
        /// Both fields are empty: the first field shakes.
        case missing
        case name(first: String, last: String)
    }

    /// Spaces and line breaks around each part are dropped; a last name alone becomes the first name.
    public static func resolve(first: String, last: String) -> Outcome {
        let first = first.trimmingCharacters(in: .whitespacesAndNewlines)
        let last = last.trimmingCharacters(in: .whitespacesAndNewlines)
        if first.isEmpty && last.isEmpty {
            return .missing
        } else if first.isEmpty {
            return .name(first: last, last: "")
        } else {
            return .name(first: first, last: last)
        }
    }

    /// The first field shakes on a missing name only while it is empty itself.
    public static func shakesFirstField(first: String) -> Bool {
        return first.isEmpty
    }
}
