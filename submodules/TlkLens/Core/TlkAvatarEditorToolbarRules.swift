import Foundation
import CoreGraphics

/// The sign-up avatar editor's toolbar as the stock laid it out and animated it: TGPhotoToolbarView (cancel/done and
/// the tab buttons), TGPhotoEditorButton (a tab button and its selection plate), TGModernButton (the highlight fade),
/// TGPhotoEditorInterfaceAssets (colours) and the tabs TGPhotoAvatarPreviewController showed at sign-up
/// (telenok-main 4586e98de3, submodules/LegacyComponents/Sources/*.m). Audit item 3 (parity-objc-ui-20261202):
/// LegacyComponents is gone, the toolbar comes back in our UIKit code with these literal constants (owner hub 15568:
/// a host test per value).
public enum TlkAvatarEditorToolbarRules {
    // MARK: - Tabs (TGPhotoToolbarViewProtocol.h :4-20)

    /// `TGPhotoEditorTab`: the bit of each tab; buttons are ordered by it (`setToolbarTabs:animated:`, TGPhotoToolbarView.m
    /// :343-356 inserts a new button below the first one with a larger tag).
    public enum Tab: Int, Sendable, CaseIterable {
        case crop = 1
        case rotate = 2
        case mirror = 4
        case paint = 8
        case eraser = 16
        case sticker = 32
        case text = 64
        case tools = 128
        case quality = 256
        case timer = 512
        case aspectRatio = 1024
        case tint = 2048
        case blur = 4096
        case curves = 8192

        /// `createButtonForTab:` (TGPhotoToolbarView.m:154-231): tabs that act at once and never show the selection plate.
        public var dontHighlightOnSelection: Bool {
            switch self {
            case .rotate, .sticker, .text, .quality, .timer, .mirror, .aspectRatio:
                return true
            default:
                return false
            }
        }

        /// `TGPhotoEditorInterfaceAssets` icons (TGPhotoEditorInterfaceAssets.m:60-93), tinted white: the stock image
        /// sets of LegacyImages.xcassets/Editor, back in TelegramUI/Images.xcassets/Editor under their tree names
        /// (telenok-main shows them as "Editor/Tlk…" after uniq E; `UIImage(bundleImageName:)` tries that name first).
        /// Only the sign-up tabs' sets are restored.
        public var iconName: String? {
            switch self {
            case .tools: return "Editor/ixsj5f5hlc674itzum"
            case .rotate: return "Editor/hsfsmi34zq"
            case .mirror: return "Editor/ky3hb6y"
            default: return nil
            }
        }
    }

    /// `setBackButtonType:` / `setDoneButtonType:` (TGPhotoToolbarView.m:95-147): the editor's cancel is the cross
    /// (TGPhotoEditorBackButtonCancel), done the check (TGPhotoEditorDoneButtonCheck, TGPhotoEditorController.m:317-318),
    /// both tinted white.
    public static let cancelIconName = "Editor/fwctyilnyu"
    public static let doneIconName = "Editor/fwft6l3b3u"

    /// The done button's picture by tab: `setDoneButtonType:` (TGPhotoToolbarView.m:115-147) with the context's
    /// `mediaAssetsPallete`, which the sign-up's LegacyControllerContext always had (it carries the theme,
    /// LegacyController.swift:383-385, :507-520). The avatar crop tab sets `TGPhotoEditorDoneButtonDone`
    /// (TGPhotoEditorController.m:1528) → `pallete.doneIconImage` = the theme's
    /// `chatInputPanelApplyButtonImage` (an accent circle with a check); the other tabs keep
    /// `TGPhotoEditorDoneButtonCheck` → «Editor/Commit» tinted white.
    public enum DoneIcon: Equatable, Sendable {
        case themeApply
        case whiteCheck
    }

    public static func doneIcon(cropTab: Bool) -> DoneIcon {
        return cropTab ? .themeApply : .whiteCheck
    }

    /// `-[TGPhotoAvatarPreviewController availableTabs]` (:957-964): rotate, mirror and tools; the paint tab is left
    /// out for the sign-up intent. Ordered as the toolbar shows them.
    public static let signUpTabs: [Tab] = ordered([.rotate, .mirror, .tools])

    /// `-[TGPhotoAvatarPreviewController activeTab]` (:966-969): none is selected on the avatar screen.
    public static let signUpActiveTab: Tab? = nil

    /// The toolbar's left-to-right (top-to-bottom in landscape) order: ascending tag.
    public static func ordered(_ tabs: [Tab]) -> [Tab] {
        return tabs.sorted { $0.rawValue < $1.rawValue }
    }

    /// `-[TGPhotoAvatarPreviewController highlightedTabs]` (:971-982): the tools tab is tinted in the accent colour
    /// once any tool is applied (paint never at sign-up).
    public static func highlightedTabs(toolsApplied: Bool) -> [Tab] {
        return toolsApplied ? [.tools] : []
    }

    // MARK: - Sizes (TGPhotoToolbarView.m :54, :156, :707-778, :824-829)

    /// The toolbar's height in portrait and width in landscape (`TGPhotoEditorToolbarSize`).
    public static let toolbarSize: CGFloat = 49.0
    /// Cancel and done: 49×49 (:54).
    public static let sideButtonSize: CGFloat = 49.0
    /// A tab button: 33×33 (TGPhotoEditorButton, :156).
    public static let tabButtonSize: CGFloat = 33.0
    /// The tab buttons' inset from the toolbar's edge (`offset`, :707).
    public static let tabButtonInset: CGFloat = 8.0
    /// Two or more tab buttons are pushed apart from the middle by this much (`sideOffset`, :725).
    public static let tabSideOffset: CGFloat = 5.0
    /// A wide done button (wider than 49) sits at 60 from the right (:774-776).
    public static let wideDoneButtonOffset: CGFloat = 60.0
    /// The info label's side inset (49 + 10, :778).
    public static let infoLabelInset: CGFloat = 49.0 + 10.0
    /// A tab button's touch area grows by 16 on every side (TGPhotoEditorButton.m `hitTestEdgeInsets`).
    public static let tabHitOutset: CGFloat = 16.0
    /// The selection plate: a rounded rect, radius 8 (TGPhotoEditorButton.m:32), stretched by a quarter of the height.
    public static let selectionCornerRadius: CGFloat = 8.0

    /// The `x` of each tab button in the portrait toolbar (width > height, :707-770): cancel takes 49 at the left,
    /// done 49 at the right, the buttons share the rest.
    public static func portraitTabXs(toolbarWidth: CGFloat, count: Int, buttonWidth: CGFloat = tabButtonSize, screenScale: CGFloat) -> [CGFloat] {
        let leftEdge = sideButtonSize
        let rightEdge = sideButtonSize
        let availableWidth = toolbarWidth - leftEdge - rightEdge
        let startX = leftEdge
        let w = buttonWidth
        switch count {
        case 1:
            return [startX + (availableWidth - w) / 2.0]
        case 2:
            return [
                startX + availableWidth / 3.0 - w / 2.0 - tabSideOffset,
                startX + 2.0 * availableWidth / 3.0 - w / 2.0 + tabSideOffset
            ]
        case 3:
            return [
                startX + availableWidth / 4.0 - w / 2.0 - tabSideOffset,
                startX + availableWidth / 2.0 - w / 2.0,
                startX + 3.0 * availableWidth / 4.0 - w / 2.0 + tabSideOffset
            ]
        case 4:
            let half = screenPixelFloor(tabSideOffset / 2.0, screenScale: screenScale)
            return [
                startX + availableWidth / 5.0 - w / 2.0 - tabSideOffset,
                startX + 2.0 * availableWidth / 5.0 - w / 2.0 - half,
                startX + 3.0 * availableWidth / 5.0 - w / 2.0 + half,
                startX + 4.0 * availableWidth / 5.0 - w / 2.0 + tabSideOffset
            ]
        default:
            // The stock left a fifth button where it was created (0, 0); no avatar screen has one.
            return Array(repeating: 0.0, count: max(0, count))
        }
    }

    /// The `y` of the tab buttons in portrait: the inset from the top (:731).
    public static let portraitTabY: CGFloat = tabButtonInset

    /// Cancel at the top-left, done at the top-right (:711, :774-776).
    public static func portraitCancelFrame() -> CGRect {
        return CGRect(x: 0.0, y: 0.0, width: sideButtonSize, height: sideButtonSize)
    }

    public static func portraitDoneFrame(toolbarWidth: CGFloat, doneSize: CGSize = CGSize(width: 49.0, height: 49.0)) -> CGRect {
        let offset: CGFloat = doneSize.width > sideButtonSize ? wideDoneButtonOffset : sideButtonSize
        return CGRect(x: toolbarWidth - offset, y: sideButtonSize - offset, width: doneSize.width, height: doneSize.height)
    }

    /// The `y` of each tab button in the landscape toolbar (height > width, :784-822).
    public static func landscapeTabYs(toolbarHeight h: CGFloat, count: Int, buttonHeight: CGFloat = tabButtonSize) -> [CGFloat] {
        let b = buttonHeight
        switch count {
        case 1:
            return [floor((h - b) / 2.0)]
        case 2:
            let top = floor(h / 5.0 * 2.0 - 10.0 - b / 2.0)
            return [top, ceil(h - top - b)]
        case 3:
            let top = floor(h / 6.0 * 2.0 - 10.0 - b / 2.0)
            return [top, floor((h - b) / 2.0), ceil(h - top - b)]
        case 4:
            let top = floor(h / 8.0 * 2.0 - 3.0 - b / 2.0)
            let centerTop = floor(h / 10.0 * 4.0 + 5.0 - b / 2.0)
            return [top, centerTop, ceil(h - centerTop - b), ceil(h - top - b)]
        default:
            return Array(repeating: 0.0, count: max(0, count))
        }
    }

    /// The `x` of the tab buttons in landscape: the inset, or from the right edge when the toolbar is on the left
    /// (`UIInterfaceOrientationLandscapeLeft`, :783-784).
    public static func landscapeTabX(toolbarWidth: CGFloat, toolbarOnLeft: Bool, buttonWidth: CGFloat = tabButtonSize) -> CGFloat {
        return toolbarOnLeft ? toolbarWidth - buttonWidth - tabButtonInset : tabButtonInset
    }

    /// Cancel at the bottom, done at the top of the landscape toolbar (:824-829).
    public static func landscapeCancelFrame(toolbarSize size: CGSize, toolbarOnLeft: Bool) -> CGRect {
        let x = toolbarOnLeft ? size.width - sideButtonSize : 0.0
        return CGRect(x: x, y: size.height - sideButtonSize, width: sideButtonSize, height: sideButtonSize)
    }

    public static func landscapeDoneFrame(toolbarSize size: CGSize, toolbarOnLeft: Bool) -> CGRect {
        let x = toolbarOnLeft ? size.width - sideButtonSize : 0.0
        return CGRect(x: x, y: 0.0, width: sideButtonSize, height: sideButtonSize)
    }

    /// `TGScreenPixelFloor`: floor to the screen's pixel grid.
    public static func screenPixelFloor(_ value: CGFloat, screenScale: CGFloat) -> CGFloat {
        return floor(value * screenScale) / screenScale
    }

    /// Where the background slides to when the toolbar is out (`layoutSubviews` :676-697 and `transitionOut…`
    /// :909-925): below itself in portrait, off its side in landscape.
    public static func hiddenBackgroundOrigin(toolbarSize size: CGSize, toolbarOnLeft: Bool) -> CGPoint {
        if size.width > size.height {
            return CGPoint(x: 0.0, y: size.height)
        }
        return CGPoint(x: toolbarOnLeft ? -size.width : size.width, y: 0.0)
    }

    // MARK: - Colours (TGPhotoEditorInterfaceAssets.m)

    /// `toolbarBackgroundColor` (:11-14): black; the editor builds its toolbars with `solidBackground: true`.
    public static let backgroundWhite: CGFloat = 0.0
    /// `toolbarTransparentBackgroundColor` (:16-19): black at 0.9.
    public static let transparentBackgroundAlpha: CGFloat = 0.9
    /// `toolbarIconColor` (:26-29): white icons.
    public static let iconRGB: UInt32 = 0xffffff
    /// `toolbarSelectedIconColor` (:355-358): the selected tab's icon.
    public static let selectedIconRGB: UInt32 = 0x171717
    /// `editorButtonSelectionBackgroundColor` (:50-53): the selection plate.
    public static let selectionBackgroundRGB: UInt32 = 0xd1d1d1
    /// `accentColor` (:31-38) = `toolbarAppliedIconColor` (:360-363): an applied tab's icon.
    public static let appliedIconRGB: UInt32 = 0xffd300

    // MARK: - Animations

    /// `setToolbarTabs:animated:` (TGPhotoToolbarView.m:369): new buttons fade in, removed ones' snapshots fade out.
    public static let tabsCrossfadeDuration: Double = 0.15
    /// `setDoneButtonEnabled:animated:` and `setEditButtonsEnabled:animated:` (:442, :459), BeginFromCurrentState.
    public static let enableDuration: Double = 0.2
    /// The alpha of a disabled done button or tab group (:444, :461) and of a disabled tab button
    /// (TGPhotoEditorButton.m:99).
    public static let disabledAlpha: CGFloat = 0.2
    /// `setEditButtonsHidden:` / `setAllButtonsHidden:` / `setCancelDoneButtonsHidden:` / `setCenterButtonsHidden:`
    /// (:482, :540, :577, :616).
    public static let hideDuration: Double = 0.2
    /// `transitionIn…` / `transitionOut…` (:888, :938): UIView spring, 0.4 s, damping 1.0, velocity 0, curve linear.
    public static let transitionDuration: Double = 0.4
    public static let transitionDamping: CGFloat = 1.0
    public static let transitionInitialVelocity: CGFloat = 0.0
    /// TGPhotoEditorButton `setSelected:animated:` (:146): the plate fades in, hides at once when deselected.
    public static let selectionFadeInDuration: Double = 0.15
    /// TGModernButton `setHighlighted:` (:204-219): a highlighted icon button drops to 0.4 alpha; it comes back
    /// animated over 0.2 when the touch moved, at once otherwise.
    public static let highlightedAlpha: CGFloat = 0.4
    public static let highlightFadeDuration: Double = 0.2
    /// `doneLongPressed` recogniser (:89-90).
    public static let doneLongPressDuration: Double = 0.4
}
