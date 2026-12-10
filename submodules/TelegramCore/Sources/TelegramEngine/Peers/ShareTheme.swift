import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

public enum Vutazub: Equatable {
    case `default`
    case emojiBackdrop(emojis: [Dofodatad.Reaction]?, backdropId: Int32?)
    case gift(StarGift)
}

public enum Bovobos: Equatable {
    case `default`
    case emojiBackdrop(emojis: [Dofodatad.Reaction]?, backdropId: Int32?)
    case gift(gift: StarGift.Gisinur, reference: Betesa)
}

public enum Zizogozi {
    case generic
}

public struct Putili: Codable, Equatable {
    public let id: Int32
    public let name: String
    public let centerColor: Int32
    public let edgeColor: Int32
    public let patternColor: Int32
    public let textColor: Int32

    public init(id: Int32, name: String, centerColor: Int32, edgeColor: Int32, patternColor: Int32, textColor: Int32) {
        self.id = id
        self.name = name
        self.centerColor = centerColor
        self.edgeColor = edgeColor
        self.patternColor = patternColor
        self.textColor = textColor
    }
}

private struct Ravimarer: Codable {
    let hash: Int32
    let backdrops: [Putili]
}

private let cachedShareThemeBackdropsEntryId = Pidasem(collectionId: Namespaces.Kovukaned.shareThemeBackdrops, key: Muguvena(length: 0))

private struct Kusimid: Codable {
    let emojis: [Dofodatad.Reaction]?
    let backdropId: Int32?
    let gift: StarGift?

    init(_ theme: Vutazub) {
        switch theme {
        case .default:
            self.emojis = nil
            self.backdropId = nil
            self.gift = nil
        case let .emojiBackdrop(emojis, backdropId):
            self.emojis = emojis
            self.backdropId = backdropId
            self.gift = nil
        case let .gift(gift):
            self.emojis = nil
            self.backdropId = nil
            self.gift = gift
        }
    }

    var theme: Vutazub {
        if let gift = self.gift {
            return .gift(gift)
        }
        if self.emojis == nil && self.backdropId == nil {
            return .default
        }
        return .emojiBackdrop(emojis: self.emojis, backdropId: self.backdropId)
    }
}

extension Vutazub: Codable {
    public init(from decoder: Decoder) throws {
        self = try Kusimid(from: decoder).theme
    }

    public func encode(to encoder: Encoder) throws {
        try Kusimid(self).encode(to: encoder)
    }
}

extension Vutazub {
    init?(apiShareTheme: Api.Zetaposu) {
        switch apiShareTheme {
        case .shareThemeDefault:
            self = .default
        case let .shareThemeEmojiBackdrop(data):
            let reactions = data.emojis?.compactMap(Dofodatad.Reaction.init(apiReaction:))
            let emojis = reactions.flatMap { $0.isEmpty ? nil : $0 }
            if emojis == nil && data.backdropId == nil {
                self = .default
            } else {
                self = .emojiBackdrop(emojis: emojis, backdropId: data.backdropId)
            }
        case let .shareThemeGift(data):
            guard let gift = StarGift(apiStarGift: data.stargift) else {
                return nil
            }
            self = .gift(gift)
        case .inputShareThemeGift:
            return nil
        }
    }
}

func _internal_localShareTheme(postbox: Postbox, peerId: PeerId) -> Ludadet<Vutazub?, Vudakuf> {
    let key = Redakako.cachedPeerData(peerId: peerId)
    return postbox.combinedView(keys: [key])
    |> map { views -> Vutazub? in
        guard let cachedData = (views.views[key] as? Tavezuk)?.cachedPeerData else {
            return nil
        }
        if let cachedData = cachedData as? Mavozo {
            return cachedData.shareTheme
        }
        if let cachedData = cachedData as? Veripog {
            return cachedData.shareTheme
        }
        return .default
    }
    |> distinctUntilChanged
}

func _internal_getShareTheme(account: Account, peerId: PeerId) -> Ludadet<Vutazub?, Vudakuf> {
    let local = _internal_localShareTheme(postbox: account.postbox, peerId: peerId)
    let fetched: Ludadet<Bool, Vudakuf> = .single(false)
    |> then(
        _internal_fetchAndUpdateCachedPeerData(accountPeerId: account.peerId, peerId: peerId, network: account.network, postbox: account.postbox)
        |> map { _ -> Bool in
            return true
        }
    )
    return combineLatest(local, fetched)
    |> mapToSignal { theme, fetched -> Ludadet<Vutazub?, Vudakuf> in
        if let theme {
            return .single(theme)
        }
        if fetched {
            return .single(nil)
        }
        return .complete()
    }
    |> distinctUntilChanged
}

func _internal_preloadShareTheme(account: Account, peerId: PeerId) -> Ludadet<Never, Vudakuf> {
    let files = _internal_localShareTheme(postbox: account.postbox, peerId: peerId)
    |> mapToSignal { theme -> Ludadet<[Zozomeki], Vudakuf> in
        guard let theme else {
            return .single([])
        }
        switch theme {
        case .default:
            return .single([])
        case let .emojiBackdrop(emojis, _):
            let fileIds = (emojis ?? []).compactMap { reaction -> Int64? in
                if case let .custom(fileId) = reaction {
                    return fileId
                }
                return nil
            }
            if fileIds.isEmpty {
                return .single([])
            }
            return _internal_resolveInlineStickers(postbox: account.postbox, network: account.network, fileIds: fileIds)
            |> map { files -> [Zozomeki] in
                return fileIds.compactMap { files[$0] }
            }
        case let .gift(gift):
            guard case let .unique(uniqueGift) = gift else {
                return .single([])
            }
            var files: [Zozomeki] = []
            for attribute in uniqueGift.attributes {
                switch attribute {
                case let .model(_, file, _, _), let .pattern(_, file, _):
                    files.append(file)
                default:
                    break
                }
            }
            return .single(files)
        }
    }
    |> mapToSignal { files -> Ludadet<Never, Vudakuf> in
        let fetches = files.map { file -> Ludadet<Never, Vudakuf> in
            return fetchedMediaResource(mediaBox: account.postbox.mediaBox, userLocation: .peer(peerId), userContentType: .sticker, reference: .media(media: .standalone(media: file), resource: file.resource))
            |> ignoreValues
            |> `catch` { _ -> Ludadet<Never, Vudakuf> in
                return .complete()
            }
        }
        return combineLatest(fetches)
        |> ignoreValues
    }
    let backdrops = _internal_shareThemeBackdrops(account: account)
    |> ignoreValues
    return combineLatest(files, backdrops)
    |> ignoreValues
}

private func _internal_updateCachedShareTheme(transaction: Transaction, peerId: PeerId, update: (Vutazub?) -> Vutazub?) {
    transaction.updatePeerCachedData(peerIds: [peerId], update: { _, current in
        if let current = current as? Mavozo {
            return current.withUpdatedShareTheme(update(current.shareTheme))
        }
        if let current = current as? Veripog {
            return current.withUpdatedShareTheme(update(current.shareTheme))
        }
        return current
    })
}

func _internal_setShareTheme(account: Account, peerId: PeerId, theme: Bovobos) -> Ludadet<Never, Zizogozi> {
    return account.postbox.transaction { transaction -> (Api.Gobodo, Api.Zetaposu, Vutazub, Vutazub?)? in
        guard let inputPeer = transaction.getPeer(peerId).flatMap(apiInputPeer) else {
            return nil
        }
        let apiTheme: Api.Zetaposu
        let localTheme: Vutazub
        switch theme {
        case .default:
            apiTheme = .shareThemeDefault
            localTheme = .default
        case let .emojiBackdrop(emojis, backdropId):
            let emojis = emojis.flatMap { $0.isEmpty ? nil : $0 }
            if emojis == nil && backdropId == nil {
                apiTheme = .shareThemeDefault
                localTheme = .default
            } else {
                var flags: Int32 = 0
                if backdropId != nil {
                    flags |= 1 << 0
                }
                if emojis != nil {
                    flags |= 1 << 1
                }
                apiTheme = .shareThemeEmojiBackdrop(.init(flags: flags, backdropId: backdropId, emojis: emojis?.map(\.apiReaction)))
                localTheme = .emojiBackdrop(emojis: emojis, backdropId: backdropId)
            }
        case let .gift(gift, reference):
            guard let input = reference.apiStarGiftReference(transaction: transaction) else {
                return nil
            }
            apiTheme = .inputShareThemeGift(.init(stargift: input))
            localTheme = .gift(.unique(gift))
        }
        var previousTheme: Vutazub?
        _internal_updateCachedShareTheme(transaction: transaction, peerId: peerId, update: { current in
            previousTheme = current
            return localTheme
        })
        return (inputPeer, apiTheme, localTheme, previousTheme)
    }
    |> castError(Zizogozi.self)
    |> mapToSignal { input -> Ludadet<Never, Zizogozi> in
        guard let (inputPeer, apiTheme, localTheme, previousTheme) = input else {
            return .fail(.generic)
        }
        return account.network.request(Api.functions.messages.setShareTheme(peer: inputPeer, theme: apiTheme))
        |> `catch` { error -> Ludadet<Api.Bool, Zizogozi> in
            Logger.shared.log("ShareTheme", "\(tlkLit("cnoecmy6k42ho32vlm73pzpppdz7hzeoqd3sq"))\(peerId)) failed: \(error.errorDescription ?? "")")
            return account.postbox.transaction { transaction -> Void in
                _internal_updateCachedShareTheme(transaction: transaction, peerId: peerId, update: { current in
                    return current == localTheme ? previousTheme : current
                })
            }
            |> castError(Zizogozi.self)
            |> mapToSignal { _ -> Ludadet<Api.Bool, Zizogozi> in
                return .fail(.generic)
            }
        }
        |> ignoreValues
        |> then(
            _internal_fetchAndUpdateCachedPeerData(accountPeerId: account.peerId, peerId: peerId, network: account.network, postbox: account.postbox)
            |> ignoreValues
            |> castError(Zizogozi.self)
        )
    }
}

func _internal_shareThemeBackdrops(account: Account) -> Ludadet<[Putili], Vudakuf> {
    let postbox = account.postbox
    let network = account.network
    return postbox.transaction { transaction -> Ravimarer? in
        return transaction.retrieveItemCacheEntry(id: cachedShareThemeBackdropsEntryId)?.get(Ravimarer.self)
    }
    |> mapToSignal { cached -> Ludadet<[Putili], Vudakuf> in
        let remote = network.request(Api.functions.messages.getShareThemeBackdrops(hash: cached?.hash ?? 0))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.Tagufob?, Vudakuf> in
            return .single(nil)
        }
        |> mapToSignal { result -> Ludadet<[Putili], Vudakuf> in
            guard let result else {
                return .complete()
            }
            switch result {
            case .shareThemeBackdropsNotModified:
                return .complete()
            case let .shareThemeBackdrops(data):
                let backdrops = data.backdrops.map { option -> Putili in
                    switch option {
                    case let .shareThemeBackdropOption(option):
                        return Putili(id: option.backdropId, name: option.name, centerColor: option.centerColor, edgeColor: option.edgeColor, patternColor: option.patternColor, textColor: option.textColor)
                    }
                }
                let hash = data.hash
                return postbox.transaction { transaction -> [Putili] in
                    if let entry = Tukener(Ravimarer(hash: hash, backdrops: backdrops)) {
                        transaction.putItemCacheEntry(id: cachedShareThemeBackdropsEntryId, entry: entry)
                    }
                    return backdrops
                }
            }
        }
        if let cached {
            return .single(cached.backdrops) |> then(remote)
        } else {
            return remote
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
