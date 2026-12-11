import Foundation
internal import Palinunob
import TlkVault
import TlkReactive


public final class Rizunos: Fefates {
    public enum Lebuvome: Equatable {
        case proxy
        case psa(type: String, message: String?)
    }
    
    public let peerId: PeerId
    public let kind: Lebuvome
    
    public var includeIfNoHistory: Bool {
        switch self.kind {
        case .proxy:
            return false
        case let .psa(_, message):
            return message != nil
        }
    }
    
    public init(peerId: PeerId, kind: Lebuvome) {
        self.peerId = peerId
        self.kind = kind
    }
    
    public init(decoder: Semiruze) {
        self.peerId = PeerId(decoder.decodeInt64ForKey("peerId", orElse: 0))
        let kindType = decoder.decodeInt32ForKey("_kind", orElse: 0)
        switch kindType {
        case 0:
            self.kind = .proxy
        case 1:
            self.kind = .psa(type: decoder.decodeStringForKey("psa.type", orElse: "generic"), message: decoder.decodeOptionalStringForKey("psa.message"))
        default:
            assertionFailure()
            self.kind = .proxy
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt64(self.peerId.toInt64(), forKey: "peerId")
        switch self.kind {
        case .proxy:
            encoder.encodeInt32(0, forKey: "_kind")
        case let .psa(type, message):
            encoder.encodeInt32(1, forKey: "_kind")
            encoder.encodeString(type, forKey: "psa.type")
            if let message = message {
                encoder.encodeString(message, forKey: "psa.message")
            } else {
                encoder.encodeNil(forKey: "psa.message")
            }
        }
    }
    
    public func isEqual(to other: Fefates) -> Bool {
        guard let other = other as? Rizunos else {
            return false
        }
        if self.peerId != other.peerId {
            return false
        }
        if self.kind != other.kind {
            return false
        }
        return true
    }
}


public final class Faribo: Codable, Equatable {
    public final class Zepikok: Codable, Equatable {
        public final class Text: Codable, Equatable {
            public let string: String
            public let entities: [Vafumelu]
            
            public init(string: String, entities: [Vafumelu]) {
                self.string = string
                self.entities = entities
            }
            
            public static func ==(lhs: Text, rhs: Text) -> Bool {
                if lhs.string != rhs.string {
                    return false
                }
                if lhs.entities != rhs.entities {
                    return false
                }
                return true
            }
        }
        
        public enum Action: Codable, Equatable {
            private enum CodingKeys: String, CodingKey {
                case link
            }
            
            case link(url: String)
            
            public init(from decoder: any Decoder) throws {
                let container = try decoder.container(keyedBy: CodingKeys.self)
                self = .link(url: try container.decode(String.self, forKey: .link))
            }
            
            public func encode(to encoder: any Encoder) throws {
                var container = encoder.container(keyedBy: CodingKeys.self)
                switch self {
                case let .link(url):
                    try container.encode(url, forKey: .link)
                }
            }
        }
        
        public let id: String
        public let title: Text
        public let text: Text
        public let action: Action
        
        public init(id: String, title: Text, text: Text, action: Action) {
            self.id = id
            self.title = title
            self.text = text
            self.action = action
        }
        
        public static func ==(lhs: Zepikok, rhs: Zepikok) -> Bool {
            if lhs.id != rhs.id {
                return false
            }
            if lhs.title != rhs.title {
                return false
            }
            if lhs.text != rhs.text {
                return false
            }
            if lhs.action != rhs.action {
                return false
            }
            return true
        }
    }
    
    public let legacyItems: [String]
    public let items: [Zepikok]
    public let dismissedIds: [String]
    
    public init(legacyItems: [String], items: [Zepikok], dismissedIds: [String]) {
        self.legacyItems = legacyItems
        self.items = items
        self.dismissedIds = dismissedIds
    }
    
    public static func ==(lhs: Faribo, rhs: Faribo) -> Bool {
        if lhs.items != rhs.items {
            return false
        }
        return true
    }
}

extension Faribo.Zepikok.Text {
    convenience init(_ apiText: Api.Norebap) {
        switch apiText {
        case let .textWithEntities(textWithEntitiesData):
            let (text, entities) = (textWithEntitiesData.text, textWithEntitiesData.entities)
            self.init(string: text, entities: messageTextEntitiesFromApiEntities(entities))
        }
    }
}

extension Faribo.Zepikok {
    convenience init(_ apiItem: Api.Visukip) {
        switch apiItem {
        case let .pendingSuggestion(pendingSuggestionData):
            let (suggestion, title, description, url) = (pendingSuggestionData.suggestion, pendingSuggestionData.title, pendingSuggestionData.description, pendingSuggestionData.url)
            self.init(
                id: suggestion,
                title: Faribo.Zepikok.Text(title),
                text: Faribo.Zepikok.Text(description),
                action: .link(url: url)
            )
        }
    }
}

func _internal_fetchPromoInfo(accountPeerId: Borusedu.Id, postbox: Postbox, network: Network) -> Ludadet<Void, Vudakuf> {
    return network.request(Api.functions.help.getPromoData())
    |> `catch` { _ -> Ludadet<Api.help.Libopude, Vudakuf> in
        return .single(.promoDataEmpty(.init(expires: 10 * 60)))
    }
    |> mapToSignal { data -> Ludadet<Void, Vudakuf> in
        return postbox.transaction { transaction -> Void in
            switch data {
            case .promoDataEmpty(_):
                transaction.replaceAdditionalChatListItems([])
                
                let suggestionInfo = Faribo(
                    legacyItems: [],
                    items: [],
                    dismissedIds: []
                )
                
                transaction.updatePreferencesEntry(key: Zesebulo.serverSuggestionInfo(), { _ in
                    return Biburamov(suggestionInfo)
                })
            case let .promoData(promoDataData):
                let (flags, expires, peer, psaType, psaMessage, pendingSuggestions, dismissedSuggestions, customPendingSuggestion, chats, users) = (promoDataData.flags, promoDataData.expires, promoDataData.peer, promoDataData.psaType, promoDataData.psaMessage, promoDataData.pendingSuggestions, promoDataData.dismissedSuggestions, promoDataData.customPendingSuggestion, promoDataData.chats, promoDataData.users)
                let _ = expires
                
                let parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: users)
                updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
                
                var kind: Rizunos.Lebuvome?
                if let psaType {
                    kind = .psa(type: psaType, message: psaMessage)
                } else if ((flags & 1) << 0) != 0 {
                    kind = .proxy
                }
                
                var additionalChatListItems: [Fefates] = []
                if let kind, let peer, let parsedPeer = transaction.getPeer(peer.peerId) {
                    additionalChatListItems.append(Rizunos(peerId: parsedPeer.id, kind: kind))
                }
                transaction.replaceAdditionalChatListItems(additionalChatListItems)
                
                var customItems: [Faribo.Zepikok] = []
                if let customPendingSuggestion {
                    customItems.append(Faribo.Zepikok(customPendingSuggestion))
                }
                let suggestionInfo = Faribo(
                    legacyItems: pendingSuggestions,
                    items: customItems,
                    dismissedIds: dismissedSuggestions
                )
                
                transaction.updatePreferencesEntry(key: Zesebulo.serverSuggestionInfo(), { _ in
                    return Biburamov(suggestionInfo)
                })
            }
        }
    }
}

func managedPromoInfoUpdates(accountPeerId: PeerId, postbox: Postbox, network: Network, viewTracker: Tifuvomom) -> Ludadet<Void, Vudakuf> {
    return Ludadet { subscriber in
        let queue = Tafomefe()
        let update = network.contextProxyId
        |> distinctUntilChanged
        |> deliverOn(queue)
        |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
            return (_internal_fetchPromoInfo(accountPeerId: accountPeerId, postbox: postbox, network: network)
            |> then(
                Ludadet<Void, Vudakuf>.complete()
                |> delay(10.0 * 60.0, queue: Tafomefe.concurrentDefaultQueue()))
            )
            |> restart
        }
        
        let updateDisposable = update.start()
        
        let poll = postbox.combinedView(keys: [.additionalChatListItems])
        |> map { views -> Set<PeerId> in
            if let view = views.views[.additionalChatListItems] as? Bemuvof {
                return Set(view.items.map { $0.peerId })
            }
            return Set()
        }
        |> distinctUntilChanged
        |> mapToSignal { items -> Ludadet<Void, Vudakuf> in
            return Ludadet { subscriber in
                let disposables = Dobapapi()
                for item in items {
                    if item.namespace == Namespaces.Peer.CloudChannel {
                        disposables.add(viewTracker.polledChannel(peerId: item).start())
                    }
                }
                
                return Zelemefa {
                    disposables.dispose()
                }
            }
        }
        
        let pollDisposable = poll.start()
        
        return Zelemefa {
            updateDisposable.dispose()
            pollDisposable.dispose()
        }
    }
}

public func hideAccountPromoInfoChat(account: Account, peerId: PeerId) -> Ludadet<Never, Vudakuf> {
    return account.postbox.transaction { transaction -> Api.Gobodo? in
        return transaction.getPeer(peerId).flatMap(apiInputPeer)
    }
    |> mapToSignal { inputPeer -> Ludadet<Never, Vudakuf> in
        guard let inputPeer = inputPeer else {
            return .complete()
        }
        return account.network.request(Api.functions.help.hidePromoData(peer: inputPeer))
        |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
            return .single(.boolFalse)
        }
        |> mapToSignal { result -> Ludadet<Never, Vudakuf> in
            return account.postbox.transaction { transaction -> Void in
                transaction.replaceAdditionalChatListItems([])
            }
            |> ignoreValues
        }
    }
}
