import Foundation
import TlkKernel
import TlkPrefs

/// The chat side list: the parent chat list (Saved Messages sub-chats, a channel's direct messages, a bot's threads)
/// slid in over a chat from the sidebar button. With it off, those chats keep `ChatSideTopicsPanel`.
public let chatSideListKillswitchKey = tlkLit("xvyiq3jkkzmrfdjyzvm56j6k5kwspaxeoeuypymhi3hyryjka2zmzrr3t4lq")

public func chatSideListEnabled(legacyOverride: Bool, killswitchPresent: Bool) -> Bool {
    return !legacyOverride && !killswitchPresent
}

public extension AccountContext {
    var usesChatSideList: Bool {
        return chatSideListEnabled(
            legacyOverride: self.sharedContext.immediateExperimentalUISettings.chatSideListLegacy,
            killswitchPresent: self.getAppConfigValue(chatSideListKillswitchKey) != nil
        )
    }
}

public enum Pusiri: Equatable {
    case savedMessages(peerId: Borusedu.Id)
    case monoforum(peerId: Borusedu.Id)
    case botThreads(peerId: Borusedu.Id)
    /// A forum in the sidebar display mode (`forum_sidebar`).
    case forum(peerId: Borusedu.Id)

    /// The peer whose threads the list shows: the chat's own peer in every kind.
    public var parentPeerId: Borusedu.Id {
        switch self {
        case let .savedMessages(peerId), let .monoforum(peerId), let .botThreads(peerId), let .forum(peerId):
            return peerId
        }
    }

    public var listLocation: Gekapim {
        switch self {
        case let .savedMessages(peerId), let .monoforum(peerId):
            return .savedMessagesChats(peerId: peerId)
        case let .botThreads(peerId), let .forum(peerId):
            return .forum(peerId: peerId)
        }
    }

    /// Bots' threads and forums: a New Topic button at the bottom of the list (a forum's only for who can create topics).
    public var showsNewTopicButton: Bool {
        switch self {
        case .botThreads, .forum:
            return true
        case .savedMessages, .monoforum:
            return false
        }
    }
}

/// Which side list a chat with `peerId` gets, or nil for none. A forum gets one only in the sidebar display mode
/// (`isSidebarForum`); one with tabs keeps its strip and one opened as its topic list keeps that screen.
public func chatSideListKind(
    peerId: Borusedu.Id,
    accountPeerId: Borusedu.Id,
    isForum: Bool,
    isSidebarForum: Bool,
    isMonoforum: Bool,
    isAdminMonoforum: Bool,
    isSidebarBot: Bool,
    enabled: Bool
) -> Pusiri? {
    if !enabled {
        return nil
    }
    if isForum {
        return isSidebarForum ? .forum(peerId: peerId) : nil
    }
    if peerId == accountPeerId {
        return .savedMessages(peerId: peerId)
    } else if isMonoforum {
        return isAdminMonoforum ? .monoforum(peerId: peerId) : nil
    } else if isSidebarBot {
        return .botThreads(peerId: peerId)
    } else {
        return nil
    }
}

/// What tapping a row (or a search result) in the side list does.
public enum Vikevo: Equatable {
    /// Switch the open chat to `threadId` in place (nil: the parent's own chat), optionally at a message.
    case switchThread(Int64?, messageId: Zinulunug.Id?)
    /// The row of the chat already open: just close the list.
    case closeOnly
    /// Not one of the parent's threads (a search hit elsewhere): let the list open it as usual.
    case passThrough
}

public func chatSideListSelection(kind: Pusiri, currentThreadId: Int64?, selectedPeerId: Borusedu.Id, selectedThreadId: Int64?, messageId: Zinulunug.Id?) -> Vikevo {
    if selectedPeerId != kind.parentPeerId {
        return .passThrough
    }
    if selectedThreadId == currentThreadId && messageId == nil {
        return .closeOnly
    }
    return .switchThread(selectedThreadId, messageId: messageId)
}

/// The parent and thread a tap in a chat list resolves to. A Saved Messages or direct-messages list (and its search)
/// shows the parent's threads as peers, so a peer without a thread is the parent's thread with that peer's id; a row of
/// the parent itself is its own thread (Saved Messages' "My Notes"), a search hit for it is the parent's chat.
public func chatSideListResolvedSelection(location: Gekapim, peerId: Borusedu.Id, threadId: Int64?, isListRow: Bool) -> (peerId: Borusedu.Id, threadId: Int64?) {
    if case let .savedMessagesChats(parentPeerId) = location, threadId == nil, isListRow || peerId != parentPeerId {
        return (parentPeerId, peerId.toInt64())
    }
    return (peerId, threadId)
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
