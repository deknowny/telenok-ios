import Foundation
import CoreGraphics

/// Telenok's own camera (group 15, OD-349): the decisions of the capture code, free of AVFoundation so they run in the
/// host tests. The AVFoundation side (`TlkLensCapture`) asks these and only applies the answers.

/// Which side of the body a camera looks from.
public enum TlkLensSide: Sendable, Equatable {
    case back
    case front
}

/// The kinds of capture devices the camera picks from, named after what they are rather than after the system's
/// constants (the capture side maps them to `AVCaptureDevice.DeviceType`).
public enum TlkLensKind: Sendable, Hashable {
    case triple
    case dualWide
    case dual
    case wide
    case telephoto
    case ultraWide
    case trueDepth
}

/// One supported frame-rate range of a capture format.
public struct TlkLensRateRange: Sendable, Equatable {
    public var lower: Double
    public var upper: Double

    public init(lower: Double, upper: Double) {
        self.lower = lower
        self.upper = upper
    }

    var isFixed: Bool {
        return self.lower == self.upper
    }
}

/// How one camera of a session is used: alone, as the main one of two, or as the second (picture-in-picture) one.
public enum TlkLensRole: Sendable, Equatable {
    case solo
    case dualMain
    case dualSecond

    public var sharesSession: Bool {
        return self != .solo
    }
}

public enum TlkLensRules {
    // MARK: - Devices

    /// The devices to try for `side`, best first. A camera alone at the back takes the virtual multi-lens device, which
    /// switches lenses with the zoom itself; a camera that shares a multi-camera session takes a single lens, the only
    /// kind such a session can run two of.
    public static func devicePreference(side: TlkLensSide, role: TlkLensRole) -> [TlkLensKind] {
        if side == .back && role == .solo {
            return [.triple, .dual, .dualWide, .wide, .telephoto]
        }
        return [.wide, .telephoto]
    }

    // MARK: - Capture size and rate

    /// The largest video frame the camera asks of a device's formats when no capture mode chooses the format.
    public static func videoFrameLimit(role: TlkLensRole, preferWide: Bool) -> (width: Int32, height: Int32) {
        if role == .dualSecond || preferWide {
            return (1920, 1440)
        }
        return (1920, 1080)
    }

    /// Stories and the editor's camera record at 30 frames per second on every model.
    public static let frameRate: Double = 30.0

    /// The rate a device actually runs at when asked for `target`: the first range that varies decides (the target if
    /// it is inside, else the target clamped into it); with fixed ranges only, the fixed rate nearest the target.
    public static func achievableFrameRate(target: Double, ranges: [TlkLensRateRange]) -> Double? {
        var fixed: [Double] = []
        for range in ranges {
            if range.isFixed {
                fixed.append(range.upper)
                continue
            }
            return min(range.upper, max(range.lower, target))
        }
        var best: Double?
        for rate in fixed {
            if let current = best, abs(current - target) <= abs(rate - target) {
                continue
            }
            best = rate
        }
        return best
    }

    // MARK: - Zoom

    /// A zoom factor inside what the device allows, never below 1.
    public static func clampZoom(_ value: CGFloat, lowest: CGFloat, highest: CGFloat) -> CGFloat {
        let floor = max(1.0, lowest)
        let ceiling = max(floor, highest)
        return min(ceiling, max(floor, value))
    }

    /// The zoom factor at which a virtual device shows its wide lens, "1×" in the interface: the switch-over factor
    /// before the wide constituent, or 1 when the wide lens is the first one (or the device is a single lens).
    public static func neutralZoom(constituents: [TlkLensKind], switchOverFactors: [CGFloat]) -> CGFloat {
        guard let wideIndex = constituents.firstIndex(of: .wide), wideIndex > 0, wideIndex - 1 < switchOverFactors.count else {
            return 1.0
        }
        return switchOverFactors[wideIndex - 1]
    }

    /// The factor a zoom level from the interface means: the level is counted from the neutral ("1×") factor.
    public static func zoomForLevel(_ level: CGFloat, neutral: CGFloat) -> CGFloat {
        return neutral + level
    }

    /// The factor a pinch's scale means: the scale is counted against the neutral factor.
    public static func zoomForScale(_ scale: CGFloat, neutral: CGFloat) -> CGFloat {
        return neutral * scale
    }

    // MARK: - Exposure

    /// The device bias for the interface's exposure slider (-1…1): a share of the device's own range on that side,
    /// kept 15% short of its end, where pictures blow out.
    public static func exposureBias(slider: Float, lowestBias: Float, highestBias: Float) -> Float {
        let end = slider >= 0.0 ? highestBias : lowestBias
        return abs(slider) * end * 0.85
    }

    // MARK: - Flash

    /// The front camera never fires the flash: the screen is its light.
    public static func usesFlash(side: TlkLensSide) -> Bool {
        return side == .back
    }

    // MARK: - Recording

    /// The shortest clip the camera writes, in seconds: a stop before it is moved to it.
    public static let shortestClip: Double = 1.5

    /// When a recording that began at `start` (host seconds) ends if stopped at `requested`.
    public static func clipEnd(requested: Double, start: Double?) -> Double {
        guard let start else {
            return requested
        }
        return max(requested, start + self.shortestClip)
    }

    /// The writer starts once it has every track it waits for: video always, audio when the clip has sound.
    public static func writerCanStart(hasVideoTrack: Bool, hasAudioTrack: Bool, expectsAudio: Bool) -> Bool {
        return hasVideoTrack && (hasAudioTrack || !expectsAudio)
    }

    /// A recording is complete once every track has seen a sample past the clip's end.
    public static func clipIsComplete(videoDone: Bool, audioDone: Bool, expectsAudio: Bool) -> Bool {
        return videoDone && (audioDone || !expectsAudio)
    }

    /// Audio is written only up to the last written video frame, so the clip never ends in sound over a frozen
    /// picture; the rest waits for the next frame. Splits `ends` (each audio sample's end time) into the indices that
    /// can be written now and those that wait, both in order.
    public static func audioReadyToWrite(ends: [Double], lastVideoTime: Double) -> (ready: [Int], waiting: [Int]) {
        var ready: [Int] = []
        var waiting: [Int] = []
        for (index, end) in ends.enumerated() {
            if end <= lastVideoTime {
                ready.append(index)
            } else {
                waiting.append(index)
            }
        }
        return (ready, waiting)
    }

    /// The rotation (radians) the written video track carries so it plays upright, for the orientation it was shot in
    /// (the sensor delivers landscape-right frames).
    public static func trackRotation(for orientation: TlkLensOrientation) -> Double {
        switch orientation {
        case .portrait:
            return Double.pi / 2.0
        case .landscapeLeft:
            return Double.pi
        case .landscapeRight:
            return 0.0
        case .portraitUpsideDown:
            return -Double.pi / 2.0
        }
    }

    // MARK: - Placeholders

    /// The placeholder's fade once the first frames arrive: `UIView.animate(withDuration: 0.3, delay: delay)` with the
    /// default options (the stock's CameraPreviewView.removePlaceholder, submodules/Camera/CameraLegacy/Sources/
    /// CameraPreviewView.swift:135@42591cffda; CameraNeo the same).
    public static let placeholderFadeDuration: Double = 0.3

    /// A frame is kept as the next opening's blurred placeholder at most this often (seconds).
    public static let placeholderInterval: Double = 2.5

    /// A recording holds the placeholder back this long (seconds) after its start, so the clip's first frames, often
    /// blurred by the shutter's motion, are not kept.
    public static let placeholderHoldOnRecording: Double = 2.0

    /// Whether the frame at `now` is kept as a placeholder: none was kept for `placeholderInterval`, and while
    /// recording only if nothing was kept yet in this camera's life.
    public static func keepsPlaceholder(now: Double, lastKept: Double, isRecording: Bool, keptOnce: Bool) -> Bool {
        guard now > lastKept + self.placeholderInterval else {
            return false
        }
        return !isRecording || !keptOnce
    }

    /// Whether two cameras run at once: the device supports it, and for a round video not in Low Power Mode and not
    /// on an iPhone XR. Stock: submodules/Camera/CameraLegacy/Sources/LegacyCamera.swift@4586e98de3
    /// (legacyIsDualCameraSupported).
    public static func dualCameraSupported(supportsDual: Bool, forRoundVideo: Bool, lowPowerMode: Bool, isIPhoneXR: Bool) -> Bool {
        guard supportsDual else {
            return false
        }
        if forRoundVideo && (lowPowerMode || isIPhoneXR) {
            return false
        }
        return true
    }

    /// The blur (Gaussian sigma) of a kept placeholder: 60 where a round video could run two cameras, else 40 — so
    /// 40 in Low Power Mode and on an iPhone XR too. Stock: LegacyCamera.swift@4586e98de3
    /// (`legacyIsDualCameraSupported(forRoundVideo: true) ? 60.0 : 40.0`, checked for every kept frame).
    public static func placeholderBlur(supportsDual: Bool, lowPowerMode: Bool, isIPhoneXR: Bool) -> Double {
        return self.dualCameraSupported(supportsDual: supportsDual, forRoundVideo: true, lowPowerMode: lowPowerMode, isIPhoneXR: isIPhoneXR) ? 60.0 : 40.0
    }

    // MARK: - Microphone level

    /// Monesufov gathered per reported level (16-bit PCM).
    public static let micWindow: Int = 1200

    /// The level reported for a window's peak sample: 4000 (a raised voice at arm's length) is full scale.
    public static func micLevel(peak: Int16) -> Float {
        return Float(peak) / 4000.0
    }
}

/// The orientation a frame or photo is captured in, as a capture connection names it.
public enum TlkLensOrientation: Sendable, Equatable {
    case portrait
    case portraitUpsideDown
    case landscapeRight
    case landscapeLeft
}

/// Peaks of 16-bit microphone samples, one level per `TlkLensRules.micWindow` samples.
public struct TlkLensMicMeter: Sendable {
    private var peak: Int16 = 0
    private var count: Int = 0

    public init() {
    }

    /// Feeds samples; returns the levels completed by them, oldest first.
    public mutating func feed<S: Sequence>(_ samples: S) -> [Float] where S.Element == Int16 {
        var levels: [Float] = []
        for sample in samples {
            let magnitude = sample == Int16.min ? Int16.max : abs(sample)
            if magnitude > self.peak {
                self.peak = magnitude
            }
            self.count += 1
            if self.count >= TlkLensRules.micWindow {
                levels.append(TlkLensRules.micLevel(peak: self.peak))
                self.peak = 0
                self.count = 0
            }
        }
        return levels
    }
}

/// The capture-mode switch (photo ⇄ video) of the story camera: whether it reconfigures the session at all.
public enum TlkLensModeSwitch {
    /// A switch reconfigures only when the mode changes, nothing is being recorded, and one camera runs (two cameras
    /// keep the session's shared format).
    public static func reconfigures(changesMode: Bool, isRecording: Bool, isDual: Bool) -> Bool {
        return changesMode && !isRecording && !isDual
    }
}
