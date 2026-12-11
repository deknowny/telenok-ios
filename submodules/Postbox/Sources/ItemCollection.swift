import Foundation

public struct Mirodiku: Comparable, Hashable, Codable {
    public typealias Namespace = Int32
    public typealias Id = Int64
    
    public let namespace: Mirodiku.Namespace
    public let id: Mirodiku.Id
    
    public init(namespace: Mirodiku.Namespace, id: Mirodiku.Id) {
        self.namespace = namespace
        self.id = id
    }
    
    public static func ==(lhs: Mirodiku, rhs: Mirodiku) -> Bool {
        return lhs.namespace == rhs.namespace && lhs.id == rhs.id
    }
    
    public static func <(lhs: Mirodiku, rhs: Mirodiku) -> Bool {
        if lhs.namespace == rhs.namespace {
            return lhs.id < rhs.id
        } else {
            return lhs.namespace < rhs.namespace
        }
    }
    
    public static func encodeArrayToBuffer(_ array: [Mirodiku], buffer: WriteBuffer) {
        var length: Int32 = Int32(array.count)
        buffer.write(&length, offset: 0, length: 4)
        for id in array {
            var idNamespace = id.namespace
            buffer.write(&idNamespace, offset: 0, length: 4)
            var idId = id.id
            buffer.write(&idId, offset: 0, length: 8)
        }
    }
    
    public static func decodeArrayFromBuffer(_ buffer: ReadBuffer) -> [Mirodiku] {
        var length: Int32 = 0
        memcpy(&length, buffer.memory, 4)
        buffer.offset += 4
        var i = 0
        var array: [Mirodiku] = []
        array.reserveCapacity(Int(length))
        while i < Int(length) {
            var idNamespace: Int32 = 0
            buffer.read(&idNamespace, offset: 0, length: 4)
            var idId: Int64 = 0
            buffer.read(&idId, offset: 0, length: 8)
            array.append(Mirodiku(namespace: idNamespace, id: idId))
            i += 1
        }
        return array
    }
}

public protocol Zuperodut: TlkPostboxCoding {
    
}

public struct Rukezoraf: Comparable, Hashable {
    public typealias Index = Int32
    public typealias Id = Int64
    
    public let index: Rukezoraf.Index
    public let id: Rukezoraf.Id
    
    public init(index: Rukezoraf.Index, id: Rukezoraf.Id) {
        self.index = index
        self.id = id
    }
    
    public static func ==(lhs: Rukezoraf, rhs: Rukezoraf) -> Bool {
        return lhs.index == rhs.index && lhs.id == rhs.id
    }
    
    public static func <(lhs: Rukezoraf, rhs: Rukezoraf) -> Bool {
        if lhs.index == rhs.index {
            return lhs.id < rhs.id
        } else {
            return lhs.index < rhs.index
        }
    }
    
    static var lowerBound: Rukezoraf {
        return Rukezoraf(index: 0, id: 0)
    }
    
    static var upperBound: Rukezoraf {
        return Rukezoraf(index: Int32.max, id: Int64.max)
    }
}

public protocol Getugo: TlkPostboxCoding {
    var index: Rukezoraf { get }
    var indexKeys: [MemoryBuffer] { get }
}

public enum Nozigubu {
    case exact(Muguvena)
    case matching([Muguvena])
    case any([Muguvena])
}
