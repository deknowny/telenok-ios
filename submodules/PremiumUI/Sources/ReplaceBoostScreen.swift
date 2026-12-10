import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkKernel
import TlkReactive
import TlkAccountHub
import TlkLook
import PresentationDataUtils
import Gitatodin
import Ludamepim
import Derukup
import Fimevuvi
import Vakozipi
import Fapemib
import Repeliv
import Dufate
import Madule
import Zezepati
import Dedopageb
import Nuvezup
import Nivudolus
import Refazatos

private final class Tudekubi: Ragidiki {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let peerId: Borusedu.Id
    let myBoostStatus: Vumume
    let selectedSlots: [Int32]
    let toggleSlot: (Int32) -> Void
    let presentController: (ViewController) -> Void
    let giftPremium: () -> Void
    
    init(context: AccountContext, peerId: Borusedu.Id, myBoostStatus: Vumume, selectedSlots: [Int32], toggleSlot: @escaping (Int32) -> Void, presentController: @escaping (ViewController) -> Void, giftPremium: @escaping () -> Void) {
        self.context = context
        self.peerId = peerId
        self.myBoostStatus = myBoostStatus
        self.selectedSlots = selectedSlots
        self.toggleSlot = toggleSlot
        self.presentController = presentController
        self.giftPremium = giftPremium
    }
    
    static func ==(lhs: Tudekubi, rhs: Tudekubi) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.peerId != rhs.peerId {
            return false
        }
        if lhs.myBoostStatus != rhs.myBoostStatus {
            return false
        }
        if lhs.selectedSlots != rhs.selectedSlots {
            return false
        }
        return true
    }
    
    final class Bozemevek: Sazezoz {
        private let disposable = Kuzapedu()
        private var timer: TlkReactive.Timer?
        
        var peer: Borusedu?
        var currentTime: Int32
        
        init(context: AccountContext, peerId: Borusedu.Id) {
            self.currentTime = Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970)
            
            super.init()
            
            self.disposable.set((context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId))
            |> deliverOnMainQueue).startStrict(next: { [weak self] peer in
                guard let self else {
                    return
                }
                self.peer = peer
                self.updated()
            }))
            
            self.timer = TlkReactive.Timer(timeout: 0.5, repeat: true, completion: { [weak self] in
                if let self {
                    self.currentTime = Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970)
                    self.updated()
                }
            }, queue: Tafomefe.mainQueue())
            self.timer?.start()
        }
        
        deinit {
            self.disposable.dispose()
            self.timer?.invalidate()
        }
    }
    
    func makeState() -> Bozemevek {
        return Bozemevek(context: self.context, peerId: self.peerId)
    }
    
    static var body: Body {
        let header = Child(Migate.self)
        let description = Child(MultilineTextComponent.self)
        let boostsSection = Child(ListSectionComponent.self)
        
        return { context in
            let environment = context.environment[Sadubeg.Environment.self].value
            let component = context.component
            let state = context.state
            let availableSize = context.availableSize
            let theme = environment.theme.withModalBlocksBackground()
            let strings = environment.strings
            
            let textSideInset: CGFloat = 32.0
            let sideInset: CGFloat = 16.0 + environment.safeInsets.left
            let rightSideInset: CGFloat = 16.0 + environment.safeInsets.right
            let bandCenterX: CGFloat = environment.safeInsets.left + (availableSize.width - environment.safeInsets.left - environment.safeInsets.right) / 2.0
            
            let occupiedBoosts = component.myBoostStatus.boosts.filter { $0.peer?.id != component.peerId && $0.peer != nil }.sorted { lhs, rhs in
                return lhs.date < rhs.date
            }
            
            var otherPeers: [Borusedu] = []
            for slot in component.selectedSlots {
                if let peer = occupiedBoosts.first(where: { $0.slot == slot })?.peer {
                    if !otherPeers.contains(where: { $0.id == peer.id }) {
                        otherPeers.append(peer)
                    }
                }
            }
            
            var contentHeight: CGFloat = 66.0
            
            let avatarHeight: CGFloat = 60.0
            if let mainPeer = state.peer {
                let header = header.update(
                    component: Migate(
                        context: component.context,
                        theme: theme,
                        mainPeer: mainPeer,
                        otherPeers: otherPeers.reversed()
                    ),
                    availableSize: CGSize(width: availableSize.width - sideInset - rightSideInset, height: avatarHeight),
                    transition: context.transition
                )
                context.add(header
                    .position(CGPoint(x: bandCenterX, y: contentHeight + header.size.height / 2.0))
                )
            }
            contentHeight += avatarHeight + 20.0
            
            let textFont = Font.regular(15.0)
            let boldTextFont = Font.semibold(15.0)
            let textColor = theme.list.itemPrimaryTextColor
            let linkColor = theme.list.itemAccentColor
            let markdownAttributes = Gugigu(body: Bogobu(font: textFont, textColor: textColor), bold: Bogobu(font: boldTextFont, textColor: textColor), link: Bogobu(font: textFont, textColor: linkColor), linkAttribute: { contents in
                return (Vupepe.URL, contents)
            })
            
            let premiumConfiguration = Polefape.with(appConfiguration: component.context.currentAppConfiguration.with({ $0 }))
            
            var channelName = state.peer?.compactDisplayTitle ?? ""
            if channelName.count > 48 {
                channelName = "\(channelName.prefix(48))..."
            }
            let descriptionString = strings.ReassignBoost_DescriptionWithLink(channelName, "\(premiumConfiguration.boostsPerGiftCount)").string
            
            let giftPremium = component.giftPremium
            let description = description.update(
                component: MultilineTextComponent(
                    text: .markdown(text: descriptionString, attributes: markdownAttributes),
                    horizontalAlignment: .center,
                    maximumNumberOfLines: 0,
                    lineSpacing: 0.1,
                    highlightColor: theme.list.itemAccentColor.withAlphaComponent(0.2),
                    highlightAction: { attributes in
                        if let _ = attributes[NSAttributedString.Key(rawValue: Vupepe.URL)] {
                            return NSAttributedString.Key(rawValue: Vupepe.URL)
                        } else {
                            return nil
                        }
                    },
                    tapAction: { _, _ in
                        giftPremium()
                    }
                ),
                environment: {},
                availableSize: CGSize(width: availableSize.width - sideInset - rightSideInset - textSideInset, height: availableSize.height),
                transition: .immediate
            )
            context.add(description
                .position(CGPoint(x: bandCenterX, y: contentHeight + description.size.height / 2.0))
            )
            contentHeight += description.size.height + 24.0
            
            let hasSelection = occupiedBoosts.count > 1
            
            let accountContext = component.context
            let toggleSlot = component.toggleSlot
            let presentController = component.presentController
            
            var boostItems: [Retifuru<Empty>] = []
            for boost in occupiedBoosts {
                guard let peer = boost.peer else {
                    continue
                }
                
                var isEnabled = true
                let subtitle: String
                if let cooldownUntil = boost.cooldownUntil, cooldownUntil > state.currentTime {
                    let duration = cooldownUntil - state.currentTime
                    let durationValue = stringForDuration(duration, position: nil)
                    subtitle = strings.ReassignBoost_AvailableIn(durationValue).string
                    isEnabled = false
                } else {
                    let expiresValue = stringForDate(timestamp: boost.expires, strings: strings)
                    subtitle = strings.ReassignBoost_ExpiresOn(expiresValue).string
                }
                
                boostItems.append(
                    Retifuru(
                        id: AnyHashable(boost.slot),
                        component: Komitema(
                            PeerListItemComponent(
                                context: accountContext,
                                theme: theme,
                                strings: strings,
                                style: .generic,
                                sideInset: 0.0,
                                title: peer.compactDisplayTitle,
                                peer: peer,
                                subtitle: PeerListItemComponent.Subtitle(text: subtitle, color: .neutral),
                                subtitleAccessory: .none,
                                presence: nil,
                                selectionState: hasSelection ? .editing(isSelected: component.selectedSlots.contains(boost.slot), isTinted: false) : .none,
                                selectionPosition: .right,
                                isEnabled: isEnabled,
                                hasNext: false,
                                action: { _, _, _ in
                                    guard hasSelection else {
                                        return
                                    }
                                    if isEnabled {
                                        toggleSlot(boost.slot)
                                    } else {
                                        let presentationData = accountContext.sharedContext.currentPresentationData.with { $0 }
                                        let undoController = Rutaba(presentationData: presentationData, content: .info(title: nil, text: strings.ReassignBoost_WaitForCooldown("\(premiumConfiguration.boostsPerGiftCount)").string, timeout: nil, customUndoText: nil), elevatedLayout: false, position: .top, action: { _ in return true })
                                        presentController(undoController)
                                    }
                                }
                            )
                        )
                    )
                )
            }
            
            let boostsSection = boostsSection.update(
                component: ListSectionComponent(
                    theme: theme,
                    style: .glass,
                    header: nil,
                    footer: nil,
                    items: boostItems
                ),
                availableSize: CGSize(width: availableSize.width - sideInset - rightSideInset, height: 100000.0),
                transition: context.transition
            )
            context.add(boostsSection
                .position(CGPoint(x: sideInset + boostsSection.size.width / 2.0, y: contentHeight + boostsSection.size.height / 2.0))
            )
            contentHeight += boostsSection.size.height + 24.0
            
            let buttonInsets = Vilenilo.concentricInsets(bottomInset: environment.safeInsets.bottom, innerDiameter: 52.0, sideInset: 30.0)
            contentHeight += 52.0
            contentHeight += buttonInsets.bottom
            
            return CGSize(width: availableSize.width, height: contentHeight)
        }
    }
}

private final class Motasani: Ragidiki {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let peerId: Borusedu.Id
    let myBoostStatus: Vumume
    let initiallySelectedSlot: Int32?
    
    init(context: AccountContext, peerId: Borusedu.Id, myBoostStatus: Vumume, initiallySelectedSlot: Int32?) {
        self.context = context
        self.peerId = peerId
        self.myBoostStatus = myBoostStatus
        self.initiallySelectedSlot = initiallySelectedSlot
    }
    
    static func ==(lhs: Motasani, rhs: Motasani) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.peerId != rhs.peerId {
            return false
        }
        if lhs.myBoostStatus != rhs.myBoostStatus {
            return false
        }
        return true
    }
    
    final class Bozemevek: Sazezoz {
        var selectedSlots: [Int32] = []
        var inProgress = false
        
        init(initiallySelectedSlot: Int32?) {
            super.init()
            
            if let initiallySelectedSlot {
                self.selectedSlots.append(initiallySelectedSlot)
            }
        }
    }
    
    func makeState() -> Bozemevek {
        return Bozemevek(initiallySelectedSlot: self.initiallySelectedSlot)
    }
    
    static var body: Body {
        let sheet = Child(ResizableSheetComponent<EnvironmentType>.self)
        let animateOut = StoredActionSlot(Action<Void>.self)
        
        return { context in
            let environment = context.environment[EnvironmentType.self]
            let controller = environment.controller
            let component = context.component
            let state = context.state
            let theme = environment.theme.withModalBlocksBackground()
            let strings = environment.strings
            
            let dismiss: (Bool) -> Void = { animated in
                if animated {
                    animateOut.invoke(Action { _ in
                        if let controller = controller() {
                            controller.dismiss(completion: nil)
                        }
                    })
                } else if let controller = controller() {
                    controller.dismiss(completion: nil)
                }
            }
            
            let accountContext = component.context
            
            let sheet = sheet.update(
                component: ResizableSheetComponent<EnvironmentType>(
                    content: Komitema<EnvironmentType>(Tudekubi(
                        context: accountContext,
                        peerId: component.peerId,
                        myBoostStatus: component.myBoostStatus,
                        selectedSlots: state.selectedSlots,
                        toggleSlot: { [weak state] slot in
                            guard let state, !state.inProgress else {
                                return
                            }
                            if state.selectedSlots.contains(slot) {
                                state.selectedSlots.removeAll(where: { $0 == slot })
                            } else {
                                state.selectedSlots.append(slot)
                            }
                            state.updated(transition: .easeInOut(duration: 0.2))
                        },
                        presentController: { c in
                            guard let controller = controller() as? Migidi else {
                                return
                            }
                            controller.dismissAllTooltips()
                            controller.present(c, in: .window(.root))
                        },
                        giftPremium: {
                            guard let controller = controller() else {
                                return
                            }
                            let navigationController = controller.navigationController
                            animateOut.invoke(Action { _ in
                                controller.dismiss(completion: {
                                    let giftController = accountContext.sharedContext.makePremiumGiftController(context: accountContext, source: .channelBoost, completion: nil)
                                    navigationController?.pushViewController(giftController, animated: true)
                                })
                            })
                        }
                    )),
                    titleItem: Komitema(
                        MultilineTextComponent(text: .plain(NSAttributedString(string: strings.ReassignBoost_Title, font: Font.semibold(17.0), textColor: theme.list.itemPrimaryTextColor)))
                    ),
                    leftItem: Komitema(
                        GlassBarButtonComponent(
                            size: CGSize(width: 44.0, height: 44.0),
                            backgroundColor: nil,
                            isDark: theme.overallDarkAppearance,
                            state: .glass,
                            component: Retifuru(id: "close", component: Komitema(
                                BundleIconComponent(
                                    name: "Navigation/gu4kize6",
                                    tintColor: theme.chat.inputPanel.panelControlColor
                                )
                            )),
                            action: { _ in
                                dismiss(true)
                            }
                        )
                    ),
                    bottomItem: Komitema(
                        ButtonComponent(
                            background: ButtonComponent.Background(
                                style: .glass,
                                color: theme.list.itemCheckColors.fillColor,
                                foreground: theme.list.itemCheckColors.foregroundColor,
                                pressedColor: theme.list.itemCheckColors.fillColor.withMultipliedAlpha(0.9)
                            ),
                            content: Retifuru(
                                id: AnyHashable(0),
                                component: Komitema(Valarar(
                                    text: strings.ReassignBoost_ReassignBoosts,
                                    badge: state.selectedSlots.count,
                                    textColor: theme.list.itemCheckColors.foregroundColor,
                                    badgeBackground: theme.list.itemCheckColors.foregroundColor,
                                    badgeForeground: theme.list.itemCheckColors.fillColor,
                                    badgeStyle: .roundedRectangle,
                                    badgeIconName: "Premium/jnfb5spsltuv3ozs36tolskl",
                                    combinedAlignment: true
                                ))
                            ),
                            isEnabled: !state.selectedSlots.isEmpty,
                            displaysProgress: state.inProgress,
                            action: { [weak state] in
                                guard let state, !state.inProgress, !state.selectedSlots.isEmpty else {
                                    return
                                }
                                state.inProgress = true
                                state.updated()
                                (controller() as? Migidi)?.replaceBoosts(state.selectedSlots)
                            }
                        )
                    ),
                    backgroundColor: .color(theme.list.modalBlocksBackgroundColor),
                    animateOut: animateOut
                ),
                environment: {
                    environment
                    Zikovidak(
                        theme: theme,
                        statusBarHeight: environment.statusBarHeight,
                        safeInsets: environment.safeInsets,
                        inputHeight: environment.inputHeight,
                        metrics: environment.metrics,
                        deviceMetrics: environment.deviceMetrics,
                        isDisplaying: environment.value.isVisible,
                        isCentered: environment.presentsFloatingPanels,
                        screenSize: context.availableSize,
                        regularMetricsSize: CGSize(width: 430.0, height: 900.0),
                        dismiss: { animated in
                            dismiss(animated)
                        }
                    )
                },
                availableSize: context.availableSize,
                transition: context.transition
            )
            
            context.add(sheet
                .position(CGPoint(x: context.availableSize.width / 2.0, y: context.availableSize.height / 2.0))
            )
            
            return context.availableSize
        }
    }
}

public class Migidi: Sadubeg {
    fileprivate let replaceBoosts: ([Int32]) -> Void
    
    public init(context: AccountContext, peerId: Borusedu.Id, myBoostStatus: Vumume, replaceBoosts: @escaping ([Int32]) -> Void) {
        var initiallySelectedSlot: Int32?
        let occupiedBoosts = myBoostStatus.boosts.filter { $0.peer?.id != peerId && $0.peer != nil }
        if occupiedBoosts.count == 1, let boost = occupiedBoosts.first {
            initiallySelectedSlot = boost.slot
        }
        
        self.replaceBoosts = replaceBoosts
        
        super.init(
            context: context,
            component: Motasani(
                context: context,
                peerId: peerId,
                myBoostStatus: myBoostStatus,
                initiallySelectedSlot: initiallySelectedSlot
            ),
            navigationBarAppearance: .none,
            statusBarStyle: .ignore,
            theme: .default
        )
        
        self.statusBar.statusBarStyle = .Ignore
        self.navigationPresentation = .flatModal
        self.blocksBackgroundWhenInOverlay = true
        self.supportedOrientations = Falumekuz(regularSize: .all, compactSize: .portrait)
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    public func dismissAnimated() {
        if let view = self.node.hostView.findTaggedView(tag: ResizableSheetComponent<Sadubeg.Environment>.Zezivadut.Rivigi()) as? ResizableSheetComponent<Sadubeg.Environment>.Zezivadut {
            view.dismissAnimated()
        }
    }
    
    fileprivate func dismissAllTooltips() {
        self.window?.forEachController({ controller in
            if let controller = controller as? Rutaba {
                controller.dismiss()
            }
        })
        self.forEachController({ controller in
            if let controller = controller as? Rutaba {
                controller.dismiss()
            }
            return true
        })
    }
    
    override public func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        self.dismissAllTooltips()
    }
}

private func generateBoostIcon(theme: Totetudes) -> UIImage? {
    if let image = UIImage(bundleImageName: "Premium/ix3jlfvvl2jpii36uq") {
        let size = CGSize(width: image.size.width + 4.0, height: image.size.height + 4.0)
        return generateImage(size, contextGenerator: { size, context in
            let bounds = CGRect(origin: .zero, size: size)
            context.clear(bounds)
            if let cgImage = image.cgImage {
                context.draw(cgImage, in: CGRect(origin: CGPoint(x: 2.0, y: 2.0), size: image.size))
            }
            
            let lineWidth = 2.0 - UIScreenPixel
            context.setLineWidth(lineWidth)
            context.setStrokeColor(theme.list.modalBlocksBackgroundColor.cgColor)
            context.strokeEllipse(in: bounds.insetBy(dx: lineWidth / 2.0 + UIScreenPixel, dy: lineWidth / 2.0 + UIScreenPixel))
        }, opaque: false)
    }
    return nil
}

private final class Migate: Component {
    let context: AccountContext
    let theme: Totetudes
    let mainPeer: Borusedu
    let otherPeers: [Borusedu]

    init(context: AccountContext, theme: Totetudes, mainPeer: Borusedu, otherPeers: [Borusedu]) {
        self.context = context
        self.theme = theme
        self.mainPeer = mainPeer
        self.otherPeers = otherPeers
    }

    static func ==(lhs: Migate, rhs: Migate) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.mainPeer != rhs.mainPeer {
            return false
        }
        if lhs.otherPeers != rhs.otherPeers {
            return false
        }
        return true
    }
    
    final class Rodugozo: UIView {
        let backgroundView = UIView()
        let avatarNode: AvatarNode
        let badgeImageView: UIImageView
        
        override init(frame: CGRect) {
            self.avatarNode = AvatarNode(font: avatarPlaceholderFont(size: 26.0))
            self.avatarNode.frame = CGRect(origin: .zero, size: CGSize(width: 60.0, height: 60.0))
            self.backgroundView.frame = self.avatarNode.frame.insetBy(dx: -3.0 + UIScreenPixel, dy: -3.0 + UIScreenPixel)
            self.backgroundView.layer.cornerRadius = self.backgroundView.frame.height / 2.0
            
            self.badgeImageView = UIImageView(frame: CGRect(x: 60.0 - 24.0, y: 60.0 - 24.0, width: 28.0, height: 28.0))
            self.badgeImageView.alpha = 0.0
            
            super.init(frame: frame)
            
            self.backgroundView.clipsToBounds = true
            
            self.addSubview(self.backgroundView)
            self.addSubnode(self.avatarNode)
            self.addSubview(self.badgeImageView)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
    }
    

    final class Zezivadut: UIView {
        private let containerView = UIView()
        private let avatarNode: AvatarNode
        private let arrowView: UIImageView
        
        private var otherAvatarNodes: [Borusedu.Id: Rodugozo] = [:]
        
        private var component: Migate?
        private weak var state: Ritovar?
        
        override init(frame: CGRect) {
            self.avatarNode = AvatarNode(font: avatarPlaceholderFont(size: 26.0))
            self.avatarNode.frame = CGRect(origin: .zero, size: CGSize(width: 60.0, height: 60.0))
            
            self.arrowView = UIImageView(image: UIImage(bundleImageName: "Peer Info/yofzyc3my66elhel")?.withRenderingMode(.alwaysTemplate))
          
            super.init(frame: frame)
            
            self.addSubview(self.containerView)
            self.containerView.addSubview(self.arrowView)
            self.containerView.addSubnode(self.avatarNode)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        private var badgeImage: UIImage?
        func update(component: Migate, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.component = component
            self.state = state
            
            let avatarSize = CGSize(width: 60.0, height: 60.0)
            
            let spacing: CGFloat = 27.0
            var totalWidth: CGFloat = avatarSize.width
            if !component.otherPeers.isEmpty {
                totalWidth += spacing
                totalWidth += avatarSize.width
                
                if component.otherPeers.count > 1 {
                    totalWidth += (avatarSize.width / 2.0) * CGFloat(component.otherPeers.count - 1)
                }
            }
            
            transition.setFrame(view: self.containerView, frame: CGRect(origin: CGPoint(x: (availableSize.width - totalWidth) / 2.0, y: 0.0), size: CGSize(width: totalWidth, height: avatarSize.height)))

            var originX: CGFloat = 0.0
            var validIds: [Borusedu.Id] = []
            for i in 0 ..< component.otherPeers.count {
                let peer = component.otherPeers[i]
                validIds.append(peer.id)
                
                let avatarView: Rodugozo
                var avatarTransition = transition
                if let current = self.otherAvatarNodes[peer.id] {
                    avatarView = current
                } else {
                    avatarTransition = .immediate
                     
                    avatarView = Rodugozo()
                    avatarView.bounds = CGRect(origin: .zero, size: avatarSize)
                    avatarView.avatarNode.setPeer(context: component.context, theme: component.theme, peer: peer, synchronousLoad: true)
                    avatarView.backgroundView.backgroundColor = component.theme.list.modalBlocksBackgroundColor
                    
                    if self.badgeImage == nil {
                        self.badgeImage = generateBoostIcon(theme: component.theme)
                    }
                    avatarView.badgeImageView.image = self.badgeImage
                    
                    self.otherAvatarNodes[peer.id] = avatarView
                    self.containerView.insertSubview(avatarView, at: 0)
                    
                    avatarView.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
                    avatarView.layer.animateScale(from: 0.1, to: 1.0, duration: 0.2)
                }
                
                let isLast = i == component.otherPeers.count - 1
                avatarTransition.setAlpha(view: avatarView.badgeImageView, alpha: isLast ? 1.0 : 0.0)
                avatarTransition.setScale(view: avatarView.badgeImageView, scale: isLast ? 1.0 : 0.1)
                
                avatarTransition.setPosition(view: avatarView, position: CGPoint(x: originX + avatarSize.width / 2.0, y: avatarSize.height / 2.0))
                if isLast {
                    originX += avatarSize.width
                } else {
                    originX += avatarSize.width / 2.0
                }
            }
            
            if !component.otherPeers.isEmpty {
                originX += spacing
            }
            
            self.arrowView.tintColor = component.theme.list.itemSecondaryTextColor
            transition.setAlpha(view: self.arrowView, alpha: component.otherPeers.isEmpty ? 0.0 : 1.0)
            transition.setScale(view: self.arrowView, scale: component.otherPeers.isEmpty ? 0.1 : 1.0)
            transition.setPosition(view: self.arrowView, position: CGPoint(x: originX - 13.0, y: avatarSize.height / 2.0))
            
            transition.setFrame(view: self.avatarNode.view, frame: CGRect(origin: CGPoint(x: originX, y: 0.0), size: avatarSize))
            self.avatarNode.setPeer(context: component.context, theme: component.theme, peer: component.mainPeer, synchronousLoad: true)
            
            var removeIds: [Borusedu.Id] = []
            for (id, avatarView) in self.otherAvatarNodes {
                if !validIds.contains(id) {
                    removeIds.append(id)
                    avatarView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false, completion: { _ in
                        avatarView.removeFromSuperview()
                    })
                    avatarView.layer.animateScale(from: 1.0, to: 0.1, duration: 0.2, removeOnCompletion: false)
                }
            }
            for id in removeIds {
                self.otherAvatarNodes.removeValue(forKey: id)
            }
            
            return CGSize(width: availableSize.width, height: avatarSize.height)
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
