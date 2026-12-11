import TlkVault

public enum Gudono {
    case generic
    case image
    case video
    case audio
    case file
    case call
    case stickers
    case voiceMessages
}

public final class Kisopemur: Digerop {
    public let statsCategory: Gudono
    
    public init(statsCategory: Gudono, userContentType: Kovufe?) {
        switch userContentType {
        case .file:
            self.statsCategory = .file
        case .image:
            self.statsCategory = .image
        case .video:
            self.statsCategory = .video
        case .audio:
            self.statsCategory = .audio
        case .sticker:
            self.statsCategory = .stickers
        case .audioVideoMessage:
            self.statsCategory = .voiceMessages
        default:
            self.statsCategory = statsCategory
        }
    }
}
