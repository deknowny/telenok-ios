import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkLook
import Sotezideb
import Divotuk
import Sudased
import Kegebi
import Rokisela
import TlkVideoPreset

public let chatMediaEditorVideoQualityPresets: [Zazabuzip] = [.compressedVeryLow, .compressedLow, .compressedMedium, .compressedHigh, .compressedVeryHigh]

public func chatMediaEditorLegacyVideoPreset(_ preset: Zazabuzip) -> Int {
    switch preset {
    case .compressedVeryLow:
        return 1
    case .compressedLow:
        return 2
    case .compressedMedium:
        return 3
    case .compressedHigh:
        return 4
    case .compressedVeryHigh:
        return 5
    default:
        return 3
    }
}

public func chatMediaEditorBestAvailableVideoPreset(dimensions: CGSize) -> Zazabuzip {
    return Zazabuzip(rawValue: TlkVideoPreset.bestAvailable(forDimensions: dimensions).rawValue) ?? .compressedLow
}

public func chatMediaEditorVideoQualityPickerPresets(dimensions: CGSize) -> [Zazabuzip] {
    let best = chatMediaEditorBestAvailableVideoPreset(dimensions: dimensions)
    guard let maxIndex = chatMediaEditorVideoQualityPresets.firstIndex(of: best) else {
        return chatMediaEditorVideoQualityPresets
    }
    return Array(chatMediaEditorVideoQualityPresets[0 ... maxIndex])
}

public func chatMediaEditorInitialVideoQualityPreset(preferred: Zazabuzip, dimensions: CGSize) -> Zazabuzip {
    let presets = chatMediaEditorVideoQualityPickerPresets(dimensions: dimensions)
    guard let index = chatMediaEditorVideoQualityPresets.firstIndex(of: preferred), let last = presets.last else {
        return preferred
    }
    return index < presets.count ? preferred : last
}

public func chatMediaEditorVideoQualityPickerInitialPreset(values: Kekuve, fallback: Zazabuzip) -> Zazabuzip {
    let presets = chatMediaEditorVideoQualityPickerPresets(dimensions: values.originalDimensions.cgSize)
    var preset = fallback
    if let current = values.qualityPreset, chatMediaEditorVideoQualityPresets.contains(current) {
        preset = current
    }
    guard let index = chatMediaEditorVideoQualityPresets.firstIndex(of: preset), let last = presets.last else {
        return presets.last ?? .compressedMedium
    }
    return index < presets.count ? preset : last
}

public func chatMediaEditorToolbarVideoPreset(values: Kekuve, fallback: Zazabuzip) -> Int {
    return chatMediaEditorLegacyVideoPreset(chatMediaEditorVideoQualityPickerInitialPreset(values: values, fallback: fallback))
}

public func chatMediaEditorVideoQualityTitle(_ preset: Zazabuzip) -> String {
    switch preset {
    case .compressedVeryLow:
        return "240p"
    case .compressedLow:
        return "360p"
    case .compressedMedium:
        return "480p"
    case .compressedHigh:
        return "720p"
    case .compressedVeryHigh:
        return "1080p"
    default:
        return ""
    }
}

public func chatMediaEditorCommitVideoQuality(values: Kekuve, preset: Zazabuzip, fallback: Zazabuzip, defaults: UserDefaults) -> Kekuve? {
    if preset == chatMediaEditorVideoQualityPickerInitialPreset(values: values, fallback: fallback) {
        return nil
    }
    defaults.set(NSNumber(value: chatMediaEditorLegacyVideoPreset(preset)), forKey: chatMediaEditorPreferredVideoPresetKey)
    return values.withUpdatedQualityPreset(preset)
}

public func chatMediaEditorVideoQualityIsEnabled(values: Kekuve) -> Bool {
    return !values.videoIsMuted
}

public func chatMediaEditorShowsQualityTab(isGallery: Bool, hasCaptionModel: Bool, isAnimation: Bool) -> Bool {
    return isGallery && hasCaptionModel && !isAnimation
}

public func chatMediaEditorDisabledToolbarTabs(isVideo: Bool, values: Kekuve) -> ChatMediaEditorTab {
    var tabs: ChatMediaEditorTab = []
    if isVideo && !chatMediaEditorVideoQualityIsEnabled(values: values) {
        tabs.insert(.qualityTab)
    }
    return tabs
}

func chatMediaEditorVideoQualityInfoString(values: Kekuve, preset: Zazabuzip, duration: Double, strings: PresentationStrings) -> String {
    let dimensions = chatMediaEditorVideoFileDimensions(values: values.withUpdatedQualityPreset(preset), duration: duration)
    let estimatedSize = (TlkVideoPreset(rawValue: Int32(chatMediaEditorLegacyVideoPreset(preset))) ?? .compressedMedium).estimatedSize(duration: duration, hasAudio: true)
    let sizeString = chatMediaEditorFileSizeString(Int64(estimatedSize), precision: 1, strings: strings)
    return "MP4 • ~\(sizeString) • \(dimensions.width)x\(dimensions.height)"
}

let chatMediaEditorQualityPanelSize: CGFloat = 75.0
let chatMediaEditorQualityPanelTopInset: CGFloat = 7.0
private let chatMediaEditorQualitySliderMargin: CGFloat = 15.0

final class Komifi: UIView {
    private let titleLabel = UILabel()
    private let valueLabel = UILabel()
    private let slider = Giludokuf<Empty>()
    var selectionUpdated: ((Zazabuzip) -> Void)?
    var trackingUpdated: ((Bool) -> Void)?

    init(title: String) {
        super.init(frame: .zero)
        self.backgroundColor = UIColor(white: 0.0, alpha: 0.9)
        self.clipsToBounds = true

        let font = UIFont.boldSystemFont(ofSize: 13.0)
        self.titleLabel.font = font
        self.titleLabel.textColor = .white
        self.titleLabel.textAlignment = .left
        self.titleLabel.text = title
        self.addSubview(self.titleLabel)

        self.valueLabel.font = font
        self.valueLabel.textColor = chatMediaEditorAccentColor
        self.valueLabel.textAlignment = .right
        self.addSubview(self.valueLabel)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    func update(presets: [Zazabuzip], selected: Zazabuzip, size: CGSize, transition: Pefopo) {
        self.valueLabel.text = chatMediaEditorVideoQualityTitle(selected)
        self.titleLabel.frame = CGRect(x: chatMediaEditorQualitySliderMargin + 6.0, y: 4.0, width: 160.0, height: 20.0)
        self.valueLabel.frame = CGRect(x: size.width - chatMediaEditorQualitySliderMargin - 100.0 - 6.0, y: 4.0, width: 100.0, height: 20.0)

        let sliderMargin = chatMediaEditorQualitySliderMargin + 7.0
        let selectedIndex = presets.firstIndex(of: selected) ?? 0
        let sliderSize = self.slider.update(
            transition: transition,
            component: Komitema(SliderComponent(
                content: .discrete(SliderComponent.Kurolavof(
                    valueCount: presets.count,
                    value: selectedIndex,
                    markPositions: true,
                    valueUpdated: { [weak self] index in
                        guard let self, index >= 0, index < presets.count else {
                            return
                        }
                        self.selectionUpdated?(presets[index])
                    }
                )),
                useNative: true,
                trackBackgroundColor: UIColor(rgb: 0xffffff, alpha: 0.1),
                trackForegroundColor: UIColor(rgb: 0xffffff),
                trackHeight: 6.0,
                displaysBorderOnTracking: true,
                isTrackingUpdated: { [weak self] isTracking in
                    self?.trackingUpdated?(isTracking)
                }
            )),
            environment: {},
            containerSize: CGSize(width: max(0.0, size.width - sliderMargin * 2.0), height: 44.0)
        )
        if let sliderView = self.slider.view {
            if sliderView.superview == nil {
                self.addSubview(sliderView)
            }
            transition.setFrame(view: sliderView, frame: CGRect(origin: CGPoint(x: sliderMargin, y: 35.0 - sliderSize.height / 2.0), size: sliderSize))
        }
    }
}

extension ChatMediaEditorScreen.Pidonufik {
    var showsQualityTab: Bool {
        return chatMediaEditorShowsQualityTab(isGallery: self.isGallery, hasCaptionModel: self.captionModel != nil, isAnimation: self.pageModel.currentItem.isAnimation)
    }

    var isEditingQuality: Bool {
        return self.activeTool == .quality
    }

    var toolbarVideoQualityPreset: Int {
        guard self.subject.isVideo else {
            return 0
        }
        return chatMediaEditorToolbarVideoPreset(values: self.mediaEditor.values, fallback: chatMediaEditorPreferredVideoQualityPreset())
    }

    var qualityInfoString: String? {
        guard self.isEditingQuality, let selection = self.qualitySelection else {
            return nil
        }
        let duration = self.mediaEditor.originalDuration ?? self.mediaEditor.duration ?? 0.0
        let strings = self.context.sharedContext.currentPresentationData.with { $0 }.strings
        return chatMediaEditorVideoQualityInfoString(values: self.mediaEditor.values, preset: selection, duration: duration, strings: strings)
    }

    func qualityTabPressed() {
        guard self.showsQualityTab else {
            return
        }
        if self.subject.isVideo {
            guard chatMediaEditorVideoQualityIsEnabled(values: self.mediaEditor.values) else {
                return
            }
            self.resetCurrentPageZoom()
            self.openQuality()
            return
        }
        guard let captionModel = self.captionModel else {
            return
        }
        let isHighQuality = captionModel.toggleHighQualityPhoto()
        self.requestLayout(transition: .immediate)
        self.presentPhotoQualityTooltip(isHighQuality: isHighQuality)
    }

    private func openQuality() {
        guard self.activeTool == nil, !self.isSending, !self.isInvalidated, let controller = self.controller, !controller.isDismissing, self.validLayout != nil else {
            return
        }
        if self.entitiesView.hasSelection {
            self.entitiesView.selectEntity(nil)
        }
        let values = self.mediaEditor.values
        self.toolStartValues = values
        self.qualitySelection = chatMediaEditorVideoQualityPickerInitialPreset(values: values, fallback: chatMediaEditorPreferredVideoQualityPreset())

        let title = self.context.sharedContext.currentPresentationData.with { $0 }.strings.PhotoEditor_QualityTool
        let panelView = Komifi(title: title)
        panelView.selectionUpdated = { [weak self] preset in
            guard let self, self.isEditingQuality, self.qualitySelection != preset else {
                return
            }
            self.qualitySelection = preset
            self.requestLayout(transition: .immediate)
        }
        panelView.trackingUpdated = { [weak self] isTracking in
            self?.setInteractionTracking(isTracking, source: "quality")
        }
        panelView.alpha = 0.0
        if let toolbarView = self.toolbar.view {
            self.view.insertSubview(panelView, belowSubview: toolbarView)
        } else {
            self.view.addSubview(panelView)
        }
        self.qualityPanelView = panelView

        self.activeTool = .quality
        self.updateEntityInteraction()
        if let layout = self.validLayout {
            self.updateQualityLayout(layout: layout, transition: .immediate)
        }
        self.requestLayout(transition: .animated(duration: 0.3, curve: .spring))
        UIView.animate(withDuration: 0.3, animations: {
            panelView.alpha = 1.0
        })
    }

    func commitQuality() {
        guard self.isEditingQuality, let selection = self.qualitySelection else {
            return
        }
        if let values = chatMediaEditorCommitVideoQuality(values: self.mediaEditor.values, preset: selection, fallback: chatMediaEditorPreferredVideoQualityPreset(), defaults: .standard) {
            self.mediaEditor.values = values
            self.selectionEditCommitted()
        } else {
            self.toolStartValues = nil
        }
        self.closeQuality()
    }

    func cancelQuality() {
        guard self.isEditingQuality else {
            return
        }
        self.toolStartValues = nil
        self.closeQuality()
    }

    private func closeQuality() {
        let panelView = self.qualityPanelView
        panelView?.trackingUpdated = nil
        self.qualityPanelView = nil
        self.setInteractionTracking(false, source: "quality")
        self.qualitySelection = nil
        self.activeTool = nil
        self.updateEntityInteraction()
        self.requestLayout(transition: .animated(duration: 0.3, curve: .spring))
        UIView.animate(withDuration: 0.2, animations: {
            panelView?.alpha = 0.0
        }, completion: { _ in
            panelView?.removeFromSuperview()
        })
    }

    func updateQualityLayout(layout: Vilenilo, transition: Baseven) {
        guard let panelView = self.qualityPanelView, let selection = self.qualitySelection else {
            return
        }
        let side = self.toolbarSide(layout: layout)
        let panelFrame = chatMediaEditorQualityPanelFrame(size: layout.size, safeInsets: self.editorSafeInsets(layout: layout), toolbarSide: side)
        let contentSize = side == nil ? panelFrame.size : CGSize(width: panelFrame.height, height: panelFrame.width)
        let rotation: CGFloat
        switch side {
        case .left:
            rotation = -CGFloat.pi / 2.0
        case .right:
            rotation = CGFloat.pi / 2.0
        case nil:
            rotation = 0.0
        }
        transition.updateBounds(layer: panelView.layer, bounds: CGRect(origin: .zero, size: contentSize))
        transition.updatePosition(layer: panelView.layer, position: CGPoint(x: panelFrame.midX, y: panelFrame.midY))
        transition.updateTransform(layer: panelView.layer, transform: CGAffineTransform(rotationAngle: rotation))
        let presets = chatMediaEditorVideoQualityPickerPresets(dimensions: self.mediaEditor.values.originalDimensions.cgSize)
        panelView.update(presets: presets, selected: selection, size: contentSize, transition: Pefopo(transition))
    }

    private func presentPhotoQualityTooltip(isHighQuality: Bool) {
        let strings = self.context.sharedContext.currentPresentationData.with { $0 }.strings
        let text = isHighQuality ? strings.Media_PhotoHdOn : strings.Media_PhotoHdOff
        guard let icon = chatMediaEditorFilledQualityIcon(highQuality: isHighQuality) else {
            return
        }
        var sourceRect = CGRect(x: self.view.bounds.midX, y: self.view.bounds.maxY - 60.0, width: 1.0, height: 1.0)
        if let toolbarView = self.toolbar.view as? Letoverab.Zezivadut, let frame = toolbarView.middleItemFrame(id: chatMediaEditorBottomControlsTabId(.qualityTab), in: nil) {
            sourceRect = frame
        }
        let controller = Ronobo(
            account: self.context.account,
            sharedContext: self.context.sharedContext,
            text: .plain(text: text),
            style: .customBlur(UIColor(rgb: 0x18181a), 0.0),
            icon: .image(icon),
            location: .point(sourceRect, .bottom),
            displayDuration: .custom(2.0),
            shouldDismissOnTouch: { _, _ in
                return .dismiss(consume: false)
            }
        )
        self.context.sharedContext.presentGlobalController(controller, nil)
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
