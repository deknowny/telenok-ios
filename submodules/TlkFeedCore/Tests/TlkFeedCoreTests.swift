import XCTest
import CoreGraphics
import TlkModel
import TlkFeedCore

private let chat = TlkPeerID(rawValue: 42)

private func message(text: String = "", media: [TlkMediaItem] = [], replyTo: TlkMessageID? = nil, albumKey: Int64? = nil) -> TlkMessage {
    return TlkMessage(
        id: TlkMessageID(chat: chat, space: 0, serial: 7),
        date: 1_796_000_000,
        author: chat,
        delivery: .incoming,
        text: text,
        media: media,
        replyTo: replyTo,
        albumKey: albumKey
    )
}

private func photo(_ width: Int32, _ height: Int32) -> TlkMediaItem {
    return TlkMediaItem(id: TlkMediaID(space: 0, serial: 1), kind: .photo, pixelSize: TlkPixelSize(width: width, height: height))
}

/// The chat's phone constants (`ChatMessageItemLayoutConstants.compact`).
private let phone = TlkPhotoConstants(
    maxDimensions: CGSize(width: 300.0, height: 380.0),
    minDimensions: CGSize(width: 170.0, height: 74.0),
    bubbleInset: 2.0,
    edgeInset: 3.0,
    contentInsetLeft: 6.0,
    contentInsetRight: 0.0,
    minimumHeight: 35.0,
    defaultSpacing: 2.5,
    mergedSpacing: 0.0,
    timestampHeaderHeight: 34.0,
    timestampDateAndTopicHeaderHeight: 60.0,
    statusInsetRight: 6.0,
    statusInsetBottom: 6.0
)

/// A 390 pt phone: the bubble's widest content is floor(390 - 36 - 3 × 3 - 6) = 339.
private let phoneContentWidth: CGFloat = 339.0

final class TlkFeedRouteTests: XCTestCase {
    func testTextGoesToTheTextBubble() {
        XCTAssertEqual(TlkFeedRoute.cell(for: message(text: "hi")), .text)
    }

    func testEmptyMessageStaysLegacy() {
        XCTAssertEqual(TlkFeedRoute.cell(for: message()), .legacy)
    }

    func testOnePhotoWithoutCaption() {
        let item = photo(1280, 960)
        XCTAssertEqual(TlkFeedRoute.cell(for: message(media: [item])), .photo(item))
    }

    func testCaptionReplyAlbumAndOtherMediaStayLegacy() {
        XCTAssertEqual(TlkFeedRoute.cell(for: message(text: "look", media: [photo(10, 10)])), .legacy)
        XCTAssertEqual(TlkFeedRoute.cell(for: message(media: [photo(10, 10)], replyTo: TlkMessageID(chat: chat, space: 0, serial: 1))), .legacy)
        XCTAssertEqual(TlkFeedRoute.cell(for: message(media: [photo(10, 10)], albumKey: 5)), .legacy)
        XCTAssertEqual(TlkFeedRoute.cell(for: message(text: "album text", albumKey: 5)), .legacy)
        XCTAssertEqual(TlkFeedRoute.cell(for: message(media: [TlkMediaItem(id: nil, kind: .video, pixelSize: TlkPixelSize(width: 10, height: 10))])), .legacy)
        XCTAssertEqual(TlkFeedRoute.cell(for: message(media: [photo(10, 10), photo(10, 10)])), .legacy)
    }

    func testPhotoWithoutSizeStaysLegacy() {
        XCTAssertEqual(TlkFeedRoute.cell(for: message(media: [TlkMediaItem(id: nil, kind: .photo)])), .legacy)
        XCTAssertEqual(TlkFeedRoute.cell(for: message(media: [photo(0, 100)])), .legacy)
    }
}

final class TlkPhotoGeometryTests: XCTestCase {
    func testTallPhotoKeepsItsShape() {
        // 1080×1920 px: half is 540×960, fitted to 335 pt high → 188×335; narrower than 300, so the box is the photo.
        let size = TlkPhotoGeometry.photoSize(pixelSize: TlkPixelSize(width: 1080, height: 1920), maximumContentWidth: phoneContentWidth, constants: phone)
        XCTAssertEqual(size.nativeSize, CGSize(width: 188.0, height: 335.0))
        XCTAssertEqual(size.boundingSize, CGSize(width: 188.0, height: 335.0))
        XCTAssertEqual(size.drawingSize, CGSize(width: 188.0, height: 335.0))
    }

    func testWidePhotoTakesTheLargestWidth() {
        let size = TlkPhotoGeometry.photoSize(pixelSize: TlkPixelSize(width: 1280, height: 960), maximumContentWidth: phoneContentWidth, constants: phone)
        XCTAssertEqual(size.boundingSize.width, 300.0, accuracy: 1.0)
        XCTAssertEqual(size.boundingSize.height, 225.0, accuracy: 1.0)
        XCTAssertLessThanOrEqual(size.boundingSize.width, 300.0)
    }

    func testPanoramaIsNeverLowerThanTheSmallestBox() {
        let size = TlkPhotoGeometry.photoSize(pixelSize: TlkPixelSize(width: 4000, height: 500), maximumContentWidth: phoneContentWidth, constants: phone)
        XCTAssertEqual(size.boundingSize.height, 74.0)
        XCTAssertEqual(size.boundingSize.width, 300.0, accuracy: 1.0)
        // Drawn to fill the box's width, overflowing its height (cropped by the corners' mask).
        XCTAssertGreaterThanOrEqual(size.drawingSize.width, size.boundingSize.width - 4.0)
    }

    func testVeryTallPhotoIsCutAtTheLargestHeight() {
        // 300×3000 px: half is 150×1500 → 33×335 fitted by height; the box widens to 170 and the height stays ≤ 380.
        let size = TlkPhotoGeometry.photoSize(pixelSize: TlkPixelSize(width: 300, height: 3000), maximumContentWidth: phoneContentWidth, constants: phone)
        XCTAssertEqual(size.boundingSize.width, 170.0)
        XCTAssertLessThanOrEqual(size.boundingSize.height, 380.0)
        XCTAssertGreaterThanOrEqual(size.boundingSize.height, 74.0)
    }

    func testTinyPhotoIsNeverUnderTenPoints() {
        let size = TlkPhotoGeometry.photoSize(pixelSize: TlkPixelSize(width: 4, height: 4), maximumContentWidth: phoneContentWidth, constants: phone)
        XCTAssertGreaterThanOrEqual(size.boundingSize.width, 170.0)
        XCTAssertGreaterThanOrEqual(size.boundingSize.height, 74.0)
    }

    func testIncomingBubbleFrames() {
        let input = TlkPhotoBubbleInput(pixelSize: TlkPixelSize(width: 1080, height: 1920), width: 390.0, leftInset: 0.0, rightInset: 0.0, maximumContentWidth: phoneContentWidth, incoming: true, mergedTop: false, mergedBottom: true, hasDateHeader: false, hasTopicHeader: false, hidesBackground: false)
        let frames = TlkPhotoGeometry.layout(input, constants: phone)
        // The bubble: the photo, 2 pt around it, 6 pt on the tail side; 3 pt from the edge.
        XCTAssertEqual(frames.backgroundFrame, CGRect(x: 3.0, y: 2.5, width: 188.0 + 4.0 + 6.0, height: 335.0 + 4.0))
        XCTAssertEqual(frames.imageFrame, CGRect(x: 3.0 + 6.0 + 2.0, y: 2.5 + 2.0, width: 188.0, height: 335.0))
        XCTAssertEqual(frames.itemSize, CGSize(width: 390.0, height: 335.0 + 4.0 + 2.5))
    }

    func testOutgoingBubbleWithDateHeader() {
        let input = TlkPhotoBubbleInput(pixelSize: TlkPixelSize(width: 1080, height: 1920), width: 390.0, leftInset: 0.0, rightInset: 0.0, maximumContentWidth: phoneContentWidth, incoming: false, mergedTop: true, mergedBottom: false, hasDateHeader: true, hasTopicHeader: false, hidesBackground: false)
        let frames = TlkPhotoGeometry.layout(input, constants: phone)
        let bubbleWidth: CGFloat = 188.0 + 4.0 + 6.0
        XCTAssertEqual(frames.backgroundFrame.minX, 390.0 - bubbleWidth - 3.0)
        XCTAssertEqual(frames.backgroundFrame.minY, 34.0)
        // Outgoing bubbles have their tail room on the right: the photo starts 2 pt in from the left.
        XCTAssertEqual(frames.imageFrame.minX, frames.backgroundFrame.minX + 2.0)
        XCTAssertEqual(frames.itemSize.height, 34.0 + 335.0 + 4.0 + 2.5)
    }

    func testStatusPillSitsInTheLowerRightCorner() {
        let frame = TlkPhotoGeometry.statusFrame(statusSize: CGSize(width: 50.0, height: 20.0), imageWidth: 188.0, imageHeight: 335.0, constants: phone)
        XCTAssertEqual(frame, CGRect(x: 188.0 - 6.0 - 50.0, y: 335.0 - 6.0 - 20.0, width: 50.0, height: 20.0))
    }

    func testLayoutIsTheSameOnAnyThread() async {
        let input = TlkPhotoBubbleInput(pixelSize: TlkPixelSize(width: 1280, height: 960), width: 390.0, leftInset: 0.0, rightInset: 0.0, maximumContentWidth: phoneContentWidth, incoming: true, mergedTop: false, mergedBottom: false, hasDateHeader: false, hasTopicHeader: false, hidesBackground: false)
        let reference = TlkPhotoGeometry.layout(input, constants: phone)
        let detached = await Task.detached {
            return TlkPhotoGeometry.layout(input, constants: phone)
        }.value
        XCTAssertEqual(reference, detached)
    }
}
