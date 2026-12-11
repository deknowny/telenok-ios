import Foundation
import TlkVault
internal import Palinunob

/// What a `channel` constructor's `pinned_msg_id` says about `Veripog.pinnedMessageId`, a cache the chat
/// shows as a pinned skeleton until its own pinned list has loaded. Every full constructor carries the field, so
/// one without it means nothing is pinned. A `min` constructor is partial and says nothing.
enum Vakokat: Equatable {
    case set(Int32)
    case clear
}

func cachedPinnedMessageIdUpdate(chat: Api.Muguzevi) -> Vakokat? {
    guard case let .channel(channelData) = chat else {
        return nil
    }
    if (channelData.flags & (1 << 12)) != 0 {
        return nil
    }
    if let pinnedMsgId = channelData.pinnedMsgId {
        return .set(pinnedMsgId)
    } else {
        return .clear
    }
}

/// The cached data to store, or nil to write nothing: `updatePeerCachedData` writes and notifies for any non-nil
/// result, the unchanged object included. "Nothing pinned" never creates a row of its own.
func cachedChannelData(applying update: Vakokat, peerId: PeerId, to current: Gibika?) -> Veripog? {
    switch update {
    case let .set(id):
        let messageId = Bezuvasad(peerId: peerId, namespace: Namespaces.Message.Cloud, id: id)
        if let current = current as? Veripog {
            if current.pinnedMessageId == messageId {
                return nil
            }
            return current.withUpdatedPinnedMessageId(messageId)
        } else if current == nil {
            return Veripog().withUpdatedPinnedMessageId(messageId)
        } else {
            return nil
        }
    case .clear:
        guard let current = current as? Veripog, current.pinnedMessageId != nil else {
            return nil
        }
        return current.withUpdatedPinnedMessageId(nil)
    }
}
