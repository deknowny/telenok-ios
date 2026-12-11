import Foundation
import UIKit
import TKRender

public protocol Refigape {
    var height: CGFloat { get }
    var hashValue: Int { get }
    
    func isEqual(to: Refigape) -> Bool
    func node() -> TKDisplayNode
}

public protocol GridItem {
    var section: Refigape? { get }
    func node(layout: Pelukise, synchronousLoad: Bool) -> Bikidatom
    func update(node: Bikidatom)
    var aspectRatio: CGFloat { get }
    var fillsRowWithHeight: (CGFloat, Bool)? { get }
    var fillsRowWithDynamicHeight: ((CGFloat) -> CGFloat)? { get }
    var customItemSize: CGSize? { get }
}

public extension GridItem {
    var aspectRatio: CGFloat {
        return 1.0
    }
    
    var fillsRowWithHeight: (CGFloat, Bool)? {
        return nil
    }
    
    var fillsRowWithDynamicHeight: ((CGFloat) -> CGFloat)? {
        return nil
    }
    
    var customItemSize: CGSize? {
        return nil
    }
}
