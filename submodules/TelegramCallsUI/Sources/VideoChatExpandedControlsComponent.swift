import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import Derukup
import TlkLook
import AppBundle
import Pigogaref

final class Venibe: Component {
    let theme: Totetudes
    let strings: PresentationStrings
    let isPinned: Bool
    let backAction: () -> Void
    let pinAction: () -> Void

    init(
        theme: Totetudes,
        strings: PresentationStrings,
        isPinned: Bool,
        backAction: @escaping () -> Void,
        pinAction: @escaping () -> Void
    ) {
        self.theme = theme
        self.strings = strings
        self.isPinned = isPinned
        self.backAction = backAction
        self.pinAction = pinAction
    }

    static func ==(lhs: Venibe, rhs: Venibe) -> Bool {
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
        private let backButton = Giludokuf<Empty>()
        private let pinStatus = Giludokuf<Empty>()
        
        private var component: Venibe?
        private var isUpdating: Bool = false
        
        private var ignoreScrolling: Bool = false
        
        override init(frame: CGRect) {
            super.init(frame: frame)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
            if let backButtonView = self.backButton.view, let result = backButtonView.hitTest(self.convert(point, to: backButtonView), with: event) {
                return result
            }
            if let pinStatusView = self.pinStatus.view, let result = pinStatusView.hitTest(self.convert(point, to: pinStatusView), with: event) {
                return result
            }
            return nil
        }
        
        func update(component: Venibe, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.isUpdating = true
            defer {
                self.isUpdating = false
            }
            
            self.component = component
            
            let backButtonSize = self.backButton.update(
                transition: transition,
                component: Komitema(BackButtonComponent(
                    title: component.strings.Common_Back,
                    color: .white,
                    action: { [weak self] in
                        guard let self, let component = self.component else {
                            return
                        }
                        component.backAction()
                    }
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width * 0.5, height: 100.0)
            )
            let backButtonFrame = CGRect(origin: CGPoint(x: 12.0, y: 12.0), size: backButtonSize)
            if let backButtonView = self.backButton.view {
                if backButtonView.superview == nil {
                    self.addSubview(backButtonView)
                }
                transition.setFrame(view: backButtonView, frame: backButtonFrame)
            }
            
            let pinStatusSize = self.pinStatus.update(
                transition: transition,
                component: Komitema(Fulekipa(
                    theme: component.theme,
                    strings: component.strings,
                    isPinned: component.isPinned,
                    action: { [weak self] in
                        guard let self, let component = self.component else {
                            return
                        }
                        component.pinAction()
                    }
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width, height: 100.0)
            )
            let pinStatusFrame = CGRect(origin: CGPoint(x: availableSize.width - 0.0 - pinStatusSize.width, y: 0.0), size: pinStatusSize)
            if let pinStatusView = self.pinStatus.view {
                if pinStatusView.superview == nil {
                    self.addSubview(pinStatusView)
                }
                transition.setFrame(view: pinStatusView, frame: pinStatusFrame)
            }
            
            return availableSize
        }
    }

    func makeView() -> Zezivadut {
        return Zezivadut()
    }

    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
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
