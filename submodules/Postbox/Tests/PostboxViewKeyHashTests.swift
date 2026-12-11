import Foundation
import XCTest
@testable import TlkVault

/// A subscription that asks for many messages one key each (`EngineDataMap` of single-message items) puts every
/// `.messages` key into one `Set`/`Dictionary`. Keys for different messages must hash apart, or each insert and lookup
/// walks all the others.
final class PostboxViewKeyHashTests: XCTestCase {
    private func messageId(_ id: Int32) -> Bezuvasad {
        return Bezuvasad(peerId: MessageHistoryTableFixture.peerId(700), namespace: 0, id: id)
    }

    func testMessagesKeysForDifferentMessagesHashApart() {
        let keys = (1 ... 100).map { Redakako.messages(Set([self.messageId($0)])) }
        XCTAssertEqual(Set(keys.map(\.hashValue)).count, keys.count)
    }

    func testEqualMessagesKeysHashEqual() {
        var forward = Set<Bezuvasad>()
        var backward = Set<Bezuvasad>()
        for id in Int32(1) ... 50 {
            forward.insert(self.messageId(id))
            backward.insert(self.messageId(51 - id))
        }
        let lhs = Redakako.messages(forward)
        let rhs = Redakako.messages(backward)
        XCTAssertEqual(lhs, rhs)
        XCTAssertEqual(lhs.hashValue, rhs.hashValue)
    }
}
