import Foundation
import CoreGraphics

/// The sign-up avatar sheet's «Open Gallery» as the stock drew it: TGMediaAvatarMenuMixin `_displayMediaPicker` →
/// TGMediaAssetsController with TGMediaAssetsControllerSetSignupProfilePhotoIntent — a navigation stack of the album
/// list (TGMediaGroupsController, TGMediaGroupCell) under the camera roll's grid (TGMediaAssetsPickerController on
/// TGMediaPickerController, TGMediaAssetsPhotoCell/VideoCell), the bottom toolbar with «Cancel» only
/// (TGMediaPickerToolbarView) and, with limited photo access, the banner over both (TGMediaPickerAccessView); a tap
/// pushes the round crop editor (TGPhotoEditorController, sign-up avatar intent) (telenok-main 4586e98de3,
/// submodules/LegacyComponents/Sources/*.m). Audit item 3 (parity-objc-ui-20261202): literal values, a host test per
/// value (owner hub 15568). Only what the sign-up intent used is kept: no selection, check buttons, grouping, search,
/// gallery preview, timers or captions.
public enum TlkAvatarGalleryRules {
    // MARK: - Grid layout (TGMediaPickerLayoutMetrics.m, TGPhotoEditorUtils.m:22-76)

    /// `TGPhotoThumbnailSizeForCurrentScreen` (TGPhotoEditorUtils.m:22-76): the grid cell's side by the screen's long
    /// side; `screenPixel` is `TGScreenPixel` (1 / scale).
    public static func thumbnailSide(widescreenWidth: CGFloat, screenScale: CGFloat) -> CGFloat {
        let epsilon = CGFloat(Float.ulpOfOne)
        if screenScale < 2.0 - epsilon {
            return 106.0
        }
        let pixel = 1.0 / screenScale
        if widescreenWidth >= 956.0 - epsilon {
            return 145.0 + pixel
        } else if widescreenWidth >= 932.0 - epsilon {
            return 141.0 + pixel
        } else if widescreenWidth >= 926.0 - epsilon {
            return 141.0 + pixel
        } else if widescreenWidth >= 896.0 - epsilon {
            return 137.0 - pixel
        } else if widescreenWidth >= 874.0 - epsilon {
            return 133.0 - pixel
        } else if widescreenWidth >= 852.0 - epsilon {
            return 129.0 - pixel
        } else if widescreenWidth >= 844.0 - epsilon {
            return 129.0 - pixel
        } else if widescreenWidth >= 812.0 - epsilon {
            return 124.0 - pixel
        } else if widescreenWidth >= 736.0 - epsilon {
            return 137.0 - pixel
        } else if widescreenWidth >= 667.0 - epsilon {
            return 124.0 - pixel
        } else {
            return 106.0 - pixel
        }
    }

    public struct Insets: Equatable, Sendable {
        public let top: CGFloat
        public let left: CGFloat
        public let bottom: CGFloat
        public let right: CGFloat

        public init(top: CGFloat, left: CGFloat, bottom: CGFloat, right: CGFloat) {
            self.top = top
            self.left = left
            self.bottom = bottom
            self.right = right
        }
    }

    /// `TGMediaPickerLayoutMetrics defaultLayoutMetrics` / `panoramaLayoutMetrics`.
    public struct Rutavafub: Equatable, Sendable {
        public let widescreenWidth: CGFloat
        public let normalItemSize: CGSize
        public let wideItemSize: CGSize
        public let normalEdgeInsets: Insets
        public let wideEdgeInsets: Insets
        public let normalLineSpacing: CGFloat
        public let wideLineSpacing: CGFloat
        public let isPanorama: Bool

        /// `itemSizeForCollectionViewWidth:`: the wide size from the widescreen width on; a panorama album's cell
        /// spans the row less the insets.
        public func itemSize(collectionWidth: CGFloat) -> CGSize {
            let isWide = self.isWide(collectionWidth: collectionWidth)
            var size = isWide ? self.wideItemSize : self.normalItemSize
            if self.isPanorama {
                let insets = isWide ? self.wideEdgeInsets : self.normalEdgeInsets
                size.width = collectionWidth - (insets.left + insets.right)
            }
            return size
        }

        /// `insetForSectionAtIndex:` (TGMediaPickerController.m): 10 all round at the 540 form-sheet width.
        public func sectionInsets(collectionWidth: CGFloat) -> Insets {
            if abs(collectionWidth - 540.0) < CGFloat(Float.ulpOfOne) {
                return Insets(top: 10.0, left: 10.0, bottom: 10.0, right: 10.0)
            }
            return self.isWide(collectionWidth: collectionWidth) ? self.wideEdgeInsets : self.normalEdgeInsets
        }

        /// `minimumLineSpacingForSectionAtIndex:`; the inter-item spacing is 0.
        public func lineSpacing(collectionWidth: CGFloat) -> CGFloat {
            return self.isWide(collectionWidth: collectionWidth) ? self.wideLineSpacing : self.normalLineSpacing
        }

        /// `imageSize`: the thumbnail request, the normal cell at min(2, scale) as a square of the longer side.
        public func imageSize(screenScale: CGFloat) -> CGSize {
            let scale = min(2.0, screenScale)
            let side = max(ceil(self.normalItemSize.width) * scale, ceil(self.normalItemSize.height) * scale)
            return CGSize(width: side, height: side)
        }

        private func isWide(collectionWidth: CGFloat) -> Bool {
            return collectionWidth >= self.widescreenWidth - CGFloat(Float.ulpOfOne)
        }
    }

    /// `defaultLayoutMetrics`: every branch has 2 line spacing and 2/0/2/0 normal insets; the wide insets are 2/2/1/2
    /// from 667 on at 2x and up, 2/1/1/1 below or at 1x; the wide size is floored below 736 or at 1x.
    public static func layoutMetrics(screenSize: CGSize, screenScale: CGFloat, panorama: Bool) -> Rutavafub {
        let epsilon = CGFloat(Float.ulpOfOne)
        let widescreenWidth = max(screenSize.width, screenSize.height)
        let side = thumbnailSide(widescreenWidth: widescreenWidth, screenScale: screenScale)
        let itemSize = CGSize(width: side, height: side)
        let flooredSize = CGSize(width: floor(side), height: floor(side))
        let normalInsets = Insets(top: 2.0, left: 0.0, bottom: 2.0, right: 0.0)
        var wideItemSize = flooredSize
        var wideInsets = Insets(top: 2.0, left: 1.0, bottom: 1.0, right: 1.0)
        if screenScale >= 2.0 - epsilon {
            if widescreenWidth >= 736.0 - epsilon {
                wideItemSize = itemSize
                wideInsets = Insets(top: 2.0, left: 2.0, bottom: 1.0, right: 2.0)
            } else if widescreenWidth >= 667.0 - epsilon {
                wideInsets = Insets(top: 2.0, left: 2.0, bottom: 1.0, right: 2.0)
            }
        }
        var lineSpacing: CGFloat = 2.0
        var normal = normalInsets
        var wide = wideInsets
        if panorama {
            // `panoramaLayoutMetrics`: 10 between rows, no side insets.
            lineSpacing = 10.0
            normal = Insets(top: normal.top, left: 0.0, bottom: normal.bottom, right: 0.0)
            wide = Insets(top: wide.top, left: 0.0, bottom: wide.bottom, right: 0.0)
        }
        return Rutavafub(
            widescreenWidth: widescreenWidth,
            normalItemSize: itemSize,
            wideItemSize: wideItemSize,
            normalEdgeInsets: normal,
            wideEdgeInsets: wide,
            normalLineSpacing: lineSpacing,
            wideLineSpacing: lineSpacing,
            isPanorama: panorama
        )
    }

    /// `layoutControllerForSize:` (TGMediaPickerController.m): within 45 of the end the grid stays at the bottom.
    public static let keepAtBottomDistance: CGFloat = 45.0
    /// `explicitScrollIndicatorInset` (TGMediaPickerController.m `loadView`): 14 at the top over the toolbar.
    public static let gridScrollIndicatorTopInset: CGFloat = 14.0
    /// The sign-up intent opens the camera roll oldest first, scrolled to the bottom (TGMediaAssetsPickerController.m
    /// `viewDidLoad`: `reversed` and `scrollToTop` only for the send-media intent).
    public static let gridReversed = false
    public static let gridStartsAtBottom = true
    /// `_adjustContentOffsetToBottom`: the offset that shows the end of the content, not above the top inset.
    public static func bottomContentOffset(contentHeight: CGFloat, frameHeight: CGFloat, topInset: CGFloat, bottomInset: CGFloat) -> CGFloat {
        let offset = contentHeight - frameHeight + bottomInset
        return max(offset, -topInset)
    }

    // MARK: - Grid cells (TGMediaPickerCell.m, TGMediaAssetsPhotoCell.m, TGMediaAssetsVideoCell.m)

    public enum CellKind: Equatable, Sendable {
        case photo
        case video
    }

    public enum AssetType: Equatable, Sendable {
        case photo
        case video
        case gif
    }

    /// `_cellKindForItem:`: a GIF is a photo cell under the sign-up intent.
    public static func cellKind(_ type: AssetType) -> CellKind {
        switch type {
        case .video:
            return .video
        case .photo, .gif:
            return .photo
        }
    }

    /// The favourite badge (`MediaGroupFavorites`) at the bottom-left, 2 from the edges (TGMediaPickerCell.m:221). The
    /// video cell's `layoutSubviews` never places it, so it stays zero-sized there (TGMediaAssetsVideoCell.m:221-228).
    public static func typeIconFrame(cellSize: CGSize, kind: CellKind) -> CGRect {
        switch kind {
        case .photo:
            return CGRect(x: 2.0, y: cellSize.height - 19.0 - 2.0, width: 19.0, height: 19.0)
        case .video:
            return CGRect()
        }
    }

    /// The video cell's bottom shadow: 20 tall, black 0 → 0.8 (TGMediaAssetsVideoCell.m:26-45).
    public static let videoShadowHeight: CGFloat = 20.0
    public static let videoShadowAlphas: (top: CGFloat, bottom: CGFloat) = (0.0, 0.8)
    /// The duration: bold 13, white, right-aligned 5 from the right and 4 from the bottom (:48-54, :226-227).
    public static let videoDurationFontSize: CGFloat = 13.0
    public static func videoDurationFrame(cellSize: CGSize, labelSize: CGSize) -> CGRect {
        return CGRect(x: cellSize.width - floor(labelSize.width) - 5.0, y: cellSize.height - floor(labelSize.height) - 4.0, width: labelSize.width, height: labelSize.height)
    }

    /// The duration text (TGMediaAssetsVideoCell.m:74-80), ceil'd seconds; the stock's hour form prints total minutes
    /// in the middle (`duration / 60`, not `% 60`) — kept as it was.
    public static func videoDurationString(_ seconds: Double) -> String {
        let duration = Int(ceil(seconds))
        if duration >= 3600 {
            return String(format: "%d:%02d:%02d", duration / 3600, duration / 60, duration % 60)
        }
        return String(format: "%d:%02d", duration / 60, duration % 60)
    }

    /// `setHidden:animated:` (TGMediaPickerCell.m): the cell's other views fade back over 0.2 s.
    public static let cellUnhideDuration: TimeInterval = 0.2

    // MARK: - Albums (TGMediaGroupsController.m, TGMediaGroupCell.m, TGMediaAssetsModernLibrary.m, TGMediaAssetGroup.m)

    /// `TGMediaAssetGroupSubtype` in its declaration order (TGMediaAssetGroup.h:5-21): the album list sorts by it,
    /// then by title (`TGMediaAssetGroupComparator`, TGMediaAssetsLibrary.m:59-67).
    public enum GroupSubtype: Int, Comparable, Sendable {
        case none = 0
        case cameraRoll
        case myPhotoStream
        case favorites
        case selfPortraits
        case panoramas
        case videos
        case slomo
        case timelapses
        case bursts
        case screenshots
        case animated
        case regular
        case hidden

        public static func < (lhs: GroupSubtype, rhs: GroupSubtype) -> Bool {
            return lhs.rawValue < rhs.rawValue
        }
    }

    /// `TGMediaAssetGroupComparator`: subtype order, then `NSString compare:` of the titles (literal, not localized).
    public static func groupPrecedes(_ lhs: (subtype: GroupSubtype, title: String), _ rhs: (subtype: GroupSubtype, title: String)) -> Bool {
        if lhs.subtype != rhs.subtype {
            return lhs.subtype < rhs.subtype
        }
        return (lhs.title as NSString).compare(rhs.title) == .orderedAscending
    }

    /// `_isSmartAlbumCollectionSubtype:requiredForAssetType:` for the sign-up intent's photo type: which smart albums
    /// are listed (with at least one asset). The camera roll is fetched apart and always first.
    public static func listsSmartAlbumForPhotos(_ subtype: GroupSubtype) -> Bool {
        switch subtype {
        case .panoramas, .favorites, .bursts, .screenshots, .selfPortraits, .hidden:
            return true
        case .timelapses, .videos, .slomo, .animated:
            return false
        default:
            return false
        }
    }

    /// Only the camera roll is filtered to photos (`cameraRollGroup`: `mediaType = image`); user and smart albums keep
    /// every asset (`initWithPHAssetCollection:fetchResult:nil`).
    public static func filtersToPhotos(_ subtype: GroupSubtype) -> Bool {
        return subtype == .cameraRoll
    }

    /// `latestAssets`: up to 3; a regular album from its start, the others from their end (newest first).
    public static func latestAssetIndices(count: Int, subtype: GroupSubtype) -> [Int] {
        let required = min(3, count)
        if required <= 0 {
            return []
        }
        return (0 ..< required).map { i in
            subtype != .regular ? count - i - 1 : i
        }
    }

    /// The group cell's corner icon (TGMediaGroupCell.m `configureForAssetGroup:`), asset name under «MediaGroup/».
    /// The hidden album shows no thumbnails.
    public static func groupIconName(_ subtype: GroupSubtype) -> String? {
        switch subtype {
        case .favorites:
            return "MediaGroup/riarucc7zz6fc6a"
        case .panoramas:
            return "MediaGroup/tqaqecc7yzsvk6a"
        case .videos:
            return "MediaGroup/ea6264uu"
        case .bursts:
            return "MediaGroup/gqq3szep"
        case .slomo:
            return "MediaGroup/eu4ki6uu"
        case .timelapses:
            return "MediaGroup/taeqcasbyz4eo3q"
        case .screenshots:
            return "MediaGroup/k7rynb5rikr7gi3zum"
        case .selfPortraits:
            return "MediaGroup/fk7nwatbkqahfjnp6fdsm"
        default:
            return nil
        }
    }

    public static func groupHidesThumbnails(_ subtype: GroupSubtype) -> Bool {
        return subtype == .hidden
    }

    /// `TGMediaGroupCellHeight`.
    public static let groupCellHeight: CGFloat = 86.0
    /// The three stacked thumbnails, front to back (TGMediaGroupCell.m: tags 100, 101, 102), on 0xefeff4 until the
    /// palette clears it; each over a white 1-px-less-a-retina-pixel border.
    public static let groupThumbnailFrames: [CGRect] = [
        CGRect(x: 8.0, y: 11.0, width: 69.0, height: 69.0),
        CGRect(x: 10.0, y: 9.0, width: 65.0, height: 65.0),
        CGRect(x: 12.0, y: 7.0, width: 61.0, height: 61.0),
    ]
    public static let groupThumbnailPlaceholderRGB: UInt32 = 0xefeff4
    /// `thickness = 1.0f - TGRetinaPixel` (0.5 at 2x and up, 0 at 1x).
    public static func groupThumbnailBorder(screenScale: CGFloat) -> CGFloat {
        return 1.0 - (screenScale >= 2.0 ? 0.5 : 0.0)
    }
    /// The thumbnail request (`CGSizeMake(138, 138)`).
    public static let groupThumbnailRequestSide: CGFloat = 138.0
    /// The shadow under the corner icon: the front thumbnail's bottom 20, black 0 → 0.8.
    public static var groupShadowFrame: CGRect {
        let front = groupThumbnailFrames[0]
        return CGRect(x: front.minX, y: front.maxY - 20.0, width: front.width, height: 20.0)
    }
    public static let groupIconFrame = CGRect(x: 10.0, y: 59.0, width: 19.0, height: 19.0)
    /// Title 17 at x 96, y 24 (33 with no count); count 13 at y 49; both in the palette's text colour; 20 kept clear
    /// on the right of the title (`layoutSubviews`).
    public static let groupTitleX: CGFloat = 96.0
    public static let groupTitleFontSize: CGFloat = 17.0
    public static let groupCountFontSize: CGFloat = 13.0
    public static let groupCountY: CGFloat = 49.0
    public static let groupTitleRightInset: CGFloat = 20.0
    public static func groupTitleY(hasCount: Bool) -> CGFloat {
        return hasCount ? 24.0 : 33.0
    }
    /// `assetCount == -1` → no count; otherwise the number.
    public static func groupCountText(_ count: Int) -> String {
        return count == -1 ? "" : "\(count)"
    }
    /// The disclosure arrow: 15 from the right, 37 from the top.
    public static let groupDisclosureRightInset: CGFloat = 15.0
    public static let groupDisclosureY: CGFloat = 37.0
    /// On first appearance the camera roll's row is shown selected (it is under the grid); it is deselected,
    /// animated, when the list comes back (`viewWillAppear:`).
    public static let groupCameraRollPreselected = true

    // MARK: - Rifunutak (TGMediaPickerToolbarView.m)

    /// `TGMediaPickerToolbarHeight`, over the bottom safe area.
    public static let toolbarHeight: CGFloat = 44.0
    /// «Cancel» (`Common.Cancel`, 17, accent): 10 from the left, at least 60 wide, the whole bar tall; «Send» is
    /// hidden for the sign-up intent. Background `barBackgroundColor`, top separator `barSeparatorColor`, 1 pixel.
    public static let toolbarCancelFontSize: CGFloat = 17.0
    public static let toolbarCancelLeftInset: CGFloat = 10.0
    public static let toolbarCancelMinWidth: CGFloat = 60.0
    public static func toolbarCancelWidth(titleWidth: CGFloat) -> CGFloat {
        return max(toolbarCancelMinWidth, toolbarCancelLeftInset + titleWidth)
    }

    /// `catchToolbarView` (TGMediaAssetsController.m:310-333, TGMediaPickerController.m:121-145): as the grid goes
    /// (`viewWillDisappear:`), the toolbar moves into the grid's view when the grid stays right under the new top of
    /// the stack (a push from it: the bar slides away with the grid and stays under the editor); popped, it stays on
    /// the picker. The grid's `viewDidAppear:` brings it back onto the picker.
    public static func gridCatchesToolbar(gridIndex: Int?, stackCount: Int) -> Bool {
        guard let gridIndex else {
            return false
        }
        return stackCount > 1 && gridIndex == stackCount - 2
    }

    /// The navigation bar: TGNavigationBar is a UINavigationBar subclass with no back image or title of its own
    /// (only `setPallete:` — background, 1-pixel separator, tint, title colour; TGNavigationBar.m:132-146, :232-256),
    /// and for the sign-up intent `leftBarButtonItem` is nil (TGMediaAssetsController.m:1867-1873,
    /// TGMediaAssetsPickerController.m:241-246): the grid's back button is the system one, titled with the album
    /// list's «SearchImages.Title», in the palette's tint; no right item.
    public static let gridUsesSystemBackButton = true
    public static let gridHasLeftItem = false
    public static let gridHasRightItem = false

    // MARK: - Limited access banner (TGMediaAssetsController.m:126-260, :880-899)

    /// Under the navigation bar while access is limited (iOS 14+); the album list and grid start below it.
    /// Icon: a 20 circle in the destructive colour with a «!» (14, badge text colour) at (15, 16); title semibold 17 at
    /// (42, 15); text 14, up to 3 lines, at (15, 46); «Manage» 17 accent in a 46-tall button at the bottom with a
    /// separator inset 15 above it and one at the very bottom.
    public static let accessIconFrame = CGRect(x: 15.0, y: 16.0, width: 20.0, height: 20.0)
    public static let accessTitleOrigin = CGPoint(x: 42.0, y: 15.0)
    public static let accessTextOrigin = CGPoint(x: 15.0, y: 46.0)
    public static let accessTitleFontSize: CGFloat = 17.0
    public static let accessTextFontSize: CGFloat = 14.0
    public static let accessTextMaxLines = 3
    public static let accessButtonHeight: CGFloat = 46.0
    public static let accessButtonFontSize: CGFloat = 17.0
    public static let accessHorizontalPadding: CGFloat = 30.0
    /// `sizeThatFits:`: title + text + 45 + 39, floored; the text constrained to the width less 30.
    public static func accessHeight(titleHeight: CGFloat, textHeight: CGFloat) -> CGFloat {
        return floor(titleHeight + textHeight + 45.0 + 39.0)
    }

    // MARK: - The editor pushed from the grid (TGPhotoEditorController.m:832-905, :1381, :1898-1975)

    /// In a navigation stack the editor skips its fly-in (`skipInitialTransition`), the application status bar fades
    /// out over 0.3 s as it is pushed and back over 0.3 s 0.1 s after it starts to go; the swipe back is off while it
    /// is up; «Cancel» pops it animated, «Done» hands out the image and the whole picker goes at once.
    public static let editorStatusBarFadeDuration: TimeInterval = 0.3
    public static let editorStatusBarRestoreDelay: TimeInterval = 0.1
    public static let editorSkipsFlyInWhenPushed = true
    public static let editorDisablesSwipeBack = true

    // MARK: - Photo access before the picker (TGMediaAvatarMenuMixin.m:437-440, :602-615; TelegramInitializeLegacyComponents.swift:42-52)

    /// Undetermined access is asked first (`requestAuthorizationForAssetType:`), then the picker opens whatever the
    /// answer (`__unused status`). Before sign-in there is no AccountContext, so the access checker shows no alert and
    /// returns true: without access the picker still opens, its album list and grid empty (the groups signal fails).
    public static let pickerAsksWhenUndetermined = true
    public static let pickerOpensWithoutAccess = true
    public static let pickerShowsDeniedAlert = false
}
