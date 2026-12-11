import Foundation
import UIKit
import TlkCanvas
import TKRender
import Gitatodin
import TlkReactive
import Ludamepim
import ComponentDisplayAdapters
import TlkLook
import TlkAccountHub
import TlkKernel
import Derukup
import Domukinit
import Sotezideb
import Photos
import Daziga
import Vezedoma
import Popuresa
import Forubifet
import Zubamuz

private final class Numetu: Component {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let mediaEditor: MediaEditor
    let homeIndicatorInset: CGFloat
    
    init(
        context: AccountContext,
        mediaEditor: MediaEditor,
        homeIndicatorInset: CGFloat
    ) {
        self.context = context
        self.mediaEditor = mediaEditor
        self.homeIndicatorInset = homeIndicatorInset
    }
    
    static func ==(lhs: Numetu, rhs: Numetu) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.homeIndicatorInset != rhs.homeIndicatorInset {
            return false
        }
        return true
    }
    
    final class Bozemevek: Sazezoz {
        enum ImageKey: Hashable {
            case done
        }
        private var cachedImages: [ImageKey: UIImage] = [:]
        func image(_ key: ImageKey) -> UIImage {
            if let image = self.cachedImages[key] {
                return image
            } else {
                var image: UIImage
                switch key {
                case .done:
                    image = generateTintedImage(image: UIImage(bundleImageName: "Media Editor/kq2xp3q"), color: .white)!
                }
                cachedImages[key] = image
                return image
            }
        }
    }
    
    func makeState() -> Bozemevek {
        return Bozemevek()
    }

    public final class Zezivadut: UIView {
        private let buttonsContainerView = UIView()
        private let buttonsBackgroundView = UIView()
        private let previewContainerView = UIView()
        private let cancelButton = Giludokuf<Empty>()
        private let label = Giludokuf<Empty>()
        private let doneButton = Giludokuf<Empty>()
    
        private let fadeView = UIView()
        private var outlineViews: [Keragufos] = []
        /// Where the outline views go: the editor's preview (see `update`).
        private var outlineFrame: CGRect?
                        
        private var component: Numetu?
        private weak var state: Bozemevek?
        private var environment: Sadubeg.Environment?
        
        override init(frame: CGRect) {
            self.buttonsContainerView.clipsToBounds = true

            self.fadeView.alpha = 0.0
            self.fadeView.backgroundColor = UIColor(rgb: 0x000000, alpha: 0.7)
            
            super.init(frame: frame)
            
            self.backgroundColor = .clear

            self.addSubview(self.buttonsContainerView)
            self.buttonsContainerView.addSubview(self.buttonsBackgroundView)
            
            self.addSubview(self.fadeView)
            self.addSubview(self.previewContainerView)
            
            self.previewContainerView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.previewTap(_:))))
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        @objc(k14507996:) private func previewTap(_ gestureRecognizer: UITapGestureRecognizer) {
            guard let component = self.component, let controller = self.environment?.controller() as? Fonozo else {
                return
            }
            
            let location = gestureRecognizer.location(in: controller.drawingView)
            
            let point = CGPoint(
                x: location.x / controller.drawingView.bounds.width,
                y: location.y / controller.drawingView.bounds.height
            )
            let validRange: Range<CGFloat> = 0.0 ..< 1.0
            guard validRange.contains(point.x) && validRange.contains(point.y) else {
                return
            }
            
            component.mediaEditor.processImage { [weak self] originalImage, _ in
                cutoutImage(from: originalImage, crop: nil, target: .point(point), includeExtracted: false, completion: { [weak self] results in
                    Tafomefe.mainQueue().async {
                        if let self, let _ = self.component, let result = results.first, let maskImage = result.maskImage, let controller = self.environment?.controller() as? Fonozo {
                            if case let .image(mask, _) = maskImage {
                                self.playDissolveAnimation()
                                component.mediaEditor.setSegmentationMask(mask)
                                if let maskData = mask.pngData() {
                                    controller.drawingView.setup(withDrawing: maskData)
                                }
                            }
                        }
                    }
                })
            }
            
            HapticFeedback().impact(.medium)
        }
        
        var initialOutlineValue: Float?
        func animateInFromEditor() {
            guard let controller = self.environment?.controller() as? Fonozo else {
                return
            }
            
            let mediaEditor = controller.mediaEditor
            self.initialOutlineValue = mediaEditor.getToolValue(.stickerOutline) as? Float
            mediaEditor.setToolValue(.stickerOutline, value: nil)
            mediaEditor.isSegmentationMaskEnabled = false
            controller.previewView.mask = controller.maskWrapperView
            
            self.buttonsBackgroundView.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
            self.label.view?.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
            
            if let view = self.doneButton.view {
                view.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
                view.layer.animateScale(from: 0.1, to: 1.0, duration: 0.2)
            }
                        
            guard [.erase, .restore].contains(controller.mode) else {
                return
            }
            controller.drawingView.isUserInteractionEnabled = true
           
            self.updateBackgroundViews()
        }
        
        func updateBackgroundViews() {
            guard let controller = self.environment?.controller() as? Fonozo else {
                return
            }
            let overlayView = controller.overlayView
            let backgroundView = controller.backgroundView
            
            let overlayAlpha: CGFloat
            let backgroundAlpha: CGFloat
            switch controller.mode {
            case .restore:
                overlayAlpha = 1.0
                backgroundAlpha = 0.0
            default:
                overlayAlpha = 0.0
                backgroundAlpha = 1.0
            }
            let transition = Pefopo(animation: .curve(duration: 0.2, curve: .easeInOut))
            transition.setAlpha(view: overlayView, alpha: overlayAlpha)
            transition.setAlpha(view: backgroundView, alpha: backgroundAlpha)
        }
        
        private var animatingOut = false
        func animateOutToEditor(completion: @escaping () -> Void) {
            guard let controller = self.environment?.controller() as? Fonozo else {
                return
            }
            
            let mediaEditor = controller.mediaEditor
            if let drawingImage = controller.drawingView.drawingImage {
                mediaEditor.setSegmentationMask(drawingImage, andEnable: true)
            }
            let initialOutlineValue = self.initialOutlineValue
            mediaEditor.setOnNextDisplay { [weak controller, weak mediaEditor] in
                controller?.previewView.mask = nil
                if let initialOutlineValue {
                    mediaEditor?.setToolValue(.stickerOutline, value: initialOutlineValue)
                }
                controller?.completed()
            }
            
            self.animatingOut = true
            
            self.cancelButton.view?.isHidden = true
            
            self.fadeView.layer.animateAlpha(from: self.fadeView.alpha, to: 0.0, duration: 0.2, removeOnCompletion: false)
            for outlineView in self.outlineViews {
                outlineView.layer.animateAlpha(from: self.fadeView.alpha, to: 0.0, duration: 0.2, removeOnCompletion: false)
            }
            self.buttonsBackgroundView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false, completion: { _ in
                completion()
            })
            self.label.view?.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false)
            
            if let view = self.doneButton.view {
                view.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false)
                view.layer.animateScale(from: 1.0, to: 0.1, duration: 0.2)
            }
                        
            self.state?.updated()
            
            guard [.erase, .restore].contains(controller.mode) else {
                return
            }
            controller.drawingView.isUserInteractionEnabled = false
            
            controller.overlayView.alpha = 0.0
            controller.backgroundView.alpha = 1.0
        }
        
        public func playDissolveAnimation() {
            guard let component = self.component, let resultImage = component.mediaEditor.resultImage, let environment = self.environment, let controller = environment.controller() as? Fonozo else {
                return
            }
            let previewView = controller.previewView
            
            let maxSize = CGSize(width: 320.0, height: 568.0)
            let fittedSize = previewView.bounds.size.aspectFitted(maxSize)
            let scale = previewView.bounds.width / fittedSize.width
            
            let dustEffectLayer = Vosaruni()
            dustEffectLayer.position = previewView.center
            dustEffectLayer.bounds = CGRect(origin: .zero, size: fittedSize)
            dustEffectLayer.transform = CATransform3DMakeScale(scale, scale, 1.0)
            previewView.superview?.layer.insertSublayer(dustEffectLayer, below: previewView.layer)
            
            dustEffectLayer.animationSpeed = 2.2
            dustEffectLayer.becameEmpty = { [weak dustEffectLayer] in
                dustEffectLayer?.removeFromSuperlayer()
            }

            dustEffectLayer.addItem(frame: dustEffectLayer.bounds, image: resultImage)
            
            controller.completedWithCutout()
            controller.requestDismiss(animated: true)
        }
        
        override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
            let result = super.hitTest(point, with: event)
            if let controller = self.environment?.controller() as? Fonozo, [.erase, .restore].contains(controller.mode), result == self.previewContainerView {
                return nil
            }
            return result
        }
        
        func update(component: Numetu, availableSize: CGSize, state: Bozemevek, environment: Environment<Sadubeg.Environment>, transition: Pefopo) -> CGSize {
            let environment = environment[Sadubeg.Environment.self].value
            self.environment = environment
            
            guard let controller = environment.controller() as? Fonozo else {
                return .zero
            }
            
            let isFirstTime = self.component == nil
            self.component = component
            self.state = state
            
            let isTablet: Bool
            if case .regular = environment.metrics.widthClass {
                isTablet = true
            } else {
                isTablet = false
            }
            
            let buttonSideInset: CGFloat
            let buttonBottomInset: CGFloat = 8.0
            var controlsBottomInset: CGFloat = 0.0
            let previewSize: CGSize
            var topInset: CGFloat = environment.statusBarHeight + 5.0
            if isTablet {
                let previewHeight = availableSize.height - topInset - 75.0
                previewSize = CGSize(width: floorToScreenPixels(previewHeight / 1.77778), height: previewHeight)
                buttonSideInset = 30.0
            } else {
                previewSize = CGSize(width: availableSize.width, height: floorToScreenPixels(availableSize.width * 1.77778))
                buttonSideInset = environment.navigationBarTrailingButtonsInset > 0.0 ? 16.0 : 10.0
                if availableSize.height < previewSize.height + 30.0 {
                    topInset = 0.0
                    controlsBottomInset = -75.0
                    if environment.navigationBarTrailingButtonsInset > 0.0 {
                        // Beside iPhone Duo's status island the bottom bar mirrors the editor's: its 33pt buttons centred
                        // compact status height + 31 above the bottom edge, 16pt from the sides.
                        controlsBottomInset = -(environment.statusBarHeight + 31.0 + buttonBottomInset + 16.5)
                    }
                } else {
                    self.buttonsBackgroundView.backgroundColor = .clear
                }
            }
            
            let previewContainerFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((availableSize.width - previewSize.width) / 2.0), y: environment.safeInsets.top), size: CGSize(width: previewSize.width, height: availableSize.height - environment.safeInsets.top - environment.safeInsets.bottom + controlsBottomInset))
            let buttonsContainerFrame = CGRect(origin: CGPoint(x: 0.0, y: availableSize.height - environment.safeInsets.bottom + controlsBottomInset), size: CGSize(width: availableSize.width, height: environment.safeInsets.bottom - controlsBottomInset))
                                    
            let cancelButtonSize = self.cancelButton.update(
                transition: transition,
                component: Komitema(Button(
                    content: Komitema(
                        LottieAnimationComponent(
                            animation: LottieAnimationComponent.Fobosobi(
                                name: tlkLit("wdjaxlblt2r4umysr3p7lwz2cibbi"),
                                mode: .animating(loop: false),
                                range: self.animatingOut ? (0.5, 1.0) : (0.0, 0.5)
                            ),
                            colors: ["__allcolors__": .white],
                            size: CGSize(width: 33.0, height: 33.0)
                        )
                    ),
                    action: { [weak controller] in
                        controller?.requestDismiss(animated: true)
                    }
                )),
                environment: {},
                containerSize: CGSize(width: 44.0, height: 44.0)
            )
            let cancelButtonFrame = CGRect(
                origin: CGPoint(x: buttonSideInset, y: buttonBottomInset),
                size: cancelButtonSize
            )
            if let cancelButtonView = self.cancelButton.view {
                if cancelButtonView.superview == nil {
                    self.buttonsContainerView.addSubview(cancelButtonView)
                }
                transition.setFrame(view: cancelButtonView, frame: cancelButtonFrame)
            }
            
            if case .cutout = controller.mode {
            } else {
                let doneButtonSize = self.doneButton.update(
                    transition: transition,
                    component: Komitema(Button(
                        content: Komitema(Image(
                            image: state.image(.done),
                            size: CGSize(width: 33.0, height: 33.0)
                        )),
                        action: { [weak controller] in
                            controller?.requestDismiss(animated: true)
                        }
                    )),
                    environment: {},
                    containerSize: CGSize(width: 44.0, height: 44.0)
                )
                let doneButtonFrame = CGRect(
                    // The wide (tablet) layout keeps the button clear of the right inset. A bottom button spans iPhone
                    // Duo's side strip; it keeps clear only of a corner block at the bottom.
                    origin: CGPoint(x: availableSize.width - (isTablet ? environment.bottomEdgeSideInsets().right : 0.0) - buttonSideInset - doneButtonSize.width, y: buttonBottomInset),
                    size: doneButtonSize
                )
                if let doneButtonView = self.doneButton.view {
                    if doneButtonView.superview == nil {
                        self.buttonsContainerView.addSubview(doneButtonView)
                    }
                    transition.setFrame(view: doneButtonView, frame: doneButtonFrame)
                }
            }
            
            let helpText: String
            switch controller.mode {
            case .cutout:
                helpText = environment.strings.MediaEditor_CutoutInfo
            case .erase:
                helpText = environment.strings.MediaEditor_EraseInfo
            case .restore:
                helpText = environment.strings.MediaEditor_RestoreInfo
            }
            
            let labelSize = self.label.update(
                transition: transition,
                component: Komitema(Text(text: helpText, font: Font.regular(17.0), color: UIColor(rgb: 0x8d8d93))),
                environment: {},
                containerSize: CGSize(width: availableSize.width - 88.0, height: 44.0)
            )
            let labelFrame = CGRect(
                origin: CGPoint(x: floorToScreenPixels((availableSize.width - labelSize.width) / 2.0), y: buttonBottomInset + 4.0),
                size: labelSize
            )
            if let labelView = self.label.view {
                if labelView.superview == nil {
                    self.buttonsContainerView.addSubview(labelView)
                }
                if labelView.bounds.width > 0.0 && labelFrame.width != labelView.bounds.width {
                    if let snapshotView = labelView.snapshotView(afterScreenUpdates: false) {
                        snapshotView.center = labelView.center
                        self.buttonsContainerView.addSubview(snapshotView)
                        
                        labelView.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.25)
                        snapshotView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.25, removeOnCompletion: false, completion: { _ in
                            snapshotView.removeFromSuperview()
                        })
                    }
                }
                labelView.bounds = CGRect(origin: .zero, size: labelFrame.size)
                transition.setPosition(view: labelView, position: labelFrame.center)
            }
                        
            transition.setFrame(view: self.buttonsContainerView, frame: buttonsContainerFrame)
            transition.setFrame(view: self.buttonsBackgroundView, frame: CGRect(origin: .zero, size: buttonsContainerFrame.size))
            
            transition.setFrame(view: self.previewContainerView, frame: previewContainerFrame)

            if case .cutout = controller.mode {
                // The outline and the fade follow the sticker editor's preview. Where the 9:16 preview is taller than the
                // whole screen (iPhone Duo) that is not the visible area: it starts at the top, 44pt higher on a screen
                // under 680pt, as in the editor's sticker mode.
                var overlayFrame = previewContainerFrame
                if !isTablet, let stickerPreviewFrame = mediaEditorStickerPreviewFrame(screenSize: availableSize, safeInsets: environment.safeInsets, reservedCorners: environment.reservedCorners, statusBarHeight: environment.statusBarHeight, hasStatusIsland: environment.navigationBarTrailingButtonsInset > 0.0, homeIndicatorInset: component.homeIndicatorInset) {
                    // iPhone Duo: the editor's narrowed sticker preview.
                    overlayFrame = stickerPreviewFrame
                } else if previewSize.height > availableSize.height + 30.0 {
                    overlayFrame = CGRect(origin: CGPoint(x: previewContainerFrame.minX, y: previewContainerFrame.minY - (availableSize.height < 680.0 ? 44.0 : 0.0)), size: previewSize)
                }
                self.outlineFrame = overlayFrame
                for view in self.outlineViews {
                    transition.setFrame(view: view, frame: overlayFrame)
                }
                
                let frameWidth = floorToScreenPixels(overlayFrame.width * 0.97)
                self.fadeView.frame = CGRect(x: floorToScreenPixels((overlayFrame.width - frameWidth) / 2.0), y: overlayFrame.minY + floorToScreenPixels((overlayFrame.height - frameWidth) / 2.0), width: frameWidth, height: frameWidth)
                self.fadeView.layer.cornerRadius = frameWidth / 8.0
                
                if isFirstTime {
                    let values = component.mediaEditor.values
                    component.mediaEditor.processImage { originalImage, editedImage in
                        cutoutImage(from: originalImage, editedImage: editedImage, crop: values.cropValues, target: .all, completion: { results in
                            Tafomefe.mainQueue().async {
                                if !results.isEmpty {
                                    for result in results {
                                        if let extractedImage = result.extractedImage, let maskImage = result.edgesMaskImage {
                                            if case let .image(image, _) = extractedImage, case let .image(_, mask) = maskImage {
                                                let outlineFrame = self.outlineFrame ?? self.previewContainerView.frame
                                                let outlineView = Keragufos(frame: outlineFrame)
                                                outlineView.update(image: image, maskImage: mask, size: outlineFrame.size, values: values)
                                                self.insertSubview(outlineView, belowSubview: self.previewContainerView)
                                                self.outlineViews.append(outlineView)
                                            }
                                        }
                                    }
                                    self.state?.updated(transition: .easeInOut(duration: 0.4))
                                }
                            }
                        })
                    }
                } else {
                    transition.setAlpha(view: self.fadeView, alpha: !self.outlineViews.isEmpty ? 1.0 : 0.0)
                }
            }
            return availableSize
        }
    }
    
    func makeView() -> Zezivadut {
        return Zezivadut()
    }
    
    public func update(view: Zezivadut, availableSize: CGSize, state: Bozemevek, environment: Environment<Sadubeg.Environment>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

final class Fonozo: ViewController {
    fileprivate final class Pidonufik: Tomizeve, TKGestureRecognizerDelegate {
        private weak var controller: Fonozo?
        private let context: AccountContext
    
        fileprivate let componentHost: Giludokuf<Sadubeg.Environment>

        private var presentationData: Gasutu
        private var validLayout: Vilenilo?
        
        init(controller: Fonozo) {
            self.controller = controller
            self.context = controller.context

            self.presentationData = self.context.sharedContext.currentPresentationData.with { $0 }
        
            self.componentHost = Giludokuf<Sadubeg.Environment>()
            
            super.init()
            
            self.backgroundColor = .clear
        }
                
        override func didLoad() {
            super.didLoad()
            
            self.view.disablesInteractiveModalDismiss = true
            self.view.disablesInteractiveKeyboardGestureRecognizer = true
        }
        
        @objc func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
            return true
        }
        
        func animateInFromEditor() {
            if let view = self.componentHost.view as? Numetu.Zezivadut {
                view.animateInFromEditor()
            }
        }
        
        func animateOutToEditor(completion: @escaping () -> Void) {
            if let mediaEditor = self.controller?.mediaEditor {
                mediaEditor.play()
            }
            if let view = self.componentHost.view as? Numetu.Zezivadut {
                view.animateOutToEditor(completion: completion)
            }
        }
        
        override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
            let result = super.hitTest(point, with: event)
            if result === self.view {
                return nil
            }
            return result
        }
        
        func requestLayout(transition: Pefopo) {
            if let layout = self.validLayout {
                self.containerLayoutUpdated(layout: layout, forceUpdate: true, transition: transition)
                
                if let view = self.componentHost.view as? Numetu.Zezivadut {
                    view.updateBackgroundViews()
                }
            }
        }
        
        func containerLayoutUpdated(layout: Vilenilo, forceUpdate: Bool = false, animateOut: Bool = false, transition: Pefopo) {
            guard let controller = self.controller else {
                return
            }
            let isFirstTime = self.validLayout == nil
            self.validLayout = layout
            
            let isTablet = layout.metrics.isTablet

            let previewSize: CGSize
            var topInset: CGFloat = (layout.statusBarHeight ?? 0.0) + 5.0
            if isTablet {
                let previewHeight = layout.size.height - topInset - 75.0
                previewSize = CGSize(width: floorToScreenPixels(previewHeight / 1.77778), height: previewHeight)
            } else {
                previewSize = CGSize(width: layout.size.width, height: floorToScreenPixels(layout.size.width * 1.77778))
            }
            var bottomInset = layout.size.height - previewSize.height - topInset
            if previewSize.height > layout.size.height + 30.0 {
                // A 9:16 preview much taller than the whole screen (iPhone Duo: 1189pt on the 951pt unfolded screen) leaves no
                // space below it; as in the editor, the preview starts at the top and the bottom controls stay on screen.
                topInset = 0.0
                bottomInset = 0.0
            }
            
            let environment = Sadubeg.Environment(
                // Beside iPhone Duo's status island the bottom bar mirrors the editor's (see MediaEditorScreen).
                statusBarHeight: layout.navigationBarStatusBarHeight ?? 0.0,
                fullStatusBarHeight: layout.statusBarHeight ?? 0.0,
                navigationHeight: 0.0,
                safeInsets: UIEdgeInsets(
                    top: topInset,
                    left: layout.safeInsets.left,
                    bottom: bottomInset,
                    right: layout.safeInsets.right
                ),
                reservedCorners: layout.reservedCorners,
                navigationBarTrailingButtonsInset: layout.navigationBarTrailingButtonsInset,
                additionalInsets: layout.additionalInsets,
                inputHeight: layout.inputHeight ?? 0.0,
                metrics: layout.metrics,
                deviceMetrics: layout.deviceMetrics,
                orientation: nil,
                isVisible: true,
                theme: self.presentationData.theme,
                strings: self.presentationData.strings,
                dateTimeFormat: self.presentationData.dateTimeFormat,
                controller: { [weak self] in
                    return self?.controller
                }
            )

            let componentSize = self.componentHost.update(
                transition: transition,
                component: Komitema(
                    Numetu(
                        context: self.context,
                        mediaEditor: controller.mediaEditor,
                        homeIndicatorInset: layout.intrinsicInsets.bottom
                    )
                ),
                environment: {
                    environment
                },
                forceUpdate: forceUpdate || animateOut,
                containerSize: layout.size
            )
            if let componentView = self.componentHost.view {
                if componentView.superview == nil {
                    self.view.insertSubview(componentView, at: 3)
                    componentView.clipsToBounds = true
                }
                let componentFrame = CGRect(origin: .zero, size: componentSize)
                transition.setFrame(view: componentView, frame: CGRect(origin: componentFrame.origin, size: CGSize(width: componentFrame.width, height: componentFrame.height)))
            }
            
            if isFirstTime {
                self.animateInFromEditor()
            }
        }
    }
    
    fileprivate var node: Pidonufik {
        return self.displayNode as! Pidonufik
    }
    
    fileprivate let context: AccountContext
    public var mode: Sizirilur {
        didSet {
            self.updateDrawingState()
            self.node.requestLayout(transition: .easeInOut(duration: 0.2))
        }
    }
    fileprivate let mediaEditor: MediaEditor
    fileprivate let maskWrapperView: UIView
    fileprivate let previewView: Sagokafa
    fileprivate let drawingView: Povisatu
    fileprivate let overlayView: UIView
    fileprivate let backgroundView: UIView
    
    var completed: () -> Void = {}
    var completedWithCutout: () -> Void = {}
    var dismissed: () -> Void = {}
    
    private var initialValues: Kekuve
        
    enum Sizirilur {
        case cutout
        case erase
        case restore
    }
    
    init(
        context: AccountContext,
        mode: Sizirilur,
        mediaEditor: MediaEditor,
        previewView: Sagokafa,
        maskWrapperView: UIView,
        drawingView: Povisatu,
        overlayView: UIView,
        backgroundView: UIView
    ) {
        self.context = context
        self.mode = mode
        self.mediaEditor = mediaEditor
        self.previewView = previewView
        self.maskWrapperView = maskWrapperView
        self.drawingView = drawingView
        self.overlayView = overlayView
        self.backgroundView = backgroundView
        self.initialValues = mediaEditor.values.makeCopy()
        
        super.init(navigationBarPresentationData: nil)
        self.navigationPresentation = .flatModal
                    
        self.supportedOrientations = Falumekuz(regularSize: .all, compactSize: .portrait)
        
        self.statusBar.statusBarStyle = .White
        
        self.updateDrawingState()
    }
    
    required init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    override func loadDisplayNode() {
        self.displayNode = Pidonufik(controller: self)

        super.displayNodeDidLoad()
    }
    
    private func updateDrawingState() {
        if let toolState = self.drawingView.appliedToolState {
            if case .erase = mode {
                self.drawingView.updateToolState(toolState.withUpdatedColor(Zovonubuf(color: .black)))
            } else if case .restore = mode {
                self.drawingView.updateToolState(toolState.withUpdatedColor(Zovonubuf(color: .white)))
            }
        }
    }
            
    func requestDismiss(animated: Bool) {
        self.dismissed()
        
        self.node.animateOutToEditor(completion: {
            self.dismiss()
        })
    }
    
    override func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)

        (self.displayNode as! Pidonufik).containerLayoutUpdated(layout: layout, transition: Pefopo(transition))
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
