import XCTest
import TlkModel

private func requireSendable<T: Sendable>(_ type: T.Type) {}

private let alice = TlkPeerID(rawValue: 10)
private let bob = TlkPeerID(rawValue: 20)

private func message(_ chat: TlkPeerID, _ serial: Int32, date: Int32, text: String = "hi", space: Int32 = 0, delivery: TlkDeliveryState = .incoming, media: [TlkMediaItem] = []) -> TlkMessage {
    return TlkMessage(id: TlkMessageID(chat: chat, space: space, serial: serial), date: date, author: chat, delivery: delivery, text: text, media: media)
}

private func chat(_ id: TlkPeerID, pinned: UInt16? = nil, date: Int32, unread: Int32 = 0, muted: Bool = false) -> TlkChat {
    return TlkChat(
        id: id,
        peer: TlkPeer(id: id, kind: .user, title: "P\(id.rawValue)"),
        lastMessage: nil,
        unreadCount: unread,
        isMuted: muted,
        position: TlkChatPosition(pinnedRank: pinned, date: date, tieBreaker: nil)
    )
}

final class TlkModelTests: XCTestCase {
    func testEveryModelIsSendable() {
        requireSendable(TlkPeerID.self)
        requireSendable(TlkMessageID.self)
        requireSendable(TlkMediaID.self)
        requireSendable(TlkHistoryPoint.self)
        requireSendable(TlkPeer.self)
        requireSendable(TlkAccount.self)
        requireSendable(TlkMessage.self)
        requireSendable(TlkMediaItem.self)
        requireSendable(TlkChat.self)
        requireSendable(TlkChatListPage.self)
        requireSendable(TlkHistoryRequest.self)
        requireSendable(TlkHistoryPage.self)
        requireSendable(TlkCallSignal.self)
        requireSendable(TlkEvent.self)
        requireSendable(TlkSession.self)
        requireSendable(TlkContractError.self)
    }

    func testIdentifiersOrderAndDescribe() {
        let a = TlkMessageID(chat: alice, space: 0, serial: 5)
        let b = TlkMessageID(chat: alice, space: 0, serial: 6)
        let c = TlkMessageID(chat: alice, space: 1, serial: 1)
        XCTAssertLessThan(a, b)
        XCTAssertLessThan(b, c)
        XCTAssertLessThan(TlkMessageID(chat: alice, space: 9, serial: 9), TlkMessageID(chat: bob, space: 0, serial: 0))
        XCTAssertEqual(a.description, "msg:10/0/5")
        XCTAssertEqual(alice.description, "peer:10")
        XCTAssertEqual(TlkMediaID(space: 2, serial: 7).description, "media:2/7")
    }

    func testHistoryPointOrdersByDateThenId() {
        let early = TlkHistoryPoint(message: TlkMessageID(chat: alice, space: 0, serial: 9), date: 100)
        let late = TlkHistoryPoint(message: TlkMessageID(chat: alice, space: 0, serial: 1), date: 200)
        let lateTwin = TlkHistoryPoint(message: TlkMessageID(chat: alice, space: 0, serial: 2), date: 200)
        XCTAssertLessThan(early, late)
        XCTAssertLessThan(late, lateTwin)
    }

    func testModelsSurviveJSON() throws {
        let photo = TlkMediaItem(id: TlkMediaID(space: 0, serial: 77), kind: .photo, mimeType: "image/jpeg", byteSize: 1024, pixelSize: TlkPixelSize(width: 1280, height: 720))
        let m = TlkMessage(
            id: TlkMessageID(chat: alice, space: 0, serial: 3),
            date: 1_700_000_000,
            author: bob,
            delivery: .sent,
            text: "привет",
            media: [photo],
            replyTo: TlkMessageID(chat: alice, space: 0, serial: 2),
            albumKey: 42
        )
        let page = TlkHistoryPage(chat: alice, messages: [m], hasOlder: true, hasNewer: false, isLoading: false, readIncomingUpTo: m.id, readOutgoingUpTo: nil)
        let list = TlkChatListPage(folder: .archive, chats: [chat(bob, pinned: 0, date: 5)], hasMore: true, isLoading: true)
        let signal = TlkCallSignal(call: TlkCallID(serial: 1, accessHash: -2), peer: bob, isIncoming: true, isVideo: false, phase: .ended(.missed))
        let request = TlkHistoryRequest(chat: alice, anchor: .around(m.point), limit: 30)

        let encoder = JSONEncoder()
        let decoder = JSONDecoder()
        XCTAssertEqual(try decoder.decode(TlkHistoryPage.self, from: encoder.encode(page)), page)
        XCTAssertEqual(try decoder.decode(TlkChatListPage.self, from: encoder.encode(list)), list)
        XCTAssertEqual(try decoder.decode(TlkCallSignal.self, from: encoder.encode(signal)), signal)
        XCTAssertEqual(try decoder.decode(TlkHistoryRequest.self, from: encoder.encode(request)), request)
        XCTAssertEqual(try decoder.decode(TlkMediaProgress.self, from: encoder.encode(TlkMediaProgress.loading(fraction: 0.5))), .loading(fraction: 0.5))
    }

    func testEqualityFollowsEveryField() {
        let a = message(alice, 1, date: 10)
        XCTAssertEqual(a, message(alice, 1, date: 10))
        XCTAssertEqual(Set([a, message(alice, 1, date: 10)]).count, 1)
        XCTAssertNotEqual(a, message(alice, 1, date: 10, text: "edited"))
        XCTAssertNotEqual(a, message(alice, 1, date: 10, delivery: .sent))
        XCTAssertNotEqual(TlkPeer(id: alice, kind: .user, title: "A"), TlkPeer(id: alice, kind: .user, title: "A", isVerified: true))
    }

    func testDeliveryState() {
        XCTAssertEqual(TlkDeliveryState.resolve(isIncoming: true, isFailed: true, isUnsent: true), .incoming)
        XCTAssertEqual(TlkDeliveryState.resolve(isIncoming: false, isFailed: true, isUnsent: true), .failed)
        XCTAssertEqual(TlkDeliveryState.resolve(isIncoming: false, isFailed: false, isUnsent: true), .sending)
        XCTAssertEqual(TlkDeliveryState.resolve(isIncoming: false, isFailed: false, isUnsent: false), .sent)
        XCTAssertFalse(message(alice, 1, date: 1).isOutgoing)
        XCTAssertTrue(message(alice, 1, date: 1, delivery: .failed).isOutgoing)
    }

    func testMediaKind() {
        func kind(_ mime: String?, voice: Bool = false, round: Bool = false, video: Bool = false, sticker: Bool = false, animation: Bool = false, music: Bool = false) -> TlkMediaKind {
            return TlkMediaKind.classify(mimeType: mime, isVoice: voice, isRoundVideo: round, isVideo: video, isSticker: sticker, isAnimation: animation, isMusic: music)
        }
        XCTAssertEqual(kind("video/mp4", round: true, video: true), .roundVideo)
        XCTAssertEqual(kind("audio/ogg", voice: true, music: true), .voice)
        XCTAssertEqual(kind("application/x-tgsticker", sticker: true, animation: true), .sticker)
        XCTAssertEqual(kind("video/mp4", video: true, animation: true), .animation)
        XCTAssertEqual(kind("video/quicktime", video: true), .video)
        XCTAssertEqual(kind("audio/mpeg", music: true), .audio)
        XCTAssertEqual(kind("IMAGE/PNG"), .photo)
        XCTAssertEqual(kind("image/webp"), .file)
        XCTAssertEqual(kind("video/mp4"), .video)
        XCTAssertEqual(kind("audio/flac"), .audio)
        XCTAssertEqual(kind("application/pdf"), .file)
        XCTAssertEqual(kind(nil), .file)
    }

    func testPixelSizeAspect() {
        XCTAssertEqual(TlkPixelSize(width: 1280, height: 640).aspectRatio, 2.0)
        XCTAssertEqual(TlkPixelSize(width: 0, height: 640).aspectRatio, 1.0)
        XCTAssertEqual(TlkPixelSize(width: 10, height: -1).aspectRatio, 1.0)
    }

    func testPreview() {
        XCTAssertEqual(message(alice, 1, date: 1, text: "  hello \n").preview, .text("hello"))
        XCTAssertEqual(message(alice, 1, date: 1, text: " ").preview, .empty)
        let voice = TlkMediaItem(id: nil, kind: .voice, duration: 3)
        XCTAssertEqual(message(alice, 1, date: 1, text: "", media: [voice]).preview, .media(.voice, caption: ""))
        XCTAssertEqual(message(alice, 1, date: 1, text: "cap", media: [voice]).preview, .media(.voice, caption: "cap"))
    }

    func testInitials() {
        XCTAssertEqual(TlkPeer(id: alice, kind: .user, title: "анна петрова иванова").initials, "АП")
        XCTAssertEqual(TlkPeer(id: alice, kind: .channel, title: "garvis").initials, "G")
        XCTAssertEqual(TlkPeer(id: alice, kind: .user, title: "  ").initials, "")
    }

    func testChatPositionOrder() {
        let pinnedTop = TlkChatPosition(pinnedRank: 0, date: 1, tieBreaker: nil)
        let pinnedSecond = TlkChatPosition(pinnedRank: 1, date: 999, tieBreaker: nil)
        let fresh = TlkChatPosition(pinnedRank: nil, date: 500, tieBreaker: nil)
        let stale = TlkChatPosition(pinnedRank: nil, date: 100, tieBreaker: nil)
        XCTAssertTrue(pinnedTop.isAbove(pinnedSecond))
        XCTAssertTrue(pinnedSecond.isAbove(fresh))
        XCTAssertFalse(fresh.isAbove(pinnedSecond))
        XCTAssertTrue(fresh.isAbove(stale))
        XCTAssertFalse(stale.isAbove(fresh))
        let tieA = TlkChatPosition(pinnedRank: nil, date: 100, tieBreaker: TlkMessageID(chat: alice, space: 0, serial: 2))
        let tieB = TlkChatPosition(pinnedRank: nil, date: 100, tieBreaker: TlkMessageID(chat: alice, space: 0, serial: 1))
        XCTAssertTrue(tieA.isAbove(tieB))
        XCTAssertTrue(tieB.isAbove(stale))
        XCTAssertFalse(stale.isAbove(stale))
    }

    func testChatListAssembleSortsAndKeepsOneRowPerChat() {
        let carol = TlkPeerID(rawValue: 30)
        let rows = [
            chat(alice, date: 100),
            chat(bob, pinned: 0, date: 1),
            chat(carol, date: 300),
            chat(alice, date: 50),
        ]
        let page = TlkChatListPage.assemble(folder: .main, rows: rows, hasMore: true, isLoading: false)
        XCTAssertEqual(page.chats.map(\.id), [bob, carol, alice])
        XCTAssertEqual(page.chats.last?.position.date, 100)
        XCTAssertTrue(page.chats[0].isPinned)
        XCTAssertTrue(page.hasMore)
    }

    func testUnmutedUnread() {
        let page = TlkChatListPage(folder: .main, chats: [chat(alice, date: 1, unread: 3), chat(bob, date: 2, unread: 5, muted: true), chat(TlkPeerID(rawValue: 3), date: 3, unread: -1)], hasMore: false, isLoading: false)
        XCTAssertEqual(page.unmutedUnreadCount, 3)
    }

    func testHistoryAssembleSortsDedupsAndDropsOtherChats() {
        let edited = message(alice, 2, date: 20, text: "edited")
        let page = TlkHistoryPage.assemble(
            chat: alice,
            messages: [message(alice, 3, date: 30), message(alice, 2, date: 20), message(bob, 1, date: 5), message(alice, 1, date: 10), edited],
            hasOlder: false,
            hasNewer: true,
            isLoading: false
        )
        XCTAssertEqual(page.messages.map(\.id.serial), [1, 2, 3])
        XCTAssertEqual(page.messages[1].text, "edited")
        XCTAssertTrue(page.hasNewer)
    }

    func testHistoryWindow() {
        let points = (1 ... 10).map { TlkHistoryPoint(message: TlkMessageID(chat: alice, space: 0, serial: Int32($0)), date: Int32($0 * 10)) }
        XCTAssertEqual(TlkHistoryWindow.range(for: .latest, in: points, limit: 4), 6 ..< 10)
        XCTAssertEqual(TlkHistoryWindow.range(for: .oldest, in: points, limit: 4), 0 ..< 4)
        XCTAssertEqual(TlkHistoryWindow.range(for: .around(points[5]), in: points, limit: 4), 3 ..< 7)
        XCTAssertEqual(TlkHistoryWindow.range(for: .around(points[0]), in: points, limit: 4), 0 ..< 4)
        XCTAssertEqual(TlkHistoryWindow.range(for: .around(points[9]), in: points, limit: 4), 6 ..< 10)
        let between = TlkHistoryPoint(message: TlkMessageID(chat: alice, space: 0, serial: 0), date: 55)
        XCTAssertEqual(TlkHistoryWindow.range(for: .around(between), in: points, limit: 2), 4 ..< 6)
        XCTAssertEqual(TlkHistoryWindow.range(for: .latest, in: points, limit: 50), 0 ..< 10)
        XCTAssertEqual(TlkHistoryWindow.range(for: .latest, in: [], limit: 5), 0 ..< 0)
        XCTAssertEqual(TlkHistoryWindow.range(for: .around(between), in: [], limit: 5), 0 ..< 0)
    }

    func testPagingRequests() {
        let request = TlkHistoryRequest(chat: alice, anchor: .latest, limit: 0)
        XCTAssertEqual(request.limit, 1)
        let page = TlkHistoryPage(chat: alice, messages: [message(alice, 4, date: 40), message(alice, 5, date: 50)], hasOlder: true, hasNewer: false, isLoading: false)
        XCTAssertEqual(request.older(than: page)?.anchor, .around(page.messages[0].point))
        XCTAssertNil(request.newer(than: page))
        let middle = TlkHistoryPage(chat: alice, messages: page.messages, hasOlder: false, hasNewer: true, isLoading: false)
        XCTAssertNil(request.older(than: middle))
        XCTAssertEqual(request.newer(than: middle)?.anchor, .around(page.messages[1].point))
        let empty = TlkHistoryPage(chat: alice, messages: [], hasOlder: true, hasNewer: true, isLoading: true)
        XCTAssertNil(request.older(than: empty))
    }

    func testReadMarkers() {
        let mine1 = message(alice, 1, date: 10, delivery: .sent)
        let mine2 = message(alice, 3, date: 30, delivery: .sent)
        let sending = message(alice, 1, date: 40, space: 1, delivery: .sending)
        let theirs1 = message(alice, 2, date: 20)
        let theirs2 = message(alice, 4, date: 40)
        let page = TlkHistoryPage(
            chat: alice,
            messages: [mine1, theirs1, mine2, theirs2, sending],
            hasOlder: false,
            hasNewer: false,
            isLoading: false,
            readIncomingUpTo: theirs1.id,
            readOutgoingUpTo: mine1.id
        )
        XCTAssertTrue(page.isReadByPeer(mine1))
        XCTAssertFalse(page.isReadByPeer(mine2))
        XCTAssertFalse(page.isReadByPeer(sending))
        XCTAssertFalse(page.isReadByPeer(theirs1))
        XCTAssertEqual(page.unreadIncomingCount, 1)
        let nothingRead = TlkHistoryPage(chat: alice, messages: page.messages, hasOlder: false, hasNewer: false, isLoading: false)
        XCTAssertEqual(nothingRead.unreadIncomingCount, 2)
    }

    func testDistinctDropsRepeats() async {
        let (source, continuation) = AsyncStream.makeStream(of: Int.self)
        for value in [1, 1, 2, 2, 2, 1, 3] {
            continuation.yield(value)
        }
        continuation.finish()
        var seen: [Int] = []
        for await value in TlkStreams.distinct(source) {
            seen.append(value)
        }
        XCTAssertEqual(seen, [1, 2, 1, 3])
        let first = await TlkStreams.first(TlkStreams.just(7))
        XCTAssertEqual(first, 7)
        let none: Int? = await TlkStreams.first(TlkStreams.finished())
        XCTAssertNil(none)
    }

    func testPendingServicesSayNotImplemented() async {
        let media = TlkPendingMediaService()
        let id = TlkMessageID(chat: alice, space: 0, serial: 1)
        do {
            _ = try await media.fetch(TlkMediaID(space: 0, serial: 1), in: id)
            XCTFail("fetch must throw")
        } catch {
            XCTAssertEqual(error as? TlkContractError, .notImplemented("media.fetch"))
        }
        let calls = TlkPendingCallSignaling()
        do {
            try await calls.accept(TlkCallID(serial: 1, accessHash: 1))
            XCTFail("accept must throw")
        } catch {
            XCTAssertEqual(error as? TlkContractError, .notImplemented("calls.accept"))
        }
        let progress = await TlkStreams.first(media.progress(of: TlkMediaID(space: 0, serial: 1), in: id))
        XCTAssertNil(progress)
        let event = await TlkStreams.first(TlkPendingUpdateFeed().events())
        XCTAssertNil(event)
        let signal = await TlkStreams.first(calls.signals())
        XCTAssertNil(signal)
    }
}
