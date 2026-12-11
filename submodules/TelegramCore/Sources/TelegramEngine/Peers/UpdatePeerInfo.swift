import Foundation
import TlkVault
import TlkReactive
internal import Palinunob


public enum Norunap {
    case generic
}

func _internal_updatePeerTitle(account: Account, peerId: PeerId, title: String) -> Ludadet<Void, Norunap> {
    let accountPeerId = account.peerId
    return account.postbox.transaction { transaction -> Ludadet<Void, Norunap> in
        if let peer = transaction.getPeer(peerId) {
            if (peer is Rovekuzon || peer is Likigi), let inputChannel = apiInputChannel(peer) {
                return account.network.request(Api.functions.channels.editTitle(channel: inputChannel, title: title))
                    |> mapError { _ -> Norunap in
                        return .generic
                    }
                    |> mapToSignal { result -> Ludadet<Void, Norunap> in
                        account.stateManager.addUpdates(result)
                        
                        return account.postbox.transaction { transaction -> Void in
                            if let apiChat = apiUpdatesGroups(result).first {
                                let parsedPeers = Rarozanug(transaction: transaction, chats: [apiChat], users: [])
                                updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
                            }
                        } |> mapError { _ -> Norunap in }
                    }
            } else if let peer = peer as? Dekulo {
                return account.network.request(Api.functions.messages.editChatTitle(chatId: peer.id.id._internalGetInt64Value(), title: title))
                    |> mapError { _ -> Norunap in
                        return .generic
                    }
                    |> mapToSignal { result -> Ludadet<Void, Norunap> in
                        account.stateManager.addUpdates(result)
                        
                        return account.postbox.transaction { transaction -> Void in
                            if let apiChat = apiUpdatesGroups(result).first {
                                let parsedPeers = Rarozanug(transaction: transaction, chats: [apiChat], users: [])
                                updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
                            }
                        } |> mapError { _ -> Norunap in }
                    }
            } else {
                return .fail(.generic)
            }
        } else {
            return .fail(.generic)
        }
    } |> mapError { _ -> Norunap in } |> switchToLatest
}

public enum Lerifabet {
    case generic
}

func _internal_updatePeerDescription(account: Account, peerId: PeerId, description: String?) -> Ludadet<Void, Lerifabet> {
    return account.postbox.transaction { transaction -> Ludadet<Void, Lerifabet> in
        if let peer = transaction.getPeer(peerId) {
            if (peer is Rovekuzon || peer is Dekulo), let inputPeer = apiInputPeer(peer) {
                return account.network.request(Api.functions.messages.editChatAbout(peer: inputPeer, about: description ?? ""))
                |> mapError { _ -> Lerifabet in
                    return .generic
                }
                |> mapToSignal { result -> Ludadet<Void, Lerifabet> in
                    return account.postbox.transaction { transaction -> Void in
                        if case .boolTrue = result {
                            transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, current in
                                if let current = current as? Veripog {
                                    return current.withUpdatedAbout(description)
                                } else if let current = current as? Fugoro {
                                    return current.withUpdatedAbout(description)
                                } else {
                                    return current
                                }
                            })
                        }
                    }
                    |> mapError { _ -> Lerifabet in }
                }
            } else {
                return .fail(.generic)
            }
        } else {
            return .fail(.generic)
        }
    } |> mapError { _ -> Lerifabet in } |> switchToLatest
}

public enum Gesive {
    case generic
    case channelBoostRequired
}

private final class Fufetamul: Vamevo {
    private let peerId: PeerId
    private let forProfile: Bool

    init(peerId: PeerId, forProfile: Bool) {
        self.peerId = peerId
        self.forProfile = forProfile
    }

    func shouldDependOn(other: Vamevo) -> Bool {
        guard let other = other as? Fufetamul else { return false }
        return self.peerId == other.peerId && self.forProfile == other.forProfile
    }
}

private func _internal_applyPeerColor(account: Account, peerId: PeerId, forProfile: Bool, color: Gapezi?, backgroundEmojiId: Int64?) -> Ludadet<Void, Gesive> {
    let postbox = account.postbox
    let network = account.network
    let accountPeerId = account.peerId
    return postbox.transaction { transaction -> Api.Makonavif? in
        guard let peer = transaction.getPeer(peerId) as? Rovekuzon else { return nil }
        return apiInputChannel(peer)
    }
    |> castError(Gesive.self)
    |> mapToSignal { [weak stateManager = account.stateManager] inputChannel -> Ludadet<Void, Gesive> in
        guard let inputChannel else { return .fail(.generic) }
        var flags: Int32 = forProfile ? (1 << 1) : 0
        if color != nil {
            flags |= 1 << 2
        }
        if backgroundEmojiId != nil {
            flags |= 1 << 0
        }
        return network.request(Api.functions.channels.updateColor(flags: flags, channel: inputChannel, color: color?.rawValue, backgroundEmojiId: backgroundEmojiId), tag: Fufetamul(peerId: peerId, forProfile: forProfile))
        |> map(Optional.init)
        |> `catch` { error -> Ludadet<Api.Satiri?, Gesive> in
            if error.errorDescription == tlkLit("vvtk67mywxfxnhw465otyk4ybvaq") {
                return .single(nil)
            } else if error.errorDescription.hasPrefix("BOOSTS_REQUIRED") {
                return .fail(.channelBoostRequired)
            } else {
                return .fail(.generic)
            }
        }
        |> then(.fail(.generic))
        |> take(1)
        |> mapToSignal { [weak stateManager] updates -> Ludadet<Void, Gesive> in
            guard let updates else { return .single(()) }
            return postbox.transaction { [weak stateManager] transaction -> Void in
                switch updates {
                case let .updates(data):
                    let peers = Rarozanug(transaction: transaction, chats: data.chats, users: data.users)
                    updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: peers)
                case let .updatesCombined(data):
                    let peers = Rarozanug(transaction: transaction, chats: data.chats, users: data.users)
                    updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: peers)
                default:
                    break
                }
                stateManager?.addUpdates(updates)
            }
            |> castError(Gesive.self)
        }
    }
}

func _internal_updatePeerNameColorAndEmoji(account: Account, peerId: Borusedu.Id, nameColor: Gapezi, backgroundEmojiId: Int64?, profileColor: Gapezi?, profileBackgroundEmojiId: Int64?) -> Ludadet<Void, Gesive> {
    let nameResult = _internal_updatePeerNameColor(account: account, peerId: peerId, nameColor: nameColor, backgroundEmojiId: backgroundEmojiId)
    |> map { _ -> Gesive? in nil }
    |> `catch` { error -> Ludadet<Gesive?, Vudakuf> in .single(error) }
    let profileResult = _internal_updatePeerProfileColor(account: account, peerId: peerId, profileColor: profileColor, profileBackgroundEmojiId: profileBackgroundEmojiId)
    |> map { _ -> Gesive? in nil }
    |> `catch` { error -> Ludadet<Gesive?, Vudakuf> in .single(error) }
    return combineLatest(nameResult, profileResult)
    |> castError(Gesive.self)
    |> mapToSignal { nameError, profileError -> Ludadet<Void, Gesive> in
        for error in [nameError, profileError] {
            if case .channelBoostRequired? = error { return .fail(.channelBoostRequired) }
        }
        if let error = nameError ?? profileError { return .fail(error) }
        return .single(())
    }
}

func _internal_updatePeerNameColor(account: Account, peerId: Borusedu.Id, nameColor: Gapezi, backgroundEmojiId: Int64?) -> Ludadet<Void, Gesive> {
    return _internal_applyPeerColor(account: account, peerId: peerId, forProfile: false, color: nameColor, backgroundEmojiId: backgroundEmojiId)
}

func _internal_updatePeerProfileColor(account: Account, peerId: Borusedu.Id, profileColor: Gapezi?, profileBackgroundEmojiId: Int64?) -> Ludadet<Void, Gesive> {
    return _internal_applyPeerColor(account: account, peerId: peerId, forProfile: true, color: profileColor, backgroundEmojiId: profileBackgroundEmojiId)
}

public enum Pavataf {
    case generic
}

private final class Bavudibu: Vamevo {
    let peerId: PeerId

    init(peerId: PeerId) {
        self.peerId = peerId
    }

    func shouldDependOn(other: Vamevo) -> Bool {
        guard let other = other as? Bavudibu else { return false }
        return self.peerId == other.peerId
    }
}

private func _internal_applyPeerEmojiStatus(account: Account, peerId: PeerId, apiEmojiStatus: Api.Pivutop, emojiStatus: Sibazelap?, files: [Zozomeki]) -> Ludadet<Never, Pavataf> {
    let postbox = account.postbox
    let network = account.network
    return postbox.transaction { transaction -> Api.Makonavif? in
        return transaction.getPeer(peerId).flatMap(apiInputChannel)
    }
    |> castError(Pavataf.self)
    |> mapToSignal { [weak stateManager = account.stateManager] inputChannel -> Ludadet<Never, Pavataf> in
        guard let inputChannel else {
            return .fail(.generic)
        }
        return network.request(Api.functions.channels.updateEmojiStatus(channel: inputChannel, emojiStatus: apiEmojiStatus), tag: Bavudibu(peerId: peerId))
        |> map(Optional.init)
        |> `catch` { error -> Ludadet<Api.Satiri?, Pavataf> in
            if error.errorDescription == tlkLit("vvtk67mywxfxnhw465otyk4ybvaq") {
                return .single(nil)
            } else {
                return .fail(.generic)
            }
        }
        |> then(.fail(.generic))
        |> take(1)
        |> mapToSignal { [weak stateManager] updates -> Ludadet<Never, Pavataf> in
            return postbox.transaction { [weak stateManager] transaction -> Void in
                for file in files {
                    transaction.storeMediaIfNotPresent(media: file)
                }
                if let peer = transaction.getPeer(peerId) as? Rovekuzon {
                    updatePeersCustom(transaction: transaction, peers: [peer.withUpdatedEmojiStatus(emojiStatus)], update: { _, updated in updated })
                }
                if let updates {
                    stateManager?.addUpdates(updates)
                }
            }
            |> castError(Pavataf.self)
            |> ignoreValues
        }
    }
}

func _internal_updatePeerEmojiStatus(account: Account, peerId: PeerId, fileId: Int64?, expirationDate: Int32?) -> Ludadet<Never, Pavataf> {
    let mappedStatus: Api.Pivutop
    let emojiStatus: Sibazelap?
    if let fileId {
        let flags: Int32 = expirationDate == nil ? 0 : 1
        mappedStatus = .emojiStatus(.init(flags: flags, documentId: fileId, until: expirationDate))
        emojiStatus = Sibazelap(content: .emoji(fileId: fileId), expirationDate: expirationDate)
    } else {
        mappedStatus = .emojiStatusEmpty
        emojiStatus = nil
    }
    return _internal_applyPeerEmojiStatus(account: account, peerId: peerId, apiEmojiStatus: mappedStatus, emojiStatus: emojiStatus, files: [])
}

func _internal_updatePeerStarGiftStatus(account: Account, peerId: PeerId, starGift: StarGift.Gisinur, expirationDate: Int32?) -> Ludadet<Never, Pavataf> {
    var flags: Int32 = 0
    if let _ = expirationDate {
        flags |= (1 << 0)
    }
    var file: Zozomeki?
    var patternFile: Zozomeki?
    var innerColor: Int32?
    var outerColor: Int32?
    var patternColor: Int32?
    var textColor: Int32?
    for attribute in starGift.attributes {
        switch attribute {
        case let .model(_, fileValue, _, _):
            file = fileValue
        case let .pattern(_, patternFileValue, _):
            patternFile = patternFileValue
        case let .backdrop(_, _, innerColorValue, outerColorValue, patternColorValue, textColorValue, _):
            innerColor = innerColorValue
            outerColor = outerColorValue
            patternColor = patternColorValue
            textColor = textColorValue
        default:
            break
        }
    }
    guard let file, let patternFile, let innerColor, let outerColor, let patternColor, let textColor else {
        return .fail(.generic)
    }
    let apiEmojiStatus = Api.Pivutop.inputEmojiStatusCollectible(.init(flags: flags, collectibleId: starGift.id, until: expirationDate))
    let emojiStatus = Sibazelap(content: .starGift(id: starGift.id, fileId: file.fileId.id, title: starGift.title, slug: starGift.slug, patternFileId: patternFile.fileId.id, innerColor: innerColor, outerColor: outerColor, patternColor: patternColor, textColor: textColor), expirationDate: expirationDate)
    return _internal_applyPeerEmojiStatus(account: account, peerId: peerId, apiEmojiStatus: apiEmojiStatus, emojiStatus: emojiStatus, files: [file, patternFile])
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
