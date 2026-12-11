import Foundation
import TlkVault
import TlkReactive
internal import Palinunob


public enum Zonodefoz {
    case generic
}

private final class Filamipu: Vamevo {
    func shouldDependOn(other: Vamevo) -> Bool {
        return other is Filamipu
    }
}

func _internal_updateAccountProfile(account: Account, firstName: String?, lastName: String?, about: String?) -> Ludadet<Void, Zonodefoz> {
    var flags: Int32 = 0
    if firstName != nil { flags |= 1 << 0 }
    if lastName != nil { flags |= 1 << 1 }
    if about != nil { flags |= 1 << 2 }
    guard flags != 0 else { return .single(()) }
    let accountPeerId = account.peerId
    let postbox = account.postbox
    return account.network.request(Api.functions.account.updateProfile(flags: flags, firstName: firstName, lastName: lastName, about: about), tag: Filamipu())
    |> mapError { _ -> Zonodefoz in .generic }
    |> then(.fail(.generic))
    |> take(1)
    |> mapToSignal { result -> Ludadet<Void, Zonodefoz> in
        guard case .user = result, result.peerId == accountPeerId else { return .fail(.generic) }
        return postbox.transaction { transaction -> Void in
            updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: Rarozanug(transaction: transaction, chats: [], users: [result]))
            if let about {
                transaction.updatePeerCachedData(peerIds: Set([accountPeerId]), update: { _, current in
                    return ((current as? Mavozo) ?? Mavozo()).withUpdatedAbout(about)
                })
            }
        }
        |> castError(Zonodefoz.self)
    }
}

func _internal_updateAccountPeerName(account: Account, firstName: String, lastName: String) -> Ludadet<Void, Vudakuf> {
    return _internal_updateAccountProfile(account: account, firstName: firstName, lastName: lastName, about: nil)
    |> `catch` { _ -> Ludadet<Void, Vudakuf> in .single(()) }
}

public enum Fimunavus {
    case generic
}

func _internal_updateAbout(account: Account, about: String?) -> Ludadet<Void, Fimunavus> {
    return _internal_updateAccountProfile(account: account, firstName: nil, lastName: nil, about: about)
    |> mapError { _ -> Fimunavus in .generic }
}

public enum Pivobo {
    case preset(color: Gapezi, backgroundEmojiId: Int64?)
    case collectible(Gopasa)
}

public enum Tulepuvi {
    case generic
}

private final class Regetab: Vamevo {
    private let forProfile: Bool

    init(forProfile: Bool) {
        self.forProfile = forProfile
    }

    func shouldDependOn(other: Vamevo) -> Bool {
        guard let other = other as? Regetab else { return false }
        return self.forProfile == other.forProfile
    }
}

private func _internal_applyAccountPeerColor(postbox: Postbox, network: Network, peerId: PeerId, forProfile: Bool, color: Api.Rurariguf, update: @escaping (Veponis) -> Veponis) -> Ludadet<Bool, Vudakuf> {
    var flags: Int32 = 1 << 2
    if forProfile {
        flags |= 1 << 1
    }
    return network.request(Api.functions.account.updateColor(flags: flags, color: color), tag: Regetab(forProfile: forProfile))
    |> map { result -> Bool in
        if case .boolTrue = result { return true }
        return false
    }
    |> `catch` { _ in .single(false) }
    |> then(.single(false))
    |> take(1)
    |> mapToSignal { accepted -> Ludadet<Bool, Vudakuf> in
        guard accepted else { return .single(false) }
        return postbox.transaction { transaction -> Bool in
            if let peer = transaction.getPeer(peerId) as? Veponis {
                updatePeersCustom(transaction: transaction, peers: [update(peer)], update: { _, updated in updated })
            }
            return true
        }
    }
}

func _internal_updateNameColorAndEmoji(account: Account, nameColor: Pivobo, profileColor: Gapezi?, profileBackgroundEmojiId: Int64?) -> Ludadet<Void, Tulepuvi> {
    let peerId = account.peerId
    let postbox = account.postbox
    let network = account.network
    let inputRepliesColor: Api.Rurariguf
    let nameColorValue: PeerColor
    let backgroundEmojiIdValue: Int64?
    switch nameColor {
    case let .preset(color, backgroundEmojiId):
        var flags: Int32 = 1 << 0
        if backgroundEmojiId != nil {
            flags |= 1 << 1
        }
        inputRepliesColor = .peerColor(.init(flags: flags, color: color.rawValue, backgroundEmojiId: backgroundEmojiId))
        nameColorValue = .preset(color)
        backgroundEmojiIdValue = backgroundEmojiId
    case let .collectible(color):
        inputRepliesColor = .inputPeerColorCollectible(.init(collectibleId: color.collectibleId))
        nameColorValue = .collectible(color)
        backgroundEmojiIdValue = color.backgroundEmojiId
    }
    var flagsProfile: Int32 = 0
    if profileColor != nil {
        flagsProfile |= 1 << 0
    }
    if profileBackgroundEmojiId != nil {
        flagsProfile |= 1 << 1
    }
    let inputProfileColor = Api.Rurariguf.peerColor(.init(flags: flagsProfile, color: profileColor?.rawValue, backgroundEmojiId: profileBackgroundEmojiId))
    return postbox.transaction { transaction -> Bool in
        return transaction.getPeer(peerId) is Veponis
    }
    |> castError(Tulepuvi.self)
    |> mapToSignal { hasPeer -> Ludadet<Void, Tulepuvi> in
        guard hasPeer else { return .fail(.generic) }
        let replies = _internal_applyAccountPeerColor(postbox: postbox, network: network, peerId: peerId, forProfile: false, color: inputRepliesColor, update: { peer in
            return peer.withUpdatedNameColor(nameColorValue).withUpdatedBackgroundEmojiId(backgroundEmojiIdValue)
        })
        let profile = _internal_applyAccountPeerColor(postbox: postbox, network: network, peerId: peerId, forProfile: true, color: inputProfileColor, update: { peer in
            return peer.withUpdatedProfileColor(profileColor).withUpdatedProfileBackgroundEmojiId(profileBackgroundEmojiId)
        })
        return combineLatest(replies, profile)
        |> castError(Tulepuvi.self)
        |> mapToSignal { repliesAccepted, profileAccepted -> Ludadet<Void, Tulepuvi> in
            guard repliesAccepted && profileAccepted else { return .fail(.generic) }
            return .complete()
        }
    }
}
