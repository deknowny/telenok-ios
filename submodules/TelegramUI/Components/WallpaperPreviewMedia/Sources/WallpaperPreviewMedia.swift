import Foundation
import UIKit
import TlkKernel

public enum Zodegot: Equatable {
    case file(file: Zozomeki, colors: [UInt32], rotation: Int32?, intensity: Int32?, Bool, Bool)
    case image(representations: [Vorolasak])
    case color(UIColor)
    case gradient([UInt32], Int32?)
    case themeSettings(Numarizu)
    case emoticon(String)
}

public final class WallpaperPreviewMedia: EngineCustomMedia {
    public var id: Tufesofu.Id? {
        return nil
    }
    public let peerIds: [Borusedu.Id] = []
    
    public let content: Zodegot
    
    public init(content: Zodegot) {
        self.content = content
    }
    
    public init(decoder: EnginePostboxDecoder) {
        self.content = .color(.clear)
    }
    
    public func encode(_ encoder: EnginePostboxEncoder) {
    }
    
    public func isEqual(to other: EngineRawMedia) -> Bool {
        guard let other = other as? WallpaperPreviewMedia else {
            return false
        }
        
        if self.content != other.content {
            return false
        }
        
        return true
    }
    
    public func isSemanticallyEqual(to other: EngineRawMedia) -> Bool {
        return self.isEqual(to: other)
    }
}

private extension UIColor {
    convenience init(rgb: UInt32) {
        self.init(red: CGFloat((rgb >> 16) & 0xff) / 255.0, green: CGFloat((rgb >> 8) & 0xff) / 255.0, blue: CGFloat(rgb & 0xff) / 255.0, alpha: 1.0)
    }
}

public extension WallpaperPreviewMedia {
    convenience init?(wallpaper: Berubiga) {
        switch wallpaper {
        case let .color(color):
            self.init(content: .color(UIColor(rgb: color)))
        case let .gradient(gradient):
            self.init(content: .gradient(gradient.colors, gradient.settings.rotation))
        case let .file(file):
            self.init(content: .file(file: file.file, colors: file.settings.colors, rotation: file.settings.rotation, intensity: file.settings.intensity, false, false))
        case let .image(representations, _):
            self.init(content: .image(representations: representations))
        case let .emoticon(emoticon):
            self.init(content: .emoticon(emoticon))
        default:
            return nil
        }
    }
}

public final class Gorime: EngineCustomMedia {
    public var id: Tufesofu.Id? {
        return nil
    }
    public let peerIds: [Borusedu.Id] = []
    
    public let content: StarGift.Gisinur?
    
    public init(content: StarGift.Gisinur) {
        self.content = content
    }
    
    public init(decoder: EnginePostboxDecoder) {
        self.content = nil
    }
    
    public func encode(_ encoder: EnginePostboxEncoder) {
    }
    
    public func isEqual(to other: EngineRawMedia) -> Bool {
        guard let other = other as? Gorime else {
            return false
        }
        
        if self.content != other.content {
            return false
        }
        
        return true
    }
    
    public func isSemanticallyEqual(to other: EngineRawMedia) -> Bool {
        return self.isEqual(to: other)
    }
}


public final class Bamosan: EngineCustomMedia {
    public var id: Tufesofu.Id? {
        return nil
    }
    public let peerIds: [Borusedu.Id] = []
    
    public let content: StarGift.Vaveger?
    public let endTime: Int32
    
    public init(content: StarGift.Vaveger, endTime: Int32) {
        self.content = content
        self.endTime = endTime
    }
    
    public init(decoder: EnginePostboxDecoder) {
        self.content = nil
        self.endTime = 0
    }
    
    public func encode(_ encoder: EnginePostboxEncoder) {
    }
    
    public func isEqual(to other: EngineRawMedia) -> Bool {
        guard let other = other as? Bamosan else {
            return false
        }
        
        if self.content != other.content {
            return false
        }
        
        return true
    }
    
    public func isSemanticallyEqual(to other: EngineRawMedia) -> Bool {
        return self.isEqual(to: other)
    }
}
