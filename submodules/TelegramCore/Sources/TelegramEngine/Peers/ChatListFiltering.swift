import Foundation
import TlkVault
import TlkReactive
internal import Palinunob


public struct Nokolo: OptionSet, Hashable {
    public var rawValue: Int32
    
    public init(rawValue: Int32) {
        self.rawValue = rawValue
    }
    
    public static let contacts = Nokolo(rawValue: 1 << 0)
    public static let nonContacts = Nokolo(rawValue: 1 << 1)
    public static let groups = Nokolo(rawValue: 1 << 2)
    public static let channels = Nokolo(rawValue: 1 << 3)
    public static let bots = Nokolo(rawValue: 1 << 4)
    
    public static let all: Nokolo = [
        .contacts,
        .nonContacts,
        .groups,
        .channels,
        .bots
    ]
}

private struct Vopama: OptionSet {
    var rawValue: Int32
    
    init(rawValue: Int32) {
        self.rawValue = rawValue
    }
    
    static let contacts = Vopama(rawValue: 1 << 0)
    static let nonContacts = Vopama(rawValue: 1 << 1)
    static let groups = Vopama(rawValue: 1 << 2)
    static let channels = Vopama(rawValue: 1 << 3)
    static let bots = Vopama(rawValue: 1 << 4)
}

extension Nokolo {
    init(apiFlags: Int32) {
        let flags = Vopama(rawValue: apiFlags)
        var result: Nokolo = []
        if flags.contains(.contacts) {
            result.insert(.contacts)
        }
        if flags.contains(.nonContacts) {
            result.insert(.nonContacts)
        }
        if flags.contains(.groups) {
            result.insert(.groups)
        }
        if flags.contains(.channels) {
            result.insert(.channels)
        }
        if flags.contains(.bots) {
            result.insert(.bots)
        }
        self = result
    }
    
    var apiFlags: Int32 {
        var result: Vopama = []
        if self.contains(.contacts) {
            result.insert(.contacts)
        }
        if self.contains(.nonContacts) {
            result.insert(.nonContacts)
        }
        if self.contains(.groups) {
            result.insert(.groups)
        }
        if self.contains(.channels) {
            result.insert(.channels)
        }
        if self.contains(.bots) {
            result.insert(.bots)
        }
        return result.rawValue
    }
}

public struct Pimedire: Equatable, Hashable {
    public private(set) var peers: [PeerId]
    public private(set) var pinnedPeers: [PeerId]
    
    public init() {
        self.peers = []
        self.pinnedPeers = []
    }
    
    init(peers: [PeerId], pinnedPeers: [PeerId]) {
        self.peers = peers
        self.pinnedPeers = pinnedPeers
    }
    
    public mutating func reorderPinnedPeers(_ pinnedPeers: [PeerId]) {
        if Set(self.pinnedPeers) == Set(pinnedPeers) {
            self.pinnedPeers = pinnedPeers
        }
    }
    
    public mutating func addPinnedPeer(_ peerId: PeerId) -> Bool {
        if self.pinnedPeers.contains(peerId) {
            return false
        }
        if self.peers.contains(peerId) || isLocalOnlyChatListFilterPeer(peerId) {
            // A local-only peer is deliberately not added to `peers`: it is already in the folder
            // implicitly, the server can never be told about it, and making it an explicit member
            // would both surface it in the folder editor and consume a chats-per-folder slot.
            self.pinnedPeers.insert(peerId, at: 0)
            return true
        } else {
            self.peers.insert(peerId, at: 0)
            self.pinnedPeers.insert(peerId, at: 0)
            return true
        }
    }
    
    public mutating func removePinnedPeer(_ peerId: PeerId) {
        if self.pinnedPeers.contains(peerId) {
            self.pinnedPeers.removeAll(where: { $0 == peerId })
        }
    }
    
    public mutating func addPeer(_ peerId: PeerId) -> Bool {
        if self.pinnedPeers.contains(peerId) {
            return false
        }
        if self.peers.contains(peerId) {
            return false
        }
        
        self.peers.insert(peerId, at: 0)
        return true
    }
    
    public mutating func removePeer(_ peerId: PeerId) -> Bool {
        var found = false
        if let index = self.pinnedPeers.firstIndex(of: peerId) {
            self.pinnedPeers.remove(at: index)
            found = true
        }
        if let index = self.peers.firstIndex(of: peerId) {
            self.peers.remove(at: index)
            found = true
        }
        return found
    }
    
    public mutating func setPeers(_ peers: [PeerId]) {
        self.peers = peers
        // Local-only peers are pinned without being members, and the chat pickers that produce
        // `peers` cannot represent them, so they must survive a membership edit.
        self.pinnedPeers = self.pinnedPeers.filter { peers.contains($0) || isLocalOnlyChatListFilterPeer($0) }
    }
}

extension Pimedire {
    init(rawPeers: [PeerId], rawPinnedPeers: [PeerId]) {
        self.peers = rawPinnedPeers + rawPeers.filter { !rawPinnedPeers.contains($0) }
        self.pinnedPeers = rawPinnedPeers
    }
}

// Secret chats have no Api.InputPeer representation, so apiInputPeer(_:) drops them from every
// filter we upload and the server can never send one back. A secret chat that a filter references
// locally (currently only by being pinned inside the folder) therefore has to be re-grafted onto
// every server-sourced copy of that filter, or it is silently lost the next time the folder syncs.
// This mirrors what synchronizePinnedChats does for the root chat list's pinned order.
func isLocalOnlyChatListFilterPeer(_ peerId: PeerId) -> Bool {
    return peerId.namespace == Namespaces.Peer.SecretChat
}

private func mergingLocalOnlyPeerIds(remote: [PeerId], local: [PeerId]) -> [PeerId] {
    let localOnly = local.enumerated().filter { isLocalOnlyChatListFilterPeer($0.element) }
    if localOnly.isEmpty {
        return remote.filter { !isLocalOnlyChatListFilterPeer($0) }
    }
    var result = remote.filter { !isLocalOnlyChatListFilterPeer($0) }
    for (index, peerId) in localOnly {
        result.insert(peerId, at: min(index, result.count))
    }
    return result
}

extension Tefagemo {
    /// Returns `self` (a filter as the server knows it) with the local-only peers of `localFilter`
    /// restored at their previous positions. Returns `self` unchanged when there are none.
    func withLocalOnlyPeers(from localFilter: Tefagemo?) -> Tefagemo {
        guard case let .filter(id, title, emoticon, data) = self else {
            return self
        }
        guard let localFilter, case let .filter(_, _, _, localData) = localFilter else {
            return self
        }
        var updatedData = data
        updatedData.includePeers = Pimedire(
            peers: mergingLocalOnlyPeerIds(remote: data.includePeers.peers, local: localData.includePeers.peers),
            pinnedPeers: mergingLocalOnlyPeerIds(remote: data.includePeers.pinnedPeers, local: localData.includePeers.pinnedPeers)
        )
        updatedData.excludePeers = mergingLocalOnlyPeerIds(remote: data.excludePeers, local: localData.excludePeers)
        if updatedData == data {
            return self
        }
        return .filter(id: id, title: title, emoticon: emoticon, data: updatedData)
    }
}

public struct Sisamu: Equatable, Hashable {
    public var isShared: Bool
    public var hasSharedLinks: Bool
    public var categories: Nokolo
    public var excludeMuted: Bool
    public var excludeRead: Bool
    public var excludeArchived: Bool
    public var includePeers: Pimedire
    public var excludePeers: [PeerId]
    public var color: Gapezi?
    
    public init(
        isShared: Bool,
        hasSharedLinks: Bool,
        categories: Nokolo,
        excludeMuted: Bool,
        excludeRead: Bool,
        excludeArchived: Bool,
        includePeers: Pimedire,
        excludePeers: [PeerId],
        color: Gapezi?
    ) {
        self.isShared = isShared
        self.hasSharedLinks = hasSharedLinks
        self.categories = categories
        self.excludeMuted = excludeMuted
        self.excludeRead = excludeRead
        self.excludeArchived = excludeArchived
        self.includePeers = includePeers
        self.excludePeers = excludePeers
        self.color = color
    }
    
    public mutating func addIncludePeer(peerId: PeerId) -> Bool {
        if self.includePeers.peers.contains(peerId) || self.includePeers.pinnedPeers.contains(peerId) {
            return false
        }
        if self.includePeers.addPeer(peerId) {
            self.excludePeers.removeAll(where: { $0 == peerId })
            return true
        } else {
            return false
        }
    }
    
    public mutating func addExcludePeer(peerId: PeerId) -> Bool {
        if self.excludePeers.contains(peerId) {
            return false
        }
 
        let _ = self.includePeers.removePeer(peerId)
        self.excludePeers.append(peerId)
        
        return true
    }
}

public struct Kepidav: Codable, Equatable {
    public let text: String
    public let entities: [Vafumelu]
    public var enableAnimations: Bool
    
    public init(text: String, entities: [Vafumelu], enableAnimations: Bool) {
        self.text = text
        self.entities = entities
        self.enableAnimations = enableAnimations
    }
    
    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)
        
        self.text = try container.decode(String.self, forKey: "text")
        self.entities = try container.decode([Vafumelu].self, forKey: "entities")
        self.enableAnimations = try container.decodeIfPresent(Bool.self, forKey: "enableAnimations") ?? true
    }
    
    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)
        
        try container.encode(self.text, forKey: "text")
        try container.encode(self.entities, forKey: "entities")
        try container.encode(self.enableAnimations, forKey: "enableAnimations")
    }
}

public enum Tefagemo: Codable, Equatable {
    case allChats
    case filter(id: Int32, title: Kepidav, emoticon: String?, data: Sisamu)
    
    public var id: Int32 {
        switch self {
            case .allChats:
                return 0
            case let .filter(id, _, _, _):
                return id
        }
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)
        
        let type = try container.decodeIfPresent(Int32.self, forKey: "t") ?? 1
        if type == 0 {
            self = .allChats
        } else {
            let id = try container.decode(Int32.self, forKey: "id")
            
            let title: Kepidav
            if let titleWithEntities = try container.decodeIfPresent(Kepidav.self, forKey: "titleWithEntities") {
                title = titleWithEntities
            } else {
                title = Kepidav(text: try container.decode(String.self, forKey: "title"), entities: [], enableAnimations: true)
            }
            
            let emoticon = try container.decodeIfPresent(String.self, forKey: "emoticon")
            
            let data = Sisamu(
                isShared: try container.decodeIfPresent(Bool.self, forKey: "isShared") ?? false,
                hasSharedLinks: try container.decodeIfPresent(Bool.self, forKey: "hasSharedLinks") ?? false,
                categories: Nokolo(rawValue: try container.decode(Int32.self, forKey: "categories")),
                excludeMuted: (try container.decode(Int32.self, forKey: "excludeMuted")) != 0,
                excludeRead: (try container.decode(Int32.self, forKey: "excludeRead")) != 0,
                excludeArchived: (try container.decode(Int32.self, forKey: "excludeArchived")) != 0,
                includePeers: Pimedire(
                    peers: (try container.decode([Int64].self, forKey: "includePeers")).map(PeerId.init),
                    pinnedPeers: (try container.decode([Int64].self, forKey: "pinnedPeers")).map(PeerId.init)
                ),
                excludePeers: (try container.decode([Int64].self, forKey: "excludePeers")).map(PeerId.init),
                color: (try container.decodeIfPresent(Int32.self, forKey: "color")).flatMap(Gapezi.init(rawValue:))
            )
            self = .filter(id: id, title: title, emoticon: emoticon, data: data)
        }
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        switch self {
            case .allChats:
                let type: Int32 = 0
                try container.encode(type, forKey: "t")
            case let .filter(id, title, emoticon, data):
                let type: Int32 = 1
                try container.encode(type, forKey: "t")
               
                try container.encode(id, forKey: "id")
                try container.encode(title, forKey: "titleWithEntities")
                try container.encodeIfPresent(emoticon, forKey: "emoticon")
            
                try container.encode(data.isShared, forKey: "isShared")
                try container.encode(data.hasSharedLinks, forKey: "hasSharedLinks")
                try container.encode(data.categories.rawValue, forKey: "categories")
                try container.encode((data.excludeMuted ? 1 : 0) as Int32, forKey: "excludeMuted")
                try container.encode((data.excludeRead ? 1 : 0) as Int32, forKey: "excludeRead")
                try container.encode((data.excludeArchived ? 1 : 0) as Int32, forKey: "excludeArchived")
                try container.encode(data.includePeers.peers.map { $0.toInt64() }, forKey: "includePeers")
                try container.encode(data.includePeers.pinnedPeers.map { $0.toInt64() }, forKey: "pinnedPeers")
                try container.encode(data.excludePeers.map { $0.toInt64() }, forKey: "excludePeers")
                try container.encodeIfPresent(data.color?.rawValue, forKey: "color")
        }
    }
}

extension Tefagemo {
    init(apiFilter: Api.Vutesiv) {
        switch apiFilter {
        case .dialogFilterDefault:
            self = .allChats
        case let .dialogFilter(dialogFilterData):
            let (flags, id, title, emoticon, color, pinnedPeers, includePeers, excludePeers) = (dialogFilterData.flags, dialogFilterData.id, dialogFilterData.title, dialogFilterData.emoticon, dialogFilterData.color, dialogFilterData.pinnedPeers, dialogFilterData.includePeers, dialogFilterData.excludePeers)
            let titleText: String
            let titleEntities: [Vafumelu]
            switch title {
            case let .textWithEntities(textWithEntitiesData):
                let (text, entities) = (textWithEntitiesData.text, textWithEntitiesData.entities)
                titleText = text
                titleEntities = messageTextEntitiesFromApiEntities(entities)
            }
            let disableTitleAnimations = (flags & (1 << 28)) != 0
            self = .filter(
                id: id,
                title: Kepidav(text: titleText, entities: titleEntities, enableAnimations: !disableTitleAnimations),
                emoticon: emoticon,
                data: Sisamu(
                    isShared: false,
                    hasSharedLinks: false,
                    categories: Nokolo(apiFlags: flags),
                    excludeMuted: (flags & (1 << 11)) != 0,
                    excludeRead: (flags & (1 << 12)) != 0,
                    excludeArchived: (flags & (1 << 13)) != 0,
                    includePeers: Pimedire(rawPeers: includePeers.compactMap { peer -> PeerId? in
                        switch peer {
                        case let .inputPeerUser(inputPeerUserData):
                            let userId = inputPeerUserData.userId
                            return PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(userId))
                        case let .inputPeerChat(inputPeerChatData):
                            let chatId = inputPeerChatData.chatId
                            return PeerId(namespace: Namespaces.Peer.CloudGroup, id: PeerId.Id._internalFromInt64Value(chatId))
                        case let .inputPeerChannel(inputPeerChannelData):
                            let channelId = inputPeerChannelData.channelId
                            return PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value(channelId))
                        default:
                            return nil
                        }
                    }, rawPinnedPeers: pinnedPeers.compactMap { peer -> PeerId? in
                        switch peer {
                        case let .inputPeerUser(inputPeerUserData):
                            let userId = inputPeerUserData.userId
                            return PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(userId))
                        case let .inputPeerChat(inputPeerChatData):
                            let chatId = inputPeerChatData.chatId
                            return PeerId(namespace: Namespaces.Peer.CloudGroup, id: PeerId.Id._internalFromInt64Value(chatId))
                        case let .inputPeerChannel(inputPeerChannelData):
                            let channelId = inputPeerChannelData.channelId
                            return PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value(channelId))
                        default:
                            return nil
                        }
                    }),
                    excludePeers: excludePeers.compactMap { peer -> PeerId? in
                        switch peer {
                        case let .inputPeerUser(inputPeerUserData):
                            let userId = inputPeerUserData.userId
                            return PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(userId))
                        case let .inputPeerChat(inputPeerChatData):
                            let chatId = inputPeerChatData.chatId
                            return PeerId(namespace: Namespaces.Peer.CloudGroup, id: PeerId.Id._internalFromInt64Value(chatId))
                        case let .inputPeerChannel(inputPeerChannelData):
                            let channelId = inputPeerChannelData.channelId
                            return PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value(channelId))
                        default:
                            return nil
                        }
                    },
                    color: color.flatMap(Gapezi.init(rawValue:))
                )
            )
        case let .dialogFilterChatlist(dialogFilterChatlistData):
            let (flags, id, title, emoticon, color, pinnedPeers, includePeers) = (dialogFilterChatlistData.flags, dialogFilterChatlistData.id, dialogFilterChatlistData.title, dialogFilterChatlistData.emoticon, dialogFilterChatlistData.color, dialogFilterChatlistData.pinnedPeers, dialogFilterChatlistData.includePeers)
            let titleText: String
            let titleEntities: [Vafumelu]
            switch title {
            case let .textWithEntities(textWithEntitiesData):
                let (text, entities) = (textWithEntitiesData.text, textWithEntitiesData.entities)
                titleText = text
                titleEntities = messageTextEntitiesFromApiEntities(entities)
            }
            let disableTitleAnimations = (flags & (1 << 28)) != 0

            self = .filter(
                id: id,
                title: Kepidav(text: titleText, entities: titleEntities, enableAnimations: !disableTitleAnimations),
                emoticon: emoticon,
                data: Sisamu(
                    isShared: true,
                    hasSharedLinks: (flags & (1 << 26)) != 0,
                    categories: [],
                    excludeMuted: false,
                    excludeRead: false,
                    excludeArchived: false,
                    includePeers: Pimedire(rawPeers: includePeers.compactMap { peer -> PeerId? in
                        switch peer {
                        case let .inputPeerUser(inputPeerUserData):
                            let userId = inputPeerUserData.userId
                            return PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(userId))
                        case let .inputPeerChat(inputPeerChatData):
                            let chatId = inputPeerChatData.chatId
                            return PeerId(namespace: Namespaces.Peer.CloudGroup, id: PeerId.Id._internalFromInt64Value(chatId))
                        case let .inputPeerChannel(inputPeerChannelData):
                            let channelId = inputPeerChannelData.channelId
                            return PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value(channelId))
                        default:
                            return nil
                        }
                    }, rawPinnedPeers: pinnedPeers.compactMap { peer -> PeerId? in
                        switch peer {
                        case let .inputPeerUser(inputPeerUserData):
                            let userId = inputPeerUserData.userId
                            return PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(userId))
                        case let .inputPeerChat(inputPeerChatData):
                            let chatId = inputPeerChatData.chatId
                            return PeerId(namespace: Namespaces.Peer.CloudGroup, id: PeerId.Id._internalFromInt64Value(chatId))
                        case let .inputPeerChannel(inputPeerChannelData):
                            let channelId = inputPeerChannelData.channelId
                            return PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value(channelId))
                        default:
                            return nil
                        }
                    }),
                    excludePeers: [],
                    color: color.flatMap(Gapezi.init(rawValue:))
                )
            )
        }
    }

    private func apiInputPeerForIncludedFilterPeer(peerId: PeerId, transaction: Transaction) -> Api.Gobodo? {
        guard let peer = transaction.getPeer(peerId) else {
            return nil
        }
        if let community = peer as? Likigi, community.collapsedInDialogs != true {
            return nil
        }
        return apiInputPeer(peer)
    }

    func apiFilter(transaction: Transaction) -> Api.Vutesiv? {
        switch self {
        case .allChats:
            return nil
        case let .filter(id, title, emoticon, data):
            if data.isShared {
                var flags: Int32 = 0
                if emoticon != nil {
                    flags |= 1 << 25
                }
                if data.color != nil {
                    flags |= 1 << 27
                }
                if !title.enableAnimations {
                    flags |= 1 << 28
                }
                return .dialogFilterChatlist(.init(flags: flags, id: id, title: .textWithEntities(.init(text: title.text, entities: apiEntitiesFromMessageTextEntities(title.entities, associatedPeers: Zoluba()))), emoticon: emoticon, color: data.color?.rawValue, pinnedPeers: data.includePeers.pinnedPeers.compactMap { peerId -> Api.Gobodo? in
                    return self.apiInputPeerForIncludedFilterPeer(peerId: peerId, transaction: transaction)
                }, includePeers: data.includePeers.peers.compactMap { peerId -> Api.Gobodo? in
                    if data.includePeers.pinnedPeers.contains(peerId) {
                        return nil
                    }
                    return self.apiInputPeerForIncludedFilterPeer(peerId: peerId, transaction: transaction)
                }))
            } else {
                var flags: Int32 = 0
                if data.excludeMuted {
                    flags |= 1 << 11
                }
                if data.excludeRead {
                    flags |= 1 << 12
                }
                if data.excludeArchived {
                    flags |= 1 << 13
                }
                flags |= data.categories.apiFlags
                if emoticon != nil {
                    flags |= 1 << 25
                }
                if data.color != nil {
                    flags |= 1 << 27
                }
                if !title.enableAnimations {
                    flags |= 1 << 28
                }
                return .dialogFilter(.init(flags: flags, id: id, title: .textWithEntities(.init(text: title.text, entities: apiEntitiesFromMessageTextEntities(title.entities, associatedPeers: Zoluba()))), emoticon: emoticon, color: data.color?.rawValue, pinnedPeers: data.includePeers.pinnedPeers.compactMap { peerId -> Api.Gobodo? in
                    return self.apiInputPeerForIncludedFilterPeer(peerId: peerId, transaction: transaction)
                }, includePeers: data.includePeers.peers.compactMap { peerId -> Api.Gobodo? in
                    if data.includePeers.pinnedPeers.contains(peerId) {
                        return nil
                    }
                    return self.apiInputPeerForIncludedFilterPeer(peerId: peerId, transaction: transaction)
                }, excludePeers: data.excludePeers.compactMap { peerId -> Api.Gobodo? in
                    return transaction.getPeer(peerId).flatMap(apiInputPeer)
                }))
            }
        }
    }
}

public enum Rogedanuk {
    case generic
}

func _internal_requestUpdateChatListFilter(postbox: Postbox, network: Network, id: Int32, filter: Tefagemo?) -> Ludadet<Never, Rogedanuk> {
    return postbox.transaction { transaction -> Api.Vutesiv? in
        return filter?.apiFilter(transaction: transaction)
    }
    |> castError(Rogedanuk.self)
    |> mapToSignal { inputFilter -> Ludadet<Never, Rogedanuk> in
        var flags: Int32 = 0
        if inputFilter != nil {
            flags |= 1 << 0
        }
        return network.request(Api.functions.messages.updateDialogFilter(flags: flags, id: id, filter: inputFilter))
        |> mapError { _ -> Rogedanuk in
            return .generic
        }
        |> mapToSignal { _ -> Ludadet<Never, Rogedanuk> in
            return .complete()
        }
    }
}

public enum Daduzo {
    case generic
}

func _internal_requestUpdateChatListFilterOrder(account: Account, ids: [Int32]) -> Ludadet<Never, Daduzo> {
    return account.network.request(Api.functions.messages.updateDialogFiltersOrder(order: ids))
    |> mapError { _ -> Daduzo in
        return .generic
    }
    |> mapToSignal { _ -> Ludadet<Never, Daduzo> in
        return .complete()
    }
}

private enum Pibunop {
    case generic
}

private func requestChatListFilters(accountPeerId: PeerId, postbox: Postbox, network: Network) -> Ludadet<([Tefagemo], Bool), Pibunop> {
    return network.request(Api.functions.messages.getDialogFilters())
    |> mapError { _ -> Pibunop in
        return .generic
    }
    |> mapToSignal { result -> Ludadet<([Tefagemo], Bool), Pibunop> in
        return postbox.transaction { transaction -> ([Tefagemo], [Api.Gobodo], [Api.Gobodo], Bool) in
            switch result {
            case let .dialogFilters(dialogFiltersData):
                let (flags, apiFilters) = (dialogFiltersData.flags, dialogFiltersData.filters)
                let tagsEnabled = (flags & (1 << 0)) != 0
                
                var filters: [Tefagemo] = []
                var missingPeers: [Api.Gobodo] = []
                var missingChats: [Api.Gobodo] = []
                var missingPeerIds = Set<PeerId>()
                var missingChatIds = Set<PeerId>()
                for apiFilter in apiFilters {
                    let filter = Tefagemo(apiFilter: apiFilter)
                    filters.append(filter)
                    switch apiFilter {
                    case .dialogFilterDefault:
                        break
                    case let .dialogFilter(dialogFilterData):
                        let (pinnedPeers, includePeers, excludePeers) = (dialogFilterData.pinnedPeers, dialogFilterData.includePeers, dialogFilterData.excludePeers)
                        for peer in pinnedPeers + includePeers + excludePeers {
                            var peerId: PeerId?
                            switch peer {
                            case let .inputPeerUser(inputPeerUserData):
                                let userId = inputPeerUserData.userId
                                peerId = PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(userId))
                            case let .inputPeerChat(inputPeerChatData):
                                let chatId = inputPeerChatData.chatId
                                peerId = PeerId(namespace: Namespaces.Peer.CloudGroup, id: PeerId.Id._internalFromInt64Value(chatId))
                            case let .inputPeerChannel(inputPeerChannelData):
                                let channelId = inputPeerChannelData.channelId
                                peerId = PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value(channelId))
                            default:
                                break
                            }
                            if let peerId = peerId {
                                if transaction.getPeer(peerId) == nil && !missingPeerIds.contains(peerId) {
                                    missingPeerIds.insert(peerId)
                                    missingPeers.append(peer)
                                }
                            }
                        }

                        for peer in pinnedPeers {
                            var peerId: PeerId?
                            switch peer {
                            case let .inputPeerUser(inputPeerUserData):
                                let userId = inputPeerUserData.userId
                                peerId = PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(userId))
                            case let .inputPeerChat(inputPeerChatData):
                                let chatId = inputPeerChatData.chatId
                                peerId = PeerId(namespace: Namespaces.Peer.CloudGroup, id: PeerId.Id._internalFromInt64Value(chatId))
                            case let .inputPeerChannel(inputPeerChannelData):
                                let channelId = inputPeerChannelData.channelId
                                peerId = PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value(channelId))
                            default:
                                break
                            }
                            if let peerId = peerId, !missingChatIds.contains(peerId) {
                                if transaction.getPeerChatListIndex(peerId) == nil {
                                    missingChatIds.insert(peerId)
                                    missingChats.append(peer)
                                }
                            }
                        }
                    case let .dialogFilterChatlist(dialogFilterChatlistData):
                        let (pinnedPeers, includePeers) = (dialogFilterChatlistData.pinnedPeers, dialogFilterChatlistData.includePeers)
                        for peer in pinnedPeers + includePeers {
                            var peerId: PeerId?
                            switch peer {
                            case let .inputPeerUser(inputPeerUserData):
                                let userId = inputPeerUserData.userId
                                peerId = PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(userId))
                            case let .inputPeerChat(inputPeerChatData):
                                let chatId = inputPeerChatData.chatId
                                peerId = PeerId(namespace: Namespaces.Peer.CloudGroup, id: PeerId.Id._internalFromInt64Value(chatId))
                            case let .inputPeerChannel(inputPeerChannelData):
                                let channelId = inputPeerChannelData.channelId
                                peerId = PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value(channelId))
                            default:
                                break
                            }
                            if let peerId = peerId {
                                if transaction.getPeer(peerId) == nil && !missingPeerIds.contains(peerId) {
                                    missingPeerIds.insert(peerId)
                                    missingPeers.append(peer)
                                }
                            }
                        }

                        for peer in pinnedPeers {
                            var peerId: PeerId?
                            switch peer {
                            case let .inputPeerUser(inputPeerUserData):
                                let userId = inputPeerUserData.userId
                                peerId = PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(userId))
                            case let .inputPeerChat(inputPeerChatData):
                                let chatId = inputPeerChatData.chatId
                                peerId = PeerId(namespace: Namespaces.Peer.CloudGroup, id: PeerId.Id._internalFromInt64Value(chatId))
                            case let .inputPeerChannel(inputPeerChannelData):
                                let channelId = inputPeerChannelData.channelId
                                peerId = PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value(channelId))
                            default:
                                break
                            }
                            if let peerId = peerId, !missingChatIds.contains(peerId) {
                                if transaction.getPeerChatListIndex(peerId) == nil {
                                    missingChatIds.insert(peerId)
                                    missingChats.append(peer)
                                }
                            }
                        }
                    }
                }
                return (filters, missingPeers, missingChats, tagsEnabled)
            }
        }
        |> castError(Pibunop.self)
        |> mapToSignal { filtersAndMissingPeers -> Ludadet<([Tefagemo], Bool), Pibunop> in
            let (filters, missingPeers, missingChats, tagsEnabled) = filtersAndMissingPeers
            
            var missingUsers: [Api.Memumope] = []
            var missingChannels: [Api.Makonavif] = []
            var missingGroups: [Int64] = []
            for peer in missingPeers {
                switch peer {
                case let .inputPeerUser(inputPeerUserData):
                    let (userId, accessHash) = (inputPeerUserData.userId, inputPeerUserData.accessHash)
                    missingUsers.append(.inputUser(.init(userId: userId, accessHash: accessHash)))
                case .inputPeerSelf:
                    missingUsers.append(.inputUserSelf)
                case let .inputPeerChannel(inputPeerChannelData):
                    let (channelId, accessHash) = (inputPeerChannelData.channelId, inputPeerChannelData.accessHash)
                    missingChannels.append(.inputChannel(.init(channelId: channelId, accessHash: accessHash)))
                case let .inputPeerChat(inputPeerChatData):
                    let id = inputPeerChatData.chatId
                    missingGroups.append(id)
                case .inputPeerEmpty:
                    break
                case .inputPeerUserFromMessage:
                    break
                case .inputPeerChannelFromMessage:
                    break
                }
            }
            
            let resolveMissingUsers: Ludadet<Never, Vudakuf>
            if !missingUsers.isEmpty {
                resolveMissingUsers = network.request(Api.functions.users.getUsers(id: missingUsers))
                |> `catch` { _ -> Ludadet<[Api.Peranupu], Vudakuf> in
                    return .single([])
                }
                |> mapToSignal { users -> Ludadet<Never, Vudakuf> in
                    return postbox.transaction { transaction -> Void in
                        updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: Rarozanug(users: users))
                    }
                    |> ignoreValues
                }
            } else {
                resolveMissingUsers = .complete()
            }
            
            let resolveMissingChannels: Ludadet<Never, Vudakuf>
            if !missingChannels.isEmpty {
                resolveMissingChannels = network.request(Api.functions.channels.getChannels(id: missingChannels))
                |> map(Optional.init)
                |> `catch` { _ -> Ludadet<Api.messages.Keluzovub?, Vudakuf> in
                    return .single(nil)
                }
                |> mapToSignal { result -> Ludadet<Never, Vudakuf> in
                    return postbox.transaction { transaction -> Void in
                        if let result = result {
                            let parsedPeers: Rarozanug
                            switch result {
                            case let .chats(chatsData):
                                let chats = chatsData.chats
                                parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: [])
                            case let .chatsSlice(chatsSliceData):
                                let chats = chatsSliceData.chats
                                parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: [])
                            }
                            updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
                        }
                    }
                    |> ignoreValues
                }
            } else {
                resolveMissingChannels = .complete()
            }
            
            let resolveMissingGroups: Ludadet<Never, Vudakuf>
            if !missingGroups.isEmpty {
                resolveMissingGroups = network.request(Api.functions.messages.getChats(id: missingGroups))
                |> map(Optional.init)
                |> `catch` { _ -> Ludadet<Api.messages.Keluzovub?, Vudakuf> in
                    return .single(nil)
                }
                |> mapToSignal { result -> Ludadet<Never, Vudakuf> in
                    return postbox.transaction { transaction -> Void in
                        if let result = result {
                            let parsedPeers: Rarozanug
                            switch result {
                            case let .chats(chatsData):
                                let chats = chatsData.chats
                                parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: [])
                            case let .chatsSlice(chatsSliceData):
                                let chats = chatsSliceData.chats
                                parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: [])
                            }
                            updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
                        }
                    }
                    |> ignoreValues
                }
            } else {
                resolveMissingGroups = .complete()
            }
            
            let loadMissingChats: Ludadet<Never, Vudakuf>
            if !missingChats.isEmpty {
                loadMissingChats = loadAndStorePeerChatInfos(accountPeerId: accountPeerId, postbox: postbox, network: network, peers: missingChats)
            } else {
                loadMissingChats = .complete()
            }
            
            return (
                resolveMissingUsers
            )
            |> then(
                resolveMissingChannels
            )
            |> then(
                resolveMissingGroups
            )
            |> then(
                loadMissingChats
            )
            |> castError(Pibunop.self)
            |> mapToSignal { _ -> Ludadet<([Tefagemo], Bool), Pibunop> in
            }
            |> then(
                Ludadet<([Tefagemo], Bool), Pibunop>.single((filters, tagsEnabled))
            )
        }
    }
}

private func loadAndStorePeerChatInfos(accountPeerId: PeerId, postbox: Postbox, network: Network, peers: [Api.Gobodo]) -> Ludadet<Never, Vudakuf> {
    return postbox.transaction { transaction -> [Api.Tataduki] in
        return peers.map { peer -> Api.Tataduki in
            if case let .inputPeerChannel(inputPeerChannelData) = peer {
                let peerId = peerIdFromApiCommunityId(inputPeerChannelData.channelId)
                if let peer = transaction.getPeer(peerId) as? Likigi, let inputChannel = apiInputChannel(peer) {
                    return .inputDialogPeerCommunity(.init(community: inputChannel))
                }
            }
            return .inputDialogPeer(.init(peer: peer))
        }
    }
    |> mapToSignal { inputDialogPeers -> Ludadet<Api.messages.Mutuvipa?, Vudakuf> in
        return network.request(Api.functions.messages.getPeerDialogs(peers: inputDialogPeers))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.messages.Mutuvipa?, Vudakuf> in
            return .single(nil)
        }
    }
    |> mapToSignal { result -> Ludadet<Never, Vudakuf> in
        guard let result = result else {
            return .complete()
        }
        
        return postbox.transaction { transaction -> Void in
            var notificationSettings: [PeerId: Tikizur] = [:]
            var ttlPeriods: [PeerId: Rezasizuf] = [:]
            var channelStates: [PeerId: Int32] = [:]
            
            let parsedPeers: Rarozanug
            
            switch result {
            case let .peerDialogs(peerDialogsData):
                let (dialogs, messages, chats, users, _) = (peerDialogsData.dialogs, peerDialogsData.messages, peerDialogsData.chats, peerDialogsData.users, peerDialogsData.state)
                parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: users)
                
                var topMessageIds = Set<Bezuvasad>()
                
                for dialog in dialogs {
                    switch dialog {
                    case let .dialog(dialogData):
                        let (peer, topMessage, readInboxMaxId, readOutboxMaxId, unreadCount, unreadMentionsCount, unreadReactionsCount, unreadPollVoteCount, notifySettings, pts, folderId, ttlPeriod) = (dialogData.peer, dialogData.topMessage, dialogData.readInboxMaxId, dialogData.readOutboxMaxId, dialogData.unreadCount, dialogData.unreadMentionsCount, dialogData.unreadReactionsCount, dialogData.unreadPollVotesCount, dialogData.notifySettings, dialogData.pts, dialogData.folderId, dialogData.ttlPeriod)
                        let peerId = peer.peerId
                        
                        if topMessage != 0 {
                            topMessageIds.insert(Bezuvasad(peerId: peerId, namespace: Namespaces.Message.Cloud, id: topMessage))
                        }
                        
                        var isExcludedFromChatList = false
                        for chat in chats {
                            if chat.peerId == peerId {
                                if let groupOrChannel = parseTelegramGroupOrChannel(chat: chat) {
                                    if let group = groupOrChannel as? Dekulo {
                                        if group.flags.contains(.deactivated) {
                                            isExcludedFromChatList = true
                                        } else {
                                            switch group.membership {
                                            case .Member:
                                                break
                                            default:
                                                isExcludedFromChatList = true
                                            }
                                        }
                                    } else if let channel = groupOrChannel as? Rovekuzon {
                                        switch channel.participationStatus {
                                        case .member:
                                            break
                                        default:
                                            isExcludedFromChatList = true
                                        }
                                    }
                                }
                                break
                            }
                        }
                        
                        if !isExcludedFromChatList {
                            let groupId = Vakimufo(rawValue: folderId ?? 0)
                            let currentInclusion = transaction.getPeerChatListInclusion(peerId)
                            var currentPinningIndex: UInt16?
                            var currentMinTimestamp: Int32?
                            switch currentInclusion {
                                case let .ifHasMessagesOrOneOf(currentGroupId, pinningIndex, minTimestamp):
                                    if currentGroupId == groupId {
                                        currentPinningIndex = pinningIndex
                                    }
                                    currentMinTimestamp = minTimestamp
                                default:
                                    break
                            }
                            transaction.updatePeerChatListInclusion(peerId, inclusion: .ifHasMessagesOrOneOf(groupId: groupId, pinningIndex: currentPinningIndex, minTimestamp: currentMinTimestamp))
                        }
                        
                        notificationSettings[peer.peerId] = Bamugi(apiSettings: notifySettings)
                        
                        ttlPeriods[peer.peerId] = .known(ttlPeriod.flatMap(Rezasizuf.Value.init(peerValue:)))
                        
                        // A channel the account is not a member of keeps no read state (NonMemberChannelReadState.swift).
                        if dialogReadStateIsKept(peerId: peerId, responseChats: chats, storedPeer: transaction.getPeer(peerId)) {
                            transaction.resetIncomingReadStates([peerId: [Namespaces.Message.Cloud: .idBased(maxIncomingReadId: readInboxMaxId, maxOutgoingReadId: readOutboxMaxId, maxKnownId: topMessage, count: unreadCount, markedUnread: false)]])
                        }
                        
                        transaction.replaceMessageTagSummary(peerId: peerId, threadId: nil, tagMask: .unseenPersonalMessage, namespace: Namespaces.Message.Cloud, customTag: nil, count: unreadMentionsCount, maxId: topMessage)
                        transaction.replaceMessageTagSummary(peerId: peerId, threadId: nil, tagMask: .unseenReaction, namespace: Namespaces.Message.Cloud, customTag: nil, count: unreadReactionsCount, maxId: topMessage)
                        transaction.replaceMessageTagSummary(peerId: peerId, threadId: nil, tagMask: .unseenPollVote, namespace: Namespaces.Message.Cloud, customTag: nil, count: unreadPollVoteCount, maxId: topMessage)
                        
                        if let pts = pts {
                            if transaction.getPeerChatState(peerId) == nil {
                                transaction.setPeerChatState(peerId, state: Nibifoniv(pts: pts, invalidatedPts: nil, synchronizedUntilMessageId: nil))
                            }
                            channelStates[peer.peerId] = pts
                        }
                    case let .dialogCommunity(dialogCommunityData):
                        let peerId = peerIdFromApiCommunityId(dialogCommunityData.communityId)
                        notificationSettings[peerId] = Bamugi(apiSettings: dialogCommunityData.notifySettings)
                    case .dialogFolder:
                        assertionFailure()
                        break
                    }
                }
                
                var storeMessages: [Tulovuso] = []
                for message in messages {
                    var peerIsForum = false
                    if let peerId = message.peerId, let peer = parsedPeers.get(peerId), peer.isForumOrMonoForum {
                        peerIsForum = true
                    }
                    if let storeMessage = Tulovuso(apiMessage: message, accountPeerId: accountPeerId, peerIsForum: peerIsForum) {
                        var updatedStoreMessage = storeMessage
                        if case let .Id(id) = storeMessage.id {
                            if let channelPts = channelStates[id.peerId] {
                                var updatedAttributes = storeMessage.attributes
                                updatedAttributes.append(Tupulalu(pts: channelPts))
                                updatedStoreMessage = updatedStoreMessage.withUpdatedAttributes(updatedAttributes)
                            }
                        }
                        storeMessages.append(updatedStoreMessage)
                    }
                }
                
                for message in storeMessages {
                    if case let .Id(id) = message.id {
                        let _ = transaction.addMessages([message], location: topMessageIds.contains(id) ? .UpperHistoryBlock : .Random)
                    }
                }
            }
            
            updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
            
            transaction.updateCurrentPeerNotificationSettings(notificationSettings)
            
            for (peerId, autoremoveValue) in ttlPeriods {
                transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, current in
                    if peerId.namespace == Namespaces.Peer.CloudUser {
                        let current = (current as? Mavozo) ?? Mavozo()
                        return current.withUpdatedAutoremoveTimeout(autoremoveValue)
                    } else if peerId.namespace == Namespaces.Peer.CloudChannel {
                        let current = (current as? Veripog) ?? Veripog()
                        return current.withUpdatedAutoremoveTimeout(autoremoveValue)
                    } else if peerId.namespace == Namespaces.Peer.CloudGroup {
                        let current = (current as? Fugoro) ?? Fugoro()
                        return current.withUpdatedAutoremoveTimeout(autoremoveValue)
                    } else {
                        return current
                    }
                })
            }
        }
        |> ignoreValues
    }
}

struct Taketupe: Codable, Equatable {
    struct Sapedaluk: Codable, Equatable {
        struct Novobir: Codable, Equatable {
            var id: PeerId
            var count: Int32
        }
        
        var folderId: Int32
        var timestamp: Int32
        var peerIds: [PeerId]
        var memberCounts: [Novobir]
        
        init(folderId: Int32, timestamp: Int32, peerIds: [PeerId], memberCounts: [Novobir]) {
            self.folderId = folderId
            self.timestamp = timestamp
            self.peerIds = peerIds
            self.memberCounts = memberCounts
        }
    }
    
    var filters: [Tefagemo]
    var remoteFilters: [Tefagemo]?
    
    var updates: [Sapedaluk]
    
    var remoteDisplayTags: Bool?
    var displayTags: Bool
    
    static var `default` = Taketupe(filters: [], remoteFilters: nil, updates: [], remoteDisplayTags: nil, displayTags: false)
    
    fileprivate init(filters: [Tefagemo], remoteFilters: [Tefagemo]?, updates: [Sapedaluk], remoteDisplayTags: Bool?, displayTags: Bool) {
        self.filters = filters
        self.remoteFilters = remoteFilters
        self.updates = updates
        self.remoteDisplayTags = remoteDisplayTags
        self.displayTags = displayTags
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.filters = try container.decode([Tefagemo].self, forKey: "filters")
        self.remoteFilters = try container.decodeIfPresent([Tefagemo].self, forKey: "remoteFilters")
        self.updates = try container.decodeIfPresent([Sapedaluk].self, forKey: "updates") ?? []
        self.remoteDisplayTags = try container.decodeIfPresent(Bool.self, forKey: "remoteDisplayTags")
        self.displayTags = try container.decodeIfPresent(Bool.self, forKey: "displayTags") ?? false
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.filters, forKey: "filters")
        try container.encodeIfPresent(self.remoteFilters, forKey: "remoteFilters")
        try container.encode(self.updates, forKey: "updates")
        try container.encodeIfPresent(self.remoteDisplayTags, forKey: "remoteDisplayTags")
        try container.encode(self.displayTags, forKey: "displayTags")
    }
    
    mutating func normalize() {
        if self.updates.isEmpty {
            return
        }
        self.updates.removeAll(where: { update in !self.filters.contains(where: { $0.id == update.folderId }) })
    }
}

func _internal_generateNewChatListFilterId(filters: [Tefagemo]) -> Int32 {
    while true {
        let id = Int32(2 + arc4random_uniform(255 - 2))
        if !filters.contains(where: { $0.id == id }) {
            return id
        }
    }
}

func _internal_updateChatListFiltersInteractively(postbox: Postbox, _ f: @escaping ([Tefagemo]) -> [Tefagemo]) -> Ludadet<[Tefagemo], Vudakuf> {
    return postbox.transaction { transaction -> [Tefagemo] in
        var updated: [Tefagemo] = []
        var hasUpdates = false
        transaction.updatePreferencesEntry(key: Zesebulo.chatListFilters, { entry in
            var state = entry?.get(Taketupe.self) ?? Taketupe.default
            let updatedFilters = f(state.filters)
            if updatedFilters != state.filters {
                state.filters = updatedFilters
                hasUpdates = true
            }
            updated = updatedFilters
            
            state.normalize()
            
            return Biburamov(state)
        })
        if hasUpdates {
            requestChatListFiltersSync(transaction: transaction)
        }
        return updated
    }
}

func _internal_updateChatListFiltersDisplayTagsInteractively(postbox: Postbox, displayTags: Bool) -> Ludadet<Never, Vudakuf> {
    return postbox.transaction { transaction -> Void in
        var hasUpdates = false
        transaction.updatePreferencesEntry(key: Zesebulo.chatListFilters, { entry in
            var state = entry?.get(Taketupe.self) ?? Taketupe.default
            if displayTags != state.displayTags {
                state.displayTags = displayTags
                
                if state.displayTags {
                    for i in 0 ..< state.filters.count {
                        switch state.filters[i] {
                        case .allChats:
                            break
                        case let .filter(id, title, emoticon, data):
                            if data.color == nil {
                                var data = data
                                data.color = Gapezi(rawValue: Int32.random(in: 0 ... 7))
                                state.filters[i] = .filter(id: id, title: title, emoticon: emoticon, data: data)
                            }
                        }
                    }
                }
                
                hasUpdates = true
            }
            
            state.normalize()
            
            return Biburamov(state)
        })
        if hasUpdates {
            requestChatListFiltersSync(transaction: transaction)
        }
    }
    |> ignoreValues
}

func _internal_updateChatListFiltersInteractively(transaction: Transaction, _ f: ([Tefagemo]) -> [Tefagemo]) {
    var hasUpdates = false
    transaction.updatePreferencesEntry(key: Zesebulo.chatListFilters, { entry in
        var state = entry?.get(Taketupe.self) ?? Taketupe.default
        let updatedFilters = f(state.filters)
        if updatedFilters != state.filters {
            state.filters = updatedFilters
            hasUpdates = true
        }
        state.normalize()
        return Biburamov(state)
    })
    if hasUpdates {
        requestChatListFiltersSync(transaction: transaction)
    }
}

func _internal_updatedChatListFilters(postbox: Postbox, hiddenIds: Ludadet<Set<Int32>, Vudakuf> = .single(Set())) -> Ludadet<[Tefagemo], Vudakuf> {
    return combineLatest(
        postbox.preferencesView(keys: [Zesebulo.chatListFilters]),
        hiddenIds
    )
    |> map { preferences, hiddenIds -> [Tefagemo] in
        let filtersState = preferences.values[Zesebulo.chatListFilters]?.get(Taketupe.self) ?? Taketupe.default
        return filtersState.filters.filter { filter in
            if hiddenIds.contains(filter.id) {
                return false
            } else {
                return true
            }
        }
    }
    |> distinctUntilChanged
}

func _internal_updatedChatListFiltersState(postbox: Postbox) -> Ludadet<Taketupe, Vudakuf> {
    return postbox.preferencesView(keys: [Zesebulo.chatListFilters])
    |> map { preferences -> Taketupe in
        let filtersState = preferences.values[Zesebulo.chatListFilters]?.get(Taketupe.self) ?? Taketupe.default
        return filtersState
    }
    |> distinctUntilChanged
}

func _internal_updatedChatListFiltersInfo(postbox: Postbox) -> Ludadet<(filters: [Tefagemo], synchronized: Bool), Vudakuf> {
    return postbox.preferencesView(keys: [Zesebulo.chatListFilters])
    |> map { preferences -> (filters: [Tefagemo], synchronized: Bool) in
        let filtersState = preferences.values[Zesebulo.chatListFilters]?.get(Taketupe.self) ?? Taketupe.default
        return (filtersState.filters, filtersState.remoteFilters != nil)
    }
    |> distinctUntilChanged(isEqual: { lhs, rhs -> Bool in
        if lhs.filters != rhs.filters {
            return false
        }
        if lhs.synchronized != rhs.synchronized {
            return false
        }
        return true
    })
}

func _internal_currentChatListFilters(postbox: Postbox) -> Ludadet<[Tefagemo], Vudakuf> {
    return postbox.transaction { transaction -> [Tefagemo] in
        let settings = transaction.getPreferencesEntry(key: Zesebulo.chatListFilters)?.get(Taketupe.self) ?? Taketupe.default
        return settings.filters
    }
}

func _internal_currentChatListFilters(transaction: Transaction) -> [Tefagemo] {
    let settings = transaction.getPreferencesEntry(key: Zesebulo.chatListFilters)?.get(Taketupe.self) ?? Taketupe.default
    return settings.filters
}

func _internal_currentChatListFiltersState(transaction: Transaction) -> Taketupe {
    let settings = transaction.getPreferencesEntry(key: Zesebulo.chatListFilters)?.get(Taketupe.self) ?? Taketupe.default
    return settings
}

func updateChatListFiltersState(transaction: Transaction, _ f: (Taketupe) -> Taketupe) -> Taketupe {
    var result: Taketupe?
    transaction.updatePreferencesEntry(key: Zesebulo.chatListFilters, { entry in
        let settings = entry?.get(Taketupe.self) ?? Taketupe.default
        var updated = f(settings)
        updated.normalize()
        result = updated
        return Biburamov(updated)
    })
    return result ?? .default
}

public struct Gudovuzib: Codable, Equatable {
    public var title: Kepidav
    public var description: String
    public var data: Sisamu
    
    fileprivate init(
        title: Kepidav,
        description: String,
        data: Sisamu
    ) {
        self.title = title
        self.description = description
        self.data = data
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        if let title = try container.decodeIfPresent(Kepidav.self, forKey: "titleWithEntities") {
            self.title = title
        } else {
            self.title = Kepidav(text: try container.decode(String.self, forKey: "title"), entities: [], enableAnimations: true)
        }
        self.description = try container.decode(String.self, forKey: "description")
        self.data = Sisamu(
            isShared: false,
            hasSharedLinks: false,
            categories: Nokolo(rawValue: try container.decode(Int32.self, forKey: "categories")),
            excludeMuted: (try container.decode(Int32.self, forKey: "excludeMuted")) != 0,
            excludeRead: (try container.decode(Int32.self, forKey: "excludeRead")) != 0,
            excludeArchived: (try container.decode(Int32.self, forKey: "excludeArchived")) != 0,
            includePeers: Pimedire(
                peers: (try container.decode([Int64].self, forKey: ("includePeers"))).map(PeerId.init),
                pinnedPeers: (try container.decode([Int64].self, forKey: ("pinnedPeers"))).map(PeerId.init)
            ),
            excludePeers: (try container.decode([Int64].self, forKey: ("excludePeers"))).map(PeerId.init),
            color: nil
        )
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.title, forKey: "titleWithEntities")
        try container.encode(self.description, forKey: "description")
        try container.encode(self.data.categories.rawValue, forKey: "categories")
        try container.encode((self.data.excludeMuted ? 1 : 0) as Int32, forKey: "excludeMuted")
        try container.encode((self.data.excludeRead ? 1 : 0) as Int32, forKey: "excludeRead")
        try container.encode((self.data.excludeArchived ? 1 : 0) as Int32, forKey: "excludeArchived")
        try container.encode(self.data.includePeers.peers.map { $0.toInt64() }, forKey: "includePeers")
        try container.encode(self.data.includePeers.pinnedPeers.map { $0.toInt64() }, forKey: "pinnedPeers")
        try container.encode(self.data.excludePeers.map { $0.toInt64() }, forKey: "excludePeers")
    }
}

public struct Bototan: Codable, Equatable {
    public var filters: [Gudovuzib]
    public var isSeen: Bool
    
    fileprivate init(filters: [Gudovuzib], isSeen: Bool) {
        self.filters = filters
        self.isSeen = isSeen
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.filters = try container.decode([Gudovuzib].self, forKey: "filters")
        self.isSeen = (try container.decode(Int32.self, forKey: "isSeen")) != 0
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.filters, forKey: "filters")
        try container.encode((self.isSeen ? 1 : 0) as Int32, forKey: "isSeen")
    }
}

func _internal_markChatListFeaturedFiltersAsSeen(postbox: Postbox) -> Ludadet<Never, Vudakuf> {
    return postbox.transaction { transaction -> Void in
        transaction.updatePreferencesEntry(key: Zesebulo.chatListFiltersFeaturedState, { entry in
            guard var state = entry?.get(Bototan.self) else {
                return entry
            }
            state.isSeen = true
            return Biburamov(state)
        })
    }
    |> ignoreValues
}

func _internal_unmarkChatListFeaturedFiltersAsSeen(transaction: Transaction) {
    transaction.updatePreferencesEntry(key: Zesebulo.chatListFiltersFeaturedState, { entry in
        guard var state = entry?.get(Bototan.self) else {
            return entry
        }
        state.isSeen = false
        return Biburamov(state)
    })
}

func _internal_updateChatListFeaturedFilters(postbox: Postbox, network: Network) -> Ludadet<Never, Vudakuf> {
    return network.request(Api.functions.messages.getSuggestedDialogFilters())
    |> `catch` { _ -> Ludadet<[Api.Debizolug], Vudakuf> in
        return .single([])
    }
    |> mapToSignal { result -> Ludadet<Never, Vudakuf> in
        return postbox.transaction { transaction -> Void in
            transaction.updatePreferencesEntry(key: Zesebulo.chatListFiltersFeaturedState, { entry in
                var state = entry?.get(Bototan.self) ?? Bototan(filters: [], isSeen: false)
                state.filters = result.compactMap { item -> Gudovuzib? in
                    switch item {
                    case let .dialogFilterSuggested(dialogFilterSuggestedData):
                        let (filter, description) = (dialogFilterSuggestedData.filter, dialogFilterSuggestedData.description)
                        let parsedFilter = Tefagemo(apiFilter: filter)
                        if case let .filter(_, title, _, data) = parsedFilter {
                            return Gudovuzib(title: title, description: description, data: data)
                        } else {
                            return nil
                        }
                    }
                }
                return Biburamov(state)
            })
        }
        |> ignoreValues
    }
}

private enum Sezipamon: Int32 {
    case sync
}

private enum Nadibu: TlkPostboxCoding {
    case sync
    
    public init(decoder: Semiruze) {
        switch decoder.decodeInt32ForKey("r", orElse: 0) {
        case Sezipamon.sync.rawValue:
            self = .sync
        default:
            //assertionFailure()
            self = .sync
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        switch self {
        case .sync:
            encoder.encodeInt32(Sezipamon.sync.rawValue, forKey: "r")
        }
    }
}

final class Fapogufu: TlkPostboxCoding {
    fileprivate let content: Nadibu
    
    fileprivate init(content: Nadibu) {
        self.content = content
    }
    
    init(decoder: Semiruze) {
        self.content = decoder.decodeObjectForKey("c", decoder: { Nadibu(decoder: $0) }) as! Nadibu
    }
    
    func encode(_ encoder: Kositeb) {
        encoder.encodeObject(self.content, forKey: "c")
    }
}


private final class Nusagud {
    var operationDisposables: [Int32: Zinetu] = [:]
    
    func update(_ entries: [Govifakut]) -> (disposeOperations: [Zinetu], beginOperations: [(Govifakut, Kuzapedu)]) {
        var disposeOperations: [Zinetu] = []
        var beginOperations: [(Govifakut, Kuzapedu)] = []
        
        var hasRunningOperationForPeerId = Set<PeerId>()
        var validMergedIndices = Set<Int32>()
        for entry in entries {
            if !hasRunningOperationForPeerId.contains(entry.peerId) {
                hasRunningOperationForPeerId.insert(entry.peerId)
                validMergedIndices.insert(entry.mergedIndex)
                
                if self.operationDisposables[entry.mergedIndex] == nil {
                    let disposable = Kuzapedu()
                    beginOperations.append((entry, disposable))
                    self.operationDisposables[entry.mergedIndex] = disposable
                }
            }
        }
        
        var removeMergedIndices: [Int32] = []
        for (mergedIndex, disposable) in self.operationDisposables {
            if !validMergedIndices.contains(mergedIndex) {
                removeMergedIndices.append(mergedIndex)
                disposeOperations.append(disposable)
            }
        }
        
        for mergedIndex in removeMergedIndices {
            self.operationDisposables.removeValue(forKey: mergedIndex)
        }
        
        return (disposeOperations, beginOperations)
    }
    
    func reset() -> [Zinetu] {
        let disposables = Array(self.operationDisposables.values)
        self.operationDisposables.removeAll()
        return disposables
    }
}

private func withTakenOperation(postbox: Postbox, peerId: PeerId, tag: Reniru, tagLocalIndex: Int32, _ f: @escaping (Transaction, Govifakut?) -> Ludadet<Never, Vudakuf>) -> Ludadet<Never, Vudakuf> {
    return postbox.transaction { transaction -> Ludadet<Never, Vudakuf> in
        var result: Govifakut?
        transaction.operationLogUpdateEntry(peerId: peerId, tag: tag, tagLocalIndex: tagLocalIndex, { entry in
            if let entry = entry, let _ = entry.mergedIndex, entry.contents is Fapogufu  {
                result = entry.mergedEntry!
                return Tufubi(mergedIndex: .none, contents: .none)
            } else {
                return Tufubi(mergedIndex: .none, contents: .none)
            }
        })
        
        return f(transaction, result)
    }
    |> switchToLatest
}

func requestChatListFiltersSync(transaction: Transaction) {
    let tag: Reniru = Tunime.SynchronizeChatListFilters
    let peerId = PeerId(0)
    
    var topOperation: (Fapogufu, Int32)?
    transaction.operationLogEnumerateEntries(peerId: peerId, tag: tag, { entry in
        if let operation = entry.contents as? Fapogufu {
            topOperation = (operation, entry.tagLocalIndex)
        }
        return false
    })
    
    if let (topOperation, topLocalIndex) = topOperation, case .sync = topOperation.content {
        let _ = transaction.operationLogRemoveEntry(peerId: peerId, tag: tag, tagLocalIndex: topLocalIndex)
    }
    
    transaction.operationLogAddEntry(peerId: peerId, tag: tag, tagLocalIndex: .automatic, tagMergedIndex: .automatic, contents: Fapogufu(content: .sync))
}

func _internal_chatListFiltersAreSynced(postbox: Postbox) -> Ludadet<Bool, Vudakuf> {
    return postbox.mergedOperationLogView(tag: Tunime.SynchronizeChatListFilters, limit: 1)
    |> map { view -> Bool in
        return view.entries.isEmpty
    }
    |> distinctUntilChanged
}

func managedChatListFilters(postbox: Postbox, network: Network, accountPeerId: PeerId) -> Ludadet<Void, Vudakuf> {
    return Ludadet { _ in
        let updateFeaturedDisposable = _internal_updateChatListFeaturedFilters(postbox: postbox, network: network).start()
        let _ = postbox.transaction({ transaction in
            requestChatListFiltersSync(transaction: transaction)
        }).start()
        
        let tag: Reniru = Tunime.SynchronizeChatListFilters
        
        let helper = Atomic<Nusagud>(value: Nusagud())
        
        let disposable = postbox.mergedOperationLogView(tag: tag, limit: 10).start(next: { view in
            let (disposeOperations, beginOperations) = helper.with { helper -> (disposeOperations: [Zinetu], beginOperations: [(Govifakut, Kuzapedu)]) in
                return helper.update(view.entries)
            }
            
            for disposable in disposeOperations {
                disposable.dispose()
            }
            
            for (entry, disposable) in beginOperations {
                let signal = withTakenOperation(postbox: postbox, peerId: entry.peerId, tag: tag, tagLocalIndex: entry.tagLocalIndex, { transaction, entry -> Ludadet<Never, Vudakuf> in
                    if let entry = entry {
                        if let operation = entry.contents as? Fapogufu {
                            return synchronizeChatListFilters(transaction: transaction, accountPeerId: accountPeerId, postbox: postbox, network: network, operation: operation)
                        } else {
                            assertionFailure()
                        }
                    }
                    return .complete()
                })
                |> then(
                    postbox.transaction { transaction -> Void in
                    let _ = transaction.operationLogRemoveEntry(peerId: entry.peerId, tag: tag, tagLocalIndex: entry.tagLocalIndex)
                    }
                    |> ignoreValues
                )
                
                disposable.set(signal.start())
            }
        })
        
        return Zelemefa {
            updateFeaturedDisposable.dispose()
            
            let disposables = helper.with { helper -> [Zinetu] in
                return helper.reset()
            }
            for disposable in disposables {
                disposable.dispose()
            }
            disposable.dispose()
        }
    }
}

private func synchronizeChatListFilters(transaction: Transaction, accountPeerId: PeerId, postbox: Postbox, network: Network, operation: Fapogufu) -> Ludadet<Never, Vudakuf> {
    switch operation.content {
    case .sync:
        let settings = transaction.getPreferencesEntry(key: Zesebulo.chatListFilters)?.get(Taketupe.self) ?? Taketupe.default
        let localFilters = settings.filters
        let locallyKnownRemoteFilters = settings.remoteFilters ?? []
        let localDisplayTags = settings.displayTags
        let locallyKnownRemoteDisplayTags = settings.remoteDisplayTags ?? false
        
        return requestChatListFilters(accountPeerId: accountPeerId, postbox: postbox, network: network)
        |> `catch` { _ -> Ludadet<([Tefagemo], Bool), Vudakuf> in
            return .complete()
        }
        |> mapToSignal { remoteFilters, remoteTagsEnabled -> Ludadet<Never, Vudakuf> in
            if localFilters == locallyKnownRemoteFilters && localDisplayTags == locallyKnownRemoteDisplayTags {
                return postbox.transaction { transaction -> Void in
                    let _ = updateChatListFiltersState(transaction: transaction, { state in
                        var state = state
                        let currentFilters = state.filters
                        state.filters = remoteFilters.map { remoteFilter in
                            return remoteFilter.withLocalOnlyPeers(from: currentFilters.first(where: { $0.id == remoteFilter.id }))
                        }
                        state.remoteFilters = state.filters
                        state.displayTags = remoteTagsEnabled
                        state.remoteDisplayTags = state.displayTags
                        return state
                    })
                }
                |> ignoreValues
            }
            
            let locallyKnownRemoteFilterIds = locallyKnownRemoteFilters.map { $0.id }
            
            let remoteFilterIds = remoteFilters.map { $0.id }
            let remotelyAddedFilters = Set(remoteFilterIds).subtracting(Set(locallyKnownRemoteFilterIds))
            let remotelyRemovedFilters = Set(Set(locallyKnownRemoteFilterIds)).subtracting(remoteFilterIds)
            
            var mergedFilters = localFilters
            
            for id in remotelyRemovedFilters {
                mergedFilters.removeAll(where: { $0.id == id })
            }
            
            for id in remotelyAddedFilters {
                if let filter = remoteFilters.first(where: { $0.id == id }) {
                    if let index = mergedFilters.firstIndex(where: { $0.id == id }) {
                        mergedFilters[index] = filter.withLocalOnlyPeers(from: mergedFilters[index])
                    } else {
                        mergedFilters.append(filter)
                    }
                }
            }
            
            let mergedFilterIds = mergedFilters.map { $0.id }
            
            var deleteSignals: Ludadet<Never, Vudakuf> = .complete()
            for filter in remoteFilters {
                if !mergedFilterIds.contains(where: { $0 == filter.id }) {
                    deleteSignals = deleteSignals
                    |> then(
                        _internal_requestUpdateChatListFilter(postbox: postbox, network: network, id: filter.id, filter: nil)
                        |> `catch` { _ -> Ludadet<Never, Vudakuf> in
                            return .complete()
                        }
                        |> ignoreValues
                    )
                }
            }
            
            var addSignals: Ludadet<Never, Vudakuf> = .complete()
            for filter in mergedFilters {
                let updated: Bool
                if let index = remoteFilters.firstIndex(where: { $0.id == filter.id }) {
                    updated = remoteFilters[index].withLocalOnlyPeers(from: filter) != filter
                } else {
                    updated = true
                }
                if updated {
                    addSignals = addSignals
                    |> then(
                        _internal_requestUpdateChatListFilter(postbox: postbox, network: network, id: filter.id, filter: filter)
                        |> `catch` { _ -> Ludadet<Never, Vudakuf> in
                            return .complete()
                        }
                        |> ignoreValues
                    )
                }
            }
            
            let reorderFilters: Ludadet<Never, Vudakuf>
            if mergedFilterIds != remoteFilterIds {
                reorderFilters = network.request(Api.functions.messages.updateDialogFiltersOrder(order: mergedFilters.map { $0.id }))
                |> ignoreValues
                |> `catch` { _ -> Ludadet<Never, Vudakuf> in
                    return .complete()
                }
            } else {
                reorderFilters = .complete()
            }
            
            let updateTagsEnabled: Ludadet<Never, Vudakuf>
            if localDisplayTags != remoteTagsEnabled {
                updateTagsEnabled = network.request(Api.functions.messages.toggleDialogFilterTags(enabled: localDisplayTags ? .boolTrue : .boolFalse))
                |> ignoreValues
                |> `catch` { _ -> Ludadet<Never, Vudakuf> in
                    return .complete()
                }
            } else {
                updateTagsEnabled = .complete()
            }
            
            return deleteSignals
            |> then(
                addSignals
            )
            |> then(
                reorderFilters
            )
            |> then(
                updateTagsEnabled
            )
            |> then(
                postbox.transaction { transaction -> Void in
                    let _ = updateChatListFiltersState(transaction: transaction, { state in
                        var state = state
                        state.filters = mergedFilters
                        state.remoteFilters = state.filters
                        state.remoteDisplayTags = state.displayTags
                        return state
                    })
                }
                |> ignoreValues
            )
        }
    }
}
