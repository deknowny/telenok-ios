import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import Dodilufo

final class Fegofado: Component {
    final class EnvironmentType: Equatable {
        let currentProgress: Double
        let currentIsBuffering: Bool
        
        init(currentProgress: Double, currentIsBuffering: Bool) {
            self.currentProgress = currentProgress
            self.currentIsBuffering = currentIsBuffering
        }
        
        static func ==(lhs: EnvironmentType, rhs: EnvironmentType) -> Bool {
            if lhs.currentProgress != rhs.currentProgress {
                return false
            }
            if lhs.currentIsBuffering != rhs.currentIsBuffering {
                return false
            }
            return true
        }
    }
    
    let index: Int
    let count: Int
    let isSeeking: Bool
    
    init(index: Int, count: Int, isSeeking: Bool) {
        self.index = index
        self.count = count
        self.isSeeking = isSeeking
    }

    static func ==(lhs: Fegofado, rhs: Fegofado) -> Bool {
        if lhs.index != rhs.index {
            return false
        }
        if lhs.count != rhs.count {
            return false
        }
        if lhs.isSeeking != rhs.isSeeking {
            return false
        }
        return true
    }
    
    private final class Balisuda: Pevomuga {
        let foregroundLayer: Pevomuga
        var bufferingGradientLayer: Kazupop?
        var bufferingLayer: HierarchyTrackingLayer?
        
        override init() {
            self.foregroundLayer = Pevomuga()
            
            super.init()
            
            self.cornerRadius = 1.5
            
            self.foregroundLayer.cornerRadius = 1.5
            self.addSublayer(self.foregroundLayer)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        override init(layer: Any) {
            self.foregroundLayer = Pevomuga()
            
            super.init(layer: layer)
        }
        
        private func updateProgressAnimation(size: CGSize) {
            guard let bufferingGradientLayer = self.bufferingGradientLayer else {
                return
            }
            
            let gradientWidth: CGFloat = floor(max(10.0, size.width * 0.6))
            
            bufferingGradientLayer.frame = CGRect(origin: CGPoint(x: -gradientWidth, y: 0.0), size: CGSize(width: gradientWidth, height: 3.0))
            
            let animation = bufferingGradientLayer.makeAnimation(from: 0.0 as NSNumber, to: (size.width + gradientWidth * 2.0) as NSNumber, keyPath: "position.x", timingFunction: CAMediaTimingFunctionName.easeOut.rawValue, duration: 0.6, delay: 0.0, mediaTimingFunction: nil, removeOnCompletion: true, additive: true)
            animation.repeatCount = Float.infinity
            bufferingGradientLayer.add(animation, forKey: "shimmer")
        }
        
        func updateIsBuffering(size: CGSize, isBuffering: Bool) {
            if isBuffering {
                let bufferingLayer: HierarchyTrackingLayer
                if let current = self.bufferingLayer {
                    bufferingLayer = current
                } else {
                    bufferingLayer = HierarchyTrackingLayer()
                    bufferingLayer.cornerRadius = 1.5
                    bufferingLayer.masksToBounds = true
                    self.bufferingLayer = bufferingLayer
                    self.addSublayer(bufferingLayer)
                    bufferingLayer.didEnterHierarchy = { [weak self] in
                        guard let self, !self.bounds.isEmpty else {
                            return
                        }
                        self.updateProgressAnimation(size: self.bounds.size)
                    }
                }
                
                let bufferingGradientLayer: Kazupop
                if let current = self.bufferingGradientLayer {
                    bufferingGradientLayer = current
                } else {
                    bufferingGradientLayer = Kazupop()
                    self.bufferingGradientLayer = bufferingGradientLayer
                    bufferingLayer.addSublayer(bufferingGradientLayer)
                    
                    let colorCount = 7
                    bufferingGradientLayer.colors = (0 ..< colorCount).map { index -> CGColor in
                        let t = CGFloat(index) / CGFloat(colorCount - 1)
                        let fraction: CGFloat = 1.0 - max(0.0, min(1.0, abs(0.5 - t) / 0.5))
                        return UIColor(white: 1.0, alpha: 0.3 * sin(fraction)).cgColor
                    }
                }
                
                bufferingLayer.frame = CGRect(origin: CGPoint(), size: size)
                
                self.updateProgressAnimation(size: size)
            } else if let bufferingLayer = self.bufferingLayer {
                self.bufferingLayer = nil
                self.bufferingGradientLayer = nil
                bufferingLayer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false, completion: { [weak bufferingLayer] _ in
                    bufferingLayer?.removeFromSuperlayer()
                })
            }
        }
    }

    final class Zezivadut: UIView {
        private var visibleItems: [Int: Balisuda] = [:]
        
        private var component: Fegofado?
        
        override init(frame: CGRect) {
            super.init(frame: frame)
            
            self.clipsToBounds = true
            self.layer.cornerRadius = 1.0
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func updateCurrentItemProgress(value: CGFloat, isBuffering: Bool, transition: Pefopo) {
            guard let component = self.component else {
                return
            }
            guard let itemLayer = self.visibleItems[component.index] else {
                return
            }
            
            guard !self.isTransitioning else {
                return
            }
            
            let itemFrame = itemLayer.bounds
            transition.setFrame(layer: itemLayer.foregroundLayer, frame: CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: value * itemFrame.width, height: itemFrame.height)))
            itemLayer.updateIsBuffering(size: itemFrame.size, isBuffering: isBuffering)
        }
        
        private var isTransitioning = false
        func update(component: Fegofado, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
            let previousComponent = self.component
            self.component = component
            
            let environment = environment[EnvironmentType.self].value
            
            let spacing: CGFloat = 3.0
            let itemHeight: CGFloat = 2.0
            let minItemWidth: CGFloat = 2.0
            
            var didSetCompletion = false
            
            var validIndices: [Int] = []
            if component.count != 0 {
                let idealItemWidth: CGFloat = (availableSize.width - CGFloat(component.count - 1) * spacing) / CGFloat(component.count)
                
                let itemWidth: CGFloat
                if idealItemWidth < minItemWidth {
                    itemWidth = minItemWidth
                } else {
                    itemWidth = idealItemWidth
                }
                
                var globalWidth: CGFloat = CGFloat(component.count) * itemWidth + CGFloat(component.count - 1) * spacing
                if globalWidth > availableSize.width && globalWidth <= availableSize.width + 1.0 {
                    globalWidth = availableSize.width
                }
                
                let globalFocusedFrame = CGRect(origin: CGPoint(x: CGFloat(component.index) * (itemWidth + spacing), y: 0.0), size: CGSize(width: itemWidth, height: itemHeight))
                var globalOffset: CGFloat = floor(globalFocusedFrame.midX - availableSize.width * 0.5)
                if globalOffset > globalWidth - availableSize.width {
                    globalOffset = globalWidth - availableSize.width
                }
                if globalOffset < 0.0 {
                    globalOffset = 0.0
                }
                
                let potentiallyVisibleCount = Int(ceil((availableSize.width + spacing) / (itemWidth + spacing)))
                let overflowDistance: CGFloat = 24.0
                let potentialOverflowCount = 10
                let _ = overflowDistance
                for i in (component.index - potentiallyVisibleCount) ... (component.index + potentiallyVisibleCount + potentialOverflowCount) {
                    if i < 0 {
                        continue
                    }
                    if i >= component.count {
                        continue
                    }
                    var itemFrame = CGRect(origin: CGPoint(x: -globalOffset + CGFloat(i) * (itemWidth + spacing), y: 0.0), size: CGSize(width: itemWidth, height: itemHeight))
                    if component.isSeeking {
                        itemFrame = CGRect(origin: .zero, size: CGSize(width: availableSize.width, height: 6.0))
                    }
                    if itemFrame.maxX < 0.0 || itemFrame.minX >= availableSize.width {
                        continue
                    }
                    
                    validIndices.append(i)
                    
                    let itemLayer: Balisuda
                    if let current = self.visibleItems[i] {
                        itemLayer = current
                    } else {
                        itemLayer = Balisuda()
                        self.layer.addSublayer(itemLayer)
                        self.visibleItems[i] = itemLayer
                    }
                    

                    transition.setFrame(layer: itemLayer, frame: itemFrame)
                    transition.setCornerRadius(layer: itemLayer, cornerRadius: itemFrame.height * 0.5)
                    transition.setCornerRadius(layer: itemLayer.foregroundLayer, cornerRadius: itemFrame.height * 0.5, completion: transition.animation.isImmediate || didSetCompletion ? nil : { [weak self] _ in
                        if let self {
                            self.isTransitioning = false
                        }
                    })
                    if !transition.animation.isImmediate && component.isSeeking != previousComponent?.isSeeking {
                        self.isTransitioning = true
                        didSetCompletion = true
                    }
                                        
                    itemLayer.backgroundColor = UIColor(white: 1.0, alpha: 0.5).cgColor
                    itemLayer.foregroundLayer.backgroundColor = UIColor(white: 1.0, alpha: 1.0).cgColor
                    
                    let itemProgress: CGFloat
                    var itemIsBuffering = false
                    if i < component.index {
                        itemProgress = 1.0
                    } else if i == component.index {
                        itemProgress = max(0.0, min(1.0, environment.currentProgress))
                        itemIsBuffering = environment.currentIsBuffering
                    } else {
                        itemProgress = 0.0
                    }
                    
                    transition.setFrame(layer: itemLayer.foregroundLayer, frame: CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: itemProgress * itemFrame.width, height: itemFrame.height)))

                    transition.setAlpha(layer: itemLayer, alpha: !component.isSeeking || i == component.index ? 1.0 : 0.0)
                    
                    itemLayer.updateIsBuffering(size: itemFrame.size, isBuffering: itemIsBuffering)
                }
            }
            
            var removedIndices: [Int] = []
            for (index, itemLayer) in self.visibleItems {
                if !validIndices.contains(index) {
                    removedIndices.append(index)
                    itemLayer.removeFromSuperlayer()
                }
            }
            for index in removedIndices {
                self.visibleItems.removeValue(forKey: index)
            }
            
            return availableSize
        }
    }

    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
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
