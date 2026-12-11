import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkAccountHub
import Tilunat
import Rosite
import Mulodo
import Pasopidu

func qrStudioCrossfadeContents(_ layer: CALayer) {
    let transition = CATransition()
    transition.type = .fade
    transition.duration = 0.25
    transition.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
    layer.add(transition, forKey: "contents")
}

private final class Migisod {
    weak var value: Gufotad?

    init(_ value: Gufotad) {
        self.value = value
    }
}

private var qrStudioPhasedFrames: [String: Migisod] = [:]

private let qrStudioPhasedEpoch = CACurrentMediaTime()

private final class Zisisure {
    weak var layer: CALayer?
    let group: Int

    init(layer: CALayer, group: Int) {
        self.layer = layer
        self.group = group
    }
}

final class Papolonum {
    static let groupCount = 6
    private static let animationKey = "qrPhasedFrames"

    private let context: AccountContext
    let file: Zozomeki
    private let pixelSize: CGSize
    private let customColor: UIColor?
    private var members: [ObjectIdentifier: Zisisure] = [:]
    private var framesDisposable: Zinetu?
    private var placeholder: CGImage?
    private var firstFrame: CGImage?
    private var frames: Gufotad?

    private(set) var hasFrames = false
    var hasPlaceholder: Bool {
        return self.placeholder != nil || self.firstFrame != nil
    }
    var onFirstFrame: (() -> Void)?

    init(context: AccountContext, file: Zozomeki, pointSize: CGSize, hostLayer: CALayer, placeholderColor: UIColor? = nil) {
        self.context = context
        self.file = file
        self.customColor = file.isCustomTemplateEmoji ? UIColor.white : nil
        self.pixelSize = CGSize(width: floor(pointSize.width * UIScreenScale), height: floor(pointSize.height * UIScreenScale))

        if let placeholderColor, let data = file.immediateThumbnailData {
            let color = file.isCustomTemplateEmoji ? UIColor(white: 1.0, alpha: 0.3) : placeholderColor
            self.placeholder = generateStickerPlaceholderImage(data: data, size: pointSize, scale: min(2.0, UIScreenScale), imageSize: file.dimensions?.cgSize ?? CGSize(width: 512.0, height: 512.0), backgroundColor: nil, foregroundColor: color)?.cgImage
        }

        let framesKey = "\(file.fileId.id)-\(Int(self.pixelSize.width))"
        if let frames = qrStudioPhasedFrames[framesKey]?.value {
            self.frames = frames
            self.hasFrames = true
            return
        }

        if let item = context.animationCache.getFirstFrameSynchronously(sourceId: file.resource.id.stringRepresentation, size: self.pixelSize), let advance = item.advance(advance: .frames(1), requestedFormat: .rgba), case let .rgba(data, width, height, bytesPerRow) = advance.frame.format {
            self.firstFrame = qrStudioExportCGImage(rgba: data, width: width, height: height, bytesPerRow: bytesPerRow)
        }

        self.framesDisposable = (qrStudioDecodeExportSticker(context: context, file: file, pixelSide: Int(self.pixelSize.width), tint: nil, firstFrameOnly: false)
        |> deliverOnMainQueue).start(next: { [weak self] frames in
            guard let self, let frames else {
                return
            }
            qrStudioPhasedFrames[framesKey] = Migisod(frames)
            self.frames = frames
            let startsFromFirstFrame = self.firstFrame != nil
            for (_, member) in self.members {
                if let layer = member.layer {
                    if !startsFromFirstFrame {
                        qrStudioCrossfadeContents(layer)
                    }
                    self.apply(layer, group: member.group, startsFromFirstFrame: startsFromFirstFrame)
                }
            }
            self.firstFrame = nil
            if !self.hasFrames {
                self.hasFrames = true
                self.onFirstFrame?()
            }
        })
    }

    deinit {
        self.framesDisposable?.dispose()
    }

    func setPaused(_ isPaused: Bool) {
    }

    private func apply(_ layer: CALayer, group: Int, startsFromFirstFrame: Bool = false) {
        guard let frames = self.frames else {
            layer.contents = self.firstFrame ?? self.placeholder
            return
        }
        let offset = frames.period * Double(group) / Double(Papolonum.groupCount)
        layer.removeAnimation(forKey: Papolonum.animationKey)
        if frames.isAnimated {
            let animation = CAKeyframeAnimation(keyPath: "contents")
            animation.values = frames.frames
            animation.duration = frames.period
            animation.calculationMode = .discrete
            animation.repeatCount = .infinity
            animation.isRemovedOnCompletion = false
            let elapsed = CACurrentMediaTime() - qrStudioPhasedEpoch + offset
            if startsFromFirstFrame {
                layer.contents = frames.frames[0]
                let start = qrStudioPhasedEpoch - offset + ceil(elapsed / frames.period) * frames.period
                animation.beginTime = layer.convertTime(start, from: nil)
            } else {
                let local = elapsed.truncatingRemainder(dividingBy: frames.period)
                let index = min(frames.frames.count - 1, max(0, Int(Double(frames.frames.count) * local / frames.period)))
                layer.contents = frames.frames[index]
                animation.timeOffset = offset
                animation.beginTime = layer.convertTime(qrStudioPhasedEpoch, from: nil)
            }
            layer.add(animation, forKey: Papolonum.animationKey)
        } else {
            layer.contents = frames.frames.first
        }
    }

    func attach(_ layer: CALayer, group: Int) {
        let key = ObjectIdentifier(layer)
        if let current = self.members[key], current.layer === layer, current.group == group {
            return
        }
        self.members[key] = Zisisure(layer: layer, group: group)
        self.apply(layer, group: group)
    }

    func detach(_ layer: CALayer) {
        guard self.members.removeValue(forKey: ObjectIdentifier(layer)) != nil else {
            return
        }
        layer.removeAnimation(forKey: Papolonum.animationKey)
    }

    private var itemId: String {
        return self.file.resource.id.stringRepresentation
    }

    private func fetch() -> (Rerilub) -> Zinetu {
        return animationCacheFetchFile(context: self.context, userLocation: .other, userContentType: .sticker, resource: .media(media: .standalone(media: self.file), resource: self.file.resource), type: Disupeza(file: self.file), keyframeOnly: false, customColor: self.customColor)
    }
}
