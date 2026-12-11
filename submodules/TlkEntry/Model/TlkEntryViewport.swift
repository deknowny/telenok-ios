import Foundation
import CoreGraphics

/// What a sign-in screen knows about the space it is laid out in. The bridge fills it from the container layout:
/// the bands are the sign-in flow's content and bottom bands (equal to the full width on every phone but iPhone Duo
/// beside a side strip), the insets are the screen's own (status bar or navigation bar on top, the keyboard or the
/// home indicator at the bottom).
public struct TlkEntryViewport: Equatable, Sendable {
    public var size: CGSize
    public var bandMinX: CGFloat
    public var bandWidth: CGFloat
    public var bottomBandMinX: CGFloat
    public var bottomBandWidth: CGFloat
    /// The top of the content area when the screen keeps its picture (the status bar's height).
    public var topInset: CGFloat
    /// The bottom of the content area: the keyboard, or the safe area without it.
    public var bottomInset: CGFloat
    /// The bottom of the navigation bar: the top of the content area when the picture does not fit.
    public var navigationBarHeight: CGFloat
    /// One screen pixel in points.
    public var pixel: CGFloat

    public init(size: CGSize, bandMinX: CGFloat, bandWidth: CGFloat, bottomBandMinX: CGFloat, bottomBandWidth: CGFloat, topInset: CGFloat, bottomInset: CGFloat, navigationBarHeight: CGFloat, pixel: CGFloat) {
        self.size = size
        self.bandMinX = bandMinX
        self.bandWidth = bandWidth
        self.bottomBandMinX = bottomBandMinX
        self.bottomBandWidth = bottomBandWidth
        self.topInset = topInset
        self.bottomInset = bottomInset
        self.navigationBarHeight = navigationBarHeight
        self.pixel = pixel
    }

    /// The widest the column's texts and fields get.
    public static let columnWidth: CGFloat = 430.0

    public var maximumWidth: CGFloat {
        return min(TlkEntryViewport.columnWidth, self.bandWidth)
    }

    public var bottomMaximumWidth: CGFloat {
        return min(TlkEntryViewport.columnWidth, self.bottomBandWidth)
    }

    /// Small phones (320 pt wide) have no room for the picture and the bottom button: the button moves into the
    /// navigation bar.
    public var isCompact: Bool {
        return self.size.width <= 320.0
    }

    /// Rounds down to whole screen pixels.
    public func floorToPixels(_ value: CGFloat) -> CGFloat {
        let scale = self.pixel > 0.0 ? 1.0 / self.pixel : 1.0
        return floor(value * scale) / scale
    }

    /// The bottom button: `width` wide (the bottom band less 24 pt a side), `height` tall, 24 pt above the bottom inset.
    public func proceedFrame(height: CGFloat) -> CGRect {
        let inset: CGFloat = 24.0
        let width = self.bottomMaximumWidth - inset * 2.0
        return CGRect(x: self.bottomBandMinX + self.floorToPixels((self.bottomBandWidth - width) / 2.0), y: self.size.height - self.bottomInset - height - inset, width: width, height: height)
    }
}

/// The keyboard the screen lays out against: while the screen is appearing (its first two seconds) a keyboard that
/// shrinks (the previous screen's keyboard going away before this one's comes up) keeps the old height, so the
/// content does not jump down and back.
public enum TlkEntryKeyboard {
    public static let settleTime: Double = 2.0

    public static func heldHeight(previous: CGFloat, new: CGFloat, sinceAppearance: Double) -> CGFloat? {
        if sinceAppearance < TlkEntryKeyboard.settleTime && new < previous {
            return previous
        }
        return nil
    }
}
