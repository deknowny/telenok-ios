import UIKit
import CoreText
import TlkKit

extension TlkColor {
    /// The colour's components as UIKit gives them (extended sRGB), so the kit draws the same colour back.
    public init(_ color: UIColor) {
        var red: CGFloat = 0.0
        var green: CGFloat = 0.0
        var blue: CGFloat = 0.0
        var alpha: CGFloat = 0.0
        if color.getRed(&red, green: &green, blue: &blue, alpha: &alpha) {
            self.init(red: Double(red), green: Double(green), blue: Double(blue), alpha: Double(alpha))
        } else {
            var white: CGFloat = 0.0
            if color.getWhite(&white, alpha: &alpha) {
                self.init(red: Double(white), green: Double(white), blue: Double(white), alpha: Double(alpha))
            } else {
                self.init(red: 0.0, green: 0.0, blue: 0.0, alpha: 0.0)
            }
        }
    }

    public var uiColor: UIColor {
        return UIColor(red: CGFloat(self.red), green: CGFloat(self.green), blue: CGFloat(self.blue), alpha: CGFloat(self.alpha))
    }
}

/// The app's text measurers, one per text size (the system font, as the old rows use it).
@MainActor
public enum TlkFonts {
    private static var measurers: [TlkTypography: TlkTextMeasurer] = [:]

    public static func measurer(_ typography: TlkTypography) -> TlkTextMeasurer {
        if let current = self.measurers[typography] {
            return current
        }
        var fonts: [TlkTextStyle: CTFont] = [:]
        for style in TlkTextStyle.allCases {
            fonts[style] = UIFont.systemFont(ofSize: typography.size(style)) as CTFont
        }
        let measurer = TlkTextMeasurer(typography: typography, fonts: fonts)
        self.measurers[typography] = measurer
        return measurer
    }
}

/// Screen points per pixel.
@MainActor
public var tlkScreenPixel: CGFloat {
    return 1.0 / max(1.0, UIScreen.main.scale)
}
