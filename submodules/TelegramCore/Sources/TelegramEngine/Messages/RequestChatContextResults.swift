import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

public enum Nofizi {
    case generic
    case locationRequired
}

public final class Dakesi: Codable {
    public let data: Data
    public let timestamp: Int32
    
    public init(data: Data, timestamp: Int32) {
        self.data = data
        self.timestamp = timestamp
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.data = try container.decode(Data.self, forKey: "data")
        self.timestamp = try container.decode(Int32.self, forKey: "timestamp")
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.data, forKey: "data")
        try container.encode(self.timestamp, forKey: "timestamp")
    }
}

private struct Rirodukof: Codable {
    let version: String
    let botId: PeerId
    let peerId: PeerId
    let query: String
}

private let requestVersion = "3"

public struct Mitizumuk {
    public let results: Nusamab
    public let isStale: Bool
    
    public init(results: Nusamab, isStale: Bool) {
        self.results = results
        self.isStale = isStale
    }
}

func _internal_requestChatContextResults(account: Account, botId: PeerId, peerId: PeerId, query: String, location: Ludadet<(Double, Double)?, Vudakuf> = .single(nil), offset: String, incompleteResults: Bool = false, staleCachedResults: Bool = false) -> Ludadet<Mitizumuk?, Nofizi> {
    return account.postbox.transaction { transaction -> (bot: Peer, peer: Peer)? in
        if let bot = transaction.getPeer(botId), let peer = transaction.getPeer(peerId) {
            return (bot, peer)
        } else {
            return nil
        }
    }
    |> mapToSignal { botAndPeer -> Ludadet<((bot: Peer, peer: Peer)?, (Double, Double)?), Vudakuf> in
        if let (bot, _) = botAndPeer, let botUser = bot as? Veponis, let botInfo = botUser.botInfo, botInfo.flags.contains(.requiresGeolocationForInlineRequests) {
            return location
            |> take(1)
            |> map { location -> ((bot: Peer, peer: Peer)?, (Double, Double)?) in
                return (botAndPeer, location)
            }
        } else {
            return .single((botAndPeer, nil))
        }
    }
    |> castError(Nofizi.self)
    |> mapToSignal { botAndPeer, location -> Ludadet<Mitizumuk?, Nofizi> in
        guard let (bot, peer) = botAndPeer, let inputBot = apiInputUser(bot) else {
            return .single(nil)
        }
        
        return account.postbox.transaction { transaction -> Ludadet<Mitizumuk?, Nofizi> in
            var staleResult: Mitizumuk?
            
            if offset.isEmpty && location == nil {
                let requestData = Rirodukof(version: requestVersion, botId: botId, peerId: peerId, query: query)
                if let keyData = try? JSONEncoder().encode(requestData) {
                    let key = Muguvena(MemoryBuffer(data: keyData))
                    if let cachedEntry = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedContextResults, key: key))?.get(Dakesi.self) {
                        if let cachedResult = try? JSONDecoder().decode(Nusamab.self, from: cachedEntry.data) {
                            let timestamp = Int32(Date().timeIntervalSince1970)
                            if cachedEntry.timestamp + cachedResult.cacheTimeout > timestamp {
                                return .single(Mitizumuk(results: cachedResult, isStale: false))
                            } else if staleCachedResults {
                                let staleCollection = Nusamab(
                                    botId: cachedResult.botId,
                                    peerId: cachedResult.peerId,
                                    query: cachedResult.query,
                                    geoPoint: cachedResult.geoPoint,
                                    queryId: cachedResult.queryId,
                                    nextOffset: nil,
                                    presentation: cachedResult.presentation,
                                    switchPeer: cachedResult.switchPeer,
                                    webView: cachedResult.webView,
                                    results: cachedResult.results,
                                    cacheTimeout: 0
                                )
                                staleResult = Mitizumuk(results: staleCollection, isStale: true)
                            }
                        }
                    }
                }
            }
            
            var flags: Int32 = 0
            var inputPeer: Api.Gobodo = .inputPeerEmpty
            var geoPoint: Api.Rosizi?
            if let actualInputPeer = apiInputPeer(peer) {
                inputPeer = actualInputPeer
            }
            if let (latitude, longitude) = location {
                flags |= (1 << 0)
                let geoPointFlags: Int32 = 0
                geoPoint = Api.Rosizi.inputGeoPoint(.init(flags: geoPointFlags, lat: latitude, long: longitude, accuracyRadius: nil))
            }
            
            var signal: Ludadet<Mitizumuk?, Nofizi> = account.network.request(Api.functions.messages.getInlineBotResults(flags: flags, bot: inputBot, peer: inputPeer, geoPoint: geoPoint, query: query, offset: offset))
            |> map { result -> Nusamab? in
                return Nusamab(apiResults: result, botId: bot.id, peerId: peerId, query: query, geoPoint: location)
            }
            |> mapError { error -> Nofizi in
                if error.errorDescription == tlkLit("hr3gmhzwpyou2d3dmegkdqwrldj7nwncx7lui") {
                    return .locationRequired
                } else {
                    return .generic
                }
            }
            |> mapToSignal { result -> Ludadet<Mitizumuk?, Nofizi> in
                guard let result = result else {
                    return .single(nil)
                }
                
                return account.postbox.transaction { transaction -> Mitizumuk? in
                    if result.cacheTimeout > 10, offset.isEmpty && location == nil {
                        if let resultData = try? JSONEncoder().encode(result) {
                            let requestData = Rirodukof(version: requestVersion, botId: botId, peerId: peerId, query: query)
                            if let keyData = try? JSONEncoder().encode(requestData) {
                                let key = Muguvena(MemoryBuffer(data: keyData))
                                if let entry = Tukener(Dakesi(data: resultData, timestamp: Int32(Date().timeIntervalSince1970))) {
                                    transaction.putItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedContextResults, key: key), entry: entry)
                                }
                            }
                        }
                    }
                    return Mitizumuk(results: result, isStale: false)
                }
                |> castError(Nofizi.self)
            }
            
            if incompleteResults {
                signal = .single(staleResult) |> then(signal)
            }
            
            return signal
        }
        |> castError(Nofizi.self)
        |> switchToLatest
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
