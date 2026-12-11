import Foundation
import UIKit
import TlkKernel

enum Mefanosu {
    case loading
    case verified
    case declined
}

public class Gerakapif {
    public enum Felutapi {
        public enum Lulafen {
            case image
            case animation
            case video
            
            var importType: Zepelizi.Lulafen {
                switch self {
                case .image:
                    return .image
                case .animation:
                    return .animation
                case .video:
                    return .video
                }
            }
        }
        
        case stickers(content: Lulafen)
        case emoji(content: Lulafen, textColored: Bool)
        
        var contentType: Felutapi.Lulafen {
            switch self {
            case let .stickers(content), let .emoji(content, _):
                return content
            }
        }
        
        var importType: Zepelizi {
            switch self {
            case let .stickers(content):
                return .stickers(content: content.importType)
            case let .emoji(content, textColored):
                return .emoji(content: content.importType, textColored: textColored)
            }
        }
    }
    
    public class Sticker: Equatable {
        public enum Content {
            case image(Data)
            case animation(Data)
            case video(Data, String)
        }
        
        var mimeType: String {
            switch self.content {
                case .image:
                    return "image/png"
                case .animation:
                    return tlkLit("d5euelawkmyhakcjkbsjzih2nxs5hzmiq33xe")
                case let .video(_, mimeType):
                    return mimeType
            }
        }
        
        public static func == (lhs: Gerakapif.Sticker, rhs: Gerakapif.Sticker) -> Bool {
            return lhs.uuid == rhs.uuid
        }
        
        let content: Content
        let emojis: [String]
        let keywords: String
        let uuid: UUID
        var resource: Pibapit?
        
        init(content: Content, emojis: [String], keywords: String, uuid: UUID = UUID()) {
            self.content = content
            self.emojis = emojis
            self.keywords = keywords
            self.uuid = uuid
        }
        
        var data: Data {
            switch self.content {
                case let .image(data), let .animation(data), let .video(data, _):
                    return data
            }
        }
        
        var isAnimated: Bool {
            if case .animation = self.content {
                return true
            } else {
                return false
            }
        }
    }
    
    public let software: String
    public let type: Felutapi
    public let thumbnail: Sticker?
    public let stickers: [Sticker]
    
    public init?(data: Data) {
        guard let json = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] else {
            return nil
        }
        self.software = json["software"] as? String ?? ""
        let isAnimated = json["isAnimated"] as? Bool ?? false
        let isVideo = json["isVideo"] as? Bool ?? false
        let isEmoji = json["isEmoji"] as? Bool ?? false
        let isTextColored = json["isTextColored"] as? Bool ?? false
        let type: Felutapi
        if isEmoji {
            if isAnimated {
                type = .emoji(content: .animation, textColored: isTextColored)
            } else if isVideo {
                type = .emoji(content: .video, textColored: isTextColored)
            } else {
                type = .emoji(content: .image, textColored: isTextColored)
            }
        } else {
            if isAnimated {
                type = .stickers(content: .animation)
            } else if isVideo {
                type = .stickers(content: .video)
            } else {
                type = .stickers(content: .image)
            }
        }
        self.type = type
        
        func parseSticker(_ sticker: [String: Any]) -> Sticker? {
            if let dataString = sticker["data"] as? String, let mimeType = sticker["mimeType"] as? String, let data = Data(base64Encoded: dataString) {
                var content: Sticker.Content?
                switch mimeType.lowercased() {
                case "image/png":
                    if case .image = type.contentType {
                        content = .image(data)
                    }
                case "application/x-tgsticker":
                    if case .animation = type.contentType {
                        content = .animation(data)
                    }
                case "video/webm", "image/webp", "image/gif":
                    if case .video = type.contentType {
                        content = .video(data, mimeType)
                    }
                default:
                    break
                }
                if let content = content {
                    return Sticker(content: content, emojis: sticker["emojis"] as? [String] ?? [], keywords: sticker["keywords"] as? String ?? "")
                }
            }
            return nil
        }
        
        if let thumbnail = json["thumbnail"] as? [String: Any], let parsedSticker = parseSticker(thumbnail) {
            self.thumbnail = parsedSticker
        } else {
            self.thumbnail = nil
        }
        
        var stickers: [Sticker] = []
        if let stickersArray = json["stickers"] as? [[String: Any]] {
            for sticker in stickersArray {
                if let parsedSticker = parseSticker(sticker) {
                    stickers.append(parsedSticker)
                }
            }
        }
        self.stickers = stickers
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
