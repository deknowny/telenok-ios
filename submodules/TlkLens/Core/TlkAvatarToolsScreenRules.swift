import Foundation
import CoreGraphics

/// The avatar editor's Tools tab screen — TGPhotoToolsController as the round avatar editor uses it (telenok-main
/// 4586e98de3, submodules/LegacyComponents/Sources/TGPhotoToolsController.m, TGPhotoEditorTabController.m:21-22,
/// TGPhotoEditorInterfaceAssets.m:16-19): panel sizes, the list's insets, the panel's appear/leave and tool-switch
/// animations, the tabs it offers and lights, the HUD after a change and the «Original» hold. Numbers only; the
/// screen (AuthorizationUI) uses them.
public enum TlkAvatarToolsScreenRules {
    public typealias Tool = TlkAvatarToolsRules.Tool
    public typealias Tab = TlkAvatarEditorToolbarRules.Tab

    // MARK: - Sizes (TGPhotoToolsController.m:30-31, TGPhotoEditorTabController.m:21-22)

    public static let toolsPanelSize: CGFloat = 180.0
    public static let toolsLandscapePanelSize: CGFloat = toolsPanelSize + 40.0
    public static let editorPanelSize: CGFloat = 115.0
    public static let editorToolbarSize: CGFloat = 49.0
    /// `toolbarTransparentBackgroundColor`: black 0.9 behind the list; a tool's own panel is `panelBackgroundColor`,
    /// also black 0.9.
    public static let panelBackgroundAlpha: CGFloat = 0.9

    /// The list (TGPhotoEditorCollectionView): portrait insets 8/10/16/10; landscape 10 all round, line spacing 12.
    public struct Insets: Equatable, Sendable {
        public let top: CGFloat
        public let left: CGFloat
        public let bottom: CGFloat
        public let right: CGFloat

        public init(top: CGFloat, left: CGFloat, bottom: CGFloat, right: CGFloat) {
            self.top = top
            self.left = left
            self.bottom = bottom
            self.right = right
        }
    }
    public static let portraitListInsets = Insets(top: 8.0, left: 10.0, bottom: 16.0, right: 10.0)
    public static let landscapeListInsets = Insets(top: 10.0, left: 10.0, bottom: 10.0, right: 10.0)
    public static let landscapeListLineSpacing: CGFloat = 12.0

    /// `maxTitleWidth`: the widest simple tool's title in the item font (ceil), at least 64 (:252-262).
    public static let minimumTitleWidth: CGFloat = 64.0
    public static func maxTitleWidth(titleWidths: [CGFloat]) -> CGFloat {
        var result: CGFloat = 0.0
        for width in titleWidths {
            let ceiled = width.rounded(.up)
            if ceiled > result {
                result = ceiled
            }
        }
        return max(minimumTitleWidth, result)
    }

    /// The list's rows (TGPhotoEditorCollectionView.m:29, :125-128): a vertical flow layout, line spacing 6, every row
    /// the collection view's full frame width (the content insets not subtracted, as the stock) and 46 high.
    public static let listLineSpacing: CGFloat = 6.0
    public static let listItemHeight: CGFloat = 46.0
    public static func listItemSize(listWidth: CGFloat) -> CGSize {
        return CGSize(width: listWidth, height: listItemHeight)
    }

    // MARK: - Portrait layout (:870-981 `updateToolViews`, :1003-1029 `updatePreviewView`)

    /// The panel with the list and the editor's toolbar under it: 180 + 49 high, the full width, its bottom at the
    /// safe area's bottom; while the photo is previewed full-screen it drops by the toolbar's 49 (the toolbar hides).
    /// The stock placed it in a square wrapper `max(w, h) + 2·180` wide centred on the view; in the view's coordinates
    /// that is `safe.left`, `h − safe.bottom − 229 (+ 49)`.
    public static func portraitPanelFrame(referenceSize: CGSize, safeInsets: (top: CGFloat, left: CGFloat, bottom: CGFloat, right: CGFloat), preview: Bool) -> CGRect {
        let panelToolbarSize = toolsPanelSize + editorToolbarSize
        let screenSide = max(referenceSize.width, referenceSize.height) + 2.0 * toolsPanelSize
        let wrapperOrigin = CGPoint(x: (referenceSize.width - screenSide) / 2.0, y: (referenceSize.height - screenSide) / 2.0)
        let screenEdgeLeft = (screenSide - referenceSize.width) / 2.0 + safeInsets.left
        let screenEdgeBottom = (screenSide + referenceSize.height) / 2.0 - safeInsets.bottom
        let y = screenEdgeBottom - panelToolbarSize + (preview ? editorToolbarSize : 0.0)
        return CGRect(x: wrapperOrigin.x + screenEdgeLeft, y: wrapperOrigin.y + y, width: referenceSize.width, height: panelToolbarSize)
    }

    /// The list in the panel: `(0, 0, panel width, 180)`.
    public static func portraitListFrame(panelWidth: CGFloat) -> CGRect {
        return CGRect(x: 0.0, y: 0.0, width: panelWidth, height: toolsPanelSize)
    }

    /// The HUD's area: under the top safe inset, above the panel and toolbar (`h − 229`, the bottom inset not taken).
    public static func portraitHUDFrame(referenceSize: CGSize, safeTop: CGFloat) -> CGRect {
        return CGRect(x: 0.0, y: safeTop, width: referenceSize.width, height: referenceSize.height - (toolsPanelSize + editorToolbarSize))
    }

    /// The photo: the rotated crop size fitted (TGScaleToSize) into the container over a 115 panel, or into the whole
    /// view while previewed, centred.
    public static func portraitPreviewFrame(referenceSize: CGSize, safeInsets: (top: CGFloat, left: CGFloat, bottom: CGFloat, right: CGFloat), rotatedCropSize: CGSize, preview: Bool) -> CGRect {
        let container: CGRect
        if preview {
            container = CGRect(origin: CGPoint(), size: referenceSize)
        } else {
            container = TlkAvatarCropRules.portraitContainerFrame(parentSize: referenceSize, safeInsets: safeInsets, panelSize: editorPanelSize)
        }
        let fitted = TlkAvatarCropRules.scaleToSize(rotatedCropSize, maxSize: container.size)
        return CGRect(x: container.origin.x + (container.width - fitted.width) / 2.0, y: container.origin.y + (container.height - fitted.height) / 2.0, width: fitted.width, height: fitted.height)
    }

    // MARK: - The photo's gestures (TGPhotoEditorPreviewView.m:53-60, :214-255)

    /// A long press of 0.175 s is the «Original» hold; a tap (waiting for the press to fail) toggles the preview.
    public static let previewPressMinimumDuration: TimeInterval = 0.175

    // MARK: - Animations

    /// TGPhotoEditorCollectionView `setCellsHidden:excludeCell:animated:` (:188-200): while a row is dragged the other
    /// rows go at once, back in 0.15 s.
    public static let listCellsShow = Animation(duration: 0.15, delay: 0.0, keyboardCurve: false)
    /// TGPhotoEditorPreviewView `performTransitionInWithCompletion:` (:150-162): the rendered image fades in over 0.15 s
    /// once the tab has appeared; a delayed screen image cross-fades over 0.3 s (:169-192); to the crop tab the rendered
    /// image fades out over 0.2 s (:199-212).
    public static let previewImageFadeIn = Animation(duration: 0.15, delay: 0.0, keyboardCurve: false)
    public static let previewDelayedImageFade = Animation(duration: 0.3, delay: 0.0, keyboardCurve: false)
    public static let previewToCropFade = Animation(duration: 0.2, delay: 0.0, keyboardCurve: false)

    /// A UIView animation as the stock wrote it: duration, delay and whether `options:7 << 16` (the keyboard curve)
    /// was passed; `false` = the default ease-in-out of a plain `animateWithDuration:`.
    public struct Animation: Equatable, Sendable {
        public let duration: TimeInterval
        public let delay: TimeInterval
        public let keyboardCurve: Bool

        public init(duration: TimeInterval, delay: TimeInterval, keyboardCurve: Bool) {
            self.duration = duration
            self.delay = delay
            self.keyboardCurve = keyboardCurve
        }
    }

    /// `-transitionIn` (:347-391): the panel fades in over 0.3 s and slides back from 2/3 of its size over 0.3 s on
    /// curve 7 (down in portrait, sideways in landscape); deferred until the panel has a height.
    public static let transitionInFade = Animation(duration: 0.3, delay: 0.0, keyboardCurve: false)
    public static let transitionInSlide = Animation(duration: 0.3, delay: 0.0, keyboardCurve: true)
    /// `-transitionOutSwitching:completion:` (:393-447): the slide out on curve 7 over 0.3 s; the panel, list and a
    /// tool's area fade out over 0.2 s, the completion after the fade.
    public static let transitionOutSlide = Animation(duration: 0.3, delay: 0.0, keyboardCurve: true)
    public static let transitionOutFade = Animation(duration: 0.2, delay: 0.0, keyboardCurve: false)
    /// `-prepareForCustomTransitionOut` (:540-548): the preview hides, the panels fade out over 0.3 s.
    public static let customTransitionOutFade = Animation(duration: 0.3, delay: 0.0, keyboardCurve: false)

    /// The slide distance: `size / 3.0f * 2.0f` in single precision.
    public static func transitionSlideOffset(panelSize: CGFloat) -> CGFloat {
        return CGFloat(Float(panelSize) / 3.0 * 2.0)
    }

    /// `-setPanelHidden:animated:` (:314-332): the list's background goes at once as a drag starts, back in 0.15 s.
    public static let panelShow = Animation(duration: 0.15, delay: 0.0, keyboardCurve: false)

    /// `-setActiveTool:` (:574-716): the previous tool's views fade out in 0.2 s and are removed; back to the list —
    /// it fades in over 0.25 s; to a tool — its views fade in over 0.25 s while the list fades out (0.25 and 0.2, the
    /// list's touches off when the 0.2 one finishes); the layout follows in 0.25 s on curve 7.
    public static let toolViewsFadeOut = Animation(duration: 0.2, delay: 0.0, keyboardCurve: false)
    public static let listFadeIn = Animation(duration: 0.25, delay: 0.0, keyboardCurve: false)
    public static let toolViewsFadeIn = Animation(duration: 0.25, delay: 0.0, keyboardCurve: false)
    public static let listFadeOut = Animation(duration: 0.2, delay: 0.0, keyboardCurve: false)
    public static let toolLayout = Animation(duration: 0.25, delay: 0.0, keyboardCurve: true)

    /// `-setPreview:animated:` (:983-1001): a tap on the photo toggles the full-screen preview — layout over 0.2 s on
    /// curve 7, the panels' alpha over 0.2 s, the editor's toolbar hidden with it.
    public static let previewLayout = Animation(duration: 0.2, delay: 0.0, keyboardCurve: true)
    public static let previewFade = Animation(duration: 0.2, delay: 0.0, keyboardCurve: false)

    // MARK: - Tabs (:1046-1131)

    /// `-availableTabs` for a photo outside the wallpaper intent (the avatar): tools, tint, blur, curves.
    public static func availableTabs(forVideo: Bool) -> [Tab] {
        if forVideo {
            return [.tools, .tint, .curves]
        }
        return [.tools, .tint, .blur, .curves]
    }

    /// `-toolForTab:`: the list for Tools, the tool of the same kind for tint/blur/curves.
    public static func tool(for tab: Tab) -> Tool? {
        switch tab {
        case .blur:
            return .blur
        case .curves:
            return .curves
        case .tint:
            return .tint
        default:
            return nil
        }
    }

    /// `-highlightedTabs`: Tools when any simple tool has a value string; tint/blur/curves when theirs has one.
    /// `hasValue` answers the tool's `stringValue != nil`.
    public static func highlightedTabs(tools: [Tool], hasValue: (Tool) -> Bool) -> [Tab] {
        var hasSimpleValue = false
        var hasBlur = false
        var hasCurves = false
        var hasTint = false
        for tool in tools {
            if TlkAvatarToolsRules.isSimple(tool) {
                if hasValue(tool) {
                    hasSimpleValue = true
                }
            } else if tool == .blur && hasValue(tool) {
                hasBlur = true
            } else if tool == .curves && hasValue(tool) {
                hasCurves = true
            } else if tool == .tint && hasValue(tool) {
                hasTint = true
            }
        }
        var tabs: [Tab] = []
        if hasSimpleValue {
            tabs.append(.tools)
        }
        if hasBlur {
            tabs.append(.blur)
        }
        if hasCurves {
            tabs.append(.curves)
        }
        if hasTint {
            tabs.append(.tint)
        }
        return tabs
    }

    // MARK: - HUD (:85-98, :167-216, :334-343)

    public enum HUDAction: Equatable, Sendable {
        case hide
        /// Title and `stringValue:true` (0.00 for zero).
        case showValue
        case none
    }

    /// The list's change block: an animated change (double-tap reset) hides the HUD, a simple tool's change shows
    /// its title and value; the photo is re-rendered either way.
    public static func hudAfterChange(animated: Bool, tool: Tool) -> HUDAction {
        if animated {
            return .hide
        }
        if TlkAvatarToolsRules.isSimple(tool) {
            return .showValue
        }
        return .none
    }

    /// Touch down on the photo: the HUD says «PhotoEditor.Original» and the photo renders with every tool off
    /// (`disableAll`); touch up hides the HUD and renders again. A drag's end also hides the HUD and brings the
    /// panel's background back.
    public static let originalHUDKey = tlkLit("b7j3a7oys7batw4v2sepe7l2r7lgsn2v")

    // MARK: - The result with tools (TGPhotoEditorController.m:1003-1098, TGPhotoEditorUtils.m:125-203)

    /// With tools applied the cropped photo waits 0.3 s on the editor's queue before PGPhotoEditor renders it
    /// (`[[SSignal complete] delay:0.3 onQueue:queue] then:imageRenderSignal`).
    public static let resultRenderDelay: TimeInterval = 0.3

    /// The rendered result is fitted into 2560×2560 (TGPhotoEditorFitImage → TGFitSize, `TGPhotoEditorResultImageMaxSize`).
    public static func resultFittedSize(imageSize: CGSize) -> CGSize {
        let side = TlkAvatarCropRules.resultMaxSide
        return TlkAvatarCropRules.fitSize(imageSize, maxSize: CGSize(width: side, height: side))
    }

    /// TGPhotoLanczosResize: vImage's high-quality (Lanczos) scaling, plain scaling for an image longer than 4200.
    public static let lanczosMaximumSide: CGFloat = 4200.0
    public static func resultResizeHighQuality(imageSize: CGSize) -> Bool {
        return !(max(imageSize.width, imageSize.height) > lanczosMaximumSide)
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
