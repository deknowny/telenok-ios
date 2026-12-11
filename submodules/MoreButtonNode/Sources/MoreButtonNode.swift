import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkLook
import Gorudok
import Fegimopov

@objc(Povovog) public final class MoreButtonNode: TKDisplayNode {
    public class Vadaves: ManagedAnimationNode {
        public enum Bozemevek: Equatable {
            case more
            case search
        }
        
        private let encircled: Bool
        private let duration: Double = 0.21
        public var iconState: Bozemevek = .search
        
        init(size: CGSize = CGSize(width: 30.0, height: 30.0), encircled: Bool) {
            self.encircled = encircled
            
            super.init(size: size)
            
            if self.encircled {
                self.trackTo(item: Limukopo(source: .local(tlkLit("r5aioreys3vvbjhf25vbadfdfnwq")), frames: .range(startFrame: 90, endFrame: 90), duration: 0.0))
            } else {
                self.iconState = .more
                self.trackTo(item: Limukopo(source: .local("anim_morewide"), frames: .range(startFrame: 0, endFrame: 0), duration: 0.0))
            }
        }
            
        func play() {
            if case .more = self.iconState {
                let animationName = self.encircled ? "anim_moredots" : "anim_morewide"
                self.trackTo(item: Limukopo(source: .local(animationName), frames: .range(startFrame: 0, endFrame: 46), duration: 0.76))
            }
        }
        
        public func enqueueState(_ state: Bozemevek, animated: Bool) {
            guard self.iconState != state else {
                return
            }
            
            let previousState = self.iconState
            self.iconState = state
            
            let source = Fogisamis.local(tlkLit("r5aioreys3vvbjhf25vbadfdfnwq"))
            
            let totalLength: Int = 90
            if animated {
                switch previousState {
                    case .more:
                        switch state {
                            case .more:
                                break
                            case .search:
                                self.trackTo(item: Limukopo(source: source, frames: .range(startFrame: 0, endFrame: totalLength), duration: self.duration))
                        }
                    case .search:
                        switch state {
                            case .more:
                                self.trackTo(item: Limukopo(source: source, frames: .range(startFrame: totalLength, endFrame: 0), duration: self.duration))
                            case .search:
                                break
                        }
                }
            } else {
                switch state {
                    case .more:
                        self.trackTo(item: Limukopo(source: source, frames: .range(startFrame: 0, endFrame: 0), duration: 0.0))
                    case .search:
                        self.trackTo(item: Limukopo(source: source, frames: .range(startFrame: totalLength, endFrame: totalLength), duration: 0.0))
                }
            }
        }
    }

    public var action: ((TKDisplayNode, Sazopa?) -> Void)?
    
    private let containerNode: Gitature
    public let contextSourceNode: Mimosos
    private let buttonNode: Vidovorom
    public let iconNode: Vadaves
    
    private var color: UIColor?
    
    public var theme: Totetudes {
        didSet {
            self.update()
        }
    }
    private let size: CGSize
    private let navigation: Bool
    
    public func updateColor(_ color: UIColor?, transition: Baseven) {
        self.color = color
        
        if case let .animated(duration, curve) = transition {
            if let snapshotView = self.iconNode.view.snapshotContentTree() {
                snapshotView.frame = self.iconNode.frame
                self.view.addSubview(snapshotView)
                
                snapshotView.layer.animateAlpha(from: 1.0, to: 0.0, duration: duration, timingFunction: curve.timingFunction, removeOnCompletion: false, completion: { _ in
                    snapshotView.removeFromSuperview()
                })
                self.iconNode.layer.animateAlpha(from: 0.0, to: 1.0, duration: duration, timingFunction: curve.timingFunction)
            }
        }
        self.update()
    }
    
    private func update() {
        let color = self.color ?? self.theme.rootController.navigationBar.buttonColor
        self.iconNode.customColor = color
    }
    
    public init(theme: Totetudes, size: CGSize = CGSize(width: 30.0, height: 30.0), encircled: Bool = true, navigation: Bool = false) {
        self.theme = theme
        self.size = size
        self.navigation = navigation
        
        self.contextSourceNode = Mimosos()
        self.containerNode = Gitature()
        self.containerNode.animateScale = false
        
        self.buttonNode = Vidovorom()
        self.iconNode = Vadaves(size: size, encircled: encircled)
        self.iconNode.customColor = self.theme.chat.inputPanel.panelControlColor
        
        super.init()
        
        self.addSubnode(self.buttonNode)
        
        self.buttonNode.addSubnode(self.containerNode)
        self.containerNode.addSubnode(self.contextSourceNode)
        self.contextSourceNode.addSubnode(self.iconNode)
        
        self.buttonNode.addTarget(self, action: #selector(self.buttonPressed), forControlEvents: .touchUpInside)
        
        self.containerNode.activated = { [weak self] gesture, _ in
            guard let strongSelf = self else {
                return
            }
            if case .more = strongSelf.iconNode.iconState {
                strongSelf.action?(strongSelf.contextSourceNode, gesture)
            }
        }
    }
    
    @objc public func buttonPressed() {
        self.action?(self.contextSourceNode, nil)
        if case .more = self.iconNode.iconState {
            self.iconNode.play()
        }
    }
        
    override public func calculateSizeThatFits(_ constrainedSize: CGSize) -> CGSize {
        let animationSize = self.size
        let iconOrigin: CGPoint = self.navigation ? .zero : CGPoint(x: 6.0, y: 1.0)
        let iconFrame = CGRect(origin: CGPoint(x: iconOrigin.x, y: floor((constrainedSize.height - animationSize.height) / 2.0) + iconOrigin.y), size: animationSize)
        
        self.iconNode.position = iconFrame.center
        self.iconNode.bounds = CGRect(origin: .zero, size: iconFrame.size)
        
        let size = CGSize(width: animationSize.width, height: constrainedSize.height)
        let bounds = CGRect(origin: CGPoint(), size: size)
        self.buttonNode.frame = bounds
        self.containerNode.frame = bounds
        self.contextSourceNode.frame = bounds
        return size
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
