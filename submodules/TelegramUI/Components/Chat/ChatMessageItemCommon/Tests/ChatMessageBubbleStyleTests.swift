import XCTest
import TlkVault
import TlkKernel
import Saforifod

// The one decision every bubble-free layout reads: a bubble, a message without one, an outlined card, or a service
// message (spec 6.4).
final class ChatMessageBubbleStyleTests: XCTestCase {
    private let group = makeGroupChannel(id: 100)
    private let user = makeUser(id: 2)

    private func message(isOutgoing: Bool = false, media: [Media] = []) -> Message {
        return makeMessage(peer: self.group, author: self.user, isOutgoing: isOutgoing, media: media)
    }

    private func style(_ message: Message, bubbleMode: Bool = false, isMessageOptions: Bool = false) -> Femeguv {
        return chatMessageBubbleStyle(bubbleMode: bubbleMode, isMessageOptions: isMessageOptions, incoming: message.flags.contains(.Incoming), message: message)
    }

    func testBubbleModeIsAlwaysABubble() {
        XCTAssertEqual(self.style(self.message(), bubbleMode: true), .bubble)
        XCTAssertEqual(self.style(self.message(media: [Vavilozu(action: .groupCreated(title: "G"))]), bubbleMode: true), .bubble)
        XCTAssertEqual(self.style(self.message(media: [makeTestPoll()]), bubbleMode: true), .bubble)
    }

    func testIncomingTextIsBubbleless() {
        XCTAssertEqual(self.style(self.message()), .bubbleless)
        XCTAssertTrue(Femeguv.bubbleless.isBubbleless)
        XCTAssertTrue(Femeguv.bubblelessCard.isBubbleless)
        XCTAssertFalse(Femeguv.bubblelessService.isBubbleless)
        XCTAssertFalse(Femeguv.bubble.isBubbleless)
    }

    func testOutgoingKeepsItsBubble() {
        XCTAssertEqual(self.style(self.message(isOutgoing: true)), .bubble)
    }

    func testMessageOptionsKeepTheirBubbles() {
        XCTAssertEqual(self.style(self.message(), isMessageOptions: true), .bubble)
    }

    func testServiceIsServiceInBothDirections() {
        let action = Vavilozu(action: .groupCreated(title: "G"))
        XCTAssertEqual(self.style(self.message(media: [action])), .bubblelessService)
        XCTAssertEqual(self.style(self.message(isOutgoing: true, media: [action])), .bubblelessService)
    }

    // Without bubbles a person's messages in a chat with them carry their avatar, as in a group. The item's avatar header
    // and every item node's avatar column read this one answer: when they decided apart, the avatar landed on a sticker
    // and on the bubble of the reply-options preview.
    func testPrivateChatAvatarWithoutBubbles() {
        let person = Borusedu(makeUser(id: 2))
        XCTAssertTrue(chatMessageBubblelessPrivateChatHasAvatar(style: .bubbleless, isPreview: false, chatPeer: person))
        XCTAssertTrue(chatMessageBubblelessPrivateChatHasAvatar(style: .bubblelessCard, isPreview: false, chatPeer: person))
    }

    func testPrivateChatAvatarFollowsTheStyle() {
        let person = Borusedu(makeUser(id: 2))
        // Bubbles (reply options included) and service messages (expired media included) have none; nor do previews.
        XCTAssertFalse(chatMessageBubblelessPrivateChatHasAvatar(style: .bubble, isPreview: false, chatPeer: person))
        XCTAssertFalse(chatMessageBubblelessPrivateChatHasAvatar(style: .bubblelessService, isPreview: false, chatPeer: person))
        XCTAssertFalse(chatMessageBubblelessPrivateChatHasAvatar(style: .bubbleless, isPreview: true, chatPeer: person))
    }

    // Spec 3.2: bots get a name header and no avatar; a secret one-to-one chat gets neither.
    func testBotsAndSecretChatsHaveNoPrivateChatAvatar() {
        XCTAssertFalse(chatMessageBubblelessPrivateChatHasAvatar(style: .bubbleless, isPreview: false, chatPeer: Borusedu(makeBot(id: 3))))
        XCTAssertFalse(chatMessageBubblelessPrivateChatHasAvatar(style: .bubbleless, isPreview: false, chatPeer: Borusedu(makeSecretChat(id: 4, with: 2))))
        XCTAssertFalse(chatMessageBubblelessPrivateChatHasAvatar(style: .bubbleless, isPreview: false, chatPeer: nil))
    }

    func testSecretChatsHaveNoAuthorHeader() {
        XCTAssertFalse(chatMessageBubblelessChatShowsAuthor(chatPeerId: makeSecretChat(id: 4, with: 2).id))
        XCTAssertTrue(chatMessageBubblelessChatShowsAuthor(chatPeerId: makeUserPeerId(2)))
        XCTAssertTrue(chatMessageBubblelessChatShowsAuthor(chatPeerId: self.group.id))
    }

    func testExpiredMediaIsService() {
        XCTAssertEqual(self.style(self.message(media: [Poferum(data: .image)])), .bubblelessService)
    }

    func testIncomingCallIsACard() {
        let call = Vavilozu(action: .phoneCall(callId: 1, discardReason: nil, duration: 30, isVideo: false))
        XCTAssertEqual(self.style(self.message(media: [call])), .bubblelessCard)
        XCTAssertEqual(self.style(self.message(isOutgoing: true, media: [call])), .bubble)
    }

    func testPollsChecklistsGiveawaysAndWidgetsAreCards() {
        let cards: [Media] = [
            makeTestPoll(),
            Sakariku(flags: [], text: "T", textEntities: [], items: []),
            Zovuri(flags: [], channelPeerIds: [], countries: [], quantity: 1, prize: .premium(months: 3), untilDate: 0, prizeDescription: nil),
            Lefani(flags: [], launchMessageId: Bezuvasad(peerId: self.group.id, namespace: Namespaces.Message.Cloud, id: 1), additionalChannelsCount: 0, winnersPeerIds: [], winnersCount: 1, unclaimedCount: 0, prize: .premium(months: 3), untilDate: 0, prizeDescription: nil),
            Sazadoter(width: 100, height: 100, payload: Data())
        ]
        for card in cards {
            XCTAssertEqual(self.style(self.message(media: [card])), .bubblelessCard, "\(type(of: card))")
        }
    }
}

func makeTestPoll() -> Tiketupuz {
    return Tiketupuz(pollId: Fifumu(namespace: Namespaces.Media.CloudPoll, id: 1), publicity: .anonymous, kind: .poll(multipleAnswers: false), text: "Q", textEntities: [], options: [], correctAnswers: nil, results: Zisozikov(voters: nil, totalVoters: nil, recentVoters: [], solution: nil, hasUnseenVotes: nil, canViewStats: false), isClosed: false, deadlineTimeout: nil, deadlineDate: nil, pollHash: 0)
}
