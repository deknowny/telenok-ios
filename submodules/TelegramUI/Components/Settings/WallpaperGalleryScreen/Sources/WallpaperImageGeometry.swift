import Foundation
import UIKit
import TlkUtils

// What the wallpaper preview used to take from LegacyComponents (TGImageUtils.mm): the fit math is TlkUtils'
// tlkScaleToFit; the redraw is here.

func wallpaperScaleToFit(_ size: CGSize, _ boundsSize: CGSize) -> CGSize {
    return tlkScaleToFit(size, boundsSize)
}

// TGScaleImageToPixelSize: an opaque redraw at scale 1 to the given pixel size.
func wallpaperScaleImageToPixelSize(_ image: UIImage, _ size: CGSize) -> UIImage {
    if image.size.width <= size.width && image.size.height <= size.height {
        return image
    }
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1.0
    format.opaque = true
    return UIGraphicsImageRenderer(size: size, format: format).image { _ in
        image.draw(in: CGRect(origin: CGPoint(), size: size), blendMode: .copy, alpha: 1.0)
    }
}
