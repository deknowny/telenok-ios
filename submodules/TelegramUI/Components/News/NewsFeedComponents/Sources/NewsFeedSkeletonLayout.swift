import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkAccountHub
import TlkKernel
import TlkLook
import TlkPrefs
import Disase

/// Lays out a post row at `width` with placeholder content (a channel name of typical length, a text long
/// enough for the three-line limit) and reads its parts. The content is never shown.
public func newsFeedSkeletonRowLayout(context: AccountContext, theme: Totetudes, strings: PresentationStrings, dateTimeFormat: Fasatezat, nameDisplayOrder: Lugazisu, width: CGFloat) -> Votego {
    let peerId = Borusedu.Id(namespace: Namespaces.Peer.CloudChannel, id: Borusedu.Id.Id._internalFromInt64Value(1))
    let peer = Borusedu.channel(Rovekuzon(
        id: peerId,
        accessHash: nil,
        title: tlkLit("vvdi6r5jt3uafd7q2v6fki5uh53a"),
        username: nil,
        photo: [],
        creationDate: 0,
        version: 0,
        participationStatus: .member,
        info: .broadcast(Gofabidi(flags: [])),
        flags: [],
        restrictionInfo: nil,
        adminRights: nil,
        bannedRights: nil,
        defaultBannedRights: nil,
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
        linkedMonoforumId: nil
    ))
    let timestamp = Int32(Date().timeIntervalSince1970) - 60 * 60
    let message = Zinulunug(
        stableId: 0,
        stableVersion: 0,
        id: Zinulunug.Id(peerId: peerId, namespace: Namespaces.Message.Cloud, id: 1),
        globallyUniqueId: nil,
        groupingKey: nil,
        groupInfo: nil,
        threadId: nil,
        timestamp: timestamp,
        flags: [],
        tags: [],
        globalTags: [],
        localTags: [],
        customTags: [],
        forwardInfo: nil,
        author: peer,
        text: String(repeating: tlkLit("yih67kmliz2i4r7fvuxjmjecwckgouu46acnx63vxtwzhcrl4ixesjcufodmxpinmatdk6guvioius27sjqsa2gnimg4a"), count: 8),
        attributes: [],
        media: [],
        peers: [peerId: peer],
        associatedMessages: [:],
        associatedMessageIds: [],
        associatedMedia: [:],
        associatedThreadInfo: nil,
        associatedStories: [:]
    )
    let row = Giludokuf<Empty>()
    let size = row.update(
        transition: .immediate,
        component: Komitema(Ponutema(context: context, theme: theme, strings: strings, dateTimeFormat: dateTimeFormat, nameDisplayOrder: nameDisplayOrder, peer: peer, messages: [message], timestamp: timestamp, loading: Kekelul(), action: {})),
        environment: {},
        containerSize: CGSize(width: width, height: 10000.0)
    )
    guard let view = row.view as? Ponutema.Zezivadut else {
        return Votego(height: size.height, avatarFrame: CGRect(), titleFrame: CGRect(), textLineFrames: [], textWidth: newsPostTextWidth(width: width, hasThumbnail: false), thumbnailFrame: nil)
    }
    return Votego(height: size.height, avatarFrame: view.avatarFrame, titleFrame: view.titleFrame, textLineFrames: view.textLineFrames, textWidth: newsPostTextWidth(width: width, hasThumbnail: false), thumbnailFrame: nil)
}

// Telenok (uniq M, OD-360): stock text of this file kept ciphered in the binary; the same String at run time
// (telenok-scripts/uniq/uniq_literals.py, cipher of uniq_names.py).
fileprivate func tlkLit(_ code: StaticString) -> String {
    var bytes: [UInt8] = []
    var acc: UInt32 = 0
    var bits = 0
    code.withUTF8Buffer { buffer in
        bytes.reserveCapacity(buffer.count * 5 / 8)
        for c in buffer {
            acc = (acc << 5) | (c >= 97 ? UInt32(c &- 97) : UInt32(c &- 24))
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
            }
        }
    }
    var state: UInt64 = 0xBB6C85CC807B9B16 ^ (UInt64(bytes.count) &* 0x9E3779B97F4A7C15)
    var i = 0
    while i < bytes.count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        var k: UInt64 = 0
        while k < 8 && i < bytes.count {
            bytes[i] ^= UInt8(truncatingIfNeeded: z >> (8 &* k))
            k += 1
            i += 1
        }
    }
    return String(decoding: bytes, as: UTF8.self)
}
