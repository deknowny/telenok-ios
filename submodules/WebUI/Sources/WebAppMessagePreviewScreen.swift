import Foundation
import UIKit
import TKRender
import TlkCanvas
import Gitatodin
import TlkReactive
import TlkKernel
import Fapemib
import Repeliv
import TlkLook
import Ludamepim
import Pebivizot
import Semada
import Derukup
import Fimevuvi
import Dufate
import Sasevo
import TlkAccountHub
import PresentationDataUtils
import Refazatos
import Gebiba
import Zezepati
import Vakozipi
import Fezaki
import Nivudolus

private final class Bibipefo: Ragidiki {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let botName: String
    let botAddress: String
    let preparedMessage: PreparedInlineMessage
    let dismiss: () -> Void
    
    init(
        context: AccountContext,
        botName: String,
        botAddress: String,
        preparedMessage: PreparedInlineMessage,
        dismiss: @escaping () -> Void
    ) {
        self.context = context
        self.botName = botName
        self.botAddress = botAddress
        self.preparedMessage = preparedMessage
        self.dismiss = dismiss
    }
    
    static func ==(lhs: Bibipefo, rhs: Bibipefo) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        return true
    }
    
    static var body: Body {
        let closeButton = Child(GlassBarButtonComponent.self)
        let title = Child(Text.self)
        let previewSection = Child(ListSectionComponent.self)
        let button = Child(ButtonComponent.self)
        
        return { context in
            let environment = context.environment[EnvironmentType.self]
            let component = context.component
            
            let controller = environment.controller
            
            let theme = environment.theme.withModalBlocksBackground()
            let strings = environment.strings
            let presentationData = component.context.sharedContext.currentPresentationData.with { $0 }
            
            let sideInset: CGFloat = 16.0
            var contentSize = CGSize(width: context.availableSize.width, height: 38.0)
            
            let constrainedTitleWidth = context.availableSize.width - 16.0 * 2.0
            
            let closeButton = closeButton.update(
                component: GlassBarButtonComponent(
                    size: CGSize(width: 44.0, height: 44.0),
                    backgroundColor: nil,
                    isDark: theme.overallDarkAppearance,
                    state: .glass,
                    component: Retifuru(id: "close", component: Komitema(
                        BundleIconComponent(
                            name: "Navigation/gu4kize6",
                            tintColor: theme.rootController.navigationBar.glassBarButtonForegroundColor
                        )
                    )),
                    action: { _ in
                        component.dismiss()
                    }
                ),
                availableSize: CGSize(width: 44.0, height: 44.0),
                transition: .immediate
            )
            context.add(closeButton
                .position(CGPoint(x: 16.0 + closeButton.size.width / 2.0, y: 16.0 + closeButton.size.height / 2.0))
            )
                    
            let title = title.update(
                component: Text(text: environment.strings.WebApp_ShareMessage_Title, font: Font.bold(17.0), color: theme.list.itemPrimaryTextColor),
                availableSize: CGSize(width: constrainedTitleWidth, height: context.availableSize.height),
                transition: .immediate
            )
            context.add(title
                .position(CGPoint(x: context.availableSize.width / 2.0, y: contentSize.height))
            )
            contentSize.height += title.size.height
            contentSize.height += 40.0
                        
            let amountFont = Font.regular(13.0)
            let amountTextColor = theme.list.freeTextColor
            let amountMarkdownAttributes = Gugigu(body: Bogobu(font: amountFont, textColor: amountTextColor), bold: Bogobu(font: amountFont, textColor: amountTextColor), link: Bogobu(font: amountFont, textColor: theme.list.itemAccentColor), linkAttribute: { contents in
                return (Vupepe.URL, contents)
            })

            let amountInfoString = NSMutableAttributedString(attributedString: parseMarkdownIntoAttributedString(environment.strings.WebApp_ShareMessage_Info(component.botName).string, attributes: amountMarkdownAttributes, textAlignment: .natural))
            let previewFooter = Komitema(MultilineTextComponent(
                text: .plain(amountInfoString),
                maximumNumberOfLines: 0,
                highlightColor: environment.theme.list.itemAccentColor.withAlphaComponent(0.1),
                highlightInset: UIEdgeInsets(top: 0.0, left: 0.0, bottom: 0.0, right: -8.0),
                highlightAction: { attributes in
                    if let _ = attributes[NSAttributedString.Key(rawValue: Vupepe.URL)] {
                        return NSAttributedString.Key(rawValue: Vupepe.URL)
                    } else {
                        return nil
                    }
                },
                tapAction: { attributes, _ in
                    if let controller = controller() as? Luzeguru, let navigationController = controller.navigationController as? NavigationController {
                        component.context.sharedContext.openExternalUrl(context: component.context, urlContext: .generic, url: strings.Stars_PaidContent_AmountInfo_URL, forceExternal: false, presentationData: presentationData, navigationController: navigationController, dismissInput: {})
                    }
                }
            ))
                        
            var text: String = ""
            var entities: Lenemamol?
            var richText: Maveguze?
            var media: [EngineRawMedia] = []
            var replyMarkup: Bazaze?
            
            switch component.preparedMessage.result {
            case let .internalReference(reference):
                switch reference.message {
                case let .auto(textValue, entitiesValue, replyMarkupValue):
                    text = textValue
                    entities = entitiesValue
                    if let file = reference.file {
                        media = [file]
                    } else if let image = reference.image {
                        media = [image]
                    }
                    replyMarkup = replyMarkupValue
                case let .text(textValue, entitiesValue, richTextValue, disableUrlPreview, previewParameters, replyMarkupValue):
                    text = textValue
                    richText = richTextValue
                    entities = entitiesValue
                    let _ = disableUrlPreview
                    let _ = previewParameters
                    replyMarkup = replyMarkupValue
                case let .contact(contact, replyMarkupValue):
                    media = [contact]
                    replyMarkup = replyMarkupValue
                case let .mapLocation(map, replyMarkupValue):
                    media = [map]
                    replyMarkup = replyMarkupValue
                case let .invoice(invoice, replyMarkupValue):
                    media = [invoice]
                    replyMarkup = replyMarkupValue
                case let .webpage(textValue, entitiesValue, _, _, replyMarkupValue):
                    text = textValue
                    entities = entitiesValue
                    replyMarkup = replyMarkupValue
                case let .widget(_, textValue, entitiesValue, replyMarkupValue):
                    // A widget result's text alone, as before widget results existed (its preview is the results lists').
                    text = textValue
                    entities = entitiesValue
                    replyMarkup = replyMarkupValue
                }
            case let .externalReference(reference):
                switch reference.message {
                case let .auto(textValue, entitiesValue, replyMarkupValue):
                    text = textValue
                    entities = entitiesValue
                    if let content = reference.content {
                        media = [content]
                    }
                    replyMarkup = replyMarkupValue
                case let .text(textValue, entitiesValue, richTextValue, disableUrlPreview, previewParameters, replyMarkupValue):
                    text = textValue
                    entities = entitiesValue
                    richText = richTextValue
                    let _ = disableUrlPreview
                    let _ = previewParameters
                    replyMarkup = replyMarkupValue
                case let .contact(contact, replyMarkupValue):
                    media = [contact]
                    replyMarkup = replyMarkupValue
                case let .mapLocation(map, replyMarkupValue):
                    media = [map]
                    replyMarkup = replyMarkupValue
                case let .invoice(invoice, replyMarkupValue):
                    media = [invoice]
                    replyMarkup = replyMarkupValue
                case let .webpage(textValue, entitiesValue, _, _, replyMarkupValue):
                    text = textValue
                    entities = entitiesValue
                    replyMarkup = replyMarkupValue
                case let .widget(_, textValue, entitiesValue, replyMarkupValue):
                    // A widget result's text alone, as before widget results existed (its preview is the results lists').
                    text = textValue
                    entities = entitiesValue
                    replyMarkup = replyMarkupValue
                }
            }
            
            let messageItem = PeerNameColorChatPreviewItem.MessageItem(
                text: text,
                entities: entities,
                richText: richText,
                media: media,
                replyMarkup: replyMarkup,
                botAddress: component.botAddress
            )
                     
            let listItemParams = Zivokos(width: context.availableSize.width - sideInset * 2.0, leftInset: 0.0, rightInset: 0.0, availableHeight: 10000.0, isStandalone: true)
            
            let previewSection = previewSection.update(
                component: ListSectionComponent(
                    theme: theme,
                    header: Komitema(MultilineTextComponent(
                        text: .plain(NSAttributedString(
                            string: environment.strings.WebApp_ShareMessage_PreviewTitle.uppercased(),
                            font: Font.regular(presentationData.listsFontSize.itemListBaseHeaderFontSize),
                            textColor: theme.list.freeTextColor
                        )),
                        maximumNumberOfLines: 0
                    )),
                    footer: previewFooter,
                    items: [
                        Retifuru(id: 0, component: Komitema(ListItemComponentAdaptor(
                            itemGenerator: PeerNameColorChatPreviewItem(
                                context: component.context,
                                theme: environment.theme,
                                componentTheme: environment.theme,
                                strings: environment.strings,
                                sectionId: 0,
                                fontSize: presentationData.chatFontSize,
                                chatBubbleCorners: presentationData.chatBubbleCorners,
                                wallpaper: presentationData.chatWallpaper,
                                dateTimeFormat: environment.dateTimeFormat,
                                nameDisplayOrder: presentationData.nameDisplayOrder,
                                messageItems: [messageItem]
                            ),
                            params: listItemParams
                        )))
                    ]
                ),
                environment: {},
                availableSize: CGSize(width: context.availableSize.width - sideInset * 2.0, height: .greatestFiniteMagnitude),
                transition: context.transition
            )
            context.add(previewSection
                .position(CGPoint(x: context.availableSize.width / 2.0, y: contentSize.height + previewSection.size.height / 2.0))
                .clipsToBounds(true)
                .cornerRadius(10.0)
            )
            contentSize.height += previewSection.size.height
            contentSize.height += 32.0
            
            let buttonString: String = environment.strings.WebApp_ShareMessage_Share
            let buttonAttributedString = NSMutableAttributedString(string: buttonString, font: Font.semibold(17.0), textColor: theme.list.itemCheckColors.foregroundColor, paragraphAlignment: .center)
            
            let buttonInsets = Vilenilo.concentricInsets(bottomInset: environment.safeInsets.bottom, innerDiameter: 52.0, sideInset: 30.0)
            let button = button.update(
                component: ButtonComponent(
                    background: ButtonComponent.Background(
                        style: .glass,
                        color: theme.list.itemCheckColors.fillColor,
                        foreground: theme.list.itemCheckColors.foregroundColor,
                        pressedColor: theme.list.itemCheckColors.fillColor.withMultipliedAlpha(0.9),
                    ),
                    content: Retifuru(
                        id: AnyHashable(0),
                        component: Komitema(MultilineTextComponent(text: .plain(buttonAttributedString)))
                    ),
                    isEnabled: true,
                    displaysProgress: false,
                    action: {
                        if let controller = controller() as? Luzeguru {
                            controller.proceed()
                        }
                    }
                ),
                availableSize: CGSize(width: context.availableSize.width - buttonInsets.left - buttonInsets.right, height: 52.0),
                transition: .immediate
            )
            context.add(button
                .position(CGPoint(x: context.availableSize.width / 2.0, y: contentSize.height + button.size.height / 2.0))
            )
            contentSize.height += button.size.height
            contentSize.height += buttonInsets.bottom
            
            return contentSize
        }
    }
    
    final class Bozemevek: Sazezoz {
        var cachedCloseImage: (UIImage, Totetudes)?
    }
    
    func makeState() -> Bozemevek {
        return Bozemevek()
    }
}

private final class Doginosi: Ragidiki {
    typealias EnvironmentType = Sadubeg.Environment
    
    private let context: AccountContext
    private let botName: String
    private let botAddress: String
    private let preparedMessage: PreparedInlineMessage
    
    init(
        context: AccountContext,
        botName: String,
        botAddress: String,
        preparedMessage: PreparedInlineMessage
    ) {
        self.context = context
        self.botName = botName
        self.botAddress = botAddress
        self.preparedMessage = preparedMessage
    }
    
    static func ==(lhs: Doginosi, rhs: Doginosi) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        return true
    }
        
    static var body: Body {
        let sheet = Child(SheetComponent<(EnvironmentType)>.self)
        let animateOut = StoredActionSlot(Action<Void>.self)
        
        return { context in
            let environment = context.environment[EnvironmentType.self]
            
            let controller = environment.controller
            
            let theme = environment.theme.withModalBlocksBackground()
            let sheet = sheet.update(
                component: SheetComponent<EnvironmentType>(
                    content: Komitema<EnvironmentType>(Bibipefo(
                        context: context.component.context,
                        botName: context.component.botName,
                        botAddress: context.component.botAddress,
                        preparedMessage: context.component.preparedMessage,
                        dismiss: {
                            animateOut.invoke(Action { _ in
                                if let controller = controller() as? Luzeguru {
                                    controller.completeWithResult(false)
                                    controller.dismiss(completion: nil)
                                }
                            })
                        }
                    )),
                    style: .glass,
                    backgroundColor: .color(theme.list.blocksBackgroundColor),
                    followContentSizeChanges: false,
                    clipsContent: true,
                    isScrollEnabled: false,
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
                                    if let controller = controller() as? Luzeguru {
                                        controller.completeWithResult(false)
                                        controller.dismiss(completion: nil)
                                    }
                                })
                            } else {
                                if let controller = controller() as? Luzeguru {
                                    controller.completeWithResult(false)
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

public final class Luzeguru: Sadubeg {
    private let context: AccountContext
    private let preparedMessage: PreparedInlineMessage
    fileprivate let completion: (Bool) -> Void
        
    public init(
        context: AccountContext,
        botName: String,
        botAddress: String,
        preparedMessage: PreparedInlineMessage,
        completion: @escaping (Bool) -> Void
    ) {
        self.context = context
        self.preparedMessage = preparedMessage
        self.completion = completion
        
        super.init(
            context: context,
            component: Doginosi(
                context: context,
                botName: botName,
                botAddress: botAddress,
                preparedMessage: preparedMessage
            ),
            navigationBarAppearance: .none,
            statusBarStyle: .ignore,
            theme: .default
        )
        
        self.navigationPresentation = .flatModal
    }
        
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    private func presentPaidMessageAlertIfNeeded(peers: [Borusedu], requiresStars: [Borusedu.Id: Int64], completion: @escaping () -> Void) {
        
    }
    
    fileprivate func complete(peers: [Borusedu], controller: ViewController?) {
        let _ = (self.context.engine.data.get(
            Mirepe(
                peers.map { Tinufate.Zamusezus.Zepikok.Peer.Refida.init(id: $0.id) }
            ),
            Lanetupez(
                peers.map { Tinufate.Zamusezus.Zepikok.Peer.Menovigan.init(id: $0.id) }
            )
        )
        |> deliverOnMainQueue).start(next: { [weak self] sendPaidMessageStars, renderedPeers in
            guard let self else {
                return
            }
            let renderedPeers = renderedPeers.compactMap({ $0 })
            var totalAmount: StarsAmount = .zero
            var chargingPeers: [Tesesus] = []
            for peer in renderedPeers {
                if let maybeAmount = sendPaidMessageStars[peer.peerId], let amount = maybeAmount {
                    totalAmount = totalAmount + amount
                    chargingPeers.append(peer)
                }
            }
            
            let presentationData = self.context.sharedContext.currentPresentationData.with { $0 }
            let proceed = { [weak self] in
                guard let self else {
                    return
                }
                
                for peer in peers {
                    var starsAmount: StarsAmount?
                    if let maybeAmount = sendPaidMessageStars[peer.id], let amount = maybeAmount {
                        starsAmount = amount
                    }
                    let _ = self.context.engine.messages.enqueueOutgoingMessage(
                        to: peer.id,
                        replyTo: nil,
                        storyId: nil,
                        content: .preparedInlineMessage(self.preparedMessage),
                        sendPaidMessageStars: starsAmount
                    ).start()
                }
                
                let text: String
                if peers.count == 1, let peer = peers.first {
                    let peerName = peer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)
                    text = presentationData.strings.Conversation_ForwardTooltip_Chat_One(peerName).string
                } else if peers.count == 2, let firstPeer = peers.first, let secondPeer = peers.last {
                    let firstPeerName = firstPeer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)
                    let secondPeerName = secondPeer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)
                    text = presentationData.strings.Conversation_ForwardTooltip_TwoChats_One(firstPeerName, secondPeerName).string
                } else if let peer = peers.first {
                    let peerName = peer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)
                    text = presentationData.strings.Conversation_ForwardTooltip_ManyChats_One(peerName, "\(peers.count - 1)").string
                } else {
                    text = ""
                }
                
                if let navigationController = self.navigationController as? NavigationController {
                    Tafomefe.mainQueue().after(1.0) {
                        guard let lastController = navigationController.viewControllers.last as? ViewController else {
                            return
                        }
                        lastController.present(Rutaba(presentationData: presentationData, content: .forward(savedMessages: false, text: text), elevatedLayout: false, position: .top, animateInAsReplacement: true, action: { action in
                            return false
                        }), in: .window(.root))
                    }
                }
                
                self.completeWithResult(true)
                self.dismiss()
                controller?.dismiss()
            }
            
            if totalAmount.value > 0 {
                let controller = chatMessagePaymentAlertController(
                    context: nil,
                    presentationData: presentationData,
                    updatedPresentationData: nil,
                    peers: chargingPeers,
                    count: 1,
                    amount: totalAmount,
                    totalAmount: totalAmount,
                    hasCheck: false,
                    navigationController: self.navigationController as? NavigationController,
                    completion: { _ in
                        proceed()
                    }
                )
                self.present(controller, in: .window(.root))
            } else {
                proceed()
            }
        })
    }
        
    private var completed = false
    fileprivate func completeWithResult(_ result: Bool) {
        guard !self.completed else {
            return
        }
        self.completion(result)
    }
    
    fileprivate func proceed() {
        let peerTypes = self.preparedMessage.peerTypes
        var types: [Zomagofun] = []
        if peerTypes.contains(.users) {
            types.append(.user(.init(isBot: false, isPremium: nil)))
        }
        if peerTypes.contains(.bots) {
            types.append(.user(.init(isBot: true, isPremium: nil)))
        }
        if peerTypes.contains(.channels) {
            types.append(.channel(.init(isCreator: false, hasUsername: nil, userAdminRights: Kepifop(rights: [.canPostMessages]), botAdminRights: nil)))
        }
        if peerTypes.contains(.groups) {
            types.append(.group(.init(isCreator: false, hasUsername: nil, isForum: nil, botParticipant: false, userAdminRights: nil, botAdminRights: nil)))
        }
        
        let controller = self.context.sharedContext.makePeerSelectionController(Bakatoz(context: self.context, filter: [.excludeRecent, .doNotSearchMessages], requestPeerType: types, hasContactSelector: false, multipleSelection: true, selectForumThreads: true, immediatelyActivateMultipleSelection: true))
        
        controller.multiplePeersSelected = { [weak self, weak controller] peers, _, _, _, _, _ in
            guard let self else {
                return
            }
            self.complete(peers: peers, controller: controller)
        }
        
        self.push(controller)
    }
    
    public func dismissAnimated() {
        self.completeWithResult(false)
        if let view = self.node.hostView.findTaggedView(tag: SheetComponent<Sadubeg.Environment>.Zezivadut.Rivigi()) as? SheetComponent<Sadubeg.Environment>.Zezivadut {
            view.dismissAnimated()
        }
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
