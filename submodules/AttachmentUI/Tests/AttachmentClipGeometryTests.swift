import XCTest

final class AttachmentClipGeometryTests: XCTestCase {
    // iPhone 17 Pro portrait, half-open sheet: the clip as Pogofoku lays it out, 10 pt narrower when drawn in.
    private let clipFrame = CGRect(x: 0.0, y: 64.0 + 2.0 + 1.0 / 3.0, width: 402.0, height: 657.0)
    private var halfOpenScale: CGFloat {
        let delta = 1.0 - (self.clipFrame.width - 10.0) / self.clipFrame.width
        return 1.0 - delta
    }

    // Every tab but the system picker keeps the stock scaled card.
    func testOrdinaryTabKeepsStockScale() {
        let geometry = attachmentClipGeometry(clipFrame: self.clipFrame, clipScale: self.halfOpenScale, keepsIdentityTransform: false, screenScale: 3.0)
        XCTAssertEqual(geometry, AttachmentClipGeometry(frame: self.clipFrame, scale: self.halfOpenScale, contentWidthInset: 0.0))
    }

    // The system picker's ancestors carry no scale, and the card covers the same rectangle the scale drew.
    func testRemoteContentGetsTheSameCardByFrame() {
        let geometry = attachmentClipGeometry(clipFrame: self.clipFrame, clipScale: self.halfOpenScale, keepsIdentityTransform: true, screenScale: 3.0)
        XCTAssertEqual(geometry.scale, 1.0)

        let scaledWidth = self.clipFrame.width * self.halfOpenScale
        let scaledHeight = self.clipFrame.height * self.halfOpenScale
        let scaled = CGRect(x: self.clipFrame.midX - scaledWidth / 2.0, y: self.clipFrame.midY - scaledHeight / 2.0, width: scaledWidth, height: scaledHeight)
        let pixel: CGFloat = 1.0 / 3.0
        XCTAssertEqual(geometry.frame.minX, scaled.minX, accuracy: pixel)
        XCTAssertEqual(geometry.frame.maxX, scaled.maxX, accuracy: pixel)
        XCTAssertEqual(geometry.frame.minY, scaled.minY, accuracy: pixel)
        XCTAssertEqual(geometry.frame.height, scaled.height, accuracy: pixel)
        XCTAssertEqual(geometry.frame.width, 392.0, accuracy: pixel)

        // Whole pixels, so the remote view never sits between pixels.
        for value in [geometry.frame.minX, geometry.frame.minY, geometry.frame.width, geometry.frame.height] {
            XCTAssertEqual((value * 3.0).rounded(), value * 3.0, accuracy: 0.0001)
        }

        // The content is laid out as wide as the clip: nothing of the remote view is clipped at the sides.
        XCTAssertEqual(self.clipFrame.width - geometry.contentWidthInset, geometry.frame.width, accuracy: 0.0001)
    }

    // Fully open the scale is 1 anyway: same frame, nothing moves.
    func testExpandedSheetIsUnchanged() {
        let geometry = attachmentClipGeometry(clipFrame: self.clipFrame, clipScale: 1.0, keepsIdentityTransform: true, screenScale: 3.0)
        XCTAssertEqual(geometry, AttachmentClipGeometry(frame: self.clipFrame, scale: 1.0, contentWidthInset: 0.0))
    }

    // Halfway through a drag the card is narrowed in proportion, still without a scale.
    func testPartialProgressNarrowsInProportion() {
        let progress: CGFloat = 0.5
        let delta = 1.0 - (self.clipFrame.width - 10.0) / self.clipFrame.width
        let scale = 1.0 - delta + delta * (1.0 - progress)
        let geometry = attachmentClipGeometry(clipFrame: self.clipFrame, clipScale: scale, keepsIdentityTransform: true, screenScale: 3.0)
        XCTAssertEqual(geometry.scale, 1.0)
        XCTAssertEqual(geometry.frame.width, 397.0, accuracy: 2.0 / 3.0)
    }
}
