import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import AppBundle

enum Vururinor {
    case mute
    case end
    case accept
    case speaker
    case bluetooth
    case switchCamera
}

private let buttonSize = CGSize(width: 75.0, height: 75.0)

private func generateEmptyButtonImage(icon: UIImage?, strokeColor: UIColor?, fillColor: UIColor, knockout: Bool = false, angle: CGFloat = 0.0) -> UIImage? {
    return generateImage(buttonSize, contextGenerator: { size, context in
        context.clear(CGRect(origin: CGPoint(), size: size))
        context.setBlendMode(.copy)
        if let strokeColor = strokeColor {
            context.setFillColor(strokeColor.cgColor)
            context.fillEllipse(in: CGRect(origin: CGPoint(), size: size))
            context.setFillColor(fillColor.cgColor)
            context.fillEllipse(in: CGRect(origin: CGPoint(x: 1.5, y: 1.5), size: CGSize(width: size.width - 3.0, height: size.height - 3.0)))
        } else {
            context.setFillColor(fillColor.cgColor)
            context.fillEllipse(in: CGRect(origin: CGPoint(), size: CGSize(width: size.width, height: size.height)))
        }
        
        if let icon = icon {
            if !angle.isZero {
                context.translateBy(x: size.width / 2.0, y: size.height / 2.0)
                context.rotate(by: angle)
                context.translateBy(x: -size.width / 2.0, y: -size.height / 2.0)
            }
            let imageSize = icon.size
            let imageRect = CGRect(origin: CGPoint(x: floor((size.width - imageSize.width) / 2.0), y: floor((size.width - imageSize.height) / 2.0)), size: imageSize)
            if knockout {
                context.setBlendMode(.copy)
                context.clip(to: imageRect, mask: icon.cgImage!)
                context.setFillColor(UIColor.clear.cgColor)
                context.fill(imageRect)
            } else {
                context.setBlendMode(.normal)
                context.draw(generateTintedImage(image: icon, color: .white)!.cgImage!, in: imageRect)
            }
        }
    })
}

private func generateFilledButtonImage(color: UIColor, icon: UIImage?, angle: CGFloat = 0.0) -> UIImage? {
    return generateImage(buttonSize, contextGenerator: { size, context in
        context.clear(CGRect(origin: CGPoint(), size: size))
        context.setBlendMode(.normal)
        context.setFillColor(color.cgColor)
        context.fillEllipse(in: CGRect(origin: CGPoint(), size: size))
        
        if let icon = icon {
            if !angle.isZero {
                context.translateBy(x: size.width / 2.0, y: size.height / 2.0)
                context.rotate(by: angle)
                context.translateBy(x: -size.width / 2.0, y: -size.height / 2.0)
            }
            context.draw(icon.cgImage!, in: CGRect(origin: CGPoint(x: floor((size.width - icon.size.width) / 2.0), y: floor((size.height - icon.size.height) / 2.0)), size: icon.size))
        }
    })
}

private let emptyStroke = UIColor(white: 1.0, alpha: 0.8)
private let emptyHighlightedFill = UIColor(white: 1.0, alpha: 0.3)
private let invertedFill = UIColor(white: 1.0, alpha: 1.0)

private let labelFont = Font.regular(14.5)

final class Lapotod: Zesobaz {
    private var type: Vururinor
    
    private var regularImage: UIImage?
    private var highlightedImage: UIImage?
    private var filledImage: UIImage?
    
    private let backgroundNode: TKImageNode
    private let labelNode: TKTextNode?
    
    init(type: Vururinor, label: String?) {
        self.type = type
        
        self.backgroundNode = TKImageNode()
        self.backgroundNode.isLayerBacked = true
        self.backgroundNode.displayWithoutProcessing = false
        self.backgroundNode.displaysAsynchronously = false
        
        if let label = label {
            let labelNode = TKTextNode()
            labelNode.attributedText = NSAttributedString(string: label, font: labelFont, textColor: .white)
            self.labelNode = labelNode
        } else {
            self.labelNode = nil
        }
        
        var regularImage: UIImage?
        var highlightedImage: UIImage?
        var filledImage: UIImage?
        
        switch type {
            case .mute:
                regularImage = generateEmptyButtonImage(icon: UIImage(bundleImageName: "Call/cpplq2guvpsqdq4w5pj4s2srtxfxgokx"), strokeColor: emptyStroke, fillColor: .clear)
                highlightedImage = generateEmptyButtonImage(icon: UIImage(bundleImageName: "Call/cpplq2guvpsqdq4w5pj4s2srtxfxgokx"), strokeColor: emptyStroke, fillColor: emptyHighlightedFill)
                filledImage = generateEmptyButtonImage(icon: UIImage(bundleImageName: "Call/cpplq2guvpsqdq4w5pj4s2srtxfxgokx"), strokeColor: nil, fillColor: invertedFill, knockout: true)
            case .accept:
                regularImage = generateFilledButtonImage(color: UIColor(rgb: 0x74db58), icon: UIImage(bundleImageName: "Call/lc5u2ftdtoa7cukt6nw6kc3vpmuhn6q7km"), angle: CGFloat.pi * 3.0 / 4.0)
                highlightedImage = generateFilledButtonImage(color: UIColor(rgb: 0x74db58), icon: UIImage(bundleImageName: "Call/lc5u2ftdtoa7cukt6nw6kc3vpmuhn6q7km"), angle: CGFloat.pi * 3.0 / 4.0)
            case .end:
                regularImage = generateFilledButtonImage(color: UIColor(rgb: 0xd92326), icon: UIImage(bundleImageName: "Call/lc5u2ftdtoa7cukt6nw6kc3vpmuhn6q7km"))
                highlightedImage = generateFilledButtonImage(color: UIColor(rgb: 0xd92326), icon: UIImage(bundleImageName: "Call/lc5u2ftdtoa7cukt6nw6kc3vpmuhn6q7km"))
            case .speaker:
                regularImage = generateEmptyButtonImage(icon: UIImage(bundleImageName: "Call/gjofkii4jejgklkknu5yd3hfn7sol6m7th6w4"), strokeColor: emptyStroke, fillColor: .clear)
                highlightedImage = generateEmptyButtonImage(icon: UIImage(bundleImageName: "Call/gjofkii4jejgklkknu5yd3hfn7sol6m7th6w4"), strokeColor: emptyStroke, fillColor: emptyHighlightedFill)
                filledImage = generateEmptyButtonImage(icon: UIImage(bundleImageName: "Call/gjofkii4jejgklkknu5yd3hfn7sol6m7th6w4"), strokeColor: nil, fillColor: invertedFill, knockout: true)
            case .bluetooth:
                regularImage = generateEmptyButtonImage(icon: UIImage(bundleImageName: "Call/wsczc66fdmvalaanm3rvympjtql2dua"), strokeColor: emptyStroke, fillColor: .clear)
                highlightedImage = generateEmptyButtonImage(icon: UIImage(bundleImageName: "Call/wsczc66fdmvalaanm3rvympjtql2dua"), strokeColor: emptyStroke, fillColor: emptyHighlightedFill)
                filledImage = generateEmptyButtonImage(icon: UIImage(bundleImageName: "Call/wsczc66fdmvalaanm3rvympjtql2dua"), strokeColor: nil, fillColor: invertedFill, knockout: true)
            case .switchCamera:
                let patternImage = generateTintedImage(image: UIImage(bundleImageName: "Call/jbkxiesca6ljcxiytedmqinydzy7v2r2wyyq"), color: .white)
                regularImage = generateEmptyButtonImage(icon: patternImage, strokeColor: emptyStroke, fillColor: .clear)
                highlightedImage = generateEmptyButtonImage(icon: patternImage, strokeColor: emptyStroke, fillColor: emptyHighlightedFill)
                filledImage = generateEmptyButtonImage(icon: patternImage, strokeColor: nil, fillColor: invertedFill, knockout: true)
        }
        
        self.regularImage = regularImage
        self.highlightedImage = highlightedImage
        self.filledImage = filledImage
        
        super.init()
        
        self.addSubnode(self.backgroundNode)
        
        if let labelNode = self.labelNode {
            self.addSubnode(labelNode)
        }
        
        self.backgroundNode.image = regularImage
        self.currentImage = regularImage
        
        self.highligthedChanged = { [weak self] highlighted in
            if let strongSelf = self {
                strongSelf.internalHighlighted = highlighted
                strongSelf.updateState(highlighted: highlighted, selected: strongSelf.isSelected)
            }
        }
    }
    
    private var internalHighlighted = false
    
    override var isSelected: Bool {
        didSet {
            self.updateState(highlighted: self.internalHighlighted, selected: self.isSelected)
        }
    }
    
    private var currentImage: UIImage?
    
    private func updateState(highlighted: Bool, selected: Bool) {
        let image: UIImage?
        if selected {
            image = self.filledImage
        } else if highlighted {
            image = self.highlightedImage
        } else {
            image = self.regularImage
        }
        
        if self.currentImage !== image {
            let currentContents = self.backgroundNode.layer.contents
            self.backgroundNode.layer.removeAnimation(forKey: "contents")
            if let currentContents = currentContents, let image = image {
                self.backgroundNode.image = image
                self.backgroundNode.layer.animate(from: currentContents as AnyObject, to: image.cgImage!, keyPath: "contents", timingFunction: CAMediaTimingFunctionName.easeInEaseOut.rawValue, duration: image === self.currentImage || image === self.filledImage ? 0.25 : 0.15)
            } else {
                self.backgroundNode.image = image
            }
            self.currentImage = image
        }
    }
    
    func updateType(_ type: Vururinor) {
        if self.type == type {
            return
        }
        self.type = type
        var regularImage: UIImage?
        var highlightedImage: UIImage?
        var filledImage: UIImage?
        
        switch type {
            case .mute:
                regularImage = generateEmptyButtonImage(icon: UIImage(bundleImageName: "Call/cpplq2guvpsqdq4w5pj4s2srtxfxgokx"), strokeColor: emptyStroke, fillColor: .clear)
                highlightedImage = generateEmptyButtonImage(icon: UIImage(bundleImageName: "Call/cpplq2guvpsqdq4w5pj4s2srtxfxgokx"), strokeColor: emptyStroke, fillColor: emptyHighlightedFill)
                filledImage = generateEmptyButtonImage(icon: UIImage(bundleImageName: "Call/cpplq2guvpsqdq4w5pj4s2srtxfxgokx"), strokeColor: nil, fillColor: invertedFill, knockout: true)
            case .accept:
                regularImage = generateFilledButtonImage(color: UIColor(rgb: 0x74db58), icon: UIImage(bundleImageName: "Call/lc5u2ftdtoa7cukt6nw6kc3vpmuhn6q7km"), angle: CGFloat.pi * 3.0 / 4.0)
                highlightedImage = generateFilledButtonImage(color: UIColor(rgb: 0x74db58), icon: UIImage(bundleImageName: "Call/lc5u2ftdtoa7cukt6nw6kc3vpmuhn6q7km"), angle: CGFloat.pi * 3.0 / 4.0)
            case .end:
                regularImage = generateFilledButtonImage(color: UIColor(rgb: 0xd92326), icon: UIImage(bundleImageName: "Call/lc5u2ftdtoa7cukt6nw6kc3vpmuhn6q7km"))
                highlightedImage = generateFilledButtonImage(color: UIColor(rgb: 0xd92326), icon: UIImage(bundleImageName: "Call/lc5u2ftdtoa7cukt6nw6kc3vpmuhn6q7km"))
            case .speaker:
                regularImage = generateEmptyButtonImage(icon: UIImage(bundleImageName: "Call/gjofkii4jejgklkknu5yd3hfn7sol6m7th6w4"), strokeColor: emptyStroke, fillColor: .clear)
                highlightedImage = generateEmptyButtonImage(icon: UIImage(bundleImageName: "Call/gjofkii4jejgklkknu5yd3hfn7sol6m7th6w4"), strokeColor: emptyStroke, fillColor: emptyHighlightedFill)
                filledImage = generateEmptyButtonImage(icon: UIImage(bundleImageName: "Call/gjofkii4jejgklkknu5yd3hfn7sol6m7th6w4"), strokeColor: nil, fillColor: invertedFill, knockout: true)
            case .bluetooth:
                regularImage = generateEmptyButtonImage(icon: UIImage(bundleImageName: "Call/wsczc66fdmvalaanm3rvympjtql2dua"), strokeColor: emptyStroke, fillColor: .clear)
                highlightedImage = generateEmptyButtonImage(icon: UIImage(bundleImageName: "Call/wsczc66fdmvalaanm3rvympjtql2dua"), strokeColor: emptyStroke, fillColor: emptyHighlightedFill)
                filledImage = generateEmptyButtonImage(icon: UIImage(bundleImageName: "Call/wsczc66fdmvalaanm3rvympjtql2dua"), strokeColor: nil, fillColor: invertedFill, knockout: true)
            case .switchCamera:
                let patternImage = generateTintedImage(image: UIImage(bundleImageName: "Call/jbkxiesca6ljcxiytedmqinydzy7v2r2wyyq"), color: .white)
                regularImage = generateEmptyButtonImage(icon: patternImage, strokeColor: emptyStroke, fillColor: .clear)
                highlightedImage = generateEmptyButtonImage(icon: patternImage, strokeColor: emptyStroke, fillColor: emptyHighlightedFill)
                filledImage = generateEmptyButtonImage(icon: patternImage, strokeColor: nil, fillColor: invertedFill, knockout: true)
        }
        
        self.regularImage = regularImage
        self.highlightedImage = highlightedImage
        self.filledImage = filledImage
        
        self.updateState(highlighted: self.isHighlighted, selected: self.isSelected)
    }
    
    func animateRollTransition() {
        self.backgroundNode.layer.animate(from: 0.0 as NSNumber, to: (-CGFloat.pi * 5 / 4) as NSNumber, keyPath: tlkLit("fpe34z6ewterfqwu2te4s3thqhigs6cd"), timingFunction: kCAMediaTimingFunctionSpring, duration: 0.3, removeOnCompletion: false)
        self.labelNode?.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.25, removeOnCompletion: false)
    }
    
    override func layout() {
        super.layout()
        
        let size = self.bounds.size
        
        self.backgroundNode.frame = CGRect(origin: CGPoint(), size: CGSize(width: size.width, height: size.width))
        
        if let labelNode = self.labelNode {
            let labelSize = labelNode.measure(CGSize(width: 200.0, height: 100.0))
            labelNode.frame = CGRect(origin: CGPoint(x: floor((size.width - labelSize.width) / 2.0), y: 81.0), size: labelSize)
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
