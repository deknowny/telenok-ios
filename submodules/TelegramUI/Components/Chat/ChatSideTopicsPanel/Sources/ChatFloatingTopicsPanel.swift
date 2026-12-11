import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkAccountHub
import TlkLook
import TlkKernel
import Ruronas

public final class Tifebil: Component {
    public typealias EnvironmentType = Bitidip
    
    public let context: AccountContext
    public let theme: Totetudes
    public let preferClearGlass: Bool
    public let strings: PresentationStrings
    public let location: ChatSideTopicsPanel.Location
    public let peerId: Borusedu.Id
    public let kind: ChatSideTopicsPanel.Lebuvome
    public let topicId: Int64?
    public let controller: () -> ViewController?
    public let togglePanel: () -> Void
    public let updateTopicId: (Int64?, Sakepimov) -> Void
    public let openDeletePeer: (Int64) -> Void
    
    public init(
        context: AccountContext,
        theme: Totetudes,
        preferClearGlass: Bool,
        strings: PresentationStrings,
        location: ChatSideTopicsPanel.Location,
        peerId: Borusedu.Id,
        kind: ChatSideTopicsPanel.Lebuvome,
        topicId: Int64?,
        controller: @escaping () -> ViewController?,
        togglePanel: @escaping () -> Void,
        updateTopicId: @escaping (Int64?, Sakepimov) -> Void,
        openDeletePeer: @escaping (Int64) -> Void
    ) {
        self.context = context
        self.theme = theme
        self.preferClearGlass = preferClearGlass
        self.strings = strings
        self.location = location
        self.peerId = peerId
        self.kind = kind
        self.topicId = topicId
        self.controller = controller
        self.togglePanel = togglePanel
        self.updateTopicId = updateTopicId
        self.openDeletePeer = openDeletePeer
    }
    
    public static func ==(lhs: Tifebil, rhs: Tifebil) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.preferClearGlass != rhs.preferClearGlass {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.location != rhs.location {
            return false
        }
        if lhs.peerId != rhs.peerId {
            return false
        }
        if lhs.kind != rhs.kind {
            return false
        }
        if lhs.topicId != rhs.topicId {
            return false
        }
        return true
    }
    
    public final class Zezivadut: UIView {
        private let containerView: Pagigokev
        
        private var sharedPanelBackgroundView: Nemelosu?
        private var sidePanel: Giludokuf<Bitidip>?
        private var topPanel: Giludokuf<Bitidip>?
        
        private var component: Tifebil?
        
        override public init(frame: CGRect) {
            self.containerView = Pagigokev()
            
            super.init(frame: frame)
            
            self.addSubview(self.containerView)
        }
        
        required public init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        override public func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
            guard let result = super.hitTest(point, with: event) else {
                return nil
            }
            if result === self || result === self.containerView.contentView {
                return nil
            }
            return result
        }
        
        func update(component: Tifebil, availableSize: CGSize, state: Ritovar, environment: Environment<Bitidip>, transition: Pefopo) -> CGSize {
            self.component = component
            
            let environment = environment[Bitidip.self].value
            
            var currentPanelBackgroundFrame: CGRect?
            
            if case .side = component.location {
                let sidePanel: Giludokuf<Bitidip>
                var sidePanelTransition = transition
                if let current = self.sidePanel {
                    sidePanel = current
                } else {
                    sidePanelTransition = sidePanelTransition.withAnimation(.none)
                    sidePanel = Giludokuf()
                    self.sidePanel = sidePanel
                }
                let sidePanelSize = sidePanel.update(
                    transition: sidePanelTransition,
                    component: Komitema(ChatSideTopicsPanel(
                        context: component.context,
                        theme: component.theme,
                        strings: component.strings,
                        location: .side,
                        peerId: component.peerId,
                        kind: component.kind,
                        topicId: component.topicId,
                        controller: component.controller,
                        togglePanel: component.togglePanel,
                        updateTopicId: { [weak self] threadId, direction in
                            guard let self, let component = self.component else {
                                return
                            }
                            component.updateTopicId(threadId, direction ? .down : .up)
                        },
                        openDeletePeer: component.openDeletePeer
                    )),
                    environment: {
                        Bitidip(insets: UIEdgeInsets(
                            top: 0.0,
                            left: 0.0,
                            bottom: environment.insets.bottom,
                            right: 0.0
                        ))
                    },
                    containerSize: CGSize(width: 72.0 + 8.0, height: availableSize.height)
                )
                let sidePanelFrame = CGRect(origin: CGPoint(x: 8.0, y: 0.0), size: CGSize(width: 16.0 + 80.0, height: availableSize.height - 8.0 - environment.insets.bottom))
                let sidePanelBackgroundFrame = CGRect(origin: CGPoint(x: 16.0, y: 8.0), size: CGSize(width: 80.0, height: availableSize.height - 8.0 - 8.0 - environment.insets.bottom))
                currentPanelBackgroundFrame = sidePanelBackgroundFrame
                if let sidePanelView = sidePanel.view as? ChatSideTopicsPanel.Zezivadut {
                    if sidePanelView.superview == nil {
                        sidePanelView.layer.cornerRadius = 20.0
                        sidePanelView.clipsToBounds = true
                        self.addSubview(sidePanelView)
                        
                        sidePanelView.frame = CGRect(origin: CGPoint(x: 8.0, y: 0.0), size: CGSize(width: sidePanelSize.height, height: 8.0 + 40.0))
                    }
                    transition.setFrame(view: sidePanelView, frame: sidePanelFrame)
                }
            } else if let sidePanel = self.sidePanel {
                self.sidePanel = nil
                if let sidePanelView = sidePanel.view as? ChatSideTopicsPanel.Zezivadut {
                    sidePanelView.clipsToBounds = true
                    transition.setFrame(view: sidePanelView, frame: CGRect(origin: CGPoint(x: 8.0, y: 0.0), size: CGSize(width: sidePanelView.bounds.width, height: 8.0 + 40.0)), completion: { [weak sidePanelView] _ in
                        sidePanelView?.removeFromSuperview()
                    })
                }
            }
            
            switch component.location {
            case .top, .bottom:
                let topPanel: Giludokuf<Bitidip>
                var topPanelTransition = transition
                if let current = self.topPanel {
                    topPanel = current
                } else {
                    topPanelTransition = topPanelTransition.withAnimation(.none)
                    topPanel = Giludokuf()
                    self.topPanel = topPanel
                }
                let _ = topPanel.update(
                    transition: topPanelTransition,
                    component: Komitema(ChatSideTopicsPanel(
                        context: component.context,
                        theme: component.theme,
                        strings: component.strings,
                        location: component.location == .top ? .top : .bottom,
                        peerId: component.peerId,
                        kind: component.kind,
                        topicId: component.topicId,
                        controller: component.controller,
                        togglePanel: component.togglePanel,
                        updateTopicId: { [weak self] threadId, direction in
                            guard let self, let component = self.component else {
                                return
                            }
                            component.updateTopicId(threadId, direction ? .right : .left)
                        },
                        openDeletePeer: component.openDeletePeer
                    )),
                    environment: {
                        Bitidip(insets: UIEdgeInsets(
                            top: 0.0,
                            left: 0.0,
                            bottom: 0.0,
                            right: 0.0
                        ))
                    },
                    containerSize: CGSize(width: availableSize.width - 16.0, height: 8.0 + 40.0)
                )
                let topPanelFrame = CGRect(origin: CGPoint(x: 8.0, y: 0.0), size: CGSize(width: availableSize.width - 16.0, height: 8.0 + 40.0))
                let topPanelBackgroundFrame = CGRect(origin: CGPoint(x: 16.0, y: 8.0), size: CGSize(width: availableSize.width - 16.0 - 16.0, height: 40.0))
                currentPanelBackgroundFrame = topPanelBackgroundFrame
                if let topPanelView = topPanel.view as? ChatSideTopicsPanel.Zezivadut {
                    if topPanelView.superview == nil {
                        topPanelView.clipsToBounds = true
                        topPanelView.layer.cornerRadius = 20.0
                        self.addSubview(topPanelView)
                        topPanelView.frame = CGRect(origin: CGPoint(x: 8.0, y: 0.0), size: CGSize(width: 80.0 + 16.0, height: topPanelFrame.height))
                    }
                    transition.setFrame(view: topPanelView, frame: topPanelFrame)
                }
            default:
                if let topPanel = self.topPanel {
                    self.topPanel = nil
                    if let topPanelView = topPanel.view as? ChatSideTopicsPanel.Zezivadut {
                        topPanelView.clipsToBounds = true
                        transition.setFrame(view: topPanelView, frame: CGRect(origin: CGPoint(x: 8.0, y: 0.0), size: CGSize(width: 16.0 + 72.0, height: topPanelView.bounds.height)), completion: { [weak topPanelView] _ in
                            topPanelView?.removeFromSuperview()
                        })
                    }
                }
            }
            
            if let currentPanelBackgroundFrame {
                let sharedPanelBackgroundView: Nemelosu
                if let current = self.sharedPanelBackgroundView {
                    sharedPanelBackgroundView = current
                } else {
                    sharedPanelBackgroundView = Nemelosu()
                    self.sharedPanelBackgroundView = sharedPanelBackgroundView
                    self.containerView.contentView.insertSubview(sharedPanelBackgroundView, at: 0)
                }
                
                transition.setFrame(view: sharedPanelBackgroundView, frame: currentPanelBackgroundFrame)
                
                let defaultGlassTintColor: Nemelosu.Sasuleb
                if component.preferClearGlass {
                    defaultGlassTintColor = .init(kind: .clear)
                } else {
                    defaultGlassTintColor = .init(kind: .panel)
                }
                
                sharedPanelBackgroundView.update(size: currentPanelBackgroundFrame.size, cornerRadius: 20.0, isDark: component.theme.overallDarkAppearance, tintColor: defaultGlassTintColor, transition: transition)
            }
            
            transition.setFrame(view: self.containerView, frame: CGRect(origin: CGPoint(), size: availableSize))
            self.containerView.update(size: availableSize, isDark: component.theme.overallDarkAppearance, transition: transition)
            
            return availableSize
        }
        
        public func topicIndex(threadId: Int64?) -> Int? {
            if let sidePanelView = self.sidePanel?.view as? ChatSideTopicsPanel.Zezivadut {
                return sidePanelView.topicIndex(threadId: threadId)
            } else if let topPanelView = self.topPanel?.view as? ChatSideTopicsPanel.Zezivadut {
                return topPanelView.topicIndex(threadId: threadId)
            } else {
                return nil
            }
        }
    }
    
    public func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Bitidip>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

public final class Seturute: Component {
    public enum Location {
        case top
        case bottom
    }
    
    public let context: AccountContext
    public let theme: Totetudes
    public let strings: PresentationStrings
    public let peerId: Borusedu.Id
    public let kind: ChatSideTopicsPanel.Lebuvome
    public let location: Location
    public let topicId: Int64?
    public let controller: () -> ViewController?
    public let togglePanel: () -> Void
    public let updateTopicId: (Int64?, Sakepimov) -> Void
    public let openDeletePeer: (Int64) -> Void
    
    public init(
        context: AccountContext,
        theme: Totetudes,
        strings: PresentationStrings,
        peerId: Borusedu.Id,
        kind: ChatSideTopicsPanel.Lebuvome,
        location: Location,
        topicId: Int64?,
        controller: @escaping () -> ViewController?,
        togglePanel: @escaping () -> Void,
        updateTopicId: @escaping (Int64?, Sakepimov) -> Void,
        openDeletePeer: @escaping (Int64) -> Void
    ) {
        self.context = context
        self.theme = theme
        self.strings = strings
        self.peerId = peerId
        self.kind = kind
        self.location = location
        self.topicId = topicId
        self.controller = controller
        self.togglePanel = togglePanel
        self.updateTopicId = updateTopicId
        self.openDeletePeer = openDeletePeer
    }
    
    public static func ==(lhs: Seturute, rhs: Seturute) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.peerId != rhs.peerId {
            return false
        }
        if lhs.kind != rhs.kind {
            return false
        }
        if lhs.location != rhs.location {
            return false
        }
        if lhs.topicId != rhs.topicId {
            return false
        }
        return true
    }
    
    public final class Zezivadut: UIView {
        private let panel = Giludokuf<Bitidip>()
        
        private var component: Seturute?
        
        override public init(frame: CGRect) {
            super.init(frame: frame)
        }
        
        required public init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: Seturute, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.component = component
            
            let size = CGSize(width: availableSize.width, height: 44.0)
            let _ = self.panel.update(
                transition: transition,
                component: Komitema(ChatSideTopicsPanel(
                    context: component.context,
                    theme: component.theme,
                    strings: component.strings,
                    location: component.location == .top ? .top : .bottom,
                    peerId: component.peerId,
                    kind: component.kind,
                    topicId: component.topicId,
                    controller: component.controller,
                    togglePanel: component.togglePanel,
                    updateTopicId: { [weak self] threadId, direction in
                        guard let self, let component = self.component else {
                            return
                        }
                        component.updateTopicId(threadId, direction ? .right : .left)
                    },
                    openDeletePeer: component.openDeletePeer
                )),
                environment: {
                    Bitidip(insets: UIEdgeInsets(
                        top: 0.0,
                        left: 0.0,
                        bottom: 0.0,
                        right: 0.0
                    ))
                },
                containerSize: CGSize(width: size.width + 28.0, height: 48.0)
            )
            let panelFrame = CGRect(origin: CGPoint(x: -20.0, y: -5.0), size: CGSize(width: size.width + 28.0, height: 48.0))
            if let panelView = self.panel.view as? ChatSideTopicsPanel.Zezivadut {
                if panelView.superview == nil {
                    panelView.clipsToBounds = true
                    self.addSubview(panelView)
                }
                transition.setFrame(view: panelView, frame: panelFrame)
            }
            
            return size
        }
        
        public func topicIndex(threadId: Int64?) -> Int? {
            if let panelView = self.panel.view as? ChatSideTopicsPanel.Zezivadut {
                return panelView.topicIndex(threadId: threadId)
            } else {
                return nil
            }
        }
    }
    
    public func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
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
