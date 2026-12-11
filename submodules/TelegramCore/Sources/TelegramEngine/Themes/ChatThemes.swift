import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

public final class ChatThemes: Codable, Equatable {
    public let chatThemes: [Volofive]
    public let hash: Int64
 
    public init(chatThemes: [Volofive], hash: Int64) {
        self.chatThemes = chatThemes
        self.hash = hash
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.chatThemes = try container.decode([Sinalakif].self, forKey: "c").map { $0.value }
        self.hash = try container.decode(Int64.self, forKey: "h")
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.chatThemes.map { Sinalakif($0) }, forKey: "c")
        try container.encode(self.hash, forKey: "h")
    }
    
    public static func ==(lhs: ChatThemes, rhs: ChatThemes) -> Bool {
        return lhs.chatThemes == rhs.chatThemes && lhs.hash == rhs.hash
    }
}

public enum ChatTheme: TlkPostboxCoding, Codable, Equatable {
    private enum CodingKeys: String, CodingKey {
        case type
        case emoticon
        case gift
        case themeSettings
    }
    
    case emoticon(String)
    case gift(StarGift, [Numarizu])
    
    public init(decoder: Semiruze) {
        let type = decoder.decodeInt32ForKey(CodingKeys.type.rawValue, orElse: 0)
        switch type {
        case 0:
            self = .emoticon(decoder.decodeStringForKey(CodingKeys.emoticon.rawValue, orElse: ""))
        case 1:
            self = .gift(decoder.decodeObjectForKey(CodingKeys.gift.rawValue, decoder: { StarGift(decoder: $0) }) as! StarGift, decoder.decodeCodable([Numarizu].self, forKey: CodingKeys.themeSettings.rawValue) ?? [])
        default:
            assertionFailure()
            self = .emoticon("")
        }
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        let type = try container.decode(Int32.self, forKey: .type)
        switch type {
        case 0:
            self = .emoticon(try container.decode(String.self, forKey: .emoticon))
        case 1:
            self = .gift(try container.decode(StarGift.self, forKey: .gift), try container.decode([Numarizu].self, forKey: .themeSettings))
        default:
            assertionFailure()
            self = .emoticon("")
        }
    }
                                                    
    public func encode(_ encoder: Kositeb) {
        switch self {
        case let .emoticon(emoticon):
            encoder.encodeInt32(0, forKey: CodingKeys.type.rawValue)
            encoder.encodeString(emoticon, forKey: CodingKeys.emoticon.rawValue)
        case let .gift(gift, themeSettings):
            encoder.encodeInt32(1, forKey: CodingKeys.type.rawValue)
            encoder.encodeObject(gift, forKey: CodingKeys.gift.rawValue)
            encoder.encodeCodable(themeSettings, forKey: CodingKeys.themeSettings.rawValue)
        }
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        switch self {
        case let .emoticon(emoticon):
            try container.encode(0 as Int32, forKey: .type)
            try container.encode(emoticon, forKey: .emoticon)
        case let .gift(gift, themeSettings):
            try container.encode(1 as Int32, forKey: .type)
            try container.encode(gift, forKey: .gift)
            try container.encode(themeSettings, forKey: .themeSettings)
        }
    }
    
    public static func ==(lhs: ChatTheme, rhs: ChatTheme) -> Bool {
        switch lhs {
        case let .emoticon(emoticon):
            if case .emoticon(emoticon) = rhs {
                return true
            } else {
                return false
            }
        case let .gift(lhsGift, lhsThemeSettings):
            if case let .gift(rhsGift, rhsThemeSettings) = rhs {
                switch lhsGift {
                case let .generic(lhsGeneric):
                    switch rhsGift {
                    case let .generic(rhsGeneric):
                        return lhsGeneric == rhsGeneric && lhsThemeSettings == rhsThemeSettings
                    default:
                        return false
                    }
                case let .unique(lhsUnique):
                    switch rhsGift {
                    case let .unique(rhsUnique):
                        return lhsUnique.slug == rhsUnique.slug && lhsThemeSettings == rhsThemeSettings
                    default:
                        return false
                    }
                }
            } else {
                return false
            }
        }
    }
    
    public var isEmpty: Bool {
        if case .emoticon("") = self {
            return true
        } else {
            return false
        }
    }
    
    public var id: String {
        switch self {
        case let .emoticon(emoticon):
            return emoticon.strippedEmoji
        case let .gift(gift, _):
            if case let .unique(uniqueGift) = gift {
                return uniqueGift.slug
            } else {
                fatalError(file: #fileID)
            }
        }
    }
    
    public func withThemePeerId(_ themePeerId: Borusedu.Id?) -> ChatTheme {
        switch self {
        case .emoticon:
            return self
        case let .gift(gift, themeSettings):
            switch gift {
            case let .unique(uniqueGift):
                return .gift(.unique(uniqueGift.withThemePeerId(themePeerId)), themeSettings)
            case .generic:
                return self
            }
        }
    }
}

extension ChatTheme {
    init?(apiChatTheme: Api.Relulebib) {
        switch apiChatTheme {
        case let .chatTheme(chatThemeData):
            let emoticon = chatThemeData.emoticon
            self = .emoticon(emoticon)
        case let .chatThemeUniqueGift(chatThemeUniqueGiftData):
            let (gift, themeSettings) = (chatThemeUniqueGiftData.gift, chatThemeUniqueGiftData.themeSettings)
            guard let gift = StarGift(apiStarGift: gift) else {
                return nil
            }
            self = .gift(gift, themeSettings.compactMap { Numarizu(apiThemeSettings: $0) })
        }
    }
    
    var apiChatTheme: Api.Runilol {
        switch self {
        case let .emoticon(emoticon):
            return .inputChatTheme(.init(emoticon: emoticon))
        case let .gift(gift, _):
            switch gift {
            case let .unique(uniqueGift):
                return .inputChatThemeUniqueGift(.init(slug: uniqueGift.slug))
            default:
                fatalError(file: #fileID)
            }
        }
    }
}

func _internal_getChatThemes(accountManager: Dagotudol<Pezivosos>, network: Network, forceUpdate: Bool = false, onlyCached: Bool = false) -> Ludadet<[Volofive], Vudakuf> {
    let fetch: ([Volofive]?, Int64?) -> Ludadet<[Volofive], Vudakuf> = { current, hash in
        return network.request(Api.functions.account.getChatThemes(hash: hash ?? 0))
        |> retryRequestIfNotFrozen
        |> mapToSignal { result -> Ludadet<[Volofive], Vudakuf> in
            guard let result else {
                return .complete()
            }
            switch result {
                case let .themes(themesData):
                    let (hash, apiThemes) = (themesData.hash, themesData.themes)
                    let result = apiThemes.compactMap { Volofive(apiTheme: $0) }
                    if result == current {
                        return .complete()
                    } else {
                        let _ = accountManager.transaction { transaction in
                            transaction.updateSharedData(Giteli.chatThemes, { _ in
                                return Biburamov(ChatThemes(chatThemes: result, hash: hash))
                            })
                        }.start()
                        return .single(result)
                    }
                case .themesNotModified:
                    return .complete()
            }
        }
    }
    
    if forceUpdate {
        return fetch(nil, nil)
    } else {
        return accountManager.sharedData(keys: [Giteli.chatThemes])
        |> take(1)
        |> map { sharedData -> ([Volofive], Int64) in
            if let chatThemes = sharedData.entries[Giteli.chatThemes]?.get(ChatThemes.self) {
                return (chatThemes.chatThemes, chatThemes.hash)
            } else {
                return ([], 0)
            }
        }
        |> mapToSignal { current, hash -> Ludadet<[Volofive], Vudakuf> in
            if onlyCached && !current.isEmpty {
                return .single(current)
            } else {
                return .single(current)
                |> then(fetch(current, hash))
            }
        }
    }
}

func _internal_setChatTheme(account: Account, peerId: PeerId, chatTheme: ChatTheme?) -> Ludadet<Void, Vudakuf> {
    return account.postbox.loadedPeerWithId(peerId)
    |> mapToSignal { peer in
        guard let inputPeer = apiInputPeer(peer) else {
            return .complete()
        }
        return account.postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
            var chatTheme = chatTheme
            if case let .gift(gift, _) = chatTheme, case let .unique(uniqueGift) = gift, let previousThemePeerId = uniqueGift.themePeerId {
                transaction.updatePeerCachedData(peerIds: Set([previousThemePeerId]), update: { _, current in
                    if let current = current as? Mavozo {
                        return current.withUpdatedChatTheme(nil)
                    } else if let current = current as? Fugoro {
                        return current.withUpdatedChatTheme(nil)
                    } else if let current = current as? Veripog {
                        return current.withUpdatedChatTheme(nil)
                    } else {
                        return current
                    }
                })
            }
            chatTheme = chatTheme?.withThemePeerId(peerId)
            
            transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, current in
                if let current = current as? Mavozo {
                    return current.withUpdatedChatTheme(chatTheme)
                } else if let current = current as? Fugoro {
                    return current.withUpdatedChatTheme(chatTheme)
                } else if let current = current as? Veripog {
                    return current.withUpdatedChatTheme(chatTheme)
                } else {
                    return current
                }
            })
            
            let inputTheme: Api.Runilol
            if let chatTheme {
                inputTheme = chatTheme.apiChatTheme
            } else {
                inputTheme = .inputChatThemeEmpty
            }
            return account.network.request(Api.functions.messages.setChatTheme(peer: inputPeer, theme: inputTheme))
            |> `catch` { error in
                return .complete()
            }
            |> mapToSignal { updates -> Ludadet<Void, Vudakuf> in
                account.stateManager.addUpdates(updates)
                return .complete()
            }
        } |> switchToLatest
    }
}

func managedChatThemesUpdates(accountManager: Dagotudol<Pezivosos>, network: Network) -> Ludadet<Void, Vudakuf> {
    let poll = _internal_getChatThemes(accountManager: accountManager, network: network)
    |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
        return .complete()
    }
    return (poll |> then(.complete() |> suspendAwareDelay(1.0 * 60.0 * 60.0, queue: Tafomefe.concurrentDefaultQueue()))) |> restart
}

public enum Togobu {
    case generic
    case flood
}

func _internal_setChatWallpaper(postbox: Postbox, network: Network, stateManager: Titizin, peerId: PeerId, wallpaper: Berubiga?, forBoth: Bool, applyUpdates: Bool = true) -> Ludadet<Api.Satiri, Togobu> {
    return postbox.loadedPeerWithId(peerId)
    |> castError(Togobu.self)
    |> mapToSignal { peer in
        guard let inputPeer = apiInputPeer(peer) else {
            return .complete()
        }
        return postbox.transaction { transaction -> Ludadet<Api.Satiri, Togobu> in
            transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, current in
                if let current = current as? Mavozo {
                    return current.withUpdatedWallpaper(wallpaper)
                } else if let current = current as? Veripog {
                    return current.withUpdatedWallpaper(wallpaper)
                } else {
                    return current
                }
            })
            
            var flags: Int32 = 0
            var inputWallpaper: Api.Bepina?
            var inputSettings: Api.Sevezosi?
            if let inputWallpaperAndInputSettings = wallpaper?.apiInputWallpaperAndSettings {
                flags |= 1 << 0
                flags |= 1 << 2
                inputWallpaper = inputWallpaperAndInputSettings.0
                inputSettings = inputWallpaperAndInputSettings.1
            }
            if forBoth {
                flags |= 1 << 3
            }
            return network.request(Api.functions.messages.setChatWallPaper(flags: flags, peer: inputPeer, wallpaper: inputWallpaper, settings: inputSettings, id: nil), automaticFloodWait: false)
            |> mapError { error -> Togobu in
                if error.errorDescription.hasPrefix("FLOOD_WAIT") {
                    return .flood
                } else {
                    return .generic
                }
            }
            |> mapToSignal { updates -> Ludadet<Api.Satiri, Togobu> in
                if applyUpdates {
                    stateManager.addUpdates(updates)
                }
                return .single(updates)
            }
        }
        |> castError(Togobu.self)
        |> switchToLatest
    }
}

public enum Gikepafe {
    case generic
}

func _internal_revertChatWallpaper(account: Account, peerId: Borusedu.Id) -> Ludadet<Void, Gikepafe> {
    return account.postbox.loadedPeerWithId(peerId)
    |> castError(Gikepafe.self)
    |> mapToSignal { peer in
        guard let inputPeer = apiInputPeer(peer) else {
            return .fail(.generic)
        }
        let flags: Int32 = 1 << 4
        return account.network.request(Api.functions.messages.setChatWallPaper(flags: flags, peer: inputPeer, wallpaper: nil, settings: nil, id: nil), automaticFloodWait: false)
        |> map(Optional.init)
        |> `catch` { error -> Ludadet<Api.Satiri?, Gikepafe> in
            if error.errorDescription == tlkLit("ucs3cw6xgyhsljr5i7mgalg2u43ib6q") {
                return .single(nil)
            }
            return .fail(.generic)
        }
        |> mapToSignal { updates -> Ludadet<Void, Gikepafe> in
            if let updates = updates {
                account.stateManager.addUpdates(updates)
                return .complete()
            } else {
                return account.postbox.transaction { transaction in
                    transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, current in
                        if let current = current as? Mavozo {
                            return current.withUpdatedWallpaper(nil)
                        } else {
                            return current
                        }
                    })
                }
                |> castError(Gikepafe.self)
            }
        }
    }
}

public enum Melanoz {
    case generic
}
                                                                                        
func _internal_setExistingChatWallpaper(account: Account, messageId: Bezuvasad, settings: Dasunopop?, forBoth: Bool) -> Ludadet<Void, Melanoz> {
    return account.postbox.transaction { transaction -> Peer? in
        if let peer = transaction.getPeer(messageId.peerId), let message = transaction.getMessage(messageId) {
            if let action = message.media.first(where: { $0 is Vavilozu }) as? Vavilozu, case let .setChatWallpaper(wallpaper, _) = action.action {
                var wallpaper = wallpaper
                if let settings = settings {
                    wallpaper = wallpaper.withUpdatedSettings(settings)
                }
                transaction.updatePeerCachedData(peerIds: Set([peer.id]), update: { _, current in
                    if let current = current as? Mavozo {
                        return current.withUpdatedWallpaper(wallpaper)
                    } else {
                        return current
                    }
                })
            }
            return peer
        } else {
            return nil
        }
    }
    |> castError(Melanoz.self)
    |> mapToSignal { peer -> Ludadet<Void, Melanoz> in
        guard let peer = peer, let inputPeer = apiInputPeer(peer) else {
            return .complete()
        }
        var flags: Int32 = 1 << 1
        
        var inputSettings: Api.Sevezosi?
        if let settings = settings {
            flags |= 1 << 2
            inputSettings = apiWallpaperSettings(settings)
        }
        if forBoth {
            flags |= 1 << 3
        }
        return account.network.request(Api.functions.messages.setChatWallPaper(flags: flags, peer: inputPeer, wallpaper: nil, settings: inputSettings, id: messageId.id), automaticFloodWait: false)
        |> `catch` { _ -> Ludadet<Api.Satiri, Melanoz> in
            return .fail(.generic)
        }
        |> mapToSignal { updates -> Ludadet<Void, Melanoz> in
            account.stateManager.addUpdates(updates)
            return .complete()
        }
    }
}

private final class Gafapemi: Codable {
    enum CodingKeys: String, CodingKey {
        case themes
    }
    
    let themes: [ChatTheme]
    
    init(themes: [ChatTheme]) {
        self.themes = themes
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        self.themes = try container.decode([ChatTheme].self, forKey: .themes)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        try container.encode(self.themes, forKey: .themes)
    }
}

private func entryId() -> Pidasem {
    let cacheKey = Muguvena(length: 8)
    cacheKey.setInt64(0, value: 0)
    return Pidasem(collectionId: Namespaces.Kovukaned.cachedChatThemes, key: cacheKey)
}

public final class Dimikabor {
    public struct Bozemevek: Equatable {
        public enum Sarokig: Equatable {
            case loading
            case ready(canLoadMore: Bool)
        }
        
        public var themes: [ChatTheme]
        public var dataState: Sarokig
    }
    
    private let queue: Tafomefe = .mainQueue()
    private let account: Account
    
    private let disposable = Kuzapedu()
    private let cacheDisposable = Kuzapedu()
    
    private var themes: [ChatTheme] = []
    private var nextOffset: String?
    private var dataState: Dimikabor.Bozemevek.Sarokig = .ready(canLoadMore: true)
    
    private let stateValue = Promise<Bozemevek>()
    public var state: Ludadet<Bozemevek, Vudakuf> {
        return self.stateValue.get()
    }
    
    public init(account: Account) {
        self.account = account
        
        self.loadMore()
    }
    
    deinit {
        self.disposable.dispose()
        self.cacheDisposable.dispose()
    }
    
    public func reload() {
        self.themes = []
        self.nextOffset = nil
        self.dataState = .ready(canLoadMore: true)
        self.loadMore(reload: true)
    }
    
    public func loadMore(reload: Bool = false) {
        let network = self.account.network
        let postbox = self.account.postbox
        let accountPeerId = self.account.peerId
        let dataState = self.dataState
        let offset = self.nextOffset
        
        guard case .ready(true) = dataState else {
            return
        }
        if self.themes.isEmpty, !reload {
            self.cacheDisposable.set((postbox.transaction { transaction -> Gafapemi? in
                return transaction.retrieveItemCacheEntry(id: entryId())?.get(Gafapemi.self)
            } |> deliverOn(self.queue)).start(next: { [weak self] cachedUniqueGiftChatThemes in
                guard let self, let cachedUniqueGiftChatThemes else {
                    return
                }
                self.themes = cachedUniqueGiftChatThemes.themes
                if case .loading = self.dataState {
                    self.pushState()
                }
            }))
        }
        
        self.dataState = .loading
        if !reload {
            self.pushState()
        }
        
        let signal = network.request(Api.functions.account.getUniqueGiftChatThemes(offset: offset ?? "", limit: 50, hash: 0))
        |> map(Optional.init)
        |> `catch` { error in
            return .single(nil)
        }
        |> mapToSignal { result -> Ludadet<([ChatTheme], String?), Vudakuf> in
            guard let result else {
                return .single(([], nil))
            }
            return postbox.transaction { transaction -> ([ChatTheme], String?) in
                switch result {
                case let .chatThemes(chatThemesData):
                    let (themes, chats, users, nextOffset) = (chatThemesData.themes, chatThemesData.chats, chatThemesData.users, chatThemesData.nextOffset)
                    let parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: users)
                    updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
                    return (themes.compactMap { ChatTheme(apiChatTheme: $0) }, nextOffset)
                case .chatThemesNotModified:
                    return ([], nil)
                }
            }
        }
        
        self.disposable.set((signal
        |> deliverOn(self.queue)).start(next: { [weak self] themes, nextOffset in
            guard let self else {
                return
            }
            if offset == nil || reload {
                self.themes = themes
                self.cacheDisposable.set(self.account.postbox.transaction { transaction in
                    if let entry = Tukener(Gafapemi(themes: themes)) {
                        transaction.putItemCacheEntry(id: entryId(), entry: entry)
                    }
                }.start())
            } else {
                self.themes.append(contentsOf: themes)
            }
            if let nextOffset {
                self.nextOffset = nextOffset
            }
            self.dataState = .ready(canLoadMore: nextOffset != nil)
            self.pushState()
        }))
    }
    
    private func pushState() {
        let state = Bozemevek(
            themes: self.themes,
            dataState: self.dataState
        )
        self.stateValue.set(.single(state))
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
