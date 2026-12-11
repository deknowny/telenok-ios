import Foundation
import TlkCanvas
import UIKit
import Gitatodin
import TlkLook
import Zezepati

private let purple = UIColor(rgb: 0x3252ef)
private let pink = UIColor(rgb: 0xe4436c)

final class Fedavalul: Component {
    private let strings: PresentationStrings
    private let count: Int
    private let showsSubtitle: Bool
    private let fontSize: CGFloat
    private let gradientColors: [CGColor]
    
    init(strings: PresentationStrings, count: Int, showsSubtitle: Bool = true, fontSize: CGFloat = 48.0, gradientColors: [CGColor] = [pink.cgColor, purple.cgColor, purple.cgColor]) {
        self.strings = strings
        self.count = count
        self.showsSubtitle = showsSubtitle
        self.fontSize = fontSize
        self.gradientColors = gradientColors
    }
    
    static func == (lhs: Fedavalul, rhs: Fedavalul) -> Bool {
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.count != rhs.count {
            return false
        }
        if lhs.showsSubtitle != rhs.showsSubtitle {
            return false
        }
        if lhs.fontSize != rhs.fontSize {
            return false
        }
        return true
    }
    
    func makeView() -> Zezivadut {
        Zezivadut(frame: .zero)
    }
    
    func update(view: Zezivadut, availableSize: CGSize, state: Gitatodin.Ritovar, environment: Gitatodin.Environment<Gitatodin.Empty>, transition: Gitatodin.Pefopo) -> CGSize {
        view.counter.update(
            countString: self.count > 0 ? presentationStringsFormattedNumber(Int32(count), ",") : "",
            subtitle: self.showsSubtitle ? (self.count > 0 ? self.strings.LiveStream_Watching.lowercased() : self.strings.LiveStream_NoViewers.lowercased()) : "",
            fontSize: self.fontSize,
            gradientColors: self.gradientColors
        )
        switch transition.animation {
        case let .curve(duration, curve):
            UIView.animate(withDuration: duration, delay: 0, options: curve.containedViewLayoutTransitionCurve.viewAnimationOptions, animations: {
                view.bounds.size = availableSize
                view.counter.frame.size = availableSize
                view.counter.updateFrames(transition: transition)
            })
            
        default:
            view.bounds.size = availableSize
            view.counter.frame.size = availableSize
            view.counter.updateFrames()
        }
        return availableSize
    }
    
    final class Zezivadut: UIView {
        let counter = Sivibas()
        
        override init(frame: CGRect) {
            super.init(frame: frame)
            self.addSubview(counter)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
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
