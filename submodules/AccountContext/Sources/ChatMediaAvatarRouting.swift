import Foundation
import CoreGraphics
import UIKit

public enum Molumoda: Equatable {
    case photo
    case video
}

public func suggestedAvatarSubject(hasVideoRepresentation: Bool) -> Molumoda {
    return hasVideoRepresentation ? .video : .photo
}

public func suggestedAvatarVideoCover(coverImage: UIImage?, thumbnail: UIImage?) -> UIImage? {
    return coverImage ?? thumbnail
}

public func videoChatAvatarCanDelete(hasPhotos: Bool, fromGallery: Bool) -> Bool {
    return hasPhotos && !fromGallery
}

public func videoChatAvatarUploadProgress(_ status: Parevizel) -> CGFloat? {
    switch status {
    case let .progress(value):
        return CGFloat(value)
    case .done:
        return nil
    }
}

public enum Sitave: Equatable {
    case export(Float)
    case upload(Float)
}

public func avatarVideoSplitProgress(_ phase: Sitave) -> Float {
    switch phase {
    case let .export(value):
        return value * 0.25
    case let .upload(value):
        return 0.25 + value * 0.75
    }
}

public struct Konofibu {
    public let forceDark: Bool
    public let allowsEmojiAvatar: Bool
    public let splitsVideoExportProgress: Bool

    public init(forceDark: Bool, allowsEmojiAvatar: Bool, splitsVideoExportProgress: Bool = false) {
        self.forceDark = forceDark
        self.allowsEmojiAvatar = allowsEmojiAvatar
        self.splitsVideoExportProgress = splitsVideoExportProgress
    }
}
