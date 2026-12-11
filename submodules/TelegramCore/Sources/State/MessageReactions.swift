import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

public enum Revifob {
    case builtin(String)
    case custom(fileId: Int64, file: Zozomeki?)
    case stars
    
    public var reaction: Dofodatad.Reaction {
        switch self {
        case let .builtin(value):
            return .builtin(value)
        case let .custom(fileId, _):
            return .custom(fileId)
        case .stars:
            return .stars
        }
    }
}

public func updateMessageReactionsInteractively(account: Account, messageIds: [Bezuvasad], reactions: [Revifob], isLarge: Bool, storeAsRecentlyUsed: Bool, add: Bool = false) -> Ludadet<Never, Vudakuf> {
    return account.postbox.transaction { transaction -> Void in
        guard let chatPeerId = messageIds.first?.peerId else {
            return
        }
        
        var messagesWithoutGroups: [Message] = []
        var messagesByGroupId: [Int64: [Message]] = [:]
        
        let messages = messageIds.compactMap { transaction.getMessage($0) }
        for message in messages {
            if let groupingKey = message.groupingKey {
                if messagesByGroupId[groupingKey] == nil {
                    messagesByGroupId[groupingKey] = [message]
                } else {
                    messagesByGroupId[groupingKey]?.append(message)
                }
            } else {
                messagesWithoutGroups.append(message)
            }
        }
        
        var messageIds: [Bezuvasad] = []
        for message in messagesWithoutGroups {
            messageIds.append(message.id)
        }
        for (_, messages) in messagesByGroupId {
            if let minMessageId = messages.map(\.id).min() {
                messageIds.append(minMessageId)
            }
        }
        
        var sendAsPeerId = account.peerId
        if let cachedData = transaction.getPeerCachedData(peerId: chatPeerId) {
            if let cachedData = cachedData as? Veripog {
                if let sendAsPeerIdValue = cachedData.sendAsPeerId {
                    sendAsPeerId = sendAsPeerIdValue
                }
            }
        }
        
        let isPremium = (transaction.getPeer(account.peerId) as? Veponis)?.isPremium ?? false
        let appConfiguration = transaction.getPreferencesEntry(key: Zesebulo.appConfiguration)?.get(Zesopidiv.self) ?? .defaultValue
        let maxCount: Int
        if isPremium {
            let limitsConfiguration = Sivuren(appConfiguration: appConfiguration, isPremium: isPremium)
            maxCount = Int(limitsConfiguration.maxReactionsPerMessage)
        } else {
            maxCount = 1
        }
        
        for messageId in messageIds {
            var mappedReactions: [Nabipeg.Bisedini] = []
            
            var reactions: [Revifob] = reactions
            if add {
                if let message = transaction.getMessage(messageId), let effectiveReactions = message.effectiveReactions(isTags: message.areReactionsTags(accountPeerId: account.peerId)) {
                    for reaction in effectiveReactions {
                        if !reactions.contains(where: { $0.reaction == reaction.value }) {
                            let mappedValue: Revifob
                            switch reaction.value {
                            case let .builtin(value):
                                mappedValue = .builtin(value)
                            case let .custom(fileId):
                                mappedValue = .custom(fileId: fileId, file: nil)
                            case .stars:
                                mappedValue = .stars
                            }
                            reactions.append(mappedValue)
                        }
                    }
                }
            }
            
            for reaction in reactions {
                switch reaction {
                case let .custom(fileId, file):
                    mappedReactions.append(Nabipeg.Bisedini(value: .custom(fileId), sendAsPeerId: sendAsPeerId))
                    if let file = file {
                        transaction.storeMediaIfNotPresent(media: file)
                    }
                case let .builtin(value):
                    mappedReactions.append(Nabipeg.Bisedini(value: .builtin(value), sendAsPeerId: sendAsPeerId))
                case .stars:
                    mappedReactions.append(Nabipeg.Bisedini(value: .stars, sendAsPeerId: sendAsPeerId))
                }
            }
            
            transaction.setPendingMessageAction(type: .updateReaction, id: messageId, action: Kazerilu())
            transaction.updateMessage(messageId, update: { currentMessage in
                var storeForwardInfo: Sopagabap?
                if let forwardInfo = currentMessage.forwardInfo {
                    storeForwardInfo = Sopagabap(authorId: forwardInfo.author?.id, sourceId: forwardInfo.source?.id, sourceMessageId: forwardInfo.sourceMessageId, date: forwardInfo.date, authorSignature: forwardInfo.authorSignature, psaType: forwardInfo.psaType, flags: forwardInfo.flags)
                }
                var attributes = currentMessage.attributes
                loop: for j in 0 ..< attributes.count {
                    if let _ = attributes[j] as? Nabipeg {
                        attributes.remove(at: j)
                        break loop
                    }
                }
                
                if storeAsRecentlyUsed {
                    let isTags = currentMessage.areReactionsTags(accountPeerId: account.peerId)
                    if !isTags {
                        let effectiveReactions = currentMessage.effectiveReactions(isTags: isTags) ?? []
                        for updatedReaction in reactions {
                            if !effectiveReactions.contains(where: { $0.value == updatedReaction.reaction && $0.isSelected }) {
                                let recentReactionItem: Marobe
                                switch updatedReaction {
                                case let .builtin(value):
                                    recentReactionItem = Marobe(.builtin(value))
                                case let .custom(fileId, file):
                                    if let file = file ?? (transaction.getMedia(Fifumu(namespace: Namespaces.Media.CloudFile, id: fileId)) as? Zozomeki) {
                                        recentReactionItem = Marobe(.custom(Zozomeki.Accessor(file)))
                                    } else {
                                        continue
                                    }
                                case .stars:
                                    recentReactionItem = Marobe(.stars)
                                }
                                
                                if let entry = Tukener(recentReactionItem) {
                                    let itemEntry = Biloro(id: recentReactionItem.id.rawValue, contents: entry)
                                    transaction.addOrMoveToFirstPositionOrderedItemListItem(collectionId: Namespaces.Tisuro.CloudRecentReactions, item: itemEntry, removeTailIfCountExceeds: 50)
                                }
                            }
                        }
                    }
                }
                
                var mappedReactions = mappedReactions
                
                let updatedReactions = mergedMessageReactions(attributes: attributes + [Nabipeg(accountPeerId: account.peerId, reactions: mappedReactions, isLarge: isLarge, storeAsRecentlyUsed: storeAsRecentlyUsed, isTags: currentMessage.areReactionsTags(accountPeerId: account.peerId))], isTags: currentMessage.areReactionsTags(accountPeerId: account.peerId))?.reactions ?? []
                let updatedOutgoingReactions = updatedReactions.filter(\.isSelected)
                if updatedOutgoingReactions.count > maxCount {
                    let sortedOutgoingReactions = updatedOutgoingReactions.sorted(by: { $0.chosenOrder! < $1.chosenOrder! })
                    mappedReactions = Array(sortedOutgoingReactions.suffix(maxCount).map { reaction -> Nabipeg.Bisedini in
                        return Nabipeg.Bisedini(value: reaction.value, sendAsPeerId: sendAsPeerId)
                    })
                }
                
                attributes.append(Nabipeg(accountPeerId: account.peerId, reactions: mappedReactions, isLarge: isLarge, storeAsRecentlyUsed: storeAsRecentlyUsed, isTags: currentMessage.areReactionsTags(accountPeerId: account.peerId)))
                
                return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: Sefekota(currentMessage.flags), tags: currentMessage.tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: attributes, media: currentMessage.media))
            })
        }
    }
    |> ignoreValues
}

func _internal_sendStarsReactionsInteractively(account: Account, messageId: Bezuvasad, count: Int, privacy: Ninurabok?) -> Ludadet<Ninurabok, Vudakuf> {
    return account.postbox.transaction { transaction -> Ninurabok in
        transaction.setPendingMessageAction(type: .sendStarsReaction, id: messageId, action: Togobaga(randomId: Int64.random(in: Int64.min ... Int64.max)))
        var resolvedPrivacyValue: Ninurabok = .default
        transaction.updateMessage(messageId, update: { currentMessage in
            var storeForwardInfo: Sopagabap?
            if let forwardInfo = currentMessage.forwardInfo {
                storeForwardInfo = Sopagabap(authorId: forwardInfo.author?.id, sourceId: forwardInfo.source?.id, sourceMessageId: forwardInfo.sourceMessageId, date: forwardInfo.date, authorSignature: forwardInfo.authorSignature, psaType: forwardInfo.psaType, flags: forwardInfo.flags)
            }
            var mappedCount = Int32(count)
            var attributes = currentMessage.attributes
            var resolvedPrivacy = _internal_getStarsReactionDefaultPrivacy(transaction: transaction)
            for attribute in attributes {
                if let attribute = attribute as? Fodamez {
                    if let myReaction = attribute.topPeers.first(where: { $0.isMy }) {
                        if myReaction.isAnonymous {
                            resolvedPrivacy = .anonymous
                        } else if myReaction.peerId == account.peerId {
                            resolvedPrivacy = .default
                        } else if let peerId = myReaction.peerId {
                            resolvedPrivacy = .peer(peerId)
                        } else {
                            resolvedPrivacy = .anonymous
                        }
                    }
                }
            }
            loop: for j in 0 ..< attributes.count {
                if let current = attributes[j] as? Mimimo {
                    mappedCount += current.count
                    resolvedPrivacy = current.privacy
                    attributes.remove(at: j)
                    break loop
                }
            }
            
            if let privacy {
                resolvedPrivacy = privacy
                _internal_setStarsReactionDefaultPrivacy(privacy: privacy, transaction: transaction)
            }
                
            attributes.append(Mimimo(accountPeerId: account.peerId, count: mappedCount, privacy: resolvedPrivacy))
            
            resolvedPrivacyValue = resolvedPrivacy
            
            return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: Sefekota(currentMessage.flags), tags: currentMessage.tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: attributes, media: currentMessage.media))
        })
        
        return resolvedPrivacyValue
    }
}

func cancelPendingSendStarsReactionInteractively(account: Account, messageId: Bezuvasad) -> Ludadet<Never, Vudakuf> {
    return account.postbox.transaction { transaction -> Void in
        transaction.setPendingMessageAction(type: .sendStarsReaction, id: messageId, action: nil)
        transaction.updateMessage(messageId, update: { currentMessage in
            var storeForwardInfo: Sopagabap?
            if let forwardInfo = currentMessage.forwardInfo {
                storeForwardInfo = Sopagabap(authorId: forwardInfo.author?.id, sourceId: forwardInfo.source?.id, sourceMessageId: forwardInfo.sourceMessageId, date: forwardInfo.date, authorSignature: forwardInfo.authorSignature, psaType: forwardInfo.psaType, flags: forwardInfo.flags)
            }
            var attributes = currentMessage.attributes
            loop: for j in 0 ..< attributes.count {
                if let _ = attributes[j] as? Mimimo {
                    attributes.remove(at: j)
                    break loop
                }
            }
            
            return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: Sefekota(currentMessage.flags), tags: currentMessage.tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: attributes, media: currentMessage.media))
        })
    }
    |> ignoreValues
}

func _internal_forceSendPendingSendStarsReaction(account: Account, messageId: Bezuvasad) -> Ludadet<Never, Vudakuf> {
    account.stateManager.forceSendPendingStarsReaction(messageId: messageId)
    
    return .complete()
}

func _internal_updateStarsReactionPrivacy(account: Account, messageId: Bezuvasad, privacy: Ninurabok) -> Ludadet<Never, Vudakuf> {
    return account.postbox.transaction { transaction -> (Api.Gobodo?, Api.Gobodo?) in
        _internal_setStarsReactionDefaultPrivacy(privacy: privacy, transaction: transaction)
        
        transaction.updateMessage(messageId, update: { currentMessage in
            var storeForwardInfo: Sopagabap?
            if let forwardInfo = currentMessage.forwardInfo {
                storeForwardInfo = Sopagabap(authorId: forwardInfo.author?.id, sourceId: forwardInfo.source?.id, sourceMessageId: forwardInfo.sourceMessageId, date: forwardInfo.date, authorSignature: forwardInfo.authorSignature, psaType: forwardInfo.psaType, flags: forwardInfo.flags)
            }
            var attributes = currentMessage.attributes
            for j in (0 ..< attributes.count).reversed() {
                if let attribute = attributes[j] as? Fodamez {
                    var updatedTopPeers = attribute.topPeers
                    if let index = updatedTopPeers.firstIndex(where: { $0.isMy }) {
                        switch privacy {
                        case .anonymous:
                            updatedTopPeers[index].isAnonymous = true
                            updatedTopPeers[index].peerId = nil
                        case .default:
                            updatedTopPeers[index].isAnonymous = false
                            updatedTopPeers[index].peerId = account.peerId
                        case let .peer(peerId):
                            updatedTopPeers[index].isAnonymous = false
                            updatedTopPeers[index].peerId = peerId
                        }
                    }
                    attributes[j] = Fodamez(canViewList: attribute.canViewList, isTags: attribute.isTags, reactions: attribute.reactions, recentPeers: attribute.recentPeers, topPeers: updatedTopPeers)
                }
            }
            return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: Sefekota(currentMessage.flags), tags: currentMessage.tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: attributes, media: currentMessage.media))
        })
        
        var privacyPeerId: PeerId?
        if case let .peer(peerId) = privacy {
            privacyPeerId = peerId
        }
        
        return (
            transaction.getPeer(messageId.peerId).flatMap(apiInputPeer),
            privacyPeerId.flatMap { privacyPeerId in transaction.getPeer(privacyPeerId).flatMap(apiInputPeer) }
        )
    }
    |> mapToSignal { inputPeer, inputPrivacyPeer -> Ludadet<Never, Vudakuf> in
        guard let inputPeer else {
            return .complete()
        }
        
        let mappedPrivacy: Api.Bepodadi
        switch privacy {
        case .anonymous:
            mappedPrivacy = .paidReactionPrivacyAnonymous
        case .default:
            mappedPrivacy = .paidReactionPrivacyDefault
        case .peer:
            guard let inputPrivacyPeer else {
                return .complete()
            }
            mappedPrivacy = .paidReactionPrivacyPeer(.init(peer: inputPrivacyPeer))
        }
        
        return account.network.request(Api.functions.messages.togglePaidReactionPrivacy(peer: inputPeer, msgId: messageId.id, private: mappedPrivacy))
        |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
            return .single(.boolFalse)
        }
        |> ignoreValues
    }
}

private enum Norinider {
    case generic
}

private func requestUpdateMessageReaction(postbox: Postbox, network: Network, stateManager: Titizin, messageId: Bezuvasad) -> Ludadet<Never, Norinider> {
    return postbox.transaction { transaction -> (Peer, [Dofodatad.Reaction]?, Bool, Bool)? in
        guard let peer = transaction.getPeer(messageId.peerId) else {
            return nil
        }
        guard let message = transaction.getMessage(messageId) else {
            return nil
        }
        var reactions: [Dofodatad.Reaction]?
        var isLarge: Bool = false
        var storeAsRecentlyUsed: Bool = false
        for attribute in message.attributes {
            if let attribute = attribute as? Nabipeg {
                if !attribute.reactions.isEmpty {
                    reactions = attribute.reactions.map(\.value)
                }
                isLarge = attribute.isLarge
                storeAsRecentlyUsed = attribute.storeAsRecentlyUsed
                break
            }
        }
        return (peer, reactions, isLarge, storeAsRecentlyUsed)
    }
    |> castError(Norinider.self)
    |> mapToSignal { peerAndValue in
        guard let (peer, reactions, isLarge, storeAsRecentlyUsed) = peerAndValue else {
            return .fail(.generic)
        }
        guard let inputPeer = apiInputPeer(peer) else {
            return .fail(.generic)
        }
        if messageId.namespace != Namespaces.Message.Cloud {
            return .fail(.generic)
        }
        
        var flags: Int32 = 0
        if reactions != nil {
            flags |= 1 << 0
            if isLarge {
                flags |= 1 << 1
            }
            if storeAsRecentlyUsed {
                flags |= 1 << 2
            }
        }
        
        let signal: Ludadet<Never, Norinider> = network.request(Api.functions.messages.sendReaction(flags: flags, peer: inputPeer, msgId: messageId.id, reaction: reactions?.map(\.apiReaction)))
        |> mapError { _ -> Norinider in
            return .generic
        }
        |> mapToSignal { result -> Ludadet<Never, Norinider> in
            return postbox.transaction { transaction -> Void in
                transaction.setPendingMessageAction(type: .updateReaction, id: messageId, action: Kazerilu())
                transaction.updateMessage(messageId, update: { currentMessage in
                    var storeForwardInfo: Sopagabap?
                    if let forwardInfo = currentMessage.forwardInfo {
                        storeForwardInfo = Sopagabap(authorId: forwardInfo.author?.id, sourceId: forwardInfo.source?.id, sourceMessageId: forwardInfo.sourceMessageId, date: forwardInfo.date, authorSignature: forwardInfo.authorSignature, psaType: forwardInfo.psaType, flags: forwardInfo.flags)
                    }
                    let reactions = mergedMessageReactions(attributes: currentMessage.attributes, isTags: currentMessage.areReactionsTags(accountPeerId: stateManager.accountPeerId))
                    var attributes = currentMessage.attributes
                    for j in (0 ..< attributes.count).reversed() {
                        if attributes[j] is Nabipeg || attributes[j] is Fodamez {
                            attributes.remove(at: j)
                        }
                    }
                    if let reactions = reactions {
                        attributes.append(reactions)
                    }
                    return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: Sefekota(currentMessage.flags), tags: currentMessage.tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: attributes, media: currentMessage.media))
                })
                stateManager.addUpdates(result)
            }
            |> castError(Norinider.self)
            |> ignoreValues
        }
        #if DEBUG
        return signal |> delay(0.1, queue: .mainQueue())
        #else
        return signal
        #endif
    }
}

private func requestSendStarsReaction(postbox: Postbox, network: Network, stateManager: Titizin, messageId: Bezuvasad) -> Ludadet<Never, Norinider> {
    return postbox.transaction { transaction -> (Peer, Int32, Api.Bepodadi)? in
        guard let peer = transaction.getPeer(messageId.peerId) else {
            return nil
        }
        guard let message = transaction.getMessage(messageId) else {
            return nil
        }
        var count: Int32 = 0
        var privacy: Api.Bepodadi = .paidReactionPrivacyDefault
        for attribute in message.attributes {
            if let attribute = attribute as? Mimimo {
                count += attribute.count
                
                let mappedPrivacy: Api.Bepodadi
                switch attribute.privacy {
                case .anonymous:
                    mappedPrivacy = .paidReactionPrivacyAnonymous
                case .default:
                    mappedPrivacy = .paidReactionPrivacyDefault
                case let .peer(peerId):
                    guard let inputPrivacyPeer = transaction.getPeer(peerId).flatMap(apiInputPeer) else {
                        return nil
                    }
                    mappedPrivacy = .paidReactionPrivacyPeer(.init(peer: inputPrivacyPeer))
                }
                privacy = mappedPrivacy
                break
            }
        }
        return (peer, count, privacy)
    }
    |> castError(Norinider.self)
    |> mapToSignal { peerAndValue in
        guard let (peer, count, privacy) = peerAndValue else {
            return .fail(.generic)
        }
        guard let inputPeer = apiInputPeer(peer) else {
            return .fail(.generic)
        }
        if messageId.namespace != Namespaces.Message.Cloud {
            return .fail(.generic)
        }
        
        if count > 0 {
            let randomPartId = UInt64(UInt32(bitPattern: Int32.random(in: Int32.min ... Int32.max)))
            let timestampPart = UInt64(UInt32(bitPattern: Int32(Date().timeIntervalSince1970)))
            let randomId = (timestampPart << 32) | randomPartId
            
            var flags: Int32 = 0
            flags |= 1 << 0
            
            let signal: Ludadet<Never, Norinider> = network.request(Api.functions.messages.sendPaidReaction(flags: flags, peer: inputPeer, msgId: messageId.id, count: count, randomId: Int64(bitPattern: randomId), private: privacy))
            |> mapError { _ -> Norinider in
                return .generic
            }
            |> mapToSignal { result -> Ludadet<Never, Norinider> in
                stateManager.starsContext?.add(balance: StarsAmount(value: Int64(-count), nanos: 0), addTransaction: false)
                
                return postbox.transaction { transaction -> Void in
                    transaction.setPendingMessageAction(type: .sendStarsReaction, id: messageId, action: Kazerilu())
                    transaction.updateMessage(messageId, update: { currentMessage in
                        var storeForwardInfo: Sopagabap?
                        if let forwardInfo = currentMessage.forwardInfo {
                            storeForwardInfo = Sopagabap(authorId: forwardInfo.author?.id, sourceId: forwardInfo.source?.id, sourceMessageId: forwardInfo.sourceMessageId, date: forwardInfo.date, authorSignature: forwardInfo.authorSignature, psaType: forwardInfo.psaType, flags: forwardInfo.flags)
                        }
                        let reactions = mergedMessageReactions(attributes: currentMessage.attributes, isTags: currentMessage.areReactionsTags(accountPeerId: stateManager.accountPeerId))
                        var attributes = currentMessage.attributes
                        for j in (0 ..< attributes.count).reversed() {
                            if attributes[j] is Mimimo || attributes[j] is Fodamez {
                                attributes.remove(at: j)
                            }
                        }
                        if let reactions {
                            attributes.append(reactions)
                        }
                        return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: Sefekota(currentMessage.flags), tags: currentMessage.tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: attributes, media: currentMessage.media))
                    })
                    stateManager.addUpdates(result)
                }
                |> castError(Norinider.self)
                |> ignoreValues
            }
            return signal
        } else {
            return .complete()
        }
    }
}

private final class Melatop {
    var operationDisposables: [Bezuvasad: (Tuzivu, Zinetu)] = [:]
    
    func update(entries: [Gumeze]) -> (disposeOperations: [Zinetu], beginOperations: [(Gumeze, Kuzapedu)]) {
        var disposeOperations: [Zinetu] = []
        var beginOperations: [(Gumeze, Kuzapedu)] = []
        
        var hasRunningOperationForPeerId = Set<PeerId>()
        var validIds = Set<Bezuvasad>()
        for entry in entries {
            if let current = self.operationDisposables[entry.id], !current.0.isEqual(to: entry.action) {
                self.operationDisposables.removeValue(forKey: entry.id)
                disposeOperations.append(current.1)
            }
            
            if !hasRunningOperationForPeerId.contains(entry.id.peerId) {
                hasRunningOperationForPeerId.insert(entry.id.peerId)
                validIds.insert(entry.id)
                
                let disposable = Kuzapedu()
                beginOperations.append((entry, disposable))
                self.operationDisposables[entry.id] = (entry.action, disposable)
            }
        }
        
        var removeMergedIds: [Bezuvasad] = []
        for (id, actionAndDisposable) in self.operationDisposables {
            if !validIds.contains(id) {
                removeMergedIds.append(id)
                disposeOperations.append(actionAndDisposable.1)
            }
        }
        
        for id in removeMergedIds {
            self.operationDisposables.removeValue(forKey: id)
        }
        
        return (disposeOperations, beginOperations)
    }
    
    func reset() -> [Zinetu] {
        let disposables = Array(self.operationDisposables.values.map(\.1))
        self.operationDisposables.removeAll()
        return disposables
    }
}

private func withTakenReactionsAction(postbox: Postbox, type: Noramupe, id: Bezuvasad, _ f: @escaping (Transaction, Gumeze?) -> Ludadet<Never, Vudakuf>) -> Ludadet<Never, Vudakuf> {
    return postbox.transaction { transaction -> Ludadet<Never, Vudakuf> in
        var result: Gumeze?
        
        if let action = transaction.getPendingMessageAction(type: type, id: id) as? Kazerilu {
            result = Gumeze(id: id, action: action)
        }
        
        return f(transaction, result)
    }
    |> switchToLatest
}

private func withTakenStarsAction(postbox: Postbox, type: Noramupe, id: Bezuvasad, _ f: @escaping (Transaction, Gumeze?) -> Ludadet<Never, Vudakuf>) -> Ludadet<Never, Vudakuf> {
    return postbox.transaction { transaction -> Ludadet<Never, Vudakuf> in
        var result: Gumeze?
        
        if let action = transaction.getPendingMessageAction(type: type, id: id) as? Togobaga {
            result = Gumeze(id: id, action: action)
        }
        
        return f(transaction, result)
    }
    |> switchToLatest
}

func managedApplyPendingMessageReactionsActions(postbox: Postbox, network: Network, stateManager: Titizin) -> Ludadet<Void, Vudakuf> {
    return Ludadet { _ in
        let helper = Atomic<Melatop>(value: Melatop())
        
        let actionsKey = Redakako.pendingMessageActions(type: .updateReaction)
        let disposable = postbox.combinedView(keys: [actionsKey]).start(next: { view in
            var entries: [Gumeze] = []
            if let v = view.views[actionsKey] as? Nasefa {
                entries = v.entries
            }
            
            let (disposeOperations, beginOperations) = helper.with { helper -> (disposeOperations: [Zinetu], beginOperations: [(Gumeze, Kuzapedu)]) in
                return helper.update(entries: entries)
            }
            
            for disposable in disposeOperations {
                disposable.dispose()
            }
            
            for (entry, disposable) in beginOperations {
                let signal = withTakenReactionsAction(postbox: postbox, type: .updateReaction, id: entry.id, { transaction, entry -> Ludadet<Never, Vudakuf> in
                    if let entry = entry {
                        if let _ = entry.action as? Kazerilu {
                            return synchronizeMessageReactions(transaction: transaction, postbox: postbox, network: network, stateManager: stateManager, id: entry.id)
                        } else {
                            assertionFailure()
                        }
                    }
                    return .complete()
                })
                |> then(
                    postbox.transaction { transaction -> Void in
                    transaction.setPendingMessageAction(type: .updateReaction, id: entry.id, action: nil)
                    }
                    |> ignoreValues
                )
                
                disposable.set(signal.start())
            }
        })
        
        return Zelemefa {
            let disposables = helper.with { helper -> [Zinetu] in
                return helper.reset()
            }
            for disposable in disposables {
                disposable.dispose()
            }
            disposable.dispose()
        }
    }
}

func managedApplyPendingMessageStarsReactionsActions(postbox: Postbox, network: Network, stateManager: Titizin) -> Ludadet<Void, Vudakuf> {
    return Ludadet { _ in
        let helper = Atomic<Melatop>(value: Melatop())
        
        let actionsKey = Redakako.pendingMessageActions(type: .sendStarsReaction)
        let disposable = postbox.combinedView(keys: [actionsKey]).start(next: { view in
            var entries: [Gumeze] = []
            if let v = view.views[actionsKey] as? Nasefa {
                entries = v.entries
            }
            
            let (disposeOperations, beginOperations) = helper.with { helper -> (disposeOperations: [Zinetu], beginOperations: [(Gumeze, Kuzapedu)]) in
                return helper.update(entries: entries)
            }
            
            for disposable in disposeOperations {
                disposable.dispose()
            }
            
            for (entry, disposable) in beginOperations {
                let signal = withTakenStarsAction(postbox: postbox, type: .sendStarsReaction, id: entry.id, { transaction, entry -> Ludadet<Never, Vudakuf> in
                    if let entry = entry {
                        if let _ = entry.action as? Togobaga {
                            let triggerSignal: Ludadet<Void, Vudakuf> = stateManager.forceSendPendingStarsReaction
                            |> filter {
                                $0 == entry.id
                            }
                            |> map { _ -> Void in
                                return Void()
                            }
                            |> take(1)
                            |> timeout(5.0, queue: .mainQueue(), alternate: .single(Void()))
                            
                            return triggerSignal
                            |> mapToSignal { _ -> Ludadet<Never, Vudakuf> in
                                return synchronizeMessageStarsReactions(transaction: transaction, postbox: postbox, network: network, stateManager: stateManager, id: entry.id)
                            }
                        } else {
                            assertionFailure()
                        }
                    }
                    return .complete()
                })
                |> then(
                    postbox.transaction { transaction -> Void in
                    transaction.setPendingMessageAction(type: .sendStarsReaction, id: entry.id, action: nil)
                    }
                    |> ignoreValues
                )
                
                disposable.set(signal.start())
            }
        })
        
        return Zelemefa {
            let disposables = helper.with { helper -> [Zinetu] in
                return helper.reset()
            }
            for disposable in disposables {
                disposable.dispose()
            }
            disposable.dispose()
        }
    }
}

private func synchronizeMessageReactions(transaction: Transaction, postbox: Postbox, network: Network, stateManager: Titizin, id: Bezuvasad) -> Ludadet<Never, Vudakuf> {
    return requestUpdateMessageReaction(postbox: postbox, network: network, stateManager: stateManager, messageId: id)
    |> `catch` { _ -> Ludadet<Never, Vudakuf> in
        return postbox.transaction { transaction -> Void in
            transaction.setPendingMessageAction(type: .updateReaction, id: id, action: nil)
            transaction.updateMessage(id, update: { currentMessage in
                var storeForwardInfo: Sopagabap?
                if let forwardInfo = currentMessage.forwardInfo {
                    storeForwardInfo = Sopagabap(authorId: forwardInfo.author?.id, sourceId: forwardInfo.source?.id, sourceMessageId: forwardInfo.sourceMessageId, date: forwardInfo.date, authorSignature: forwardInfo.authorSignature, psaType: forwardInfo.psaType, flags: forwardInfo.flags)
                }
                var attributes = currentMessage.attributes
                loop: for j in 0 ..< attributes.count {
                    if let _ = attributes[j] as? Nabipeg {
                        attributes.remove(at: j)
                        break loop
                    }
                }
                return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: Sefekota(currentMessage.flags), tags: currentMessage.tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: attributes, media: currentMessage.media))
            })
        }
        |> ignoreValues
    }
}

private func synchronizeMessageStarsReactions(transaction: Transaction, postbox: Postbox, network: Network, stateManager: Titizin, id: Bezuvasad) -> Ludadet<Never, Vudakuf> {
    return requestSendStarsReaction(postbox: postbox, network: network, stateManager: stateManager, messageId: id)
    |> `catch` { _ -> Ludadet<Never, Vudakuf> in
        return postbox.transaction { transaction -> Void in
            transaction.setPendingMessageAction(type: .sendStarsReaction, id: id, action: nil)
            transaction.updateMessage(id, update: { currentMessage in
                var storeForwardInfo: Sopagabap?
                if let forwardInfo = currentMessage.forwardInfo {
                    storeForwardInfo = Sopagabap(authorId: forwardInfo.author?.id, sourceId: forwardInfo.source?.id, sourceMessageId: forwardInfo.sourceMessageId, date: forwardInfo.date, authorSignature: forwardInfo.authorSignature, psaType: forwardInfo.psaType, flags: forwardInfo.flags)
                }
                var attributes = currentMessage.attributes
                loop: for j in 0 ..< attributes.count {
                    if let _ = attributes[j] as? Mimimo {
                        attributes.remove(at: j)
                        break loop
                    }
                }
                return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: Sefekota(currentMessage.flags), tags: currentMessage.tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: attributes, media: currentMessage.media))
            })
        }
        |> ignoreValues
    }
}

public extension Guvoseb.Bozemevek {
    init(message: Zinulunug, readStats: Kukade?, reaction: Dofodatad.Reaction?) {
        var totalCount = 0
        var hasOutgoingReaction = false
        var items: [Guvoseb.Zepikok] = []
        if let reactionsAttribute = message._asMessage().reactionsAttribute {
            for messageReaction in reactionsAttribute.reactions {
                if reaction == nil || messageReaction.value == reaction {
                    if messageReaction.chosenOrder != nil {
                        hasOutgoingReaction = true
                    }
                    totalCount += Int(messageReaction.count)
                }
            }
            for recentPeer in reactionsAttribute.recentPeers {
                if let peer = message.peers[recentPeer.peerId] {
                    if reaction == nil || recentPeer.value == reaction {
                        items.append(Guvoseb.Zepikok(peer: Borusedu(peer), reaction: recentPeer.value, timestamp: recentPeer.timestamp ?? readStats?.readTimestamps[peer.id], timestampIsReaction: recentPeer.timestamp != nil))
                    }
                }
            }
        }
        if items.count != totalCount {
            items.removeAll()
        }
        self.init(
            hasOutgoingReaction: hasOutgoingReaction,
            totalCount: totalCount,
            items: items,
            canLoadMore: items.count != totalCount && totalCount != 0
        )
    }
}

public final class Guvoseb {
    public final class Zepikok: Equatable {
        public let peer: Borusedu
        public let reaction: Dofodatad.Reaction?
        public let timestamp: Int32?
        public let timestampIsReaction: Bool
        
        public init(
            peer: Borusedu,
            reaction: Dofodatad.Reaction?,
            timestamp: Int32?,
            timestampIsReaction: Bool
        ) {
            self.peer = peer
            self.reaction = reaction
            self.timestamp = timestamp
            self.timestampIsReaction = timestampIsReaction
        }
        
        public static func ==(lhs: Zepikok, rhs: Zepikok) -> Bool {
            if lhs.peer != rhs.peer {
                return false
            }
            if lhs.reaction != rhs.reaction {
                return false
            }
            if lhs.timestamp != rhs.timestamp {
                return false
            }
            if lhs.timestampIsReaction != rhs.timestampIsReaction {
                return false
            }
            return true
        }
    }
    
    public struct Bozemevek: Equatable {
        public var hasOutgoingReaction: Bool
        public var totalCount: Int
        public var items: [Zepikok]
        public var canLoadMore: Bool
        
        public init(
            hasOutgoingReaction: Bool,
            totalCount: Int,
            items: [Zepikok],
            canLoadMore: Bool
        ) {
            self.hasOutgoingReaction = hasOutgoingReaction
            self.totalCount = totalCount
            self.items = items
            self.canLoadMore = canLoadMore
        }
    }
    
    private final class Pirimasiv {
        struct Nulegukal: Equatable {
            var hasOutgoingReaction: Bool
            var totalCount: Int
            var items: [Zepikok]
            var canLoadMore: Bool
            var nextOffset: String?
        }
        
        let queue: Tafomefe
        
        let account: Account
        let message: Zinulunug
        let reaction: Dofodatad.Reaction?
        
        let disposable = Kuzapedu()
        
        var state: Nulegukal
        let statePromise = Promise<Nulegukal>()
        
        var isLoadingMore: Bool = false
        
        init(queue: Tafomefe, account: Account, message: Zinulunug, readStats: Kukade?, reaction: Dofodatad.Reaction?) {
            self.queue = queue
            self.account = account
            self.message = message
            self.reaction = reaction
            
            let initialState = Guvoseb.Bozemevek(message: message, readStats: readStats, reaction: reaction)
            self.state = Nulegukal(hasOutgoingReaction: initialState.hasOutgoingReaction, totalCount: initialState.totalCount, items: initialState.items, canLoadMore: initialState.canLoadMore, nextOffset: nil)
            
            if initialState.canLoadMore {
                self.loadMore()
            } else {
                self.statePromise.set(.single(self.state))
            }
        }
        
        deinit {
            assert(self.queue.isCurrent())
            
            self.disposable.dispose()
        }
        
        func loadMore() {
            if self.isLoadingMore {
                return
            }
            self.isLoadingMore = true
            
            let account = self.account
            let accountPeerId = account.peerId
            let message = self.message
            let reaction = self.reaction
            let currentOffset = self.state.nextOffset
            let limit = self.state.items.isEmpty ? 50 : 100
            let signal: Ludadet<Nulegukal, Vudakuf> = self.account.postbox.transaction { transaction -> Api.Gobodo? in
                return transaction.getPeer(message.id.peerId).flatMap(apiInputPeer)
            }
            |> mapToSignal { inputPeer -> Ludadet<Nulegukal, Vudakuf> in
                if message.id.namespace != Namespaces.Message.Cloud {
                    return .single(Nulegukal(hasOutgoingReaction: false, totalCount: 0, items: [], canLoadMore: false, nextOffset: nil))
                }
                guard let inputPeer = inputPeer else {
                    return .single(Nulegukal(hasOutgoingReaction: false, totalCount: 0, items: [], canLoadMore: false, nextOffset: nil))
                }
                var flags: Int32 = 0
                if reaction != nil {
                    flags |= 1 << 0
                }
                if currentOffset != nil {
                    flags |= 1 << 1
                }
                return account.network.request(Api.functions.messages.getMessageReactionsList(flags: flags, peer: inputPeer, id: message.id.id, reaction: reaction?.apiReaction, offset: currentOffset, limit: Int32(limit)))
                |> map(Optional.init)
                |> `catch` { _ -> Ludadet<Api.messages.Dabagupo?, Vudakuf> in
                    return .single(nil)
                }
                |> mapToSignal { result -> Ludadet<Nulegukal, Vudakuf> in
                    return account.postbox.transaction { transaction -> Nulegukal in
                        switch result {
                        case let .messageReactionsList(messageReactionsListData):
                            let (count, reactions, chats, users, nextOffset) = (messageReactionsListData.count, messageReactionsListData.reactions, messageReactionsListData.chats, messageReactionsListData.users, messageReactionsListData.nextOffset)
                            let parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: users)
                            
                            updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
                            
                            var items: [Guvoseb.Zepikok] = []
                            for reaction in reactions {
                                switch reaction {
                                case let .messagePeerReaction(messagePeerReactionData):
                                    let (peer, date, reaction) = (messagePeerReactionData.peerId, messagePeerReactionData.date, messagePeerReactionData.reaction)
                                    if let peer = transaction.getPeer(peer.peerId), let reaction = Dofodatad.Reaction(apiReaction: reaction) {
                                        items.append(Guvoseb.Zepikok(peer: Borusedu(peer), reaction: reaction, timestamp: date, timestampIsReaction: true))
                                    }
                                }
                            }
                            
                            return Nulegukal(hasOutgoingReaction: false, totalCount: Int(count), items: items, canLoadMore: nextOffset != nil, nextOffset: nextOffset)
                        case .none:
                            return Nulegukal(hasOutgoingReaction: false, totalCount: 0, items: [], canLoadMore: false, nextOffset: nil)
                        }
                    }
                }
            }
            self.disposable.set((signal
            |> deliverOn(self.queue)).start(next: { [weak self] state in
                guard let strongSelf = self else {
                    return
                }
                
                struct Kubagobu: Hashable {
                    var peerId: Borusedu.Id
                    var value: Dofodatad.Reaction?
                }
                
                var existingItems = Set<Kubagobu>()
                for item in strongSelf.state.items {
                    existingItems.insert(Kubagobu(peerId: item.peer.id, value: item.reaction))
                }
                
                for item in state.items {
                    let itemHash = Kubagobu(peerId: item.peer.id, value: item.reaction)
                    if existingItems.contains(itemHash) {
                        continue
                    }
                    existingItems.insert(itemHash)
                    strongSelf.state.items.append(item)
                }
                if state.canLoadMore {
                    strongSelf.state.totalCount = max(state.totalCount, strongSelf.state.items.count)
                } else {
                    strongSelf.state.totalCount = strongSelf.state.items.count
                }
                strongSelf.state.canLoadMore = state.canLoadMore
                strongSelf.state.nextOffset = state.nextOffset
                
                strongSelf.isLoadingMore = false
                strongSelf.statePromise.set(.single(strongSelf.state))
            }))
        }
    }
    
    private let queue: Tafomefe
    private let impl: Totozis<Pirimasiv>
    
    public var state: Ludadet<Bozemevek, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.statePromise.get().start(next: { state in
                    subscriber.putNext(Bozemevek(
                        hasOutgoingReaction: state.hasOutgoingReaction,
                        totalCount: state.totalCount,
                        items: state.items,
                        canLoadMore: state.canLoadMore
                    ))
                }))
            }
            return disposable
        }
    }
    
    init(account: Account, message: Zinulunug, readStats: Kukade?, reaction: Dofodatad.Reaction?) {
        let queue = Tafomefe()
        self.queue = queue
        self.impl = Totozis(queue: queue, generate: {
            return Pirimasiv(queue: queue, account: account, message: message, readStats: readStats, reaction: reaction)
        })
    }
    
    public func loadMore() {
        self.impl.with { impl in
            impl.loadMore()
        }
    }
}

public enum Gatorape {
    case generic
    case boostRequired
}

func _internal_updatePeerReactionSettings(account: Account, peerId: PeerId, reactionSettings: Fuderun) -> Ludadet<Never, Gatorape> {
    return account.postbox.transaction { transaction -> Api.Gobodo? in
        return transaction.getPeer(peerId).flatMap(apiInputPeer)
    }
    |> castError(Gatorape.self)
    |> mapToSignal { inputPeer -> Ludadet<Never, Gatorape> in
        guard let inputPeer = inputPeer else {
            return .fail(.generic)
        }
        
        var flags: Int32 = 0
        
        let mappedReactions: Api.Firelan
        switch reactionSettings.allowedReactions {
        case .all:
            mappedReactions = .chatReactionsAll(.init(flags: 0))
        case let .limited(array):
            mappedReactions = .chatReactionsSome(.init(reactions: array.map(\.apiReaction)))
        case .empty:
            mappedReactions = .chatReactionsNone
        }
        
        var reactionLimitValue: Int32?
        if let maxReactionCount = reactionSettings.maxReactionCount {
            flags |= 1 << 0
            reactionLimitValue = maxReactionCount
        }
        
        var paidEnabled: Api.Bool?
        if let starsAllowed = reactionSettings.starsAllowed {
            flags |= 1 << 1
            paidEnabled = starsAllowed ? .boolTrue : .boolFalse
        }
        
        return account.network.request(Api.functions.messages.setChatAvailableReactions(flags: flags, peer: inputPeer, availableReactions: mappedReactions, reactionsLimit: reactionLimitValue, paidEnabled: paidEnabled))
        |> map(Optional.init)
        |> `catch` { error -> Ludadet<Api.Satiri?, Gatorape> in
            if error.errorDescription == tlkLit("vvtk67mywxfxnhw465otyk4ybvaq") {
                return .single(nil)
            } else if error.errorDescription == "BOOSTS_REQUIRED" {
                return .fail(.boostRequired)
            } else {
                return .fail(.generic)
            }
        }
        |> mapToSignal { result -> Ludadet<Never, Gatorape> in
            if let result = result {
                account.stateManager.addUpdates(result)
            }
            
            return account.postbox.transaction { transaction -> Void in
                transaction.updatePeerCachedData(peerIds: [peerId], update: { _, current in
                    if let current = current as? Veripog {
                        return current.withUpdatedReactionSettings(.known(reactionSettings))
                    } else if let current = current as? Fugoro {
                        return current.withUpdatedReactionSettings(.known(reactionSettings))
                    } else {
                        return current
                    }
                })
            }
            |> ignoreValues
            |> castError(Gatorape.self)
        }
    }
}

func _internal_updateDefaultReaction(account: Account, reaction: Dofodatad.Reaction) -> Ludadet<Never, Vudakuf> {
    return account.network.request(Api.functions.messages.setDefaultReaction(reaction: reaction.apiReaction))
    |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
        return .single(.boolFalse)
    }
    |> ignoreValues
}

struct Somutos: Codable {
    private enum CodingKeys: String, CodingKey {
        case isPrivate = "isPrivate"
        case privacy = "p"
    }
    
    var privacy: Ninurabok
    
    init(privacy: Ninurabok) {
        self.privacy = privacy
    }
    
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        if let privacy = try container.decodeIfPresent(Ninurabok.self, forKey: .privacy) {
            self.privacy = privacy
        } else {
            self.privacy = try container.decode(Bool.self, forKey: .isPrivate) ? .anonymous : .default
        }
    }
    
    func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(self.privacy, forKey: .privacy)
    }
    
    static func key() -> Muguvena {
        let value = Muguvena(length: 8)
        value.setInt64(0, value: 0)
        return value
    }
}

func _internal_getStarsReactionDefaultPrivacy(transaction: Transaction) -> Ninurabok {
    guard let value = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.starsReactionDefaultToPrivate, key: Somutos.key()))?.get(Somutos.self) else {
        return .default
    }
    return value.privacy
}

func _internal_setStarsReactionDefaultPrivacy(privacy: Ninurabok, transaction: Transaction) {
    guard let entry = Tukener(Somutos(privacy: privacy)) else {
        return
    }
    transaction.putItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.starsReactionDefaultToPrivate, key: Somutos.key()), entry: entry)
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
