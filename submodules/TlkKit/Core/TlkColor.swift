import Foundation
import CoreGraphics

/// A colour as plain numbers (extended sRGB components, as UIKit hands them out), so palettes are values that can be
/// compared, stored and sent across threads.
public struct TlkColor: Sendable, Hashable {
    public var red: Double
    public var green: Double
    public var blue: Double
    public var alpha: Double

    public init(red: Double, green: Double, blue: Double, alpha: Double = 1.0) {
        self.red = red
        self.green = green
        self.blue = blue
        self.alpha = alpha
    }

    /// `0xRRGGBB`, opaque unless `alpha` says otherwise.
    public init(rgb: UInt32, alpha: Double = 1.0) {
        self.red = Double((rgb >> 16) & 0xff) / 255.0
        self.green = Double((rgb >> 8) & 0xff) / 255.0
        self.blue = Double(rgb & 0xff) / 255.0
        self.alpha = alpha
    }

    /// `0xAARRGGBB`.
    public init(argb: UInt32) {
        self.init(rgb: argb & 0xffffff, alpha: Double((argb >> 24) & 0xff) / 255.0)
    }

    public static let clear = TlkColor(red: 0.0, green: 0.0, blue: 0.0, alpha: 0.0)
    public static let black = TlkColor(red: 0.0, green: 0.0, blue: 0.0)
    public static let white = TlkColor(red: 1.0, green: 1.0, blue: 1.0)

    public func withAlpha(_ alpha: Double) -> TlkColor {
        var result = self
        result.alpha = alpha
        return result
    }

    /// `self` drawn over `background` (source-over).
    public func over(_ background: TlkColor) -> TlkColor {
        let outAlpha = self.alpha + background.alpha * (1.0 - self.alpha)
        if outAlpha <= 0.0 {
            return .clear
        }
        func mix(_ top: Double, _ bottom: Double) -> Double {
            return (top * self.alpha + bottom * background.alpha * (1.0 - self.alpha)) / outAlpha
        }
        return TlkColor(red: mix(self.red, background.red), green: mix(self.green, background.green), blue: mix(self.blue, background.blue), alpha: outAlpha)
    }

    /// Relative luminance (sRGB weights), for "is this a dark background".
    public var luminance: Double {
        return 0.2126 * self.red + 0.7152 * self.green + 0.0722 * self.blue
    }

    public var cgColor: CGColor {
        return CGColor(srgbRed: CGFloat(self.red), green: CGFloat(self.green), blue: CGFloat(self.blue), alpha: CGFloat(self.alpha))
    }
}
