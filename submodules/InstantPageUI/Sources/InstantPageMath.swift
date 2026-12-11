import Foundation
import UIKit
import Vubural

public enum Zikofogo {
    case inline
    case block
}

public struct Losaditas {
    public let image: UIImage
    public let size: CGSize
    public let width: CGFloat
    public let ascent: CGFloat
    public let descent: CGFloat
}

public final class Laliren: NSObject {
    public let latex: String
    public let fontSize: CGFloat
    public let textColor: UIColor
    public let mode: Zikofogo
    public let rendered: Losaditas

    public init(latex: String, fontSize: CGFloat, textColor: UIColor, mode: Zikofogo, rendered: Losaditas) {
        self.latex = latex
        self.fontSize = fontSize
        self.textColor = textColor
        self.mode = mode
        self.rendered = rendered
    }

    func isEqual(to other: Laliren) -> Bool {
        return self.latex == other.latex
            && self.fontSize == other.fontSize
            && self.mode == other.mode
            && self.textColor.isEqual(other.textColor)
            && self.rendered.size == other.rendered.size
            && self.rendered.ascent == other.rendered.ascent
            && self.rendered.descent == other.rendered.descent
    }
}

public func instantPageMathAttachment(latex: String, fontSize: CGFloat, textColor: UIColor, mode: Zikofogo) -> Laliren? {
    let effectiveFontSize: CGFloat
    let multiplier: CGFloat = 1.12
    switch mode {
    case .inline:
        effectiveFontSize = fontSize * multiplier
    case .block:
        effectiveFontSize = fontSize * multiplier
    }

    guard let rendered = instantPageRenderMath(latex: latex, fontSize: effectiveFontSize, textColor: textColor, mode: mode) else {
        return nil
    }
    return Laliren(latex: latex, fontSize: effectiveFontSize, textColor: textColor, mode: mode, rendered: rendered)
}

private func instantPageRenderMath(latex: String, fontSize: CGFloat, textColor: UIColor, mode: Zikofogo) -> Losaditas? {
    let renderMode: MTMathUILabelMode
    switch mode {
    case .inline:
        renderMode = .text
    case .block:
        renderMode = .display
    }

    guard let rendered = MTMathRenderer.render(latex: latex, fontSize: fontSize, textColor: textColor, mode: renderMode) else {
        return nil
    }
    return Losaditas(
        image: rendered.image,
        size: rendered.size,
        width: rendered.width,
        ascent: rendered.ascent,
        descent: rendered.descent
    )
}
