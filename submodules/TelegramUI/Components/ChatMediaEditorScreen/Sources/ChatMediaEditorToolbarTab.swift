import Foundation
import UIKit
import Photos
import AVFoundation
import TlkCanvas
import TlkReactive
import TlkLook

/// The editor's toolbar tabs. Raw values match the bits the toolbar ids were built from ("tab.<rawValue>"), so ids and
/// tests stay the same.
public struct ChatMediaEditorTab: OptionSet, Hashable {
    public let rawValue: UInt

    public init(rawValue: UInt) {
        self.rawValue = rawValue
    }

    public static let cropTab = ChatMediaEditorTab(rawValue: 1 << 0)
    public static let rotateTab = ChatMediaEditorTab(rawValue: 1 << 1)
    public static let mirrorTab = ChatMediaEditorTab(rawValue: 1 << 2)
    public static let paintTab = ChatMediaEditorTab(rawValue: 1 << 3)
    public static let eraserTab = ChatMediaEditorTab(rawValue: 1 << 4)
    public static let stickerTab = ChatMediaEditorTab(rawValue: 1 << 5)
    public static let textTab = ChatMediaEditorTab(rawValue: 1 << 6)
    public static let toolsTab = ChatMediaEditorTab(rawValue: 1 << 7)
    public static let qualityTab = ChatMediaEditorTab(rawValue: 1 << 8)
    public static let timerTab = ChatMediaEditorTab(rawValue: 1 << 9)
    public static let aspectRatioTab = ChatMediaEditorTab(rawValue: 1 << 10)
    public static let tintTab = ChatMediaEditorTab(rawValue: 1 << 11)
    public static let blurTab = ChatMediaEditorTab(rawValue: 1 << 12)
    public static let curvesTab = ChatMediaEditorTab(rawValue: 1 << 13)
}

/// What the right button of the editor's bottom row does.
public enum ChatMediaEditorDoneButton: Equatable {
    case send
    case check
    case done
    case schedule
}

func chatMediaEditorTabIconName(_ tab: ChatMediaEditorTab) -> String {
    switch tab {
    case .cropTab:
        return "Media Editor/kmuhn6y"
    case .toolsTab:
        return "Media Editor/ixsj5f5hlc674itzum"
    case .rotateTab:
        return "Chat Media Editor/hsfsmi34zq"
    case .paintTab:
        return "Media Editor/h2atyilbyu"
    case .stickerTab:
        return "Media Editor/yobz2ktm56wvzfuo"
    case .textTab:
        return "Media Editor/tl2nmllcmcba"
    case .eraserTab:
        return "Chat Media Editor/foldgmln3m"
    case .mirrorTab:
        return "Media Editor/eogsamdh3m"
    case .aspectRatioTab:
        return "Chat Media Editor/ixzyjb5xlcbpuodex4"
    case .tintTab:
        return "Media Editor/iqzxp7y"
    case .blurTab:
        return "Media Editor/ki3gz6i"
    case .curvesTab:
        return "Media Editor/fwisandn3i"
    default:
        return "Media Editor/kmuhn6y"
    }
}

/// Accent of the editor's controls (values, the active mute icon).
let chatMediaEditorAccentColor = UIColor(rgb: 0xffd300)

func chatMediaEditorRoundedFont(ofSize size: CGFloat) -> UIFont {
    let descriptor = UIFont.boldSystemFont(ofSize: size).fontDescriptor
    guard let rounded = descriptor.withDesign(.rounded) else {
        return UIFont.boldSystemFont(ofSize: size)
    }
    return UIFont(descriptor: rounded, size: size)
}

func chatMediaEditorQualityIcon(isPhoto: Bool, highQuality: Bool, preset: Int, color: UIColor) -> UIImage? {
    let label: String
    if isPhoto {
        label = highQuality ? "HD" : "SD"
    } else {
        switch preset {
        case 1:
            label = "240"
        case 2:
            label = "360"
        case 3:
            label = "480"
        case 4:
            label = "720"
        case 5:
            label = "HD"
        default:
            label = "480"
        }
    }

    let size = CGSize(width: isPhoto ? 24.0 : 28.0, height: 24.0)
    let lineWidth = 2.0 - UIScreenPixel
    let rect = CGRect(origin: .zero, size: size).insetBy(dx: lineWidth / 2.0, dy: lineWidth / 2.0)

    return generateImage(size, rotatedContext: { _, context in
        context.clear(CGRect(origin: .zero, size: size))
        context.setStrokeColor(color.cgColor)
        context.setLineWidth(lineWidth)
        context.addPath(UIBezierPath(roundedRect: rect, cornerRadius: 7.0).cgPath)
        context.strokePath()

        let font = Font.with(size: 11.0, design: .round, weight: .bold)
        let attributes: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: color,
            .kern: -0.7
        ]
        let textSize = label.size(withAttributes: attributes)
        UIGraphicsPushContext(context)
        label.draw(
            in: CGRect(
                x: floorToScreenPixels((size.width - textSize.width) / 2.0) + UIScreenPixel,
                y: 5.0,
                width: textSize.width,
                height: textSize.height
            ),
            withAttributes: attributes
        )
        UIGraphicsPopContext()
    })
}

/// The filled HD/SD badge of the photo quality tooltip.
func chatMediaEditorFilledQualityIcon(highQuality: Bool) -> UIImage? {
    let lineWidth = 2.0 - UIScreenPixel
    let size = CGSize(width: 26.0, height: 22.0)
    let rect = CGRect(origin: .zero, size: size).insetBy(dx: lineWidth / 2.0, dy: lineWidth / 2.0)
    let label = highQuality ? "HD" : "SD"
    return generateImage(size, rotatedContext: { _, context in
        context.clear(CGRect(origin: .zero, size: size))
        context.addPath(UIBezierPath(roundedRect: rect, cornerRadius: 5.0).cgPath)
        context.setFillColor(UIColor.white.cgColor)
        context.fillPath()
        context.setBlendMode(.clear)

        let font = chatMediaEditorRoundedFont(ofSize: 11.0)
        let attributes: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: UIColor.white
        ]
        let textSize = label.size(withAttributes: attributes)
        UIGraphicsPushContext(context)
        label.draw(in: CGRect(x: (size.width - textSize.width) / 2.0 + UIScreenPixel, y: 4.0, width: textSize.width, height: textSize.height), withAttributes: attributes)
        UIGraphicsPopContext()
    })
}

let chatMediaEditorCameraIcon: UIImage? = generateImage(CGSize(width: 30.0, height: 30.0), rotatedContext: { size, context in
    context.clear(CGRect(origin: .zero, size: size))
    context.setFillColor(UIColor(white: 0.0, alpha: 0.5).cgColor)
    context.addPath(UIBezierPath(roundedRect: CGRect(x: 0.5, y: 0.5, width: 29.0, height: 29.0), cornerRadius: 8.5).cgPath)
    context.fillPath()
    if let icon = UIImage(bundleImageName: "Chat Media Editor/fwct6j32za") {
        UIGraphicsPushContext(context)
        icon.draw(at: .zero)
        UIGraphicsPopContext()
    }
})

let chatMediaEditorMuteIcon: UIImage? = UIImage(bundleImageName: "Chat Media Editor/luxw33q")
let chatMediaEditorMuteActiveIcon: UIImage? = UIImage(bundleImageName: "Chat Media Editor/opokg").flatMap { generateTintedImage(image: $0, color: chatMediaEditorAccentColor) }

/// Thumbnail side of the selected-media strip by the screen's long side.
func chatMediaEditorStripThumbnailSize(screenSize: CGSize = UIScreen.main.bounds.size, scale: CGFloat = UIScreen.main.scale) -> CGSize {
    let width = max(screenSize.width, screenSize.height)
    guard scale >= 2.0 - CGFloat(Float.ulpOfOne) else {
        return CGSize(width: 106.0, height: 106.0)
    }
    let pixel = 1.0 / scale
    let epsilon = CGFloat(Float.ulpOfOne)
    let side: CGFloat
    if width >= 956.0 - epsilon {
        side = 145.0 + pixel
    } else if width >= 926.0 - epsilon {
        side = 141.0 + pixel
    } else if width >= 896.0 - epsilon {
        side = 137.0 - pixel
    } else if width >= 874.0 - epsilon {
        side = 133.0 - pixel
    } else if width >= 844.0 - epsilon {
        side = 129.0 - pixel
    } else if width >= 812.0 - epsilon {
        side = 124.0 - pixel
    } else if width >= 736.0 - epsilon {
        side = 137.0 - pixel
    } else if width >= 667.0 - epsilon {
        side = 124.0 - pixel
    } else {
        side = 106.0 - pixel
    }
    return CGSize(width: side, height: side)
}

/// "%@ B" / "%@ KB" / "%@ MB" with whole bytes and kilobytes and `precision` decimals of megabytes.
func chatMediaEditorFileSizeString(_ size: Int64, precision: Int, strings: PresentationStrings) -> String {
    if size < 1024 {
        return strings.FileSize_B("\(Int(size))").string
    } else if size < 1024 * 1024 {
        return strings.FileSize_KB("\(Int(size / 1024))").string
    } else {
        let value = String(format: "%0.\(precision)f", Double(Float(size) / 1024.0 / 1024.0))
        return strings.FileSize_MB(value).string
    }
}

struct ChatMediaEditorAssetFileAttributes {
    var fileName: String?
    var fileSize: Int
    var dimensions: CGSize
}

/// Name, size and dimensions of a library asset; a video reads them from the file it plays from.
func chatMediaEditorAssetFileAttributes(_ asset: PHAsset) -> Ludadet<ChatMediaEditorAssetFileAttributes, Vudakuf> {
    let dimensions = CGSize(width: asset.pixelWidth, height: asset.pixelHeight)
    let resource = PHAssetResource.assetResources(for: asset).first
    let base = ChatMediaEditorAssetFileAttributes(
        fileName: (asset.value(forKey: "filename") as? String) ?? resource?.originalFilename,
        fileSize: (resource?.value(forKey: "fileSize") as? NSNumber)?.intValue ?? 0,
        dimensions: dimensions
    )
    guard asset.mediaType == .video else {
        return .single(base)
    }
    return Ludadet { subscriber in
        let options = PHVideoRequestOptions()
        options.isNetworkAccessAllowed = true
        let requestId = PHImageManager.default().requestAVAsset(forVideo: asset, options: options, resultHandler: { avAsset, _, _ in
            if let urlAsset = avAsset as? AVURLAsset {
                let size = (try? urlAsset.url.resourceValues(forKeys: [.fileSizeKey]))?.fileSize ?? 0
                subscriber.putNext(ChatMediaEditorAssetFileAttributes(fileName: urlAsset.url.lastPathComponent, fileSize: size, dimensions: dimensions))
            } else {
                subscriber.putNext(base)
            }
            subscriber.putCompletion()
        })
        return Zelemefa {
            PHImageManager.default().cancelImageRequest(requestId)
        }
    }
}
