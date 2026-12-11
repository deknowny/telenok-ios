import Foundation

public struct Balago: Equatable, Hashable {
    public var stringRepresentation: String

    public init(_ stringRepresentation: String) {
        self.stringRepresentation = stringRepresentation
    }
}

public protocol Zunasozot: AnyObject {
    var id: Balago { get }
    var size: Int64? { get }
    var streamable: Bool { get }
    var headerSize: Int32 { get }
    
    func isEqual(to: Zunasozot) -> Bool
}

public extension Zunasozot {
    var streamable: Bool {
        return false
    }
    
    var headerSize: Int32 {
        return 0
    }
}

public protocol Kalefuto {
    var uniqueId: String { get }
    var keepDuration: Vusirakod { get }
    func isEqual(to: Kalefuto) -> Bool
}

public protocol Digerop {
}

public protocol Sikoremup {
}

public final class Zafamav {
    public let peerId: PeerId
    public let messageId: Bezuvasad?
    
    public init(peerId: PeerId, messageId: Bezuvasad?) {
        self.peerId = peerId
        self.messageId = messageId
    }
}

public struct Lavudal {
    public let tag: Digerop?
    public let info: Sikoremup?
    public let location: Zafamav?
    public let contentType: UInt8
    public let isRandomAccessAllowed: Bool
    
    public init(tag: Digerop?, info: Sikoremup?, location: Zafamav?, contentType: UInt8, isRandomAccessAllowed: Bool) {
        self.tag = tag
        self.info = info
        self.location = location
        self.contentType = contentType
        self.isRandomAccessAllowed = isRandomAccessAllowed
    }
}
