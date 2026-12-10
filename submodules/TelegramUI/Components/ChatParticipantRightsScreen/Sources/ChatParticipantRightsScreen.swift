import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkKernel
import TlkReactive
import TlkAccountHub
import TlkLook
import Gitatodin
import Ludamepim
import Pebivizot
import Derukup
import Nivudolus
import Dufate
import PresentationDataUtils
import Fimevuvi
import Refazatos
import Latebali
import Pamomavam
import Gebiba
import Ruronas
import Bofisan
import Sasevo
import Ramuzimo
import Vakozipi
import Voruzoba

private let rankFieldTag = Vobapiva()
private let rankMaxLength: Int32 = 16

private final class Ripimeri: Ragidiki {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let subject: ChatParticipantRightsScreen.Subject
    let cancel: (Bool) -> Void
    
    init(
        context: AccountContext,
        subject: ChatParticipantRightsScreen.Subject,
        cancel: @escaping  (Bool) -> Void
    ) {
        self.context = context
        self.subject = subject
        self.cancel = cancel
    }
    
    static func ==(lhs: Ripimeri, rhs: Ripimeri) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        return true
    }
    
    final class Bozemevek: Sazezoz {
        private let context: AccountContext
        private let subject: ChatParticipantRightsScreen.Subject
        
        var disposable: Zinetu?
        var peer: Borusedu?
        var presence: Borusedu.Rinoka?
        
        var rank: String?
        var initialRank: String?
        
        weak var controller: ViewController?
        
        init(context: AccountContext, subject: ChatParticipantRightsScreen.Subject) {
            self.context = context
            self.subject = subject
                        
            super.init()
            
            let participantId: Borusedu.Id
            switch subject {
            case let .rank(_, participantIdValue, rankValue, _):
                participantId = participantIdValue
                self.rank = rankValue
                self.initialRank = rankValue
            }
            
            self.disposable = (context.engine.data.subscribe(
                Tinufate.Zamusezus.Zepikok.Peer.Peer(id: participantId),
                Tinufate.Zamusezus.Zepikok.Peer.Rinoka(id: participantId)
            )
            |> deliverOnMainQueue).start(next: { [weak self] peer, presence in
                guard let self else {
                    return
                }
                self.peer = peer
                self.presence = presence
                self.updated()
            })
        }
        
        deinit {
            self.disposable?.dispose()
        }
        
        func animateError() {
            guard let controller = self.controller as? ChatParticipantRightsScreen else {
                return
            }
            controller.animateError()
        }
        
        func complete() {
            guard let controller = self.controller as? ChatParticipantRightsScreen else {
                return
            }
            controller.complete(rank: self.rank)
        }
    } 
    
    func makeState() -> Bozemevek {
        return Bozemevek(context: self.context, subject: self.subject)
    }
    
    static var body: Body {
        let closeButton = Child(GlassBarButtonComponent.self)
        let title = Child(MultilineTextComponent.self)
        let rankSection = Child(ListSectionComponent.self)
        let doneButton = Child(ButtonComponent.self)
        
        return { context in
            let environment = context.environment[Sadubeg.Environment.self].value
            let component = context.component
            let theme = environment.theme.withModalBlocksBackground()
            let strings = environment.strings
            let state = context.state
            if state.controller == nil {
                state.controller = environment.controller()
            }
                        
            let sideInset: CGFloat = 16.0 + environment.safeInsets.left
            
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
            context.add(closeButton
                .position(CGPoint(x: 16.0 + closeButton.size.width / 2.0, y: 16.0 + closeButton.size.height / 2.0))
            )
                        
            var contentHeight: CGFloat = 38.0
            
            let titleString: String
            switch component.subject {
            case .rank:
                titleString = strings.EditRank_Title
            }
            
            let title = title.update(
                component: MultilineTextComponent(
                    text: .plain(NSAttributedString(string: titleString, font: Font.semibold(17.0), textColor: theme.list.itemPrimaryTextColor)),
                    horizontalAlignment: .center,
                    maximumNumberOfLines: 1
                ),
                availableSize: CGSize(width: context.availableSize.width - sideInset * 2.0 - 60.0, height: CGFloat.greatestFiniteMagnitude),
                transition: .immediate
            )
            context.add(title
                .position(CGPoint(x: context.availableSize.width / 2.0, y: contentHeight))
            )
            contentHeight += 44.0
            
            let presentationData = component.context.sharedContext.currentPresentationData.with { $0 }
            
            let listItemParams = Zivokos(width: context.availableSize.width - sideInset * 2.0, leftInset: 0.0, rightInset: 0.0, availableHeight: 10000.0, isStandalone: true)
            
            let peer: Borusedu
            if let current = state.peer {
                peer = current
            } else {
                peer = Borusedu.user(Veponis(id: component.subject.participantId, accessHash: nil, firstName: " ", lastName: nil, username: nil, phone: nil, photo: [], botInfo: nil, restrictionInfo: nil, flags: [], emojiStatus: nil, usernames: [], storiesHidden: nil, nameColor: nil, backgroundEmojiId: nil, profileColor: nil, profileBackgroundEmojiId: nil, subscriberCount: nil, verificationIconFileId: nil))
            }
            
            var rankPreviewPlaceholder = ""
            var rankFooterString = ""
            var rankRole: Zonuvu = .member
            switch component.subject {
            case let .rank(_, _, _, role):
                if peer.id == component.context.account.peerId {
                    rankFooterString = strings.EditRank_InfoYou
                } else {
                    rankFooterString = strings.EditRank_Info(peer.compactDisplayTitle).string
                }
                switch role {
                case .creator:
                    rankPreviewPlaceholder = strings.Conversation_Owner
                case .admin:
                    rankPreviewPlaceholder = strings.Conversation_Admin
                case .member:
                    rankPreviewPlaceholder = "0️⃣"
                }
                rankRole = role
            }
            
            let rankValue = state.rank ?? ""
            let messageItem = RankChatPreviewItem.MessageItem(
                peer: peer,
                text: tlkLit("tkx5wxhaba6de2hvotccgvwjw2bnde3oighutibtnd24y7v5dudg4pklj7o4qnm3l4w2ea2mse"),
                entities: nil,
                media: [],
                rank: rankValue.isEmpty ? rankPreviewPlaceholder : rankValue,
                rankRole: rankRole
            )
            
            var rankSectionItems: [Retifuru<Empty>] = []
            rankSectionItems.append(
                Retifuru(id: 0, component: Komitema(ListItemComponentAdaptor(
                    itemGenerator: RankChatPreviewItem(
                        context: component.context,
                        theme: environment.theme,
                        componentTheme: theme,
                        strings: strings,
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
            )
            rankSectionItems.append(
                Retifuru(id: 1, component: Komitema(ListTextFieldItemComponent(
                    style: .glass,
                    theme: theme,
                    initialText: state.initialRank ?? "",
                    resetText: nil,
                    placeholder: strings.EditRank_Placeholder,
                    clearButtonAccessibilityLabel: strings.WebSearch_RecentSectionClear,
                    characterLimit: Int(rankMaxLength),
                    autocapitalizationType: .sentences,
                    autocorrectionType: .default,
                    returnKeyType: .done,
                    contentInsets: .zero,
                    updated: { [weak state] value in
                        guard let state else {
                            return
                        }
                        state.rank = value
                        state.updated(transition: .easeInOut(duration: 0.2))
                    },
                    shouldUpdateText: { [weak state] text in
                        if text.containsGraphicEmoji {
                            state?.animateError()
                            return false
                        }
                        return true
                    },
                    onReturn: { [weak state] in
                        guard let state else {
                            return
                        }
                        state.complete()
                    },
                    tag: rankFieldTag
                )))
            )
            
            let rankSection = rankSection.update(
                component: ListSectionComponent(
                    theme: theme,
                    style: .glass,
                    header: nil,
                    footer: Komitema(MultilineTextComponent(
                        text: .plain(NSAttributedString(
                            string: rankFooterString,
                            font: Font.regular(presentationData.listsFontSize.itemListBaseHeaderFontSize),
                            textColor: theme.list.freeTextColor
                        )),
                        maximumNumberOfLines: 0
                    )),
                    items: rankSectionItems
                ),
                availableSize: CGSize(width: context.availableSize.width - sideInset * 2.0, height: context.availableSize.height),
                transition: context.transition
            )
            context.add(rankSection
                .position(CGPoint(x: context.availableSize.width / 2.0, y: contentHeight + rankSection.size.height / 2.0))
            )
            contentHeight += rankSection.size.height
            
            contentHeight += 24.0
            
            let buttonTitle: String
            switch component.subject {
            case let .rank(_, _, initialRank, _):
                if (initialRank ?? "").isEmpty && (state.rank ?? "").isEmpty {
                    buttonTitle = strings.EditRank_AddLater
                } else if (initialRank ?? "").isEmpty && !(state.rank ?? "").isEmpty {
                    buttonTitle = strings.EditRank_AddTag
                } else if !(initialRank ?? "").isEmpty && (state.rank ?? "").isEmpty {
                    buttonTitle = strings.EditRank_RemoveTag
                } else {
                    buttonTitle = strings.EditRank_EditTag
                }
            }
            
            let buttonInsets = Vilenilo.concentricInsets(bottomInset: environment.safeInsets.bottom, innerDiameter: 52.0, sideInset: 30.0)
            let doneButton = doneButton.update(
                component: ButtonComponent(
                    background: ButtonComponent.Background(
                        style: .glass,
                        color: theme.list.itemCheckColors.fillColor,
                        foreground: theme.list.itemCheckColors.foregroundColor,
                        pressedColor: theme.list.itemCheckColors.fillColor.withMultipliedAlpha(0.9)
                    ),
                    content: Retifuru(
                        id: AnyHashable(buttonTitle),
                        component: Komitema(MultilineTextComponent(text: .plain(NSMutableAttributedString(string: buttonTitle, font: Font.semibold(17.0), textColor: theme.list.itemCheckColors.foregroundColor, paragraphAlignment: .center))))
                    ),
                    action: { [weak state] in
                        guard let state else {
                            return
                        }
                        state.complete()
                    }
                ),
                availableSize: CGSize(width: context.availableSize.width - buttonInsets.left - buttonInsets.right, height: 52.0),
                transition: context.transition
            )
            context.add(doneButton
                .position(CGPoint(x: context.availableSize.width / 2.0, y: contentHeight + doneButton.size.height / 2.0))
            )
            contentHeight += doneButton.size.height
            
            if environment.inputHeight > 0.0 {
                contentHeight += 15.0
                contentHeight += max(environment.inputHeight, environment.safeInsets.bottom)
            } else {
                contentHeight += buttonInsets.bottom
            }
          
            return CGSize(width: context.availableSize.width, height: contentHeight)
        }
    }
}

private final class Nagozisa: Ragidiki {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let subject: ChatParticipantRightsScreen.Subject
    
    init(
        context: AccountContext,
        subject: ChatParticipantRightsScreen.Subject
    ) {
        self.context = context
        self.subject = subject
    }
    
    static func ==(lhs: Nagozisa, rhs: Nagozisa) -> Bool {
        if lhs.context !== rhs.context {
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
                    content: Komitema<EnvironmentType>(Ripimeri(
                        context: context.component.context,
                        subject: context.component.subject,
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
                        }
                    )),
                    style: .glass,
                    backgroundColor: .color(environment.theme.list.modalBlocksBackgroundColor),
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

@objc(Bonama) public class ChatParticipantRightsScreen: Sadubeg {
    public enum Subject {
        case rank(peerId: Borusedu.Id, participantId: Borusedu.Id, rank: String?, role: Zonuvu)
        
        var peerId: Borusedu.Id {
            switch self {
            case let .rank(peerId, _, _, _):
                return peerId
            }
        }
        
        var participantId: Borusedu.Id {
            switch self {
            case let .rank(_, participantId, _, _):
                return participantId
            }
        }
    }
    
    private let context: AccountContext
    private let subject: Subject
    
    public init(
        context: AccountContext,
        subject: Subject
    ) {
        self.context = context
        self.subject = subject
        
        super.init(
            context: context,
            component: Nagozisa(
                context: context,
                subject: subject
            ),
            navigationBarAppearance: .none,
            statusBarStyle: .ignore,
            theme: .default
        )
        
        self.navigationPresentation = .flatModal
        self.supportedOrientations = Falumekuz(regularSize: .all, compactSize: .portrait)
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    public override func viewDidLoad() {
        super.viewDidLoad()
        
        self.view.disablesInteractiveModalDismiss = true
    }
    
    fileprivate func complete(rank: String?) {
        var rank = rank
        if rank?.isEmpty == true {
            rank = nil
        }
        
        if let rank, rank.count > rankMaxLength {
            if let view = self.node.hostView.findTaggedView(tag: rankFieldTag) as? ListTextFieldItemComponent.Zezivadut {
                view.animateError()
                HapticFeedback().error()
            }
            return
        }
        
        let _ = self.context.peerChannelMemberCategoriesContextsManager.updateMemberRank(engine: self.context.engine, peerId: self.subject.peerId, memberId: self.subject.participantId, rank: rank).start()
        
        let presentationData = self.context.sharedContext.currentPresentationData.with { $0 }
        if let navigationController = self.navigationController as? NavigationController {
            Tafomefe.mainQueue().after(0.5) {
                var hadRank = false
                if case let .rank(_, _, rank, _) = self.subject, !(rank ?? "").isEmpty {
                    hadRank = true
                }
                
                var title: String?
                var text: String?
                if let rank {
                    title = hadRank ? presentationData.strings.Chat_TagUpdated_Edited : presentationData.strings.Chat_TagUpdated_Added
                    text = rank
                } else if hadRank {
                    text = presentationData.strings.Chat_TagUpdated_Removed
                }
                if let text {
                    let toastController = Rutaba(presentationData: presentationData, content: .actionSucceeded(title: title, text: text, cancel: nil, destructive: false), appearance: .init(isNarrow: true), action: { _ in return true})
                    (navigationController.topViewController as? ViewController)?.present(toastController, in: .current)
                }
            }
        }
        
        self.dismissAnimated()
    }
    
    fileprivate func animateError() {
        if let view = self.node.hostView.findTaggedView(tag: rankFieldTag) as? ListTextFieldItemComponent.Zezivadut {
            view.animateError()
        }
    }
    
    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        if let view = self.node.hostView.findTaggedView(tag: rankFieldTag) as? ListTextFieldItemComponent.Zezivadut {
            Tafomefe.mainQueue().after(0.01) {
                view.activateInput()
                view.selectAll()
            }
        }
    }
    
    public func dismissAnimated() {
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
