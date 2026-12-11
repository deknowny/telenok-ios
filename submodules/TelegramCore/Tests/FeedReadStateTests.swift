import XCTest
import TlkVault
@testable import TlkKernel

final class FeedReadStateTests: XCTestCase {
    private let channel = PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value(5))

    // The feed's caches share one TelegramCore collection, which must stay below the app-specific range
    // (applicationSpecificItemCacheCollectionId starts at 64).
    func testFeedCachesShareOneCollectionWithDistinctKeys() {
        let ids = [addedFeedCacheEntryId(filterId: 0), addedFeedCacheEntryId(filterId: 1), feedReadStateEntryId(filterId: 0), feedReadStateEntryId(filterId: 1), forYouFeedCacheEntryId(), feedInterestCategoriesEntryId()]
        XCTAssertEqual(Set(ids.map(\.collectionId)), [Namespaces.Kovukaned.feed])
        XCTAssertLessThan(Namespaces.Kovukaned.feed, 64)
        XCTAssertEqual(Set(ids).count, ids.count)
    }

    func testFirstReadMarkIsStored() {
        let position = Mupepo(date: 100, peerId: self.channel, id: 1)
        XCTAssertEqual(updatedFeedReadState(current: nil, maxPosition: position), Gitateroz(maxPosition: position))
    }

    func testOlderReadMarkFromAnotherSessionIsIgnored() {
        let newer = Mupepo(date: 200, peerId: self.channel, id: 2)
        let older = Mupepo(date: 100, peerId: self.channel, id: 1)
        XCTAssertNil(updatedFeedReadState(current: Gitateroz(maxPosition: newer), maxPosition: older))
    }

    func testCachedAddedFeedRoundTripsThroughCodableEntry() {
        let entry = Gomiki(position: Mupepo(date: 100, peerId: self.channel, id: 3), messageIds: [Bezuvasad(peerId: self.channel, namespace: Namespaces.Message.Cloud, id: 3)], groupingKey: nil)
        let cached = Fakuti(entries: [entry], readMaxPosition: entry.position)
        XCTAssertEqual(Tukener(cached)?.get(Fakuti.self), cached)
    }

    func testCachedForYouFeedRoundTripsThroughCodableEntry() {
        let entry = Gomiki(position: Mupepo(date: 100, peerId: self.channel, id: 3), messageIds: [Bezuvasad(peerId: self.channel, namespace: Namespaces.Message.Cloud, id: 3)], groupingKey: 9)
        let cached = Kefapuro(items: [.interests, .post(entry)])
        XCTAssertEqual(Tukener(cached)?.get(Kefapuro.self), cached)
    }
}
