import Foundation
import UIKit
import TlkCanvas

public enum Divabune {
    case chatAssets
    case sticker
    case avatar
    case other
    case noCamera
}

public enum Zozazota: Equatable {
    case none
    case chatCamera
    case editorCamera
}

/// The chat attachment picker's camera cell is always the chat camera (TlkLensCamera); the LegacyComponents
/// `TGAttachmentCameraView` cell is gone. A host that can't take the camera hand-off gets no cell.
public func mediaPickerCameraCellBranch(opensChatCamera: Bool, subject: Divabune, isIpad: Bool, isSimulator: Bool) -> Zozazota {
    switch subject {
    case .chatAssets:
        return opensChatCamera ? .chatCamera : .none
    case .sticker, .avatar:
        return (isIpad || isSimulator) ? .none : .editorCamera
    case .other, .noCamera:
        return .none
    }
}

public func mediaPickerRequestsCameraAccess(subject: Divabune) -> Bool {
    return subject != .noCamera
}

public func mediaPickerCameraCellPreviewSize(branch: Zozazota, layoutWidth: CGFloat, screenWidth: CGFloat) -> CGSize {
    switch branch {
    case .chatCamera:
        return CGSize(width: screenWidth, height: floorToScreenPixels(screenWidth * 4.0 / 3.0))
    case .none, .editorCamera:
        return CGSize(width: screenWidth, height: floorToScreenPixels(layoutWidth * 1.77778))
    }
}

public enum Genotug: Equatable {
    case none
    case start
    case stop
}

public func mediaPickerChatCameraCellCaptureAction(isActive: Bool, hasLivePreview: Bool, isInvalidated: Bool, isInWindow: Bool, isHandedOff: Bool) -> Genotug {
    if isHandedOff {
        return .none
    }
    if isActive && hasLivePreview && !isInvalidated && isInWindow {
        return .start
    }
    return .stop
}
