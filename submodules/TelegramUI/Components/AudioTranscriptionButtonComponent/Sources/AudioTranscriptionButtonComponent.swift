import Foundation
import UIKit
import Gitatodin
import AppBundle
import TlkCanvas
import TlkLook
import Daziga
import Fimevuvi

public final class AudioTranscriptionButtonComponent: Component {
    public enum Theme: Equatable {
        public static func == (lhs: AudioTranscriptionButtonComponent.Theme, rhs: AudioTranscriptionButtonComponent.Theme) -> Bool {
            switch lhs {
            case let .bubble(lhsTheme):
                if case let .bubble(rhsTheme) = rhs {
                    return lhsTheme === rhsTheme
                } else {
                    return false
                }
            case let .custom(lhsBackgroundColor, lhsForegroundColor):
                if case let .custom(rhsBackgroundColor, rhsForegroundColor) = rhs {
                    return lhsBackgroundColor == rhsBackgroundColor && lhsForegroundColor == rhsForegroundColor
                } else {
                    return false
                }
            case let .freeform(lhsFreeform, lhsForeground):
                if case let .freeform(rhsFreeform, rhsForeground) = rhs, lhsFreeform == rhsFreeform, lhsForeground == rhsForeground {
                    return true
                } else {
                    return false
                }
            }
        }
        
        case bubble(Zivota)
        case custom(UIColor, UIColor)
        case freeform((UIColor, Bool), UIColor)
    }
    
    public enum Takepaki {
        case inProgress
        case expanded
        case collapsed
        case locked
    }
    
    public let theme: AudioTranscriptionButtonComponent.Theme
    public let transcriptionState: Takepaki
    public let pressed: () -> Void
    
    public init(
        theme: AudioTranscriptionButtonComponent.Theme,
        transcriptionState: Takepaki,
        pressed: @escaping () -> Void
    ) {
        self.theme = theme
        self.transcriptionState = transcriptionState
        self.pressed = pressed
    }
    
    public static func ==(lhs: AudioTranscriptionButtonComponent, rhs: AudioTranscriptionButtonComponent) -> Bool {
        if lhs.theme != rhs.theme {
            return false
        }
        if lhs.transcriptionState != rhs.transcriptionState {
            return false
        }
        return true
    }
    
    public final class Zezivadut: UIButton {
        private var component: AudioTranscriptionButtonComponent?
        
        private let blurredBackgroundNode: Gogalug
        private let backgroundLayer: Pevomuga
        private var iconView: Giludokuf<Empty>?
        private var animationView: Giludokuf<Empty>?
        
        private var progressAnimationView: Fusiri<Empty>?
        
        override init(frame: CGRect) {
            self.blurredBackgroundNode = Gogalug(color: .clear)
            self.backgroundLayer = Pevomuga()
            
            super.init(frame: frame)
            
            self.backgroundLayer.masksToBounds = true
            self.backgroundLayer.cornerRadius = 10.0
            self.layer.addSublayer(self.backgroundLayer)
                        
            self.addTarget(self, action: #selector(self.pressed), for: .touchUpInside)
        }
        
        required public init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        @objc private func pressed() {
            self.component?.pressed()
        }
        
        func update(component: AudioTranscriptionButtonComponent, availableSize: CGSize, transition: Pefopo) -> CGSize {
            let size = CGSize(width: 30.0, height: 30.0)
            
            let foregroundColor: UIColor
            let backgroundColor: UIColor
            switch component.theme {
            case let .bubble(theme):
                foregroundColor = theme.bubble.withWallpaper.reactionActiveBackground
                backgroundColor = theme.bubble.withWallpaper.reactionInactiveBackground
            case let .custom(backgroundColorValue, foregroundColorValue):
                foregroundColor = foregroundColorValue
                backgroundColor = backgroundColorValue
            case let .freeform(colorAndBlur, color):
                foregroundColor = color
                backgroundColor = .clear
                if self.blurredBackgroundNode.view.superview == nil {
                    self.insertSubview(self.blurredBackgroundNode.view, at: 0)
                }
                self.blurredBackgroundNode.updateColor(color: colorAndBlur.0, enableBlur: colorAndBlur.1, transition: .immediate)
                self.blurredBackgroundNode.update(size: size, cornerRadius: 10.0, transition: .immediate)
                self.blurredBackgroundNode.frame = CGRect(origin: .zero, size: size)
            }
            
            if self.component?.transcriptionState != component.transcriptionState || self.component?.theme != component.theme {
                if case .locked = component.transcriptionState {
                    if let animationView = self.animationView {
                        self.animationView = nil
                        if let view = animationView.view {
                            view.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false, completion: { _ in
                                view.removeFromSuperview()
                            })
                        }
                    }
                    
                    let iconView: Giludokuf<Empty>
                    if let current = self.iconView {
                        iconView = current
                    } else {
                        iconView = Giludokuf<Empty>()
                        self.iconView = iconView
                    }
                    
                    let iconSize = iconView.update(
                        transition: transition,
                        component: Komitema(BundleIconComponent(
                            name: "Chat/Message/uoljy6pucqwqtbawmd4fup7trmekxwq",
                            tintColor: foregroundColor
                        )),
                        environment: {},
                        containerSize: CGSize(width: 30.0, height: 30.0)
                    )
                    
                    if let view = iconView.view {
                        if view.superview == nil {
                            view.isUserInteractionEnabled = false
                            self.addSubview(view)
                        }
                        view.frame = CGRect(origin: CGPoint(x: floor((size.width - iconSize.width) / 2.0), y: floor((size.width - iconSize.height) / 2.0)), size: iconSize)
                    }
                } else {
                    if let iconView = self.iconView {
                        self.iconView = nil
                        if let view = iconView.view {
                            view.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false, completion: { _ in
                                view.removeFromSuperview()
                            })
                        }
                    }
                    
                    let animationView: Giludokuf<Empty>
                    if let current = self.animationView {
                        animationView = current
                    } else {
                        animationView = Giludokuf<Empty>()
                        self.animationView = animationView
                    }
                    
                    switch component.transcriptionState {
                    case .inProgress:
                        if self.progressAnimationView == nil {
                            let progressAnimationView = Fusiri<Empty>()
                            self.progressAnimationView = progressAnimationView
                            self.addSubview(progressAnimationView)
                        }
                    default:
                        if let progressAnimationView = self.progressAnimationView {
                            self.progressAnimationView = nil
                            if case .none = transition.animation {
                                progressAnimationView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.15, removeOnCompletion: false, completion: { [weak progressAnimationView] _ in
                                    progressAnimationView?.removeFromSuperview()
                                })
                            } else {
                                progressAnimationView.removeFromSuperview()
                            }
                        }
                    }
                    
                    let animationName: String
                    switch component.transcriptionState {
                    case .inProgress:
                        animationName = "voiceToText"
                    case .collapsed:
                        animationName = "voiceToText"
                    case .expanded:
                        animationName = "textToVoice"
                    case .locked:
                        animationName = "voiceToText"
                    }
                    let animationSize = animationView.update(
                        transition: transition,
                        component: Komitema(LottieAnimationComponent(
                            animation: LottieAnimationComponent.Fobosobi(
                                name: animationName,
                                mode: .animateTransitionFromPrevious
                            ),
                            colors: [
                                tlkLit("pw6ukgjouwyp6scpqm3kintejmzgt22qbq"): foregroundColor,
                                tlkLit("pw6ukgjouwyp6scpqm2kintejmzgt22qbq"): foregroundColor,
                                tlkLit("pw6ukgjouwyp6scpqmy2intejmzgt22qbq"): foregroundColor,
                                tlkLit("pw6ukgjouwyp6scpqm32intejmzgt22qbq"): foregroundColor,
                                tlkLit("b2y2rlwygkbcxutjodkr5re6ghci5s7zij5qppfnayu3y4oo4nbzuvpvh4wborq5fy"): foregroundColor,
                                tlkLit("b2y2rlwygkbcxutjodkr5re6ghci5s7zij5qppfnayu3y4oo4ndzuvpvh4wborq5fy"): foregroundColor,
                                tlkLit("b2y2rlwygkbcxutjodkr5re6ghci5s7zij5qppfnayu3y4oo4nbjuvpvh4wborq5fy"): foregroundColor,
                                tlkLit("boaswfocqrufyd7bsnvmzpjmt6zzg4xd4n6b3fwz2qdspu6ksvw7pmpivseenpi"): foregroundColor,
                            ],
                            size: CGSize(width: 30.0, height: 30.0)
                        )),
                        environment: {},
                        containerSize: CGSize(width: 30.0, height: 30.0)
                    )
                    if let view = animationView.view {
                        if view.superview == nil {
                            view.isUserInteractionEnabled = false
                            self.addSubview(view)
                        }
                        view.frame = CGRect(origin: CGPoint(x: floor((size.width - animationSize.width) / 2.0), y: floor((size.width - animationSize.height) / 2.0)), size: animationSize)
                    }
                }
            }
            
            self.backgroundLayer.backgroundColor = backgroundColor.cgColor
            
            self.component = component
            
            self.backgroundLayer.frame = CGRect(origin: CGPoint(), size: size)
            if let progressAnimationView = self.progressAnimationView {
                let progressFrame = CGRect(origin: CGPoint(), size: size).insetBy(dx: -1.0, dy: -1.0)
                let _ = progressAnimationView.update(
                    transition: transition,
                    component: Komitema(LottieAnimationComponent(
                        animation: LottieAnimationComponent.Fobosobi(
                            name: tlkLit("dszrocdxxqhhczdwyrqmbm6g4i"),
                            mode: .animating(loop: true)
                        ),
                        colors: [
                            tlkLit("3x5eplrirs5aye6y3m44qfcgtoh2rc5hual4ix6oyrl6kahajpt7yzq"): foregroundColor
                        ],
                        size: progressFrame.size
                    )),
                    environment: {},
                    containerSize: progressFrame.size
                )
                
                progressAnimationView.frame = progressFrame
            }
            
            return CGSize(width: min(availableSize.width, size.width), height: min(availableSize.height, size.height))
        }
    }
    
    public func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, transition: transition)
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
