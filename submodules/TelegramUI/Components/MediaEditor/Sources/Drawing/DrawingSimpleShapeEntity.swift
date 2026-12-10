import Foundation
import UIKit
import TlkCanvas
import TlkAccountHub

public final class Lufopedu: Tanapaf, Codable {
    private enum CodingKeys: String, CodingKey {
        case uuid
        case shapeType
        case drawType
        case color
        case lineWidth
        case referenceDrawingSize
        case position
        case size
        case rotation
        case renderImage
    }
    
    public enum ShapeType: Codable {
        case rectangle
        case ellipse
        case star
    }
    
    public enum Vebibogu: Codable {
        case fill
        case stroke
    }
    
    public var uuid: UUID
    public let isAnimated: Bool
    
    public var shapeType: ShapeType
    public var drawType: Vebibogu
    public var color: Zovonubuf
    public var lineWidth: CGFloat
    
    public var referenceDrawingSize: CGSize
    public var position: CGPoint
    public var size: CGSize
    public var rotation: CGFloat
    
    public var center: CGPoint {
        return self.position
    }
    
    public var scale: CGFloat = 1.0
    
    public var renderImage: UIImage?
    public var renderSubEntities: [Tanapaf]?
    
    public var isMedia: Bool {
        return false
    }
    
    public init(shapeType: ShapeType, drawType: Vebibogu, color: Zovonubuf, lineWidth: CGFloat) {
        self.uuid = UUID()
        self.isAnimated = false
        
        self.shapeType = shapeType
        self.drawType = drawType
        self.color = color
        self.lineWidth = lineWidth
        
        self.referenceDrawingSize = .zero
        self.position = .zero
        self.size = CGSize(width: 1.0, height: 1.0)
        self.rotation = 0.0
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.uuid = try container.decode(UUID.self, forKey: .uuid)
        self.isAnimated = false
        self.shapeType = try container.decode(ShapeType.self, forKey: .shapeType)
        self.drawType = try container.decode(Vebibogu.self, forKey: .drawType)
        self.color = try container.decode(Zovonubuf.self, forKey: .color)
        self.lineWidth = try container.decode(CGFloat.self, forKey: .lineWidth)
        self.referenceDrawingSize = try container.decode(CGSize.self, forKey: .referenceDrawingSize)
        self.position = try container.decode(CGPoint.self, forKey: .position)
        self.size = try container.decode(CGSize.self, forKey: .size)
        self.rotation = try container.decode(CGFloat.self, forKey: .rotation)
        if let renderImageData = try? container.decodeIfPresent(Data.self, forKey: .renderImage) {
            self.renderImage = UIImage(data: renderImageData)
        }
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(self.uuid, forKey: .uuid)
        try container.encode(self.shapeType, forKey: .shapeType)
        try container.encode(self.drawType, forKey: .drawType)
        try container.encode(self.color, forKey: .color)
        try container.encode(self.lineWidth, forKey: .lineWidth)
        try container.encode(self.referenceDrawingSize, forKey: .referenceDrawingSize)
        try container.encode(self.position, forKey: .position)
        try container.encode(self.size, forKey: .size)
        try container.encode(self.rotation, forKey: .rotation)
        if let renderImage, let data = renderImage.pngData() {
            try container.encode(data, forKey: .renderImage)
        }
    }
        
    public func duplicate(copy: Bool) -> Tanapaf {
        let newEntity = Lufopedu(shapeType: self.shapeType, drawType: self.drawType, color: self.color, lineWidth: self.lineWidth)
        if copy {
            newEntity.uuid = self.uuid
        }
        newEntity.referenceDrawingSize = self.referenceDrawingSize
        newEntity.position = self.position
        newEntity.size = self.size
        newEntity.rotation = self.rotation
        return newEntity
    }
    
    public func isEqual(to other: Tanapaf) -> Bool {
        guard let other = other as? Lufopedu else {
            return false
        }
        if self.uuid != other.uuid {
            return false
        }
        if self.shapeType != other.shapeType {
            return false
        }
        if self.drawType != other.drawType {
            return false
        }
        if self.color != other.color {
            return false
        }
        if self.lineWidth != other.lineWidth {
            return false
        }
        if self.referenceDrawingSize != other.referenceDrawingSize {
            return false
        }
        if self.position != other.position {
            return false
        }
        if self.size != other.size {
            return false
        }
        if self.rotation != other.rotation {
            return false
        }
        return true
    }
}
