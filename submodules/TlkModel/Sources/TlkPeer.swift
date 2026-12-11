import Foundation

/// What a peer is.
public enum TlkPeerKind: String, Hashable, Sendable, Codable, CaseIterable {
    case user
    case bot
    case group
    case channel
    case secretChat
    case other
}

/// A peer as screens show it: the name, the public username, the marks and the avatar.
public struct TlkPeer: Hashable, Sendable, Codable, Identifiable {
    public let id: TlkPeerID
    public let kind: TlkPeerKind
    public let title: String
    public let username: String?
    public let isVerified: Bool
    public let isPremium: Bool
    public let isDeleted: Bool
    public let avatar: TlkImageRef?

    public init(
        id: TlkPeerID,
        kind: TlkPeerKind,
        title: String,
        username: String? = nil,
        isVerified: Bool = false,
        isPremium: Bool = false,
        isDeleted: Bool = false,
        avatar: TlkImageRef? = nil
    ) {
        self.id = id
        self.kind = kind
        self.title = title
        self.username = username
        self.isVerified = isVerified
        self.isPremium = isPremium
        self.isDeleted = isDeleted
        self.avatar = avatar
    }

    /// One or two letters for a placeholder avatar: the first letters of the first two words of the title.
    public var initials: String {
        let words = self.title.split(whereSeparator: { $0.isWhitespace })
        var letters = ""
        for word in words.prefix(2) {
            if let first = word.first {
                letters.append(first)
            }
        }
        return letters.uppercased()
    }
}

/// The signed-in account: its own peer id and, once loaded, its profile.
public struct TlkAccount: Hashable, Sendable, Codable, Identifiable {
    public let id: TlkPeerID
    public let profile: TlkPeer?

    public init(id: TlkPeerID, profile: TlkPeer?) {
        self.id = id
        self.profile = profile
    }
}
