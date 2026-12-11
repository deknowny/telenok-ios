import Foundation
import TlkVault
import TlkReactive

#if targetEnvironment(simulator)

// Telenok, simulator only: a channel post's discussion to look at the comments screen without signing in
// (`-telenok.debug.comments YES`). An account that never connects (every connection goes to a closed loopback port,
// as in Tests/ComposerHarness) over a throwaway postbox holding a channel, its discussion group, a few people and a
// thread four levels deep with the channel answering, an admin with a rank and the owner, a sticker, a photo and an
// edit. No reactions: their pictures come from the server.
// Nothing here is sent or read from a server.

public struct TelenokDebugDiscussion {
    public let account: Account
    public let thread: Delupivon
    public let postId: Zinulunug.Id
    /// The group's admins: whether the owner, and the custom rank.
    public let admins: [Borusedu.Id: (isOwner: Bool, rank: String?)]
}

/// Opens the offline account in `rootPath` (the account manager's proxy must already point at a closed port) and
/// fills it with the test discussion. `russian`: the people and the comments in Russian, else in English.
public func telenokDebugDiscussion(accountManager: Dagotudol<Pezivosos>, networkArguments: Dodotinag, rootPath: String, russian: Bool, stickerData: Data?, photo: (data: Data, width: Int32, height: Int32)?) -> Ludadet<TelenokDebugDiscussion?, Vudakuf> {
    let accountPeerId = PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(777001))
    return telenokDebugOpenAccount(accountManager: accountManager, networkArguments: networkArguments, rootPath: rootPath, accountPeerId: accountPeerId)
    |> mapToSignal { account -> Ludadet<TelenokDebugDiscussion?, Vudakuf> in
        guard let account else {
            return .single(nil)
        }
        return telenokDebugSeed(account: account, accountPeerId: accountPeerId, russian: russian, stickerData: stickerData, photo: photo)
    }
}

#endif

/// The offline account in `rootPath`, opened authorized (an empty postbox opens unauthorized: the account's state
/// goes in, then it opens again). Always compiled: besides the simulator stands above, it backs the App Store review
/// demo account (OD-363), which ships in every build and opens through the demo sign-in.
func telenokDebugOpenAccount(accountManager: Dagotudol<Pezivosos>, networkArguments: Dodotinag, rootPath: String, accountPeerId: PeerId) -> Ludadet<Account?, Vudakuf> {
    let recordId = generateAccountRecordId()
    let encryptionParameters = Kovuze(
        forceEncryptionIfNoSet: false,
        key: Kovuze.Key(data: Data(repeating: 0xA5, count: 32))!,
        salt: Kovuze.Letibiro(data: Data(repeating: 0x5A, count: 16))!
    )
    let auxiliaryMethods = Mipuvov(fetchResource: { _, _, _, _ in
        return nil
    }, fetchResourceMediaReferenceHash: { _ in
        return .single(nil)
    }, prepareSecretThumbnailData: { _ in
        return nil
    }, backgroundUpload: { _, _, _ in
        return .single(nil)
    })
    func open() -> Ludadet<Zibodu, Vudakuf> {
        return accountWithId(accountManager: accountManager, networkArguments: networkArguments, id: recordId, encryptionParameters: encryptionParameters, supplementary: true, isSupportUser: false, rootPath: rootPath, beginWithTestingEnvironment: false, backupData: nil, auxiliaryMethods: auxiliaryMethods, shouldKeepAutoConnection: false)
    }
    return open()
    |> mapToSignal { first -> Ludadet<Zibodu, Vudakuf> in
        guard case let .unauthorized(unauthorized) = first else {
            return .single(first)
        }
        return unauthorized.postbox.transaction { transaction -> Void in
            transaction.setState(AuthorizedAccountState(isTestingEnvironment: false, masterDatacenterId: 2, peerId: accountPeerId, state: nil, invalidatedChannels: []))
        }
        |> mapToSignal { _ -> Ludadet<Zibodu, Vudakuf> in
            return open()
        }
    }
    |> take(1)
    |> map { result -> Account? in
        guard case let .authorized(account) = result else {
            return nil
        }
        return account
    }
}

#if targetEnvironment(simulator)

private func telenokDebugSeed(account: Account, accountPeerId: PeerId, russian: Bool, stickerData: Data?, photo: (data: Data, width: Int32, height: Int32)?) -> Ludadet<TelenokDebugDiscussion?, Vudakuf> {
    func peerId(_ namespace: PeerId.Namespace, _ id: Int64) -> PeerId {
        return PeerId(namespace: namespace, id: PeerId.Id._internalFromInt64Value(id))
    }
    let channelId = peerId(Namespaces.Peer.CloudChannel, 9_100_001)
    let groupId = peerId(Namespaces.Peer.CloudChannel, 9_100_002)
    // Usernames: a profile without a photo or a username reads as a drive-by promoter to the feed's spam folding.
    func user(_ id: Int64, _ first: String, _ last: String?) -> Veponis {
        return Veponis(id: peerId(Namespaces.Peer.CloudUser, id), accessHash: nil, firstName: first, lastName: last, username: "telenok_test_\(id)", phone: nil, photo: [], botInfo: nil, restrictionInfo: nil, flags: [], emojiStatus: nil, usernames: [], storiesHidden: nil, nameColor: nil, backgroundEmojiId: nil, profileColor: nil, profileBackgroundEmojiId: nil, subscriberCount: nil, verificationIconFileId: nil)
    }
    let me = user(777001, russian ? "Я" : "Me", nil)
    let anna = user(9_200_001, russian ? "Анна" : "Anna", russian ? "Соколова" : "Brooks")
    let boris = user(9_200_002, russian ? "Борис" : "Ben", nil)
    let vera = user(9_200_003, russian ? "Вера" : "Vera", russian ? "Лес" : "Wood")
    let dima = user(9_200_005, russian ? "Дмитрий" : "Daniel", russian ? "К." : "K.")
    let channel = Rovekuzon(id: channelId, accessHash: nil, title: russian ? "Кино и горы" : "Films and Mountains", username: nil, photo: [], creationDate: 0, version: 0, participationStatus: .member, info: .broadcast(Gofabidi(flags: [])), flags: [], restrictionInfo: nil, adminRights: nil, bannedRights: nil, defaultBannedRights: nil, usernames: [], storiesHidden: nil, nameColor: .violet, backgroundEmojiId: nil, profileColor: nil, profileBackgroundEmojiId: nil, emojiStatus: nil, approximateBoostLevel: nil, subscriptionUntilDate: nil, verificationIconFileId: nil, sendPaidMessageStars: nil, linkedMonoforumId: nil)
    let group = Rovekuzon(id: groupId, accessHash: nil, title: russian ? "Кино и горы — чат" : "Films and Mountains Chat", username: nil, photo: [], creationDate: 0, version: 0, participationStatus: .member, info: .group(Dalififa(flags: [])), flags: [], restrictionInfo: nil, adminRights: nil, bannedRights: nil, defaultBannedRights: nil, usernames: [], storiesHidden: nil, nameColor: nil, backgroundEmojiId: nil, profileColor: nil, profileBackgroundEmojiId: nil, emojiStatus: nil, approximateBoostLevel: nil, subscriptionUntilDate: nil, verificationIconFileId: nil, sendPaidMessageStars: nil, linkedMonoforumId: nil)

    let now = Int32(Date().timeIntervalSince1970)
    let postId = Bezuvasad(peerId: channelId, namespace: Namespaces.Message.Cloud, id: 100)
    let topId = Bezuvasad(peerId: groupId, namespace: Namespaces.Message.Cloud, id: 1)
    func gid(_ id: Int32) -> Bezuvasad {
        return Bezuvasad(peerId: groupId, namespace: Namespaces.Message.Cloud, id: id)
    }

    var media: [Int32: [Media]] = [:]
    if let stickerData {
        let resource = Noduvudu(fileId: 9_300_001, size: Int64(stickerData.count))
        account.postbox.mediaBox.storeResourceData(resource.id, data: stickerData)
        media[7] = [Zozomeki(fileId: Fifumu(namespace: Namespaces.Media.LocalFile, id: 9_300_001), partialReference: nil, resource: resource, previewRepresentations: [], videoThumbnails: [], immediateThumbnailData: nil, mimeType: tlkLit("d5euelawkmyhakcjkbsjzih2nxs5hzmiq33xe"), size: Int64(stickerData.count), attributes: [.Sticker(displayText: "😍", packReference: nil, maskData: nil), .ImageSize(size: Vomigeto(width: 512, height: 512)), .FileName(fileName: "sticker.tgs")], alternativeRepresentations: [])]
    }
    var postMedia: [Media] = []
    if let photo {
        let resource = Noduvudu(fileId: 9_300_002, size: Int64(photo.data.count))
        account.postbox.mediaBox.storeResourceData(resource.id, data: photo.data)
        let image = Pelagif(imageId: Fifumu(namespace: Namespaces.Media.LocalImage, id: 9_300_002), representations: [Vorolasak(dimensions: Vomigeto(width: photo.width, height: photo.height), resource: resource, progressiveSizes: [], immediateThumbnailData: nil, hasVideo: false, isPersonal: false)], immediateThumbnailData: nil, reference: nil, partialReference: nil, flags: [])
        media[9] = [image]
        postMedia = [image]
    }

    // (id, author, parent, minutes ago, text, extra attributes)
    let t: (String, String) -> String = { ru, en in russian ? ru : en }
    let comments: [(Int32, PeerId, Int32?, Int32, String, [Tugoboker])] = [
        (2, anna.id, nil, 50, t("Какое красивое место! Это где снимали?", "What a beautiful place! Where was this shot?"), []),
        (3, channelId, 2, 46, t("Национальный парк Редвуд, Калифорния. Рано утром, около шести.", "Redwood National Park, California. Early morning, around six."), []),
        (4, anna.id, 3, 44, t("Спасибо! Добавлю в свой список 🙌", "Thank you! Adding it to my list 🙌"), []),
        (5, boris.id, 4, 40, t("Был там в прошлом году. Обязательно пройдите тропу Fern Canyon — она короткая, но там как в другом мире.", "Went there last year. Do walk the Fern Canyon trail: it is short, but it feels like another world."), []),
        (6, anna.id, 5, 38, t("Записала, спасибо!", "Noted, thanks!"), []),
        (7, boris.id, 2, 36, "", []),
        (8, vera.id, nil, 30, t("Напоминаю: в комментариях без рекламы, пожалуйста.", "A reminder: no ads in the comments, please."), [Gupofod(date: now - 28 * 60, isHidden: false)]),
        (9, dima.id, nil, 20, t("А вот мой кадр оттуда же", "And here is my shot from the same spot"), []),
        (10, boris.id, 9, 12, t("Шикарно! Это на какую камеру?", "Gorgeous! What camera is that?"), []),
        (11, dima.id, 10, 8, t("На телефон, без обработки 🙂", "A phone, no editing 🙂"), []),
    ]

    return account.postbox.transaction { transaction -> TelenokDebugDiscussion? in
        updatePeersCustom(transaction: transaction, peers: [me, anna, boris, vera, dima, channel, group], update: { _, updated in
            return updated
        })
        var messages: [Tulovuso] = []
        // The post, with its comments counter.
        messages.append(Tulovuso(id: postId, customStableId: nil, globallyUniqueId: nil, groupingKey: nil, threadId: nil, timestamp: now - 60 * 60, flags: [.Incoming], tags: [], globalTags: [], localTags: [], forwardInfo: nil, authorId: channelId, text: t("Утро в секвойном лесу: туман ещё держится между стволами.", "Morning in the redwood forest: the fog still lingers between the trunks."), attributes: [Palika(count: Int32(comments.count), latestUsers: [dima.id, boris.id, anna.id], commentsPeerId: groupId, maxMessageId: 11, maxReadMessageId: 11), Fenutur(count: 1840)], media: postMedia))
        // Its copy in the discussion group: the thread's top.
        messages.append(Tulovuso(id: topId, customStableId: nil, globallyUniqueId: nil, groupingKey: nil, threadId: nil, timestamp: now - 60 * 60, flags: [.Incoming], tags: [], globalTags: [], localTags: [], forwardInfo: nil, authorId: channelId, text: t("Утро в секвойном лесу: туман ещё держится между стволами.", "Morning in the redwood forest: the fog still lingers between the trunks."), attributes: [Gipuki(messageId: postId)], media: postMedia))
        for (id, author, parent, minutes, text, extra) in comments {
            var attributes: [Tugoboker] = [Mozulivam(messageId: parent.map(gid) ?? topId, threadMessageId: topId, quote: nil, isQuote: false, innerSubject: nil)]
            attributes.append(contentsOf: extra)
            messages.append(Tulovuso(id: gid(id), customStableId: nil, globallyUniqueId: nil, groupingKey: nil, threadId: Int64(topId.id), timestamp: now - minutes * 60, flags: [.Incoming], tags: [], globalTags: [], localTags: [], forwardInfo: nil, authorId: author, text: text, attributes: attributes, media: media[id] ?? []))
        }
        let _ = transaction.addMessages(messages, location: .Random)
        let thread = Delupivon(peerId: groupId, threadId: Int64(topId.id), channelMessageId: postId, isChannelPost: true, isForumPost: false, isMonoforumPost: false, maxMessage: gid(11), maxReadIncomingMessageId: gid(11), maxReadOutgoingMessageId: gid(11), unreadCount: 0, initialFilledHoles: IndexSet(integersIn: 1 ..< Int(Int32.max)), initialAnchor: .automatic, isNotAvailable: false)
        return TelenokDebugDiscussion(account: account, thread: thread, postId: postId, admins: [vera.id: (false, russian ? "модератор" : "moderator"), dima.id: (true, nil)])
    }
}

#endif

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
