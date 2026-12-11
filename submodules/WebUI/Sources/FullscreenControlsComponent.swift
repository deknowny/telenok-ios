import Foundation
import UIKit
import TlkCanvas
import TKRender
import Gitatodin
import Fimevuvi
import Derukup
import Gazotot
import TlkAccountHub
import TlkLook
import Daziga
import Vulusefe

final class Mosivimum: Component {
    let context: AccountContext
    let strings: PresentationStrings
    let title: String
    let isVerified: Bool
    /// The bot's third-party verification icon (a custom emoji), drawn left of the title.
    let verificationIconFileId: Int64?
    let insets: UIEdgeInsets
    let statusBarStyle: Vedugek
    var hasBack: Bool
    /// False beside a side strip (iPhone Duo), where the owner draws the back/close button in the strip and the row
    /// keeps only the minimize and more buttons.
    let showsBackButton: Bool
    let backPressed: () -> Void
    let minimizePressed: () -> Void
    let morePressed: (TKDisplayNode, Sazopa?) -> Void

    init(
        context: AccountContext,
        strings: PresentationStrings,
        title: String,
        isVerified: Bool,
        verificationIconFileId: Int64?,
        insets: UIEdgeInsets,
        statusBarStyle: Vedugek,
        hasBack: Bool,
        showsBackButton: Bool = true,
        backPressed: @escaping () -> Void,
        minimizePressed: @escaping () -> Void,
        morePressed: @escaping (TKDisplayNode, Sazopa?) -> Void
    ) {
        self.context = context
        self.strings = strings
        self.title = title
        self.isVerified = isVerified
        self.verificationIconFileId = verificationIconFileId
        self.insets = insets
        self.statusBarStyle = statusBarStyle
        self.hasBack = hasBack
        self.showsBackButton = showsBackButton
        self.backPressed = backPressed
        self.minimizePressed = minimizePressed
        self.morePressed = morePressed
    }

    static func ==(lhs: Mosivimum, rhs: Mosivimum) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.title != rhs.title {
            return false
        }
        if lhs.isVerified != rhs.isVerified {
            return false
        }
        if lhs.verificationIconFileId != rhs.verificationIconFileId {
            return false
        }
        if lhs.insets != rhs.insets {
            return false
        }
        if lhs.statusBarStyle != rhs.statusBarStyle {
            return false
        }
        if lhs.hasBack != rhs.hasBack {
            return false
        }
        if lhs.showsBackButton != rhs.showsBackButton {
            return false
        }
        return true
    }

    final class Zezivadut: UIView {
        private let leftBackgroundView: Gifebef
        private let rightBackgroundView: Gifebef
        
        private let closeIcon = Giludokuf<Empty>()
        private let leftButton = Gumival()
        
        private let titleClippingView = UIView()
        private let title = Giludokuf<Empty>()
        private let credibility = Giludokuf<Empty>()
        private var verificationIcon: Giludokuf<Empty>?
        private let buttonTitle = Giludokuf<Empty>()
        private let minimizeButton = Giludokuf<Empty>()
        private let moreNode = MoreButtonNode(theme: defaultPresentationTheme, size: CGSize(width: 36.0, height: 36.0), encircled: false)
        
        private var displayTitle = true
        private var timer: Timer?
        
        private var component: Mosivimum?
        private weak var state: Ritovar?
        
        override init(frame: CGRect) {
            self.leftBackgroundView = Gifebef(color: nil)
            self.rightBackgroundView = Gifebef(color: nil)
            
            super.init(frame: frame)
            
            self.titleClippingView.clipsToBounds = true
            self.titleClippingView.isUserInteractionEnabled = false
            
            self.leftBackgroundView.clipsToBounds = true
            self.addSubview(self.leftBackgroundView)
            self.addSubview(self.leftButton)
            
            self.addSubview(self.titleClippingView)
            
            self.rightBackgroundView.clipsToBounds = true
            self.addSubview(self.rightBackgroundView)
            
            self.addSubview(self.moreNode.view)
            
            self.moreNode.updateColor(.white, transition: .immediate)
            
            self.leftButton.highligthedChanged = { [weak self] highlighted in
                guard let self else {
                    return
                }
                if highlighted {
                    if let view = self.closeIcon.view {
                        view.layer.removeAnimation(forKey: "opacity")
                        view.alpha = 0.6
                    }
                    if let view = self.buttonTitle.view {
                        view.layer.removeAnimation(forKey: "opacity")
                        view.alpha = 0.6
                    }
                } else {
                    if let view = self.closeIcon.view {
                        view.alpha = 1.0
                        view.layer.animateAlpha(from: 0.6, to: 1.0, duration: 0.2)
                    }
                    if let view = self.buttonTitle.view {
                        view.alpha = 1.0
                        view.layer.animateAlpha(from: 0.6, to: 1.0, duration: 0.2)
                    }
                }
            }
            self.leftButton.addTarget(self, action: #selector(self.closePressed), for: .touchUpInside)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        deinit {
            self.timer?.invalidate()
        }
        
        @objc private func closePressed() {
            guard let component = self.component else {
                return
            }
            component.backPressed()
        }
        
        @objc private func timerEvent() {
            self.timer?.invalidate()
            self.timer = nil
            
            self.displayTitle = false
            self.state?.updated(transition: .spring(duration: 0.3))
        }
        
        func update(component: Mosivimum, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            let isFirstTime = self.component == nil
            let previousComponent = self.component
            self.component = component
            self.state = state
                        
            let sideInset: CGFloat = 16.0
            let leftBackgroundSize = CGSize(width: 30.0, height: 30.0)
            let rightBackgroundSize = CGSize(width: 72.0, height: 30.0)
            
            let backgroundColor: UIColor = component.statusBarStyle == .Black ? UIColor(white: 0.7, alpha: 0.35) : UIColor(white: 0.45, alpha: 0.25)
            let textColor: UIColor = component.statusBarStyle == .Black ? UIColor(rgb: 0x808080) : .white
            
            self.leftBackgroundView.updateColor(color: backgroundColor, transition: transition.containedViewLayoutTransition)
            self.rightBackgroundView.updateColor(color: backgroundColor, transition: transition.containedViewLayoutTransition)
                        
            let rightBackgroundFrame = CGRect(origin: CGPoint(x: availableSize.width - component.insets.right - sideInset - rightBackgroundSize.width, y: 0.0), size: rightBackgroundSize)
            self.rightBackgroundView.update(size: rightBackgroundSize, cornerRadius: rightBackgroundFrame.height / 2.0, transition: transition.containedViewLayoutTransition)
            transition.setFrame(view: self.rightBackgroundView, frame: rightBackgroundFrame)
            
            var isAnimatingTextTransition = false
            self.moreNode.updateColor(textColor, transition: .immediate)
            
            var additionalLeftWidth: CGFloat = 0.0
            
            // Sized and dimmed as the pill's own verified check (14pt at 0.6, 2pt from the title) to sit with its 13pt
            // title; the chat header's 20pt would dwarf it.
            let verificationIconSpacing: CGFloat = 2.0
            let verificationIconAlpha: CGFloat = 0.6
            var verificationIconSize: CGSize?
            if let verificationIconFileId = component.verificationIconFileId {
                let verificationIcon: Giludokuf<Empty>
                if let current = self.verificationIcon {
                    verificationIcon = current
                } else {
                    verificationIcon = Giludokuf<Empty>()
                    self.verificationIcon = verificationIcon
                }
                verificationIconSize = verificationIcon.update(
                    transition: .immediate,
                    component: Komitema(EmojiStatusComponent(
                        context: component.context,
                        animationCache: component.context.animationCache,
                        animationRenderer: component.context.animationRenderer,
                        content: .animation(content: .customEmoji(fileId: verificationIconFileId), size: CGSize(width: 32.0, height: 32.0), placeholderColor: textColor.withMultipliedAlpha(0.2), themeColor: textColor, loopMode: .count(2)),
                        isVisibleForAnimations: true,
                        action: nil
                    )),
                    environment: {},
                    containerSize: CGSize(width: 14.0, height: 14.0)
                )
            } else if let verificationIcon = self.verificationIcon {
                self.verificationIcon = nil
                verificationIcon.view?.removeFromSuperview()
            }
            let leadingIconsWidth: CGFloat = verificationIconSize.flatMap { $0.width + verificationIconSpacing } ?? 0.0
            
            let titleSize = self.title.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(text: .plain(NSAttributedString(string: component.title, font: Font.with(size: 13.0, design: .round, weight: .semibold), textColor: textColor)))),
                environment: {},
                containerSize: availableSize
            )
            let titleFrame = CGRect(origin: CGPoint(x: self.displayTitle ? 3.0 + leadingIconsWidth : -titleSize.width - 15.0, y: floorToScreenPixels((leftBackgroundSize.height - titleSize.height) / 2.0)), size: titleSize)
            if let view = self.title.view {
                if view.superview == nil {
                    self.titleClippingView.addSubview(view)
                }
                
                if !view.alpha.isZero && !self.displayTitle {
                    isAnimatingTextTransition = true
                }
                
                transition.setFrame(view: view, frame: titleFrame)
                transition.setAlpha(view: view, alpha: self.displayTitle ? 1.0 : 0.0)
            }
            if let verificationIconSize, let view = self.verificationIcon?.view {
                let verificationIconFrame = CGRect(origin: CGPoint(x: titleFrame.minX - verificationIconSpacing - verificationIconSize.width, y: floorToScreenPixels((leftBackgroundSize.height - verificationIconSize.height) / 2.0)), size: verificationIconSize)
                if view.superview == nil {
                    view.isUserInteractionEnabled = false
                    view.alpha = self.displayTitle ? verificationIconAlpha : 0.0
                    self.titleClippingView.addSubview(view)
                    view.frame = verificationIconFrame
                }
                transition.setFrame(view: view, frame: verificationIconFrame)
                transition.setAlpha(view: view, alpha: self.displayTitle ? verificationIconAlpha : 0.0)
            }
            
            let buttonTitleUpdated = (previousComponent?.hasBack ?? false) != component.hasBack
            let animationMultiplier = !component.hasBack ? -1.0 : 1.0
            if buttonTitleUpdated && !self.displayTitle {
                isAnimatingTextTransition = true
                
                if let view = self.buttonTitle.view, let snapshotView = view.snapshotView(afterScreenUpdates: false) {
                    snapshotView.frame = view.frame
                    self.titleClippingView.addSubview(snapshotView)
                    snapshotView.layer.animatePosition(from: .zero, to: CGPoint(x: -(snapshotView.frame.width * 1.5) * animationMultiplier, y: 0.0), duration: 0.3, timingFunction: kCAMediaTimingFunctionSpring, removeOnCompletion: false, additive: true, completion: { _ in
                        snapshotView.removeFromSuperview()
                    })
                }
            }
                        
            let buttonTitleSize = self.buttonTitle.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(text: .plain(NSAttributedString(string: component.hasBack ? component.strings.Common_Back : component.strings.Common_Close, font: Font.with(size: 13.0, design: .round, weight: .semibold), textColor: textColor)))),
                environment: {},
                containerSize: availableSize
            )
            
            if self.displayTitle {
                additionalLeftWidth += leadingIconsWidth + titleSize.width + 10.0
            } else {
                additionalLeftWidth += buttonTitleSize.width + 10.0
            }
            
            let buttonTitleFrame = CGRect(origin: CGPoint(x: self.displayTitle ? leftBackgroundSize.width + additionalLeftWidth + 3.0 : 3.0, y: floorToScreenPixels((leftBackgroundSize.height - buttonTitleSize.height) / 2.0)), size: buttonTitleSize)
            if let view = self.buttonTitle.view {
                if view.superview == nil {
                    self.titleClippingView.addSubview(view)
                }
                transition.setFrame(view: view, frame: buttonTitleFrame)
                
                if buttonTitleUpdated {
                    view.layer.animatePosition(from: CGPoint(x: (view.frame.width * 1.5) * animationMultiplier, y: 0.0), to: .zero, duration: 0.3, timingFunction: kCAMediaTimingFunctionSpring, additive: true)
                }
            }
            
            if component.isVerified {
                let credibilitySize = self.credibility.update(
                    transition: .immediate,
                    component: Komitema(BundleIconComponent(name: "Instant View/i6c52wgowzv6s", tintColor: textColor)),
                    environment: {},
                    containerSize: availableSize
                )
                if let view = self.credibility.view {
                    if view.superview == nil {
                        view.alpha = 0.6
                        self.titleClippingView.addSubview(view)
                    }
                    let credibilityFrame = CGRect(origin: CGPoint(x: titleFrame.maxX + 2.0, y: floorToScreenPixels((leftBackgroundSize.height - credibilitySize.height) / 2.0)), size: credibilitySize)
                    transition.setFrame(view: view, frame: credibilityFrame)
                }
                if self.displayTitle {
                    additionalLeftWidth += credibilitySize.width + 2.0
                }
            }
                        
            var leftBackgroundTransition = transition
            if buttonTitleUpdated {
                leftBackgroundTransition = .spring(duration: 0.3)
            }
            
            let leftBackgroundFrame = CGRect(origin: CGPoint(x: sideInset + component.insets.left, y: 0.0), size: CGSize(width: leftBackgroundSize.width + additionalLeftWidth, height: leftBackgroundSize.height))
            self.leftBackgroundView.update(size: leftBackgroundFrame.size, cornerRadius: leftBackgroundSize.height / 2.0, transition: leftBackgroundTransition.containedViewLayoutTransition)
            leftBackgroundTransition.setFrame(view: self.leftBackgroundView, frame: leftBackgroundFrame)
            self.leftButton.frame = leftBackgroundFrame
            
            if isAnimatingTextTransition, self.titleClippingView.mask == nil {
                if let maskImage = generateGradientImage(size: CGSize(width: 42.0, height: 10.0), colors: [UIColor.clear, UIColor.black, UIColor.black, UIColor.clear], locations: [0.0, 0.1, 0.9, 1.0], direction: .horizontal) {
                    let maskView = UIImageView(image: maskImage.stretchableImage(withLeftCapWidth: 4, topCapHeight: 0))
                    self.titleClippingView.mask = maskView
                    maskView.frame = CGRect(origin: .zero, size: CGSize(width: self.titleClippingView.bounds.width, height: self.titleClippingView.bounds.height))
                }
            }
            
            transition.setFrame(view: self.titleClippingView, frame: CGRect(origin: CGPoint(x: sideInset + component.insets.left + leftBackgroundSize.height - 3.0, y: 0.0), size: CGSize(width: leftBackgroundFrame.width - leftBackgroundSize.height, height: leftBackgroundSize.height)))
            if let maskView = self.titleClippingView.mask {
                leftBackgroundTransition.setFrame(view: maskView, frame: CGRect(origin: .zero, size: CGSize(width: self.titleClippingView.bounds.width, height: self.titleClippingView.bounds.height)), completion: { _ in
                    self.titleClippingView.mask = nil
                })
            }
                
            let backButtonSize = self.closeIcon.update(
                transition: .immediate,
                component: Komitema(
                    LottieAnimationComponent(
                        animation: LottieAnimationComponent.Fobosobi(
                            name: tlkLit("dw4ryndqvepekqdl5btnznoq7u"),
                            mode: .animating(loop: false),
                            range: component.hasBack ? (0.5, 1.0) : (0.0, 0.5)
                        ),
                        colors: ["__allcolors__": textColor],
                        size: CGSize(width: 30.0, height: 30.0)
                    )
                ),
                environment: {},
                containerSize: CGSize(width: 30.0, height: 30.0)
            )
            if let view = self.closeIcon.view {
                if view.superview == nil {
                    view.isUserInteractionEnabled = false
                    self.addSubview(view)
                }
                let buttonFrame = CGRect(origin: CGPoint(x: leftBackgroundFrame.minX, y: 0.0), size: backButtonSize)
                transition.setFrame(view: view, frame: buttonFrame)
            }
            
            let minimizeButtonSize = self.minimizeButton.update(
                transition: .immediate,
                component: Komitema(Button(
                    content: Komitema(
                        BundleIconComponent(name: "Instant View/gsznsdk4kieghfv45joce", tintColor: textColor)
                    ),
                    action: { [weak self] in
                        guard let self, let component = self.component else {
                            return
                        }
                        component.minimizePressed()
                    }
                ).minSize(CGSize(width: 30.0, height: 30.0))),
                environment: {},
                containerSize: CGSize(width: 30.0, height: 30.0)
            )
            if let view = self.minimizeButton.view {
                if view.superview == nil {
                    self.addSubview(view)
                }
                let buttonFrame = CGRect(origin: CGPoint(x: rightBackgroundFrame.minX + 2.0, y: 0.0), size: minimizeButtonSize)
                transition.setFrame(view: view, frame: buttonFrame)
            }
                
            transition.setFrame(view: self.moreNode.view, frame: CGRect(origin: CGPoint(x: rightBackgroundFrame.maxX - 42.0, y: -4.0), size: CGSize(width: 36.0, height: 36.0)))
            self.moreNode.action = { [weak self] node, gesture in
                guard let self, let component = self.component else {
                    return
                }
                component.morePressed(node, gesture)
            }
            
            self.leftBackgroundView.isHidden = !component.showsBackButton
            self.leftButton.isHidden = !component.showsBackButton
            self.titleClippingView.isHidden = !component.showsBackButton
            self.closeIcon.view?.isHidden = !component.showsBackButton
            
            if isFirstTime {
                let timer = Timer(timeInterval: 2.5, target: self, selector: #selector(self.timerEvent), userInfo: nil, repeats: false)
                self.timer = timer
                RunLoop.main.add(timer, forMode: .common)
            }

            return CGSize(width: availableSize.width, height: leftBackgroundSize.height)
        }
        
        override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
            let result = super.hitTest(point, with: event)
            if result === self {
                return nil
            }
            return result
        }
    }

    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }

    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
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
