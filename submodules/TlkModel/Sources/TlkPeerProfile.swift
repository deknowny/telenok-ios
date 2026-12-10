import Foundation

/// What a profile screen shows about a peer besides its name and photo (S3): the phone number, the public
/// usernames, the about text and the warning marks. Values come as the network gives them; formatting (the phone
/// number's grouping, the link text) is the screen's.
public struct TlkPeerProfile: Hashable, Sendable, Codable {
    public let peer: TlkPeer
    /// Digits as stored, without "+" or grouping; nil when the number is hidden or there is none.
    public let phone: String?
    /// The active public usernames in the peer's order; the first is the main one (`peer.username`).
    public let usernames: [String]
    /// The user's bio, a bot's description, a group's or channel's description; nil or empty when there is none.
    public let about: String?
    /// The peer is marked as impersonating someone.
    public let isFake: Bool
    /// The peer is marked as a scam.
    public let isScam: Bool

    public init(
        peer: TlkPeer,
        phone: String? = nil,
        usernames: [String] = [],
        about: String? = nil,
        isFake: Bool = false,
        isScam: Bool = false
    ) {
        self.peer = peer
        self.phone = phone
        self.usernames = usernames
        self.about = about
        self.isFake = isFake
        self.isScam = isScam
    }

    /// The main public username: the peer's own, else the first active one.
    public var mainUsername: String? {
        if let username = self.peer.username, !username.isEmpty {
            return username
        }
        return self.usernames.first
    }

    /// The active usernames other than the main one, in order.
    public var additionalUsernames: [String] {
        let main = self.mainUsername
        return self.usernames.filter { $0 != main }
    }

    /// The about text when there is one to show.
    public var visibleAbout: String? {
        guard let about = self.about, !about.isEmpty else {
            return nil
        }
        return about
    }
}
