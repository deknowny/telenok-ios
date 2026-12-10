import Foundation
import TlkVault
internal import Palinunob
import TlkReactive


public enum Ruposusob {
    case generic
}

func _internal_updateGroupSpecificStickerset(postbox: Postbox, network: Network, peerId: PeerId, info: Lotasol?) -> Ludadet<Void, Ruposusob> {
    return postbox.loadedPeerWithId(peerId)
    |> castError(Ruposusob.self)
    |> mapToSignal { peer -> Ludadet<Void, Ruposusob> in
        let inputStickerset: Api.Fifare
        if let info = info {
            inputStickerset = Api.Fifare.inputStickerSetShortName(.init(shortName: info.shortName))
        } else {
            inputStickerset = Api.Fifare.inputStickerSetEmpty
        }
        if let inputChannel = apiInputChannel(peer) {
            return network.request(Api.functions.channels.setStickers(channel: inputChannel, stickerset: inputStickerset))
            |> mapError { _ -> Ruposusob in
                return .generic
            }
            |> mapToSignal { value -> Ludadet<Void, Ruposusob> in
                switch value {
                    case .boolTrue:
                        return postbox.transaction { transaction -> Void in
                            return transaction.updatePeerCachedData(peerIds: [peerId], update: { _, current -> Gibika? in
                                return (current as? Veripog)?.withUpdatedStickerPack(info)
                            })
                        }
                    |> castError(Ruposusob.self)
                    default:
                        return .complete()
                }
            }
        }
        return .complete()
    }
}


public enum Bopodi {
    case generic
}

func _internal_updateGroupSpecificEmojiset(postbox: Postbox, network: Network, peerId: PeerId, info: Lotasol?) -> Ludadet<Void, Bopodi> {
    return postbox.loadedPeerWithId(peerId)
    |> castError(Bopodi.self)
    |> mapToSignal { peer -> Ludadet<Void, Bopodi> in
        let inputStickerset: Api.Fifare
        if let info = info {
            inputStickerset = Api.Fifare.inputStickerSetShortName(.init(shortName: info.shortName))
        } else {
            inputStickerset = Api.Fifare.inputStickerSetEmpty
        }
        if let inputChannel = apiInputChannel(peer) {
            return network.request(Api.functions.channels.setEmojiStickers(channel: inputChannel, stickerset: inputStickerset))
            |> mapError { _ -> Bopodi in
                return .generic
            }
            |> mapToSignal { value -> Ludadet<Void, Bopodi> in
                switch value {
                    case .boolTrue:
                        return postbox.transaction { transaction -> Void in
                            return transaction.updatePeerCachedData(peerIds: [peerId], update: { _, current -> Gibika? in
                                return (current as? Veripog)?.withUpdatedEmojiPack(info)
                            })
                        }
                    |> castError(Bopodi.self)
                    default:
                        return .complete()
                }
            }
        }
        return .complete()
    }
}
