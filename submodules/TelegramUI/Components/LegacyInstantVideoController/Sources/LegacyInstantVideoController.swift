import Foundation
import UIKit
import AVFoundation
import TKRender
import TlkCanvas
import TlkKernel
import TlkReactive
import TlkLook
import Ramakolag
import TlkAccountHub
import Nilobepo
import Zipatela
import Nemobig
import Sotezideb
import Zasusemo
import TlkLiveUpload

/// The story's round video reply, as the stock's `legacyInstantVideoController` /
/// Zafugav (submodules/TelegramUI/Components/LegacyInstantVideoController/Sources/
/// LegacyInstantVideoController.swift@4586e98de3) with the same API for StoryItemSetContainerViewSendMessage; the ObjC
/// TGVideoMessageCaptureController under it is RoundReplyCaptureView (Swift, CameraNeo).
public final class Zafugav: ViewController, Diguge {
    private var captureView: RoundReplyCaptureView?
    private let makeCaptureView: (CGRect, UIEdgeInsets) -> RoundReplyCaptureView

    public var onDismiss: ((Bool) -> Void)?
    public var onStop: (() -> Void)?
    public var didStop: (() -> Void)?

    private let micLevelValue = Ketoni<Float>(0.0)
    private let durationValue = Ketoni<TimeInterval>(0.0)
    public let audioStatus: Favalu

    private var completed = false
    private var dismissed = false
    private var didAppear = false
    private var wasLandscape: Bool?

    init(makeCaptureView: @escaping (CGRect, UIEdgeInsets) -> RoundReplyCaptureView) {
        self.makeCaptureView = makeCaptureView
        self.audioStatus = Favalu(micLevel: self.micLevelValue.get(), duration: self.durationValue.get())

        super.init(navigationBarPresentationData: nil)

        self.statusBar.statusBarStyle = .Hide
        self.supportedOrientations = Falumekuz(regularSize: .all, compactSize: .all)
        self.lockOrientation = true
    }

    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    override public func loadDisplayNode() {
        self.displayNode = TKDisplayNode(viewBlock: {
            return InstantVideoControllerView()
        })
        self.displayNodeDidLoad()
        self.displayNode.view.disablesInteractiveTransitionGestureRecognizer = true
        self.displayNode.view.disablesInteractiveKeyboardGestureRecognizer = true
    }

    override public func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)

        if self.captureView == nil {
            let captureView = self.makeCaptureView(CGRect(origin: .zero, size: layout.size), layout.safeInsets)
            self.bindCaptureView(captureView)
            self.displayNode.view.addSubview(captureView)
            captureView.willAppear()
        }

        // willRotateToInterfaceOrientation: (TGVideoMessageCaptureController.m :662-669): on iPad a rotation dismisses
        // the recording as cancelled; on iPhone the story locks the orientation while recording.
        let isLandscape = layout.size.width > layout.size.height
        if let wasLandscape = self.wasLandscape, wasLandscape != isLandscape, UIDevice.current.userInterfaceIdiom == .pad {
            self.captureView?.dismissForRotation()
        }
        self.wasLandscape = isLandscape
    }

    override public func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

        if !self.didAppear {
            self.didAppear = true
            self.captureView?.didAppear()
        }
    }

    private func bindCaptureView(_ captureView: RoundReplyCaptureView) {
        self.captureView = captureView
        captureView.micLevel = { [weak self] level in
            self?.micLevelValue.set(Float(level))
        }
        captureView.onDuration = { [weak self] duration in
            self?.durationValue.set(duration)
        }
        captureView.onDismiss = { [weak self] _, isCancelled in
            guard let self else {
                return
            }
            if !self.dismissed {
                self.dismissed = true
                self.onDismiss?(isCancelled)
            }
        }
        captureView.didStop = { [weak self] in
            self?.didStop?()
        }
        captureView.onStop = { [weak self] in
            self?.onStop?()
        }
        captureView.didDismiss = { [weak self] in
            self?.dismiss()
        }
    }

    public func dismissVideo() {
        if let captureView = self.captureView, !self.dismissed {
            self.dismissed = true
            captureView.dismiss(cancelled: true)
        }
    }

    public func extractVideoSnapshot() -> UIView? {
        return self.captureView?.extractVideoContent()
    }

    public func hideVideoSnapshot() {
        self.captureView?.hideVideoContent()
    }

    public func completeVideo() {
        if let captureView = self.captureView, !self.completed {
            self.completed = true
            captureView.complete()
        }
    }

    public func dismissAnimated() {
        if let captureView = self.captureView, !self.dismissed {
            self.dismissed = true
            captureView.dismiss(cancelled: false)
        }
    }

    public func stopVideo() -> Bool {
        if let captureView = self.captureView {
            return captureView.stop()
        }
        return false
    }

    /// The stock forwarded these to TGVideoMessageControls, whose story path shows neither the cancel button nor
    /// slide-to-cancel; nothing to move.
    public func lockVideo() {
    }

    public func updateRecordButtonInteraction(_ value: CGFloat) {
    }

    public func send() {
        self.captureView?.send()
    }
}

/// The controller's root view: passes touches through where the capture view has nothing (the stock's overlay window
/// with TGPhotoEditorSparseView).
private final class InstantVideoControllerView: UIView {
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let result = super.hitTest(point, with: event)
        if result === self {
            return nil
        }
        return result
    }
}

/// Live upload during recording (the stock's LegacyLiveUploadInterface; the same flow as the chat's round video).
private final class RoundReplyLiveUpload: @unchecked Sendable {
    let id: Int64

    private let context: AccountContext
    private let state = Atomic<TlkLiveUploadState>(value: TlkLiveUploadState())
    private let data = Promise<Pibapit.Piserufud>()
    private let preUploadDisposable = Kuzapedu()
    private var filePath: String?
    private var watcher: TlkFileGrowthWatcher?

    init(context: AccountContext) {
        self.context = context
        self.id = Int64.random(in: Int64.min ... Int64.max)
    }

    deinit {
        self.watcher?.stop()
        self.preUploadDisposable.dispose()
    }

    func start(filePath: String) {
        guard self.filePath == nil else {
            return
        }
        self.filePath = filePath
        self.watcher = TlkFileGrowthWatcher(path: filePath, onGrowth: { [weak self] path, size in
            self?.grew(path: path, size: size)
        })
    }

    func finish() -> Int64? {
        if let filePath = self.filePath, let size = TlkFileGrowthWatcher.fileSize(path: filePath) {
            self.grew(path: filePath, size: size)
        }
        var snapshot: TlkLiveUploadSnapshot?
        let _ = self.state.modify { current in
            var updated = current
            snapshot = updated.complete()
            return updated
        }
        guard let snapshot else {
            return nil
        }
        self.data.set(.single(Pibapit.Piserufud(path: snapshot.path, availableSize: snapshot.availableSize, isComplete: snapshot.isComplete)))
        return self.id
    }

    private func grew(path: String, size: Int64) {
        var isFirst = false
        var snapshot: TlkLiveUploadSnapshot?
        let _ = self.state.modify { current in
            var updated = current
            isFirst = updated.isAwaitingFirstData
            snapshot = updated.grew(path: path, size: size)
            return updated
        }
        if isFirst {
            self.preUploadDisposable.set(self.context.engine.resources.preUpload(id: self.id, encrypt: false, tag: nil, source: self.data.get()))
        }
        if let snapshot {
            self.data.set(.single(Pibapit.Piserufud(path: snapshot.path, availableSize: snapshot.availableSize, isComplete: snapshot.isComplete)))
        }
    }
}

/// The stock's `legacyInputMicPalette(from:)` values the story path drew with: the camera switch icon's tint and the
/// trim scrubber (curtains and masks in the background colour, handles in the button and icon colours).
private func roundReplyPalette(theme: Totetudes) -> RoundReplyScrubberPalette {
    let inputPanelTheme = theme.chat.inputPanel
    return RoundReplyScrubberPalette(
        backgroundColor: theme.rootController.navigationBar.opaqueBackgroundColor,
        buttonColor: inputPanelTheme.actionControlFillColor,
        iconColor: inputPanelTheme.actionControlForegroundColor
    )
}

public func legacyInstantVideoController(theme: Totetudes, forStory: Bool, panelFrame: CGRect, context: AccountContext, peerId: Borusedu.Id, slowmodeState: Zetonuva?, hasSchedule: Bool, send: @escaping (Zafugav, Gazalip?) -> Void, displaySlowmodeTooltip: @escaping (UIView, CGRect) -> Void, presentSchedulePicker: @escaping (@escaping (Int32, Bool) -> Void) -> Void) -> Zafugav {
    let _ = forStory
    let _ = slowmodeState
    let _ = hasSchedule
    let _ = displaySlowmodeTooltip
    let _ = presentSchedulePicker

    let liveUpload: RoundReplyLiveUpload? = peerId.namespace != Namespaces.Peer.SecretChat ? RoundReplyLiveUpload(context: context) : nil
    var controllerRef: (() -> Zafugav?)?

    let controller = Zafugav(makeCaptureView: { frame, safeInsets in
        let captureView = RoundReplyCaptureView(frame: frame, controlsFrame: panelFrame, safeInsets: safeInsets, palette: roundReplyPalette(theme: theme))
        captureView.pushIdleTimerExtension = {
            return context.sharedContext.applicationBindings.pushIdleTimerExtension()
        }
        captureView.requestAudioSession = { activated, interrupted in
            let audioSessionType: Lepope
            if context.sharedContext.currentMediaInputSettings.with({ $0 }).pauseMusicOnRecording {
                audioSessionType = .record(speaker: false, video: true, withOthers: false)
            } else {
                audioSessionType = .record(speaker: false, video: true, withOthers: true)
            }
            return context.sharedContext.mediaManager.audioSession.push(audioSessionType: audioSessionType, once: true, activate: { _ in
                activated()
            }, deactivate: { _ in
                interrupted()
                return .complete()
            })
        }
        captureView.recordingStarted = { filePath in
            if let liveUpload {
                Tafomefe.mainQueue().after(1.5, {
                    liveUpload.start(filePath: filePath)
                })
            }
        }
        captureView.finishedWithVideo = { result, isSilent, scheduleTimestamp in
            guard let controller = controllerRef?() else {
                return
            }
            guard let result else {
                send(controller, nil)
                return
            }
            let message = roundReplyMessage(context: context, result: result, liveUploadId: result.trimRange == nil ? liveUpload?.finish() : nil, isSilent: isSilent, scheduleTimestamp: scheduleTimestamp)
            if let message {
                send(controller, message)
            }
        }
        return captureView
    })
    controllerRef = { [weak controller] in
        return controller
    }
    return controller
}

/// The stock's `finishedWithVideo` body (LegacyInstantVideoController.swift:174-262@4586e98de3): thumbnail at 320 /
/// 0.4, the first-frame cache at 0.7, the live-uploaded file as is or the trimmed one through the editor's
/// adjustments, `instantRoundVideo`, silent and scheduled attributes.
private func roundReplyMessage(context: AccountContext, result: RoundReplyCaptureResult, liveUploadId: Int64?, isSilent: Bool, scheduleTimestamp: Int32) -> Gazalip? {
    let finalDuration = result.duration
    if finalDuration.isZero || finalDuration.isNaN {
        return nil
    }
    var finalDimensions = result.dimensions

    var previewRepresentations: [Vorolasak] = []
    if let previewImage = result.thumbnail {
        let resource = Noduvudu(fileId: Int64.random(in: Int64.min ... Int64.max))
        let thumbnailSize = finalDimensions.aspectFitted(CGSize(width: 320.0, height: 320.0))
        if let thumbnailImage = scaleImageToPixelSize(image: previewImage, size: thumbnailSize), let thumbnailData = thumbnailImage.jpegData(compressionQuality: 0.4) {
            context.engine.resources.storeResourceData(id: Pibapit.Id(resource.id), data: thumbnailData)
            previewRepresentations.append(Vorolasak(dimensions: Vomigeto(thumbnailSize), resource: resource, progressiveSizes: [], immediateThumbnailData: nil, hasVideo: false, isPersonal: false))
        }
    }

    let resource: Zobanuvel
    if let trimRange = result.trimRange {
        let values = Kekuve(
            peerId: context.account.peerId,
            originalDimensions: Vomigeto(result.dimensions),
            cropOffset: .zero,
            cropRect: CGRect(origin: .zero, size: result.dimensions),
            cropScale: 1.0,
            cropRotation: 0.0,
            cropMirroring: false,
            cropOrientation: nil,
            cropPerspective: .zero,
            gradientColors: nil,
            videoTrimRange: trimRange,
            videoBounce: false,
            videoIsMuted: false,
            videoIsFullHd: false,
            videoIsMirrored: false,
            videoVolume: nil,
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
            toolValues: [:],
            audioTrack: nil,
            audioTrackTrimRange: nil,
            audioTrackOffset: nil,
            audioTrackVolume: nil,
            audioTrackSamples: nil,
            collageTrackSamples: nil,
            coverImageTimestamp: nil,
            coverDimensions: nil,
            qualityPreset: .videoMessage
        )
        var resourceAdjustments: Nunefe?
        if let valuesData = try? JSONEncoder().encode(values) {
            let data = EngineMemoryBuffer(data: valuesData)
            let digest = EngineMemoryBuffer(data: data.md5Digest())
            resourceAdjustments = Nunefe(data: data, digest: digest, isStory: false)
        }
        resource = Lebunu(randomId: Int64.random(in: Int64.min ... Int64.max), paths: [result.path], adjustments: resourceAdjustments)
        let exportConfiguration = recommendedVideoExportConfiguration(values: values, duration: finalDuration, frameRate: 30.0)
        if let width = exportConfiguration.videoSettings[AVVideoWidthKey] as? Int, let height = exportConfiguration.videoSettings[AVVideoHeightKey] as? Int {
            finalDimensions = CGSize(width: CGFloat(width), height: CGFloat(height))
        }
    } else if let liveUploadId, let data = try? Data(contentsOf: URL(fileURLWithPath: result.path)) {
        resource = Noduvudu(fileId: liveUploadId)
        context.engine.resources.storeResourceData(id: Pibapit.Id(resource.id), data: data, synchronous: true)
    } else {
        resource = Lebunu(randomId: Int64.random(in: Int64.min ... Int64.max), paths: [result.path], adjustments: nil)
    }

    if let previewImage = result.thumbnail {
        let tempFile = EngineTempBox.shared.tempFile(fileName: "file")
        defer {
            EngineTempBox.shared.dispose(tempFile)
        }
        if let data = compressImageToJPEG(previewImage, quality: 0.7, tempFilePath: tempFile.path) {
            context.engine.resources.storeCachedRepresentation(resource: Pibapit(resource), representation: Dapoda(), data: data)
        }
    }

    let media = Zozomeki(fileId: Tufesofu.Id(namespace: Namespaces.Media.LocalFile, id: Int64.random(in: Int64.min ... Int64.max)), partialReference: nil, resource: resource, previewRepresentations: previewRepresentations, videoThumbnails: [], immediateThumbnailData: nil, mimeType: "video/mp4", size: nil, attributes: [.FileName(fileName: "video.mp4"), .Video(duration: finalDuration, size: Vomigeto(finalDimensions), flags: [.instantRoundVideo], preloadSize: nil, coverTime: nil, videoCodec: nil)], alternativeRepresentations: [])
    var message: Gazalip = .message(text: "", attributes: [], inlineStickers: [:], mediaReference: .standalone(media: media), threadId: nil, replyToMessageId: nil, replyToStoryId: nil, localGroupingKey: nil, correlationId: nil, bubbleUpEmojiOrStickersets: [])

    let scheduleTime: Int32? = scheduleTimestamp > 0 ? scheduleTimestamp : nil

    message = message.withUpdatedAttributes { attributes in
        var attributes = attributes
        for i in (0 ..< attributes.count).reversed() {
            if attributes[i] is Botame {
                attributes.remove(at: i)
            } else if let _ = scheduleTime, attributes[i] is Zivoled {
                attributes.remove(at: i)
            }
        }
        if isSilent {
            attributes.append(Botame(flags: .muted))
        }
        if let scheduleTime = scheduleTime {
            attributes.append(Zivoled(scheduleTime: scheduleTime, repeatPeriod: nil))
        }
        return attributes
    }
    return message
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
