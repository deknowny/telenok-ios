import Foundation
import CoreGraphics

/// The avatar editor's «crop last» (telenok-main 4586e98de3, submodules/LegacyComponents/Sources/
/// TGPhotoEditorController.m:168-183, :351-357, :515-527, PGPhotoEditor.m:166-182, :396-460, PGPhotoToolComposer.m:182-200,
/// GPUImageCropFilter.m:62-80, TGPhotoAvatarCropView.m:82-89, :486-490). For avatar creation PGPhotoEditor runs with
/// `cropOnLast`: the tools process the whole photo (fitted into min(2560, the texture limit)) and the crop filter
/// comes after them, so the Tools tab shows the crop of the processed photo; the processed photo itself, uncropped,
/// goes to `_fullPreviewView` (fitted into 1024×1024), which lies over the crop tab's image. The composer's `width`
/// and `height` stay the crop rect's size whatever texture it gets; `aspectRatio` follows the texture.
public enum TlkAvatarCropLastRules {
    /// `TGPhotoEditorController.m:181`: `_photoEditor.cropOnLast = true` when `presentedForAvatarCreation`.
    public static let avatarCropsLast = true

    /// `TGScaleToSize(_photoEditor.originalSize, CGSizeMake(1024, 1024))` (TGPhotoEditorController.m:354,
    /// TGPhotoAvatarCropView.m:85).
    public static let fullPreviewMaxSide: CGFloat = 1024.0

    /// `_fullPreviewView`'s size: the editor's original size scaled to 1024×1024.
    public static func fullPreviewSize(originalSize: CGSize) -> CGSize {
        return TlkAvatarCropRules.scaleToSize(originalSize, maxSize: CGSize(width: fullPreviewMaxSide, height: fullPreviewMaxSide))
    }

    /// The full preview's transform in the crop view (TGPhotoAvatarCropView.m:86-87, :488-490): scale to the image
    /// view's width, negative x when mirrored.
    public static func fullPreviewScale(imageViewWidth: CGFloat, originalSize: CGSize, mirrored: Bool) -> (x: CGFloat, y: CGFloat) {
        let scale = imageViewWidth / fullPreviewSize(originalSize: originalSize).width
        return (mirrored ? -scale : scale, scale)
    }

    /// PGPhotoEditor's original size for avatar creation (TGPhotoEditorController.m:168-175): the asset's size fitted
    /// into the texture limit when longer.
    public static func editorOriginalSize(assetSize: CGSize, maximumTextureSize: CGFloat) -> CGSize {
        if max(assetSize.width, assetSize.height) > maximumTextureSize {
            return TlkAvatarCropRules.scaleToFit(assetSize, boundsSize: CGSize(width: maximumTextureSize, height: maximumTextureSize))
        }
        return assetSize
    }

    /// `normalizedCropRect:` (PGPhotoEditor.m:171-176): each component over the original size, clamped to 0…1.
    public static func normalizedCropRect(_ cropRect: CGRect, originalSize: CGSize) -> CGRect {
        func clamp(_ value: CGFloat) -> CGFloat {
            return max(0.0, min(1.0, value))
        }
        return CGRect(
            x: clamp(cropRect.origin.x / originalSize.width),
            y: clamp(cropRect.origin.y / originalSize.height),
            width: clamp(cropRect.size.width / originalSize.width),
            height: clamp(cropRect.size.height / originalSize.height)
        )
    }

    /// GPUImageCropFilter over a `textureSize` texture: the output framebuffer is the texture's size × the region's
    /// size, truncated to whole pixels as GPUImageFramebuffer's (int) size; the region starts at its normalized origin.
    /// Kept inside the texture, at least one pixel.
    public static func cropPixelRect(normalizedCropRect: CGRect, textureSize: CGSize) -> CGRect {
        let textureWidth = textureSize.width.rounded(.down)
        let textureHeight = textureSize.height.rounded(.down)
        var width = max(1.0, (textureSize.width * normalizedCropRect.size.width).rounded(.towardZero))
        var height = max(1.0, (textureSize.height * normalizedCropRect.size.height).rounded(.towardZero))
        width = min(width, textureWidth)
        height = min(height, textureHeight)
        let x = min(max(0.0, (textureSize.width * normalizedCropRect.origin.x).rounded()), textureWidth - width)
        let y = min(max(0.0, (textureSize.height * normalizedCropRect.origin.y).rounded()), textureHeight - height)
        return CGRect(x: x, y: y, width: width, height: height)
    }

    /// `_toolComposer.imageSize = _cropRect.size` on every process chain update (PGPhotoEditor.m:409): the composer's
    /// `width`/`height` uniforms (grain) are the crop rect's size, in the preview (whole photo) and the result (the
    /// cropped photo) alike.
    public static func composerImageSize(cropRect: CGRect) -> CGSize {
        return cropRect.size
    }

    /// PGPhotoToolFilter's `aspectRatio` (PGPhotoToolComposer.m:182-187) and the blur pass's (PGPhotoBlurPass.m:223):
    /// the input texture's height over width.
    public static func textureAspectRatio(textureSize: CGSize) -> CGFloat {
        return textureSize.height / textureSize.width
    }

    /// The histogram generator hangs on `_finalFilter` before the crop (PGPhotoEditor.m:455-457): the Curves
    /// histogram counts the whole processed photo, not its crop.
    public static let histogramCountsWholePhoto = true
}
