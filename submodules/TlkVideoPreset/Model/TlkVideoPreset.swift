import Foundation
import CoreGraphics

/// Telenok's video conversion preset: the arithmetic that used to live in `TGMediaVideoConverter` and
/// `TGMediaVideoConversionPresetSettings` (LegacyComponents, plan O3.4; docs/tlk-video-preset.md).
///
/// Raw values are the same as the old `TGMediaVideoConversionPreset` C enum, so the stored preference
/// (`TG_preferredVideoPreset_v0`) and archived send adjustments keep their meaning.
public enum TlkVideoPreset: Int32, CaseIterable, Sendable {
    case compressedDefault = 0
    case compressedVeryLow = 1
    case compressedLow = 2
    case compressedMedium = 3
    case compressedHigh = 4
    case compressedVeryHigh = 5
    case animation = 6
    case videoMessage = 7
    case profileLow = 8
    case profile = 9
    case profileHigh = 10
    case profileVeryHigh = 11
    case passthrough = 12

    /// User defaults key of the preferred chat video quality.
    public static let preferredPresetDefaultsKey = "Tlk_preferredVideoPreset_v0"

    /// The compressed presets, worst to best (what the quality picker offers).
    public static let compressedLadder: [TlkVideoPreset] = [.compressedVeryLow, .compressedLow, .compressedMedium, .compressedHigh, .compressedVeryHigh]

    /// Longest output side in pixels.
    public var maximumSide: CGFloat {
        switch self {
        case .compressedVeryLow:
            return 480.0
        case .compressedLow:
            return 640.0
        case .compressedMedium:
            return 848.0
        case .compressedHigh:
            return 1280.0
        case .compressedVeryHigh:
            return 1920.0
        case .videoMessage:
            return 384.0
        case .profileLow:
            return 720.0
        case .profile, .profileHigh, .profileVeryHigh:
            return 800.0
        default:
            return 848.0
        }
    }

    public var videoBitrateKbps: Int {
        switch self {
        case .compressedVeryLow:
            return 400
        case .compressedLow:
            return 700
        case .compressedMedium:
            return 1600
        case .compressedHigh:
            return 3000
        case .compressedVeryHigh:
            return 6600
        case .videoMessage:
            return 1000
        case .profile:
            return 1500
        case .profileLow:
            return 1100
        case .profileHigh:
            return 2000
        case .profileVeryHigh:
            return 2400
        default:
            return 900
        }
    }

    public var audioBitrateKbps: Int {
        switch self {
        case .compressedVeryLow, .compressedLow:
            return 32
        case .compressedMedium, .compressedHigh, .compressedVeryHigh, .videoMessage:
            return 64
        case .animation, .profile, .profileLow, .profileHigh, .profileVeryHigh:
            return 0
        default:
            return 32
        }
    }

    public var audioChannelsCount: Int {
        switch self {
        case .compressedVeryLow, .compressedLow:
            return 1
        case .compressedMedium, .compressedHigh, .compressedVeryHigh:
            return 2
        case .animation, .profile, .profileLow, .profileHigh, .profileVeryHigh:
            return 0
        default:
            return 1
        }
    }

    /// Whether the converted file keeps the source audio track.
    public var keepsAudio: Bool {
        switch self {
        case .animation, .profile, .profileLow, .profileHigh, .profileVeryHigh:
            return false
        default:
            return true
        }
    }

    /// Presets that the "best for these dimensions" clamp never lowers.
    public var isUnclamped: Bool {
        switch self {
        case .animation, .videoMessage, .profile, .profileLow, .profileHigh, .profileVeryHigh, .passthrough:
            return true
        default:
            return false
        }
    }

    /// Expected file size in bytes for `duration` seconds (what the "file is large" hint uses).
    public func estimatedSize(duration: Double, hasAudio: Bool) -> UInt {
        var bitrate = self.videoBitrateKbps
        if hasAudio {
            bitrate += self.audioBitrateKbps * self.audioChannelsCount
        }
        let dataRate = bitrate * 1000 / 8
        let size = Double(dataRate) * duration
        if !size.isFinite || size <= 0.0 {
            return 0
        }
        return UInt(size)
    }

    /// Output pixel size for a source of `dimensions`, optionally cropped to `cropRect`
    /// (already integral, in source pixels), turned sideward when the crop orientation is left/right.
    public func outputDimensions(for dimensions: CGSize, cropRect: CGRect? = nil, sideward: Bool = false) -> CGSize {
        let sourceSize = cropRect?.size ?? dimensions
        let maxSide = self.maximumSide
        var output = TlkVideoPreset.fitSize(sourceSize, maxSize: CGSize(width: maxSide, height: maxSide))
        output = CGSize(width: output.width.rounded(.up), height: output.height.rounded(.up))
        output = TlkVideoPreset.renderSize(cropSize: output, rotateSideward: false)
        if sideward {
            output = CGSize(width: output.height, height: output.width)
        }
        return output
    }

    /// The best compressed preset that does not upscale a source of `dimensions` (at least `.compressedLow`).
    public static func bestAvailable(forDimensions dimensions: CGSize) -> TlkVideoPreset {
        let maxSide = max(dimensions.width, dimensions.height)
        var preset = TlkVideoPreset.compressedVeryHigh
        for candidate in [TlkVideoPreset.compressedVeryHigh, .compressedHigh, .compressedMedium, .compressedLow] {
            preset = candidate
            if maxSide >= candidate.maximumSide {
                break
            }
        }
        return preset
    }

    /// `preset`, or the user's stored preference when it is absent or `.compressedDefault`
    /// (falls back to `.compressedMedium`).
    public static func resolved(_ preset: TlkVideoPreset?, storedPreference: Int?) -> TlkVideoPreset {
        let value = preset ?? .compressedDefault
        if value != .compressedDefault {
            return value
        }
        guard let storedPreference else {
            return .compressedMedium
        }
        return TlkVideoPreset(rawValue: Int32(truncatingIfNeeded: storedPreference)) ?? .compressedMedium
    }

    /// `resolved(_:storedPreference:)` with the preference read from `defaults`.
    public static func resolved(_ preset: TlkVideoPreset?, defaults: UserDefaults) -> TlkVideoPreset {
        let stored = (defaults.object(forKey: TlkVideoPreset.preferredPresetDefaultsKey) as? NSNumber)?.intValue
        return resolved(preset, storedPreference: stored)
    }

    /// Preset for a video sent without editing: the stored preference, lowered to the best preset
    /// the source supports (unless the preference is one of the special presets).
    public static func unedited(dimensions: CGSize, storedPreference: Int?) -> TlkVideoPreset {
        var preset = resolved(nil, storedPreference: storedPreference)
        if dimensions != .zero && !preset.isUnclamped {
            let best = bestAvailable(forDimensions: dimensions)
            if preset.rawValue > best.rawValue {
                preset = best
            }
        }
        return preset
    }

    /// Encoder-friendly size: width a multiple of 16, height kept in proportion (or also snapped to 16).
    public static func renderSize(cropSize: CGSize, rotateSideward: Bool) -> CGSize {
        let blockSize: CGFloat = 16.0
        var size = cropSize
        if rotateSideward {
            size = CGSize(width: size.height, height: size.width)
        }
        let renderWidth = (size.width / blockSize).rounded(.down) * blockSize
        var renderHeight = (size.height * renderWidth / size.width).rounded(.down)
        if renderHeight.truncatingRemainder(dividingBy: blockSize) != 0.0 {
            renderHeight = (size.height / blockSize).rounded(.down) * blockSize
        }
        return CGSize(width: renderWidth, height: renderHeight)
    }

    /// Scales `size` down to fit `maxSize`, keeping the aspect ratio; sides below 1 become 1.
    public static func fitSize(_ size: CGSize, maxSize: CGSize) -> CGSize {
        var result = CGSize(width: max(size.width, 1.0), height: max(size.height, 1.0))
        if result.width > maxSize.width {
            result.height = result.height * maxSize.width / result.width
            result.width = maxSize.width
        }
        if result.height > maxSize.height {
            result.width = result.width * maxSize.height / result.height
            result.height = maxSize.height
        }
        return result
    }
}
