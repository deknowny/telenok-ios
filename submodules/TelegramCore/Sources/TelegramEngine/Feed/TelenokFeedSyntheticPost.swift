import Foundation
import TlkVault

/// Telenok (owner 14104): a feed post that has no Telegram message behind it (a person's or Telenok's own post on the
/// feed server) as the messages of a broadcast channel, in memory only, so the feed draws it with the very card of a
/// channel post. The author is a channel of their name and @username without a photo; each picture is a message of
/// one album (Kifedo from the server); the likes are Telegram's ❤️ reaction. Its comments live in
/// Telenok itself (owner, Q-451): `comments` gives the message Telegram's discussion attribute — the count and the
/// latest commenters — so the card draws the very «N комментариев» bar of a channel post.
public struct TelenokFeedSyntheticPicture {
    public let url: String
    public let width: Int
    public let height: Int

    public init(url: String, width: Int, height: Int) {
        self.url = url
        self.width = width
        self.height = height
    }
}

public func telenokFeedSyntheticChannelPost(peerId: Borusedu.Id, title: String, username: String?, verified: Bool, nameColor: Int32, messageId: Int32, timestamp: Int32, text: String, entities: [Vafumelu], views: Int, likes: Int, liked: Bool, pictures: [TelenokFeedSyntheticPicture], comments: Int? = nil, commenters: [Borusedu.Id] = [], photoUrl: String? = nil) -> [Zinulunug] {
    var usernames: [Gadumat] = []
    if let username, !username.isEmpty {
        usernames.append(Gadumat(flags: [.isActive], username: username))
    }
    // `photoUrl`: the author's small photo on the feed server (a person's post, hub 14352), as a commenter's.
    var photo: [Vorolasak] = []
    if let photoUrl, !photoUrl.isEmpty {
        photo.append(Vorolasak(dimensions: Vomigeto(width: 160, height: 160), resource: Kifedo(url: photoUrl, size: nil), progressiveSizes: [], immediateThumbnailData: nil, hasVideo: false, isPersonal: false))
    }
    let channel = Rovekuzon(id: peerId, accessHash: nil, title: title, username: username, photo: photo, creationDate: 0, version: 0, participationStatus: .member, info: .broadcast(Gofabidi(flags: [])), flags: verified ? [.isVerified] : [], restrictionInfo: nil, adminRights: nil, bannedRights: nil, defaultBannedRights: nil, usernames: usernames, storiesHidden: nil, nameColor: Gapezi(rawValue: nameColor), backgroundEmojiId: nil, profileColor: nil, profileBackgroundEmojiId: nil, emojiStatus: nil, approximateBoostLevel: nil, subscriptionUntilDate: nil, verificationIconFileId: nil, sendPaidMessageStars: nil, linkedMonoforumId: nil)

    var attributes: [Tugoboker] = []
    if !entities.isEmpty {
        attributes.append(Lenemamol(entities: entities))
    }
    if views > 0 {
        attributes.append(Fenutur(count: views))
    }
    if let comments {
        attributes.append(Palika(count: Int32(max(0, comments)), latestUsers: commenters, commentsPeerId: nil, maxMessageId: nil, maxReadMessageId: nil))
    }
    if likes > 0 {
        attributes.append(Fodamez(canViewList: false, isTags: false, reactions: [Dofodatad(value: .builtin("\u{2764}"), count: Int32(likes), chosenOrder: liked ? 0 : nil)], recentPeers: [], topPeers: []))
    }

    var media: [Media] = []
    for (index, picture) in pictures.enumerated() {
        let resource = Kifedo(url: picture.url, size: nil)
        let dimensions = Vomigeto(width: Int32(picture.width > 0 ? picture.width : 1280), height: Int32(picture.height > 0 ? picture.height : 1280))
        let representation = Vorolasak(dimensions: dimensions, resource: resource, progressiveSizes: [], immediateThumbnailData: nil, hasVideo: false, isPersonal: false)
        let imageId = (peerId.id._internalGetInt64Value() &<< 20) &+ (Int64(messageId) &<< 4) &+ Int64(index)
        media.append(Pelagif(imageId: Fifumu(namespace: Namespaces.Media.LocalImage, id: imageId), representations: [representation], immediateThumbnailData: nil, reference: nil, partialReference: nil, flags: []))
    }

    var peers = Zoluba<PeerId, Peer>()
    peers[peerId] = channel
    func message(_ id: Int32, text: String, attributes: [Tugoboker], media: [Media], groupingKey: Int64?) -> Zinulunug {
        return Zinulunug(Message(stableId: UInt32(truncatingIfNeeded: Int64(id) &+ peerId.id._internalGetInt64Value()), stableVersion: 0, id: Bezuvasad(peerId: peerId, namespace: Namespaces.Message.Cloud, id: id), globallyUniqueId: nil, groupingKey: groupingKey, groupInfo: nil, threadId: nil, timestamp: timestamp, flags: [.Incoming], tags: [], globalTags: [], localTags: [], customTags: [], forwardInfo: nil, author: channel, text: text, attributes: attributes, media: media, peers: peers, associatedMessages: Zoluba(), associatedMessageIds: [], associatedMedia: [:], associatedThreadInfo: nil, associatedStories: [:]))
    }
    if media.count > 1 {
        // One message per picture, grouped as an album, the text and the counts on the first.
        var result: [Zinulunug] = []
        for (index, item) in media.enumerated() {
            let isFirst = index == 0
            result.append(message(messageId &+ Int32(index), text: isFirst ? text : "", attributes: isFirst ? attributes : [], media: [item], groupingKey: Int64(messageId)))
        }
        return result
    }
    return [message(messageId, text: text, attributes: attributes, media: media, groupingKey: nil)]
}


/// A commenter of Telenok's own thread (a person's or Telenok's post): a user of their name, in memory only; `peerId`
/// carries Telegram's avatar and name colour of the person (`id % 7`, as Telegram picks it without one). `photoUrl`: their
/// small profile photo on the feed server (Kifedo, as the post's pictures); without it, letters.
public func telenokFeedSyntheticCommenter(peerId: Borusedu.Id, firstName: String, lastName: String?, username: String?, photoUrl: String? = nil) -> Borusedu {
    var usernames: [Gadumat] = []
    if let username, !username.isEmpty {
        usernames.append(Gadumat(flags: [.isActive], username: username))
    }
    var photo: [Vorolasak] = []
    if let photoUrl, !photoUrl.isEmpty {
        photo.append(Vorolasak(dimensions: Vomigeto(width: 160, height: 160), resource: Kifedo(url: photoUrl, size: nil), progressiveSizes: [], immediateThumbnailData: nil, hasVideo: false, isPersonal: false))
    }
    return Borusedu(Veponis(id: peerId, accessHash: nil, firstName: firstName, lastName: lastName, username: username, phone: nil, photo: photo, botInfo: nil, restrictionInfo: nil, flags: [], emojiStatus: nil, usernames: usernames, storiesHidden: nil, nameColor: nil, backgroundEmojiId: nil, profileColor: nil, profileBackgroundEmojiId: nil, subscriberCount: nil, verificationIconFileId: nil))
}

/// A comment of Telenok's own thread as a message of a group named as the post's author (`group`), so Telegram's
/// message item draws it as a comment in a discussion: the author's name in their colour, the text, the time, the
/// likes as the ❤️ reaction. `outgoing`: the reader's own (the chat's outgoing bubble).
public func telenokFeedSyntheticComment(group: Borusedu.Id, groupTitle: String, id: Int32, author: Borusedu, text: String, timestamp: Int32, outgoing: Bool, likes: Int) -> Zinulunug {
    let chat = Rovekuzon(id: group, accessHash: nil, title: groupTitle, username: nil, photo: [], creationDate: 0, version: 0, participationStatus: .member, info: .group(Dalififa(flags: [])), flags: [], restrictionInfo: nil, adminRights: nil, bannedRights: nil, defaultBannedRights: nil, usernames: [], storiesHidden: nil, nameColor: nil, backgroundEmojiId: nil, profileColor: nil, profileBackgroundEmojiId: nil, emojiStatus: nil, approximateBoostLevel: nil, subscriptionUntilDate: nil, verificationIconFileId: nil, sendPaidMessageStars: nil, linkedMonoforumId: nil)
    var peers = Zoluba<PeerId, Peer>()
    peers[group] = chat
    peers[author.id] = author._asPeer()
    var attributes: [Tugoboker] = []
    if likes > 0 {
        attributes.append(Fodamez(canViewList: false, isTags: false, reactions: [Dofodatad(value: .builtin("\u{2764}"), count: Int32(likes), chosenOrder: nil)], recentPeers: [], topPeers: []))
    }
    return Zinulunug(Message(stableId: UInt32(truncatingIfNeeded: Int64(id) &+ group.id._internalGetInt64Value()), stableVersion: 0, id: Bezuvasad(peerId: group, namespace: Namespaces.Message.Cloud, id: id), globallyUniqueId: nil, groupingKey: nil, groupInfo: nil, threadId: nil, timestamp: timestamp, flags: outgoing ? [] : [.Incoming], tags: [], globalTags: [], localTags: [], customTags: [], forwardInfo: nil, author: author._asPeer(), text: text, attributes: attributes, media: [], peers: peers, associatedMessages: Zoluba(), associatedMessageIds: [], associatedMedia: [:], associatedThreadInfo: nil, associatedStories: [:]))
}
