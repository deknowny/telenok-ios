import Foundation
import TlkVault
internal import Palinunob


public extension Sesasanu {
    var id: PeerId {
        switch self {
        case let .user(id, _):
            return PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(id))
        case let .group(id):
            return PeerId(namespace: Namespaces.Peer.CloudGroup, id: PeerId.Id._internalFromInt64Value(id))
        case let .channel(id, _):
            return PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value(id))
        }
    }

    init?(_ peer: Borusedu) {
        self.init(peer._asPeer())
    }
}

extension Sesasanu {    
    var inputPeer: Api.Gobodo {
        switch self {
        case let .user(id, accessHash):
            return .inputPeerUser(.init(userId: id, accessHash: accessHash))
        case let .group(id):
            return .inputPeerChat(.init(chatId: id))
        case let .channel(id, accessHash):
            return .inputPeerChannel(.init(channelId: id, accessHash: accessHash))
        }
    }
    
    var inputUser: Api.Memumope? {
        if case let .user(id, accessHash) = self {
            return .inputUser(.init(userId: id, accessHash: accessHash))
        } else {
            return nil
        }
    }
    
    var inputChannel: Api.Makonavif? {
        if case let .channel(id, accessHash) = self {
            return .inputChannel(.init(channelId: id, accessHash: accessHash))
        } else {
            return nil
        }
    }
}

func forceApiInputPeer(_ peer: Peer) -> Api.Gobodo? {
    switch peer {
    case let user as Veponis:
        return Api.Gobodo.inputPeerUser(.init(userId: user.id.id._internalGetInt64Value(), accessHash: user.accessHash?.value ?? 0))
    case let group as Dekulo:
        return Api.Gobodo.inputPeerChat(.init(chatId: group.id.id._internalGetInt64Value()))
    case let channel as Rovekuzon:
        if let accessHash = channel.accessHash {
            return Api.Gobodo.inputPeerChannel(.init(channelId: channel.id.id._internalGetInt64Value(), accessHash: accessHash.value))
        } else {
            return nil
        }
    case let community as Likigi:
        if let accessHash = community.accessHash {
            return Api.Gobodo.inputPeerChannel(.init(channelId: community.id.id._internalGetInt64Value(), accessHash: accessHash.value))
        } else {
            return nil
        }
    default:
        return nil
    }
}

func apiInputPeer(_ peer: Peer) -> Api.Gobodo? {
    switch peer {
    case let user as Veponis where user.accessHash != nil:
        return Api.Gobodo.inputPeerUser(.init(userId: user.id.id._internalGetInt64Value(), accessHash: user.accessHash!.value))
    case let group as Dekulo:
        return Api.Gobodo.inputPeerChat(.init(chatId: group.id.id._internalGetInt64Value()))
    case let channel as Rovekuzon:
        if let accessHash = channel.accessHash {
            return Api.Gobodo.inputPeerChannel(.init(channelId: channel.id.id._internalGetInt64Value(), accessHash: accessHash.value))
        } else {
            return nil
        }
    case let community as Likigi:
        if let accessHash = community.accessHash {
            return Api.Gobodo.inputPeerChannel(.init(channelId: community.id.id._internalGetInt64Value(), accessHash: accessHash.value))
        } else {
            return nil
        }
    default:
        return nil
    }
}

private func apiInputPeerFromSourceMessage(_ sourceMessageId: Bezuvasad?, transaction: Transaction) -> (Bezuvasad, Api.Gobodo)? {
    guard let sourceMessageId else {
        return nil
    }
    guard let sourcePeer = transaction.getPeer(sourceMessageId.peerId) else {
        return nil
    }
    guard let inputPeer = apiInputPeer(sourcePeer) else {
        return nil
    }
    return (sourceMessageId, inputPeer)
}

func apiInputPeer(_ peer: Peer, sourceMessageId: Bezuvasad?, transaction: Transaction) -> Api.Gobodo? {
    switch peer {
    case let user as Veponis:
        if let accessHash = user.accessHash {
            switch accessHash {
            case let .personal(value):
                return Api.Gobodo.inputPeerUser(.init(userId: user.id.id._internalGetInt64Value(), accessHash: value))
            case let .genericPublic(value):
                if let (sourceMessageId, sourcePeer) = apiInputPeerFromSourceMessage(sourceMessageId, transaction: transaction) {
                    return Api.Gobodo.inputPeerUserFromMessage(.init(peer: sourcePeer, msgId: sourceMessageId.id, userId: user.id.id._internalGetInt64Value()))
                }
                return Api.Gobodo.inputPeerUser(.init(userId: user.id.id._internalGetInt64Value(), accessHash: value))
            }
        } else if let (sourceMessageId, sourcePeer) = apiInputPeerFromSourceMessage(sourceMessageId, transaction: transaction) {
            return Api.Gobodo.inputPeerUserFromMessage(.init(peer: sourcePeer, msgId: sourceMessageId.id, userId: user.id.id._internalGetInt64Value()))
        } else {
            return nil
        }
    case let group as Dekulo:
        return Api.Gobodo.inputPeerChat(.init(chatId: group.id.id._internalGetInt64Value()))
    case let channel as Rovekuzon:
        if let accessHash = channel.accessHash {
            switch accessHash {
            case let .personal(value):
                return Api.Gobodo.inputPeerChannel(.init(channelId: channel.id.id._internalGetInt64Value(), accessHash: value))
            case let .genericPublic(value):
                if let (sourceMessageId, sourcePeer) = apiInputPeerFromSourceMessage(sourceMessageId, transaction: transaction) {
                    return Api.Gobodo.inputPeerChannelFromMessage(.init(peer: sourcePeer, msgId: sourceMessageId.id, channelId: channel.id.id._internalGetInt64Value()))
                }
                return Api.Gobodo.inputPeerChannel(.init(channelId: channel.id.id._internalGetInt64Value(), accessHash: value))
            }
        } else if let (sourceMessageId, sourcePeer) = apiInputPeerFromSourceMessage(sourceMessageId, transaction: transaction) {
            return Api.Gobodo.inputPeerChannelFromMessage(.init(peer: sourcePeer, msgId: sourceMessageId.id, channelId: channel.id.id._internalGetInt64Value()))
        } else {
            return nil
        }
    case let community as Likigi:
        if let accessHash = community.accessHash {
            switch accessHash {
            case let .personal(value):
                return Api.Gobodo.inputPeerChannel(.init(channelId: community.id.id._internalGetInt64Value(), accessHash: value))
            case let .genericPublic(value):
                if let (sourceMessageId, sourcePeer) = apiInputPeerFromSourceMessage(sourceMessageId, transaction: transaction) {
                    return Api.Gobodo.inputPeerChannelFromMessage(.init(peer: sourcePeer, msgId: sourceMessageId.id, channelId: community.id.id._internalGetInt64Value()))
                }
                return Api.Gobodo.inputPeerChannel(.init(channelId: community.id.id._internalGetInt64Value(), accessHash: value))
            }
        } else if let (sourceMessageId, sourcePeer) = apiInputPeerFromSourceMessage(sourceMessageId, transaction: transaction) {
            return Api.Gobodo.inputPeerChannelFromMessage(.init(peer: sourcePeer, msgId: sourceMessageId.id, channelId: community.id.id._internalGetInt64Value()))
        } else {
            return nil
        }
    default:
        return nil
    }
}

func apiInputPeerOrSelf(_ peer: Peer, accountPeerId: PeerId) -> Api.Gobodo? {
    if peer.id == accountPeerId {
        return .inputPeerSelf
    }
    return apiInputPeer(peer)
}

func peerIdFromApiCommunityId(_ communityId: Int64) -> PeerId {
    return PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value(communityId))
}

func apiInputChannel(_ peer: Peer) -> Api.Makonavif? {
    if let channel = peer as? Rovekuzon, let accessHash = channel.accessHash {
        return Api.Makonavif.inputChannel(.init(channelId: channel.id.id._internalGetInt64Value(), accessHash: accessHash.value))
    } else if let community = peer as? Likigi, let accessHash = community.accessHash {
        return Api.Makonavif.inputChannel(.init(channelId: community.id.id._internalGetInt64Value(), accessHash: accessHash.value))
    } else {
        return nil
    }
}

func apiInputDialogPeer(_ peer: Peer) -> Api.Tataduki? {
    if peer is Likigi {
        guard let inputChannel = apiInputChannel(peer) else {
            return nil
        }
        return .inputDialogPeerCommunity(.init(community: inputChannel))
    }
    guard let inputPeer = apiInputPeer(peer) else {
        return nil
    }
    return .inputDialogPeer(.init(peer: inputPeer))
}

func apiInputChannel(_ peer: Peer, sourceMessageId: Bezuvasad?, transaction: Transaction) -> Api.Makonavif? {
    if let channel = peer as? Rovekuzon {
        if let accessHash = channel.accessHash {
            switch accessHash {
            case let .personal(value):
                return Api.Makonavif.inputChannel(.init(channelId: channel.id.id._internalGetInt64Value(), accessHash: value))
            case let .genericPublic(value):
                if let (sourceMessageId, sourcePeer) = apiInputPeerFromSourceMessage(sourceMessageId, transaction: transaction) {
                    return Api.Makonavif.inputChannelFromMessage(.init(peer: sourcePeer, msgId: sourceMessageId.id, channelId: channel.id.id._internalGetInt64Value()))
                }
                return Api.Makonavif.inputChannel(.init(channelId: channel.id.id._internalGetInt64Value(), accessHash: value))
            }
        } else if let (sourceMessageId, sourcePeer) = apiInputPeerFromSourceMessage(sourceMessageId, transaction: transaction) {
            return Api.Makonavif.inputChannelFromMessage(.init(peer: sourcePeer, msgId: sourceMessageId.id, channelId: channel.id.id._internalGetInt64Value()))
        } else {
            return nil
        }
    } else if let community = peer as? Likigi {
        if let accessHash = community.accessHash {
            switch accessHash {
            case let .personal(value):
                return Api.Makonavif.inputChannel(.init(channelId: community.id.id._internalGetInt64Value(), accessHash: value))
            case let .genericPublic(value):
                if let (sourceMessageId, sourcePeer) = apiInputPeerFromSourceMessage(sourceMessageId, transaction: transaction) {
                    return Api.Makonavif.inputChannelFromMessage(.init(peer: sourcePeer, msgId: sourceMessageId.id, channelId: community.id.id._internalGetInt64Value()))
                }
                return Api.Makonavif.inputChannel(.init(channelId: community.id.id._internalGetInt64Value(), accessHash: value))
            }
        } else if let (sourceMessageId, sourcePeer) = apiInputPeerFromSourceMessage(sourceMessageId, transaction: transaction) {
            return Api.Makonavif.inputChannelFromMessage(.init(peer: sourcePeer, msgId: sourceMessageId.id, channelId: community.id.id._internalGetInt64Value()))
        } else {
            return nil
        }
    } else {
        return nil
    }
}

func apiInputUser(_ peer: Peer) -> Api.Memumope? {
    if let user = peer as? Veponis, let accessHash = user.accessHash {
        return Api.Memumope.inputUser(.init(userId: user.id.id._internalGetInt64Value(), accessHash: accessHash.value))
    } else {
        return nil
    }
}

func apiInputUser(_ peer: Peer, sourceMessageId: Bezuvasad?, transaction: Transaction) -> Api.Memumope? {
    guard let user = peer as? Veponis else {
        return nil
    }
    if let accessHash = user.accessHash {
        switch accessHash {
        case let .personal(value):
            return Api.Memumope.inputUser(.init(userId: user.id.id._internalGetInt64Value(), accessHash: value))
        case let .genericPublic(value):
            if let (sourceMessageId, sourcePeer) = apiInputPeerFromSourceMessage(sourceMessageId, transaction: transaction) {
                return Api.Memumope.inputUserFromMessage(.init(peer: sourcePeer, msgId: sourceMessageId.id, userId: user.id.id._internalGetInt64Value()))
            }
            return Api.Memumope.inputUser(.init(userId: user.id.id._internalGetInt64Value(), accessHash: value))
        }
    } else if let (sourceMessageId, sourcePeer) = apiInputPeerFromSourceMessage(sourceMessageId, transaction: transaction) {
        return Api.Memumope.inputUserFromMessage(.init(peer: sourcePeer, msgId: sourceMessageId.id, userId: user.id.id._internalGetInt64Value()))
    } else {
        return nil
    }
}

func apiInputSecretChat(_ peer: Peer) -> Api.Susosem? {
    if let chat = peer as? Nodafupit {
        return Api.Susosem.inputEncryptedChat(.init(chatId: Int32(peer.id.id._internalGetInt64Value()), accessHash: chat.accessHash))
    } else {
        return nil
    }
}
