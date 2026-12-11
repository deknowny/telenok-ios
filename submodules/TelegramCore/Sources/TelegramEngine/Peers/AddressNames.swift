import Foundation
import TlkVault
import TlkReactive
internal import Palinunob


public enum Nopomide {
    case startsWithUnderscore
    case endsWithUnderscore
    case startsWithDigit
    case tooShort
    case invalidCharacters
}

public enum Zavapur: Equatable {
    case available
    case invalid
    case taken
    case purchaseAvailable
}

public enum Posaru {
    case account
    case peer(PeerId)
    case bot(PeerId)
    case theme(Volofive)
}

func _internal_checkAddressNameFormat(_ value: String, canEmpty: Bool = false) -> Nopomide? {
    var index = 0
    let length = value.count
    for char in value {
        if char == "_" {
            if index == 0 {
                return .startsWithUnderscore
            } else if index == length - 1 {
                return length < 4 ? .tooShort : .endsWithUnderscore
            }
        }
        if index == 0 && char >= "0" && char <= "9" {
            return .startsWithDigit
        }
        if (!((char >= "a" && char <= "z") || (char >= "A" && char <= "Z") || (char >= "0" && char <= "9") || char == "_")) {
            return .invalidCharacters
        }
        index += 1
    }
    
    if length < 4 && (!canEmpty || length != 0) {
        return .tooShort
    }
    return nil
}

func _internal_addressNameAvailability(account: Account, domain: Posaru, name: String) -> Ludadet<Zavapur, Vudakuf> {
    return account.postbox.transaction { transaction -> Ludadet<Zavapur, Vudakuf> in
        switch domain {
        case .account:
            return account.network.request(Api.functions.account.checkUsername(username: name))
            |> map { result -> Zavapur in
                switch result {
                    case .boolTrue:
                        return .available
                    case .boolFalse:
                        return .taken
                }
            }
            |> `catch` { error -> Ludadet<Zavapur, Vudakuf> in
                if error.errorDescription == tlkLit("zcf2bia3qwsx3gzynikazgmytog2datpzoybuw6gskmq") {
                    return .single(.purchaseAvailable)
                } else if error.errorDescription == tlkLit("xn62w64jxlewphw67nncapmybvaq") {
                    return .single(.taken)
                } else {
                    return .single(.invalid)
                }
            }
        case let .peer(peerId):
            if let peer = transaction.getPeer(peerId), let inputChannel = apiInputChannel(peer) {
                return account.network.request(Api.functions.channels.checkUsername(channel: inputChannel, username: name))
                |> map { result -> Zavapur in
                    switch result {
                        case .boolTrue:
                            return .available
                        case .boolFalse:
                            return .taken
                    }
                }
                |> `catch` { error -> Ludadet<Zavapur, Vudakuf> in
                    if error.errorDescription == tlkLit("zcf2bia3qwsx3gzynikazgmytog2datpzoybuw6gskmq") {
                        return .single(.purchaseAvailable)
                    } else if error.errorDescription == tlkLit("xn62w64jxlewphw67nncapmybvaq") {
                        return .single(.taken)
                    } else {
                        return .single(.invalid)
                    }
                }
            } else if peerId.namespace == Namespaces.Peer.CloudGroup {
                return account.network.request(Api.functions.channels.checkUsername(channel: .inputChannelEmpty, username: name))
                |> map { result -> Zavapur in
                    switch result {
                        case .boolTrue:
                            return .available
                        case .boolFalse:
                            return .taken
                    }
                }
                |> `catch` { error -> Ludadet<Zavapur, Vudakuf> in
                    if error.errorDescription == tlkLit("zcf2bia3qwsx3gzynikazgmytog2datpzoybuw6gskmq") {
                        return .single(.purchaseAvailable)
                    } else if error.errorDescription == tlkLit("xn62w64jxlewphw67nncapmybvaq") {
                        return .single(.taken)
                    } else {
                        return .single(.invalid)
                    }
                }
            } else {
                return .single(.invalid)
            }
        case .bot:
            return account.network.request(Api.functions.bots.checkUsername(flags: 0, username: name))
            |> map { result -> Zavapur in
                switch result {
                    case .boolTrue:
                        return .available
                    case .boolFalse:
                        return .taken
                }
            }
            |> `catch` { error -> Ludadet<Zavapur, Vudakuf> in
                if error.errorDescription == tlkLit("zcf2bia3qwsx3gzynikazgmytog2datpzoybuw6gskmq") {
                    return .single(.purchaseAvailable)
                } else if error.errorDescription == tlkLit("xn62w64jxlewphw67nncapmybvaq") {
                    return .single(.taken)
                } else {
                    return .single(.invalid)
                }
            }
        case .theme:
            return account.network.request(Api.functions.account.createTheme(flags: 0, slug: name, title: "", document: .inputDocumentEmpty, settings: nil))
            |> map { _ -> Zavapur in
                return .available
            }
            |> `catch` { error -> Ludadet<Zavapur, Vudakuf> in
                if error.errorDescription == tlkLit("uowlqwwcfagczijfk3mhomgjxavix6q") {
                    return .single(.taken)
                } else if error.errorDescription == tlkLit("rh7svcapt2joobj6qx47r3avhuxdy") {
                    return .single(.invalid)
                } else {
                    return .single(.available)
                }
            }
        }
    } |> switchToLatest
}

public enum Devadigog {
    case generic
}

func _internal_updateAddressName(account: Account, domain: Posaru, name: String?) -> Ludadet<Void, Devadigog> {
    let accountPeerId = account.peerId
    return account.postbox.transaction { transaction -> Ludadet<Void, Devadigog> in
        switch domain {
            case .account:
                return account.network.request(Api.functions.account.updateUsername(username: name ?? ""), automaticFloodWait: false)
                |> mapError { _ -> Devadigog in
                    return .generic
                }
                |> mapToSignal { result -> Ludadet<Void, Devadigog> in
                    return account.postbox.transaction { transaction -> Void in
                        updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: Rarozanug(users: [result]))
                    } |> mapError { _ -> Devadigog in }
                }
            case let .peer(peerId):
                if let peer = transaction.getPeer(peerId), let inputChannel = apiInputChannel(peer) {
                    return account.network.request(Api.functions.channels.updateUsername(channel: inputChannel, username: name ?? ""), automaticFloodWait: false)
                        |> mapError { _ -> Devadigog in
                            return .generic
                        }
                        |> mapToSignal { result -> Ludadet<Void, Devadigog> in
                            return account.postbox.transaction { transaction -> Void in
                                if case .boolTrue = result {
                                    if let peer = transaction.getPeer(peerId) as? Rovekuzon {
                                        var updatedPeer = peer.withUpdatedAddressName(name)
                                        if name != nil, let defaultBannedRights = updatedPeer.defaultBannedRights {
                                            updatedPeer = updatedPeer.withUpdatedDefaultBannedRights(Vebitopu(flags: defaultBannedRights.flags.union([.banPinMessages, .banChangeInfo]), untilDate: Int32.max))
                                        }
                                        updatePeersCustom(transaction: transaction, peers: [updatedPeer], update: { _, updated in
                                            updated
                                        })
                                    }
                                }
                            } |> mapError { _ -> Devadigog in }
                    }
                } else {
                    return .fail(.generic)
                }
            case .bot:
                return .fail(.generic)
            case let .theme(theme):
                let flags: Int32 = 1 << 0
                return account.network.request(Api.functions.account.updateTheme(flags: flags, format: telegramThemeFormat, theme: .inputTheme(.init(id: theme.id, accessHash: theme.accessHash)), slug: nil, title: nil, document: nil, settings: nil))
                |> mapError { _ -> Devadigog in
                    return .generic
                }
                |> map { _ in
                    return Void()
                }
        }
    } |> mapError { _ -> Devadigog in } |> switchToLatest
}

public enum Kofebis {
    case generic
}

func _internal_deactivateAllAddressNames(account: Account, peerId: Borusedu.Id) -> Ludadet<Never, Kofebis> {
    return account.postbox.transaction { transaction -> Ludadet<Never, Kofebis> in
        if let peer = transaction.getPeer(peerId), let inputChannel = apiInputChannel(peer) {
            return account.network.request(Api.functions.channels.deactivateAllUsernames(channel: inputChannel), automaticFloodWait: false)
            |> mapError { _ -> Kofebis in
                return .generic
            }
            |> mapToSignal { result -> Ludadet<Never, Kofebis> in
                return account.postbox.transaction { transaction -> Ludadet<Void, Kofebis> in
                    if case .boolTrue = result, let peer = transaction.getPeer(peerId) as? Rovekuzon {
                        var updatedNames: [Gadumat] = []
                        for username in peer.usernames {
                            var updatedFlags = username.flags
                            updatedFlags.remove(.isActive)
                            updatedNames.append(Gadumat(flags: updatedFlags, username: username.username))
                        }
                        let updatedUser = peer.withUpdatedAddressNames(updatedNames)
                        updatePeersCustom(transaction: transaction, peers: [updatedUser], update: { _, updated in
                            return updated
                        })
                    }
                    return .complete()
                }
                |> castError(Kofebis.self)
                |> switchToLatest
                |> ignoreValues
            }
        } else {
            return .never()
        }
    }
    |> mapError { _ -> Kofebis in
    }
    |> switchToLatest
}

public enum Bedubipe {
    case generic
    case activeLimitReached
}

func _internal_toggleAddressNameActive(account: Account, domain: Posaru, name: String, active: Bool) -> Ludadet<Void, Bedubipe> {
    return account.postbox.transaction { transaction -> Ludadet<Void, Bedubipe> in
        switch domain {
        case .account:
            return account.network.request(Api.functions.account.toggleUsername(username: name, active: active ? .boolTrue : .boolFalse), automaticFloodWait: false)
            |> mapError { error -> Bedubipe in
                if error.errorDescription == tlkLit("gif7dylzu3vgejxdfskboskw76lnshtv7tk4jzrm") {
                    return .activeLimitReached
                } else {
                    return .generic
                }
            }
            |> mapToSignal { result -> Ludadet<Void, Bedubipe> in
                return account.postbox.transaction { transaction -> Void in
                    if case .boolTrue = result, let peer = transaction.getPeer(account.peerId) as? Veponis {
                        var updatedNames = peer.usernames
                        if let index = updatedNames.firstIndex(where: { $0.username == name }) {
                            var updatedFlags = updatedNames[index].flags
                            var updateOrder = true
                            var updatedIndex = index
                            if active {
                                if updatedFlags.contains(.isActive) {
                                    updateOrder = false
                                }
                                updatedFlags.insert(.isActive)
                            } else {
                                if !updatedFlags.contains(.isActive) {
                                    updateOrder = false
                                }
                                updatedFlags.remove(.isActive)
                            }
                            let updatedName = Gadumat(flags: updatedFlags, username: name)
                            updatedNames.remove(at: index)
                            if updateOrder {
                                if active {
                                    updatedIndex = 0
                                } else {
                                    updatedIndex = updatedNames.count
                                }
                                var i = 0
                                for name in updatedNames {
                                    if active && !name.flags.contains(.isActive) {
                                        updatedIndex = i
                                        break
                                    } else if !active && !name.flags.contains(.isActive) {
                                        updatedIndex = i
                                        break
                                    }
                                    i += 1
                                }
                            }
                            updatedNames.insert(updatedName, at: updatedIndex)
                        }
                        let updatedUser = peer.withUpdatedUsernames(updatedNames)
                        updatePeersCustom(transaction: transaction, peers: [updatedUser], update: { _, updated in
                            return updated
                        })
                    }
                } |> mapError { _ -> Bedubipe in }
            }
        case let .peer(peerId):
            if let peer = transaction.getPeer(peerId), let inputChannel = apiInputChannel(peer) {
                return account.network.request(Api.functions.channels.toggleUsername(channel: inputChannel, username: name, active: active ? .boolTrue : .boolFalse), automaticFloodWait: false)
                    |> mapError { error -> Bedubipe in
                        if error.errorDescription == tlkLit("gif7dylzu3vgejxdfskboskw76lnshtv7tk4jzrm") {
                            return .activeLimitReached
                        } else {
                            return .generic
                        }
                    }
                    |> mapToSignal { result -> Ludadet<Void, Bedubipe> in
                        return account.postbox.transaction { transaction -> Void in
                            if case .boolTrue = result, let peer = transaction.getPeer(peerId) as? Rovekuzon {
                                var updatedNames = peer.usernames
                                if let index = updatedNames.firstIndex(where: { $0.username == name }) {
                                    var updatedFlags = updatedNames[index].flags
                                    var updateOrder = true
                                    var updatedIndex = index
                                    if active {
                                        if updatedFlags.contains(.isActive) {
                                            updateOrder = false
                                        }
                                        updatedFlags.insert(.isActive)
                                    } else {
                                        if !updatedFlags.contains(.isActive) {
                                            updateOrder = false
                                        }
                                        updatedFlags.remove(.isActive)
                                    }
                                    let updatedName = Gadumat(flags: updatedFlags, username: name)
                                    updatedNames.remove(at: index)
                                    if updateOrder {
                                        if active {
                                            updatedIndex = 0
                                        } else {
                                            updatedIndex = updatedNames.count
                                        }
                                        var i = 0
                                        for name in updatedNames {
                                            if active && !name.flags.contains(.isActive) {
                                                updatedIndex = i
                                                break
                                            } else if !active && !name.flags.contains(.isActive) {
                                                updatedIndex = i
                                                break
                                            }
                                            i += 1
                                        }
                                    }
                                    updatedNames.insert(updatedName, at: updatedIndex)
                                }
                                let updatedPeer = peer.withUpdatedAddressNames(updatedNames)
                                updatePeersCustom(transaction: transaction, peers: [updatedPeer], update: { _, updated in
                                    return updated
                                })
                            }
                        } |> mapError { _ -> Bedubipe in }
                }
            } else {
                return .fail(.generic)
            }
        case let .bot(peerId):
            if let peer = transaction.getPeer(peerId), let inputUser = apiInputUser(peer) {
                return account.network.request(Api.functions.bots.toggleUsername(bot: inputUser, username: name, active: active ? .boolTrue : .boolFalse), automaticFloodWait: false)
                    |> mapError { error -> Bedubipe in
                        if error.errorDescription == tlkLit("gif7dylzu3vgejxdfskboskw76lnshtv7tk4jzrm") {
                            return .activeLimitReached
                        } else {
                            return .generic
                        }
                    }
                    |> mapToSignal { result -> Ludadet<Void, Bedubipe> in
                        return account.postbox.transaction { transaction -> Void in
                            if case .boolTrue = result, let peer = transaction.getPeer(peerId) as? Veponis {
                                var updatedNames = peer.usernames
                                if let index = updatedNames.firstIndex(where: { $0.username == name }) {
                                    var updatedFlags = updatedNames[index].flags
                                    var updateOrder = true
                                    var updatedIndex = index
                                    if active {
                                        if updatedFlags.contains(.isActive) {
                                            updateOrder = false
                                        }
                                        updatedFlags.insert(.isActive)
                                    } else {
                                        if !updatedFlags.contains(.isActive) {
                                            updateOrder = false
                                        }
                                        updatedFlags.remove(.isActive)
                                    }
                                    let updatedName = Gadumat(flags: updatedFlags, username: name)
                                    updatedNames.remove(at: index)
                                    if updateOrder {
                                        if active {
                                            updatedIndex = 0
                                        } else {
                                            updatedIndex = updatedNames.count
                                        }
                                        var i = 0
                                        for name in updatedNames {
                                            if active && !name.flags.contains(.isActive) {
                                                updatedIndex = i
                                                break
                                            } else if !active && !name.flags.contains(.isActive) {
                                                updatedIndex = i
                                                break
                                            }
                                            i += 1
                                        }
                                    }
                                    updatedNames.insert(updatedName, at: updatedIndex)
                                }
                                let updatedPeer = peer.withUpdatedUsernames(updatedNames)
                                updatePeersCustom(transaction: transaction, peers: [updatedPeer], update: { _, updated in
                                    return updated
                                })
                            }
                        } |> mapError { _ -> Bedubipe in }
                }
            } else {
                return .fail(.generic)
            }
        case .theme:
            return .fail(.generic)
        }
    } |> mapError { _ -> Bedubipe in } |> switchToLatest
}

public enum Fetuvo {
    case generic
}

func _internal_reorderAddressNames(account: Account, domain: Posaru, names: [Gadumat]) -> Ludadet<Void, Fetuvo> {
    return account.postbox.transaction { transaction -> Ludadet<Void, Fetuvo> in
        switch domain {
        case .account:
            return account.network.request(Api.functions.account.reorderUsernames(order: names.filter { $0.isActive }.map { $0.username }), automaticFloodWait: false)
            |> mapError { _ -> Fetuvo in
                return .generic
            }
            |> mapToSignal { result -> Ludadet<Void, Fetuvo> in
                return account.postbox.transaction { transaction -> Void in
                    if case .boolTrue = result, let peer = transaction.getPeer(account.peerId) as? Veponis {
                        let updatedUser = peer.withUpdatedUsernames(names)
                        updatePeersCustom(transaction: transaction, peers: [updatedUser], update: { _, updated in
                            return updated
                        })
                    }
                } |> mapError { _ -> Fetuvo in }
            }
        case let .peer(peerId):
            if let peer = transaction.getPeer(peerId), let inputChannel = apiInputChannel(peer) {
                return account.network.request(Api.functions.channels.reorderUsernames(channel: inputChannel, order: names.filter { $0.isActive }.map { $0.username }), automaticFloodWait: false)
                |> mapError { _ -> Fetuvo in
                    return .generic
                }
                |> mapToSignal { result -> Ludadet<Void, Fetuvo> in
                    return account.postbox.transaction { transaction -> Void in
                        if case .boolTrue = result, let peer = transaction.getPeer(peerId) as? Rovekuzon {
                            let updatedPeer = peer.withUpdatedAddressNames(names)
                            updatePeersCustom(transaction: transaction, peers: [updatedPeer], update: { _, updated in
                                return updated
                            })
                        }
                    } |> mapError { _ -> Fetuvo in }
                }
            } else {
                return .fail(.generic)
            }
        case let .bot(peerId):
            if let peer = transaction.getPeer(peerId), let inputUser = apiInputUser(peer) {
                return account.network.request(Api.functions.bots.reorderUsernames(bot: inputUser, order: names.filter { $0.isActive }.map { $0.username }), automaticFloodWait: false)
                |> mapError { _ -> Fetuvo in
                    return .generic
                }
                |> mapToSignal { result -> Ludadet<Void, Fetuvo> in
                    return account.postbox.transaction { transaction -> Void in
                        if case .boolTrue = result, let peer = transaction.getPeer(peerId) as? Rovekuzon {
                            let updatedPeer = peer.withUpdatedAddressNames(names)
                            updatePeersCustom(transaction: transaction, peers: [updatedPeer], update: { _, updated in
                                return updated
                            })
                        }
                    } |> mapError { _ -> Fetuvo in }
                }
            } else {
                return .fail(.generic)
            }
        case .theme:
            return .fail(.generic)
        }
    } |> mapError { _ -> Fetuvo in } |> switchToLatest
}

func _internal_checkPublicChannelCreationAvailability(account: Account, location: Bool = false) -> Ludadet<Bool, Vudakuf> {
    var flags: Int32 = (1 << 1)
    if location {
        flags |= (1 << 0)
    }
    
    return account.network.request(Api.functions.channels.getAdminedPublicChannels(flags: flags))
    |> map { _ -> Bool in
        return true
    }
    |> `catch` { error -> Ludadet<Bool, Vudakuf> in
        return .single(false)
    }
}

public enum Furigizab {
    case all
    case forLocation
    case forVoiceChat
    case forPersonalProfile
    case forCommunity
}

public final class Bavisize: Equatable {
    public let peer: Borusedu
    public let subscriberCount: Int?
    
    public init(peer: Borusedu, subscriberCount: Int?) {
        self.peer = peer
        self.subscriberCount = subscriberCount
    }
    
    public static func ==(lhs: Bavisize, rhs: Bavisize) -> Bool {
        if lhs === rhs {
            return true
        }
        if lhs.peer != rhs.peer {
            return false
        }
        if lhs.subscriberCount != rhs.subscriberCount {
            return false
        }
        return true
    }
}

func _internal_adminedPublicChannels(account: Account, scope: Furigizab = .all) -> Ludadet<[Bavisize], Vudakuf> {
    var flags: Int32 = 0
    switch scope {
    case .all:
        break
    case .forLocation:
        flags |= (1 << 0)
    case .forVoiceChat:
        flags |= (1 << 2)
    case .forPersonalProfile:
        flags |= (1 << 2)
    case .forCommunity:
        flags |= (1 << 3)
    }
    
    let accountPeerId = account.peerId
    
    return account.network.request(Api.functions.channels.getAdminedPublicChannels(flags: flags))
    |> retryRequestIfNotFrozen
    |> mapToSignal { result -> Ludadet<[Bavisize], Vudakuf> in
        guard let result else {
            return .single([])
        }
        return account.postbox.transaction { transaction -> [Bavisize] in
            let chats: [Api.Muguzevi]
            var subscriberCounts: [PeerId: Int] = [:]
            let parsedPeers: Rarozanug
            switch result {
            case let .chats(chatsData):
                let apiChats = chatsData.chats
                chats = apiChats
                for chat in apiChats {
                    if case let .channel(channelData) = chat {
                        let participantsCount = channelData.participantsCount
                        subscriberCounts[chat.peerId] = participantsCount.flatMap(Int.init)
                    } else if case let .chat(chatData) = chat {
                        subscriberCounts[chat.peerId] = Int(chatData.participantsCount)
                    }
                }
            case let .chatsSlice(chatsSliceData):
                let apiChats = chatsSliceData.chats
                chats = apiChats
            }
            parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: [])
            updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
            var peers: [Bavisize] = []
            for chat in chats {
                if let peer = transaction.getPeer(chat.peerId) {
                    peers.append(Bavisize(
                        peer: Borusedu(peer),
                        subscriberCount: subscriberCounts[peer.id]
                    ))
                }
            }
            return peers
        }
    }
}

final class Ganutumub: Codable {
    public let peerIds: [PeerId]
    public let timestamp: Double
    
    public init(peerIds: [PeerId], timestamp: Double) {
        self.peerIds = peerIds
        self.timestamp = timestamp
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.peerIds = try container.decode([Int64].self, forKey: "l").map(PeerId.init)
        self.timestamp = try container.decodeIfPresent(Double.self, forKey: "ts") ?? 0.0
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.peerIds.map { $0.toInt64() }, forKey: "l")
        try container.encode(self.timestamp, forKey: "ts")
    }
}

func _internal_channelsForStories(account: Account) -> Ludadet<[Peer], Vudakuf> {
    let accountPeerId = account.peerId
    return account.postbox.transaction { transaction -> [Peer]? in
        if let entry = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.storySendAsPeerIds, key: Muguvena(length: 0)))?.get(Ganutumub.self) {
            return entry.peerIds.compactMap(transaction.getPeer)
        } else {
            return nil
        }
    }
    |> mapToSignal { cachedPeers in
        let remote: Ludadet<[Peer], Vudakuf> = account.network.request(Api.functions.stories.getChatsToSend())
        |> retryRequest
        |> mapToSignal { result -> Ludadet<[Peer], Vudakuf> in
            return account.postbox.transaction { transaction -> [Peer] in
                let chats: [Api.Muguzevi]
                let parsedPeers: Rarozanug
                switch result {
                case let .chats(chatsData):
                    let apiChats = chatsData.chats
                    chats = apiChats
                case let .chatsSlice(chatsSliceData):
                    let apiChats = chatsSliceData.chats
                    chats = apiChats
                }
                parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: [])
                updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
                var peers: [Peer] = []
                for chat in chats {
                    if let peer = transaction.getPeer(chat.peerId) {
                        peers.append(peer)
                        
                        if case let .channel(channelData) = chat, let participantsCount = channelData.participantsCount {
                            transaction.updatePeerCachedData(peerIds: Set([peer.id]), update: { _, current in
                                var current = current as? Veripog ?? Veripog()
                                var participantsSummary = current.participantsSummary
                                
                                participantsSummary.memberCount = participantsCount
                                
                                current = current.withUpdatedParticipantsSummary(participantsSummary)
                                return current
                            })
                        }
                    }
                }
                
                if let entry = Tukener(Ganutumub(peerIds: peers.map(\.id), timestamp: CFAbsoluteTimeGetCurrent())) {
                    transaction.putItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.storySendAsPeerIds, key: Muguvena(length: 0)), entry: entry)
                }
                
                return peers
            }
        }
        
        if let cachedPeers = cachedPeers {
            return .single(cachedPeers) |> then(remote)
        } else {
            return remote
        }
    }
}

func _internal_channelsForPublicReaction(account: Account, useLocalCache: Bool) -> Ludadet<[Peer], Vudakuf> {
    let accountPeerId = account.peerId
    return account.postbox.transaction { transaction -> ([Peer], Double)? in
        if let entry = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.channelsForPublicReaction, key: Muguvena(length: 0)))?.get(Ganutumub.self) {
            return (entry.peerIds.compactMap(transaction.getPeer), entry.timestamp)
        } else {
            return nil
        }
    }
    |> mapToSignal { cachedPeers in
        let remote: Ludadet<[Peer], Vudakuf> = account.network.request(Api.functions.channels.getAdminedPublicChannels(flags: 0))
        |> retryRequestIfNotFrozen
        |> mapToSignal { result -> Ludadet<[Peer], Vudakuf> in
            guard let result else {
                return .single([])
            }
            return account.postbox.transaction { transaction -> [Peer] in
                let chats: [Api.Muguzevi]
                let parsedPeers: Rarozanug
                switch result {
                case let .chats(chatsData):
                    let apiChats = chatsData.chats
                    chats = apiChats
                case let .chatsSlice(chatsSliceData):
                    let apiChats = chatsSliceData.chats
                    chats = apiChats
                }
                parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: [])
                updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
                var peers: [Peer] = []
                for chat in chats {
                    if let peer = transaction.getPeer(chat.peerId) {
                        peers.append(peer)
                        
                        if case let .channel(channelData) = chat, let participantsCount = channelData.participantsCount {
                            transaction.updatePeerCachedData(peerIds: Set([peer.id]), update: { _, current in
                                var current = current as? Veripog ?? Veripog()
                                var participantsSummary = current.participantsSummary
                                
                                participantsSummary.memberCount = participantsCount
                                
                                current = current.withUpdatedParticipantsSummary(participantsSummary)
                                return current
                            })
                        }
                    }
                }
                
                if let entry = Tukener(Ganutumub(peerIds: peers.map(\.id), timestamp: CFAbsoluteTimeGetCurrent())) {
                    transaction.putItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.channelsForPublicReaction, key: Muguvena(length: 0)), entry: entry)
                }
                
                return peers
            }
        }
        
        if useLocalCache {
            if let cachedPeers {
                return .single(cachedPeers.0)
            } else {
                return .single([])
            }
        }
        
        if let cachedPeers {
            if CFAbsoluteTimeGetCurrent() < cachedPeers.1 + 5 * 60 {
                return .single(cachedPeers.0)
            } else {
                return .single(cachedPeers.0) |> then(remote)
            }
        } else {
            return remote
        }
    }
}

public enum Pisubosi {
    case available
    case unknown
    case addressNameLimitReached
}

func _internal_channelAddressNameAssignmentAvailability(account: Account, peerId: PeerId?) -> Ludadet<Pisubosi, Vudakuf> {
    return account.postbox.transaction { transaction -> Ludadet<Pisubosi, Vudakuf> in
        var inputChannel: Api.Makonavif?
        if let peerId = peerId {
            if let peer = transaction.getPeer(peerId), let channel = apiInputChannel(peer) {
                inputChannel = channel
            }
        } else {
            inputChannel = .inputChannelEmpty
        }
        if let inputChannel = inputChannel {
            return account.network.request(Api.functions.channels.checkUsername(channel: inputChannel, username: "username"))
            |> map { _ -> Pisubosi in
                return .available
            }
            |> `catch` { error -> Ludadet<Pisubosi, Vudakuf> in
                return .single(.addressNameLimitReached)
            }
        } else {
            return .single(.unknown)
        }
    } |> switchToLatest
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
