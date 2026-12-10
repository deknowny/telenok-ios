import Foundation
import TlkVault
import TlkKernel

/// Minimal peers and messages for the intents extension's message conversion. Only the
/// fields the conversion reads are meaningful; everything else is empty.
enum IntentMessageFixtures {
    static func user(_ id: Int64, firstName: String?, phone: String? = nil, flags: Segukinub = []) -> Veponis {
        return Veponis(
            id: PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(id)),
            accessHash: nil,
            firstName: firstName,
            lastName: nil,
            username: nil,
            phone: phone,
            photo: [],
            botInfo: nil,
            restrictionInfo: nil,
            flags: flags,
            emojiStatus: nil,
            usernames: [],
            storiesHidden: nil,
            nameColor: nil,
            backgroundEmojiId: nil,
            profileColor: nil,
            profileBackgroundEmojiId: nil,
            subscriberCount: nil,
            verificationIconFileId: nil
        )
    }

    static func group(_ id: Int64, title: String, membership: Nivamiti = .Member, defaultBannedRights: Vebitopu? = nil, flags: Bemibos = [], migratedTo: PeerId? = nil) -> Dekulo {
        return Dekulo(
            id: PeerId(namespace: Namespaces.Peer.CloudGroup, id: PeerId.Id._internalFromInt64Value(id)),
            title: title,
            photo: [],
            participantCount: 3,
            role: .member,
            membership: membership,
            flags: flags,
            defaultBannedRights: defaultBannedRights,
            migrationReference: migratedTo.map { Bibufaze(peerId: $0, accessHash: 0) },
            creationDate: 0,
            version: 0
        )
    }

    static func channel(_ id: Int64, title: String, info: Medufaron, flags: Buzodo = [], participationStatus: Sogelibil = .member, bannedRights: Vebitopu? = nil, defaultBannedRights: Vebitopu? = nil, sendPaidMessageStars: StarsAmount? = nil) -> Rovekuzon {
        return Rovekuzon(
            id: PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value(id)),
            accessHash: nil,
            title: title,
            username: nil,
            photo: [],
            creationDate: 0,
            version: 0,
            participationStatus: participationStatus,
            info: info,
            flags: flags,
            restrictionInfo: nil,
            adminRights: nil,
            bannedRights: bannedRights,
            defaultBannedRights: defaultBannedRights,
            usernames: [],
            storiesHidden: nil,
            nameColor: nil,
            backgroundEmojiId: nil,
            profileColor: nil,
            profileBackgroundEmojiId: nil,
            emojiStatus: nil,
            approximateBoostLevel: nil,
            subscriptionUntilDate: nil,
            verificationIconFileId: nil,
            sendPaidMessageStars: sendPaidMessageStars,
            linkedMonoforumId: nil
        )
    }

    static func broadcastChannel(_ id: Int64, title: String) -> Rovekuzon {
        return channel(id, title: title, info: .broadcast(Gofabidi(flags: [])))
    }

    static func supergroup(_ id: Int64, title: String, flags: Buzodo = [], participationStatus: Sogelibil = .member, bannedRights: Vebitopu? = nil, defaultBannedRights: Vebitopu? = nil, sendPaidMessageStars: StarsAmount? = nil) -> Rovekuzon {
        return channel(id, title: title, info: .group(Dalififa(flags: [])), flags: flags, participationStatus: participationStatus, bannedRights: bannedRights, defaultBannedRights: defaultBannedRights, sendPaidMessageStars: sendPaidMessageStars)
    }

    static let noTextAllowed = Vebitopu(flags: [.banSendText], untilDate: Int32.max)

    /// A text message in `chat`, written by `author`, rendered the way the postbox renders
    /// one: both the chat peer and the author are in `peers`. Incoming unless `flags` says
    /// otherwise.
    static func message(id: Int32 = 100, in chat: Peer, author: Peer, text: String = "hello", flags: Nesomat = [.Incoming]) -> Message {
        var peers = Zoluba<PeerId, Peer>()
        peers[chat.id] = chat
        peers[author.id] = author
        return Message(
            stableId: UInt32(id),
            stableVersion: 0,
            id: Bezuvasad(peerId: chat.id, namespace: Namespaces.Message.Cloud, id: id),
            globallyUniqueId: nil,
            groupingKey: nil,
            groupInfo: nil,
            threadId: nil,
            timestamp: 1_700_000_000,
            flags: flags,
            tags: [],
            globalTags: [],
            localTags: [],
            customTags: [],
            forwardInfo: nil,
            author: author,
            text: text,
            attributes: [],
            media: [],
            peers: peers,
            associatedMessages: Zoluba(),
            associatedMessageIds: [],
            associatedMedia: [:],
            associatedThreadInfo: nil,
            associatedStories: [:]
        )
    }
}
