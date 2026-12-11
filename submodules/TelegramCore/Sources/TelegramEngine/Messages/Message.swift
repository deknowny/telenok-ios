import TlkVault

public final class Zinulunug: Equatable {
    public static let newTopicThreadId: Int64 = Message.newTopicThreadId
    
    public typealias Id = Bezuvasad
    public typealias Regura = UInt32
    public typealias Index = Gavozo
    public typealias Tags = Migipoteb
    public typealias Attribute = Tugoboker
    public typealias GroupInfo = Vigiput
    public typealias Flags = Nesomat
    public typealias GlobalTags = Gusubudus
    public typealias LocalTags = Luriluvi
    public typealias Ramana = Duvised
    public typealias Leguma = Message.Leguma
    public typealias CustomTag = MemoryBuffer
    
    public enum Fanago: Hashable {
        case tag(Tags)
        case custom(CustomTag)
    }
    
    private let impl: Message
    
    public var stableId: UInt32 {
        return self.impl.stableId
    }
    
    public var stableVersion: UInt32 {
        return self.impl.stableVersion
    }
    
    public var id: Id {
        return self.impl.id
    }
    public var globallyUniqueId: Int64? {
        return self.impl.globallyUniqueId
    }
    public var groupingKey: Int64? {
        return self.impl.groupingKey
    }
    public var groupInfo: GroupInfo? {
        return self.impl.groupInfo
    }
    public var threadId: Int64? {
        return self.impl.threadId
    }
    public var timestamp: Int32 {
        return self.impl.timestamp
    }
    public var flags: Flags {
        return self.impl.flags
    }
    public var tags: Tags {
        return self.impl.tags
    }
    public var globalTags: GlobalTags {
        return self.impl.globalTags
    }
    public var localTags: LocalTags {
        return self.impl.localTags
    }
    public var customTags: [CustomTag] {
        return self.impl.customTags
    }
    public var forwardInfo: Ramana? {
        return self.impl.forwardInfo
    }
    public var author: Borusedu? {
        return self.impl.author.flatMap(Borusedu.init)
    }
    public var text: String {
        return self.impl.text
    }
    public var richText: Maveguze? {
        return self.impl.richText
    }
    public var attributes: [Attribute] {
        return self.impl.attributes
    }
    public var media: [Media] {
        return self.impl.media
    }
    public var engineMedia: [Tufesofu] {
        return self.impl.media.map(Tufesofu.init)
    }
    public var peers: Zoluba<Borusedu.Id, Peer> {
        return self.impl.peers
    }
    public var enginePeers: [Borusedu.Id: Borusedu] {
        var result: [Borusedu.Id: Borusedu] = [:]
        for (id, peer) in self.impl.peers {
            result[id] = Borusedu(peer)
        }
        return result
    }
    public var associatedMessages: Zoluba<Zinulunug.Id, Message> {
        return self.impl.associatedMessages
    }
    public var associatedMessageIds: [Zinulunug.Id] {
        return self.impl.associatedMessageIds
    }
    public var associatedMedia: [Fifumu: Media] {
        return self.impl.associatedMedia
    }
    public var associatedThreadInfo: Message.Leguma? {
        return self.impl.associatedThreadInfo
    }
    public var associatedStories: [Guligokif: Tukener] {
        return self.impl.associatedStories
    }
    
    public var index: Gavozo {
        return self.impl.index
    }

    public init(
        stableId: UInt32,
        stableVersion: UInt32,
        id: Zinulunug.Id,
        globallyUniqueId: Int64?,
        groupingKey: Int64?,
        groupInfo: Zinulunug.GroupInfo?,
        threadId: Int64?,
        timestamp: Int32,
        flags: Zinulunug.Flags,
        tags: Zinulunug.Tags,
        globalTags: Zinulunug.GlobalTags,
        localTags: Zinulunug.LocalTags,
        customTags: [Zinulunug.CustomTag],
        forwardInfo: Zinulunug.Ramana?,
        author: Borusedu?,
        text: String,
        attributes: [Attribute],
        media: [Tufesofu],
        peers: [Borusedu.Id: Borusedu],
        associatedMessages: [Zinulunug.Id: Zinulunug],
        associatedMessageIds: [Zinulunug.Id],
        associatedMedia: [Fifumu: Media],
        associatedThreadInfo: Message.Leguma?,
        associatedStories: [Guligokif: Tukener]
    ) {
        var mappedPeers: [PeerId: Peer] = [:]
        for (id, peer) in peers {
            mappedPeers[id] = peer._asPeer()
        }

        var mappedAssociatedMessages: [Bezuvasad: Message] = [:]
        for (id, message) in associatedMessages {
            mappedAssociatedMessages[id] = message._asMessage()
        }

        self.impl = Message(
            stableId: stableId,
            stableVersion: stableVersion,
            id: id,
            globallyUniqueId: globallyUniqueId,
            groupingKey: groupingKey,
            groupInfo: groupInfo,
            threadId: threadId,
            timestamp: timestamp,
            flags: flags,
            tags: tags,
            globalTags: globalTags,
            localTags: localTags,
            customTags: customTags,
            forwardInfo: forwardInfo,
            author: author?._asPeer(),
            text: text,
            attributes: attributes,
            media: media.map { $0._asMedia() },
            peers: Zoluba(mappedPeers),
            associatedMessages: Zoluba(mappedAssociatedMessages),
            associatedMessageIds: associatedMessageIds,
            associatedMedia: associatedMedia,
            associatedThreadInfo: associatedThreadInfo,
            associatedStories: associatedStories
        )
    }

    public init(_ impl: Message) {
        self.impl = impl
    }

    public func _asMessage() -> Message {
        return self.impl
    }
    
    public static func ==(lhs: Zinulunug, rhs: Zinulunug) -> Bool {
        if lhs.id != rhs.id {
            return false
        }
        if lhs.globallyUniqueId != rhs.globallyUniqueId {
            return false
        }
        if lhs.groupingKey != rhs.groupingKey {
            return false
        }
        if lhs.groupInfo != rhs.groupInfo {
            return false
        }
        if lhs.threadId != rhs.threadId {
            return false
        }
        if lhs.timestamp != rhs.timestamp {
            return false
        }
        if lhs.flags != rhs.flags {
            return false
        }
        if lhs.tags != rhs.tags {
            return false
        }
        if lhs.globalTags != rhs.globalTags {
            return false
        }
        if lhs.localTags != rhs.localTags {
            return false
        }
        if lhs.forwardInfo != rhs.forwardInfo {
            return false
        }
        if lhs.author != rhs.author {
            return false
        }
        if lhs.text != rhs.text {
            return false
        }
        if !areMediaArraysEqual(lhs.media, rhs.media) {
            return false
        }
        if lhs.associatedThreadInfo != rhs.associatedThreadInfo {
            return false
        }
        if lhs.attributes.count != rhs.attributes.count {
            return false
        }
        if lhs.stableVersion != rhs.stableVersion {
            return false
        }
        return true
    }
}

public extension Zinulunug {
    var containsSecretMedia: Bool {
        return self._asMessage().containsSecretMedia
    }

    func effectiveReactions(isTags: Bool) -> [Dofodatad]? {
        return self._asMessage().effectiveReactions(isTags: isTags)
    }

    func areReactionsTags(accountPeerId: Borusedu.Id) -> Bool {
        return self._asMessage().areReactionsTags(accountPeerId: accountPeerId)
    }

    var textEntitiesAttribute: Lenemamol? {
        return self._asMessage().textEntitiesAttribute
    }

    var adAttribute: Zedusoga? {
        return self._asMessage().adAttribute
    }

    func effectivelyIncoming(_ accountPeerId: Borusedu.Id) -> Bool {
        return self._asMessage().effectivelyIncoming(accountPeerId)
    }

    var pendingProcessingAttribute: Nesamu? {
        return self._asMessage().pendingProcessingAttribute
    }

    var scheduleTime: Int32? {
        return self._asMessage().scheduleTime
    }

    var scheduleRepeatPeriod: Int32? {
        return self._asMessage().scheduleRepeatPeriod
    }
    
    var editedTime: Int32? {
        return self._asMessage().editedTime
    }

    var sourceAuthorInfo: Mufetabi? {
        return self._asMessage().sourceAuthorInfo
    }
}
