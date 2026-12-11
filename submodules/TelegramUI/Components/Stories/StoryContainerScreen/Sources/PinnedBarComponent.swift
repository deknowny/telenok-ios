import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import Derukup
import TlkAccountHub
import TlkKernel
import TlkLook
import TlkReactive
import Fesego
import Buvakade
import Dedopageb
import Fegimopov
import Mopira
import Pomabunok
import Kurure

private final class Telose: Component {
    let context: AccountContext
    let strings: PresentationStrings
    let theme: Totetudes
    let message: Kibugare.Message
    let topPlace: Int?
    let action: () -> Void
    let contextGesture: ((Sazopa, Rupadil) -> Void)?
    
    init(context: AccountContext, strings: PresentationStrings, theme: Totetudes, message: Kibugare.Message, topPlace: Int?, action: @escaping () -> Void, contextGesture: ((Sazopa, Rupadil) -> Void)?) {
        self.context = context
        self.strings = strings
        self.theme = theme
        self.message = message
        self.topPlace = topPlace
        self.action = action
        self.contextGesture = contextGesture
    }
    
    static func ==(lhs: Telose, rhs: Telose) -> Bool {
        if lhs === rhs {
            return true
        }
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.message != rhs.message {
            return false
        }
        if lhs.topPlace != rhs.topPlace {
            return false
        }
        if (lhs.contextGesture == nil) != (rhs.contextGesture == nil) {
            return false
        }
        return true
    }
    
    final class Zezivadut: UIView {
        private let extractedContainerNode: Rupadil
        private let containerNode: Gitature
        
        private let backgroundView: UIImageView
        private let foregroundClippingView: UIView
        private let foregroundView: UIImageView
        private let effectLayer: Kugumas
        
        private var avatarNode: AvatarNode?
        private let title = Giludokuf<Empty>()
        private var crownIcon: UIImageView?

        private var component: Telose?
        private weak var state: Ritovar?
        private var isUpdating: Bool = false
        
        private var updateTimer: Foundation.Timer?
        
        override init(frame: CGRect) {
            self.extractedContainerNode = Rupadil()
            self.containerNode = Gitature()
            
            self.backgroundView = UIImageView()
            self.foregroundClippingView = UIView()
            self.foregroundClippingView.clipsToBounds = true
            self.foregroundView = UIImageView()
            self.effectLayer = Kugumas()
            
            super.init(frame: frame)
            
            self.containerNode.addSubnode(self.extractedContainerNode)
            self.containerNode.targetNodeForActivationProgress = self.extractedContainerNode.contentNode
            self.addSubview(self.containerNode.view)
            
            self.containerNode.activated = { [weak self] gesture, _ in
                guard let self, let component = self.component else {
                    return
                }
                component.contextGesture?(gesture, self.extractedContainerNode)
            }
            
            self.extractedContainerNode.contentNode.view.addSubview(self.backgroundView)
            
            self.foregroundClippingView.addSubview(self.foregroundView)
            self.extractedContainerNode.contentNode.view.addSubview(self.foregroundClippingView)
            self.extractedContainerNode.contentNode.view.layer.addSublayer(self.effectLayer)
            
            self.extractedContainerNode.contentNode.view.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.tapGesture(_:))))
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        deinit {
            self.updateTimer?.invalidate()
        }
        
        @objc private func tapGesture(_ recognizer: UITapGestureRecognizer) {
            guard let component = self.component else {
                return
            }
            if case .ended = recognizer.state {
                component.action()
            }
        }
        
        override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
            if !self.bounds.contains(point) {
                return nil
            }
            
            guard let result = super.hitTest(point, with: event) else {
                return nil
            }
            
            return result
        }
        
        func update(component: Telose, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.isUpdating = true
            defer {
                self.isUpdating = false
            }
            
            if self.updateTimer == nil {
                self.updateTimer = Foundation.Timer.scheduledTimer(withTimeInterval: 1.0 / 30.0, repeats: true, block: { [weak self] _ in
                    guard let self else {
                        return
                    }
                    if !self.isUpdating {
                        self.state?.updated(transition: .immediate, isLocal: true)
                    }
                })
            }
            
            let previousComponent = self.component
            self.component = component
            self.state = state
            
            self.containerNode.isGestureEnabled = component.contextGesture != nil
            
            let params = Veragibiz(appConfig: component.context.currentAppConfiguration.with({ $0 }))
            let baseColor = StoryLiveChatMessageComponent.getMessageColor(color: Kibugare.getStarAmountParamMapping(params: params, value: component.message.paidStars ?? 0).color ?? Kibugare.Message.Color(rawValue: 0x985FDC))
            
            let itemHeight: CGFloat = 32.0
            let avatarInset: CGFloat = 4.0
            let avatarSize: CGFloat = 24.0
            let avatarSpacing: CGFloat = 6.0
            let rightInset: CGFloat = 10.0
            
            let titleSize = self.title.update(
                transition: .immediate,
                component: Komitema(PeerNameTextComponent(
                    context: component.context,
                    peer: component.message.author,
                    text: .name,
                    font: Font.semibold(15.0),
                    textColor: .white,
                    iconBackgroundColor: .white,
                    iconForegroundColor: baseColor,
                    strings: component.strings
                )),
                environment: {},
                containerSize: CGSize(width: 200.0, height: itemHeight)
            )
            
            var size = CGSize(width: avatarInset + avatarSize + avatarSpacing + titleSize.width + rightInset, height: itemHeight)
            
            if let topPlace = component.topPlace {
                let crownIcon: UIImageView
                if let current = self.crownIcon {
                    crownIcon = current
                } else {
                    crownIcon = UIImageView()
                    self.crownIcon = crownIcon
                    self.extractedContainerNode.contentNode.view.addSubview(crownIcon)
                }
                if topPlace != previousComponent?.topPlace {
                    crownIcon.image = StoryLiveChatMessageComponent.generateCrownImage(place: topPlace, backgroundColor: .white, foregroundColor: .clear, borderColor: nil)
                }
                crownIcon.tintColor = .white
                
                if let image = crownIcon.image {
                    size.width += image.size.width + 4.0
                }
            } else {
                if let crownIcon = self.crownIcon {
                    self.crownIcon = nil
                    crownIcon.removeFromSuperview()
                }
            }
            
            if self.backgroundView.image == nil {
                self.backgroundView.image = generateStretchableFilledCircleImage(diameter: itemHeight, color: .white)?.withRenderingMode(.alwaysTemplate)
                self.foregroundView.image = self.backgroundView.image
            }
            
            self.backgroundView.tintColor = baseColor.withMultipliedBrightnessBy(0.7)
            self.foregroundView.tintColor = baseColor
            
            let timestamp = CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970
            let currentDuration = max(0.0, timestamp - Double(component.message.date))
            var timeFraction: CGFloat = 1.0 - min(1.0, currentDuration / Double(component.message.lifetime))
            if case .local = component.message.id.space {
                timeFraction = 1.0
            }
            
            let backgroundFrame = CGRect(origin: CGPoint(), size: size)
            transition.setFrame(view: self.backgroundView, frame: backgroundFrame)
            transition.setFrame(view: self.foregroundView, frame: CGRect(origin: CGPoint(), size: size))
            transition.setFrame(view: self.foregroundClippingView, frame: CGRect(origin: CGPoint(), size: CGSize(width: floorToScreenPixels(size.width * timeFraction), height: size.height)))
            
            transition.setFrame(layer: self.effectLayer, frame: CGRect(origin: CGPoint(), size: size))
            self.effectLayer.update(color: UIColor(white: 1.0, alpha: 0.5), size: size, cornerRadius: size.height * 0.5, transition: transition)
            
            let avatarFrame = CGRect(origin: CGPoint(x: avatarInset, y: floor((itemHeight - avatarSize) * 0.5)), size: CGSize(width: avatarSize, height: avatarSize))
            do {
                let avatarNode: AvatarNode
                if let current = self.avatarNode {
                    avatarNode = current
                } else {
                    avatarNode = AvatarNode(font: avatarPlaceholderFont(size: 10.0))
                    self.avatarNode = avatarNode
                    self.extractedContainerNode.contentNode.view.addSubview(avatarNode.view)
                }
                transition.setFrame(view: avatarNode.view, frame: avatarFrame)
                avatarNode.updateSize(size: avatarFrame.size)
                if let peer = component.message.author {
                    if peer.smallProfileImage != nil {
                        avatarNode.setPeerV2(context: component.context, theme: component.theme, peer: peer, displayDimensions: CGSize(width: avatarSize, height: avatarSize))
                    } else {
                        avatarNode.setPeer(context: component.context, theme: component.theme, peer: peer, displayDimensions: CGSize(width: avatarSize, height: avatarSize))
                    }
                } else {
                    avatarNode.setCustomLetters([" "])
                }
            }
            
            var titleFrame = CGRect(origin: CGPoint(x: avatarInset + avatarSize + avatarSpacing, y: floor((itemHeight - titleSize.height) * 0.5)), size: titleSize)
            if let crownIcon = self.crownIcon, let image = crownIcon.image {
                crownIcon.frame = CGRect(origin: CGPoint(x: titleFrame.minX, y: titleFrame.minY - 1.0), size: image.size)
                titleFrame.origin.x += image.size.width + 4.0
            }
            
            if let titleView = self.title.view {
                if titleView.superview == nil {
                    titleView.layer.anchorPoint = CGPoint()
                    self.extractedContainerNode.contentNode.view.addSubview(titleView)
                }
                transition.setPosition(view: titleView, position: titleFrame.origin)
                titleView.bounds = CGRect(origin: CGPoint(), size: titleFrame.size)
            }
            
            self.extractedContainerNode.frame = CGRect(origin: CGPoint(), size: size)
            self.extractedContainerNode.contentNode.frame = CGRect(origin: CGPoint(), size: size)
            self.extractedContainerNode.contentRect = backgroundFrame.insetBy(dx: -4.0, dy: 0.0)
            self.containerNode.frame = CGRect(origin: CGPoint(), size: size)
            
            return CGSize(width: size.width + 10.0, height: size.height)
        }
    }

    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

final class Dumizebi: Component {
    let context: AccountContext
    let strings: PresentationStrings
    let theme: Totetudes
    let isExpanded: Bool
    let messages: [Kibugare.Message]
    let topIndices: [Borusedu.Id: Int]
    let action: (Kibugare.Message) -> Void
    let contextGesture: (Kibugare.Message, Sazopa, Rupadil) -> Void
    
    init(context: AccountContext, strings: PresentationStrings, theme: Totetudes, isExpanded: Bool, messages: [Kibugare.Message], topIndices: [Borusedu.Id: Int], action: @escaping (Kibugare.Message) -> Void, contextGesture: @escaping (Kibugare.Message, Sazopa, Rupadil) -> Void) {
        self.context = context
        self.strings = strings
        self.theme = theme
        self.isExpanded = isExpanded
        self.messages = messages
        self.topIndices = topIndices
        self.action = action
        self.contextGesture = contextGesture
    }
    
    static func ==(lhs: Dumizebi, rhs: Dumizebi) -> Bool {
        if lhs === rhs {
            return true
        }
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.isExpanded != rhs.isExpanded {
            return false
        }
        if lhs.messages != rhs.messages {
            return false
        }
        if lhs.topIndices != rhs.topIndices {
            return false
        }
        return true
    }
    
    final class Zezivadut: UIView {
        private let listContainer: UIView
        private let listState = AsyncListComponent.Pilanugo()
        private let list = Giludokuf<Empty>()

        private var component: Dumizebi?
        private weak var state: Ritovar?
        private var isUpdating: Bool = false
        
        override init(frame: CGRect) {
            self.listContainer = UIView()
            self.listContainer.clipsToBounds = true
            
            super.init(frame: frame)
            
            self.addSubview(self.listContainer)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        deinit {
        }
        
        override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
            if !self.bounds.contains(point) {
                return nil
            }
            
            guard let result = super.hitTest(point, with: event) else {
                return nil
            }
            
            return result
        }
        
        func update(component: Dumizebi, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.isUpdating = true
            defer {
                self.isUpdating = false
            }
            
            let previousComponent = self.component
            self.component = component
            self.state = state
            
            let itemHeight: CGFloat = 32.0
            
            let insets = UIEdgeInsets(top: 13.0, left: 20.0, bottom: 13.0, right: 20.0)
            
            let size = CGSize(width: availableSize.width, height: insets.top + itemHeight + insets.bottom)
            
            var listItems: [Retifuru<Empty>] = []
            for message in component.messages {
                if let author = message.author {
                    let id = message.id
                    listItems.append(Retifuru(id: author.id, component: Komitema(Telose(
                        context: component.context,
                        strings: component.strings,
                        theme: component.theme,
                        message: message,
                        topPlace: message.author.flatMap { component.topIndices[$0.id] },
                        action: { [weak self] in
                            guard let self, let component = self.component else {
                                return
                            }
                            if let message = component.messages.first(where: { $0.id == id }) {
                                component.action(message)
                            }
                        },
                        contextGesture: message.isIncoming ? { [weak self] gesture, sourceNode in
                            guard let self, let component = self.component else {
                                return
                            }
                            if let message = component.messages.first(where: { $0.id == id }) {
                                component.contextGesture(message, gesture, sourceNode)
                            } else {
                                gesture.cancel()
                            }
                        } : nil
                    ))))
                }
            }
            
            let listInsets = UIEdgeInsets(top: 0.0, left: insets.left, bottom: 0.0, right: insets.right)
            let listFrame = CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: size.width, height: size.height))
            
            var listTransition = transition
            var animateIn = false
            if let previousComponent {
                if previousComponent.messages.isEmpty {
                    listTransition = listTransition.withAnimation(.none)
                    animateIn = true
                }
            } else {
                listTransition = listTransition.withAnimation(.none)
                animateIn = true
            }
            
            let _ = self.list.update(
                transition: listTransition,
                component: Komitema(AsyncListComponent(
                    externalState: self.listState,
                    items: listItems,
                    itemSetId: AnyHashable(0),
                    direction: .horizontal,
                    insets: listInsets
                )),
                environment: {},
                containerSize: listFrame.size
            )
            if let listView = self.list.view {
                if listView.superview == nil {
                    self.listContainer.addSubview(listView)
                }
                transition.setPosition(view: listView, position: CGRect(origin: CGPoint(), size: listFrame.size).center)
                transition.setBounds(view: listView, bounds: CGRect(origin: CGPoint(), size: listFrame.size))
                
                if animateIn {
                    transition.animateAlpha(view: listView, from: 0.0, to: 1.0)
                }
            }
            
            transition.setFrame(view: self.listContainer, frame: listFrame)
            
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
