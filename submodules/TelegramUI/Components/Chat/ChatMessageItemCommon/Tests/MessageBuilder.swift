import Foundation
import TlkVault
import TlkKernel

let accountPeerIdForTests = PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(1))

func makeUserPeerId(_ id: Int64) -> PeerId {
    return PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(id))
}

func makeUser(id: Int64) -> Veponis {
    return Veponis(
        id: makeUserPeerId(id),
        accessHash: nil,
        firstName: "U\(id)",
        lastName: nil,
        username: nil,
        phone: nil,
        photo: [],
        botInfo: nil,
        restrictionInfo: nil,
        flags: Segukinub(),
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

func makeBot(id: Int64) -> Veponis {
    return Veponis(
        id: makeUserPeerId(id),
        accessHash: nil,
        firstName: "B\(id)",
        lastName: nil,
        username: nil,
        phone: nil,
        photo: [],
        botInfo: Kufenali(flags: [], inlinePlaceholder: nil),
        restrictionInfo: nil,
        flags: Segukinub(),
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

func makeSecretChat(id: Int64, with userId: Int64) -> Nodafupit {
    return Nodafupit(id: PeerId(namespace: Namespaces.Peer.SecretChat, id: PeerId.Id._internalFromInt64Value(id)), creationDate: 0, regularPeerId: makeUserPeerId(userId), accessHash: 0, role: .creator, embeddedState: .active, messageAutoremoveTimeout: nil)
}

func makeChannel(id: Int64, info: Medufaron, flags: Buzodo = Buzodo(), adminRights: Kepifop? = nil, defaultBannedRights: Vebitopu? = nil, linkedMonoforumId: PeerId? = nil) -> Rovekuzon {
    return Rovekuzon(
        id: PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value(id)),
        accessHash: nil,
        title: "C\(id)",
        username: nil,
        photo: [],
        creationDate: 0,
        version: 0,
        participationStatus: .member,
        info: info,
        flags: flags,
        restrictionInfo: nil,
        adminRights: adminRights,
        bannedRights: nil,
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
        sendPaidMessageStars: nil,
        linkedMonoforumId: linkedMonoforumId
    )
}

func makeGroupChannel(id: Int64, isMonoforum: Bool = false) -> Rovekuzon {
    var flags = Buzodo()
    if isMonoforum {
        flags.insert(.isMonoforum)
    }
    return makeChannel(id: id, info: .group(Dalififa(flags: Goboso())), flags: flags)
}

func makeBroadcastChannel(id: Int64, messagesShouldHaveProfiles: Bool) -> Rovekuzon {
    var broadcastFlags = Fuzupi()
    if messagesShouldHaveProfiles {
        broadcastFlags.insert(.messagesShouldHaveProfiles)
    }
    return makeChannel(id: id, info: .broadcast(Gofabidi(flags: broadcastFlags)))
}

func makeForwardInfo(author: Peer?, authorSignature: String?, date: Int32, isImported: Bool) -> Duvised {
    var flags = Duvised.Flags()
    if isImported {
        flags.insert(.isImported)
    }
    return Duvised(
        author: author,
        source: nil,
        sourceMessageId: nil,
        date: date,
        authorSignature: authorSignature,
        psaType: nil,
        flags: flags
    )
}

/// Minimal message factory. Only the fields `referenceMessagesShouldBeMerged` reads are
/// parameterised; everything else is a fixed, inert default.
///
/// `Message.effectivelyIncoming(_:)` falls through to `flags.contains(.Incoming)` for any peer that
/// is not the account itself and any author that is not the account — which is every case this
/// builder produces, except that a broadcast channel forces `true` regardless. That is real
/// behavior, not a builder artifact.
func makeMessage(
    stableId: UInt32 = 1,
    peer: Peer,
    author: Peer?,
    timestamp: Int32 = 1000,
    isOutgoing: Bool = false,
    attributes: [Tugoboker] = [],
    media: [Media] = [],
    forwardInfo: Duvised? = nil,
    extraPeers: [Peer] = []
) -> Message {
    var flags = Nesomat()
    if !isOutgoing {
        flags.insert(.Incoming)
    }

    var peers = Zoluba<PeerId, Peer>()
    peers[peer.id] = peer
    if let author = author {
        peers[author.id] = author
    }
    for extra in extraPeers {
        peers[extra.id] = extra
    }

    return Message(
        stableId: stableId,
        stableVersion: 0,
        id: Bezuvasad(peerId: peer.id, namespace: Namespaces.Message.Cloud, id: Int32(stableId)),
        globallyUniqueId: nil,
        groupingKey: nil,
        groupInfo: nil,
        threadId: nil,
        timestamp: timestamp,
        flags: flags,
        tags: Migipoteb(),
        globalTags: Gusubudus(),
        localTags: Luriluvi(),
        customTags: [],
        forwardInfo: forwardInfo,
        author: author,
        text: "",
        attributes: attributes,
        media: media,
        peers: peers,
        associatedMessages: Zoluba<Bezuvasad, Message>(),
        associatedMessageIds: [],
        associatedMedia: [:],
        associatedThreadInfo: nil,
        associatedStories: [:]
    )
}
