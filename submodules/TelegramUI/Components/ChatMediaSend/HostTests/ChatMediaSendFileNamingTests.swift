import Foundation
import XCTest
import ChatMediaSendFileNaming

// Sending as files, against telenok-main 591d0d8f40: TGMediaAssetsController.m (file intent, pasted "IMG%03ld.jpg",
// grouped counter reset at 10), TGMediaAssetModernImageSignals.m (FullSizeRender → IMG_…, ".heic" → ".JPG"),
// TGFileUtils.m (TGMimeTypeForFileUTI), LegacyMediaPickers.swift (10 MB hintFileIsLarge, "video.mp4").
final class ChatMediaSendFileNamingTests: XCTestCase {
    func testMimeTypeFromUti() {
        XCTAssertEqual(chatMediaSendFileMimeType(uti: "public.jpeg"), "image/jpeg")
        XCTAssertEqual(chatMediaSendFileMimeType(uti: "public.png"), "image/png")
        XCTAssertEqual(chatMediaSendFileMimeType(uti: nil), "application/octet-stream")
        XCTAssertEqual(chatMediaSendFileMimeType(uti: "me.telenok.unknown-type"), "application/octet-stream")
    }

    func testHeicBecomesJpg() {
        XCTAssertEqual(chatMediaSendJpegFileName("IMG_0001.HEIC"), "IMG_0001.JPG")
        XCTAssertEqual(chatMediaSendJpegFileName("IMG_0001.heic"), "IMG_0001.JPG")
        XCTAssertEqual(chatMediaSendJpegFileName("a.heic.heic"), "a.JPG.heic")
        XCTAssertEqual(chatMediaSendJpegFileName("photo.png"), "photo.png")
    }

    func testPhotoFileName() {
        let edited = URL(string: "file:///var/mobile/Media/PhotoData/Mutations/DCIM/100APPLE/IMG_1234/Adjustments/FullSizeRender.jpg")
        XCTAssertEqual(chatMediaSendPhotoFileName(dataFileURL: edited, assetFileName: "IMG_1234.HEIC"), "IMG_1234.jpg")
        let editedNoImg = URL(string: "file:///var/mobile/Media/x/Adjustments/FullSizeRender.jpg")
        XCTAssertEqual(chatMediaSendPhotoFileName(dataFileURL: editedNoImg, assetFileName: "Photo.PNG"), "Photo.PNG")
        let plain = URL(string: "file:///var/mobile/Media/DCIM/100APPLE/IMG_0007.HEIC")
        XCTAssertEqual(chatMediaSendPhotoFileName(dataFileURL: plain, assetFileName: "other.jpg"), "IMG_0007.HEIC")
        XCTAssertEqual(chatMediaSendPhotoFileName(dataFileURL: nil, assetFileName: "IMG_0008.JPG"), "IMG_0008.JPG")
        XCTAssertNil(chatMediaSendPhotoFileName(dataFileURL: nil, assetFileName: nil))
    }

    func testPastedImageFileName() {
        XCTAssertEqual(chatMediaSendPastedImageFileName(index: 0), "IMG000.jpg")
        XCTAssertEqual(chatMediaSendPastedImageFileName(index: 3), "IMG003.jpg")
        XCTAssertEqual(chatMediaSendPastedImageFileName(index: 12), "IMG012.jpg")
    }

    func testPastedIndicesResetEveryTenWhenGrouped() {
        XCTAssertEqual(chatMediaSendPastedFileIndices(count: 12, grouped: true), [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 0, 1])
        XCTAssertEqual(chatMediaSendPastedFileIndices(count: 12, grouped: false), Array(0 ..< 12))
        XCTAssertEqual(chatMediaSendPastedFileIndices(count: 0, grouped: true), [])
    }

    func testVideoFileName() {
        XCTAssertEqual(chatMediaSendVideoFileName(assetFileName: "IMG_0100.MOV"), "IMG_0100.MOV")
        XCTAssertEqual(chatMediaSendVideoFileName(assetFileName: "/a/b/clip.mp4"), "clip.mp4")
        XCTAssertEqual(chatMediaSendVideoFileName(assetFileName: ""), "video.mp4")
        XCTAssertEqual(chatMediaSendVideoFileName(assetFileName: nil), "video.mp4")
    }

    func testLargeFileThreshold() {
        XCTAssertFalse(chatMediaSendFileIsLarge(size: 10 * 1024 * 1024))
        XCTAssertTrue(chatMediaSendFileIsLarge(size: 10 * 1024 * 1024 + 1))
    }
    // Stock: TGMediaAssetsController.m@4586e98de3 — TGMediaAssetGifType goes before the intent check ("cameraVideo",
    // Animation preset), the pasted AVAsset is "cameraVideo" in both intents; LegacyMediaPickers.swift: no "document"
    // key -> asFile false.
    func testFileModeKind() {
        XCTAssertEqual(chatMediaSendFileModeKind(isGifAsset: true, isLibraryVideo: false, isPastedVideo: false), .animation)
        XCTAssertEqual(chatMediaSendFileModeKind(isGifAsset: false, isLibraryVideo: false, isPastedVideo: true), .video)
        XCTAssertEqual(chatMediaSendFileModeKind(isGifAsset: false, isLibraryVideo: true, isPastedVideo: false), .libraryVideoFile)
        XCTAssertEqual(chatMediaSendFileModeKind(isGifAsset: false, isLibraryVideo: false, isPastedVideo: false), .file)
    }

    func testFileModeAttributes() {
        let gif = chatMediaSendFileModeAttributes(.animation, hasTimer: false)
        XCTAssertFalse(gif.isFile)
        XCTAssertTrue(gif.timer && gif.spoiler && gif.price)
        XCTAssertFalse(gif.grouping)
        let pasted = chatMediaSendFileModeAttributes(.video, hasTimer: false)
        XCTAssertFalse(pasted.isFile)
        XCTAssertTrue(pasted.grouping)
        XCTAssertFalse(chatMediaSendFileModeAttributes(.video, hasTimer: true).grouping)
        let file = chatMediaSendFileModeAttributes(.file, hasTimer: true)
        XCTAssertEqual(file, ChatMediaSendFileModeAttributes(isFile: true, timer: false, spoiler: false, price: false, grouping: true))
        let video = chatMediaSendFileModeAttributes(.libraryVideoFile, hasTimer: false)
        XCTAssertEqual(video, ChatMediaSendFileModeAttributes(isFile: true, timer: false, spoiler: true, price: true, grouping: true))
    }
}
