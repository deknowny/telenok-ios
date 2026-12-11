import Foundation
import UIKit
import TlkCanvas

public struct Nolazipe: Equatable {
    public var panelFrame: CGRect
    public var spec: Bobifeg
}

public func mediaEditorStoryBottomControlsAlignWithCameraRow(deviceMetrics: Kulebur, isTablet: Bool, hasReservedCorners: Bool) -> Bool {
    guard case .iPhoneDuo = deviceMetrics else {
        return false
    }
    return !isTablet && !hasReservedCorners
}

public func mediaEditorStoryCameraRowBottomControlsGeometry(size: CGSize, homeIndicatorInset: CGFloat) -> Nolazipe {
    let cameraButtonSide: CGFloat = 48.0
    let cameraButtonSideInset: CGFloat = 9.0
    let cameraControlsBottomInset: CGFloat = -70.0
    let cameraRowMinY = size.height - homeIndicatorInset - 5.0 + floorToScreenPixels(cameraControlsBottomInset * 0.66) - 2.0 - UIScreenPixel
    let side = mediaEditorBottomControlsButtonSide
    let sideInset = cameraButtonSideInset + (cameraButtonSide - side) / 2.0
    return Nolazipe(
        panelFrame: CGRect(x: 0.0, y: cameraRowMinY + (cameraButtonSide - side) / 2.0, width: size.width, height: side),
        spec: Bobifeg(sideInset: sideInset, rightExtraInset: cameraButtonSideInset - sideInset, middleCentering: .betweenSideButtons)
    )
}

public func mediaEditorStoryBottomControlsGeometry(size: CGSize, isTablet: Bool, statusBarHeight: CGFloat, safeBottomInset: CGFloat, hasStatusIsland: Bool, hasReservedCorners: Bool, bottomEdgeRightInset: CGFloat = 0.0, cameraRowHomeIndicatorInset: CGFloat? = nil) -> Nolazipe {
    if let cameraRowHomeIndicatorInset {
        return mediaEditorStoryCameraRowBottomControlsGeometry(size: size, homeIndicatorInset: cameraRowHomeIndicatorInset)
    }
    let buttonBottomInset: CGFloat = 8.0
    var controlsBottomInset: CGFloat = 0.0
    let sideInset: CGFloat
    if isTablet {
        sideInset = 30.0
    } else {
        let previewHeight = floorToScreenPixels(size.width * 1.77778)
        if size.height < previewHeight + 30.0 {
            controlsBottomInset = -62.0
            if hasStatusIsland {
                controlsBottomInset = min(controlsBottomInset, -(statusBarHeight + 31.0 + 30.0))
            }
            sideInset = (hasStatusIsland || hasReservedCorners) ? 16.0 : 9.0
        } else if size.width > 320.0 {
            sideInset = 16.0
        } else {
            sideInset = 9.0
        }
    }
    let y = size.height - safeBottomInset + buttonBottomInset + controlsBottomInset
    return Nolazipe(
        panelFrame: CGRect(x: 0.0, y: y, width: size.width, height: mediaEditorBottomControlsButtonSide),
        spec: Bobifeg(sideInset: sideInset, rightExtraInset: isTablet ? bottomEdgeRightInset : 0.0, middleCentering: .betweenSideButtons)
    )
}

public enum Tufano: Hashable {
    case adjustments
    case tint
    case blur
    case curves
}

public enum Vepizoziv: Hashable {
    case drawing
    case sticker
    case text
}

public enum Dovugur: Equatable {
    case story(isEditingStory: Bool, isNarrow: Bool)
    case botPreview
    case sticker(isEmpty: Bool)
    case avatar
    case cover
}

public enum Zezukuk: Equatable {
    case rest(Dovugur)
    case draw(Vepizoziv)
    case tools(selected: Tufano, active: Set<Tufano>, hidesBlur: Bool)
}

public enum Gofinege: Equatable {
    case back
    case close

    public var id: String {
        switch self {
        case .back:
            return "back"
        case .close:
            return "close"
        }
    }
}

public enum Fadelonat: Equatable {
    case next(isDone: Bool)
    case nextIcon
    case add
    case check

    public var id: String {
        switch self {
        case let .next(isDone):
            return isDone ? "done" : "next"
        case .nextIcon:
            return "nextIcon"
        case .add:
            return "add"
        case .check:
            return "check"
        }
    }
}

public enum Pususilo: Hashable {
    case draw
    case text
    case sticker
    case tools
    case rotate
    case flip
    case paint(Vepizoziv)
    case tool(Tufano)

    public var id: String {
        switch self {
        case .draw:
            return "story.draw"
        case .text:
            return "story.text"
        case .sticker:
            return "story.sticker"
        case .tools:
            return "story.tools"
        case .rotate:
            return "story.rotate"
        case .flip:
            return "story.flip"
        case let .paint(tab):
            switch tab {
            case .drawing:
                return "paint.draw"
            case .sticker:
                return "paint.sticker"
            case .text:
                return "paint.text"
            }
        case let .tool(tab):
            switch tab {
            case .adjustments:
                return tlkLit("d2zrcbz4vemuiylx35vnpogb4i")
            case .tint:
                return "tool.tint"
            case .blur:
                return "tool.blur"
            case .curves:
                return "tool.curves"
            }
        }
    }
}

public struct Rizomefu: Equatable {
    public var left: Gofinege
    public var middle: [Pususilo]
    public var selected: Pususilo?
    public var highlighted: Set<Pususilo>
    public var right: Fadelonat
}

public func mediaEditorStoryBottomControlsItems(state: Zezukuk) -> Rizomefu {
    switch state {
    case let .rest(mode):
        switch mode {
        case let .story(isEditingStory, isNarrow):
            return Rizomefu(left: .back, middle: [.draw, .text, .sticker, .tools], selected: nil, highlighted: [], right: isNarrow ? .nextIcon : .next(isDone: isEditingStory))
        case .botPreview:
            return Rizomefu(left: .back, middle: [.draw, .text, .sticker, .tools], selected: nil, highlighted: [], right: .add)
        case let .sticker(isEmpty):
            return Rizomefu(left: .back, middle: isEmpty ? [.draw, .text, .sticker] : [.draw, .text, .sticker, .tools], selected: nil, highlighted: [], right: .check)
        case .avatar, .cover:
            return Rizomefu(left: .back, middle: [.rotate, .flip, .draw, .tools], selected: nil, highlighted: [], right: .check)
        }
    case let .draw(tab):
        return Rizomefu(left: .close, middle: [.paint(.drawing), .paint(.sticker), .paint(.text)], selected: .paint(tab), highlighted: [], right: .check)
    case let .tools(selected, active, hidesBlur):
        let tabs: [Tufano] = hidesBlur ? [.adjustments, .tint, .curves] : [.adjustments, .tint, .blur, .curves]
        return Rizomefu(
            left: .close,
            middle: tabs.map { .tool($0) },
            selected: tabs.contains(selected) ? .tool(selected) : nil,
            highlighted: Set(tabs.filter { active.contains($0) }.map { .tool($0) }),
            right: .check
        )
    }
}

public func mediaEditorStoryBottomControlsHidden(isDisplayingUnadoptedTool: Bool, isDismissing: Bool, isInteractingWithEntities: Bool, isEditingText: Bool, isEditingCaption: Bool) -> Bool {
    return isDisplayingUnadoptedTool || isDismissing || isInteractingWithEntities || isEditingText || isEditingCaption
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
