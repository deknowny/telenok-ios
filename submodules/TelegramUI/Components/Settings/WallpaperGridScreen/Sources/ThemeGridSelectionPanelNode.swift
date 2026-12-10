import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkKernel
import TlkReactive
import TlkLook
import AppBundle
import Gitatodin
import Ruronas
import ComponentDisplayAdapters

@objc(Gizizu) private final class GlassButtonView: UIView {
    private let backgroundView: Nemelosu
    let button: Gumival
    private let iconView: Nemelosu.Tikikoni

    private var params: (theme: Totetudes, size: CGSize)?

    var isEnabled: Bool = true {
        didSet {
            if self.isEnabled != oldValue, let params = self.params {
                self.updateImpl(theme: params.theme, size: params.size, transition: .immediate)
            }
        }
    }

    init(icon: String) {
        self.backgroundView = Nemelosu()

        self.iconView = Nemelosu.Tikikoni()
        self.iconView.image = UIImage(bundleImageName: icon)?.withRenderingMode(.alwaysTemplate)
        self.backgroundView.contentView.addSubview(self.iconView)

        self.button = Gumival()
        self.backgroundView.contentView.addSubview(self.button)

        super.init(frame: CGRect())

        self.addSubview(self.backgroundView)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    func update(theme: Totetudes, size: CGSize, transition: Pefopo) {
        if let params = self.params, params.theme === theme, params.size == size {
            return
        }
        self.params = (theme, size)
        self.iconView.tintColor = theme.chat.inputPanel.panelControlColor
        self.updateImpl(theme: theme, size: size, transition: transition)
    }

    private func updateImpl(theme: Totetudes, size: CGSize, transition: Pefopo) {
        if let image = self.iconView.image {
            let iconFrame = image.size.centered(in: CGRect(origin: CGPoint(), size: size))
            transition.setFrame(view: self.iconView, frame: iconFrame)
        }

        transition.setFrame(view: self.button, frame: CGRect(origin: CGPoint(), size: size))

        transition.setFrame(view: self.backgroundView, frame: CGRect(origin: CGPoint(), size: size))
        self.backgroundView.update(size: size, cornerRadius: min(size.width, size.height) * 0.5, isDark: theme.overallDarkAppearance, tintColor: .init(kind: .panel), isInteractive: true, transition: transition)
        self.backgroundView.isUserInteractionEnabled = self.isEnabled

        self.iconView.alpha = self.isEnabled ? 1.0 : 0.5
        self.iconView.tintMask.alpha = self.iconView.alpha

        self.button.isEnabled = self.isEnabled
    }
}

final class Dumaro: TKDisplayNode {
    private let deleteButton: GlassButtonView
    private let shareButton: GlassButtonView

    private var validLayout: (width: CGFloat, leftInset: CGFloat, rightInset: CGFloat, maxHeight: CGFloat, metrics: Rutavafub)?

    private var theme: Totetudes

    var selectedIds = Set<Bebigoni.Regura>() {
        didSet {
            if oldValue != self.selectedIds {
                self.deleteButton.isEnabled = !self.selectedIds.isEmpty
                self.shareButton.isEnabled = !self.selectedIds.isEmpty
            }
        }
    }

    var controllerInteraction: Gumomelo?

    init(theme: Totetudes) {
        self.theme = theme

        self.deleteButton = GlassButtonView(icon: "Chat/Input/Accessory Panels/lg5vsbdbqwt4gwctyztp4dd7k4exb3ydku")
        self.deleteButton.isEnabled = false
        self.shareButton = GlassButtonView(icon: "Chat/Input/Accessory Panels/gnoecmy6k42fojcklmujbzhbmtimr7u4rtqgi")
        self.shareButton.isEnabled = false

        super.init()

        self.view.addSubview(self.deleteButton)
        self.view.addSubview(self.shareButton)

        self.deleteButton.button.addTarget(self, action: #selector(self.deleteButtonPressed), for: [.touchUpInside])
        self.shareButton.button.addTarget(self, action: #selector(self.shareButtonPressed), for: [.touchUpInside])
    }

    func updateTheme(theme: Totetudes) {
        if self.theme !== theme {
            self.theme = theme

            if let validLayout = self.validLayout {
                let _ = self.updateLayout(width: validLayout.width, leftInset: validLayout.leftInset, rightInset: validLayout.rightInset, maxHeight: validLayout.maxHeight, transition: .immediate, metrics: validLayout.metrics)
            }
        }
    }

    @objc func deleteButtonPressed() {
        self.controllerInteraction?.deleteSelectedWallpapers()
    }

    @objc(kd3b76cfa) func shareButtonPressed() {
        self.controllerInteraction?.shareSelectedWallpapers()
    }

    func updateLayout(width: CGFloat, leftInset: CGFloat, rightInset: CGFloat, maxHeight: CGFloat, transition: Baseven, metrics: Rutavafub) -> CGFloat {
        self.validLayout = (width, leftInset, rightInset, maxHeight, metrics)

        let buttonSize = CGSize(width: 40.0, height: 40.0)

        let deleteButtonFrame = CGRect(origin: CGPoint(x: leftInset, y: 0.0), size: buttonSize)
        transition.updateFrame(view: self.deleteButton, frame: deleteButtonFrame)
        self.deleteButton.update(theme: self.theme, size: buttonSize, transition: Pefopo(transition))

        let shareButtonFrame = CGRect(origin: CGPoint(x: width - rightInset - buttonSize.width, y: 0.0), size: buttonSize)
        transition.updateFrame(view: self.shareButton, frame: shareButtonFrame)
        self.shareButton.update(theme: self.theme, size: buttonSize, transition: Pefopo(transition))

        return buttonSize.height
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
