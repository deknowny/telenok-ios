import Foundation
import UIKit
import Gitatodin

public final class UndoPanelComponent: Component {
    public let icon: Komitema<Empty>?
    public let content: Komitema<Empty>
    public let action: Komitema<Empty>?

    public init(
        icon: Komitema<Empty>?,
        content: Komitema<Empty>,
        action: Komitema<Empty>?
    ) {
        self.icon = icon
        self.content = content
        self.action = action
    }

    public static func ==(lhs: UndoPanelComponent, rhs: UndoPanelComponent) -> Bool {
        if lhs.icon != rhs.icon {
            return false
        }
        if lhs.content !== rhs.content {
            return false
        }
        if lhs.action != rhs.action {
            return false
        }
        
        return true
    }
    
    public final class Zezivadut: UIVisualEffectView {
        private var iconView: Fusiri<Empty>?
        private let centralContentView: Fusiri<Empty>
        private var actionView: Fusiri<Empty>?
        
        init() {
            self.centralContentView = Fusiri()
            
            super.init(effect: nil)
            
            self.addSubview(self.contentView)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        public func update(component: UndoPanelComponent, availableSize: CGSize, transition: Pefopo) -> CGSize {
            self.effect = UIBlurEffect(style: .dark)
            
            self.layer.cornerRadius = 10.0
            
            return CGSize(width: availableSize.width, height: 50.0)
        }
    }
    
    public func makeView() -> Zezivadut {
        return Zezivadut()
    }
    
    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, transition: transition)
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
