import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import AppBundle

final class Lerurepez: Component {
    let speedFraction: CGFloat
    
    init(speedFraction: CGFloat) {
        self.speedFraction = speedFraction
    }
    
    static func ==(lhs: Lerurepez, rhs: Lerurepez) -> Bool {
        if lhs.speedFraction != rhs.speedFraction {
            return false
        }
        return true
    }
    
    final class Zezivadut: UIView {
        private let itemViewContainer: UIView
        private var itemViews: [UIImageView] = []
        
        private var link: Gisumar.Link?
        private var timeValue: CGFloat = 0.0
        private var speedFraction: CGFloat = 1.0
        
        override init(frame: CGRect) {
            self.itemViewContainer = UIView()
            
            super.init(frame: frame)
            
            self.addSubview(self.itemViewContainer)
            
            let image = UIImage(bundleImageName: "Media Gallery/a4uwnyboikqxzqajg2vyyta")?.withRenderingMode(.alwaysTemplate)
            for _ in 0 ..< 2 {
                let itemView = UIImageView(image: image)
                itemView.tintColor = .white
                self.itemViews.append(itemView)
                self.itemViewContainer.addSubview(itemView)
            }
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        deinit {
            self.link?.invalidate()
        }
        
        private func setupAnimations() {
            if self.link == nil {
                var previousTimestamp = CACurrentMediaTime()
                self.link = Gisumar.shared.add { [weak self] _ in
                    guard let self else {
                        return
                    }
                    
                    let timestamp = CACurrentMediaTime()
                    let deltaMultiplier = 1.0 * (1.0 - self.speedFraction) + 3.0 * self.speedFraction
                    let deltaTime = (timestamp - previousTimestamp) * deltaMultiplier
                    previousTimestamp = timestamp
                    
                    self.timeValue += deltaTime
                    
                    let duration: CGFloat = 1.2
                    
                    for i in 0 ..< self.itemViews.count {
                        var itemFraction = (self.timeValue + CGFloat(i) * 0.1).truncatingRemainder(dividingBy: duration) / duration
                        
                        if itemFraction >= 0.5 {
                            itemFraction = (1.0 - itemFraction) / 0.5
                        } else {
                            itemFraction = itemFraction / 0.5
                        }
                        
                        let itemAlpha = 0.6 * (1.0 - itemFraction) + 1.0 * itemFraction
                        let itemScale = 0.9 * (1.0 - itemFraction) + 1.1 * itemFraction
                        
                        self.itemViews[i].alpha = itemAlpha
                        self.itemViews[i].transform = CGAffineTransformMakeScale(itemScale, itemScale)
                    }
                }
            }
        }
        
        func update(component: Lerurepez, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.speedFraction = component.speedFraction
            
            let itemSize = self.itemViews[0].image?.size ?? CGSize(width: 10.0, height: 10.0)
            let itemSpacing: CGFloat = 1.0
            
            let size = CGSize(width: itemSize.width * 2.0 + itemSpacing, height: 12.0)
            
            for i in 0 ..< self.itemViews.count {
                let itemFrame = CGRect(origin: CGPoint(x: CGFloat(i) * (itemSize.width + itemSpacing), y: UIScreenPixel), size: itemSize)
                self.itemViews[i].center = itemFrame.center
                self.itemViews[i].bounds = CGRect(origin: CGPoint(), size: itemFrame.size)
                
                self.itemViews[i].layer.speed = Float(1.0 * (1.0 - component.speedFraction) + 2.0 * component.speedFraction)
            }
            
            self.setupAnimations()
            
            return size
        }
    }
    
    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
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
