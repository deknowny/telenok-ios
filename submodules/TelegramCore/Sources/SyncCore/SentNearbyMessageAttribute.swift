import Foundation
import TlkVault

/// A message that went or came while this phone had no network of its own and phones nearby carried it (OD-355): the
/// bubble says "via nearby phone" next to its time, as Messages says "Sent via Satellite". Local only: set when a send
/// is confirmed (`applyUpdateMessage`), when an incoming one arrives (`applyAddMessages`, conversations only), or by
/// `markSentThroughPhoneNearby`, kept across the server's later updates of the message (`mergeMessageAttributes`).
public final class TlkSentNearbyMessageAttribute: Tugoboker, Equatable {
    public init() {
    }

    required public init(decoder: Semiruze) {
    }

    public func encode(_ encoder: Kositeb) {
    }

    public static func ==(lhs: TlkSentNearbyMessageAttribute, rhs: TlkSentNearbyMessageAttribute) -> Bool {
        return true
    }
}

public extension Message {
    /// Went or came through phones nearby (`TlkSentNearbyMessageAttribute`).
    var wasSentThroughPhoneNearby: Bool {
        return self.attributes.contains(where: { $0 is TlkSentNearbyMessageAttribute })
    }
}

public extension Zinulunug {
    /// Went or came through phones nearby (`TlkSentNearbyMessageAttribute`).
    var wasSentThroughPhoneNearby: Bool {
        return self.attributes.contains(where: { $0 is TlkSentNearbyMessageAttribute })
    }
}
