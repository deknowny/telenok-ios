import XCTest
import TlkModel
import TlkFixtures

private let me = TlkPeer(id: TlkPeerID(rawValue: 1), kind: .user, title: "Я")
private let anna = TlkPeer(id: TlkPeerID(rawValue: 2), kind: .user, title: "Анна", username: "anna")
private let news = TlkPeer(id: TlkPeerID(rawValue: 3), kind: .channel, title: "Новости", isVerified: true)

private func incoming(_ chat: TlkPeerID, _ serial: Int32, date: Int32, text: String = "msg") -> TlkMessage {
    return TlkMessage(id: TlkMessageID(chat: chat, space: 0, serial: serial), date: date, author: chat, delivery: .incoming, text: text)
}

/// The fixture store goes through the contract only (`TlkSession`), as a screen would.
final class TlkFixtureStoreTests: XCTestCase {
    private func filledStore() async -> TlkFixtureStore {
        let store = TlkFixtureStore(me: me, clock: 1000)
        await store.put(peer: anna)
        await store.put(peer: news)
        await store.openChat(anna.id, unreadCount: 2)
        await store.openChat(news.id, pinnedRank: 0, isMuted: true)
        var history: [TlkMessage] = []
        for serial in Int32(1) ... 10 {
            history.append(incoming(anna.id, serial, date: 100 + serial))
        }
        history.append(incoming(news.id, 1, date: 50))
        await store.put(messages: history)
        return store
    }

    func testChatListIsOrderedAndFollowsNewMessages() async {
        let session = await self.filledStore().session
        var rows = session.chats.observe(folder: .main, limit: 10).makeAsyncIterator()
        let first = await rows.next()
        XCTAssertEqual(first?.chats.map(\.id), [news.id, anna.id])
        XCTAssertEqual(first?.chats.last?.lastMessage?.id.serial, 10)
        XCTAssertEqual(first?.unmutedUnreadCount, 2)
        XCTAssertEqual(first?.hasMore, false)

        let store = session.chats as? TlkFixtureStore
        await store?.openChat(TlkPeerID(rawValue: 4))
        let second = await rows.next()
        XCTAssertEqual(second?.chats.count, 3)

        let limited = await TlkStreams.first(session.chats.observe(folder: .main, limit: 1))
        XCTAssertEqual(limited?.chats.map(\.id), [news.id])
        XCTAssertEqual(limited?.hasMore, true)
        let archive = await TlkStreams.first(session.chats.observe(folder: .archive, limit: 10))
        XCTAssertEqual(archive?.chats, [])
    }

    func testHistoryPagesAndLiveSend() async throws {
        let session = await self.filledStore().session
        let request = TlkHistoryRequest(chat: anna.id, anchor: .latest, limit: 4)
        var pages = session.history.observe(request).makeAsyncIterator()
        let latestValue = await pages.next()
        let latest = try XCTUnwrap(latestValue)
        XCTAssertEqual(latest.messages.map(\.id.serial), [7, 8, 9, 10])
        XCTAssertTrue(latest.hasOlder)
        XCTAssertFalse(latest.hasNewer)

        let olderRequest = try XCTUnwrap(request.older(than: latest))
        let olderValue = await TlkStreams.first(session.history.observe(olderRequest))
        let older = try XCTUnwrap(olderValue)
        XCTAssertEqual(older.messages.map(\.id.serial), [5, 6, 7, 8])
        XCTAssertTrue(older.hasNewer)

        let sent = try await session.sending.sendText("  здравствуй  ", to: anna.id, replyTo: latest.messages.last?.id)
        XCTAssertEqual(sent.space, TlkFixtureStore.localSpace)
        let afterSendValue = await pages.next()
        let afterSend = try XCTUnwrap(afterSendValue)
        let mine = try XCTUnwrap(afterSend.messages.last)
        XCTAssertEqual(mine.id, sent)
        XCTAssertEqual(mine.text, "здравствуй")
        XCTAssertEqual(mine.delivery, .sending)
        XCTAssertEqual(mine.author, me.id)
        XCTAssertEqual(mine.replyTo, latest.messages.last?.id)
        XCTAssertEqual(afterSend.messages.count, 4)

        let listValue = await TlkStreams.first(session.chats.observe(folder: .main, limit: 10))
        let list = try XCTUnwrap(listValue)
        XCTAssertEqual(list.chats.first(where: { $0.id == anna.id })?.lastMessage?.preview, .text("здравствуй"))
    }

    func testSendRejectsEmptyTextAndUnknownChat() async {
        let session = await self.filledStore().session
        do {
            _ = try await session.sending.sendText(" \n ", to: anna.id, replyTo: nil)
            XCTFail("empty text must be refused")
        } catch {
            XCTAssertEqual(error as? TlkContractError, .emptyMessage)
        }
        do {
            _ = try await session.sending.sendText("hi", to: TlkPeerID(rawValue: 999), replyTo: nil)
            XCTFail("unknown chat must be refused")
        } catch {
            XCTAssertEqual(error as? TlkContractError, .notFound)
        }
    }

    func testPeersAndAccount() async throws {
        let session = await self.filledStore().session
        let account = try await session.account.current()
        XCTAssertEqual(account.id, me.id)
        XCTAssertEqual(account.profile?.title, "Я")
        let channel = try await session.peers.peer(news.id)
        XCTAssertEqual(channel.kind, .channel)
        XCTAssertTrue(channel.isVerified)
        do {
            _ = try await session.peers.peer(TlkPeerID(rawValue: 404))
            XCTFail("unknown peer must throw")
        } catch {
            XCTAssertEqual(error as? TlkContractError, .notFound)
        }
        let missing = await TlkStreams.first(session.peers.observe(TlkPeerID(rawValue: 404)))
        XCTAssertNil(missing)

        var annaUpdates = session.peers.observe(anna.id).makeAsyncIterator()
        let before = await annaUpdates.next()
        XCTAssertEqual(before?.username, "anna")
        let store = session.peers as? TlkFixtureStore
        await store?.put(peer: TlkPeer(id: anna.id, kind: .user, title: "Анна К.", username: "anna_k"))
        let after = await annaUpdates.next()
        XCTAssertEqual(after?.username, "anna_k")

        var accountUpdates = session.account.observe().makeAsyncIterator()
        _ = await accountUpdates.next()
        await store?.put(peer: TlkPeer(id: me.id, kind: .user, title: "Я сам"))
        let renamed = await accountUpdates.next()
        XCTAssertEqual(renamed?.profile?.title, "Я сам")
    }

    func testDeleteAndEditReachHistory() async throws {
        let store = await self.filledStore()
        let session = store.session
        var pages = session.history.observe(TlkHistoryRequest(chat: anna.id, anchor: .oldest, limit: 3)).makeAsyncIterator()
        let firstValue = await pages.next()
        let first = try XCTUnwrap(firstValue)
        XCTAssertEqual(first.messages.map(\.id.serial), [1, 2, 3])
        XCTAssertFalse(first.hasOlder)
        await store.delete([first.messages[0].id])
        let secondValue = await pages.next()
        let second = try XCTUnwrap(secondValue)
        XCTAssertEqual(second.messages.map(\.id.serial), [2, 3, 4])
        await store.put(messages: [incoming(anna.id, 2, date: 102, text: "edited")])
        let thirdValue = await pages.next()
        let third = try XCTUnwrap(thirdValue)
        XCTAssertEqual(third.messages.first?.text, "edited")
    }
}
