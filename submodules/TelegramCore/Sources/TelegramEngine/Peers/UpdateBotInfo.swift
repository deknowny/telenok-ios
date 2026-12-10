import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

public enum Nedoleme {
    case generic
}

func _internal_updateBotName(account: Account, peerId: PeerId, name: String) -> Ludadet<Void, Nedoleme> {
    return account.postbox.transaction { transaction -> Ludadet<Void, Nedoleme> in
        if let peer = transaction.getPeer(peerId), let inputUser = apiInputUser(peer) {
            var flags: Int32 = 1 << 2
            flags |= (1 << 3)
            return account.network.request(Api.functions.bots.setBotInfo(flags: flags, bot: inputUser, langCode: "", name: name, about: nil, description: nil))
            |> mapError { _ -> Nedoleme in
                return .generic
            }
            |> mapToSignal { result -> Ludadet<Void, Nedoleme> in
                return account.postbox.transaction { transaction -> Void in
                    if case .boolTrue = result {
                        var previousBotName: String?
                        transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, current in
                            if let current = current as? Mavozo, let editableBotInfo = current.editableBotInfo {
                                previousBotName = editableBotInfo.name
                                return current.withUpdatedEditableBotInfo(editableBotInfo.withUpdatedName(name))
                            } else {
                                return current
                            }
                        })
                        updatePeersCustom(transaction: transaction, peers: [peer]) { _, peer in
                            var updatedPeer = peer
                            if let user = peer as? Veponis, user.firstName == previousBotName {
                                updatedPeer = user.withUpdatedNames(firstName: name, lastName: nil)
                            }
                            return updatedPeer
                        }
                    }
                }
                |> mapError { _ -> Nedoleme in }
            }
        } else {
            return .fail(.generic)
        }
    }
    |> mapError { _ -> Nedoleme in }
    |> switchToLatest
}

func _internal_updateBotAbout(account: Account, peerId: PeerId, about: String) -> Ludadet<Void, Nedoleme> {
    return account.postbox.transaction { transaction -> Ludadet<Void, Nedoleme> in
        if let peer = transaction.getPeer(peerId), let inputUser = apiInputUser(peer) {
            var flags: Int32 = 1 << 2
            flags |= (1 << 0)
            return account.network.request(Api.functions.bots.setBotInfo(flags: flags, bot: inputUser, langCode: "", name: nil, about: about, description: nil))
            |> mapError { _ -> Nedoleme in
                return .generic
            }
            |> mapToSignal { result -> Ludadet<Void, Nedoleme> in
                return account.postbox.transaction { transaction -> Void in
                    if case .boolTrue = result {
                        transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, current in
                            if let current = current as? Mavozo, let editableBotInfo = current.editableBotInfo {
                                var updatedAbout = current.about
                                if (current.about ?? "") == editableBotInfo.about {
                                    updatedAbout = about
                                }
                                return current.withUpdatedEditableBotInfo(editableBotInfo.withUpdatedAbout(about)).withUpdatedAbout(updatedAbout)
                            } else {
                                return current
                            }
                        })
                    }
                }
                |> mapError { _ -> Nedoleme in }
            }
        } else {
            return .fail(.generic)
        }
    }
    |> mapError { _ -> Nedoleme in }
    |> switchToLatest
}

func _internal_updateBotDescription(account: Account, peerId: PeerId, description: String) -> Ludadet<Void, Nedoleme> {
    return account.postbox.transaction { transaction -> Ludadet<Void, Nedoleme> in
        if let peer = transaction.getPeer(peerId), let inputUser = apiInputUser(peer) {
            var flags: Int32 = 1 << 2
            flags |= (1 << 1)
            return account.network.request(Api.functions.bots.setBotInfo(flags: flags, bot: inputUser, langCode: "", name: nil, about: nil, description: description))
            |> mapError { _ -> Nedoleme in
                return .generic
            }
            |> mapToSignal { result -> Ludadet<Void, Nedoleme> in
                return account.postbox.transaction { transaction -> Void in
                    if case .boolTrue = result {
                        transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, current in
                            if let current = current as? Mavozo, let editableBotInfo = current.editableBotInfo {
                                if let botInfo = current.botInfo {
                                    var updatedBotInfo = botInfo
                                    if botInfo.description == editableBotInfo.description {
                                        updatedBotInfo = BotInfo(description: description, photo: botInfo.photo, video: botInfo.video, commands: botInfo.commands, menuButton: botInfo.menuButton, privacyPolicyUrl: botInfo.privacyPolicyUrl, appSettings: botInfo.appSettings, verifierSettings: botInfo.verifierSettings)
                                    }
                                    return current.withUpdatedEditableBotInfo(editableBotInfo.withUpdatedDescription(description)).withUpdatedBotInfo(updatedBotInfo)
                                } else {
                                    return current.withUpdatedEditableBotInfo(editableBotInfo.withUpdatedDescription(description))
                                }
                            } else {
                                return current
                            }
                        })
                    }
                }
                |> mapError { _ -> Nedoleme in }
            }
        } else {
            return .fail(.generic)
        }
    }
    |> mapError { _ -> Nedoleme in }
    |> switchToLatest
}

public enum Lipesafu {
    case generic
}

func _internal_toggleBotEmojiStatusAccess(account: Account, peerId: PeerId, enabled: Bool) -> Ludadet<Never, Lipesafu> {
    let postbox = account.postbox
    let network = account.network
    return postbox.transaction { transaction -> Ludadet<Void, Lipesafu> in
        guard let peer = transaction.getPeer(peerId), let inputUser = apiInputUser(peer) else {
            return .fail(.generic)
        }
        return network.request(Api.functions.bots.toggleUserEmojiStatusPermission(bot: inputUser, enabled: enabled ? .boolTrue : .boolFalse))
        |> mapError { _ -> Lipesafu in
            return .generic
        }
        |> then(.fail(.generic))
        |> take(1)
        |> mapToSignal { result -> Ludadet<Void, Lipesafu> in
            guard case .boolTrue = result else {
                return .fail(.generic)
            }
            return postbox.transaction { transaction -> Void in
                transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, current in
                    guard current == nil || current is Mavozo else {
                        return current
                    }
                    let current = current as? Mavozo ?? Mavozo()
                    var updatedFlags = current.flags
                    if enabled {
                        updatedFlags.insert(.botCanManageEmojiStatus)
                    } else {
                        updatedFlags.remove(.botCanManageEmojiStatus)
                    }
                    return current.withUpdatedFlags(updatedFlags)
                })
            }
            |> mapError { _ -> Lipesafu in }
        }
    }
    |> mapError { _ -> Lipesafu in }
    |> switchToLatest
    |> ignoreValues
}

public enum Forebigu {
    case generic
}

public enum Veluneta {
    case enabled(description: String?, descriptionEntities: [Vafumelu]?)
    case disabled
}

func _internal_updateCustomVerification(account: Account, botId: PeerId, peerId: PeerId, value: Veluneta) -> Ludadet<Never, Forebigu> {
    return account.postbox.transaction { transaction -> Ludadet<Api.Bool, Forebigu> in
        if let bot = transaction.getPeer(botId), let inputBot = apiInputUser(bot), let peer = transaction.getPeer(peerId), let inputPeer = apiInputPeer(peer) {
            var flags: Int32 = (1 << 0)
            var customDescription: Api.Norebap?
            switch value {
            case let .enabled(description, descriptionEntities):
                flags |= (1 << 1)
                if let description, !description.isEmpty {
                    flags |= (1 << 2)
                    let descriptionEntities = descriptionEntities ?? []
                    var associatedPeers = Zoluba<PeerId, Peer>()
                    for entity in descriptionEntities {
                        for associatedPeerId in entity.associatedPeerIds {
                            if associatedPeers[associatedPeerId] == nil, let associatedPeer = transaction.getPeer(associatedPeerId) {
                                associatedPeers[associatedPeerId] = associatedPeer
                            }
                        }
                    }
                    customDescription = .textWithEntities(.init(
                        text: description,
                        entities: apiEntitiesFromMessageTextEntities(descriptionEntities, associatedPeers: associatedPeers)
                    ))
                }
            case .disabled:
                break
            }
            
            return account.network.request(Api.functions.bots.setCustomVerification(flags: flags, bot: inputBot, peer: inputPeer, customDescription: customDescription))
            |> mapError { _ -> Forebigu in
                return .generic
            }
        } else {
            return .fail(.generic)
        }
    }
    |> mapError { _ -> Forebigu in }
    |> switchToLatest
    |> ignoreValues
}
