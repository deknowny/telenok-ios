import Foundation

/// The account's push secret: 256 random bytes the app registers with `account.registerDevice` (`secret`, token
/// types 1 and 9). Its id is the low 64 bits of SHA-1, the first 8 bytes of every encrypted payload.
public struct TlkPushKey: Hashable, Sendable, Codable {
    public let secret: Data

    public init?(secret: Data) {
        guard secret.count == 256 else {
            return nil
        }
        self.secret = secret
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let secret = try container.decode(Data.self, forKey: .secret)
        guard secret.count == 256 else {
            throw DecodingError.dataCorruptedError(forKey: .secret, in: container, debugDescription: "a push key is 256 bytes")
        }
        self.secret = secret
    }

    public static func generate() -> TlkPushKey {
        return TlkPushKey(secret: TlkRandom.bytes(256))!
    }

    public var id: Data {
        return TlkPrimitives.sha1(self.secret).suffix(8)
    }
}

/// The encrypted `p` field of a push: key id (8) | msg_key (16) | AES-256-IGE of
/// (length: Int32 LE | JSON | padding), keys derived as MTProto 2.0 does with x = 8 (server to client).
public enum TlkPushCipher {
    static let x = 8

    /// The payload bytes from the notification's user info (`p`, base64url).
    public static func payload(userInfo: [AnyHashable: Any]) -> Data? {
        guard let text = userInfo["p"] as? String else {
            return nil
        }
        return TlkBase64URL.decode(text)
    }

    public static func keyID(of payload: Data) -> Data? {
        guard payload.count >= 8 else {
            return nil
        }
        return Data(payload.prefix(8))
    }

    /// The JSON inside, or nil if the key is another one, the bytes are cut, or msg_key does not match.
    public static func open(_ payload: Data, with key: TlkPushKey) -> Data? {
        let bytes = Data(payload)
        guard bytes.count >= 8 + 16 + 16, (bytes.count - 24) % 16 == 0, bytes.prefix(8) == key.id else {
            return nil
        }
        let msgKey = bytes.subdata(in: 8 ..< 24)
        let (aesKey, aesIV) = TlkPushCipher.keys(secret: key.secret, msgKey: msgKey)
        guard let plain = TlkIGE.decrypt(bytes.subdata(in: 24 ..< bytes.count), key: aesKey, iv: aesIV), plain.count > 4 else {
            return nil
        }
        let large = TlkPrimitives.sha256(key.secret.subdata(in: (88 + x) ..< (88 + x + 32)) + plain)
        guard large.subdata(in: 8 ..< 24) == msgKey else {
            return nil
        }
        let length = plain.prefix(4).enumerated().reduce(UInt32(0)) { $0 | (UInt32($1.element) << UInt32($1.offset * 8)) }
        guard Int(length) <= plain.count - 4, Int32(bitPattern: length) >= 0 else {
            return nil
        }
        return plain.subdata(in: 4 ..< 4 + Int(length))
    }

    /// The server's side: what Telegram sends for `json` (tests, local tools). `padding` defaults to random bytes up
    /// to the next 16-byte boundary plus 16.
    public static func seal(_ json: Data, with key: TlkPushKey, padding: Data? = nil) -> Data {
        var plain = withUnsafeBytes(of: UInt32(json.count).littleEndian) { Data($0) }
        plain.append(json)
        if let padding {
            plain.append(padding)
        } else {
            plain.append(TlkRandom.bytes(16 + (16 - plain.count % 16) % 16))
        }
        precondition(plain.count % 16 == 0, "the padding must bring the plaintext to whole blocks", file: #fileID)
        let msgKey = TlkPrimitives.sha256(key.secret.subdata(in: (88 + x) ..< (88 + x + 32)) + plain).subdata(in: 8 ..< 24)
        let (aesKey, aesIV) = TlkPushCipher.keys(secret: key.secret, msgKey: msgKey)
        return key.id + msgKey + TlkIGE.encrypt(plain, key: aesKey, iv: aesIV)!
    }

    static func keys(secret: Data, msgKey: Data) -> (Data, Data) {
        let a = TlkPrimitives.sha256(msgKey + secret.subdata(in: x ..< x + 36))
        let b = TlkPrimitives.sha256(secret.subdata(in: (40 + x) ..< (40 + x + 36)) + msgKey)
        let key = a.subdata(in: 0 ..< 8) + b.subdata(in: 8 ..< 24) + a.subdata(in: 24 ..< 32)
        let iv = b.subdata(in: 0 ..< 8) + a.subdata(in: 8 ..< 24) + b.subdata(in: 24 ..< 32)
        return (key, iv)
    }
}

/// Who a push is about, as the payload names it (`from_id`, `chat_id`, `channel_id`, `encryption_id`).
public enum TlkPushPeer: Hashable, Sendable, Codable {
    case user(Int64)
    case group(Int64)
    case channel(Int64)
    case secretChat(Int64)

    public var isGroupOrChannel: Bool {
        switch self {
        case .group, .channel:
            return true
        case .user, .secretChat:
            return false
        }
    }
}

/// A message (or reaction, story) notification: what to show.
public struct TlkPushMessage: Hashable, Sendable {
    public var peer: TlkPushPeer
    public var messageID: Int32?
    public var storyID: Int32?
    public var title: String?
    public var subtitle: String?
    public var body: String?
    public var topicTitle: String?
    /// `aps.category` as sent.
    public var category: String?
    public var threadID: String?
    public var isSilent: Bool
    /// A reaction to one's message or story (`r`/`react_emoji`, category `str`).
    public var isReaction: Bool
    /// The category the app registers actions for: «t» for a reaction emoji, «gr»/«gm» in groups and channels,
    /// otherwise `category` as sent.
    public var presentationCategory: String?
    /// The media preview (`attachb64`, a serialized TL object), decoded later by the media layer.
    public var attachment: Data?

    /// The title the notification shows: «topic (chat)» in forum topics.
    public var displayTitle: String? {
        if let topicTitle {
            if let title {
                return "\(topicTitle) (\(title))"
            }
            return topicTitle
        }
        return self.title
    }

}

/// An incoming one-to-one call (`call_id`, `call_ah`, `updates`).
public struct TlkPushCall: Hashable, Sendable {
    public var id: Int64
    public var accessHash: Int64
    public var from: TlkPushPeer
    /// The `updates` object with `updatePhoneCall` as sent (base64url TL), parsed by the calls layer.
    public var updates: String

    public init(id: Int64, accessHash: Int64, from: TlkPushPeer, updates: String) {
        self.id = id
        self.accessHash = accessHash
        self.from = from
        self.updates = updates
    }

    public var updatesData: Data? {
        return TlkBase64URL.decode(self.updates)
    }
}

/// A group call invitation (`CONF_CALL_REQUEST`, `CONF_VIDEOCALL_REQUEST`).
public struct TlkPushGroupCall: Hashable, Sendable {
    public var id: Int64
    public var from: TlkPushPeer
    public var fromTitle: String
    public var memberCount: Int
    public var isVideo: Bool
    public var messageID: Int32

    public init(id: Int64, from: TlkPushPeer, fromTitle: String, memberCount: Int, isVideo: Bool, messageID: Int32) {
        self.id = id
        self.from = from
        self.fromTitle = fromTitle
        self.memberCount = memberCount
        self.isVideo = isVideo
        self.messageID = messageID
    }
}

/// What a decrypted push asks for — the same decisions the old extension made, without its storage.
public enum TlkPush: Hashable, Sendable {
    case message(TlkPushMessage)
    /// A message in a muted chat: only sync, show nothing.
    case muted(TlkPushPeer)
    case deleted(TlkPushPeer, messages: [Int32])
    case readHistory(TlkPushPeer, upTo: Int32)
    case readReactions(TlkPushPeer, messages: [Int32])
    case readStories(TlkPushPeer, upTo: Int32)
    /// This session was terminated elsewhere: sign out.
    case sessionRevoked
    case call(TlkPushCall)
    case groupCall(TlkPushGroupCall)
    /// Nothing to act on (an unknown `loc-key`, a message without text or peer).
    case ignored(locKey: String?)

    /// Reads the decrypted JSON. Nil when it is not a JSON object.
    public static func parse(_ json: Data) -> TlkPush? {
        guard let object = try? JSONSerialization.jsonObject(with: json, options: []) as? [String: Any] else {
            return nil
        }
        return TlkPush.parse(object: object)
    }

    static func parse(object payload: [String: Any]) -> TlkPush {
        func int32(_ key: String) -> Int32? {
            return (payload[key] as? String).flatMap { Int32($0) }
        }
        func int64(_ key: String) -> Int64? {
            return (payload[key] as? String).flatMap { Int64($0) }
        }
        func ids(_ key: String) -> [Int32] {
            return (payload[key] as? String)?.split(separator: ",").compactMap { Int32($0) } ?? []
        }

        // The first of the peer fields that is present decides, as before (a bad number gives no peer).
        var peer: TlkPushPeer?
        if payload["from_id"] is String {
            peer = int64("from_id").map(TlkPushPeer.user)
        } else if payload["chat_id"] is String {
            peer = int64("chat_id").map(TlkPushPeer.group)
        } else if payload["channel_id"] is String {
            peer = int64("channel_id").map(TlkPushPeer.channel)
        } else if payload["encryption_id"] is String {
            peer = int64("encryption_id").map(TlkPushPeer.secretChat)
        }
        let messageID = int32("msg_id")
        let locKey = payload["loc-key"] as? String

        if let peer, let locKey, locKey == tlkLit("vvq2a34yxdcw5doo5jocioeudniq") || locKey == tlkLit("jb5vmocoe23kc6z7tetoscevfv3n5sylrifq"),
           let callID = int64("call_id"), let messageID, let fromTitle = payload[tlkLit("htnlgzpiwheq5sm72tb5g3dww7mxkoku")] as? String {
            return .groupCall(TlkPushGroupCall(
                id: callID,
                from: peer,
                fromTitle: fromTitle,
                memberCount: (payload[tlkLit("o67umg27skr6eskwybwpubd6juxf33i6je")] as? String).flatMap { Int($0) } ?? 0,
                isVideo: locKey == tlkLit("jb5vmocoe23kc6z7tetoscevfv3n5sylrifq"),
                messageID: messageID
            ))
        }
        if locKey != tlkLit("vvq2a34yxdcw5doo5jocioeudniq") && locKey != tlkLit("jb5vmocoe23kc6z7tetoscevfv3n5sylrifq"),
           let peer, let callID = int64("call_id"), let accessHash = int64("call_ah"),
           let updates = payload["updates"] as? String {
            return .call(TlkPushCall(id: callID, accessHash: accessHash, from: peer, updates: updates))
        }

        if let locKey {
            switch locKey {
            case "SESSION_REVOKE":
                return .sessionRevoked
            case "MESSAGE_MUTED":
                if let peer {
                    return .muted(peer)
                }
            case "MESSAGE_DELETED":
                if let peer {
                    if let messageID {
                        return .deleted(peer, messages: [messageID])
                    } else if payload["messages"] is String {
                        return .deleted(peer, messages: ids("messages"))
                    }
                }
            case "READ_REACTION":
                if let peer {
                    if let messageID {
                        return .readReactions(peer, messages: [messageID])
                    } else if payload["messages"] is String {
                        return .readReactions(peer, messages: ids("messages"))
                    }
                }
            case "READ_HISTORY":
                if let peer, let maxID = int32("max_id") {
                    return .readHistory(peer, upTo: maxID)
                }
            case "READ_STORIES":
                if let peer, let maxID = int32("max_id") {
                    return .readStories(peer, upTo: maxID)
                }
            default:
                break
            }
            return .ignored(locKey: locKey)
        }

        guard let aps = payload["aps"] as? [String: Any], let peer else {
            return .ignored(locKey: nil)
        }
        var message = TlkPushMessage(
            peer: peer,
            messageID: messageID,
            storyID: int32("story_id"),
            title: nil,
            subtitle: nil,
            body: nil,
            topicTitle: payload["topic_title"] as? String,
            category: aps["category"] as? String,
            threadID: aps["thread-id"] as? String,
            isSilent: (payload["silent"] as? String).flatMap { Int($0) }.map { $0 != 0 } ?? false,
            isReaction: false,
            presentationCategory: nil,
            attachment: (payload["attachb64"] as? String).flatMap { TlkBase64URL.decode($0) }
        )
        if let alert = aps["alert"] as? [String: Any] {
            message.title = alert["title"] as? String
            message.subtitle = alert["subtitle"] as? String
            message.body = alert["body"] as? String
        } else if let alert = aps["alert"] as? String {
            message.body = alert
        } else {
            return .ignored(locKey: nil)
        }
        if let category = message.category {
            let reacted = aps["r"] != nil || aps["react_emoji"] != nil || payload["r"] != nil || payload["react_emoji"] != nil
            message.isReaction = reacted || category == "str"
            if reacted {
                message.presentationCategory = "t"
            } else if peer.isGroupOrChannel && (category == "r" || category == "m") {
                message.presentationCategory = "g" + category
            } else {
                message.presentationCategory = category
            }
        }
        return .message(message)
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
