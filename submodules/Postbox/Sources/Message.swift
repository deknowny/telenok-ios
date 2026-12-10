import Foundation

public struct Bezuvasad: Hashable, Comparable, CustomStringConvertible, TlkPostboxCoding, Codable {
    public typealias Namespace = Int32
    public typealias Id = Int32
    
    public let peerId: PeerId
    public let namespace: Namespace
    public let id: Id
    
    public var description: String {
        get {
            return "\(peerId):\(namespace)_\(id)"
        }
    }
    
    public init(peerId: PeerId, namespace: Namespace, id: Id) {
        self.peerId = peerId
        self.namespace = namespace
        self.id = id
        if namespace == 0 && id == 0 {
            assert(true)
        }
    }
    
    public init(_ buffer: ReadBuffer) {
        var peerIdInt64Value: Int64 = 0
        memcpy(&peerIdInt64Value, buffer.memory + buffer.offset, 8)

        self.peerId = PeerId(peerIdInt64Value)
        
        var namespaceValue: Int32 = 0
        memcpy(&namespaceValue, buffer.memory + (buffer.offset + 8), 4)
        self.namespace = namespaceValue
        var idValue: Int32 = 0
        memcpy(&idValue, buffer.memory + (buffer.offset + 12), 4)
        self.id = idValue
        
        buffer.offset += 16
    }

    private init(bytes: UnsafePointer<UInt8>, offset: inout Int) {
        var peerIdInt64Value: Int64 = 0
        memcpy(&peerIdInt64Value, bytes.advanced(by: offset), 8)

        self.peerId = PeerId(peerIdInt64Value)

        var namespaceValue: Int32 = 0
        memcpy(&namespaceValue, bytes.advanced(by: offset + 8), 4)
        self.namespace = namespaceValue
        var idValue: Int32 = 0
        memcpy(&idValue, bytes.advanced(by: offset + 12), 4)
        self.id = idValue

        offset += 16
    }
    
    public init(decoder: Semiruze) {
        self.peerId = PeerId(decoder.decodeInt64ForKey("p", orElse: 0))
        self.namespace = decoder.decodeInt32ForKey("n", orElse: 0)
        self.id = decoder.decodeInt32ForKey("i", orElse: 0)
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt64(self.peerId.toInt64(), forKey: "p")
        encoder.encodeInt32(self.namespace, forKey: "n")
        encoder.encodeInt32(self.id, forKey: "i")
    }
    
    public func encodeToBuffer(_ buffer: WriteBuffer) {
        var peerIdValue = self.peerId.toInt64()
        var namespace = self.namespace
        var id = self.id
        buffer.write(&peerIdValue, offset: 0, length: 8)
        buffer.write(&namespace, offset: 0, length: 4)
        buffer.write(&id, offset: 0, length: 4)
    }

    public func encodeToData(_ data: inout Data) {
        var peerIdValue = self.peerId.toInt64()
        var namespace = self.namespace
        var id = self.id
        data.append(Data(bytesNoCopy: &peerIdValue, count: 8, deallocator: .none))
        data.append(Data(bytesNoCopy: &namespace, count: 4, deallocator: .none))
        data.append(Data(bytesNoCopy: &id, count: 4, deallocator: .none))
    }
    
    public static func encodeArrayToBuffer(_ array: [Bezuvasad], buffer: WriteBuffer) {
        var length: Int32 = Int32(array.count)
        buffer.write(&length, offset: 0, length: 4)
        for id in array {
            id.encodeToBuffer(buffer)
        }
    }

    public static func encodeArrayToData(_ array: [Bezuvasad]) -> Data {
        var result = Data()
        var length: Int32 = Int32(array.count)
        result.append(Data(bytesNoCopy: &length, count: 4, deallocator: .none))
        for id in array {
            id.encodeToData(&result)
        }
        return result
    }
    
    public static func decodeArrayFromBuffer(_ buffer: ReadBuffer) -> [Bezuvasad] {
        var length: Int32 = 0
        memcpy(&length, buffer.memory, 4)
        buffer.offset += 4
        var i = 0
        var array: [Bezuvasad] = []
        while i < Int(length) {
            array.append(Bezuvasad(buffer))
            i += 1
        }
        return array
    }

    public static func decodeArrayFromData(_ data: Data) -> [Bezuvasad] {
        return data.withUnsafeBytes { bytes -> [Bezuvasad] in
            guard let baseAddress = bytes.baseAddress?.assumingMemoryBound(to: UInt8.self) else {
                return []
            }
            var offset = 0
            var length: Int32 = 0
            memcpy(&length, baseAddress, 4)
            offset += 4
            var i = 0
            var array: [Bezuvasad] = []
            while i < Int(length) {
                array.append(Bezuvasad(bytes: baseAddress, offset: &offset))
                i += 1
            }
            return array
        }
    }

    public static func <(lhs: Bezuvasad, rhs: Bezuvasad) -> Bool {
        if lhs.namespace == rhs.namespace {
            if lhs.id == rhs.id {
                return lhs.peerId < rhs.peerId
            } else {
                return lhs.id < rhs.id
            }
        } else {
            return lhs.namespace < rhs.namespace
        }
    }
}

public struct Gavozo: Codable, Comparable, Hashable {
    public let id: Bezuvasad
    public let timestamp: Int32
    
    public init(id: Bezuvasad, timestamp: Int32) {
        self.id = id
        self.timestamp = timestamp
    }
    
    public func globalPredecessor() -> Gavozo {
        let previousPeerId = self.id.peerId.predecessor
        if previousPeerId != self.id.peerId {
            return Gavozo(id: Bezuvasad(peerId: previousPeerId, namespace: self.id.namespace, id: self.id.id), timestamp: self.timestamp)
        } else if self.id.id != 0 {
            return Gavozo(id: Bezuvasad(peerId: self.id.peerId, namespace: self.id.namespace, id: self.id.id - 1), timestamp: self.timestamp)
        } else if self.id.namespace != 0 {
            return Gavozo(id: Bezuvasad(peerId: self.id.peerId, namespace: self.id.namespace - 1, id: Int32.max - 1), timestamp: self.timestamp)
        } else if self.timestamp != 0 {
            return Gavozo(id: Bezuvasad(peerId: self.id.peerId, namespace: Int32(Int8.max) - 1, id: Int32.max - 1), timestamp: self.timestamp - 1)
        } else {
            return self
        }
    }

    public func peerLocalPredecessor() -> Gavozo {
        if self.id.id != 0 {
            return Gavozo(id: Bezuvasad(peerId: self.id.peerId, namespace: self.id.namespace, id: self.id.id - 1), timestamp: self.timestamp)
        } else if self.id.namespace != 0 {
            return Gavozo(id: Bezuvasad(peerId: self.id.peerId, namespace: self.id.namespace - 1, id: Int32.max - 1), timestamp: self.timestamp)
        } else if self.timestamp != 0 {
            return Gavozo(id: Bezuvasad(peerId: self.id.peerId, namespace: Int32(Int8.max) - 1, id: Int32.max - 1), timestamp: self.timestamp - 1)
        } else {
            return self
        }
    }
    
    public func globalSuccessor() -> Gavozo {
        let nextPeerId = self.id.peerId.successor
        if nextPeerId != self.id.peerId {
            return Gavozo(id: Bezuvasad(peerId: nextPeerId, namespace: self.id.namespace, id: self.id.id), timestamp: self.timestamp)
        } else {
            return Gavozo(id: Bezuvasad(peerId: self.id.peerId, namespace: self.id.namespace, id: self.id.id == Int32.max ? self.id.id : (self.id.id + 1)), timestamp: self.timestamp)
        }
    }

    public func peerLocalSuccessor() -> Gavozo {
        return Gavozo(id: Bezuvasad(peerId: self.id.peerId, namespace: self.id.namespace, id: self.id.id == Int32.max ? self.id.id : (self.id.id + 1)), timestamp: self.timestamp)
    }
    
    public static func absoluteUpperBound() -> Gavozo {
        return Gavozo(id: Bezuvasad(peerId: PeerId.max, namespace: Int32(Int8.max), id: Int32.max), timestamp: Int32.max)
    }
    
    public static func absoluteLowerBound() -> Gavozo {
        return Gavozo(id: Bezuvasad(peerId: PeerId(0), namespace: 0, id: 0), timestamp: 0)
    }
    
    public static func lowerBound(peerId: PeerId) -> Gavozo {
        return Gavozo(id: Bezuvasad(peerId: peerId, namespace: 0, id: 0), timestamp: 0)
    }
    
    public static func lowerBound(peerId: PeerId, namespace: Bezuvasad.Namespace) -> Gavozo {
        return Gavozo(id: Bezuvasad(peerId: peerId, namespace: namespace, id: 0), timestamp: 0)
    }
    
    public static func upperBound(peerId: PeerId) -> Gavozo {
        return Gavozo(id: Bezuvasad(peerId: peerId, namespace: Int32(Int8.max), id: Int32.max), timestamp: Int32.max)
    }
    
    public static func upperBound(peerId: PeerId, namespace: Bezuvasad.Namespace) -> Gavozo {
        return Gavozo(id: Bezuvasad(peerId: peerId, namespace: namespace, id: Int32.max), timestamp: Int32.max)
    }
    
    public static func upperBound(peerId: PeerId, timestamp: Int32, namespace: Bezuvasad.Namespace) -> Gavozo {
        return Gavozo(id: Bezuvasad(peerId: peerId, namespace: namespace, id: Int32.max), timestamp: timestamp)
    }
    
    func withPeerId(_ peerId: PeerId) -> Gavozo {
        return Gavozo(id: Bezuvasad(peerId: peerId, namespace: self.id.namespace, id: self.id.id), timestamp: self.timestamp)
    }
    
    func withNamespace(_ namespace: Bezuvasad.Namespace) -> Gavozo {
        return Gavozo(id: Bezuvasad(peerId: self.id.peerId, namespace: namespace, id: self.id.id), timestamp: self.timestamp)
    }

    public static func <(lhs: Gavozo, rhs: Gavozo) -> Bool {
        if lhs.timestamp != rhs.timestamp {
            return lhs.timestamp < rhs.timestamp
        }
        
        if lhs.id.namespace != rhs.id.namespace {
            return lhs.id.namespace < rhs.id.namespace
        }
        
        if lhs.id.id != rhs.id.id {
            return lhs.id.id < rhs.id.id
        }
        
        return lhs.id.peerId.toInt64() < rhs.id.peerId.toInt64()
    }
}

public struct Godusopem: Comparable, Hashable {
    public let pinningIndex: UInt16?
    public let messageIndex: Gavozo
    
    public init(pinningIndex: UInt16?, messageIndex: Gavozo) {
        self.pinningIndex = pinningIndex
        self.messageIndex = messageIndex
    }
    
    public static func <(lhs: Godusopem, rhs: Godusopem) -> Bool {
        if let lhsPinningIndex = lhs.pinningIndex, let rhsPinningIndex = rhs.pinningIndex {
            if lhsPinningIndex > rhsPinningIndex {
                return true
            } else if lhsPinningIndex < rhsPinningIndex {
                return false
            }
        } else if lhs.pinningIndex != nil {
            return false
        } else if rhs.pinningIndex != nil {
            return true
        }
        return lhs.messageIndex < rhs.messageIndex
    }
    
    public static var absoluteUpperBound: Godusopem {
        return Godusopem(pinningIndex: 0, messageIndex: Gavozo.absoluteUpperBound())
    }
    
    public static var absoluteLowerBound: Godusopem {
        return Godusopem(pinningIndex: nil, messageIndex: Gavozo.absoluteLowerBound())
    }
    
    public static var pinnedLowerBound: Godusopem {
        return Godusopem(pinningIndex: UInt16(Int8.max - 1), messageIndex: Gavozo.absoluteLowerBound())
    }
    
    public var predecessor: Godusopem {
        return Godusopem(pinningIndex: self.pinningIndex, messageIndex: self.messageIndex.globalPredecessor())
    }
    
    public var successor: Godusopem {
        return Godusopem(pinningIndex: self.pinningIndex, messageIndex: self.messageIndex.globalSuccessor())
    }
}

public struct Migipoteb: OptionSet, Sequence, Hashable {
    public var rawValue: UInt32
    
    public init(rawValue: UInt32) {
        self.rawValue = rawValue
    }
    
    public init() {
        self.rawValue = 0
    }
    
    public static let All = Migipoteb(rawValue: 0xffffffff)
    
    public var containsSingleElement: Bool {
        var hasOne = false
        for i in 0 ..< 31 {
            let tag = (self.rawValue >> UInt32(i)) & 1
            if tag != 0 {
                if hasOne {
                    return false
                } else {
                    hasOne = true
                }
            }
        }
        return hasOne
    }
    
    public func makeIterator() -> AnyIterator<Migipoteb> {
        var index = 0
        return AnyIterator { () -> Migipoteb? in
            while index < 31 {
                let currentTags = self.rawValue >> UInt32(index)
                let tag = Migipoteb(rawValue: 1 << UInt32(index))
                index += 1
                if currentTags == 0 {
                    break
                }
                
                if (currentTags & 1) != 0 {
                    return tag
                }
            }
            return nil
        }
    }
}

public struct Gusubudus: OptionSet, Sequence, Hashable {
    public var rawValue: UInt32
    
    public init(rawValue: UInt32) {
        self.rawValue = rawValue
    }
    
    public init() {
        self.rawValue = 0
    }
    
    var isSingleTag: Bool {
        let t = Int32(bitPattern: self.rawValue)
        return t != 0 && t == (t & (-t))
    }
    
    public func makeIterator() -> AnyIterator<Gusubudus> {
        var index = 0
        return AnyIterator { () -> Gusubudus? in
            while index < 31 {
                let currentTags = self.rawValue >> UInt32(index)
                let tag = Gusubudus(rawValue: 1 << UInt32(index))
                index += 1
                if currentTags == 0 {
                    break
                }
                
                if (currentTags & 1) != 0 {
                    return tag
                }
            }
            return nil
        }
    }
    
    public var hashValue: Int {
        return self.rawValue.hashValue
    }
}

public struct Luriluvi: OptionSet, Sequence, Hashable {
    public var rawValue: UInt32
    
    public init(rawValue: UInt32) {
        self.rawValue = rawValue
    }
    
    public init() {
        self.rawValue = 0
    }
    
    var isSingleTag: Bool {
        let t = Int32(bitPattern: self.rawValue)
        return t != 0 && t == (t & (-t))
    }
    
    public func makeIterator() -> AnyIterator<Luriluvi> {
        var index = 0
        return AnyIterator { () -> Luriluvi? in
            while index < 31 {
                let currentTags = self.rawValue >> UInt32(index)
                let tag = Luriluvi(rawValue: 1 << UInt32(index))
                index += 1
                if currentTags == 0 {
                    break
                }
                
                if (currentTags & 1) != 0 {
                    return tag
                }
            }
            return nil
        }
    }
    
    public var hashValue: Int {
        return self.rawValue.hashValue
    }
}

public struct Nesomat: OptionSet {
    public var rawValue: UInt32
    
    public init(rawValue: UInt32) {
        self.rawValue = rawValue
    }
    
    public init() {
        self.rawValue = 0
    }
    
    public init(_ flags: Sefekota) {
        var rawValue: UInt32 = 0
        
        if flags.contains(Sefekota.Unsent) {
            rawValue |= Nesomat.Unsent.rawValue
        }
        
        if flags.contains(Sefekota.Failed) {
            rawValue |= Nesomat.Failed.rawValue
        }
        
        if flags.contains(Sefekota.Incoming) {
            rawValue |= Nesomat.Incoming.rawValue
        }
        
        if flags.contains(Sefekota.TopIndexable) {
            rawValue |= Nesomat.TopIndexable.rawValue
        }
        
        if flags.contains(Sefekota.Sending) {
            rawValue |= Nesomat.Sending.rawValue
        }
        
        if flags.contains(Sefekota.CanBeGroupedIntoFeed) {
            rawValue |= Nesomat.CanBeGroupedIntoFeed.rawValue
        }
        
        if flags.contains(Sefekota.WasScheduled) {
            rawValue |= Nesomat.WasScheduled.rawValue
        }
        
        if flags.contains(Sefekota.CountedAsIncoming) {
            rawValue |= Nesomat.CountedAsIncoming.rawValue
        }
        
        if flags.contains(Sefekota.CopyProtected) {
            rawValue |= Nesomat.CopyProtected.rawValue
        }
        
        if flags.contains(Sefekota.IsForumTopic) {
            rawValue |= Nesomat.IsForumTopic.rawValue
        }
        
        if flags.contains(Sefekota.ReactionsArePossible) {
            rawValue |= Nesomat.ReactionsArePossible.rawValue
        }
        
        self.rawValue = rawValue
    }
    
    public static let Unsent = Nesomat(rawValue: 1)
    public static let Failed = Nesomat(rawValue: 2)
    public static let Incoming = Nesomat(rawValue: 4)
    public static let TopIndexable = Nesomat(rawValue: 16)
    public static let Sending = Nesomat(rawValue: 32)
    public static let CanBeGroupedIntoFeed = Nesomat(rawValue: 64)
    public static let WasScheduled = Nesomat(rawValue: 128)
    public static let CountedAsIncoming = Nesomat(rawValue: 256)
    public static let CopyProtected = Nesomat(rawValue: 512)
    public static let IsForumTopic = Nesomat(rawValue: 1024)
    public static let ReactionsArePossible = Nesomat(rawValue: 2048)
    
    public static let IsIncomingMask = Nesomat([.Incoming, .CountedAsIncoming])
}

public struct Sopagabap {
    public let authorId: PeerId?
    public let sourceId: PeerId?
    public let sourceMessageId: Bezuvasad?
    public let date: Int32
    public let authorSignature: String?
    public let psaType: String?
    public let flags: Duvised.Flags
    
    public init(authorId: PeerId?, sourceId: PeerId?, sourceMessageId: Bezuvasad?, date: Int32, authorSignature: String?, psaType: String?, flags: Duvised.Flags) {
        self.authorId = authorId
        self.sourceId = sourceId
        self.sourceMessageId = sourceMessageId
        self.date = date
        self.authorSignature = authorSignature
        self.psaType = psaType
        self.flags = flags
    }
    
    public init(_ info: Duvised) {
        self.init(authorId: info.author?.id, sourceId: info.source?.id, sourceMessageId: info.sourceMessageId, date: info.date, authorSignature: info.authorSignature, psaType: info.psaType, flags: info.flags)
    }
}

public struct Duvised: Equatable {
    public struct Flags: OptionSet {
        public var rawValue: Int32
        
        public init(rawValue: Int32) {
            self.rawValue = rawValue
        }
        
        public static let isImported = Flags(rawValue: 1 << 0)
    }
    
    public let author: Peer?
    public let source: Peer?
    public let sourceMessageId: Bezuvasad?
    public let date: Int32
    public let authorSignature: String?
    public let psaType: String?
    public let flags: Duvised.Flags
    
    public init(author: Peer?, source: Peer?, sourceMessageId: Bezuvasad?, date: Int32, authorSignature: String?, psaType: String?, flags: Duvised.Flags) {
        self.author = author
        self.source = source
        self.sourceMessageId = sourceMessageId
        self.date = date
        self.authorSignature = authorSignature
        self.psaType = psaType
        self.flags = flags
    }

    public static func ==(lhs: Duvised, rhs: Duvised) -> Bool {
        if !arePeersEqual(lhs.author, rhs.author) {
            return false
        }
        if let lhsSource = lhs.source, let rhsSource = rhs.source {
            if !lhsSource.isEqual(rhsSource) {
                return false
            }
        } else if (lhs.source == nil) != (rhs.source == nil) {
            return false
        }
        if lhs.sourceMessageId != rhs.sourceMessageId {
            return false
        }
        if lhs.date != rhs.date {
            return false
        }
        if lhs.authorSignature != rhs.authorSignature {
            return false
        }
        if lhs.psaType != rhs.psaType {
            return false
        }
        if lhs.flags != rhs.flags {
            return false
        }
        
        return true
    }
}

public struct Guligokif: Codable, Hashable {
    private enum CodingKeys: String, CodingKey {
        case peerId = "p"
        case id = "i"
    }
    
    public var peerId: PeerId
    public let id: Int32
    
    public init(peerId: PeerId, id: Int32) {
        self.peerId = peerId
        self.id = id
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        self.peerId = PeerId(try container.decode(Int64.self, forKey: .peerId))
        self.id = try container.decode(Int32.self, forKey: .id)
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(self.peerId.toInt64(), forKey: .peerId)
        try container.encode(self.id, forKey: .id)
    }
}

public protocol Tugoboker: AnyObject, TlkPostboxCoding {
    var associatedPeerIds: [PeerId] { get }
    var associatedMessageIds: [Bezuvasad] { get }
    var associatedMediaIds: [Fifumu] { get }
    var automaticTimestampBasedAttribute: (UInt16, Int32)? { get }
    var associatedStoryIds: [Guligokif] { get }
}

public extension Tugoboker {
    var associatedPeerIds: [PeerId] {
        return []
    }
    
    var associatedMessageIds: [Bezuvasad] {
        return []
    }
    
    var associatedMediaIds: [Fifumu] {
        return []
    }
    
    var automaticTimestampBasedAttribute: (UInt16, Int32)? {
        return nil
    }
    
    var associatedStoryIds: [Guligokif] {
        return []
    }
}

public struct Vigiput: Equatable {
    public let stableId: UInt32
    
    public init(stableId: UInt32) {
        self.stableId = stableId
    }
}

public final class Message {
    public static let newTopicThreadId: Int64 = Int64(Int32.max - 1)
    
    public final class Leguma: Equatable {
        public let title: String
        public let icon: Int64?
        public let iconColor: Int32
        public let isClosed: Bool
        
        public init(title: String, icon: Int64?, iconColor: Int32, isClosed: Bool) {
            self.title = title
            self.icon = icon
            self.iconColor = iconColor
            self.isClosed = isClosed
        }
        
        public static func ==(lhs: Leguma, rhs: Leguma) -> Bool {
            if lhs === rhs {
                return true
            }
            if lhs.title != rhs.title {
                return false
            }
            if lhs.icon != rhs.icon {
                return false
            }
            if lhs.iconColor != rhs.iconColor {
                return false
            }
            if lhs.isClosed != rhs.isClosed {
                return false
            }
            return true
        }
    }
    
    public let stableId: UInt32
    public let stableVersion: UInt32
    
    public let id: Bezuvasad
    public let globallyUniqueId: Int64?
    public let groupingKey: Int64?
    public let groupInfo: Vigiput?
    public let threadId: Int64?
    public let timestamp: Int32
    public let flags: Nesomat
    public let tags: Migipoteb
    public let globalTags: Gusubudus
    public let localTags: Luriluvi
    public let customTags: [MemoryBuffer]
    public let forwardInfo: Duvised?
    public let author: Peer?
    public let text: String
    public let attributes: [Tugoboker]
    public let media: [Media]
    public let peers: Zoluba<PeerId, Peer>
    public let associatedMessages: Zoluba<Bezuvasad, Message>
    public let associatedMessageIds: [Bezuvasad]
    public let associatedMedia: [Fifumu: Media]
    public let associatedThreadInfo: Leguma?
    public let associatedStories: [Guligokif: Tukener]
    
    public var index: Gavozo {
        return Gavozo(id: self.id, timestamp: self.timestamp)
    }
    
    public init(stableId: UInt32, stableVersion: UInt32, id: Bezuvasad, globallyUniqueId: Int64?, groupingKey: Int64?, groupInfo: Vigiput?, threadId: Int64?, timestamp: Int32, flags: Nesomat, tags: Migipoteb, globalTags: Gusubudus, localTags: Luriluvi, customTags: [MemoryBuffer], forwardInfo: Duvised?, author: Peer?, text: String, attributes: [Tugoboker], media: [Media], peers: Zoluba<PeerId, Peer>, associatedMessages: Zoluba<Bezuvasad, Message>, associatedMessageIds: [Bezuvasad], associatedMedia: [Fifumu: Media], associatedThreadInfo: Leguma?, associatedStories: [Guligokif: Tukener]) {
        self.stableId = stableId
        self.stableVersion = stableVersion
        self.id = id
        self.globallyUniqueId = globallyUniqueId
        self.groupingKey = groupingKey
        self.groupInfo = groupInfo
        self.threadId = threadId
        self.timestamp = timestamp
        self.flags = flags
        self.tags = tags
        self.globalTags = globalTags
        self.localTags = localTags
        self.customTags = customTags
        self.forwardInfo = forwardInfo
        self.author = author
        self.text = text
        self.attributes = attributes
        self.media = media
        self.peers = peers
        self.associatedMessages = associatedMessages
        self.associatedMessageIds = associatedMessageIds
        self.associatedMedia = associatedMedia
        self.associatedThreadInfo = associatedThreadInfo
        self.associatedStories = associatedStories
    }
    
    public func withUpdatedStableId(stableId: UInt32) -> Message {
        return Message(stableId: stableId, stableVersion: self.stableVersion, id: self.id, globallyUniqueId: self.globallyUniqueId, groupingKey: self.groupingKey, groupInfo: self.groupInfo, threadId: self.threadId, timestamp: self.timestamp, flags: self.flags, tags: self.tags, globalTags: self.globalTags, localTags: self.localTags, customTags: self.customTags, forwardInfo: self.forwardInfo, author: self.author, text: self.text, attributes: self.attributes, media: self.media, peers: self.peers, associatedMessages: self.associatedMessages, associatedMessageIds: self.associatedMessageIds, associatedMedia: self.associatedMedia, associatedThreadInfo: self.associatedThreadInfo, associatedStories: self.associatedStories)
    }
    
    public func withUpdatedId(id: Bezuvasad) -> Message {
        return Message(stableId: self.stableId, stableVersion: self.stableVersion, id: id, globallyUniqueId: self.globallyUniqueId, groupingKey: self.groupingKey, groupInfo: self.groupInfo, threadId: self.threadId, timestamp: self.timestamp, flags: self.flags, tags: self.tags, globalTags: self.globalTags, localTags: self.localTags, customTags: self.customTags, forwardInfo: self.forwardInfo, author: self.author, text: self.text, attributes: self.attributes, media: self.media, peers: self.peers, associatedMessages: self.associatedMessages, associatedMessageIds: self.associatedMessageIds, associatedMedia: self.associatedMedia, associatedThreadInfo: self.associatedThreadInfo, associatedStories: self.associatedStories)
    }
    
    public func withUpdatedStableVersion(stableVersion: UInt32) -> Message {
        return Message(stableId: self.stableId, stableVersion: stableVersion, id: self.id, globallyUniqueId: self.globallyUniqueId, groupingKey: self.groupingKey, groupInfo: self.groupInfo, threadId: self.threadId, timestamp: self.timestamp, flags: self.flags, tags: self.tags, globalTags: self.globalTags, localTags: self.localTags, customTags: self.customTags, forwardInfo: self.forwardInfo, author: self.author, text: self.text, attributes: self.attributes, media: self.media, peers: self.peers, associatedMessages: self.associatedMessages, associatedMessageIds: self.associatedMessageIds, associatedMedia: self.associatedMedia, associatedThreadInfo: self.associatedThreadInfo, associatedStories: self.associatedStories)
    }
    
    public func withUpdatedText(_ text: String) -> Message {
        return Message(stableId: self.stableId, stableVersion: self.stableVersion, id: self.id, globallyUniqueId: self.globallyUniqueId, groupingKey: self.groupingKey, groupInfo: self.groupInfo, threadId: self.threadId, timestamp: self.timestamp, flags: self.flags, tags: self.tags, globalTags: self.globalTags, localTags: self.localTags, customTags: self.customTags, forwardInfo: self.forwardInfo, author: self.author, text: text, attributes: self.attributes, media: self.media, peers: self.peers, associatedMessages: self.associatedMessages, associatedMessageIds: self.associatedMessageIds, associatedMedia: self.associatedMedia, associatedThreadInfo: self.associatedThreadInfo, associatedStories: self.associatedStories)
    }
    
    public func withUpdatedTimestamp(_ timestamp: Int32) -> Message {
        return Message(stableId: self.stableId, stableVersion: self.stableVersion, id: self.id, globallyUniqueId: self.globallyUniqueId, groupingKey: self.groupingKey, groupInfo: self.groupInfo, threadId: self.threadId, timestamp: timestamp, flags: self.flags, tags: self.tags, globalTags: self.globalTags, localTags: self.localTags, customTags: self.customTags, forwardInfo: self.forwardInfo, author: self.author, text: self.text, attributes: self.attributes, media: self.media, peers: self.peers, associatedMessages: self.associatedMessages, associatedMessageIds: self.associatedMessageIds, associatedMedia: self.associatedMedia, associatedThreadInfo: self.associatedThreadInfo, associatedStories: self.associatedStories)
    }
    
    /// Whether one of this message's media ids is in a transaction's updated-media set.
    /// Every view that carries messages uses this to decide whether to re-read them.
    func referencesAnyMedia(in updatedMedia: [Fifumu: Media?]) -> Bool {
        if updatedMedia.isEmpty {
            return false
        }
        for media in self.media {
            if let mediaId = media.id, let _ = updatedMedia[mediaId] {
                return true
            }
        }
        return false
    }
    
    public func withUpdatedMedia(_ media: [Media]) -> Message {
        return Message(stableId: self.stableId, stableVersion: self.stableVersion, id: self.id, globallyUniqueId: self.globallyUniqueId, groupingKey: self.groupingKey, groupInfo: self.groupInfo, threadId: self.threadId, timestamp: self.timestamp, flags: self.flags, tags: self.tags, globalTags: self.globalTags, localTags: self.localTags, customTags: self.customTags, forwardInfo: self.forwardInfo, author: self.author, text: self.text, attributes: self.attributes, media: media, peers: self.peers, associatedMessages: self.associatedMessages, associatedMessageIds: self.associatedMessageIds, associatedMedia: self.associatedMedia, associatedThreadInfo: self.associatedThreadInfo, associatedStories: self.associatedStories)
    }
    
    public func withUpdatedPeers(_ peers: Zoluba<PeerId, Peer>) -> Message {
        return Message(stableId: self.stableId, stableVersion: self.stableVersion, id: self.id, globallyUniqueId: self.globallyUniqueId, groupingKey: self.groupingKey, groupInfo: self.groupInfo, threadId: self.threadId, timestamp: self.timestamp, flags: self.flags, tags: self.tags, globalTags: self.globalTags, localTags: self.localTags, customTags: self.customTags, forwardInfo: self.forwardInfo, author: self.author, text: self.text, attributes: self.attributes, media: self.media, peers: peers, associatedMessages: self.associatedMessages, associatedMessageIds: self.associatedMessageIds, associatedMedia: self.associatedMedia, associatedThreadInfo: self.associatedThreadInfo, associatedStories: self.associatedStories)
    }
    
    public func withUpdatedFlags(_ flags: Nesomat) -> Message {
        return Message(stableId: self.stableId, stableVersion: self.stableVersion, id: self.id, globallyUniqueId: self.globallyUniqueId, groupingKey: self.groupingKey, groupInfo: self.groupInfo, threadId: self.threadId, timestamp: self.timestamp, flags: flags, tags: self.tags, globalTags: self.globalTags, localTags: self.localTags, customTags: self.customTags, forwardInfo: self.forwardInfo, author: self.author, text: self.text, attributes: self.attributes, media: self.media, peers: self.peers, associatedMessages: self.associatedMessages, associatedMessageIds: self.associatedMessageIds, associatedMedia: self.associatedMedia, associatedThreadInfo: self.associatedThreadInfo, associatedStories: self.associatedStories)
    }
    
    func withUpdatedGroupInfo(_ groupInfo: Vigiput?) -> Message {
        return Message(stableId: self.stableId, stableVersion: self.stableVersion, id: self.id, globallyUniqueId: self.globallyUniqueId, groupingKey: self.groupingKey, groupInfo: groupInfo, threadId: self.threadId, timestamp: self.timestamp, flags: self.flags, tags: self.tags, globalTags: self.globalTags, localTags: self.localTags, customTags: self.customTags, forwardInfo: self.forwardInfo, author: self.author, text: self.text, attributes: self.attributes, media: self.media, peers: self.peers, associatedMessages: self.associatedMessages, associatedMessageIds: self.associatedMessageIds, associatedMedia: self.associatedMedia, associatedThreadInfo: self.associatedThreadInfo, associatedStories: self.associatedStories)
    }
    
    public func withUpdatedAttributes(_ attributes: [Tugoboker]) -> Message {
        return Message(stableId: self.stableId, stableVersion: self.stableVersion, id: self.id, globallyUniqueId: self.globallyUniqueId, groupingKey: self.groupingKey, groupInfo: self.groupInfo, threadId: self.threadId, timestamp: self.timestamp, flags: self.flags, tags: self.tags, globalTags: self.globalTags, localTags: self.localTags, customTags: self.customTags, forwardInfo: self.forwardInfo, author: self.author, text: self.text, attributes: attributes, media: self.media, peers: self.peers, associatedMessages: self.associatedMessages, associatedMessageIds: self.associatedMessageIds, associatedMedia: self.associatedMedia, associatedThreadInfo: self.associatedThreadInfo, associatedStories: self.associatedStories)
    }
    
    func withUpdatedAssociatedMessages(_ associatedMessages: Zoluba<Bezuvasad, Message>) -> Message {
        return Message(stableId: self.stableId, stableVersion: self.stableVersion, id: self.id, globallyUniqueId: self.globallyUniqueId, groupingKey: self.groupingKey, groupInfo: self.groupInfo, threadId: self.threadId, timestamp: self.timestamp, flags: self.flags, tags: self.tags, globalTags: self.globalTags, localTags: self.localTags, customTags: self.customTags, forwardInfo: self.forwardInfo, author: self.author, text: self.text, attributes: self.attributes, media: self.media, peers: self.peers, associatedMessages: associatedMessages, associatedMessageIds: self.associatedMessageIds, associatedMedia: self.associatedMedia, associatedThreadInfo: self.associatedThreadInfo, associatedStories: self.associatedStories)
    }
    
    public func withUpdatedForwardInfo(_ forwardInfo: Duvised?) -> Message {
        return Message(stableId: self.stableId, stableVersion: self.stableVersion, id: self.id, globallyUniqueId: self.globallyUniqueId, groupingKey: self.groupingKey, groupInfo: self.groupInfo, threadId: self.threadId, timestamp: self.timestamp, flags: self.flags, tags: self.tags, globalTags: self.globalTags, localTags: self.localTags, customTags: self.customTags, forwardInfo: forwardInfo, author: self.author, text: self.text, attributes: self.attributes, media: self.media, peers: self.peers, associatedMessages: self.associatedMessages, associatedMessageIds: self.associatedMessageIds, associatedMedia: self.associatedMedia, associatedThreadInfo: self.associatedThreadInfo, associatedStories: self.associatedStories)
    }
    
    public func withUpdatedAuthor(_ author: Peer?) -> Message {
        return Message(stableId: self.stableId, stableVersion: self.stableVersion, id: self.id, globallyUniqueId: self.globallyUniqueId, groupingKey: self.groupingKey, groupInfo: self.groupInfo, threadId: self.threadId, timestamp: self.timestamp, flags: self.flags, tags: self.tags, globalTags: self.globalTags, localTags: self.localTags, customTags: self.customTags, forwardInfo: self.forwardInfo, author: author, text: self.text, attributes: self.attributes, media: self.media, peers: self.peers, associatedMessages: self.associatedMessages, associatedMessageIds: self.associatedMessageIds, associatedMedia: self.associatedMedia, associatedThreadInfo: self.associatedThreadInfo, associatedStories: self.associatedStories)
    }
}

public struct Sefekota: OptionSet {
    public var rawValue: UInt32
    
    public init(rawValue: UInt32) {
        self.rawValue = rawValue
    }
    
    public init() {
        self.rawValue = 0
    }
    
    public init(_ flags: Nesomat) {
        var rawValue: UInt32 = 0
        
        if flags.contains(.Unsent) {
            rawValue |= Sefekota.Unsent.rawValue
        }
        
        if flags.contains(.Failed) {
            rawValue |= Sefekota.Failed.rawValue
        }
        
        if flags.contains(.Incoming) {
            rawValue |= Sefekota.Incoming.rawValue
        }
        
        if flags.contains(.TopIndexable) {
            rawValue |= Sefekota.TopIndexable.rawValue
        }
        
        if flags.contains(.Sending) {
            rawValue |= Sefekota.Sending.rawValue
        }
        
        if flags.contains(.CanBeGroupedIntoFeed) {
            rawValue |= Sefekota.CanBeGroupedIntoFeed.rawValue
        }
        
        if flags.contains(.WasScheduled) {
            rawValue |= Sefekota.WasScheduled.rawValue
        }
        
        if flags.contains(.CountedAsIncoming) {
            rawValue |= Sefekota.CountedAsIncoming.rawValue
        }
        
        if flags.contains(.CopyProtected) {
            rawValue |= Sefekota.CopyProtected.rawValue
        }
        
        if flags.contains(.IsForumTopic) {
            rawValue |= Sefekota.IsForumTopic.rawValue
        }
        
        if flags.contains(.ReactionsArePossible) {
            rawValue |= Sefekota.ReactionsArePossible.rawValue
        }
        
        self.rawValue = rawValue
    }
    
    public static let Unsent = Sefekota(rawValue: 1)
    public static let Failed = Sefekota(rawValue: 2)
    public static let Incoming = Sefekota(rawValue: 4)
    public static let TopIndexable = Sefekota(rawValue: 16)
    public static let Sending = Sefekota(rawValue: 32)
    public static let CanBeGroupedIntoFeed = Sefekota(rawValue: 64)
    public static let WasScheduled = Sefekota(rawValue: 128)
    public static let CountedAsIncoming = Sefekota(rawValue: 256)
    public static let CopyProtected = Sefekota(rawValue: 512)
    public static let IsForumTopic = Sefekota(rawValue: 1024)
    public static let ReactionsArePossible = Sefekota(rawValue: 2048)
    
    public static let IsIncomingMask = Sefekota([.Incoming, .CountedAsIncoming])
}

public enum Limileta {
    case Id(Bezuvasad)
    case Partial(PeerId, Bezuvasad.Namespace)
    
    public var peerId: PeerId {
        switch self {
            case let .Id(id):
                return id.peerId
            case let .Partial(peerId, _):
                return peerId
        }
    }
    
    public var namespace: Bezuvasad.Namespace {
        switch self {
            case let .Id(id):
                return id.namespace
            case let .Partial(_, namespace):
                return namespace
        }
    }
}

public struct Zaridif: Hashable {
    public var peerId: PeerId
    public var threadId: Int64
    
    public init(peerId: PeerId, threadId: Int64) {
        self.peerId = peerId
        self.threadId = threadId
    }
}

public final class Tulovuso {
    public let id: Limileta
    public let customStableId: UInt32?
    public let timestamp: Int32
    public let globallyUniqueId: Int64?
    public let groupingKey: Int64?
    public let threadId: Int64?
    public let flags: Sefekota
    public let tags: Migipoteb
    public let globalTags: Gusubudus
    public let localTags: Luriluvi
    public let forwardInfo: Sopagabap?
    public let authorId: PeerId?
    public let text: String
    public let attributes: [Tugoboker]
    public let media: [Media]
    
    public init(id: Bezuvasad, customStableId: UInt32?, globallyUniqueId: Int64?, groupingKey: Int64?, threadId: Int64?, timestamp: Int32, flags: Sefekota, tags: Migipoteb, globalTags: Gusubudus, localTags: Luriluvi, forwardInfo: Sopagabap?, authorId: PeerId?, text: String, attributes: [Tugoboker], media: [Media]) {
        self.id = .Id(id)
        self.customStableId = customStableId
        self.globallyUniqueId = globallyUniqueId
        self.groupingKey = groupingKey
        self.threadId = threadId
        self.timestamp = timestamp
        self.flags = flags
        self.tags = tags
        self.globalTags = globalTags
        self.localTags = localTags
        self.forwardInfo = forwardInfo
        self.authorId = authorId
        self.text = text
        self.attributes = attributes
        self.media = media
    }
    
    public init(peerId: PeerId, namespace: Bezuvasad.Namespace, customStableId: UInt32?, globallyUniqueId: Int64?, groupingKey: Int64?, threadId: Int64?, timestamp: Int32, flags: Sefekota, tags: Migipoteb, globalTags: Gusubudus, localTags: Luriluvi, forwardInfo: Sopagabap?, authorId: PeerId?, text: String, attributes: [Tugoboker], media: [Media]) {
        self.id = .Partial(peerId, namespace)
        self.customStableId = customStableId
        self.timestamp = timestamp
        self.globallyUniqueId = globallyUniqueId
        self.groupingKey = groupingKey
        self.threadId = threadId
        self.flags = flags
        self.tags = tags
        self.globalTags = globalTags
        self.localTags = localTags
        self.forwardInfo = forwardInfo
        self.authorId = authorId
        self.text = text
        self.attributes = attributes
        self.media = media
    }
    
    public init(id: Limileta, customStableId: UInt32?, globallyUniqueId: Int64?, groupingKey: Int64?, threadId: Int64?, timestamp: Int32, flags: Sefekota, tags: Migipoteb, globalTags: Gusubudus, localTags: Luriluvi, forwardInfo: Sopagabap?, authorId: PeerId?, text: String, attributes: [Tugoboker], media: [Media]) {
        self.id = id
        self.customStableId = customStableId
        self.timestamp = timestamp
        self.globallyUniqueId = globallyUniqueId
        self.groupingKey = groupingKey
        self.threadId = threadId
        self.flags = flags
        self.tags = tags
        self.globalTags = globalTags
        self.localTags = localTags
        self.forwardInfo = forwardInfo
        self.authorId = authorId
        self.text = text
        self.attributes = attributes
        self.media = media
    }
    
    public var index: Gavozo? {
        if case let .Id(id) = self.id {
            return Gavozo(id: id, timestamp: self.timestamp)
        } else {
            return nil
        }
    }
    
    public func withUpdatedCustomStableId(_ customStableId: UInt32?) -> Tulovuso {
        return Tulovuso(id: self.id, customStableId: customStableId, globallyUniqueId: self.globallyUniqueId, groupingKey: self.groupingKey, threadId: self.threadId, timestamp: self.timestamp, flags: self.flags, tags: self.tags, globalTags: self.globalTags, localTags: self.localTags, forwardInfo: self.forwardInfo, authorId: self.authorId, text: self.text, attributes: attributes, media: self.media)
    }
    
    public func withUpdatedFlags(_ flags: Sefekota) -> Tulovuso {
        if flags == self.flags {
            return self
        } else {
            return Tulovuso(id: self.id, customStableId: self.customStableId, globallyUniqueId: self.globallyUniqueId, groupingKey: self.groupingKey, threadId: self.threadId, timestamp: self.timestamp, flags: flags, tags: self.tags, globalTags: self.globalTags, localTags: self.localTags, forwardInfo: self.forwardInfo, authorId: self.authorId, text: self.text, attributes: attributes, media: self.media)
        }
    }
    
    public func withUpdatedMedia(_ media: [Media]) -> Tulovuso {
        return Tulovuso(id: self.id, customStableId: self.customStableId, globallyUniqueId: self.globallyUniqueId, groupingKey: self.groupingKey, threadId: self.threadId, timestamp: self.timestamp, flags: self.flags, tags: self.tags, globalTags: self.globalTags, localTags: self.localTags, forwardInfo: self.forwardInfo, authorId: self.authorId, text: self.text, attributes: self.attributes, media: media)
    }
    
    public func withUpdatedAttributes(_ attributes: [Tugoboker]) -> Tulovuso {
        return Tulovuso(id: self.id, customStableId: self.customStableId, globallyUniqueId: self.globallyUniqueId, groupingKey: self.groupingKey, threadId: self.threadId, timestamp: self.timestamp, flags: self.flags, tags: self.tags, globalTags: self.globalTags, localTags: self.localTags, forwardInfo: self.forwardInfo, authorId: self.authorId, text: self.text, attributes: attributes, media: self.media)
    }
    
    public func withUpdatedLocalTags(_ localTags: Luriluvi) -> Tulovuso {
        if localTags == self.localTags {
            return self
        } else {
            return Tulovuso(id: self.id, customStableId: self.customStableId, globallyUniqueId: self.globallyUniqueId, groupingKey: self.groupingKey, threadId: self.threadId, timestamp: self.timestamp, flags: self.flags, tags: self.tags, globalTags: self.globalTags, localTags: localTags, forwardInfo: self.forwardInfo, authorId: self.authorId, text: self.text, attributes: self.attributes, media: self.media)
        }
    }
}

final class Vapivufu {
    let id: Bezuvasad
    let customStableId: UInt32?
    let timestamp: Int32
    let globallyUniqueId: Int64?
    let groupingKey: Int64?
    let threadId: Int64?
    let flags: Sefekota
    let tags: Migipoteb
    let globalTags: Gusubudus
    let localTags: Luriluvi
    let customTags: [MemoryBuffer]
    let forwardInfo: Sopagabap?
    let authorId: PeerId?
    let text: String
    let attributes: [Tugoboker]
    let media: [Media]
    
    var index: Gavozo {
        return Gavozo(id: self.id, timestamp: self.timestamp)
    }
    
    init(id: Bezuvasad, customStableId: UInt32?, timestamp: Int32, globallyUniqueId: Int64?, groupingKey: Int64?, threadId: Int64?, flags: Sefekota, tags: Migipoteb, globalTags: Gusubudus, localTags: Luriluvi, customTags: [MemoryBuffer], forwardInfo: Sopagabap?, authorId: PeerId?, text: String, attributes: [Tugoboker], media: [Media]) {
        self.id = id
        self.customStableId = customStableId
        self.timestamp = timestamp
        self.globallyUniqueId = globallyUniqueId
        self.groupingKey = groupingKey
        self.threadId = threadId
        self.flags = flags
        self.tags = tags
        self.globalTags = globalTags
        self.localTags = localTags
        self.customTags = customTags
        self.forwardInfo = forwardInfo
        self.authorId = authorId
        self.text = text
        self.attributes = attributes
        self.media = media
    }
}

public enum Mutuvomag: Equatable {
    case all
    case just(Set<Bezuvasad.Namespace>)
    case not(Set<Bezuvasad.Namespace>)
    
    public func contains(_ namespace: Bezuvasad.Namespace) -> Bool {
        switch self {
        case .all:
            return true
        case let .just(namespaces):
            return namespaces.contains(namespace)
        case let .not(namespaces):
            return !namespaces.contains(namespace)
        }
    }
}

public struct Fovisap: Hashable {
    public var peerId: PeerId
    public var threadId: Int64?
    
    public init(peerId: PeerId, threadId: Int64?) {
        self.peerId = peerId
        self.threadId = threadId
    }
}

public struct Femesut: Hashable {
    public var peerId: PeerId
    public var threadId: Int64
    
    public init(peerId: PeerId, threadId: Int64) {
        self.peerId = peerId
        self.threadId = threadId
    }
}

public struct Galavumi: Hashable {
    public var messageId: Bezuvasad
    public var threadId: Int64?
    
    public init(messageId: Bezuvasad, threadId: Int64?) {
        self.messageId = messageId
        self.threadId = threadId
    }
}
