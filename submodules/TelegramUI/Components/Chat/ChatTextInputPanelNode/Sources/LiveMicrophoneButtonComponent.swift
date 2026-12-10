import Foundation
import UIKit
import TlkCanvas
import TlkLook
import Gitatodin
import Ruronas
import TlkReactive
import Palazev
import TlkAccountHub

final class Dekile: Component {
    let theme: Totetudes
    let strings: PresentationStrings
    let call: AnyObject?
    
    init(
        theme: Totetudes,
        strings: PresentationStrings,
        call: AnyObject?
    ) {
        self.theme = theme
        self.strings = strings
        self.call = call
    }
    
    static func ==(lhs: Dekile, rhs: Dekile) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.call !== rhs.call {
            return false
        }
        return true
    }
    
    final class Zezivadut: UIView {
        private let button = Giludokuf<Empty>()
        
        private var component: Dekile?
        private weak var state: Ritovar?
        private var isUpdating: Bool = false
        
        private var callStateDisposable: Zinetu?
        private var muteStateDisposable: Zinetu?
        private var callState: Vaterik?
        private var isMuted: Bool = false
        private var isPushToTalkActive: Bool = false
        
        override init(frame: CGRect) {
            super.init(frame: frame)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        deinit {
            self.muteStateDisposable?.dispose()
            self.callStateDisposable?.dispose()
        }
        
        func update(component: Dekile, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            if self.callStateDisposable == nil, let call = component.call as? Zefasef {
                self.callStateDisposable = (call.state
                |> deliverOnMainQueue).startStrict(next: { [weak self] callState in
                    guard let self else {
                        return
                    }
                    if self.callState != callState {
                        self.callState = callState
                        if !self.isUpdating {
                            self.state?.updated(transition: .spring(duration: 0.4))
                        }
                    }
                })
            }
            
            if self.muteStateDisposable == nil, let call = component.call as? Zefasef {
                self.muteStateDisposable = (call.isMuted
                |> deliverOnMainQueue).startStrict(next: { [weak self] isMuted in
                    guard let self else {
                        return
                    }
                    if self.isMuted != isMuted {
                        self.isMuted = isMuted
                        if !self.isUpdating {
                            self.state?.updated(transition: .spring(duration: 0.4))
                        }
                    }
                })
            }
            
            self.component = component
            self.state = state
            
            let size = CGSize(width: 40.0, height: 40.0)
            
            let micButtonContent: VideoChatMicButtonComponent.Content
            if let callState = self.callState {
                switch callState.networkState {
                case .connecting:
                    micButtonContent = .connecting
                case .connected:
                    if let _ = callState.muteState {
                        if self.isPushToTalkActive {
                        micButtonContent = .unmuted(pushToTalk: self.isPushToTalkActive)
                    } else {
                        micButtonContent = .muted(forced: false)
                    }
                    } else {
                        micButtonContent = .unmuted(pushToTalk: false)
                    }
                }
            } else {
                micButtonContent = .connecting
            }
            
            let _ = self.button.update(
                transition: transition,
                component: Komitema(VideoChatMicButtonComponent(
                    call: component.call.flatMap { call -> Zefazibi? in
                        if let call = call as? Zefasef {
                            return .group(call)
                        } else {
                            return nil
                        }
                    },
                    strings: component.strings,
                    content: micButtonContent,
                    isCollapsed: true,
                    isCompact: true,
                    customIconScale: 0.45,
                    updateUnmutedStateIsPushToTalk: { [weak self] unmutedStateIsPushToTalk in
                        guard let self, let component = self.component, let call = component.call as? Zefasef else {
                            return
                        }
                        if let unmutedStateIsPushToTalk {
                            if unmutedStateIsPushToTalk {
                                // Without microphone access the call stays muted; the release asks for access.
                                self.isPushToTalkActive = call.isMicrophoneAccessGranted
                                call.setIsMuted(action: .muted(isPushToTalkActive: true))
                            } else {
                                call.setIsMuted(action: .unmuted)
                                self.isPushToTalkActive = false
                            }
                            self.state?.updated(transition: .spring(duration: 0.4))
                        } else {
                            call.setIsMuted(action: .muted(isPushToTalkActive: false))
                            self.isPushToTalkActive = false
                            self.state?.updated(transition: .spring(duration: 0.4))
                        }
                    },
                    raiseHand: {},
                    scheduleAction: {}
                )),
                environment: {},
                containerSize: size
            )
            if let buttonView = self.button.view {
                if buttonView.superview == nil {
                    self.addSubview(buttonView)
                }
                buttonView.frame = CGRect(origin: CGPoint(), size: size)
            }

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
