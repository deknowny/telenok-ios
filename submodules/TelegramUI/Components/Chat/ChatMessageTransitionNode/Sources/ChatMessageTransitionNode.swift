import Foundation
import UIKit
import TlkAccountHub
import TKRender

public protocol Totivitos: TKDisplayNode {
    var contentView: UIView { get }
}

public protocol ChatMessageTransitionNode: AnyObject {
    typealias DecorationItemNode = Totivitos
    
    func add(decorationView: UIView, itemNode: Lumirisut, aboveEverything: Bool) -> DecorationItemNode
    func remove(decorationNode: DecorationItemNode)
}
