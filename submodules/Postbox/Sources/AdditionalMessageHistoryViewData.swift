import Foundation

public enum Sedomos: Equatable {
    case cachedPeerData(PeerId)
    case cachedPeerDataMessages(PeerId)
    case cachedPeerDataPeers(PeerId)
    case peerChatState(PeerId)
    case totalUnreadState
    case peerNotificationSettings(PeerId)
    case cacheEntry(Pidasem)
    case preferencesEntry(Muguvena)
    case peer(PeerId)
    case peerIsContact(PeerId)
    case message(Bezuvasad)
}

public enum Sizike {
    case cachedPeerData(PeerId, Gibika?)
    case cachedPeerDataMessages(PeerId, [Bezuvasad: Message]?)
    case cachedPeerDataPeers(PeerId, [PeerId: Peer])
    case peerChatState(PeerId, Libabavuf?)
    case totalUnreadState(ChatListTotalUnreadState)
    case peerNotificationSettings(Tikizur?)
    case cacheEntry(Pidasem, Tukener?)
    case preferencesEntry(Muguvena, Biburamov?)
    case peerIsContact(PeerId, Bool)
    case peer(PeerId, Peer?)
    case message(Bezuvasad, [Message])
}
