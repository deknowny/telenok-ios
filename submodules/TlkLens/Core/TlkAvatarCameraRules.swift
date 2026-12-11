import Foundation
import CoreGraphics

/// The full-screen camera the sign-up avatar sheet opens when another account is already signed in (adding an account):
/// TGMediaAvatarMenuMixin `_displayCameraWithView:` → TGCameraController with `TGCameraControllerSignupAvatarIntent`
/// and the phone interface TGCameraMainPhoneView (telenok-main 65172e0940,
/// submodules/LegacyComponents/Sources/TGCameraController.m, TGCameraMainPhoneView.m, TGCameraMainView.m,
/// TGMediaAvatarMenuMixin.m:327-436, TGPhotoEditorAnimation.m, TGCameraInterfaceAssets.m;
/// submodules/LegacyMediaPickerUI/Sources/LegacyAvatarPicker.swift:25 @ 4586e98de3). Audit item 3
/// (parity-objc-ui-20261202): LegacyComponents is gone, the screen comes back in our code with these literal constants
/// (owner hub 15568: a host test per value). Only what the sign-up intent reached is kept: photo only, no mode control,
/// no hold-to-video, no results strip, no document frame, no QR codes, nothing saved to the camera roll.
public enum TlkAvatarCameraRules {
    // MARK: - Opening (TGMediaAvatarMenuMixin.m:327-366, TelegramInitializeLegacyComponents.swift:56-66 @ 4586e98de3)

    /// `checkCameraAuthorizationStatusForIntent:` runs the completion only with an AccountContext
    /// (`DeviceAccess.authorizeAccess(to: .camera(.video))`, which shows the access alert when denied and then calls
    /// back `false`); a denied or missing access, or the app in split view (`currentlyInSplitView`), opens nothing.
    public static func opensCamera(hasSignedInAccount: Bool, accessGranted: Bool, inSplitView: Bool) -> Bool {
        return hasSignedInAccount && accessGranted && !inSplitView
    }

    /// The cell's live preview and its camera move into the camera (`initWith…camera:previewView:`), so the camera is
    /// not standalone and returns into the cell; without a preview view it is standalone and slides away.
    public static func isStandalone(cellHasPreview: Bool) -> Bool {
        return !cellHasPreview
    }

    /// `startFrame` (:359-366): from the cell's preview on the phone; from nothing on iPad (`CGRectZero`, no spring).
    public static func transitionInStartsFromCell(isPad: Bool) -> Bool {
        return !isPad
    }

    // MARK: - What the sign-up intent has (TGCameraController.m:173-178, :313, :461-466, :1044, :2613, :2741-2748)

    /// `avatar:_intent == TGCameraControllerAvatarIntent` (:313): the sign-up intent builds the generic interface.
    public static let interfaceIsAvatar: Bool = false
    /// `setHasModeControl:false` (:461-463 → TGCameraMainView.m:148-152): the mode control is removed.
    public static let hasModeControl: Bool = false
    /// The hold-to-video timer (:1044) and the photo/video swipes (:2746) are for the generic and avatar intents only.
    public static let holdShutterRecordsVideo: Bool = false
    public static let modeSwipesEnabled: Bool = false
    /// The «Tap and hold for video» tooltip shows only while the mode control is in the panel
    /// (TGCameraMainPhoneView.m:440-444, `_modeControl.superview != nil`): never for sign-up.
    public static let showsHoldForVideoTooltip: Bool = false
    /// `saveEditedPhotos: false, saveCapturedMedia: false` (LegacyAvatarPicker.swift:25): `_savePhotoToCameraRoll…`
    /// returns at once (:2206-2216), nothing is written to the library.
    public static let savesToCameraRoll: Bool = false
    /// `supportedInterfaceOrientations` (:909-915): portrait only on the phone, all on iPad.
    public static func supportsAllOrientations(isPad: Bool) -> Bool {
        return isPad
    }

    // MARK: - Preview frame (`_cameraPreviewFrameForScreenSize:mode:`, :2752-2843, photo mode)

    /// The preview's frame in photo mode by the screen's long side, as the table in the stock; iPad and the unknown
    /// sizes fill the screen.
    public static func previewFrame(screenSize: CGSize, isPad: Bool) -> CGRect {
        if isPad {
            return CGRect(x: 0.0, y: 0.0, width: screenSize.width, height: screenSize.height)
        }
        let widescreenWidth = max(screenSize.width, screenSize.height)
        let epsilon = CGFloat(Float.ulpOfOne)
        func frame(_ top: CGFloat, _ bottom: CGFloat) -> CGRect {
            return CGRect(x: 0.0, y: top, width: screenSize.width, height: screenSize.height - top - bottom)
        }
        if widescreenWidth == 956.0 {
            return frame(136.0, 234.0)
        } else if widescreenWidth == 932.0 {
            return frame(136.0, 223.0)
        } else if widescreenWidth == 926.0 {
            return frame(121.0, 234.0)
        } else if widescreenWidth == 912.0 {
            return frame(136.0, 216.0)
        } else if widescreenWidth == 896.0 {
            return frame(121.0, 223.0)
        } else if widescreenWidth == 874.0 {
            return frame(136.0, 202.0)
        } else if widescreenWidth == 852.0 {
            return frame(136.0, 192.0)
        } else if widescreenWidth == 844.0 {
            return frame(77.0, 191.0)
        } else if widescreenWidth == 812.0 {
            return frame(121.0, 191.0)
        } else if widescreenWidth >= 736.0 - epsilon {
            // The stock subtracts 50 for the top here while the origin is 44 (:2820): kept as is.
            return CGRect(x: 0.0, y: 44.0, width: screenSize.width, height: screenSize.height - 50.0 - 136.0)
        } else if widescreenWidth >= 667.0 - epsilon {
            return frame(44.0, 123.0)
        } else if widescreenWidth >= 568.0 - epsilon {
            return frame(40.0, 101.0)
        } else {
            return CGRect(x: 0.0, y: 0.0, width: screenSize.width, height: screenSize.height)
        }
    }

    // MARK: - Phone interface metrics (TGCameraMainPhoneView.m:104-223)

    public struct PanelMetrics: Equatable, Sendable {
        public let topPanelOffset: CGFloat
        public let topPanelHeight: CGFloat
        public let bottomPanelOffset: CGFloat
        public let bottomPanelHeight: CGFloat
        public let modeControlOffset: CGFloat
        public let modeControlHeight: CGFloat
        public let shutterButtonWidth: CGFloat

        public init(topPanelOffset: CGFloat, topPanelHeight: CGFloat, bottomPanelOffset: CGFloat, bottomPanelHeight: CGFloat, modeControlOffset: CGFloat, modeControlHeight: CGFloat, shutterButtonWidth: CGFloat) {
            self.topPanelOffset = topPanelOffset
            self.topPanelHeight = topPanelHeight
            self.bottomPanelOffset = bottomPanelOffset
            self.bottomPanelHeight = bottomPanelHeight
            self.modeControlOffset = modeControlOffset
            self.modeControlHeight = modeControlHeight
            self.shutterButtonWidth = shutterButtonWidth
        }
    }

    /// The panel table by the screen's long side; the ivars the stock leaves unset stay 0. 912 is not in this table
    /// (it falls to the ≥736 row), as in the stock.
    public static func panelMetrics(screenSize: CGSize) -> PanelMetrics {
        let widescreenWidth = max(screenSize.width, screenSize.height)
        let epsilon = CGFloat(Float.ulpOfOne)
        if widescreenWidth == 956.0 || widescreenWidth == 932.0 {
            return PanelMetrics(topPanelOffset: 48.0, topPanelHeight: 48.0, bottomPanelOffset: 83.0, bottomPanelHeight: 140.0, modeControlOffset: -1.0, modeControlHeight: 66.0, shutterButtonWidth: 72.0)
        } else if widescreenWidth == 926.0 {
            return PanelMetrics(topPanelOffset: 34.0, topPanelHeight: 48.0, bottomPanelOffset: 94.0, bottomPanelHeight: 140.0, modeControlOffset: -2.0, modeControlHeight: 66.0, shutterButtonWidth: 72.0)
        } else if widescreenWidth == 896.0 {
            return PanelMetrics(topPanelOffset: 33.0, topPanelHeight: 44.0, bottomPanelOffset: 94.0, bottomPanelHeight: 123.0, modeControlOffset: -5.0, modeControlHeight: 56.0, shutterButtonWidth: 72.0)
        } else if widescreenWidth == 874.0 || widescreenWidth == 852.0 {
            return PanelMetrics(topPanelOffset: 48.0, topPanelHeight: 44.0, bottomPanelOffset: 63.0, bottomPanelHeight: 128.0, modeControlOffset: -1.0, modeControlHeight: 51.0, shutterButtonWidth: 72.0)
        } else if widescreenWidth == 844.0 {
            return PanelMetrics(topPanelOffset: 33.0, topPanelHeight: 44.0, bottomPanelOffset: 63.0, bottomPanelHeight: 128.0, modeControlOffset: 3.0, modeControlHeight: 40.0, shutterButtonWidth: 70.0)
        } else if widescreenWidth == 812.0 {
            return PanelMetrics(topPanelOffset: 33.0, topPanelHeight: 44.0, bottomPanelOffset: 63.0, bottomPanelHeight: 123.0, modeControlOffset: 3.0, modeControlHeight: 40.0, shutterButtonWidth: 70.0)
        } else if widescreenWidth >= 736.0 - epsilon {
            return PanelMetrics(topPanelOffset: 0.0, topPanelHeight: 44.0, bottomPanelOffset: 0.0, bottomPanelHeight: 129.0, modeControlOffset: 0.0, modeControlHeight: 50.0, shutterButtonWidth: 70.0)
        } else if widescreenWidth >= 667.0 - epsilon {
            return PanelMetrics(topPanelOffset: 0.0, topPanelHeight: 44.0, bottomPanelOffset: 0.0, bottomPanelHeight: 123.0, modeControlOffset: 4.0, modeControlHeight: 36.0, shutterButtonWidth: 70.0)
        } else {
            return PanelMetrics(topPanelOffset: 0.0, topPanelHeight: 40.0, bottomPanelOffset: 0.0, bottomPanelHeight: 101.0, modeControlOffset: 0.0, modeControlHeight: 31.0, shutterButtonWidth: 66.0)
        }
    }

    /// `[TGCameraInterfaceAssets transparentPanelBackgroundColor]` (TGCameraInterfaceAssets.m:47-50): black at 0.5,
    /// behind both panels.
    public static let panelBackgroundAlpha: CGFloat = 0.5
    /// The cancel and flip buttons are 48×48 (:308, :338), 20 from the sides (:870-874).
    public static let sideButtonSide: CGFloat = 48.0
    public static let sideButtonInset: CGFloat = 20.0
    /// `TGCameraFlashControl` sits at x 3 in the top panel (:342).
    public static let flashControlX: CGFloat = 3.0

    public struct Sopokagir: Equatable, Sendable {
        public let topPanel: CGRect
        public let topPanelBackground: CGRect
        public let bottomPanel: CGRect
        /// In the bottom panel's coordinates from here on.
        public let shutterButton: CGRect
        public let cancelButton: CGRect
        public let flipButton: CGRect
    }

    /// `layoutSubviews` (TGCameraMainPhoneView.m:849-886) for the sign-up interface: the mode control is gone but the
    /// shutter still sits under its height and offset, as in the stock.
    public static func layout(size: CGSize, screenSize: CGSize) -> Sopokagir {
        let m = panelMetrics(screenSize: screenSize)
        let topPanel = CGRect(x: 0.0, y: m.topPanelOffset, width: size.width, height: m.topPanelHeight)
        let topPanelBackground = CGRect(x: 0.0, y: -m.topPanelOffset, width: size.width, height: m.topPanelHeight + m.topPanelOffset)
        let bottomPanel = CGRect(x: 0.0, y: size.height - m.bottomPanelHeight - m.bottomPanelOffset, width: size.width, height: m.bottomPanelHeight + m.bottomPanelOffset)
        let shutter = CGRect(x: ((size.width - m.shutterButtonWidth) / 2.0).rounded(), y: m.modeControlHeight + m.modeControlOffset, width: m.shutterButtonWidth, height: m.shutterButtonWidth)
        let centerY = shutter.midY
        let cancel = CGRect(x: sideButtonInset, y: (centerY - sideButtonSide / 2.0).rounded(), width: sideButtonSide, height: sideButtonSide)
        let flip = CGRect(x: size.width - sideButtonSide - sideButtonInset, y: (centerY - sideButtonSide / 2.0).rounded(), width: sideButtonSide, height: sideButtonSide)
        return Sopokagir(topPanel: topPanel, topPanelBackground: topPanelBackground, bottomPanel: bottomPanel, shutterButton: shutter, cancelButton: cancel, flipButton: flip)
    }

    /// The zoom: with several lenses `TGCameraZoomModeView` (172×43, centred, 18 above the bottom panel, :262), with
    /// one the thin `TGCameraZoomView` line (10 from the sides, 1.5 high, :297); the zoom range ends at 8 (:262).
    public static let zoomModeSize = CGSize(width: 172.0, height: 43.0)
    public static let maxZoomLevel: CGFloat = 8.0
    public static func zoomModeFrame(size: CGSize, screenSize: CGSize) -> CGRect {
        let m = panelMetrics(screenSize: screenSize)
        return CGRect(x: ((size.width - zoomModeSize.width) / 2.0).rounded(.down), y: size.height - m.bottomPanelHeight - m.bottomPanelOffset - 18.0 - zoomModeSize.height, width: zoomModeSize.width, height: zoomModeSize.height)
    }
    public static func zoomLineFrame(size: CGSize, screenSize: CGSize) -> CGRect {
        let m = panelMetrics(screenSize: screenSize)
        return CGRect(x: 10.0, y: size.height - m.bottomPanelHeight - m.bottomPanelOffset - 18.0, width: size.width - 20.0, height: 1.5)
    }
    /// `hasMultipleCameras = zoomLevels.count > 1` (:252): which zoom control is added.
    public static func usesZoomModeView(zoomLevelCount: Int) -> Bool {
        return zoomLevelCount > 1
    }
    /// After a lens tap the wheel goes back to the buttons 1.5 s later, if nothing changed since (:273-281).
    public static let zoomWheelHideDelay: Double = 1.5

    // MARK: - Animations

    /// A POP spring (`springSpeed`, `springBounciness`).
    public struct PopSpring: Equatable, Sendable {
        public let speed: CGFloat
        public let bounciness: CGFloat

        public init(speed: CGFloat, bounciness: CGFloat) {
            self.speed = speed
            self.bounciness = bounciness
        }
    }

    /// A UIView/CA animation: duration, delay and the raw `UIViewAnimationOptionCurve…` value shifted down by 16
    /// (0 easeInOut — also `animateWithDuration:animations:`, 2 easeOut, 3 linear); `nil` for CABasicAnimation's
    /// default linear timing.
    public struct Fade: Equatable, Sendable {
        public let duration: Double
        public let delay: Double
        public let curveOption: UInt?

        public init(duration: Double, delay: Double, curveOption: UInt?) {
            self.duration = duration
            self.delay = delay
            self.curveOption = curveOption
        }
    }

    /// `beginTransitionInFromRect:` (:2261-2311): the background, the interface and the corners fade in over 0.3,
    /// the preview (and the corners' frame) springs from the cell into place.
    public static let transitionInFade = Fade(duration: 0.3, delay: 0.0, curveOption: 0)
    public static let transitionInSpring = PopSpring(speed: 20.0, bounciness: 1.0)
    /// `viewWillAppear:` (:839-852): the status bar fades out over 0.3.
    public static let statusBarHideFade = Fade(duration: 0.3, delay: 0.0, curveOption: 0)

    /// `beginTransitionOutWithVelocity:` (:2325-2417): the interface hides (`setInterfaceHidden:animated:`, opacity
    /// over 0.2), the background and the corners fade over 0.25, the preview springs back into the cell.
    public static let interfaceHideFade = Fade(duration: 0.2, delay: 0.0, curveOption: nil)
    public static let transitionOutFade = Fade(duration: 0.25, delay: 0.0, curveOption: 0)
    public static let transitionOutSpring = PopSpring(speed: 20.0, bounciness: 1.0)

    /// `simpleTransitionOutWithVelocity:` (:2447-2466, the standalone camera): at least 4000 pt/s, the preview leaves
    /// by the view's height in the velocity's direction (down for 0), ease-in-out, over |distance / velocity|.
    public static let simpleTransitionOutMinVelocity: CGFloat = 4000.0
    public static func simpleTransitionOut(velocity: CGFloat, viewHeight: CGFloat) -> (distance: CGFloat, duration: Double) {
        var velocity = velocity
        if abs(velocity) < simpleTransitionOutMinVelocity {
            velocity = (velocity < 0.0 ? -1.0 : 1.0) * simpleTransitionOutMinVelocity
        }
        let distance = (velocity < CGFloat(Float.ulpOfOne) ? -1.0 : 1.0) * viewHeight
        return (distance, Double(abs(distance / velocity)))
    }

    // MARK: - Swipe to dismiss (:60-62, :2468-2514, :2599-2677)

    public static let swipeMinimumVelocity: CGFloat = 600.0
    public static let swipeVelocityThreshold: CGFloat = 700.0
    public static let swipeDistanceThreshold: CGFloat = 128.0
    /// The restore after a short swipe: the preview and the background go back over 0.3 (`animateWithDuration:`).
    public static let swipeRestoreFade = Fade(duration: 0.3, delay: 0.0, curveOption: 0)

    /// `dismissProgressForSwipeDistance:` (:2599-2602).
    public static func dismissProgress(distance: CGFloat) -> CGFloat {
        return max(0.0, min(1.0, abs(distance / 150.0)))
    }
    /// `_updateDismissTransitionWithProgress:` (:2487-2514): the background's alpha, and whether the interface hides.
    public static func dismissBackgroundAlpha(progress: CGFloat) -> CGFloat {
        return 1.0 - max(0.0, min(1.0, progress * 4.0))
    }
    public static func dismissHidesInterface(progress: CGFloat) -> Bool {
        return max(0.0, min(1.0, progress * 2.0)) > CGFloat(Float.ulpOfOne)
    }
    /// The pan's end (:2642-2662): the velocity is raised to 600 in its direction; it dismisses unless both the
    /// velocity is under 700 and the distance under 128.
    public static func swipeDismisses(velocity: CGFloat, distance: CGFloat) -> (dismisses: Bool, velocity: CGFloat) {
        var velocity = velocity
        if abs(velocity) < swipeMinimumVelocity {
            velocity = (velocity < 0.0 ? -1.0 : 1.0) * swipeMinimumVelocity
        }
        let stays = abs(velocity) < swipeVelocityThreshold && abs(distance) < swipeDistanceThreshold
        return (!stays, velocity)
    }
    /// The pan begins only when not recording and with no results (:2743-2744): always for the sign-up photo.
    public static let swipeToDismissOnPhoneOnly: Bool = true

    // MARK: - Zoom by pinch (:2679-2708)

    public static func pinchZoom(current: CGFloat, scale: CGFloat, minZoom: CGFloat, maxZoom: CGFloat) -> CGFloat {
        var delta = (scale - 1.0) * 1.25
        if current > 2.0 {
            delta *= 2.0
        }
        return max(minZoom, min(maxZoom, current + delta))
    }

    // MARK: - Shutter and flip (:1031-1110, :626-660)

    /// `UIImpactFeedbackStyleLight` with these intensities on press, release and a lens flip.
    public static let shutterPressHaptic: CGFloat = 0.5
    public static let shutterReleaseHaptic: CGFloat = 0.6
    public static let flipHaptic: CGFloat = 0.5
    /// The preview blinks 0.05 after the release (:1092-1095).
    public static let blinkDelay: Double = 0.05
    /// The volume buttons are ignored for 1.5 s and disabled while the editor is up (:1097-1103; the sign-up camera
    /// has no results, so `willPresentResultController` is true).
    public static let volumeButtonsIgnoreAfterShot: Double = 1.5
    /// Back from the editor the volume buttons are ignored for 2 s (:2235).
    public static let volumeButtonsIgnoreAfterEditor: Double = 2.0
    /// A lens flip: the snapshot flips from the left over 0.4, ease-out (:640-648).
    public static let flipTransition = Fade(duration: 0.4, delay: 0.0, curveOption: 2)
    /// The interface's rotation with the device: 0.25 linear (TGCameraMainPhoneView.m:735).
    public static let rotationFade = Fade(duration: 0.25, delay: 0.0, curveOption: 3)
    /// `captureInterrupted` with «video device not available with multiple foreground apps» closes the camera (:744-750).
    public static let closesOnMultitaskingInterruption: Bool = true

    // MARK: - Into the editor and back (:1990-2204, :2230-2257, :2419-2445)

    /// The shot goes straight to the round editor on the crop tab (sign-up tabs: crop + tools); an empty image (width
    /// under ε) closes the camera instead (:1994-1998).
    public static func shotOpensEditor(imageWidth: CGFloat) -> Bool {
        return imageWidth >= CGFloat(Float.ulpOfOne)
    }
    /// With the editor up, the camera's interface fades out over 0.3 (:2200-2203).
    public static let editorShownInterfaceFade = Fade(duration: 0.3, delay: 0.0, curveOption: 0)
    /// Cancelling the editor: the preview springs back from the editor's frame (`TGPhotoEditorAnimation`, speed 12,
    /// bounciness 1) and the interface and corners fade in over 0.3 after 0.1, linear.
    public static let editorBackSpring = PopSpring(speed: 12.0, bounciness: 1.0)
    public static let editorBackInterfaceFade = Fade(duration: 0.3, delay: 0.1, curveOption: 3)
    /// Done in the editor (`_dismissTransitionForResultController:`): the camera hides at once, the editor slides down
    /// by its height over 0.3 with `kCAMediaTimingFunctionSpring`, then both are dismissed and the sheet goes without
    /// animation (TGMediaAvatarMenuMixin.m:401-412).
    public static let editorDoneSlideDuration: Double = 0.3

    // MARK: - The cell's start image after the camera (:2313-2319, :3243-3259)

    /// Leaving the camera (or taking a shot) makes the next start image: the centred square of the frame, 240×240,
    /// blurred as a secret attachment; it replaces CameraPlaceholder.jpg for this run of the app (kept in memory only).
    public static let startImageSide: CGFloat = 240.0
    public static func startImageCrop(frameSize: CGSize) -> CGRect {
        let side = min(frameSize.width, frameSize.height)
        return CGRect(x: (frameSize.width - side) / 2.0, y: (frameSize.height - side) / 2.0, width: side, height: side)
    }
}
