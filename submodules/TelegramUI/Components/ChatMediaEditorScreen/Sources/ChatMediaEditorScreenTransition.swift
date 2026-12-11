import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import Bizekur

public struct Tosepu {
    public var bottomControls: Doserevi
    public var previewFrame: CGRect?
    public var moveViewfinder: ((CGRect, Bool) -> Void)?

    public init(bottomControls: Doserevi, previewFrame: CGRect?, moveViewfinder: ((CGRect, Bool) -> Void)? = nil) {
        self.bottomControls = bottomControls
        self.previewFrame = previewFrame
        self.moveViewfinder = moveViewfinder
    }
}

public struct Loladufe {
    public var hasCameraButton: Bool
    public var returnToCamera: () -> Void
    public var discard: () -> Void
    public var bottomHandoff: (() -> Tosepu?)?
    public var bottomHandBack: (() -> Puvalelel?)?
    public var returnPreviewFrame: (() -> CGRect?)?
    public var moveViewfinder: ((CGRect, Bool) -> Void)?

    public init(hasCameraButton: Bool, returnToCamera: @escaping () -> Void, discard: @escaping () -> Void, bottomHandoff: (() -> Tosepu?)? = nil, bottomHandBack: (() -> Puvalelel?)? = nil, returnPreviewFrame: (() -> CGRect?)? = nil, moveViewfinder: ((CGRect, Bool) -> Void)? = nil) {
        self.hasCameraButton = hasCameraButton
        self.returnToCamera = returnToCamera
        self.discard = discard
        self.bottomHandoff = bottomHandoff
        self.bottomHandBack = bottomHandBack
        self.returnPreviewFrame = returnPreviewFrame
        self.moveViewfinder = moveViewfinder
    }
}

public enum Fepozeka: Equatable {
    case zoomToSource
    case continueSwipe
    case crossfade
}

public func chatMediaEditorGalleryOutStyle(hasSourceView: Bool, swipeOffset: CGFloat, velocity: CGFloat) -> Fepozeka {
    if hasSourceView {
        return .zoomToSource
    }
    if swipeOffset != 0.0 || velocity != 0.0 {
        return .continueSwipe
    }
    return .crossfade
}

public struct Nonesed {
    public var doneButton: ChatMediaEditorDoneButton
    public var hasSendMenu: Bool
    public var hasTimer: Bool
    public var timers: Kutodafu?
    public var presentTimerPicker: ((@escaping (Int32) -> Void) -> Void)?
    public var hasCoverButton: Bool
    public var covers: Ginuruve?
    public var editCover: ((CGSize, @escaping (UIImage) -> Void, @escaping () -> Void) -> Void)?
    public var hasLivePhotoButton: Bool
    public var livePhotos: Senemitod?
    public var sendWhenOnlineAvailable: Ludadet<Bool, Vudakuf>
    public var sendInProgress: Ludadet<Bool, Vudakuf>
    public var keepsDeselectedItems: Bool
    public var immediateThumbnail: UIImage?
    public var transitionHostView: () -> UIView?
    public var transitionView: (String) -> UIView?
    public var updateHiddenMedia: (String?) -> Void
    public var finishedTransitionIn: () -> Void
    public var willTransitionOut: () -> Void
    public var send: (_ uniqueId: String, _ silently: Bool, _ scheduleTime: Int32?, _ completion: @escaping () -> Void) -> Bool
    public var dismissAll: () -> Void
    public var camera: Loladufe?
    public var tabPolicy: Pigisav

    public init(
        doneButton: ChatMediaEditorDoneButton,
        hasSendMenu: Bool,
        hasTimer: Bool = false,
        timers: Kutodafu? = nil,
        presentTimerPicker: ((@escaping (Int32) -> Void) -> Void)? = nil,
        hasCoverButton: Bool = false,
        covers: Ginuruve? = nil,
        editCover: ((CGSize, @escaping (UIImage) -> Void, @escaping () -> Void) -> Void)? = nil,
        hasLivePhotoButton: Bool = false,
        livePhotos: Senemitod? = nil,
        sendWhenOnlineAvailable: Ludadet<Bool, Vudakuf>,
        sendInProgress: Ludadet<Bool, Vudakuf>,
        keepsDeselectedItems: Bool,
        immediateThumbnail: UIImage?,
        transitionHostView: @escaping () -> UIView?,
        transitionView: @escaping (String) -> UIView?,
        updateHiddenMedia: @escaping (String?) -> Void,
        finishedTransitionIn: @escaping () -> Void,
        willTransitionOut: @escaping () -> Void,
        send: @escaping (_ uniqueId: String, _ silently: Bool, _ scheduleTime: Int32?, _ completion: @escaping () -> Void) -> Bool,
        dismissAll: @escaping () -> Void,
        camera: Loladufe? = nil,
        tabPolicy: Pigisav = .standard
    ) {
        self.doneButton = doneButton
        self.hasSendMenu = hasSendMenu
        self.hasTimer = hasTimer
        self.timers = timers
        self.presentTimerPicker = presentTimerPicker
        self.hasCoverButton = hasCoverButton
        self.covers = covers
        self.editCover = editCover
        self.hasLivePhotoButton = hasLivePhotoButton
        self.livePhotos = livePhotos
        self.sendWhenOnlineAvailable = sendWhenOnlineAvailable
        self.sendInProgress = sendInProgress
        self.keepsDeselectedItems = keepsDeselectedItems
        self.immediateThumbnail = immediateThumbnail
        self.transitionHostView = transitionHostView
        self.transitionView = transitionView
        self.updateHiddenMedia = updateHiddenMedia
        self.finishedTransitionIn = finishedTransitionIn
        self.willTransitionOut = willTransitionOut
        self.send = send
        self.dismissAll = dismissAll
        self.camera = camera
        self.tabPolicy = tabPolicy
    }
}

public struct Rizinu: Equatable {
    public var position: CGPoint
    public var scale: CGPoint
}

public func chatMediaEditorGalleryTransitionMapping(bounds: CGRect, mediaFrame: CGRect, targetFrame: CGRect) -> Rizinu {
    guard mediaFrame.width > 0.0, mediaFrame.height > 0.0 else {
        return Rizinu(position: CGPoint(x: targetFrame.midX, y: targetFrame.midY), scale: CGPoint(x: 1.0, y: 1.0))
    }
    let scale = CGPoint(x: targetFrame.width / mediaFrame.width, y: targetFrame.height / mediaFrame.height)
    let position = CGPoint(
        x: targetFrame.midX - (mediaFrame.midX - bounds.midX) * scale.x,
        y: targetFrame.midY - (mediaFrame.midY - bounds.midY) * scale.y
    )
    return Rizinu(position: position, scale: scale)
}

/// The gallery transition's spring, telenok-main's JNWSpringAnimation with its exact numbers (owner hub 15568,
/// «анимации 1-в-1»): ChatMediaEditorScreenTransition.swift@591d0d8f40 chatMediaEditorAddSpringAnimations and
/// LegacyComponents/Sources/JNWSpringAnimation.m@591d0d8f40. ChatMediaEditorToolbarTabTests holds every value against
/// those literals and the keyframes against a copy of JNW's loop.
struct ChatMediaEditorGallerySpring: Equatable {
    var damping: CGFloat
    var mass: CGFloat
    var durationFactor: CGFloat

    /// Opening: damping 25, mass 0.8, duration factor 1.8.
    static let animatingIn = ChatMediaEditorGallerySpring(damping: 25.0, mass: 0.8, durationFactor: 1.8)
    /// Closing: damping 30, mass 0.8, duration factor 2.0.
    static let animatingOut = ChatMediaEditorGallerySpring(damping: 30.0, mass: 0.8, durationFactor: 2.0)
    /// JNWSpringAnimationDefaultStiffness = 300.f (never changed by the transition).
    static let stiffness: CGFloat = CGFloat(Float(300.0))
    /// JNWSpringAnimationKeyframeStep = 0.001f, a float literal kept in a CGFloat.
    static let keyframeStep: CGFloat = CGFloat(Float(0.001))
    /// JNWSpringAnimationMinimumThreshold = 0.0001f: a component is done within this share of its distance.
    static let minimumThreshold: CGFloat = CGFloat(Float(0.0001))

    /// The animation's duration: `interpolatedValues.count * JNWSpringAnimationKeyframeStep * TGAnimationSpeedFactor()
    /// * _durationFactor` (the speed factor is 1.0 on a device).
    func duration(keyframes: Int) -> Double {
        return Double(CGFloat(keyframes) * ChatMediaEditorGallerySpring.keyframeStep * 1.0 * self.durationFactor)
    }
}

/// JNWSpringAnimation's keyframes (valuesFromNumbers:toNumbers:map:): every component from its value to its target on
/// a damped oscillator, 1 ms apart, until each one moved and sits within 0.01 % of its distance of the target. The
/// inputs pass through `floatValue` and the running values start at zero, as in JNW.
func chatMediaEditorSpringSteps(from: [CGFloat], to: [CGFloat], damping: CGFloat, mass: CGFloat, stiffness: CGFloat = ChatMediaEditorGallerySpring.stiffness) -> [[CGFloat]] {
    guard from.count == to.count, !from.isEmpty, mass > 0.0 else {
        return []
    }
    // JNW's setDamping: a non-positive damping becomes 1.0.
    let b: CGFloat = damping <= 0.0 ? 1.0 : damping
    let m = mass
    let k = stiffness
    let fromValues = from.map { CGFloat(Float($0)) }
    let toValues = to.map { CGFloat(Float($0)) }
    let distances = zip(from, to).map { CGFloat(Float($1) - Float($0)) }
    let thresholds = distances.map { ChatMediaEditorGallerySpring.minimumThreshold * abs($0) }
    // JNWAngularFrequency.
    let w0 = sqrt(k / m)
    var frequency = sqrt(pow(w0, 2.0) - (pow(b, 2.0) / (4.0 * pow(m, 2.0))))
    if frequency.isNaN {
        frequency = 0.0
    }
    var current = [CGFloat](repeating: 0.0, count: from.count)
    var proposed = [CGFloat](repeating: 0.0, count: from.count)
    var result: [[CGFloat]] = []
    var elapsed: Double = 0.0
    let step = Double(ChatMediaEditorGallerySpring.keyframeStep)
    while result.count < 100_000 {
        var reached = true
        let t = CGFloat(elapsed)
        for i in 0 ..< from.count {
            // JNWAbsolutePosition = from + A - JNWRelativePosition (phi 0).
            let a = distances[i]
            let relative: CGFloat
            if a == 0.0 {
                relative = a
            } else {
                let ex = -b / (2.0 * m) * t
                relative = a * exp(ex) * cos(frequency * t + 0.0)
            }
            proposed[i] = fromValues[i] + a - relative
            if reached {
                // JNWThresholdReached(previous, proposed, final, threshold).
                reached = abs(proposed[i] - current[i]) <= thresholds[i] && abs(current[i] - toValues[i]) <= thresholds[i]
            }
        }
        if reached {
            break
        }
        current = proposed
        result.append(current)
        elapsed += step
    }
    return result
}

private func chatMediaEditorAddSpringAnimations(layer: CALayer, fromPosition: CGPoint, toPosition: CGPoint, fromScale: CGPoint, toScale: CGPoint, animatingIn: Bool, removeOnCompletion: Bool) {
    let spring: ChatMediaEditorGallerySpring = animatingIn ? .animatingIn : .animatingOut

    func make(_ keyPath: String, from: [CGFloat], to: [CGFloat], map: @escaping ([CGFloat]) -> Any) -> CAAnimation? {
        let steps = chatMediaEditorSpringSteps(from: from, to: to, damping: spring.damping, mass: spring.mass)
        guard !steps.isEmpty else {
            return nil
        }
        let animation = CAKeyframeAnimation(keyPath: keyPath)
        animation.values = steps.map(map)
        animation.duration = spring.duration(keyframes: steps.count)
        animation.isRemovedOnCompletion = removeOnCompletion
        animation.fillMode = .forwards
        return animation
    }
    if let animation = make("position", from: [fromPosition.x, fromPosition.y], to: [toPosition.x, toPosition.y], map: { NSValue(cgPoint: CGPoint(x: $0[0], y: $0[1])) }) {
        layer.add(animation, forKey: "chatMediaGalleryPosition")
    }
    if let animation = make(tlkLit("tjoi6r5utxvvblf7zn5bianumz6q"), from: [fromScale.x], to: [toScale.x], map: { NSNumber(value: Double($0[0])) }) {
        layer.add(animation, forKey: "chatMediaGalleryScaleX")
    }
    if let animation = make(tlkLit("tjoi6r5utxvvblf7zn5bianumz6a"), from: [fromScale.y], to: [toScale.y], map: { NSNumber(value: Double($0[0])) }) {
        layer.add(animation, forKey: "chatMediaGalleryScaleY")
    }
}

extension ChatMediaEditorScreen.Pidonufik {
    private func galleryChromeViews(excluding excluded: [UIView]) -> [UIView] {
        return self.view.subviews.filter { view in
            return view !== self.pagerView && !excluded.contains(where: { $0 === view })
        }
    }

    private func gallerySourceFrame(_ sourceView: UIView) -> CGRect {
        if let superview = sourceView.superview {
            return self.view.convert(sourceView.frame, from: superview)
        }
        return self.view.convert(sourceView.frame, from: nil)
    }

    private func installGalleryTransitionCopy(_ sourceView: UIView, sourceFrame: CGRect, mediaFrame: CGRect, page: UIView, aboveGallery: Bool) -> (view: UIView, mediaFrame: CGRect) {
        if let host = self.controller?.gallery?.transitionHostView(), let container = host.superview, host.window != nil {
            sourceView.frame = container.convert(sourceFrame, from: self.view)
            container.insertSubview(sourceView, aboveSubview: host)
            return (sourceView, container.convert(mediaFrame, from: page))
        }
        sourceView.frame = sourceFrame
        if aboveGallery {
            self.view.addSubview(sourceView)
        } else {
            self.view.insertSubview(sourceView, belowSubview: self.pagerView)
        }
        return (sourceView, self.view.convert(mediaFrame, from: page))
    }

    func galleryFocusedItemChanged() {
        guard self.isGalleryTransitionedIn, let gallery = self.controller?.gallery else {
            return
        }
        gallery.updateHiddenMedia(self.pageModel.currentItem.uniqueId)
    }

    func animateGalleryIn() {
        guard let gallery = self.controller?.gallery else {
            self.animateIn()
            return
        }
        let uniqueId = self.pageModel.currentItem.uniqueId
        let index = self.pageModel.currentIndex
        guard let page = self.pagerView.page(at: index), let sourceView = gallery.transitionView(uniqueId), let layout = self.validLayout else {
            self.isGalleryTransitionedIn = true
            gallery.updateHiddenMedia(uniqueId)
            if let handoff = gallery.camera?.bottomHandoff?() {
                self.animateInAdoptingBottomControls(handoff)
            } else {
                self.animateIn()
            }
            gallery.finishedTransitionIn()
            return
        }
        if page.thumbnailView.image == nil, let immediateThumbnail = gallery.immediateThumbnail {
            page.thumbnailView.image = immediateThumbnail
        }
        self.isGalleryTransitionedIn = true
        gallery.updateHiddenMedia(uniqueId)

        let sourceFrame = self.gallerySourceFrame(sourceView)
        let mediaFrame = self.restingPreviewFrame(layout: layout, mediaSize: self.previewMediaSize, isVideo: self.subject.isVideo)
        let scrollView = self.pagerView.scrollView
        let sourceInScroll = scrollView.convert(sourceFrame, from: self.view)
        let mapping = chatMediaEditorGalleryTransitionMapping(bounds: page.bounds, mediaFrame: mediaFrame, targetFrame: sourceInScroll)

        let (copyView, mediaInView) = self.installGalleryTransitionCopy(sourceView, sourceFrame: sourceFrame, mediaFrame: mediaFrame, page: page, aboveGallery: false)
        let copyMapping = chatMediaEditorGalleryTransitionMapping(bounds: copyView.bounds, mediaFrame: copyView.bounds, targetFrame: mediaInView)

        self.view.isUserInteractionEnabled = false
        CATransaction.begin()
        CATransaction.setCompletionBlock { [weak self, weak copyView] in
            copyView?.removeFromSuperview()
            guard let self else {
                return
            }
            self.view.isUserInteractionEnabled = true
            self.controller?.gallery?.finishedTransitionIn()
            self.transitionInFinished()
        }
        chatMediaEditorAddSpringAnimations(layer: page.layer, fromPosition: mapping.position, toPosition: page.layer.position, fromScale: mapping.scale, toScale: CGPoint(x: 1.0, y: 1.0), animatingIn: true, removeOnCompletion: true)
        chatMediaEditorAddSpringAnimations(layer: copyView.layer, fromPosition: copyView.layer.position, toPosition: copyMapping.position, fromScale: CGPoint(x: 1.0, y: 1.0), toScale: copyMapping.scale, animatingIn: true, removeOnCompletion: false)
        CATransaction.commit()

        page.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.07)
        self.layer.animate(from: UIColor.clear.cgColor, to: UIColor.black.cgColor, keyPath: "backgroundColor", timingFunction: CAMediaTimingFunctionName.linear.rawValue, duration: 0.15)
        for view in self.galleryChromeViews(excluding: [copyView]) {
            view.layer.animateAlpha(from: 0.0, to: view.alpha, duration: 0.15)
        }
    }

    func animateGalleryOut(velocity: CGFloat, completion: @escaping () -> Void) {
        guard let gallery = self.controller?.gallery else {
            self.animateOut(completion: completion)
            return
        }
        let handBack = gallery.camera?.bottomHandBack?()
        let returnPreviewFrame = gallery.camera?.returnPreviewFrame?()
        gallery.willTransitionOut()
        self.captionPanelView?.onAnimateOut()
        self.view.endEditing(true)
        self.mediaEditor.stop()
        self.resetCurrentPageZoom()

        let uniqueId = self.pageModel.currentItem.uniqueId
        let index = self.pageModel.currentIndex
        let finish: () -> Void = {
            gallery.updateHiddenMedia(nil)
            completion()
        }
        guard let page = self.pagerView.page(at: index), let sourceView = gallery.transitionView(uniqueId), let layout = self.validLayout else {
            switch chatMediaEditorGalleryOutStyle(hasSourceView: false, swipeOffset: self.swipeOffset, velocity: velocity) {
            case .crossfade:
                if let handBack {
                    self.animateOutHandingBack(handBack, previewFrame: returnPreviewFrame, completion: finish)
                } else {
                    self.animateOut(completion: finish)
                }
            case .zoomToSource, .continueSwipe:
                self.animateOutAfterSwipe(velocity: velocity, completion: finish)
            }
            return
        }
        let sourceFrame = self.gallerySourceFrame(sourceView)
        let mediaFrame = self.restingPreviewFrame(layout: layout, mediaSize: self.previewMediaSize, isVideo: self.subject.isVideo)
        let scrollView = self.pagerView.scrollView
        let sourceInScroll = scrollView.convert(sourceFrame, from: self.view)
        let mapping = chatMediaEditorGalleryTransitionMapping(bounds: page.bounds, mediaFrame: mediaFrame, targetFrame: sourceInScroll)

        let (copyView, mediaInView) = self.installGalleryTransitionCopy(sourceView, sourceFrame: sourceFrame, mediaFrame: mediaFrame, page: page, aboveGallery: true)
        let copyMapping = chatMediaEditorGalleryTransitionMapping(bounds: copyView.bounds, mediaFrame: copyView.bounds, targetFrame: mediaInView)

        self.view.isUserInteractionEnabled = false
        CATransaction.begin()
        CATransaction.setCompletionBlock { [weak copyView] in
            copyView?.removeFromSuperview()
            finish()
        }
        let fromPosition = page.layer.presentation()?.position ?? page.layer.position
        chatMediaEditorAddSpringAnimations(layer: page.layer, fromPosition: fromPosition, toPosition: mapping.position, fromScale: CGPoint(x: 1.0, y: 1.0), toScale: mapping.scale, animatingIn: false, removeOnCompletion: false)
        chatMediaEditorAddSpringAnimations(layer: copyView.layer, fromPosition: copyMapping.position, toPosition: copyView.layer.position, fromScale: copyMapping.scale, toScale: CGPoint(x: 1.0, y: 1.0), animatingIn: false, removeOnCompletion: false)
        CATransaction.commit()

        page.layer.animateAlpha(from: page.alpha, to: 0.0, duration: 0.1, removeOnCompletion: false)
        let backgroundColor = self.backgroundColor ?? .black
        self.backgroundColor = .clear
        self.layer.animate(from: backgroundColor.cgColor, to: UIColor.clear.cgColor, keyPath: "backgroundColor", timingFunction: CAMediaTimingFunctionName.linear.rawValue, duration: 0.2)
        for view in self.galleryChromeViews(excluding: [copyView]) {
            view.layer.animateAlpha(from: view.alpha, to: 0.0, duration: 0.2, removeOnCompletion: false)
        }
        self.animateBottomControlsOut(duration: 0.2)
    }

    private var bottomControlsView: Letoverab.Zezivadut? {
        return self.toolbar.view as? Letoverab.Zezivadut
    }

    var blurFadedChromeViews: [UIView] {
        return [self.recipientArrowView, self.recipientLabel, self.captionContainerView, self.cameraButton, self.selectionCounterButton, self.selectionCheckButton].compactMap { $0 }
    }

    private func chromeViewsOutsideBottomControls(keepingPager: Bool) -> [UIView] {
        let toolbarView = self.toolbar.view
        let pagerView = self.pagerView
        let blurFaded = self.blurFadedChromeViews
        return self.view.subviews.filter { view in view !== toolbarView && !(keepingPager && view === pagerView) && !blurFaded.contains(where: { $0 === view }) }
    }

    private func currentPageMorphTarget() -> (UIView, CGRect)? {
        guard let page = self.pagerView.page(at: self.pageModel.currentIndex), let layout = self.validLayout else {
            return nil
        }
        let mediaFrame = self.restingPreviewFrame(layout: layout, mediaSize: self.previewMediaSize, isVideo: self.subject.isVideo)
        return (page, self.view.convert(mediaFrame, to: nil))
    }

    func animateInAdoptingBottomControls(_ handoff: Tosepu) {
        guard let bottomControlsView = self.bottomControlsView else {
            self.animateIn()
            return
        }
        let morph = handoff.previewFrame.flatMap { previewFrame in self.currentPageMorphTarget().map { ($0.0, $0.1, previewFrame) } }
        let backgroundColor = self.backgroundColor ?? .black
        self.layer.animate(from: UIColor.clear.cgColor, to: backgroundColor.cgColor, keyPath: "backgroundColor", timingFunction: CAMediaTimingFunctionName.linear.rawValue, duration: 0.25)
        for view in self.chromeViewsOutsideBottomControls(keepingPager: morph != nil) {
            view.layer.animateAlpha(from: 0.0, to: view.alpha, duration: 0.25)
        }
        for view in self.blurFadedChromeViews where view.alpha > 0.0 {
            mediaEditorFadeWithBlur(view: view, isIn: true)
        }
        if let (page, contentFrame, previewFrame) = morph {
            mediaEditorAnimatePreviewMorph(view: page, contentFrame: contentFrame, cameraFrame: previewFrame, toCamera: false)
            handoff.moveViewfinder?(contentFrame, true)
        }
        bottomControlsView.adopt(handoff.bottomControls)
        Tafomefe.mainQueue().after(mediaEditorBottomControlsHandoffMoveDuration, { [weak self] in
            self?.transitionInFinished()
        })
    }

    func animateOutHandingBack(_ handBack: Puvalelel, previewFrame: CGRect?, completion: @escaping () -> Void) {
        guard let bottomControlsView = self.bottomControlsView else {
            self.animateOut(completion: completion)
            return
        }
        let backgroundColor = self.backgroundColor ?? .black
        self.backgroundColor = .clear
        self.layer.animate(from: backgroundColor.cgColor, to: UIColor.clear.cgColor, keyPath: "backgroundColor", timingFunction: CAMediaTimingFunctionName.linear.rawValue, duration: 0.2)
        let morph = previewFrame.flatMap { previewFrame in self.currentPageMorphTarget().map { ($0.0, $0.1, previewFrame) } }
        for view in self.chromeViewsOutsideBottomControls(keepingPager: morph != nil) {
            view.layer.animateAlpha(from: view.alpha, to: 0.0, duration: 0.2, removeOnCompletion: false)
        }
        for view in self.blurFadedChromeViews where view.alpha > 0.0 {
            mediaEditorFadeWithBlur(view: view, isIn: false)
        }
        if let (page, contentFrame, previewFrame) = morph {
            mediaEditorAnimatePreviewMorph(view: page, contentFrame: contentFrame, cameraFrame: previewFrame, toCamera: true)
            self.controller?.gallery?.camera?.moveViewfinder?(contentFrame, false)
            self.pagerView.layer.animateAlpha(from: self.pagerView.alpha, to: 0.0, duration: 0.2, delay: mediaEditorBottomControlsHandoffMoveDuration - 0.2, removeOnCompletion: false)
        }
        bottomControlsView.handBack(handBack)
        Tafomefe.mainQueue().after(mediaEditorBottomControlsHandoffMoveDuration, {
            completion()
        })
    }

    func animateBottomControlsOut(duration: Double) {
        (self.toolbar.view as? Letoverab.Zezivadut)?.animateOutAsWhole(duration: duration)
    }

    func animateGalleryOutAfterSend(completion: @escaping () -> Void) {
        guard let gallery = self.controller?.gallery else {
            self.animateOut(completion: completion)
            return
        }
        self.animateOut(completion: {
            gallery.updateHiddenMedia(nil)
            completion()
        })
    }

    func gallerySendSnapshotView() -> UIView? {
        let containerView = self.previewContainerView
        guard containerView.window != nil, let snapshotView = containerView.snapshotView(afterScreenUpdates: true) else {
            return nil
        }
        snapshotView.frame = containerView.convert(containerView.bounds, to: nil)
        Tafomefe.mainQueue().after(0.1) { [weak self] in
            self?.pagerView.alpha = 0.01
        }
        return snapshotView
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
