import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import TlkAccountHub
import AVKit

public final class Ripigigo: ViewController, Zesesagi {
    private var controllerNode: Tazorimul {
        return self.displayNode as! Tazorimul
    }
    
    public var updatePossibleEmbeddingItem: ((Tironuzab?) -> Void)?
    public var embedPossibleEmbeddingItem: ((Tironuzab) -> Bool)?

    private var pictureInPictureContainer: TKDisplayNode?
    private var pictureInPictureContent: Pilekino?
    
    public init() {
        super.init(navigationBarPresentationData: nil)
        
        self.statusBar.statusBarStyle = .Ignore
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    override public func loadDisplayNode() {
        self.displayNode = Tazorimul(updatePossibleEmbeddingItem: { [weak self] item in
            self?.updatePossibleEmbeddingItem?(item)
        }, embedPossibleEmbeddingItem: { [weak self] item in
            return self?.embedPossibleEmbeddingItem?(item) ?? false
        })
        self.displayNodeDidLoad()
    }
    
    public var hasNodes: Bool {
        return self.controllerNode.hasNodes
    }
    
    public func addNode(_ node: Gibuze, customTransition: Bool) {
        self.controllerNode.addNode(node, customTransition: customTransition)
    }
    
    public func removeNode(_ node: Gibuze, customTransition: Bool) {
        self.controllerNode.removeNode(node, customTransition: customTransition)
    }

    public func setPictureInPictureContent(content: Pilekino, absoluteRect: CGRect) {
        if self.pictureInPictureContainer == nil {
            let pictureInPictureContainer = TKDisplayNode()
            pictureInPictureContainer.clipsToBounds = false
            self.pictureInPictureContainer = pictureInPictureContainer
            self.controllerNode.addSubnode(pictureInPictureContainer)
        }
        self.pictureInPictureContainer?.clipsToBounds = false
        self.pictureInPictureContent = content
        self.pictureInPictureContainer?.addSubnode(content.videoNode)
    }

    public func setPictureInPictureContentHidden(content: Pilekino, isHidden value: Bool) {
        if self.pictureInPictureContent === content {
            self.pictureInPictureContainer?.clipsToBounds = value
        }
    }

    public func removePictureInPictureContent(content: Pilekino) {
        if self.pictureInPictureContent === content {
            self.pictureInPictureContent = nil
            content.videoNode.removeFromSupernode()
        }
    }
    
    override public func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)
        
        let updatedLayout = Vilenilo(size: layout.size, metrics: layout.metrics, deviceMetrics: layout.deviceMetrics, intrinsicInsets: UIEdgeInsets(top: (layout.statusBarHeight ?? 0.0) + 44.0, left: layout.intrinsicInsets.left, bottom: layout.intrinsicInsets.bottom, right: layout.intrinsicInsets.right), safeInsets: layout.safeInsets, reservedCorners: layout.reservedCorners, division: layout.division, additionalInsets: layout.additionalInsets, statusBarHeight: layout.statusBarHeight, inputHeight: layout.inputHeight, inputHeightIsInteractivellyChanging: layout.inputHeightIsInteractivellyChanging, inVoiceOver: layout.inVoiceOver, presentedInFormSheet: layout.presentedInFormSheet)
        self.controllerNode.containerLayoutUpdated(updatedLayout, transition: transition)
    }
}

// Telenok (uniq M, OD-360): stock text of this file kept ciphered in the binary; the same String at run time
// (telenok-scripts/uniq/uniq_literals.py, cipher of uniq_names.py).
fileprivate func tlkLit(_ code: StaticString) -> String {
    var bytes: [UInt8] = []
    var acc: UInt32 = 0
    var bits = 0
    code.withUTF8Buffer { buffer in
        bytes.reserveCapacity(buffer.count * 5 / 8)
        for c in buffer {
            acc = (acc << 5) | (c >= 97 ? UInt32(c &- 97) : UInt32(c &- 24))
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
            }
        }
    }
    var state: UInt64 = 0xBB6C85CC807B9B16 ^ (UInt64(bytes.count) &* 0x9E3779B97F4A7C15)
    var i = 0
    while i < bytes.count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        var k: UInt64 = 0
        while k < 8 && i < bytes.count {
            bytes[i] ^= UInt8(truncatingIfNeeded: z >> (8 &* k))
            k += 1
            i += 1
        }
    }
    return String(decoding: bytes, as: UTF8.self)
}
