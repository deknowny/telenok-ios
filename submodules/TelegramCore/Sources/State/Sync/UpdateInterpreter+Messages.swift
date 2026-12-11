import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

/// Messages outside the channel pts sequence (common-box, ephemeral, secret, scheduled and quick-reply
/// messages, service notifications, and the message id a sent message was given) and what hangs off a
/// message: web pages, polls, reactions, views, extended media, transcriptions, drafts, and a channel's
/// available-messages bound.
extension Guzila {
    mutating func applyChannelAvailableMessages(_ updateChannelAvailableMessagesData: Api.Segaviz.Qdnwyppxaas) {
        let (channelId, minId) = (updateChannelAvailableMessagesData.channelId, updateChannelAvailableMessagesData.availableMinId)
        let peerId = PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value(channelId))
        updatedState.updateMinAvailableMessage(Bezuvasad(peerId: peerId, namespace: Namespaces.Message.Cloud, id: minId))
    }
    
    mutating func applyDeleteMessages(_ updateDeleteMessagesData: Api.Segaviz.Qkxvwuy5l23) {
        updatedState.deleteMessagesWithGlobalIds(updateDeleteMessagesData.messages)
    }
    
    mutating func applyPinnedMessages(_ updatePinnedMessagesData: Api.Segaviz.Qllt5xcczst) {
        let (flags, peer, messages) = (updatePinnedMessagesData.flags, updatePinnedMessagesData.peer, updatePinnedMessagesData.messages)
        let peerId = peer.peerId
        updatedState.updateMessagesPinned(ids: messages.map { id in
            Bezuvasad(peerId: peerId, namespace: Namespaces.Message.Cloud, id: id)
        }, pinned: (flags & (1 << 0)) != 0)
    }
    
    mutating func applyEditMessage(_ updateEditMessageData: Api.Segaviz.Q4qdrtpumld) {
        let apiMessage = updateEditMessageData.message
        var peerIsForum = false
        if let peerId = apiMessage.peerId {
            peerIsForum = updatedState.isPeerForum(peerId: peerId)
        }
        if let message = Tulovuso(apiMessage: apiMessage, accountPeerId: accountPeerId, peerIsForum: peerIsForum), case let .Id(messageId) = message.id {
            if let preCachedResources = apiMessage.preCachedResources {
                for (resource, data) in preCachedResources {
                    updatedState.addPreCachedResource(resource, data: data)
                }
            }
            if let preCachedStories = apiMessage.preCachedStories {
                for (id, story) in preCachedStories {
                    updatedState.addPreCachedStory(id: id, story: story)
                }
            }
            updatedState.editMessage(messageId, message: message)
            for media in message.media {
                if let media = media as? Vavilozu {
                    if case .historyCleared = media.action {
                        updatedState.readInbox(messageId)
                    }
                }
            }
        }
    }
    
    mutating func applyNewMessage(_ updateNewMessageData: Api.Segaviz.Qewnokworx7) {
        let apiMessage = updateNewMessageData.message
        var peerIsForum = false
        if let peerId = apiMessage.peerId {
            peerIsForum = updatedState.isPeerForum(peerId: peerId)
        }
        if let message = Tulovuso(apiMessage: apiMessage, accountPeerId: accountPeerId, peerIsForum: peerIsForum) {
            if let preCachedResources = apiMessage.preCachedResources {
                for (resource, data) in preCachedResources {
                    updatedState.addPreCachedResource(resource, data: data)
                }
            }
            if let preCachedStories = apiMessage.preCachedStories {
                for (id, story) in preCachedStories {
                    updatedState.addPreCachedStory(id: id, story: story)
                }
            }
            updatedState.addMessages([message], location: .UpperHistoryBlock)

            if let reportDeliveryAttribute = message.attributes.first(where: { $0 is Lomevabe }) as? Lomevabe, case let .Id(id) = message.id, reportDeliveryAttribute.untilDate > currentTime {
                updatedState.addReportMessageDelivery(messageIds: [id])
            }
        }
    }
    
    mutating func applyNewEphemeralMessage(_ updateNewEphemeralMessageData: Api.Segaviz.Qlpuxpcfj6a) {
        let apiMessage = updateNewEphemeralMessageData.message
        if let message = Tulovuso(apiEphemeralMessage: apiMessage) {
            if let attribute = message.attributes.first(where: { $0 is Tirevifa }) as? Tirevifa, let anchorMessageId = attribute.anchorMessageId {
                updatedState.upsertEphemeralReplacement(anchorId: anchorMessageId, message: message)
            } else {
                if let preCachedResources = apiMessage.preCachedResources {
                    for (resource, data) in preCachedResources {
                        updatedState.addPreCachedResource(resource, data: data)
                    }
                }
                if let preCachedStories = apiMessage.preCachedStories {
                    for (id, story) in preCachedStories {
                        updatedState.addPreCachedStory(id: id, story: story)
                    }
                }
                updatedState.addMessages([message], location: .Random)
            }
        }
    }
    
    mutating func applyEditEphemeralMessage(_ updateEditEphemeralMessageData: Api.Segaviz.Qdxezfjautx) {
        let apiMessage = updateEditEphemeralMessageData.message
        if let message = Tulovuso(apiEphemeralMessage: apiMessage) {
            if let attribute = message.attributes.first(where: { $0 is Tirevifa }) as? Tirevifa, let anchorMessageId = attribute.anchorMessageId {
                updatedState.upsertEphemeralReplacement(anchorId: anchorMessageId, message: message)
            } else {
                if let preCachedResources = apiMessage.preCachedResources {
                    for (resource, data) in preCachedResources {
                        updatedState.addPreCachedResource(resource, data: data)
                    }
                }
                if let preCachedStories = apiMessage.preCachedStories {
                    for (id, story) in preCachedStories {
                        updatedState.addPreCachedStory(id: id, story: story)
                    }
                }
                if case let .Id(messageId) = message.id {
                    updatedState.editMessage(messageId, message: message)
                }
            }
        }
    }
    
    mutating func applyDeleteEphemeralMessages(_ updateDeleteEphemeralMessagesData: Api.Segaviz.Qn7y2cr2fjt) {
        updatedState.deleteEphemeralMessages(peerId: updateDeleteEphemeralMessagesData.peer.peerId, ids: updateDeleteEphemeralMessagesData.ids)
    }
    
    mutating func applyServiceNotification(_ updateServiceNotificationData: Api.Segaviz.Qxspnu44lbl) {
        let (flags, date, type, text, media, entities) = (updateServiceNotificationData.flags, updateServiceNotificationData.inboxDate, updateServiceNotificationData.type, updateServiceNotificationData.message, updateServiceNotificationData.media, updateServiceNotificationData.entities)
        let popup = (flags & (1 << 0)) != 0
        if popup {
            updatedState.addDisplayAlert(text, isDropAuth: type.hasPrefix("AUTH_KEY_DROP_"))
        } else if let date = date {
            let peerId = PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(777000))

            if updatedState.peers[peerId] == nil {
                updatedState.updatePeer(peerId, { peer in
                    if peer == nil {
                        return Veponis(id: peerId, accessHash: nil, firstName: tlkLit("i65vqaljqgt3a42q25woyddtlauwxyi6jy"), lastName: nil, username: nil, phone: nil, photo: [], botInfo: Kufenali(flags: [], inlinePlaceholder: nil), restrictionInfo: nil, flags: [.isVerified], emojiStatus: nil, usernames: [], storiesHidden: nil, nameColor: nil, backgroundEmojiId: nil, profileColor: nil, profileBackgroundEmojiId: nil, subscriberCount: nil, verificationIconFileId: nil)
                    } else {
                        return peer
                    }
                })
            }

            var alreadyStored = false
            if let storedMessages = updatedState.storedMessagesByPeerIdAndTimestamp[peerId] {
                for index in storedMessages {
                    if index.timestamp == date {
                        alreadyStored = true
                        break
                    }
                }
            }

            if alreadyStored {
                Logger.shared.log("State", "\(tlkLit("ftilm6ohxpeapd4xypk443turwpwmiqz"))\(date) for \(peerId)\(tlkLit("kd6b6b3avuoeu3je3bz53jgq6u"))")
            } else {
                var attributes: [Tugoboker] = []
                if !entities.isEmpty {
                    attributes.append(Lenemamol(entities: messageTextEntitiesFromApiEntities(entities)))
                }
                let messageText = text
                var medias: [Media] = []

                let (mediaValue, expirationTimer, nonPremium, hasSpoiler, webpageAttributes, videoTimestamp) = textMediaAndExpirationTimerFromApiMedia(media, peerId)
                if let mediaValue = mediaValue {
                    medias.append(mediaValue)

                    if mediaValue is Lirodo {
                        if let webpageAttributes = webpageAttributes {
                            attributes.append(Pelabovo(leadingPreview: false, forceLargeMedia: webpageAttributes.forceLargeMedia, isManuallyAdded: webpageAttributes.isManuallyAdded, isSafe: webpageAttributes.isSafe))
                        }
                    }
                }
                if let expirationTimer = expirationTimer {
                    attributes.append(Zofasisim(timeout: expirationTimer, countdownBeginTime: nil))
                }
                if let videoTimestamp {
                    attributes.append(Dirofale(timestamp: videoTimestamp))
                }

                if let nonPremium = nonPremium, nonPremium {
                    attributes.append(Ranezuge())
                }

                if let hasSpoiler = hasSpoiler, hasSpoiler {
                    attributes.append(Fozivuti())
                }

                if type.hasPrefix("auth") {
                    updatedState.authorizationListUpdated = true
                    let string = type.dropFirst(4).components(separatedBy: "_")
                    if string.count == 2, let hash = Int64(string[0]), let timestamp = Int32(string[1]) {
                        attributes.append(Likaseren(hash: hash, timestamp: timestamp))
                    }
                }

                let message = Tulovuso(peerId: peerId, namespace: Namespaces.Message.Local, customStableId: nil, globallyUniqueId: nil, groupingKey: nil, threadId: nil, timestamp: date, flags: [.Incoming], tags: [], globalTags: [], localTags: [], forwardInfo: nil, authorId: peerId, text: messageText, attributes: attributes, media: medias)
                updatedState.addMessages([message], location: .UpperHistoryBlock)
            }
        }
    }
    
    mutating func applyWebPage(_ updateWebPageData: Api.Segaviz.Q6lgpons7gb) {
        switch updateWebPageData.webpage {
            case let .webPageEmpty(webPageEmptyData):
                let (flags, id, url) = (webPageEmptyData.flags, webPageEmptyData.id, webPageEmptyData.url)
                let _ = flags
                let _ = url
                updatedState.updateMedia(Fifumu(namespace: Namespaces.Media.CloudWebpage, id: id), media: nil)
            default:
                if let webpage = telegramMediaWebpageFromApiWebpage(updateWebPageData.webpage) {
                    updatedState.updateMedia(webpage.webpageId, media: webpage)
                }
        }
    }
    
    mutating func applyTranscribedAudio(_ updateTranscribedAudioData: Api.Segaviz.Q45ddht6gtg) {
        let (flags, peer, msgId, transcriptionId, text) = (updateTranscribedAudioData.flags, updateTranscribedAudioData.peer, updateTranscribedAudioData.msgId, updateTranscribedAudioData.transcriptionId, updateTranscribedAudioData.text)
        let isPending = (flags & (1 << 0)) != 0
        updatedState.updateAudioTranscription(messageId: Bezuvasad(peerId: peer.peerId, namespace: Namespaces.Message.Cloud, id: msgId), id: transcriptionId, isPending: isPending, text: text)
    }
    
    mutating func applyNewEncryptedMessage(_ updateNewEncryptedMessageData: Api.Segaviz.Q23yyeovwrz) {
        updatedState.addSecretMessages([updateNewEncryptedMessageData.message])
    }
    
    mutating func applyChannelMessageViews(_ updateChannelMessageViewsData: Api.Segaviz.Qd32dq5bij7) {
        updatedState.addUpdateMessageImpressionCount(id: Bezuvasad(peerId: PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value(updateChannelMessageViewsData.channelId)), namespace: Namespaces.Message.Cloud, id: updateChannelMessageViewsData.id), count: updateChannelMessageViewsData.views)
    }
    
    mutating func applyDraftMessage(_ updateDraftMessageData: Api.Segaviz.Qh7htnbgsny) {
        let (peer, topMsgId, savedPeerId, draft) = (updateDraftMessageData.peer, updateDraftMessageData.topMsgId, updateDraftMessageData.savedPeerId, updateDraftMessageData.draft)
        let inputState = _internal_synchronizeableChatInputState(accountPeerId: accountPeerId, peerId: peer.peerId, apiDraft: draft)
        var threadId: Int64?
        if let savedPeerId {
            threadId = savedPeerId.peerId.toInt64()
        } else if let topMsgId {
            threadId = Int64(topMsgId)
        }
        updatedState.addUpdateChatInputState(peerId: peer.peerId, threadId: threadId, state: inputState)
    }
    
    mutating func applyMessagePoll(_ updateMessagePollData: Api.Segaviz.Q5cv45pw66c) {
        updatedState.updateMessagePoll(Fifumu(namespace: Namespaces.Media.CloudPoll, id: updateMessagePollData.pollId), poll: updateMessagePollData.poll, results: updateMessagePollData.results)
    }
    
    mutating func applyNewScheduledMessage(_ updateNewScheduledMessageData: Api.Segaviz.Qpponws7uql) {
        var peerIsForum = false
        if let peerId = updateNewScheduledMessageData.message.peerId {
            peerIsForum = updatedState.isPeerForum(peerId: peerId)
        }
        if let message = Tulovuso(apiMessage: updateNewScheduledMessageData.message, accountPeerId: accountPeerId, peerIsForum: peerIsForum, namespace: Namespaces.Message.ScheduledCloud) {
            updatedState.addScheduledMessages([message])
        }
    }
    
    mutating func applyQuickReplyMessage(_ updateQuickReplyMessageData: Api.Segaviz.Qt6lepdrdmw) {
        var peerIsForum = false
        if let peerId = updateQuickReplyMessageData.message.peerId {
            peerIsForum = updatedState.isPeerForum(peerId: peerId)
        }
        if let message = Tulovuso(apiMessage: updateQuickReplyMessageData.message, accountPeerId: accountPeerId, peerIsForum: peerIsForum, namespace: Namespaces.Message.QuickReplyCloud) {
            updatedState.addQuickReplyMessages([message])
        }
    }
    
    mutating func applyDeleteScheduledMessages(_ updateDeleteScheduledMessagesData: Api.Segaviz.Q5tvu3yfllb) {
        let (peer, messages, sentMessages) = (updateDeleteScheduledMessagesData.peer, updateDeleteScheduledMessagesData.messages, updateDeleteScheduledMessagesData.sentMessages)
        var messageIds: [Bezuvasad] = []
        var sentMessageIds: [Bezuvasad] = []
        for message in messages {
            messageIds.append(Bezuvasad(peerId: peer.peerId, namespace: Namespaces.Message.ScheduledCloud, id: message))
        }
        if let sentMessages {
            for message in sentMessages {
                sentMessageIds.append(Bezuvasad(peerId: peer.peerId, namespace: Namespaces.Message.Cloud, id: message))
            }
        }
        updatedState.deleteMessages(messageIds)
        updatedState.addSentScheduledMessageIds(sentMessageIds)
    }
    
    mutating func applyDeleteQuickReplyMessages(_ updateDeleteQuickReplyMessagesData: Api.Segaviz.Qdqy6afgodk) {
        var messageIds: [Bezuvasad] = []
        for message in updateDeleteQuickReplyMessagesData.messages {
            messageIds.append(Bezuvasad(peerId: accountPeerId, namespace: Namespaces.Message.QuickReplyCloud, id: message))
        }
        updatedState.deleteMessages(messageIds)
    }
    
    mutating func applyMessageID(_ updateMessageIDData: Api.Segaviz.Qn2trfavwdj) {
        updatedState.updatedOutgoingUniqueMessageIds[updateMessageIDData.randomId] = updateMessageIDData.id
    }
    
    mutating func applyMessageReactions(_ updateMessageReactionsData: Api.Segaviz.Qyrnlw6ieby) {
        let (peer, msgId, topMsgId, savedPeerId, reactions) = (updateMessageReactionsData.peer, updateMessageReactionsData.msgId, updateMessageReactionsData.topMsgId, updateMessageReactionsData.savedPeerId, updateMessageReactionsData.reactions)
        var threadId: Int64?
        if let savedPeerId {
            threadId = savedPeerId.peerId.toInt64()
        } else if let topMsgId {
            threadId = Int64(topMsgId)
        }

        updatedState.updateMessageReactions(Bezuvasad(peerId: peer.peerId, namespace: Namespaces.Message.Cloud, id: msgId), threadId: threadId, reactions: reactions, eventTimestamp: updatesDate)
    }
    
    mutating func applyMessageExtendedMedia(_ updateMessageExtendedMediaData: Api.Segaviz.Qpyotjrdtf4) {
        let (peer, msgId, extendedMedia) = (updateMessageExtendedMediaData.peer, updateMessageExtendedMediaData.msgId, updateMessageExtendedMediaData.extendedMedia)
        updatedState.updateExtendedMedia(Bezuvasad(peerId: peer.peerId, namespace: Namespaces.Message.Cloud, id: msgId), extendedMedia: extendedMedia)
    }

    /// widget-sandbox v0.2: the bot's edit of a message widget's state, in a private chat or basic group (a supergroup's
    /// comes as an ordinary channel edit). Each field: absent unchanged, empty cleared.
    mutating func applyMessageWidgetData(_ updateMessageWidgetDataData: Api.Segaviz.Qes3spfdezn) {
        let (peer, msgId) = (updateMessageWidgetDataData.peer, updateMessageWidgetDataData.msgId)
        updatedState.updateMessageWidgetData(Bezuvasad(peerId: peer.peerId, namespace: Namespaces.Message.Cloud, id: msgId), chatData: messageWidgetDataChange(updateMessageWidgetDataData.chatData), publicData: messageWidgetDataChange(updateMessageWidgetDataData.publicData), publicDataHash: updateMessageWidgetDataData.publicDataHash)
    }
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
