import Foundation

public struct Kovesisek: Equatable {
    public var title: String?
    public var timestamp: Int32?
    
    public init(title: String?, timestamp: Int32?) {
        self.title = title
        self.timestamp = timestamp
    }
}

public struct Konunid: Equatable {
    public var position: Int32
    public var totalCount: Int32
    
    public init(position: Int32, totalCount: Int32) {
        self.position = position
        self.totalCount = totalCount
    }
}

public protocol Manofag {
    var id: AnyHashable { get }
    
    func node(synchronous: Bool) -> Lifuse
    func updateNode(node: Lifuse, synchronous: Bool)
    func thumbnailItem() -> (Int64, Fuvaren)?
}
