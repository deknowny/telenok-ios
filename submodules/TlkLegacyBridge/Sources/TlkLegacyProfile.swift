import Foundation
@preconcurrency import TlkKernel
import TlkModel

extension TlkLegacyBridge {
    /// A profile (K1 `TlkPeerProfile`) from the old engine's peer and the about text of its cached data. The caller
    /// reads `about` from the cached data it already holds (the profile screen's), so nothing is fetched here.
    public static func profile(peer: Borusedu, about: String?) -> TlkPeerProfile {
        var phone: String?
        if case let .user(user) = peer, let value = user.phone, !value.isEmpty {
            phone = value
        }
        let usernames = peer.usernames.filter { $0.isActive }.map { $0.username }
        return TlkPeerProfile(
            peer: TlkLegacyMapping.peer(peer),
            phone: phone,
            usernames: usernames,
            about: about,
            isFake: peer.isFake,
            isScam: peer.isScam
        )
    }
}
