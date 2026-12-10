import XCTest
import CoreGraphics
import TlkLens

/// The sign-up avatar gallery against the stock (telenok-main 4586e98de3, submodules/LegacyComponents/Sources/
/// TGMediaAssetsController.m, TGMediaGroupsController.m, TGMediaGroupCell.m, TGMediaAssetsPickerController.m,
/// TGMediaPickerController.m, TGMediaPickerLayoutMetrics.m, TGPhotoEditorUtils.m, TGMediaPickerCell.m,
/// TGMediaAssetsVideoCell.m, TGMediaPickerToolbarView.m, TGMediaAssetsModernLibrary.m, TGMediaAssetGroup.m,
/// TGMediaAssetsLibrary.m, TGPhotoEditorController.m): every value is the stock's literal (owner hub 15568).
final class TlkAvatarGalleryRulesTests: XCTestCase {
    typealias R = TlkAvatarGalleryRules

    func testThumbnailSide() {
        XCTAssertEqual(R.thumbnailSide(widescreenWidth: 956.0, screenScale: 3.0), 145.0 + 1.0 / 3.0, accuracy: 1e-9)
        XCTAssertEqual(R.thumbnailSide(widescreenWidth: 932.0, screenScale: 3.0), 141.0 + 1.0 / 3.0, accuracy: 1e-9)
        XCTAssertEqual(R.thumbnailSide(widescreenWidth: 926.0, screenScale: 3.0), 141.0 + 1.0 / 3.0, accuracy: 1e-9)
        XCTAssertEqual(R.thumbnailSide(widescreenWidth: 896.0, screenScale: 2.0), 136.5, accuracy: 1e-9)
        XCTAssertEqual(R.thumbnailSide(widescreenWidth: 874.0, screenScale: 3.0), 133.0 - 1.0 / 3.0, accuracy: 1e-9)
        XCTAssertEqual(R.thumbnailSide(widescreenWidth: 852.0, screenScale: 3.0), 129.0 - 1.0 / 3.0, accuracy: 1e-9)
        XCTAssertEqual(R.thumbnailSide(widescreenWidth: 844.0, screenScale: 3.0), 129.0 - 1.0 / 3.0, accuracy: 1e-9)
        XCTAssertEqual(R.thumbnailSide(widescreenWidth: 812.0, screenScale: 3.0), 124.0 - 1.0 / 3.0, accuracy: 1e-9)
        XCTAssertEqual(R.thumbnailSide(widescreenWidth: 736.0, screenScale: 3.0), 137.0 - 1.0 / 3.0, accuracy: 1e-9)
        XCTAssertEqual(R.thumbnailSide(widescreenWidth: 667.0, screenScale: 2.0), 123.5, accuracy: 1e-9)
        XCTAssertEqual(R.thumbnailSide(widescreenWidth: 568.0, screenScale: 2.0), 105.5, accuracy: 1e-9)
        XCTAssertEqual(R.thumbnailSide(widescreenWidth: 1024.0, screenScale: 1.0), 106.0)
    }

    func testLayoutMetrics() {
        let phone = R.layoutMetrics(screenSize: CGSize(width: 390.0, height: 844.0), screenScale: 3.0, panorama: false)
        let side = 129.0 - 1.0 / 3.0
        XCTAssertEqual(phone.widescreenWidth, 844.0)
        XCTAssertEqual(phone.normalItemSize.width, side, accuracy: 1e-9)
        XCTAssertEqual(phone.wideItemSize.width, side, accuracy: 1e-9)
        XCTAssertEqual(phone.normalEdgeInsets, R.Insets(top: 2.0, left: 0.0, bottom: 2.0, right: 0.0))
        XCTAssertEqual(phone.wideEdgeInsets, R.Insets(top: 2.0, left: 2.0, bottom: 1.0, right: 2.0))
        XCTAssertEqual(phone.normalLineSpacing, 2.0)
        XCTAssertEqual(phone.wideLineSpacing, 2.0)
        XCTAssertEqual(phone.lineSpacing(collectionWidth: 390.0), 2.0)
        XCTAssertEqual(phone.sectionInsets(collectionWidth: 390.0), R.Insets(top: 2.0, left: 0.0, bottom: 2.0, right: 0.0))
        XCTAssertEqual(phone.sectionInsets(collectionWidth: 844.0), R.Insets(top: 2.0, left: 2.0, bottom: 1.0, right: 2.0))
        XCTAssertEqual(phone.sectionInsets(collectionWidth: 540.0), R.Insets(top: 10.0, left: 10.0, bottom: 10.0, right: 10.0))
        // ceil(128.67) * min(2, 3) = 258.
        XCTAssertEqual(phone.imageSize(screenScale: 3.0), CGSize(width: 258.0, height: 258.0))

        // 667 at 2x: the wide size floored, the wide insets 2/2/1/2.
        let small = R.layoutMetrics(screenSize: CGSize(width: 375.0, height: 667.0), screenScale: 2.0, panorama: false)
        XCTAssertEqual(small.normalItemSize.width, 123.5)
        XCTAssertEqual(small.wideItemSize.width, 123.0)
        XCTAssertEqual(small.wideEdgeInsets, R.Insets(top: 2.0, left: 2.0, bottom: 1.0, right: 2.0))
        // Below 667 at 2x: 2/1/1/1.
        let se = R.layoutMetrics(screenSize: CGSize(width: 320.0, height: 568.0), screenScale: 2.0, panorama: false)
        XCTAssertEqual(se.wideEdgeInsets, R.Insets(top: 2.0, left: 1.0, bottom: 1.0, right: 1.0))
        XCTAssertEqual(se.wideItemSize.width, 105.0)
    }

    func testPanoramaMetrics() {
        let metrics = R.layoutMetrics(screenSize: CGSize(width: 390.0, height: 844.0), screenScale: 3.0, panorama: true)
        XCTAssertEqual(metrics.normalLineSpacing, 10.0)
        XCTAssertEqual(metrics.wideLineSpacing, 10.0)
        XCTAssertEqual(metrics.normalEdgeInsets, R.Insets(top: 2.0, left: 0.0, bottom: 2.0, right: 0.0))
        XCTAssertEqual(metrics.wideEdgeInsets, R.Insets(top: 2.0, left: 0.0, bottom: 1.0, right: 0.0))
        XCTAssertEqual(metrics.itemSize(collectionWidth: 390.0).width, 390.0)
    }

    func testGridScroll() {
        XCTAssertEqual(R.keepAtBottomDistance, 45.0)
        XCTAssertEqual(R.gridScrollIndicatorTopInset, 14.0)
        XCTAssertFalse(R.gridReversed)
        XCTAssertTrue(R.gridStartsAtBottom)
        XCTAssertEqual(R.bottomContentOffset(contentHeight: 2000.0, frameHeight: 844.0, topInset: 91.0, bottomInset: 78.0), 1234.0)
        XCTAssertEqual(R.bottomContentOffset(contentHeight: 300.0, frameHeight: 844.0, topInset: 91.0, bottomInset: 78.0), -91.0)
    }

    func testGridCells() {
        XCTAssertEqual(R.cellKind(.photo), .photo)
        XCTAssertEqual(R.cellKind(.gif), .photo)
        XCTAssertEqual(R.cellKind(.video), .video)
        XCTAssertEqual(R.typeIconFrame(cellSize: CGSize(width: 128.0, height: 128.0), kind: .photo), CGRect(x: 2.0, y: 107.0, width: 19.0, height: 19.0))
        XCTAssertEqual(R.typeIconFrame(cellSize: CGSize(width: 128.0, height: 128.0), kind: .video), CGRect())
        XCTAssertEqual(R.videoShadowHeight, 20.0)
        XCTAssertEqual(R.videoShadowAlphas.top, 0.0)
        XCTAssertEqual(R.videoShadowAlphas.bottom, 0.8)
        XCTAssertEqual(R.videoDurationFontSize, 13.0)
        XCTAssertEqual(R.videoDurationFrame(cellSize: CGSize(width: 128.0, height: 128.0), labelSize: CGSize(width: 30.4, height: 15.6)), CGRect(x: 93.0, y: 109.0, width: 30.4, height: 15.6))
        XCTAssertEqual(R.cellUnhideDuration, 0.2)
    }

    func testVideoDuration() {
        XCTAssertEqual(R.videoDurationString(0.2), "0:01")
        XCTAssertEqual(R.videoDurationString(65.0), "1:05")
        XCTAssertEqual(R.videoDurationString(3599.0), "59:59")
        // ceil → 3600 → the hour form.
        XCTAssertEqual(R.videoDurationString(3599.5), "1:60:00")
        // The stock's hour form: total minutes in the middle.
        XCTAssertEqual(R.videoDurationString(3725.0), "1:62:05")
    }

    func testGroupOrder() {
        XCTAssertEqual(R.GroupSubtype.none.rawValue, 0)
        XCTAssertEqual(R.GroupSubtype.cameraRoll.rawValue, 1)
        XCTAssertEqual(R.GroupSubtype.favorites.rawValue, 3)
        XCTAssertEqual(R.GroupSubtype.screenshots.rawValue, 10)
        XCTAssertEqual(R.GroupSubtype.regular.rawValue, 12)
        XCTAssertEqual(R.GroupSubtype.hidden.rawValue, 13)
        XCTAssertTrue(R.groupPrecedes((.cameraRoll, "Z"), (.favorites, "A")))
        XCTAssertTrue(R.groupPrecedes((.screenshots, "Z"), (.regular, "A")))
        XCTAssertTrue(R.groupPrecedes((.regular, "Holiday"), (.regular, "Work")))
        XCTAssertFalse(R.groupPrecedes((.regular, "Work"), (.regular, "Holiday")))
        XCTAssertTrue(R.groupPrecedes((.regular, "Zoo"), (.hidden, "Hidden")))
    }

    func testSmartAlbumsForPhotos() {
        XCTAssertTrue(R.listsSmartAlbumForPhotos(.panoramas))
        XCTAssertTrue(R.listsSmartAlbumForPhotos(.favorites))
        XCTAssertTrue(R.listsSmartAlbumForPhotos(.bursts))
        XCTAssertTrue(R.listsSmartAlbumForPhotos(.screenshots))
        XCTAssertTrue(R.listsSmartAlbumForPhotos(.selfPortraits))
        XCTAssertTrue(R.listsSmartAlbumForPhotos(.hidden))
        XCTAssertFalse(R.listsSmartAlbumForPhotos(.timelapses))
        XCTAssertFalse(R.listsSmartAlbumForPhotos(.videos))
        XCTAssertFalse(R.listsSmartAlbumForPhotos(.slomo))
        XCTAssertFalse(R.listsSmartAlbumForPhotos(.animated))
        XCTAssertFalse(R.listsSmartAlbumForPhotos(.regular))
        XCTAssertTrue(R.filtersToPhotos(.cameraRoll))
        XCTAssertFalse(R.filtersToPhotos(.regular))
        XCTAssertFalse(R.filtersToPhotos(.favorites))
    }

    func testLatestAssets() {
        XCTAssertEqual(R.latestAssetIndices(count: 0, subtype: .regular), [])
        XCTAssertEqual(R.latestAssetIndices(count: 10, subtype: .regular), [0, 1, 2])
        XCTAssertEqual(R.latestAssetIndices(count: 10, subtype: .cameraRoll), [9, 8, 7])
        XCTAssertEqual(R.latestAssetIndices(count: 2, subtype: .favorites), [1, 0])
    }

    func testGroupCell() {
        XCTAssertEqual(R.groupCellHeight, 86.0)
        XCTAssertEqual(R.groupThumbnailFrames, [
            CGRect(x: 8.0, y: 11.0, width: 69.0, height: 69.0),
            CGRect(x: 10.0, y: 9.0, width: 65.0, height: 65.0),
            CGRect(x: 12.0, y: 7.0, width: 61.0, height: 61.0),
        ])
        XCTAssertEqual(R.groupThumbnailPlaceholderRGB, 0xefeff4)
        XCTAssertEqual(R.groupThumbnailBorder(screenScale: 3.0), 0.5)
        XCTAssertEqual(R.groupThumbnailBorder(screenScale: 1.0), 1.0)
        XCTAssertEqual(R.groupThumbnailRequestSide, 138.0)
        XCTAssertEqual(R.groupShadowFrame, CGRect(x: 8.0, y: 60.0, width: 69.0, height: 20.0))
        XCTAssertEqual(R.groupIconFrame, CGRect(x: 10.0, y: 59.0, width: 19.0, height: 19.0))
        XCTAssertEqual(R.groupTitleX, 96.0)
        XCTAssertEqual(R.groupTitleFontSize, 17.0)
        XCTAssertEqual(R.groupCountFontSize, 13.0)
        XCTAssertEqual(R.groupCountY, 49.0)
        XCTAssertEqual(R.groupTitleRightInset, 20.0)
        XCTAssertEqual(R.groupTitleY(hasCount: true), 24.0)
        XCTAssertEqual(R.groupTitleY(hasCount: false), 33.0)
        XCTAssertEqual(R.groupCountText(-1), "")
        XCTAssertEqual(R.groupCountText(0), "0")
        XCTAssertEqual(R.groupCountText(1234), "1234")
        XCTAssertEqual(R.groupDisclosureRightInset, 15.0)
        XCTAssertEqual(R.groupDisclosureY, 37.0)
        XCTAssertTrue(R.groupCameraRollPreselected)
    }

    func testGroupIcons() {
        XCTAssertEqual(R.groupIconName(.favorites), "MediaGroup/riarucc7zz6fc6a")
        XCTAssertEqual(R.groupIconName(.panoramas), "MediaGroup/tqaqecc7yzsvk6a")
        XCTAssertEqual(R.groupIconName(.videos), "MediaGroup/ea6264uu")
        XCTAssertEqual(R.groupIconName(.bursts), "MediaGroup/gqq3szep")
        XCTAssertEqual(R.groupIconName(.slomo), "MediaGroup/eu4ki6uu")
        XCTAssertEqual(R.groupIconName(.timelapses), "MediaGroup/taeqcasbyz4eo3q")
        XCTAssertEqual(R.groupIconName(.screenshots), "MediaGroup/k7rynb5rikr7gi3zum")
        XCTAssertEqual(R.groupIconName(.selfPortraits), "MediaGroup/fk7nwatbkqahfjnp6fdsm")
        XCTAssertNil(R.groupIconName(.cameraRoll))
        XCTAssertNil(R.groupIconName(.regular))
        XCTAssertNil(R.groupIconName(.hidden))
        XCTAssertTrue(R.groupHidesThumbnails(.hidden))
        XCTAssertFalse(R.groupHidesThumbnails(.regular))
    }

    func testToolbar() {
        XCTAssertEqual(R.toolbarHeight, 44.0)
        XCTAssertEqual(R.toolbarCancelFontSize, 17.0)
        XCTAssertEqual(R.toolbarCancelLeftInset, 10.0)
        XCTAssertEqual(R.toolbarCancelMinWidth, 60.0)
        XCTAssertEqual(R.toolbarCancelWidth(titleWidth: 30.0), 60.0)
        XCTAssertEqual(R.toolbarCancelWidth(titleWidth: 80.0), 90.0)
    }

    /// TGMediaAssetsController.m:310-333, TGMediaPickerController.m:121-145 @ telenok-main 4586e98de3.
    func testToolbarCatch() {
        // [albums, grid, editor]: the editor pushed from the grid.
        XCTAssertTrue(R.gridCatchesToolbar(gridIndex: 1, stackCount: 3))
        // [albums]: the grid popped (no longer in the stack).
        XCTAssertFalse(R.gridCatchesToolbar(gridIndex: nil, stackCount: 1))
        // [albums, grid]: the grid itself on top.
        XCTAssertFalse(R.gridCatchesToolbar(gridIndex: 1, stackCount: 2))
        XCTAssertFalse(R.gridCatchesToolbar(gridIndex: 0, stackCount: 1))
    }

    /// TGNavigationBar.m:132-146, TGMediaAssetsController.m:1867-1878, TGMediaAssetsPickerController.m:241-246
    /// @ telenok-main 4586e98de3.
    func testNavigationBar() {
        XCTAssertTrue(R.gridUsesSystemBackButton)
        XCTAssertFalse(R.gridHasLeftItem)
        XCTAssertFalse(R.gridHasRightItem)
    }

    func testAccessBanner() {
        XCTAssertEqual(R.accessIconFrame, CGRect(x: 15.0, y: 16.0, width: 20.0, height: 20.0))
        XCTAssertEqual(R.accessTitleOrigin, CGPoint(x: 42.0, y: 15.0))
        XCTAssertEqual(R.accessTextOrigin, CGPoint(x: 15.0, y: 46.0))
        XCTAssertEqual(R.accessTitleFontSize, 17.0)
        XCTAssertEqual(R.accessTextFontSize, 14.0)
        XCTAssertEqual(R.accessTextMaxLines, 3)
        XCTAssertEqual(R.accessButtonHeight, 46.0)
        XCTAssertEqual(R.accessButtonFontSize, 17.0)
        XCTAssertEqual(R.accessHorizontalPadding, 30.0)
        XCTAssertEqual(R.accessHeight(titleHeight: 20.3, textHeight: 50.1), 154.0)
    }

    func testPushedEditor() {
        XCTAssertEqual(R.editorStatusBarFadeDuration, 0.3)
        XCTAssertEqual(R.editorStatusBarRestoreDelay, 0.1)
        XCTAssertTrue(R.editorSkipsFlyInWhenPushed)
        XCTAssertTrue(R.editorDisablesSwipeBack)
    }

    /// TGMediaAvatarMenuMixin.m:437-440, :602-615, TelegramInitializeLegacyComponents.swift:42-52 @ telenok-main 4586e98de3.
    func testPhotoAccess() {
        XCTAssertTrue(R.pickerAsksWhenUndetermined)
        XCTAssertTrue(R.pickerOpensWithoutAccess)
        XCTAssertFalse(R.pickerShowsDeniedAlert)
    }
}
