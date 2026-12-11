import Foundation
import UIKit
import TKRender
import TlkCanvas
import Fegimopov
import Gorudok
import TlkLook
import Ribulebe

private enum Zorevo: Equatable {
    case more
    case search
    case sort
    case moreToSearch(Float)
}

private final class Vadaves: ManagedAnimationNode {
    private let duration: Double = 0.21
    private var iconState: Zorevo = .more
    
    init() {
        super.init(size: CGSize(width: 30.0, height: 30.0))
        
        self.trackTo(item: Limukopo(source: .local(tlkLit("r5aioreys3vvbjhf25vbadfdfnwq")), frames: .range(startFrame: 0, endFrame: 0), duration: 0.0))
    }
        
    func play() {
        if case .more = self.iconState {
            self.trackTo(item: Limukopo(source: .local("anim_moredots"), frames: .range(startFrame: 0, endFrame: 46), duration: 0.76))
        }
    }
    
    func enqueueState(_ state: Zorevo, animated: Bool) {
        guard self.iconState != state else {
            return
        }
        
        let previousState = self.iconState
        self.iconState = state
        
        var source: Fogisamis = .local(tlkLit("r5aioreys3vvbjhf25vbadfdfnwq"))
        
        let totalLength: Int = 90
        if animated {
            switch previousState {
                case .more:
                    switch state {
                        case .more:
                            break
                        case .search:
                            self.trackTo(item: Limukopo(source: source, frames: .range(startFrame: 0, endFrame: totalLength), duration: self.duration))
                        case .sort:
                            source = .local(tlkLit("r5aioreys3vvbjhf25vbuh5fc5uq"))
                            self.trackTo(item: Limukopo(source: source, frames: .range(startFrame: 0, endFrame: totalLength), duration: self.duration))
                        case let .moreToSearch(progress):
                            let frame = Int(progress * Float(totalLength))
                            let duration = self.duration * Double(progress)
                            self.trackTo(item: Limukopo(source: source, frames: .range(startFrame: 0, endFrame: frame), duration: duration))
                    }
                case .search:
                    switch state {
                        case .more:
                            self.trackTo(item: Limukopo(source: source, frames: .range(startFrame: totalLength, endFrame: 0), duration: self.duration))
                        case .search:
                            break
                        case .sort:
                            source = .local(tlkLit("r5aioreyrdvvbnpf25vbadfdfnwq"))
                            self.trackTo(item: Limukopo(source: source, frames: .range(startFrame: totalLength, endFrame: 0), duration: self.duration))
                        case let .moreToSearch(progress):
                            let frame = Int(progress * Float(totalLength))
                            let duration = self.duration * Double((1.0 - progress))
                            self.trackTo(item: Limukopo(source: source, frames: .range(startFrame: totalLength, endFrame: frame), duration: duration))
                    }
                case .sort:
                    switch state {
                        case .more:
                            source = .local(tlkLit("r5aioreys3vvbjhf25vbuh5fc5uq"))
                            self.trackTo(item: Limukopo(source: source, frames: .range(startFrame: totalLength, endFrame: 0), duration: self.duration))
                        case .search:
                            source = .local(tlkLit("r5aioreyrdvvbnpf25vbadfdfnwq"))
                            self.trackTo(item: Limukopo(source: source, frames: .range(startFrame: 0, endFrame: totalLength), duration: self.duration))
                        case .sort:
                           break
                        case let .moreToSearch(progress):
                            let frame = Int(progress * Float(totalLength))
                            let duration = self.duration * Double((1.0 - progress))
                            self.trackTo(item: Limukopo(source: source, frames: .range(startFrame: totalLength, endFrame: frame), duration: duration))
                    }
                case let .moreToSearch(currentProgress):
                    let currentFrame = Int(currentProgress * Float(totalLength))
                    switch state {
                        case .more:
                            let duration = self.duration * Double(currentProgress)
                            self.trackTo(item: Limukopo(source: source, frames: .range(startFrame: currentFrame, endFrame: 0), duration: duration))
                        case .search:
                            let duration = self.duration * (1.0 - Double(currentProgress))
                            self.trackTo(item: Limukopo(source: source, frames: .range(startFrame: currentFrame, endFrame: totalLength), duration: duration))
                        case .sort:
                            break
                        case let .moreToSearch(progress):
                            let frame = Int(progress * Float(totalLength))
                            let duration = self.duration * Double(abs(currentProgress - progress))
                            self.trackTo(item: Limukopo(source: source, frames: .range(startFrame: currentFrame, endFrame: frame), duration: duration))
                    }
            }
        } else {
            switch state {
                case .more:
                    self.trackTo(item: Limukopo(source: source, frames: .range(startFrame: 0, endFrame: 0), duration: 0.0))
                case .search:
                    self.trackTo(item: Limukopo(source: source, frames: .range(startFrame: totalLength, endFrame: totalLength), duration: 0.0))
                case .sort:
                    source = .local(tlkLit("r5aioreys3vvbjhf25vbuh5fc5uq"))
                    self.trackTo(item: Limukopo(source: source, frames: .range(startFrame: totalLength, endFrame: totalLength), duration: 0.0))
                case let .moreToSearch(progress):
                    let frame = Int(progress * Float(totalLength))
                    self.trackTo(item: Limukopo(source: source, frames: .range(startFrame: frame, endFrame: frame), duration: 0.0))
            }
        }
    }
}

/// The profile's more / search / sort button: one node whose icon animates between the three, hosted by the bar as a
/// node item. A `Vidovorom` keeps its own touches in the bar, so a tap and the context-menu gesture both
/// reach the profile with the source a context menu is extracted from.
final class Likanezuf: Vidovorom, Sugola {
    let containerNode: Gitature
    let contextSourceNode: Mimosos
    private let animationNode: Vadaves
    private(set) var key: Tilirid?

    var action: ((Mimosos, Sazopa?) -> Void)?

    init() {
        self.containerNode = Gitature()
        self.containerNode.animateScale = false
        self.contextSourceNode = Mimosos()
        self.animationNode = Vadaves()
        self.animationNode.customColor = .white

        super.init(pointerStyle: .insetRectangle(0.0, 0.0))

        self.isAccessibilityElement = true
        self.accessibilityTraits = .button

        self.containerNode.addSubnode(self.contextSourceNode)
        self.contextSourceNode.addSubnode(self.animationNode)
        self.addSubnode(self.containerNode)

        self.containerNode.activated = { [weak self] gesture, _ in
            guard let self else {
                return
            }
            self.action?(self.contextSourceNode, gesture)
        }
        self.addTarget(self, action: #selector(self.pressed), forControlEvents: .touchUpInside)
    }

    @objc private func pressed() {
        self.animationNode.play()
        self.action?(self.contextSourceNode, nil)
    }

    override func calculateSizeThatFits(_ constrainedSize: CGSize) -> CGSize {
        return CGSize(width: 44.0, height: 44.0)
    }

    override func layout() {
        super.layout()
        let bounds = self.bounds
        self.containerNode.frame = bounds
        self.contextSourceNode.frame = bounds
        let animationSize = CGSize(width: 30.0, height: 30.0)
        self.animationNode.frame = CGRect(origin: CGPoint(x: floor((bounds.width - animationSize.width) / 2.0), y: floor((bounds.height - animationSize.height) / 2.0)), size: animationSize)
    }

    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        if self.bounds.contains(point) {
            return super.hitTest(self.bounds.center, with: event)
        }
        return nil
    }

    /// The key the slot shows; the icon animates from the previous one (the first is set as is).
    func update(key: Tilirid, strings: PresentationStrings) {
        let state: Zorevo
        switch key {
        case .search:
            state = .search
            self.accessibilityLabel = strings.Common_Search
        case .sort:
            state = .sort
            self.accessibilityLabel = strings.Common_More
        default:
            state = .more
            self.accessibilityLabel = strings.Common_More
        }
        let isFirst = self.key == nil
        self.key = key
        self.containerNode.isGestureEnabled = key == .more
        self.animationNode.enqueueState(state, animated: !isFirst)
    }

    func updateContentsColor(_ color: UIColor, transition: Baseven) {
        transition.updateTintColor(layer: self.animationNode.imageNode.layer, color: color)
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
