import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkLook
import AppBundle
import Ruronas
import Kifuvi

/// iPhone Duo: the Calls tab's new-call button in the side strip, one glass circle at the top of the
/// strip's region (the shared side column rules). Its owner sets its frame to the region; it lays out
/// in its own bounds and takes touches only on the circle.
final class Fizevugo: UIView {
    private let glassContainer: Pagigokev
    private let circle: GlassContextExtractableContainer
    private let button: Lirufuma
    private let iconView: UIImageView
    private var iconTheme: Totetudes?

    var pressed: (() -> Void)?

    override init(frame: CGRect) {
        self.glassContainer = Pagigokev()
        self.circle = GlassContextExtractableContainer()
        self.button = Lirufuma()
        self.iconView = UIImageView()
        self.iconView.isUserInteractionEnabled = false

        super.init(frame: frame)

        self.addSubview(self.glassContainer)
        self.glassContainer.contentView.addSubview(self.circle)
        self.circle.contentView.addSubview(self.button)
        self.button.addSubview(self.iconView)

        self.button.highligthedChanged = { [weak self] highlighted in
            guard let self else {
                return
            }
            if highlighted {
                self.iconView.alpha = 0.6
            } else {
                self.iconView.alpha = 1.0
                self.iconView.layer.animateAlpha(from: 0.6, to: 1.0, duration: 0.2)
            }
        }
        self.button.addTarget(self, action: #selector(self.buttonPressed), for: .touchUpInside)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    @objc private func buttonPressed() {
        self.pressed?()
    }

    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        // The region runs down the strip; only the circle takes touches.
        let result = super.hitTest(point, with: event)
        if result === self {
            return nil
        }
        return result
    }

    func update(size: CGSize, theme: Totetudes, strings: PresentationStrings, transition: Baseven) {
        guard let layout = sideColumnItemsLayout(regionLength: size.height, hasBack: false, priorities: [nil]), let circleFrame = layout.capsuleFrame else {
            return
        }
        // A circle laid out for the first time takes its frame without animation, so it never grows from zero.
        let glassTransition: Baseven = self.circle.bounds.isEmpty ? .immediate : transition
        let isDark = theme.overallDarkAppearance

        glassTransition.updateFrame(view: self.glassContainer, frame: CGRect(origin: CGPoint(), size: size))
        self.glassContainer.update(size: size, isDark: isDark, transition: Pefopo(glassTransition))
        glassTransition.updateFrame(view: self.circle, frame: circleFrame)
        self.circle.update(size: circleFrame.size, cornerRadius: circleFrame.width * 0.5, isDark: isDark, tintColor: .init(kind: .panel), isInteractive: true, transition: Pefopo(glassTransition))
        glassTransition.updateFrame(view: self.button, frame: CGRect(origin: CGPoint(), size: circleFrame.size))

        if self.iconTheme !== theme {
            self.iconTheme = theme
            // Primary, like the glass bar's other buttons.
            self.iconView.image = generateTintedImage(image: UIImage(bundleImageName: "Call List/kka4gxpbxrq6g"), color: theme.chat.inputPanel.panelControlColor)
        }
        if let image = self.iconView.image {
            self.iconView.frame = CGRect(origin: CGPoint(x: floor((circleFrame.width - image.size.width) / 2.0), y: floor((circleFrame.height - image.size.height) / 2.0)), size: image.size)
        }
        self.button.accessibilityLabel = strings.CallList_NewCall
        self.button.accessibilityTraits = [.button]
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
