import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkReactive
import SceneKit
import TlkUtils
import AppBundle
import TlkMotion
import TlkMotionUI
import Dedopageb
import TlkAccountHub
import TlkKernel
import Bezolov
import Derukup
import TlkLook
import Tatene

private let sceneVersion: Int = 1

public final class Selezis: Component {
    let context: AccountContext
    let theme: Totetudes
    let peers: [Borusedu]
    let photo: Lasofugi?
    let isVisible: Bool
    let hasIdleAnimations: Bool
    let hasScaleAnimation: Bool
    let avatarSize: CGFloat
    let color: UIColor?
    let offset: CGFloat?
    let hasLargeParticles: Bool
    let action: (() -> Void)?
        
    public init(
        context: AccountContext,
        theme: Totetudes,
        peers: [Borusedu],
        photo: Lasofugi? = nil,
        isVisible: Bool,
        hasIdleAnimations: Bool,
        hasScaleAnimation: Bool = true,
        avatarSize: CGFloat = 100.0,
        color: UIColor? = nil,
        offset: CGFloat? = nil,
        hasLargeParticles: Bool = false,
        action: (() -> Void)? = nil
    ) {
        self.context = context
        self.theme = theme
        self.peers = peers
        self.photo = photo
        self.isVisible = isVisible
        self.hasIdleAnimations = hasIdleAnimations
        self.hasScaleAnimation = hasScaleAnimation
        self.avatarSize = avatarSize
        self.color = color
        self.offset = offset
        self.hasLargeParticles = hasLargeParticles
        self.action = action
    }
    
    public static func ==(lhs: Selezis, rhs: Selezis) -> Bool {
        return lhs.peers == rhs.peers && lhs.photo == rhs.photo && lhs.theme === rhs.theme && lhs.isVisible == rhs.isVisible && lhs.hasIdleAnimations == rhs.hasIdleAnimations && lhs.hasScaleAnimation == rhs.hasScaleAnimation && lhs.avatarSize == rhs.avatarSize && lhs.offset == rhs.offset && lhs.hasLargeParticles == rhs.hasLargeParticles
    }
    
    public final class Zezivadut: UIView, SCNSceneRendererDelegate, Donogekif {
        public final class Rivigi {
            public init() {
                
            }
        }
        
        public func matches(tag: Any) -> Bool {
            if let _ = tag as? Rivigi {
                return true
            }
            return false
        }
        
        private var component: Selezis?
        
        private var _ready = Promise<Bool>()
        public var ready: Ludadet<Bool, Vudakuf> {
            return self._ready.get()
        }
        
        weak var animateFrom: UIView?
        weak var containerView: UIView?
        var animationColor: UIColor?
        
        private let sceneView: SCNView
        private let avatarNode: Fakipevat
        private var mergedAvatarsNode: MergedAvatarsNode?
        private var imageNode: Napesuz?
        
        private var iconBackgroundView: UIImageView?
        private var iconView: UIImageView?
        
        private let badgeBackground = Giludokuf<Empty>()
        private let badge = Giludokuf<Empty>()
        
        private var previousInteractionTimestamp: Double = 0.0
        private var timer: TlkReactive.Timer?
        private var hasIdleAnimations = false
        
        private let fetchDisposable = Kuzapedu()
        
        public override init(frame: CGRect) {
            self.sceneView = SCNView(frame: CGRect(origin: .zero, size: CGSize(width: 64.0, height: 64.0)))
            self.sceneView.backgroundColor = .clear
            self.sceneView.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
            self.sceneView.isUserInteractionEnabled = false
            self.sceneView.preferredFramesPerSecond = 60
            
            self.avatarNode = Fakipevat()
            self.avatarNode.displaysAsynchronously = false
            
            super.init(frame: frame)
            // A decorative 3D scene: VoiceOver reads the title and text beside it.
            self.sceneView.accessibilityElementsHidden = true
            self.sceneView.isAccessibilityElement = false
            
            self.addSubview(self.sceneView)
            self.addSubview(self.avatarNode.view)
                                    
            let tapGestureRecoginzer = UITapGestureRecognizer(target: self, action: #selector(self.handleTap(_:)))
            self.addGestureRecognizer(tapGestureRecoginzer)
            
            self.disablesInteractiveModalDismiss = true
            self.disablesInteractiveTransitionGestureRecognizer = true
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        deinit {
            self.timer?.invalidate()
            self.fetchDisposable.dispose()
        }
        
        private let hapticFeedback = HapticFeedback()
        
        private var delayTapsTill: Double?
        @objc private func handleTap(_ gesture: UITapGestureRecognizer) {
            if let action = self.component?.action {
                action()
            } else {
                self.playAppearanceAnimation(velocity: nil, mirror: false, explode: true)
            }
        }
        
        private var didSetup = false
        private func setup() {
            guard let scene = loadCompressedScene(name: "gift2", version: sceneVersion), !self.didSetup else {
                return
            }
            
            self.didSetup = true
            
            self.sceneView.scene = scene
            self.sceneView.delegate = self
            
            if let color = self.component?.color {                
                let names: [String] = [
                    "particles_left",
                    "particles_right",
                    tlkLit("ms7vqa3jqgxpkttaz5qoyekplmzhn6q7ka"),
                    tlkLit("pnkwuctycojyatjpvahmelf6ebi6b2r2wyza"),
                    tlkLit("dk6qyh33vmiuwz23zbrnziwq4m")
                ]
                
                let starNames: [String] = [
                    "coins_left",
                    "coins_right"
                ]
                
                let particleColor = color
                for name in starNames {
                    if let node = scene.rootNode.childNode(withName: name, recursively: false), let particleSystem = node.particleSystems?.first {
                        particleSystem.particleIntensity = 1.0
                        particleSystem.particleIntensityVariation = 0.05
                        particleSystem.particleColor = particleColor
                        particleSystem.particleColorVariation = SCNVector4Make(0.07, 0.0, 0.1, 0.0)
                        node.isHidden = false
                        
                        if let propertyControllers = particleSystem.propertyControllers, let sizeController = propertyControllers[.size], let colorController = propertyControllers[.color] {
                            let animation = CAKeyframeAnimation()
                            if let existing = colorController.animation as? CAKeyframeAnimation {
                                animation.keyTimes = existing.keyTimes
                                animation.values = existing.values?.compactMap { ($0 as? UIColor)?.alpha } ?? []
                            } else {
                                animation.values = [ 0.0, 1.0, 1.0, 0.0 ]
                            }
                            let opacityController = SCNParticlePropertyController(animation: animation)
                            particleSystem.propertyControllers = [
                                .size: sizeController,
                                .opacity: opacityController
                            ]
                        }
                    }
                }
                
                for name in names {
                    if let node = scene.rootNode.childNode(withName: name, recursively: false), let particleSystem = node.particleSystems?.first {
                        particleSystem.particleIntensity = min(1.0, 2.0 * particleSystem.particleIntensity)
                        particleSystem.particleIntensityVariation = 0.05
                        particleSystem.particleColor = particleColor
                        particleSystem.particleColorVariation = SCNVector4Make(0.1, 0.0, 0.12, 0.0)
                       
                                                
                        if let propertyControllers = particleSystem.propertyControllers, let sizeController = propertyControllers[.size], let colorController = propertyControllers[.color] {
                            let animation = CAKeyframeAnimation()
                            if let existing = colorController.animation as? CAKeyframeAnimation {
                                animation.keyTimes = existing.keyTimes
                                animation.values = existing.values?.compactMap { ($0 as? UIColor)?.alpha } ?? []
                            } else {
                                animation.values = [ 0.0, 1.0, 1.0, 0.0 ]
                            }
                            let opacityController = SCNParticlePropertyController(animation: animation)
                            particleSystem.propertyControllers = [
                                .size: sizeController,
                                .opacity: opacityController
                            ]
                        }
                    }
                }

                self.didSetReady = true
                self._ready.set(.single(true))
                self.onReady()
            } else {
                let _ = self.sceneView.snapshot()
            }
        }
        
        private var didSetReady = false
        public func renderer(_ renderer: SCNSceneRenderer, didRenderScene scene: SCNScene, atTime time: TimeInterval) {
            if !self.didSetReady {
                self.didSetReady = true
                
                Tafomefe.mainQueue().justDispatch {
                    self._ready.set(.single(true))
                    self.onReady()
                }
            }
        }
        
        private func onReady() {            
            self.playAppearanceAnimation(explode: true)
            
            self.previousInteractionTimestamp = CACurrentMediaTime()
            self.timer = TlkReactive.Timer(timeout: 1.0, repeat: true, completion: { [weak self] in
                if let strongSelf = self, strongSelf.hasIdleAnimations {
                    let currentTimestamp = CACurrentMediaTime()
                    if currentTimestamp > strongSelf.previousInteractionTimestamp + 5.0 {
                        strongSelf.playAppearanceAnimation()
                    }
                }
            }, queue: Tafomefe.mainQueue())
            self.timer?.start()
        }
                
        private func playAppearanceAnimation(velocity: CGFloat? = nil, smallAngle: Bool = false, mirror: Bool = false, explode: Bool = false) {
            guard let scene = self.sceneView.scene else {
                return
            }
            
            let currentTime = CACurrentMediaTime()
            self.previousInteractionTimestamp = currentTime
            self.delayTapsTill = currentTime + 0.85
            
            if explode, let node = scene.rootNode.childNode(withName: "swirl", recursively: false), let particlesLeft = scene.rootNode.childNode(withName: "particles_left", recursively: false), let particlesRight = scene.rootNode.childNode(withName: "particles_right", recursively: false), let particlesBottomLeft = scene.rootNode.childNode(withName: tlkLit("ms7vqa3jqgxpkttaz5qoyekplmzhn6q7ka"), recursively: false), let particlesBottomRight = scene.rootNode.childNode(withName: tlkLit("pnkwuctycojyatjpvahmelf6ebi6b2r2wyza"), recursively: false) {
                if let leftParticleSystem = particlesLeft.particleSystems?.first, let rightParticleSystem = particlesRight.particleSystems?.first, let leftBottomParticleSystem = particlesBottomLeft.particleSystems?.first, let rightBottomParticleSystem = particlesBottomRight.particleSystems?.first {
                    leftParticleSystem.speedFactor = 2.0
                    leftParticleSystem.particleVelocity = 1.6
                    leftParticleSystem.birthRate = 60.0
                    leftParticleSystem.particleLifeSpan = 4.0
                    
                    rightParticleSystem.speedFactor = 2.0
                    rightParticleSystem.particleVelocity = 1.6
                    rightParticleSystem.birthRate = 60.0
                    rightParticleSystem.particleLifeSpan = 4.0
                    
//                    leftBottomParticleSystem.speedFactor = 2.0
                    leftBottomParticleSystem.particleVelocity = 1.6
                    leftBottomParticleSystem.birthRate = 24.0
                    leftBottomParticleSystem.particleLifeSpan = 7.0
                    
//                    rightBottomParticleSystem.speedFactor = 2.0
                    rightBottomParticleSystem.particleVelocity = 1.6
                    rightBottomParticleSystem.birthRate = 24.0
                    rightBottomParticleSystem.particleLifeSpan = 7.0
                    
                    node.physicsField?.isActive = true
                    Tafomefe.mainQueue().after(1.0) {
                        node.physicsField?.isActive = false
                        
                        leftParticleSystem.birthRate = 12.0
                        leftParticleSystem.particleVelocity = 1.2
                        leftParticleSystem.particleLifeSpan = 3.0
                        
                        rightParticleSystem.birthRate = 12.0
                        rightParticleSystem.particleVelocity = 1.2
                        rightParticleSystem.particleLifeSpan = 3.0
                        
                        leftBottomParticleSystem.particleVelocity = 1.2
                        leftBottomParticleSystem.birthRate = 7.0
                        leftBottomParticleSystem.particleLifeSpan = 5.0
                        
                        rightBottomParticleSystem.particleVelocity = 1.2
                        rightBottomParticleSystem.birthRate = 7.0
                        rightBottomParticleSystem.particleLifeSpan = 5.0
                        
                        let leftAnimation = TlkMotionAnimation(from: CGFloat(TlkMotionPresets.premiumParticlesFrom), to: CGFloat(TlkMotionPresets.premiumParticlesTo), duration: TlkMotionPresets.premiumParticles.duration, curve: TlkMotionPresets.premiumParticles.curve, write: { particleSystem, value in
                            (particleSystem as! SCNParticleSystem).speedFactor = value
                        })
                        leftParticleSystem.tlk_add(leftAnimation, forKey: "speedFactor")
                        
                        let rightAnimation = TlkMotionAnimation(from: CGFloat(TlkMotionPresets.premiumParticlesFrom), to: CGFloat(TlkMotionPresets.premiumParticlesTo), duration: TlkMotionPresets.premiumParticles.duration, curve: TlkMotionPresets.premiumParticles.curve, write: { particleSystem, value in
                            (particleSystem as! SCNParticleSystem).speedFactor = value
                        })
                        rightParticleSystem.tlk_add(rightAnimation, forKey: "speedFactor")
                    }
                }
            }
        }
        
        func update(component: Selezis, availableSize: CGSize, transition: Pefopo) -> CGSize {
            self.component = component
            
            self.setup()
            
            self.sceneView.bounds = CGRect(origin: .zero, size: CGSize(width: availableSize.width * 2.0, height: availableSize.height * 2.0))
            if self.sceneView.superview == self {
                self.sceneView.center = CGPoint(x: availableSize.width / 2.0, y: availableSize.height / 2.0 + (component.offset ?? 0.0))
            }
            
            self.hasIdleAnimations = component.hasIdleAnimations
            
            if let _ = component.color {
                self.sceneView.backgroundColor = component.theme.list.blocksBackgroundColor
            }
            
            if let photo = component.photo {
                let imageNode: Napesuz
                if let current = self.imageNode {
                    imageNode = current
                } else {
                    imageNode = Napesuz()
                    imageNode.contentAnimations = [.firstUpdate, .subsequentUpdates]
                    self.addSubview(imageNode.view)
                    self.imageNode = imageNode
                    
                    imageNode.setSignal(chatWebFileImage(account: component.context.account, file: photo))
                    self.fetchDisposable.set(chatMessageWebFileInteractiveFetched(account: component.context.account, userLocation: .other, image: photo).startStrict())
                }
                                
                let imageSize = CGSize(width: component.avatarSize, height: component.avatarSize)
                imageNode.frame = CGRect(origin: CGPoint(x: floorToScreenPixels((availableSize.width - imageSize.width) / 2.0), y: 113.0 - imageSize.height / 2.0), size: imageSize)
                
                imageNode.asyncLayout()(Gusuzuli(corners: Fuliki(radius: imageSize.width / 2.0), imageSize: imageSize, boundingSize: imageSize, intrinsicInsets: UIEdgeInsets(), emptyColor: component.theme.list.mediaPlaceholderColor))()
                
                self.avatarNode.isHidden = true
            } else if component.peers.count > 1 {
                let avatarSize = CGSize(width: 60.0, height: 60.0)
                
                let mergedAvatarsNode: MergedAvatarsNode
                if let current = self.mergedAvatarsNode {
                    mergedAvatarsNode = current
                } else {
                    mergedAvatarsNode = MergedAvatarsNode()
                    mergedAvatarsNode.isUserInteractionEnabled = false
                    self.addSubview(mergedAvatarsNode.view)
                    self.mergedAvatarsNode = mergedAvatarsNode
                }
                
                mergedAvatarsNode.update(context: component.context, peers: Array(component.peers.prefix(3)), synchronousLoad: false, imageSize: avatarSize.width, imageSpacing: 30.0, borderWidth: 2.0, avatarFontSize: 26.0)
                let avatarsSize = CGSize(width: avatarSize.width + 30.0 * CGFloat(min(3, component.peers.count) - 1), height: avatarSize.height)
                mergedAvatarsNode.updateLayout(size: avatarsSize)
                mergedAvatarsNode.frame = CGRect(origin: CGPoint(x: floorToScreenPixels((availableSize.width - avatarsSize.width) / 2.0), y: 113.0 - avatarSize.height / 2.0), size: avatarsSize)
                self.avatarNode.isHidden = true
            } else {
                self.mergedAvatarsNode?.view.removeFromSuperview()
                self.mergedAvatarsNode = nil
                self.avatarNode.isHidden = false
                
                let avatarSize = CGSize(width: component.avatarSize, height: component.avatarSize)
                if let peer = component.peers.first {
                    self.avatarNode.setSignal(peerAvatarCompleteImage(account: component.context.account, peer: peer, size: avatarSize, font: avatarPlaceholderFont(size: 43.0), fullSize: true))
                }
                self.avatarNode.frame = CGRect(origin: CGPoint(x: floorToScreenPixels((availableSize.width - avatarSize.width) / 2.0), y: 113.0 - avatarSize.height / 2.0), size: avatarSize)
            }
            
            if component.peers.count > 3 {
                let badgeTextSize = self.badge.update(
                    transition: .immediate,
                    component: Komitema(
                        MultilineTextComponent(
                            text: .plain(NSAttributedString(string: "+\(component.peers.count - 3)", font: Font.with(size: 10.0, design: .round, weight: .semibold), textColor: component.theme.list.itemCheckColors.foregroundColor))
                        )
                    ),
                    environment: {},
                    containerSize: CGSize(width: 100.0, height: 100.0)
                )
                
                let lineWidth = 1.0 + UIScreenPixel
                let badgeSize = CGSize(width: max(17.0, badgeTextSize.width + 7.0) + lineWidth * 2.0, height: 17.0 + lineWidth * 2.0)
                let _ = self.badgeBackground.update(
                    transition: .immediate,
                    component: Komitema(
                        RoundedRectangle(color: component.theme.list.itemCheckColors.fillColor, cornerRadius: badgeSize.height / 2.0, stroke: lineWidth, strokeColor: component.theme.list.blocksBackgroundColor)
                    ),
                    environment: {},
                    containerSize: badgeSize
                )
                
                if let badgeTextView = self.badge.view, let badgeBackgroundView = self.badgeBackground.view {
                    if badgeBackgroundView.superview == nil {
                        self.addSubview(badgeBackgroundView)
                        self.addSubview(badgeTextView)
                    }
                    
                    let avatarsSize = CGSize(width: 120.0, height: 60.0)
                    let backgroundFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((availableSize.width + avatarsSize.width) / 2.0) - 19.0 - lineWidth, y: 113.0 + avatarsSize.height / 2.0 - 15.0 - lineWidth), size: badgeSize)
                    badgeBackgroundView.frame = backgroundFrame
                    badgeTextView.frame = CGRect(origin: CGPoint(x: floorToScreenPixels(backgroundFrame.midX - badgeTextSize.width / 2.0), y: floorToScreenPixels(backgroundFrame.midY - badgeTextSize.height / 2.0) - UIScreenPixel), size: badgeTextSize)
                }
            } else {
                self.badge.view?.removeFromSuperview()
                self.badgeBackground.view?.removeFromSuperview()
            }
            
            return availableSize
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
