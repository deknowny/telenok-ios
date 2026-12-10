import Foundation
import UIKit
import TlkCanvas
import TlkLook

final class Pomosed: Dediput {
    private struct Salasakes: Equatable {
        var constrainedSize: CGSize
        
        init(constrainedSize: CGSize) {
            self.constrainedSize = constrainedSize
        }
    }
    private struct Sopokagir {
        var params: Salasakes
        var size: CGSize
        
        init(params: Salasakes, size: CGSize) {
            self.params = params
            self.size = size
        }
    }
    
    private let titleView: Zuzenomu
    private let overlayBackgroundView: UIImageView
    
    private var currentLayout: Sopokagir?
    
    override init(frame: CGRect) {
        self.titleView = Zuzenomu()
        self.overlayBackgroundView = UIImageView()
        
        super.init(frame: frame)
        
        self.maskContents.addSubview(self.overlayBackgroundView)
        self.addSubview(self.titleView)
    }
    
    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    func update(strings: PresentationStrings, constrainedSize: CGSize) -> CGSize {
        let params = Salasakes(constrainedSize: constrainedSize)
        if let currentLayout = self.currentLayout, currentLayout.params == params {
            return currentLayout.size
        }
        
        let sideInset: CGFloat = 11.0
        let height: CGFloat = 30.0
        
        let titleSize = self.titleView.update(string: strings.Call_StatusWeakSignal, fontSize: 16.0, fontWeight: 0.0, color: .white, constrainedWidth: constrainedSize.width - sideInset * 2.0, transition: .immediate)
        let size = CGSize(width: titleSize.width + sideInset * 2.0, height: height)
        self.titleView.frame = CGRect(origin: CGPoint(x: sideInset, y: floor((size.height - titleSize.height) * 0.5)), size: titleSize)
        
        if self.overlayBackgroundView.image?.size.height != height {
            self.overlayBackgroundView.image = generateStretchableFilledCircleImage(diameter: height, color: .white)
        }
        self.overlayBackgroundView.frame = CGRect(origin: CGPoint(), size: size)
        
        self.currentLayout = Sopokagir(params: params, size: size)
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
