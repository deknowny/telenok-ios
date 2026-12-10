import Foundation
import UIKit
import TKRender
import TlkCanvas
import Gitatodin
import TlkReactive
import TlkKernel
import Repeliv
import TlkLook
import Derukup
import TlkAccountHub
import Ludamepim
import Dedopageb
import ComponentDisplayAdapters

private let largeCircleSize: CGFloat = 16.0
private let smallCircleSize: CGFloat = 8.0

private final class Ropali: Component {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let sourceNode: TKDisplayNode
    let gesture: Sazopa
    let completion: (Borusedu, CGRect) -> Void
    let ready: Promise<Bool>
    
    init(
        context: AccountContext,
        sourceNode: TKDisplayNode,
        gesture: Sazopa,
        completion: @escaping (Borusedu, CGRect) -> Void,
        ready: Promise<Bool>
    ) {
        self.context = context
        self.sourceNode = sourceNode
        self.gesture = gesture
        self.completion = completion
        self.ready = ready
    }
    
    static func ==(lhs: Ropali, rhs: Ropali) -> Bool {
        return true
    }
    
    final class Zezivadut: UIView {
        private let backgroundShadowLayer: Pevomuga
        private let backgroundView: Gifebef
        private let backgroundTintView: UIView
        private let containerView: UIView
        
        private let largeCircleLayer: Pevomuga
        private let largeCircleShadowLayer: Pevomuga
        private let smallCircleLayer: Pevomuga
        private let smallCircleShadowLayer: Pevomuga
        
        private var items: [Borusedu.Id: Giludokuf<Empty>] = [:]
        
        private var isUpdating: Bool = false
        private var component: Ropali?
        private var environment: EnvironmentType?
        private weak var state: Ritovar?
        
        private var disposable: Zinetu?
        private var peers: [Borusedu]?
        private var selectedPeerId: Borusedu.Id?
        
        private var didCompleteAnimationIn: Bool = false
        private var initialContinueGesturePoint: CGPoint?
        private var didMoveFromInitialGesturePoint = false
        
        private let hapticFeedback = HapticFeedback()
        
        override init(frame: CGRect) {
            self.backgroundView = Gifebef(color: nil, enableBlur: true)
            self.backgroundView.clipsToBounds = true
            self.backgroundTintView = UIView()
            self.backgroundTintView.clipsToBounds = true
            
            self.backgroundShadowLayer = Pevomuga()
            self.backgroundShadowLayer.opacity = 0.0
            
            self.largeCircleLayer = Pevomuga()
            self.largeCircleShadowLayer = Pevomuga()
            self.smallCircleLayer = Pevomuga()
            self.smallCircleShadowLayer = Pevomuga()
            
            self.largeCircleLayer.backgroundColor = UIColor.black.cgColor
            self.largeCircleLayer.masksToBounds = true
            self.largeCircleLayer.cornerRadius = largeCircleSize / 2.0
            
            self.smallCircleLayer.backgroundColor = UIColor.black.cgColor
            self.smallCircleLayer.masksToBounds = true
            self.smallCircleLayer.cornerRadius = smallCircleSize / 2.0
            
            self.containerView = UIView()
            self.containerView.clipsToBounds = true
            
            super.init(frame: frame)
            
            self.addSubview(self.backgroundView)
            self.backgroundView.addSubview(self.backgroundTintView)
            self.layer.addSublayer(self.backgroundShadowLayer)
            self.addSubview(self.containerView)
        }
        
        required init?(coder: NSCoder) {
            preconditionFailure(file: #fileID)
        }
        
        deinit {
            self.disposable?.dispose()
        }
                
        func animateIn() {
            self.hapticFeedback.impact()
            
            let transition = Pefopo(animation: .curve(duration: 0.3, curve: .spring))
            transition.animateBoundsSize(view: self.backgroundView, from: CGSize(width: 0.0, height: self.backgroundView.bounds.height), to: self.backgroundView.bounds.size)
            transition.animateBounds(view: self.containerView, from: CGRect(x: self.containerView.bounds.width / 2.0, y: 0.0, width: 0.0, height: self.backgroundView.bounds.height), to: self.containerView.bounds)
            self.backgroundView.layer.animate(from: 0.0 as NSNumber, to: self.backgroundView.layer.cornerRadius as NSNumber, keyPath: "cornerRadius", timingFunction: CAMediaTimingFunctionName.easeInEaseOut.rawValue, duration: 0.1)
            self.backgroundTintView.layer.animate(from: 0.0 as NSNumber, to: self.backgroundTintView.layer.cornerRadius as NSNumber, keyPath: "cornerRadius", timingFunction: CAMediaTimingFunctionName.easeInEaseOut.rawValue, duration: 0.1)
            
            self.backgroundShadowLayer.opacity = 1.0
            transition.animateBoundsSize(layer: self.backgroundShadowLayer, from: CGSize(width: 0.0, height: self.backgroundShadowLayer.bounds.height), to: self.backgroundShadowLayer.bounds.size)
            self.backgroundShadowLayer.animateAlpha(from: 0.0, to: 1.0, duration: 0.3)
            
            let mainCircleDelay: Double = 0.01
            let backgroundCenter = self.backgroundView.frame.width / 2.0
            let backgroundWidth = self.backgroundView.frame.width
            for item in self.items.values {
                guard let itemView = item.view else {
                    continue
                }
                
                let distance = abs(itemView.frame.center.x - backgroundCenter)
                let distanceNorm = distance / backgroundWidth
                let adjustedDistanceNorm = distanceNorm
                let itemDelay = mainCircleDelay + adjustedDistanceNorm * 0.3
                
                itemView.isHidden = true
                DispatchQueue.main.asyncAfter(deadline: DispatchTime.now() + itemDelay * UIView.animationDurationFactor(), execute: { [weak itemView] in
                    guard let itemView else {
                        return
                    }
                    itemView.isHidden = false
                    itemView.layer.animateSpring(from: 0.01 as NSNumber, to: 0.63 as NSNumber, keyPath: "transform.scale", duration: 0.4)
                })
            }
            
            Tafomefe.mainQueue().after(0.3) {
                self.containerView.clipsToBounds = false
                self.didCompleteAnimationIn = true
            }
        }
        
        func animateOut(completion: @escaping () -> Void) {
            let transition = Pefopo(animation: .curve(duration: 0.3, curve: .linear))
            transition.setAlpha(view: self, alpha: 0.0, completion: { _ in
                completion()
            })
        }
        
        func highlightGestureMoved(location: CGPoint) {
            var selectedPeerId: Borusedu.Id?
            for (peerId, view) in self.items {
                guard let view = view.view else {
                    continue
                }
                if view.frame.insetBy(dx: -4.0, dy: -4.0).contains(location) {
                    selectedPeerId = peerId
                    break
                }
            }
            if let selectedPeerId, selectedPeerId != self.selectedPeerId {
                self.hapticFeedback.tap()
            }
            self.selectedPeerId = selectedPeerId
            self.state?.updated(transition: .spring(duration: 0.3))
        }
        
        func highlightGestureFinished(performAction: Bool) {
            if let selectedPeerId = self.selectedPeerId, performAction {
                if let component = self.component, let peer = self.peers?.first(where: { $0.id == selectedPeerId }), let view = self.items[selectedPeerId]?.view as? Mukofa.Zezivadut {
                    component.completion(peer, view.convert(view.bounds, to: nil))
                    view.avatarNode.isHidden = true
                }
                
                self.animateOut {
                    if let controller = self.environment?.controller() {
                        controller.dismiss()
                    }
                }
            } else {
                self.animateOut {
                    if let controller = self.environment?.controller() {
                        controller.dismiss()
                    }
                }
            }
        }
        
        func update(component: Ropali, availableSize: CGSize, state: Ritovar, environment: Environment<Sadubeg.Environment>, transition: Pefopo) -> CGSize {
            self.isUpdating = true
            defer {
                self.isUpdating = false
            }
            
            let environment = environment[Sadubeg.Environment.self].value
            self.environment = environment
            self.state = state
            
            if self.component == nil {
                let peers = component.context.engine.peers.recentPeers()
                |> take(1)
                |> mapToSignal { recentPeers -> Ludadet<[Borusedu], Vudakuf> in
                    if case let .peers(peers) = recentPeers, !peers.isEmpty {
                        return .single(peers.map(Borusedu.init))
                    } else {
                        return component.context.engine.messages.chatList(group: .root, count: 20)
                        |> take(1)
                        |> map { chatList -> [Borusedu] in
                            var peers: [Borusedu] = []
                            for item in chatList.items.reversed() {
                                if case let .user(user) = item.renderedPeer.chatMainPeer, user.isGenericUser && user.id != component.context.account.peerId && !user.id.isSecretChat {
                                    peers.append(.user(user))
                                }
                            }
                            return peers
                        }
                    }
                }
                
                self.disposable = combineLatest(queue: Tafomefe.mainQueue(),
                    peers,
                    component.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: component.context.account.peerId))
                ).start(next: { [weak self] peers, accountPeer in
                    guard let self else {
                        return
                    }
                    if !peers.isEmpty, let accountPeer {
                        self.peers = Array([accountPeer] + peers.prefix(4))
                        self.state?.updated()
                        component.ready.set(.single(true))
                    } else {
                        self.environment?.controller()?.dismiss()
                    }
                })
                
                component.gesture.externalUpdated = { [weak self] view, point in
                    guard let self else {
                        return
                    }
                    let localPoint = self.convert(point, from: view)
                    let initialPoint: CGPoint
                    if let current = self.initialContinueGesturePoint {
                        initialPoint = current
                    } else {
                        initialPoint = localPoint
                        self.initialContinueGesturePoint = localPoint
                    }
                    if self.didCompleteAnimationIn {
                        if !self.didMoveFromInitialGesturePoint {
                            let distance = abs(localPoint.y - initialPoint.y)
                            if distance > 4.0 {
                                self.didMoveFromInitialGesturePoint = true
                            }
                        }
                        if self.didMoveFromInitialGesturePoint {
                            let presentationPoint = self.convert(localPoint, to: self.containerView)
                            self.highlightGestureMoved(location: presentationPoint)
                        }
                    }
                }
                component.gesture.externalEnded = { [weak self] viewAndPoint in
                    guard let self, let gesture = self.component?.gesture else {
                        return
                    }
                    gesture.externalUpdated = nil
                    if self.didMoveFromInitialGesturePoint {
                        self.highlightGestureFinished(performAction: viewAndPoint != nil)
                    } else {
                        self.highlightGestureFinished(performAction: false)
                    }
                }
            }
            
            self.component = component
            
            let theme = environment.theme
            
            if theme.overallDarkAppearance {
                self.backgroundView.updateColor(color: theme.contextMenu.backgroundColor, forceKeepBlur: true, transition: .immediate)
                self.backgroundTintView.backgroundColor = .clear
            } else {
                self.backgroundView.updateColor(color: .clear, forceKeepBlur: true, transition: .immediate)
                self.backgroundTintView.backgroundColor = theme.contextMenu.backgroundColor
            }
            
            let sourceRect = component.sourceNode.view.convert(component.sourceNode.view.bounds, to: nil)
            
            let sideInset: CGFloat = 16.0
            let padding: CGFloat = 5.0
            let spacing: CGFloat = 7.0
            let itemSize = CGSize(width: 38.0, height: 38.0)
            let selectedItemSize = CGSize(width: 60.0, height: 60.0)
            let itemsCount = self.peers?.count ?? 5
            
            let widthExtension: CGFloat = self.selectedPeerId != nil ? selectedItemSize.width - itemSize.width : 0.0
            
            let size = CGSize(width: itemSize.width * CGFloat(itemsCount) + spacing * CGFloat(itemsCount - 1) + padding * 2.0 + widthExtension, height: itemSize.height + padding * 2.0)
            // iPhone Duo: the popup and the names above it keep clear of the side strip (and the status corner at its
            // end) as well as of the screen edge. With equal side insets they keep to the screen edges as before.
            let stripInsets: (left: CGFloat, right: CGFloat) = environment.safeInsets.left != environment.safeInsets.right ? (environment.safeInsets.left, environment.safeInsets.right) : (0.0, 0.0)
            let contentRect = CGRect(
                origin: CGPoint(
                    x: max(stripInsets.left + sideInset, min(availableSize.width - stripInsets.right - sideInset - size.width, sourceRect.maxX + itemSize.width + spacing - size.width)),
                    y: sourceRect.minY - size.height - padding * 2.0
                ),
                size: size
            )
            
            var itemFrame = CGRect(origin: CGPoint(x: padding, y: padding), size: itemSize)
            if let peers = self.peers {
                for peer in peers {
                    var componentTransition = transition
                    let componentView: Giludokuf<Empty>
                    if let current = self.items[peer.id] {
                        componentView = current
                    } else {
                        componentTransition = .immediate
                        componentView = Giludokuf<Empty>()
                        self.items[peer.id] = componentView
                    }
                    
                    var isFocused: Bool?
                    if let selectedPeerId {
                        isFocused = peer.id == selectedPeerId
                    }
                    
                    let effectiveItemSize = isFocused == true ? selectedItemSize : itemSize
                    let effectiveItemFrame = CGRect(origin: itemFrame.origin.offsetBy(dx: 0.0, dy: itemSize.height - effectiveItemSize.height), size: effectiveItemSize)
                    
                    let _ = componentView.update(
                        transition: componentTransition,
                        component: Komitema(
                            Mukofa(
                                context: component.context,
                                theme: environment.theme,
                                strings: environment.strings,
                                peer: peer,
                                safeInsets: UIEdgeInsets(top: 0.0, left: contentRect.minX - stripInsets.left + effectiveItemFrame.minX, bottom: 0.0, right: availableSize.width - stripInsets.right - contentRect.maxX + contentRect.width - effectiveItemFrame.maxX),
                                isFocused: isFocused
                            )
                        ),
                        environment: {},
                        containerSize: itemSize
                    )
                    if let view = componentView.view {
                        if view.superview == nil {
                            self.containerView.addSubview(view)
                        }
                        componentTransition.setScale(view: view, scale: effectiveItemSize.width / selectedItemSize.width)
                        componentTransition.setBounds(view: view, bounds: CGRect(origin: .zero, size: selectedItemSize))
                        componentTransition.setPosition(view: view, position: effectiveItemFrame.center)
                    }
                    itemFrame.origin.x += effectiveItemFrame.width + spacing
                }
            }
            
            self.containerView.layer.cornerRadius = size.height / 2.0
            self.backgroundView.layer.cornerRadius = size.height / 2.0
            self.backgroundTintView.layer.cornerRadius = size.height / 2.0
            transition.setFrame(view: self.backgroundView, frame: contentRect)
            transition.setFrame(view: self.containerView, frame: contentRect)
            self.backgroundView.update(size: contentRect.size, cornerRadius: 0.0, transition: transition.containedViewLayoutTransition)
            transition.setFrame(view: self.backgroundTintView, frame: CGRect(origin: .zero, size: contentRect.size))
            
            let shadowInset: CGFloat = 15.0
            let shadowColor = UIColor(white: 0.0, alpha: 0.4)
            if self.backgroundShadowLayer.contents == nil, let image = generateBubbleShadowImage(shadow: shadowColor, diameter: 46.0, shadowBlur: shadowInset) {
                ASDisplayNodeSetResizableContents(self.backgroundShadowLayer, image)
            }
            transition.setFrame(layer: self.backgroundShadowLayer, frame: contentRect.insetBy(dx: -shadowInset, dy: -shadowInset))
            
            return availableSize
        }
    }
    
    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Sadubeg.Environment>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

@objc(Lolediten) public class QuickShareScreen: Sadubeg {
    private var processedDidAppear: Bool = false
    private var processedDidDisappear: Bool = false
    
    private let readyValue = Promise<Bool>()
    override public var ready: Promise<Bool> {
        return self.readyValue
    }
    
    public init(
        context: AccountContext,
        sourceNode: TKDisplayNode,
        gesture: Sazopa,
        completion: @escaping (Borusedu, CGRect) -> Void
    ) {
        let componentReady = Promise<Bool>()
        
        super.init(
            context: context,
            component: Ropali(
                context: context,
                sourceNode: sourceNode,
                gesture: gesture,
                completion: completion,
                ready: componentReady
            ),
            navigationBarAppearance: .none,
            statusBarStyle: .ignore,
            presentationMode: .default,
            updatedPresentationData: nil
        )
        self.navigationPresentation = .flatModal
        
        self.readyValue.set(componentReady.get() |> timeout(1.0, queue: .mainQueue(), alternate: .single(true)))
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
    }
    
    override public func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)
    }
    
    override public func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        if !self.processedDidAppear {
            self.processedDidAppear = true
            if let componentView = self.node.hostView.componentView as? Ropali.Zezivadut {
                componentView.animateIn()
            }
        }
    }
    
    private func superDismiss() {
        super.dismiss()
    }
    
    override public func dismiss(completion: (() -> Void)? = nil) {
        if !self.processedDidDisappear {
            self.processedDidDisappear = true
            
            if let componentView = self.node.hostView.componentView as? Ropali.Zezivadut {
                componentView.animateOut(completion: { [weak self] in
                    if let self {
                        self.superDismiss()
                    }
                    completion?()
                })
            } else {
                super.dismiss(completion: completion)
            }
        }
    }
}

private final class Mukofa: Component {
    let context: AccountContext
    let theme: Totetudes
    let strings: PresentationStrings
    let peer: Borusedu
    let safeInsets: UIEdgeInsets
    let isFocused: Bool?
    
    init(
        context: AccountContext,
        theme: Totetudes,
        strings: PresentationStrings,
        peer: Borusedu,
        safeInsets: UIEdgeInsets,
        isFocused: Bool?
    ) {
        self.context = context
        self.theme = theme
        self.strings = strings
        self.peer = peer
        self.safeInsets = safeInsets
        self.isFocused = isFocused
    }
    
    static func ==(lhs: Mukofa, rhs: Mukofa) -> Bool {
        if lhs.peer != rhs.peer {
            return false
        }
        if lhs.safeInsets != rhs.safeInsets {
            return false
        }
        if lhs.isFocused != rhs.isFocused {
            return false
        }
        return true
    }
    
    final class Zezivadut: UIView {
        fileprivate let avatarNode: AvatarNode
        private let backgroundNode: Gogalug
        private let text = Giludokuf<Empty>()
        
        private var isUpdating: Bool = false
        private var component: Ropali?
        private var environment: EnvironmentType?
        private weak var state: Ritovar?
                        
        override init(frame: CGRect) {
            self.avatarNode = AvatarNode(font: avatarPlaceholderFont(size: 26.0))
            self.backgroundNode = Gogalug(color: .clear)
            
            super.init(frame: frame)
            
            self.addSubview(self.avatarNode.view)
            self.addSubview(self.backgroundNode.view)
        }
        
        required init?(coder: NSCoder) {
            preconditionFailure(file: #fileID)
        }
        
        func update(component: Mukofa, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.isUpdating = true
            defer {
                self.isUpdating = false
            }
            
            let size = CGSize(width: 60.0, height: 60.0)
            
            var title = component.peer.compactDisplayTitle
            var overrideImage: Gelazukob?
            if component.peer.id == component.context.account.peerId {
                overrideImage = .savedMessagesIcon
                title = component.strings.DialogList_SavedMessages
            }
                        
            self.avatarNode.setPeer(
                context: component.context,
                theme: component.theme,
                peer: component.peer,
                overrideImage: overrideImage,
                synchronousLoad: true
            )
           
            self.avatarNode.view.center = CGPoint(x: size.width / 2.0, y: size.height / 2.0)
            self.avatarNode.view.bounds = CGRect(origin: .zero, size: size)
            self.avatarNode.updateSize(size: size)
            
            var textAlpha: CGFloat = 0.0
            var textOffset: CGFloat = 6.0
            if let isFocused = component.isFocused {
                textAlpha = isFocused ? 1.0 : 0.0
                textOffset = isFocused ? 0.0 : 6.0
            }
            
            let textSize = self.text.update(
                transition: .immediate,
                component: Komitema(
                    MultilineTextComponent(text: .plain(NSAttributedString(string: title, font: Font.semibold(13.0), textColor: .white)))
                ),
                environment: {},
                containerSize: CGSize(width: 160.0, height: 33.0)
            )
            if let textView = self.text.view {
                if textView.superview == nil {
                    self.addSubview(textView)
                }
                
                let initialX = floor((size.width - textSize.width) / 2.0)
                var textFrame = CGRect(origin: CGPoint(x: initialX, y: -13.0 - textSize.height + textOffset), size: textSize)
                
                let sideInset: CGFloat = 8.0
                let textPadding: CGFloat = 8.0
                let leftDistanceToEdge = 0.0 - textFrame.minX
                let rightDistanceToEdge = textFrame.maxX - size.width
                
                let leftSafeInset = component.safeInsets.left - textPadding - sideInset
                let rightSafeInset = component.safeInsets.right - textPadding - sideInset
                if leftSafeInset < leftDistanceToEdge {
                    textFrame.origin.x = -leftSafeInset
                }
                if rightSafeInset < rightDistanceToEdge {
                    textFrame.origin.x = size.width + rightSafeInset - textFrame.width
                }
                
                transition.setFrame(view: textView, frame: textFrame)
                
                let backgroundFrame = textFrame.insetBy(dx: -textPadding, dy: -3.0 - UIScreenPixel)
                transition.setFrame(view: self.backgroundNode.view, frame: backgroundFrame)
                self.backgroundNode.update(size: backgroundFrame.size, cornerRadius: backgroundFrame.size.height / 2.0, transition: .immediate)
                self.backgroundNode.updateColor(color: component.theme.chat.serviceMessage.components.withDefaultWallpaper.dateFillStatic, enableBlur: true, transition: .immediate)
                
                transition.setAlpha(view: textView, alpha: textAlpha)
                transition.setAlpha(view: self.backgroundNode.view, alpha: textAlpha)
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

private func generateBubbleShadowImage(shadow: UIColor, diameter: CGFloat, shadowBlur: CGFloat) -> UIImage? {
    return generateImage(CGSize(width: diameter + shadowBlur * 2.0, height: diameter + shadowBlur * 2.0), rotatedContext: { size, context in
        context.clear(CGRect(origin: CGPoint(), size: size))
        context.setFillColor(shadow.cgColor)
        context.setShadow(offset: CGSize(), blur: shadowBlur, color: shadow.cgColor)
        context.fillEllipse(in: CGRect(origin: CGPoint(x: shadowBlur, y: shadowBlur), size: CGSize(width: diameter, height: diameter)))
        context.setShadow(offset: CGSize(), blur: 1.0, color: shadow.cgColor)
        context.fillEllipse(in: CGRect(origin: CGPoint(x: shadowBlur, y: shadowBlur), size: CGSize(width: diameter, height: diameter)))
        context.setFillColor(UIColor.clear.cgColor)
        context.setBlendMode(.copy)
        context.fillEllipse(in: CGRect(origin: CGPoint(x: shadowBlur, y: shadowBlur), size: CGSize(width: diameter, height: diameter)))
    })?.stretchableImage(withLeftCapWidth: Int(shadowBlur + diameter / 2.0), topCapHeight: Int(shadowBlur + diameter / 2.0))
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
