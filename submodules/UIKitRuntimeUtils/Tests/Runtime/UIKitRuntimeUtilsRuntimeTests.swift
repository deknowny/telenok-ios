import Foundation
import XCTest
import UIKitRuntimeUtilsRuntime

// Each case swizzles classes of its own: the exchange is process-wide.

class TlkSwizzleExchangeTarget: NSObject {
    @objc dynamic func current() -> NSString { return "current" }
    @objc dynamic func replacement() -> NSString { return "replacement" }
}

class TlkSwizzleInheritedBase: NSObject {
    @objc dynamic func current() -> NSString { return "base" }
}

class TlkSwizzleInheritedTarget: TlkSwizzleInheritedBase {
    @objc dynamic func replacement() -> NSString { return "replacement" }
}

class TlkSwizzleInheritedSibling: TlkSwizzleInheritedBase {
}

class TlkSwizzleMissingTarget: NSObject {
    @objc dynamic func current() -> NSString { return "current" }
}

private func call(_ object: NSObject, _ selector: Selector) -> String? {
    return object.perform(selector)?.takeUnretainedValue() as? String
}

final class UIKitRuntimeUtilsRuntimeTests: XCTestCase {
    func testExchangesMethodsTheClassDefines() {
        TlkRuntime.swizzleInstanceMethod(TlkSwizzleExchangeTarget.self, #selector(TlkSwizzleExchangeTarget.current), #selector(TlkSwizzleExchangeTarget.replacement))
        let object = TlkSwizzleExchangeTarget()
        XCTAssertEqual(call(object, #selector(TlkSwizzleExchangeTarget.current)), "replacement")
        XCTAssertEqual(call(object, #selector(TlkSwizzleExchangeTarget.replacement)), "current")
    }

    func testInheritedMethodIsAddedToTheTargetOnly() {
        TlkRuntime.swizzleInstanceMethod(TlkSwizzleInheritedTarget.self, #selector(TlkSwizzleInheritedBase.current), #selector(TlkSwizzleInheritedTarget.replacement))
        let object = TlkSwizzleInheritedTarget()
        XCTAssertEqual(call(object, #selector(TlkSwizzleInheritedBase.current)), "replacement")
        XCTAssertEqual(call(object, #selector(TlkSwizzleInheritedTarget.replacement)), "base")
        XCTAssertEqual(call(TlkSwizzleInheritedBase(), #selector(TlkSwizzleInheritedBase.current)), "base")
        XCTAssertEqual(call(TlkSwizzleInheritedSibling(), #selector(TlkSwizzleInheritedBase.current)), "base")
    }

    func testMissingSelectorChangesNothing() {
        TlkRuntime.swizzleInstanceMethod(TlkSwizzleMissingTarget.self, #selector(TlkSwizzleMissingTarget.current), NSSelectorFromString("tlkNoSuchMethod"))
        XCTAssertEqual(call(TlkSwizzleMissingTarget(), #selector(TlkSwizzleMissingTarget.current)), "current")
        XCTAssertFalse(TlkSwizzleMissingTarget().responds(to: NSSelectorFromString("tlkNoSuchMethod")))
    }
}
