import Foundation
import CoreGraphics

/// The sign-up avatar editor's tab switch — TGPhotoEditorController `presentTab:` between the avatar crop tab
/// (TGPhotoAvatarPreviewController) and the Tools tab (TGPhotoToolsController), as the sign-up intent uses it
/// (telenok-main 4586e98de3, submodules/LegacyComponents/Sources/TGPhotoEditorController.m:240-313, :420-441,
/// :1256-1837, :1940-1950, :2026-2033; TGPhotoAvatarPreviewController.m:251-282, :323-351, :383-455, :470-592,
/// :650-686, :714-730, :768-799; TGPhotoToolsController.m:294-312, :522-565, :1046-1084; TGPhotoEditorTabController.m:61-87,
/// :115-230, :415-442; TGPhotoToolbarView.m:95-113). Which toolbar the tab shows, what the toolbar's buttons do on
/// each tab, the frames the photo moves between and the switch's animations. Numbers only; the editor
/// (AuthorizationUI) uses them.
public enum TlkAvatarEditorTabRules {
    public typealias Tab = TlkAvatarEditorToolbarRules.Tab

    /// The editor's tab controller: the avatar crop tab or the Tools tab (paint and quality are not offered at sign-up).
    public enum EditorTab: Equatable, Sendable {
        case crop
        case tools
    }

    // MARK: - The toolbar by tab (:1776-1830, TGPhotoToolbarView.m:95-113)

    /// `setToolbarTabs:[_currentTabController availableTabs]`: rotate, mirror, tools on the crop tab
    /// (TGPhotoAvatarPreviewController.m:957-964); tools, tint, blur, curves on the Tools tab (TGPhotoToolsController.m
    /// :1046-1055, a photo).
    public static func toolbarTabs(_ tab: EditorTab) -> [Tab] {
        switch tab {
        case .crop:
            return TlkAvatarEditorToolbarRules.signUpTabs
        case .tools:
            return TlkAvatarEditorToolbarRules.ordered(TlkAvatarToolsScreenRules.availableTabs(forVideo: false))
        }
    }

    /// The cancel button's picture: `TGPhotoEditorBackButtonCancel` («Editor/Cancel» tinted white) by default,
    /// `TGPhotoEditorBackButtonBack` (LegacyComponents' «PhotoPickerBackIcon», untinted) for the avatar on any tab but
    /// crop after the first appearance (:1361, :1780-1782).
    public enum BackButton: Equatable, Sendable {
        case cancel
        case back
    }

    public static func backButton(_ tab: EditorTab, initialAppearance: Bool) -> BackButton {
        if !initialAppearance && tab != .crop {
            return .back
        }
        return .cancel
    }

    /// The asset the back picture was ported to (TelegramUI Images.xcassets, from
    /// LegacyComponentsResources.bundle/PhotoPickerBackIcon@2x/@3x).
    public static let backIconName = "Editor/ki5xvya"

    /// The done button: `TGPhotoEditorDoneButtonDone` (the theme's apply circle) on the crop tab (:1528),
    /// `TGPhotoEditorDoneButtonCheck` elsewhere (:1362).
    public static func doneIcon(_ tab: EditorTab) -> TlkAvatarEditorToolbarRules.DoneIcon {
        return TlkAvatarEditorToolbarRules.doneIcon(cropTab: tab == .crop)
    }

    /// `updateEditorButtons` (:1852-1862) asks the tab: the crop tab has none active, the Tools tab its current
    /// sub-tab (`_currentTab`, Tools on entry — TGPhotoToolsController.m:1086-1089).
    public static func activeTab(_ tab: EditorTab, toolsSubTab: Tab) -> Tab? {
        switch tab {
        case .crop:
            return TlkAvatarEditorToolbarRules.signUpActiveTab
        case .tools:
            return toolsSubTab
        }
    }

    // MARK: - The toolbar's buttons (:240-313, :1940-1950, :2026-2033)

    public enum Action: Equatable, Sendable {
        /// `presentTab:` to the other tab.
        case present(EditorTab)
        /// The Tools tab's `handleTabAction:` (its sub-tab: the list, tint, blur or curves).
        case toolsSubTab(Tab)
        /// The crop tab's `handleTabAction:` — rotate or mirror.
        case crop(Tab)
        /// `dismissEditor` past the tab switch (the discard question or the way out).
        case dismiss
        /// `applyEditor`.
        case apply
        case none
    }

    /// `toolbarTabPressed`: tools/tint/blur/curves go to the Tools tab's own switch when it is up, else present it;
    /// rotate and mirror only act on the crop tab.
    public static func tabPressed(_ pressed: Tab, current: EditorTab) -> Action {
        switch pressed {
        case .tools, .tint, .blur, .curves:
            return current == .tools ? .toolsSubTab(pressed) : .present(.tools)
        case .rotate, .mirror:
            return current == .crop ? .crop(pressed) : .none
        default:
            return .none
        }
    }

    /// `cancelButtonPressed` → `dismissEditor`: for the avatar off the crop tab it goes back to the crop tab.
    public static func cancelPressed(current: EditorTab) -> Action {
        return current == .crop ? .dismiss : .present(.crop)
    }

    /// `doneButtonPressed`: for the avatar off the crop tab it goes back to the crop tab, else applies.
    public static func donePressed(current: EditorTab) -> Action {
        return current == .crop ? .apply : .present(.crop)
    }

    /// `setToolbarHidden:animated:` returns at once without `requestToolbarsHidden`, which only the media picker's
    /// gallery set (TGMediaPickerGalleryModel.m:495); the sign-up avatar editor's toolbar never hides for the Tools
    /// tab's full-screen preview.
    public static let toolsPreviewHidesToolbar = false

    // MARK: - Frames (TGPhotoAvatarPreviewController.m:470-524, :768-799; TGPhotoToolsController.m:855-861)

    /// `TGPhotoEditorPanelSize`: the panel the photo stands over on the Tools tab and while switching to it.
    public static let editorPanelSize: CGFloat = TlkAvatarToolsScreenRules.editorPanelSize

    /// Crop → Tools: the crop circle's frame fitted (TGScaleToSize) into the container over the 115 panel, centred —
    /// where the crop view and the photo go.
    public static func cropToToolsTargetFrame(cropRectFrame: CGRect, referenceSize: CGSize, safeInsets: (top: CGFloat, left: CGFloat, bottom: CGFloat, right: CGFloat)) -> CGRect {
        let container = TlkAvatarCropRules.portraitContainerFrame(parentSize: referenceSize, safeInsets: safeInsets, panelSize: editorPanelSize)
        let fitted = TlkAvatarCropRules.scaleToSize(cropRectFrame.size, maxSize: container.size)
        return CGRect(x: container.origin.x + (container.width - fitted.width) / 2.0, y: container.origin.y + (container.height - fitted.height) / 2.0, width: fitted.width, height: fitted.height)
    }

    /// The crop view's scale on the way to the Tools tab: the target's width over the crop view's.
    public static func cropViewSwitchScale(targetFrame: CGRect, cropViewWidth: CGFloat) -> CGFloat {
        if cropViewWidth < CGFloat(Float.ulpOfOne) {
            return 1.0
        }
        return targetFrame.width / cropViewWidth
    }

    /// Tools → crop (`_targetFrameForTransitionInFromFrame:`, not the first appearance): a square of the circle's
    /// diameter centred in the container without a panel.
    public static func toolsToCropTargetFrame(referenceSize: CGSize, safeInsets: (top: CGFloat, left: CGFloat, bottom: CGFloat, right: CGFloat), isPad: Bool) -> CGRect {
        let container = TlkAvatarCropRules.portraitContainerFrame(parentSize: referenceSize, safeInsets: safeInsets, panelSize: 0.0)
        let diameter = TlkAvatarCropRules.circleDiameter(referenceSize: referenceSize, isPad: isPad)
        return CGRect(x: container.origin.x + (container.width - diameter) / 2.0, y: container.origin.y + (container.height - diameter) / 2.0, width: diameter, height: diameter)
    }

    /// `prepareTransitionInWithReferenceView:…` (TGPhotoEditorTabController.m:124-135): frames equal within
    /// FLT_EPSILON → no move, the tab finishes its transition at once.
    public static func switchMoveNeeded(from: CGRect, to: CGRect) -> Bool {
        let e = CGFloat(Float.ulpOfOne)
        return abs(from.origin.x - to.origin.x) > e || abs(from.origin.y - to.origin.y) > e || abs(from.width - to.width) > e || abs(from.height - to.height) > e
    }

    /// The photo's size after the crop's turn: sideways orientations swap the crop rect's sides
    /// (`TGRotatedContentSize` for the Tools tab's preview, avatar creation).
    public static func rotatedCropSize(cropRect: CGRect, orientation: TlkAvatarCropRules.Orientation) -> CGSize {
        if TlkAvatarCropRules.isSideward(orientation) {
            return CGSize(width: cropRect.height, height: cropRect.width)
        }
        return cropRect.size
    }

    // MARK: - Animations

    /// A UIView animation as the stock wrote it: duration, delay and its curve.
    public struct Animation: Equatable, Sendable {
        public enum Curve: Equatable, Sendable {
            /// `UIViewAnimationOptionCurveEaseInOut` (the default of a plain `animateWithDuration:` too).
            case easeInOut
            /// `options:7 << 16`, the keyboard curve.
            case keyboard
        }

        public let duration: TimeInterval
        public let delay: TimeInterval
        public let curve: Curve
        /// `UIViewAnimationOptionLayoutSubviews`.
        public let layoutSubviews: Bool

        public init(duration: TimeInterval, delay: TimeInterval = 0.0, curve: Curve = .easeInOut, layoutSubviews: Bool = false) {
            self.duration = duration
            self.delay = delay
            self.curve = curve
            self.layoutSubviews = layoutSubviews
        }
    }

    /// Crop → Tools, the crop tab's `transitionOutSwitching:` (:510-524): the crop view and the photo move to the
    /// target in 0.3 s ease-in-out with layout; the photo is transparent until then.
    /// Its curtains close (TGPhotoAvatarCropView `closeCurtains`) and its overlay fades (`animateTransitionOut`); the
    /// panel and in-tab buttons that also slide and fade there (the video scrubber, the suggestion's buttons) are not
    /// shown for a sign-up photo.
    public static let cropSwitchMove = Animation(duration: 0.3, curve: .easeInOut, layoutSubviews: true)

    /// The Tools tab's `animateTransitionIn` (TGPhotoEditorTabController.m:183-230): the photo from the crop's frame
    /// to its own in 0.3 s ease-in-out with layout; then `_finishedTransitionInWithView:` and the panel's
    /// `transitionIn` on `viewDidAppear`.
    public static let tabMoveIn = Animation(duration: 0.3, curve: .easeInOut, layoutSubviews: true)

    /// Tools → crop: the crop tab's `beginTransitionIn` puts a black view over the leaving tab and fades it in over
    /// 0.3 s (:1448-1469; removed on `finishedTransitionIn`); the photo scales (center + transform, `_animateScale`)
    /// from the Tools frame to the circle's square in 0.3 s ease-in-out (`animateTransitionIn`); the crop tab's
    /// `transitionIn` fades its overlay in (TGPhotoAvatarCropView `animateTransitionIn`, TlkAvatarCropRules); on the
    /// move's end the black view goes, the photo hides, the curtains open and the scroll view shows (:650-675).
    public static let cropBackgroundFadeIn = Animation(duration: 0.3)
    public static let tabScaleIn = Animation(duration: 0.3, curve: .easeInOut, layoutSubviews: true)
}
