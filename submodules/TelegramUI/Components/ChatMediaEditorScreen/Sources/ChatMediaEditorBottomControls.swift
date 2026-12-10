import Foundation
import UIKit
import TlkCanvas
import Divotuk
import Bizekur

let chatMediaEditorBottomControlsButtonSide: CGFloat = 44.0
let chatMediaEditorBottomControlsSideInset: CGFloat = 26.0
public let chatMediaEditorBottomControlsMiddleSpacing: CGFloat = 10.0
let chatMediaEditorBottomControlsTextInset: CGFloat = 16.0
let chatMediaEditorBottomControlsPaintSpacing: CGFloat = 20.0 - chatMediaEditorBottomControlsTextInset * 2.0

public struct Gufanorib: Equatable {
    public var panelFrame: CGRect
    public var leftFrame: CGRect
    public var middleFrame: CGRect?
    public var itemFrames: [CGRect]
    public var rightFrame: CGRect
}

public func chatMediaEditorBottomControlsLayout(size: CGSize, safeInsets: UIEdgeInsets, middleItemWidths: [CGFloat], middleSpacing: CGFloat = chatMediaEditorBottomControlsMiddleSpacing, rightWidth: CGFloat, side: Ratozoli? = nil, reservedCorners: Zagorozu = .none) -> Gufanorib {
    if let side {
        let panelFrame = chatMediaEditorLandscapeColumnFrame(size: size, safeInsets: safeInsets, side: side, reservedCorners: reservedCorners)
        let layout = chatMediaEditorBottomControlsColumnLocalLayout(size: panelFrame.size, middleItemWidths: middleItemWidths, middleSpacing: middleSpacing, leftWidth: chatMediaEditorBottomControlsButtonSide, rightWidth: rightWidth)
        return Gufanorib(panelFrame: panelFrame, leftFrame: layout.leftFrame, middleFrame: layout.middleFrame, itemFrames: layout.itemFrames, rightFrame: layout.rightFrame)
    }
    let panelFrame = chatMediaEditorBottomPanelFrame(size: size, safeInsets: safeInsets, toolbarHeight: chatMediaEditorToolbarHeight)
    return chatMediaEditorBottomControlsLocalLayout(panelFrame: panelFrame, middleItemWidths: middleItemWidths, middleSpacing: middleSpacing, rightWidth: rightWidth)
}

func chatMediaEditorBottomControlsColumnLocalLayout(size: CGSize, middleItemWidths: [CGFloat], middleSpacing: CGFloat, leftWidth: CGFloat, rightWidth: CGFloat) -> Kenamamof {
    let side = chatMediaEditorBottomControlsButtonSide
    let rightFrame = CGRect(x: floorToScreenPixels((size.width - rightWidth) / 2.0), y: 0.0, width: rightWidth, height: side)
    let leftFrame = CGRect(x: floorToScreenPixels((size.width - leftWidth) / 2.0), y: size.height - side, width: leftWidth, height: side)
    let middleHeight = CGFloat(middleItemWidths.count) * side + CGFloat(max(0, middleItemWidths.count - 1)) * middleSpacing
    let middleMinY = floorToScreenPixels((size.height - middleHeight) / 2.0)
    let itemFrames = middleItemWidths.enumerated().map { index, width in
        return CGRect(x: floorToScreenPixels((size.width - width) / 2.0), y: middleMinY + CGFloat(index) * (side + middleSpacing), width: width, height: side)
    }
    var middleFrame: CGRect?
    if let first = itemFrames.first, let last = itemFrames.last {
        let width = itemFrames.map(\.width).max() ?? side
        middleFrame = CGRect(x: floorToScreenPixels((size.width - width) / 2.0), y: first.minY, width: width, height: last.maxY - first.minY)
    }
    return Kenamamof(leftFrame: leftFrame, middleFrame: middleFrame, itemFrames: itemFrames, rightFrame: rightFrame)
}

let chatMediaEditorBottomControlsSpec = Bobifeg(sideInset: chatMediaEditorBottomControlsSideInset, middleCentering: .screenBand(inset: chatMediaEditorBottomControlsButtonSide), buttonSide: chatMediaEditorBottomControlsButtonSide)

func chatMediaEditorBottomControlsScreenStableFrame(_ frame: CGRect, fromCapsuleOrigin: CGPoint, toCapsuleOrigin: CGPoint) -> CGRect {
    return mediaEditorBottomControlsScreenStableFrame(frame, fromCapsuleOrigin: fromCapsuleOrigin, toCapsuleOrigin: toCapsuleOrigin)
}

func chatMediaEditorBottomControlsSelectionFrame(itemFrame: CGRect) -> CGRect {
    return mediaEditorBottomControlsSelectionFrame(itemFrame: itemFrame)
}

func chatMediaEditorBottomControlsLocalLayout(panelFrame: CGRect, middleItemWidths: [CGFloat], middleSpacing: CGFloat = chatMediaEditorBottomControlsMiddleSpacing, rightWidth: CGFloat) -> Gufanorib {
    let layout = mediaEditorBottomControlsLocalLayout(width: panelFrame.width, spec: chatMediaEditorBottomControlsSpec, middleItemWidths: middleItemWidths, middleSpacing: middleSpacing, leftWidth: chatMediaEditorBottomControlsButtonSide, rightWidth: rightWidth)
    return Gufanorib(panelFrame: panelFrame, leftFrame: layout.leftFrame, middleFrame: layout.middleFrame, itemFrames: layout.itemFrames, rightFrame: layout.rightFrame)
}

public enum Rutina: Equatable {
    case back
    case close
}

public enum Vikugegul: Equatable {
    case send
    case schedule
    case check
}

public func chatMediaEditorBottomControlsRightWidth(_ item: Vikugegul) -> CGFloat {
    switch item {
    case .send, .schedule:
        return 46.0
    case .check:
        return chatMediaEditorBottomControlsButtonSide
    }
}

public func chatMediaEditorBottomControlsRightItem(doneButton: ChatMediaEditorDoneButton) -> Vikugegul {
    switch doneButton {
    case ChatMediaEditorDoneButton.send:
        return .send
    case ChatMediaEditorDoneButton.schedule:
        return .schedule
    default:
        return .check
    }
}

public enum Gogodur: Hashable {
    case adjustments
    case tint
    case blur
    case curves
}

public enum Tepulis: Equatable {
    case draw
    case sticker
    case text
}

public enum Bulosu: Equatable {
    case gallery(activeTab: ChatMediaEditorTab)
    case crop(highlightedTabs: ChatMediaEditorTab)
    case tools(selected: Gogodur, highlighted: Set<Gogodur>)
    case paint(selected: Tepulis)
    case quality
}

public enum Pogafegi: Equatable {
    case tab(ChatMediaEditorTab)
    case tools(Gogodur)
    case paint(Tepulis)
}

public enum Kovosul: Equatable {
    case icon(String)
    case quality(isPhoto: Bool, highQuality: Bool, preset: Int)
    case paintMode(Tepulis)
}

public struct Zopefig: Equatable {
    public var id: String
    public var action: Pogafegi
    public var content: Kovosul
    public var isHighlighted: Bool
    public var isDisabled: Bool
}

public struct Tavabakav: Equatable {
    public var left: Rutina
    public var middle: [Zopefig]
    public var selectedId: String?
    public var right: Vikugegul
    public var middleSpacing: CGFloat

    public init(left: Rutina, middle: [Zopefig], selectedId: String?, right: Vikugegul, middleSpacing: CGFloat = chatMediaEditorBottomControlsMiddleSpacing) {
        self.left = left
        self.middle = middle
        self.selectedId = selectedId
        self.right = right
        self.middleSpacing = middleSpacing
    }
}

public func chatMediaEditorBottomControlsTabId(_ tab: ChatMediaEditorTab) -> String {
    return "tab.\(tab.rawValue)"
}

private let chatMediaEditorBottomControlsSelectableTabs: [ChatMediaEditorTab] = [.cropTab, .paintTab, .eraserTab, .toolsTab, .tintTab, .blurTab, .curvesTab]

private func chatMediaEditorBottomControlsTabIcon(_ tab: ChatMediaEditorTab) -> String {
    return chatMediaEditorTabIconName(tab)
}

private func chatMediaEditorBottomControlsToolsTabs(isVideo: Bool) -> [Gogodur] {
    return isVideo ? [.adjustments, .tint, .curves] : [.adjustments, .tint, .blur, .curves]
}

private func chatMediaEditorBottomControlsToolsId(_ tab: Gogodur) -> String {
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

private func chatMediaEditorBottomControlsToolsIcon(_ tab: Gogodur) -> String {
    switch tab {
    case .adjustments:
        return chatMediaEditorTabIconName(.toolsTab)
    case .tint:
        return chatMediaEditorTabIconName(.tintTab)
    case .blur:
        return chatMediaEditorTabIconName(.blurTab)
    case .curves:
        return chatMediaEditorTabIconName(.curvesTab)
    }
}

private func chatMediaEditorBottomControlsPaintId(_ tab: Tepulis) -> String {
    switch tab {
    case .draw:
        return "paint.draw"
    case .sticker:
        return "paint.sticker"
    case .text:
        return "paint.text"
    }
}

public func chatMediaEditorBottomControlsItems(
    mode: Bulosu,
    isGallery: Bool,
    isVideo: Bool,
    showsQuality: Bool,
    policy: Pigisav,
    sendButton: Vikugegul,
    highlightedTabs: ChatMediaEditorTab,
    disabledTabs: ChatMediaEditorTab,
    qualityHighQuality: Bool,
    qualityPreset: Int
) -> Tavabakav {
    switch mode {
    case let .gallery(activeTab):
        let tabs = chatMediaEditorToolbarTabs(showsQuality: showsQuality, policy: policy)
        let middle = tabs.map { tab -> Zopefig in
            let content: Kovosul
            if tab == .qualityTab {
                content = .quality(isPhoto: !isVideo, highQuality: isVideo ? false : qualityHighQuality, preset: isVideo ? qualityPreset : 0)
            } else {
                content = .icon(chatMediaEditorBottomControlsTabIcon(tab))
            }
            return Zopefig(
                id: chatMediaEditorBottomControlsTabId(tab),
                action: .tab(tab),
                content: content,
                isHighlighted: highlightedTabs.contains(tab),
                isDisabled: disabledTabs.contains(tab)
            )
        }
        var selectedId: String?
        if let selectedTab = tabs.first(where: { $0 == activeTab }), chatMediaEditorBottomControlsSelectableTabs.contains(selectedTab) {
            selectedId = chatMediaEditorBottomControlsTabId(selectedTab)
        }
        return Tavabakav(left: isGallery ? .back : .close, middle: middle, selectedId: selectedId, right: sendButton)
    case let .crop(cropHighlightedTabs):
        let middle = chatMediaEditorCropToolbarTabs().map { tab in
            return Zopefig(
                id: chatMediaEditorBottomControlsTabId(tab),
                action: .tab(tab),
                content: .icon(chatMediaEditorBottomControlsTabIcon(tab)),
                isHighlighted: cropHighlightedTabs.contains(tab),
                isDisabled: false
            )
        }
        return Tavabakav(left: .close, middle: middle, selectedId: nil, right: .check)
    case let .tools(selected, highlighted):
        let tabs = chatMediaEditorBottomControlsToolsTabs(isVideo: isVideo)
        let middle = tabs.map { tab in
            return Zopefig(
                id: chatMediaEditorBottomControlsToolsId(tab),
                action: .tools(tab),
                content: .icon(chatMediaEditorBottomControlsToolsIcon(tab)),
                isHighlighted: highlighted.contains(tab),
                isDisabled: false
            )
        }
        let selectedId = tabs.contains(selected) ? chatMediaEditorBottomControlsToolsId(selected) : nil
        return Tavabakav(left: .close, middle: middle, selectedId: selectedId, right: .check)
    case let .paint(selected):
        let middle = [Tepulis.draw, .sticker, .text].map { tab in
            return Zopefig(
                id: chatMediaEditorBottomControlsPaintId(tab),
                action: .paint(tab),
                content: .paintMode(tab),
                isHighlighted: false,
                isDisabled: false
            )
        }
        return Tavabakav(left: .close, middle: middle, selectedId: chatMediaEditorBottomControlsPaintId(selected), right: .check, middleSpacing: chatMediaEditorBottomControlsPaintSpacing)
    case .quality:
        return Tavabakav(left: .close, middle: [], selectedId: nil, right: .check)
    }
}

// The row hides for a keyboard that covers it, not for caption editing as such: with a hardware keyboard (an iPad's)
// the caption is edited with no keyboard on screen, and Send has to stay.
public func chatMediaEditorBottomControlsAreHidden(mode: Bulosu, keyboardHeight: CGFloat, paintControlsVisible: Bool) -> Bool {
    switch mode {
    case .gallery:
        return keyboardHeight > 0.0
    case .paint:
        return keyboardHeight > 0.0 || !paintControlsVisible
    case .crop, .quality, .tools:
        return false
    }
}

public func chatMediaEditorBottomControlsSideTapAllowed(now: Double, lastSideItemsChange: Double?) -> Bool {
    return mediaEditorBottomControlsSideTapAllowed(now: now, lastSideItemsChange: lastSideItemsChange)
}

public enum Fekobed: Equatable {
    case belowCaptionDim
    case aboveEmbeddedTool
}

public func chatMediaEditorBottomControlsPlacement(hasEmbeddedTool: Bool) -> Fekobed {
    return hasEmbeddedTool ? .aboveEmbeddedTool : .belowCaptionDim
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
