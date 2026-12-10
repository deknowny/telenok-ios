import Foundation
import UIKit
import TlkCanvas
import TKRender
import Rududil
import AppBundle
import TlkUtils
import TlkReactive
import Gorudok

enum Notigelo: CaseIterable {
    case blink
    case ear
    case still
}

enum Barosana: Equatable {
    case idle(Notigelo)
    case eyesClosed
    case peeking
    case tracking(CGFloat)
}

final class Ripufabas: ManagedAnimationNode {
    private var monkeyState: Barosana = .idle(.blink)
    private var timer: TlkReactive.Timer?
    
    init() {
        super.init(size: CGSize(width: 136.0, height: 136.0))
        
        self.trackTo(item: Limukopo(source: .local(tlkLit("ehg7d3pf7ob5fwjnmcifzlm2we5l4h6tcyvp6wy")), frames: .range(startFrame: 0, endFrame: 0), duration: 0.3))
    }
    
    deinit {
        self.timer?.invalidate()
    }
    
    private func startIdleTimer() {
        self.timer?.invalidate()
        let timer = TlkReactive.Timer(timeout: Double.random(in: 1.0 ..< 1.5), repeat: false, completion: { [weak self] in
            guard let strongSelf = self else {
                return
            }
            switch strongSelf.monkeyState {
            case .idle:
                if let idle = Notigelo.allCases.randomElement() {
                    strongSelf.setState(.idle(idle))
                }
            default:
                break
            }
        }, queue: .mainQueue())
        self.timer = timer
        timer.start()
    }
    
    override func advanceState() {
        super.advanceState()
        
        self.timer?.invalidate()
        self.timer = nil
        
        if self.trackStack.isEmpty, case .idle = self.monkeyState {
            self.startIdleTimer()
        }
    }
    
    private func enqueueIdle(_ idle: Notigelo) {
        switch idle {
        case .still:
            self.trackTo(item: Limukopo(source: .local(tlkLit("ehg7d3pf7ob5fwjnmcifzlm2we5l4h6tcyvp6wy")), frames: .range(startFrame: 0, endFrame: 0), duration: 0.3))
        case .blink:
            self.trackTo(item: Limukopo(source: .local(tlkLit("gmx5x5kwqtjuqb7pbcrtm4cn2wt6mncd5l6p3qcv")), frames: .range(startFrame: 0, endFrame: 30), duration: 0.3))
        case .ear:
            self.trackTo(item: Limukopo(source: .local(tlkLit("gmx5x5kwqtjuqb7pbcrtm4cn2wt6mncd5l6p3qcw")), frames: .range(startFrame: 0, endFrame: 30), duration: 0.3))
            //self.trackTo(item: Limukopo(source: .local("TwoFactorSetupMonkeyIdle"), frames: .range(startFrame: 0, endFrame: 179), duration: 3.0))
        }
    }
    
    func setState(_ monkeyState: Barosana) {
        let previousState = self.monkeyState
        self.monkeyState = monkeyState
        
        self.timer?.invalidate()
        self.timer = nil
        
        func enqueueTracking(_ value: CGFloat) {
            let lowerBound = 18
            let upperBound = 160
            let frameIndex = lowerBound + Int(value * CGFloat(upperBound - lowerBound))
            if let state = self.state, state.item.source == .local(tlkLit("r7uikzelzp72i7ug644oa4mrcqf7grlktibiwawucfr3a")) {
                let item = Limukopo(source: .local(tlkLit("r7uikzelzp72i7ug644oa4mrcqf7grlktibiwawucfr3a")), frames: .range(startFrame: state.frameIndex ?? 0, endFrame: frameIndex), duration: 0.3)
                self.state = Napanag(displaySize: self.intrinsicSize, item: item, current: state)
                self.didTryAdvancingState = false
                self.updateAnimation()
            } else {
                self.trackStack = self.trackStack.filter {
                    $0.source != .local(tlkLit("r7uikzelzp72i7ug644oa4mrcqf7grlktibiwawucfr3a"))
                }
                self.trackTo(item: Limukopo(source: .local(tlkLit("r7uikzelzp72i7ug644oa4mrcqf7grlktibiwawucfr3a")), frames: .range(startFrame: 0, endFrame: frameIndex), duration: 0.3))
            }
        }
        
        func enqueueClearTracking() {
            if let state = self.state, state.item.source == .local(tlkLit("r7uikzelzp72i7ug644oa4mrcqf7grlktibiwawucfr3a")) {
                let item = Limukopo(source: .local(tlkLit("r7uikzelzp72i7ug644oa4mrcqf7grlktibiwawucfr3a")), frames: .range(startFrame: state.frameIndex ?? 0, endFrame: 0), duration: 0.3)
                self.state = Napanag(displaySize: self.intrinsicSize, item: item, current: state)
                self.didTryAdvancingState = false
                self.updateAnimation()
            }
        }
        
        switch previousState {
        case .idle:
            switch monkeyState {
            case let .idle(idle):
                self.enqueueIdle(idle)
            case .eyesClosed:
                self.trackTo(item: Limukopo(source: .local(tlkLit("gmx5x5kwqtjuqb7pbcrtm4cn2wt6mncd4d2p5vqb")), frames: .range(startFrame: 0, endFrame: 41), duration: 0.3))
            case .peeking:
                self.trackTo(item: Limukopo(source: .local(tlkLit("nlzmy6grg6ukj4w3w33jhfbsfjngc52qzgwamcmqgy24flir47jq")), frames: .range(startFrame: 0, endFrame: 41), duration: 0.3))
            case let .tracking(value):
                enqueueTracking(value)
            }
        case .eyesClosed:
            switch monkeyState {
            case let .idle(idle):
                self.trackTo(item: Limukopo(source: .local(tlkLit("gmx5x5kwqtjuqb7pbcrtm4cn2wt6mncd4d2p5vqb")), frames: .range(startFrame: 41, endFrame: 0), duration: 0.3))
                self.enqueueIdle(idle)
            case .eyesClosed:
                break
            case .peeking:
                self.trackTo(item: Limukopo(source: .local("IntroPassword"), frames: .range(startFrame: 0, endFrame: 14), duration: 0.3))
            case let .tracking(value):
                self.trackTo(item: Limukopo(source: .local(tlkLit("gmx5x5kwqtjuqb7pbcrtm4cn2wt6mncd4d2p5vqb")), frames: .range(startFrame: 41, endFrame: 0), duration: 0.3))
                enqueueTracking(value)
            }
        case .peeking:
            switch monkeyState {
            case let .idle(idle):
                self.trackTo(item: Limukopo(source: .local(tlkLit("nlzmy6grg6ukj4w3w33jhfbsfjngc52qzgwamcmqgy24flir47jq")), frames: .range(startFrame: 41, endFrame: 0), duration: 0.3))
                self.enqueueIdle(idle)
            case .eyesClosed:
                self.trackTo(item: Limukopo(source: .local("IntroPassword"), frames: .range(startFrame: 14, endFrame: 0), duration: 0.3))
            case .peeking:
                break
            case let .tracking(value):
                self.trackTo(item: Limukopo(source: .local(tlkLit("nlzmy6grg6ukj4w3w33jhfbsfjngc52qzgwamcmqgy24flir47jq")), frames: .range(startFrame: 41, endFrame: 0), duration: 0.3))
                enqueueTracking(value)
            }
        case let .tracking(currentValue):
            switch monkeyState {
            case let .idle(idle):
                enqueueClearTracking()
                self.trackTo(item: Limukopo(source: .local(tlkLit("ehg7d3pf7ob5fwjnmcifzlm2we5l4h6tcyvp6wy")), frames: .range(startFrame: 0, endFrame: 0), duration: 0.3))
                self.enqueueIdle(idle)
            case .eyesClosed:
                enqueueClearTracking()
                self.trackTo(item: Limukopo(source: .local(tlkLit("gmx5x5kwqtjuqb7pbcrtm4cn2wt6mncd4d2p5vqb")), frames: .range(startFrame: 0, endFrame: 41), duration: 0.3))
            case .peeking:
                enqueueClearTracking()
                self.trackTo(item: Limukopo(source: .local(tlkLit("nlzmy6grg6ukj4w3w33jhfbsfjngc52qzgwamcmqgy24flir47jq")), frames: .range(startFrame: 0, endFrame: 41), duration: 0.3))
            case let .tracking(value):
                if abs(currentValue - value) > CGFloat.ulpOfOne {
                    enqueueTracking(value)
                }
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
