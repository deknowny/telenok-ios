import Foundation

// The call camera of Telenok's own engine (docs/calls-rust.md, step 3b): the pure rules of
// TelenokCallCamera (TelenokRustCalls), ported constant for constant from tgcalls' camera capturer
// (submodules/TgVoipWebrtc/tgcalls @ e1f104a4e279514adf49cfe2f301c539d1757210,
// tgcalls/platform/darwin/VideoCapturerInterfaceImpl.mm and VideoCameraCapturer.mm), so the
// camera behaves as before: the same format, frame rate, rotation, mirroring and warm-up.

public enum TelenokCallCameraRules {
    /// `startCaptureWithDevice:format:fps:30` (VideoCapturerInterfaceImpl.mm).
    public static let framesPerSecond: Int32 = 30
    /// The preferred format: 1280×720 with a field of view above 60° whose last frame-rate range
    /// tops at 30 fps (`selectCaptureDeviceFormatForDevice:`, iOS only).
    public static let preferredWidth: Int32 = 1280
    public static let preferredHeight: Int32 = 720
    public static let preferredMinimumFieldOfView: Float = 60.0
    public static let preferredMaxFrameRate: Double = 30.0
    /// Then the first format with both sides at least 720, then at least 640.
    public static let fallbackMinimumSides: [Int32] = [720, 640]
    /// The pixel format AVCaptureDeviceFormat's description shows as «x420» (10-bit 4:2:0, video
    /// range) is never chosen.
    public static let excludedSubtype: UInt32 = 0x7834_3230 // 'x420'
    /// The rotation every camera frame has relative to the device (`deviceRelativeVideoRotation`,
    /// the same for both cameras).
    public static let deviceRelativeRotation: Int = 90
    /// The rotation before the first orientation is known (`_rotation = RTCVideoRotation_90`).
    public static let initialRotation: Int = 90

    /// What the chooser needs from an AVCaptureDeviceFormat.
    public struct Format: Equatable {
        public let width: Int32
        public let height: Int32
        public let fieldOfView: Float
        /// `videoSupportedFrameRateRanges.lastObject.maxFrameRate` (0 when there is none).
        public let lastRangeMaxFrameRate: Double
        public let mediaSubtype: UInt32

        public init(width: Int32, height: Int32, fieldOfView: Float, lastRangeMaxFrameRate: Double, mediaSubtype: UInt32) {
            self.width = width
            self.height = height
            self.fieldOfView = fieldOfView
            self.lastRangeMaxFrameRate = lastRangeMaxFrameRate
            self.mediaSubtype = mediaSubtype
        }
    }

    /// The index of the format to capture in, as tgcalls chooses: formats sorted by width
    /// (ascending, stable), «x420» ones dropped; the preferred 720p one; else the first with both
    /// sides ≥ 720, else ≥ 640; else the narrowest. nil only when nothing is left.
    public static func chooseFormat(_ formats: [Format]) -> Int? {
        let sorted = formats.enumerated()
            .filter { $0.element.mediaSubtype != excludedSubtype }
            .sorted { lhs, rhs in
                if lhs.element.width != rhs.element.width {
                    return lhs.element.width < rhs.element.width
                }
                return lhs.offset < rhs.offset
            }
        guard let first = sorted.first else {
            return nil
        }
        if let preferred = sorted.first(where: { item in
            let format = item.element
            return format.width == preferredWidth && format.height == preferredHeight && format.fieldOfView > preferredMinimumFieldOfView && format.lastRangeMaxFrameRate == preferredMaxFrameRate
        }) {
            return preferred.offset
        }
        for side in fallbackMinimumSides {
            if let item = sorted.first(where: { $0.element.width >= side && $0.element.height >= side }) {
                return item.offset
            }
        }
        return first.offset
    }

    /// UIDeviceOrientation without UIKit (the host tests run on macOS).
    public enum DeviceOrientation: Equatable {
        case portrait
        case portraitUpsideDown
        case landscapeLeft
        case landscapeRight
        case faceUp
        case faceDown
        case unknown
    }

    /// UIInterfaceOrientation without UIKit.
    public enum InterfaceOrientation: Equatable {
        case portrait
        case portraitUpsideDown
        case landscapeLeft
        case landscapeRight
        case unknown
    }

    /// The device orientation the capturer starts from, from the status bar's (`deviceOrientation()`
    /// in VideoCameraCapturer.mm: the landscape sides swap, anything else is portrait).
    public static func deviceOrientation(interface: InterfaceOrientation) -> DeviceOrientation {
        switch interface {
        case .portrait:
            return .portrait
        case .portraitUpsideDown:
            return .portraitUpsideDown
        case .landscapeLeft:
            return .landscapeRight
        case .landscapeRight:
            return .landscapeLeft
        case .unknown:
            return .portrait
        }
    }

    /// A frame's clockwise rotation (degrees) for the device's orientation: portrait 90, upside down
    /// 270, landscape left 180 on the front camera and 0 on the back, landscape right the other way
    /// round; face up/down and unknown keep `current`.
    public static func rotation(orientation: DeviceOrientation, isFront: Bool, current: Int) -> Int {
        switch orientation {
        case .portrait:
            return 90
        case .portraitUpsideDown:
            return 270
        case .landscapeLeft:
            return isFront ? 180 : 0
        case .landscapeRight:
            return isFront ? 0 : 180
        case .faceUp, .faceDown, .unknown:
            return current
        }
    }

    /// How the local preview of a frame is mirrored (GroupCallVideoSink in
    /// OngoingCallThreadLocalContext.mm for `shouldBeMirrored` frames): the front camera's picture
    /// flips horizontally at 0°/180° and vertically at 90°/270° (the flip is applied before the
    /// rotation); the back camera's never.
    public static func previewMirroring(isFront: Bool, rotation: Int) -> (horizontally: Bool, vertically: Bool) {
        guard isFront else {
            return (false, false)
        }
        switch ((rotation % 360) + 360) % 360 {
        case 90, 270:
            return (false, true)
        default:
            return (true, false)
        }
    }

    /// The preview's aspect (width / height) once the frame is turned upright: the sides swap at
    /// 90°/270° (`previewSize` in VideoCameraCapturer.mm; VideoMetalView's aspect).
    public static func previewAspect(width: Int, height: Int, rotation: Int) -> Double {
        guard width > 1, height > 1 else {
            return 1.0
        }
        let turned = ((rotation % 360) + 360) % 360
        if turned == 90 || turned == 270 {
            return Double(height) / Double(width)
        }
        return Double(width) / Double(height)
    }
}

/// The frames the camera drops after it (re)starts (VideoCameraCapturer.mm `_warmupFrameCount`):
/// the counter starts at 100 (nothing dropped on the first start), returns to 0 when the app comes
/// back to the foreground or the session restarts on becoming active, and a frame passes once the
/// count, incremented per frame, reaches 12 — the first 11 frames after a reset are dropped.
public struct TelenokCallCameraWarmup {
    public static let initialCount = 100
    public static let minimumCount = 12

    private var count: Int = TelenokCallCameraWarmup.initialCount

    public init() {
    }

    /// One captured frame: whether it goes on.
    public mutating func admit() -> Bool {
        if self.count < Int.max {
            self.count += 1
        }
        return self.count >= TelenokCallCameraWarmup.minimumCount
    }

    public mutating func reset() {
        self.count = 0
    }
}

/// The capturer's «is active» (VideoCameraCapturer.mm `updateIsActiveValue`): the session runs
/// and the video is not paused; starts active, reports only changes.
public struct TelenokCallCameraActivity {
    public private(set) var isActive = true
    private var isRunning = true
    private var isPaused = false

    public init() {
    }

    /// The session started (true) or stopped (false); the new value when it changed.
    public mutating func setRunning(_ value: Bool) -> Bool? {
        self.isRunning = value
        return self.update()
    }

    /// `setIsEnabled:` — video paused when false; the new value when it changed.
    public mutating func setEnabled(_ value: Bool) -> Bool? {
        self.isPaused = !value
        return self.update()
    }

    private mutating func update() -> Bool? {
        let value = self.isRunning && !self.isPaused
        if value != self.isActive {
            self.isActive = value
            return value
        }
        return nil
    }
}
