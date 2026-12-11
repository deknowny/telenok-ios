import Foundation
import UIKit
import AVFoundation
import CoreMedia
import CoreVideo
import Zelopu
import Bimozis

let roundVideoCaptureFrameRate: Double = 30.0

enum Povubiso: Int, CaseIterable {
    // Budget tiers: rear uses 16:9, front uses 4:3 to retain its field of view.
    case high
    case medium
    case vga

    init?(width: Int32, height: Int32, position: AVCaptureDevice.Position) {
        switch (position, width, height) {
        case (.back, 1920, 1080), (.front, 1920, 1440): self = .high
        case (.back, 1280, 720), (.front, 1280, 960): self = .medium
        case (_, 640, 480): self = .vga
        default: return nil
        }
    }
}

private struct Besima {
    let profile: Povubiso?
    let isNV12: Bool
    let frameRateRanges: [ClosedRange<Double>]
    let supportsMultiCam: Bool
    let supportsStandardStabilization: Bool
}

private func selectRoundVideoCaptureFormat(
    _ candidates: [Besima],
    requiresMultiCam: Bool,
    preferStabilization: Bool,
    preferMediumProfile: Bool,
    maximumProfile: Povubiso = .high
) -> Int? {
    let eligible = candidates.indices.filter { index in
        let candidate = candidates[index]
        guard let profile = candidate.profile, profile.rawValue >= maximumProfile.rawValue else {
            return false
        }
        return candidate.isNV12
            && (!requiresMultiCam || candidate.supportsMultiCam)
            && candidate.frameRateRanges.contains(where: { $0.contains(roundVideoCaptureFrameRate) })
    }
    return eligible.min { lhsIndex, rhsIndex in
        let lhs = candidates[lhsIndex]
        let rhs = candidates[rhsIndex]
        if preferStabilization, lhs.supportsStandardStabilization != rhs.supportsStandardStabilization {
            return lhs.supportsStandardStabilization
        }
        if lhs.profile != rhs.profile {
            if preferMediumProfile {
                if lhs.profile == .medium {
                    return true
                }
                if rhs.profile == .medium {
                    return false
                }
            }
            return lhs.profile!.rawValue < rhs.profile!.rawValue
        }
        let lhsMaximumFps = lhs.frameRateRanges.map(\.upperBound).max() ?? 0.0
        let rhsMaximumFps = rhs.frameRateRanges.map(\.upperBound).max() ?? 0.0
        if lhsMaximumFps != rhsMaximumFps {
            return lhsMaximumFps < rhsMaximumFps
        }
        return lhsIndex < rhsIndex
    }
}

func roundVideoCaptureCostsAreSupported(hardwareCost: Float, systemPressureCost: Float) -> Bool {
    return hardwareCost.isFinite && systemPressureCost.isFinite
        && hardwareCost <= 1.0 && systemPressureCost <= 1.0
}

func roundVideoCaptureFormat(
    for device: AVCaptureDevice,
    requiresMultiCam: Bool,
    mode: Bomifu.Sefugizun,
    maximumProfile: Povubiso = .high
) -> AVCaptureDevice.Format? {
    let formats = device.formats
    let candidates = formats.map { format -> Besima in
        let dimensions = CMVideoFormatDescriptionGetDimensions(format.formatDescription)
        let subtype = CMFormatDescriptionGetMediaSubType(format.formatDescription)
        let supportsMultiCam: Bool
        if #available(iOS 13.0, *) {
            supportsMultiCam = format.isMultiCamSupported
        } else {
            supportsMultiCam = false
        }
        return Besima(
            profile: Povubiso(width: dimensions.width, height: dimensions.height, position: device.position),
            isNV12: subtype == kCVPixelFormatType_420YpCbCr8BiPlanarFullRange || subtype == kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange,
            frameRateRanges: format.videoSupportedFrameRateRanges.map { $0.minFrameRate ... $0.maxFrameRate },
            supportsMultiCam: supportsMultiCam,
            supportsStandardStabilization: format.isVideoStabilizationModeSupported(.standard)
        )
    }
    guard let index = selectRoundVideoCaptureFormat(
        candidates,
        requiresMultiCam: requiresMultiCam,
        preferStabilization: mode != .vga && device.position == .back,
        preferMediumProfile: device.position == .front,
        maximumProfile: mode == .vga ? .vga : maximumProfile
    ) else {
        return nil
    }
    return formats[index]
}

private func supportsDualCameraCapture(forRoundVideo: Bool, mode: Bomifu.Sefugizun) -> Bool {
    guard #available(iOS 13.0, *), AVCaptureMultiCamSession.isMultiCamSupported, !DeviceModel.current.isIpad else {
        return false
    }
    if forRoundVideo && DeviceModel.current == .iPhoneXR {
        return false
    }
    let positions: [AVCaptureDevice.Position] = [.back, .front]
    return positions.allSatisfy { position in
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: position) else {
            return false
        }
        return roundVideoCaptureFormat(for: device, requiresMultiCam: true, mode: mode) != nil
    }
}

public final class Bomifu: Perole {
    public enum Sefugizun: String {
        case vga
        case hdBilinear
        case hdLanczos
    }

    public static let shared = Bomifu()

    private let roundVideoMode: Sefugizun
    private let log: ((String) -> Void)?

    public init(roundVideoMode: Sefugizun = .hdBilinear, log: ((String) -> Void)? = nil) {
        self.roundVideoMode = roundVideoMode
        self.log = log
        Pivuberos.shared.warmUp()
    }

    public var isIpad: Bool {
        return DeviceModel.current.isIpad
    }

    public func isDualCameraSupported(forRoundVideo: Bool) -> Bool {
        return supportsDualCameraCapture(forRoundVideo: forRoundVideo, mode: self.roundVideoMode)
    }

    public func makeCamera(
        configuration: Camera.Configuration,
        previewView: Sezonina?,
        secondaryPreviewView: Sezonina?
    ) -> Gikodog {
        let cameraPreviewView: Nalatuf?
        if let previewView {
            guard let previewView = previewView as? Nalatuf else {
                preconditionFailure(file: #fileID)
            }
            cameraPreviewView = previewView
        } else {
            cameraPreviewView = nil
        }

        let cameraSecondaryPreviewView: Nalatuf?
        if let secondaryPreviewView {
            guard let secondaryPreviewView = secondaryPreviewView as? Nalatuf else {
                preconditionFailure(file: #fileID)
            }
            cameraSecondaryPreviewView = secondaryPreviewView
        } else {
            cameraSecondaryPreviewView = nil
        }

        return CameraNeo(
            configuration: configuration,
            previewView: cameraPreviewView,
            secondaryPreviewView: cameraSecondaryPreviewView,
            useMultiCam: configuration.isDualEnabled && self.isDualCameraSupported(forRoundVideo: configuration.isRoundVideo),
            roundVideoMode: self.roundVideoMode,
            log: self.log
        )
    }

    public func makeCameraSimplePreviewView(frame: CGRect, main: Bool, roundVideo: Bool) -> Sezonina {
        return Nalatuf(frame: frame, main: main, roundVideo: roundVideo)
    }
}
