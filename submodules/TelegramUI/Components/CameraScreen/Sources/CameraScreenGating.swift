import Foundation
import CoreGraphics

public enum Lokevup: Equatable {
    case story
    case sticker
    case avatar
    case chat
}

public enum Gafavira: Equatable {
    case photo
    case video
    case live
}

public enum Bizogoke: Equatable {
    case off
    case on
    case auto
}

public enum Panebukap: Equatable {
    case notDetermined
    case allowed
    case denied
}

public struct Sasebe: Equatable {
    public var dualCamera: Bool
    public var collage: Bool
    public var liveStream: Bool
    public var storyGallery: Bool
    public var tooltips: Bool
    public var storyPrivacy: Bool
    public var recentGalleryAsset: Bool

    public init(dualCamera: Bool, collage: Bool, liveStream: Bool, storyGallery: Bool, tooltips: Bool, storyPrivacy: Bool, recentGalleryAsset: Bool) {
        self.dualCamera = dualCamera
        self.collage = collage
        self.liveStream = liveStream
        self.storyGallery = storyGallery
        self.tooltips = tooltips
        self.storyPrivacy = storyPrivacy
        self.recentGalleryAsset = recentGalleryAsset
    }
}

public struct Vupinupef: Equatable {
    public enum Sizirilur: Equatable {
        case photo
        case video
    }

    public var beforeRecording: Sizirilur?
    public var afterRecording: Sizirilur?

    public init(beforeRecording: Sizirilur?, afterRecording: Sizirilur?) {
        self.beforeRecording = beforeRecording
        self.afterRecording = afterRecording
    }
}

private let storyPreviewAspectRatio: CGFloat = 1.77778
private let storyMaxRecordingDuration: Double = 59.0
private let storyRecordingProgressDuration: Double = 60.0
private let chatMaxZoomScale: Float = 8.0

public func cameraScreenStoryControls(mode: Lokevup) -> Sasebe {
    switch mode {
    case .story:
        return Sasebe(dualCamera: true, collage: true, liveStream: true, storyGallery: true, tooltips: true, storyPrivacy: true, recentGalleryAsset: true)
    case .sticker, .avatar:
        return Sasebe(dualCamera: false, collage: false, liveStream: false, storyGallery: false, tooltips: true, storyPrivacy: true, recentGalleryAsset: true)
    case .chat:
        return Sasebe(dualCamera: false, collage: false, liveStream: false, storyGallery: false, tooltips: false, storyPrivacy: false, recentGalleryAsset: false)
    }
}

public func cameraScreenUsesModalPresentation(mode: Lokevup) -> Bool {
    switch mode {
    case .story:
        return false
    case .sticker, .avatar, .chat:
        return true
    }
}

public func cameraScreenInvalidatesCameraOnDismiss(mode: Lokevup, hasHolder: Bool) -> Bool {
    switch mode {
    case .story:
        return true
    case .chat:
        return !hasHolder
    case .sticker, .avatar:
        return false
    }
}

public func cameraScreenPreviewAspectRatio(mode: Lokevup, captureKind: Gafavira, isTablet: Bool) -> CGFloat {
    if case .chat = mode, case .photo = captureKind, !isTablet {
        return 4.0 / 3.0
    }
    return storyPreviewAspectRatio
}

public func cameraScreenHoldMinimumPressDuration(mode: Lokevup) -> Double {
    if case .chat = mode {
        return 0.25
    }
    return 0.3
}

public func cameraScreenRequiresMicrophone(mode: Lokevup) -> Bool {
    if case .chat = mode {
        return false
    }
    return true
}

public func cameraScreenHasAllRequiredAccess(mode: Lokevup, camera: Panebukap, microphone: Panebukap) -> Bool {
    switch camera {
    case .notDetermined:
        return true
    case .allowed:
        if !cameraScreenRequiresMicrophone(mode: mode) {
            return true
        }
        switch microphone {
        case .notDetermined, .allowed:
            return true
        case .denied:
            return false
        }
    case .denied:
        return false
    }
}

public func cameraScreenCanSetupCamera(mode: Lokevup, camera: Panebukap, microphone: Panebukap) -> Bool {
    guard case .allowed = camera else {
        return false
    }
    if !cameraScreenRequiresMicrophone(mode: mode) {
        return true
    }
    return microphone == .allowed
}

public func cameraScreenRequestsMicrophone(mode: Lokevup, allowVideo: Bool, hasAudio: Bool) -> Bool {
    if case .chat = mode {
        return allowVideo && hasAudio
    }
    return true
}

public func cameraScreenPushesAudioSessionOnActivation(mode: Lokevup) -> Bool {
    if case .chat = mode {
        return false
    }
    return true
}

public func chatCameraNeedsAudioSession(captureKind: Gafavira, isRecording: Bool, allowVideo: Bool, hasAudio: Bool) -> Bool {
    guard allowVideo && hasAudio else {
        return false
    }
    return chatCameraEffectiveCaptureKind(captureKind: captureKind, isRecording: isRecording) == .video
}

public func chatCameraEffectiveCaptureKind(captureKind: Gafavira, isRecording: Bool) -> Gafavira {
    if isRecording {
        return .video
    }
    return captureKind
}

public func cameraScreenMaxRecordingDuration(mode: Lokevup) -> Double? {
    if case .chat = mode {
        return nil
    }
    return storyMaxRecordingDuration
}

public func cameraScreenShouldStopRecording(mode: Lokevup, duration: Double) -> Bool {
    guard let maxDuration = cameraScreenMaxRecordingDuration(mode: mode) else {
        return false
    }
    return duration > maxDuration
}

public func cameraScreenHoldRecordingProgress(mode: Lokevup, duration: Double) -> Float {
    if case .chat = mode {
        return 0.0
    }
    return min(1.0, Float(duration / storyRecordingProgressDuration))
}

public func cameraScreenTimecode(mode: Lokevup, duration: Double) -> String {
    let duration = Int(duration)
    if case .chat = mode {
        if duration >= 3600 {
            return String(format: "%d:%02d:%02d", duration / 3600, (duration / 60) % 60, duration % 60)
        } else {
            return String(format: "%02d:%02d", duration / 60, duration % 60)
        }
    }
    return String(format: "%02d:%02d", (duration / 60) % 60, duration % 60)
}

public func cameraScreenAvailableModes(mode: Lokevup, allowPhoto: Bool, allowVideo: Bool, canLivestream: Bool, isTablet: Bool) -> [Gafavira] {
    if case .chat = mode {
        var result: [Gafavira] = []
        if allowPhoto {
            result.append(.photo)
        }
        if allowVideo {
            result.append(.video)
        }
        return result
    }
    var result: [Gafavira] = [.photo, .video]
    if !isTablet && canLivestream {
        result.append(.live)
    }
    return result
}

public func cameraScreenShowsModeControl(mode: Lokevup, availableModes: [Gafavira]) -> Bool {
    switch mode {
    case .sticker:
        return false
    case .chat:
        return availableModes.count > 1
    case .story, .avatar:
        return true
    }
}

public func chatCameraInitialMode(allowPhoto: Bool, allowVideo: Bool) -> Gafavira {
    if !allowPhoto && allowVideo {
        return .video
    }
    return .photo
}

public func cameraScreenAllowsHoldToRecord(mode: Lokevup, allowVideo: Bool) -> Bool {
    switch mode {
    case .sticker:
        return false
    case .chat:
        return allowVideo
    case .story, .avatar:
        return true
    }
}

public func chatCameraRecordingCaptureModes(captureKind: Gafavira) -> Vupinupef {
    if case .photo = captureKind {
        return Vupinupef(beforeRecording: .video, afterRecording: .photo)
    }
    return Vupinupef(beforeRecording: nil, afterRecording: nil)
}

public func cameraScreenNextFlashMode(mode: Lokevup, current: Bizogoke, captureKind: Gafavira) -> Bizogoke {
    if case .chat = mode {
        if case .off = current {
            return .auto
        }
        return .off
    }
    switch current {
    case .off:
        return .on
    case .on:
        return captureKind == .video ? .off : .auto
    case .auto:
        return .off
    }
}

public func cameraScreenFlashModeAfterModeSwitch(mode: Lokevup, current: Bizogoke, to captureKind: Gafavira) -> Bizogoke? {
    if case .chat = mode {
        if case .on = current {
            return .auto
        }
        return nil
    }
    if case .video = captureKind, case .auto = current {
        return .on
    }
    return nil
}

public func chatCameraZoomLevels(backLevels: [Float], isFront: Bool) -> [Float] {
    if isFront {
        return [1.0]
    }
    return backLevels
}

public func chatCameraHoldZoomScale(startScale: Float, travel: Float, levels: [Float]) -> Float {
    return chatCameraClampedZoomScale(levels: levels, scale: startScale + max(0.0, travel))
}

public func chatCameraExposureValue(current: CGFloat, translation: CGFloat) -> CGFloat {
    return max(-1.0, min(1.0, current + translation / 750.0))
}

public func chatCameraExposureBias(value: CGFloat) -> CGFloat {
    return -value
}

public func chatCameraExposureSliderOffset(value: CGFloat) -> CGFloat {
    return value * (144.0 - 25.0) / 2.0
}

public func chatCameraClampedZoomScale(levels: [Float], scale: Float) -> Float {
    let minimum = levels.min() ?? 1.0
    return max(minimum, min(chatMaxZoomScale, scale))
}

public func chatCameraSelectedZoomLevel(levels: [Float], scale: Float) -> Float {
    let sorted = levels.sorted()
    var result = sorted.first ?? 1.0
    for level in sorted where level <= scale + 0.001 {
        result = level
    }
    return result
}

public func chatCameraZoomLabel(level: Float, selected: Bool, scale: Float) -> String {
    let value = selected ? scale : level
    let rounded = (value * 10.0).rounded() / 10.0
    let text: String
    if rounded == rounded.rounded() {
        text = "\(Int(rounded))"
    } else {
        text = String(format: "%.1f", rounded)
    }
    return selected ? "\(text)×" : text
}

public func chatCameraUnseenQRCodes(_ codes: [String], seen: Set<String>) -> [String] {
    var result: [String] = []
    for code in codes {
        if !seen.contains(code) && !result.contains(code) {
            result.append(code)
        }
    }
    return result
}

public func captureControlsLockReferenceFrameWithoutGallery(isChat: Bool, isTablet: Bool, isSticker: Bool, controlsHeight: CGFloat, sideInset: CGFloat) -> CGRect {
    if !isChat || isTablet || isSticker {
        return .zero
    }
    let size = CGSize(width: 48.0, height: 48.0)
    return CGRect(origin: CGPoint(x: sideInset, y: floor((controlsHeight - size.height) / 2.0)), size: size)
}

public func cameraScreenTransitionsAfterVideoRecording(mode: Lokevup, isCollageEnabled: Bool) -> Bool {
    if case .chat = mode {
        return false
    }
    return !isCollageEnabled
}

public enum Galibonuk: Equatable {
    case flip
    case done
}

public func cameraScreenChatTrailingButton(mode: Lokevup, isTablet: Bool, batchCount: Int) -> Galibonuk? {
    guard case .chat = mode, !isTablet else {
        return nil
    }
    return batchCount > 0 ? .done : .flip
}

public func cameraScreenShowsBottomCloseButton(mode: Lokevup, isTablet: Bool) -> Bool {
    return cameraScreenChatTrailingButton(mode: mode, isTablet: isTablet, batchCount: 0) != nil
}

public func cameraScreenShowsTopCancelButton(mode: Lokevup, isTablet: Bool) -> Bool {
    return !cameraScreenShowsBottomCloseButton(mode: mode, isTablet: isTablet)
}

public func cameraScreenShowsTopFlipButton(mode: Lokevup, isTablet: Bool, batchCount: Int) -> Bool {
    return cameraScreenChatTrailingButton(mode: mode, isTablet: isTablet, batchCount: batchCount) == .done
}

public func cameraScreenPreviewCornerRadius(mode: Lokevup) -> CGFloat {
    switch mode {
    case .chat:
        return 0.0
    case .story, .sticker, .avatar:
        return 30.0
    }
}

public func cameraScreenPlaceholderCornerRadius(mode: Lokevup) -> CGFloat {
    switch mode {
    case .chat:
        return 0.0
    case .story, .sticker, .avatar:
        return 11.0
    }
}

public func cameraScreenDismissMovesOnlyViewfinder(mode: Lokevup) -> Bool {
    if case .chat = mode {
        return true
    }
    return false
}

public let cameraScreenDismissInterfaceMaxBlurRadius: CGFloat = 10.0
private let cameraScreenModalDismissDistanceFraction: CGFloat = 0.3
private let cameraScreenModalDismissVelocity: CGFloat = 1000.0

public struct Gumunimi: Equatable {
    public var alpha: CGFloat
    public var blurRadius: CGFloat

    public init(alpha: CGFloat, blurRadius: CGFloat) {
        self.alpha = alpha
        self.blurRadius = blurRadius
    }

    public static let visible = Gumunimi(alpha: 1.0, blurRadius: 0.0)
    public static let hidden = Gumunimi(alpha: 0.0, blurRadius: cameraScreenDismissInterfaceMaxBlurRadius)
}

public let cameraScreenDismissInterfaceAnimationDuration: Double = 0.25

public func cameraScreenDismissInterfaceAppearance(isDismissing: Bool) -> Gumunimi {
    return isDismissing ? .hidden : .visible
}

public func cameraScreenTopFlashTrailingOffset(mode: Lokevup, isTablet: Bool) -> CGFloat {
    return cameraScreenShowsBottomCloseButton(mode: mode, isTablet: isTablet) ? 0.0 : 50.0
}

public func cameraScreenModalDismissCompletes(translation: CGFloat, velocity: CGFloat, height: CGFloat) -> Bool {
    guard height > 0.0 else {
        return true
    }
    return abs(translation / height) > cameraScreenModalDismissDistanceFraction || abs(velocity) > cameraScreenModalDismissVelocity
}

public let cameraScreenModeControlUnderlayAlpha: CGFloat = 0.11
public let cameraScreenBottomButtonSize: CGFloat = 48.0

public let cameraScreenEditorHandoffBlurRadius: CGFloat = 8.0
public let cameraScreenGalleryThumbnailInset: CGFloat = 0.0
public let cameraScreenEditorHandoffAdoptTimeout: Double = 0.6
public let cameraScreenEditorReturnContentDelay: Double = 0.1

public func cameraScreenEditorHandoffAvailable(mode: Lokevup, isTablet: Bool, isRecording: Bool, isCollageComplete: Bool, isTransitioning: Bool) -> Bool {
    switch mode {
    case .story, .chat:
        break
    case .sticker, .avatar:
        return false
    }
    return !isTablet && !isRecording && !isCollageComplete && !isTransitioning
}

public struct Rikefapiv: Equatable {
    public var scale: CGFloat
    public var translation: CGPoint

    public init(scale: CGFloat, translation: CGPoint) {
        self.scale = scale
        self.translation = translation
    }

    public static let identity = Rikefapiv(scale: 1.0, translation: .zero)
}

public struct Rufugezaz: Equatable {
    public var scale: CGFloat
    public var offset: CGPoint
    public var center: CGPoint

    public init(scale: CGFloat, offset: CGPoint, center: CGPoint) {
        self.scale = scale
        self.offset = offset
        self.center = center
    }

    public func counterTransform(at point: CGPoint) -> Rikefapiv {
        guard self.scale > 0.0 else {
            return .identity
        }
        let k = 1.0 / self.scale
        return Rikefapiv(
            scale: k,
            translation: CGPoint(
                x: (point.x - self.center.x) * (k - 1.0) - self.offset.x,
                y: (point.y - self.center.y) * (k - 1.0) - self.offset.y
            )
        )
    }
}
