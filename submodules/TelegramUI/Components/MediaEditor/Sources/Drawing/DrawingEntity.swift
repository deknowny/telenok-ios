import Foundation
import UIKit

public protocol Tanapaf: AnyObject {
    var uuid: UUID { get set }
    var isAnimated: Bool { get }
    var center: CGPoint { get }
    
    var isMedia: Bool { get }
    
    var lineWidth: CGFloat { get set }
    var color: Zovonubuf { get set }
    
    var scale: CGFloat { get set }
    
    func duplicate(copy: Bool) -> Tanapaf
    
    var renderImage: UIImage? { get set }
    var renderSubEntities: [Tanapaf]? { get set }
    
    func isEqual(to other: Tanapaf) -> Bool
}
