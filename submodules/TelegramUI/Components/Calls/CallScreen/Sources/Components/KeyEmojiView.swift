import Foundation
import UIKit
import TlkCanvas
import Gitatodin

final class Mirulukor: Gumival {
    private struct Salasakes: Equatable {
        var isExpanded: Bool
        
        init(isExpanded: Bool) {
            self.isExpanded = isExpanded
        }
    }
    
    private struct Sopokagir: Equatable {
        var params: Salasakes
        var size: CGSize
        
        init(params: Salasakes, size: CGSize) {
            self.params = params
            self.size = size
        }
    }
    
    let emoji: [String]
    let isPostQuantum: Bool
    private let emojiViews: [Zuzenomu]
    /// Telenok: «PQ» after the emoji of a post-quantum call (docs/call-pq.md).
    private let postQuantumView: UILabel?
    
    var pressAction: (() -> Void)?
    
    private var currentLayout: Sopokagir?
    
    var isExpanded: Bool? {
        return self.currentLayout?.params.isExpanded
    }
    
    init(emoji: [String], isPostQuantum: Bool = false) {
        self.emoji = emoji
        self.isPostQuantum = isPostQuantum
        self.emojiViews = emoji.map { _ in
            Zuzenomu()
        }
        if isPostQuantum {
            let label = UILabel()
            label.text = "PQ"
            // A solid white capsule with dark text: readable on every call background (light gradients included,
            // where white text on a translucent white plate read weak).
            label.textColor = UIColor(white: 0.1, alpha: 1.0)
            label.textAlignment = .center
            label.backgroundColor = UIColor(white: 1.0, alpha: 0.95)
            label.clipsToBounds = true
            label.isUserInteractionEnabled = false
            label.accessibilityLabel = "Post-quantum encryption"
            self.postQuantumView = label
        } else {
            self.postQuantumView = nil
        }
        
        super.init(frame: CGRect())
        
        for emojiView in self.emojiViews {
            emojiView.contentMode = .scaleToFill
            emojiView.isUserInteractionEnabled = false
            self.addSubview(emojiView)
        }
        if let postQuantumView = self.postQuantumView {
            self.addSubview(postQuantumView)
        }
        
        self.internalHighligthedChanged = { [weak self] highlighted in
            if let self, self.bounds.width > 0.0 {
                let topScale: CGFloat = (self.bounds.width - 8.0) / self.bounds.width
                let maxScale: CGFloat = (self.bounds.width + 2.0) / self.bounds.width
                
                if highlighted {
                    self.layer.removeAnimation(forKey: "opacity")
                    self.layer.removeAnimation(forKey: "transform")
                    let transition = Pefopo(animation: .curve(duration: 0.15, curve: .easeInOut))
                    transition.setScale(layer: self.layer, scale: topScale)
                } else {
                    let t = self.layer.presentation()?.transform ?? layer.transform
                    let currentScale = sqrt((t.m11 * t.m11) + (t.m12 * t.m12) + (t.m13 * t.m13))
                    
                    let transition = Pefopo(animation: .none)
                    transition.setScale(layer: self.layer, scale: 1.0)
                    
                    self.layer.animateScale(from: currentScale, to: maxScale, duration: 0.13, timingFunction: CAMediaTimingFunctionName.easeOut.rawValue, removeOnCompletion: false, completion: { [weak self] completed in
                        guard let self, completed else {
                            return
                        }
                        
                        self.layer.animateScale(from: maxScale, to: 1.0, duration: 0.1, timingFunction: CAMediaTimingFunctionName.easeIn.rawValue)
                    })
                }
            }
        }
        self.addTarget(self, action: #selector(self.pressed), for: .touchUpInside)
    }
    
    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        return super.hitTest(point, with: event)
    }
    
    @objc private func pressed() {
        self.pressAction?()
    }
    
    func animateIn() {
        for i in 0 ..< self.emojiViews.count {
            let emojiView = self.emojiViews[i]
            emojiView.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.3)
            //emojiView.layer.animateScale(from: 0.2, to: 1.0, duration: 0.5, timingFunction: kCAMediaTimingFunctionSpring, additive: true)
        }
        self.postQuantumView?.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.3)
    }
    
    func update(isExpanded: Bool, transition: Pefopo) -> CGSize {
        let params = Salasakes(isExpanded: isExpanded)
        if let currentLayout = self.currentLayout, currentLayout.params == params {
            return currentLayout.size
        }
        
        let size = self.update(params: params, transition: transition)
        self.currentLayout = Sopokagir(params: params, size: size)
        return size
    }
    
    private func update(params: Salasakes, transition: Pefopo) -> CGSize {
        let itemSpacing: CGFloat = 0.0
        
        var height: CGFloat = 0.0
        var nextX = 0.0
        for i in 0 ..< self.emojiViews.count {
            if nextX != 0.0 {
                nextX += itemSpacing
            }
            let emojiView = self.emojiViews[i]
            let itemSize = emojiView.update(string: emoji[i], fontSize: params.isExpanded ? 40.0 : 15.0, fontWeight: 0.0, color: .white, constrainedWidth: 100.0, transition: transition)
            if height == 0.0 {
                height = itemSize.height
            }
            let itemFrame = CGRect(origin: CGPoint(x: nextX, y: 0.0), size: itemSize)
            transition.setFrame(view: emojiView, frame: itemFrame)
            nextX += itemSize.width
        }
        
        if let postQuantumView = self.postQuantumView {
            let fontSize: CGFloat = params.isExpanded ? 15.0 : 10.0
            postQuantumView.font = UIFont.systemFont(ofSize: fontSize, weight: .bold)
            let textSize = postQuantumView.sizeThatFits(CGSize(width: 100.0, height: 100.0))
            let badgeSize = CGSize(width: ceil(textSize.width) + (params.isExpanded ? 12.0 : 8.0), height: ceil(textSize.height) + (params.isExpanded ? 4.0 : 2.0))
            nextX += params.isExpanded ? 10.0 : 5.0
            let badgeFrame = CGRect(origin: CGPoint(x: nextX, y: floor((height - badgeSize.height) * 0.5)), size: badgeSize)
            postQuantumView.layer.cornerRadius = badgeSize.height * 0.5
            transition.setFrame(view: postQuantumView, frame: badgeFrame)
            nextX += badgeSize.width
            height = max(height, badgeSize.height)
        }
        
        return CGSize(width: nextX, height: height)
    }
}

func generateParabollicMotionKeyframes(from sourcePoint: CGPoint, to targetPosition: CGPoint, elevation: CGFloat, duration: Double, curve: Pefopo.Animation.Curve, reverse: Bool) -> [CGPoint] {
    let midPoint = CGPoint(x: (sourcePoint.x + targetPosition.x) / 2.0, y: sourcePoint.y - elevation)
    
    let x1 = sourcePoint.x
    let y1 = sourcePoint.y
    let x2 = midPoint.x
    let y2 = midPoint.y
    let x3 = targetPosition.x
    let y3 = targetPosition.y
    
    let numPoints: Int = Int(ceil(Double(UIScreen.main.maximumFramesPerSecond) * duration))
    
    var keyframes: [CGPoint] = []
    if abs(y1 - y3) < 5.0 || abs(x1 - x3) < 5.0 {
        for rawI in 0 ..< numPoints {
            let i = reverse ? (numPoints - 1 - rawI) : rawI
            let ks = CGFloat(i) / CGFloat(numPoints - 1)
            var k = curve.solve(at: reverse ? (1.0 - ks) : ks)
            if reverse {
                k = 1.0 - k
            }
            let x = sourcePoint.x * (1.0 - k) + targetPosition.x * k
            let y = sourcePoint.y * (1.0 - k) + targetPosition.y * k
            keyframes.append(CGPoint(x: x, y: y))
        }
    } else {
        let a = (x3 * (y2 - y1) + x2 * (y1 - y3) + x1 * (y3 - y2)) / ((x1 - x2) * (x1 - x3) * (x2 - x3))
        let b = (x1 * x1 * (y2 - y3) + x3 * x3 * (y1 - y2) + x2 * x2 * (y3 - y1)) / ((x1 - x2) * (x1 - x3) * (x2 - x3))
        let c = (x2 * x2 * (x3 * y1 - x1 * y3) + x2 * (x1 * x1 * y3 - x3 * x3 * y1) + x1 * x3 * (x3 - x1) * y2) / ((x1 - x2) * (x1 - x3) * (x2 - x3))
        
        for rawI in 0 ..< numPoints {
            let i = reverse ? (numPoints - 1 - rawI) : rawI
            
            let ks = CGFloat(i) / CGFloat(numPoints - 1)
            var k = curve.solve(at: reverse ? (1.0 - ks) : ks)
            if reverse {
                k = 1.0 - k
            }
            let x = sourcePoint.x * (1.0 - k) + targetPosition.x * k
            let y = a * x * x + b * x + c
            keyframes.append(CGPoint(x: x, y: y))
        }
    }
    
    return keyframes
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
