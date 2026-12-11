import Foundation
import XCTest
import UIKitRuntimeUtilsRuntime

// UINavigationItem (Proxy)'s logic that does not need UIKit
// (submodules/UIKitRuntimeUtils/Source/UIKitRuntimeUtils/UINavigationItem+Proxy.m@42591cffda).
final class TlkNavigationItemProxyTests: XCTestCase {
    // -setTargetItem: copies the title unless both are set and equal; two nil titles are copied too.
    func testTargetTitleIsCopiedUnlessBothSetAndEqual() {
        XCTAssertFalse(TlkTargetItemSync.titleNeedsCopy(target: "Chats", source: "Chats"))
        XCTAssertTrue(TlkTargetItemSync.titleNeedsCopy(target: "Chats", source: "Calls"))
        XCTAssertTrue(TlkTargetItemSync.titleNeedsCopy(target: nil, source: "Chats"))
        XCTAssertTrue(TlkTargetItemSync.titleNeedsCopy(target: "Chats", source: nil))
        XCTAssertTrue(TlkTargetItemSync.titleNeedsCopy(target: nil, source: nil))
        XCTAssertFalse(TlkTargetItemSync.titleNeedsCopy(target: "", source: ""))
    }

    // The source item is kept weakly: the box outlives it and reads nil.
    func testWeakBoxDoesNotKeepTheObject() {
        var object: NSObject? = NSObject()
        let box = TlkWeakBox(object)
        XCTAssertTrue(TlkWeakBox.value(of: box) === object)
        object = nil
        XCTAssertNil(box.value)
        XCTAssertNil(TlkWeakBox.value(of: box))
    }

    func testWeakBoxValueOfAnythingElseIsNil() {
        XCTAssertNil(TlkWeakBox.value(of: nil))
        XCTAssertNil(TlkWeakBox.value(of: NSObject()))
    }
}
