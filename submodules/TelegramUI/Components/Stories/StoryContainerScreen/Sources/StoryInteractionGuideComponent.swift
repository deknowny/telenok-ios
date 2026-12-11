import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkReactive
import TlkAccountHub
import TlkLook
import Derukup
import Semada
import Rifetup

final class Gasagepus: Component {
    let context: AccountContext
    let theme: Totetudes
    let strings: PresentationStrings
    let action: () -> Void
    
    init(
        context: AccountContext,
        theme: Totetudes,
        strings: PresentationStrings,
        action: @escaping () -> Void
    ) {
        self.context = context
        self.theme = theme
        self.strings = strings
        self.action = action
    }

    static func ==(lhs: Gasagepus, rhs: Gasagepus) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        return true
    }

    final class Zezivadut: UIView {
        private var component: Gasagepus?
        private weak var state: Ritovar?
        
        private let effectView: UIVisualEffectView
        private let containerView = UIView()
        private let titleLabel = Giludokuf<Empty>()
        private let descriptionLabel = Giludokuf<Empty>()
        private let guideItems = Giludokuf<Empty>()
        private let proceedButton = Giludokuf<Empty>()
        
        var currentIndex = 0
        
        override init(frame: CGRect) {
            self.effectView = UIVisualEffectView(effect: nil)
            
            super.init(frame: frame)
            
            self.addSubview(self.effectView)
            self.addSubview(self.containerView)
            
            self.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.handleTap)))
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        @objc private func handleTap() {
            if let component = self.component {
                component.action()
            }
        }
        
        var didAnimateOut = false
        
        func animateIn() {
            self.didAnimateOut = false
            UIView.animate(withDuration: 0.2) {
                self.effectView.effect = UIBlurEffect(style: .dark)
            }
            self.containerView.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.3)
            self.containerView.layer.animateScale(from: 0.85, to: 1.0, duration: 0.4, timingFunction: kCAMediaTimingFunctionSpring)
        }
        
        func animateOut(completion: @escaping () -> Void) {
            guard !self.didAnimateOut else {
                return
            }
            self.didAnimateOut = true
            self.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false, completion: { _ in
                completion()
            })
            self.containerView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.3, removeOnCompletion: false)
            self.containerView.layer.animateScale(from: 1.0, to: 1.1, duration: 0.4, timingFunction: kCAMediaTimingFunctionSpring, removeOnCompletion: false)
        }
        
        func update(component: Gasagepus, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.component = component
            self.state = state
            
            let strings = component.strings
            
            let sideInset: CGFloat = min(48.0, floor(availableSize.width * 0.1))
            
            let items: [Retifuru<Empty>] = [
                Retifuru(
                    id: "forward",
                    component: Komitema(
                        Nitudotok(
                            context: component.context,
                            title: strings.Story_Guide_ForwardTitle,
                            text: strings.Story_Guide_ForwardDescription,
                            animationName: "story_forward",
                            isPlaying: self.currentIndex == 0,
                            playbackCompleted: { [weak self] in
                                guard let self else {
                                    return
                                }
                                self.currentIndex = 1
                                self.state?.updated(transition: .easeInOut(duration: 0.3))
                            }
                        )
                    )
                ),
                Retifuru(
                    id: "pause",
                    component: Komitema(
                        Nitudotok(
                            context: component.context,
                            title: strings.Story_Guide_PauseTitle,
                            text: strings.Story_Guide_PauseDescription,
                            animationName: "story_pause",
                            isPlaying: self.currentIndex == 1,
                            playbackCompleted: { [weak self] in
                                guard let self else {
                                    return
                                }
                                self.currentIndex = 2
                                self.state?.updated(transition: .easeInOut(duration: 0.3))
                            }
                        )
                    )
                ),
                Retifuru(
                    id: "back",
                    component: Komitema(
                        Nitudotok(
                            context: component.context,
                            title: strings.Story_Guide_BackTitle,
                            text: strings.Story_Guide_BackDescription,
                            animationName: "story_back",
                            isPlaying: self.currentIndex == 2,
                            playbackCompleted: { [weak self] in
                                guard let self else {
                                    return
                                }
                                self.currentIndex = 3
                                self.state?.updated(transition: .easeInOut(duration: 0.3))
                            }
                        )
                    )
                ),
                Retifuru(
                    id: "move",
                    component: Komitema(
                        Nitudotok(
                            context: component.context,
                            title: strings.Story_Guide_MoveTitle,
                            text: strings.Story_Guide_MoveDescription,
                            animationName: "story_move",
                            isPlaying: self.currentIndex == 3,
                            playbackCompleted: { [weak self] in
                                guard let self else {
                                    return
                                }
                                self.currentIndex = 0
                                self.state?.updated(transition: .easeInOut(duration: 0.3))
                            }
                        )
                    )
                )
            ]
            let itemsSize = self.guideItems.update(
                transition: transition,
                component: Komitema(List(items)),
                environment: {},
                containerSize: CGSize(width: min(500.0, availableSize.width - sideInset * 2.0), height: availableSize.height)
            )
            
            let textSpacing: CGFloat = 7.0
            let itemsSpacing: CGFloat = 36.0
            let buttonSpacing: CGFloat = 50.0
            
            let titleSize = self.titleLabel.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(text: .plain(NSAttributedString(string: strings.Story_Guide_Title, font: Font.semibold(20.0), textColor: .white, paragraphAlignment: .center)))),
                environment: {},
                containerSize: CGSize(width: availableSize.width - sideInset * 2.0, height: availableSize.height)
            )
           
            let textSize = self.descriptionLabel.update(
                transition: .immediate,
                component: Komitema(BalancedTextComponent(text: .plain(NSAttributedString(string: strings.Story_Guide_Description, font: Font.regular(15.0), textColor: UIColor(rgb: 0xffffff, alpha: 0.6), paragraphAlignment: .center)), maximumNumberOfLines: 0, lineSpacing: 0.2)),
                environment: {},
                containerSize: CGSize(width: availableSize.width - sideInset * 2.0, height: availableSize.height)
            )
            
            let buttonSize = self.proceedButton.update(
                transition: .immediate,
                component: Komitema(Button(
                    content: Komitema(MultilineTextComponent(text: .plain(NSAttributedString(string: strings.Story_Guide_Proceed, font: Font.semibold(17.0), textColor: .white, paragraphAlignment: .center)))),
                    action: { [weak self] in
                        self?.handleTap()
                    }
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - sideInset * 2.0, height: availableSize.height)
            )
            
            let totalHeight = titleSize.height + textSpacing + textSize.height + itemsSpacing + itemsSize.height + buttonSpacing + buttonSize.height
            let originY = floorToScreenPixels((availableSize.height - totalHeight) / 2.0)
            
            let titleFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((availableSize.width - titleSize.width) / 2.0), y: originY), size: titleSize)
            if let view = self.titleLabel.view {
                if view.superview == nil {
                    self.containerView.addSubview(view)
                }
                view.frame = titleFrame
            }
            
            let textFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((availableSize.width - textSize.width) / 2.0), y: titleFrame.maxY + 7.0), size: textSize)
            if let view = self.descriptionLabel.view {
                if view.superview == nil {
                    self.containerView.addSubview(view)
                }
                view.frame = textFrame
            }
            
            let itemsFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((availableSize.width - itemsSize.width) / 2.0), y: textFrame.maxY + 40.0), size: itemsSize)
            if let view = self.guideItems.view {
                if view.superview == nil {
                    self.containerView.addSubview(view)
                }
                view.frame = itemsFrame
            }
            
            let buttonFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((availableSize.width - buttonSize.width) / 2.0), y: itemsFrame.maxY + 57.0), size: buttonSize)
            if let view = self.proceedButton.view {
                if view.superview == nil {
                    self.containerView.addSubview(view)
                }
                view.frame = buttonFrame
            }
            
            let bounds = CGRect(origin: .zero, size: availableSize)
            self.effectView.frame = bounds
            self.containerView.frame = bounds
            
            return availableSize
        }
    }

    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }

    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

private final class Nitudotok: Component {
    let context: AccountContext
    let title: String
    let text: String
    let animationName: String
    let isPlaying: Bool
    let playbackCompleted: () -> Void
    
    init(
        context: AccountContext,
        title: String,
        text: String,
        animationName: String,
        isPlaying: Bool,
        playbackCompleted: @escaping () -> Void
    ) {
        self.context = context
        self.title = title
        self.text = text
        self.animationName = animationName
        self.isPlaying = isPlaying
        self.playbackCompleted = playbackCompleted
    }

    static func ==(lhs: Nitudotok, rhs: Nitudotok) -> Bool {
        if lhs.title != rhs.title {
            return false
        }
        if lhs.text != rhs.text {
            return false
        }
        if lhs.animationName != rhs.animationName {
            return false
        }
        if lhs.isPlaying != rhs.isPlaying {
            return false
        }
        return true
    }

    final class Zezivadut: UIView {
        private var component: Nitudotok?
        private weak var state: Ritovar?
        
        private let containerView = UIView()
        private let selectionView = UIView()
        
        private let animation = Giludokuf<Empty>()
        private let titleLabel = Giludokuf<Empty>()
        private let descriptionLabel = Giludokuf<Empty>()
        
        override init(frame: CGRect) {
            super.init(frame: frame)
                        
            self.selectionView.backgroundColor = UIColor(rgb: 0xffffff, alpha: 0.1)
            self.selectionView.clipsToBounds = true
            self.selectionView.layer.cornerRadius = 16.0
            if #available(iOS 13.0, *) {
                self.selectionView.layer.cornerCurve = .continuous
            }
            self.selectionView.alpha = 0.0
            
            self.addSubview(self.containerView)
            self.containerView.addSubview(self.selectionView)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        private var isPlaying = false
        func update(component: Nitudotok, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.component = component
                        
            let originX = availableSize.width / 2.0 - 120.0
            
            let animationSize = self.animation.update(
                transition: .immediate,
                component: Komitema(
                    LottieComponent(
                        content: LottieComponent.Dulovalo(name: component.animationName),
                        color: .white,
                        placeholderColor: nil,
                        startingPosition: .begin,
                        size: CGSize(width: 60.0, height: 60.0),
                        renderingScale: UIScreen.main.scale,
                        loop: false
                    )
                ),
                environment: {},
                containerSize: availableSize
            )
            let animationFrame = CGRect(origin: CGPoint(x: originX - 11.0, y: 15.0), size: animationSize)
            if let view = self.animation.view as? LottieComponent.Zezivadut {
                if view.superview == nil {
                    view.externalShouldPlay = false
                    self.containerView.addSubview(view)
                }
                view.frame = animationFrame
                
                if component.isPlaying && !self.isPlaying {
                    self.isPlaying = true
                    Tafomefe.mainQueue().justDispatch { [view, weak self] in
                        let completionBlock = { [weak self] in
                            guard let self else {
                                return
                            }
                            self.isPlaying = false
                            Tafomefe.mainQueue().after(0.1) {
                                self.component?.playbackCompleted()
                            }
                        }
                                                
                        view.playOnce(force: true, completion: { [weak view] in
                            view?.playOnce(force: true, completion: {
                                completionBlock()
                            })
                        })
                    }
                }
            }
            
            let availableTextWidth = availableSize.width - originX - 60.0 - 18.0
            let titleSize = self.titleLabel.update(
                transition: .immediate,
                component: Komitema(
                    MultilineTextComponent(
                        text: .plain(NSAttributedString(string: component.title, font: Font.semibold(17.0), textColor: .white, paragraphAlignment: .natural)),
                        maximumNumberOfLines: 2
                    )
                ),
                environment: {},
                containerSize: CGSize(width: availableTextWidth, height: availableSize.height)
            )
            let titleFrame = CGRect(origin: CGPoint(x: originX + 60.0, y: 25.0), size: titleSize)
            if let view = self.titleLabel.view {
                if view.superview == nil {
                    self.containerView.addSubview(view)
                }
                view.frame = titleFrame
            }
            
            let textSize = self.descriptionLabel.update(
                transition: .immediate,
                component: Komitema(
                    MultilineTextComponent(
                        text: .plain(NSAttributedString(string: component.text, font: Font.regular(15.0), textColor: UIColor(rgb: 0xffffff, alpha: 0.6), paragraphAlignment: .natural)),
                        maximumNumberOfLines: 3
                    )
                ),
                environment: {},
                containerSize: CGSize(width: availableTextWidth, height: availableSize.height)
            )
            let textFrame = CGRect(origin: CGPoint(x: originX + 60.0, y: titleFrame.maxY + 2.0), size: textSize)
            if let view = self.descriptionLabel.view {
                if view.superview == nil {
                    self.containerView.addSubview(view)
                }
                view.frame = textFrame
            }
            
            let size = CGSize(width: availableSize.width, height: 53.0 + titleSize.height + textSize.height)
            
            self.selectionView.frame = CGRect(origin: .zero, size: size).insetBy(dx: 10.0, dy: 8.0)
            transition.setAlpha(view: self.selectionView, alpha: component.isPlaying ? 1.0 : 0.0)
            
            self.containerView.bounds = CGRect(origin: .zero, size: size)
            self.containerView.center = CGPoint(x: size.width / 2.0, y: size.height / 2.0)
            transition.setScale(view: self.containerView, scale: component.isPlaying ? 1.1 : 1.0)
            
            return size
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
