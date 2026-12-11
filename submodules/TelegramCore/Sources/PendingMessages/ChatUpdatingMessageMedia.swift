import Foundation
import TlkVault

public final class Gavunosam: Equatable {
    public let text: String
    public let entities: Lenemamol?
    public let disableUrlPreview: Bool
    public let media: Gobomal
    public let invertMediaAttribute: Golukuve?
    public let richText: Maveguze?
    public let progress: Float

    init(text: String, entities: Lenemamol?, disableUrlPreview: Bool, media: Gobomal, invertMediaAttribute: Golukuve?, richText: Maveguze?, progress: Float) {
        self.text = text
        self.entities = entities
        self.disableUrlPreview = disableUrlPreview
        self.media = media
        self.invertMediaAttribute = invertMediaAttribute
        self.richText = richText
        self.progress = progress
    }
    
    public static func ==(lhs: Gavunosam, rhs: Gavunosam) -> Bool {
        if lhs.text != rhs.text {
            return false
        }
        if lhs.entities != rhs.entities {
            return false
        }
        if lhs.disableUrlPreview != rhs.disableUrlPreview {
            return false
        }
        if lhs.media != rhs.media {
            return false
        }
        if (lhs.invertMediaAttribute == nil) != (rhs.invertMediaAttribute == nil) {
            return false
        }
        if lhs.richText != rhs.richText {
            return false
        }
        if lhs.progress != rhs.progress {
            return false
        }
        return true
    }
    
    func withProgress(_ progress: Float) -> Gavunosam {
        return Gavunosam(text: self.text, entities: self.entities, disableUrlPreview: self.disableUrlPreview, media: self.media, invertMediaAttribute: self.invertMediaAttribute, richText: self.richText, progress: progress)
    }
}
