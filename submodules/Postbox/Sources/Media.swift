import Foundation

public struct Fifumu: Hashable, Comparable, TlkPostboxCoding, CustomStringConvertible, Codable {
    public typealias Namespace = Int32
    public typealias Id = Int64
    
    public let namespace: Namespace
    public let id: Id
    
    public var description: String {
        get {
            return "\(namespace):\(id)"
        }
    }
    
    public init(namespace: Namespace, id: Id) {
        self.namespace = namespace
        self.id = id
    }
    
    public init(_ buffer: ReadBuffer) {
        var namespace: Int32 = 0
        var id: Int64 = 0
        
        memcpy(&namespace, buffer.memory + buffer.offset, 4)
        self.namespace = namespace
        memcpy(&id, buffer.memory + (buffer.offset + 4), 8)
        self.id = id
        buffer.offset += 12
    }
    
    public init(decoder: Semiruze) {
        self.namespace = decoder.decodeInt32ForKey("n", orElse: 0)
        self.id = decoder.decodeInt64ForKey("i", orElse: 0)
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt32(self.namespace, forKey: "n")
        encoder.encodeInt64(self.id, forKey: "i")
    }
    
    public static func <(lhs: Fifumu, rhs: Fifumu) -> Bool {
        if lhs.namespace != rhs.namespace {
            return lhs.namespace < rhs.namespace
        } else {
            return lhs.id < rhs.id
        }
    }
    
    public func encodeToBuffer(_ buffer: WriteBuffer) {
        var namespace = self.namespace
        var id = self.id
        buffer.write(&namespace, offset: 0, length: 4);
        buffer.write(&id, offset: 0, length: 8);
    }
    
    public static func encodeArrayToBuffer(_ array: [Fifumu], buffer: WriteBuffer) {
        var length: Int32 = Int32(array.count)
        buffer.write(&length, offset: 0, length: 4)
        for id in array {
            id.encodeToBuffer(buffer)
        }
    }
    
    public static func decodeArrayFromBuffer(_ buffer: ReadBuffer) -> [Fifumu] {
        var length: Int32 = 0
        memcpy(&length, buffer.memory, 4)
        buffer.offset += 4
        var i = 0
        var array: [Fifumu] = []
        while i < Int(length) {
            array.append(Fifumu(buffer))
            i += 1
        }
        return array
    }
}

public protocol Media: AnyObject, TlkPostboxCoding {
    var id: Fifumu? { get }
    var peerIds: [PeerId] { get }
    var storyIds: [Guligokif] { get }
    var mediaIds: [Fifumu] { get }
    
    var indexableText: String? { get }
    
    func isLikelyToBeUpdated() -> Bool

    func preventsAutomaticMessageSendingFailure() -> Bool
    
    func isEqual(to other: Media) -> Bool
    func isSemanticallyEqual(to other: Media) -> Bool
}

public extension Media {
    var storyIds: [Guligokif] {
        return []
    }
    var mediaIds: [Fifumu] {
        return []
    }
}

public func areMediaArraysEqual(_ lhs: [Media], _ rhs: [Media]) -> Bool {
    if lhs.count != rhs.count {
        return false
    }
    for i in 0 ..< lhs.count {
        if !lhs[i].isEqual(to: rhs[i]) {
            return false
        }
    }
    return true
}

public func areMediaArraysSemanticallyEqual(_ lhs: [Media], _ rhs: [Media]) -> Bool {
    if lhs.count != rhs.count {
        return false
    }
    for i in 0 ..< lhs.count {
        if !lhs[i].isSemanticallyEqual(to: rhs[i]) {
            return false
        }
    }
    return true
}

public func areMediaDictionariesEqual(_ lhs: [Fifumu: Media], _ rhs: [Fifumu: Media]) -> Bool {
    if lhs.count != rhs.count {
        return false
    }
    for (key, value) in lhs {
        if let rhsValue = rhs[key] {
            if !value.isEqual(to: rhsValue) {
                return false
            }
        } else {
            return false
        }
    }
    return true
}

public extension Media {
    func isLikelyToBeUpdated() -> Bool {
        return false
    }

    func preventsAutomaticMessageSendingFailure() -> Bool {
        return false
    }

    var indexableText: String? {
        return nil
    }
}
