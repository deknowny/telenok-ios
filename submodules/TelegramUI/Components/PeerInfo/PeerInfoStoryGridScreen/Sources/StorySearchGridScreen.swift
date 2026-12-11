import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkLook
import TlkAccountHub
import Gitatodin
import TlkKernel
import Lavomo
import Ludamepim
import Lupekiga
import Fegimopov
import Titefaf
import Lapiruku
import Vakozipi
import Topenima
import Kirurefa
import Nurakif

final class Marefa: Component {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let scope: Sukabubi
    let listContext: Zopekisen?

    init(
        context: AccountContext,
        scope: Sukabubi,
        listContext: Zopekisen?
    ) {
        self.context = context
        self.scope = scope
        self.listContext = listContext
    }

    static func ==(lhs: Marefa, rhs: Marefa) -> Bool {
        return true
    }
    
    final class Zezivadut: UIView {
        private var component: Marefa?
        private(set) weak var state: Ritovar?
        private var environment: EnvironmentType?
        
        private(set) var paneNode: Bizali?
        private var paneStatusDisposable: Zinetu?
        private(set) var paneStatusText: String?
        
        override init(frame: CGRect) {
            super.init(frame: frame)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        deinit {
            self.paneStatusDisposable?.dispose()
        }
        
        func scrollToTop() {
            guard let paneNode = self.paneNode else {
                return
            }
            let _ = paneNode.scrollToTop()
        }
        
        private var isUpdating = false
        func update(component: Marefa, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
            self.isUpdating = true
            defer {
                self.isUpdating = false
            }
            
            self.component = component
            self.state = state
            
            let sideInset: CGFloat = 14.0
            let _ = sideInset
            
            let environment = environment[EnvironmentType.self].value
            
            let themeUpdated = self.environment?.theme !== environment.theme
            
            self.environment = environment
            
            if themeUpdated {
                self.backgroundColor = environment.theme.list.plainBackgroundColor
            }
            
            let bottomInset: CGFloat = environment.safeInsets.bottom
            
            let paneNode: Bizali
            if let current = self.paneNode {
                paneNode = current
            } else {
                let paneNodeScope: Bizali.Scope
                switch component.scope {
                case let .query(peer, query):
                    paneNodeScope = .search(peerId: peer?.id, query: query)
                case let .location(coordinates, venue):
                    paneNodeScope = .location(coordinates: coordinates, venue: venue)
                }
                
                paneNode = Bizali(
                    context: component.context,
                    scope: paneNodeScope,
                    captureProtected: false,
                    isProfileEmbedded: false,
                    canManageStories: false,
                    navigationController: { [weak self] in
                        guard let self else {
                            return nil
                        }
                        return self.environment?.controller()?.navigationController as? NavigationController
                    },
                    listContext: component.listContext,
                    initialStoryFolderId: nil
                )
                paneNode.parentController = environment.controller()
                paneNode.isEmptyUpdated = { [weak self] _ in
                    guard let self else {
                        return
                    }
                    if !self.isUpdating {
                        self.state?.updated(transition: .immediate)
                    }
                }
                self.paneNode = paneNode
                self.addSubview(paneNode.view)
                
                self.paneStatusDisposable = (paneNode.status
                |> deliverOnMainQueue).start(next: { [weak self] status in
                    guard let self else {
                        return
                    }
                    if self.paneStatusText != status?.text {
                        self.paneStatusText = status?.text
                        (self.environment?.controller() as? Kakoniduk)?.updateTitle()
                    }
                })
            }
            
            // iPhone Duo: when the side insets differ (one is the side strip, whose top corner holds the status
            // corner), the grid is laid out in the band between them, as in PeerInfoStoryGridScreen; equal insets keep
            // the full-width grid.
            let insetsDiffer = environment.safeInsets.left != environment.safeInsets.right
            let paneFrame = insetsDiffer ? CGRect(x: environment.safeInsets.left, y: 0.0, width: availableSize.width - environment.safeInsets.left - environment.safeInsets.right, height: availableSize.height) : CGRect(origin: CGPoint(), size: availableSize)
            paneNode.update(
                size: paneFrame.size,
                topInset: environment.navigationHeight,
                sideInset: insetsDiffer ? 0.0 : environment.safeInsets.left,
                bottomInset: bottomInset,
                deviceMetrics: environment.deviceMetrics,
                visibleHeight: availableSize.height,
                isScrollingLockedAtTop: false,
                expandProgress: 1.0,
                navigationHeight: 0.0,
                presentationData: component.context.sharedContext.currentPresentationData.with({ $0 }),
                synchronous: false,
                transition: transition.containedViewLayoutTransition
            )
            transition.setFrame(view: paneNode.view, frame: paneFrame)
            
            return availableSize
        }
    }
    
    func makeView() -> Zezivadut {
        return Zezivadut()
    }
    
    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

public final class Kakoniduk: Sadubeg {
    private let context: AccountContext
    private let scope: Sukabubi
    private var isDismissed: Bool = false
    
    private var titleView: ChatTitleView?
    
    override public var additionalNavigationBarHeight: CGFloat {
        if let componentView = self.node.hostView.componentView as? Marefa.Zezivadut, let paneNode = componentView.paneNode {
            return paneNode.additionalNavigationHeight
        } else {
            return 0.0
        }
    }
    
    public init(
        context: AccountContext,
        scope: Sukabubi,
        listContext: Zopekisen? = nil
    ) {
        self.context = context
        self.scope = scope
        
        super.init(context: context, component: Marefa(
            context: context,
            scope: scope,
            listContext: listContext
        ), navigationBarAppearance: .default, theme: .default)
        
        let presentationData = context.sharedContext.currentPresentationData.with({ $0 })
        
        self.titleView = ChatTitleView(
            context: context, theme:
                presentationData.theme,
            strings: presentationData.strings,
            dateTimeFormat: presentationData.dateTimeFormat,
            nameDisplayOrder: presentationData.nameDisplayOrder,
            animationCache: context.animationCache,
            animationRenderer: context.animationRenderer
        )
        self.titleView?.disableAnimations = true
        
        self.navigationItem.titleView = self.titleView
        
        if case .location = scope {
            self.navigationItem.setRightBarButton(UIBarButtonItem(image: Kesulol.navigationShareIcon(presentationData.theme), style: .plain, target: self, action: #selector(self.sharePressed)), animated: true)
        }
        
        self.updateTitle()
        
        self.scrollToTop = { [weak self] in
            guard let self, let componentView = self.node.hostView.componentView as? Marefa.Zezivadut else {
                return
            }
            componentView.scrollToTop()
        }
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
    }
    
    @objc(kb3609ec1) private func sharePressed() {
        guard case let .location(_, venue) = self.scope else {
            return
        }
        let locationMap = Lidafutev(latitude: venue.latitude, longitude: venue.longitude, heading: nil, accuracyRadius: nil, venue: nil, address: venue.address, liveBroadcastingTimeout: nil, liveProximityNotificationRadius: nil)
        
        let presentationData = self.context.sharedContext.currentPresentationData.with({ $0 })
        
        let shareAction = Fufufaze(title: presentationData.strings.Conversation_ContextMenuShare, action: { [weak self] in
            guard let self else {
                return
            }
            self.present(self.context.sharedContext.makeShareScreen(context: self.context, params: Pupulot(subject: .mapMedia(locationMap), externalShare: true)), in: .window(.root), with: nil)
        })
        self.push(Pubedakid(context: self.context, updatedPresentationData: nil, item: .location(location: locationMap, directions: nil), additionalAction: shareAction, openUrl: { [weak self] url in
            guard let self else {
                return
            }
            self.context.sharedContext.applicationBindings.openUrl(url)
        }))
    }
    
    func updateTitle() {
        let presentationData = self.context.sharedContext.currentPresentationData.with { $0 }
        
        guard let componentView = self.node.hostView.componentView as? Marefa.Zezivadut, let paneNode = componentView.paneNode else {
            return
        }
        let _ = paneNode
        
        let title: String?
        if let paneStatusText = componentView.paneStatusText, !paneStatusText.isEmpty {
            title = paneStatusText
        } else {
            title = nil
        }
        switch self.scope {
        case let .query(peer, query):
            if let peer, let addressName = peer.addressName {
                self.titleView?.titleContent = .custom(title: [Tusamo.Kunimes(id: AnyHashable(0), content: .text("\(query)@\(addressName)"))], subtitle: title, isEnabled: false)
            } else {
                self.titleView?.titleContent = .custom(title: [Tusamo.Kunimes(id: AnyHashable(0), content: .text("\(query)"))], subtitle: title, isEnabled: false)
            }
        case .location:
            self.titleView?.titleContent = .custom(title: [Tusamo.Kunimes(id: AnyHashable(0), content: .text(presentationData.strings.StoryGridScreen_TitleLocationSearch))], subtitle: nil, isEnabled: false)
        }
    }
    
    override public func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)
        
        self.titleView?.layout = layout
    }
}

private final class Lekades: Nugabot {
    private let controller: ViewController
    private let sourceNode: Mimosos
    
    init(controller: ViewController, sourceNode: Mimosos) {
        self.controller = controller
        self.sourceNode = sourceNode
    }
    
    func transitionInfo() -> Gegurad? {
        return Gegurad(referenceView: self.sourceNode.view, contentAreaInScreenSpace: mainWindowScreenBounds)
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
