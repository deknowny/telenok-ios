import Foundation
import CoreGraphics

/// The sign-up avatar sheet as the stock drew it: `presentLegacyAvatarPicker(signup: true)` →
/// TGMediaAvatarMenuMixin (signup) → TGMenuSheetController with a TGAttachmentCarouselItemView (camera cell + recent
/// photos), «ProfilePhoto.OpenGallery» and «Common.Cancel» (telenok-main 4586e98de3,
/// submodules/LegacyComponents/Sources/*.m). Audit item 3 (parity-objc-ui-20261202): the system picker that replaced it
/// is not 1-to-1, so the sheet comes back in our UIKit code with these literal constants (owner hub 15568: animations
/// 1-to-1, a host test per value). Only what the signup path used is kept: no title, delete, view or search items, no
/// selection, no zoomed-in carousel (openEditor = true sends a tap straight to the editor), no keyboard.
public enum TlkAvatarSheetRules {
    // MARK: - Sheet geometry (TGMenuSheetView.m :14-16, TGMenuSheetController.m :21-22)

    /// `TGMenuSheetCornerRadius` (TGMenuSheetView.m:14): both sections' corners.
    public static let cornerRadius: CGFloat = 14.5
    /// `TGMenuSheetPhoneEdgeInsets` (:15): 10 on every side in the compact size class; zero in the regular one (:382-388).
    public static let phoneEdgeInset: CGFloat = 10.0
    /// `TGMenuSheetInterSectionSpacing` (:16): between the main section and the cancel section.
    public static let interSectionSpacing: CGFloat = 8.0
    /// `TGMenuSheetPadMenuWidth` (TGMenuSheetController.m:21): the menu width on iPad. The mixin sets
    /// `forceFullScreen = true` (TGMediaAvatarMenuMixin.m:319), so iPad gets the same bottom sheet, 375 wide, no popover.
    public static let padMenuWidth: CGFloat = 375.0

    /// `edgeInsets` (TGMenuSheetView.m:382-388): the phone inset, or none in the regular size class.
    public static func edgeInset(regularSizeClass: Bool) -> CGFloat {
        return regularSizeClass ? 0.0 : phoneEdgeInset
    }

    /// `menuHeightForWidth:` (TGMenuSheetView.m:413-477) for the signup items: the carousel and the gallery button in
    /// the main section, the cancel button as the footer; insets top and bottom, one spacing between the two sections.
    /// A height within the top inset of the screen height snaps to it (:474-475).
    public static func menuHeight(carouselHeight: CGFloat, regularSizeClass: Bool, screenHeight: CGFloat) -> CGFloat {
        let inset = edgeInset(regularSizeClass: regularSizeClass)
        var height = carouselHeight + buttonHeight + buttonHeight
        height += inset + inset
        height += interSectionSpacing
        if abs(height - screenHeight) <= inset {
            height = screenHeight
        }
        return min(screenHeight, height)
    }

    /// `menuHeightForWidth:` for a menu of buttons (the gallery's «Manage» menu, TGMediaAssetsController.m:774-826):
    /// `mainButtonCount` default buttons in the main section, Cancel as the footer. In the regular size class the
    /// footer is skipped and there are no insets (:430-446, :382-388), so only the main buttons count.
    public static func buttonMenuHeight(mainButtonCount: Int, regularSizeClass: Bool, screenHeight: CGFloat) -> CGFloat {
        let inset = edgeInset(regularSizeClass: regularSizeClass)
        var height = CGFloat(mainButtonCount) * buttonHeight
        if !regularSizeClass {
            height += buttonHeight
        }
        height += inset + inset
        if !regularSizeClass && mainButtonCount > 0 {
            height += interSectionSpacing
        }
        if abs(height - screenHeight) <= inset {
            height = screenHeight
        }
        return min(screenHeight, height)
    }

    /// `layoutSubviews` (TGMenuSheetView.m:738-744): a button's bottom divider (screen pixel, the palette's
    /// separator colour) is laid out under every main item but the last one.
    public static func dividerBelowMainItem(index: Int, mainItemCount: Int) -> Bool {
        return index != mainItemCount - 1
    }

    /// `narrowInLandscape = true` (TGMediaAssetsController.m:783, TGMenuSheetController.m:483-487): on a phone the menu
    /// is as wide as the screen's shorter side, and its side insets ignore the safe area (TGMenuSheetView.m:406-407).
    public static func narrowMenuWidth(screenSize: CGSize) -> CGFloat {
        return min(screenSize.width, screenSize.height)
    }

    /// The «Manage» menu: `dismissesByOutsideTap = true`, no swipe gesture (`hasSwipeGesture` left false), a popover
    /// with the arrow down from the picker's view on iPad (`_permittedArrowDirections = UIPopoverArrowDirectionDown`,
    /// TGMenuSheetController.m:95, :417-421).
    public static let manageMenuDismissesByOutsideTap: Bool = true
    public static let manageMenuHasSwipeGesture: Bool = false

    /// `safeAreaInsetForOrientation:` (TGMenuSheetController.m:959-971): a bottom safe area is used less 12.
    public static func bottomGap(safeAreaBottom: CGFloat) -> CGFloat {
        return safeAreaBottom > 0.0 ? safeAreaBottom - 12.0 : 0.0
    }

    /// `repositionMenuWithReferenceSize:` (:1000-1001): the sheet's frame in its container (y from the container top).
    public static func sheetFrame(containerSize: CGSize, menuWidth: CGFloat, menuHeight: CGFloat, safeAreaBottom: CGFloat) -> CGRect {
        return CGRect(
            x: (containerSize.width - menuWidth) / 2.0,
            y: containerSize.height - menuHeight - bottomGap(safeAreaBottom: safeAreaBottom),
            width: menuWidth,
            height: menuHeight
        )
    }

    /// The container offset the sheet starts from when presented and goes to when dismissed (:508, :586, :822):
    /// the menu height plus the bottom gap.
    public static func hiddenOffset(menuHeight: CGFloat, safeAreaBottom: CGFloat) -> CGFloat {
        return menuHeight + bottomGap(safeAreaBottom: safeAreaBottom)
    }

    // MARK: - Buttons (TGMenuSheetButtonItemView.m, TGModernButton.m)

    /// `TGMenuSheetButtonItemViewHeight` (TGMenuSheetButtonItemView.m:12).
    public static let buttonHeight: CGFloat = 57.0
    /// The mixin's `fontSize:20.0` for «Open Gallery» and «Cancel» (TGMediaAvatarMenuMixin.m:182, :307).
    public static let buttonFontSize: CGFloat = 20.0
    /// `minimumScaleFactor = 0.7f` with `adjustsFontSizeToFitWidth` (TGMenuSheetButtonItemView.m:47-48).
    public static let buttonMinimumScaleFactor: CGFloat = 0.7
    /// Cancel (and Send) use the medium system font, the rest the regular one (:156).
    public static func buttonUsesMediumWeight(isCancel: Bool) -> Bool {
        return isCancel
    }
    /// TGModernButton (modernHighlight, highlightBackgroundColor): the selection colour appears at once on touch down
    /// and fades over 0.2 s when the touch ends, moves out or is cancelled (TGModernButton.m:53-71, :174-193).
    public static let highlightFadeDuration: Double = 0.2

    // MARK: - Dim (TGMenuSheetDimView.m, TGMenuSheetController.m :1040-1052)

    /// `backgroundColor` (TGMenuSheetDimView.m:245-248): black at 0.4. The avatar carousel is not distractable, so
    /// the theater colour (0.65, :250-253) is never used here.
    public static let dimAlpha: CGFloat = 0.4
    /// `setDimViewHidden:animated:` (TGMenuSheetController.m:1043-1052): plain `animateWithDuration:0.25`, both ways.
    public static let dimFadeDuration: Double = 0.25

    // MARK: - Sheet animations (TGMenuSheetController.m:646-690)

    public struct Curve: Equatable, Sendable {
        public let duration: Double
        public let delay: Double
        /// `nil`: a curve animation; otherwise `usingSpringWithDamping:`.
        public let damping: CGFloat?
        /// `initialSpringVelocity:` of a spring (0 for a curve).
        public let initialVelocity: CGFloat
        /// The raw `UIViewAnimationOptionCurve…` value shifted down by 16: 0 easeInOut, 3 linear, 7 the keyboard curve.
        public let curveOption: UInt

        public init(duration: Double, delay: Double, damping: CGFloat?, initialVelocity: CGFloat, curveOption: UInt) {
            self.duration = duration
            self.delay = delay
            self.damping = damping
            self.initialVelocity = initialVelocity
            self.curveOption = curveOption
        }
    }

    /// Present (:661-673, not borderless on iOS 7+): 0.3 s with `options |= 7 << 16`, no spring.
    public static let present = Curve(duration: 0.3, delay: 0.0, damping: nil, initialVelocity: 0.0, curveOption: 7)

    /// Dismiss, fast dismiss and the snap back after a pan (:676-684): spring damping 1.5, curve linear, 0.25 s
    /// (0.2 for the fast dismiss), the velocity relative to the distance left.
    public static func dismiss(fast: Bool, velocity: CGFloat, position: CGFloat, currentOffset: CGFloat) -> Curve {
        return Curve(
            duration: fast ? 0.2 : 0.25,
            delay: 0.0,
            damping: 1.5,
            initialVelocity: animationVelocity(velocity: velocity, position: position, currentOffset: currentOffset),
            curveOption: 3
        )
    }

    /// `animationVelocity` (:648): |velocity| / |position − current| when going down, else 0.
    public static func animationVelocity(velocity: CGFloat, position: CGFloat, currentOffset: CGFloat) -> CGFloat {
        guard position > 0.0 else {
            return 0.0
        }
        let distance = abs(position - currentOffset)
        guard distance > 0.0 else {
            return 0.0
        }
        return abs(velocity) / distance
    }

    // MARK: - Pan (TGMenuSheetController.m:774-861)

    /// A pan ending faster than this (points/s, down) dismisses the sheet (:817).
    public static let dismissVelocity: CGFloat = 200.0

    /// `swipeOffsetForOffset:` (:852-861): down follows the finger, up is a rubber band with c = 0.1, d = 300.
    public static func swipeOffset(_ offset: CGFloat) -> CGFloat {
        if offset >= 0.0 {
            return offset
        }
        let c: CGFloat = 0.1
        let d: CGFloat = 300.0
        return (1.0 - (1.0 / ((offset * c / d) + 1.0))) * d
    }

    // MARK: - Carousel (TGAttachmentCarouselItemView.m :37-50, :674-703, :1187-1209)

    /// `TGAttachmentCellSize` (:37): every cell (and the camera cell) is 84×84 while not zoomed in.
    public static let cellSide: CGFloat = 84.0
    /// `TGAttachmentEdgeInset` (:38): the line spacing and the insets.
    public static let carouselEdgeInset: CGFloat = 8.0
    /// `TGAttachmentDisplayedAssetLimit` (:50): the camera roll is shown newest first (`reversed:true`, :306), at
    /// most 500 items (:1074).
    public static let displayedAssetLimit: Int = 500
    /// `TGAttachmentMenuCellCornerRadius` (TGAttachmentMenuCell.m:6): the corners mask of the cells and the camera cell.
    public static let cellCornerRadius: CGFloat = 5.5

    /// `_preferredHeightForZoomedIn:false` (:674-684): the cell plus the inset above and below.
    public static var carouselHeight: CGFloat {
        return cellSide + carouselEdgeInset * 2.0
    }

    /// `insetForSectionAtIndex:` (:1187-1204): with the camera cell the photos start after it (2 × 8 + 84).
    public static func sectionLeftInset(hasCamera: Bool) -> CGFloat {
        return hasCamera ? 2.0 * carouselEdgeInset + cellSide : carouselEdgeInset
    }

    /// The camera cell's frame in the carousel (:234): at the line spacing, 84×84.
    public static var cameraCellFrame: CGRect {
        return CGRect(x: carouselEdgeInset, y: 0.0, width: cellSide, height: cellSide)
    }

    /// `semanticContentAttribute = ForceLeftToRight` (:262-263): the carousel keeps the camera cell first on the left in
    /// a right-to-left language too.
    public static let carouselForcesLeftToRight: Bool = true

    /// The asset cell's hide/show fade around the editor transition (TGAttachmentAssetCell.m:171).
    public static let cellHiddenFadeDuration: Double = 0.2

    // MARK: - Camera cell (TGAttachmentCameraView.m)

    /// The camera icon in the top-right corner, 3 from the edges (:289; the top is 3 − screen pixel).
    public static func cameraIconOrigin(cellWidth: CGFloat, iconSize: CGSize, screenPixel: CGFloat) -> CGPoint {
        return CGPoint(x: cellWidth - iconSize.width - 3.0, y: 3.0 - screenPixel)
    }
    /// `detachPreviewView` (:161-168): the corners fade out over 0.1 s, the icon goes at once.
    public static let cameraCornersDetachDuration: Double = 0.1
    /// `attachPreviewViewAnimated:` (:170-182): the icon fades back in over 0.2 s.
    public static let cameraIconAttachDuration: Double = 0.2
    /// `willAttachPreviewView` (:185-191): the corners come back over 0.1 s after 0.1 s.
    public static let cameraCornersAttachDuration: Double = 0.1
    public static let cameraCornersAttachDelay: Double = 0.1
    /// `setInterfaceOrientation:animated:` (:240-253): the preview's rotation, 0.3 s.
    public static let cameraOrientationDuration: Double = 0.3

    // MARK: - Camera cell's live preview (TGAttachmentCameraView.m:36-60, TGCameraPreviewView.m, PGCamera.m)

    /// `initForSelfPortrait:` (:45-50) with the mixin's `personalPhoto: true` (LegacyAvatarPicker.swift:25): the front
    /// lens, photo mode (`PGCameraModePhoto` → `AVCaptureSessionPresetPhoto`, PGCameraCaptureSession.m:126).
    public static let cameraUsesFrontLens: Bool = true
    /// `[PGCamera cameraAvailable]` (PGCamera.m:786-793): never on the simulator, otherwise the system's camera source;
    /// without it the cell keeps the start image and the icon, no capture.
    public static func cameraCaptures(isSimulator: Bool, cameraSourceAvailable: Bool) -> Bool {
        return !isSimulator && cameraSourceAvailable
    }
    /// The start image under which the preview starts: `[TGCameraController startImage]` = CameraPlaceholder.jpg
    /// (TGCameraController.m:3245-3251), the picture of the app's «Camera/Placeholder» asset (both 240×240, the same
    /// blurred landscape), shown at once (`beginTransitionWithSnapshotImage:animated:false`, :54).
    public static let cameraStartImageName: String = "Camera/ktwjlanris77okdiui"
    /// `captureStarted` → `endTransitionAnimated:true` (TGCameraPreviewView.m:124-139, :247-262): the start image fades
    /// out over 0.4 s, ease-in-out, from the current state, then leaves.
    public static let cameraStartImageFade = Curve(duration: 0.4, delay: 0.0, damping: nil, initialVelocity: 0.0, curveOption: 0)
    /// A tap on the camera cell: `_displayCameraWithView:` runs only from the access checker's completion
    /// (TGMediaAvatarMenuMixin.m:327-330), and the checker calls it only with an AccountContext
    /// (TelegramInitializeLegacyComponents.swift:56-66, `legacyContext` set by `setupLegacyComponents` once an
    /// account is signed in). Signing up on a fresh install there is none: the tap does nothing.
    public static func cameraCellOpensCamera(hasSignedInAccount: Bool) -> Bool {
        return hasSignedInAccount
    }
}
