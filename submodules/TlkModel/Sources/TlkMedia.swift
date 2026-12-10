import Foundation

/// What a media item is, as a screen draws it.
public enum TlkMediaKind: String, Hashable, Sendable, Codable, CaseIterable {
    case photo
    case video
    case roundVideo
    case voice
    case audio
    case sticker
    case animation
    case file
    case other

    /// The kind of a document from its flags. The order matters: a round video is also a video, a voice note is
    /// also audio, an animated sticker is also an animation.
    public static func classify(
        mimeType: String?,
        isVoice: Bool,
        isRoundVideo: Bool,
        isVideo: Bool,
        isSticker: Bool,
        isAnimation: Bool,
        isMusic: Bool
    ) -> TlkMediaKind {
        if isSticker {
            return .sticker
        }
        if isVoice {
            return .voice
        }
        if isRoundVideo {
            return .roundVideo
        }
        if isAnimation {
            return .animation
        }
        if isVideo {
            return .video
        }
        if isMusic {
            return .audio
        }
        if let mimeType = mimeType?.lowercased() {
            if mimeType.hasPrefix("image/") && mimeType != "image/webp" {
                return .photo
            }
            if mimeType.hasPrefix("video/") {
                return .video
            }
            if mimeType.hasPrefix("audio/") {
                return .audio
            }
        }
        return .file
    }
}

/// A size in pixels.
public struct TlkPixelSize: Hashable, Sendable, Codable {
    public let width: Int32
    public let height: Int32

    public init(width: Int32, height: Int32) {
        self.width = width
        self.height = height
    }

    /// Width over height; 1 for an empty size, so layout never divides by zero.
    public var aspectRatio: Double {
        if self.width <= 0 || self.height <= 0 {
            return 1.0
        }
        return Double(self.width) / Double(self.height)
    }
}

/// A media item of a message: what it is and how big, not its bytes. Bytes come from `TlkMediaService`.
public struct TlkMediaItem: Hashable, Sendable, Codable {
    public let id: TlkMediaID?
    public let kind: TlkMediaKind
    public let mimeType: String?
    public let byteSize: Int64?
    public let pixelSize: TlkPixelSize?
    public let duration: Double?
    public let fileName: String?

    public init(
        id: TlkMediaID?,
        kind: TlkMediaKind,
        mimeType: String? = nil,
        byteSize: Int64? = nil,
        pixelSize: TlkPixelSize? = nil,
        duration: Double? = nil,
        fileName: String? = nil
    ) {
        self.id = id
        self.kind = kind
        self.mimeType = mimeType
        self.byteSize = byteSize
        self.pixelSize = pixelSize
        self.duration = duration
        self.fileName = fileName
    }
}

/// A picture of a peer (avatar) at one size.
public struct TlkImageRef: Hashable, Sendable, Codable {
    public let media: TlkMediaID?
    public let pixelSize: TlkPixelSize

    public init(media: TlkMediaID?, pixelSize: TlkPixelSize) {
        self.media = media
        self.pixelSize = pixelSize
    }
}

/// Where a media download stands.
public enum TlkMediaProgress: Hashable, Sendable, Codable {
    case remote
    case loading(fraction: Double)
    case local(path: String)
}
