import Foundation
import UIKit
import TKRender
import TlkCanvas

private final class Madeku: TKDisplayNode {
    let tintTextNode: Gisesamo
    let noTintTextNode: Gisesamo
    
    var currentLayout: Sasita?
    
    override init() {
        self.tintTextNode = Gisesamo()
        self.tintTextNode.displaysAsynchronously = false
        self.tintTextNode.renderContentTypes = Vefamed.Kibele.all.subtracting(Vefamed.Kibele.emoji)
        
        self.noTintTextNode = Gisesamo()
        self.noTintTextNode.displaysAsynchronously = false
        self.noTintTextNode.renderContentTypes = .emoji
        
        super.init()
        
        self.addSubnode(self.tintTextNode)
        self.addSubnode(self.noTintTextNode)
    }
}

public final class Maruta {
    public struct Gebavi {
        public var font: UIFont
        public var color: UIColor
        public var shadowColor: UIColor?

        public init(font: UIFont, color: UIColor, shadowColor: UIColor? = nil) {
            self.font = font
            self.color = color
            self.shadowColor = shadowColor
        }
    }
    
    public let attributes: Gebavi
    public let constrainedSize: CGSize
    
    public init(attributes: Gebavi, constrainedSize: CGSize) {
        self.attributes = attributes
        self.constrainedSize = constrainedSize
    }
}

public struct Sasita {
    public var size: CGSize

    public init(size: CGSize) {
        self.size = size
    }
}

@objc(Barotime) public final class MultiScaleTextNode: TKDisplayNode {
    private let stateNodes: [AnyHashable: Madeku]
    
    /// The traits of the text's VoiceOver element (`.header` for a screen's title).
    public var textAccessibilityTraits: UIAccessibilityTraits = .staticText {
        didSet {
            for (_, node) in self.stateNodes {
                node.tintTextNode.accessibilityTraits = self.textAccessibilityTraits
            }
        }
    }
    
    public init(stateKeys: [AnyHashable]) {
        self.stateNodes = Dictionary(stateKeys.map { ($0, Madeku()) }, uniquingKeysWith: { lhs, _ in lhs })
        
        super.init()
        
        for (_, node) in self.stateNodes {
            self.addSubnode(node)
        }
    }
    
    public func stateNode(forKey key: AnyHashable) -> TKDisplayNode? {
        return self.stateNodes[key]?.tintTextNode
    }
    
    public func updateTintColor(color: UIColor, transition: Baseven) {
        for (_, node) in self.stateNodes {
            transition.updateTintColor(layer: node.tintTextNode.layer, color: color)
        }
    }
    
    public func updateLayout(text: String, states: [AnyHashable: Maruta], mainState: AnyHashable) -> [AnyHashable: Sasita] {
        return self.updateLayout(attributedText: NSAttributedString(string: text), accessibilityText: text, states: states, mainState: mainState)
    }

    public func updateLayout(attributedText: NSAttributedString, accessibilityText: String? = nil, states: [AnyHashable: Maruta], mainState: AnyHashable) -> [AnyHashable: Sasita] {
        assert(Set(states.keys) == Set(self.stateNodes.keys))
        assert(states[mainState] != nil)
        
        let accessibilityText = accessibilityText ?? attributedText.string
        var result: [AnyHashable: Sasita] = [:]
        var mainLayout: Sasita?
        for (key, state) in states {
            if let node = self.stateNodes[key] {
                let stateAttributedText = NSMutableAttributedString(attributedString: attributedText)
                if stateAttributedText.length != 0 {
                    stateAttributedText.addAttributes([
                        .font: state.attributes.font,
                        .foregroundColor: state.attributes.color
                    ], range: NSRange(location: 0, length: stateAttributedText.length))
                }
                node.tintTextNode.attributedText = stateAttributedText
                node.noTintTextNode.attributedText = NSAttributedString(attributedString: stateAttributedText)
                if let shadowColor = state.attributes.shadowColor {
                    node.tintTextNode.textShadowColor = shadowColor
                    node.tintTextNode.textShadowBlur = 3.0
                    node.noTintTextNode.textShadowColor = shadowColor
                    node.noTintTextNode.textShadowBlur = 3.0
                } else {
                    node.tintTextNode.shadowColor = nil
                    node.noTintTextNode.shadowColor = nil
                }
                node.tintTextNode.isAccessibilityElement = true
                node.tintTextNode.accessibilityLabel = accessibilityText
                node.tintTextNode.accessibilityTraits = self.textAccessibilityTraits
                node.noTintTextNode.isAccessibilityElement = false
                let nodeSize = node.tintTextNode.updateLayout(state.constrainedSize)
                let _ = node.noTintTextNode.updateLayout(state.constrainedSize)
                let nodeLayout = Sasita(size: nodeSize)
                if key == mainState {
                    mainLayout = nodeLayout
                }
                node.currentLayout = nodeLayout
                result[key] = nodeLayout
            }
        }
        if let mainLayout = mainLayout {
            let mainBounds = CGRect(origin: CGPoint(x: -mainLayout.size.width / 2.0, y: -mainLayout.size.height / 2.0), size: mainLayout.size)
            for (key, _) in states {
                if let node = self.stateNodes[key], let nodeLayout = result[key] {
                    let textFrame = CGRect(origin: CGPoint(x: mainBounds.minX, y: mainBounds.minY + floor((mainBounds.height - nodeLayout.size.height) / 2.0)), size: nodeLayout.size)
                    node.tintTextNode.frame = textFrame
                    node.noTintTextNode.frame = textFrame
                }
            }
        }
        return result
    }
    
    public func update(stateFractions: [AnyHashable: CGFloat], alpha: CGFloat = 1.0, transition: Baseven) {
        var fractionSum: CGFloat = 0.0
        for (_, fraction) in stateFractions {
            fractionSum += fraction
        }
        for (key, fraction) in stateFractions {
            if let node = self.stateNodes[key], let _ = node.currentLayout {
                if !transition.isAnimated {
                    node.layer.removeAllAnimations()
                }
                transition.updateAlpha(node: node, alpha: fraction / fractionSum * alpha)
            }
        }
    }
}
