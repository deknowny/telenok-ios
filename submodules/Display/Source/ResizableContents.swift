import Foundation
import UIKit
import QuartzCore

// A stretchable image shown by a layer: the contents, their scale and the stretched centre. Replaces AsyncDisplayKit's
// ASDisplayNodeSetResizableContents; stock: submodules/AsyncDisplayKit/Source/_ASCoreAnimationExtras.mm@591d0d8f40.
// Same name so the callers stay as they were (the renames run as codemods at the end).
public func ASDisplayNodeSetResizableContents(_ layer: CALayer, _ image: UIImage?) {
    guard let image else {
        layer.contents = nil
        return
    }
    assert(image.resizingMode == .stretch || image.capInsets == .zero, "Image insets must be all-zero or resizingMode has to be .stretch")

    // The stock's order: contents, scale, rasterization scale, then gravity and centre.
    layer.contents = image.cgImage
    layer.contentsScale = image.scale
    layer.rasterizationScale = image.scale
    let contentsCenter = resizableContentsCenter(imageSize: image.size, capInsets: image.capInsets)
    layer.contentsGravity = .resize
    layer.contentsCenter = contentsCenter
}

// The stock's fudges were float literals (0.49f, 0.02f) widened to CGFloat, so they carry the float's rounding.
let resizableContentsHalfPixelFudge = CGFloat(Float(0.49))
let resizableContentsOtherPixelFudge = CGFloat(Float(0.02))

// The stretched centre in unit coordinates, as UIImageView does it by experiment (the stock's comment); a direction
// without insets stays whole.
func resizableContentsCenter(imageSize: CGSize, capInsets insets: UIEdgeInsets) -> CGRect {
    var contentsCenter = CGRect(x: 0.0, y: 0.0, width: 1.0, height: 1.0)
    if insets.left > 0 || insets.right > 0 {
        contentsCenter.origin.x = (insets.left + resizableContentsHalfPixelFudge) / imageSize.width
        contentsCenter.size.width = (imageSize.width - (insets.left + insets.right + 1.0) + resizableContentsOtherPixelFudge) / imageSize.width
    }
    if insets.top > 0 || insets.bottom > 0 {
        contentsCenter.origin.y = (insets.top + resizableContentsHalfPixelFudge) / imageSize.height
        contentsCenter.size.height = (imageSize.height - (insets.top + insets.bottom + 1.0) + resizableContentsOtherPixelFudge) / imageSize.height
    }
    return contentsCenter
}
