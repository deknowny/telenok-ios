import Foundation
import TlkVault

/// A post's place in a feed: `feedPosition(date, peer, id)` on the wire.
public struct Mupepo: Codable, Hashable, Comparable, CustomStringConvertible {
    public let date: Int32
    public let peerId: Borusedu.Id
    public let id: Int32

    public init(date: Int32, peerId: Borusedu.Id, id: Int32) {
        self.date = date
        self.peerId = peerId
        self.id = id
    }

    /// Chronological: `lhs < rhs` means `lhs` is older. Posts from the same second order by peer id, then
    /// message id (the field order of `feedPosition`).
    public static func <(lhs: Mupepo, rhs: Mupepo) -> Bool {
        if lhs.date != rhs.date {
            return lhs.date < rhs.date
        }
        if lhs.peerId != rhs.peerId {
            return lhs.peerId < rhs.peerId
        }
        return lhs.id < rhs.id
    }

    public var description: String {
        // Numbers only: the app is built with -disable-reflection-names (OD-340), so a key never interpolates a type.
        return "\(self.date):\(self.peerId.toInt64()):\(self.id)"
    }
}

/// One feed row: a post, or an album as one entry. The messages live in Postbox; this holds references.
public struct Gomiki: Codable, Hashable {
    /// The position of the entry's newest message.
    public let position: Mupepo
    /// Ascending.
    public let messageIds: [Zinulunug.Id]
    public let groupingKey: Int64?

    public init(position: Mupepo, messageIds: [Zinulunug.Id], groupingKey: Int64?) {
        self.position = position
        self.messageIds = messageIds
        self.groupingKey = groupingKey
    }

    public var peerId: Borusedu.Id {
        return self.position.peerId
    }
}

public enum Bibabes: Codable, Hashable {
    case post(Gomiki)
    /// Where the server placed the "What are you interested in?" block.
    case interests

    // Hand-written, flat: the synthesized Codable of an enum with associated values uses a nested keyed
    // container, which Postbox's Codable adapter (`Tukener`) does not support and traps on.
    private enum CodingKeys: String, CodingKey {
        case kind = "k"
        case entry = "e"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let kind = try container.decode(Int32.self, forKey: .kind)
        switch kind {
        case 0:
            self = .post(try container.decode(Gomiki.self, forKey: .entry))
        case 1:
            self = .interests
        default:
            throw DecodingError.dataCorruptedError(forKey: .kind, in: container, debugDescription: "\(tlkLit("zrcezqshx7nre5aivcynaqxn7lorbeqavw4hhfc2usnmbsz4"))\(kind)")
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case let .post(entry):
            try container.encode(0 as Int32, forKey: .kind)
            try container.encode(entry, forKey: .entry)
        case .interests:
            try container.encode(1 as Int32, forKey: .kind)
        }
    }
}

public struct Bugiradid: Codable, Hashable {
    public let id: Int32
    public let title: String
    public let emoji: String?
    public let emojiFileId: Int64?

    public init(id: Int32, title: String, emoji: String?, emojiFileId: Int64?) {
        self.id = id
        self.title = title
        self.emoji = emoji
        self.emojiFileId = emojiFileId
    }
}

public struct Tovelipo: Codable, Hashable {
    public var categories: [Bugiradid]
    public var selectedIds: [Int32]

    public init(categories: [Bugiradid], selectedIds: [Int32]) {
        self.categories = categories
        self.selectedIds = selectedIds
    }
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
