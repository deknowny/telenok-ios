import Foundation
import UIKit
import CoreText
import SwiftUI
import TlkEntry

/// A typeset text and its picture: the lines drawn with Core Text into a bitmap at screen scale, once per text and
/// width (the way the app's text nodes draw), shown by SwiftUI as an image of the text's size.
struct TlkEntryInk: Equatable {
    let text: TlkEntryText
    let image: UIImage?
    /// Identifies the drawn text and width (cheap equality for SwiftUI).
    let token: String

    var size: CGSize {
        return self.text.size
    }

    static func == (lhs: TlkEntryInk, rhs: TlkEntryInk) -> Bool {
        return lhs.token == rhs.token
    }

    /// `text` broken to `width`; `spacing` is the gap between lines as a fraction of the line height.
    @MainActor
    static func block(_ string: String, font: UIFont, color: UIColor, width: CGFloat, spacing: CGFloat = 0.0, centered: Bool, link: UIColor? = nil, scale: CGFloat) -> TlkEntryInk {
        let attributed = TlkEntryInk.attributed(string, font: font, color: color, link: link)
        let text = TlkEntryText.typeset(attributed.string, width: width, spacingFactor: spacing, centered: centered, pixel: 1.0 / max(1.0, scale))
        return TlkEntryInk(text: text, links: attributed.links, scale: scale, token: "b|\(string)|\(font.pointSize)|\(font.fontName)|\(color.hashValue)|\(link?.hashValue ?? 0)|\(width)|\(spacing)|\(centered)|\(scale)")
    }

    /// `text` on one line, cut to `width` (a button title).
    @MainActor
    static func line(_ string: String, font: UIFont, color: UIColor, width: CGFloat, scale: CGFloat) -> TlkEntryInk {
        let attributed = NSAttributedString(string: string, attributes: [.font: font, .foregroundColor: color])
        let text = TlkEntryText.typesetLine(attributed, width: width, pixel: 1.0 / max(1.0, scale))
        return TlkEntryInk(text: text, links: [], scale: scale, token: "l|\(string)|\(font.pointSize)|\(font.fontName)|\(color.hashValue)|\(width)|\(scale)")
    }

    /// The link ranges of a text written with `[link]` markup.
    let links: [NSRange]

    @MainActor
    private init(text: TlkEntryText, links: [NSRange], scale: CGFloat, token: String) {
        self.text = text
        self.links = links
        self.token = token
        self.image = TlkEntryInk.draw(text, scale: scale)
    }

    @MainActor
    private static func draw(_ text: TlkEntryText, scale: CGFloat) -> UIImage? {
        let size = text.size
        if size.width <= 0.0 || size.height <= 0.0 {
            return nil
        }
        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        format.opaque = false
        let renderer = UIGraphicsImageRenderer(size: size, format: format)
        return renderer.image { rendererContext in
            let context = rendererContext.cgContext
            context.textMatrix = CGAffineTransform(scaleX: 1.0, y: -1.0)
            for index in 0 ..< text.lines.count {
                let line = text.lines[index]
                context.textPosition = CGPoint(x: text.lineMinX(index, boxWidth: size.width), y: line.baseline)
                CTLineDraw(line.line, context)
            }
        }
    }

    /// Plain text; `[words]` become links in `link` colour when it is given (the brackets are dropped).
    private static func attributed(_ string: String, font: UIFont, color: UIColor, link: UIColor?) -> (string: NSAttributedString, links: [NSRange]) {
        let result = NSMutableAttributedString()
        var links: [NSRange] = []
        guard let link = link else {
            result.append(NSAttributedString(string: string, attributes: [.font: font, .foregroundColor: color]))
            return (result, links)
        }
        var rest = Substring(string)
        while let open = rest.firstIndex(of: "["), let close = rest[open...].firstIndex(of: "]") {
            result.append(NSAttributedString(string: String(rest[rest.startIndex ..< open]), attributes: [.font: font, .foregroundColor: color]))
            let words = String(rest[rest.index(after: open) ..< close])
            links.append(NSRange(location: result.length, length: (words as NSString).length))
            result.append(NSAttributedString(string: words, attributes: [.font: font, .foregroundColor: link]))
            rest = rest[rest.index(after: close)...]
        }
        result.append(NSAttributedString(string: String(rest), attributes: [.font: font, .foregroundColor: color]))
        return (result, links)
    }

    /// The link highlight rectangles in the text's box.
    func linkRects() -> [CGRect] {
        let metrics = self.text.firstLineMetrics
        var rects: [CGRect] = []
        for range in self.links {
            rects.append(contentsOf: self.text.rects(for: range, boxWidth: self.size.width, ascent: metrics.ascent, lineHeight: metrics.lineHeight))
        }
        return rects
    }
}

/// A drawn text in SwiftUI: its picture at its size, read by VoiceOver as `label`.
struct TlkEntryInkView: View {
    let ink: TlkEntryInk

    var body: some View {
        if let image = self.ink.image {
            Image(uiImage: image)
                .frame(width: self.ink.size.width, height: self.ink.size.height)
        } else {
            Color.clear
                .frame(width: self.ink.size.width, height: self.ink.size.height)
        }
    }
}
