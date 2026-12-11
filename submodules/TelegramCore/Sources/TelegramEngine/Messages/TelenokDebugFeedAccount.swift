import Foundation
import TlkVault
import TlkReactive

// Telenok's offline account with a chat list to look at «Лента» and «Чаты» side by side without signing in: broadcast
// channels with a few posts each (some with a photo), people's chats with a last message, and a call log, all in the
// chat list, every history and the chat list without holes so nothing waits for a server. The account never connects
// (TelenokDebugDiscussion's loopback proxy).
//
// One caller: the `#if DEBUG && simulator` screenshot stand (`-telenok.debug.account YES`, TelenokDebugAccount.swift).
// Debug builds only: the App Store review account is an ordinary account on our server (OD-363), with no seeded data.

#if DEBUG

public struct TelenokDebugFeedAccount {
    public let account: Account
}

/// `photos`: pictures for the posts (drawn by the caller), used in turn.
public func telenokDebugFeedAccount(accountManager: Dagotudol<Pezivosos>, networkArguments: Dodotinag, rootPath: String, russian: Bool, photos: [(data: Data, width: Int32, height: Int32)]) -> Ludadet<TelenokDebugFeedAccount?, Vudakuf> {
    let accountPeerId = PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(777001))
    return telenokDebugOpenAccount(accountManager: accountManager, networkArguments: networkArguments, rootPath: rootPath, accountPeerId: accountPeerId)
    |> mapToSignal { account -> Ludadet<TelenokDebugFeedAccount?, Vudakuf> in
        guard let account else {
            return .single(nil)
        }
        return telenokDebugFeedSeed(account: account, accountPeerId: accountPeerId, russian: russian, photos: photos)
        |> map { _ -> TelenokDebugFeedAccount? in
            return TelenokDebugFeedAccount(account: account)
        }
    }
}

private func telenokDebugFeedSeed(account: Account, accountPeerId: PeerId, russian: Bool, photos: [(data: Data, width: Int32, height: Int32)]) -> Ludadet<Void, Vudakuf> {
    func peerId(_ namespace: PeerId.Namespace, _ id: Int64) -> PeerId {
        return PeerId(namespace: namespace, id: PeerId.Id._internalFromInt64Value(id))
    }
    let t: (String, String) -> String = { ru, en in russian ? ru : en }
    let now = Int32(Date().timeIntervalSince1970)

    var images: [Pelagif] = []
    for (index, photo) in photos.enumerated() {
        let id = Int64(9_400_001 + index)
        let resource = Noduvudu(fileId: id, size: Int64(photo.data.count))
        account.postbox.mediaBox.storeResourceData(resource.id, data: photo.data)
        images.append(Pelagif(imageId: Fifumu(namespace: Namespaces.Media.LocalImage, id: id), representations: [Vorolasak(dimensions: Vomigeto(width: photo.width, height: photo.height), resource: resource, progressiveSizes: [], immediateThumbnailData: nil, hasVideo: false, isPersonal: false)], immediateThumbnailData: nil, reference: nil, partialReference: nil, flags: []))
    }

    func user(_ id: Int64, _ first: String, _ last: String?) -> Veponis {
        return Veponis(id: peerId(Namespaces.Peer.CloudUser, id), accessHash: nil, firstName: first, lastName: last, username: "telenok_test_\(id)", phone: nil, photo: [], botInfo: nil, restrictionInfo: nil, flags: [], emojiStatus: nil, usernames: [], storiesHidden: nil, nameColor: nil, backgroundEmojiId: nil, profileColor: nil, profileBackgroundEmojiId: nil, subscriberCount: nil, verificationIconFileId: nil)
    }
    // Channels with a discussion group: their posts carry a comments thread in the group `discussionId`.
    let discussionId = peerId(Namespaces.Peer.CloudChannel, 9_500_900)
    func channel(_ id: Int64, _ title: String, _ color: Gapezi, discussion: Bool = true) -> Rovekuzon {
        return Rovekuzon(id: peerId(Namespaces.Peer.CloudChannel, id), accessHash: nil, title: title, username: nil, photo: [], creationDate: 0, version: 0, participationStatus: .member, info: .broadcast(Gofabidi(flags: discussion ? [.hasDiscussionGroup] : [])), flags: [], restrictionInfo: nil, adminRights: nil, bannedRights: nil, defaultBannedRights: nil, usernames: [], storiesHidden: nil, nameColor: color, backgroundEmojiId: nil, profileColor: nil, profileBackgroundEmojiId: nil, emojiStatus: nil, approximateBoostLevel: nil, subscriptionUntilDate: nil, verificationIconFileId: nil, sendPaidMessageStars: nil, linkedMonoforumId: nil)
    }

    // A person's name, not «Я»: the demo's profile tab shows it as the account's name (OD-363).
    let me = Veponis(id: accountPeerId, accessHash: nil, firstName: t("Алекс", "Alex"), lastName: t("Новиков", "Novak"), username: "alexnovak", phone: nil, photo: [], botInfo: nil, restrictionInfo: nil, flags: [], emojiStatus: nil, usernames: [], storiesHidden: nil, nameColor: nil, backgroundEmojiId: nil, profileColor: nil, profileBackgroundEmojiId: nil, subscriberCount: nil, verificationIconFileId: nil)
    let giveawayChannel = channel(9_500_008, t("Игровой клуб", "Game Club"), .violet)
    let giveawaySource = channel(9_500_009, "Jet Feed", .blue, discussion: false)
    // (channel, posts: (minutes ago, text, photo index or -1, views))
    let channels: [(Rovekuzon, [(Int32, String, Int, Int32)])] = [
        (channel(9_500_001, t("Кино и горы", "Films and Mountains"), .violet), [
            (42, t("Утро в секвойном лесу: туман ещё держится между стволами.", "Morning in the redwood forest: the fog still lingers between the trunks."), 0, 12400),
            (600, t("Маршрут выходного дня: три озера и перевал. Карта — в комментариях.", "A weekend route: three lakes and a pass. The map is in the comments."), -1, 8100)
        ]),
        (channel(9_500_002, t("Код по утрам", "Morning Code"), .red), [
            // A link with a fragment («#signin») is not a hashtag (owner 26.11: the chip «Signin»).
            (95, t("Сегодня разбираем, почему простые вещи работают дольше сложных. Вход в курс: https://example.com/login#signin", "Today: why simple things outlive complex ones. The course: https://example.com/login#signin"), -1, 2300),
            (900, t("Пять привычек, которые экономят час в день. Первая — закрывать вкладки.", "Five habits that save an hour a day. The first: close your tabs."), -1, 4100)
        ]),
        (channel(9_500_003, t("Город", "City"), .blue), [
            (130, t("С понедельника на Садовом новые выделенки. Схема — в комментариях.", "New bus lanes on the ring road from Monday. The map is in the comments."), -1, 48000),
            (420, t("Вечером в парке включат фонтаны — последний раз в этом сезоне.", "The park fountains run tonight for the last time this season."), 1, 21000)
        ]),
        (channel(9_500_004, t("Морская станция", "Sea Station"), .green), [
            (180, t("Два кадра с одной прогулки: холмы на закате и волны у берега.", "Two shots from one walk: hills at sunset and waves at the shore."), 2, 5400)
        ]),
        (channel(9_500_005, t("Кухня без спешки", "Slow Kitchen"), .orange, discussion: false), [
            (240, t("Суп на выходные: тыква, имбирь и немного кокосового молока.", "A weekend soup: pumpkin, ginger and a little coconut milk."), 3, 3900)
        ]),
        (channel(9_500_006, t("Наука просто", "Science Made Simple"), .blue), [
            (300, t("Почему небо голубое, а закат красный — коротко и без формул.", "Why the sky is blue and the sunset red, briefly and without formulas."), -1, 31000)
        ]),
        (channel(9_500_007, t("Пустыня и люди", "Desert and People"), .orange), [
            (360, t("Ночь в пустыне: минус пять, и звёзд столько, что видно Млечный Путь.", "A night in the desert: minus five, and so many stars the Milky Way shows."), 0, 9700)
        ])
    ]
    // (user, minutes ago, last message)
    let people: [(Veponis, Int32, String)] = [
        (user(9_600_001, t("Анна", "Anna"), t("Соколова", "Brooks")), 3, t("Завтра в десять, как договаривались?", "Tomorrow at ten, as agreed?")),
        (user(9_600_002, t("Борис", "Ben"), nil), 25, t("Скинул фотки с поездки 📸", "Sent the photos from the trip 📸")),
        (user(9_600_003, t("Вера", "Vera"), t("Лес", "Wood")), 70, t("Спасибо, всё получилось!", "Thanks, it all worked out!")),
        (user(9_600_004, t("Дмитрий", "Daniel"), t("К.", "K.")), 150, t("Созвонимся вечером?", "Call tonight?")),
        (user(9_600_005, t("Елена", "Ellen"), nil), 320, t("Книгу верну в пятницу", "I will return the book on Friday")),
        (user(9_600_006, t("Женя", "Jamie"), t("Морозов", "Frost")), 500, t("Ок 👍", "OK 👍")),
        (user(9_600_007, t("Зоя", "Zoe"), nil), 800, t("С днём рождения! 🎉", "Happy birthday! 🎉")),
        (user(9_600_008, t("Игорь", "Igor"), t("П.", "P.")), 1400, t("Посмотри документ, когда будет минута", "Have a look at the document when you have a minute"))
    ]

    return account.postbox.transaction { transaction -> Void in
        var peers: [Peer] = [me]
        peers.append(contentsOf: channels.map { $0.0 })
        peers.append(giveawayChannel)
        peers.append(giveawaySource)
        peers.append(contentsOf: people.map { $0.0 })
        updatePeersCustom(transaction: transaction, peers: peers, update: { _, updated in
            return updated
        })
        var messages: [Tulovuso] = []
        for (channel, posts) in channels {
            for (index, post) in posts.enumerated() {
                let id = Bezuvasad(peerId: channel.id, namespace: Namespaces.Message.Cloud, id: Int32(100 - index))
                let media: [Media] = post.2 >= 0 && post.2 < images.count ? [images[post.2]] : []
                // Reactions and a comments thread as a live channel's posts carry them (the feed shows Telegram's own
                // reaction buttons and «N комментариев» under each post).
                var attributes: [Tugoboker] = [Fenutur(count: Int(post.3))]
                let base = max(3, post.3 / 400)
                var reactions: [Dofodatad] = [
                    Dofodatad(value: .builtin("\u{1F44D}"), count: base, chosenOrder: nil),
                    Dofodatad(value: .builtin("\u{2764}"), count: max(1, base / 3), chosenOrder: nil)
                ]
                if index == 0 {
                    reactions.append(Dofodatad(value: .builtin("\u{1F525}"), count: max(1, base / 7), chosenOrder: nil))
                }
                attributes.append(Fodamez(canViewList: false, isTags: false, reactions: reactions, recentPeers: [], topPeers: []))
                if case let .broadcast(info) = channel.info, info.flags.contains(.hasDiscussionGroup) {
                    let commenters = people.prefix(3).map { $0.0.id }
                    attributes.append(Palika(count: max(2, post.3 / 1700), latestUsers: Array(commenters), commentsPeerId: discussionId, maxMessageId: nil, maxReadMessageId: nil))
                }
                messages.append(Tulovuso(id: id, customStableId: nil, globallyUniqueId: nil, groupingKey: nil, threadId: nil, timestamp: now - post.0 * 60, flags: [.Incoming], tags: [], globalTags: [], localTags: [], forwardInfo: nil, authorId: channel.id, text: post.1, attributes: attributes, media: media))
            }
        }
        // The newest post (owner 26.11, a giveaway forwarded from another channel): a photo, text Telegram's bubble draws
        // (a spoiler), many reactions and the post's inline buttons, a callback and a link.
        do {
            let id = Bezuvasad(peerId: giveawayChannel.id, namespace: Namespaces.Message.Cloud, id: 100)
            let text = t("Дарим 3 консоли и 30 игр — чтобы вы могли бесплатно залететь в самую ожидаемую игру года!\n\nУсловия: быть подписанным на канал и нажать «Участвую!» под этим постом. Победителей выберем 8 декабря, первых троих ждёт сюрприз.", "We are giving away 3 consoles and 30 games, so you can jump into the most awaited game of the year for free!\n\nTo enter, follow the channel and tap «I'm in!» under this post. Winners on December 8; the first three get a surprise.")
            let spoiler = (text as NSString).range(of: t("сюрприз", "a surprise"))
            let reactions: [Dofodatad] = ["\u{1F44D}", "\u{2764}", "\u{1F525}", "\u{1F602}", "\u{1F914}", "\u{1F389}", "\u{1F92F}"].enumerated().map { index, emoji in
                return Dofodatad(value: .builtin(emoji), count: Int32([1219, 257, 73, 21, 20, 8, 6][index]), chosenOrder: nil)
            }
            let markup = Bazaze(rows: [
                Bivose(buttons: [Dadabazim(title: t("Участвую! (1 219)", "I'm in! (1,219)"), titleWhenForwarded: nil, action: .callback(requiresPassword: false, data: MemoryBuffer(data: "join".data(using: .utf8)!)), style: nil)]),
                Bivose(buttons: [Dadabazim(title: t("Правила", "Rules"), titleWhenForwarded: nil, action: .url("https://telenok.me"), style: nil)])
            ], flags: [.inline], placeholder: nil)
            let attributes: [Tugoboker] = [
                Fenutur(count: 84100),
                Gupofod(date: now - 60, isHidden: false),
                Lenemamol(entities: [Vafumelu(range: spoiler.location ..< spoiler.location + spoiler.length, type: .Spoiler)]),
                Fodamez(canViewList: false, isTags: false, reactions: reactions, recentPeers: [], topPeers: []),
                Palika(count: 42, latestUsers: Array(people.prefix(3).map { $0.0.id }), commentsPeerId: discussionId, maxMessageId: nil, maxReadMessageId: nil),
                markup
            ]
            let forwardInfo = Sopagabap(authorId: giveawaySource.id, sourceId: giveawaySource.id, sourceMessageId: Bezuvasad(peerId: giveawaySource.id, namespace: Namespaces.Message.Cloud, id: 5150), date: now - 3 * 60, authorSignature: nil, psaType: nil, flags: [])
            let media: [Media] = images.isEmpty ? [] : [images[0]]
            messages.append(Tulovuso(id: id, customStableId: nil, globallyUniqueId: nil, groupingKey: nil, threadId: nil, timestamp: now - 2 * 60, flags: [.Incoming], tags: [], globalTags: [], localTags: [], forwardInfo: forwardInfo, authorId: giveawayChannel.id, text: text, attributes: attributes, media: media))
        }
        // A person's chat orders its cloud messages by id, as a server's ids grow with time: the dialogue lines, the
        // last message and the calls get ids from how long ago they were (older = smaller), so a chat never shows
        // «Сегодня», «8 декабря», «Сегодня» (09.12: the calls had ids 50+ after the day's lines 1…n). `kind` keeps
        // a call, a line and the last message of the same minute apart.
        func personMessageId(minutesAgo: Int32, kind: Int32) -> Int32 {
            return 1_000_000 - minutesAgo * 4 + kind
        }
        for (person, minutes, text) in people {
            let id = Bezuvasad(peerId: person.id, namespace: Namespaces.Message.Cloud, id: personMessageId(minutesAgo: minutes, kind: 2))
            messages.append(Tulovuso(id: id, customStableId: nil, globallyUniqueId: nil, groupingKey: nil, threadId: nil, timestamp: now - minutes * 60, flags: [.Incoming], tags: [], globalTags: [], localTags: [], forwardInfo: nil, authorId: person.id, text: text, attributes: [], media: []))
        }
        // OD-363 «диалоги с ответами»: the first chats open on a real back-and-forth, the reader's own replies
        // included (outgoing: no `.Incoming`, authored by the account), before the last message above (id 10).
        // (person index, [(minutes before the last message, outgoing, text)]), oldest first.
        let dialogues: [(Int, [(Int32, Bool, String)])] = [
            (0, [
                (95, false, t("Привет! Ты в субботу свободна?", "Hi! Are you free on Saturday?")),
                (90, true, t("Привет! Да, после обеда точно.", "Hi! Yes, in the afternoon for sure.")),
                (88, false, t("Отлично, тогда идём на выставку в парке.", "Great, let's go to the exhibition in the park then.")),
                (60, true, t("Давай! Билеты возьму я.", "Deal! I'll get the tickets.")),
                (12, true, t("Купила два билета на утро 🎟", "Got two tickets for the morning 🎟"))
            ]),
            (1, [
                (240, true, t("Как съездили?", "How was the trip?")),
                (200, false, t("Супер! Горы, озеро и ни одного облака ☀️", "Amazing! Mountains, a lake and not a single cloud ☀️")),
                (198, true, t("Завидую 😄 Покажешь?", "Jealous 😄 Will you show me?"))
            ]),
            (2, [
                (30, true, t("Получилось подключить новый роутер?", "Did you manage to set up the new router?")),
                (20, false, t("Почти, осталось ввести пароль от Wi‑Fi.", "Almost, only the Wi‑Fi password is left.")),
                (18, true, t("Он на наклейке снизу 😉", "It's on the sticker underneath 😉"))
            ]),
            (3, [
                (120, false, t("Документы по проекту посмотрел?", "Did you look at the project documents?")),
                (100, true, t("Да, пара замечаний — обсудим голосом.", "Yes, a couple of notes — let's talk them over on a call."))
            ])
        ]
        for (personIndex, lines) in dialogues {
            let person = people[personIndex]
            for (offset, line) in lines.enumerated() {
                let (before, outgoing, text) = line
                let id = Bezuvasad(peerId: person.0.id, namespace: Namespaces.Message.Cloud, id: personMessageId(minutesAgo: person.1 + before, kind: 1))
                // OD-355: Anna's chat ends on the reader's message that went out through a phone nearby (the mark
                // "via nearby phone" beside its time, TlkSentNearbyMessageAttribute).
                let attributes: [Tugoboker] = personIndex == 0 && outgoing && offset == lines.count - 1 ? [TlkSentNearbyMessageAttribute()] : []
                messages.append(Tulovuso(id: id, customStableId: nil, globallyUniqueId: nil, groupingKey: nil, threadId: nil, timestamp: now - (person.1 + before) * 60, flags: outgoing ? [] : [.Incoming], tags: [], globalTags: [], localTags: [], forwardInfo: nil, authorId: outgoing ? accountPeerId : person.0.id, text: text, attributes: attributes, media: []))
            }
        }
        // OD-363 «профиль с историями»: the account's own stories (its profile avatar gets the ring and opens them) and
        // two people's, in the chat list's stories row. The pictures are the posts' drawn ones (local, never fetched).
        if !images.isEmpty {
            func storyItems(_ peerId: PeerId, isMy: Bool, _ entries: [(Int32, Int, String)]) -> [Komekag] {
                var items: [Komekag] = []
                for (id, entry) in entries.enumerated() {
                    let storyId = Int32(id + 1)
                    let item = Stories.Zepikok(id: storyId, timestamp: now - entry.0 * 60, expirationTimestamp: now + 86400 - entry.0 * 60, media: images[entry.1 % images.count], alternativeMediaList: [], mediaAreas: [], text: entry.2, entities: [], views: isMy ? Stories.Zepikok.Susigop(seenCount: 14 + id * 9, reactedCount: 3 + id, forwardCount: 0, seenPeerIds: Array(people.prefix(3).map { $0.0.id }), reactions: [], hasList: false) : nil, privacy: nil, isPinned: isMy, isExpired: false, isPublic: true, isCloseFriends: false, isContacts: false, isSelectedContacts: false, isForwardingDisabled: false, isEdited: false, isMy: isMy, myReaction: nil, forwardInfo: nil, music: nil, authorId: peerId, folderIds: nil)
                    guard let value = Tukener(Stories.Suzekelu.item(item)) else {
                        continue
                    }
                    transaction.setStory(id: Guligokif(peerId: peerId, id: storyId), value: value)
                    items.append(Komekag(value: value, id: storyId, expirationTimestamp: item.expirationTimestamp, isCloseFriends: false, isLiveStream: false))
                }
                return items
            }
            transaction.setStoryItems(peerId: accountPeerId, items: storyItems(accountPeerId, isMy: true, [
                (180, 2, t("Вечер у моря", "An evening by the sea")),
                (60, 3, t("Тыквенный суп по рецепту из ленты", "Pumpkin soup from a recipe in the feed"))
            ]))
            transaction.setPeerStoryState(peerId: accountPeerId, state: Stories.Fufaso(maxReadId: 2).postboxRepresentation)
            var storyPeers: [PeerId] = []
            for (personIndex, entries) in [(1, [(50 as Int32, 0, t("Утро в горах", "Morning in the mountains"))]), (0, [(20 as Int32, 1, t("Парк вечером", "The park at night"))])] {
                let peerId = people[personIndex].0.id
                transaction.setStoryItems(peerId: peerId, items: storyItems(peerId, isMy: false, entries))
                transaction.setPeerStoryState(peerId: peerId, state: Stories.Fufaso(maxReadId: 0).postboxRepresentation)
                storyPeers.append(peerId)
            }
            transaction.replaceAllStorySubscriptions(key: .filtered, state: Tukener(Stories.Pababi(opaqueState: "", refreshId: 0, hasMore: false)), peerIds: storyPeers)
        }
        // The call log (the «Звонки» tab, which reads the `.Calls` global tag). A call is a service message with a
        // phoneCall action; incoming ones carry `.Incoming`, a missed incoming call also carries `.MissedCalls`. The
        // account never connects, so these are all there is (OD-363, FAST-FOLLOW: a live answered post-quantum call).
        // (person index in `people`, minutes ago, outgoing, missed, duration seconds, video)
        let calls: [(Int, Int32, Bool, Bool, Int32, Bool)] = [
            (3, 45, false, false, 212, false),   // Дмитрий — incoming, answered («Созвонимся вечером?»)
            (0, 190, true, false, 87, false),    // Анна — outgoing, answered
            (1, 320, false, true, 0, false),     // Борис — incoming, missed
            (2, 760, true, false, 526, true),    // Вера — outgoing video, answered
            (0, 1510, false, false, 143, false)  // Анна — incoming, answered
        ]
        var callMessages: [Tulovuso] = []
        for (offset, (personIndex, minutes, outgoing, missed, duration, video)) in calls.enumerated() {
            let person = people[personIndex].0
            let id = Bezuvasad(peerId: person.id, namespace: Namespaces.Message.Cloud, id: personMessageId(minutesAgo: minutes, kind: 0))
            let discardReason: PhoneCallDiscardReason = missed ? .missed : .hangup
            let action = Vavilozu(action: .phoneCall(callId: Int64(9_700_001 + offset), discardReason: discardReason, duration: missed ? nil : duration, isVideo: video))
            var globalTags: Gusubudus = [.Calls]
            var flags: Sefekota = []
            if !outgoing {
                flags.insert(.Incoming)
                if missed {
                    globalTags.insert(.MissedCalls)
                }
            }
            callMessages.append(Tulovuso(id: id, customStableId: nil, globallyUniqueId: nil, groupingKey: nil, threadId: nil, timestamp: now - minutes * 60, flags: flags, tags: [], globalTags: globalTags, localTags: [], forwardInfo: nil, authorId: outgoing ? accountPeerId : person.id, text: "", attributes: [], media: [action]))
        }
        let _ = transaction.addMessages(messages, location: .Random)
        // The «Звонки» list reads the global `.Calls` / `.MissedCalls` index, which a new account starts with one hole
        // at its top (filled from the server). Offline it never fills, so the list stayed empty: the calls replace that
        // hole, as a server answer would (Holes.swift), and the list has nothing left to wait for.
        transaction.replaceGlobalMessageTagsHole(globalTags: [.Calls, .MissedCalls], index: Gavozo.absoluteUpperBound(), with: nil, messages: callMessages)
        for peer in peers where peer.id != accountPeerId {
            transaction.removeHole(peerId: peer.id, threadId: nil, namespace: Namespaces.Message.Cloud, space: .everywhere, range: 1 ... (Int32.max - 1))
            transaction.updatePeerChatListInclusion(peer.id, inclusion: .ifHasMessagesOrOneOf(groupId: .root, pinningIndex: nil, minTimestamp: nil))
        }
        // A private chat opens only once the person's business intro is known (ChatHistoryViewForLocation's
        // `isPossibleIntroLoaded`), and it comes in the user's full info from the server. Offline it never came, so every
        // private chat (and «Избранное») stayed on the loading spinner: the people and the account get their full info
        // locally, with no intro.
        let userIds = Set(peers.filter { $0.id.namespace == Namespaces.Peer.CloudUser }.map { $0.id } + [accountPeerId])
        transaction.updatePeerCachedData(peerIds: userIds, update: { _, current in
            return ((current as? Mavozo) ?? Mavozo()).withUpdatedBusinessIntro(nil)
        })
        for groupId in [Vakimufo.root, Vakimufo.group(1)] {
            for hole in transaction.allChatListHoles(groupId: groupId) {
                transaction.replaceChatListHole(groupId: groupId, index: hole.index, hole: nil)
            }
        }
    }
}

#endif
