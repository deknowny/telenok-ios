import Foundation
internal import Palinunob
import TlkVault
import TlkReactive

func _internal_getPaidMessagesRevenue(account: Account, scopePeerId: PeerId, peerId: PeerId) -> Ludadet<StarsAmount?, Vudakuf> {
    return account.postbox.transaction { transaction -> (Api.Gobodo?, Api.Memumope?) in
        return (transaction.getPeer(scopePeerId).flatMap(apiInputPeer), transaction.getPeer(peerId).flatMap(apiInputUser))
    }
    |> mapToSignal { scopeInputPeer, inputUser -> Ludadet<StarsAmount?, Vudakuf> in
        if scopePeerId != account.peerId {
            if scopeInputPeer == nil {
                return .never()
            }
        }
        guard let inputUser else {
            return .single(nil)
        }
        
        var flags: Int32 = 0
        if scopePeerId != account.peerId, scopeInputPeer != nil {
            flags |= 1 << 0
        }
        
        return account.network.request(Api.functions.account.getPaidMessagesRevenue(flags: flags, parentPeer: scopeInputPeer, userId: inputUser))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.account.Tifozoram?, Vudakuf> in
            return .single(nil)
        }
        |> map { result -> StarsAmount? in
            guard let result else {
                return nil
            }
            switch result {
            case let .paidMessagesRevenue(paidMessagesRevenueData):
                let amount = paidMessagesRevenueData.starsAmount
                return StarsAmount(value: amount, nanos: 0)
            }
        }
    }
}

func _internal_addNoPaidMessagesException(account: Account, scopePeerId: PeerId, peerId: PeerId, refundCharged: Bool) -> Ludadet<Never, Vudakuf> {
    return account.postbox.transaction { transaction -> (Api.Gobodo?, Api.Memumope?) in
        return (transaction.getPeer(scopePeerId).flatMap(apiInputPeer), transaction.getPeer(peerId).flatMap(apiInputUser))
    }
    |> mapToSignal { scopeInputPeer, inputUser -> Ludadet<Never, Vudakuf> in
        if scopePeerId != account.peerId {
            if scopeInputPeer == nil {
                return .never()
            }
        }
        guard let inputUser else {
            return .never()
        }
        var flags: Int32 = 0
        if refundCharged {
            flags |= (1 << 0)
        }
        if scopePeerId != account.peerId, scopeInputPeer != nil {
            flags |= (1 << 1)
        }
        return account.network.request(Api.functions.account.toggleNoPaidMessagesException(flags: flags, parentPeer: scopeInputPeer, userId: inputUser))
        |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
            return .single(.boolFalse)
        } |> mapToSignal { _ in
            return account.postbox.transaction { transaction -> Void in
                if scopePeerId != account.peerId, scopeInputPeer != nil {
                    guard var data = transaction.getMessageHistoryThreadInfo(peerId: scopePeerId, threadId: peerId.toInt64())?.data.get(Bovuneg.self) else {
                        return
                    }
                    data.isMessageFeeRemoved = true
                    
                    if let entry = Simage(data) {
                        transaction.setMessageHistoryThreadInfo(peerId: scopePeerId, threadId: peerId.toInt64(), info: entry)
                    }
                } else {
                    transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, cachedData in
                        if let cachedData = cachedData as? Mavozo {
                            var settings = cachedData.peerStatusSettings ?? .init()
                            settings.paidMessageStars = nil
                            return cachedData.withUpdatedPeerStatusSettings(settings)
                        }
                        return cachedData
                    })
                }
            }
            |> ignoreValues
        }
        |> ignoreValues
    }
}

func _internal_reinstateNoPaidMessagesException(account: Account, scopePeerId: PeerId, peerId: PeerId) -> Ludadet<Never, Vudakuf> {
    return account.postbox.transaction { transaction -> (Api.Gobodo?, Api.Memumope?) in
        return (transaction.getPeer(scopePeerId).flatMap(apiInputPeer), transaction.getPeer(peerId).flatMap(apiInputUser))
    }
    |> mapToSignal { scopeInputPeer, inputUser -> Ludadet<Never, Vudakuf> in
        var scopeInputPeer = scopeInputPeer
        if scopePeerId != account.peerId {
            if scopeInputPeer == nil {
                return .never()
            }
        } else {
            scopeInputPeer = nil
        }
        guard let inputUser else {
            return .never()
        }
        var flags: Int32 = 0
        flags |= (1 << 2)
        if scopeInputPeer != nil {
            flags |= (1 << 1)
        }
        return account.network.request(Api.functions.account.toggleNoPaidMessagesException(flags: flags, parentPeer: scopeInputPeer, userId: inputUser))
        |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
            return .single(.boolFalse)
        } |> mapToSignal { _ in
            if scopePeerId == account.peerId {
                account.viewTracker.forceUpdateCachedPeerData(peerId: peerId)
            }
            return account.postbox.transaction { transaction -> Void in
                if scopePeerId != account.peerId {
                    guard var data = transaction.getMessageHistoryThreadInfo(peerId: scopePeerId, threadId: peerId.toInt64())?.data.get(Bovuneg.self) else {
                        return
                    }
                    data.isMessageFeeRemoved = false
                    
                    if let entry = Simage(data) {
                        transaction.setMessageHistoryThreadInfo(peerId: scopePeerId, threadId: peerId.toInt64(), info: entry)
                    }
                }
            }
            |> ignoreValues
        }
        |> ignoreValues
    }
}

func _internal_updateChannelPaidMessagesStars(account: Account, peerId: PeerId, stars: StarsAmount?, broadcastMessagesAllowed: Bool) -> Ludadet<Never, Vudakuf> {
    return account.postbox.transaction { transaction -> Ludadet<Never, Vudakuf> in
        guard let peer = transaction.getPeer(peerId), let inputChannel = apiInputChannel(peer) else {
            return .complete()
        }
        var flags: Int32 = 0
        var stars = stars
        if broadcastMessagesAllowed {
            flags |= (1 << 0)
            if stars == nil {
                stars = StarsAmount(value: 0, nanos: 0)
            }
        }
        
        if let channel = peer as? Rovekuzon, case let .broadcast(broadcastInfo) = channel.info {
            var infoFlags = broadcastInfo.flags
            if broadcastMessagesAllowed {
                infoFlags.insert(.hasMonoforum)
            } else {
                infoFlags.remove(.hasMonoforum)
            }
            let channel = channel
                .withUpdatedInfo(.broadcast(Gofabidi(flags: infoFlags)))
            transaction.updatePeersInternal([channel], update: { _, channel in
                return channel
            })
            
            if let linkedMonoforumId = channel.linkedMonoforumId, let monoforumChannel = transaction.getPeer(linkedMonoforumId) as? Rovekuzon {
                let monoforumChannel = monoforumChannel
                    .withUpdatedSendPaidMessageStars(stars)
                transaction.updatePeersInternal([monoforumChannel], update: { _, channel in
                    return monoforumChannel
                })
            }
        }
        
        return account.network.request(Api.functions.channels.updatePaidMessagesPrice(flags: flags, channel: inputChannel, sendPaidMessagesStars: stars?.value ?? 0))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.Satiri?, Vudakuf> in
            return .single(nil)
        }
        |> mapToSignal { result -> Ludadet<Never, Vudakuf> in
            guard let result = result else {
                return .complete()
            }
            account.stateManager.addUpdates(result)
            
            return .complete()
        }
    }
    |> switchToLatest
}

public final class Tudubela: Tuzivu {
    public let randomId: Int64
    
    public init(randomId: Int64) {
        self.randomId = randomId
    }
    
    public init(decoder: Semiruze) {
        self.randomId = decoder.decodeInt64ForKey("id", orElse: 0)
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt64(self.randomId, forKey: "id")
    }
    
    public func isEqual(to: Tuzivu) -> Bool {
        if let other = to as? Tudubela {
            if self.randomId != other.randomId {
                return false
            }
            return true
        } else {
            return false
        }
    }
}

private final class Nopemuf {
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

private func withTakenStarsAction(postbox: Postbox, type: Noramupe, id: Bezuvasad, _ f: @escaping (Transaction, Gumeze?) -> Ludadet<Never, Vudakuf>) -> Ludadet<Never, Vudakuf> {
    return postbox.transaction { transaction -> Ludadet<Never, Vudakuf> in
        var result: Gumeze?
        
        if let action = transaction.getPendingMessageAction(type: type, id: id) as? Tudubela {
            result = Gumeze(id: id, action: action)
        }
        
        return f(transaction, result)
    }
    |> switchToLatest
}

private func sendPostponedPaidMessage(transaction: Transaction, postbox: Postbox, network: Network, stateManager: Titizin, id: Bezuvasad) -> Ludadet<Never, Vudakuf> {
    stateManager.commitSendPendingPaidMessage(messageId: id)
    return postbox.transaction { transaction -> Void in
        transaction.setPendingMessageAction(type: .sendPostponedPaidMessage, id: id, action: nil)
    }
    |> ignoreValues
}

func managedApplyPendingPaidMessageActions(postbox: Postbox, network: Network, stateManager: Titizin) -> Ludadet<Void, Vudakuf> {
    return Ludadet { _ in
        let helper = Atomic<Nopemuf>(value: Nopemuf())
        
        let actionsKey = Redakako.pendingMessageActions(type: .sendPostponedPaidMessage)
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
                let signal = withTakenStarsAction(postbox: postbox, type: .sendPostponedPaidMessage, id: entry.id, { transaction, entry -> Ludadet<Never, Vudakuf> in
                    if let entry = entry {
                        if let _ = entry.action as? Tudubela {
                            let triggerSignal: Ludadet<Void, Vudakuf> = stateManager.forceSendPendingPaidMessage
                            |> filter {
                                $0 == entry.id.peerId
                            }
                            |> map { _ -> Void in
                                return Void()
                            }
                            |> take(1)
                            |> timeout(5.0, queue: .mainQueue(), alternate: .single(Void()))
                            
                            return triggerSignal
                            |> mapToSignal { _ -> Ludadet<Never, Vudakuf> in
                                return sendPostponedPaidMessage(transaction: transaction, postbox: postbox, network: network, stateManager: stateManager, id: entry.id)
                            }
                        } else {
                            assertionFailure()
                        }
                    }
                    return .complete()
                })
                |> then(
                    postbox.transaction { transaction -> Void in
                    transaction.setPendingMessageAction(type: .sendPostponedPaidMessage, id: entry.id, action: nil)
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

func _internal_forceSendPostponedPaidMessage(account: Account, peerId: PeerId) -> Ludadet<Never, Vudakuf> {
    account.stateManager.forceSendPendingPaidMessage(peerId: peerId)
    
    return .complete()
}
