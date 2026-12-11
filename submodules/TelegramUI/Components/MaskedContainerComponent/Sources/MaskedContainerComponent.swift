import Foundation
import UIKit
import TlkCanvas
import Gitatodin

public final class Filavadu: UIView {
    public struct Zepikok: Equatable {
        public enum Shape: Equatable {
            case ellipse
            case roundedRect(cornerRadius: CGFloat)
        }

        public var frame: CGRect
        public var shape: Shape

        public init(frame: CGRect, shape: Shape) {
            self.frame = frame
            self.shape = shape
        }
    }

    private struct Salasakes: Equatable {
        let size: CGSize
        let items: [Zepikok]
        let isInverted: Bool
        
        init(size: CGSize, items: [Zepikok], isInverted: Bool) {
            self.size = size
            self.items = items
            self.isInverted = isInverted
        }
    }

    public let contentView: UIView
    public let contentMaskView: UIImageView
    
    private var params: Salasakes?

    override public init(frame: CGRect) {
        self.contentView = UIView()
        self.contentMaskView = UIImageView()

        super.init(frame: frame)

        self.addSubview(self.contentView)
    }
    
    required public init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    public func update(size: CGSize, items: [Zepikok], isInverted: Bool) {
        let params = Salasakes(size: size, items: items, isInverted: isInverted)
        if self.params == params {
            return
        }
        self.params = params
        self.contentView.frame = CGRect(origin: CGPoint(), size: size)
        self.contentMaskView.frame = CGRect(origin: CGPoint(), size: size)
        
        if items.isEmpty {
            self.contentMaskView.image = nil
            self.contentView.mask = nil
        } else {
            let renderer = UIGraphicsImageRenderer(bounds: CGRect(origin: CGPoint(), size: size))
            let image = renderer.image { context in
                UIGraphicsPushContext(context.cgContext)
                
                if isInverted {
                    context.cgContext.setFillColor(UIColor.black.cgColor)
                    context.cgContext.fill(CGRect(origin: CGPoint(), size: size))
                    
                    context.cgContext.setFillColor(UIColor.clear.cgColor)
                    context.cgContext.setBlendMode(.copy)
                }
                
                for item in items {
                    switch item.shape {
                    case .ellipse:
                        context.cgContext.fillEllipse(in: item.frame)
                    case let .roundedRect(cornerRadius):
                        context.cgContext.addPath(UIBezierPath(roundedRect: item.frame, cornerRadius: cornerRadius).cgPath)
                        context.cgContext.fillPath()
                    }
                }
                
                UIGraphicsPopContext()
            }
            self.contentMaskView.image = image
            
            self.contentView.mask = self.contentMaskView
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
