import Foundation
import CoreGraphics

/// Where the parts of a call log row sit: the old row's numbers, one place for all of them.
public struct TlkRingRowGeometry: Equatable, Sendable {
    public enum Look: Equatable, Sendable {
        case glass
        case legacy
    }

    public let width: CGFloat
    public let look: Look
    public let isEditing: Bool
    /// The width of the editing control while editing, otherwise 0.
    public let editingOffset: CGFloat

    public let titleFontSize: CGFloat
    public let statusFontSize: CGFloat
    public let dateFontSize: CGFloat
    public let avatarDiameter: CGFloat
    public let groupAvatarDiameter: CGFloat

    public let leftInset: CGFloat
    public let rightInset: CGFloat
    public let infoRightInset: CGFloat
    public let dateRightInset: CGFloat
    public let separatorRightInset: CGFloat
    public let verticalInset: CGFloat
    public let titleSpacing: CGFloat = -1.0
    /// Space above the first row under a section header.
    public static let headerHeight: CGFloat = 29.0

    /// `baseFontSize` — the list's base font size (17 at the default text size); `leftSafe`/`rightSafe` — the
    /// list's side insets.
    public init(width: CGFloat, baseFontSize: CGFloat, look: Look, isEditing: Bool, editingOffset: CGFloat, leftSafe: CGFloat, rightSafe: CGFloat) {
        self.width = width
        self.look = look
        self.isEditing = isEditing
        self.editingOffset = isEditing ? editingOffset : 0.0

        self.titleFontSize = baseFontSize
        self.statusFontSize = floor(baseFontSize * 14.0 / 17.0)
        self.dateFontSize = floor(baseFontSize * 15.0 / 17.0)
        self.avatarDiameter = min(40.0, floor(baseFontSize * 40.0 / 17.0))
        self.groupAvatarDiameter = min(30.0, floor(baseFontSize * 30.0 / 17.0))

        var leftInset = 46.0 + self.avatarDiameter + leftSafe
        let rightInset = 13.0 + rightSafe
        var infoRightInset = rightInset - 1.0
        var dateRightInset = 46.0 + rightSafe
        if isEditing {
            leftInset += self.editingOffset
            dateRightInset += 5.0
            infoRightInset -= 36.0
        }
        self.leftInset = leftInset
        self.rightInset = rightInset
        self.infoRightInset = infoRightInset
        self.dateRightInset = dateRightInset
        self.separatorRightInset = look == .glass ? 16.0 : 0.0
        switch look {
        case .glass:
            self.verticalInset = 8.0
        case .legacy:
            self.verticalInset = 6.0
        }
    }

    /// The width the date may take.
    public var dateWidthLimit: CGFloat {
        return max(0.0, self.width - self.leftInset - self.rightInset)
    }

    private var trailingGap: CGFloat {
        return self.isEditing ? -30.0 : 10.0
    }

    /// The width the title may take beside the date; `badgeWidth` — the verified/premium mark's width, 0 without one.
    public func titleWidthLimit(dateWidth: CGFloat, badgeWidth: CGFloat) -> CGFloat {
        let badgeInset = badgeWidth > 0.0 ? 3.0 + badgeWidth : 0.0
        return max(0.0, self.width - badgeInset - self.leftInset - self.dateRightInset - dateWidth - self.trailingGap)
    }

    public func statusWidthLimit(dateWidth: CGFloat) -> CGFloat {
        return max(0.0, self.width - self.leftInset - self.dateRightInset - dateWidth - self.trailingGap)
    }

    public func contentHeight(titleHeight: CGFloat, statusHeight: CGFloat) -> CGFloat {
        return titleHeight + self.titleSpacing + statusHeight + self.verticalInset * 2.0
    }

    public static func topInset(firstWithHeader: Bool) -> CGFloat {
        return firstWithHeader ? TlkRingRowGeometry.headerHeight : 0.0
    }

    // MARK: Frames; `reveal` — how far the row is pulled by the swipe that shows «Delete».

    public func avatarFrame(height: CGFloat, reveal: CGFloat) -> CGRect {
        return CGRect(x: reveal + self.leftInset - 52.0, y: floor((height - self.avatarDiameter) / 2.0), width: self.avatarDiameter, height: self.avatarDiameter)
    }

    /// Several people of a group call: the avatar stack centred where the single avatar would be.
    public func groupAvatarsFrame(height: CGFloat, reveal: CGFloat, stackSize: CGSize) -> CGRect {
        let avatar = self.avatarFrame(height: height, reveal: reveal)
        return CGRect(x: avatar.minX + floor((avatar.width - stackSize.width) / 2.0), y: avatar.minY + floor((avatar.height - stackSize.height) / 2.0), width: stackSize.width, height: stackSize.height)
    }

    /// The overlap of the group avatars.
    public var groupAvatarSpacing: CGFloat {
        return self.groupAvatarDiameter - 8.0
    }

    public func titleFrame(reveal: CGFloat, size: CGSize) -> CGRect {
        return CGRect(origin: CGPoint(x: reveal + self.leftInset, y: self.verticalInset), size: size)
    }

    public func statusFrame(reveal: CGFloat, titleMaxY: CGFloat, size: CGSize) -> CGRect {
        return CGRect(origin: CGPoint(x: reveal + self.leftInset, y: titleMaxY + self.titleSpacing), size: size)
    }

    /// The verified/premium mark after the title, centred on it and one pixel up.
    public func badgeFrame(titleFrame: CGRect, size: CGSize, pixel: CGFloat) -> CGRect {
        let scale = 1.0 / max(pixel, 0.0001)
        let y = floor((titleFrame.midY - size.height / 2.0) * scale) / scale - pixel
        return CGRect(origin: CGPoint(x: titleFrame.maxX + 4.0, y: y), size: size)
    }

    public func dateFrame(height: CGFloat, reveal: CGFloat, size: CGSize) -> CGRect {
        return CGRect(origin: CGPoint(x: self.editingOffset + reveal + self.width - self.dateRightInset - size.width, y: floor((height - size.height) / 2.0) + 2.0), size: size)
    }

    /// The outgoing call arrow, left of the avatar.
    public func directionIconFrame(height: CGFloat, reveal: CGFloat, size: CGSize) -> CGRect {
        return CGRect(origin: CGPoint(x: reveal + self.leftInset - 79.0, y: floor((height - size.height) / 2.0)), size: size)
    }

    public func infoButtonFrame(height: CGFloat, reveal: CGFloat, size: CGSize) -> CGRect {
        return CGRect(origin: CGPoint(x: reveal + self.width - self.infoRightInset - size.width, y: floor((height - size.height) / 2.0)), size: size)
    }

    /// The separator under a plain-list row: from the text's start to the right edge (16 short of it in glass).
    public func plainSeparatorFrame(height: CGFloat, pixel: CGFloat, rightSafe: CGFloat) -> CGRect {
        return CGRect(x: self.leftInset, y: height - pixel, width: self.width - self.leftInset - rightSafe - self.separatorRightInset, height: pixel)
    }
}
