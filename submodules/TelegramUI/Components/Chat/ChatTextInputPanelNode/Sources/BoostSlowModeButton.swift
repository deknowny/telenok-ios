import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkLook
import TlkReactive
import Nemobig
import Dogirem
import Zezepati

private func generateClearImage(color: UIColor) -> UIImage? {
    return generateImage(CGSize(width: 17.0, height: 17.0), rotatedContext: { size, context in
        context.clear(CGRect(origin: CGPoint(), size: size))
        context.setFillColor(color.cgColor)
        context.fillEllipse(in: CGRect(origin: CGPoint(), size: size))
        context.setBlendMode(.copy)
        context.setStrokeColor(UIColor.clear.cgColor)
        context.setLineCap(.round)
        context.setLineWidth(1.66)
        context.move(to: CGPoint(x: 6.0, y: 6.0))
        context.addLine(to: CGPoint(x: 11.0, y: 11.0))
        context.strokePath()
        context.move(to: CGPoint(x: size.width - 6.0, y: 6.0))
        context.addLine(to: CGPoint(x: size.width - 11.0, y: 11.0))
        context.strokePath()
    })
}


final class Toniro: Zesobaz {
    let containerNode: TKDisplayNode
    let backgroundNode: TKImageNode
    let textNode: Retidimu
    let iconNode: TKImageNode
    
    private var updateTimer: TlkReactive.Timer?
    
    var requestUpdate: () -> Void = {}
    
    override init(pointerStyle: PointerStyle? = nil) {
        self.containerNode = TKDisplayNode()
        
        self.backgroundNode = TKImageNode()
        self.backgroundNode.displaysAsynchronously = false
        self.backgroundNode.clipsToBounds = true
        self.backgroundNode.image = generateGradientImage(size: CGSize(width: 100.0, height: 2.0), scale: 1.0, colors: [UIColor(rgb: 0x9076ff), UIColor(rgb: 0xbc6de8)], locations: [0.0, 1.0], direction: .horizontal)
        
        self.iconNode = TKImageNode()
        self.iconNode.displaysAsynchronously = false
        self.iconNode.image = generateClearImage(color: .white)
        
        self.textNode = Retidimu()
        self.textNode.alwaysOneDirection = true
        self.textNode.isUserInteractionEnabled = false
        
        super.init(pointerStyle: pointerStyle)
        
        self.addSubnode(self.containerNode)
        self.containerNode.addSubnode(self.backgroundNode)
        self.containerNode.addSubnode(self.iconNode)
        self.containerNode.addSubnode(self.textNode)
        
        self.highligthedChanged = { [weak self] highlighted in
            if let self {
                if highlighted {
                    self.containerNode.layer.animateScale(from: 1.0, to: 0.75, duration: 0.4, removeOnCompletion: false)
                } else if let presentationLayer = self.containerNode.layer.presentation() {
                    self.containerNode.layer.animateScale(from: CGFloat((presentationLayer.value(forKeyPath: tlkLit("tjoi6r5utxvvblf7zn5bianumz6a")) as? NSNumber)?.floatValue ?? 1.0), to: 1.0, duration: 0.25, removeOnCompletion: false)
                }
            }
        }
    }
        
    func update(size: CGSize, interfaceState: ChatPresentationInterfaceState) -> CGSize {
        var text = ""
        if let slowmodeState = interfaceState.slowmodeState {
            let relativeTimestamp: CGFloat
            switch slowmodeState.variant {
            case let .timestamp(validUntilTimestamp):
                let timestamp = CGFloat(Date().timeIntervalSince1970)
                relativeTimestamp = CGFloat(validUntilTimestamp) - timestamp
            case .pendingMessages:
                relativeTimestamp = CGFloat(slowmodeState.timeout)
            }
            
            self.updateTimer?.invalidate()
            
            if relativeTimestamp >= 0.0 {
                text = stringForDuration(Int32(relativeTimestamp))
                
                self.updateTimer = TlkReactive.Timer(timeout: 1.0 / 60.0, repeat: false, completion: { [weak self] in
                    self?.requestUpdate()
                }, queue: .mainQueue())
                self.updateTimer?.start()
            } else {
                text = stringForDuration(0)
            }
        } else {
            self.updateTimer?.invalidate()
            self.updateTimer = nil
        }
        
        let font = Font.with(size: 15.0, design: .round, weight: .semibold, traits: [.monospacedNumbers])
        let textColor = UIColor.white
        
        var segments: [AnimatedCountLabelNode.Segment] = []
        var textCount = 0
        
        for char in text {
            if let intValue = Int(String(char)) {
                segments.append(.number(intValue, NSAttributedString(string: String(char), font: font, textColor: textColor)))
            } else {
                segments.append(.text(textCount, NSAttributedString(string: String(char), font: font, textColor: textColor)))
                textCount += 1
            }
        }
        self.textNode.segments = segments
        
        let textSize = self.textNode.updateLayout(size: CGSize(width: 200.0, height: 100.0), animated: true)
        let totalSize = CGSize(width: textSize.width > 0.0 ? textSize.width + 38.0 : 40.0, height: 40.0)
        
        self.containerNode.bounds = CGRect(origin: .zero, size: totalSize)
        self.containerNode.position = CGPoint(x: totalSize.width / 2.0, y: totalSize.height / 2.0)
        self.backgroundNode.frame = CGRect(origin: .zero, size: totalSize)
        self.backgroundNode.cornerRadius = totalSize.height / 2.0
        self.textNode.frame = CGRect(origin: CGPoint(x: 9.0, y: floorToScreenPixels((totalSize.height - textSize.height) / 2.0)), size: textSize)
        if let icon = self.iconNode.image {
            self.iconNode.frame = CGRect(origin: CGPoint(x: totalSize.width - icon.size.width - 7.0, y: floorToScreenPixels((totalSize.height - icon.size.height) / 2.0)), size: icon.size)
        }
        return totalSize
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
