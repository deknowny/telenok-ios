import Foundation
import CoreGraphics

/// The sign-up avatar editor's screen — TGPhotoEditorController with its avatar crop tab TGPhotoAvatarPreviewController
/// and their base TGPhotoEditorTabController — as stock values (telenok-main 4586e98de3, submodules/LegacyComponents/
/// Sources/TGPhotoEditorController.m, TGPhotoEditorTabController.m, TGPhotoEditorAnimation.m, PGPhotoEditorValues.m,
/// TGPhotoEditorUtils.m). Every number is the stock's literal (owner hub 15568); host test TlkAvatarEditorScreenRulesTests.
public enum TlkAvatarEditorScreenRules {
    // MARK: - Transitions

    /// `+[TGPhotoEditorAnimation prepareTransitionAnimationForPropertyNamed:]` (TGPhotoEditorAnimation.m:5-11): the
    /// editor's POP frame spring.
    public static let transitionSpringBounciness: Double = 1.0
    public static let transitionSpringSpeed: Double = 12.0
    /// TGPhotoEditorController.m:1793-1794: an avatar editor outside a navigation controller springs its tab out at 20.
    public static let avatarTransitionSpringSpeed: Double = 20.0

    /// The spring speed the tab's transition out uses (TGPhotoEditorTabController.m:381-382: `transitionSpeed` when set).
    public static func transitionOutSpringSpeed(forAvatar: Bool, inNavigationController: Bool) -> Double {
        if forAvatar && !inNavigationController {
            return avatarTransitionSpringSpeed
        }
        return transitionSpringSpeed
    }

    /// `animateTransitionIn` (TGPhotoEditorTabController.m:194): the reference image flies into place in 0.3 s,
    /// ease-in-out, with layout.
    public static let transitionInDuration: Double = 0.3

    /// `transitionIn` (TGPhotoEditorController.m:1185-1193): the toolbars fade in over 0.3 s, linear, after 0.1 s when
    /// the editor came from the camera.
    public static let toolbarFadeInDuration: Double = 0.3
    public static let toolbarFadeInDelayFromCamera: Double = 0.1
    public static func toolbarFadeInDelay(fromCamera: Bool) -> Double {
        return fromCamera ? toolbarFadeInDelayFromCamera : 0.0
    }
    /// `transitionOutSaving:` (TGPhotoEditorController.m:1210-1214): the toolbars fade out over 0.3 s.
    public static let toolbarFadeOutDuration: Double = 0.3

    /// TGPhotoAvatarPreviewController.m `transitionIn`: the tab's own controls fade in over 0.3 s.
    public static let tabControlsFadeInDuration: Double = 0.3

    /// `dismissAnimated:` (TGPhotoEditorController.m:1899-1917): after saving an avatar the editor slides down at
    /// 2000 pt/s, starting 0.4 s later.
    public static let dismissVelocity: CGFloat = 2000.0
    public static let dismissDelay: Double = 0.4
    public static func dismissDuration(viewHeight: CGFloat) -> Double {
        return Double(viewHeight / dismissVelocity)
    }

    /// `_targetFrameForTransitionInFromFrame:` (TGPhotoEditorTabController.m:417-433) and
    /// `transitionOutSourceFrameForReferenceFrame:` (:397-408): the reference size fitted (TGScaleToSize) into the
    /// photo container, centred.
    public static func fittedFrame(referenceSize: CGSize, containerFrame: CGRect) -> CGRect {
        let fitted = TlkAvatarCropRules.scaleToSize(referenceSize, maxSize: containerFrame.size)
        return CGRect(
            x: containerFrame.origin.x + (containerFrame.width - fitted.width) / 2.0,
            y: containerFrame.origin.y + (containerFrame.height - fitted.height) / 2.0,
            width: fitted.width,
            height: fitted.height
        )
    }

    /// `TGScaleToFill` (TGImageUtils.mm:641-648): the size scaled to cover the bounds, rounded.
    public static func scaleToFill(_ size: CGSize, boundsSize: CGSize) -> CGSize {
        if size.width < 1.0 || size.height < 1.0 {
            return CGSize(width: 1.0, height: 1.0)
        }
        let scale = max(boundsSize.width / size.width, boundsSize.height / size.height)
        return CGSize(width: (size.width * scale).rounded(), height: (size.height * scale).rounded())
    }

    /// The avatar tab's `_targetFrameForTransitionInFromFrame:` (TGPhotoAvatarPreviewController.m:768-799) on the first
    /// appearance: the reference image (its own size when the reference is an image view) covers the crop circle,
    /// centred in the container.
    public static func avatarTransitionInTargetFrame(referenceImageSize: CGSize, containerFrame: CGRect, diameter: CGFloat) -> CGRect {
        let fitted = scaleToFill(referenceImageSize, boundsSize: CGSize(width: diameter, height: diameter))
        return CGRect(
            x: containerFrame.origin.x + (containerFrame.width - fitted.width) / 2.0,
            y: containerFrame.origin.y + (containerFrame.height - fitted.height) / 2.0,
            width: fitted.width,
            height: fitted.height
        )
    }

    /// TGPhotoEditorTabController.m:120-131: no fly-in when the target equals the reference (epsilon FLT_EPSILON).
    public static func transitionInNeeded(referenceFrame: CGRect, targetFrame: CGRect) -> Bool {
        return !rectsEqual(referenceFrame, targetFrame, epsilon: CGFloat(Float.ulpOfOne))
    }

    // MARK: - Values (PGPhotoEditorValues.m)

    /// `_cropRectEpsilon` (PGPhotoEditorValues.m:140-143).
    public static func cropRectEpsilon(originalSize: CGSize) -> CGFloat {
        return max(originalSize.width, originalSize.height) * 0.005
    }

    /// `_CGRectEqualToRectWithEpsilon` (TGPhotoEditorUtils.m:868-877): the origin within ε, the size within 2ε.
    public static func rectsEqual(_ a: CGRect, _ b: CGRect, epsilon: CGFloat) -> Bool {
        let e = abs(epsilon)
        return abs(a.origin.x - b.origin.x) < e
            && abs(a.origin.y - b.origin.y) < e
            && abs(a.size.width - b.size.width) < e * 2.0
            && abs(a.size.height - b.size.height) < e * 2.0
    }

    /// `cropAppliedForAvatar:true` (PGPhotoEditorValues.m:51-79): the crop differs from the centred square, or the
    /// image is turned, rotated or mirrored (the sign-up editor never locks an aspect ratio).
    public static func cropApplied(cropRect: CGRect, originalSize: CGSize, rotation: CGFloat, orientation: TlkAvatarCropRules.Orientation, mirrored: Bool) -> Bool {
        let defaultRect = TlkAvatarCropRules.defaultCropRect(originalSize: originalSize)
        if !rectsEqual(cropRect, defaultRect, epsilon: cropRectEpsilon(originalSize: originalSize)) {
            return true
        }
        if abs(rotation) > CGFloat(Float.ulpOfOne) {
            return true
        }
        if orientation != .up {
            return true
        }
        return mirrored
    }

    /// `dismissEditor` (TGPhotoEditorController.m:1995-2019): with no initial adjustments (always at sign-up), cancel
    /// asks «PhotoEditor.DiscardChanges» when the values are not the avatar defaults (`isDefaultValuesForAvatar:` =
    /// no crop, no tools, no painting) or the orientation is not up.
    public static func cancelNeedsConfirmation(cropRect: CGRect, originalSize: CGSize, rotation: CGFloat, orientation: TlkAvatarCropRules.Orientation, mirrored: Bool, toolsApplied: Bool) -> Bool {
        let isDefault = !cropApplied(cropRect: cropRect, originalSize: originalSize, rotation: rotation, orientation: orientation, mirrored: mirrored) && !toolsApplied
        return !isDefault || orientation != .up
    }

    /// The confirmation's one action (TGPhotoEditorController.m:2001-2004): destructive «PhotoEditor.DiscardChanges».
    public static let discardChangesStringKey = tlkLit("3ykgcrtivtcfftyt7tafkqmlxumjtbwhllj77afqyy")

    // MARK: - Images

    /// `TGPhotoEditorResultImageAvatarMaxSize` (TGPhotoEditorUtils.m:11).
    public static let avatarPreviewMaxSide: CGFloat = 2048.0

    /// `viewDidLoad` (TGPhotoEditorController.m:517-524): the avatar's working image — the full-size original fitted
    /// into min(2048, the device's texture limit).
    public static func avatarPreviewImageSize(imageSize: CGSize, maximumTextureSize: CGFloat) -> CGSize {
        let maxSide = min(avatarPreviewMaxSide, maximumTextureSize)
        if max(imageSize.width, imageSize.height) > maxSide {
            return TlkAvatarCropRules.scaleToFit(imageSize, boundsSize: CGSize(width: maxSide, height: maxSide))
        }
        return imageSize
    }

    /// GPUImage's `maximumTextureSizeForThisDevice` (GL_MAX_TEXTURE_SIZE) on the devices iOS 13+ runs on (A9 and later:
    /// 8192 in OpenGL ES). The stock asked the GL context; we have no GL, so the value is fixed.
    public static let maximumTextureSize: CGFloat = 8192.0
}

// Telenok (uniq M, OD-360): stock text of this file kept ciphered in the binary; the same String at run time
// (telenok-scripts/uniq/uniq_literals.py, cipher of uniq_names.py).
fileprivate func tlkLit(_ code: StaticString) -> String {
    var bytes: [UInt8] = []
    var acc: UInt32 = 0
    var bits = 0
    code.withUTF8Buffer { buffer in
        bytes.reserveCapacity(buffer.count * 5 / 8)
        for c in buffer {
            acc = (acc << 5) | (c >= 97 ? UInt32(c &- 97) : UInt32(c &- 24))
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
            }
        }
    }
    var state: UInt64 = 0xBB6C85CC807B9B16 ^ (UInt64(bytes.count) &* 0x9E3779B97F4A7C15)
    var i = 0
    while i < bytes.count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        var k: UInt64 = 0
        while k < 8 && i < bytes.count {
            bytes[i] ^= UInt8(truncatingIfNeeded: z >> (8 &* k))
            k += 1
            i += 1
        }
    }
    return String(decoding: bytes, as: UTF8.self)
}
