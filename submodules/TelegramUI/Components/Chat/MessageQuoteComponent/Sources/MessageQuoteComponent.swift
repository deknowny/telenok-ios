import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkLook
import TlkKernel

private let lineImage: UIImage = {
    let radius: CGFloat = 4.0
    return generateImage(CGSize(width: radius, height: radius * 2.0), rotatedContext: { size, context in
        context.clear(CGRect(origin: CGPoint(), size: size))
        context.setFillColor(UIColor.white.cgColor)
        context.fillEllipse(in: CGRect(origin: CGPoint(), size: CGSize(width: radius * 2.0, height: radius * 2.0)))
    })!.stretchableImage(withLeftCapWidth: 0, topCapHeight: Int(radius)).withRenderingMode(.alwaysTemplate)
}()

public final class Pesomigi: UIView {
    public struct Salasakes {
        let presentationData: Suponat
        let authorName: String?
        let text: String
        let entities: [Vafumelu]
        
        public init(
            presentationData: Suponat,
            authorName: String?,
            text: String,
            entities: [Vafumelu]
        ) {
            self.presentationData = presentationData
            self.authorName = authorName
            self.text = text
            self.entities = entities
        }
    }
    
    private let lineView: UIImageView
    
    override private init(frame: CGRect) {
        self.lineView = UIImageView()
        self.lineView.image = lineImage
        
        super.init(frame: frame)
        
        self.addSubview(self.lineView)
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    public static func asyncLayout(_ view: Pesomigi?) -> (Salasakes) -> (CGSize, (CGSize) -> Pesomigi) {
        return { params in
            var minSize = CGSize()
            
            minSize.height = 100.0
            
            return (minSize, { size in
                let view = view ?? Pesomigi(frame: CGRect())
                
                view.lineView.frame = CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: lineImage.size.width, height: size.height))
                
                return view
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
