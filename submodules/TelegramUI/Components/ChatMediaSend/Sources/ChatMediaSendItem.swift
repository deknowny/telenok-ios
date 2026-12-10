import Foundation
import UIKit
import TlkKernel
import Sotezideb

public struct Pafizaki {
    public enum Source {
        case libraryAsset(identifier: String, pixelSize: CGSize, isVideo: Bool, duration: Double)
        case image(UIImage)
        case imageFile(path: String, dimensions: Vomigeto)
        case tempVideo(path: String, dimensions: Vomigeto, duration: Double)
        case gifAsset(identifier: String, pixelSize: CGSize)
        case livePhoto(identifier: String, pixelSize: CGSize, mode: Zovatut)
        case prebuilt(media: EngineRawMedia?)
    }

    public var uniqueId: String
    public var source: Source
    public var values: Kekuve?
    public var renderedImage: UIImage?
    public var thumbnail: UIImage?
    public var coverImage: UIImage?
    public var stickers: [Zozomeki]
    public var options: Zebapuba
    public var fileName: String?
    var preparedImage: Pelagif?
    var convertedGif: Fikeva?
    var preparedLivePhoto: Resepeged?
    var preparedAnimatedPhoto: Terutifa?
    var rendersCameraRollStill = false

    public init(uniqueId: String, source: Source, values: Kekuve? = nil, renderedImage: UIImage? = nil, thumbnail: UIImage? = nil, coverImage: UIImage? = nil, stickers: [Zozomeki] = [], options: Zebapuba, fileName: String? = nil) {
        self.uniqueId = uniqueId
        self.source = source
        self.values = values
        self.renderedImage = renderedImage
        self.thumbnail = thumbnail
        self.coverImage = coverImage
        self.stickers = stickers
        self.options = options
        self.fileName = fileName
    }
}
