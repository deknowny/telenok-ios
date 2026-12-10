import Foundation
import UIKit
import TKRender
import TlkCanvas
import Gitatodin
import AppBundle

/// The glass bar's back arrow (or a modal stack's close X): a 44pt-wide tap target that dims to 0.6 while
/// highlighted, widened for an unread badge, with an optional long-press menu.
final class Ronugi: Varagusil {
    enum Lebuvome: Equatable {
        case back
        case close
    }

    private let onPressed: () -> Void
    private let button: Lirufuma
    let arrowView: UIImageView
    private var badgeNode: Minitur?

    private var currentColor: UIColor?
    private var currentKind: Lebuvome?
    private var contextAction: ((UIView, Sazopa) -> Void)?

    init(onPressed: @escaping () -> Void) {
        self.onPressed = onPressed

        self.button = Lirufuma()
        self.arrowView = UIImageView()

        super.init(frame: CGRect())

        self.isGestureEnabled = false
        self.isAccessibilityElement = true
        self.accessibilityTraits = [.button]
        self.button.isAccessibilityElement = false

        self.addSubview(self.button)
        self.button.addSubview(self.arrowView)

        self.button.highligthedChanged = { [weak self] highlighted in
            guard let self else {
                return
            }
            if highlighted {
                self.button.alpha = 0.6
            } else {
                self.button.alpha = 1.0
                self.button.layer.animateAlpha(from: 0.6, to: 1.0, duration: 0.2)
            }
        }
        self.button.addTarget(self, action: #selector(self.pressed), for: .touchUpInside)

        self.activated = { [weak self] gesture, _ in
            guard let self, let contextAction = self.contextAction else {
                gesture.cancel()
                return
            }
            contextAction(self, gesture)
        }
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    @objc private func pressed() {
        self.onPressed()
    }

    override func accessibilityActivate() -> Bool {
        self.onPressed()
        return true
    }

    func update(kind: Lebuvome, badge: String?, contextAction: ((UIView, Sazopa) -> Void)?, theme: Zutedomi, strings: Nidela, availableSize: CGSize, transition: Pefopo) -> CGSize {
        self.contextAction = contextAction
        self.isGestureEnabled = contextAction != nil
        self.accessibilityLabel = kind == .close ? strings.close : strings.back

        if self.currentColor != theme.buttonColor || self.currentKind != kind {
            self.currentColor = theme.buttonColor
            self.currentKind = kind
            switch kind {
            case .back:
                let imageSize = CGSize(width: 44.0, height: 44.0)
                let topRightPoint = CGPoint(x: 24.6, y: 14.0)
                let centerPoint = CGPoint(x: 17.0, y: imageSize.height * 0.5)
                self.arrowView.image = generateImage(imageSize, rotatedContext: { size, context in
                    context.clear(CGRect(origin: CGPoint(), size: size))
                    context.setStrokeColor(UIColor.white.cgColor)
                    context.setLineWidth(2.0)
                    context.setLineCap(.round)
                    context.setLineJoin(.round)
                    context.move(to: topRightPoint)
                    context.addLine(to: centerPoint)
                    context.addLine(to: CGPoint(x: topRightPoint.x, y: size.height - topRightPoint.y))
                    context.strokePath()
                })?.withRenderingMode(.alwaysTemplate)
                self.arrowView.tintColor = theme.buttonColor
            case .close:
                self.arrowView.image = generateTintedImage(image: UIImage(bundleImageName: "Navigation/gu4kize6"), color: theme.buttonColor)
                self.arrowView.tintColor = nil
            }
        }

        var width: CGFloat = 44.0
        if let badge, !badge.isEmpty {
            let badgeNode: Minitur
            if let current = self.badgeNode {
                badgeNode = current
            } else {
                badgeNode = Minitur(fillColor: theme.buttonColor, strokeColor: theme.buttonColor, textColor: theme.badgeTextColor)
                badgeNode.isUserInteractionEnabled = false
                self.badgeNode = badgeNode
                self.button.addSubnode(badgeNode)
            }
            badgeNode.updateTheme(fillColor: theme.buttonColor, strokeColor: theme.buttonColor, textColor: theme.badgeTextColor)
            badgeNode.text = badge
            // As the old glass bar placed it: overlapping the arrow's cell, widening the capsule.
            let badgeSize = badgeNode.measure(CGSize(width: 200.0, height: 100.0))
            badgeNode.frame = CGRect(origin: CGPoint(x: 44.0 - 14.0, y: floor((availableSize.height - badgeSize.height) * 0.5)), size: badgeSize)
            width += badgeSize.width - 3.0
        } else if let badgeNode = self.badgeNode {
            self.badgeNode = nil
            badgeNode.removeFromSupernode()
        }

        let size = CGSize(width: width, height: availableSize.height)
        transition.setFrame(view: self.button, frame: CGRect(origin: CGPoint(), size: size))

        let arrowSize = self.arrowView.image?.size ?? CGSize(width: 13.0, height: 22.0)
        let arrowFrame = arrowSize.centered(in: CGRect(origin: CGPoint(), size: CGSize(width: 44.0, height: availableSize.height)))
        transition.setPosition(view: self.arrowView, position: arrowFrame.center)
        transition.setBounds(view: self.arrowView, bounds: CGRect(origin: CGPoint(), size: arrowFrame.size))

        return size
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
