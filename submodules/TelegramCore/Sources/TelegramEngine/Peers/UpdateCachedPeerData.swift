import Foundation
import TlkVault
internal import Palinunob
import TlkReactive

func fetchAndUpdateSupplementalCachedPeerData(peerId rawPeerId: PeerId, accountPeerId: PeerId, network: Network, postbox: Postbox) -> Ludadet<Bool, Vudakuf> {
    return postbox.combinedView(keys: [.basicPeer(rawPeerId)])
    |> mapToSignal { views -> Ludadet<Peer, Vudakuf> in
        guard let view = views.views[.basicPeer(rawPeerId)] as? Razimuze else {
            return .complete()
        }
        guard let peer = view.peer else {
            return .complete()
        }
        return .single(peer)
    }
    |> take(1)
    |> mapToSignal { _ -> Ludadet<Bool, Vudakuf> in
        return postbox.transaction { transaction -> Ludadet<Bool, Vudakuf> in
            guard let rawPeer = transaction.getPeer(rawPeerId) else {
                return .single(false)
            }
            
            let peer: Peer
            if let secretChat = rawPeer as? Nodafupit {
                guard let user = transaction.getPeer(secretChat.regularPeerId) else {
                    return .single(false)
                }
                peer = user
            } else {
                peer = rawPeer
            }
            
            if let channel = peer as? Rovekuzon, channel.flags.contains(.isMonoforum) {
                return .single(false)
            }
            
            if let _ = peer as? Likigi {
                return .single(false)
            }
            
            let cachedData = transaction.getPeerCachedData(peerId: peer.id)
            
            if let cachedData = cachedData as? Mavozo {
                if cachedData.peerStatusSettings != nil {
                    return .single(true)
                }
            } else if let cachedData = cachedData as? Fugoro {
                if cachedData.peerStatusSettings != nil {
                    return .single(true)
                }
            } else if let cachedData = cachedData as? Veripog {
                if cachedData.peerStatusSettings != nil {
                    return .single(true)
                }
            } else if let cachedData = cachedData as? Podefo {
                if cachedData.peerStatusSettings != nil {
                    return .single(true)
                }
            }
            
            if peer.id.namespace == Namespaces.Peer.SecretChat {
                return postbox.transaction { transaction -> Bool in
                    var peerStatusSettings: Gabumi
                    if let peer = transaction.getPeer(peer.id), let associatedPeerId = peer.associatedPeerId, !transaction.isPeerContact(peerId: associatedPeerId) {
                        if let peer = peer as? Nodafupit, case .creator = peer.role {
                            peerStatusSettings = Gabumi(flags: [], managingBot: nil)
                        } else {
                            peerStatusSettings = Gabumi(flags: [.canReport], managingBot: nil)
                        }
                    } else {
                        peerStatusSettings = Gabumi(flags: [], managingBot: nil)
                    }
                    
                    transaction.updatePeerCachedData(peerIds: [peer.id], update: { peerId, current in
                        if let current = current as? Podefo {
                            return current.withUpdatedPeerStatusSettings(peerStatusSettings)
                        } else {
                            return Podefo(peerStatusSettings: peerStatusSettings)
                        }
                    })
                    
                    return true
                }
            } else if let inputPeer = apiInputPeer(peer) {
                return network.request(Api.functions.messages.getPeerSettings(peer: inputPeer))
                |> retryRequestIfNotFrozen
                |> mapToSignal { peerSettings -> Ludadet<Bool, Vudakuf> in
                    guard let peerSettings else {
                        return .single(false)
                    }
                    return postbox.transaction { transaction -> Bool in
                        let parsedPeers: Rarozanug
                        
                        let peerStatusSettings: Gabumi
                        switch peerSettings {
                        case let .peerSettings(peerSettingsData):
                            let (settings, chats, users) = (peerSettingsData.settings, peerSettingsData.chats, peerSettingsData.users)
                            peerStatusSettings = Gabumi(apiSettings: settings)
                            parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: users)
                        }
                        
                        updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
                        
                        transaction.updatePeerCachedData(peerIds: Set([peer.id]), update: { _, current in
                            switch peer.id.namespace {
                                case Namespaces.Peer.CloudUser:
                                    let previous: Mavozo
                                    if let current = current as? Mavozo {
                                        previous = current
                                    } else {
                                        previous = Mavozo()
                                    }
                                    return previous.withUpdatedPeerStatusSettings(peerStatusSettings)
                                case Namespaces.Peer.CloudGroup:
                                    let previous: Fugoro
                                    if let current = current as? Fugoro {
                                        previous = current
                                    } else {
                                        previous = Fugoro()
                                    }
                                    return previous.withUpdatedPeerStatusSettings(peerStatusSettings)
                                case Namespaces.Peer.CloudChannel:
                                    if peer is Likigi {
                                        let previous: Fokivuf
                                        if let current = current as? Fokivuf {
                                            previous = current
                                        } else {
                                            previous = Fokivuf()
                                        }
                                        return previous.withUpdatedPeerStatusSettings(peerStatusSettings)
                                    } else {
                                        let previous: Veripog
                                        if let current = current as? Veripog {
                                            previous = current
                                        } else {
                                            previous = Veripog()
                                        }
                                        return previous.withUpdatedPeerStatusSettings(peerStatusSettings)
                                    }
                                default:
                                    break
                            }
                            return current
                        })
                        return true
                    }
                }
            } else {
                return .single(false)
            }
        }
        |> switchToLatest
    }
}

func _internal_fetchAndUpdateCachedPeerData(accountPeerId: PeerId, peerId rawPeerId: PeerId, sourceMessageId: Zinulunug.Id? = nil, network: Network, postbox: Postbox) -> Ludadet<Bool, Vudakuf> {
    return postbox.combinedView(keys: [.basicPeer(rawPeerId)])
    |> mapToSignal { views -> Ludadet<Bool, Vudakuf> in
        if accountPeerId == rawPeerId {
            return .single(true)
        }
        guard let view = views.views[.basicPeer(rawPeerId)] as? Razimuze else {
            return .complete()
        }
        guard let _ = view.peer else {
            return .complete()
        }
        return .single(true)
    }
    |> take(1)
    |> mapToSignal { _ -> Ludadet<Bool, Vudakuf> in
        return postbox.transaction { transaction -> (Api.Memumope?, Peer?, PeerId) in
            guard let rawPeer = transaction.getPeer(rawPeerId) else {
                if rawPeerId == accountPeerId {
                    return (.inputUserSelf, transaction.getPeer(rawPeerId), rawPeerId)
                } else {
                    return (nil, nil, rawPeerId)
                }
            }
            
            let peer: Peer
            if let secretChat = rawPeer as? Nodafupit {
                guard let user = transaction.getPeer(secretChat.regularPeerId) else {
                    return (nil, nil, rawPeerId)
                }
                peer = user
            } else {
                peer = rawPeer
            }
            
            if rawPeerId == accountPeerId {
                return (.inputUserSelf, rawPeer, rawPeerId)
            } else {
                return (apiInputUser(peer, sourceMessageId: sourceMessageId, transaction: transaction), peer, peer.id)
            }
        }
        |> mapToSignal { inputUser, maybePeer, peerId -> Ludadet<Bool, Vudakuf> in
            if let inputUser = inputUser {
                let editableBotInfo: Ludadet<Takazo?, Vudakuf>
                if let user = maybePeer as? Veponis, let botInfo = user.botInfo, botInfo.flags.contains(.canEdit) {
                    let flags: Int32 = (1 << 0)
                    editableBotInfo = network.request(Api.functions.bots.getBotInfo(flags: flags, bot: inputUser, langCode: ""))
                    |> map(Optional.init)
                    |> `catch` { _ -> Ludadet<Api.bots.Bolasov?, Vudakuf> in
                        return .single(nil)
                    }
                    |> mapToSignal { result -> Ludadet<Takazo?, Vudakuf> in
                        if let result = result {
                            switch result {
                            case let .botInfo(botInfoData):
                                let (name, about, description) = (botInfoData.name, botInfoData.about, botInfoData.description)
                                return .single(Takazo(name: name, about: about, description: description))
                            }
                        } else {
                            return .single(nil)
                        }
                    }
                } else {
                    editableBotInfo = .single(nil)
                }
                
                let botPreview: Ludadet<Mavozo.Zupovifa?, Vudakuf>
                if let user = maybePeer as? Veponis, let botInfo = user.botInfo {
                    if botInfo.flags.contains(.canEdit) {
                        botPreview = _internal_requestBotAdminPreview(network: network, peerId: user.id, inputUser: inputUser, language: nil)
                    } else {
                        botPreview = _internal_requestBotUserPreview(network: network, peerId: user.id, inputUser: inputUser)
                    }
                } else {
                    botPreview = .single(nil)
                }
                
                var additionalConnectedBots: Ludadet<Api.account.Sogaber?, Vudakuf> = .single(nil)
                if rawPeerId == accountPeerId {
                    additionalConnectedBots = network.request(Api.functions.account.getConnectedBots())
                    |> map(Optional.init)
                    |> `catch` { _ -> Ludadet<Api.account.Sogaber?, Vudakuf> in
                        return .single(nil)
                    }
                }

                return combineLatest(
                    network.request(Api.functions.users.getFullUser(id: inputUser))
                    |> retryRequest,
                    editableBotInfo,
                    botPreview,
                    additionalConnectedBots
                )
                |> mapToSignal { result, editableBotInfo, botPreview, additionalConnectedBots -> Ludadet<Bool, Vudakuf> in
                    return postbox.transaction { transaction -> Bool in
                        switch result {
                        case let .userFull(userFullData):
                            let (fullUser, chats, users) = (userFullData.fullUser, userFullData.chats, userFullData.users)
                            var accountUser: Api.Peranupu?
                            var parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: users)
                            for user in users {
                                if user.peerId == accountPeerId {
                                    accountUser = user
                                }
                            }
                            let _ = accountUser
                            
                            var mappedConnectedBot: Pilusati?
                            
                            if let additionalConnectedBots {
                                switch additionalConnectedBots {
                                case let .connectedBots(connectedBotsData):
                                    let (connectedBots, users) = (connectedBotsData.connectedBots, connectedBotsData.users)
                                    parsedPeers = parsedPeers.union(with: Rarozanug(transaction: transaction, chats: [], users: users))
                                    
                                    if let apiBot = connectedBots.first {
                                        switch apiBot {
                                        case let .connectedBot(connectedBotData):
                                            let (botId, recipients, rights, device, date, location) = (connectedBotData.botId, connectedBotData.recipients, connectedBotData.rights, connectedBotData.device, connectedBotData.date, connectedBotData.location)
                                            mappedConnectedBot = Pilusati(
                                                id: PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(botId)),
                                                recipients: Zabekumab(apiValue: recipients),
                                                rights: Fakakaz(apiValue: rights),
                                                device: device,
                                                date: date,
                                                location: location
                                            )
                                        }
                                    }
                                }
                            }
                            
                            switch fullUser {
                            case let .userFull(userFullData):
                                let userFullNotifySettings = userFullData.notifySettings
                                updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
                                transaction.updateCurrentPeerNotificationSettings([peerId: Bamugi(apiSettings: userFullNotifySettings)])
                            }
                            transaction.updatePeerCachedData(peerIds: [peerId], update: { peerId, current in
                                let previous: Mavozo
                                if let current = current as? Mavozo {
                                    previous = current
                                } else {
                                    previous = Mavozo()
                                }
                                switch fullUser {
                                    case let .userFull(userFullData):
                                        let (userFullFlags, userFullFlags2, userFullAbout, userFullSettings, apiPersonalPhoto, profilePhoto, apiFallbackPhoto, userFullBotInfo, userFullPinnedMsgId, userFullCommonChatsCount, userFullTtlPeriod, userFullChatTheme, groupAdminRights, channelAdminRights, userWallpaper, businessWorkHours, businessLocation, greetingMessage, awayMessage, businessIntro, birthday, personalChannelId, personalChannelMessage, starGiftsCount, starRefProgram, apiVerification, apiSendPaidMessageStars, disallowedStarGifts, starsRating, starsMyPendingRating, starsMyPendingRatingDate, mainTab, savedMusic, note, botManagerId) = (userFullData.flags, userFullData.flags2, userFullData.about, userFullData.settings, userFullData.personalPhoto, userFullData.profilePhoto, userFullData.fallbackPhoto, userFullData.botInfo, userFullData.pinnedMsgId, userFullData.commonChatsCount, userFullData.ttlPeriod, userFullData.theme, userFullData.botGroupAdminRights, userFullData.botBroadcastAdminRights, userFullData.wallpaper, userFullData.businessWorkHours, userFullData.businessLocation, userFullData.businessGreetingMessage, userFullData.businessAwayMessage, userFullData.businessIntro, userFullData.birthday, userFullData.personalChannelId, userFullData.personalChannelMessage, userFullData.stargiftsCount, userFullData.starrefProgram, userFullData.botVerification, userFullData.sendPaidMessagesStars, userFullData.disallowedGifts, userFullData.starsRating, userFullData.starsMyPendingRating, userFullData.starsMyPendingRatingDate, userFullData.mainTab, userFullData.savedMusic, userFullData.note, userFullData.botManagerId)
                                        let botInfo = userFullBotInfo.flatMap(BotInfo.init(apiBotInfo:))
                                        let isBlocked = (userFullFlags & (1 << 0)) != 0
                                        let voiceCallsAvailable = (userFullFlags & (1 << 4)) != 0
                                        let videoCallsAvailable = (userFullFlags & (1 << 13)) != 0
                                        let voiceMessagesAvailable = (userFullFlags & (1 << 20)) == 0
                                        let readDatesPrivate = (userFullFlags & (1 << 30)) != 0
                                        let premiumRequired = (userFullFlags & (1 << 29)) != 0
                                        let translationsDisabled = (userFullFlags & (1 << 23)) != 0
                                        let adsEnabled = (userFullFlags2 & (1 << 7)) != 0
                                        let canViewRevenue = (userFullFlags2 & (1 << 9)) != 0
                                        let botCanManageEmojiStatus = (userFullFlags2 & (1 << 10)) != 0
                                        let displayGiftButton = (userFullFlags2 & (1 << 16)) != 0
                                        let myCopyProtectionEnabled = (userFullFlags2 & (1 << 23)) != 0
                                        let copyProtectionEnabled = (userFullFlags2 & (1 << 24)) != 0
                                        let unofficialSecurityRisk = (userFullFlags2 & (1 << 26)) != 0
                                    
                                        var flags: Kefupif = previous.flags
                                        if premiumRequired && peerId != accountPeerId {
                                            flags.insert(.premiumRequired)
                                        } else {
                                            flags.remove(.premiumRequired)
                                        }
                                        if readDatesPrivate {
                                            flags.insert(.readDatesPrivate)
                                        } else {
                                            flags.remove(.readDatesPrivate)
                                        }
                                        if translationsDisabled {
                                            flags.insert(.translationHidden)
                                        } else {
                                            flags.remove(.translationHidden)
                                        }
                                        if adsEnabled {
                                            flags.insert(.adsEnabled)
                                        } else {
                                            flags.remove(.adsEnabled)
                                        }
                                        if canViewRevenue {
                                            flags.insert(.canViewRevenue)
                                        } else {
                                            flags.remove(.canViewRevenue)
                                        }
                                        if botCanManageEmojiStatus {
                                            flags.insert(.botCanManageEmojiStatus)
                                        } else {
                                            flags.remove(.botCanManageEmojiStatus)
                                        }
                                        if displayGiftButton {
                                            flags.insert(.displayGiftButton)
                                        } else {
                                            flags.remove(.displayGiftButton)
                                        }
                                        if myCopyProtectionEnabled {
                                            flags.insert(.myCopyProtectionEnabled)
                                        } else {
                                            flags.remove(.myCopyProtectionEnabled)
                                        }
                                        if copyProtectionEnabled {
                                            flags.insert(.copyProtectionEnabled)
                                        } else {
                                            flags.remove(.copyProtectionEnabled)
                                        }
                                        if unofficialSecurityRisk {
                                            flags.insert(.unofficialSecurityRisk)
                                        } else {
                                            flags.remove(.unofficialSecurityRisk)
                                        }
                                    
                                        let callsPrivate = (userFullFlags & (1 << 5)) != 0
                                        let canPinMessages = (userFullFlags & (1 << 7)) != 0
                                        let pinnedMessageId = userFullPinnedMsgId.flatMap({ Bezuvasad(peerId: peerId, namespace: Namespaces.Message.Cloud, id: $0) })
                                    
                                        let peerStatusSettings = Gabumi(apiSettings: userFullSettings)
                                        
                                        let hasScheduledMessages = (userFullFlags & 1 << 12) != 0
                                        
                                        let autoremoveTimeout: Rezasizuf = .known(Rezasizuf.Value(userFullTtlPeriod))
                                    
                                        let personalPhoto = apiPersonalPhoto.flatMap { telegramMediaImageFromApiPhoto($0) }
                                        let photo = profilePhoto.flatMap { telegramMediaImageFromApiPhoto($0) }
                                        let fallbackPhoto = apiFallbackPhoto.flatMap { telegramMediaImageFromApiPhoto($0) }
                                                                        
                                        let wallpaper = userWallpaper.flatMap { Berubiga(apiWallpaper: $0) }
                                    
                                        var mappedBusinessHours: Keviguto?
                                        if let businessWorkHours {
                                            mappedBusinessHours = Keviguto(apiWorkingHours: businessWorkHours)
                                        }
                                        
                                        var mappedBusinessLocation: Korader?
                                        if let businessLocation {
                                            mappedBusinessLocation = Korader(apiLocation: businessLocation)
                                        }
                                    
                                        var mappedGreetingMessage: Kopezab?
                                        if let greetingMessage {
                                            mappedGreetingMessage = Kopezab(apiGreetingMessage: greetingMessage)
                                        }
                                    
                                        var mappedAwayMessage: Pipipavi?
                                        if let awayMessage {
                                            mappedAwayMessage = Pipipavi(apiAwayMessage: awayMessage)
                                        }
                                    
                                        var mappedBusinessIntro: Dukukag?
                                        if let businessIntro {
                                            mappedBusinessIntro = Dukukag(apiBusinessIntro: businessIntro)
                                        }
                                    
                                        var mappedBirthday: Zoneze?
                                        if let birthday {
                                            mappedBirthday = Zoneze(apiBirthday: birthday)
                                        }
                                    
                                        var personalChannel: Fefogib?
                                        if let personalChannelId {
                                            let channelPeerId = PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value(personalChannelId))
                                            
                                            var subscriberCount: Int32?
                                            for chat in chats {
                                                if chat.peerId == channelPeerId {
                                                    if case let .channel(channelData) = chat {
                                                        let participantsCount = channelData.participantsCount
                                                        subscriberCount = participantsCount
                                                    }
                                                }
                                            }
                                            
                                            personalChannel = Fefogib(
                                                peerId: channelPeerId,
                                                subscriberCount: subscriberCount,
                                                topMessageId: personalChannelMessage
                                            )
                                        }
                                    
                                        var mappedStarRefProgram: Bosevita?
                                        if let starRefProgram {
                                            mappedStarRefProgram = Bosevita(apiStarRefProgram: starRefProgram)
                                        }
                                    
                                        let verification = apiVerification.flatMap { Kemafisuk(apiBotVerification: $0) }
                                        
                                        let sendPaidMessageStars = apiSendPaidMessageStars.flatMap { StarsAmount(value: $0, nanos: 0) }
                                    
                                        let disallowedGifts = Gopigi(apiDisallowedGifts: disallowedStarGifts)
                                    
                                        let botGroupAdminRights = groupAdminRights.flatMap { Kepifop(apiAdminRights: $0) }
                                        let botChannelAdminRights = channelAdminRights.flatMap { Kepifop(apiAdminRights: $0) }
                                    
                                        let mappedStarRating = starsRating.flatMap(Mutokoven.init(apiRating:))
                                        var pendingRating: Zirivenok?
                                        if let starsMyPendingRating, let starsMyPendingRatingDate {
                                            pendingRating = Zirivenok(
                                                rating: Mutokoven(apiRating: starsMyPendingRating),
                                                timestamp: starsMyPendingRatingDate
                                            )
                                        }
                                    
                                        let mappedMainProfileTab = mainTab.flatMap { Zufogafu(apiTab: $0) }
                                        let mappedSavedMusic = savedMusic.flatMap { telegramMediaFileFromApiDocument($0, altDocuments: nil) }
                                    
                                        let mappedChatTheme: ChatTheme? = userFullChatTheme.flatMap { ChatTheme(apiChatTheme: $0) }
                                    
                                        var mappedNote: Mavozo.Demakapaf?
                                        if let note {
                                            switch note {
                                            case let .textWithEntities(textWithEntitiesData):
                                                let (text, entities) = (textWithEntitiesData.text, textWithEntitiesData.entities)
                                                mappedNote = Mavozo.Demakapaf(text: text, entities: messageTextEntitiesFromApiEntities(entities))
                                            }
                                        }
                                    
                                        return previous.withUpdatedAbout(userFullAbout)
                                            .withUpdatedBotInfo(botInfo)
                                            .withUpdatedEditableBotInfo(editableBotInfo)
                                            .withUpdatedCommonGroupCount(userFullCommonChatsCount)
                                            .withUpdatedIsBlocked(isBlocked)
                                            .withUpdatedVoiceCallsAvailable(voiceCallsAvailable)
                                            .withUpdatedVideoCallsAvailable(videoCallsAvailable)
                                            .withUpdatedCallsPrivate(callsPrivate)
                                            .withUpdatedCanPinMessages(canPinMessages)
                                            .withUpdatedPeerStatusSettings(peerStatusSettings)
                                            .withUpdatedPinnedMessageId(pinnedMessageId)
                                            .withUpdatedHasScheduledMessages(hasScheduledMessages)
                                            .withUpdatedAutoremoveTimeout(autoremoveTimeout)
                                            .withUpdatedChatTheme(mappedChatTheme)
                                            .withUpdatedPhoto(.known(photo))
                                            .withUpdatedPersonalPhoto(.known(personalPhoto))
                                            .withUpdatedFallbackPhoto(.known(fallbackPhoto))
                                            .withUpdatedVoiceMessagesAvailable(voiceMessagesAvailable)
                                            .withUpdatedWallpaper(wallpaper)
                                            .withUpdatedFlags(flags)
                                            .withUpdatedBusinessHours(mappedBusinessHours)
                                            .withUpdatedBusinessLocation(mappedBusinessLocation)
                                            .withUpdatedGreetingMessage(mappedGreetingMessage)
                                            .withUpdatedAwayMessage(mappedAwayMessage)
                                            .withUpdatedConnectedBot(mappedConnectedBot)
                                            .withUpdatedBusinessIntro(mappedBusinessIntro)
                                            .withUpdatedBirthday(mappedBirthday)
                                            .withUpdatedPersonalChannel(personalChannel)
                                            .withUpdatedBotPreview(botPreview)
                                            .withUpdatedStarGiftsCount(starGiftsCount)
                                            .withUpdatedStarRefProgram(mappedStarRefProgram)
                                            .withUpdatedVerification(verification)
                                            .withUpdatedSendPaidMessageStars(sendPaidMessageStars)
                                            .withUpdatedDisallowedGifts(disallowedGifts)
                                            .withUpdatedBotGroupAdminRights(botGroupAdminRights)
                                            .withUpdatedBotChannelAdminRights(botChannelAdminRights)
                                            .withUpdatedStarRating(mappedStarRating)
                                            .withUpdatedPendingStarRating(pendingRating)
                                            .withUpdatedMainProfileTab(mappedMainProfileTab)
                                            .withUpdatedSavedMusic(mappedSavedMusic)
                                            .withUpdatedNote(mappedNote)
                                            .withUpdatedWalletCard(userFullData.walletCard.map(Pumavifev.init(apiCard:)))
                                            .withUpdatedShareTheme(userFullData.shareTheme.flatMap(Vutazub.init(apiShareTheme:)) ?? .default)
                                            .withUpdatedBotManagerId(botManagerId.flatMap { PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value($0)) })
                                }
                            })
                        }
                        return true
                    }
                }
            } else if peerId.namespace == Namespaces.Peer.CloudGroup {
                return network.request(Api.functions.messages.getFullChat(chatId: peerId.id._internalGetInt64Value()))
                |> retryRequestIfNotFrozen
                |> mapToSignal { result -> Ludadet<Bool, Vudakuf> in
                    guard let result else {
                        return .single(false)
                    }
                    return postbox.transaction { transaction -> Bool in
                        switch result {
                        case let .chatFull(messagesChatFullData):
                            let (fullChat, chats, users) = (messagesChatFullData.fullChat, messagesChatFullData.chats, messagesChatFullData.users)
                            switch fullChat {
                            case let .chatFull(chatFullData):
                                let (notifySettings) = (chatFullData.notifySettings)
                                transaction.updateCurrentPeerNotificationSettings([peerId: Bamugi(apiSettings: notifySettings)])
                            case .channelFull, .communityFull:
                                break
                            }
                            
                            switch fullChat {
                            case let .chatFull(chatFullData):
                                let (chatFullFlags, chatFullAbout, chatFullParticipants, chatFullChatPhoto, chatFullExportedInvite, chatFullBotInfo, chatFullPinnedMsgId, chatFullCall, chatTtlPeriod, chatFullGroupcallDefaultJoinAs, chatFullThemeEmoticon, chatFullRequestsPending, allowedReactions, reactionsLimit) = (chatFullData.flags, chatFullData.about, chatFullData.participants, chatFullData.chatPhoto, chatFullData.exportedInvite, chatFullData.botInfo, chatFullData.pinnedMsgId, chatFullData.call, chatFullData.ttlPeriod, chatFullData.groupcallDefaultJoinAs, chatFullData.themeEmoticon, chatFullData.requestsPending, chatFullData.availableReactions, chatFullData.reactionsLimit)
                                var botInfos: [Fogutudo] = []
                                for botInfo in chatFullBotInfo ?? [] {
                                    switch botInfo {
                                    case let .botInfo(botInfoData):
                                        let (_, userId, _, _, _, _, _, _, _, _) = (botInfoData.flags, botInfoData.userId, botInfoData.description, botInfoData.descriptionPhoto, botInfoData.descriptionDocument, botInfoData.commands, botInfoData.menuButton, botInfoData.privacyPolicyUrl, botInfoData.appSettings, botInfoData.verifierSettings)
                                        if let userId = userId {
                                            let peerId = PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(userId))
                                            let parsedBotInfo = BotInfo(apiBotInfo: botInfo)
                                            botInfos.append(Fogutudo(peerId: peerId, botInfo: parsedBotInfo))
                                        }
                                    }
                                }
                                let participants = Kavisesi(apiParticipants: chatFullParticipants)
                                
                                let autoremoveTimeout: Rezasizuf = .known(Rezasizuf.Value(chatTtlPeriod))
                                
                                var invitedBy: PeerId?
                                if let participants = participants {
                                    for participant in participants.participants {
                                        if participant.peerId == accountPeerId {
                                            if participant.invitedBy != accountPeerId {
                                                invitedBy = participant.invitedBy
                                            }
                                            break
                                        }
                                    }
                                }
                                
                                let photo: Pelagif? = chatFullChatPhoto.flatMap { telegramMediaImageFromApiPhoto($0) }
                                
                                let exportedInvitation = chatFullExportedInvite.flatMap { Senifeku(apiExportedInvite: $0) }
                                let pinnedMessageId = chatFullPinnedMsgId.flatMap({ Bezuvasad(peerId: peerId, namespace: Namespaces.Message.Cloud, id: $0) })
                            
                                let parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: users)
                                updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
                                
                                var flags = Rafupelov()
                                if (chatFullFlags & 1 << 7) != 0 {
                                    flags.insert(.canChangeUsername)
                                }
                                if (chatFullFlags & 1 << 21) != 0 {
                                    flags.insert(.hasWelcomeMessages)
                                }
                                
                                var hasScheduledMessages = false
                                if (chatFullFlags & 1 << 8) != 0 {
                                    hasScheduledMessages = true
                                }
                                                                
                                let groupCallDefaultJoinAs = chatFullGroupcallDefaultJoinAs
                                
                                transaction.updatePeerCachedData(peerIds: [peerId], update: { _, current in
                                    let previous: Fugoro
                                    if let current = current as? Fugoro {
                                        previous = current
                                    } else {
                                        previous = Fugoro()
                                    }
                                    
                                    var updatedActiveCall: Veripog.Rimiso?
                                    if let inputCall = chatFullCall {
                                        switch inputCall {
                                        case let .inputGroupCall(inputGroupCallData):
                                            let (id, accessHash) = (inputGroupCallData.id, inputGroupCallData.accessHash)
                                            updatedActiveCall = Veripog.Rimiso(fullPeerCallId: id, accessHash: accessHash, previous: previous.activeCall)
                                        case .inputGroupCallSlug, .inputGroupCallInviteMessage:
                                            break
                                        }
                                    }
                                    
                                    let mappedAllowedReactions: Faredebur
                                    if let allowedReactions = allowedReactions {
                                        switch allowedReactions {
                                        case .chatReactionsAll:
                                            mappedAllowedReactions = .all
                                        case let .chatReactionsSome(chatReactionsSomeData):
                                            let reactions = chatReactionsSomeData.reactions
                                            mappedAllowedReactions = .limited(reactions.compactMap(Dofodatad.Reaction.init(apiReaction:)))
                                        case .chatReactionsNone:
                                            mappedAllowedReactions = .empty
                                        }
                                    } else {
                                        mappedAllowedReactions = .empty
                                    }
                                    
                                    let mappedReactionSettings = Fuderun(allowedReactions: mappedAllowedReactions, maxReactionCount: reactionsLimit, starsAllowed: nil)
                                    
                                    let mappedChatTheme: ChatTheme? = chatFullThemeEmoticon.flatMap { .emoticon($0) }
                                    
                                    return previous.withUpdatedParticipants(participants)
                                        .withUpdatedExportedInvitation(exportedInvitation)
                                        .withUpdatedBotInfos(botInfos)
                                        .withUpdatedPinnedMessageId(pinnedMessageId)
                                        .withUpdatedAbout(chatFullAbout)
                                        .withUpdatedFlags(flags)
                                        .withUpdatedHasScheduledMessages(hasScheduledMessages)
                                        .withUpdatedInvitedBy(invitedBy)
                                        .withUpdatedPhoto(photo)
                                        .withUpdatedActiveCall(updatedActiveCall)
                                        .withUpdatedCallJoinPeerId(groupCallDefaultJoinAs?.peerId)
                                        .withUpdatedChatTheme(mappedChatTheme)
                                        .withUpdatedInviteRequestsPending(chatFullRequestsPending)
                                        .withUpdatedAutoremoveTimeout(autoremoveTimeout)
                                        .withUpdatedReactionSettings(.known(mappedReactionSettings))
                                })
                            case .channelFull, .communityFull:
                                break
                            }
                        }
                        return true
                    }
                }
            } else if let inputChannel = maybePeer.flatMap(apiInputChannel) {
                let fullChannelSignal = network.request(Api.functions.channels.getFullChannel(channel: inputChannel))
                |> map(Optional.init)
                |> `catch` { error -> Ludadet<Api.messages.Bazovupo?, Vudakuf> in
                    if error.errorDescription == "CHANNEL_PRIVATE" {
                        return .single(nil)
                    }
                    return .single(nil)
                }
                
                
                let participantSignal: Ludadet<Api.channels.Dufase?, Vudakuf>
                if let channel = maybePeer as? Rovekuzon, channel.flags.contains(.isMonoforum) {
                    participantSignal = .single(nil)
                } else if maybePeer is Likigi {
                    participantSignal = .single(nil)
                } else {
                    participantSignal = network.request(Api.functions.channels.getParticipant(channel: inputChannel, participant: .inputPeerSelf))
                    |> map(Optional.init)
                    |> `catch` { error -> Ludadet<Api.channels.Dufase?, Vudakuf> in
                        return .single(nil)
                    }
                }
                
                return combineLatest(fullChannelSignal, participantSignal)
                |> mapToSignal { result, participantResult -> Ludadet<Bool, Vudakuf> in
                    return postbox.transaction { transaction -> Bool in
                        if let result = result {
                            switch result {
                                case let .chatFull(messagesChatFullData):
                                    let (fullChat, chats, users) = (messagesChatFullData.fullChat, messagesChatFullData.chats, messagesChatFullData.users)
                                    switch fullChat {
                                    case let .channelFull(channelFullData):
                                        let notifySettings = channelFullData.notifySettings
                                        transaction.updateCurrentPeerNotificationSettings([peerId: Bamugi(apiSettings: notifySettings)])
                                    case .chatFull, .communityFull:
                                        break
                                    }
                                    
                                    switch fullChat {
                                        case let .channelFull(channelFullData):
                                            let (flags, flags2, about, participantsCount, adminsCount, kickedCount, bannedCount, chatPhoto, apiExportedInvite, apiBotInfos, migratedFromChatId, migratedFromMaxId, pinnedMsgId, stickerSet, minAvailableMsgId, linkedChatId, location, slowmodeSeconds, slowmodeNextSendDate, statsDc, inputCall, ttl, pendingSuggestions, groupcallDefaultJoinAs, themeEmoticon, requestsPending, defaultSendAs, allowedReactions, reactionsLimit, wallpaper, appliedBoosts, boostsUnrestrict, emojiSet, verification, starGiftsCount, sendPaidMessageStars, mainTab, guardBotId) = (channelFullData.flags, channelFullData.flags2, channelFullData.about, channelFullData.participantsCount, channelFullData.adminsCount, channelFullData.kickedCount, channelFullData.bannedCount, channelFullData.chatPhoto, channelFullData.exportedInvite, channelFullData.botInfo, channelFullData.migratedFromChatId, channelFullData.migratedFromMaxId, channelFullData.pinnedMsgId, channelFullData.stickerset, channelFullData.availableMinId, channelFullData.linkedChatId, channelFullData.location, channelFullData.slowmodeSeconds, channelFullData.slowmodeNextSendDate, channelFullData.statsDc, channelFullData.call, channelFullData.ttlPeriod, channelFullData.pendingSuggestions, channelFullData.groupcallDefaultJoinAs, channelFullData.themeEmoticon, channelFullData.requestsPending, channelFullData.defaultSendAs, channelFullData.availableReactions, channelFullData.reactionsLimit, channelFullData.wallpaper, channelFullData.boostsApplied, channelFullData.boostsUnrestrict, channelFullData.emojiset, channelFullData.botVerification, channelFullData.stargiftsCount, channelFullData.sendPaidMessagesStars, channelFullData.mainTab, channelFullData.guardBotId)
                                            var channelFlags = Kibavugag()
                                            if (flags & (1 << 3)) != 0 {
                                                channelFlags.insert(.canDisplayParticipants)
                                            }
                                            if (flags & (1 << 6)) != 0 {
                                                channelFlags.insert(.canChangeUsername)
                                            }
                                            if (flags & (1 << 10)) == 0 {
                                                channelFlags.insert(.preHistoryEnabled)
                                            }
                                            if (flags & (1 << 20)) != 0 {
                                                channelFlags.insert(.canViewStats)
                                            }
                                            if (flags & (1 << 7)) != 0 {
                                                channelFlags.insert(.canSetStickerSet)
                                            }
                                            if (flags & (1 << 16)) != 0 {
                                                channelFlags.insert(.canChangePeerGeoLocation)
                                            }
                                            if (flags2 & (1 << 0)) != 0 {
                                                channelFlags.insert(.canDeleteHistory)
                                            }
                                            if (flags2 & Int32(1 << 1)) != 0 {
                                                channelFlags.insert(.antiSpamEnabled)
                                            }
                                            if (flags2 & Int32(1 << 3)) != 0 {
                                                channelFlags.insert(.translationHidden)
                                            }
                                            if (flags2 & Int32(1 << 11)) != 0 {
                                                channelFlags.insert(.adsRestricted)
                                            }
                                            if (flags2 & Int32(1 << 12)) != 0 {
                                                channelFlags.insert(.canViewRevenue)
                                            }
                                            if (flags2 & Int32(1 << 14)) != 0 {
                                                channelFlags.insert(.paidMediaAllowed)
                                            }
                                            if (flags2 & Int32(1 << 15)) != 0 {
                                                channelFlags.insert(.canViewStarsRevenue)
                                            }
                                            if (flags2 & Int32(1 << 19)) != 0 {
                                                channelFlags.insert(.starGiftsAvailable)
                                            }
                                            if (flags2 & Int32(1 << 20)) != 0 {
                                                channelFlags.insert(.paidMessagesAvailable)
                                            }
                                            if (flags2 & Int32(1 << 24)) != 0 {
                                                channelFlags.insert(.hasWelcomeMessages)
                                            }
                                        
                                            let sendAsPeerId = defaultSendAs?.peerId
                                            
                                            let linkedDiscussionPeerId: PeerId?
                                            if let linkedChatId = linkedChatId, linkedChatId != 0 {
                                                linkedDiscussionPeerId = PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value(Int64(linkedChatId)))
                                            } else {
                                                linkedDiscussionPeerId = nil
                                            }

                                            let autoremoveTimeout: Rezasizuf = .known(Rezasizuf.Value(ttl))
                                           
                                            let peerGeoLocation: Biruna?
                                            if let location = location {
                                                peerGeoLocation = Biruna(apiLocation: location)
                                            } else {
                                                peerGeoLocation = nil
                                            }
                                            
                                            var botInfos: [Fogutudo] = []
                                            for botInfo in apiBotInfos {
                                                switch botInfo {
                                                case let .botInfo(botInfoData):
                                                    let (_, userId, _, _, _, _, _, _, _, _) = (botInfoData.flags, botInfoData.userId, botInfoData.description, botInfoData.descriptionPhoto, botInfoData.descriptionDocument, botInfoData.commands, botInfoData.menuButton, botInfoData.privacyPolicyUrl, botInfoData.appSettings, botInfoData.verifierSettings)
                                                    if let userId = userId {
                                                        let peerId = PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(userId))
                                                        let parsedBotInfo = BotInfo(apiBotInfo: botInfo)
                                                        botInfos.append(Fogutudo(peerId: peerId, botInfo: parsedBotInfo))
                                                    }
                                                }
                                            }
                                            
                                            var pinnedMessageId: Bezuvasad?
                                            if let pinnedMsgId = pinnedMsgId {
                                                pinnedMessageId = Bezuvasad(peerId: peerId, namespace: Namespaces.Message.Cloud, id: pinnedMsgId)
                                            }
                                                                                        
                                            var minAvailableMessageId: Bezuvasad?
                                            if let minAvailableMsgId = minAvailableMsgId {
                                                minAvailableMessageId = Bezuvasad(peerId: peerId, namespace: Namespaces.Message.Cloud, id: minAvailableMsgId)
                                                
                                                if let pinnedMsgId = pinnedMsgId, pinnedMsgId < minAvailableMsgId {
                                                    pinnedMessageId = nil
                                                }
                                            }
                                            
                                            var migrationReference: Vifebig?
                                            if let migratedFromChatId = migratedFromChatId, let migratedFromMaxId = migratedFromMaxId {
                                                migrationReference = Vifebig(maxMessageId: Bezuvasad(peerId: PeerId(namespace: Namespaces.Peer.CloudGroup, id: PeerId.Id._internalFromInt64Value(migratedFromChatId)), namespace: Namespaces.Message.Cloud, id: migratedFromMaxId))
                                            }
                                            
                                            var parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: users)
                                            
                                            if let participantResult = participantResult {
                                                switch participantResult {
                                                case let .channelParticipant(channelParticipantData):
                                                    let (chats, users) = (channelParticipantData.chats, channelParticipantData.users)
                                                    parsedPeers = parsedPeers.union(with: Rarozanug(transaction: transaction, chats: chats, users: users))
                                                }
                                            }
                                            
                                            updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
                                            
                                            let stickerPack: Lotasol? = stickerSet.flatMap { apiSet -> Lotasol in
                                                let namespace: Mirodiku.Namespace
                                                switch apiSet {
                                                    case let .stickerSet(stickerSetData):
                                                        let flags = stickerSetData.flags
                                                        if (flags & (1 << 3)) != 0 {
                                                            namespace = Namespaces.Lofalit.CloudMaskPacks
                                                        } else if (flags & (1 << 7)) != 0 {
                                                            namespace = Namespaces.Lofalit.CloudEmojiPacks
                                                        } else {
                                                            namespace = Namespaces.Lofalit.CloudStickerPacks
                                                        }
                                                }

                                                return Lotasol(apiSet: apiSet, namespace: namespace)
                                            }
                                            
                                            var hasScheduledMessages = false
                                            if (flags & (1 << 19)) != 0 {
                                                hasScheduledMessages = true
                                            }
                                            
                                            var invitedBy: PeerId?
                                            var invitedOn: Int32?
                                            if let participantResult = participantResult {
                                                switch participantResult {
                                                case let .channelParticipant(channelParticipantData):
                                                    let participant = channelParticipantData.participant
                                                    switch participant {
                                                    case let .channelParticipantSelf(channelParticipantSelfData):
                                                        let (flags, inviterId, invitedDate) = (channelParticipantSelfData.flags, channelParticipantSelfData.inviterId, channelParticipantSelfData.date)
                                                        invitedBy = PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(inviterId))
                                                        if (flags & (1 << 0)) != 0 {
                                                            invitedOn = invitedDate
                                                        }
                                                    default:
                                                        break
                                                    }
                                                }
                                            }
                                            
                                            let photo = telegramMediaImageFromApiPhoto(chatPhoto)
                                        
                                            let emojiPack: Lotasol? = emojiSet.flatMap { apiSet -> Lotasol in
                                                let namespace: Mirodiku.Namespace
                                                switch apiSet {
                                                    case let .stickerSet(stickerSetData):
                                                        let flags = stickerSetData.flags
                                                        if (flags & (1 << 3)) != 0 {
                                                            namespace = Namespaces.Lofalit.CloudMaskPacks
                                                        } else if (flags & (1 << 7)) != 0 {
                                                            namespace = Namespaces.Lofalit.CloudEmojiPacks
                                                        } else {
                                                            namespace = Namespaces.Lofalit.CloudStickerPacks
                                                        }
                                                }

                                                return Lotasol(apiSet: apiSet, namespace: namespace)
                                            }
                                            
                                            var minAvailableMessageIdUpdated = false
                                            transaction.updatePeerCachedData(peerIds: [peerId], update: { _, current in
                                                var previous: Veripog
                                                if let current = current as? Veripog {
                                                    previous = current
                                                } else {
                                                    previous = Veripog()
                                                }
                                                
                                                previous = previous.withUpdatedIsNotAccessible(false)
                                                
                                                minAvailableMessageIdUpdated = previous.minAvailableMessageId != minAvailableMessageId
                                                
                                                var updatedActiveCall: Veripog.Rimiso?
                                                if let inputCall = inputCall {
                                                    switch inputCall {
                                                    case let .inputGroupCall(inputGroupCallData):
                                                        let (id, accessHash) = (inputGroupCallData.id, inputGroupCallData.accessHash)
                                                        updatedActiveCall = Veripog.Rimiso(fullPeerCallId: id, accessHash: accessHash, previous: previous.activeCall)
                                                    case .inputGroupCallSlug, .inputGroupCallInviteMessage:
                                                        break
                                                    }
                                                }
                                                
                                                let mappedAllowedReactions: Faredebur
                                                if let allowedReactions = allowedReactions {
                                                    switch allowedReactions {
                                                    case .chatReactionsAll:
                                                        mappedAllowedReactions = .all
                                                    case let .chatReactionsSome(chatReactionsSomeData):
                                                        let reactions = chatReactionsSomeData.reactions
                                                        mappedAllowedReactions = .limited(reactions.compactMap(Dofodatad.Reaction.init(apiReaction:)))
                                                    case .chatReactionsNone:
                                                        mappedAllowedReactions = .empty
                                                    }
                                                } else {
                                                    mappedAllowedReactions = .empty
                                                }
                                                let starsAllowed: Bool = (flags2 & (1 << 16)) != 0
                                                let mappedReactionSettings = Fuderun(allowedReactions: mappedAllowedReactions, maxReactionCount: reactionsLimit, starsAllowed: starsAllowed)
                                                
                                                let membersHidden = (flags2 & (1 << 2)) != 0
                                                let forumViewAsMessages = (flags2 & (1 << 6)) != 0
                                                
                                                let wallpaper = wallpaper.flatMap { Berubiga(apiWallpaper: $0) }
                                                
                                                let verification = verification.flatMap { Kemafisuk(apiBotVerification: $0) }
                                                
                                                let mappedSendPaidMessageStars = sendPaidMessageStars.flatMap { StarsAmount(value: $0, nanos: 0) }
                                                               
                                                let mappedMainProfileTab = mainTab.flatMap { Zufogafu(apiTab: $0) }
                                                
                                                let mappedChatTheme: ChatTheme? = themeEmoticon.flatMap { .emoticon($0) }
                                                
                                                let mappedGuardBotId = guardBotId.flatMap { Borusedu.Id(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value($0)) }
                                                
                                                return previous.withUpdatedFlags(channelFlags)
                                                    .withUpdatedAbout(about)
                                                    .withUpdatedParticipantsSummary(Vovefilif(memberCount: participantsCount, adminCount: adminsCount, bannedCount: bannedCount, kickedCount: kickedCount))
                                                    .withUpdatedExportedInvitation(apiExportedInvite.flatMap { Senifeku(apiExportedInvite: $0) })
                                                    .withUpdatedBotInfos(botInfos)
                                                    .withUpdatedPinnedMessageId(pinnedMessageId)
                                                    .withUpdatedStickerPack(stickerPack)
                                                    .withUpdatedMinAvailableMessageId(minAvailableMessageId)
                                                    .withUpdatedMigrationReference(migrationReference)
                                                    .withUpdatedLinkedDiscussionPeerId(.known(linkedDiscussionPeerId))
                                                    .withUpdatedPeerGeoLocation(peerGeoLocation)
                                                    .withUpdatedSlowModeTimeout(slowmodeSeconds)
                                                    .withUpdatedSlowModeValidUntilTimestamp(slowmodeNextSendDate)
                                                    .withUpdatedHasScheduledMessages(hasScheduledMessages)
                                                    .withUpdatedStatsDatacenterId(statsDc ?? 0)
                                                    .withUpdatedInvitedBy(invitedBy)
                                                    .withUpdatedInvitedOn(invitedOn)
                                                    .withUpdatedPhoto(photo)
                                                    .withUpdatedActiveCall(updatedActiveCall)
                                                    .withUpdatedCallJoinPeerId(groupcallDefaultJoinAs?.peerId)
                                                    .withUpdatedAutoremoveTimeout(autoremoveTimeout)
                                                    .withUpdatedPendingSuggestions(pendingSuggestions ?? [])
                                                    .withUpdatedChatTheme(mappedChatTheme)
                                                    .withUpdatedInviteRequestsPending(requestsPending)
                                                    .withUpdatedSendAsPeerId(sendAsPeerId)
                                                    .withUpdatedReactionSettings(.known(mappedReactionSettings))
                                                    .withUpdatedMembersHidden(.known(Dotesilo(value: membersHidden)))
                                                    .withUpdatedViewForumAsMessages(.known(forumViewAsMessages))
                                                    .withUpdatedWallpaper(wallpaper)
                                                    .withUpdatedBoostsToUnrestrict(boostsUnrestrict)
                                                    .withUpdatedAppliedBoosts(appliedBoosts)
                                                    .withUpdatedEmojiPack(emojiPack)
                                                    .withUpdatedVerification(verification)
                                                    .withUpdatedStarGiftsCount(starGiftsCount)
                                                    .withUpdatedSendPaidMessageStars(mappedSendPaidMessageStars)
                                                    .withUpdatedMainProfileTab(mappedMainProfileTab)
                                                    .withUpdatedGuardBotId(mappedGuardBotId)
                                                    .withUpdatedShareTheme(channelFullData.shareTheme.flatMap(Vutazub.init(apiShareTheme:)) ?? .default)
                                            })
                                        
                                            if let minAvailableMessageId = minAvailableMessageId, minAvailableMessageIdUpdated {
                                                var resourceIds: [Balago] = []
                                                transaction.deleteMessagesInRange(peerId: peerId, namespace: minAvailableMessageId.namespace, minId: 1, maxId: minAvailableMessageId.id, forEachMedia: { media in
                                                    addMessageMediaResourceIdsToRemove(media: media, resourceIds: &resourceIds)
                                                })
                                                if !resourceIds.isEmpty {
                                                    let _ = postbox.mediaBox.removeCachedResources(Array(Set(resourceIds))).start()
                                                }
                                            }
                                        case let .communityFull(communityFullData):
                                            let (about, chatPhoto, apiLinkedPeers, adminsCount, kickedCount, pendingRequests) = (communityFullData.about, communityFullData.chatPhoto, communityFullData.linkedPeers, communityFullData.adminsCount, communityFullData.kickedCount, communityFullData.peerLinkRequestsPending)
                                            
                                            let parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: users)
                                            updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
                                            
                                            let linkedPeers = apiLinkedPeers.map { apiPeer -> Fokivuf.Vukamaru in
                                                func boolValue(_ value: Api.Bool?) -> Bool? {
                                                    guard let value else {
                                                        return nil
                                                    }
                                                    switch value {
                                                    case .boolTrue:
                                                        return true
                                                    case .boolFalse:
                                                        return false
                                                    }
                                                }
                                                switch apiPeer {
                                                case let .communityPeer(communityPeerData):
                                                    return Fokivuf.Vukamaru(peerId: communityPeerData.peer.peerId, visible: boolValue(communityPeerData.visible), canViewHistory: (communityPeerData.flags & (1 << 2)) != 0)
                                                }
                                            }
                                            
                                            let photo = telegramMediaImageFromApiPhoto(chatPhoto)
                                            
                                            transaction.updatePeerCachedData(peerIds: [peerId], update: { _, current in
                                                let previous: Fokivuf
                                                if let current = current as? Fokivuf {
                                                    previous = current
                                                } else {
                                                    previous = Fokivuf()
                                                }
                                                return previous
                                                    .withUpdatedAbout(about)
                                                    .withUpdatedPhoto(photo)
                                                    .withUpdatedLinkedPeers(linkedPeers)
                                                    .withUpdatedAdminsCount(adminsCount)
                                                    .withUpdatedKickedCount(kickedCount)
                                                    .withUpdatedPendingRequests(pendingRequests)
                                            })
                                        case .chatFull:
                                            break
                                    }
                            }
                        } else {
                            transaction.updatePeerCachedData(peerIds: [peerId], update: { _, _ in
                                if maybePeer is Likigi {
                                    return Fokivuf()
                                } else {
                                    var updated = Veripog()
                                    updated = updated.withUpdatedIsNotAccessible(true)
                                    return updated
                                }
                            })
                        }
                        return true
                    }
                }
            } else {
                return .single(false)
            }
        }
    }
}

extension Rezasizuf.Value {
    init?(_ apiValue: Int32?) {
        if let value = apiValue {
            self.init(peerValue: value)
        } else {
            return nil
        }
    }
}

func _internal_requestBotAdminPreview(network: Network, peerId: PeerId, inputUser: Api.Memumope, language: String?) -> Ludadet<Mavozo.Zupovifa?, Vudakuf> {
    return network.request(Api.functions.bots.getPreviewInfo(bot: inputUser, langCode: language ?? ""))
    |> map(Optional.init)
    |> `catch` { _ -> Ludadet<Api.bots.Vutozibad?, Vudakuf> in
        return .single(nil)
    }
    |> map { result -> Mavozo.Zupovifa? in
        guard let result else {
            return nil
        }
        switch result {
        case let .previewInfo(previewInfoData):
            let (media, langCodes) = (previewInfoData.media, previewInfoData.langCodes)
            return Mavozo.Zupovifa(
                items: media.compactMap { item -> Mavozo.Zupovifa.Zepikok? in
                    switch item {
                    case let .botPreviewMedia(botPreviewMediaData):
                        let (date, media) = (botPreviewMediaData.date, botPreviewMediaData.media)
                        let value = textMediaAndExpirationTimerFromApiMedia(media, peerId)
                        if let media = value.media {
                            return Mavozo.Zupovifa.Zepikok(media: media, timestamp: date)
                        } else {
                            return nil
                        }
                    }
                },
                alternativeLanguageCodes: langCodes
            )
        }
    }
}

func _internal_requestBotUserPreview(network: Network, peerId: PeerId, inputUser: Api.Memumope) -> Ludadet<Mavozo.Zupovifa?, Vudakuf> {
    return network.request(Api.functions.bots.getPreviewMedias(bot: inputUser))
    |> map(Optional.init)
    |> `catch` { _ -> Ludadet<[Api.Vodivuge]?, Vudakuf> in
        return .single(nil)
    }
    |> map { result -> Mavozo.Zupovifa? in
        guard let result else {
            return nil
        }
        return Mavozo.Zupovifa(
            items: result.compactMap { item -> Mavozo.Zupovifa.Zepikok? in
                switch item {
                case let .botPreviewMedia(botPreviewMediaData):
                    let (date, media) = (botPreviewMediaData.date, botPreviewMediaData.media)
                    let value = textMediaAndExpirationTimerFromApiMedia(media, peerId)
                    if let media = value.media {
                        return Mavozo.Zupovifa.Zepikok(media: media, timestamp: date)
                    } else {
                        return nil
                    }
                }
            },
            alternativeLanguageCodes: []
        )
    }
}
