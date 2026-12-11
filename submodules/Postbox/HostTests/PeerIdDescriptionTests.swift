import Foundation
import XCTest

// The app is built with -disable-reflection-names (Make.py, OD-340), and so is this test (BUILD copts): an id type
// whose text came from reflection printed "Id()" for every peer, so "\(peerId)" was the same for every chat of one
// namespace (the "Share with" grid, 9e16ca22ed). The text must differ per peer and stay what it was before the flag
// and in stock Telegram: "<namespace>:Id(rawValue: <id>)".
final class PeerIdDescriptionTests: XCTestCase {
    private func peerId(_ namespace: Int32, _ id: Int64) -> PeerId {
        return PeerId(namespace: ._internalFromInt32Value(namespace), id: ._internalFromInt64Value(id))
    }

    func testTwoChatsOfOneNamespaceDiffer() {
        let first = self.peerId(0, 111)
        let second = self.peerId(0, 222)
        XCTAssertNotEqual("\(first)", "\(second)")
        XCTAssertNotEqual("grid-\(first)", "grid-\(second)")
        XCTAssertNotEqual("\(first.id)", "\(second.id)")
    }

    func testTheTextIsTheOneBeforeTheFlag() {
        XCTAssertEqual("\(self.peerId(0, 111))", "0:Id(rawValue: 111)")
        XCTAssertEqual("\(self.peerId(2, 1234567890123))", "2:Id(rawValue: 1234567890123)")
        XCTAssertEqual("\(self.peerId(3, -5))", "3:Id(rawValue: -5)")
        XCTAssertEqual("\(self.peerId(1, 7).id)", "Id(rawValue: 7)")
        XCTAssertEqual(String(describing: self.peerId(1, 7).id), "Id(rawValue: 7)")
        XCTAssertEqual(self.peerId(1, 7).description, "1:Id(rawValue: 7)")
    }

    func testCollectionsAndOptionalsPrintTheQualifiedForm() {
        let id = self.peerId(1, 7).id
        let qualified = "\(String(reflecting: PeerId.Id.self))(rawValue: 7)"
        XCTAssertTrue(qualified.hasSuffix("PeerId.Id(rawValue: 7)"))
        XCTAssertEqual("\([id])", "[\(qualified)]")
        XCTAssertEqual(String(describing: Optional(id)), "Optional(\(qualified))")
        XCTAssertEqual("\([self.peerId(1, 7)])", "[1:Id(rawValue: 7)]")
    }

    func testTheTextSurvivesTheInt64RoundTrip() {
        let peerId = self.peerId(2, 1234567890123)
        XCTAssertEqual("\(PeerId(peerId.toInt64()))", "2:Id(rawValue: 1234567890123)")
    }
}
