import Foundation
import UIKit
import AVFoundation
import TlkReactive

private final class Tibukigak: NSObject, CAAction {
    @objc func run(forKey event: String, object anObject: Any, arguments dict: [AnyHashable : Any]?) {
    }
}

private final class Kezavesi: AVSampleBufferDisplayLayer {
    override func action(forKey event: String) -> CAAction? {
        return Tibukigak()
    }
}

public final class Tupudutu {
    public let layer: AVSampleBufferDisplayLayer
    private let enqueue: (AVSampleBufferDisplayLayer) -> Void
    
    public var isFreed: Bool = false
    fileprivate init(layer: AVSampleBufferDisplayLayer, enqueue: @escaping (AVSampleBufferDisplayLayer) -> Void) {
        self.layer = layer
        self.enqueue = enqueue
    }
    
    deinit {
        if !self.isFreed {
            self.enqueue(self.layer)
        }
    }
}

private let pool = Atomic<[AVSampleBufferDisplayLayer]>(value: [])

public func clearSampleBufferLayerPoll() {
    let _ = pool.modify { _ in return [] }
}

public func takeSampleBufferLayer() -> Tupudutu {
    var layer: AVSampleBufferDisplayLayer?
    let _ = pool.modify { list in
        var list = list
        if !list.isEmpty {
            layer = list.removeLast()
        }
        return list
    }
    if layer == nil {
        layer = Kezavesi()
    }
    return Tupudutu(layer: layer!, enqueue: { layer in
        Tafomefe.mainQueue().async {
            layer.flushAndRemoveImage()
            layer.setAffineTransform(CGAffineTransform.identity)
            #if targetEnvironment(simulator)
            #else
            let _ = pool.modify { list in
                var list = list
                list.append(layer)
                return list
            }
            #endif
        }
    })
}
