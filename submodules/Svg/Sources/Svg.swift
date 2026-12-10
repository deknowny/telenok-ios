import Foundation
import UIKit

// SVG wallpaper patterns and icons on our code (stock:
// submodules/Svg/LegacyImpl/Sources/Svg.m@telenok-main with nanosvg). The
// geometry comes from SvgParser.swift; drawing, the prepared pattern format
// and the gift-pattern slots keep the stock's behaviour.

public struct GiftPatternRect: Equatable {
    public var center: CGPoint
    public var side: CGFloat
    public var rotation: CGFloat
    public var scale: CGFloat

    public init(center: CGPoint, side: CGFloat, rotation: CGFloat, scale: CGFloat) {
        self.center = center
        self.side = side
        self.rotation = rotation
        self.scale = scale
    }
}

public struct GiftPatternData {
    public var size: CGSize
    public var rects: [GiftPatternRect]
}

// MARK: - Document scan (CSS classes and gift slots)

private func svgTransformPart(_ one: String, _ requiredName: String) -> CGSize {
    let s = one.trimmingCharacters(in: .whitespacesAndNewlines) as NSString
    if s.length == 0 {
        return .zero
    }
    let paren = s.range(of: "(")
    if paren.location == NSNotFound {
        return .zero
    }
    let name = s.substring(to: paren.location).lowercased()
    let argsLength = s.length - paren.location - 2
    if argsLength < 0 {
        return .zero
    }
    let argsString = s.substring(with: NSRange(location: paren.location + 1, length: argsLength))

    var numbers: [Double] = []
    let scanner = Scanner(string: argsString)
    while !scanner.isAtEnd {
        if let value = scanner.scanDouble() {
            numbers.append(value)
        } else {
            scanner.currentIndex = argsString.index(after: scanner.currentIndex)
        }
    }

    if name == "translate" && name == requiredName {
        return CGSize(width: numbers.count > 0 ? numbers[0] : 0.0, height: numbers.count > 1 ? numbers[1] : 0.0)
    } else if name == "scale" && name == requiredName {
        let sx = numbers.count > 0 ? numbers[0] : 1.0
        let sy = numbers.count > 1 ? numbers[1] : sx
        return CGSize(width: sx, height: sy)
    } else if name == "rotate" && name == requiredName {
        let a = numbers.count > 0 ? numbers[0] * Double.pi / 180.0 : 0.0
        return CGSize(width: a, height: a)
    }
    return .zero
}

/// (rotation, scale) of a gift slot; no transform means (0, 1).
private func svgSlotTransform(_ list: String) -> (rotation: CGFloat, scale: CGFloat) {
    if list.isEmpty {
        return (0.0, 1.0)
    }
    var chunks: [String] = []
    var current = ""
    var depth = 0
    for ch in list {
        current.append(ch)
        if ch == "(" {
            depth += 1
        }
        if ch == ")" {
            depth -= 1
            if depth == 0 {
                chunks.append(current)
                current = ""
            }
        }
    }
    var rotation: CGFloat = 0.0
    var scale = CGSize(width: 1.0, height: 1.0)
    for part in chunks {
        let rotationValue = svgTransformPart(part, "rotate")
        if abs(rotationValue.width) > 0.001 {
            rotation = rotationValue.width
        }
        let scaleValue = svgTransformPart(part, "scale")
        if abs(scaleValue.width) > 0.001 && (abs(scaleValue.width - 1.0) > 0.001 || abs(scaleValue.height - 1.0) > 0.001) {
            scale = scaleValue
        }
    }
    return (rotation, scale.width)
}

private final class SvgDocumentScan: NSObject, XMLParserDelegate {
    var styles: [String: String] = [:]
    var giftRects: [GiftPatternRect] = []

    // The last opened element, as the stock scan tracked it: closing any
    // element clears it, so the gift group stays open once entered.
    private var elementName: String?
    private var styleText = ""
    private var inGiftPatterns = false

    func parser(_ parser: XMLParser, didStartElement elementName: String, namespaceURI: String?, qualifiedName qName: String?, attributes attributeDict: [String: String] = [:]) {
        self.elementName = elementName

        if elementName == "g" {
            if attributeDict["id"]?.lowercased() == "giftpatterns" {
                self.inGiftPatterns = true
            }
        } else if self.inGiftPatterns && elementName == "rect" {
            func number(_ key: String) -> CGFloat {
                guard let value = attributeDict[key] else {
                    return 0.0
                }
                return CGFloat((value as NSString).doubleValue)
            }
            let x = number("x")
            let y = number("y")
            let w = number("width")
            let h = number("height")

            var slot: (rotation: CGFloat, scale: CGFloat) = (0.0, 1.0)
            if let transform = attributeDict["transform"], !transform.isEmpty {
                slot = svgSlotTransform(transform)
            }
            self.giftRects.append(GiftPatternRect(
                center: CGPoint(x: x + w * 0.5, y: y + h * 0.5),
                side: max(w, h),
                rotation: slot.rotation,
                scale: slot.scale
            ))
        }
    }

    func parser(_ parser: XMLParser, didEndElement elementName: String, namespaceURI: String?, qualifiedName qName: String?) {
        if self.elementName == "style" && !self.styleText.isEmpty {
            self.parseStyleText(self.styleText)
            self.styleText = ""
        }
        if self.elementName == "g" && self.inGiftPatterns {
            self.inGiftPatterns = false
        }
        self.elementName = nil
    }

    func parser(_ parser: XMLParser, foundCharacters string: String) {
        if self.elementName == "style" {
            self.styleText.append(string)
        }
    }

    private static let classRule = try? NSRegularExpression(pattern: tlkLit("mkvywzorpgtivlos4ox57o2sdapsgts2ucobeuvofetpxvs533cq"), options: [])

    private func parseStyleText(_ text: String) {
        guard let regex = SvgDocumentScan.classRule else {
            return
        }
        let ns = text as NSString
        for match in regex.matches(in: text, options: [], range: NSRange(location: 0, length: ns.length)) where match.numberOfRanges >= 3 {
            let className = ns.substring(with: match.range(at: 1))
            let contents = ns.substring(with: match.range(at: 2))
            self.styles[className] = contents.trimmingCharacters(in: .whitespacesAndNewlines)
        }
    }
}

private let giftPatternsGroup = try? NSRegularExpression(pattern: tlkLit("6qnt777wijzktg7pt2ospp2wgmdf2k7sshntkzbnu7g3sbictll67o7rtqcuwrrlel7zt7dqsfhnefhyib75neuq2a"), options: [.caseInsensitive])

/// Parses the document: CSS classes become inline styles, then the geometry is read.
private func svgLoad(_ data: Data, dropGiftPatterns: Bool) -> (document: SvgDocument, giftRects: [GiftPatternRect])? {
    if data.isEmpty {
        return nil
    }
    let parser = XMLParser(data: data)
    let scan = SvgDocumentScan()
    parser.delegate = scan
    if !parser.parse() {
        return nil
    }
    guard let text = String(data: data, encoding: .utf8) else {
        return nil
    }
    let xml = NSMutableString(string: text)
    for (styleName, styleValue) in scan.styles {
        xml.replaceOccurrences(of: "class=\"\(styleName)\"", with: "style=\"\(styleValue)\"", options: .literal, range: NSRange(location: 0, length: xml.length))
    }
    var source = xml as String
    if dropGiftPatterns, let regex = giftPatternsGroup {
        source = regex.stringByReplacingMatches(in: source, options: [], range: NSRange(location: 0, length: (source as NSString).length), withTemplate: "")
    }
    let document = parseSvgDocument(Array(source.utf8))
    if document.width < 1.0 || document.height < 1.0 {
        return nil
    }
    return (document, scan.giftRects)
}

private func svgAspectFill(_ size: CGSize, _ bounds: CGSize) -> CGSize {
    if size.width <= 0 || size.height <= 0 {
        return .zero
    }
    let scale = max(bounds.width / size.width, bounds.height / size.height)
    return CGSize(width: floor(size.width * scale), height: floor(size.height * scale))
}

private func svgAspectFit(_ size: CGSize, _ bounds: CGSize) -> CGSize {
    if size.width <= 0 || size.height <= 0 {
        return .zero
    }
    let scale = min(bounds.width / size.width, bounds.height / size.height)
    return CGSize(width: floor(size.width * scale), height: floor(size.height * scale))
}

private func cgLineCap(_ cap: SvgShape.LineCap) -> CGLineCap {
    switch cap {
    case .butt:
        return .butt
    case .round:
        return .round
    case .square:
        return .square
    }
}

private func cgLineJoin(_ join: SvgShape.LineJoin) -> CGLineJoin {
    switch join {
    case .miter:
        return .miter
    case .round:
        return .round
    case .bevel:
        return .bevel
    }
}

private struct SvgSegments {
    var start: CGPoint
    var curves: [(CGPoint, CGPoint, CGPoint)]
}

private func svgSegments(_ path: SvgShape.SubPath) -> SvgSegments {
    let p = path.points
    var result = SvgSegments(start: CGPoint(x: CGFloat(p[0]), y: CGFloat(p[1])), curves: [])
    var i = 0
    while i < path.pointCount - 1 {
        let o = i * 2
        result.curves.append((
            CGPoint(x: CGFloat(p[o + 2]), y: CGFloat(p[o + 3])),
            CGPoint(x: CGFloat(p[o + 4]), y: CGFloat(p[o + 5])),
            CGPoint(x: CGFloat(p[o + 6]), y: CGFloat(p[o + 7]))
        ))
        i += 3
    }
    return result
}

private func svgAddPath(_ context: CGContext, _ path: SvgShape.SubPath) {
    let segments = svgSegments(path)
    context.move(to: segments.start)
    for (c1, c2, end) in segments.curves {
        context.addCurve(to: end, control1: c1, control2: c2)
    }
}

// MARK: - Direct drawing

private func svgDrawShape(_ shape: SvgShape, _ context: CGContext, _ foregroundColor: UIColor?) {
    // A nil colour left the context's fill and stroke as they were.
    let color = foregroundColor?.withAlphaComponent(CGFloat(shape.opacity)).cgColor
    if shape.hasFill {
        if let color {
            context.setFillColor(color)
        }
        context.beginPath()
        var isFirstPath = true
        for path in shape.paths {
            // The stock started over at every closed sub-path after the first.
            if !isFirstPath && path.closed {
                context.beginPath()
            }
            svgAddPath(context, path)
            if path.closed {
                context.closePath()
            }
            isFirstPath = false
        }
        if shape.evenOdd {
            context.fillPath(using: .evenOdd)
        } else {
            context.fillPath()
        }
    }

    if shape.hasStroke && shape.strokeWidth > 0 {
        if let color {
            context.setStrokeColor(color)
        }
        context.setLineWidth(CGFloat(shape.strokeWidth))
        context.setMiterLimit(CGFloat(shape.miterLimit))
        context.setLineCap(cgLineCap(shape.lineCap))
        context.setLineJoin(cgLineJoin(shape.lineJoin))
        for path in shape.paths {
            context.beginPath()
            svgAddPath(context, path)
            if path.closed {
                context.closePath()
            }
            context.strokePath()
        }
    }
}

public func drawSvgImage(data: Data, size: CGSize, backgroundColor: UIColor?, foregroundColor: UIColor?, scale: CGFloat, opaque: Bool) -> UIImage? {
    guard let loaded = svgLoad(data, dropGiftPatterns: false) else {
        return nil
    }
    let document = loaded.document
    let originalSize = CGSize(width: CGFloat(document.width), height: CGFloat(document.height))
    var size = size
    if size == .zero {
        size = originalSize
    }

    UIGraphicsBeginImageContextWithOptions(size, opaque, scale)
    defer {
        UIGraphicsEndImageContext()
    }
    guard let context = UIGraphicsGetCurrentContext() else {
        return nil
    }

    if let backgroundColor {
        context.setFillColor(backgroundColor.cgColor)
        context.fill(CGRect(origin: .zero, size: size))
    }

    let drawingSize = svgAspectFill(originalSize, size)
    let renderScale = max(size.width / originalSize.width, size.height / originalSize.height)
    let offsetX = (size.width - drawingSize.width) / (2.0 * renderScale)
    let offsetY = (size.height - drawingSize.height) / (2.0 * renderScale)

    context.scaleBy(x: renderScale, y: renderScale)
    context.translateBy(x: offsetX, y: offsetY)

    for shape in document.shapes {
        if !shape.visible || shape.opacity <= 0 {
            continue
        }
        svgDrawShape(shape, context, foregroundColor)
    }

    return UIGraphicsGetImageFromCurrentImageContext()
}

// MARK: - Prepared patterns

// The prepared pattern is a little command list cached next to the pattern
// file: int32 width, int32 height, then commands.
private enum SvgCommand: UInt8 {
    case setFillOpacity = 1
    case setupStroke = 2
    case beginPath = 3
    case moveTo = 4
    case lineTo = 5
    case curveTo = 6
    case closePath = 7
    case eoFillPath = 8
    case fillPath = 9
    case strokePath = 10
    case rectsHeader = 100
    case rectsItem = 101
}

private struct SvgCommandWriter {
    var data = Data()

    init(width: Float, height: Float) {
        self.append(SvgCommandWriter.dimension(width))
        self.append(SvgCommandWriter.dimension(height))
    }

    mutating func append<T>(_ value: T) {
        var value = value
        withUnsafeBytes(of: &value) { self.data.append(contentsOf: $0) }
    }

    mutating func command(_ command: SvgCommand) {
        self.append(command.rawValue)
    }

    static func dimension(_ value: Float) -> Int32 {
        if !value.isFinite {
            return 0
        }
        return Int32(clamping: Int64(min(max(value, -2.0e9), 2.0e9)))
    }

    static func opacityByte(_ opacity: Float) -> UInt8 {
        if opacity.isNaN {
            return 0
        }
        let clamped = min(max(CGFloat(opacity), 0.0), 1.0)
        return UInt8(clamped * 255.0)
    }

    mutating func point(_ command: SvgCommand, _ p: CGPoint) {
        self.command(command)
        self.append(Float(p.x))
        self.append(Float(p.y))
    }

    mutating func curve(_ p1: CGPoint, _ p2: CGPoint, _ p3: CGPoint) {
        self.command(.curveTo)
        for value in [p1.x, p1.y, p2.x, p2.y, p3.x, p3.y] {
            self.append(Float(value))
        }
    }

    mutating func segments(_ path: SvgShape.SubPath) {
        let segments = svgSegments(path)
        self.point(.moveTo, segments.start)
        for (c1, c2, end) in segments.curves {
            self.curve(c1, c2, end)
        }
    }

    mutating func shape(_ shape: SvgShape) {
        if shape.hasFill {
            self.command(.setFillOpacity)
            self.append(SvgCommandWriter.opacityByte(shape.opacity))
            self.command(.beginPath)

            // Each closed run of sub-paths returns to where the run began
            // with a line, without closing the path.
            var startPoint: CGPoint?
            for path in shape.paths {
                let first = CGPoint(x: CGFloat(path.points[0]), y: CGFloat(path.points[1]))
                if startPoint == nil {
                    startPoint = first
                }
                self.segments(path)
                if path.closed, let start = startPoint {
                    self.point(.lineTo, start)
                    startPoint = nil
                }
            }
            self.command(shape.evenOdd ? .eoFillPath : .fillPath)
        }

        if shape.hasStroke && shape.strokeWidth > 0 {
            self.command(.setupStroke)
            self.append(SvgCommandWriter.opacityByte(shape.opacity))
            self.append(Float(shape.miterLimit))
            self.append(Float(shape.strokeWidth))
            self.append(UInt8(cgLineCap(shape.lineCap).rawValue))
            self.append(UInt8(cgLineJoin(shape.lineJoin).rawValue))
            for path in shape.paths {
                self.command(.beginPath)
                self.segments(path)
                if path.closed {
                    self.command(.closePath)
                }
                self.command(.strokePath)
            }
        }
    }

    mutating func giftRects(_ rects: [GiftPatternRect]) {
        self.command(.rectsHeader)
        self.append(UInt32(rects.count))
        for rect in rects {
            self.command(.rectsItem)
            for value in [rect.center.x, rect.center.y, rect.side, rect.rotation, rect.scale] {
                self.append(Float(value))
            }
        }
    }
}

/// Turns an SVG pattern into the prepared command list; colour comes at draw time.
public func prepareSvgImage(_ data: Data) -> Data? {
    guard let loaded = svgLoad(data, dropGiftPatterns: true) else {
        return nil
    }
    let document = loaded.document
    let giftRects = loaded.giftRects
    var writer = SvgCommandWriter(width: document.width, height: document.height)
    for shape in document.shapes {
        if !shape.visible || shape.opacity <= 0 {
            continue
        }
        writer.shape(shape)
    }
    writer.giftRects(giftRects)
    return writer.data
}

private struct SvgCommandReader {
    let data: Data
    var offset: Int

    init(_ data: Data) {
        self.data = data
        self.offset = 0
    }

    var isAtEnd: Bool { return self.offset >= self.data.count }

    func has(_ count: Int) -> Bool {
        return self.offset + count <= self.data.count
    }

    mutating func read<T>(_ type: T.Type) -> T {
        let size = MemoryLayout<T>.size
        let start = self.data.startIndex + self.offset
        let value = self.data[start ..< start + size].withUnsafeBytes { $0.loadUnaligned(as: T.self) }
        self.offset += size
        return value
    }

    /// Reads the gift slot list after a header; false when it is malformed.
    mutating func readRects(into rects: inout [GiftPatternRect]?) -> Bool {
        if !self.has(4) {
            return false
        }
        let count = self.read(UInt32.self)
        for _ in 0 ..< count {
            if !self.has(1) {
                return false
            }
            if self.read(UInt8.self) != SvgCommand.rectsItem.rawValue {
                return false
            }
            if !self.has(4 * 5) {
                return false
            }
            var values: [CGFloat] = []
            for _ in 0 ..< 5 {
                values.append(CGFloat(self.read(Float.self)))
            }
            rects?.append(GiftPatternRect(center: CGPoint(x: values[0], y: values[1]), side: values[2], rotation: values[3], scale: values[4]))
        }
        return true
    }

    /// Runs one drawing command; false when unknown or cut short.
    mutating func run(_ raw: UInt8, _ context: CGContext?, _ foregroundColor: UIColor) -> Bool {
        guard let command = SvgCommand(rawValue: raw) else {
            return false
        }
        switch command {
        case .setFillOpacity:
            if !self.has(1) {
                return false
            }
            let opacity = self.read(UInt8.self)
            context?.setFillColor(foregroundColor.withAlphaComponent(CGFloat(opacity) / 255.0).cgColor)
        case .setupStroke:
            // 1 + 4 + 4 + 1 + 1 bytes (the stock checked one byte short).
            if !self.has(11) {
                return false
            }
            let opacity = self.read(UInt8.self)
            let miterLimit = self.read(Float.self)
            let lineWidth = self.read(Float.self)
            let lineCap = self.read(UInt8.self)
            let lineJoin = self.read(UInt8.self)
            if let context {
                context.setStrokeColor(foregroundColor.withAlphaComponent(CGFloat(opacity) / 255.0).cgColor)
                context.setMiterLimit(CGFloat(miterLimit))
                context.setLineWidth(CGFloat(lineWidth))
                context.setLineCap(CGLineCap(rawValue: Int32(lineCap)) ?? .butt)
                context.setLineJoin(CGLineJoin(rawValue: Int32(lineJoin)) ?? .miter)
            }
        case .beginPath:
            context?.beginPath()
        case .moveTo, .lineTo:
            if !self.has(8) {
                return false
            }
            let x = CGFloat(self.read(Float.self))
            let y = CGFloat(self.read(Float.self))
            if command == .moveTo {
                context?.move(to: CGPoint(x: x, y: y))
            } else {
                context?.addLine(to: CGPoint(x: x, y: y))
            }
        case .curveTo:
            if !self.has(24) {
                return false
            }
            var c: [CGFloat] = []
            for _ in 0 ..< 6 {
                c.append(CGFloat(self.read(Float.self)))
            }
            context?.addCurve(to: CGPoint(x: c[4], y: c[5]), control1: CGPoint(x: c[0], y: c[1]), control2: CGPoint(x: c[2], y: c[3]))
        case .closePath:
            context?.closePath()
        case .eoFillPath:
            context?.fillPath(using: .evenOdd)
        case .fillPath:
            context?.fillPath()
        case .strokePath:
            context?.strokePath()
        case .rectsHeader, .rectsItem:
            break
        }
        return true
    }
}

/// Walks a prepared pattern: draws into `context` when given, collects the gift slots when asked.
private func svgRunPrepared(_ reader: inout SvgCommandReader, _ context: CGContext?, rects: inout [GiftPatternRect]?) {
    let white = UIColor.white
    while !reader.isAtEnd {
        let raw = reader.read(UInt8.self)
        if raw == SvgCommand.rectsHeader.rawValue {
            if !reader.has(4) {
                break
            }
            if !reader.readRects(into: &rects) {
                reader.offset = reader.data.count
                break
            }
            continue
        }
        if !reader.run(raw, context, white) {
            break
        }
    }
}

public func getGiftPatternData(_ data: Data) -> GiftPatternData? {
    if data.count < 8 {
        return nil
    }
    var reader = SvgCommandReader(data)
    let width = reader.read(Int32.self)
    let height = reader.read(Int32.self)
    var rects: [GiftPatternRect]? = []
    svgRunPrepared(&reader, nil, rects: &rects)
    return GiftPatternData(size: CGSize(width: CGFloat(width), height: CGFloat(height)), rects: rects ?? [])
}

/// Draws a prepared pattern in white on `backgroundColor`; with a symbol, every
/// gift slot in the middle 80% of the height except `modelRectIndex` gets it.
public func renderPreparedImage(_ data: Data, size: CGSize, backgroundColor: UIColor, scale: CGFloat, fit: Bool, symbolImage: UIImage? = nil, modelRectIndex: Int32 = -1) -> UIImage? {
    if data.count < 8 {
        return nil
    }
    var reader = SvgCommandReader(data)
    let width = reader.read(Int32.self)
    let height = reader.read(Int32.self)
    if width <= 0 || height <= 0 {
        return nil
    }

    let svgSize = CGSize(width: CGFloat(width), height: CGFloat(height))
    var size = size
    if size == .zero {
        size = svgSize
    }

    let isTransparent = backgroundColor.isEqual(UIColor.clear)
    let drawingSize = fit ? svgAspectFit(svgSize, size) : svgAspectFill(svgSize, size)
    if fit {
        size = drawingSize
    }

    UIGraphicsBeginImageContextWithOptions(size, !isTransparent, scale)
    defer {
        UIGraphicsEndImageContext()
    }
    guard let context = UIGraphicsGetCurrentContext() else {
        return nil
    }

    if isTransparent {
        context.clear(CGRect(origin: .zero, size: size))
    } else {
        context.setFillColor(backgroundColor.cgColor)
        context.fill(CGRect(origin: .zero, size: size))
    }

    let renderScale = fit ? min(size.width / svgSize.width, size.height / svgSize.height) : max(size.width / svgSize.width, size.height / svgSize.height)
    context.scaleBy(x: renderScale, y: renderScale)
    context.translateBy(x: (size.width - drawingSize.width) / (2.0 * renderScale), y: (size.height - drawingSize.height) / (2.0 * renderScale))

    var rects: [GiftPatternRect]? = symbolImage != nil ? [] : nil
    svgRunPrepared(&reader, context, rects: &rects)

    if let symbolImage, let rects, !rects.isEmpty {
        let filtered = rects.filter { $0.center.y > CGFloat(height) * 0.1 && $0.center.y < CGFloat(height) * 0.9 }
        if !filtered.isEmpty {
            let skipIndex = Int(modelRectIndex) % filtered.count
            let aspect = symbolImage.size.height > 0.0 ? symbolImage.size.width / symbolImage.size.height : 1.0
            for (index, rect) in filtered.enumerated() where index != skipIndex {
                context.saveGState()
                context.translateBy(x: rect.center.x, y: rect.center.y)
                context.rotate(by: rect.rotation)

                var drawWidth = rect.side
                var drawHeight = rect.side
                if aspect > 1.0 {
                    drawHeight = drawWidth / aspect
                } else {
                    drawWidth = drawHeight * aspect
                }
                symbolImage.draw(in: CGRect(x: -drawWidth * 0.5, y: -drawHeight * 0.5, width: drawWidth, height: drawHeight), blendMode: .normal, alpha: 1.0)

                context.restoreGState()
            }
        }
    }

    return UIGraphicsGetImageFromCurrentImageContext()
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
