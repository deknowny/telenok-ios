import Foundation
import XCTest

// The Share extension cannot run the WEB proxy's web view carrier: handing it to mthell left a send there
// reconnecting forever (owner hub 16232, t-telenok-ios-behavior-audit).
final class TlkExtensionProxyRuleTests: XCTestCase {
    func testAnExtensionTreatsAWebProxyAsNone() {
        XCTAssertFalse(tlkProcessUsesUserProxy(isWebProxy: true, isAppExtension: true))
    }

    func testAnExtensionKeepsMTProxyAndSocks() {
        XCTAssertTrue(tlkProcessUsesUserProxy(isWebProxy: false, isAppExtension: true))
    }

    func testTheAppKeepsEveryProxy() {
        XCTAssertTrue(tlkProcessUsesUserProxy(isWebProxy: true, isAppExtension: false))
        XCTAssertTrue(tlkProcessUsesUserProxy(isWebProxy: false, isAppExtension: false))
    }
}
