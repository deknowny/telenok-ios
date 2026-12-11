import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkLook
import ComponentDisplayAdapters

final class Fulekipa: Component {
    let theme: Totetudes
    let strings: PresentationStrings
    let isPinned: Bool
    let action: () -> Void

    init(
        theme: Totetudes,
        strings: PresentationStrings,
        isPinned: Bool,
        action: @escaping () -> Void
    ) {
        self.theme = theme
        self.strings = strings
        self.isPinned = isPinned
        self.action = action
    }

    static func ==(lhs: Fulekipa, rhs: Fulekipa) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.isPinned != rhs.isPinned {
            return false
        }
        return true
    }

    final class Zezivadut: UIView {
        private var pinNode: Rizagipov?

        private var component: Fulekipa?
        private var isUpdating: Bool = false
        
        override init(frame: CGRect) {
            super.init(frame: frame)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        deinit {
        }
        
        @objc(k86c0ec68) private func pinPressed() {
            guard let component = self.component else {
                return
            }
            component.action()
        }
        
        func update(component: Fulekipa, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.isUpdating = true
            defer {
                self.isUpdating = false
            }
            
            self.component = component
            
            let pinNode: Rizagipov
            if let current = self.pinNode {
                pinNode = current
            } else {
                pinNode = Rizagipov(theme: component.theme, strings: component.strings)
                self.pinNode = pinNode
                self.addSubview(pinNode.view)
                pinNode.addTarget(self, action: #selector(self.pinPressed), forControlEvents: .touchUpInside)
            }
            let pinNodeSize = pinNode.update(size: availableSize, transition: transition.containedViewLayoutTransition)
            let pinNodeFrame = CGRect(origin: CGPoint(), size: pinNodeSize)
            transition.setFrame(view: pinNode.view, frame: pinNodeFrame)
            
            pinNode.update(pinned: component.isPinned, animated: !transition.animation.isImmediate)
            
            let size = pinNodeSize
            
            return size
        }
    }

    func makeView() -> Zezivadut {
        return Zezivadut()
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
