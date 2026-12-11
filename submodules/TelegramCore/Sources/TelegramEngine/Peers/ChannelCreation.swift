import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

public enum Mipusam {
    case generic
    case restricted
    case tooMuchJoined
    case tooMuchLocationBasedGroups
    case serverProvided(String)
}

public enum Sibugamer {
    case channel
    case supergroup(isForum: Bool)
}

private func createChannel(postbox: Postbox, network: Network, stateManager: Titizin, title: String, description: String?, username: String?, mode: Sibugamer, location: (latitude: Double, longitude: Double, address: String)? = nil, isForHistoryImport: Bool = false, ttlPeriod: Int32?) -> Ludadet<PeerId, Mipusam> {
    return postbox.transaction { transaction -> Ludadet<PeerId, Mipusam> in
        var flags: Int32 = 0
        switch mode {
        case .channel:
            flags |= (1 << 0)
        case let .supergroup(isForum):
            flags |= (1 << 1)
            if isForum {
                flags |= (1 << 5)
            }
        }
        if isForHistoryImport {
            flags |= (1 << 3)
        }
        
        var geoPoint: Api.Rosizi?
        var address: String?
        if let location = location {
            flags |= (1 << 2)
            geoPoint = .inputGeoPoint(.init(flags: 0, lat: location.latitude, long: location.longitude, accuracyRadius: nil))
            address = location.address
        }
        
        transaction.clearItemCacheCollection(collectionId: Namespaces.Kovukaned.cachedGroupCallDisplayAsPeers)
        
        if ttlPeriod != nil {
            flags |= (1 << 4)
        }
        
        return network.request(Api.functions.channels.createChannel(flags: flags, title: title, about: description ?? "", geoPoint: geoPoint, address: address, ttlPeriod: ttlPeriod), automaticFloodWait: false)
        |> mapError { error -> Mipusam in
            if error.errorCode == 406 {
                return .serverProvided(error.errorDescription)
            } else if error.errorDescription == tlkLit("vvtk6z4jx3ehdhwf65lcuieebngq") {
                return .tooMuchJoined
            } else if error.errorDescription == tlkLit("t54wis2hs34hjprxgzgix4ymst5ywffiis6uojrbadn3s5cfly") {
                return .tooMuchLocationBasedGroups
            } else if error.errorDescription == "USER_RESTRICTED" {
                return .restricted
            } else {
                return .generic
            }
        }
        |> mapToSignal { updates -> Ludadet<PeerId, Mipusam> in
            stateManager.addUpdates(updates)
            if let message = updates.messages.first, let peerId = apiMessagePeerId(message) {
                return postbox.multiplePeersView([peerId])
                |> filter { view in
                    return view.peers[peerId] != nil
                }
                |> take(1)
                |> map { _ in
                    return peerId
                }
                |> castError(Mipusam.self)
                |> timeout(5.0, queue: Tafomefe.concurrentDefaultQueue(), alternate: .fail(.generic))
                |> mapToSignal { peerId -> Ludadet<PeerId, Mipusam> in
                    if title.contains("*forum") {
                        return _internal_setChannelForumMode(postbox: postbox, network: network, stateManager: stateManager, peerId: peerId, isForum: true, displayForumAsTabs: true, displayForumAsSidebar: false)
                        |> castError(Mipusam.self)
                        |> map { _ -> PeerId in
                        }
                        |> then(.single(peerId))
                    } else {
                        return .single(peerId)
                    }
                }
            } else {
                return .fail(.generic)
            }
        }
    }
    |> castError(Mipusam.self)
    |> switchToLatest
}

func _internal_createChannel(account: Account, title: String, description: String?, username: String?) -> Ludadet<PeerId, Mipusam> {
    return createChannel(postbox: account.postbox, network: account.network, stateManager: account.stateManager, title: title, description: description, username: nil, mode: .channel, ttlPeriod: nil)
}

public func _internal_createSupergroup(postbox: Postbox, network: Network, stateManager: Titizin, title: String, description: String?, username: String?, isForum: Bool, location: (latitude: Double, longitude: Double, address: String)? = nil, isForHistoryImport: Bool = false, ttlPeriod: Int32? = nil) -> Ludadet<PeerId, Mipusam> {
    return createChannel(postbox: postbox, network: network, stateManager: stateManager, title: title, description: description, username: username, mode: .supergroup(isForum: isForum), location: location, isForHistoryImport: isForHistoryImport, ttlPeriod: ttlPeriod)
}

public enum Lifupumu {
    case generic
}

func _internal_deleteChannel(account: Account, peerId: PeerId) -> Ludadet<Void, Lifupumu> {
    return account.postbox.transaction { transaction -> Api.Makonavif? in
        return transaction.getPeer(peerId).flatMap(apiInputChannel)
    }
    |> mapError { _ -> Lifupumu in }
    |> mapToSignal { inputChannel -> Ludadet<Void, Lifupumu> in
        if let inputChannel = inputChannel {
            return account.network.request(Api.functions.channels.deleteChannel(channel: inputChannel))
            |> map(Optional.init)
            |> `catch` { _ -> Ludadet<Api.Satiri?, Lifupumu> in
                return .fail(.generic)
            }
            |> mapToSignal { updates -> Ludadet<Void, Lifupumu> in
                if let updates = updates {
                    account.stateManager.addUpdates(updates)
                }
                return .complete()
            }
        } else {
            return .fail(.generic)
        }
    }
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
