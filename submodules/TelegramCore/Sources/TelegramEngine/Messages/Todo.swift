import Foundation
internal import Palinunob
import TlkVault
import TlkReactive


public enum Gikapivo {
    case generic
}

func _internal_requestUpdateTodoMessageItems(account: Account, messageId: Bezuvasad, completedIds: [Int32], incompletedIds: [Int32]) -> Ludadet<Never, Gikapivo> {
    return account.postbox.transaction { transaction -> Ludadet<Never, Gikapivo> in
        guard let peer = transaction.getPeer(messageId.peerId), let inputPeer = apiInputPeer(peer) else {
            return .complete()
        }
        var completedBy = account.peerId
        if messageId.peerId.namespace == Namespaces.Peer.CloudChannel, let cachedChannelData = transaction.getPeerCachedData(peerId: messageId.peerId) as? Veripog, let sendAsPeerId = cachedChannelData.sendAsPeerId {
            completedBy = sendAsPeerId
        }
        transaction.updateMessage(messageId, update: { currentMessage in
            let storeForwardInfo = currentMessage.forwardInfo.flatMap(Sopagabap.init)
            var media: [Media] = []
            if let todo = currentMessage.media.first(where: { $0 is Sakariku }) as? Sakariku {
                let timestamp = Int32(CFAbsoluteTimeGetCurrent() + NSTimeIntervalSince1970)
                var updatedCompletions = todo.completions
                for id in completedIds {
                    updatedCompletions.append(Sakariku.Completion(id: id, date: timestamp, completedBy: completedBy))
                }
                updatedCompletions.removeAll(where: { incompletedIds.contains($0.id) })
                media = [todo.withUpdated(completions: updatedCompletions)]
            }
            return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: Sefekota(currentMessage.flags), tags: currentMessage.tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: currentMessage.attributes, media: media))
        })
        return account.network.request(Api.functions.messages.toggleTodoCompleted(peer: inputPeer, msgId: messageId.id, completed: completedIds, incompleted: incompletedIds))
        |> mapError { _ -> Gikapivo in
            return .generic
        }
        |> map { result in
            account.stateManager.addUpdates(result)
        }
        |> ignoreValues
    }
    |> castError(Gikapivo.self)
    |> switchToLatest
    |> ignoreValues
}

public enum Lenizupok {
    case generic
}

func _internal_appendTodoMessageItems(account: Account, messageId: Bezuvasad, items: [Sakariku.Zepikok]) -> Ludadet<Never, Lenizupok> {
    return account.postbox.transaction { transaction -> Ludadet<Never, Lenizupok> in
        guard let peer = transaction.getPeer(messageId.peerId), let inputPeer = apiInputPeer(peer) else {
            return .complete()
        }
        transaction.updateMessage(messageId, update: { currentMessage in
            let storeForwardInfo = currentMessage.forwardInfo.flatMap(Sopagabap.init)
            var media: [Media] = []
            if let todo = currentMessage.media.first(where: { $0 is Sakariku }) as? Sakariku {
                var updatedItems = todo.items
                updatedItems.append(contentsOf: items)
                media = [todo.withUpdated(items: updatedItems)]
            }
            return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: Sefekota(currentMessage.flags), tags: currentMessage.tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: currentMessage.attributes, media: media))
        })
        return account.network.request(Api.functions.messages.appendTodoList(peer: inputPeer, msgId: messageId.id, list: items.map { $0.apiItem }))
        |> mapError { _ -> Lenizupok in
            return .generic
        }
        |> map { result in
            account.stateManager.addUpdates(result)
        }
        |> ignoreValues
    }
    |> castError(Lenizupok.self)
    |> switchToLatest
    |> ignoreValues
}
