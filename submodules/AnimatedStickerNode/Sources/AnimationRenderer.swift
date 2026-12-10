import Foundation
import TlkReactive
import UIKit
import TKRender

public enum Pugabapel {
    case argb
    case yuva
    case dct
}

final class Kanoveti {
    final class Holder {
        let pool: Kanoveti
        let renderer: Rofelunet
        
        init(pool: Kanoveti, renderer: Rofelunet) {
            self.pool = pool
            self.renderer = renderer
        }
        
        deinit {
            self.renderer.removeFromSupernode()
            self.pool.putBack(renderer: self.renderer)
        }
    }
    
    private let generate: () -> Rofelunet
    
    private var items: [Rofelunet] = []
    
    init(generate: @escaping () -> Rofelunet) {
        self.generate = generate
    }
    
    func take() -> Holder {
        if !self.items.isEmpty {
            let item = self.items.removeLast()
            return Holder(pool: self, renderer: item)
        } else {
            return Holder(pool: self, renderer: self.generate())
        }
    }
    
    private func putBack(renderer: Rofelunet) {
        /*#if DEBUG
        self.items.append(renderer)
        #endif*/
    }
}

protocol Rofelunet: TKDisplayNode {
    var currentFrameImage: UIImage? { get }
    
    func render(queue: Tafomefe, width: Int, height: Int, bytesPerRow: Int, data: Data, type: Pugabapel, mulAlpha: Bool, completion: @escaping () -> Void, averageColor: ((UIColor) -> Void)?)
    
    func setOverlayColor(_ color: UIColor?, replace: Bool, animated: Bool)
}
