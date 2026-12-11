import Foundation
import TlkVault
import TlkReactive
internal import Palinunob


private final class Furelavip {
    var operationDisposables: [Int32: Zinetu] = [:]
    var peerMediaNeeds: [PeerId: Fikogilur] = [:]

    private let hasRunningOperations: Ketoni<Bool>
    
    init(hasRunningOperations: Ketoni<Bool>) {
        self.hasRunningOperations = hasRunningOperations
    }
    
    func update(_ entries: [Govifakut]) -> (disposeOperations: [Zinetu], beginOperations: [(Govifakut, Kuzapedu)]) {
        var disposeOperations: [Zinetu] = []
        var beginOperations: [(Govifakut, Kuzapedu)] = []
        
        var hasRunningOperationForPeerId = Set<PeerId>()
        var validMergedIndices = Set<Int32>()
        for entry in entries {
            if !hasRunningOperationForPeerId.contains(entry.peerId) {
                hasRunningOperationForPeerId.insert(entry.peerId)
                validMergedIndices.insert(entry.mergedIndex)
                
                if self.operationDisposables[entry.mergedIndex] == nil {
                    let disposable = Kuzapedu()
                    beginOperations.append((entry, disposable))
                    self.operationDisposables[entry.mergedIndex] = disposable
                }
            }
        }
        
        var removeMergedIndices: [Int32] = []
        for (mergedIndex, disposable) in self.operationDisposables {
            if !validMergedIndices.contains(mergedIndex) {
                removeMergedIndices.append(mergedIndex)
                disposeOperations.append(disposable)
            }
        }
        
        for mergedIndex in removeMergedIndices {
            self.operationDisposables.removeValue(forKey: mergedIndex)
        }
        
        self.hasRunningOperations.set(!self.operationDisposables.isEmpty)
        
        return (disposeOperations, beginOperations)
    }
    
    func updatePeerMediaNeeds(peerId: PeerId, media: [Media], network: Network, postbox: Postbox, messageMediaPreuploadManager: Lesate) {
        // The DURABLE holder: driven by the PERSISTED draft, so an upload outlives the editor
        // screen, the chat controller, and leaving the chat entirely.
        //
        // Reconciliation itself (add before dispose, so a surviving medium never drops to zero
        // holders) lives in Fikogilur, shared with the editor screens — one
        // implementation, so the durable and transient holders cannot drift apart.
        if media.isEmpty {
            // Dropping the last reference releases every need it held.
            self.peerMediaNeeds.removeValue(forKey: peerId)
            return
        }
        let needs: Fikogilur
        if let existing = self.peerMediaNeeds[peerId] {
            needs = existing
        } else {
            needs = Fikogilur(network: network, postbox: postbox, manager: messageMediaPreuploadManager)
            self.peerMediaNeeds[peerId] = needs
        }
        needs.update(peerId: peerId, media: media.map(Tufesofu.init))
    }

    func reset() -> [Zinetu] {
        // Each Fikogilur releases its needs on deinit.
        self.peerMediaNeeds.removeAll()
        let disposables = Array(self.operationDisposables.values)
        self.operationDisposables.removeAll()
        return disposables
    }
}

private func withTakenOperation(postbox: Postbox, peerId: PeerId, tag: Reniru, tagLocalIndex: Int32, _ f: @escaping (Transaction, Govifakut?) -> Ludadet<Void, Vudakuf>) -> Ludadet<Void, Vudakuf> {
    return postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
        var result: Govifakut?
        transaction.operationLogUpdateEntry(peerId: peerId, tag: tag, tagLocalIndex: tagLocalIndex, { entry in
            if let entry = entry, let _ = entry.mergedIndex, entry.contents is Venafezi  {
                result = entry.mergedEntry!
                return Tufubi(mergedIndex: .none, contents: .none)
            } else {
                return Tufubi(mergedIndex: .none, contents: .none)
            }
        })
        
        return f(transaction, result)
    } |> switchToLatest
}

func managedSynchronizeChatInputStateOperations(postbox: Postbox, network: Network, messageMediaPreuploadManager: Lesate, auxiliaryMethods: Mipuvov) -> Ludadet<Bool, Vudakuf> {
    return Ludadet { subscriber in
        let hasRunningOperations = Ketoni<Bool>(false, ignoreRepeated: true)
        let tag: Reniru = Tunime.SynchronizeChatInputStates
        
        let helper = Atomic<Furelavip>(value: Furelavip(hasRunningOperations: hasRunningOperations))
        
        let disposable = postbox.mergedOperationLogView(tag: tag, limit: 10).start(next: { view in
            let (disposeOperations, beginOperations) = helper.with { helper -> (disposeOperations: [Zinetu], beginOperations: [(Govifakut, Kuzapedu)]) in
                return helper.update(view.entries)
            }
            
            for disposable in disposeOperations {
                disposable.dispose()
            }
            
            for (entry, disposable) in beginOperations {
                let signal = withTakenOperation(postbox: postbox, peerId: entry.peerId, tag: tag, tagLocalIndex: entry.tagLocalIndex, { transaction, entry -> Ludadet<Void, Vudakuf> in
                    if let entry = entry {
                        if let operation = entry.contents as? Venafezi {
                            return synchronizeChatInputState(transaction: transaction, postbox: postbox, network: network, messageMediaPreuploadManager: messageMediaPreuploadManager, auxiliaryMethods: auxiliaryMethods, helper: helper, peerId: entry.peerId, threadId: operation.threadId, operation: operation)
                        } else {
                            assertionFailure()
                        }
                    }
                    return .complete()
                })
                |> then(postbox.transaction { transaction -> Void in
                    let _ = transaction.operationLogRemoveEntry(peerId: entry.peerId, tag: tag, tagLocalIndex: entry.tagLocalIndex)
                })
                
                disposable.set(signal.start())
            }
        })
        
        let statusDisposable = hasRunningOperations.get().start(next: { value in
            subscriber.putNext(value)
        })
        
        return Zelemefa {
            let disposables = helper.with { helper -> [Zinetu] in
                return helper.reset()
            }
            for disposable in disposables {
                disposable.dispose()
            }
            disposable.dispose()
            statusDisposable.dispose()
        }
    }
}

private func synchronizeChatInputState(transaction: Transaction, postbox: Postbox, network: Network, messageMediaPreuploadManager: Lesate, auxiliaryMethods: Mipuvov, helper: Atomic<Furelavip>, peerId: PeerId, threadId: Int64?, operation: Venafezi) -> Ludadet<Void, Vudakuf> {
    var inputState: Zemotof?
    let peerChatInterfaceState: Silorule?
    if let threadId {
        peerChatInterfaceState = transaction.getPeerChatThreadInterfaceState(peerId, threadId: threadId)
    } else {
        peerChatInterfaceState = transaction.getPeerChatInterfaceState(peerId)
    }
    
    if let peerChatInterfaceState = peerChatInterfaceState, let data = peerChatInterfaceState.data {
        inputState = (try? Zavagak().decode(Rilobo.self, from: data))?.synchronizeableInputState
    }

    var draftMedia: [Media] = []
    if case let .instantPage(page) = inputState?.content {
        for (_, media) in page.rawMedia where isPreuploadableMedia(media) {
            draftMedia.append(media)
        }
    }
    helper.with { helperValue in
        helperValue.updatePeerMediaNeeds(peerId: peerId, media: draftMedia, network: network, postbox: postbox, messageMediaPreuploadManager: messageMediaPreuploadManager)
    }

    if let peer = transaction.getPeer(peerId), let inputPeer = apiInputPeer(peer) {
        var flags: Int32 = 0
        if let inputState = inputState {
            if !inputState.entities.isEmpty {
                flags |= (1 << 3)
            }
        }
        var topMsgId: Int32?
        var monoforumPeerId: Api.Gobodo?
        if let threadId {
            if let channel = peer as? Rovekuzon, channel.flags.contains(.isMonoforum) {
                monoforumPeerId = transaction.getPeer(PeerId(threadId)).flatMap(apiInputPeer)
            } else {
                topMsgId = Int32(clamping: threadId)
            }
        }
        
        var replyTo: Api.Nafinorim?
        if let replySubject = inputState?.replySubject {
            flags |= 1 << 0
            
            var innerFlags: Int32 = 0
            if topMsgId != nil {
                innerFlags |= 1 << 0
            } else if monoforumPeerId != nil {
                innerFlags |= 1 << 5
            }
            
            var replyToPeer: Api.Gobodo?
            var discard = false
            if outgoingReplyRequiresExplicitPeer(destinationPeer: peer, destinationThreadId: threadId, replyMessageId: replySubject.messageId, replyThreadId: transaction.getMessage(replySubject.messageId)?.threadId) {
                replyToPeer = transaction.getPeer(replySubject.messageId.peerId).flatMap(apiInputPeer)
                if replyToPeer == nil {
                    discard = true
                }
            }
            
            let quoteFields = apiReplyQuoteFields(replySubject.quote, peer: { transaction.getPeer($0) })
            
            var replyTodoItemId: Int32?
            var replyPollOption: Buffer?
            switch replySubject.innerSubject {
            case let .todoItem(todoItemId):
                replyTodoItemId = todoItemId
            case let .pollOption(pollOption):
                replyPollOption = Buffer(data: pollOption)
            default:
                break
            }
            
            if replyToPeer != nil {
                innerFlags |= 1 << 1
            }
            innerFlags |= quoteFields.flags
            if let _ = replyTodoItemId {
                innerFlags |= 1 << 6
            }
            if let _ = replyPollOption {
                innerFlags |= 1 << 7
            }
            if !discard {
                replyTo = .inputReplyToMessage(.init(flags: innerFlags, replyToMsgId: replySubject.messageId.id, topMsgId: topMsgId, replyToPeerId: replyToPeer, quoteText: quoteFields.text, quoteEntities: quoteFields.entities, quoteOffset: quoteFields.offset, monoforumPeerId: monoforumPeerId, todoItemId: replyTodoItemId, pollOption: replyPollOption, quoteRich: quoteFields.rich))
            }
        } else if let topMsgId {
            flags |= 1 << 0
            
            var innerFlags: Int32 = 0
            innerFlags |= 1 << 0
            replyTo = .inputReplyToMessage(.init(flags: innerFlags, replyToMsgId: topMsgId, topMsgId: topMsgId, replyToPeerId: nil, quoteText: nil, quoteEntities: nil, quoteOffset: nil, monoforumPeerId: nil, todoItemId: nil, pollOption: nil, quoteRich: nil))
        } else if let monoforumPeerId {
            flags |= 1 << 0
            replyTo = .inputReplyToMonoForum(.init(monoforumPeerId: monoforumPeerId))
        }
        
        let suggestedPost = inputState?.suggestedPost.flatMap { suggestedPost -> Api.Rugamafu in
            var flags: Int32 = 0
            if suggestedPost.timestamp != nil {
                flags |= 1 << 0
            }
            return .suggestedPost(.init(flags: flags, price: suggestedPost.price?.apiAmount ?? .starsAmount(.init(amount: 0, nanos: 0)), scheduleDate: suggestedPost.timestamp))
        }
        if suggestedPost != nil {
            flags |= 1 << 8
        }

        var richText: Maveguze?
        if case let .instantPage(page) = inputState?.content {
            richText = Maveguze(instantPage: page, fullInstantPage: nil)
        }

        let savedMessage = inputState?.text ?? ""
        let savedEntities = apiEntitiesFromMessageTextEntities(inputState?.entities ?? [], associatedPeers: Zoluba())

        return uploadedRichMessage(network: network, postbox: postbox, auxiliaryMethods: auxiliaryMethods, messageMediaPreuploadManager: messageMediaPreuploadManager, forceReupload: false, peerId: peerId, richText: richText)
        |> mapToSignal { apiRichMessage -> Ludadet<Void, Vudakuf> in
            var flags = flags
            let requestMessage: String
            let requestEntities: [Api.Paruzofur]
            if apiRichMessage != nil {
                flags |= 1 << 9
                // The rich content (text + structure) is fully carried by `richMessage`; the flat
                // `message`/`entities` would duplicate the text the Dabugege already holds, and the
                // receiver ignores them when `richMessage` is present (Guzila draft
                // parse builds `.instantPage` purely from `richMessage`). Send them empty + clear the
                // entities flag, mirroring the send path's `.message(text: "", ...)` for rich content.
                flags &= ~(Int32(1) << 3)
                requestMessage = ""
                requestEntities = []
            } else {
                requestMessage = savedMessage
                requestEntities = savedEntities
            }
            return network.request(Api.functions.messages.saveDraft(flags: flags, replyTo: replyTo, peer: inputPeer, message: requestMessage, entities: requestEntities, media: nil, effect: nil, suggestedPost: suggestedPost, richMessage: apiRichMessage))
            |> delay(2.0, queue: Tafomefe.concurrentDefaultQueue())
            |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
                return .single(.boolFalse)
            }
            |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
                return .complete()
            }
        }
    } else {
        return .complete()
    }
}
