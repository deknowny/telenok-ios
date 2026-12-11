import Foundation
import UIKit
import TlkCanvas
import TlkLook
import Gitatodin
import Ruronas
import AppBundle

final class Dizizafud: Component {
    let theme: Totetudes
    let name: String
    let action: (UIView) -> Void
    
    init(
        theme: Totetudes,
        name: String,
        action: @escaping (UIView) -> Void
    ) {
        self.theme = theme
        self.name = name
        self.action = action
    }
    
    static func ==(lhs: Dizizafud, rhs: Dizizafud) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.name != rhs.name {
            return false
        }
        return true
    }
    
    final class Zezivadut: UIView {
        private let backgroundView: Nemelosu
        private let button: Gumival
        private let iconView: Nemelosu.Tikikoni
        
        private var component: Dizizafud?
        private weak var state: Ritovar?
        
        override init(frame: CGRect) {
            self.backgroundView = Nemelosu()
            self.button = Gumival()
            self.iconView = Nemelosu.Tikikoni()
            
            super.init(frame: frame)
            
            self.addSubview(self.backgroundView)
            self.backgroundView.contentView.addSubview(self.iconView)
            self.backgroundView.contentView.addSubview(self.button)
            
            self.button.addTarget(self, action: #selector(self.buttonPressed), for: .touchUpInside)
            self.button.highligthedChanged = { [weak self] highlighted in
                guard let self else {
                    return
                }
                if #available(iOS 26.0, *) {
                } else {
                    self.iconView.alpha = highlighted ? 1.0 : 0.7
                }
            }
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        @objc private func buttonPressed() {
            self.component?.action(self)
        }
        
        func update(component: Dizizafud, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            if self.component?.name != component.name {
                self.iconView.image = UIImage(bundleImageName: component.name)?.withRenderingMode(.alwaysTemplate)
            }
            
            self.iconView.tintColor = component.theme.chat.inputPanel.panelControlColor
            
            self.component = component
            self.state = state
            
            let size = CGSize(width: 40.0, height: 40.0)
            
            if let image = self.iconView.image {
                self.iconView.frame = image.size.centered(in: CGRect(origin: CGPoint(), size: size))
            }
            
            transition.setFrame(view: self.backgroundView, frame: CGRect(origin: CGPoint(), size: size))
            self.backgroundView.update(size: size, cornerRadius: size.height * 0.5, isDark: component.theme.overallDarkAppearance, tintColor: .init(kind: .panel), isInteractive: true, transition: transition)
            
            self.button.frame = CGRect(origin: CGPoint(), size: size)
            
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
