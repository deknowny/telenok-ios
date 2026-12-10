import Foundation
import UIKit
import TlkCanvas
import Gitatodin

final class Benefagip: Pevomuga {
    struct Salasakes: Equatable {
        var size: CGSize
        var cornerRadius: CGFloat
        var isExpanded: Bool
        
        init(size: CGSize, cornerRadius: CGFloat, isExpanded: Bool) {
            self.size = size
            self.cornerRadius = cornerRadius
            self.isExpanded = isExpanded
        }
    }
    
    private(set) var params: Salasakes?
    private var rasterizedImage: UIImage?
    private var isAnimating: Bool = false
    
    var image: UIImage? {
        didSet {
            if self.image !== oldValue {
                self.updateImage()
            }
        }
    }
    
    override init() {
        super.init()
        
        self.contentsGravity = .resizeAspectFill
        self.masksToBounds = true
    }
    
    override init(layer: Any) {
        super.init(layer: layer)
    }
    
    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    private func updateImage() {
        guard let params else {
            return
        }
        
        if self.isAnimating || params.isExpanded {
            self.contents = self.image?.cgImage
        } else {
            self.contents = self.image.flatMap({ image -> UIImage? in
                let imageSize = CGSize(width: min(params.size.width, params.size.height), height: min(params.size.width, params.size.height))
                
                return generateImage(imageSize, contextGenerator: { size, context in
                    context.clear(CGRect(origin: CGPoint(), size: size))
                    if params.cornerRadius == size.width * 0.5 {
                        context.addEllipse(in: CGRect(origin: CGPoint(), size: size))
                    } else {
                        context.addPath(UIBezierPath(roundedRect: CGRect(origin: CGPoint(), size: size), cornerRadius: params.cornerRadius).cgPath)
                    }
                    context.clip()
                    
                    if let cgImage = image.cgImage {
                        context.draw(cgImage, in: CGRect(origin: CGPoint(), size: size))
                    }
                })
            })?.cgImage
        }
    }
    
    func update(size: CGSize, isExpanded: Bool, cornerRadius: CGFloat, transition: Pefopo) {
        let params = Salasakes(size: size, cornerRadius: cornerRadius, isExpanded: isExpanded)
        if self.params == params {
            return
        }
        let previousCornerRadius = self.params?.cornerRadius
        self.params = params
        
        if previousCornerRadius != params.cornerRadius {
            self.masksToBounds = true
            self.isAnimating = true
            self.updateImage()
            
            if let previousCornerRadius, self.animation(forKey: "cornerRadius") == nil {
                self.cornerRadius = previousCornerRadius
            }
            transition.setCornerRadius(layer: self, cornerRadius: cornerRadius, completion: { [weak self] completed in
                guard let self, completed else {
                    return
                }
                
                self.isAnimating = false
                self.masksToBounds = false
                self.cornerRadius = 0.0
                
                self.updateImage()
            })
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
