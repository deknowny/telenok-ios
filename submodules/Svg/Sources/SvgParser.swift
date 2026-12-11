import Foundation

// Our SVG geometry reader. It turns an SVG document into shapes made of cubic
// Bézier sub-paths, exactly as the stock renderer saw them (stock:
// submodules/Svg/LegacyImpl/Sources/nanosvg.h@telenok-main): single-precision
// geometry, lines and arcs as cubic segments, sub-paths of a shape kept newest
// first, presentation attributes of a shape element applied twice (so its
// `transform` composes with itself), viewBox scaling with alignment "none"
// unless `preserveAspectRatio` says otherwise. Only what the renderers in this
// module read is kept: geometry, visibility, opacity, paint present/absent,
// stroke parameters and fill rule.

struct SvgShape {
    enum LineCap: UInt8 { case butt = 0, round = 1, square = 2 }
    enum LineJoin: UInt8 { case miter = 0, round = 1, bevel = 2 }

    struct SubPath {
        // x0, y0, then (c1x, c1y, c2x, c2y, x, y) per cubic segment.
        var points: [Float]
        var closed: Bool
        var bounds: (Float, Float, Float, Float)

        var pointCount: Int { return points.count / 2 }
    }

    var paths: [SubPath]
    var opacity: Float
    var hasFill: Bool
    var hasStroke: Bool
    var strokeWidth: Float
    var miterLimit: Float
    var lineCap: LineCap
    var lineJoin: LineJoin
    var evenOdd: Bool
    var visible: Bool
    var bounds: (Float, Float, Float, Float)
}

struct SvgDocument {
    var width: Float
    var height: Float
    var shapes: [SvgShape]
}

private let svgKappa90: Float = 0.5522847493
private let svgMaxAttrStack = 128
private let svgMaxXmlAttributes = 256
private let svgDpi: Float = 96.0

@inline(__always) private func svgIsSpace(_ c: UInt8) -> Bool {
    // strchr(" \t\n\v\f\r", c) is non-null for the terminator too.
    return c == 32 || c == 9 || c == 10 || c == 11 || c == 12 || c == 13 || c == 0
}

@inline(__always) private func svgIsDigit(_ c: UInt8) -> Bool {
    return c >= 48 && c <= 57
}

@inline(__always) private func svgIsNum(_ c: UInt8) -> Bool {
    return svgIsDigit(c) || c == 43 || c == 45 || c == 46 || c == 101 || c == 69 || c == 0
}

/// C-string view: reading past the end yields the terminator.
private struct SvgBytes {
    let bytes: [UInt8]

    init(_ bytes: [UInt8]) {
        if let zero = bytes.firstIndex(of: 0) {
            self.bytes = Array(bytes[..<zero])
        } else {
            self.bytes = bytes
        }
    }

    init(_ string: String) {
        self.init(Array(string.utf8))
    }

    @inline(__always) subscript(_ index: Int) -> UInt8 {
        return index >= 0 && index < self.bytes.count ? self.bytes[index] : 0
    }

    var count: Int { return self.bytes.count }

    func slice(_ from: Int, _ to: Int) -> SvgBytes {
        let lower = max(0, min(from, self.bytes.count))
        let upper = max(lower, min(to, self.bytes.count))
        return SvgBytes(Array(self.bytes[lower ..< upper]))
    }

    func suffix(from: Int) -> SvgBytes {
        return self.slice(from, self.bytes.count)
    }

    func equals(_ string: String) -> Bool {
        return self.bytes.elementsEqual(string.utf8)
    }

    func hasPrefix(_ string: String, at index: Int = 0) -> Bool {
        var i = index
        for c in string.utf8 {
            if self[i] != c {
                return false
            }
            i += 1
        }
        return true
    }

    func contains(_ string: String) -> Bool {
        let needle = Array(string.utf8)
        if needle.isEmpty {
            return true
        }
        if needle.count > self.bytes.count {
            return false
        }
        for start in 0 ... (self.bytes.count - needle.count) {
            if Array(self.bytes[start ..< start + needle.count]) == needle {
                return true
            }
        }
        return false
    }

    func truncated(_ limit: Int) -> SvgBytes {
        if self.bytes.count <= limit {
            return self
        }
        return SvgBytes(Array(self.bytes[0 ..< limit]))
    }
}

// MARK: - Numbers

private func svgParseDigitsClamped(_ s: SvgBytes, _ start: Int) -> (value: Int64, end: Int) {
    var i = start
    var value: Int64 = 0
    var overflow = false
    while svgIsDigit(s[i]) {
        if !overflow {
            let (m, o1) = value.multipliedReportingOverflow(by: 10)
            let (a, o2) = m.addingReportingOverflow(Int64(s[i] - 48))
            if o1 || o2 {
                overflow = true
                value = Int64.max
            } else {
                value = a
            }
        }
        i += 1
    }
    return (value, i)
}

/// Locale-free string to number, digit for digit as the stock reader did it.
private func svgAtof(_ s: SvgBytes, _ start: Int = 0) -> Double {
    var cur = start
    var res = 0.0
    var sign = 1.0
    var hasIntPart = false
    var hasFracPart = false

    if s[cur] == 43 {
        cur += 1
    } else if s[cur] == 45 {
        sign = -1.0
        cur += 1
    }

    if svgIsDigit(s[cur]) {
        let (value, end) = svgParseDigitsClamped(s, cur)
        if end != cur {
            res = Double(value)
            hasIntPart = true
            cur = end
        }
    }

    if s[cur] == 46 {
        cur += 1
        if svgIsDigit(s[cur]) {
            let (value, end) = svgParseDigitsClamped(s, cur)
            if end != cur {
                res += Double(value) / pow(10.0, Double(end - cur))
                hasFracPart = true
                cur = end
            }
        }
    }

    if !hasIntPart && !hasFracPart {
        return 0.0
    }

    if s[cur] == 101 || s[cur] == 69 {
        cur += 1
        // strtol: optional white space, optional sign, at least one digit.
        var i = cur
        while s[i] != 0 && svgIsSpace(s[i]) {
            i += 1
        }
        var expSign: Int64 = 1
        if s[i] == 43 {
            i += 1
        } else if s[i] == 45 {
            expSign = -1
            i += 1
        }
        if svgIsDigit(s[i]) {
            let (value, _) = svgParseDigitsClamped(s, i)
            let exponent = value == Int64.max ? (expSign > 0 ? Int64.max : Int64.min) : value * expSign
            res *= pow(10.0, Double(exponent))
        }
    }

    return res * sign
}

/// Copies one number token (at most `size - 1` bytes) and returns where it ended.
private func svgParseNumber(_ s: SvgBytes, _ start: Int, size: Int = 64) -> (token: SvgBytes, end: Int) {
    let last = size - 1
    var out: [UInt8] = []
    var i = start
    func put(_ c: UInt8) {
        if out.count < last {
            out.append(c)
        }
    }
    if s[i] == 45 || s[i] == 43 {
        put(s[i])
        i += 1
    }
    while s[i] != 0 && svgIsDigit(s[i]) {
        put(s[i])
        i += 1
    }
    if s[i] == 46 {
        put(s[i])
        i += 1
        while s[i] != 0 && svgIsDigit(s[i]) {
            put(s[i])
            i += 1
        }
    }
    if (s[i] == 101 || s[i] == 69) && (s[i + 1] != 109 && s[i + 1] != 120) {
        put(s[i])
        i += 1
        if s[i] == 45 || s[i] == 43 {
            put(s[i])
            i += 1
        }
        while s[i] != 0 && svgIsDigit(s[i]) {
            put(s[i])
            i += 1
        }
    }
    return (SvgBytes(out), i)
}

private func svgNextPathItem(_ s: SvgBytes, _ start: Int) -> (item: SvgBytes, end: Int) {
    var i = start
    while s[i] != 0 && (svgIsSpace(s[i]) || s[i] == 44) {
        i += 1
    }
    if s[i] == 0 {
        return (SvgBytes([]), i)
    }
    if s[i] == 45 || s[i] == 43 || s[i] == 46 || svgIsDigit(s[i]) {
        let number = svgParseNumber(s, i)
        return (number.token, number.end)
    }
    return (SvgBytes([s[i]]), i + 1)
}

// MARK: - Transforms

/// [a, b, c, d, tx, ty]; x' = a·x + c·y + tx, y' = b·x + d·y + ty.
private typealias SvgTransform = [Float]

private let svgIdentity: SvgTransform = [1.0, 0.0, 0.0, 1.0, 0.0, 0.0]

private func svgMultiply(_ t: inout SvgTransform, _ s: SvgTransform) {
    let t0 = t[0] * s[0] + t[1] * s[2]
    let t2 = t[2] * s[0] + t[3] * s[2]
    let t4 = t[4] * s[0] + t[5] * s[2] + s[4]
    t[1] = t[0] * s[1] + t[1] * s[3]
    t[3] = t[2] * s[1] + t[3] * s[3]
    t[5] = t[4] * s[1] + t[5] * s[3] + s[5]
    t[0] = t0
    t[2] = t2
    t[4] = t4
}

private func svgPremultiply(_ t: inout SvgTransform, _ s: SvgTransform) {
    var s2 = s
    svgMultiply(&s2, t)
    t = s2
}

@inline(__always) private func svgApply(_ t: SvgTransform, _ x: Float, _ y: Float) -> (Float, Float) {
    return (x * t[0] + y * t[2] + t[4], x * t[1] + y * t[3] + t[5])
}

@inline(__always) private func svgApplyVector(_ t: SvgTransform, _ x: Float, _ y: Float) -> (Float, Float) {
    return (x * t[0] + y * t[2], x * t[1] + y * t[3])
}

/// Returns the argument count and how far the caller advances (to the ')'),
/// or nil when there are more arguments than the function takes.
private func svgTransformArgs(_ s: SvgBytes, _ start: Int, maxCount: Int) -> (args: [Float], advance: Int)? {
    var ptr = start
    while s[ptr] != 0 && s[ptr] != 40 {
        ptr += 1
    }
    if s[ptr] == 0 {
        return ([], 1)
    }
    var end = ptr
    while s[end] != 0 && s[end] != 41 {
        end += 1
    }
    if s[end] == 0 {
        return ([], 1)
    }
    var args: [Float] = []
    while ptr < end {
        let c = s[ptr]
        if c == 45 || c == 43 || c == 46 || svgIsDigit(c) {
            if args.count >= maxCount {
                return nil
            }
            let (token, next) = svgParseNumber(s, ptr)
            args.append(Float(svgAtof(token)))
            ptr = next
        } else {
            ptr += 1
        }
    }
    return (args, end - start)
}

private func svgParseTransform(_ s: SvgBytes) -> SvgTransform {
    var xform = svgIdentity
    // The previous step's matrix stays when matrix() has not exactly six numbers.
    var t = svgIdentity
    var i = 0
    while s[i] != 0 {
        let parsed: (args: [Float], advance: Int)?
        if s.hasPrefix("matrix", at: i) {
            parsed = svgTransformArgs(s, i, maxCount: 6)
            if let parsed, parsed.args.count == 6 {
                t = parsed.args
            }
        } else if s.hasPrefix("translate", at: i) {
            parsed = svgTransformArgs(s, i, maxCount: 2)
            if let parsed {
                let tx = parsed.args.count > 0 ? parsed.args[0] : 0.0
                let ty = parsed.args.count > 1 ? parsed.args[1] : 0.0
                t = [1.0, 0.0, 0.0, 1.0, tx, ty]
            }
        } else if s.hasPrefix("scale", at: i) {
            parsed = svgTransformArgs(s, i, maxCount: 2)
            if let parsed {
                let sx = parsed.args.count > 0 ? parsed.args[0] : 0.0
                let sy = parsed.args.count > 1 ? parsed.args[1] : sx
                t = [sx, 0.0, 0.0, sy, 0.0, 0.0]
            }
        } else if s.hasPrefix("rotate", at: i) {
            parsed = svgTransformArgs(s, i, maxCount: 3)
            if let parsed {
                let angle = parsed.args.count > 0 ? parsed.args[0] : 0.0
                let cx = parsed.args.count > 1 ? parsed.args[1] : 0.0
                let cy = parsed.args.count > 2 ? parsed.args[2] : 0.0
                var m = svgIdentity
                if parsed.args.count > 1 {
                    svgMultiply(&m, [1.0, 0.0, 0.0, 1.0, -cx, -cy])
                }
                let a = angle / 180.0 * Float.pi
                let cs = cos(a)
                let sn = sin(a)
                svgMultiply(&m, [cs, sn, -sn, cs, 0.0, 0.0])
                if parsed.args.count > 1 {
                    svgMultiply(&m, [1.0, 0.0, 0.0, 1.0, cx, cy])
                }
                t = m
            }
        } else if s.hasPrefix("skewX", at: i) {
            parsed = svgTransformArgs(s, i, maxCount: 1)
            if let parsed {
                let a = (parsed.args.first ?? 0.0) / 180.0 * Float.pi
                t = [1.0, 0.0, tan(a), 1.0, 0.0, 0.0]
            }
        } else if s.hasPrefix("skewY", at: i) {
            parsed = svgTransformArgs(s, i, maxCount: 1)
            if let parsed {
                let a = (parsed.args.first ?? 0.0) / 180.0 * Float.pi
                t = [1.0, tan(a), 0.0, 1.0, 0.0, 0.0]
            }
        } else {
            i += 1
            continue
        }
        guard let parsed else {
            // Too many arguments: the stock reader never got past this point.
            i += 1
            continue
        }
        i += parsed.advance
        svgPremultiply(&xform, t)
    }
    return xform
}

// MARK: - Curve bounds

private func svgEvalBezier(_ t: Double, _ p0: Double, _ p1: Double, _ p2: Double, _ p3: Double) -> Double {
    let it = 1.0 - t
    return it * it * it * p0 + 3.0 * it * it * t * p1 + 3.0 * it * t * t * p2 + t * t * t * p3
}

private func svgCurveBounds(_ curve: [Float]) -> (Float, Float, Float, Float) {
    let epsilon = 1e-12
    var bounds: [Float] = [
        min(curve[0], curve[6]),
        min(curve[1], curve[7]),
        max(curve[0], curve[6]),
        max(curve[1], curve[7])
    ]
    func inBounds(_ x: Float, _ y: Float) -> Bool {
        return x >= bounds[0] && x <= bounds[2] && y >= bounds[1] && y <= bounds[3]
    }
    if inBounds(curve[2], curve[3]) && inBounds(curve[4], curve[5]) {
        return (bounds[0], bounds[1], bounds[2], bounds[3])
    }
    for i in 0 ..< 2 {
        let v0 = Double(curve[0 + i])
        let v1 = Double(curve[2 + i])
        let v2 = Double(curve[4 + i])
        let v3 = Double(curve[6 + i])
        let a = -3.0 * v0 + 9.0 * v1 - 9.0 * v2 + 3.0 * v3
        let b = 6.0 * v0 - 12.0 * v1 + 6.0 * v2
        let c = 3.0 * v1 - 3.0 * v0
        var roots: [Double] = []
        if abs(a) < epsilon {
            if abs(b) > epsilon {
                let t = -c / b
                if t > epsilon && t < 1.0 - epsilon {
                    roots.append(t)
                }
            }
        } else {
            let b2ac = b * b - 4.0 * c * a
            if b2ac > epsilon {
                var t = (-b + sqrt(b2ac)) / (2.0 * a)
                if t > epsilon && t < 1.0 - epsilon {
                    roots.append(t)
                }
                t = (-b - sqrt(b2ac)) / (2.0 * a)
                if t > epsilon && t < 1.0 - epsilon {
                    roots.append(t)
                }
            }
        }
        for root in roots {
            let v = Float(svgEvalBezier(root, v0, v1, v2, v3))
            bounds[0 + i] = min(bounds[0 + i], v)
            bounds[2 + i] = max(bounds[2 + i], v)
        }
    }
    return (bounds[0], bounds[1], bounds[2], bounds[3])
}

// MARK: - Parser

private struct SvgAttributes {
    var xform: SvgTransform = svgIdentity
    var opacity: Float = 1.0
    var fillGradient = SvgBytes([])
    var strokeGradient = SvgBytes([])
    var strokeWidth: Float = 1.0
    var lineJoin: SvgShape.LineJoin = .miter
    var lineCap: SvgShape.LineCap = .butt
    var miterLimit: Float = 4.0
    var evenOdd = false
    var fontSize: Float = 0.0
    var stopOffset: Float = 0.0
    // 0 none, 1 colour, 2 gradient reference.
    var hasFill: UInt8 = 1
    var hasStroke: UInt8 = 0
    var visible = true
}

private struct SvgGradientInfo {
    var id: SvgBytes
    var ref: SvgBytes
    var stopCount: Int
}

private enum SvgUnits {
    case user, px, pt, pc, mm, cm, inch, percent, em, ex
}

private final class SvgParser {
    private var attrStack: [SvgAttributes] = [SvgAttributes()]
    private var attrHead = 0
    private var points: [Float] = []
    private var pathList: [SvgShape.SubPath] = []
    private var shapes: [SvgShape] = []
    // Newest first, as the stock list was kept.
    private var gradients: [SvgGradientInfo] = []
    private var imageWidth: Float = 0.0
    private var imageHeight: Float = 0.0
    private var viewMinX: Float = 0.0
    private var viewMinY: Float = 0.0
    private var viewWidth: Float = 0.0
    private var viewHeight: Float = 0.0
    // 0 min, 1 mid, 2 max; type 0 none, 1 meet, 2 slice.
    private var alignX = 0
    private var alignY = 0
    private var alignType = 0
    private var defsFlag = false

    private var attr: SvgAttributes {
        get { return self.attrStack[self.attrHead] }
        set { self.attrStack[self.attrHead] = newValue }
    }

    private func pushAttr() {
        if self.attrHead < svgMaxAttrStack - 1 {
            let current = self.attrStack[self.attrHead]
            self.attrHead += 1
            if self.attrHead < self.attrStack.count {
                self.attrStack[self.attrHead] = current
            } else {
                self.attrStack.append(current)
            }
        }
    }

    private func popAttr() {
        if self.attrHead > 0 {
            self.attrHead -= 1
        }
    }

    // MARK: Path building

    private func addPoint(_ x: Float, _ y: Float) {
        self.points.append(x)
        self.points.append(y)
    }

    private func moveTo(_ x: Float, _ y: Float) {
        if !self.points.isEmpty {
            self.points[self.points.count - 2] = x
            self.points[self.points.count - 1] = y
        } else {
            self.addPoint(x, y)
        }
    }

    private func lineTo(_ x: Float, _ y: Float) {
        if !self.points.isEmpty {
            let px = self.points[self.points.count - 2]
            let py = self.points[self.points.count - 1]
            let dx = x - px
            let dy = y - py
            self.addPoint(px + dx / 3.0, py + dy / 3.0)
            self.addPoint(x - dx / 3.0, y - dy / 3.0)
            self.addPoint(x, y)
        }
    }

    private func cubicTo(_ c1x: Float, _ c1y: Float, _ c2x: Float, _ c2y: Float, _ x: Float, _ y: Float) {
        self.addPoint(c1x, c1y)
        self.addPoint(c2x, c2y)
        self.addPoint(x, y)
    }

    private func addPath(closed: Bool) {
        let count = self.points.count / 2
        if count < 4 {
            return
        }
        let xform = self.attr.xform
        var pts = [Float](repeating: 0.0, count: count * 2)
        for i in 0 ..< count {
            let (x, y) = svgApply(xform, self.points[i * 2], self.points[i * 2 + 1])
            pts[i * 2] = x
            pts[i * 2 + 1] = y
        }
        var bounds: (Float, Float, Float, Float) = (0.0, 0.0, 0.0, 0.0)
        var i = 0
        while i < count - 1 {
            let b = svgCurveBounds(Array(pts[i * 2 ..< i * 2 + 8]))
            if i == 0 {
                bounds = b
            } else {
                bounds = (min(bounds.0, b.0), min(bounds.1, b.1), max(bounds.2, b.2), max(bounds.3, b.3))
            }
            i += 3
        }
        self.pathList.insert(SvgShape.SubPath(points: pts, closed: closed, bounds: bounds), at: 0)
    }

    private func findGradient(_ id: SvgBytes) -> SvgGradientInfo? {
        return self.gradients.first(where: { $0.id.bytes == id.bytes })
    }

    /// Whether a `url(#id)` paint resolves to a gradient with stops.
    private func gradientResolves(_ id: SvgBytes) -> Bool {
        guard var ref = self.findGradient(id) else {
            return false
        }
        // The stock walk followed references without a bound; a cycle hung it.
        for _ in 0 ..< 1024 {
            if ref.stopCount > 0 {
                return true
            }
            guard let next = self.findGradient(ref.ref) else {
                return false
            }
            ref = next
        }
        return false
    }

    private func addShape() {
        if self.pathList.isEmpty {
            return
        }
        let attr = self.attr
        let xf = attr.xform
        let sx = (xf[0] * xf[0] + xf[2] * xf[2]).squareRoot()
        let sy = (xf[1] * xf[1] + xf[3] * xf[3]).squareRoot()
        let scale = (sx + sy) * 0.5

        let paths = self.pathList
        self.pathList = []

        var bounds = paths[0].bounds
        for path in paths.dropFirst() {
            bounds = (min(bounds.0, path.bounds.0), min(bounds.1, path.bounds.1), max(bounds.2, path.bounds.2), max(bounds.3, path.bounds.3))
        }

        let hasFill: Bool
        switch attr.hasFill {
        case 0:
            hasFill = false
        case 1:
            hasFill = true
        default:
            hasFill = self.gradientResolves(attr.fillGradient)
        }
        let hasStroke: Bool
        switch attr.hasStroke {
        case 0:
            hasStroke = false
        case 1:
            hasStroke = true
        default:
            hasStroke = self.gradientResolves(attr.strokeGradient)
        }

        self.shapes.append(SvgShape(
            paths: paths,
            opacity: attr.opacity,
            hasFill: hasFill,
            hasStroke: hasStroke,
            strokeWidth: attr.strokeWidth * scale,
            miterLimit: attr.miterLimit,
            lineCap: attr.lineCap,
            lineJoin: attr.lineJoin,
            evenOdd: attr.evenOdd,
            visible: attr.visible,
            bounds: bounds
        ))
    }

    // MARK: Units

    private func actualLength() -> Float {
        let w = self.viewWidth
        let h = self.viewHeight
        return (w * w + h * h).squareRoot() / Float(2.0).squareRoot()
    }

    private func parseUnits(_ s: SvgBytes, _ i: Int) -> SvgUnits {
        let c0 = s[i]
        let c1 = s[i + 1]
        if c0 == 112 && c1 == 120 { return .px }
        if c0 == 112 && c1 == 116 { return .pt }
        if c0 == 112 && c1 == 99 { return .pc }
        if c0 == 109 && c1 == 109 { return .mm }
        if c0 == 99 && c1 == 109 { return .cm }
        if c0 == 105 && c1 == 110 { return .inch }
        if c0 == 37 { return .percent }
        if c0 == 101 && c1 == 109 { return .em }
        if c0 == 101 && c1 == 120 { return .ex }
        return .user
    }

    private func toPixels(_ value: Float, _ units: SvgUnits, orig: Float, length: Float) -> Float {
        switch units {
        case .user, .px:
            return value
        case .pt:
            return value / 72.0 * svgDpi
        case .pc:
            return value / 6.0 * svgDpi
        case .mm:
            return value / 25.4 * svgDpi
        case .cm:
            return value / 2.54 * svgDpi
        case .inch:
            return value * svgDpi
        case .em:
            return value * self.attr.fontSize
        case .ex:
            return value * self.attr.fontSize * 0.52
        case .percent:
            return orig + value / 100.0 * length
        }
    }

    private func parseCoordinate(_ s: SvgBytes, orig: Float, length: Float) -> Float {
        let (token, end) = svgParseNumber(s, 0)
        let units = self.parseUnits(s, end)
        return self.toPixels(Float(svgAtof(token)), units, orig: orig, length: length)
    }

    private func parseOpacity(_ s: SvgBytes) -> Float {
        var value = Float(svgAtof(s))
        if value < 0.0 {
            value = 0.0
        }
        if value > 1.0 {
            value = 1.0
        }
        return value
    }

    private func parseUrl(_ s: SvgBytes) -> SvgBytes {
        var i = 4
        if s[i] == 35 {
            i += 1
        }
        var out: [UInt8] = []
        while out.count < 63 && s[i] != 41 && s[i] != 0 {
            out.append(s[i])
            i += 1
        }
        return SvgBytes(out)
    }

    // MARK: Attributes

    /// Applies a presentation attribute; false when the name is not one.
    @discardableResult
    private func parseAttr(_ name: SvgBytes, _ value: SvgBytes) -> Bool {
        let key = String(decoding: name.bytes, as: UTF8.self)
        switch key {
        case "style":
            self.parseStyle(value)
        case "display":
            if value.equals("none") {
                self.attr.visible = false
            }
        case "fill":
            if value.equals("none") {
                self.attr.hasFill = 0
            } else if value.hasPrefix("url(") {
                self.attr.hasFill = 2
                self.attr.fillGradient = self.parseUrl(value)
            } else {
                self.attr.hasFill = 1
            }
        case "opacity":
            self.attr.opacity = self.parseOpacity(value)
        case "stroke":
            if value.equals("none") {
                self.attr.hasStroke = 0
            } else if value.hasPrefix("url(") {
                self.attr.hasStroke = 2
                self.attr.strokeGradient = self.parseUrl(value)
            } else {
                self.attr.hasStroke = 1
            }
        case "stroke-width":
            self.attr.strokeWidth = self.parseCoordinate(value, orig: 0.0, length: self.actualLength())
        case "stroke-linecap":
            if value.equals("round") {
                self.attr.lineCap = .round
            } else if value.equals("square") {
                self.attr.lineCap = .square
            } else {
                self.attr.lineCap = .butt
            }
        case "stroke-linejoin":
            if value.equals("round") {
                self.attr.lineJoin = .round
            } else if value.equals("bevel") {
                self.attr.lineJoin = .bevel
            } else {
                self.attr.lineJoin = .miter
            }
        case "stroke-miterlimit":
            var limit = Float(svgAtof(value))
            if limit < 0.0 {
                limit = 0.0
            }
            self.attr.miterLimit = limit
        case "fill-rule":
            self.attr.evenOdd = value.equals("evenodd")
        case "font-size":
            self.attr.fontSize = self.parseCoordinate(value, orig: 0.0, length: self.actualLength())
        case "transform":
            let t = svgParseTransform(value)
            svgPremultiply(&self.attr.xform, t)
        case "offset":
            self.attr.stopOffset = self.parseCoordinate(value, orig: 0.0, length: 1.0)
        case "fill-opacity", "stroke-opacity", "stroke-dasharray", "stroke-dashoffset", "stop-color", "stop-opacity", "id":
            // Colours, dashes and ids do not reach our renderers.
            break
        default:
            return false
        }
        return true
    }

    private func parseNameValue(_ s: SvgBytes, _ start: Int, _ end: Int) {
        var str = start
        while str < end && s[str] != 58 {
            str += 1
        }
        if str >= end {
            // No ':' — the stock reader built a name that matched nothing.
            return
        }
        var val = str
        while str > start && (s[str] == 58 || svgIsSpace(s[str])) {
            str -= 1
        }
        str += 1
        let name = s.slice(start, str).truncated(511)
        while val < end && (s[val] == 58 || svgIsSpace(s[val])) {
            val += 1
        }
        let value = s.slice(val, end).truncated(511)
        self.parseAttr(name, value)
    }

    private func parseStyle(_ s: SvgBytes) {
        var i = 0
        while s[i] != 0 {
            while s[i] != 0 && svgIsSpace(s[i]) {
                i += 1
            }
            let start = i
            while s[i] != 0 && s[i] != 59 {
                i += 1
            }
            var end = i
            while end > start && (s[end] == 59 || svgIsSpace(s[end])) {
                end -= 1
            }
            end += 1
            self.parseNameValue(s, start, end)
            if s[i] != 0 {
                i += 1
            }
        }
    }

    private func parseAttribs(_ attrs: [(SvgBytes, SvgBytes)]) {
        for (name, value) in attrs {
            if name.equals("style") {
                self.parseStyle(value)
            } else {
                self.parseAttr(name, value)
            }
        }
    }

    // MARK: Elements

    private static func argsPerElement(_ cmd: UInt8) -> Int {
        switch cmd {
        case 118, 86, 104, 72: // v V h H
            return 1
        case 109, 77, 108, 76, 116, 84: // m M l L t T
            return 2
        case 113, 81, 115, 83: // q Q s S
            return 4
        case 99, 67: // c C
            return 6
        case 97, 65: // a A
            return 7
        default:
            return 0
        }
    }

    private func pathArcTo(_ cpx: inout Float, _ cpy: inout Float, _ args: [Float], relative: Bool) {
        var rx = abs(args[0])
        var ry = abs(args[1])
        let rotx = args[2] / 180.0 * Float.pi
        let fa = abs(args[3]) > 1e-6 ? 1 : 0
        let fs = abs(args[4]) > 1e-6 ? 1 : 0
        let x1 = cpx
        let y1 = cpy
        let x2: Float
        let y2: Float
        if relative {
            x2 = cpx + args[5]
            y2 = cpy + args[6]
        } else {
            x2 = args[5]
            y2 = args[6]
        }

        var dx = x1 - x2
        var dy = y1 - y2
        var d = (dx * dx + dy * dy).squareRoot()
        if d < 1e-6 || rx < 1e-6 || ry < 1e-6 {
            self.lineTo(x2, y2)
            cpx = x2
            cpy = y2
            return
        }

        let sinrx = sin(rotx)
        let cosrx = cos(rotx)

        let x1p = cosrx * dx / 2.0 + sinrx * dy / 2.0
        let y1p = -sinrx * dx / 2.0 + cosrx * dy / 2.0
        d = (x1p * x1p) / (rx * rx) + (y1p * y1p) / (ry * ry)
        if d > 1.0 {
            d = d.squareRoot()
            rx *= d
            ry *= d
        }
        var s: Float = 0.0
        var sa = (rx * rx) * (ry * ry) - (rx * rx) * (y1p * y1p) - (ry * ry) * (x1p * x1p)
        let sb = (rx * rx) * (y1p * y1p) + (ry * ry) * (x1p * x1p)
        if sa < 0.0 {
            sa = 0.0
        }
        if sb > 0.0 {
            s = (sa / sb).squareRoot()
        }
        if fa == fs {
            s = -s
        }
        let cxp = s * rx * y1p / ry
        let cyp = s * -ry * x1p / rx

        let cx = (x1 + x2) / 2.0 + cosrx * cxp - sinrx * cyp
        let cy = (y1 + y2) / 2.0 + sinrx * cxp + cosrx * cyp

        let ux = (x1p - cxp) / rx
        let uy = (y1p - cyp) / ry
        let vx = (-x1p - cxp) / rx
        let vy = (-y1p - cyp) / ry

        func vecAngle(_ ux: Float, _ uy: Float, _ vx: Float, _ vy: Float) -> Float {
            var r = (ux * vx + uy * vy) / ((ux * ux + uy * uy).squareRoot() * (vx * vx + vy * vy).squareRoot())
            if r < -1.0 {
                r = -1.0
            }
            if r > 1.0 {
                r = 1.0
            }
            return ((ux * vy < uy * vx) ? -1.0 : 1.0) * acos(r)
        }

        let a1 = vecAngle(1.0, 0.0, ux, uy)
        var da = vecAngle(ux, uy, vx, vy)

        if fs == 0 && da > 0 {
            da -= 2 * Float.pi
        } else if fs == 1 && da < 0 {
            da += 2 * Float.pi
        }

        let t: SvgTransform = [cosrx, sinrx, -sinrx, cosrx, cx, cy]

        // A non-finite angle gave the stock no segments (its int cast yields 0 on arm64).
        let rawDivs = abs(da) / (Float.pi * 0.5) + 1.0
        let ndivs = rawDivs.isFinite ? Int(rawDivs) : 0
        let hda = (da / Float(ndivs)) / 2.0
        var kappa = abs(4.0 / 3.0 * (1.0 - cos(hda)) / sin(hda))
        if da < 0.0 {
            kappa = -kappa
        }

        var px: Float = 0.0
        var py: Float = 0.0
        var ptanx: Float = 0.0
        var ptany: Float = 0.0
        for i in 0 ... ndivs {
            let a = a1 + da * (Float(i) / Float(ndivs))
            dx = cos(a)
            dy = sin(a)
            let (x, y) = svgApply(t, dx * rx, dy * ry)
            let (tanx, tany) = svgApplyVector(t, -dy * rx * kappa, dx * ry * kappa)
            if i > 0 {
                self.cubicTo(px + ptanx, py + ptany, x - tanx, y - tany, x, y)
            }
            px = x
            py = y
            ptanx = tanx
            ptany = tany
        }

        cpx = x2
        cpy = y2
    }

    private func parsePath(_ attrs: [(SvgBytes, SvgBytes)]) {
        var d: SvgBytes?
        for (name, value) in attrs {
            if name.equals("d") {
                d = value
            } else {
                self.parseAttribs([(name, value)])
            }
        }

        if let s = d {
            self.points.removeAll(keepingCapacity: true)
            var cpx: Float = 0.0
            var cpy: Float = 0.0
            var cpx2: Float = 0.0
            var cpy2: Float = 0.0
            var closedFlag = false
            var cmd: UInt8 = 0
            var rargs = 0
            var args = [Float](repeating: 0.0, count: 10)
            var nargs = 0
            var i = 0

            while s[i] != 0 {
                let (item, next) = svgNextPathItem(s, i)
                i = next
                if item[0] == 0 {
                    break
                }
                if svgIsNum(item[0]) {
                    if nargs < 10 {
                        args[nargs] = Float(svgAtof(item))
                        nargs += 1
                    }
                    if nargs >= rargs {
                        let relative = cmd >= 97
                        switch cmd {
                        case 109, 77: // m M
                            if relative {
                                cpx += args[0]
                                cpy += args[1]
                            } else {
                                cpx = args[0]
                                cpy = args[1]
                            }
                            self.moveTo(cpx, cpy)
                            // Further pairs after a moveto are linetos.
                            cmd = (cmd == 109) ? 108 : 76
                            rargs = SvgParser.argsPerElement(cmd)
                            cpx2 = cpx
                            cpy2 = cpy
                        case 108, 76: // l L
                            if relative {
                                cpx += args[0]
                                cpy += args[1]
                            } else {
                                cpx = args[0]
                                cpy = args[1]
                            }
                            self.lineTo(cpx, cpy)
                            cpx2 = cpx
                            cpy2 = cpy
                        case 72, 104: // H h
                            if relative {
                                cpx += args[0]
                            } else {
                                cpx = args[0]
                            }
                            self.lineTo(cpx, cpy)
                            cpx2 = cpx
                            cpy2 = cpy
                        case 86, 118: // V v
                            if relative {
                                cpy += args[0]
                            } else {
                                cpy = args[0]
                            }
                            self.lineTo(cpx, cpy)
                            cpx2 = cpx
                            cpy2 = cpy
                        case 67, 99: // C c
                            let c1x = relative ? cpx + args[0] : args[0]
                            let c1y = relative ? cpy + args[1] : args[1]
                            let c2x = relative ? cpx + args[2] : args[2]
                            let c2y = relative ? cpy + args[3] : args[3]
                            let x = relative ? cpx + args[4] : args[4]
                            let y = relative ? cpy + args[5] : args[5]
                            self.cubicTo(c1x, c1y, c2x, c2y, x, y)
                            cpx2 = c2x
                            cpy2 = c2y
                            cpx = x
                            cpy = y
                        case 83, 115: // S s
                            let x1 = cpx
                            let y1 = cpy
                            let c2x = relative ? cpx + args[0] : args[0]
                            let c2y = relative ? cpy + args[1] : args[1]
                            let x = relative ? cpx + args[2] : args[2]
                            let y = relative ? cpy + args[3] : args[3]
                            let c1x = 2 * x1 - cpx2
                            let c1y = 2 * y1 - cpy2
                            self.cubicTo(c1x, c1y, c2x, c2y, x, y)
                            cpx2 = c2x
                            cpy2 = c2y
                            cpx = x
                            cpy = y
                        case 81, 113: // Q q
                            let x1 = cpx
                            let y1 = cpy
                            let qx = relative ? cpx + args[0] : args[0]
                            let qy = relative ? cpy + args[1] : args[1]
                            let x2 = relative ? cpx + args[2] : args[2]
                            let y2 = relative ? cpy + args[3] : args[3]
                            let c1x = x1 + 2.0 / 3.0 * (qx - x1)
                            let c1y = y1 + 2.0 / 3.0 * (qy - y1)
                            let c2x = x2 + 2.0 / 3.0 * (qx - x2)
                            let c2y = y2 + 2.0 / 3.0 * (qy - y2)
                            self.cubicTo(c1x, c1y, c2x, c2y, x2, y2)
                            cpx2 = qx
                            cpy2 = qy
                            cpx = x2
                            cpy = y2
                        case 84, 116: // T t
                            let x1 = cpx
                            let y1 = cpy
                            let x2 = relative ? cpx + args[0] : args[0]
                            let y2 = relative ? cpy + args[1] : args[1]
                            let qx = 2 * x1 - cpx2
                            let qy = 2 * y1 - cpy2
                            let c1x = x1 + 2.0 / 3.0 * (qx - x1)
                            let c1y = y1 + 2.0 / 3.0 * (qy - y1)
                            let c2x = x2 + 2.0 / 3.0 * (qx - x2)
                            let c2y = y2 + 2.0 / 3.0 * (qy - y2)
                            self.cubicTo(c1x, c1y, c2x, c2y, x2, y2)
                            cpx2 = qx
                            cpy2 = qy
                            cpx = x2
                            cpy = y2
                        case 65, 97: // A a
                            self.pathArcTo(&cpx, &cpy, args, relative: relative)
                            cpx2 = cpx
                            cpy2 = cpy
                        default:
                            if nargs >= 2 {
                                cpx = args[nargs - 2]
                                cpy = args[nargs - 1]
                                cpx2 = cpx
                                cpy2 = cpy
                            }
                        }
                        nargs = 0
                    }
                } else {
                    cmd = item[0]
                    rargs = SvgParser.argsPerElement(cmd)
                    if cmd == 77 || cmd == 109 {
                        if !self.points.isEmpty {
                            self.addPath(closed: closedFlag)
                        }
                        self.points.removeAll(keepingCapacity: true)
                        closedFlag = false
                        nargs = 0
                    } else if cmd == 90 || cmd == 122 {
                        closedFlag = true
                        if !self.points.isEmpty {
                            cpx = self.points[0]
                            cpy = self.points[1]
                            cpx2 = cpx
                            cpy2 = cpy
                            self.addPath(closed: closedFlag)
                        }
                        self.points.removeAll(keepingCapacity: true)
                        self.moveTo(cpx, cpy)
                        closedFlag = false
                        nargs = 0
                    }
                }
            }
            if !self.points.isEmpty {
                self.addPath(closed: closedFlag)
            }
        }

        self.addShape()
    }

    private func parseRect(_ attrs: [(SvgBytes, SvgBytes)]) {
        var x: Float = 0.0
        var y: Float = 0.0
        var w: Float = 0.0
        var h: Float = 0.0
        var rx: Float = -1.0
        var ry: Float = -1.0
        for (name, value) in attrs {
            if !self.parseAttr(name, value) {
                if name.equals("x") { x = self.parseCoordinate(value, orig: self.viewMinX, length: self.viewWidth) }
                if name.equals("y") { y = self.parseCoordinate(value, orig: self.viewMinY, length: self.viewHeight) }
                if name.equals("width") { w = self.parseCoordinate(value, orig: 0.0, length: self.viewWidth) }
                if name.equals("height") { h = self.parseCoordinate(value, orig: 0.0, length: self.viewHeight) }
                if name.equals("rx") { rx = abs(self.parseCoordinate(value, orig: 0.0, length: self.viewWidth)) }
                if name.equals("ry") { ry = abs(self.parseCoordinate(value, orig: 0.0, length: self.viewHeight)) }
            }
        }
        if rx < 0.0 && ry > 0.0 { rx = ry }
        if ry < 0.0 && rx > 0.0 { ry = rx }
        if rx < 0.0 { rx = 0.0 }
        if ry < 0.0 { ry = 0.0 }
        if rx > w / 2.0 { rx = w / 2.0 }
        if ry > h / 2.0 { ry = h / 2.0 }

        if w != 0.0 && h != 0.0 {
            self.points.removeAll(keepingCapacity: true)
            if rx < 0.00001 || ry < 0.0001 {
                self.moveTo(x, y)
                self.lineTo(x + w, y)
                self.lineTo(x + w, y + h)
                self.lineTo(x, y + h)
            } else {
                let k = 1 - svgKappa90
                self.moveTo(x + rx, y)
                self.lineTo(x + w - rx, y)
                self.cubicTo(x + w - rx * k, y, x + w, y + ry * k, x + w, y + ry)
                self.lineTo(x + w, y + h - ry)
                self.cubicTo(x + w, y + h - ry * k, x + w - rx * k, y + h, x + w - rx, y + h)
                self.lineTo(x + rx, y + h)
                self.cubicTo(x + rx * k, y + h, x, y + h - ry * k, x, y + h - ry)
                self.lineTo(x, y + ry)
                self.cubicTo(x, y + ry * k, x + rx * k, y, x + rx, y)
            }
            self.addPath(closed: true)
            self.addShape()
        }
    }

    private func addEllipse(_ cx: Float, _ cy: Float, _ rx: Float, _ ry: Float) {
        let k = svgKappa90
        self.points.removeAll(keepingCapacity: true)
        self.moveTo(cx + rx, cy)
        self.cubicTo(cx + rx, cy + ry * k, cx + rx * k, cy + ry, cx, cy + ry)
        self.cubicTo(cx - rx * k, cy + ry, cx - rx, cy + ry * k, cx - rx, cy)
        self.cubicTo(cx - rx, cy - ry * k, cx - rx * k, cy - ry, cx, cy - ry)
        self.cubicTo(cx + rx * k, cy - ry, cx + rx, cy - ry * k, cx + rx, cy)
        self.addPath(closed: true)
        self.addShape()
    }

    private func parseCircle(_ attrs: [(SvgBytes, SvgBytes)]) {
        var cx: Float = 0.0
        var cy: Float = 0.0
        var r: Float = 0.0
        for (name, value) in attrs {
            if !self.parseAttr(name, value) {
                if name.equals("cx") { cx = self.parseCoordinate(value, orig: self.viewMinX, length: self.viewWidth) }
                if name.equals("cy") { cy = self.parseCoordinate(value, orig: self.viewMinY, length: self.viewHeight) }
                if name.equals("r") { r = abs(self.parseCoordinate(value, orig: 0.0, length: self.actualLength())) }
            }
        }
        if r > 0.0 {
            self.addEllipse(cx, cy, r, r)
        }
    }

    private func parseEllipse(_ attrs: [(SvgBytes, SvgBytes)]) {
        var cx: Float = 0.0
        var cy: Float = 0.0
        var rx: Float = 0.0
        var ry: Float = 0.0
        for (name, value) in attrs {
            if !self.parseAttr(name, value) {
                if name.equals("cx") { cx = self.parseCoordinate(value, orig: self.viewMinX, length: self.viewWidth) }
                if name.equals("cy") { cy = self.parseCoordinate(value, orig: self.viewMinY, length: self.viewHeight) }
                if name.equals("rx") { rx = abs(self.parseCoordinate(value, orig: 0.0, length: self.viewWidth)) }
                if name.equals("ry") { ry = abs(self.parseCoordinate(value, orig: 0.0, length: self.viewHeight)) }
            }
        }
        if rx > 0.0 && ry > 0.0 {
            self.addEllipse(cx, cy, rx, ry)
        }
    }

    private func parseLine(_ attrs: [(SvgBytes, SvgBytes)]) {
        var x1: Float = 0.0
        var y1: Float = 0.0
        var x2: Float = 0.0
        var y2: Float = 0.0
        for (name, value) in attrs {
            if !self.parseAttr(name, value) {
                if name.equals("x1") { x1 = self.parseCoordinate(value, orig: self.viewMinX, length: self.viewWidth) }
                if name.equals("y1") { y1 = self.parseCoordinate(value, orig: self.viewMinY, length: self.viewHeight) }
                if name.equals("x2") { x2 = self.parseCoordinate(value, orig: self.viewMinX, length: self.viewWidth) }
                if name.equals("y2") { y2 = self.parseCoordinate(value, orig: self.viewMinY, length: self.viewHeight) }
            }
        }
        self.points.removeAll(keepingCapacity: true)
        self.moveTo(x1, y1)
        self.lineTo(x2, y2)
        self.addPath(closed: false)
        self.addShape()
    }

    private func parsePoly(_ attrs: [(SvgBytes, SvgBytes)], closed: Bool) {
        self.points.removeAll(keepingCapacity: true)
        var npts = 0
        for (name, value) in attrs {
            if !self.parseAttr(name, value) {
                if name.equals("points") {
                    var args: [Float] = [0.0, 0.0]
                    var nargs = 0
                    var i = 0
                    while value[i] != 0 {
                        let (item, next) = svgNextPathItem(value, i)
                        i = next
                        args[nargs] = Float(svgAtof(item))
                        nargs += 1
                        if nargs >= 2 {
                            if npts == 0 {
                                self.moveTo(args[0], args[1])
                            } else {
                                self.lineTo(args[0], args[1])
                            }
                            nargs = 0
                            npts += 1
                        }
                    }
                }
            }
        }
        self.addPath(closed: closed)
        self.addShape()
    }

    private func parseSvg(_ attrs: [(SvgBytes, SvgBytes)]) {
        for (name, value) in attrs {
            if self.parseAttr(name, value) {
                continue
            }
            if name.equals("width") {
                self.imageWidth = self.parseCoordinate(value, orig: 0.0, length: 0.0)
            } else if name.equals("height") {
                self.imageHeight = self.parseCoordinate(value, orig: 0.0, length: 0.0)
            } else if name.equals("viewBox") {
                func skip(_ i: inout Int) {
                    while value[i] != 0 && (svgIsSpace(value[i]) || value[i] == 37 || value[i] == 44) {
                        i += 1
                    }
                }
                var (token, i) = svgParseNumber(value, 0)
                self.viewMinX = Float(svgAtof(token))
                skip(&i)
                // A short viewBox ends the <svg> element's attributes, as in the stock.
                if value[i] == 0 { return }
                (token, i) = svgParseNumber(value, i)
                self.viewMinY = Float(svgAtof(token))
                skip(&i)
                if value[i] == 0 { return }
                (token, i) = svgParseNumber(value, i)
                self.viewWidth = Float(svgAtof(token))
                skip(&i)
                if value[i] == 0 { return }
                (token, i) = svgParseNumber(value, i)
                self.viewHeight = Float(svgAtof(token))
            } else if name.equals(tlkLit("q6ljqzhcauuqlnirphzfob6orel2pui")) {
                if value.contains("none") {
                    self.alignType = 0
                } else {
                    if value.contains("xMin") {
                        self.alignX = 0
                    } else if value.contains("xMid") {
                        self.alignX = 1
                    } else if value.contains("xMax") {
                        self.alignX = 2
                    }
                    if value.contains("yMin") {
                        self.alignY = 0
                    } else if value.contains("yMid") {
                        self.alignY = 1
                    } else if value.contains("yMax") {
                        self.alignY = 2
                    }
                    self.alignType = value.contains("slice") ? 2 : 1
                }
            }
        }
    }

    private func parseGradient(_ attrs: [(SvgBytes, SvgBytes)]) {
        var info = SvgGradientInfo(id: SvgBytes([]), ref: SvgBytes([]), stopCount: 0)
        for (name, value) in attrs {
            if name.equals("id") {
                info.id = value.truncated(63)
            } else if !self.parseAttr(name, value) {
                if name.equals("xlink:href") {
                    info.ref = value.suffix(from: 1).truncated(62)
                }
            }
        }
        self.gradients.insert(info, at: 0)
    }

    private func parseGradientStop(_ attrs: [(SvgBytes, SvgBytes)]) {
        self.attr.stopOffset = 0.0
        for (name, value) in attrs {
            self.parseAttr(name, value)
        }
        if !self.gradients.isEmpty {
            self.gradients[0].stopCount += 1
        }
    }

    private func startElement(_ name: SvgBytes, _ attrs: [(SvgBytes, SvgBytes)]) {
        let el = String(decoding: name.bytes, as: UTF8.self)
        if self.defsFlag {
            // Inside <defs> only gradients are read.
            switch el {
            case "linearGradient", "radialGradient":
                self.parseGradient(attrs)
            case "stop":
                self.parseGradientStop(attrs)
            default:
                break
            }
            return
        }
        switch el {
        case "g":
            self.pushAttr()
            self.parseAttribs(attrs)
        case "path":
            self.pushAttr()
            self.parseAttribs(attrs)
            self.parsePath(attrs)
            self.popAttr()
        case "rect":
            self.pushAttr()
            self.parseAttribs(attrs)
            self.parseRect(attrs)
            self.popAttr()
        case "circle":
            self.pushAttr()
            self.parseAttribs(attrs)
            self.parseCircle(attrs)
            self.popAttr()
        case "ellipse":
            self.pushAttr()
            self.parseAttribs(attrs)
            self.parseEllipse(attrs)
            self.popAttr()
        case "line":
            self.pushAttr()
            self.parseAttribs(attrs)
            self.parseLine(attrs)
            self.popAttr()
        case "polyline":
            self.pushAttr()
            self.parseAttribs(attrs)
            self.parsePoly(attrs, closed: false)
            self.popAttr()
        case "polygon":
            self.pushAttr()
            self.parseAttribs(attrs)
            self.parsePoly(attrs, closed: true)
            self.popAttr()
        case "linearGradient", "radialGradient":
            self.parseGradient(attrs)
        case "stop":
            self.parseGradientStop(attrs)
        case "defs":
            self.defsFlag = true
        case "svg":
            self.parseSvg(attrs)
        default:
            break
        }
    }

    private func endElement(_ name: SvgBytes) {
        if name.equals("g") {
            self.popAttr()
        } else if name.equals("defs") {
            self.defsFlag = false
        }
    }

    // MARK: XML

    /// The stock reader's tag splitter: no entities, comments and
    /// declarations skipped, attribute order kept, a tag name runs to the
    /// first white space (so `<path/>` is a "path/" element).
    private func parseElement(_ s: SvgBytes, _ from: Int, _ to: Int) {
        let e = s.slice(from, to)
        var i = 0
        var start = false
        var end = false

        while e[i] != 0 && svgIsSpace(e[i]) {
            i += 1
        }
        if e[i] == 47 {
            i += 1
            end = true
        } else {
            start = true
        }
        if e[i] == 0 || e[i] == 63 || e[i] == 33 {
            return
        }

        let nameStart = i
        while e[i] != 0 && !svgIsSpace(e[i]) {
            i += 1
        }
        let name = e.slice(nameStart, i)
        if e[i] != 0 {
            i += 1
        }

        var attrs: [(SvgBytes, SvgBytes)] = []
        while !end && e[i] != 0 && attrs.count * 2 < svgMaxXmlAttributes - 3 {
            while e[i] != 0 && svgIsSpace(e[i]) {
                i += 1
            }
            if e[i] == 0 {
                break
            }
            if e[i] == 47 {
                end = true
                break
            }
            let attrNameStart = i
            while e[i] != 0 && !svgIsSpace(e[i]) && e[i] != 61 {
                i += 1
            }
            let attrName = e.slice(attrNameStart, i)
            if e[i] != 0 {
                i += 1
            }
            while e[i] != 0 && e[i] != 34 && e[i] != 39 {
                i += 1
            }
            if e[i] == 0 {
                break
            }
            let quote = e[i]
            i += 1
            let valueStart = i
            while e[i] != 0 && e[i] != quote {
                i += 1
            }
            let value = e.slice(valueStart, i)
            if e[i] != 0 {
                i += 1
            }
            attrs.append((attrName, value))
        }

        if start {
            self.startElement(name, attrs)
        }
        if end {
            self.endElement(name)
        }
    }

    private func parseXml(_ s: SvgBytes) {
        var i = 0
        var mark = 0
        var inTag = false
        while s[i] != 0 {
            if s[i] == 60 && !inTag {
                i += 1
                mark = i
                inTag = true
            } else if s[i] == 62 && inTag {
                self.parseElement(s, mark, i)
                i += 1
                mark = i
                inTag = false
            } else {
                i += 1
            }
        }
    }

    // MARK: viewBox

    private func scaleToViewBox() {
        var bounds: (Float, Float, Float, Float) = (0.0, 0.0, 0.0, 0.0)
        if let first = self.shapes.first {
            bounds = first.bounds
            for shape in self.shapes.dropFirst() {
                bounds = (min(bounds.0, shape.bounds.0), min(bounds.1, shape.bounds.1), max(bounds.2, shape.bounds.2), max(bounds.3, shape.bounds.3))
            }
        }

        if self.viewWidth == 0 {
            if self.imageWidth > 0 {
                self.viewWidth = self.imageWidth
            } else {
                self.viewMinX = bounds.0
                self.viewWidth = bounds.2 - bounds.0
            }
        }
        if self.viewHeight == 0 {
            if self.imageHeight > 0 {
                self.viewHeight = self.imageHeight
            } else {
                self.viewMinY = bounds.1
                self.viewHeight = bounds.3 - bounds.1
            }
        }
        if self.imageWidth == 0 {
            self.imageWidth = self.viewWidth
        }
        if self.imageHeight == 0 {
            self.imageHeight = self.viewHeight
        }

        var tx = -self.viewMinX
        var ty = -self.viewMinY
        var sx: Float = self.viewWidth > 0 ? self.imageWidth / self.viewWidth : 0
        var sy: Float = self.viewHeight > 0 ? self.imageHeight / self.viewHeight : 0

        func align(_ content: Float, _ container: Float, _ type: Int) -> Float {
            if type == 0 {
                return 0
            } else if type == 2 {
                return container - content
            }
            return (container - content) * 0.5
        }

        if self.alignType == 1 {
            sx = min(sx, sy)
            sy = sx
            tx += align(self.viewWidth * sx, self.imageWidth, self.alignX) / sx
            ty += align(self.viewHeight * sy, self.imageHeight, self.alignY) / sy
        } else if self.alignType == 2 {
            sx = max(sx, sy)
            sy = sx
            tx += align(self.viewWidth * sx, self.imageWidth, self.alignX) / sx
            ty += align(self.viewHeight * sy, self.imageHeight, self.alignY) / sy
        }

        // Output units are pixels: the unit scale is 1.
        let avgs = (sx + sy) / 2.0
        for s in 0 ..< self.shapes.count {
            for p in 0 ..< self.shapes[s].paths.count {
                var pts = self.shapes[s].paths[p].points
                var i = 0
                while i < pts.count {
                    pts[i] = (pts[i] + tx) * sx
                    pts[i + 1] = (pts[i + 1] + ty) * sy
                    i += 2
                }
                self.shapes[s].paths[p].points = pts
            }
            self.shapes[s].strokeWidth *= avgs
        }
    }

    func parse(_ bytes: [UInt8]) -> SvgDocument {
        self.parseXml(SvgBytes(bytes))
        self.scaleToViewBox()
        return SvgDocument(width: self.imageWidth, height: self.imageHeight, shapes: self.shapes)
    }
}

func parseSvgDocument(_ bytes: [UInt8]) -> SvgDocument {
    return SvgParser().parse(bytes)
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
