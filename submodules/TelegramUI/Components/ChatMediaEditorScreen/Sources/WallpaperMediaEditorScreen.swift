import Foundation
import UIKit
import Photos
import TKRender
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkAccountHub
import Sotezideb
import Dodefake
import Tosuzo

public struct Rafodu {
    public let toolValues: [Dudonu: Any]
}

private let wallpaperMediaEditorPeerId = Borusedu.Id(namespace: Namespaces.Peer.CloudUser, id: Borusedu.Id.Id._internalFromInt64Value(0))
private let wallpaperMediaEditorFullSizeMaxSide: CGFloat = 2048.0

public func wallpaperMediaEditorHiddenTools() -> [Dudonu] {
    return [.blur, .vignette]
}

public func wallpaperMediaEditorHasChanges(_ values: Kekuve) -> Bool {
    return values.hasAdjustments || values.hasTint || values.hasBlur || values.hasCurves
}

public func wallpaperMediaEditorState(values: Kekuve) -> Any {
    return Rafodu(toolValues: values.toolValues)
}

public func wallpaperMediaEditorInitialValues(previousState: Any?, dimensions: Vomigeto) -> Kekuve {
    let toolValues = (previousState as? Rafodu)?.toolValues ?? [:]
    return Kekuve(
        peerId: wallpaperMediaEditorPeerId,
        originalDimensions: dimensions,
        cropOffset: .zero,
        cropRect: nil,
        cropScale: 1.0,
        cropRotation: 0.0,
        cropMirroring: false,
        cropOrientation: nil,
        cropPerspective: .zero,
        gradientColors: nil,
        videoTrimRange: nil,
        videoBounce: false,
        videoIsMuted: false,
        videoIsFullHd: false,
        videoIsMirrored: false,
        videoVolume: 1.0,
        additionalVideoPath: nil,
        additionalVideoIsDual: false,
        additionalVideoMirroringChanges: [],
        additionalVideoPosition: nil,
        additionalVideoScale: nil,
        additionalVideoRotation: nil,
        additionalVideoPositionChanges: [],
        additionalVideoTrimRange: nil,
        additionalVideoOffset: nil,
        additionalVideoVolume: nil,
        collage: [],
        nightTheme: false,
        drawing: nil,
        maskDrawing: nil,
        entities: [],
        toolValues: toolValues,
        audioTrack: nil,
        audioTrackTrimRange: nil,
        audioTrackOffset: nil,
        audioTrackVolume: nil,
        audioTrackSamples: nil,
        collageTrackSamples: nil,
        coverImageTimestamp: nil,
        coverDimensions: nil,
        qualityPreset: .compressedVeryHigh
    )
}

public func wallpaperMediaEditorShouldApply(initialValues: Kekuve, finalValues: Kekuve) -> Bool {
    let changed = wallpaperMediaEditorHasChanges(finalValues) || wallpaperMediaEditorHasChanges(initialValues)
    let dimensions = initialValues.originalDimensions
    let initialTools = wallpaperMediaEditorInitialValues(previousState: wallpaperMediaEditorState(values: initialValues), dimensions: dimensions)
    let finalTools = wallpaperMediaEditorInitialValues(previousState: wallpaperMediaEditorState(values: finalValues), dimensions: dimensions)
    return changed && finalTools != initialTools
}

public func wallpaperMediaEditorReferenceImageFrame(referenceFrame: CGRect, cropRect: CGRect, imageSize: CGSize) -> CGRect {
    guard cropRect.width > 0.0, cropRect.height > 0.0 else {
        return referenceFrame
    }
    let scale = referenceFrame.width / cropRect.width
    return CGRect(
        x: referenceFrame.minX - cropRect.minX * scale,
        y: referenceFrame.minY - cropRect.minY * scale,
        width: imageSize.width * scale,
        height: imageSize.height * scale
    )
}

public func wallpaperMediaEditorFullSizeTarget(dimensions: Vomigeto) -> CGSize {
    return dimensions.cgSize.aspectFittedOrSmaller(CGSize(width: wallpaperMediaEditorFullSizeMaxSide, height: wallpaperMediaEditorFullSizeMaxSide))
}

public enum Ketofape {
    case rendered(UIImage)
    case notNeeded
    case unavailable
}

public enum Zedubesu: Equatable {
    case fullSizeApply(UIImage?)
    case apply
}

public func wallpaperMediaEditorDeliveries(shouldApply: Bool, fullSize: Ketofape) -> [Zedubesu] {
    guard shouldApply else {
        return []
    }
    switch fullSize {
    case let .rendered(image):
        return [.fullSizeApply(image), .apply]
    case .notNeeded:
        return [.fullSizeApply(nil), .apply]
    case .unavailable:
        return []
    }
}

public func wallpaperMediaEditorNormalizedImage(_ image: UIImage, maxPixelSide: CGFloat?) -> UIImage {
    let pixelSize = CGSize(width: (image.size.width * image.scale).rounded(), height: (image.size.height * image.scale).rounded())
    var target = pixelSize
    if let maxPixelSide {
        target = pixelSize.aspectFittedOrSmaller(CGSize(width: maxPixelSide, height: maxPixelSide))
        target = CGSize(width: max(1.0, target.width.rounded()), height: max(1.0, target.height.rounded()))
    }
    if image.scale == 1.0 && image.imageOrientation == .up && target == pixelSize && image.cgImage != nil {
        return image
    }
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1.0
    format.opaque = true
    return UIGraphicsImageRenderer(size: target, format: format).image { _ in
        image.draw(in: CGRect(origin: .zero, size: target))
    }
}

private let wallpaperMediaEditorRenderQueue = Tafomefe(name: tlkLit("3eowextxrdif5sjr5ofhqsn5xiij7dpwmdl77a5qy4"))

private func wallpaperMediaEditorRenderedImage(context: AccountContext, image: UIImage, values: Kekuve) -> UIImage? {
    let dimensions = Vomigeto(width: Int32((image.size.width * image.scale).rounded()), height: Int32((image.size.height * image.scale).rounded()))
    let renderValues = wallpaperMediaEditorInitialValues(previousState: wallpaperMediaEditorState(values: values), dimensions: dimensions)
    let editor = MediaEditor(context: context, mode: .default, subject: .image(image, dimensions), values: renderValues, isStandalone: true)
    editor.replaceSource(image, additionalImage: nil, time: .zero, mirror: false)
    let result = editor.resultImage
    editor.invalidate()
    return result
}

public final class Mapudeg: ViewController {
    final class Pidonufik: TKDisplayNode {
        private weak var controller: Mapudeg?
        private let context: AccountContext
        private let backgroundView = UIView()
        private let previewView = Sagokafa(frame: .zero)
        private let referenceSnapshotView: UIView?
        let mediaEditor: MediaEditor
        let initialValues: Kekuve
        private var validLayout: Vilenilo?
        private var isDisplayed = false
        private var didAnimateIn = false
        private var isDismissing = false

        init(controller: Mapudeg) {
            self.controller = controller
            self.context = controller.context
            self.referenceSnapshotView = controller.referenceSnapshotView
            let image = controller.normalizedScreenImage
            let dimensions = Vomigeto(width: Int32((image.size.width * image.scale).rounded()), height: Int32((image.size.height * image.scale).rounded()))
            self.initialValues = wallpaperMediaEditorInitialValues(previousState: controller.previousState, dimensions: dimensions)
            self.mediaEditor = MediaEditor(context: controller.context, mode: .default, subject: .image(image, dimensions), values: self.initialValues, hasHistogram: chatMediaEditorHasCurvesHistogram(.wallpaper))

            super.init()

            self.backgroundView.backgroundColor = .black
            self.backgroundView.alpha = 0.0
        }

        override func didLoad() {
            super.didLoad()

            self.view.disablesInteractiveTransitionGestureRecognizer = true
            self.view.disablesInteractiveModalDismiss = true

            if let referenceSnapshotView = self.referenceSnapshotView {
                self.view.addSubview(referenceSnapshotView)
            }
            self.view.addSubview(self.backgroundView)
            self.previewView.alpha = 0.0
            self.view.addSubview(self.previewView)

            let mediaEditor = self.mediaEditor
            mediaEditor.onFirstDisplay = { [weak self, weak mediaEditor] in
                Tafomefe.mainQueue().async {
                    guard let self, let mediaEditor, self.mediaEditor === mediaEditor else {
                        return
                    }
                    self.isDisplayed = true
                    self.animateInIfReady()
                }
            }
            mediaEditor.attachPreviewView(self.previewView, andPlay: false)
            Tafomefe.mainQueue().after(0.5) { [weak self] in
                guard let self else {
                    return
                }
                self.isDisplayed = true
                self.animateInIfReady()
            }
        }

        private func editorSafeInsets(layout: Vilenilo) -> UIEdgeInsets {
            var safeInsets = layout.safeInsets
            if layout.intrinsicInsets.bottom > 0.0 {
                safeInsets.bottom = layout.intrinsicInsets.bottom
            }
            return safeInsets
        }

        private func previewFrame(layout: Vilenilo) -> CGRect {
            let mediaSize = self.initialValues.originalDimensions.cgSize
            return chatMediaEditorToolPreviewFrame(kind: .tools, size: layout.size, safeInsets: self.editorSafeInsets(layout: layout), mediaSize: mediaSize, toolbarHeight: chatMediaEditorToolbarHeight)
        }

        private func referenceImageFrame() -> CGRect? {
            guard let controller = self.controller, let superview = controller.referenceView.superview else {
                return nil
            }
            let referenceFrame = superview.convert(controller.referenceView.frame, to: self.view)
            let imageSize = CGSize(width: controller.asset.pixelWidth, height: controller.asset.pixelHeight)
            return wallpaperMediaEditorReferenceImageFrame(referenceFrame: referenceFrame, cropRect: controller.cropRect, imageSize: imageSize)
        }

        func containerLayoutUpdated(layout: Vilenilo, transition: Baseven) {
            self.validLayout = layout
            transition.updateFrame(view: self.backgroundView, frame: CGRect(origin: .zero, size: layout.size))
            if let referenceSnapshotView = self.referenceSnapshotView, let controller = self.controller, let superview = controller.referenceView.superview {
                referenceSnapshotView.frame = superview.convert(controller.referenceView.frame, to: self.view)
            }
            if !self.isDismissing {
                transition.updateFrame(view: self.previewView, frame: self.previewFrame(layout: layout))
            }
            self.animateInIfReady()
        }

        private func animateInIfReady() {
            guard !self.didAnimateIn, self.isDisplayed, let layout = self.validLayout, let controller = self.controller else {
                return
            }
            self.didAnimateIn = true

            let previewFrame = self.previewFrame(layout: layout)
            self.previewView.frame = previewFrame
            self.previewView.alpha = 1.0
            if let sourceFrame = self.referenceImageFrame(), previewFrame.width > 0.0 {
                let scale = sourceFrame.width / previewFrame.width
                self.previewView.layer.animatePosition(from: CGPoint(x: sourceFrame.midX, y: sourceFrame.midY), to: CGPoint(x: previewFrame.midX, y: previewFrame.midY), duration: 0.3, timingFunction: kCAMediaTimingFunctionSpring)
                self.previewView.layer.animateScale(from: scale, to: 1.0, duration: 0.3, timingFunction: kCAMediaTimingFunctionSpring)
            }
            UIView.animate(withDuration: 0.25, delay: 0.15, options: [.curveLinear], animations: {
                self.backgroundView.alpha = 1.0
            }, completion: { [weak self] _ in
                self?.referenceSnapshotView?.removeFromSuperview()
            })

            let toolsScreen = Noseto(
                context: self.context,
                mediaEditor: self.mediaEditor,
                hiddenTools: wallpaperMediaEditorHiddenTools(),
                layoutStyle: .chat(previewFrame: previewFrame, mediaGeometry: nil, sidePanelFrame: nil)
            )
            toolsScreen.dismissed = { [weak self] in
                self?.toolsDismissed()
            }
            controller.present(toolsScreen, in: .current)
        }

        private func toolsDismissed() {
            guard !self.isDismissing, let controller = self.controller else {
                return
            }
            self.isDismissing = true
            let finalValues = self.mediaEditor.values
            let saving = wallpaperMediaEditorShouldApply(initialValues: self.initialValues, finalValues: finalValues)

            controller.beginTransitionOut(saving)

            if saving {
                let apply = controller.apply
                let fullSizeApply = controller.fullSizeApply
                let state = wallpaperMediaEditorState(values: finalValues)
                let _ = (self.results(values: finalValues)
                |> deliverOnMainQueue).startStandalone(next: { preview, fullSize in
                    for delivery in wallpaperMediaEditorDeliveries(shouldApply: true, fullSize: fullSize) {
                        switch delivery {
                        case let .fullSizeApply(image):
                            fullSizeApply(image)
                        case .apply:
                            apply(preview, state)
                        }
                    }
                })
            }

            self.animateOut(completion: { [weak self] in
                guard let self, let controller = self.controller else {
                    return
                }
                controller.finishTransitionOut()
                self.mediaEditor.invalidate()
                controller.dismiss()
            })
        }

        private func results(values: Kekuve) -> Ludadet<(UIImage, Ketofape), Vudakuf> {
            guard let controller = self.controller else {
                return .complete()
            }
            let context = self.context
            let screenImage = controller.normalizedScreenImage
            let hasChanges = wallpaperMediaEditorHasChanges(values)
            let preview: Ludadet<UIImage, Vudakuf> = Ludadet { subscriber in
                if hasChanges {
                    subscriber.putNext(wallpaperMediaEditorRenderedImage(context: context, image: screenImage, values: values) ?? screenImage)
                } else {
                    subscriber.putNext(screenImage)
                }
                subscriber.putCompletion()
                return EmptyDisposable
            }
            |> runOn(wallpaperMediaEditorRenderQueue)

            let fullSize: Ludadet<Ketofape, Vudakuf>
            if hasChanges {
                let asset = controller.asset
                let target = wallpaperMediaEditorFullSizeTarget(dimensions: Vomigeto(width: Int32(asset.pixelWidth), height: Int32(asset.pixelHeight)))
                fullSize = assetFullImage(asset, targetSize: target, contentMode: .aspectFit)
                |> mapToSignal { result -> Ludadet<UIImage?, Vudakuf> in
                    switch result {
                    case let .result(image):
                        return .single(image)
                    case .unavailable:
                        return .single(nil)
                    case .progress:
                        return .complete()
                    }
                }
                |> take(1)
                |> deliverOn(wallpaperMediaEditorRenderQueue)
                |> map { image -> Ketofape in
                    guard let image else {
                        return .unavailable
                    }
                    let normalized = wallpaperMediaEditorNormalizedImage(image, maxPixelSide: wallpaperMediaEditorFullSizeMaxSide)
                    guard let rendered = wallpaperMediaEditorRenderedImage(context: context, image: normalized, values: values) else {
                        return .unavailable
                    }
                    return .rendered(rendered)
                }
            } else {
                fullSize = .single(.notNeeded)
            }
            return combineLatest(preview, fullSize)
            |> take(1)
        }

        private func animateOut(completion: @escaping () -> Void) {
            UIView.animate(withDuration: 0.1, animations: {
                self.backgroundView.alpha = 0.0
            })
            let previewFrame = self.previewView.frame
            guard let targetFrame = self.referenceImageFrame(), previewFrame.width > 0.0 else {
                self.previewView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.3, removeOnCompletion: false, completion: { _ in
                    completion()
                })
                return
            }
            let scale = targetFrame.width / previewFrame.width
            self.previewView.layer.animatePosition(from: CGPoint(x: previewFrame.midX, y: previewFrame.midY), to: CGPoint(x: targetFrame.midX, y: targetFrame.midY), duration: 0.3, timingFunction: kCAMediaTimingFunctionSpring, removeOnCompletion: false)
            self.previewView.layer.animateScale(from: 1.0, to: scale, duration: 0.3, timingFunction: kCAMediaTimingFunctionSpring, removeOnCompletion: false, completion: { _ in
                completion()
            })
        }
    }

    fileprivate let context: AccountContext
    fileprivate let asset: PHAsset
    fileprivate let cropRect: CGRect
    fileprivate let previousState: Any?
    fileprivate let referenceView: UIView
    fileprivate let apply: (UIImage?, Any?) -> Void
    fileprivate let fullSizeApply: (UIImage?) -> Void
    fileprivate let beginTransitionOut: (Bool) -> Void
    fileprivate let finishTransitionOut: () -> Void
    fileprivate let normalizedScreenImage: UIImage
    fileprivate let referenceSnapshotView: UIView?

    private var node: Pidonufik {
        return self.displayNode as! Pidonufik
    }

    public init(context: AccountContext, asset: PHAsset, screenImage: UIImage, cropRect: CGRect, previousState: Any?, referenceView: UIView, apply: @escaping (UIImage?, Any?) -> Void, fullSizeApply: @escaping (UIImage?) -> Void, beginTransitionOut: @escaping (Bool) -> Void, finishTransitionOut: @escaping () -> Void) {
        self.context = context
        self.asset = asset
        self.cropRect = cropRect
        self.previousState = previousState
        self.referenceView = referenceView
        self.apply = apply
        self.fullSizeApply = fullSizeApply
        self.beginTransitionOut = beginTransitionOut
        self.finishTransitionOut = finishTransitionOut
        self.referenceSnapshotView = referenceView.snapshotView(afterScreenUpdates: false)
        self.normalizedScreenImage = wallpaperMediaEditorNormalizedImage(screenImage, maxPixelSide: nil)

        super.init(navigationBarPresentationData: nil)

        self.statusBar.statusBarStyle = .White
        self.supportedOrientations = Falumekuz(regularSize: .all, compactSize: .portrait)
        self.blocksBackgroundWhenInOverlay = true
        self.acceptsFocusWhenInOverlay = true
    }

    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    override public func loadDisplayNode() {
        self.displayNode = Pidonufik(controller: self)

        super.displayNodeDidLoad()
    }

    override public func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)

        self.node.containerLayoutUpdated(layout: layout, transition: transition)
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
