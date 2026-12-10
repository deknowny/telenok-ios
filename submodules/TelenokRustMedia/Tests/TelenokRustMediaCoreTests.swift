import XCTest
import TelenokRustMediaCore

final class TelenokRustMediaCoreTests: XCTestCase {
    /// Reference BT.601/709 conversion (the formula vImage implements), clamped to 0...255.
    private func reference(y: Int, u: Int, v: Int, fullRange: Bool, bt709: Bool) -> (r: Int, g: Int, b: Int) {
        let kr = bt709 ? 0.2126 : 0.299
        let kb = bt709 ? 0.0722 : 0.114
        let kg = 1.0 - kr - kb
        let yy = fullRange ? Double(y) / 255.0 : (Double(y) - 16.0) / 219.0
        let pb = fullRange ? (Double(u) - 128.0) / 255.0 : (Double(u) - 128.0) / 224.0
        let pr = fullRange ? (Double(v) - 128.0) / 255.0 : (Double(v) - 128.0) / 224.0
        let r = yy + 2.0 * (1.0 - kr) * pr
        let b = yy + 2.0 * (1.0 - kb) * pb
        let g = (yy - kr * r - kb * b) / kg
        func clamp(_ x: Double) -> Int {
            return max(0, min(255, Int((x * 255.0).rounded())))
        }
        return (clamp(r), clamp(g), clamp(b))
    }

    private func convert(width: Int, height: Int, y: [UInt8], u: [UInt8], v: [UInt8], alpha: [UInt8]?, matrix: UInt32, fullRange: Bool) -> [UInt8]? {
        var out = [UInt8](repeating: 0, count: width * height * 4)
        let ok = y.withUnsafeBytes { yb in
            u.withUnsafeBytes { ub in
                v.withUnsafeBytes { vb in
                    out.withUnsafeMutableBytes { ob -> Bool in
                        let yp = TelenokPlane8(base: yb.baseAddress!, width: width, height: height, bytesPerRow: width)
                        let up = TelenokPlane8(base: ub.baseAddress!, width: width / 2, height: height / 2, bytesPerRow: width / 2)
                        let vp = TelenokPlane8(base: vb.baseAddress!, width: width / 2, height: height / 2, bytesPerRow: width / 2)
                        if let alpha {
                            return alpha.withUnsafeBytes { ab in
                                let ap = TelenokPlane8(base: ab.baseAddress!, width: width, height: height, bytesPerRow: width)
                                return TelenokYUVAConverter.convert420(y: yp, u: up, v: vp, alpha: ap, matrix: matrix, fullRange: fullRange, destination: ob.baseAddress!, destinationBytesPerRow: width * 4)
                            }
                        }
                        return TelenokYUVAConverter.convert420(y: yp, u: up, v: vp, alpha: nil, matrix: matrix, fullRange: fullRange, destination: ob.baseAddress!, destinationBytesPerRow: width * 4)
                    }
                }
            }
        }
        return ok ? out : nil
    }

    func testColorsMatchTheFormula() {
        // 2x2 blocks of one colour each, 8x2 picture: four colours.
        let width = 8
        let height = 2
        let colours: [(UInt8, UInt8, UInt8)] = [(16, 128, 128), (235, 128, 128), (81, 90, 240), (145, 54, 34)]
        for fullRange in [false, true] {
            for matrix: UInt32 in [6, 1] {
                var y = [UInt8](repeating: 0, count: width * height)
                var u = [UInt8](repeating: 0, count: width / 2)
                var v = [UInt8](repeating: 0, count: width / 2)
                for (i, c) in colours.enumerated() {
                    for dy in 0 ..< 2 {
                        for dx in 0 ..< 2 {
                            y[dy * width + i * 2 + dx] = c.0
                        }
                    }
                    u[i] = c.1
                    v[i] = c.2
                }
                guard let out = self.convert(width: width, height: height, y: y, u: u, v: v, alpha: nil, matrix: matrix, fullRange: fullRange) else {
                    XCTFail("conversion refused")
                    return
                }
                for (i, c) in colours.enumerated() {
                    let ref = self.reference(y: Int(c.0), u: Int(c.1), v: Int(c.2), fullRange: fullRange, bt709: matrix == 1)
                    let p = (i * 2) * 4
                    // BGRA bytes; vImage rounds in fixed point, so allow 2 levels.
                    XCTAssertLessThanOrEqual(abs(Int(out[p + 2]) - ref.r), 2, "R of colour \(i) matrix \(matrix) full \(fullRange)")
                    XCTAssertLessThanOrEqual(abs(Int(out[p + 1]) - ref.g), 2, "G of colour \(i) matrix \(matrix) full \(fullRange)")
                    XCTAssertLessThanOrEqual(abs(Int(out[p + 0]) - ref.b), 2, "B of colour \(i) matrix \(matrix) full \(fullRange)")
                    XCTAssertEqual(out[p + 3], 255)
                }
            }
        }
    }

    func testAlphaPlaneIsCopiedAsIs() {
        let width = 4
        let height = 2
        let y = [UInt8](repeating: 128, count: width * height)
        let u = [UInt8](repeating: 128, count: 2)
        let v = [UInt8](repeating: 128, count: 2)
        let alpha: [UInt8] = [0, 1, 127, 128, 200, 254, 255, 16]
        guard let out = self.convert(width: width, height: height, y: y, u: u, v: v, alpha: alpha, matrix: 6, fullRange: false) else {
            XCTFail("conversion refused")
            return
        }
        for i in 0 ..< width * height {
            XCTAssertEqual(out[i * 4 + 3], alpha[i])
        }
    }

    func testOddSizesAreRefused() {
        let y = [UInt8](repeating: 0, count: 9)
        let u = [UInt8](repeating: 0, count: 4)
        let v = [UInt8](repeating: 0, count: 4)
        XCTAssertNil(self.convert(width: 3, height: 3, y: y, u: u, v: v, alpha: nil, matrix: 6, fullRange: false))
    }
}
