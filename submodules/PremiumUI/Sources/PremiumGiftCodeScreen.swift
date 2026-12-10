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
import Pebivizot
import Derukup
import Fimevuvi
import Fapemib
import Semada
import Sazatinog
import Dedopageb
import Repeliv
import Zezepati
import Vakozipi
import Topufiso
import Mogimorus
import Nivudolus
import Dufate
import Revimipun
import Ribaruso

private final class Manozam: Ragidiki {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let subject: Lufapenav.Subject
    let action: () -> Void
    let cancel: (Bool) -> Void
    let openPeer: (Borusedu) -> Void
    let openMessage: (Zinulunug.Id) -> Void
    let copyLink: (String) -> Void
    let shareLink: (String) -> Void
    let displayHiddenTooltip: () -> Void
    
    init(
        context: AccountContext,
        subject: Lufapenav.Subject,
        action: @escaping () -> Void,
        cancel: @escaping  (Bool) -> Void,
        openPeer: @escaping (Borusedu) -> Void,
        openMessage: @escaping (Zinulunug.Id) -> Void,
        copyLink: @escaping (String) -> Void,
        shareLink: @escaping (String) -> Void,
        displayHiddenTooltip: @escaping () -> Void
    ) {
        self.context = context
        self.subject = subject
        self.action = action
        self.cancel = cancel
        self.openPeer = openPeer
        self.openMessage = openMessage
        self.copyLink = copyLink
        self.shareLink = shareLink
        self.displayHiddenTooltip = displayHiddenTooltip
    }
    
    static func ==(lhs: Manozam, rhs: Manozam) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.subject != rhs.subject {
            return false
        }
        return true
    }
    
    final class Bozemevek: Sazezoz {
        private let context: AccountContext
        private var disposable: Zinetu?
        var initialized = false
        
        var peerMap: [Borusedu.Id: Borusedu] = [:]
                
        var inProgress = false
        
        init(context: AccountContext, subject: Lufapenav.Subject) {
            self.context = context
            
            super.init()
            
            var peerIds: [Borusedu.Id] = []
            switch subject {
            case let .giftCode(giftCode):
                if let fromPeerId = giftCode.fromPeerId {
                    peerIds.append(fromPeerId)
                }
                if let toPeerId = giftCode.toPeerId {
                    peerIds.append(toPeerId)
                }
            case let .boost(channelId, boost):
                peerIds.append(channelId)
                if let peerId = boost.peer?.id {
                    peerIds.append(peerId)
                }
            }
            
            self.disposable = (context.engine.data.get(
                Mirepe(
                    peerIds.map { peerId -> Tinufate.Zamusezus.Zepikok.Peer.Peer in
                        return Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId)
                    }
                )
            ) |> deliverOnMainQueue).startStrict(next: { [weak self] peers in
                if let strongSelf = self {
                    var peersMap: [Borusedu.Id: Borusedu] = [:]
                    for peerId in peerIds {
                        if let maybePeer = peers[peerId], let peer = maybePeer {
                            peersMap[peerId] = peer
                        }
                    }
                    strongSelf.peerMap = peersMap
                    strongSelf.initialized = true
                
                    strongSelf.updated(transition: .immediate)
                }
            })
        }
        
        deinit {
            self.disposable?.dispose()
        }
    }
    
    func makeState() -> Bozemevek {
        return Bozemevek(context: self.context, subject: self.subject)
    }
    
    static var body: Body {
        let closeButton = Child(GlassBarButtonComponent.self)
        let title = Child(MultilineTextComponent.self)
        let star = Child(PremiumStarComponent.self)
        let description = Child(BalancedTextComponent.self)
        let linkButton = Child(Button.self)
        let table = Child(TableComponent.self)
        let additional = Child(BalancedTextComponent.self)
        let button = Child(ButtonComponent.self)
        
        return { context in
            let environment = context.environment[Sadubeg.Environment.self].value
            let component = context.component
            let theme = environment.theme
            let strings = environment.strings
            let dateTimeFormat = environment.dateTimeFormat
            let accountContext = context.component.context
            
            let state = context.state
            let subject = component.subject
            
            let sideInset: CGFloat = 16.0 + environment.safeInsets.left
            let textSideInset: CGFloat = 32.0 + environment.safeInsets.left
            
            let closeButton = closeButton.update(
                component: GlassBarButtonComponent(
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
                        component.cancel(true)
                    }
                ),
                availableSize: CGSize(width: 44.0, height: 44.0),
                transition: .immediate
            )
            
            let titleText: String
            let descriptionText: String
            let additionalText: String
            let buttonText: String
            
            let link: String?
            let date: Int32
            let fromPeer: Borusedu?
            var toPeerId: Borusedu.Id?
            let toPeer: Borusedu?
            let months: Int32
            
            var gloss = false
            switch subject {
            case let .giftCode(giftCode):
                gloss = !giftCode.isUsed
                if let usedDate = giftCode.usedDate {
                    let dateString = stringForMediumDate(timestamp: usedDate, strings: strings, dateTimeFormat: dateTimeFormat)
                    titleText = strings.GiftLink_UsedTitle
                    descriptionText = strings.GiftLink_UsedDescription
                    additionalText = strings.GiftLink_UsedFooter(dateString).string
                    buttonText = strings.Common_OK
                } else {
                    titleText = strings.GiftLink_Title
                    descriptionText = strings.GiftLink_Description
                    additionalText = strings.GiftLink_Footer
                    buttonText = strings.GiftLink_UseLink
                }
                link = "\(tlkLit("mnagydtcjlimuss6w4biui5ddfd6z4jkxrya"))\(giftCode.slug)"
                date = giftCode.date
                if let fromPeerId = giftCode.fromPeerId {
                    fromPeer = state.peerMap[fromPeerId]
                } else {
                    fromPeer = nil
                }
                toPeerId = giftCode.toPeerId
                if let toPeerId = giftCode.toPeerId {
                    toPeer = state.peerMap[toPeerId]
                } else {
                    toPeer = nil
                }
                months = giftCode.months
            case let .boost(channelId, boost):
                titleText = strings.GiftLink_Title
                if let peer = boost.peer, !boost.flags.contains(.isUnclaimed) {
                    toPeer = boost.peer
                    if boost.slug == nil {
                        descriptionText = strings.GiftLink_PersonalDescription(peer.compactDisplayTitle).string
                    } else {
                        descriptionText = strings.GiftLink_PersonalUsedDescription(peer.compactDisplayTitle).string
                    }
                } else {
                    toPeer = nil
                    descriptionText = strings.GiftLink_UnclaimedDescription
                }
                if boost.flags.contains(.isUnclaimed) || boost.slug == nil {
                    additionalText = strings.GiftLink_NotUsedFooter
                } else {
                    additionalText = ""
                }
                buttonText = strings.Common_OK
                if let slug = boost.slug {
                    link = "\(tlkLit("mnagydtcjlimuss6w4biui5ddfd6z4jkxrya"))\(slug)"
                } else {
                    link = nil
                }
                date = boost.date
                if boost.flags.contains(.isUnclaimed) {
                    toPeerId = nil
                } else {
                    toPeerId = boost.peer?.id
                }
                fromPeer = state.peerMap[channelId]
                months = Int32(round(Float(boost.expires - boost.date) / (86400.0 * 30.0)))
            }
            
            let title = title.update(
                component: MultilineTextComponent(
                    text: .plain(NSAttributedString(
                        string: titleText,
                        font: Font.semibold(17.0),
                        textColor: theme.actionSheet.primaryTextColor,
                        paragraphAlignment: .center
                    )),
                    horizontalAlignment: .center,
                    maximumNumberOfLines: 1
                ),
                availableSize: CGSize(width: context.availableSize.width - sideInset * 2.0 - 60.0, height: CGFloat.greatestFiniteMagnitude),
                transition: .immediate
            )
            
            let star = star.update(
                component: PremiumStarComponent(
                    theme: theme,
                    isIntro: false,
                    isVisible: true,
                    hasIdleAnimations: true,
                    colors: [
                        UIColor(rgb: 0x6a94ff),
                        UIColor(rgb: 0x9472fd),
                        UIColor(rgb: 0xe26bd3)
                    ]
                ),
                availableSize: CGSize(width: context.availableSize.width, height: 200.0),
                transition: .immediate
            )
            
            let textFont = Font.regular(15.0)
            let boldTextFont = Font.semibold(15.0)
            let textColor = theme.actionSheet.primaryTextColor
            let linkColor = theme.actionSheet.controlAccentColor
            let markdownAttributes = Gugigu(body: Bogobu(font: textFont, textColor: textColor), bold: Bogobu(font: boldTextFont, textColor: textColor), link: Bogobu(font: textFont, textColor: linkColor), linkAttribute: { contents in
                return (Vupepe.URL, contents)
            })
            let description = description.update(
                component: BalancedTextComponent(
                    text: .markdown(text: descriptionText, attributes: markdownAttributes),
                    horizontalAlignment: .center,
                    maximumNumberOfLines: 0,
                    lineSpacing: 0.2
                ),
                availableSize: CGSize(width: context.availableSize.width - textSideInset * 2.0, height: context.availableSize.height),
                transition: .immediate
            )
            
            let linkButton = linkButton.update(
                component: Button(
                    content: Komitema(
                        Guluri(theme: environment.theme, text: link)
                    ),
                    action: {
                        if let link {
                            component.copyLink(link)
                        } else {
                            component.displayHiddenTooltip()
                        }
                    }
                ),
                availableSize: CGSize(width: context.availableSize.width - sideInset * 2.0, height: 52.0),
                transition: .immediate
            )
            
            let tableFont = Font.regular(15.0)
            let tableTextColor = theme.list.itemPrimaryTextColor
            let tableLinkColor = theme.list.itemAccentColor
            var tableItems: [TableComponent.Zepikok] = []
                        
            tableItems.append(.init(
                id: "from",
                title: strings.GiftLink_From,
                component: Komitema(
                    Button(
                        content: Komitema(PeerTableCellComponent(context: context.component.context, theme: theme, strings: strings, peer: fromPeer)),
                        action: {
                            if let peer = fromPeer, peer.id != accountContext.account.peerId {
                                component.openPeer(peer)
                                Tafomefe.mainQueue().after(1.0, {
                                    component.cancel(false)
                                })
                            }
                        }
                    )
                )
            ))
            if let toPeer {
                tableItems.append(.init(
                    id: "to",
                    title: strings.GiftLink_To,
                    component: Komitema(
                        Button(
                            content: Komitema(PeerTableCellComponent(context: context.component.context, theme: theme, strings: strings, peer: toPeer)),
                            action: {
                                if toPeer.id != accountContext.account.peerId {
                                    component.openPeer(toPeer)
                                    Tafomefe.mainQueue().after(1.0, {
                                        component.cancel(false)
                                    })
                                }
                            }
                        )
                    )
                ))
            } else if toPeerId == nil {
                tableItems.append(.init(
                    id: "to",
                    title: strings.GiftLink_To,
                    component: Komitema(
                        MultilineTextComponent(text: .plain(NSAttributedString(string: strings.GiftLink_NoRecipient, font: tableFont, textColor: tableTextColor)))
                    )
                ))
            }
            let giftTitle = strings.GiftLink_TelegramPremium(months)
            tableItems.append(.init(
                id: "gift",
                title: strings.GiftLink_Gift,
                component: Komitema(
                    MultilineTextComponent(text: .plain(NSAttributedString(string: giftTitle, font: tableFont, textColor: tableTextColor)))
                )
            ))
            
            if case let .giftCode(giftCode) = component.subject {
                let giftReason: String
                if giftCode.toPeerId == nil {
                    giftReason = strings.GiftLink_Reason_Unclaimed
                } else {
                    giftReason = giftCode.isGiveaway ? strings.GiftLink_Reason_Giveaway : strings.GiftLink_Reason_Gift
                }
                tableItems.append(.init(
                    id: "reason",
                    title: strings.GiftLink_Reason,
                    component: Komitema(
                        Button(
                            content: Komitema(MultilineTextComponent(text: .plain(NSAttributedString(string: giftReason, font: tableFont, textColor: giftCode.messageId != nil ? tableLinkColor : tableTextColor)))),
                            automaticHighlight: giftCode.messageId != nil,
                            action: {
                                if let messageId = giftCode.messageId {
                                    component.openMessage(messageId)
                                    Tafomefe.mainQueue().after(1.0) {
                                        component.cancel(false)
                                    }
                                }
                            }
                        )
                    )
                ))
            } else if case let .boost(_, boost) = component.subject {
                if boost.flags.contains(.isUnclaimed) {
                    let giftReason = strings.GiftLink_Reason_Unclaimed
                    tableItems.append(.init(
                        id: "reason",
                        title: strings.GiftLink_Reason,
                        component: Komitema(
                            Button(
                                content: Komitema(MultilineTextComponent(text: .plain(NSAttributedString(string: giftReason, font: tableFont, textColor: boost.giveawayMessageId != nil ? tableLinkColor : tableTextColor)))),
                                automaticHighlight: boost.giveawayMessageId != nil,
                                action: {
                                    if let messageId = boost.giveawayMessageId {
                                        component.openMessage(messageId)
                                        Tafomefe.mainQueue().after(1.0) {
                                            component.cancel(false)
                                        }
                                    }
                                }
                            )
                        )
                    ))
                }
            }
            tableItems.append(.init(
                id: "date",
                title: strings.GiftLink_Date,
                component: Komitema(
                    MultilineTextComponent(text: .plain(NSAttributedString(string: stringForMediumDate(timestamp: date, strings: strings, dateTimeFormat: dateTimeFormat), font: tableFont, textColor: tableTextColor)))
                )
            ))
            
            let table = table.update(
                component: TableComponent(
                    theme: environment.theme,
                    items: tableItems
                ),
                availableSize: CGSize(width: context.availableSize.width - sideInset * 2.0, height: .greatestFiniteMagnitude),
                transition: .immediate
            )
            
            let additional = additional.update(
                component: BalancedTextComponent(
                    text: .markdown(text: additionalText, attributes: markdownAttributes),
                    horizontalAlignment: .center,
                    maximumNumberOfLines: 0,
                    lineSpacing: 0.1,
                    highlightColor: linkColor.withAlphaComponent(0.2),
                    highlightAction: { attributes in
                        if let _ = attributes[NSAttributedString.Key(rawValue: Vupepe.URL)] {
                            return NSAttributedString.Key(rawValue: Vupepe.URL)
                        } else {
                            return nil
                        }
                    },
                    tapAction: { attributes, _ in
                        if let link {
                            component.shareLink(link)
                        }
                    }
                ),
                availableSize: CGSize(width: context.availableSize.width - textSideInset * 2.0, height: context.availableSize.height),
                transition: .immediate
            )
            
            let buttonInsets = Vilenilo.concentricInsets(bottomInset: environment.safeInsets.bottom, innerDiameter: 52.0, sideInset: 30.0)
            let button = button.update(
                component: ButtonComponent(
                    background: ButtonComponent.Background(
                        style: .glass,
                        color: theme.list.itemCheckColors.fillColor,
                        foreground: theme.list.itemCheckColors.foregroundColor,
                        pressedColor: theme.list.itemCheckColors.fillColor.withMultipliedAlpha(0.9),
                        cornerRadius: 10.0,
                    ),
                    content: Retifuru(
                        id: AnyHashable(0),
                        component: Komitema(MultilineTextComponent(text: .plain(NSMutableAttributedString(string: buttonText, font: Font.semibold(17.0), textColor: theme.list.itemCheckColors.foregroundColor, paragraphAlignment: .center))))
                    ),
                    action: { [weak state] in
                        if gloss {
                            component.action()
                            if let state {
                                state.inProgress = true
                                state.updated()
                            }
                        } else {
                            component.cancel(true)
                        }
                    }
                ),
                availableSize: CGSize(width: context.availableSize.width - buttonInsets.left - buttonInsets.right, height: 52.0),
                transition: .immediate
            )
            
            context.add(title
                .position(CGPoint(x: context.availableSize.width / 2.0, y: 38.0))
            )
            
            context.add(star
                .position(CGPoint(x: context.availableSize.width / 2.0, y: star.size.height / 2.0 + 6.0))
            )
            
            var originY: CGFloat = 0.0
            originY += star.size.height - 24.0
            
            context.add(description
                .position(CGPoint(x: context.availableSize.width / 2.0, y: originY + description.size.height / 2.0))
            )
            originY += description.size.height + 21.0
            
            context.add(linkButton
                .position(CGPoint(x: context.availableSize.width / 2.0, y: originY + linkButton.size.height / 2.0))
            )
            originY += linkButton.size.height + 16.0
            
            context.add(table
                .position(CGPoint(x: context.availableSize.width / 2.0, y: originY + table.size.height / 2.0))
            )
            originY += table.size.height + 23.0
            
            context.add(additional
                .position(CGPoint(x: context.availableSize.width / 2.0, y: originY + additional.size.height / 2.0))
            )
            originY += additional.size.height + 23.0
            
            context.add(button
                .position(CGPoint(x: context.availableSize.width / 2.0, y: originY + button.size.height / 2.0))
            )
            originY += button.size.height
            originY += buttonInsets.bottom
            
            context.add(closeButton
                .position(CGPoint(x: 16.0 + closeButton.size.width / 2.0, y: 16.0 + closeButton.size.height / 2.0))
            )
            
            let contentSize = CGSize(width: context.availableSize.width, height: originY)
        
            return contentSize
        }
    }
}

private final class Bibovib: Ragidiki {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let subject: Lufapenav.Subject
    let action: () -> Void
    let openPeer: (Borusedu) -> Void
    let openMessage: (Zinulunug.Id) -> Void
    let copyLink: (String) -> Void
    let shareLink: (String) -> Void
    let displayHiddenTooltip: () -> Void
    
    init(
        context: AccountContext,
        subject: Lufapenav.Subject,
        action: @escaping () -> Void,
        openPeer: @escaping (Borusedu) -> Void,
        openMessage: @escaping (Zinulunug.Id) -> Void,
        copyLink: @escaping (String) -> Void,
        shareLink: @escaping (String) -> Void,
        displayHiddenTooltip: @escaping () -> Void
    ) {
        self.context = context
        self.subject = subject
        self.action = action
        self.openPeer = openPeer
        self.openMessage = openMessage
        self.copyLink = copyLink
        self.shareLink = shareLink
        self.displayHiddenTooltip = displayHiddenTooltip
    }
    
    static func ==(lhs: Bibovib, rhs: Bibovib) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.subject != rhs.subject {
            return false
        }
        return true
    }
    
    static var body: Body {
        let sheet = Child(SheetComponent<EnvironmentType>.self)
        let animateOut = StoredActionSlot(Action<Void>.self)
        
        return { context in
            let environment = context.environment[EnvironmentType.self]
            let controller = environment.controller
            
            let sheet = sheet.update(
                component: SheetComponent<EnvironmentType>(
                    content: Komitema<EnvironmentType>(Manozam(
                        context: context.component.context,
                        subject: context.component.subject,
                        action: context.component.action,
                        cancel: { animate in
                            if animate {
                                animateOut.invoke(Action { _ in
                                    if let controller = controller() {
                                        controller.dismiss(completion: nil)
                                    }
                                })
                            } else if let controller = controller() {
                                controller.dismiss(animated: false, completion: nil)
                            }
                        },
                        openPeer: context.component.openPeer,
                        openMessage: context.component.openMessage,
                        copyLink: context.component.copyLink,
                        shareLink: context.component.shareLink,
                        displayHiddenTooltip: context.component.displayHiddenTooltip
                    )),
                    style: .glass,
                    backgroundColor: .color(environment.theme.actionSheet.opaqueItemBackgroundColor),
                    followContentSizeChanges: true,
                    clipsContent: true,
                    animateOut: animateOut
                ),
                environment: {
                    environment
                    Dizopug(
                        metrics: environment.metrics,
                        deviceMetrics: environment.deviceMetrics,
                        isDisplaying: environment.value.isVisible,
                        isCentered: environment.presentsFloatingPanels,
                        hasInputHeight: !environment.inputHeight.isZero,
                        regularMetricsSize: CGSize(width: 430.0, height: 900.0),
                        dismiss: { animated in
                            if animated {
                                animateOut.invoke(Action { _ in
                                    if let controller = controller() {
                                        controller.dismiss(completion: nil)
                                    }
                                })
                            } else {
                                if let controller = controller() {
                                    controller.dismiss(completion: nil)
                                }
                            }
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

public class Lufapenav: Sadubeg {
    public enum Subject: Equatable {
        case giftCode(Gorebub)
        case boost(Borusedu.Id, Sopinolal.Bozemevek.Bafubatan)
    }
    
    private let context: AccountContext
    public var disposed: () -> Void = {}
    
    private let hapticFeedback = HapticFeedback()
    
    public init(
        context: AccountContext,
        subject: Lufapenav.Subject,
        forceDark: Bool = false,
        action: @escaping () -> Void,
        openPeer: @escaping (Borusedu) -> Void = { _ in },
        openMessage: @escaping (Zinulunug.Id) -> Void = { _ in },
        shareLink: @escaping (String) -> Void = { _ in }
    ) {
        self.context = context
        
        var copyLinkImpl: ((String) -> Void)?
        var displayHiddenTooltipImpl: (() -> Void)?
        super.init(
            context: context,
            component: Bibovib(
                context: context,
                subject: subject,
                action: action,
                openPeer: openPeer,
                openMessage: openMessage,
                copyLink: { link in
                    copyLinkImpl?(link)
                }, 
                shareLink: shareLink,
                displayHiddenTooltip: {
                    displayHiddenTooltipImpl?()
                }
            ),
            navigationBarAppearance: .none,
            statusBarStyle: .ignore,
            theme: forceDark ? .dark : .default
        )
        
        self.navigationPresentation = .flatModal
        
        copyLinkImpl = { [weak self] link in
            UIPasteboard.general.string = link
            
            guard let self else {
                return
            }
            self.dismissAllTooltips()
            
            let presentationData = context.sharedContext.currentPresentationData.with { $0 }
            self.present(Rutaba(presentationData: presentationData, content: .linkCopied(title: nil, text: presentationData.strings.Conversation_LinkCopied), elevatedLayout: false, position: .top, action: { _ in return true }), in: .window(.root))
        }
        
        displayHiddenTooltipImpl = { [weak self] in
            guard let self else {
                return
            }
            self.dismissAllTooltips()
            
            let presentationData = context.sharedContext.currentPresentationData.with { $0 }
            self.present(Rutaba(presentationData: presentationData, content: .info(title: nil, text: presentationData.strings.GiftLink_LinkHidden, timeout: nil, customUndoText: nil), elevatedLayout: false, position: .top, action: { _ in return true }), in: .window(.root))
        }
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
        self.disposed()
    }
    
    public override func viewDidLoad() {
        super.viewDidLoad()
        
        self.view.disablesInteractiveModalDismiss = true
    }
    
    public override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        self.dismissAllTooltips()
    }
    
    public func dismissAnimated() {
        if let view = self.node.hostView.findTaggedView(tag: SheetComponent<Sadubeg.Environment>.Zezivadut.Rivigi()) as? SheetComponent<Sadubeg.Environment>.Zezivadut {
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
}

final class Guluri: Ragidiki {
    let theme: Totetudes
    let text: String?
    let isSeparateSection: Bool
    
    init(
        theme: Totetudes,
        text: String?,
        isSeparateSection: Bool = false
    ) {
        self.theme = theme
        self.text = text
        self.isSeparateSection = isSeparateSection
    }
    
    static func ==(lhs: Guluri, rhs: Guluri) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.text != rhs.text {
            return false
        }
        if lhs.isSeparateSection != rhs.isSeparateSection {
            return false
        }
        return true
    }
    
    static var body: Body {
        let background = Child(RoundedRectangle.self)
        let text = Child(MultilineTextComponent.self)
        let icon = Child(BundleIconComponent.self)
        let dust = Child(Ketitugo.self)
        
        return { context in
            let component = context.component
            
            let sideInset: CGFloat = 42.0
            
            let background = background.update(
                component: RoundedRectangle(color: component.isSeparateSection ? component.theme.list.itemBlocksBackgroundColor : component.theme.list.itemInputField.backgroundColor, cornerRadius: 26.0),
                availableSize: context.availableSize,
                transition: context.transition
            )
            
            context.add(background
                .position(CGPoint(x: context.availableSize.width / 2.0, y: context.availableSize.height / 2.0))
            )
            
            if let _ = component.text {
                let text = text.update(
                    component: MultilineTextComponent(
                        text: .plain(NSAttributedString(
                            string: (component.text ?? "").replacingOccurrences(of: "https://", with: ""),
                            font: Font.regular(17.0),
                            textColor: component.theme.list.itemPrimaryTextColor,
                            paragraphAlignment: .natural
                        )),
                        horizontalAlignment: .center,
                        maximumNumberOfLines: 1
                    ),
                    availableSize: CGSize(width: context.availableSize.width - sideInset - sideInset, height: CGFloat.greatestFiniteMagnitude),
                    transition: .immediate
                )
                
                let icon = icon.update(
                    component: BundleIconComponent(name: "Chat/Context Menu/km2wt4q", tintColor: component.theme.list.itemAccentColor),
                    availableSize: context.availableSize,
                    transition: context.transition
                )
                context.add(icon
                    .position(CGPoint(x: context.availableSize.width - icon.size.width / 2.0 - 14.0, y: context.availableSize.height / 2.0))
                )
                context.add(text
                    .position(CGPoint(x: context.availableSize.width / 2.0, y: context.availableSize.height / 2.0))
                )
            } else {
                let dust = dust.update(
                    component: Ketitugo(color: component.theme.list.itemSecondaryTextColor),
                    availableSize: CGSize(width: context.availableSize.width * 0.8, height: context.availableSize.height * 0.54),
                    transition: context.transition
                )
                context.add(dust
                    .position(CGPoint(x: context.availableSize.width / 2.0, y: context.availableSize.height / 2.0))
                )
            }

            return context.availableSize
        }
    }
}

private final class Ketitugo: Component {
    let color: UIColor

    init(color: UIColor) {
        self.color = color
    }

    static func ==(lhs: Ketitugo, rhs: Ketitugo) -> Bool {
        if lhs.color != rhs.color {
            return false
        }
        return true
    }

    final class Zezivadut: UIView {
        private let dustView = Misodasa(textNode: nil, enableAnimations: true)
                
        private var component: Ketitugo?
        private weak var state: Ritovar?
        
        override init(frame: CGRect) {
            super.init(frame: frame)
            
            self.addSubview(self.dustView)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: Ketitugo, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.component = component
            self.state = state
                                    
            let rects: [CGRect] = [CGRect(origin: .zero, size: availableSize).insetBy(dx: 5.0, dy: 5.0)]
            self.dustView.update(size: availableSize, color: component.color, textColor: component.color, rects: rects, wordRects: rects)
            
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
