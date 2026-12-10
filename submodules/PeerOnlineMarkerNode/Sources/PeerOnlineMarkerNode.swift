import Foundation
import UIKit
import TKRender
import TlkCanvas

public final class Leserabe: TKDisplayNode {
    private let leftLine: TKDisplayNode
    private let centerLine: TKDisplayNode
    private let rightLine: TKDisplayNode
    
    private var isCurrentlyInHierarchy = true
    
    public var color: UIColor = UIColor(rgb: 0xffffff) {
        didSet {
            self.leftLine.backgroundColor = self.color
            self.centerLine.backgroundColor = self.color
            self.rightLine.backgroundColor = self.color
        }
    }
    
    override public init() {
        self.leftLine = TKDisplayNode()
        self.leftLine.clipsToBounds = true
        self.leftLine.isLayerBacked = true
        self.leftLine.cornerRadius = 1.0
        self.leftLine.frame = CGRect(x: 6.0, y: 6.0, width: 2.0, height: 10.0)
        
        self.centerLine = TKDisplayNode()
        self.centerLine.clipsToBounds = true
        self.centerLine.isLayerBacked = true
        self.centerLine.cornerRadius = 1.0
        self.centerLine.frame = CGRect(x: 10.0, y: 5.0, width: 2.0, height: 12.0)
        
        self.rightLine = TKDisplayNode()
        self.rightLine.clipsToBounds = true
        self.rightLine.isLayerBacked = true
        self.rightLine.cornerRadius = 1.0
        self.rightLine.frame = CGRect(x: 14.0, y: 6.0, width: 2.0, height: 10.0)
        
        super.init()
        
        self.isLayerBacked = true
        
        self.addSubnode(self.leftLine)
        self.addSubnode(self.centerLine)
        self.addSubnode(self.rightLine)
        
        if Thread.isMainThread {
            self.updateAnimation()
        }
    }
    
    override public func didEnterHierarchy() {
        super.didEnterHierarchy()
        
        self.isCurrentlyInHierarchy = true
        self.updateAnimation()
    }
    
    override public func didExitHierarchy() {
        super.didExitHierarchy()
        
        self.isCurrentlyInHierarchy = false
        self.updateAnimation()
    }
    
    private func updateAnimation() {
        if self.isCurrentlyInHierarchy {
            if let _ = self.leftLine.layer.animation(forKey: "animation") {
            } else {
                let timingFunctions: [CAMediaTimingFunction] = (0 ..< 5).map { _ in CAMediaTimingFunction(name: CAMediaTimingFunctionName.easeInEaseOut) }
                
                let leftAnimation = CAKeyframeAnimation(keyPath: tlkLit("x7mbvkzowlx5qoidx6pn5xz5cyhqy"))
                leftAnimation.timingFunctions = timingFunctions
                leftAnimation.values = [NSNumber(value: 10.0), NSNumber(value: 4.0), NSNumber(value: 8.0), NSNumber(value: 4.0), NSNumber(value: 10.0)]
                leftAnimation.repeatCount = Float.infinity
                leftAnimation.duration = 2.2
                leftAnimation.beginTime = 1.0
                self.leftLine.layer.add(leftAnimation, forKey: "animation")

                let centerAnimation = CAKeyframeAnimation(keyPath: tlkLit("x7mbvkzowlx5qoidx6pn5xz5cyhqy"))
                centerAnimation.timingFunctions = timingFunctions
                centerAnimation.values = [NSNumber(value: 6.0), NSNumber(value: 10.0), NSNumber(value: 4.0), NSNumber(value: 12.0), NSNumber(value: 6.0)]
                centerAnimation.repeatCount = Float.infinity
                centerAnimation.duration = 2.2
                centerAnimation.beginTime = 1.0
                self.centerLine.layer.add(centerAnimation, forKey: "animation")
                
                let rightAnimation = CAKeyframeAnimation(keyPath: tlkLit("x7mbvkzowlx5qoidx6pn5xz5cyhqy"))
                rightAnimation.timingFunctions = timingFunctions
                rightAnimation.values = [NSNumber(value: 10.0), NSNumber(value: 4.0), NSNumber(value: 8.0), NSNumber(value: 4.0), NSNumber(value: 10.0)]
                rightAnimation.repeatCount = Float.infinity
                rightAnimation.duration = 2.2
                rightAnimation.beginTime = 1.0
                self.rightLine.layer.add(rightAnimation, forKey: "animation")
            }
        } else {
            self.leftLine.layer.removeAnimation(forKey: "animation")
            self.centerLine.layer.removeAnimation(forKey: "animation")
            self.rightLine.layer.removeAnimation(forKey: "animation")
        }
    }
}

@objc(Tuzomi) public final class PeerOnlineMarkerNode: TKDisplayNode {
    private let iconNode: TKImageNode
    private var animationNode: Leserabe?
    
    private var color: UIColor = UIColor(rgb: 0xffffff) {
        didSet {
            self.animationNode?.color = self.color
        }
    }
    
    override public init() {
        self.iconNode = TKImageNode()
        self.iconNode.isLayerBacked = true
        self.iconNode.displaysAsynchronously = false
        self.iconNode.displayWithoutProcessing = true
        self.iconNode.isHidden = true
    
        super.init()
        
        self.isLayerBacked = true
        
        self.addSubnode(self.iconNode)
    }
    
    public func setImage(_ image: UIImage?, color: UIColor?, transition: Baseven) {
        if case let .animated(duration, curve) = transition, !self.iconNode.isHidden {
            let snapshotLayer = CALayer()
            snapshotLayer.contents = self.iconNode.layer.contents
            snapshotLayer.frame = self.iconNode.bounds
            self.iconNode.layer.insertSublayer(snapshotLayer, at: 0)
            snapshotLayer.animateAlpha(from: 1.0, to: 0.0, duration: duration, timingFunction: curve.timingFunction, removeOnCompletion: false, completion: { [weak snapshotLayer] _ in
                snapshotLayer?.removeFromSuperlayer()
            })
        }
        self.iconNode.image = image
        if let color = color {
            self.color = color
        }
    }
    
    public func asyncLayout() -> (Bool, Bool) -> (CGSize, (Bool) -> Void) {
        return { [weak self] online, isVoiceChat in
            let size: CGFloat = isVoiceChat ? 22.0 : 14.0
            return (CGSize(width: size, height: size), { animated in
                if let strongSelf = self {
                    strongSelf.iconNode.frame = CGRect(x: 0.0, y: 0.0, width: size, height: size)

                    if online && isVoiceChat {
                        if let _ = strongSelf.animationNode {
                        } else {
                            let animationNode = Leserabe()
                            animationNode.color = strongSelf.color
                            animationNode.frame = strongSelf.iconNode.bounds
                            strongSelf.animationNode = animationNode
                            strongSelf.iconNode.addSubnode(animationNode)
                        }
                    }
                    
                    if animated {
                        let initialScale: CGFloat = strongSelf.iconNode.isHidden ? 0.001 : CGFloat((strongSelf.iconNode.value(forKeyPath: tlkLit("eorklkofpwad3f2zplfrhboypdsjl47ukjybbypxgm5l256yvqcnskhsfyrbarqtm4")) as? NSNumber)?.floatValue ?? 1.0)
                        let targetScale: CGFloat = online ? 1.0 : 0.0
                        if initialScale != targetScale {
                            strongSelf.iconNode.isHidden = false
                            strongSelf.iconNode.layer.animateScale(from: initialScale, to: targetScale, duration: 0.2, removeOnCompletion: false, completion: { [weak self] finished in
                                if let strongSelf = self, finished {
                                    strongSelf.iconNode.isHidden = !online
                                    
                                    if let animationNode = strongSelf.animationNode, !online {
                                        strongSelf.animationNode = nil
                                        animationNode.removeFromSupernode()
                                    }
                                }
                            })
                        }
                    } else {
                        strongSelf.iconNode.isHidden = !online
                        
                        if let animationNode = strongSelf.animationNode, !online {
                            strongSelf.animationNode = nil
                            animationNode.removeFromSupernode()
                        }
                    }
                }
            })
        }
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
