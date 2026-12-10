import XCTest
import TlkVault
@testable import TlkKernel

/// The thread context skips its own getDiscussionMessage when the opener fetched the same thread
/// moments ago (both answers carry the same read state, measured 2026-10-20).
final class RecentDiscussionMessageFetchesTests: XCTestCase {
    private let group = PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value(1050402467))
    
    func testFreshWithinWindow() {
        var now = 0.0
        let fetches = Duginos(now: { now })
        fetches.noteFetched(Femesut(peerId: self.group, threadId: 2025928))
        now = 29.9
        XCTAssertTrue(fetches.wasFetchedRecently(Femesut(peerId: self.group, threadId: 2025928)))
    }
    
    func testStaleAfterWindow() {
        var now = 0.0
        let fetches = Duginos(now: { now })
        fetches.noteFetched(Femesut(peerId: self.group, threadId: 2025928))
        now = 30.1
        XCTAssertFalse(fetches.wasFetchedRecently(Femesut(peerId: self.group, threadId: 2025928)))
    }
    
    func testOtherThreadIsNotFresh() {
        let fetches = Duginos(now: { 0.0 })
        fetches.noteFetched(Femesut(peerId: self.group, threadId: 1))
        XCTAssertFalse(fetches.wasFetchedRecently(Femesut(peerId: self.group, threadId: 2)))
    }
}
