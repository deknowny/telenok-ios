import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkLook

/// The feed while its first posts load: the outlines of two cards (the avatar, the name and the topic, lines of text, a
/// picture) in the cards' own colour and shape, breathing softly, as Telegram's lists show theirs. Nothing jumps when
/// the posts come: the cards take the same place.
final class TelenokFeedPlaceholderNode: TKDisplayNode {
    private var cards: [TKDisplayNode] = []
    private var shapes: [TKDisplayNode] = []
    private var isAnimating = false

    override init() {
        super.init()
        self.isUserInteractionEnabled = false
    }

    func update(size: CGSize, top: CGFloat, sideInset: CGFloat, cardColor: UIColor, shapeColor: UIColor, cornerRadius: CGFloat) {
        let m = TelenokFeedMetrics.self
        let cardWidth = size.width - sideInset * 2.0 - m.side * 2.0
        let column = cardWidth - m.inset * 2.0
        // Two cards: one with a wide picture, one of text with a thumbnail.
        let cardSpecs: [(lines: [CGFloat], picture: CGFloat)] = [
            (lines: [1.0, 0.82], picture: floor(column * 0.62)),
            (lines: [1.0, 0.94, 0.88, 0.58], picture: 0.0)
        ]
        var cardIndex = 0
        var shapeIndex = 0
        func shape(_ frame: CGRect, in card: TKDisplayNode, radius: CGFloat) {
            while self.shapes.count <= shapeIndex {
                let node = TKDisplayNode()
                node.isLayerBacked = true
                self.shapes.append(node)
            }
            let node = self.shapes[shapeIndex]
            shapeIndex += 1
            if node.supernode !== card {
                node.removeFromSupernode()
                card.addSubnode(node)
            }
            node.backgroundColor = shapeColor
            node.cornerRadius = radius
            node.frame = frame
        }
        var y = top
        for spec in cardSpecs {
            while self.cards.count <= cardIndex {
                let node = TKDisplayNode()
                node.isLayerBacked = true
                node.clipsToBounds = true
                self.cards.append(node)
                self.addSubnode(node)
            }
            let card = self.cards[cardIndex]
            cardIndex += 1
            card.backgroundColor = cardColor
            card.cornerRadius = cornerRadius
            var cy = m.headerTop
            shape(CGRect(x: m.inset, y: cy, width: m.avatar, height: m.avatar), in: card, radius: m.avatar / 2.0)
            let headerX = m.inset + m.avatar + 10.0
            shape(CGRect(x: headerX, y: cy + 5.0, width: floor(column * 0.42), height: 11.0), in: card, radius: 5.5)
            shape(CGRect(x: headerX, y: cy + 22.0, width: floor(column * 0.24), height: 9.0), in: card, radius: 4.5)
            cy += m.avatar + 14.0
            for line in spec.lines {
                shape(CGRect(x: m.inset, y: cy, width: floor(column * line), height: 11.0), in: card, radius: 5.5)
                cy += 21.0
            }
            if spec.picture > 0.0 {
                cy += 4.0
                shape(CGRect(x: m.inset, y: cy, width: column, height: spec.picture), in: card, radius: m.innerRadius)
                cy += spec.picture
            }
            cy += 14.0
            shape(CGRect(x: m.inset, y: cy, width: 52.0, height: 26.0), in: card, radius: 13.0)
            cy += 26.0 + 10.0
            card.frame = CGRect(x: sideInset + m.side, y: y, width: cardWidth, height: cy)
            y += cy + m.gap
        }
        if !self.isAnimating {
            self.isAnimating = true
            let animation = CABasicAnimation(keyPath: "opacity")
            animation.fromValue = 1.0
            animation.toValue = 0.55
            animation.duration = 0.9
            animation.autoreverses = true
            animation.repeatCount = .infinity
            animation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
            for shape in self.shapes {
                shape.layer.add(animation, forKey: "telenokPulse")
            }
        }
    }

    /// The outlines are gone: the endless pulse goes with them (a hidden layer's animation still keeps the render
    /// server's clock running).
    func stopAnimating() {
        guard self.isAnimating else {
            return
        }
        self.isAnimating = false
        for shape in self.shapes {
            shape.layer.removeAnimation(forKey: "telenokPulse")
        }
    }
}
