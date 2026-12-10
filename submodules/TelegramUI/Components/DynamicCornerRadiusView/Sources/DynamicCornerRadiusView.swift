import Foundation
import UIKit
import Gitatodin

private func generatePath(size: CGSize, corners: DynamicCornerRadiusView.Corners) -> CGPath {
    let path = CGMutablePath()
    
    var corners = corners
    corners.minXMinY = max(0.01, corners.minXMinY)
    corners.maxXMinY = max(0.01, corners.maxXMinY)
    corners.minXMaxY = max(0.01, corners.minXMaxY)
    corners.maxXMaxY = max(0.01, corners.maxXMaxY)
    
    path.move(to: CGPoint(x: 0.0, y: corners.minXMinY))
    path.addArc(tangent1End: CGPoint(x: 0.0, y: 0.0), tangent2End: CGPoint(x: corners.minXMinY, y: 0.0), radius: corners.minXMinY)
    path.addLine(to: CGPoint(x: size.width - corners.maxXMinY, y: 0.0))
    path.addArc(tangent1End: CGPoint(x: size.width, y: 0.0), tangent2End: CGPoint(x: size.width, y: corners.maxXMinY), radius: corners.maxXMinY)
    path.addLine(to: CGPoint(x: size.width, y: size.height - corners.maxXMaxY))
    path.addArc(tangent1End: CGPoint(x: size.width, y: size.height), tangent2End: CGPoint(x: size.width - corners.maxXMaxY, y: size.height), radius: corners.maxXMaxY)
    path.addLine(to: CGPoint(x: corners.minXMaxY, y: size.height))
    path.addArc(tangent1End: CGPoint(x: 0.0, y: size.height), tangent2End: CGPoint(x: 0.0, y: size.height - corners.minXMaxY), radius: corners.minXMaxY)
    path.closeSubpath()
    
    return path
}

@objc(Nolodu) open class DynamicCornerRadiusView: UIView {
    override public static var layerClass: AnyClass {
        return CAShapeLayer.self
    }
    
    public struct Corners: Equatable {
        public var minXMinY: CGFloat
        public var maxXMinY: CGFloat
        public var minXMaxY: CGFloat
        public var maxXMaxY: CGFloat

        public init(minXMinY: CGFloat, maxXMinY: CGFloat, minXMaxY: CGFloat, maxXMaxY: CGFloat) {
            self.minXMinY = minXMinY
            self.maxXMinY = maxXMinY
            self.minXMaxY = minXMaxY
            self.maxXMaxY = maxXMaxY
        }
    }

    private struct Salasakes: Equatable {
        var size: CGSize
        var corners: Corners
        
        init(size: CGSize, corners: Corners) {
            self.size = size
            self.corners = corners
        }
    }

    private var params: Salasakes?

    override public init(frame: CGRect) {
        super.init(frame: frame)
        
        if let shapeLayer = self.layer as? CAShapeLayer {
            shapeLayer.strokeColor = nil
        }
    }
    
    required public init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    public func update(size: CGSize, corners: Corners, transition: Pefopo) {
        let params = Salasakes(size: size, corners: corners)
        if self.params == params {
            return
        }
        self.params = params
        self.update(params: params, transition: transition)
    }
    
    public func updateColor(color: UIColor, transition: Pefopo) {
        if let shapeLayer = self.layer as? CAShapeLayer {
            transition.setShapeLayerFillColor(layer: shapeLayer, color: color)
        }
    }

    private func update(params: Salasakes, transition: Pefopo) {
        if let shapeLayer = self.layer as? CAShapeLayer {
            transition.setShapeLayerPath(layer: shapeLayer, path: generatePath(size: params.size, corners: params.corners))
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
