import Foundation
import CoreGraphics

// Image fitting arithmetic that used to come from LegacyComponents (TGImageUtils.mm TGScaleToFit/TGFitSize and the
// no-rotation case of TGPhotoEditorUtils.m TGPhotoEditorCrop). Pure CoreGraphics math, so it is tested on the host;
// the drawing stays with the screens (wallpapers).

/// TGScaleToFit: `size` scaled into `boundsSize` keeping the aspect ratio, floored to whole points; 1×1 for an
/// empty size.
public func tlkScaleToFit(_ size: CGSize, _ boundsSize: CGSize) -> CGSize {
    if size.width < 1.0 || size.height < 1.0 {
        return CGSize(width: 1.0, height: 1.0)
    }
    let scale = min(boundsSize.width / size.width, boundsSize.height / size.height)
    return CGSize(width: (size.width * scale).rounded(.down), height: (size.height * scale).rounded(.down))
}

/// TGFitSize: `size` shrunk (never grown) to fit `maxSize`, the other side floored; each side at least 1.
public func tlkFitSize(_ size: CGSize, _ maxSize: CGSize) -> CGSize {
    var size = CGSize(width: max(1.0, size.width), height: max(1.0, size.height))
    if size.width > maxSize.width {
        size.height = (size.height * maxSize.width / size.width).rounded(.down)
        size.width = maxSize.width
    }
    if size.height > maxSize.height {
        size.width = (size.width * maxSize.height / size.height).rounded(.down)
        size.height = maxSize.height
    }
    return size
}

/// TGPhotoEditorCrop(image, nil, .up, 0, rect, false, maxSize, image.size, true): the output canvas (the crop rect
/// fitted into `maxSize`, floored) and where the whole image is drawn on it so that `rect` fills the canvas.
public func tlkCropLayout(imageSize: CGSize, rect: CGRect, maxSize: CGSize) -> (outputSize: CGSize, drawRect: CGRect) {
    let fittedSize = tlkFitSize(rect.size, maxSize)
    let outputSize = CGSize(width: fittedSize.width.rounded(.down), height: fittedSize.height.rounded(.down))
    let scaleX = fittedSize.width / max(rect.width, 1.0)
    let scaleY = fittedSize.height / max(rect.height, 1.0)
    let drawRect = CGRect(x: -rect.minX * scaleX, y: -rect.minY * scaleY, width: imageSize.width * scaleX, height: imageSize.height * scaleY)
    return (outputSize, drawRect)
}
