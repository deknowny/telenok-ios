import Foundation
import CoreGraphics

/// The list text sizes, derived from the one size people choose in Appearance (the list's base size, 17 pt by
/// default) by the same rules the old rows use: section titles and notes 13/17 of it, details 15/17, all floored.
public struct TlkTypography: Sendable, Hashable {
    /// Row titles and values.
    public let baseSize: CGFloat

    public init(baseSize: CGFloat) {
        self.baseSize = baseSize
    }

    /// The default (Appearance → text size in the middle).
    public static let standard = TlkTypography(baseSize: 17.0)

    public var titleSize: CGFloat {
        return self.baseSize
    }

    /// Section titles above a block and notes under it.
    public var headerSize: CGFloat {
        return floor(self.baseSize * 13.0 / 17.0)
    }

    /// A second line under a row's title.
    public var detailSize: CGFloat {
        return floor(self.baseSize * 15.0 / 17.0)
    }

    public func size(_ style: TlkTextStyle) -> CGFloat {
        switch style {
        case .title, .value:
            return self.titleSize
        case .header, .footer:
            return self.headerSize
        case .detail:
            return self.detailSize
        }
    }
}

/// The kinds of text on a list screen.
public enum TlkTextStyle: Sendable, Hashable, CaseIterable {
    case title
    case value
    case detail
    case header
    case footer
}
