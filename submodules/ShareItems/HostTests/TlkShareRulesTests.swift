import Foundation
import XCTest

// «Поделиться» hung after «Отправить» (owner hub 16232, t-telenok-ios-behavior-audit).
final class TlkShareRulesTests: XCTestCase {
    func testImageDataIsSentAsAPhoto() {
        XCTAssertEqual(tlkShareImageRoute(isImage: false, isData: true, dataDecodesAsImage: true), .photo)
    }

    func testUndecodableImageDataIsSentAsAFile() {
        XCTAssertEqual(tlkShareImageRoute(isImage: false, isData: true, dataDecodesAsImage: false), .file)
    }

    func testAUIImageStaysAPhoto() {
        XCTAssertEqual(tlkShareImageRoute(isImage: true, isData: false, dataDecodesAsImage: false), .photo)
    }

    func testNothingUnderImageLeavesTheOtherBranches() {
        XCTAssertEqual(tlkShareImageRoute(isImage: false, isData: false, dataDecodesAsImage: false), .none)
    }

    func testTheTimeoutIsTwentySeconds() {
        XCTAssertEqual(tlkSharePreparationTimeout, 20.0)
    }

    func testAShortPreparationKeepsTheTimeout() {
        XCTAssertFalse(tlkSharePreparationStopsTimeout(.preparing(long: false)))
    }

    func testAnyResultStopsTheTimeout() {
        XCTAssertTrue(tlkSharePreparationStopsTimeout(.preparing(long: true)))
        XCTAssertTrue(tlkSharePreparationStopsTimeout(.progress))
        XCTAssertTrue(tlkSharePreparationStopsTimeout(.userInteractionRequired))
        XCTAssertTrue(tlkSharePreparationStopsTimeout(.done))
    }

    func testTheMirrorCopiesTheNewestLogsAndDropsStaleCopies() {
        let now = Date(timeIntervalSince1970: 1_000_000)
        let source: [(name: String, created: Date)] = [
            (name: "log-a.txt", created: now.addingTimeInterval(-30)),
            (name: "log-b.txt", created: now.addingTimeInterval(-20)),
            (name: "log-c.txt", created: now.addingTimeInterval(-10)),
            (name: "notes.txt", created: now)
        ]
        let plan = tlkShareLogMirrorPlan(source: source, mirrored: ["log-a.txt", "log-b.txt", "other.bin"], keep: 2)
        XCTAssertEqual(plan.copy, ["log-c.txt", "log-b.txt"])
        XCTAssertEqual(plan.drop, ["log-a.txt"])
    }
}
