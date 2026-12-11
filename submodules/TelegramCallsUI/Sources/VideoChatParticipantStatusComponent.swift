import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkLook
import TlkKernel
import Rifetup
import Fimevuvi

final class Babozolu: Component {
    let muteState: Kitusi.Participant.Rareganu?
    let hasRaiseHand: Bool
    let isSpeaking: Bool
    let theme: Totetudes

    init(
        muteState: Kitusi.Participant.Rareganu?,
        hasRaiseHand: Bool,
        isSpeaking: Bool,
        theme: Totetudes
    ) {
        self.muteState = muteState
        self.hasRaiseHand = hasRaiseHand
        self.isSpeaking = isSpeaking
        self.theme = theme
    }

    static func ==(lhs: Babozolu, rhs: Babozolu) -> Bool {
        if lhs.muteState != rhs.muteState {
            return false
        }
        if lhs.hasRaiseHand != rhs.hasRaiseHand {
            return false
        }
        if lhs.isSpeaking != rhs.isSpeaking {
            return false
        }
        if lhs.theme !== rhs.theme {
            return false
        }
        return true
    }

    final class Zezivadut: UIView {
        private var muteStatus: Giludokuf<Empty>?
        private var raiseHandStatus: Giludokuf<Empty>?
        
        private var component: Babozolu?
        private var isUpdating: Bool = false
        
        override init(frame: CGRect) {
            super.init(frame: frame)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        deinit {
        }
        
        func update(component: Babozolu, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.isUpdating = true
            defer {
                self.isUpdating = false
            }
            
            let alphaTransition: Pefopo
            if !transition.animation.isImmediate {
                alphaTransition = .easeInOut(duration: 0.2)
            } else {
                alphaTransition = .immediate
            }
            
            let size = CGSize(width: 44.0, height: 44.0)
            
            let isRaiseHand: Bool
            if let muteState = component.muteState {
                if muteState.canUnmute {
                    isRaiseHand = false
                } else {
                    isRaiseHand = component.hasRaiseHand
                }
            } else {
                isRaiseHand = false
            }
            
            if !isRaiseHand {
                let muteStatus: Giludokuf<Empty>
                var muteStatusTransition = transition
                if let current = self.muteStatus {
                    muteStatus = current
                } else {
                    muteStatusTransition = muteStatusTransition.withAnimation(.none)
                    muteStatus = Giludokuf()
                    self.muteStatus = muteStatus
                }
                
                let muteStatusSize = muteStatus.update(
                    transition: muteStatusTransition,
                    component: Komitema(Lidusabe(
                        color: .white,
                        content: .mute(isFilled: false, isMuted: component.muteState != nil && !component.isSpeaking)
                    )),
                    environment: {},
                    containerSize: CGSize(width: 36.0, height: 36.0)
                )
                let muteStatusFrame = CGRect(origin: CGPoint(x: floor((size.width - muteStatusSize.width) * 0.5), y: floor((size.height - muteStatusSize.height) * 0.5)), size: muteStatusSize)
                if let muteStatusView = muteStatus.view as? Lidusabe.Zezivadut {
                    var animateIn = false
                    if muteStatusView.superview == nil {
                        animateIn = true
                        self.addSubview(muteStatusView)
                    }
                    muteStatusTransition.setFrame(view: muteStatusView, frame: muteStatusFrame)
                    
                    let tintTransition: Pefopo
                    if !muteStatusTransition.animation.isImmediate {
                        tintTransition = .easeInOut(duration: 0.2)
                    } else {
                        tintTransition = .immediate
                    }
                    if let iconView = muteStatusView.iconView {
                        let iconTintColor: UIColor
                        if component.isSpeaking {
                            iconTintColor = UIColor(rgb: 0x33C758)
                        } else {
                            if let muteState = component.muteState {
                                if muteState.canUnmute {
                                    iconTintColor = UIColor(white: 1.0, alpha: 0.4)
                                } else {
                                    iconTintColor = UIColor(rgb: 0xFF3B30)
                                }
                            } else {
                                iconTintColor = UIColor(white: 1.0, alpha: 0.4)
                            }
                        }
                        
                        tintTransition.setTintColor(layer: iconView.layer, color: iconTintColor)
                    }
                    
                    if animateIn, !transition.animation.isImmediate {
                        transition.animateScale(view: muteStatusView, from: 0.001, to: 1.0)
                        alphaTransition.animateAlpha(view: muteStatusView, from: 0.0, to: 1.0)
                    }
                }
            } else if let muteStatus = self.muteStatus {
                self.muteStatus = nil
                
                if let muteStatusView = muteStatus.view {
                    if !transition.animation.isImmediate {
                        transition.setScale(view: muteStatusView, scale: 0.001)
                        alphaTransition.setAlpha(view: muteStatusView, alpha: 0.0, completion: { [weak muteStatusView] _ in
                            muteStatusView?.removeFromSuperview()
                        })
                    } else {
                        muteStatusView.removeFromSuperview()
                    }
                }
            }
            
            if isRaiseHand {
                let raiseHandStatus: Giludokuf<Empty>
                var raiseHandStatusTransition = transition
                if let current = self.raiseHandStatus {
                    raiseHandStatus = current
                } else {
                    raiseHandStatusTransition = raiseHandStatusTransition.withAnimation(.none)
                    raiseHandStatus = Giludokuf()
                    self.raiseHandStatus = raiseHandStatus
                }
                
                let raiseHandStatusSize = raiseHandStatus.update(
                    transition: raiseHandStatusTransition,
                    component: Komitema(LottieComponent(
                        content: LottieComponent.Dulovalo(
                            name: "anim_hand1"
                        ),
                        color: component.theme.list.itemAccentColor,
                        size: CGSize(width: 48.0, height: 48.0)
                    )),
                    environment: {},
                    containerSize: CGSize(width: 48.0, height: 48.0)
                )
                let raiseHandStatusFrame = CGRect(origin: CGPoint(x: floor((size.width - raiseHandStatusSize.width) * 0.5) - 2.0, y: floor((size.height - raiseHandStatusSize.height) * 0.5)), size: raiseHandStatusSize)
                if let raiseHandStatusView = raiseHandStatus.view {
                    var animateIn = false
                    if raiseHandStatusView.superview == nil {
                        animateIn = true
                        self.addSubview(raiseHandStatusView)
                    }
                    raiseHandStatusTransition.setFrame(view: raiseHandStatusView, frame: raiseHandStatusFrame)
                    
                    if animateIn, !transition.animation.isImmediate {
                        transition.animateScale(view: raiseHandStatusView, from: 0.001, to: 1.0)
                        alphaTransition.animateAlpha(view: raiseHandStatusView, from: 0.0, to: 1.0)
                    }
                }
            } else if let raiseHandStatus = self.raiseHandStatus {
                self.raiseHandStatus = nil
                
                if let raiseHandStatusView = raiseHandStatus.view {
                    if !transition.animation.isImmediate {
                        transition.setScale(view: raiseHandStatusView, scale: 0.001)
                        alphaTransition.setAlpha(view: raiseHandStatusView, alpha: 0.0, completion: { [weak raiseHandStatusView] _ in
                            raiseHandStatusView?.removeFromSuperview()
                        })
                    } else {
                        raiseHandStatusView.removeFromSuperview()
                    }
                }
            }
            
            return size
        }
    }

    func makeView() -> Zezivadut {
        return Zezivadut()
    }

    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

final class Lukebo: Component {
    let theme: Totetudes

    init(theme: Totetudes) {
        self.theme = theme
    }

    static func ==(lhs: Lukebo, rhs: Lukebo) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        return true
    }

    final class Zezivadut: UIView {
        private var icon = Giludokuf<Empty>()
        
        private var component: Lukebo?
        private var isUpdating: Bool = false
        
        override init(frame: CGRect) {
            super.init(frame: frame)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        deinit {
        }
        
        func update(component: Lukebo, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.isUpdating = true
            defer {
                self.isUpdating = false
            }
            
            let size = CGSize(width: 44.0, height: 44.0)
            
            let iconTintColor = UIColor(white: 1.0, alpha: 0.4)
            let iconSize = self.icon.update(
                transition: transition,
                component: Komitema(BundleIconComponent(
                    name: "Call/fwxbchtctamewzsnyvy5xiwq6u",
                    tintColor: iconTintColor
                )),
                environment: {},
                containerSize: size
            )
            
            let iconFrame = CGRect(origin: CGPoint(x: floor((size.width - iconSize.width) * 0.5) - 2.0, y: floor((size.height - iconSize.height) * 0.5)), size: iconSize)
            if let iconView = self.icon.view {
                if iconView.superview == nil {
                    self.addSubview(iconView)
                }
                transition.setFrame(view: iconView, frame: iconFrame)
            }
            
            return size
        }
    }

    func makeView() -> Zezivadut {
        return Zezivadut()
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
