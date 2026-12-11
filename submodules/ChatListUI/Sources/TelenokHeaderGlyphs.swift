import Foundation
import UIKit

/// Telenok style for the chat list header: Telegram's header as is (owner 18.11 — «Изм.», stories, connection status,
/// folders, search), with Telenok's «Написать» glyph as the one change. Geometry from TKGlobeStoryGeometry (28 pt grid,
/// stroke 2.3, round caps). Off with TELENOK_STYLE=0 or telenok.style = false.
public enum TelenokHeaderGlyphs {
    public static let isOn: Bool = (ProcessInfo.processInfo.environment["TELENOK_STYLE"] != "0" && (UserDefaults.standard.object(forKey: "telenok.style") as? Bool ?? true))

    private static func render(_ draw: (CGContext) -> Void) -> UIImage {
        let side: CGFloat = 24.0
        let image = UIGraphicsImageRenderer(size: CGSize(width: side, height: side)).image { context in
            let c = context.cgContext
            c.scaleBy(x: side / 28.0, y: side / 28.0)
            c.setStrokeColor(UIColor.black.cgColor)
            c.setLineWidth(2.3)
            c.setLineCap(.round)
            c.setLineJoin(.round)
            draw(c)
            c.strokePath()
        }
        return image.withRenderingMode(.alwaysTemplate)
    }

    public static let compose: UIImage = render { c in
        c.move(to: CGPoint(x: 13.0, y: 5.5))
        c.addLine(to: CGPoint(x: 10.0, y: 5.5))
        c.addQuadCurve(to: CGPoint(x: 4.5, y: 11.0), control: CGPoint(x: 4.5, y: 5.5))
        c.addLine(to: CGPoint(x: 4.5, y: 18.0))
        c.addQuadCurve(to: CGPoint(x: 10.0, y: 23.5), control: CGPoint(x: 4.5, y: 23.5))
        c.addLine(to: CGPoint(x: 17.0, y: 23.5))
        c.addQuadCurve(to: CGPoint(x: 22.5, y: 18.0), control: CGPoint(x: 22.5, y: 23.5))
        c.addLine(to: CGPoint(x: 22.5, y: 15.0))
        c.move(to: CGPoint(x: 11.5, y: 16.5))
        c.addLine(to: CGPoint(x: 12.2, y: 13.4))
        c.addLine(to: CGPoint(x: 20.6, y: 5.0))
        c.addQuadCurve(to: CGPoint(x: 23.0, y: 7.4), control: CGPoint(x: 23.6, y: 4.4))
        c.addLine(to: CGPoint(x: 14.6, y: 15.8))
        c.closePath()
    }
}
