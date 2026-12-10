import Foundation
import XCTest
@testable import Nubebobe

/// Telenok: a push downloads about 800 px, not the largest size (NotificationPreviewSize).
final class NotificationPreviewSizeTests: XCTestCase {
    private func sizes(_ sides: [(Int32, Int32)]) -> [NotificationPreviewSize.Dimensions] {
        return sides.map { NotificationPreviewSize.Dimensions(width: $0.0, height: $0.1) }
    }

    func testTheSmallestAtLeast800() {
        // Telegram's photo sizes s/m/x/y/w: 90, 320, 800, 1280, 2560.
        XCTAssertEqual(NotificationPreviewSize.pick(self.sizes([(90, 60), (320, 213), (800, 533), (1280, 853), (2560, 1706)])), 2)
        XCTAssertEqual(NotificationPreviewSize.pick(self.sizes([(2560, 1706), (1280, 853), (90, 60)])), 1)
        XCTAssertEqual(NotificationPreviewSize.pick(self.sizes([(533, 800), (320, 480)])), 0, "the longer side counts")
    }

    func testTheLargestWhenAllAreSmaller() {
        XCTAssertEqual(NotificationPreviewSize.pick(self.sizes([(90, 60), (320, 213)])), 1)
        XCTAssertEqual(NotificationPreviewSize.pick(self.sizes([(320, 213), (90, 60), (0, 0)])), 0)
    }

    func testNoneAndTies() {
        XCTAssertNil(NotificationPreviewSize.pick([]))
        XCTAssertEqual(NotificationPreviewSize.pick(self.sizes([(1280, 720), (720, 1280)])), 0)
    }
}
