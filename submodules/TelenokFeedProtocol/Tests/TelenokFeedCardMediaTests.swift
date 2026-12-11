import XCTest
@testable import TelenokFeedProtocol

/// Owner 30.11 (hub 14830, build 100032): @garvislab's post 219, an animation, was drawn in its card as in the chat —
/// a narrow bubble, «GIF» and the time over it. It is the card's picture, as a photo: full width, nothing over it.
final class TelenokFeedCardMediaTests: XCTestCase {
    func testAnimationIsTheCardsPictureLikeAPhoto() {
        let photo = TelenokFeedCardMediaDrawing.of(.photo)
        let animation = TelenokFeedCardMediaDrawing.of(.animation)
        XCTAssertTrue(animation.isCardPicture, "not the chat's bubble")
        XCTAssertTrue(animation.laidOutAsPhoto, "the card's width, as a photo")
        XCTAssertEqual(animation.isCardPicture, photo.isCardPicture)
        XCTAssertEqual(animation.laidOutAsPhoto, photo.laidOutAsPhoto)
    }

    func testAnimationIsAlwaysWideEvenUnderALongText() {
        // Post 219 has a long text: a photo there would be a thumbnail beside it; the animation spans the card.
        XCTAssertTrue(TelenokFeedCardMediaDrawing.of(.animation).alwaysWide)
        XCTAssertFalse(TelenokFeedCardMediaDrawing.of(.photo).alwaysWide, "a photo keeps its adaptive layout")
        XCTAssertFalse(TelenokFeedCardMediaDrawing.of(.video).alwaysWide, "a video keeps its adaptive layout")
    }

    func testAnimationHasNoOverlays() {
        let animation = TelenokFeedCardMediaDrawing.of(.animation)
        XCTAssertFalse(animation.showsChatOverlays, "no «GIF», no time over it")
        XCTAssertFalse(animation.showsPlayButton)
        XCTAssertTrue(animation.playsInline, "it moves where it stands")
    }

    func testPhotoAndVideoAreFullWidthWithoutChatOverlays() {
        for type in [TelenokFeedCardMediaType.photo, .video, .animation] {
            let drawing = TelenokFeedCardMediaDrawing.of(type)
            XCTAssertTrue(drawing.isCardPicture, "\(type)")
            XCTAssertFalse(drawing.showsChatOverlays, "\(type)")
        }
    }

    func testVideoKeepsItsPlayButtonAndLayout() {
        let video = TelenokFeedCardMediaDrawing.of(.video)
        XCTAssertTrue(video.showsPlayButton)
        XCTAssertFalse(video.playsInline)
        XCTAssertFalse(video.laidOutAsPhoto, "a video keeps the video layout")
    }

    func testPhotoHasNothingOverIt() {
        let photo = TelenokFeedCardMediaDrawing.of(.photo)
        XCTAssertFalse(photo.showsPlayButton)
        XCTAssertFalse(photo.playsInline)
        XCTAssertFalse(photo.showsChatOverlays)
    }

    func testOtherMediaStaysInTheChatsBubble() {
        let other = TelenokFeedCardMediaDrawing.of(.other)
        XCTAssertFalse(other.isCardPicture)
        XCTAssertTrue(other.showsChatOverlays)
    }

    func testFileTypes() {
        XCTAssertEqual(TelenokFeedCardMediaType.file(isVideo: true, isAnimated: true, isRoundVideo: false, isSticker: false), .animation, "a GIF is a video marked animated")
        XCTAssertEqual(TelenokFeedCardMediaType.file(isVideo: false, isAnimated: true, isRoundVideo: false, isSticker: false), .other, "not a video to loop")
        XCTAssertEqual(TelenokFeedCardMediaType.file(isVideo: true, isAnimated: false, isRoundVideo: false, isSticker: false), .video)
        XCTAssertEqual(TelenokFeedCardMediaType.file(isVideo: true, isAnimated: false, isRoundVideo: true, isSticker: false), .other, "a round video")
        XCTAssertEqual(TelenokFeedCardMediaType.file(isVideo: true, isAnimated: true, isRoundVideo: false, isSticker: true), .other, "a video sticker")
        XCTAssertEqual(TelenokFeedCardMediaType.file(isVideo: false, isAnimated: false, isRoundVideo: false, isSticker: false), .other, "a document")
    }
}
