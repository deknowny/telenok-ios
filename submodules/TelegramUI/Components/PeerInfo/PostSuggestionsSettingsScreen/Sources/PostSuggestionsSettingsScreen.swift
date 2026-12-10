import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import TlkKernel
import TlkLook
import TlkPrefs
import PresentationDataUtils
import TlkAccountHub
import Gitatodin
import Ludamepim
import Derukup
import Semada
import Refazatos
import Fimevuvi
import Rifetup
import Gasasudi
import Latebali
import Fapemib
import Zezepati
import Zuzepukuv
import Gebiba
import Dufate
import Forubifet
import Vakozipi


final class Femofa: Component {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let usdWithdrawRate: Int64
    let channelMessageSuggestionCommissionPermille: Int
    let peer: Borusedu?
    let initialPrice: StarsAmount?
    let completion: () -> Void

    init(
        context: AccountContext,
        usdWithdrawRate: Int64,
        channelMessageSuggestionCommissionPermille: Int,
        peer: Borusedu?,
        initialPrice: StarsAmount?,
        completion: @escaping () -> Void
    ) {
        self.context = context
        self.usdWithdrawRate = usdWithdrawRate
        self.channelMessageSuggestionCommissionPermille = channelMessageSuggestionCommissionPermille
        self.peer = peer
        self.initialPrice = initialPrice
        self.completion = completion
    }

    static func ==(lhs: Femofa, rhs: Femofa) -> Bool {
        return true
    }
    
    private final class Gogivub: UIScrollView {
        override func touchesShouldCancel(in view: UIView) -> Bool {
            return true
        }
    }
    
    final class Zezivadut: UIView, UIScrollViewDelegate {
        private let topOverscrollLayer = Pevomuga()
        private let scrollView: Gogivub
        
        private let navigationTitle = Giludokuf<Empty>()
        private let icon = Giludokuf<Empty>()
        private let subtitle = Giludokuf<Empty>()
        private let switchSection = Giludokuf<Empty>()
        private let contentSection = Giludokuf<Empty>()
        private let linkSection = Giludokuf<Empty>()
        
        private var isUpdating: Bool = false
        
        private var component: Femofa?
        private(set) weak var state: Ritovar?
        private var environment: EnvironmentType?
        
        private var areSuggestionsEnabled: Bool = false
        private var starCount: Int = 0
        
        override init(frame: CGRect) {
            self.scrollView = Gogivub()
            self.scrollView.showsVerticalScrollIndicator = true
            self.scrollView.showsHorizontalScrollIndicator = false
            self.scrollView.scrollsToTop = false
            self.scrollView.delaysContentTouches = false
            self.scrollView.canCancelContentTouches = true
            self.scrollView.contentInsetAdjustmentBehavior = .never
            if #available(iOS 13.0, *) {
                self.scrollView.automaticallyAdjustsScrollIndicatorInsets = false
            }
            self.scrollView.alwaysBounceVertical = true
            
            super.init(frame: frame)
            
            self.scrollView.delegate = self
            self.addSubview(self.scrollView)
            
            self.scrollView.layer.addSublayer(self.topOverscrollLayer)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        deinit {
        }

        func scrollToTop() {
            self.scrollView.setContentOffset(CGPoint(), animated: true)
        }
        
        func attemptNavigation(complete: @escaping () -> Void) -> Bool {
            guard let component = self.component else {
                return true
            }
            guard let peer = component.peer else {
                return true
            }

            let currentAmount: StarsAmount?
            if self.areSuggestionsEnabled {
                currentAmount = StarsAmount(value: Int64(self.starCount), nanos: 0)
            } else {
                currentAmount = nil
            }
            
            if component.initialPrice != currentAmount {
                let _ = component.context.engine.peers.updateChannelPaidMessagesStars(peerId: peer.id, stars: currentAmount, broadcastMessagesAllowed: currentAmount != nil).startStandalone()
            }
            
            return true
        }
        
        func scrollViewDidScroll(_ scrollView: UIScrollView) {
            self.updateScrolling(transition: .immediate)
        }
        
        var scrolledUp = true
        private func updateScrolling(transition: Pefopo) {
            let navigationRevealOffsetY: CGFloat = 0.0
            
            let navigationAlphaDistance: CGFloat = 16.0
            let navigationAlpha: CGFloat = max(0.0, min(1.0, (self.scrollView.contentOffset.y - navigationRevealOffsetY) / navigationAlphaDistance))
            
            var scrolledUp = false
            if navigationAlpha < 0.5 {
                scrolledUp = true
            } else if navigationAlpha > 0.5 {
                scrolledUp = false
            }
            
            if self.scrolledUp != scrolledUp {
                self.scrolledUp = scrolledUp
                if !self.isUpdating {
                    self.state?.updated()
                }
            }
            
            if let navigationTitleView = self.navigationTitle.view {
                transition.setAlpha(view: navigationTitleView, alpha: 1.0)
            }
        }
        
        func dismissAllTooltips() {
            guard let environment = self.environment, let controller = environment.controller() else {
                return
            }
            controller.window?.forEachController({ controller in
                if let controller = controller as? Rutaba {
                    controller.dismissWithCommitAction()
                }
            })
        }
        
        func copyLink(_ link: String) {
            guard let component = self.component, let environment = self.environment, let controller = environment.controller() else {
                return
            }
            UIPasteboard.general.string = link
            
            self.dismissAllTooltips()
            
            let presentationData = component.context.sharedContext.currentPresentationData.with { $0 }
            controller.present(Rutaba(presentationData: presentationData, content: .linkCopied(title: nil, text: presentationData.strings.Conversation_LinkCopied), elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }), in: .window(.root))
        }
        
        func shareLink(_ link: String) {
            guard let component = self.component, let environment = self.environment, let controller = environment.controller() else {
                return
            }
            
            let context = component.context
            let shareController = context.sharedContext.makeShareScreen(context: context, params: Pupulot(subject: .url(link), updatedPresentationData: nil, actionCompleted: {
                let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                controller.present(Rutaba(presentationData: presentationData, content: .linkCopied(title: nil, text: presentationData.strings.Conversation_LinkCopied), elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }), in: .window(.root))
            }, completed: { [weak controller] peerIds in
                let _ = (context.engine.data.get(
                    Lanetupez(
                        peerIds.map(Tinufate.Zamusezus.Zepikok.Peer.Peer.init)
                    )
                )
                |> deliverOnMainQueue).start(next: { [weak controller] peerList in
                    let peers = peerList.compactMap { $0 }
                    let presentationData = context.sharedContext.currentPresentationData.with { $0 }

                    let text: String
                    var savedMessages = false
                    if peerIds.count == 1, let peerId = peerIds.first, peerId == context.account.peerId {
                        text = presentationData.strings.InviteLink_InviteLinkForwardTooltip_SavedMessages_One
                        savedMessages = true
                    } else {
                        if peers.count == 1, let peer = peers.first {
                            let peerName = peer.id == context.account.peerId ? presentationData.strings.DialogList_SavedMessages : peer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)
                            text = presentationData.strings.UserInfo_LinkForwardTooltip_Chat_One(peerName).string
                        } else if peers.count == 2, let firstPeer = peers.first, let secondPeer = peers.last {
                            let firstPeerName = firstPeer.id == context.account.peerId ? presentationData.strings.DialogList_SavedMessages : firstPeer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)
                            let secondPeerName = secondPeer.id == context.account.peerId ? presentationData.strings.DialogList_SavedMessages : secondPeer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)
                            text = presentationData.strings.UserInfo_LinkForwardTooltip_TwoChats_One(firstPeerName, secondPeerName).string
                        } else if let peer = peers.first {
                            let peerName = peer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)
                            text = presentationData.strings.UserInfo_LinkForwardTooltip_ManyChats_One(peerName, "\(peers.count - 1)").string
                        } else {
                            text = ""
                        }
                    }

                    controller?.present(Rutaba(presentationData: presentationData, content: .forward(savedMessages: savedMessages, text: text), elevatedLayout: false, animateInAsReplacement: true, action: { action in
                        if savedMessages, action == .info {
                            let _ = (context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId))
                            |> deliverOnMainQueue).start(next: { [weak controller] peer in
                                guard let peer else {
                                    return
                                }
                                guard let navigationController = controller?.navigationController as? NavigationController else {
                                    return
                                }
                                context.sharedContext.navigateToChatController(Nalagabum(navigationController: navigationController, context: context, chatLocation: .peer(peer), forceOpenChat: true))
                            })
                        }
                        return false
                    }), in: .window(.root))
                })
            }))
            controller.present(shareController, in: .window(.root))
        }
        
        func update(component: Femofa, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
            self.isUpdating = true
            defer {
                self.isUpdating = false
            }
            
            if self.component == nil {
                if let initialPrice = component.initialPrice {
                    self.starCount = Int(initialPrice.value)
                    self.areSuggestionsEnabled = true
                } else {
                    self.starCount = 20
                    if let data = component.context.currentAppConfiguration.with({ $0 }).data, let value = data[tlkLit("ztabr2332zhwg44vafqr5jno2ib4nnoo47oyhz7c6ykmdp5car6jm7n6sopockkk4duq")] as? Double {
                        self.starCount = Int(value)
                    }
                    self.areSuggestionsEnabled = false
                }
            }
            
            let environment = environment[EnvironmentType.self].value
            let themeUpdated = self.environment?.theme !== environment.theme
            self.environment = environment
            
            self.component = component
            self.state = state
            
            let alphaTransition: Pefopo
            if !transition.animation.isImmediate {
                alphaTransition = .easeInOut(duration: 0.25)
            } else {
                alphaTransition = .immediate
            }
            
            if themeUpdated {
                self.backgroundColor = environment.theme.list.blocksBackgroundColor
            }
            
            let presentationData = component.context.sharedContext.currentPresentationData.with { $0 }
            
            let navigationTitleSize = self.navigationTitle.update(
                transition: transition,
                component: Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(string: environment.strings.ChannelMessages_Title, font: Font.semibold(17.0), textColor: environment.theme.rootController.navigationBar.primaryTextColor)),
                    horizontalAlignment: .center
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width, height: 100.0)
            )
            let navigationTitleFrame = CGRect(origin: CGPoint(x: floor(environment.safeInsets.left + (availableSize.width - environment.safeInsets.left - environment.safeInsets.right - navigationTitleSize.width) / 2.0), y: environment.statusBarHeight + floor((environment.navigationHeight - environment.statusBarHeight - navigationTitleSize.height) / 2.0)), size: navigationTitleSize)
            if let navigationTitleView = self.navigationTitle.view {
                if navigationTitleView.superview == nil {
                    if let controller = self.environment?.controller(), let navigationBar = controller.navigationBar {
                        // VoiceOver: the bar reads this title where its own is (NavigationBarNode), as the heading.
                        navigationTitleView.accessibilityTraits = [.staticText, .header]
                        navigationBar.view.addSubview(navigationTitleView)
                    }
                }
                transition.setFrame(view: navigationTitleView, frame: navigationTitleFrame)
            }
            
            let bottomContentInset: CGFloat = 24.0
            // iPhone Duo: one side's safe inset is the side strip; the right margin is its own and centered
            // content is centered in the band between the insets. With equal insets these are the old values.
            let sideInset: CGFloat = 16.0 + environment.safeInsets.left
            let rightSideInset: CGFloat = 16.0 + environment.safeInsets.right
            let bandCenterX: CGFloat = environment.safeInsets.left + (availableSize.width - environment.safeInsets.left - environment.safeInsets.right) / 2.0
            let sectionSpacing: CGFloat = 24.0
            
            var contentHeight: CGFloat = 0.0
            
            contentHeight += environment.navigationHeight
            
            let iconSize = self.icon.update(
                transition: .immediate,
                component: Komitema(LottieComponent(
                    content: LottieComponent.Dulovalo(name: "ChannelMessages"),
                    loop: false
                )),
                environment: {},
                containerSize: CGSize(width: 100.0, height: 100.0)
            )
            let iconFrame = CGRect(origin: CGPoint(x: floor(bandCenterX - iconSize.width * 0.5), y: contentHeight + 11.0), size: iconSize)
            if let iconView = self.icon.view as? LottieComponent.Zezivadut {
                if iconView.superview == nil {
                    self.scrollView.addSubview(iconView)
                    iconView.playOnce()
                }
                transition.setPosition(view: iconView, position: iconFrame.center)
                iconView.bounds = CGRect(origin: CGPoint(), size: iconFrame.size)
            }
            
            contentHeight += 129.0
            
            let subtitleString = NSMutableAttributedString(attributedString: parseMarkdownIntoAttributedString(environment.strings.ChannelMessages_Info, attributes: Gugigu(
                body: Bogobu(font: Font.regular(15.0), textColor: environment.theme.list.freeTextColor),
                bold: Bogobu(font: Font.semibold(15.0), textColor: environment.theme.list.freeTextColor),
                link: Bogobu(font: Font.regular(15.0), textColor: environment.theme.list.itemAccentColor),
                linkAttribute: { attributes in
                    return ("URL", "")
                }), textAlignment: .center
            ))
            
            let subtitleSize = self.subtitle.update(
                transition: .immediate,
                component: Komitema(BalancedTextComponent(
                    text: .plain(subtitleString),
                    horizontalAlignment: .center,
                    maximumNumberOfLines: 0,
                    lineSpacing: 0.25,
                    highlightColor: environment.theme.list.itemAccentColor.withMultipliedAlpha(0.1),
                    highlightAction: { attributes in
                        if let _ = attributes[NSAttributedString.Key(rawValue: "URL")] {
                            return NSAttributedString.Key(rawValue: "URL")
                        } else {
                            return nil
                        }
                    },
                    tapAction: { [weak self] _, _ in
                        guard let self, let component = self.component else {
                            return
                        }
                        let _ = component
                    }
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - sideInset - rightSideInset, height: 1000.0)
            )
            let subtitleFrame = CGRect(origin: CGPoint(x: floor(bandCenterX - subtitleSize.width * 0.5), y: contentHeight), size: subtitleSize)
            if let subtitleView = self.subtitle.view {
                if subtitleView.superview == nil {
                    self.scrollView.addSubview(subtitleView)
                }
                transition.setPosition(view: subtitleView, position: subtitleFrame.center)
                subtitleView.bounds = CGRect(origin: CGPoint(), size: subtitleFrame.size)
            }
            contentHeight += subtitleSize.height
            contentHeight += 27.0
            
            var switchSectionItems: [Retifuru<Empty>] = []
            switchSectionItems.append(Retifuru(id: 0, component: Komitema(ListActionItemComponent(
                theme: environment.theme,
                style: .glass,
                title: Komitema(VStack([
                    Retifuru(id: AnyHashable(0), component: Komitema(MultilineTextComponent(
                        text: .plain(NSAttributedString(
                            string: environment.strings.ChannelMessages_SwitchTitle,
                            font: Font.regular(presentationData.listsFontSize.baseDisplaySize),
                            textColor: environment.theme.list.itemPrimaryTextColor
                        )),
                        maximumNumberOfLines: 1
                    ))),
                ], alignment: .left, spacing: 2.0)),
                accessory: .toggle(ListActionItemComponent.Toggle(style: .regular, isOn: self.areSuggestionsEnabled, isInteractive: false)),
                action: { [weak self] _ in
                    guard let self else {
                        return
                    }
                    self.areSuggestionsEnabled = !self.areSuggestionsEnabled
                    self.state?.updated(transition: .spring(duration: 0.4))
                }
            ))))
            
            let switchSectionSize = self.switchSection.update(
                transition: transition,
                component: Komitema(ListSectionComponent(
                    theme: environment.theme,
                    style: .glass,
                    header: nil,
                    footer: nil,
                    items: switchSectionItems
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - sideInset - rightSideInset, height: 10000.0)
            )
            let switchSectionFrame = CGRect(origin: CGPoint(x: sideInset, y: contentHeight), size: switchSectionSize)
            if let switchSectionView = self.switchSection.view {
                if switchSectionView.superview == nil {
                    self.scrollView.addSubview(switchSectionView)
                    self.switchSection.parentState = state
                }
                transition.setFrame(view: switchSectionView, frame: switchSectionFrame)
            }
            contentHeight += switchSectionSize.height
            contentHeight += sectionSpacing
            
            var contentSectionItems: [Retifuru<Empty>] = []
            
            let usdRate = Double(component.usdWithdrawRate) / 1000.0 / 100.0
            let price = self.starCount == 0 ? "" : "~\(formatTonUsdValue(Int64(self.starCount), divide: false, rate: usdRate, dateTimeFormat: presentationData.dateTimeFormat))"
            
            contentSectionItems.append(Retifuru(id: 0, component: Komitema(ListItemComponentAdaptor(
                itemGenerator: MessagePriceItem(
                    theme: environment.theme,
                    strings: environment.strings,
                    isEnabled: true, minValue: 0, maxValue: 10000,
                    value: Int64(self.starCount),
                    price: price,
                    sectionId: 0,
                    updated: { [weak self] value, _ in
                        guard let self else {
                            return
                        }
                        
                        self.starCount = Int(value)
                        if !self.isUpdating {
                            self.state?.updated(transition: .immediate)
                        }
                    },
                    openSetCustom: { [weak self] in
                        guard let self, let component = self.component, let environment = self.environment else {
                            return
                        }
                        
                        let currentAmount: StarsAmount = StarsAmount(value: Int64(self.starCount), nanos: 0)
                        let starsScreen = component.context.sharedContext.makeStarsWithdrawalScreen(context: component.context, subject: .enterAmount(current: currentAmount, minValue: StarsAmount(value: 0, nanos: 0), fractionAfterCommission: component.channelMessageSuggestionCommissionPermille / 10, kind: .postSuggestion, completion: { [weak self] amount in
                            guard let self else {
                                return
                            }
                            
                            self.starCount = Int(amount)
                            if !self.isUpdating {
                                self.state?.updated(transition: .immediate)
                            }
                        }))
                        environment.controller()?.push(starsScreen)
                    },
                    openPremiumInfo: nil
                ),
                params: Zivokos(width: availableSize.width - sideInset - rightSideInset, leftInset: 0.0, rightInset: 0.0, availableHeight: 10000.0, isStandalone: true)
            ))))
            
            let contentSectionSize = self.contentSection.update(
                transition: transition,
                component: Komitema(ListSectionComponent(
                    theme: environment.theme,
                    style: .glass,
                    header: Komitema(MultilineTextComponent(
                        text: .plain(NSAttributedString(
                            string: environment.strings.ChannelMessages_PriceSectionTitle,
                            font: Font.regular(13.0),
                            textColor: environment.theme.list.freeTextColor
                        )),
                        maximumNumberOfLines: 0
                    )),
                    footer: Komitema(MultilineTextComponent(
                        text: .plain(NSAttributedString(
                            string: environment.strings.ChannelMessages_PriceSectionFooterValue("\(component.channelMessageSuggestionCommissionPermille / 10)").string,
                            font: Font.regular(13.0),
                            textColor: self.starCount == 0 ? .clear : environment.theme.list.freeTextColor
                        )),
                        maximumNumberOfLines: 0
                    )),
                    items: contentSectionItems,
                    displaySeparators: false
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - sideInset - rightSideInset, height: 10000.0)
            )
            let contentSectionFrame = CGRect(origin: CGPoint(x: sideInset, y: contentHeight), size: contentSectionSize)
            if let contentSectionView = self.contentSection.view {
                if contentSectionView.superview == nil {
                    self.scrollView.addSubview(contentSectionView)
                }
                transition.setFrame(view: contentSectionView, frame: contentSectionFrame)
                alphaTransition.setAlpha(view: contentSectionView, alpha: self.areSuggestionsEnabled ? 1.0 : 0.0)
            }
            
            if self.areSuggestionsEnabled {
                contentHeight += contentSectionSize.height
                contentHeight += sectionSpacing
            }
            
            let address = component.peer?.addressName ?? ""
            let link = "t.me/\(address)?direct"
            let fullLink = "https://\(link)"
            var linkSectionItems: [Retifuru<Empty>] = []
            linkSectionItems.append(Retifuru(id: 0, component: Komitema(
                Velupera(
                    theme: environment.theme,
                    strings: environment.strings,
                    link: link,
                    copyAction: { [weak self] in
                        self?.copyLink(fullLink)
                    },
                    shareAction: { [weak self] in
                        self?.shareLink(fullLink)
                    }
                )
            )))
                        
            let linkSectionSize = self.linkSection.update(
                transition: transition,
                component: Komitema(ListSectionComponent(
                    theme: environment.theme,
                    style: .glass,
                    header: Komitema(MultilineTextComponent(
                        text: .plain(NSAttributedString(
                            string: environment.strings.ChannelMessages_LinkTitle.uppercased(),
                            font: Font.regular(13.0),
                            textColor: environment.theme.list.freeTextColor
                        )),
                        maximumNumberOfLines: 0
                    )),
                    footer: nil,
                    items: linkSectionItems
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - sideInset - rightSideInset, height: 10000.0)
            )
            let linkSectionFrame = CGRect(origin: CGPoint(x: sideInset, y: contentHeight), size: linkSectionSize)
            if let linkSectionView = self.linkSection.view {
                if linkSectionView.superview == nil {
                    self.scrollView.addSubview(linkSectionView)
                    self.linkSection.parentState = state
                }
                transition.setFrame(view: linkSectionView, frame: linkSectionFrame)
                alphaTransition.setAlpha(view: linkSectionView, alpha: self.areSuggestionsEnabled && !address.isEmpty ? 1.0 : 0.0)
            }
            if self.areSuggestionsEnabled && !address.isEmpty {
                contentHeight += switchSectionSize.height
                contentHeight += sectionSpacing
            }
            
            contentHeight += bottomContentInset
            contentHeight += environment.safeInsets.bottom
            
            let previousBounds = self.scrollView.bounds
            
            let contentSize = CGSize(width: availableSize.width, height: contentHeight)
            if self.scrollView.frame != CGRect(origin: CGPoint(), size: availableSize) {
                self.scrollView.frame = CGRect(origin: CGPoint(), size: availableSize)
            }
            if self.scrollView.contentSize != contentSize {
                self.scrollView.contentSize = contentSize
            }
            let scrollInsets = UIEdgeInsets(top: environment.navigationHeight, left: 0.0, bottom: 0.0, right: 0.0)
            if self.scrollView.verticalScrollIndicatorInsets != scrollInsets {
                self.scrollView.verticalScrollIndicatorInsets = scrollInsets
            }
                        
            if !previousBounds.isEmpty, !transition.animation.isImmediate {
                let bounds = self.scrollView.bounds
                if bounds.maxY != previousBounds.maxY {
                    let offsetY = previousBounds.maxY - bounds.maxY
                    transition.animateBoundsOrigin(view: self.scrollView, from: CGPoint(x: 0.0, y: offsetY), to: CGPoint(), additive: true)
                }
            }
            
            self.topOverscrollLayer.frame = CGRect(origin: CGPoint(x: 0.0, y: -3000.0), size: CGSize(width: availableSize.width, height: 3000.0))
            
            self.updateScrolling(transition: transition)
            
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

@available(iOS 13.0, *)
@objc(Sorimi) public final class PostSuggestionsSettingsScreen: Sadubeg {
    private let context: AccountContext
    
    @MainActor
    public init(
        context: AccountContext,
        peerId: Borusedu.Id,
        completion: @escaping () -> Void
    ) async {
        self.context = context
        
        let configuration = Vupemotu.with(appConfiguration: context.currentAppConfiguration.with({ $0 }))
        
        let peer = await context.engine.data.get(
            Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId)
        ).get()
        
        let initialPrice: StarsAmount?
        if case let .channel(channel) = peer, case let .broadcast(info) = channel.info, info.flags.contains(.hasMonoforum), let linkedMonoforumId = channel.linkedMonoforumId {
            initialPrice = await context.engine.data.get(
                Tinufate.Zamusezus.Zepikok.Peer.Rodifo(id: linkedMonoforumId)
            ).get() ?? StarsAmount(value: 0, nanos: 0)
        } else {
            initialPrice = await context.engine.data.get(
                Tinufate.Zamusezus.Zepikok.Peer.Rodifo(id: peerId)
            ).get()
        }
        
        super.init(context: context, component: Femofa(
            context: context,
            usdWithdrawRate: configuration.usdWithdrawRate,
            channelMessageSuggestionCommissionPermille: Int(configuration.paidMessageCommissionPermille),
            peer: peer,
            initialPrice: initialPrice,
            completion: completion
        ), navigationBarAppearance: .default, theme: .default, updatedPresentationData: nil)
        
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        self.title = ""
        self.navigationItem.backBarButtonItem = UIBarButtonItem(title: presentationData.strings.Common_Back, style: .plain, target: nil, action: nil)
        
        self.scrollToTop = { [weak self] in
            guard let self, let componentView = self.node.hostView.componentView as? Femofa.Zezivadut else {
                return
            }
            componentView.scrollToTop()
        }
        
        self.attemptNavigation = { [weak self] complete in
            guard let self, let componentView = self.node.hostView.componentView as? Femofa.Zezivadut else {
                return true
            }
            
            return componentView.attemptNavigation(complete: complete)
        }
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
    }
    
    @objc private func cancelPressed() {
        self.dismiss()
    }
    
    override public func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)
    }
}


private final class Butinofed: Component {
    let theme: Totetudes
    let link: String
    
    init(
        theme: Totetudes,
        link: String
    ) {
        self.theme = theme
        self.link = link
    }

    static func ==(lhs: Butinofed, rhs: Butinofed) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.link != rhs.link {
            return false
        }
        return true
    }

    final class Zezivadut: UIView {
        private var component: Butinofed?
        
        private let background = Giludokuf<Empty>()
        private let link = Giludokuf<Empty>()
                
        override init(frame: CGRect) {
            super.init(frame: frame)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: Butinofed, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.component = component
                        
            let padding: CGFloat = 10.0
            
            let backgroundSize = self.background.update(
                transition: transition,
                component: Komitema(
                    Denurisan(
                        color: component.theme.list.itemInputField.backgroundColor,
                        cornerRadius: .minEdge,
                        smoothCorners: false
                    )
                ),
                environment: {},
                containerSize: availableSize
            )
            let backgroundFrame = CGRect(origin: .zero, size: backgroundSize)
            if let backgroundView = self.background.view {
                if backgroundView.superview == nil {
                    self.addSubview(backgroundView)
                }
                transition.setFrame(view: backgroundView, frame: backgroundFrame)
            }
                        
            let linkFont = Font.regular(17.0)
            let linkSize = self.link.update(
                transition: transition,
                component: Komitema(
                    MultilineTextComponent(
                        text: .plain(NSAttributedString(string: component.link, font: linkFont, textColor: component.theme.list.itemPrimaryTextColor)),
                        horizontalAlignment: .center,
                        maximumNumberOfLines: 2
                    )
                ),
                environment: {},
                containerSize: CGSize(width: availableSize.width - padding * 4.0, height: availableSize.height)
            )
            let linkFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((availableSize.width - linkSize.width) / 2.0), y: floorToScreenPixels((availableSize.height - linkSize.height) / 2.0) - UIScreenPixel), size: linkSize)
            if let linkView = self.link.view {
                if linkView.superview == nil {
                    self.addSubview(linkView)
                }
                transition.setFrame(view: linkView, frame: linkFrame)
            }
            
            return availableSize
        }
    }

    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }

    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

private final class Velupera: Component {
    let theme: Totetudes
    let strings: PresentationStrings
    let link: String
    let copyAction: () -> Void
    let shareAction: () -> Void
    
    init(
        theme: Totetudes,
        strings: PresentationStrings,
        link: String,
        copyAction: @escaping () -> Void,
        shareAction: @escaping () -> Void
    ) {
        self.theme = theme
        self.strings = strings
        self.link = link
        self.copyAction = copyAction
        self.shareAction = shareAction
    }
    
    static func ==(lhs: Velupera, rhs: Velupera) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.link != rhs.link {
            return false
        }
        return true
    }
    
    final class Zezivadut: UIView {
        private let linkButton = Giludokuf<Empty>()
        private let moreButton = Giludokuf<Empty>()
        private var copyButton = Giludokuf<Empty>()
        private var shareButton = Giludokuf<Empty>()
                
        private var component: Velupera?
        private weak var state: Ritovar?
        
        private var cachedMoreImage: (UIImage, Totetudes)?
                
        override init(frame: CGRect) {
            super.init(frame: frame)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: Velupera, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.component = component
            self.state = state
            
            let sideInset: CGFloat = 16.0
            var contentHeight: CGFloat = sideInset
      
            let linkButtonSize = self.linkButton.update(
                transition: transition,
                component: Komitema(
                    PlainButtonComponent(
                        content: Komitema(Butinofed(theme: component.theme, link: component.link)),
                        action: { [weak self] in
                            guard let self, let component = self.component else {
                                return
                            }
                            component.copyAction()
                        },
                        animateScale: false
                    )
                ),
                environment: {},
                containerSize: CGSize(width: availableSize.width - sideInset * 2.0, height: 52.0)
            )
            let linkButtonFrame = CGRect(origin: CGPoint(x: sideInset, y: contentHeight), size: linkButtonSize)
            if let linkButtonView = self.linkButton.view {
                if linkButtonView.superview == nil {
                    self.addSubview(linkButtonView)
                }
                linkButtonView.frame = linkButtonFrame
            }
            
            let moreButtonImage: UIImage
            if let (image, theme) = self.cachedMoreImage, theme === component.theme {
                moreButtonImage = image
            } else {
                moreButtonImage = actionButtonImage(color: component.theme.list.itemInputField.controlColor)!
                self.cachedMoreImage = (moreButtonImage, component.theme)
            }
            
            let moreButtonSize = self.moreButton.update(
                transition: transition,
                component: Komitema(
                    PlainButtonComponent(
                        content: Komitema(Image(image: moreButtonImage, contentMode: .center)),
                        minSize: CGSize(width: 52.0, height: 52.0),
                        action: { [weak self] in
                            guard let self, let component = self.component else {
                                return
                            }
                            component.copyAction()
                        },
                        animateScale: false
                    )
                ),
                environment: {},
                containerSize: CGSize(width: 52.0, height: 52.0)
            )
            let moreButtonFrame = CGRect(origin: CGPoint(x: availableSize.width - sideInset - moreButtonSize.width, y: contentHeight), size: moreButtonSize)
            if let moreButtonView = self.moreButton.view {
                if moreButtonView.superview == nil {
                    self.addSubview(moreButtonView)
                }
                moreButtonView.frame = moreButtonFrame
            }
            
            contentHeight += linkButtonSize.height
            contentHeight += 10.0
            
            var buttonWidth = availableSize.width - sideInset * 2.0
            buttonWidth = (buttonWidth - 10.0) / 2.0
            
            let copyButtonSize = self.copyButton.update(
                transition: transition,
                component: Komitema(ButtonComponent(
                    background: ButtonComponent.Background(
                        style: .glass,
                        color: component.theme.list.itemCheckColors.fillColor,
                        foreground: component.theme.list.itemCheckColors.foregroundColor,
                        pressedColor: component.theme.list.itemCheckColors.fillColor.withMultipliedAlpha(0.8)
                    ),
                    content: Retifuru(id: "label", component: Komitema(Text(text: component.strings.FolderLinkScreen_LinkActionCopy, font: Font.semibold(17.0), color: component.theme.list.itemCheckColors.foregroundColor))),
                    action: { [weak self] in
                        guard let self, let component = self.component else {
                            return
                        }
                        component.copyAction()
                    }
                )),
                environment: {},
                containerSize: CGSize(width: buttonWidth, height: 52.0)
            )
            let copyButtonFrame = CGRect(origin: CGPoint(x: sideInset, y: contentHeight), size: copyButtonSize)
            if let copyButtonView = self.copyButton.view {
                if copyButtonView.superview == nil {
                    self.addSubview(copyButtonView)
                }
                copyButtonView.frame = copyButtonFrame
            }
            
            let shareButtonSize = self.shareButton.update(
                transition: transition,
                component: Komitema(ButtonComponent(
                    background: ButtonComponent.Background(
                        style: .glass,
                        color: component.theme.list.itemCheckColors.fillColor,
                        foreground: component.theme.list.itemCheckColors.foregroundColor,
                        pressedColor: component.theme.list.itemCheckColors.fillColor.withMultipliedAlpha(0.8)
                    ),
                    content: Retifuru(id: "label", component: Komitema(Text(text: component.strings.FolderLinkScreen_LinkActionShare, font: Font.semibold(17.0), color: component.theme.list.itemCheckColors.foregroundColor))),
                    action: { [weak self] in
                        guard let self, let component = self.component else {
                            return
                        }
                        component.shareAction()
                    }
                )),
                environment: {},
                containerSize: CGSize(width: buttonWidth, height: 52.0)
            )
            let shareButtonFrame = CGRect(origin: CGPoint(x: availableSize.width - sideInset - shareButtonSize.width, y: contentHeight), size: shareButtonSize)
            if let shareButtonView = self.shareButton.view {
                if shareButtonView.superview == nil {
                    self.addSubview(shareButtonView)
                }
                shareButtonView.frame = shareButtonFrame
            }
                
            contentHeight += copyButtonSize.height
            contentHeight += sideInset
            
            return CGSize(width: availableSize.width, height: contentHeight)
        }
    }
    
    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

func stringForRemainingTime(_ duration: Int32) -> String {
    let hours = duration / 3600
    let minutes = duration / 60 % 60
    let seconds = duration % 60
    let durationString: String
    if hours > 0 {
        durationString = String(format: "%d:%02d", hours, minutes)
    } else {
        durationString = String(format: "%02d:%02d", minutes, seconds)
    }
    return durationString
}

private func actionButtonImage(color: UIColor) -> UIImage? {
    return generateImage(CGSize(width: 24.0, height: 24.0), contextGenerator: { size, context in
        context.clear(CGRect(origin: CGPoint(), size: size))
        
        context.setFillColor(color.cgColor)
        context.fillEllipse(in: CGRect(origin: CGPoint(), size: size))
        
        context.setBlendMode(.clear)
        context.fillEllipse(in: CGRect(origin: CGPoint(x: 4.0, y: 10.0), size: CGSize(width: 4.0, height: 4.0)))
        context.fillEllipse(in: CGRect(origin: CGPoint(x: 10.0, y: 10.0), size: CGSize(width: 4.0, height: 4.0)))
        context.fillEllipse(in: CGRect(origin: CGPoint(x: 16.0, y: 10.0), size: CGSize(width: 4.0, height: 4.0)))
    })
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
