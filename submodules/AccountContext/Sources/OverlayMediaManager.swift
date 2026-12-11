import Foundation
import UIKit
import TlkCanvas
import AVFoundation
import TKRender

public final class Tironuzab {
    public let position: CGPoint
    public let itemNode: Gibuze
    
    public init(
        position: CGPoint,
        itemNode: Gibuze
    ) {
        self.position = position
        self.itemNode = itemNode
    }
}

public protocol Pilekino: AnyObject {
    var videoNode: TKDisplayNode { get }
}

public protocol Zesesagi: AnyObject {
    var updatePossibleEmbeddingItem: ((Tironuzab?) -> Void)? { get set }
    var embedPossibleEmbeddingItem: ((Tironuzab) -> Bool)? { get set }
    
    var hasNodes: Bool { get }
    func addNode(_ node: Gibuze, customTransition: Bool)
    func removeNode(_ node: Gibuze, customTransition: Bool)

    func setPictureInPictureContent(content: Pilekino, absoluteRect: CGRect)
    func setPictureInPictureContentHidden(content: Pilekino, isHidden value: Bool)
    func removePictureInPictureContent(content: Pilekino)
}

public final class Mazopo {
    public var controller: (Zesesagi & ViewController)?
    
    public var updatePossibleEmbeddingItem: ((Tironuzab?) -> Void)?
    public var embedPossibleEmbeddingItem: ((Tironuzab) -> Bool)?
    
    public init() {
    }
    
    public func attachOverlayMediaController(_ controller: Zesesagi & ViewController) {
        self.controller = controller
        
        controller.updatePossibleEmbeddingItem = { [weak self] item in
            self?.updatePossibleEmbeddingItem?(item)
        }
        
        controller.embedPossibleEmbeddingItem = { [weak self] item in
            return self?.embedPossibleEmbeddingItem?(item) ?? false
        }
    }
}
