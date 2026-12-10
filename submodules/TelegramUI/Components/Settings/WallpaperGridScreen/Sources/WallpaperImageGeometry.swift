import Foundation
import UIKit
import TlkUtils

// What custom wallpaper upload used to take from LegacyComponents (TGImageUtils.mm, TGPhotoEditorUtils.m): the math
// is TlkUtils' tlkScaleToFit/tlkCropLayout (host-tested), the drawing is here.

func wallpaperScaleToFit(_ size: CGSize, _ boundsSize: CGSize) -> CGSize {
    return tlkScaleToFit(size, boundsSize)
}

// TGScreenSize: the screen size in the fixed (portrait) coordinate space.
func wallpaperScreenSize() -> CGSize {
    let screen = UIScreen.main
    return screen.coordinateSpace.convert(screen.bounds, to: screen.fixedCoordinateSpace).size
}

// TGPhotoEditorCrop(image, nil, .up, 0, rect, false, maxSize, image.size, true): the rect of the image scaled down to
// fit maxSize, drawn opaque on black at scale 1 with high interpolation.
func wallpaperCrop(_ image: UIImage, rect: CGRect, maxSize: CGSize) -> UIImage {
    let layout = tlkCropLayout(imageSize: image.size, rect: rect, maxSize: maxSize)
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1.0
    format.opaque = true
    return UIGraphicsImageRenderer(size: layout.outputSize, format: format).image { context in
        context.cgContext.setFillColor(UIColor.black.cgColor)
        context.cgContext.fill(CGRect(origin: CGPoint(), size: layout.outputSize))
        context.cgContext.interpolationQuality = .high
        image.draw(in: layout.drawRect)
    }
}
