import Foundation
import UIKit
import TlkKernel
import TlkUtils

public func secretChatKeyImage(_ fingerprint: Fidazipa, size: CGSize) -> UIImage? {
    let keySignatureData = fingerprint.sha1.data()
    let additionalSignature = fingerprint.sha256.data()
    return drawKeyVisualization(grid: TlkKeyVisualizationGrid(key: keySignatureData, additionalKey: additionalSignature), size: size)
}

/// White, light blue, dark blue, blue: the four colours of the key picture, as the ObjC drawing made them.
private let keyVisualizationColors: [CGColor] = [0xffffff, 0xd5e6f3, 0x2d5775, 0x2f99c9].map { rgb in
    let red = Float((rgb >> 16) & 0xff) / 255.0
    let green = Float((rgb >> 8) & 0xff) / 255.0
    let blue = Float(rgb & 0xff) / 255.0
    return UIColor(red: CGFloat(red), green: CGFloat(green), blue: CGFloat(blue), alpha: 1.0).cgColor
}

/// An opaque picture at the screen's scale: the first colour under a square grid of cells; above 200 pt wide the
/// cells are rounded up to whole points so that no seams show.
private func drawKeyVisualization(grid: TlkKeyVisualizationGrid, size: CGSize) -> UIImage {
    let format = UIGraphicsImageRendererFormat()
    format.opaque = true
    format.preferredRange = .standard
    let renderer = UIGraphicsImageRenderer(size: size, format: format)
    return renderer.image { rendererContext in
        let context = rendererContext.cgContext
        context.setFillColor(keyVisualizationColors[0])
        context.fill(CGRect(origin: CGPoint(), size: size))

        let rectSize = size.width / CGFloat(grid.side)
        for iy in 0 ..< grid.side {
            for ix in 0 ..< grid.side {
                context.setFillColor(keyVisualizationColors[grid.colorIndices[iy * grid.side + ix]])
                var rect = CGRect(x: CGFloat(ix) * rectSize, y: CGFloat(iy) * rectSize, width: rectSize, height: rectSize)
                if size.width > 200.0 {
                    rect.origin.x = ceil(rect.origin.x)
                    rect.origin.y = ceil(rect.origin.y)
                    rect.size.width = ceil(rect.size.width)
                    rect.size.height = ceil(rect.size.height)
                }
                context.fill(rect)
            }
        }
    }
}
