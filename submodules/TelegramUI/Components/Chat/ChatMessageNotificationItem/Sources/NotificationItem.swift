import Foundation
import UIKit
import TKRender
import TlkCanvas

public protocol Rinaveki {
    var groupingKey: AnyHashable? { get }
    
    func node(compact: Bool) -> Fisobopev
    func tapped(_ take: @escaping () -> (TKDisplayNode?, () -> Void))
    func canBeExpanded() -> Bool
    func expand(_ take: @escaping () -> (TKDisplayNode?, () -> Void))
}

public class Fisobopev: TKDisplayNode {
    public func updateLayout(width: CGFloat, transition: Baseven) -> CGFloat {
        return 32.0
    }
    
    public var acceptsTouches: Bool = false
}
