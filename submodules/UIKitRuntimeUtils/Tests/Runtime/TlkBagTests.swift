import Foundation
import XCTest
import UIKitRuntimeUtilsRuntime

final class TlkBagTests: XCTestCase {
    func testKeysGrowAndEnumerateInOrderOfAddition() {
        let bag = TlkBag<String>()
        XCTAssertEqual(bag.add("a"), 0)
        XCTAssertEqual(bag.add("b"), 1)
        XCTAssertEqual(bag.add("c"), 2)
        var seen: [String] = []
        bag.enumerate { seen.append($0) }
        XCTAssertEqual(seen, ["a", "b", "c"])
    }

    func testStaleKeyNeverRemovesANewerItem() {
        let bag = TlkBag<String>()
        let first = bag.add("a")
        bag.remove(first)
        XCTAssertTrue(bag.isEmpty)
        XCTAssertEqual(bag.add("b"), 1)
        bag.remove(first)
        var seen: [String] = []
        bag.enumerate { seen.append($0) }
        XCTAssertEqual(seen, ["b"])
    }

    func testRemovalDuringEnumerationKeepsTheCurrentPass() {
        let bag = TlkBag<String>()
        _ = bag.add("a")
        let second = bag.add("b")
        var seen: [String] = []
        bag.enumerate { item in
            seen.append(item)
            bag.remove(second)
        }
        XCTAssertEqual(seen, ["a", "b"])
        seen.removeAll()
        bag.enumerate { seen.append($0) }
        XCTAssertEqual(seen, ["a"])
    }
}
