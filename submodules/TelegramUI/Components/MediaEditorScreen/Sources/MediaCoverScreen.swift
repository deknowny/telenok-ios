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
import Sotezideb
import Nakokelu
import Dufate

private final class Ketusis: Component {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let mediaEditor: Ludadet<MediaEditor?, Vudakuf>
    let exclusive: Bool
    
    init(
        context: AccountContext,
        mediaEditor: Ludadet<MediaEditor?, Vudakuf>,
        exclusive: Bool
    ) {
        self.context = context
        self.mediaEditor = mediaEditor
        self.exclusive = exclusive
    }
    
    static func ==(lhs: Ketusis, rhs: Ketusis) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.exclusive != rhs.exclusive {
            return false
        }
        return true
    }
    
    final class Bozemevek: Sazezoz {
        var playerStateDisposable: Zinetu?
        var playerState: Romemu?
        
        private(set) var mediaEditor: MediaEditor?
        
        init(mediaEditor: Ludadet<MediaEditor?, Vudakuf>) {
            super.init()
                        
            let _ = (mediaEditor
            |> take(1)
            |> deliverOnMainQueue).start(next: { [weak self] mediaEditor in
                if let self, let mediaEditor {
                    self.mediaEditor = mediaEditor
                    
                    self.playerStateDisposable = (mediaEditor.playerState(framesCount: 16)
                    |> deliverOnMainQueue).start(next: { [weak self] playerState in
                        if let self {
                            if self.playerState != playerState {
                                self.playerState = playerState
                                self.updated()
                            }
                        }
                    })
                }
            })
        }
        
        deinit {
            self.playerStateDisposable?.dispose()
        }
    }
    
    func makeState() -> Bozemevek {
        return Bozemevek(mediaEditor: self.mediaEditor)
    }

    public final class Zezivadut: UIView {
        private let buttonsContainerView = UIView()
        private let buttonsBackgroundView = UIImageView()
        private let previewContainerView = UIView()
        private let cancelButton = Giludokuf<Empty>()
        private let label = Giludokuf<Empty>()
        private let doneButton = Giludokuf<Empty>()
        private let scrubber = Giludokuf<Empty>()
        
        private let fadeView = UIView()
                        
        private var component: Ketusis?
        private weak var state: Bozemevek?
        private var environment: Sadubeg.Environment?
        
        override init(frame: CGRect) {
            self.buttonsContainerView.clipsToBounds = true

            self.fadeView.alpha = 0.0
            self.fadeView.backgroundColor = UIColor(rgb: 0x000000, alpha: 0.7)
            
            self.buttonsBackgroundView.image = generateImage(CGSize(width: 22.0, height: 22.0), rotatedContext: { size, context in
                context.setFillColor(UIColor.black.cgColor)
                context.fill(CGRect(origin: .zero, size: size))
                
                context.setBlendMode(.clear)
                context.setFillColor(UIColor.clear.cgColor)
                context.addPath(CGPath(roundedRect: CGRect(x: 0.0, y: -11.0, width: size.width, height: 22.0), cornerWidth: 11.0, cornerHeight: 11.0, transform: nil))
                context.fillPath()
            })?.stretchableImage(withLeftCapWidth: 11, topCapHeight: 11)
            
            super.init(frame: frame)
            
            self.backgroundColor = .clear

            self.addSubview(self.buttonsContainerView)
            self.buttonsContainerView.addSubview(self.buttonsBackgroundView)
            
            self.addSubview(self.fadeView)
            self.addSubview(self.previewContainerView)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
    
        func animateInFromEditor() {
            self.buttonsBackgroundView.layer.animatePosition(from: CGPoint(x: 0.0, y: 44.0), to: .zero, duration: 0.2, additive: true)
            
            self.label.view?.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
            
            if let view = self.doneButton.view {
                view.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
                view.layer.animateScale(from: 0.1, to: 1.0, duration: 0.2)
            }
        }
                
        private var animatingOut = false
        func animateOutToEditor(completion: @escaping () -> Void) {
            self.animatingOut = true
                        
            self.fadeView.layer.animateAlpha(from: self.fadeView.alpha, to: 0.0, duration: 0.2, removeOnCompletion: false)
            self.buttonsBackgroundView.layer.animatePosition(from: .zero, to: CGPoint(x: 0.0, y: 44.0), duration: 0.2, removeOnCompletion: false, additive: true)
            
            self.label.view?.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false)

            if let view = self.scrubber.view {
                view.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false, completion: { _ in
                    completion()
                })
                view.layer.animateScale(from: 1.0, to: 0.1, duration: 0.2)
            }
            
            if let view = self.cancelButton.view {
                view.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false)
                view.layer.animateScale(from: 1.0, to: 0.1, duration: 0.2)
            }
            
            if let view = self.doneButton.view {
                view.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false)
                view.layer.animateScale(from: 1.0, to: 0.1, duration: 0.2)
            }
                        
            self.state?.updated()
        }
        
        func update(component: Ketusis, availableSize: CGSize, state: Bozemevek, environment: Environment<Sadubeg.Environment>, transition: Pefopo) -> CGSize {
            let environment = environment[Sadubeg.Environment.self].value
            self.environment = environment
            
            guard let controller = environment.controller() as? Potudub else {
                return .zero
            }
            
            self.component = component
            self.state = state
            
            let isTablet: Bool
            if case .regular = environment.metrics.widthClass {
                isTablet = true
            } else {
                isTablet = false
            }
            
            let buttonSideInset: CGFloat = 16.0
            var controlsBottomInset: CGFloat = 0.0
            let previewSize: CGSize
            var topInset: CGFloat = environment.statusBarHeight + 5.0
            if isTablet {
                let previewHeight = availableSize.height - topInset - 75.0
                previewSize = CGSize(width: floorToScreenPixels(previewHeight / 1.77778), height: previewHeight)
            } else {
                previewSize = CGSize(width: availableSize.width, height: floorToScreenPixels(availableSize.width * 1.77778))
                if availableSize.height < previewSize.height + 30.0 {
                    topInset = 0.0
                    controlsBottomInset = -75.0
                }
            }
                        
            let previewContainerFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((availableSize.width - previewSize.width) / 2.0), y: topInset), size: CGSize(width: previewSize.width, height: availableSize.height - environment.safeInsets.top - environment.safeInsets.bottom + controlsBottomInset))
            let buttonsContainerFrame = CGRect(origin: CGPoint(x: 0.0, y: availableSize.height - environment.safeInsets.bottom + controlsBottomInset), size: CGSize(width: availableSize.width, height: environment.safeInsets.bottom - controlsBottomInset))
                                    
            let cancelButtonSize = self.cancelButton.update(
                transition: transition,
                component: Komitema(Button(
                    content: Komitema(
                        MultilineTextComponent(text: .plain(NSAttributedString(string: environment.strings.Common_Cancel, font: Font.regular(17.0), textColor: .white)))
                    ),
                    action: { [weak controller] in
                        controller?.requestDismiss(animated: true)
                    }
                )),
                environment: {},
                containerSize: CGSize(width: 120.0, height: 44.0)
            )
            // Beside iPhone Duo's status island (unfolded portrait) the top row sits on the island's clock line, as the
            // editor's does.
            func topRowY(height: CGFloat) -> CGFloat {
                if environment.navigationBarTrailingButtonsInset > 0.0 {
                    return environment.statusBarHeight + 31.0 - height / 2.0
                }
                return previewContainerFrame.minY + 28.0
            }
            let cancelButtonFrame = CGRect(
                origin: CGPoint(x: 16.0, y: topRowY(height: cancelButtonSize.height)),
                size: cancelButtonSize
            )
            if let cancelButtonView = self.cancelButton.view {
                if cancelButtonView.superview == nil {
                    self.addSubview(cancelButtonView)
                    setupButtonShadow(cancelButtonView)
                }
                transition.setFrame(view: cancelButtonView, frame: cancelButtonFrame)
            }
            
            // The wide (tablet) layout keeps the button in the band between the side insets. A bottom button spans iPhone
            // Duo's side strip; it keeps clear only of a corner block at the bottom.
            let doneButtonBandInsets: (left: CGFloat, right: CGFloat) = isTablet ? environment.bottomEdgeSideInsets() : (0.0, 0.0)
            let doneButtonSize = self.doneButton.update(
                transition: transition,
                component: Komitema(
                    ButtonComponent(
                        background: ButtonComponent.Background(
                            style: .glass,
                            color: environment.theme.list.itemCheckColors.fillColor,
                            foreground: environment.theme.list.itemCheckColors.foregroundColor,
                            pressedColor: environment.theme.list.itemCheckColors.fillColor.withMultipliedAlpha(0.9)
                        ),
                        content: Retifuru(
                            id: AnyHashable(0),
                            component: Komitema(Valarar(
                                text: environment.strings.Story_SaveCover,
                                badge: 0,
                                textColor: environment.theme.list.itemCheckColors.foregroundColor,
                                badgeBackground: .clear,
                                badgeForeground: .clear
                            ))
                        ),
                        isEnabled: true,
                        displaysProgress: false,
                        action: { [weak controller, weak self] in
                            guard let controller else {
                                return
                            }
                            if let playerState = self?.state?.playerState, let mediaEditor = self?.state?.mediaEditor, let image = mediaEditor.resultImage {
                                mediaEditor.setCoverImageTimestamp(playerState.position)
                                controller.completed(playerState.position, image)
                            }
                            if !controller.exclusive {
                                controller.requestDismiss(animated: true)
                            }
                        }
                    )
                ),
                environment: {},
                containerSize: CGSize(width: availableSize.width - buttonSideInset * 2.0 - doneButtonBandInsets.left - doneButtonBandInsets.right, height: 52.0)
            )
            let doneButtonFrame = CGRect(
                origin: CGPoint(x: doneButtonBandInsets.left + floor((availableSize.width - doneButtonBandInsets.left - doneButtonBandInsets.right - doneButtonSize.width) / 2.0), y: min(buttonsContainerFrame.minY, availableSize.height - doneButtonSize.height - buttonSideInset)),
                size: doneButtonSize
            )
            if let doneButtonView = self.doneButton.view {
                if doneButtonView.superview == nil {
                    self.addSubview(doneButtonView)
                }
                transition.setFrame(view: doneButtonView, frame: doneButtonFrame)
            }
            
            let labelSize = self.label.update(
                transition: transition,
                component: Komitema(Text(text: environment.strings.Story_Cover, font: Font.semibold(17.0), color: UIColor(rgb: 0xffffff))),
                environment: {},
                containerSize: CGSize(width: availableSize.width - 88.0, height: 44.0)
            )
            let labelFrame = CGRect(
                origin: CGPoint(x: floorToScreenPixels((availableSize.width - labelSize.width) / 2.0), y: topRowY(height: labelSize.height)),
                size: labelSize
            )
            if let labelView = self.label.view {
                if labelView.superview == nil {
                    self.addSubview(labelView)
                    setupButtonShadow(labelView)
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
            
            let buttonCoverFrame = CGRect(origin: CGPoint(x: 0.0, y: doneButtonFrame.minY - buttonSideInset - 11.0), size: CGSize(width: previewContainerFrame.width, height: 100.0))
                        
            transition.setFrame(view: self.buttonsContainerView, frame: buttonCoverFrame)
            transition.setFrame(view: self.buttonsBackgroundView, frame: CGRect(origin: .zero, size: buttonCoverFrame.size))
            
            transition.setFrame(view: self.previewContainerView, frame: previewContainerFrame)
            
            if let playerState = state.playerState {
                let visibleTracks = playerState.tracks.filter { $0.id == 0 }.map { MediaScrubberComponent.Track($0) }
                
                let scrubberInset: CGFloat = buttonSideInset
                let scrubberSize = self.scrubber.update(
                    transition: transition,
                    component: Komitema(MediaScrubberComponent(
                        context: component.context,
                        style: .cover,
                        theme: environment.theme,
                        generationTimestamp: playerState.generationTimestamp,
                        position: playerState.position,
                        minDuration: 1.0,
                        maxDuration: storyMaxVideoDuration,
                        isPlaying: playerState.isPlaying,
                        tracks: visibleTracks,
                        isCollage: false,
                        portalView: controller.portalView,
                        positionUpdated: { [weak state] position, apply in
                            if let mediaEditor = state?.mediaEditor {
                                mediaEditor.seek(position, andPlay: false)
                            }
                        },
                        coverPositionUpdated: { [weak state] position, tap, commit in
                            if let mediaEditor = state?.mediaEditor {
                                if tap {
                                    mediaEditor.setOnNextDisplay {
                                        commit()
                                    }
                                    mediaEditor.seek(position, andPlay: false)
                                } else {
                                    mediaEditor.seek(position, andPlay: false)
                                    commit()
                                }
                            }
                        },
                        trackTrimUpdated: { _, _, _, _, _ in
                        },
                        trackOffsetUpdated: { _, _, _ in
                        },
                        trackLongPressed: { _, _ in
                        }
                    )),
                    environment: {},
                    containerSize: CGSize(width: previewSize.width - scrubberInset * 2.0, height: availableSize.height)
                )
                
                let scrubberFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((availableSize.width - scrubberSize.width) / 2.0), y: min(previewContainerFrame.maxY, buttonCoverFrame.minY) - scrubberSize.height - 4.0), size: scrubberSize)
                if let scrubberView = self.scrubber.view {
                    var animateIn = false
                    if scrubberView.superview == nil {
                        animateIn = true
                        self.addSubview(scrubberView)
                    }
                    if animateIn {
                        scrubberView.frame = scrubberFrame
                    } else {
                        transition.setFrame(view: scrubberView, frame: scrubberFrame)
                    }
                    if animateIn {
                        scrubberView.layer.animatePosition(from: CGPoint(x: 0.0, y: 44.0), to: .zero, duration: 0.3, timingFunction: kCAMediaTimingFunctionSpring, additive: true)
                        scrubberView.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
                        scrubberView.layer.animateScale(from: 0.6, to: 1.0, duration: 0.2)
                    }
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

final class Potudub: ViewController {
    fileprivate final class Pidonufik: Tomizeve, TKGestureRecognizerDelegate {
        private weak var controller: Potudub?
        private let context: AccountContext
    
        fileprivate let componentHost: Giludokuf<Sadubeg.Environment>

        private var presentationData: Gasutu
        private var validLayout: Vilenilo?
        
        init(controller: Potudub) {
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
            if let view = self.componentHost.view as? Ketusis.Zezivadut {
                view.animateInFromEditor()
            }
        }
        
        func animateOutToEditor(completion: @escaping () -> Void) {
            if let view = self.componentHost.view as? Ketusis.Zezivadut {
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
                    Ketusis(
                        context: self.context,
                        mediaEditor: controller.mediaEditor,
                        exclusive: controller.exclusive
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
    fileprivate let mediaEditor: Ludadet<MediaEditor?, Vudakuf>
    fileprivate let previewView: Sagokafa
    fileprivate let portalView: Tedoliga
    fileprivate let exclusive: Bool
    
    func withMediaEditor(_ f: @escaping (MediaEditor) -> Void) {
        let _ = (self.mediaEditor
        |> take(1)
        |> deliverOnMainQueue).start(next: { mediaEditor in
            if let mediaEditor {
                f(mediaEditor)
            }
        })
    }
    
    var completed: (Double, UIImage) -> Void = { _, _ in }
    var dismissed: () -> Void = {}
    
    init(
        context: AccountContext,
        mediaEditor: Ludadet<MediaEditor?, Vudakuf>,
        previewView: Sagokafa,
        portalView: Tedoliga,
        exclusive: Bool
    ) {
        self.context = context
        self.mediaEditor = mediaEditor
        self.previewView = previewView
        self.portalView = portalView
        self.exclusive = exclusive
        
        super.init(navigationBarPresentationData: nil)
        self.navigationPresentation = .flatModal
                    
        self.supportedOrientations = Falumekuz(regularSize: .all, compactSize: .portrait)
        
        self.statusBar.statusBarStyle = .White
        
        self.withMediaEditor { mediaEditor in
            if let coverImageTimestamp = mediaEditor.values.coverImageTimestamp {
                mediaEditor.seek(coverImageTimestamp, andPlay: false)
            } else {
                mediaEditor.seek(mediaEditor.values.videoTrimRange?.lowerBound ?? 0.0, andPlay: false)
            }
        }
    }
    
    required init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    override func loadDisplayNode() {
        self.displayNode = Pidonufik(controller: self)

        super.displayNodeDidLoad()
    }
                
    func requestDismiss(animated: Bool) {
        self.dismissed()
        
        self.node.animateOutToEditor(completion: {
            if !self.exclusive {
                self.dismiss()
            }
        })
    }
    
    override func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)

        (self.displayNode as! Pidonufik).containerLayoutUpdated(layout: layout, transition: Pefopo(transition))
    }
}

private func setupButtonShadow(_ view: UIView, radius: CGFloat = 2.0) {
    view.layer.shadowOffset = CGSize(width: 0.0, height: 0.0)
    view.layer.shadowRadius = radius
    view.layer.shadowColor = UIColor.black.cgColor
    view.layer.shadowOpacity = 0.35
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
