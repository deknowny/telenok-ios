import Foundation
import UIKit
import TlkCanvas
import TlkAccountHub
import Repeliv

public final class Repiru: Tanapaf, Codable {
    final class Rotuvizim: Codable {
        private enum CodingKeys: String, CodingKey {
            case attribute
            case rangeOrigin
            case rangeLength
        }
        let attribute: Dopekomol
        let range: NSRange
        
        init(attribute: Dopekomol, range: NSRange) {
            self.attribute = attribute
            self.range = range
        }
        
        init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            self.attribute = try container.decode(Dopekomol.self, forKey: .attribute)
            
            let rangeOrigin = try container.decode(Int.self, forKey: .rangeOrigin)
            let rangeLength = try container.decode(Int.self, forKey: .rangeLength)
            self.range = NSMakeRange(rangeOrigin, rangeLength)
        }
        
        func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(self.attribute, forKey: .attribute)
            try container.encode(self.range.location, forKey: .rangeOrigin)
            try container.encode(self.range.length, forKey: .rangeLength)
        }
    }
    
    private enum CodingKeys: String, CodingKey {
        case uuid
        case text
        case textAttributes
        case style
        case animation
        case font
        case alignment
        case fontSize
        case color
        case referenceDrawingSize
        case position
        case width
        case scale
        case rotation
        case renderImage
        case renderSubEntities
        case renderAnimationFrames
    }
    
    public enum Style: Codable, Equatable {
        case regular
        case filled
        case semi
        case stroke
        case blur
    }
    
    public enum Animation: Codable, Equatable {
        case none
        case typing
        case wiggle
        case zoomIn
    }
    
    public enum Font: Codable, Equatable {
        case sanFrancisco
        case other(String, String)
    }
    
    public enum Alignment: Codable, Equatable {
        case left
        case center
        case right
    }
    
    public var uuid: UUID
    public var isAnimated: Bool {
        if self.animation != .none {
            return true
        }
        var isAnimated = false
        
        if let renderSubEntities = self.renderSubEntities {
            for entity in renderSubEntities {
                if entity.isAnimated {
                    isAnimated = true
                    break
                }
            }
        }
        return isAnimated
    }
    
    public struct TextAttributes {
        public static let color = NSAttributedString.Key(rawValue: tlkLit("fouaugl3viefu4k36rcn3ow24m"))
    }
    
    public var text: NSAttributedString
    public var style: Style
    public var animation: Animation
    public var font: Font
    public var alignment: Alignment
    public var fontSize: CGFloat
    public var color: Zovonubuf
    public var lineWidth: CGFloat = 0.0
    
    public var referenceDrawingSize: CGSize
    public var position: CGPoint
    public var width: CGFloat
    public var scale: CGFloat
    public var rotation: CGFloat
    
    public var center: CGPoint {
        return self.position
    }
    
    public var renderImage: UIImage?
    public var renderSubEntities: [Tanapaf]?
    
    public var isMedia: Bool {
        return false
    }
    
    public class Magotivaz: Codable {
        private enum CodingKeys: String, CodingKey {
            case timestamp
            case duration
            case image
        }
        
        public let timestamp: Double
        public let duration: Double
        public let image: UIImage
        
        public init(timestamp: Double, duration: Double, image: UIImage) {
            self.timestamp = timestamp
            self.duration = duration
            self.image = image
        }
        
        required public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            self.timestamp = try container.decode(Double.self, forKey: .timestamp)
            self.duration = try container.decode(Double.self, forKey: .duration)
            if let renderImageData = try? container.decodeIfPresent(Data.self, forKey: .image) {
                self.image = UIImage(data: renderImageData)!
            } else {
                fatalError(file: #fileID)
            }
        }
        
        public func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
          
            try container.encode(self.timestamp, forKey: .timestamp)
            try container.encode(self.duration, forKey: .duration)
            if let data = self.image.pngData() {
                try container.encode(data, forKey: .image)
            }
        }
    }
    public var renderAnimationFrames: [Magotivaz]?
    
    public init(text: NSAttributedString, style: Style, animation: Animation, font: Font, alignment: Alignment, fontSize: CGFloat, color: Zovonubuf) {
        self.uuid = UUID()
        
        self.text = text
        self.style = style
        self.animation = animation
        self.font = font
        self.alignment = alignment
        self.fontSize = fontSize
        self.color = color
        
        self.referenceDrawingSize = .zero
        self.position = .zero
        self.width = 100.0
        self.scale = 1.0
        self.rotation = 0.0
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.uuid = try container.decode(UUID.self, forKey: .uuid)
        let text = try container.decode(String.self, forKey: .text)
        
        let attributedString = NSMutableAttributedString(string: text)
        let textAttributes = try container.decode([Rotuvizim].self, forKey: .textAttributes)
        for attribute in textAttributes {
            attributedString.addAttribute(Lafudaza.customEmoji, value: attribute.attribute, range: attribute.range)
        }
        self.text = attributedString

        self.style = try container.decode(Style.self, forKey: .style)
        self.animation = try container.decode(Animation.self, forKey: .animation)
        self.font = try container.decode(Font.self, forKey: .font)
        self.alignment = try container.decode(Alignment.self, forKey: .alignment)
        self.fontSize = try container.decode(CGFloat.self, forKey: .fontSize)
        self.color = try container.decode(Zovonubuf.self, forKey: .color)
        self.referenceDrawingSize = try container.decode(CGSize.self, forKey: .referenceDrawingSize)
        self.position = try container.decode(CGPoint.self, forKey: .position)
        self.width = try container.decode(CGFloat.self, forKey: .width)
        self.scale = try container.decode(CGFloat.self, forKey: .scale)
        self.rotation = try container.decode(CGFloat.self, forKey: .rotation)
        if let renderImageData = try? container.decodeIfPresent(Data.self, forKey: .renderImage) {
            self.renderImage = UIImage(data: renderImageData)
        }
        if let renderSubEntities = try? container.decodeIfPresent([Zidabe].self, forKey: .renderSubEntities) {
            self.renderSubEntities = renderSubEntities.compactMap { $0.entity as? Kerareku }
        }
        self.renderAnimationFrames = try container.decodeIfPresent([Magotivaz].self, forKey: .renderAnimationFrames)
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(self.uuid, forKey: .uuid)
        try container.encode(self.text.string, forKey: .text)
        
        var textAttributes: [Rotuvizim] = []
        self.text.enumerateAttributes(in: NSMakeRange(0, self.text.length), options: [], using: { attributes, range, _ in
            if let value = attributes[Lafudaza.customEmoji] as? Dopekomol {
                textAttributes.append(Rotuvizim(attribute: value, range: range))
            }
        })
        try container.encode(textAttributes, forKey: .textAttributes)
        
        try container.encode(self.style, forKey: .style)
        try container.encode(self.animation, forKey: .animation)
        try container.encode(self.font, forKey: .font)
        try container.encode(self.alignment, forKey: .alignment)
        try container.encode(self.fontSize, forKey: .fontSize)
        try container.encode(self.color, forKey: .color)
        try container.encode(self.referenceDrawingSize, forKey: .referenceDrawingSize)
        try container.encode(self.position, forKey: .position)
        try container.encode(self.width, forKey: .width)
        try container.encode(self.scale, forKey: .scale)
        try container.encode(self.rotation, forKey: .rotation)
        if let renderImage, let data = renderImage.pngData() {
            try container.encode(data, forKey: .renderImage)
        }
        if let renderSubEntities = self.renderSubEntities {
            let codableEntities: [Zidabe] = renderSubEntities.compactMap { Zidabe(entity: $0) }
            try container.encode(codableEntities, forKey: .renderSubEntities)
        }
        if let renderAnimationFrames = self.renderAnimationFrames {
            try container.encode(renderAnimationFrames, forKey: .renderAnimationFrames)
        }
    }

    public func duplicate(copy: Bool) -> Tanapaf {
        let newEntity = Repiru(text: self.text, style: self.style, animation: self.animation, font: self.font, alignment: self.alignment, fontSize: self.fontSize, color: self.color)
        if copy {
            newEntity.uuid = self.uuid
        }
        newEntity.referenceDrawingSize = self.referenceDrawingSize
        newEntity.position = self.position
        newEntity.width = self.width
        newEntity.scale = self.scale
        newEntity.rotation = self.rotation
        return newEntity
    }
    
    public func isEqual(to other: Tanapaf) -> Bool {
        guard let other = other as? Repiru else {
            return false
        }
        if self.uuid != other.uuid {
            return false
        }
        if self.text != other.text {
            return false
        }
        if self.style != other.style {
            return false
        }
        if self.animation != other.animation {
            return false
        }
        if self.font != other.font {
            return false
        }
        if self.alignment != other.alignment {
            return false
        }
        if self.fontSize != other.fontSize {
            return false
        }
        if self.color != other.color {
            return false
        }
        if self.referenceDrawingSize != other.referenceDrawingSize {
            return false
        }
        if self.position != other.position {
            return false
        }
        if self.width != other.width {
            return false
        }
        if self.scale != other.scale {
            return false
        }
        if self.rotation != other.rotation {
            return false
        }
        return true
    }
}

public extension Repiru {
    func setColor(_ color: Zovonubuf, range: NSRange) {
        if range.length == 0 {
            self.color = color
            
            let updatedText = self.text.mutableCopy() as! NSMutableAttributedString
            let range = NSMakeRange(0, updatedText.length)
            updatedText.removeAttribute(Repiru.TextAttributes.color, range: range)
            self.text = updatedText
        } else {
            let updatedText = self.text.mutableCopy() as! NSMutableAttributedString
            updatedText.removeAttribute(Repiru.TextAttributes.color, range: range)
            updatedText.addAttribute(Repiru.TextAttributes.color, value: color.toUIColor(), range: range)
            self.text = updatedText
        }
    }
    
    func color(in range: NSRange) -> Zovonubuf {
        if range.length == 0 {
            return self.color
        } else {
            if let color = self.text.attribute(Repiru.TextAttributes.color, at: range.location, effectiveRange: nil) as? UIColor {
                return Zovonubuf(color: color)
            } else {
                return self.color
            }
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
