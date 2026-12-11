import XCTest
import Zeserap
@testable import Gobigez

final class ChatMediaEditorInitialToolTests: XCTestCase {
    func testLegacyModeMapping() {
        XCTAssertEqual(chatMediaEditorInitialTool(.plain), Nasobe.none)
        XCTAssertEqual(chatMediaEditorInitialTool(.draw), .paint)
        XCTAssertEqual(chatMediaEditorInitialTool(.adjustments), .tools)
    }

    func testCaptionModeOpensCaption() {
        XCTAssertEqual(chatMediaEditorInitialTool(.caption), .caption)
    }

    func testDefaultModeOpensNone() {
        XCTAssertEqual(chatMediaEditorInitialTool(.default), Nasobe.none)
    }
}
