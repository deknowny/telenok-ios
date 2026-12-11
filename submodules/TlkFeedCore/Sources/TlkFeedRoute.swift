import Foundation
import TlkModel

/// Which drawer of the chat feed a message goes to (S2a, step 1). The feed decides on the data contract's snapshot
/// (K1, `TlkMessage`); the screen adds what the contract does not carry (the chat's kind, the theme, reactions,
/// whether the bytes are on the device) before it hands a message to a new drawer. Anything not listed here keeps the
/// chat's own bubble in the same feed.
public enum TlkFeedCell: Hashable, Sendable {
    /// Text only: no drawer of its own; the chat's own bubble.
    case text
    /// One photo without a caption.
    case photo(TlkMediaItem)
    /// The chat's own bubble.
    case legacy
}

public enum TlkFeedRoute {
    /// The drawer for a message on its own (an album's messages are `.legacy` here: albums stay on the chat's own
    /// bubble in step 1).
    public static func cell(for message: TlkMessage) -> TlkFeedCell {
        if message.albumKey != nil {
            return .legacy
        }
        if message.media.isEmpty {
            return message.text.isEmpty ? .legacy : .text
        }
        if message.media.count != 1 || !message.text.isEmpty || message.replyTo != nil {
            return .legacy
        }
        let item = message.media[0]
        guard item.kind == .photo, let size = item.pixelSize, size.width > 0, size.height > 0 else {
            return .legacy
        }
        return .photo(item)
    }
}
