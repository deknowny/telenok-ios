import Foundation
import UIKit
import Photos
import AVFoundation
import TlkMediaPick

/// One item picked in the media picker (a library asset, a pasted image or a pasted video) — Telenok's own type
/// instead of LegacyComponents' TGMediaAsset / UIImage+TGMediaSelectableItem / TGCameraCapturedVideo (plan O3.6,
/// group 13). The picker keeps them in `ChatMediaPickSelection`; the chat media editor's gallery reads them back.
public enum ChatMediaPickedItem {
    case asset(PHAsset)
    case image(UIImage, id: String)
    case video(URL)

    /// The id the selection, the edits and the editor's item store key the item by: the asset's local identifier,
    /// the pasted image's id, the pasted video's URL string (the same ids TGMediaAsset / TGCameraCapturedVideo had).
    public var uniqueId: String {
        switch self {
        case let .asset(asset):
            return asset.localIdentifier
        case let .image(_, id):
            return id
        case let .video(url):
            return url.absoluteString
        }
    }

    public var phAsset: PHAsset? {
        if case let .asset(asset) = self {
            return asset
        }
        return nil
    }

    public var isVideo: Bool {
        switch self {
        case let .asset(asset):
            return asset.mediaType == .video
        case .image:
            return false
        case .video:
            return true
        }
    }

    public var isGif: Bool {
        if case let .asset(asset) = self {
            return chatMediaSendAssetIsGif(asset)
        }
        return false
    }

    /// A picked library asset by its local identifier (the editor's gallery browsing the library).
    public static func libraryAsset(localIdentifier: String) -> ChatMediaPickedItem? {
        guard let asset = PHAsset.fetchAssets(withLocalIdentifiers: [localIdentifier], options: nil).firstObject else {
            return nil
        }
        return .asset(asset)
    }
}

/// A stable id for a pasted image while it lives (pasteboard items have no identifier of their own).
public func chatMediaPickedImageId(_ image: UIImage) -> String {
    return "image:\(UInt(bitPattern: ObjectIdentifier(image).hashValue))"
}

/// Size and duration of a pasted video file; nil when the file has no video track.
public func chatMediaPickedVideoInfo(url: URL) -> (dimensions: CGSize, duration: Double)? {
    let asset = AVURLAsset(url: url)
    guard let track = asset.tracks(withMediaType: .video).first else {
        return nil
    }
    let transformed = track.naturalSize.applying(track.preferredTransform)
    let size = CGSize(width: abs(transformed.width), height: abs(transformed.height))
    let duration = CMTimeGetSeconds(asset.duration)
    guard size.width > 0.0, size.height > 0.0, duration.isFinite, duration > 0.0 else {
        return nil
    }
    return (size, duration)
}

/// The first frame of a pasted video, for the grid, the selected list and the sent message's thumbnail.
public func chatMediaPickedVideoThumbnail(url: URL, maximumSize: CGSize) -> UIImage? {
    let generator = AVAssetImageGenerator(asset: AVURLAsset(url: url))
    generator.appliesPreferredTrackTransform = true
    generator.maximumSize = maximumSize
    guard let image = try? generator.copyCGImage(at: .zero, actualTime: nil) else {
        return nil
    }
    return UIImage(cgImage: image)
}

public typealias ChatMediaPickSelection = TlkPickSelection<ChatMediaPickedItem>
public typealias ChatMediaPickEdits = TlkPickEdits<UIImage>
