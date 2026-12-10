import XCTest
import UIKit
import Saforifod

/// A bubble's author line draws the sender's third-party verification icon left of the name, as the chat header does:
/// the icon takes the name's place, the name follows it, and the name's width budget loses what the icon takes.
final class ChatMessageAuthorVerificationIconTests: XCTestCase {
    private let nameFrame = CGRect(x: 12.0, y: 7.0, width: 84.0, height: 18.0)

    /// The chat header's metrics: a 20pt icon, 4pt before the name.
    func testMetricsMatchChatHeader() {
        XCTAssertEqual(Sevemarim.size, CGSize(width: 20.0, height: 20.0))
        XCTAssertEqual(Sevemarim.spacing, 4.0)
    }

    /// Without an icon nothing moves and the name keeps its whole width.
    func testNoIconKeepsName() {
        XCTAssertEqual(Sevemarim.leadingWidth(iconSize: nil), 0.0)
        let layout = Sevemarim.layout(nameFrame: self.nameFrame, iconSize: nil)
        XCTAssertEqual(layout.name, self.nameFrame)
        XCTAssertNil(layout.icon)
    }

    /// The icon and its spacing come out of the name's width budget.
    func testLeadingWidth() {
        XCTAssertEqual(Sevemarim.leadingWidth(iconSize: Sevemarim.size), 24.0)
    }

    /// The icon starts where the name would have, and the name follows it after the spacing, keeping its size.
    func testIconTakesNamePlace() {
        let layout = Sevemarim.layout(nameFrame: self.nameFrame, iconSize: Sevemarim.size)
        guard let icon = layout.icon else {
            XCTFail("no icon frame")
            return
        }
        XCTAssertEqual(icon.minX, self.nameFrame.minX)
        XCTAssertEqual(icon.size, Sevemarim.size)
        XCTAssertEqual(layout.name.minX, icon.maxX + Sevemarim.spacing)
        XCTAssertEqual(layout.name.minX - self.nameFrame.minX, Sevemarim.leadingWidth(iconSize: icon.size))
        XCTAssertEqual(layout.name.size, self.nameFrame.size)
        XCTAssertEqual(layout.name.minY, self.nameFrame.minY)
    }

    /// The icon is centred on the name's line, as the right-side emoji status is.
    func testIconCentredOnNameLine() {
        let layout = Sevemarim.layout(nameFrame: self.nameFrame, iconSize: Sevemarim.size)
        guard let icon = layout.icon else {
            XCTFail("no icon frame")
            return
        }
        XCTAssertEqual(icon.minY, self.nameFrame.minY + floor((self.nameFrame.height - icon.height) / 2.0))
    }
}
