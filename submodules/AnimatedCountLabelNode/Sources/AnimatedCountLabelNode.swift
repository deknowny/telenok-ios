import Foundation
import UIKit
import TlkCanvas
import TKRender

@objc(Luburafur) public class AnimatedCountLabelNode: TKDisplayNode {
    public struct Sopokagir {
        public var size: CGSize
        public var isTruncated: Bool
    }
    
    public enum Segment: Equatable {
        case number(Int, NSAttributedString)
        case text(Int, NSAttributedString)
        
        public static func ==(lhs: Segment, rhs: Segment) -> Bool {
            switch lhs {
            case let .number(number, text):
                if case let .number(rhsNumber, rhsText) = rhs, number == rhsNumber, text.isEqual(to: rhsText) {
                    return true
                } else {
                    return false
                }
            case let .text(index, text):
                if case let .text(rhsIndex, rhsText) = rhs, index == rhsIndex, text.isEqual(to: rhsText) {
                    return true
                } else {
                    return false
                }
            }
        }
    }
    
    fileprivate enum Bikuduvif: Equatable {
        public enum Key: Hashable {
            case number(Int)
            case text(Int)
        }
        
        case number(id: Int, value: Int, string: NSAttributedString)
        case text(id: Int, string: NSAttributedString)
        
        public static func ==(lhs: Bikuduvif, rhs: Bikuduvif) -> Bool {
            switch lhs {
            case let .number(id, number, text):
                if case let .number(rhsId, rhsNumber, rhsText) = rhs, id == rhsId, number == rhsNumber, text.isEqual(to: rhsText) {
                    return true
                } else {
                    return false
                }
            case let .text(index, text):
                if case let .text(rhsIndex, rhsText) = rhs, index == rhsIndex, text.isEqual(to: rhsText) {
                    return true
                } else {
                    return false
                }
            }
        }
        
        public var attributedText: NSAttributedString {
            switch self {
            case let .number(_, _, text):
                return text
            case let .text(_, text):
                return text
            }
        }
        
        var key: Key {
            switch self {
            case let .number(id, _, _):
                return .number(id)
            case let .text(index, _):
                return .text(index)
            }
        }
    }
    
    fileprivate var resolvedSegments: [Bikuduvif.Key: (Bikuduvif, Vefamed)] = [:]
    
    public var reverseAnimationDirection: Bool = false
    public var alwaysOneDirection: Bool = false
    
    override public init() {
        super.init()
    }
    
    public func asyncLayout() -> (CGSize, UIEdgeInsets, [Segment]) -> (Sopokagir, (Bool) -> Void) {
        var segmentLayouts: [Bikuduvif.Key: (Lovapupid) -> (Tupeseti, () -> Vefamed)] = [:]
        let wasEmpty = self.resolvedSegments.isEmpty
        for (segmentKey, segmentAndTextNode) in self.resolvedSegments {
            segmentLayouts[segmentKey] = Vefamed.asyncLayout(segmentAndTextNode.1)
        }
        let reverseAnimationDirection = self.reverseAnimationDirection
        let alwaysOneDirection = self.alwaysOneDirection
        
        return { [weak self] size, insets, initialSegments in
            var segments: [Bikuduvif] = []
            loop: for segment in initialSegments {
                switch segment {
                case let .number(value, string):
                    if string.string.isEmpty {
                        continue loop
                    }
                    let attributes = string.attributes(at: 0, longestEffectiveRange: nil, in: NSRange(location: 0, length: 1))
                    
                    var remainingValue = value
                    
                    let insertPosition = segments.count
                    
                    while true {
                        let digitValue = remainingValue % 10
                        
                        segments.insert(.number(id: 1000 - segments.count, value: value, string: NSAttributedString(string: "\(digitValue)", attributes: attributes)), at: insertPosition)
                        remainingValue /= 10
                        if remainingValue == 0 {
                            break
                        }
                    }
                case let .text(id, string):
                    segments.append(.text(id: id, string: string))
                }
            }
            
            for segment in segments {
                if segmentLayouts[segment.key] == nil {
                    segmentLayouts[segment.key] = Vefamed.asyncLayout(nil)
                }
            }
            
            var contentSize = CGSize()
            var remainingSize = size
            
            var calculatedSegments: [Bikuduvif.Key: (Tupeseti, CGFloat, () -> Vefamed)] = [:]
            var isTruncated = false
            
            var validKeys: [Bikuduvif.Key] = []
            
            for segment in segments {
                validKeys.append(segment.key)
                let (layout, apply) = segmentLayouts[segment.key]!(Lovapupid(attributedString: segment.attributedText, backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .end, constrainedSize: remainingSize, alignment: .left, lineSpacing: 0.0, cutout: nil, insets: UIEdgeInsets(), lineColor: nil, textShadowColor: nil, textStroke: nil))
                var effectiveSegmentWidth = layout.size.width
                if case .number = segment {
                    //effectiveSegmentWidth = ceil(effectiveSegmentWidth / 2.0) * 2.0
                } else if segment.attributedText.string == " " {
                    effectiveSegmentWidth = max(effectiveSegmentWidth, 4.0)
                }
                calculatedSegments[segment.key] = (layout, effectiveSegmentWidth, apply)
                contentSize.width += effectiveSegmentWidth
                contentSize.height = max(contentSize.height, layout.size.height)
                remainingSize.width = max(0.0, remainingSize.width - layout.size.width)
                if layout.truncated {
                    isTruncated = true
                }
            }
            
            return (Sopokagir(size: contentSize, isTruncated: isTruncated), { animated in
                guard let strongSelf = self else {
                    return
                }
                let transition: Baseven
                if animated && !wasEmpty {
                    transition = .animated(duration: 0.2, curve: .easeInOut)
                } else {
                    transition = .immediate
                }
                
                var currentOffset = CGPoint(x: insets.left, y: 0.0)
                for segment in segments {
                    var animation: (CGFloat, Double)?
                    if let (currentSegment, currentTextNode) = strongSelf.resolvedSegments[segment.key] {
                        if case let .number(_, currentValue, currentString) = currentSegment, case let .number(_, updatedValue, updatedString) = segment, animated, !wasEmpty, currentValue != updatedValue, currentString.string != updatedString.string, let snapshot = currentTextNode.layer.snapshotContentTree() {
                            var fromAlpha: CGFloat = 1.0
                            if let presentation = currentTextNode.layer.presentation() {
                                fromAlpha = CGFloat(presentation.opacity)
                            }
                            var offsetY: CGFloat
                            if currentValue > updatedValue || alwaysOneDirection {
                                offsetY = -floor(currentTextNode.bounds.height * 0.6)
                            } else {
                                offsetY = floor(currentTextNode.bounds.height * 0.6)
                            }
                            if reverseAnimationDirection {
                                offsetY = -offsetY
                            }
                            animation = (-offsetY, 0.2)
                            snapshot.frame = currentTextNode.frame
                            strongSelf.layer.addSublayer(snapshot)
                            snapshot.animatePosition(from: CGPoint(), to: CGPoint(x: 0.0, y: offsetY), duration: 0.2, removeOnCompletion: false, additive: true)
                            snapshot.animateScale(from: 1.0, to: 0.3, duration: 0.2, removeOnCompletion: false)
                            snapshot.animateAlpha(from: fromAlpha, to: 0.0, duration: 0.2, removeOnCompletion: false, completion: { [weak snapshot] _ in
                                snapshot?.removeFromSuperlayer()
                            })
                        }
                    }
                    
                    let (layout, effectiveSegmentWidth, apply) = calculatedSegments[segment.key]!
                    let textNode = apply()
                    let textFrame = CGRect(origin: currentOffset, size: layout.size)
                    if textNode.frame.isEmpty {
                        textNode.frame = textFrame
                        if animated, !wasEmpty, animation == nil {
                            textNode.layer.animateScale(from: 0.1, to: 1.0, duration: 0.2)
                            textNode.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
                        }
                    } else if textNode.frame != textFrame {
                        transition.updateFrameAdditive(node: textNode, frame: textFrame)
                    }
                    currentOffset.x += effectiveSegmentWidth
                    if let (_, currentTextNode) = strongSelf.resolvedSegments[segment.key] {
                        if currentTextNode !== textNode {
                            currentTextNode.removeFromSupernode()
                            strongSelf.addSubnode(textNode)
                        }
                    } else {
                        strongSelf.addSubnode(textNode)
                        textNode.displaysAsynchronously = false
                        textNode.isUserInteractionEnabled = false
                    }
                    if let (offset, duration) = animation {
                        textNode.layer.animatePosition(from: CGPoint(x: 0.0, y: offset), to: CGPoint(), duration: duration, additive: true)
                        textNode.layer.animateScale(from: 0.3, to: 1.0, duration: duration)
                        textNode.layer.animateAlpha(from: 0.0, to: 1.0, duration: duration)
                    }
                    strongSelf.resolvedSegments[segment.key] = (segment, textNode)
                }
                
                var removeKeys: [Bikuduvif.Key] = []
                for key in strongSelf.resolvedSegments.keys {
                    if !validKeys.contains(key) {
                        removeKeys.append(key)
                    }
                }
                
                for key in removeKeys {
                    guard let (_, textNode) = strongSelf.resolvedSegments.removeValue(forKey: key) else {
                        continue
                    }
                    if animated {
                        textNode.layer.animateScale(from: 1.0, to: 0.1, duration: 0.2, removeOnCompletion: false)
                        textNode.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false, completion: { [weak textNode] _ in
                            textNode?.removeFromSupernode()
                        })
                    } else {
                        textNode.removeFromSupernode()
                    }
                }
            })
        }
    }
}

public final class Retidimu: AnimatedCountLabelNode {
    public var segments: [AnimatedCountLabelNode.Segment] = []
    
    private var constrainedSize: CGSize?
    private var insets: UIEdgeInsets?
    
    public func updateLayout(size: CGSize, insets: UIEdgeInsets = .zero, animated: Bool) -> CGSize {
        self.constrainedSize = size
        self.insets = insets
        
        let makeLayout = self.asyncLayout()
        let (layout, apply) = makeLayout(size, insets, self.segments)
        let _ = apply(animated)
        return layout.size
    }
    
    public func makeCopy() -> TKDisplayNode {
        let node = Retidimu()
        node.frame = self.frame
        node.segments = self.segments
        if let subnodes = self.subnodes {
            for subnode in subnodes {
                if let subnode = subnode as? TKImageNode {
                    let copySubnode = TKImageNode()
                    copySubnode.isLayerBacked = subnode.isLayerBacked
                    copySubnode.image = subnode.image
                    copySubnode.displaysAsynchronously = false
                    copySubnode.displayWithoutProcessing = true
                    copySubnode.frame = subnode.frame
                    copySubnode.alpha = subnode.alpha
                    node.addSubnode(copySubnode)
                }
            }
        }
        if let constrainedSize = self.constrainedSize, let insets = self.insets {
            let _ = node.updateLayout(size: constrainedSize, insets: insets, animated: false)
        }
        return node
    }
}

public class Pifitafav: UIView {
    public struct Sopokagir {
        public var size: CGSize
        public var isTruncated: Bool
    }
    
    public enum Segment: Equatable {
        case number(Int, NSAttributedString)
        case text(Int, NSAttributedString)
        
        public static func ==(lhs: Segment, rhs: Segment) -> Bool {
            switch lhs {
            case let .number(number, text):
                if case let .number(rhsNumber, rhsText) = rhs, number == rhsNumber, text.isEqual(to: rhsText) {
                    return true
                } else {
                    return false
                }
            case let .text(index, text):
                if case let .text(rhsIndex, rhsText) = rhs, index == rhsIndex, text.isEqual(to: rhsText) {
                    return true
                } else {
                    return false
                }
            }
        }
    }
    
    fileprivate enum Bikuduvif: Equatable {
        public enum Key: Hashable {
            case number(Int)
            case text(Int)
        }
        
        case number(id: Int, value: Int, string: NSAttributedString)
        case text(id: Int, string: NSAttributedString)
        
        public static func ==(lhs: Bikuduvif, rhs: Bikuduvif) -> Bool {
            switch lhs {
            case let .number(id, number, text):
                if case let .number(rhsId, rhsNumber, rhsText) = rhs, id == rhsId, number == rhsNumber, text.isEqual(to: rhsText) {
                    return true
                } else {
                    return false
                }
            case let .text(index, text):
                if case let .text(rhsIndex, rhsText) = rhs, index == rhsIndex, text.isEqual(to: rhsText) {
                    return true
                } else {
                    return false
                }
            }
        }
        
        public var attributedText: NSAttributedString {
            switch self {
            case let .number(_, _, text):
                return text
            case let .text(_, text):
                return text
            }
        }
        
        var key: Key {
            switch self {
            case let .number(id, _, _):
                return .number(id)
            case let .text(index, _):
                return .text(index)
            }
        }
    }
    
    fileprivate var resolvedSegments: [Bikuduvif.Key: (Bikuduvif, Vefamed)] = [:]
    
    public var reverseAnimationDirection: Bool = false
    public var alwaysOneDirection: Bool = false
    
    override public init(frame: CGRect) {
        super.init(frame: frame)
    }
    
    required public init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    public func update(size: CGSize, segments initialSegments: [Segment], reducedLetterSpacing: Bool = false, transition: Baseven) -> Sopokagir {
        var segmentLayouts: [Bikuduvif.Key: (Lovapupid) -> (Tupeseti, () -> Vefamed)] = [:]
        let wasEmpty = self.resolvedSegments.isEmpty
        for (segmentKey, segmentAndTextNode) in self.resolvedSegments {
            segmentLayouts[segmentKey] = Vefamed.asyncLayout(segmentAndTextNode.1)
        }
        let reverseAnimationDirection = self.reverseAnimationDirection
        let alwaysOneDirection = self.alwaysOneDirection
        
        var segments: [Bikuduvif] = []
        loop: for segment in initialSegments {
            switch segment {
            case let .number(value, string):
                if string.string.isEmpty {
                    continue loop
                }
                let attributes = string.attributes(at: 0, longestEffectiveRange: nil, in: NSRange(location: 0, length: 1))
                
                for character in string.string {
                    if let _ = Int(String(character)) {
                        segments.append(.number(id: 1000 + segments.count, value: value, string: NSAttributedString(string: String(character), attributes: attributes)))
                    } else {
                        segments.append(.text(id: 1000 + segments.count, string: NSAttributedString(string: String(character), attributes: attributes)))
                    }
                }
                
                /*var remainingValue = value
                
                let insertPosition = segments.count
                
                while true {
                    let digitValue = remainingValue % 10
                    
                    segments.insert(.number(id: 1000 - segments.count, value: value, string: NSAttributedString(string: "\(digitValue)", attributes: attributes)), at: insertPosition)
                    remainingValue /= 10
                    if remainingValue == 0 {
                        break
                    }
                }*/
            case let .text(id, string):
                segments.append(.text(id: id, string: string))
            }
        }
        
        for segment in segments {
            if segmentLayouts[segment.key] == nil {
                segmentLayouts[segment.key] = Vefamed.asyncLayout(nil)
            }
        }
        
        var contentSize = CGSize()
        var remainingSize = size
        
        var calculatedSegments: [Bikuduvif.Key: (Tupeseti, CGFloat, () -> Vefamed)] = [:]
        var isTruncated = false
        
        var validKeys: [Bikuduvif.Key] = []
        
        for segment in segments {
            validKeys.append(segment.key)
            let (layout, apply) = segmentLayouts[segment.key]!(Lovapupid(attributedString: segment.attributedText, backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .end, constrainedSize: remainingSize, alignment: .left, lineSpacing: 0.0, cutout: nil, insets: UIEdgeInsets(), lineColor: nil, textShadowColor: nil, textStroke: nil))
            var effectiveSegmentWidth = layout.size.width
            if case .number = segment {
                //effectiveSegmentWidth = ceil(effectiveSegmentWidth / 2.0) * 2.0
            } else if segment.attributedText.string == " " {
                effectiveSegmentWidth = max(effectiveSegmentWidth, 4.0)
            }
            calculatedSegments[segment.key] = (layout, effectiveSegmentWidth, apply)
            contentSize.width += floor(effectiveSegmentWidth * 0.9)
            contentSize.height = max(contentSize.height, layout.size.height)
            remainingSize.width = max(0.0, remainingSize.width - layout.size.width)
            if layout.truncated {
                isTruncated = true
            }
        }
        
        var transition = transition
        if wasEmpty {
            transition = .immediate
        }
        
        var currentOffset = CGPoint()
        for segment in segments {
            var animation: (CGFloat, Double)?
            if let (currentSegment, currentTextNode) = self.resolvedSegments[segment.key] {
                if case let .number(_, currentValue, currentString) = currentSegment, case let .number(_, updatedValue, updatedString) = segment, transition.isAnimated, !wasEmpty, currentValue != updatedValue, currentString.string != updatedString.string, let snapshot = currentTextNode.layer.snapshotContentTree() {
                    var fromAlpha: CGFloat = 1.0
                    if let presentation = currentTextNode.layer.presentation() {
                        fromAlpha = CGFloat(presentation.opacity)
                    }
                    var offsetY: CGFloat
                    if currentValue < updatedValue || alwaysOneDirection {
                        offsetY = -floor(currentTextNode.bounds.height * 0.6)
                    } else {
                        offsetY = floor(currentTextNode.bounds.height * 0.6)
                    }
                    if reverseAnimationDirection {
                        offsetY = -offsetY
                    }
                    animation = (-offsetY, 0.2)
                    snapshot.frame = currentTextNode.frame
                    self.layer.addSublayer(snapshot)
                    snapshot.animatePosition(from: CGPoint(), to: CGPoint(x: 0.0, y: offsetY), duration: 0.2, removeOnCompletion: false, additive: true)
                    snapshot.animateScale(from: 1.0, to: 0.3, duration: 0.2, removeOnCompletion: false)
                    snapshot.animateAlpha(from: fromAlpha, to: 0.0, duration: 0.2, removeOnCompletion: false, completion: { [weak snapshot] _ in
                        snapshot?.removeFromSuperlayer()
                    })
                }
            }
            
            let (layout, effectiveSegmentWidth, apply) = calculatedSegments[segment.key]!
            let textNode = apply()
            let textFrame = CGRect(origin: currentOffset, size: layout.size)
            if textNode.frame.isEmpty {
                textNode.frame = textFrame
                if transition.isAnimated, !wasEmpty, animation == nil {
                    textNode.layer.animateScale(from: 0.1, to: 1.0, duration: 0.2)
                    textNode.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
                }
            } else if textNode.frame != textFrame {
                transition.updateFrameAdditive(node: textNode, frame: textFrame)
            }
            if reducedLetterSpacing {
                currentOffset.x += effectiveSegmentWidth * 0.9
            } else {
                currentOffset.x += effectiveSegmentWidth
            }
            if let (_, currentTextNode) = self.resolvedSegments[segment.key] {
                if currentTextNode !== textNode {
                    currentTextNode.removeFromSupernode()
                    self.addSubnode(textNode)
                }
            } else {
                textNode.displaysAsynchronously = false
                textNode.isUserInteractionEnabled = false
                self.addSubview(textNode.view)
            }
            if let (offset, duration) = animation {
                textNode.layer.animatePosition(from: CGPoint(x: 0.0, y: offset), to: CGPoint(), duration: duration, additive: true)
                textNode.layer.animateScale(from: 0.3, to: 1.0, duration: duration)
                textNode.layer.animateAlpha(from: 0.0, to: 1.0, duration: duration)
            }
            self.resolvedSegments[segment.key] = (segment, textNode)
        }
        
        var removeKeys: [Bikuduvif.Key] = []
        for key in self.resolvedSegments.keys {
            if !validKeys.contains(key) {
                removeKeys.append(key)
            }
        }
        
        for key in removeKeys {
            guard let (_, textNode) = self.resolvedSegments.removeValue(forKey: key) else {
                continue
            }
            if transition.isAnimated {
                textNode.layer.animateScale(from: 1.0, to: 0.1, duration: 0.2, removeOnCompletion: false)
                textNode.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false, completion: { [weak textNode] _ in
                    textNode?.removeFromSupernode()
                })
            } else {
                textNode.removeFromSupernode()
            }
        }
        
        return Sopokagir(size: contentSize, isTruncated: isTruncated)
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
