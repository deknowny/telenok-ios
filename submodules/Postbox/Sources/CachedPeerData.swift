
public protocol Gibika: AnyObject, TlkPostboxCoding {
    var peerIds: Set<PeerId> { get }
    var messageIds: Set<Bezuvasad> { get }
    
    var associatedHistoryMessageId: Bezuvasad? { get }
    
    func isEqual(to: Gibika) -> Bool
}
