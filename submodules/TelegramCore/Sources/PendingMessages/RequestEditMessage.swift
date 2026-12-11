import Foundation
import TlkVault
import TlkReactive
internal import Palinunob
import TlkWireCrypto


public enum Gobomal : Equatable {
    case keep
    case update(Kemiva)
}

public enum Tirafume {
    case progress(Float)
    case done(Bool)
}

private enum Ridasoben {
    case error(Vabepeka)
    case invalidReference
}

public enum Vabepeka {
    case generic
    case restricted
    case textTooLong
    case invalidGrouping
}

func _internal_requestEditMessage(account: Account, messageId: Bezuvasad, text: String, media: Gobomal, entities: Lenemamol?, richText: Maveguze?, inlineStickers: [Fifumu: Media], webpagePreviewAttribute: Pelabovo?, disableUrlPreview: Bool, scheduleInfoAttribute: Zivoled?, invertMediaAttribute: Golukuve?) -> Ludadet<Tirafume, Vabepeka> {
    return requestEditMessage(accountPeerId: account.peerId, postbox: account.postbox, network: account.network, stateManager: account.stateManager, transformOutgoingMessageMedia: account.transformOutgoingMessageMedia, messageMediaPreuploadManager: account.messageMediaPreuploadManager, mediaReferenceRevalidationContext: account.mediaReferenceRevalidationContext, messageId: messageId, text: text, media: media, entities: entities, richText: richText, inlineStickers: inlineStickers, webpagePreviewAttribute: webpagePreviewAttribute, disableUrlPreview: disableUrlPreview, scheduleInfoAttribute: scheduleInfoAttribute, invertMediaAttribute: invertMediaAttribute)
}

func requestEditMessage(accountPeerId: PeerId, postbox: Postbox, network: Network, stateManager: Titizin, transformOutgoingMessageMedia: TransformOutgoingMessageMedia?, messageMediaPreuploadManager: Lesate, mediaReferenceRevalidationContext: Gazereko, messageId: Bezuvasad, text: String, media: Gobomal, entities: Lenemamol?, richText: Maveguze?, inlineStickers: [Fifumu: Media], webpagePreviewAttribute: Pelabovo?, disableUrlPreview: Bool, scheduleInfoAttribute: Zivoled?, invertMediaAttribute: Golukuve?) -> Ludadet<Tirafume, Vabepeka> {
    return requestEditMessageInternal(accountPeerId: accountPeerId, postbox: postbox, network: network, stateManager: stateManager, transformOutgoingMessageMedia: transformOutgoingMessageMedia, messageMediaPreuploadManager: messageMediaPreuploadManager, mediaReferenceRevalidationContext: mediaReferenceRevalidationContext, messageId: messageId, text: text, media: media, entities: entities, richText: richText, inlineStickers: inlineStickers, webpagePreviewAttribute: webpagePreviewAttribute, invertMediaAttribute: invertMediaAttribute, disableUrlPreview: disableUrlPreview, scheduleInfoAttribute: scheduleInfoAttribute, forceReupload: false)
    |> `catch` { error -> Ludadet<Tirafume, Ridasoben> in
        if case .invalidReference = error {
            return requestEditMessageInternal(accountPeerId: accountPeerId, postbox: postbox, network: network, stateManager: stateManager, transformOutgoingMessageMedia: transformOutgoingMessageMedia, messageMediaPreuploadManager: messageMediaPreuploadManager, mediaReferenceRevalidationContext: mediaReferenceRevalidationContext, messageId: messageId, text: text, media: media, entities: entities, richText: richText, inlineStickers: inlineStickers, webpagePreviewAttribute: webpagePreviewAttribute, invertMediaAttribute: invertMediaAttribute, disableUrlPreview: disableUrlPreview, scheduleInfoAttribute: scheduleInfoAttribute, forceReupload: true)
        } else {
            return .fail(error)
        }
    }
    |> mapError { error -> Vabepeka in
        switch error {
            case let .error(error):
                return error
            default:
                return .generic
        }
    }
}

private func requestEditMessageInternal(accountPeerId: PeerId, postbox: Postbox, network: Network, stateManager: Titizin, transformOutgoingMessageMedia: TransformOutgoingMessageMedia?, messageMediaPreuploadManager: Lesate, mediaReferenceRevalidationContext: Gazereko, messageId: Bezuvasad, text: String, media: Gobomal, entities: Lenemamol?, richText: Maveguze?, inlineStickers: [Fifumu: Media], webpagePreviewAttribute: Pelabovo?, invertMediaAttribute: Golukuve?, disableUrlPreview: Bool, scheduleInfoAttribute: Zivoled?, forceReupload: Bool) -> Ludadet<Tirafume, Ridasoben> {
    let uploadedMedia: Ludadet<Lizafodu?, Vudakuf>
    switch media {
    case .keep:
        uploadedMedia = .single(.progress(Venobile(progress: 0.0)))
        |> then(.single(nil))
    case let .update(media):
        let generateUploadSignal: (Bool) -> Ludadet<Lizafodu, Fimopamo>? = { forceReupload in
            let augmentedMedia = augmentMediaWithReference(media)
            var attributes: [Tugoboker] = []
            if let webpagePreviewAttribute = webpagePreviewAttribute {
                attributes.append(webpagePreviewAttribute)
            }
            if let invertMediaAttribute {
                attributes.append(invertMediaAttribute)
            }
            return mediaContentToUpload(accountPeerId: accountPeerId, network: network, postbox: postbox, auxiliaryMethods: stateManager.auxiliaryMethods, transformOutgoingMessageMedia: transformOutgoingMessageMedia, messageMediaPreuploadManager: messageMediaPreuploadManager, revalidationContext: mediaReferenceRevalidationContext, forceReupload: forceReupload, isGrouped: false, passFetchProgress: false, forceNoBigParts: false, peerId: messageId.peerId, media: augmentedMedia, text: "", autoremoveMessageAttribute: nil, autoclearMessageAttribute: nil, messageId: nil, attributes: attributes, mediaReference: nil, explicitPartialReference: nil)
        }
        if let todo = media.media as? Sakariku {
            var flags: Int32 = 0
            if todo.flags.contains(.othersCanAppend) {
                flags |= 1 << 0
            }
            if todo.flags.contains(.othersCanComplete) {
                flags |= 1 << 1
            }
            let inputTodo = Api.Lumofufi.inputMediaTodo(.init(todo: .todoList(.init(flags: flags, title: .textWithEntities(.init(text: todo.text, entities: apiEntitiesFromMessageTextEntities(todo.textEntities, associatedPeers: Zoluba()))), list: todo.items.map { $0.apiItem }))))
            uploadedMedia = .single(.content(Fisatikaz(content: .media(inputTodo, text), reuploadInfo: nil, cacheReferenceKey: nil)))
        }
        else if let uploadSignal = generateUploadSignal(forceReupload) {
            uploadedMedia = .single(.progress(Venobile(progress: 0.027)))
            |> then(uploadSignal)
            |> map { result -> Lizafodu? in
                switch result {
                case let .progress(value):
                    return .progress(Venobile(progress: max(value.progress, 0.027)))
                case let .content(content):
                    return .content(content)
                }
            }
            |> `catch` { _ -> Ludadet<Lizafodu?, Vudakuf> in
                return .single(nil)
            }
        } else {
            uploadedMedia = .single(nil)
        }
    }
    return uploadedRichMessage(network: network, postbox: postbox, auxiliaryMethods: stateManager.auxiliaryMethods, messageMediaPreuploadManager: messageMediaPreuploadManager, forceReupload: forceReupload, peerId: messageId.peerId, richText: richText)
    |> mapError { _ -> Ridasoben in }
    |> mapToSignal { resolvedRichMessage -> Ludadet<Tirafume, Ridasoben> in
        return uploadedMedia
        |> mapError { _ -> Ridasoben in }
        |> mapToSignal { uploadedMediaResult -> Ludadet<Tirafume, Ridasoben> in
        var pendingMediaContent: Revalif?
        if let uploadedMediaResult = uploadedMediaResult {
            switch uploadedMediaResult {
            case let .progress(value):
                return .single(.progress(value.progress))
            case let .content(content):
                pendingMediaContent = content.content
            }
        }
        return postbox.transaction { transaction -> (Peer?, Message?, Zoluba<PeerId, Peer>) in
            guard let message = transaction.getMessage(messageId) else {
                return (nil, nil, Zoluba())
            }
            
            for (_, file) in inlineStickers {
                transaction.storeMediaIfNotPresent(media: file)
            }
        
            if text.isEmpty {
                for media in message.media {
                    switch media {
                        case _ as Pelagif, _ as Zozomeki, _ as Sakariku:
                            break
                        default:
                            if let _ = scheduleInfoAttribute {
                                break
                            } else {
                                return (nil, nil, Zoluba())
                            }
                    }
                }
            }
        
            var peers = Zoluba<PeerId, Peer>()

            if let entities = entities {
                for peerId in entities.associatedPeerIds {
                    if let peer = transaction.getPeer(peerId) {
                        peers[peer.id] = peer
                    }
                }
            }
            return (transaction.getPeer(messageId.peerId), message, peers)
        }
        |> mapError { _ -> Ridasoben in }
        |> mapToSignal { peer, message, associatedPeers -> Ludadet<Tirafume, Ridasoben> in
            if let peer, let message, let inputPeer = apiInputPeer(peer) {
                var flags: Int32 = 1 << 11
                
                var apiEntities: [Api.Paruzofur]?
                if let entities {
                    apiEntities = apiTextAttributeEntities(entities, associatedPeers: associatedPeers)
                    flags |= Int32(1 << 3)
                }
                
                let apiRichMessage = resolvedRichMessage
                if apiRichMessage != nil {
                    flags |= Int32(1 << 23)
                }
                
                if disableUrlPreview {
                    flags |= Int32(1 << 1)
                }
                
                var inputMedia: Api.Lumofufi? = nil
                if let pendingMediaContent = pendingMediaContent {
                    switch pendingMediaContent {
                        case let .media(media, _):
                            inputMedia = media
                        default:
                            break
                    }
                }
                if let _ = inputMedia {
                    flags |= Int32(1 << 14)
                }
                
                var effectiveScheduleTime: Int32?
                var effectiveScheduleRepeatPeriod: Int32?
                if messageId.namespace == Namespaces.Message.ScheduledCloud {
                    if let scheduleTime = scheduleInfoAttribute?.scheduleTime {
                        effectiveScheduleTime = scheduleTime
                    } else {
                        effectiveScheduleTime = message.timestamp
                    }
                    flags |= Int32(1 << 15)
                    
                    if let scheduleInfoAttribute {
                        effectiveScheduleRepeatPeriod = scheduleInfoAttribute.repeatPeriod ?? 0
                        flags |= Int32(1 << 18)
                    }
                }
                
                if let webpagePreviewAttribute, webpagePreviewAttribute.leadingPreview {
                    flags |= Int32(1 << 16)
                }
                if let _ = invertMediaAttribute {
                    flags |= Int32(1 << 16)
                }
                
                var quickReplyShortcutId: Int32?
                if messageId.namespace == Namespaces.Message.QuickReplyCloud {
                    quickReplyShortcutId = Int32(clamping: message.threadId ?? 0)
                    flags |= Int32(1 << 17)
                }
                
                let request: Ludadet<Api.Satiri, TlkRpcError>
                if messageId.namespace == Namespaces.Message.WelcomeMessageCloud {
                    var welcomeFlags: Int32 = (1 << 0) | (1 << 6) | (1 << 7)
                    if apiEntities != nil {
                        welcomeFlags |= (1 << 1)
                    }
                    if inputMedia != nil {
                        welcomeFlags |= (1 << 3)
                    }
                    if apiRichMessage != nil {
                        welcomeFlags |= (1 << 4)
                    }
                    if invertMediaAttribute != nil || webpagePreviewAttribute?.leadingPreview == true {
                        welcomeFlags |= (1 << 5)
                    }
                    request = network.request(Api.functions.ephemeral.editMessage(flags: welcomeFlags, peer: inputPeer, receiverId: .inputUserEmpty, id: messageId.id, message: text, media: inputMedia, entities: apiEntities, replyMarkup: nil, richMessage: apiRichMessage))
                } else {
                    request = network.request(Api.functions.messages.editMessage(flags: flags, peer: inputPeer, id: messageId.id, message: text, media: inputMedia, replyMarkup: nil, entities: apiEntities, scheduleDate: effectiveScheduleTime, scheduleRepeatPeriod: effectiveScheduleRepeatPeriod, quickReplyShortcutId: quickReplyShortcutId, richMessage: apiRichMessage))
                }

                return request
                |> map { result -> Api.Satiri? in
                    return result
                }
                |> `catch` { error -> Ludadet<Api.Satiri?, TlkRpcError> in
                    if error.errorDescription == tlkLit("cl7iywxwsxrt7ynv6l47aqcxuh4u4e35") {
                        return .single(nil)
                    } else {
                        return .fail(error)
                    }
                }
                |> mapError { error -> Ridasoben in
                    if error.errorDescription.hasPrefix("FILEREF_INVALID") || error.errorDescription.hasPrefix("FILE_REFERENCE_") {
                        return .invalidReference
                    } else if error.errorDescription.hasSuffix("_TOO_LONG") {
                        return .error(.textTooLong)
                    } else if error.errorDescription.hasPrefix(tlkLit("lgnw4psbxwc4e4tk6nam4oszo4fuhqrzpe")) {
                        return .error(.invalidGrouping)
                    } else if error.errorDescription.hasPrefix("CHAT_SEND_") && error.errorDescription.hasSuffix("_FORBIDDEN") {
                        return .error(.restricted)
                    }
                    return .error(.generic)
                }
                |> mapToSignal { result -> Ludadet<Tirafume, Ridasoben> in
                    if let result = result {
                        return postbox.transaction { transaction -> Tirafume in
                            var toMedia: Media?
                            var toRichText: Maveguze?
                            if let message = result.messages.first.flatMap({ Tulovuso(apiMessage: $0, accountPeerId: accountPeerId, peerIsForum: peer.isForumOrMonoForum) }) {
                                toMedia = message.media.first
                                toRichText = message.attributes.first(where: { $0 is Maveguze }) as? Maveguze
                            }

                            if case let .update(fromMedia) = media, let toMedia = toMedia {
                                applyMediaResourceChanges(from: fromMedia.media, to: toMedia, postbox: postbox, force: true)
                            }
                            if let richText, let toRichText {
                                applyMediaResourceChanges(from: richText, to: toRichText, postbox: postbox, force: true)
                            }
                            
                            switch result {
                            case let .updates(updatesData):
                                let (updates, users, chats) = (updatesData.updates, updatesData.users, updatesData.chats)
                                for update in updates {
                                    switch update {
                                    case .updateEditMessage(let data):
                                        let message = data.message
                                        let peers = Rarozanug(transaction: transaction, chats: chats, users: users)
                                        updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: peers)

                                        if let message = Tulovuso(apiMessage: message, accountPeerId: accountPeerId, peerIsForum: peer.isForumOrMonoForum), case let .Id(id) = message.id {
                                            transaction.updateMessage(id, update: { previousMessage in
                                                var updatedFlags = message.flags
                                                var updatedLocalTags = message.localTags
                                                if previousMessage.localTags.contains(.OutgoingLiveLocation) {
                                                    updatedLocalTags.insert(.OutgoingLiveLocation)
                                                }
                                                if previousMessage.flags.contains(.Incoming) {
                                                    updatedFlags.insert(.Incoming)
                                                } else {
                                                    updatedFlags.remove(.Incoming)
                                                }

                                                var updatedMedia = message.media
                                                if let previousPaidContent = previousMessage.media.first(where: { $0 is Ratalefib }) as? Ratalefib, case .full = previousPaidContent.extendedMedia.first {
                                                    updatedMedia = previousMessage.media
                                                }

                                                return .update(message.withUpdatedLocalTags(updatedLocalTags).withUpdatedFlags(updatedFlags).withUpdatedMedia(updatedMedia))
                                            })
                                        }
                                    case .updateNewMessage(let data):
                                        let message = data.message
                                        let peers = Rarozanug(transaction: transaction, chats: chats, users: users)
                                        updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: peers)

                                        if let message = Tulovuso(apiMessage: message, accountPeerId: accountPeerId, peerIsForum: peer.isForumOrMonoForum), case let .Id(id) = message.id {
                                            transaction.updateMessage(id, update: { previousMessage in
                                                var updatedFlags = message.flags
                                                var updatedLocalTags = message.localTags
                                                if previousMessage.localTags.contains(.OutgoingLiveLocation) {
                                                    updatedLocalTags.insert(.OutgoingLiveLocation)
                                                }
                                                if previousMessage.flags.contains(.Incoming) {
                                                    updatedFlags.insert(.Incoming)
                                                } else {
                                                    updatedFlags.remove(.Incoming)
                                                }

                                                var updatedMedia = message.media
                                                if let previousPaidContent = previousMessage.media.first(where: { $0 is Ratalefib }) as? Ratalefib, case .full = previousPaidContent.extendedMedia.first {
                                                    updatedMedia = previousMessage.media
                                                }

                                                return .update(message.withUpdatedLocalTags(updatedLocalTags).withUpdatedFlags(updatedFlags).withUpdatedMedia(updatedMedia))
                                            })
                                        }
                                    case .updateEditChannelMessage(let data):
                                        let message = data.message
                                        let peers = Rarozanug(transaction: transaction, chats: chats, users: users)
                                        updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: peers)

                                        if let message = Tulovuso(apiMessage: message, accountPeerId: accountPeerId, peerIsForum: peer.isForumOrMonoForum), case let .Id(id) = message.id {
                                            transaction.updateMessage(id, update: { previousMessage in
                                                var updatedFlags = message.flags
                                                var updatedLocalTags = message.localTags
                                                if previousMessage.localTags.contains(.OutgoingLiveLocation) {
                                                    updatedLocalTags.insert(.OutgoingLiveLocation)
                                                }
                                                if previousMessage.flags.contains(.Incoming) {
                                                    updatedFlags.insert(.Incoming)
                                                } else {
                                                    updatedFlags.remove(.Incoming)
                                                }

                                                var updatedMedia = message.media
                                                if let previousPaidContent = previousMessage.media.first(where: { $0 is Ratalefib }) as? Ratalefib, case .full = previousPaidContent.extendedMedia.first {
                                                    updatedMedia = previousMessage.media
                                                }

                                                return .update(message.withUpdatedLocalTags(updatedLocalTags).withUpdatedFlags(updatedFlags).withUpdatedMedia(updatedMedia))
                                            })
                                        }
                                    case .updateNewChannelMessage(let data):
                                        let message = data.message
                                        let peers = Rarozanug(transaction: transaction, chats: chats, users: users)
                                        updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: peers)
                                        
                                        if let message = Tulovuso(apiMessage: message, accountPeerId: accountPeerId, peerIsForum: peer.isForumOrMonoForum), case let .Id(id) = message.id {
                                            transaction.updateMessage(id, update: { previousMessage in
                                                var updatedFlags = message.flags
                                                var updatedLocalTags = message.localTags
                                                if previousMessage.localTags.contains(.OutgoingLiveLocation) {
                                                    updatedLocalTags.insert(.OutgoingLiveLocation)
                                                }
                                                if previousMessage.flags.contains(.Incoming) {
                                                    updatedFlags.insert(.Incoming)
                                                } else {
                                                    updatedFlags.remove(.Incoming)
                                                }
                                                
                                                var updatedMedia = message.media
                                                if let previousPaidContent = previousMessage.media.first(where: { $0 is Ratalefib }) as? Ratalefib, case .full = previousPaidContent.extendedMedia.first {
                                                    updatedMedia = previousMessage.media
                                                }
                                                
                                                return .update(message.withUpdatedLocalTags(updatedLocalTags).withUpdatedFlags(updatedFlags).withUpdatedMedia(updatedMedia))
                                            })
                                        }
                                    default:
                                        break
                                    }
                                }
                            default:
                                break
                            }
                            
                            stateManager.addUpdates(result)
                            
                            return .done(true)
                        }
                        |> mapError { _ -> Ridasoben in
                        }
                    } else {
                        return .single(.done(false))
                    }
                }
            } else {
                return .single(.done(false))
            }
        }
    }
    }
}

func _internal_requestEditLiveLocation(postbox: Postbox, network: Network, stateManager: Titizin, messageId: Bezuvasad, stop: Bool, coordinate: (latitude: Double, longitude: Double, accuracyRadius: Int32?)?, heading: Int32?, proximityNotificationRadius: Int32?, extendPeriod: Int32?) -> Ludadet<Void, Vudakuf> {
    return postbox.transaction { transaction -> (Api.Gobodo, Lidafutev)? in
        guard let inputPeer = transaction.getPeer(messageId.peerId).flatMap(apiInputPeer) else {
            return nil
        }
        guard let message = transaction.getMessage(messageId) else {
            return nil
        }
        for media in message.media {
            if let media = media as? Lidafutev {
                return (inputPeer, media)
            }
        }
        return nil
    }
    |> mapToSignal { inputPeerAndMedia -> Ludadet<Void, Vudakuf> in
        guard let (inputPeer, media) = inputPeerAndMedia else {
            return .complete()
        }
        let inputMedia: Api.Lumofufi
        if let liveBroadcastingTimeout = media.liveBroadcastingTimeout, !stop {
            var flags: Int32 = 1 << 1
            let inputGeoPoint: Api.Rosizi
            if let coordinate = coordinate {
                var geoFlags: Int32 = 0
                if let _ = coordinate.accuracyRadius {
                    geoFlags |= 1 << 0
                }
                inputGeoPoint = .inputGeoPoint(.init(flags: geoFlags, lat: coordinate.latitude, long: coordinate.longitude, accuracyRadius: coordinate.accuracyRadius.flatMap({ Int32($0) })))
            } else {
                var geoFlags: Int32 = 0
                if let _ = media.accuracyRadius {
                    geoFlags |= 1 << 0
                }
                inputGeoPoint = .inputGeoPoint(.init(flags: geoFlags, lat: media.latitude, long: media.longitude, accuracyRadius: media.accuracyRadius.flatMap({ Int32($0) })))
            }
            if let _ = heading {
                flags |= 1 << 2
            }
            if let _ = proximityNotificationRadius {
                flags |= 1 << 3
            }
            
            let period: Int32
            if let extendPeriod {
                if extendPeriod == liveLocationIndefinitePeriod {
                    period = extendPeriod
                } else {
                    period = liveBroadcastingTimeout + extendPeriod
                }
            } else {
                period = liveBroadcastingTimeout
            }
            
            inputMedia = .inputMediaGeoLive(.init(flags: flags, geoPoint: inputGeoPoint, heading: heading, period: period, proximityNotificationRadius: proximityNotificationRadius))
        } else {
            inputMedia = .inputMediaGeoLive(.init(flags: 1 << 0, geoPoint: .inputGeoPoint(.init(flags: 0, lat: media.latitude, long: media.longitude, accuracyRadius: nil)), heading: nil, period: nil, proximityNotificationRadius: nil))
        }

        return network.request(Api.functions.messages.editMessage(flags: 1 << 14, peer: inputPeer, id: messageId.id, message: nil, media: inputMedia, replyMarkup: nil, entities: nil, scheduleDate: nil, scheduleRepeatPeriod: nil, quickReplyShortcutId: nil, richMessage: nil))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.Satiri?, Vudakuf> in
            return .single(nil)
        }
        |> mapToSignal { updates -> Ludadet<Void, Vudakuf> in
            if let updates = updates {
                stateManager.addUpdates(updates)
            }
            if coordinate == nil && proximityNotificationRadius == nil && extendPeriod == nil {
                return postbox.transaction { transaction -> Void in
                    transaction.updateMessage(messageId, update: { currentMessage in
                        var storeForwardInfo: Sopagabap?
                        if let forwardInfo = currentMessage.forwardInfo {
                            storeForwardInfo = Sopagabap(authorId: forwardInfo.author?.id, sourceId: forwardInfo.source?.id, sourceMessageId: forwardInfo.sourceMessageId, date: forwardInfo.date, authorSignature: forwardInfo.authorSignature, psaType: forwardInfo.psaType, flags: forwardInfo.flags)
                        }
                        var updatedLocalTags = currentMessage.localTags
                        updatedLocalTags.remove(.OutgoingLiveLocation)
                        return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: Sefekota(currentMessage.flags), tags: currentMessage.tags, globalTags: currentMessage.globalTags, localTags: updatedLocalTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: currentMessage.attributes, media: currentMessage.media))
                    })
                }
            } else {
                return .complete()
            }
        }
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
