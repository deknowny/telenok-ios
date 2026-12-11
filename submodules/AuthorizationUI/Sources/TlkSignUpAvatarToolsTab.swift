import Foundation
import UIKit
import TlkLook
import TlkLens

/// The avatar editor's Tools tab: TGPhotoToolsController as the sign-up avatar editor shows it, in our UIKit code
/// (telenok-main 4586e98de3, submodules/LegacyComponents/Sources/TGPhotoToolsController.m,
/// TGPhotoEditorCollectionView.m, TGPhotoToolCell.m, TGPhotoEditorPreviewView.m). The cropped photo over a black 0.9
/// panel with the slider rows (TlkSignUpAvatarToolRowView), the HUD above (TlkSignUpAvatarHUDView); a 0.175 s hold on
/// the photo shows «Original» with every tool off, a tap toggles the full-screen preview (the editor's toolbar hides).
/// Portrait only, as the editor (TlkSignUpAvatarEditorController). Numbers: TlkAvatarToolsScreenRules (host tests).
final class TlkSignUpAvatarToolsTabView: UIView {
    typealias Rules = TlkAvatarToolsScreenRules
    typealias Tool = TlkAvatarToolsRules.Tool

    /// `_simpleTools`: the listed simple tools (no skin without faces, TGPhotoToolsController.m:146-164).
    let simpleTools: [Tool]
    private let strings: PresentationStrings

    private(set) var values: TlkSignUpAvatarToolValues
    /// After every change (the editor re-lights its Tools tab and keeps the values for the result).
    var valuesChanged: ((TlkSignUpAvatarToolValues) -> Void)?
    /// `setToolbarHidden:animated:` on the editor (TGPhotoToolsController.m:995).
    var setToolbarHidden: ((Bool, Bool) -> Void)?
    /// PGPhotoEditor's additional output (`_fullPreviewView`): every processed frame of the whole photo, before the
    /// crop (PGPhotoEditor.m:436-447), for the crop tab.
    var fullFrameRendered: ((CGImage) -> Void)?

    private let previewView = TlkSignUpAvatarToolsPreviewView(frame: CGRect())
    private let wrapperView = TlkSignUpAvatarSparseView(frame: CGRect())
    private let panelView = UIView()
    private let panelBackgroundView = UIView()
    private let listView: UICollectionView
    private let listLayout = UICollectionViewFlowLayout()
    private let hudView = TlkSignUpAvatarHUDView(frame: CGRect())
    /// `_portraitToolControlView`: the tint, blur or curves panel while its sub-tab is on.
    private var toolPanelView: UIView?
    /// `_toolAreaView`: the curve or the blur's focus over the photo while the Curves or Blur sub-tab is on.
    private var toolAreaView: TlkSignUpAvatarToolAreaView?
    /// PGPhotoEditor's `_currentHistogram`: the last rendered photo's histogram (`histogramSignal`).
    private var currentHistogram: TlkAvatarCurvesRules.HistogramCounts?
    /// `_currentTab`: the sub-tab on (Tools = the list).
    private(set) var currentSubTab: TlkAvatarEditorToolbarRules.Tab = .tools

    private let renderer = TlkSignUpAvatarToolsRenderer()
    private let renderQueue = DispatchQueue(label: "me.telenok.signup-avatar-tools", qos: .userInitiated)
    /// PGPhotoEditor's input for avatar creation: the whole photo, uncropped and unturned (`cropOnLast`).
    private var sourceImage: CGImage?
    /// `normalizedCropRect:` of the editor's crop — the crop filter after the tools.
    private var normalizedCropRect = CGRect(x: 0.0, y: 0.0, width: 1.0, height: 1.0)
    /// `_toolComposer.imageSize = _cropRect.size`.
    private var composerImageSize = CGSize(width: 1.0, height: 1.0)
    private var renderGeneration = 0
    private var disableAll = false

    private var rotatedCropSize = CGSize(width: 1.0, height: 1.0)
    private var cropOrientation: TlkAvatarCropRules.Orientation = .up
    private var cropMirrored = false
    private var preview = false
    private var dismissing = false
    private var scheduledTransitionIn = false
    private(set) var appeared = false

    init(strings: PresentationStrings, values: TlkSignUpAvatarToolValues, hasFaces: Bool) {
        self.strings = strings
        self.values = values
        self.simpleTools = TlkAvatarToolsRules.simpleTools(hasFaces: hasFaces)
        self.listLayout.minimumLineSpacing = Rules.listLineSpacing
        self.listLayout.scrollDirection = .vertical
        self.listView = TlkSignUpAvatarToolsListView(frame: CGRect(), collectionViewLayout: self.listLayout)
        super.init(frame: CGRect())

        // `loadView` (TGPhotoToolsController.m:188-223): the photo under everything, hidden until the tab appeared.
        self.previewView.isHidden = true
        self.previewView.touchedDown = { [weak self] in
            guard let self else {
                return
            }
            self.hudView.setText(self.strings.PhotoEditor_Original)
            self.disableAll = true
            self.render()
        }
        self.previewView.touchedUp = { [weak self] in
            guard let self else {
                return
            }
            self.hudView.setText(nil)
            self.disableAll = false
            self.render()
        }
        self.previewView.tapped = { [weak self] in
            guard let self else {
                return
            }
            self.setPreview(!self.preview, animated: true)
        }
        self.previewView.interactionEnded = { [weak self] in
            self?.interactionEnded()
        }
        self.addSubview(self.previewView)

        self.addSubview(self.wrapperView)

        // `_portraitToolsWrapperView` (:232-240), alpha 0 until `transitionIn`.
        self.panelView.alpha = 0.0
        self.wrapperView.addSubview(self.panelView)
        self.panelBackgroundView.backgroundColor = UIColor(white: 0.0, alpha: Rules.panelBackgroundAlpha)
        self.panelBackgroundView.isUserInteractionEnabled = false
        self.panelBackgroundView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        self.panelView.addSubview(self.panelBackgroundView)

        // `_portraitCollectionView` (:266-274).
        let insets = Rules.portraitListInsets
        self.listView.backgroundColor = .clear
        self.listView.contentInset = UIEdgeInsets(top: insets.top, left: insets.left, bottom: insets.bottom, right: insets.right)
        self.listView.contentInsetAdjustmentBehavior = .never
        self.listView.showsHorizontalScrollIndicator = false
        self.listView.showsVerticalScrollIndicator = false
        self.listView.canCancelContentTouches = true
        self.listView.dataSource = self
        self.listView.delegate = self
        self.listView.register(TlkSignUpAvatarToolCell.self, forCellWithReuseIdentifier: TlkSignUpAvatarToolCell.reuseIdentifier)
        self.panelView.addSubview(self.listView)

        self.addSubview(self.hudView)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    // MARK: - Content

    /// PGPhotoEditor for avatar creation (`cropOnLast`, TlkAvatarCropLastRules): the whole photo the tools process,
    /// the crop applied after them (normalized), the composer's image size (the crop rect's), the cropped photo as the
    /// snapshot, the size after rotation, the orientation and mirror that `updatePreviewView` applies as the view's
    /// transform (:1015-1020).
    func setCrop(image: CGImage?, normalizedCropRect: CGRect, composerImageSize: CGSize, screenImage: UIImage?, rotatedCropSize: CGSize, orientation: TlkAvatarCropRules.Orientation, mirrored: Bool) {
        self.sourceImage = image
        self.normalizedCropRect = normalizedCropRect
        self.composerImageSize = composerImageSize
        self.rotatedCropSize = rotatedCropSize
        self.cropOrientation = orientation
        self.cropMirrored = mirrored
        self.previewView.setSnapshotImage(screenImage)
        self.setNeedsLayout()
        self.render()
    }

    /// `processAnimated:` — the photo through the tools (all off while «Original» is held); the newest wins. Animated
    /// (a blur type button): a snapshot of the photo over it fades once the frame is drawn (PGPhotoEditor.m:340-363).
    private func render(animated: Bool = false) {
        guard let renderer = self.renderer, let source = self.sourceImage else {
            return
        }
        let fadeView = animated ? self.previewView.prepareTransitionFade() : nil
        self.renderGeneration += 1
        let generation = self.renderGeneration
        let values = self.disableAll ? TlkSignUpAvatarToolValues() : self.values
        let normalizedCropRect = self.normalizedCropRect
        let composerImageSize = self.composerImageSize
        self.renderQueue.async { [weak self] in
            // The tools over the whole photo, then the crop filter (`cropOnLast`, PGPhotoEditor.m:396-460).
            let full = renderer.render(source, values: values, imageSize: composerImageSize)
            let result = full.flatMap { full -> CGImage? in
                let rect = TlkAvatarCropLastRules.cropPixelRect(normalizedCropRect: normalizedCropRect, textureSize: CGSize(width: full.width, height: full.height))
                return full.cropping(to: rect)
            }
            // PGPhotoHistogramGenerator on the final filter, before the crop: every processed frame of the whole photo.
            let histogram = full.flatMap { TlkSignUpAvatarCurvesHistogram.counts($0) }
            DispatchQueue.main.async {
                guard let self else {
                    return
                }
                self.previewView.performTransitionFade(fadeView)
                guard generation == self.renderGeneration, let result, let full else {
                    return
                }
                self.fullFrameRendered?(full)
                self.previewView.setRenderedImage(UIImage(cgImage: result))
                if let histogram {
                    self.currentHistogram = histogram
                    (self.toolPanelView as? TlkSignUpAvatarCurvesPanelView)?.setHistogram(histogram)
                }
            }
        }
    }

    // MARK: - Changes (:85-98, :166-186, :334-343)

    private func changed(tool: Tool, value: Int, animated: Bool) {
        self.values.numbers[tool] = CGFloat(value)
        self.render()
        switch Rules.hudAfterChange(animated: animated, tool: tool) {
        case .hide:
            self.hudView.setText(nil)
        case .showValue:
            let string = TlkAvatarToolsRules.stringValue(CGFloat(value), maximumValue: TlkAvatarToolsRules.maximumValue(tool), includeZero: true)
            self.hudView.setTitle(self.title(tool), value: string)
        case .none:
            break
        }
        self.valuesChanged?(self.values)
    }

    private func interactionBegan(row: TlkSignUpAvatarToolCell) {
        // `setPanelHidden:true animated:false` and the other rows hidden at once.
        self.setPanelHidden(true, animated: false)
        self.setCellsHidden(true, exclude: row, animated: false)
    }

    private func rowInteractionEnded(row: TlkSignUpAvatarToolCell) {
        self.interactionEnded()
        self.setCellsHidden(false, exclude: row, animated: true)
    }

    fileprivate func interactionEnded() {
        self.setPanelHidden(false, animated: true)
        self.hudView.setText(nil)
    }

    private func setPanelHidden(_ hidden: Bool, animated: Bool) {
        let alpha: CGFloat = hidden ? 0.0 : 1.0
        if animated {
            UIView.animate(withDuration: Rules.panelShow.duration, animations: {
                self.panelBackgroundView.alpha = alpha
            })
        } else {
            self.panelBackgroundView.alpha = alpha
        }
    }

    private func setCellsHidden(_ hidden: Bool, exclude: UICollectionViewCell, animated: Bool) {
        let apply = {
            for cell in self.listView.visibleCells {
                cell.alpha = (cell === exclude || !hidden) ? 1.0 : 0.0
            }
        }
        if animated {
            UIView.animate(withDuration: Rules.listCellsShow.duration, animations: apply)
        } else {
            apply()
        }
    }

    fileprivate func title(_ tool: Tool) -> String {
        let strings = self.strings
        switch tool {
        case .skin: return strings.PhotoEditor_SkinTool
        case .enhance: return strings.PhotoEditor_EnhanceTool
        case .exposure: return strings.PhotoEditor_ExposureTool
        case .contrast: return strings.PhotoEditor_ContrastTool
        case .saturation: return strings.PhotoEditor_SaturationTool
        case .warmth: return strings.PhotoEditor_WarmthTool
        case .fade: return strings.PhotoEditor_FadeTool
        case .tint: return strings.PhotoEditor_TintTool
        case .highlights: return strings.PhotoEditor_HighlightsTool
        case .shadows: return strings.PhotoEditor_ShadowsTool
        case .vignette: return strings.PhotoEditor_VignetteTool
        case .grain: return strings.PhotoEditor_GrainTool
        case .blur: return TlkAvatarToolsRules.titleKey(tool)
        case .sharpen: return strings.PhotoEditor_SharpenTool
        case .curves: return strings.PhotoEditor_CurvesTool
        }
    }

    // MARK: - Sub-tabs (:574-701 `setActiveTool:`, :1057-1084 `toolForTab:` / `handleTabAction:`)

    /// `handleTabAction:` — Tools shows the list, Tint, Blur and Curves their panels (Blur and Curves also their view
    /// over the photo). Returns whether the sub-tab changed (the editor re-lights its toolbar).
    @discardableResult
    func handleSubTab(_ tab: TlkAvatarEditorToolbarRules.Tab) -> Bool {
        if tab == self.currentSubTab {
            return false
        }
        switch tab {
        case .tools:
            self.currentSubTab = tab
            self.setActiveToolPanel(nil)
        case .tint:
            self.currentSubTab = tab
            self.setActiveToolPanel(self.makeTintPanel())
        case .blur:
            self.currentSubTab = tab
            let (panel, area) = self.makeBlurViews()
            self.setActiveToolPanel(panel, area: area)
        case .curves:
            self.currentSubTab = tab
            let (panel, area) = self.makeCurvesViews()
            self.setActiveToolPanel(panel, area: area)
        default:
            return false
        }
        return true
    }

    private func makeTintPanel() -> TlkSignUpAvatarTintPanelView {
        let panel = TlkSignUpAvatarTintPanelView(value: self.values.tint, shadowsTitle: self.strings.PhotoEditor_ShadowsTint, highlightsTitle: self.strings.PhotoEditor_HighlightsTint)
        panel.valueChanged = { [weak self] value in
            // PGTintTool's change block (explicit): an equal value (the mode alone) is not kept.
            guard let self, value != self.values.tint else {
                return
            }
            self.values.tint = value
            self.render()
            self.valuesChanged?(self.values)
        }
        panel.interactionEnded = { [weak self] in
            self?.interactionEnded()
        }
        self.styleToolPanel(panel)
        return panel
    }

    /// PGCurvesTool `itemAreaView…` / `itemControlView…` (PGCurvesTool.m:219-276) as `setActiveTool:` wires them
    /// (TGPhotoToolsController.m:617-653): each side's change is kept (no equality on PGCurvesToolValue), handed to
    /// the other side and redrawn; the panel gets the histogram (the last one at once, then each new one).
    private func makeCurvesViews() -> (TlkSignUpAvatarCurvesPanelView, TlkSignUpAvatarCurvesAreaView) {
        let strings = self.strings
        let titles: [TlkAvatarCurvesRules.CurveType: String] = [
            .luminance: strings.PhotoEditor_CurvesAll,
            .red: strings.PhotoEditor_CurvesRed,
            .green: strings.PhotoEditor_CurvesGreen,
            .blue: strings.PhotoEditor_CurvesBlue
        ]
        let area = TlkSignUpAvatarCurvesAreaView(value: self.values.curves)
        let panel = TlkSignUpAvatarCurvesPanelView(value: self.values.curves, titles: titles)
        area.valueChanged = { [weak self, weak panel] value in
            guard let self else {
                return
            }
            panel?.setValue(value)
            self.values.curves = value
            self.render()
            self.valuesChanged?(self.values)
        }
        area.interactionEnded = { [weak self] in
            self?.interactionEnded()
        }
        panel.valueChanged = { [weak self, weak area] value in
            guard let self else {
                return
            }
            area?.setValue(value)
            self.values.curves = value
            self.render()
            self.valuesChanged?(self.values)
        }
        self.styleToolPanel(panel)
        panel.setHistogram(self.currentHistogram)
        return (panel, area)
    }

    /// PGBlurTool `itemAreaView…` / `itemControlView…` (PGBlurTool.m:100-154) as `setActiveTool:` wires them
    /// (TGPhotoToolsController.m:617-653): a value equal to the kept one (`isEqual:`, intensity included) is dropped;
    /// otherwise kept, handed to the other side and rendered — animated for a type button, not for the area.
    private func makeBlurViews() -> (TlkSignUpAvatarBlurPanelView, TlkSignUpAvatarBlurAreaView) {
        let strings = self.strings
        let titles: [TlkAvatarBlurRules.BlurType: String] = [
            .none: strings.PhotoEditor_BlurToolOff,
            .radial: strings.PhotoEditor_BlurToolRadial,
            .linear: strings.PhotoEditor_BlurToolLinear
        ]
        let area = TlkSignUpAvatarBlurAreaView(value: self.values.blur)
        let panel = TlkSignUpAvatarBlurPanelView(value: self.values.blur, title: strings.PhotoEditor_TiltShift, buttonTitles: titles)
        area.valueChanged = { [weak self, weak panel] value in
            guard let self, value != self.values.blur else {
                return
            }
            self.values.blur = value
            panel?.setValue(value)
            self.render()
            self.valuesChanged?(self.values)
        }
        area.interactionEnded = { [weak self] in
            self?.interactionEnded()
        }
        panel.valueChanged = { [weak self, weak area] value in
            guard let self, value != self.values.blur else {
                return
            }
            self.values.blur = value
            area?.setValue(value)
            self.render(animated: true)
            self.valuesChanged?(self.values)
        }
        self.styleToolPanel(panel)
        return (panel, area)
    }

    /// `panelBackgroundColor` black 0.9, clipped, rasterized at the screen's scale.
    private func styleToolPanel(_ panel: UIView) {
        panel.backgroundColor = UIColor(white: 0.0, alpha: Rules.panelBackgroundAlpha)
        panel.clipsToBounds = true
        panel.layer.rasterizationScale = UIScreen.main.scale
    }

    /// `setActiveTool:`: the previous panel fades out over 0.2 s and leaves; a new one fades in over 0.25 s while
    /// the list fades out (0.25 and 0.2, touches off when the 0.2 one finishes); back to the list it fades in over
    /// 0.25 s; the layout follows over 0.25 s on curve 7.
    private func setActiveToolPanel(_ panel: UIView?, area: TlkSignUpAvatarToolAreaView? = nil) {
        let previous = self.toolPanelView
        let previousArea = self.toolAreaView
        self.toolPanelView = nil
        self.toolAreaView = nil
        UIView.animate(withDuration: Rules.toolViewsFadeOut.duration, animations: {
            previousArea?.alpha = 0.0
            previous?.alpha = 0.0
        }, completion: { _ in
            previousArea?.removeFromSuperview()
            previous?.removeFromSuperview()
        })

        if let panel {
            // The curve's or the blur's view between the photo and the panels (`insertSubview:belowSubview:_wrapperView`).
            if let area {
                self.toolAreaView = area
                self.insertSubview(area, belowSubview: self.wrapperView)
                self.updatePreviewView()
            }
            self.toolPanelView = panel
            self.panelView.addSubview(panel)
            area?.alpha = 0.0
            panel.alpha = 0.0
            UIView.animate(withDuration: Rules.toolViewsFadeIn.duration, animations: {
                area?.alpha = 1.0
                panel.alpha = 1.0
                self.listView.alpha = 0.0
            })
            UIView.animate(withDuration: Rules.listFadeOut.duration, animations: {
                self.listView.alpha = 0.0
            }, completion: { finished in
                if finished {
                    self.listView.isUserInteractionEnabled = false
                }
            })
        } else {
            self.listView.isUserInteractionEnabled = true
            UIView.animate(withDuration: Rules.listFadeIn.duration, animations: {
                self.listView.alpha = 1.0
            }, completion: { finished in
                if finished {
                    self.listView.isUserInteractionEnabled = true
                }
            })
        }

        UIView.animate(withDuration: Rules.toolLayout.duration, delay: Rules.toolLayout.delay, options: TlkSignUpAvatarToolsTabView.keyboardCurve, animations: {
            self.updateToolViews()
        }, completion: nil)
    }

    // MARK: - Transitions (:347-447, :522-548)

    /// `_finishedTransitionInWithView:` (:522-538): the photo shows, its rendered image fades in.
    func finishedTransitionIn() {
        self.appeared = true
        self.previewView.isHidden = false
        self.previewView.performTransitionIn()
    }

    /// `transitionIn` (:347-391, portrait): the panel fades in over 0.3 s and comes up from 2/3 of its height on curve 7;
    /// deferred until it has a height.
    func transitionIn() {
        if self.panelView.frame.height < CGFloat(Float.ulpOfOne) {
            self.scheduledTransitionIn = true
            return
        }
        UIView.animate(withDuration: Rules.transitionInFade.duration, animations: {
            self.panelView.alpha = 1.0
        })
        self.panelView.transform = CGAffineTransform(translationX: 0.0, y: Rules.transitionSlideOffset(panelSize: self.panelView.frame.height))
        UIView.animate(withDuration: Rules.transitionInSlide.duration, delay: Rules.transitionInSlide.delay, options: TlkSignUpAvatarToolsTabView.keyboardCurve, animations: {
            self.panelView.transform = .identity
        }, completion: nil)
    }

    /// `transitionOutSwitching:completion:` (:393-447, portrait): the gestures off, the panel slides down by 2/3 on
    /// curve 7 over 0.3 s and fades over 0.2 s; the completion after the fade.
    func transitionOut(switching: Bool, completion: (() -> Void)?) {
        if switching {
            self.dismissing = true
        }
        self.previewView.touchedUp = nil
        self.previewView.touchedDown = nil
        self.previewView.tapped = nil
        self.previewView.interactionEnded = nil
        if let toolAreaView = self.toolAreaView {
            toolAreaView.superview?.bringSubviewToFront(toolAreaView)
        }
        UIView.animate(withDuration: Rules.transitionOutSlide.duration, delay: Rules.transitionOutSlide.delay, options: TlkSignUpAvatarToolsTabView.keyboardCurve, animations: {
            self.panelView.transform = CGAffineTransform(translationX: 0.0, y: Rules.transitionSlideOffset(panelSize: self.panelView.frame.height))
        }, completion: nil)
        UIView.animate(withDuration: Rules.transitionOutFade.duration, animations: {
            self.panelView.alpha = 0.0
            self.toolAreaView?.alpha = 0.0
        }, completion: { _ in
            completion?()
        })
    }

    /// `prepareForCustomTransitionOut` (:540-548): the photo hides, the panel fades out over 0.3 s.
    func prepareForCustomTransitionOut() {
        self.previewView.isHidden = true
        UIView.animate(withDuration: Rules.customTransitionOutFade.duration, animations: {
            self.panelView.alpha = 0.0
        })
    }

    /// `transitionOutReferenceFrame` / `snapshotView`: the photo's frame and its screen-image snapshot.
    var photoFrame: CGRect {
        return self.previewView.frame
    }

    func photoSnapshotView() -> UIView? {
        return self.previewView.originalSnapshotView()
    }

    /// `prepareTransitionInWithReferenceView:…` + `animateTransitionIn` (TGPhotoEditorTabController.m:115-230) from the
    /// crop tab: the photo, still hidden (the crop tab made it transparent, TGPhotoAvatarPreviewController.m:506), goes
    /// from the crop's frame to its own in 0.3 s ease-in-out; on the end `finishedTransitionIn` and
    /// `_finishedTransitionInWithView:` show it. Frames equal → at once.
    func animateTransitionIn(fromReferenceFrame referenceFrame: CGRect, completion: @escaping () -> Void) {
        self.layoutIfNeeded()
        let targetFrame = self.previewView.frame
        let move = TlkAvatarEditorTabRules.tabMoveIn
        if !TlkAvatarEditorTabRules.switchMoveNeeded(from: referenceFrame, to: targetFrame) {
            self.finishedTransitionIn()
            completion()
            return
        }
        let targetCenter = self.previewView.center
        self.previewView.center = CGPoint(x: referenceFrame.midX, y: referenceFrame.midY)
        UIView.animate(withDuration: move.duration, delay: move.delay, options: [.curveEaseInOut, .layoutSubviews], animations: {
            self.previewView.center = targetCenter
        }, completion: { _ in
            self.finishedTransitionIn()
            completion()
        })
    }

    /// `transitionOutReferenceView` to the crop tab: the photo itself (TGPhotoEditorPreviewView), taken out of the tab
    /// with its turn and mirror; the crop tab scales it to the circle (TGPhotoEditorTabController.m:146-180, :192-199).
    func detachPhotoForTransitionOut() -> UIView {
        let view = self.previewView
        view.removeFromSuperview()
        return view
    }

    /// `options:7 << 16` — the keyboard curve.
    private static let keyboardCurve = UIView.AnimationOptions(rawValue: 7 << 16)

    // MARK: - Preview (:983-1001)

    private func setPreview(_ preview: Bool, animated: Bool) {
        if self.preview == preview {
            return
        }
        self.preview = preview
        UIView.animate(withDuration: Rules.previewLayout.duration, delay: Rules.previewLayout.delay, options: TlkSignUpAvatarToolsTabView.keyboardCurve, animations: {
            self.updateToolViews()
            self.updatePreviewView()
        }, completion: nil)
        self.setToolbarHidden?(preview, animated)
        UIView.animate(withDuration: Rules.previewFade.duration, animations: {
            self.wrapperView.alpha = preview ? 0.0 : 1.0
        })
    }

    // MARK: - Layout (:831-844, :870-981, :1003-1029)

    private var safeInsets: (top: CGFloat, left: CGFloat, bottom: CGFloat, right: CGFloat) {
        let insets = self.safeAreaInsets
        return (insets.top, insets.left, insets.bottom, insets.right)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        if !self.dismissing {
            self.updateToolViews()
        }
        self.listLayout.invalidateLayout()
        self.updatePreviewView()
        if self.scheduledTransitionIn {
            self.scheduledTransitionIn = false
            self.transitionIn()
        }
    }

    private func updateToolViews() {
        let size = self.bounds.size
        self.wrapperView.frame = CGRect(origin: CGPoint(), size: size)
        let transform = self.panelView.transform
        self.panelView.transform = .identity
        // With a tool's panel the wrapper is 115 + 49 high (`panelSize = TGPhotoEditorPanelSize`, :885-886).
        let hasToolPanel = self.toolPanelView != nil
        if let toolPanelView = self.toolPanelView {
            UIView.performWithoutAnimation {
                toolPanelView.frame = TlkAvatarTintRules.portraitToolPanelFrame(width: size.width)
            }
        }
        self.panelView.frame = TlkAvatarTintRules.portraitWrapperFrame(referenceSize: size, safeInsets: self.safeInsets, preview: self.preview, toolPanel: hasToolPanel)
        self.panelView.transform = transform
        self.panelBackgroundView.frame = self.panelView.bounds
        self.listView.frame = TlkAvatarTintRules.portraitListFrame(width: self.panelView.bounds.width, toolPanel: hasToolPanel)
        if let toolPanelView = self.toolPanelView {
            toolPanelView.frame = TlkAvatarTintRules.portraitToolPanelFrame(width: self.panelView.bounds.width)
        }
        self.hudView.frame = TlkAvatarTintRules.portraitHUDFrame(referenceSize: size, safeTop: self.safeInsets.top, toolPanel: hasToolPanel)
    }

    private func updatePreviewView() {
        if self.dismissing || self.previewView.superview !== self {
            return
        }
        // `presentedForAvatarCreation`: the photo turned by the crop's orientation and mirrored.
        var transform = CGAffineTransform(rotationAngle: TlkAvatarCropRules.rotation(for: self.cropOrientation))
        if self.cropMirrored {
            transform = transform.scaledBy(x: -1.0, y: 1.0)
        }
        self.previewView.transform = transform
        self.previewView.frame = Rules.portraitPreviewFrame(referenceSize: self.bounds.size, safeInsets: self.safeInsets, rotatedCropSize: self.rotatedCropSize, preview: self.preview)

        // The area view: the container's size centred on the photo, the photo's size as its area (:1024-1028).
        if let toolAreaView = self.toolAreaView {
            let container = self.preview ? CGRect(origin: CGPoint(), size: self.bounds.size) : TlkAvatarCropRules.portraitContainerFrame(parentSize: self.bounds.size, safeInsets: self.safeInsets, panelSize: Rules.editorPanelSize)
            let photoFrame = self.previewView.frame
            UIView.performWithoutAnimation {
                toolAreaView.frame = TlkAvatarCurvesRules.areaViewFrame(photoFrame: photoFrame, containerSize: container.size)
                toolAreaView.actualAreaSize = photoFrame.size
            }
        }
    }
}

// MARK: - The list (TGPhotoEditorCollectionView.m)

extension TlkSignUpAvatarToolsTabView: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.simpleTools.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: TlkSignUpAvatarToolCell.reuseIdentifier, for: indexPath)
        guard let toolCell = cell as? TlkSignUpAvatarToolCell else {
            return cell
        }
        cell.alpha = 1.0
        let tool = self.simpleTools[indexPath.item]
        let row = TlkSignUpAvatarToolRowView(tool: tool, title: self.title(tool), value: self.values.number(tool))
        row.valueChanged = { [weak self] value, animated in
            self?.changed(tool: tool, value: value, animated: animated)
        }
        row.interactionBegan = { [weak self, weak toolCell] in
            guard let self, let toolCell else {
                return
            }
            self.interactionBegan(row: toolCell)
        }
        row.interactionEnded = { [weak self, weak toolCell] in
            guard let self, let toolCell else {
                return
            }
            self.rowInteractionEnded(row: toolCell)
        }
        toolCell.setRow(row)
        return toolCell
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return Rules.listItemSize(listWidth: collectionView.frame.width)
    }

    func collectionView(_ collectionView: UICollectionView, shouldSelectItemAt indexPath: IndexPath) -> Bool {
        return false
    }

    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        if !decelerate {
            DispatchQueue.main.async { [weak self] in
                self?.interactionEnded()
            }
        }
    }

    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        DispatchQueue.main.async { [weak self] in
            self?.interactionEnded()
        }
    }

    func scrollViewDidEndScrollingAnimation(_ scrollView: UIScrollView) {
        scrollView.isScrollEnabled = true
    }
}

/// TGPhotoEditorCollectionView's `touchesShouldCancelInContentView:` (:48-54): a slider whose knob has not started
/// dragging lets the list scroll.
private final class TlkSignUpAvatarToolsListView: UICollectionView {
    override func touchesShouldCancel(in view: UIView) -> Bool {
        if let slider = view as? TlkSignUpAvatarSliderView, !slider.knobStartedDragging {
            return true
        }
        return super.touchesShouldCancel(in: view)
    }
}

/// TGPhotoToolCell (TGPhotoToolCell.m): the row fills the cell; no selection or highlight; the row goes on reuse.
private final class TlkSignUpAvatarToolCell: UICollectionViewCell {
    static let reuseIdentifier = "TlkSignUpAvatarToolCell"
    private var row: TlkSignUpAvatarToolRowView?

    func setRow(_ row: TlkSignUpAvatarToolRowView) {
        self.row?.removeFromSuperview()
        self.row = row
        self.addSubview(row)
        self.setNeedsLayout()
    }

    override func prepareForReuse() {
        self.row?.removeFromSuperview()
        self.row = nil
        super.prepareForReuse()
    }

    override var isSelected: Bool {
        get {
            return false
        }
        set {
        }
    }

    override var isHighlighted: Bool {
        get {
            return false
        }
        set {
        }
    }

    override func layoutSubviews() {
        self.row?.frame = CGRect(origin: CGPoint(), size: self.frame.size)
    }
}

/// TGPhotoEditorSparseView: touches on the view itself pass through.
final class TlkSignUpAvatarSparseView: UIView {
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let view = super.hitTest(point, with: event)
        return view === self ? nil : view
    }
}

/// TGPhotoEditorPreviewView as the Tools tab uses it (`customTouchDownHandling`, no painting at sign-up): the screen
/// image underneath, the rendered photo over it (alpha 0 until the tab's transition in, 0.15 s), a tap and a 0.175 s
/// press on the rendered photo (TGPhotoEditorPreviewView.m:36-63, :65-73, :126-192, :214-255).
final class TlkSignUpAvatarToolsPreviewView: UIView {
    typealias Rules = TlkAvatarToolsScreenRules

    private var snapshotView: UIImageView?
    private let imageView = UIImageView()

    var tapped: (() -> Void)?
    var touchedDown: (() -> Void)?
    var touchedUp: (() -> Void)?
    var interactionEnded: (() -> Void)?
    private(set) var isTracking = false

    override init(frame: CGRect) {
        super.init(frame: frame)
        self.imageView.alpha = 0.0
        self.imageView.isUserInteractionEnabled = true
        self.imageView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        self.imageView.frame = self.bounds
        self.addSubview(self.imageView)

        let tap = UITapGestureRecognizer(target: self, action: #selector(self.handleTap(_:)))
        self.imageView.addGestureRecognizer(tap)
        let press = UILongPressGestureRecognizer(target: self, action: #selector(self.handlePress(_:)))
        press.minimumPressDuration = Rules.previewPressMinimumDuration
        self.imageView.addGestureRecognizer(press)
        tap.require(toFail: press)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    func setSnapshotImage(_ image: UIImage?) {
        self.snapshotView?.removeFromSuperview()
        let view = UIImageView(image: image)
        view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.frame = self.bounds
        self.insertSubview(view, at: 0)
        self.snapshotView = view
    }

    func setRenderedImage(_ image: UIImage) {
        self.imageView.image = image
    }

    func originalSnapshotView() -> UIView? {
        return self.snapshotView?.snapshotView(afterScreenUpdates: false)
    }

    /// `prepareTransitionFadeView` (TGPhotoEditorPreviewView.m:131-136): a snapshot of the photo over it.
    /// Each render keeps its own snapshot (the stock never had two at once: a second process waited for the first).
    func prepareTransitionFade() -> UIView? {
        guard let view = self.imageView.snapshotView(afterScreenUpdates: false) else {
            return nil
        }
        view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.frame = self.imageView.frame
        self.insertSubview(view, aboveSubview: self.imageView)
        return view
    }

    /// `performTransitionFade` (:138-148): the snapshot fades over 0.15 s and leaves.
    func performTransitionFade(_ view: UIView?) {
        guard let view else {
            return
        }
        UIView.animate(withDuration: TlkAvatarBlurScreenRules.typeChangeFadeDuration, animations: {
            view.alpha = 0.0
        }, completion: { _ in
            view.removeFromSuperview()
        })
    }

    /// `performTransitionInWithCompletion:`.
    func performTransitionIn() {
        UIView.animate(withDuration: Rules.previewImageFadeIn.duration, animations: {
            self.imageView.alpha = 1.0
        })
    }

    /// `performTransitionToCropAnimated:`.
    func performTransitionToCrop(animated: Bool) {
        if animated {
            UIView.animate(withDuration: Rules.previewToCropFade.duration, animations: {
                self.imageView.alpha = 0.0
            })
        } else {
            self.imageView.alpha = 0.0
        }
    }

    @objc private func handleTap(_ recognizer: UITapGestureRecognizer) {
        self.tapped?()
    }

    @objc private func handlePress(_ recognizer: UILongPressGestureRecognizer) {
        switch recognizer.state {
        case .began:
            self.isTracking = true
            self.touchedDown?()
        case .ended, .cancelled:
            self.isTracking = false
            self.touchedUp?()
            self.interactionEnded?()
        default:
            break
        }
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
