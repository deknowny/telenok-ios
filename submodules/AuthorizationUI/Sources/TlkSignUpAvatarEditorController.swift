import Foundation
import UIKit
import Accelerate
import Photos
import TlkCanvas
import Fegimopov
import TlkLook
import TlkLens

/// The sign-up avatar editor: TGPhotoEditorController with the sign-up intent and its avatar tab
/// TGPhotoAvatarPreviewController, opened from the sheet's carousel through TGMediaAvatarEditorTransition, in our UIKit
/// code (telenok-main 4586e98de3, submodules/LegacyComponents/Sources/TGPhotoEditorController.m,
/// TGPhotoAvatarPreviewController.m, TGPhotoEditorTabController.m, TGMediaAvatarEditorTransition.m,
/// TGAttachmentCarouselItemView.m:904-1062). Black screen, the round crop (TlkSignUpAvatarCropView) over the bottom
/// toolbar (TlkSignUpAvatarEditorToolbar: cancel, rotate, mirror, tools, done). The sign-up intent has no video,
/// painting, stickers, caption or quality tab (TGPhotoEditorController.m:178 `enableStickers = false`).
/// Values: TlkAvatarEditorScreenRules, TlkAvatarEditorTransitionRules, TlkAvatarCropRules (host tests in TlkLens).
/// The layout is the stock's portrait one: the sign-up flow is portrait on iPhone, and on iPad the stock forced
/// portrait (TGMediaAvatarEditorTransition.m `presentAnimated:`).
final class TlkSignUpAvatarEditorController: UIViewController {
    typealias Rules = TlkAvatarEditorScreenRules
    typealias TransitionRules = TlkAvatarEditorTransitionRules

    /// The edited item: the carousel's asset (`TGMediaAsset` as `TGMediaEditableItem`).
    struct Zepikok {
        /// `originalSize` = the asset's pixel dimensions.
        let originalSize: CGSize
        /// `referenceScreenImageSignal` (TGAttachmentCarouselItemView.m:1035-1038): the fast 640×640 screen image.
        let loadScreenImage: (@escaping (UIImage?) -> Void) -> Void
        /// `requestOriginalFullSizeImage` (:996-1019): the full-size original, not degraded.
        let loadFullSizeImage: (@escaping (UIImage?) -> Void) -> Void
    }

    private let item: Zepikok
    private let presentationData: Gasutu
    /// The carousel cell the editor flies out of; nil when it is pushed from the gallery's grid (no fly-in).
    private let fromView: UIView?
    /// `transition.referenceFrame` (:1026-1030): the cell's frame in window coordinates, asked at each use.
    private let referenceFrame: () -> CGRect

    /// `didFinishWithImage` → `commit()`: the square avatar.
    var completion: ((UIImage) -> Void)?
    /// The carousel's `_hiddenItem`: the cell is hidden while the editor is up and shown after the way back.
    var setReferenceHidden: ((Bool) -> Void)?
    /// Presents the discard confirmation (a context controller) over the window.
    var presentInWindow: ((ViewController) -> Void)?

    private let wrapperView = UIView()
    private let transitionWrapperView = UIView()
    /// The crop tab's view; a new one each time the crop tab is presented again (TGPhotoAvatarPreviewController
    /// `loadView`), as the stock.
    private var cropView: TlkSignUpAvatarCropView
    private let toolbar = TlkSignUpAvatarEditorToolbar(frame: CGRect())

    private var curtainView: UIView?
    private var fromTransitionView: UIView?
    private var toTransitionView: UIImageView?
    private var screenImage: UIImage?
    private var workingImage: UIImage?
    private var fullSizeImage: UIImage?

    private var didTransitionIn = false
    private var appeared = false
    private var dismissed = false
    private weak var discardMenu: ViewController?
    /// PGPhotoEditor's tool values, set by the Tools tab (TlkSignUpAvatarToolsTabView).
    private var toolValues = TlkSignUpAvatarToolValues()
    /// `_currentTab` / `_currentTabController` (TGPhotoEditorController.m:1256-1837): crop on entry.
    private var currentTab: TlkAvatarEditorTabRules.EditorTab = .crop
    /// `_switchingTab`: no other tab while one comes in.
    private var switchingTab = false
    private var toolsTab: TlkSignUpAvatarToolsTabView?
    /// PGPhotoEditor's `originalSize` for avatar creation: the asset's size fitted into the texture limit
    /// (TGPhotoEditorController.m:168-175) — the crop rect's space.
    private let editorOriginalSize: CGSize
    /// PGPhotoEditor's additional output for the crop tab (`_fullPreviewView`, `cropOnLast`): the last processed frame
    /// of the whole photo (TlkAvatarCropLastRules).
    private var fullPreviewImage: UIImage?
    private let fullPreviewRenderer = TlkSignUpAvatarToolsRenderer()
    private let fullPreviewQueue = DispatchQueue(label: "me.telenok.signup-avatar-full-preview", qos: .userInitiated)
    private var fullPreviewGeneration = 0

    init(item: Zepikok, presentationData: Gasutu, fromView: UIView?, referenceFrame: @escaping () -> CGRect) {
        self.item = item
        self.presentationData = presentationData
        self.fromView = fromView
        self.referenceFrame = referenceFrame
        let editorOriginalSize = TlkAvatarCropLastRules.editorOriginalSize(assetSize: item.originalSize, maximumTextureSize: Rules.maximumTextureSize)
        self.editorOriginalSize = editorOriginalSize
        self.cropView = TlkSignUpAvatarCropView(originalSize: editorOriginalSize, screenSize: UIScreen.main.bounds.size)
        super.init(nibName: nil, bundle: nil)
        self.modalPresentationStyle = .overFullScreen
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        // `accessibilityIgnoresInvertColors` (TGPhotoEditorController.m:216-218); the black is set by the transition.
        self.view.accessibilityIgnoresInvertColors = true
        self.view.clipsToBounds = true
        self.view.backgroundColor = .clear

        self.view.addSubview(self.wrapperView)
        self.wrapperView.addSubview(self.transitionWrapperView)

        self.attachCropView()
        self.wrapperView.addSubview(self.cropView)

        self.toolbar.setTabs(TlkAvatarEditorToolbarRules.signUpTabs, animated: false)
        self.toolbar.setActiveTab(TlkAvatarEditorToolbarRules.signUpActiveTab)
        // The editor opens on the avatar crop tab (TGPhotoEditorController.m:1528: TGPhotoEditorDoneButtonDone).
        self.toolbar.setDoneIcon(TlkAvatarEditorToolbarRules.doneIcon(cropTab: true), themeApplyImage: Vanitefot.chatInputPanelApplyButtonImage(self.presentationData.theme))
        self.toolbar.cancelPressed = { [weak self] in
            self?.cancelButtonPressed()
        }
        self.toolbar.donePressed = { [weak self] in
            self?.doneButtonPressed()
        }
        self.toolbar.tabPressed = { [weak self] tab in
            self?.handleTab(tab)
        }
        self.wrapperView.addSubview(self.toolbar)

        self.loadImages()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        self.updateLayout()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if self.dismissed {
            return
        }
        if self.isPushed {
            // TGPhotoEditorController.m:858-874: the view fills the screen (status bar hidden), no swipe back.
            self.viewFillingWholeScreen = true
            self.setNeedsStatusBarAppearanceUpdate()
            if TlkAvatarGalleryRules.editorDisablesSwipeBack {
                self.navigationController?.interactivePopGestureRecognizer?.isEnabled = false
            }
        }
        if !self.didTransitionIn {
            self.didTransitionIn = true
            if self.isPushed && TlkAvatarGalleryRules.editorSkipsFlyInWhenPushed {
                // `skipInitialTransition` (:1381): pushed from the grid, the avatar tab shows at once on black, the
                // toolbar without its fade (`transitionIn` returns in a navigation stack, :1180-1183).
                self.view.backgroundColor = .black
                self.finishedTransitionIn()
            } else {
                self.presentAnimated()
            }
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if self.dismissed || !self.isPushed {
            return
        }
        // :832-850: the application status bar fades out over 0.3 s as the editor is pushed.
        if animated {
            UIView.animate(withDuration: TlkAvatarGalleryRules.editorStatusBarFadeDuration, animations: {
                self.statusBarHiddenForPush = true
                self.setNeedsStatusBarAppearanceUpdate()
            })
        } else {
            self.statusBarHiddenForPush = true
            self.setNeedsStatusBarAppearanceUpdate()
        }
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if !self.isPushed {
            return
        }
        // :877-904: back to the bar 0.1 s later, faded over 0.3 s when animated; the swipe back on again.
        self.viewFillingWholeScreen = false
        let navigationController = self.navigationController
        DispatchQueue.main.asyncAfter(deadline: .now() + TlkAvatarGalleryRules.editorStatusBarRestoreDelay) { [weak self] in
            guard let self else {
                return
            }
            if animated {
                UIView.animate(withDuration: TlkAvatarGalleryRules.editorStatusBarFadeDuration, animations: {
                    self.statusBarHiddenForPush = false
                    self.setNeedsStatusBarAppearanceUpdate()
                })
            } else {
                self.statusBarHiddenForPush = false
                self.setNeedsStatusBarAppearanceUpdate()
            }
        }
        navigationController?.interactivePopGestureRecognizer?.isEnabled = true
    }

    /// In the gallery's navigation stack (TGMediaAssetsPickerController.m: `pushViewController:controller`).
    private var isPushed: Bool {
        return self.fromView == nil && self.navigationController != nil
    }
    private var viewFillingWholeScreen = false
    private var statusBarHiddenForPush = false

    /// `prefersStatusBarHidden` in a navigation stack: hidden while the view fills the screen (:445-452).
    override var prefersStatusBarHidden: Bool {
        if self.isPushed {
            return self.viewFillingWholeScreen || self.statusBarHiddenForPush
        }
        return super.prefersStatusBarHidden
    }

    override var preferredStatusBarUpdateAnimation: UIStatusBarAnimation {
        return .fade
    }

    // MARK: - Layout (TGPhotoEditorController.m:2446-2511, TGPhotoAvatarPreviewController.m:930-955)

    private var safeInsets: (top: CGFloat, left: CGFloat, bottom: CGFloat, right: CGFloat) {
        let insets = self.view.safeAreaInsets
        return (insets.top, insets.left, insets.bottom, insets.right)
    }

    private var isPad: Bool {
        return UIDevice.current.userInterfaceIdiom == .pad
    }

    private var containerFrame: CGRect {
        return TlkAvatarCropRules.portraitContainerFrame(parentSize: self.view.bounds.size, safeInsets: self.safeInsets)
    }

    private func updateLayout() {
        let size = self.view.bounds.size
        self.wrapperView.frame = CGRect(origin: CGPoint(), size: size)
        self.transitionWrapperView.frame = self.wrapperView.bounds
        let bottomInset = self.view.safeAreaInsets.bottom
        let toolbarSize = TlkAvatarCropRules.toolbarSize
        self.toolbar.frame = CGRect(x: 0.0, y: size.height - toolbarSize - bottomInset, width: size.width, height: toolbarSize + bottomInset)
        if self.isPad {
            self.cropView.updateCircleImage(referenceSize: size, square: false)
        }
        // While it scales to the Tools tab the crop view keeps its frame (center + transform animated).
        if self.cropView.transform.isIdentity {
            self.cropView.frame = TlkAvatarCropRules.cropViewFrame(containerFrame: self.containerFrame, referenceSize: size, isPad: self.isPad)
        }
        self.toolsTab?.frame = self.wrapperView.bounds
    }

    // MARK: - Images (TGPhotoEditorController.m:494-560, TGMediaAvatarEditorTransition.m:94-103)

    private func loadImages() {
        self.item.loadScreenImage { [weak self] image in
            DispatchQueue.main.async {
                guard let self, let image else {
                    return
                }
                // `_setScreenImage:` → the avatar tab's snapshot.
                self.screenImage = image
                self.toTransitionView?.image = image
                self.cropView.setSnapshotImage(image)
            }
        }
        self.item.loadFullSizeImage { [weak self] image in
            guard let image else {
                return
            }
            let working = TlkSignUpAvatarEditorController.scaled(image, to: Rules.avatarPreviewImageSize(imageSize: TlkSignUpAvatarEditorController.pixelSize(image), maximumTextureSize: Rules.maximumTextureSize))
            DispatchQueue.main.async {
                guard let self, !self.dismissed else {
                    return
                }
                self.fullSizeImage = image
                self.workingImage = working
                // `setImage:` → `processAnimated:` (TGPhotoEditorController.m:550, :615): the full preview's first frame.
                self.processFullPreview()
                // `setImage:` waits for the tab's appearance.
                if self.appeared {
                    self.cropView.image = working
                }
            }
        }
    }

    /// `processAnimated:` for the additional output: the working photo through the tools, uncropped (`cropOnLast`,
    /// PGPhotoEditor.m:396-460), onto the crop tab's full preview; the newest wins.
    private func processFullPreview() {
        guard let renderer = self.fullPreviewRenderer, let source = self.workingImage?.cgImage else {
            return
        }
        self.fullPreviewGeneration += 1
        let generation = self.fullPreviewGeneration
        let values = self.toolValues
        let imageSize = TlkAvatarCropLastRules.composerImageSize(cropRect: self.cropView.cropRect)
        self.fullPreviewQueue.async { [weak self] in
            let full = renderer.render(source, values: values, imageSize: imageSize)
            DispatchQueue.main.async {
                guard let self, generation == self.fullPreviewGeneration, let full else {
                    return
                }
                self.setFullPreviewFrame(full)
            }
        }
    }

    private func setFullPreviewFrame(_ frame: CGImage) {
        let image = UIImage(cgImage: frame)
        self.fullPreviewImage = image
        self.cropView.setFullPreviewImage(image)
    }

    private static func pixelSize(_ image: UIImage) -> CGSize {
        return CGSize(width: image.size.width * image.scale, height: image.size.height * image.scale)
    }

    /// `TGScaleImageToPixelSize`: the image redrawn at `size` pixels (orientation applied), or itself when it fits.
    private static func scaled(_ image: UIImage, to size: CGSize) -> UIImage {
        if size == pixelSize(image) && image.imageOrientation == .up {
            return image
        }
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1.0
        format.opaque = true
        let renderer = UIGraphicsImageRenderer(size: size, format: format)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: CGPoint(), size: size))
        }
    }

    // MARK: - Transition in (TGMediaAvatarEditorTransition.m `presentAnimated:`)

    private func makeFromTransitionView() -> UIView? {
        guard let fromView = self.fromView else {
            return nil
        }
        if let imageView = fromView as? UIImageView, let image = imageView.image {
            // TGModernGalleryTransitionView's `transitionImage`.
            let view = UIImageView(image: image)
            view.contentMode = .scaleAspectFill
            view.clipsToBounds = true
            return view
        }
        return fromView.snapshotView(afterScreenUpdates: false) ?? fromView.snapshotView(afterScreenUpdates: true)
    }

    private func presentAnimated() {
        self.view.backgroundColor = .clear
        self.setReferenceHidden?(true)

        let curtainView = UIView(frame: self.transitionWrapperView.bounds)
        curtainView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        curtainView.alpha = 0.0
        curtainView.backgroundColor = .black
        self.transitionWrapperView.addSubview(curtainView)
        self.curtainView = curtainView

        let referenceFrame = self.referenceFrame()
        let fromTransitionView = self.makeFromTransitionView()
        if let fromTransitionView {
            self.transitionWrapperView.addSubview(fromTransitionView)
            fromTransitionView.frame = self.transitionWrapperView.convert(referenceFrame, from: nil)
        }
        self.fromTransitionView = fromTransitionView

        let diameter = TlkAvatarCropRules.circleDiameter(referenceSize: self.view.bounds.size, isPad: self.isPad)
        let fromTransitionFrame = Rules.avatarTransitionInTargetFrame(referenceImageSize: self.item.originalSize, containerFrame: self.containerFrame, diameter: diameter)
        if let fromTransitionView {
            self.animate(view: fromTransitionView, from: fromTransitionView.frame, to: self.view.convert(fromTransitionFrame, to: self.transitionWrapperView), spring: .animatingIn, completion: { _ in })
        }

        let toTransitionView = UIImageView(frame: fromTransitionFrame)
        toTransitionView.image = self.screenImage
        self.transitionWrapperView.addSubview(toTransitionView)
        self.toTransitionView = toTransitionView
        let startFrame = self.view.convert(TransitionRules.screenImageStartFrame(referenceImageSize: self.item.originalSize, referenceFrame: referenceFrame), from: nil)
        self.animate(view: toTransitionView, from: startFrame, to: toTransitionView.frame, spring: .animatingIn, completion: { [weak self] _ in
            guard let self else {
                return
            }
            self.view.backgroundColor = .black
            self.curtainView?.isHidden = true
            self.fromTransitionView?.isHidden = true
            self.toTransitionView?.removeFromSuperview()
            self.toTransitionView = nil
            self.finishedTransitionIn()
        })
        toTransitionView.alpha = 0.0
        UIView.animate(withDuration: TransitionRules.screenImageFadeInDuration, animations: {
            toTransitionView.alpha = 1.0
        })
        UIView.animate(withDuration: TransitionRules.curtainFadeInDuration, animations: {
            curtainView.alpha = 1.0
        })

        // `transitionIn` (TGPhotoEditorController.m:1180-1193): the toolbar fades in, linear; the crop's overlay with it
        // (TGPhotoAvatarPreviewController.m `transitionIn` → `animateTransitionIn`).
        self.cropView.animateTransitionIn()
        self.toolbar.alpha = 0.0
        UIView.animate(withDuration: Rules.toolbarFadeInDuration, delay: Rules.toolbarFadeInDelay(fromCamera: false), options: [.curveLinear], animations: {
            self.toolbar.alpha = 1.0
        }, completion: nil)
    }

    /// `_finishedTransitionIn` → the avatar tab's `_finishedTransitionIn` and `viewDidAppear` (`_appeared`, the pending
    /// image).
    private func finishedTransitionIn() {
        self.cropView.transitionInFinished(fromCamera: true)
        self.appeared = true
        if let workingImage = self.workingImage {
            self.cropView.image = workingImage
        }
    }

    /// `animateView:frameFrom:to:…` (TGMediaAvatarEditorTransition.m:152-215): position and per-axis scale on JNW
    /// springs from keyframes, the layer left at the target.
    private func animate(view: UIView, from fromFrame: CGRect, to toFrame: CGRect, spring: TransitionRules.Spring, completion: @escaping (Bool) -> Void) {
        let bounds = view.bounds.size
        if !TransitionRules.animatesFrame(fromFrame) || bounds.width < CGFloat(Float.ulpOfOne) || bounds.height < CGFloat(Float.ulpOfOne) {
            completion(true)
            return
        }
        CATransaction.begin()
        let fromPosition = CGPoint(x: fromFrame.midX, y: fromFrame.midY)
        let toPosition = CGPoint(x: toFrame.midX, y: toFrame.midY)
        let fromScale = CGPoint(x: fromFrame.width / bounds.width, y: fromFrame.height / bounds.height)
        let toScale = CGPoint(x: toFrame.width / bounds.width, y: toFrame.height / bounds.height)

        view.layer.position = toPosition
        view.layer.transform = CATransform3DMakeScale(toScale.x, toScale.y, 1.0)

        let position = TlkSignUpAvatarEditorController.keyframes("position", from: [fromPosition.x, fromPosition.y], to: [toPosition.x, toPosition.y], spring: spring, map: { NSValue(cgPoint: CGPoint(x: $0[0], y: $0[1])) })
        if let position {
            position.delegate = TlkSignUpAvatarAnimationDelegate(completion: completion)
            view.layer.add(position, forKey: "position")
        }
        if let scaleX = TlkSignUpAvatarEditorController.keyframes(tlkLit("tjoi6r5utxvvblf7zn5bianumz6q"), from: [fromScale.x], to: [toScale.x], spring: spring, map: { NSNumber(value: Double($0[0])) }) {
            view.layer.add(scaleX, forKey: "transform.scale.x")
        }
        if let scaleY = TlkSignUpAvatarEditorController.keyframes(tlkLit("tjoi6r5utxvvblf7zn5bianumz6a"), from: [fromScale.y], to: [toScale.y], spring: spring, map: { NSNumber(value: Double($0[0])) }) {
            view.layer.add(scaleY, forKey: "transform.scale.y")
        }
        CATransaction.commit()
        if position == nil {
            completion(true)
        }
    }

    private static func keyframes(_ keyPath: String, from: [CGFloat], to: [CGFloat], spring: TransitionRules.Spring, map: ([CGFloat]) -> Any) -> CAKeyframeAnimation? {
        let steps = TransitionRules.springSteps(from: from, to: to, spring: spring)
        if steps.isEmpty {
            return nil
        }
        let animation = CAKeyframeAnimation(keyPath: keyPath)
        animation.values = steps.map(map)
        animation.duration = spring.duration(keyframes: steps.count)
        animation.isRemovedOnCompletion = true
        animation.fillMode = .forwards
        return animation
    }

    // MARK: - Tabs (TGPhotoAvatarPreviewController.m:966-1013, TGPhotoEditorController.m:265-313, :1852-1862)

    private func handleTab(_ tab: TlkAvatarEditorToolbarRules.Tab) {
        self.performAction(TlkAvatarEditorTabRules.tabPressed(tab, current: self.currentTab))
    }

    private func cancelButtonPressed() {
        self.performAction(TlkAvatarEditorTabRules.cancelPressed(current: self.currentTab))
    }

    private func doneButtonPressed() {
        self.performAction(TlkAvatarEditorTabRules.donePressed(current: self.currentTab))
    }

    private func performAction(_ action: TlkAvatarEditorTabRules.Action) {
        switch action {
        case let .present(tab):
            self.presentTab(tab)
        case let .crop(tab):
            if tab == .rotate {
                self.cropView.rotate90DegreesCCW(animated: true)
            } else if tab == .mirror {
                self.cropView.mirror()
            }
        case let .toolsSubTab(tab):
            // TGPhotoToolsController `handleTabAction:` → `setActiveTool:` and `_updateTabs` (:1075-1084). Tools, Tint
            // and Curves have their panels; blur is not ported yet (the sub-tab stays).
            if self.toolsTab?.handleSubTab(tab) == true {
                self.updateEditorButtons()
            }
        case .dismiss:
            self.dismissEditor()
        case .apply:
            self.applyEditor()
        case .none:
            break
        }
    }

    /// `updateEditorButtons` (TGPhotoEditorController.m:1852-1862) asks the tab: on the crop tab none active and
    /// «Tools» lit when tools are applied (TGPhotoAvatarPreviewController.m:966-982); on the Tools tab its sub-tab
    /// (Tools) active and each sub-tab lit by its tools' values (TGPhotoToolsController.m:1086-1131).
    private func updateEditorButtons() {
        switch self.currentTab {
        case .crop:
            self.toolbar.setActiveTab(TlkAvatarEditorTabRules.activeTab(.crop, toolsSubTab: .tools))
            self.toolbar.setHighlightedTabs(TlkAvatarEditorToolbarRules.highlightedTabs(toolsApplied: self.toolValues.anyApplied))
        case .tools:
            self.toolbar.setActiveTab(TlkAvatarEditorTabRules.activeTab(.tools, toolsSubTab: self.toolsTab?.currentSubTab ?? .tools))
            let values = self.toolValues
            let tools = (self.toolsTab?.simpleTools ?? []) + [.tint, .blur, .curves]
            self.toolbar.setHighlightedTabs(TlkAvatarToolsScreenRules.highlightedTabs(tools: tools, hasValue: { tool in
                // PGPhotoTool `stringValue != nil`: a simple tool off zero, blur radial/linear, tint/curves not skipped.
                switch tool {
                case .tint:
                    return !values.tintSkipped
                case .curves:
                    return !values.curvesSkipped
                case .blur:
                    return values.blur.type != .none
                default:
                    return TlkAvatarToolsRules.stringValue(values.number(tool), maximumValue: TlkAvatarToolsRules.maximumValue(tool), includeZero: false) != nil
                }
            }))
        }
    }

    /// The crop view's hooks (TGPhotoEditorController.m:1426-1438 `croppingChanged`).
    private func attachCropView() {
        self.cropView.croppingChanged = { [weak self] in
            self?.updateEditorButtons()
        }
    }

    /// `presentTab:` (TGPhotoEditorController.m:1256-1837) between the avatar crop tab and the Tools tab.
    private func presentTab(_ tab: TlkAvatarEditorTabRules.EditorTab) {
        if self.switchingTab || tab == self.currentTab || self.dismissed {
            return
        }
        switch self.currentTab {
        case .crop:
            if !self.isDismissAllowed {
                return
            }
        case .tools:
            // TGPhotoToolsController `isDismissAllowed` = `_appeared`.
            if !(self.toolsTab?.appeared ?? false) {
                return
            }
        }
        self.switchingTab = true
        switch tab {
        case .tools:
            self.switchCropToTools()
        case .crop:
            self.switchToolsToCrop()
        }
        self.currentTab = tab
        // :1822-1830: the toolbar's tabs (animated), back and done buttons, then `updateEditorButtons`.
        self.toolbar.setTabs(TlkAvatarEditorTabRules.toolbarTabs(tab), animated: true)
        self.toolbar.setBackButton(TlkAvatarEditorTabRules.backButton(tab, initialAppearance: false))
        self.toolbar.setDoneIcon(TlkAvatarEditorTabRules.doneIcon(tab), themeApplyImage: Vanitefot.chatInputPanelApplyButtonImage(self.presentationData.theme))
        self.updateEditorButtons()
    }

    private static func moveOptions(_ animation: TlkAvatarEditorTabRules.Animation) -> UIView.AnimationOptions {
        var options: UIView.AnimationOptions = animation.curve == .keyboard ? UIView.AnimationOptions(rawValue: 7 << 16) : .curveEaseInOut
        if animation.layoutSubviews {
            options.insert(.layoutSubviews)
        }
        return options
    }

    /// Crop → Tools: the crop tab's `transitionOutSwitching:` (TGPhotoAvatarPreviewController.m:470-592) — its overlay
    /// fades, its curtains close, the crop view scales into the photo's place over the 115 panel and leaves; the Tools
    /// tab comes in over it (`animateTransitionIn`, the panel's `transitionIn` on `viewDidAppear`).
    private func switchCropToTools() {
        let cropView = self.cropView
        let referenceFrame = cropView.convert(cropView.bounds, to: self.view)
        let cropRectFrame = cropView.cropRectFrame(for: self.view)
        let targetFrame = TlkAvatarEditorTabRules.cropToToolsTargetFrame(cropRectFrame: cropRectFrame, referenceSize: self.view.bounds.size, safeInsets: self.safeInsets)
        let scale = TlkAvatarEditorTabRules.cropViewSwitchScale(targetFrame: targetFrame, cropViewWidth: cropView.frame.width)
        let targetCropViewFrame = self.view.convert(targetFrame, to: self.wrapperView)

        cropView.animateTransitionOut()
        cropView.closeCurtains()
        let move = TlkAvatarEditorTabRules.cropSwitchMove
        UIView.animate(withDuration: move.duration, delay: move.delay, options: TlkSignUpAvatarEditorController.moveOptions(move), animations: {
            cropView.center = CGPoint(x: targetCropViewFrame.midX, y: targetCropViewFrame.midY)
            cropView.transform = CGAffineTransform(scaleX: scale, y: scale)
        }, completion: { _ in
            cropView.removeFromSuperview()
        })

        // TGPhotoToolsController with the editor's tool values; no faces → no skin row: the stock's `detectFaces`
        // (TGPhotoEditorController.m:2586-2636) is never called, `faces` stays nil (TlkAvatarToolsRules.avatarEditorHasFaces).
        let toolsTab = TlkSignUpAvatarToolsTabView(strings: self.presentationData.strings, values: self.toolValues, hasFaces: TlkAvatarToolsRules.avatarEditorHasFaces)
        toolsTab.valuesChanged = { [weak self] values in
            guard let self else {
                return
            }
            self.toolValues = values
            self.updateEditorButtons()
        }
        toolsTab.fullFrameRendered = { [weak self] frame in
            guard let self else {
                return
            }
            // The Tools tab's frames are PGPhotoEditor's too: newer than any pending full preview.
            self.fullPreviewGeneration += 1
            self.setFullPreviewFrame(frame)
        }
        toolsTab.setToolbarHidden = { [weak self] hidden, animated in
            // `setToolbarHidden:animated:` returns without `requestToolbarsHidden` (sign-up: never set).
            guard let self, TlkAvatarEditorTabRules.toolsPreviewHidesToolbar else {
                return
            }
            if hidden {
                self.toolbar.transitionOut(animated: animated, transparent: true)
            } else {
                self.toolbar.transitionIn(animated: animated, transparent: true)
            }
        }
        toolsTab.frame = self.wrapperView.bounds
        self.wrapperView.insertSubview(toolsTab, belowSubview: self.toolbar)
        self.toolsTab = toolsTab

        let orientation = cropView.cropOrientation
        let mirrored = cropView.cropMirrored
        let cropRect = cropView.cropRect
        let originalSize = self.editorOriginalSize
        let normalizedCropRect = TlkAvatarCropLastRules.normalizedCropRect(cropRect, originalSize: originalSize)
        let composerImageSize = TlkAvatarCropLastRules.composerImageSize(cropRect: cropRect)
        toolsTab.setCrop(image: nil, normalizedCropRect: normalizedCropRect, composerImageSize: composerImageSize, screenImage: nil, rotatedCropSize: TlkAvatarEditorTabRules.rotatedCropSize(cropRect: cropRect, orientation: orientation), orientation: orientation, mirrored: mirrored)
        // PGPhotoEditor's source for avatar creation: the whole photo, the crop after the tools (`cropOnLast`); the
        // cropped, unturned photo is the preview's snapshot (the preview view turns it).
        if let source = self.workingImage ?? self.screenImage {
            let maxSize = TlkSignUpAvatarEditorController.pixelSize(source)
            DispatchQueue.global(qos: .userInitiated).async { [weak toolsTab] in
                let cropped = TlkSignUpAvatarCrop.crop(image: source, orientation: .up, rotation: 0.0, cropRect: cropRect, mirrored: false, maxSize: maxSize, originalSize: originalSize, shouldResize: true)
                DispatchQueue.main.async {
                    guard let toolsTab, let cropped else {
                        return
                    }
                    toolsTab.setCrop(image: source.cgImage, normalizedCropRect: normalizedCropRect, composerImageSize: composerImageSize, screenImage: cropped, rotatedCropSize: TlkAvatarEditorTabRules.rotatedCropSize(cropRect: cropRect, orientation: orientation), orientation: orientation, mirrored: mirrored)
                }
            }
        }

        toolsTab.animateTransitionIn(fromReferenceFrame: self.view.convert(referenceFrame, to: toolsTab), completion: { [weak self] in
            self?.switchingTab = false
        })
        // `viewDidAppear:` → `transitionIn` (deferred by the tab until its panel has a height).
        toolsTab.transitionIn()
    }

    /// Tools → crop: the Tools tab's `transitionOutSwitching:` (its panel slides and fades out), a black view fades in
    /// over it, its photo scales to the circle's square (`animateTransitionIn` with `_animateScale`) under a new crop
    /// view whose overlay fades in; on the end the photo hides, the curtains open and the crop's scroll view shows
    /// (TGPhotoEditorController.m:1370-1538, TGPhotoAvatarPreviewController.m:251-282, :331-351, :383-455, :650-675).
    private func switchToolsToCrop() {
        guard let toolsTab = self.toolsTab else {
            self.switchingTab = false
            return
        }
        self.toolsTab = nil
        let size = self.view.bounds.size

        let photoView = toolsTab.detachPhotoForTransitionOut()
        let photoCenter = toolsTab.convert(photoView.center, to: self.wrapperView)
        toolsTab.transitionOut(switching: true, completion: {
            toolsTab.removeFromSuperview()
        })

        // `beginTransitionIn`: the black background over the leaving tab (`toolbarBackgroundColor`).
        let backgroundView = UIView(frame: self.wrapperView.bounds)
        backgroundView.alpha = 0.0
        backgroundView.backgroundColor = .black
        self.wrapperView.insertSubview(backgroundView, belowSubview: self.toolbar)
        let fade = TlkAvatarEditorTabRules.cropBackgroundFadeIn
        UIView.animate(withDuration: fade.duration, delay: fade.delay, options: TlkSignUpAvatarEditorController.moveOptions(fade), animations: {
            backgroundView.alpha = 1.0
        }, completion: nil)

        // The transition view: the photo itself, over the background.
        photoView.center = photoCenter
        self.wrapperView.insertSubview(photoView, belowSubview: self.toolbar)

        // The new crop tab (`loadView`): the crop rect, turn and mirror from the editor, the working image.
        let oldCropView = self.cropView
        let cropView = TlkSignUpAvatarCropView(originalSize: self.editorOriginalSize, screenSize: UIScreen.main.bounds.size)
        cropView.setCropRect(oldCropView.cropRect)
        cropView.setCropOrientation(oldCropView.cropOrientation)
        cropView.setCropMirrored(oldCropView.cropMirrored)
        cropView.image = self.workingImage
        // `cropController.fullPreviewView = _fullPreviewView` (TGPhotoEditorController.m:1388): the processed photo.
        cropView.setFullPreviewImage(self.fullPreviewImage)
        self.cropView = cropView
        self.attachCropView()
        if self.isPad {
            cropView.updateCircleImage(referenceSize: size, square: false)
        }
        cropView.frame = TlkAvatarCropRules.cropViewFrame(containerFrame: self.containerFrame, referenceSize: size, isPad: self.isPad)
        self.wrapperView.insertSubview(cropView, belowSubview: self.toolbar)
        cropView.animateTransitionIn()

        let targetFrame = self.view.convert(TlkAvatarEditorTabRules.toolsToCropTargetFrame(referenceSize: size, safeInsets: self.safeInsets, isPad: self.isPad), to: self.wrapperView)
        let photoFrame = photoView.frame
        let finish: () -> Void = { [weak self, weak cropView] in
            backgroundView.removeFromSuperview()
            photoView.removeFromSuperview()
            cropView?.openCurtains()
            cropView?.transitionInFinished(fromCamera: false)
            self?.switchingTab = false
        }
        if !TlkAvatarEditorTabRules.switchMoveNeeded(from: photoFrame, to: targetFrame) {
            finish()
            return
        }
        let initialTransform = photoView.transform
        let scale = TlkAvatarEditorTabRules.cropViewSwitchScale(targetFrame: targetFrame, cropViewWidth: photoFrame.width)
        let move = TlkAvatarEditorTabRules.tabScaleIn
        UIView.animate(withDuration: move.duration, delay: move.delay, options: TlkSignUpAvatarEditorController.moveOptions(move), animations: {
            photoView.center = CGPoint(x: targetFrame.midX, y: targetFrame.midY)
            photoView.transform = initialTransform.scaledBy(x: scale, y: scale)
        }, completion: { _ in
            finish()
        })
    }

    // MARK: - Cancel (TGPhotoEditorController.m:1940-2024, :1203-1242; TGMediaAvatarEditorTransition.m `dismissAnimated:`)

    /// `isDismissAllowed` (TGPhotoAvatarPreviewController.m:289-292).
    private var isDismissAllowed: Bool {
        return self.appeared && !self.cropView.isTracking && !self.cropView.isAnimating
    }

    private func dismissEditor() {
        if !self.isDismissAllowed {
            return
        }
        let needsConfirmation = Rules.cancelNeedsConfirmation(cropRect: self.cropView.cropRect, originalSize: self.editorOriginalSize, rotation: 0.0, orientation: self.cropView.cropOrientation, mirrored: self.cropView.cropMirrored, toolsApplied: self.toolValues.anyApplied)
        if !needsConfirmation {
            self.performDismiss()
            return
        }
        if let discardMenu = self.discardMenu, discardMenu.isViewLoaded, discardMenu.view.window != nil {
            return
        }
        // LegacyController's `presentActionSheet:view:sourceRect:completion:` (telenok-main LegacyUI): a dark context menu
        // at the cancel button with the destructive «Discard Changes».
        let presentationData = self.presentationData.withUpdated(theme: defaultDarkColorPresentationTheme)
        let anchorView = UIView(frame: self.view.convert(self.toolbar.cancelButtonFrame, from: self.toolbar))
        anchorView.isUserInteractionEnabled = false
        anchorView.backgroundColor = .clear
        self.view.addSubview(anchorView)
        let items: [Lofulat] = [
            .action(Zokodupe(text: presentationData.strings.PhotoEditor_DiscardChanges, textColor: .destructive, icon: { _ in
                return nil
            }, action: { [weak self] action in
                if let controller = action.controller {
                    controller.dismiss(result: .default, completion: {
                        self?.performDismiss()
                    })
                } else {
                    anchorView.removeFromSuperview()
                    self?.performDismiss()
                }
            }))
        ]
        let contextController = makeContextController(presentationData: presentationData, source: .reference(TlkSignUpAvatarEditorReferenceSource(sourceView: anchorView)), items: .single(Kimopirog.Items(content: .list(items))))
        contextController.dismissed = { [weak anchorView] in
            anchorView?.removeFromSuperview()
        }
        self.discardMenu = contextController
        self.presentInWindow?(contextController)
    }

    private func performDismiss() {
        if self.dismissed {
            return
        }
        self.dismissed = true
        self.view.isUserInteractionEnabled = false

        if self.isPushed {
            // `dismissEditor` in a navigation stack (TGPhotoEditorController.m:1967-1969): popped, animated.
            self.navigationController?.popViewController(animated: true)
            return
        }

        // `transitionOutSaving:false`: the toolbar fades out.
        UIView.animate(withDuration: Rules.toolbarFadeOutDuration, animations: {
            self.toolbar.alpha = 0.0
        })

        // `beginCustomTransitionOut`: the crop's snapshot as the representation, the tab's `prepareForCustomTransitionOut`.
        let outReferenceFrame = self.cropView.convert(self.cropView.bounds, to: nil)
        let repView = self.cropView.cropSnapshotView()
        self.cropView.hideImageForCustomTransition()
        self.cropView.animateTransitionOut(switching: false)

        self.view.backgroundColor = .clear
        self.curtainView?.isHidden = false

        let toFrame = self.referenceFrame()
        if let repView {
            repView.frame = self.transitionWrapperView.convert(outReferenceFrame, from: nil)
            self.transitionWrapperView.addSubview(repView)
            self.animate(view: repView, from: repView.frame, to: self.transitionWrapperView.convert(toFrame, from: nil), spring: .animatingOut, completion: { _ in
                repView.removeFromSuperview()
            })
            UIView.animate(withDuration: TransitionRules.representationFadeOutDuration, animations: {
                repView.alpha = 0.0
            })
        }

        let finish: () -> Void = { [weak self] in
            guard let self else {
                return
            }
            // The carousel's completion: `finishCustomTransitionOut` (the crop leaves), the cell back, the editor gone.
            self.cropView.removeFromSuperview()
            self.setReferenceHidden?(false)
            self.dismiss(animated: false, completion: nil)
        }
        if let toView = self.fromTransitionView {
            toView.isHidden = false
            toView.layer.removeAllAnimations()
            toView.layer.transform = CATransform3DIdentity
            toView.frame = self.transitionWrapperView.convert(outReferenceFrame, from: nil)
            self.animate(view: toView, from: toView.frame, to: self.transitionWrapperView.convert(toFrame, from: nil), spring: .animatingOut, completion: { _ in
                toView.removeFromSuperview()
                DispatchQueue.main.async {
                    finish()
                }
            })
        } else {
            DispatchQueue.main.async {
                finish()
            }
        }

        if let curtainView = self.curtainView {
            UIView.animate(withDuration: TransitionRules.curtainFadeOutDuration, animations: {
                curtainView.alpha = 0.0
            })
        }
    }

    // MARK: - Done (TGPhotoEditorController.m:2026-2190, :948-1145, :1899-1938)

    private func applyEditor() {
        if !self.isDismissAllowed || self.dismissed {
            return
        }
        guard let fullSizeImage = self.fullSizeImage else {
            return
        }
        let cropRect = self.cropView.cropRect
        let orientation = self.cropView.cropOrientation
        let mirrored = self.cropView.cropMirrored
        let originalSize = self.editorOriginalSize
        let toolValues = self.toolValues
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let result = TlkSignUpAvatarEditorController.renderResult(fullSizeImage: fullSizeImage, cropRect: cropRect, orientation: orientation, mirrored: mirrored, originalSize: originalSize, toolValues: toolValues)
            DispatchQueue.main.async {
                guard let self, let result else {
                    return
                }
                self.completion?(result)
                self.dismissAnimated()
            }
        }
    }

    /// `createEditedImageWithEditorValues:…` for the avatar (no painting at sign-up): the source fitted into the
    /// texture limit, TGPhotoEditorCrop into 2560 — resizing without tools; with tools applied the crop keeps its size
    /// (unless longer than 4096), waits 0.3 s, renders through the tools (PGPhotoEditor `createResultImage`, here
    /// TlkSignUpAvatarToolsRenderer) and is fitted into 2560 by vImage (TGPhotoEditorFitImage); scaled up to 150×150
    /// when narrower (TGPhotoEditorController.m:948-1145 @ telenok-main 4586e98de3). Runs off the main queue.
    static func renderResult(fullSizeImage: UIImage, cropRect: CGRect, orientation: TlkAvatarCropRules.Orientation, mirrored: Bool, originalSize: CGSize, toolValues: TlkSignUpAvatarToolValues) -> UIImage? {
        let imageSize = pixelSize(fullSizeImage)
        let source = scaled(fullSizeImage, to: TlkAvatarCropRules.avatarSourceSize(imageSize: imageSize, maximumTextureSize: Rules.maximumTextureSize))
        let maxSide = TlkAvatarCropRules.resultMaxSide
        let hasImageAdjustments = toolValues.anyApplied
        let resize = TlkAvatarCropRules.cropResizes(hasImageAdjustments: hasImageAdjustments, hasPainting: false, imageSize: pixelSize(source))
        guard var image = TlkSignUpAvatarCrop.crop(image: source, orientation: orientation, rotation: 0.0, cropRect: cropRect, mirrored: mirrored, maxSize: CGSize(width: maxSide, height: maxSide), originalSize: originalSize, shouldResize: resize) else {
            return nil
        }
        if hasImageAdjustments {
            Thread.sleep(forTimeInterval: TlkAvatarToolsScreenRules.resultRenderDelay)
            guard let renderer = TlkSignUpAvatarToolsRenderer(), let cgImage = image.cgImage, let rendered = renderer.render(cgImage, values: toolValues, imageSize: TlkAvatarCropLastRules.composerImageSize(cropRect: cropRect)) else {
                return nil
            }
            let renderedImage = UIImage(cgImage: rendered, scale: image.scale, orientation: image.imageOrientation)
            guard let fitted = fitImage(renderedImage, size: TlkAvatarToolsScreenRules.resultFittedSize(imageSize: renderedImage.size)) else {
                return nil
            }
            image = fitted
        }
        if TlkAvatarCropRules.avatarResultNeedsUpscale(width: image.size.width) {
            let side = TlkAvatarCropRules.minimumAvatarSide
            image = scaled(image, to: CGSize(width: side, height: side))
        }
        return image
    }

    /// TGPhotoEditorFitImage → TGPhotoLanczosResize (TGPhotoEditorUtils.m:125-203): vImage ARGB8888 scaling (high
    /// quality unless longer than 4200) into the fitted size, the source's scale and orientation kept.
    private static func fitImage(_ image: UIImage, size: CGSize) -> UIImage? {
        guard let cgImage = image.cgImage else {
            return nil
        }
        var targetSize = size
        switch image.imageOrientation {
        case .left, .leftMirrored, .right, .rightMirrored:
            targetSize = CGSize(width: size.height, height: size.width)
        default:
            break
        }
        var format = vImage_CGImageFormat(bitsPerComponent: 8, bitsPerPixel: 32, colorSpace: nil, bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.first.rawValue), version: 0, decode: nil, renderingIntent: .defaultIntent)
        var source = vImage_Buffer()
        if vImageBuffer_InitWithCGImage(&source, &format, nil, cgImage, vImage_Flags(kvImageNoFlags)) != kvImageNoError {
            free(source.data)
            return nil
        }
        defer {
            free(source.data)
        }
        let width = Int(targetSize.width)
        let height = Int(targetSize.height)
        let rowBytes = 4 * width
        guard let data = calloc(height * rowBytes, 1) else {
            return nil
        }
        defer {
            free(data)
        }
        var destination = vImage_Buffer(data: data, height: vImagePixelCount(height), width: vImagePixelCount(width), rowBytes: rowBytes)
        let flags = TlkAvatarToolsScreenRules.resultResizeHighQuality(imageSize: image.size) ? vImage_Flags(kvImageHighQualityResampling) : vImage_Flags(kvImageNoFlags)
        if vImageScale_ARGB8888(&source, &destination, nil, flags) != kvImageNoError {
            return nil
        }
        var error = vImage_Error(kvImageNoError)
        guard let result = vImageCreateCGImageFromBuffer(&destination, &format, nil, nil, vImage_Flags(kvImageNoFlags), &error)?.takeRetainedValue(), error == kvImageNoError else {
            return nil
        }
        return UIImage(cgImage: result, scale: image.scale, orientation: image.imageOrientation)
    }

    /// `dismissAnimated:true`: the editor slides down at 2000 pt/s after 0.4 s.
    private func dismissAnimated() {
        self.dismissed = true
        self.view.isUserInteractionEnabled = false
        if self.isPushed {
            // `dismissAnimated:` in a navigation stack (:1905-1906, :1930-1934): not animated, popped at once; the
            // picker itself goes with the result (TGMediaAvatarMenuMixin `dismissalBlock`).
            self.cropView.removeFromSuperview()
            self.navigationController?.popViewController(animated: false)
            return
        }
        let frame = self.view.frame
        let duration = Rules.dismissDuration(viewHeight: frame.height)
        UIView.animate(withDuration: duration, delay: Rules.dismissDelay, options: [], animations: {
            self.view.frame = frame.offsetBy(dx: 0.0, dy: frame.height)
        }, completion: { _ in
            self.cropView.removeFromSuperview()
            self.dismiss(animated: false, completion: nil)
        })
    }
}

/// TGAnimationBlockDelegate: the position spring's end.
private final class TlkSignUpAvatarAnimationDelegate: NSObject, CAAnimationDelegate {
    private let completion: (Bool) -> Void

    init(completion: @escaping (Bool) -> Void) {
        self.completion = completion
    }

    func animationDidStop(_ anim: CAAnimation, finished flag: Bool) {
        self.completion(flag)
    }
}

/// LegacyActionSheetContextReferenceContentSource (telenok-main LegacyUI/Sources/LegacyController.swift:32-42).
private final class TlkSignUpAvatarEditorReferenceSource: Nugabot {
    private let sourceView: UIView

    init(sourceView: UIView) {
        self.sourceView = sourceView
    }

    func transitionInfo() -> Gegurad? {
        return Gegurad(referenceView: self.sourceView, contentAreaInScreenSpace: mainWindowScreenBounds, actionsPosition: .top)
    }
}

extension TlkSignUpAvatarEditorController.Zepikok {
    /// The carousel's asset: the fast screen image (TGMediaAssetImageTypeFastScreen 640×640) and the full-size original.
    static func asset(_ asset: PHAsset) -> TlkSignUpAvatarEditorController.Zepikok {
        let manager = PHImageManager.default()
        return TlkSignUpAvatarEditorController.Zepikok(
            originalSize: CGSize(width: asset.pixelWidth, height: asset.pixelHeight),
            loadScreenImage: { completion in
                let options = PHImageRequestOptions()
                options.deliveryMode = .fastFormat
                options.resizeMode = .fast
                options.isNetworkAccessAllowed = true
                manager.requestImage(for: asset, targetSize: TlkAvatarEditorTransitionRules.screenImageSize, contentMode: .aspectFit, options: options, resultHandler: { image, _ in
                    completion(image)
                })
            },
            loadFullSizeImage: { completion in
                let options = PHImageRequestOptions()
                options.deliveryMode = .highQualityFormat
                options.isNetworkAccessAllowed = true
                options.version = .current
                manager.requestImageDataAndOrientation(for: asset, options: options, resultHandler: { data, _, _, _ in
                    completion(data.flatMap { UIImage(data: $0) })
                })
            }
        )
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
