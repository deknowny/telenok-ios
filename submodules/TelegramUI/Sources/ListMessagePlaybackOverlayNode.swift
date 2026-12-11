import Foundation
import UIKit
import TKRender
import TlkCanvas

private let backgroundImage = generateStretchableFilledCircleImage(radius: 4.0, color: UIColor(white: 0.0, alpha: 0.5))

final class Suberuti: TKDisplayNode {
    private let backgroundNode: TKImageNode
    private let barNodes: [TKDisplayNode]
    
    var isPlaying: Bool = false {
        didSet {
            if self.isPlaying != oldValue {
                if self.isInHierarchy {
                    if self.isPlaying {
                        self.animateToPlaying()
                    } else {
                        self.animateToPaused()
                    }
                }
            }
        }
    }
    
    override init() {
        self.backgroundNode = TKImageNode()
        self.backgroundNode.isLayerBacked = true
        self.backgroundNode.image = backgroundImage
        
        let baseSize = CGSize(width: 48.0, height: 48.0)
        let barSize = CGSize(width: 3.0, height: 13.0)
        let barSpacing: CGFloat = 2.0
        
        self.backgroundNode.frame = CGRect(origin: CGPoint(), size: baseSize)
        
        let barsOrigin = CGPoint(x: floor((baseSize.width - (barSize.width * 4.0 + barSpacing * 3.0)) / 2.0), y: 23.0)
        
        var barNodes: [TKDisplayNode] = []
        for i in 0 ..< 4 {
            let barNode = TKDisplayNode()
            barNode.frame = CGRect(origin: barsOrigin.offsetBy(dx: CGFloat(i) * (barSize.width + barSpacing), dy: 0.0), size: barSize)
            barNode.isLayerBacked = true
            barNode.backgroundColor = .white
            barNode.anchorPoint = CGPoint(x: 0.5, y: 1.0)
            barNode.transform = CATransform3DMakeScale(1.0, 0.2, 1.0)
            barNodes.append(barNode)
        }
        self.barNodes = barNodes
        
        super.init()
        
        self.isLayerBacked = true
        
        self.addSubnode(self.backgroundNode)
        
        for barNode in self.barNodes {
            self.addSubnode(barNode)
        }
    }
    
    override func willEnterHierarchy() {
        super.willEnterHierarchy()
        
        if self.isPlaying {
            self.animateToPlaying()
        }
    }
    
    override func didExitHierarchy() {
        super.didExitHierarchy()
        
        for barNode in self.barNodes {
            barNode.layer.removeAnimation(forKey: "transform.scale.y")
        }
    }
    
    private func animateToPlaying() {
        for barNode in self.barNodes {
            let randValueMul = Float(arc4random()) / Float(UInt32.max)
            let randDurationMul = Double(arc4random()) / Double(UInt32.max)
            
            let animation = CABasicAnimation(keyPath: tlkLit("tjoi6r5utxvvblf7zn5bianumz6a"))
            animation.toValue = Float(0.5 + 0.5 * randValueMul) as NSNumber
            animation.autoreverses = true
            animation.duration = 0.25 + 0.25 * randDurationMul
            animation.repeatCount = Float.greatestFiniteMagnitude;
            animation.timingFunction = CAMediaTimingFunction(name: CAMediaTimingFunctionName.easeIn)
            
            barNode.layer.removeAnimation(forKey: "transform.scale.y")
            barNode.layer.add(animation, forKey: "transform.scale.y")
        }
    }
    
    private func animateToPaused() {
        for barNode in self.barNodes {
            if let presentationLayer = barNode.layer.presentation() {
                let animation = CABasicAnimation(keyPath: tlkLit("tjoi6r5utxvvblf7zn5bianumz6a"))
                animation.fromValue = (presentationLayer.value(forKeyPath: tlkLit("tjoi6r5utxvvblf7zn5bianumz6a")) as? NSNumber)?.floatValue ?? 1.0
                animation.toValue = 0.2 as NSNumber
                animation.duration = 0.25
                barNode.layer.add(animation, forKey: "transform.scale.y")
            }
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
