import Foundation
import UIKit
import TlkMotion

// Picture-in-picture controls of the floating video are ours (group 13, O3.3): the round blurred
// button and the pull arrow at the minimized edge. They replace TGEmbedPIPButton and
// TGEmbedPIPPullArrowView of LegacyComponents with the same sizes and timings.

let tlkPIPButtonSize = CGSize(width: 42.0, height: 42.0)

final class TlkPIPButton: UIButton {
    private let backView: UIVisualEffectView
    private let highlightView: UIView
    private let iconView: UIImageView
    private var animateHighlight = false

    override init(frame: CGRect) {
        self.backView = UIVisualEffectView(effect: UIBlurEffect(style: .light))
        self.highlightView = UIView()
        self.iconView = UIImageView()

        super.init(frame: frame)

        self.clipsToBounds = true
        self.isExclusiveTouch = true

        self.backView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        self.backView.frame = self.bounds
        self.backView.isUserInteractionEnabled = false
        self.addSubview(self.backView)

        self.highlightView.frame = self.bounds
        self.highlightView.alpha = 0.0
        self.highlightView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        self.highlightView.backgroundColor = .white
        self.highlightView.isUserInteractionEnabled = false
        self.addSubview(self.highlightView)

        self.iconView.frame = self.bounds
        self.iconView.contentMode = .center
        self.addSubview(self.iconView)

        self.layer.cornerRadius = frame.size.width / 2.0
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    override var frame: CGRect {
        didSet {
            self.layer.cornerRadius = self.frame.size.width / 2.0
        }
    }

    func setIconImage(_ image: UIImage?) {
        self.iconView.image = image
    }

    override var isHighlighted: Bool {
        didSet {
            let highlighted = self.isHighlighted
            let highlightView = self.highlightView
            if self.animateHighlight {
                UIView.animate(withDuration: TlkPIPMotion.highlight.duration, animations: {
                    highlightView.alpha = highlighted ? 1.0 : 0.0
                })
            } else {
                highlightView.alpha = highlighted ? 1.0 : 0.0
            }
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        self.animateHighlight = true
        super.touchesMoved(touches, with: event)
        self.animateHighlight = false
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        self.animateHighlight = true
        super.touchesEnded(touches, with: event)
        self.animateHighlight = false
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        self.animateHighlight = true
        super.touchesCancelled(touches, with: event)
        self.animateHighlight = false
    }
}

private let tlkPIPPullArrowPartImage: UIImage = {
    let size = CGSize(width: 8.0, height: 23.0)
    return UIGraphicsImageRenderer(size: size).image { _ in
        UIColor.black.setFill()
        UIBezierPath(roundedRect: CGRect(origin: CGPoint(), size: size), cornerRadius: 4.5).fill()
    }
}()

final class TlkPIPPullArrowView: UIView {
    private let topPart: UIImageView
    private let bottomPart: UIImageView

    override init(frame: CGRect) {
        self.topPart = UIImageView(frame: CGRect(x: 0.0, y: 0.0, width: 8.0, height: 38.0))
        self.bottomPart = UIImageView(frame: CGRect(x: 0.0, y: 0.0, width: 8.0, height: 38.0))

        super.init(frame: frame)

        self.layer.rasterizationScale = UIScreen.main.scale
        self.layer.shouldRasterize = true
        self.layer.allowsEdgeAntialiasing = true

        self.topPart.contentMode = .bottom
        self.topPart.image = tlkPIPPullArrowPartImage
        self.addSubview(self.topPart)

        self.bottomPart.contentMode = .top
        self.bottomPart.image = tlkPIPPullArrowPartImage
        self.bottomPart.transform = CGAffineTransform(scaleX: 1.0, y: -1.0)
        self.addSubview(self.bottomPart)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    func setAngled(_ angled: Bool, animated: Bool) {
        let angle: CGFloat = angled ? CGFloat(TlkPIPMotion.arrowAngle) : 0.0
        let topPart = self.topPart
        let bottomPart = self.bottomPart
        let change = {
            topPart.transform = CGAffineTransform(rotationAngle: angle)
            bottomPart.transform = CGAffineTransform(rotationAngle: -angle)
        }
        if animated {
            UIView.animate(withDuration: TlkPIPMotion.arrowBend.duration, animations: change)
        } else {
            change()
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
