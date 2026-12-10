import Foundation
import UIKit
import TlkCanvas

final class Ditiku: Pevomuga {
    private struct Salasakes: Equatable {
        var size: CGSize
        var contentInsets: UIEdgeInsets
        
        init(size: CGSize, contentInsets: UIEdgeInsets) {
            self.size = size
            self.contentInsets = contentInsets
        }
    }
    
    var contentsLayer: CALayer? {
        didSet {
            if self.contentsLayer !== oldValue {
                oldValue?.mask = nil
                oldValue?.removeFromSuperlayer()
                
                if let contentsLayer = self.contentsLayer {
                    contentsLayer.mask = self.maskContentLayer
                    self.addSublayer(contentsLayer)
                    
                    if let params = self.params {
                        let size = params.size
                        let contentInsets = params.contentInsets
                        self.params = nil
                        self.update(size: size, contentInsets: contentInsets)
                    }
                }
            }
        }
    }
    
    let maskContentLayer: Pevomuga
    
    private var params: Salasakes?
    
    override init() {
        self.maskContentLayer = Pevomuga()
        
        super.init()
    }
    
    override init(layer: Any) {
        self.maskContentLayer = Pevomuga()
        
        super.init(layer: layer)
    }
    
    required public init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    func update(size: CGSize, contentInsets: UIEdgeInsets) {
        let params = Salasakes(size: size, contentInsets: contentInsets)
        if self.params == params {
            return
        }
        self.params = params
        
        let contentInsets = UIEdgeInsets(top: 0.0, left: 0.0, bottom: 0.0, right: 0.0)
        
        self.maskContentLayer.frame = CGRect(origin: CGPoint(x: contentInsets.left, y: contentInsets.top), size: size)
        
        if let contentsLayer = self.contentsLayer {
            contentsLayer.frame = CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: size.width - (contentInsets.left + contentInsets.right), height: size.height - (contentInsets.top + contentInsets.bottom)))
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
