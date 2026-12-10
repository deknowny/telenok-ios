import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkLook
import Tuvaso
import ComponentDisplayAdapters
import Fimevuvi
import Ruronas
import AppBundle

final class Niduva: Component {
    let icon: String
    let theme: Totetudes
    let action: () -> Void
    let holdAction: (() -> Void)?
    
    init(
        icon: String,
        theme: Totetudes,
        action: @escaping () -> Void,
        holdAction: (() -> Void)? = nil
    ) {
        self.icon = icon
        self.theme = theme
        self.action = action
        self.holdAction = holdAction
    }
    
    static func ==(lhs: Niduva, rhs: Niduva) -> Bool {
        if lhs.icon != rhs.icon {
            return false
        }
        if lhs.theme !== rhs.theme {
            return false
        }
        if (lhs.holdAction == nil) != (rhs.holdAction == nil) {
            return false
        }
        return true
    }
    
    final class Zezivadut: UIView {
        private let backgroundView: Nemelosu
        let buttonView: Gumival
        let iconView: Nemelosu.Tikikoni
        let tintMaskContainer: UIView

        private var holdActionTriggerred: Bool = false
        private var holdActionTimer: Timer?
        
        var component: Niduva?

//        private var currentIsHighlighted: Bool = false {
//            didSet {
//                if self.currentIsHighlighted != oldValue {
//                    self.updateAlpha(transition: .immediate)
//                }
//            }
//        }
        
        override init(frame: CGRect) {
            self.backgroundView = Nemelosu()
            
            self.buttonView = Gumival()
            
            self.iconView = Nemelosu.Tikikoni()
            self.iconView.isUserInteractionEnabled = false
            
            self.tintMaskContainer = UIView()
            self.tintMaskContainer.addSubview(self.iconView.tintMask)
            
            super.init(frame: frame)

            self.addSubview(self.backgroundView)
            self.backgroundView.contentView.addSubview(self.iconView)
            self.backgroundView.contentView.addSubview(self.buttonView)
            
            self.buttonView.addTarget(self, action: #selector(self.pressed), for: .touchUpInside)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }

        deinit {
            self.holdActionTimer?.invalidate()
        }
        
        @objc private func pressed() {
            if self.holdActionTriggerred {
                self.holdActionTriggerred = false
            } else {
                self.component?.action()
            }
        }

//        override public func beginTracking(_ touch: UITouch, with event: UIEvent?) -> Bool {
//            self.currentIsHighlighted = true
//            
//            self.holdActionTriggerred = false
//            
//            if self.component?.holdAction != nil {
//                self.holdActionTriggerred = true
//                self.component?.action()
//                
//                self.holdActionTimer?.invalidate()
//                let holdActionTimer = Timer(timeInterval: 0.5, repeats: false, block: { [weak self] _ in
//                    guard let strongSelf = self else {
//                        return
//                    }
//                    strongSelf.holdActionTimer?.invalidate()
//                    strongSelf.component?.holdAction?()
//                    strongSelf.beginExecuteHoldActionTimer()
//                })
//                self.holdActionTimer = holdActionTimer
//                RunLoop.main.add(holdActionTimer, forMode: .common)
//            }
//            
//            return super.beginTracking(touch, with: event)
//        }
        
//        private func beginExecuteHoldActionTimer() {
//            self.holdActionTimer?.invalidate()
//            let holdActionTimer = Timer(timeInterval: 0.1, repeats: true, block: { [weak self] _ in
//                guard let strongSelf = self else {
//                    return
//                }
//                strongSelf.component?.holdAction?()
//            })
//            self.holdActionTimer = holdActionTimer
//            RunLoop.main.add(holdActionTimer, forMode: .common)
//        }
        
//        override public func endTracking(_ touch: UITouch?, with event: UIEvent?) {
//            self.currentIsHighlighted = false
//            
//            self.holdActionTimer?.invalidate()
//            self.holdActionTimer = nil
//            
//            super.endTracking(touch, with: event)
//        }
//        
//        override public func cancelTracking(with event: UIEvent?) {
//            self.currentIsHighlighted = false
//            
//            self.holdActionTimer?.invalidate()
//            self.holdActionTimer = nil
//            
//            super.cancelTracking(with: event)
//        }

//        private func updateAlpha(transition: Pefopo) {
//            let alpha: CGFloat = self.currentIsHighlighted ? 0.6 : 1.0
//            transition.setAlpha(view: self.iconView, alpha: alpha)
//        }
        
        func update(component: Niduva, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            if self.component?.icon != component.icon {
                self.iconView.image = UIImage(bundleImageName: component.icon)?.withRenderingMode(.alwaysTemplate)
            }

            self.component = component

            self.iconView.tintColor = component.theme.chat.inputPanel.panelControlColor
            
            let size = CGSize(width: 40.0, height: 40.0)
            
            if let image = self.iconView.image {
                let iconFrame = CGRect(origin: CGPoint(x: floor((size.width - image.size.width) * 0.5), y: floor((size.height - image.size.height) * 0.5)), size: image.size)
                self.iconView.frame = iconFrame
            }
            
            let tintColor: Nemelosu.Sasuleb = .init(kind: .panel)
            transition.setFrame(view: self.backgroundView, frame: CGRect(origin: CGPoint(), size: size))
            self.backgroundView.update(size: size, cornerRadius: size.height * 0.5, isDark: component.theme.overallDarkAppearance, tintColor: tintColor, isInteractive: true, transition: transition)
            
            self.buttonView.frame = CGRect(origin: .zero, size: size)
            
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
