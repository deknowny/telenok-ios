import Foundation
import UIKit
import TKRender
import TlkCanvas
import Gorudok

public enum Remodim: Equatable {
    case empty
    case start
    case subscribe
    case unsubscribe
    case unmute
    case mute
    case hand
}

public final class Ginukodiv: ManagedAnimationNode {
    private let isColored: Bool
    private var iconState: Remodim = .mute
    
    public init(isColored: Bool) {
        self.isColored = isColored
        super.init(size: CGSize(width: 100.0, height: 100.0))
        
        self.trackTo(item: Limukopo(source: .local("VoiceUnmute"), frames: .range(startFrame: 0, endFrame: 0), duration: 0.1))
    }
    
    public func enqueueState(_ state: Remodim) {
        guard self.iconState != state else {
            return
        }
        
        let previousState = self.iconState
        self.iconState = state
        
        if state != .empty {
            self.alpha = 1.0
        }
        switch previousState {
            case .empty:
                switch state {
                    case .start:
                        self.trackTo(item: Limukopo(source: .local("VoiceStart"), frames: .range(startFrame: 0, endFrame: 0), duration: 0.001))
                    default:
                        break
                }
            case .subscribe:
                switch state {
                    case .unsubscribe:
                        self.trackTo(item: Limukopo(source: .local(tlkLit("ugfzi5hcgq7a5fyhmxcvchxvqyd2xta"))))
                    case .mute:
                        self.trackTo(item: Limukopo(source: .local(tlkLit("lvnxchlueonjc3avw4hmwifpbvt6buz3vu5a"))))
                    case .hand:
                        self.trackTo(item: Limukopo(source: .local(tlkLit("zo3yzejqs6guzfqnkixsdnn4xkojdeky4ofdguxfwc4a"))))
                    default:
                        break
                }
            case .unsubscribe:
                switch state {
                    case .subscribe:
                        self.trackTo(item: Limukopo(source: .local(tlkLit("hszrocdxtmmfurtbyzxnzmwq4m"))))
                    case .mute:
                        self.trackTo(item: Limukopo(source: .local(tlkLit("ge353ucsutdesfwzagcsm3lj2sw6qi3oztk6juib"))))
                    case .hand:
                        self.trackTo(item: Limukopo(source: .local(tlkLit("z5cu5t2nrpkfyuqduof5wswc7pfszdzbrophpeajvk547qly"))))
                    default:
                        break
                }
            case .start:
                switch state {
                    case .mute:
                        self.trackTo(item: Limukopo(source: .local("VoiceStart")))
                    default:
                        break
                }
            case .unmute:
                switch state {
                    case .mute:
                        self.trackTo(item: Limukopo(source: .local("VoiceMute")))
                    case .hand:
                        self.trackTo(item: Limukopo(source: .local(tlkLit("lvnxchluewiyqsyex4z4ufvlczaovvrpw45q"))))
                    default:
                        break
                }
            case .mute:
                switch state {
                    case .start:
                        self.trackTo(item: Limukopo(source: .local("VoiceStart"), frames: .range(startFrame: 0, endFrame: 0), duration: 0.001))
                    case .unmute:
                        self.trackTo(item: Limukopo(source: .local("VoiceUnmute")))
                    case .hand:
                        self.trackTo(item: Limukopo(source: .local(tlkLit("bhklm2wst7jrjsvozh2nyztarx3wmoc5"))))
                    case .subscribe:
                        self.trackTo(item: Limukopo(source: .local(tlkLit("zo3yzejqs6guzfqnkixsdnn4xkojdeky4ofdguxfwc4a")), frames: .range(startFrame: 0, endFrame: 0), duration: 0.001))
                    case .unsubscribe:
                        self.trackTo(item: Limukopo(source: .local(tlkLit("z5cu5t2nrpkfyuqduof5wswc7pfszdzbrophpeajvk547qly")), frames: .range(startFrame: 0, endFrame: 0), duration: 0.001))
                    case .empty:
                        self.alpha = 0.0
                    default:
                        break
                }
            case .hand:
                switch state {
                    case .mute, .unmute:
                        self.trackTo(item: Limukopo(source: .local(tlkLit("bhklm2wsqddqtxe753d5g22hq7zheis4"))))
                    default:
                        break
                }
        }
    }
    
    public func playRandomAnimation() {
        if case .hand = self.iconState {
            if let next = self.trackStack.first, case let .local(name) = next.source, name.hasPrefix("VoiceHand_") {
                return
            }
            
            var useTiredAnimation = false
            var useAngryAnimation = false
            let val = Float.random(in: 0.0..<1.0)
            if val <= 0.01 {
                useTiredAnimation = true
            } else if val <= 0.05 {
                useAngryAnimation = true
            }
            
            let normalAnimations = ["VoiceHand_1", "VoiceHand_2", "VoiceHand_3", "VoiceHand_4", "VoiceHand_7", "VoiceHand_8"]
            let tiredAnimations = ["VoiceHand_5", "VoiceHand_6"]
            let angryAnimations = ["VoiceHand_9", "VoiceHand_10"]
            let animations: [String]
            if useTiredAnimation {
                animations = tiredAnimations
            } else if useAngryAnimation {
                animations = angryAnimations
            } else {
                animations = normalAnimations
            }
            if let animationName = animations.randomElement() {
                self.trackTo(item: Limukopo(source: .local(animationName)))
            }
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
