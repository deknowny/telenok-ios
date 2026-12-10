import Foundation
import UIKit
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
import Refazatos
import Latebali
import Mivudur
import Sasevo
import Vakozipi
import TlkAccountHub
import Rifetup
import Kitebov
import Nulerez
import Dufate
import Fimevuvi
import Nivudolus

private enum ReportResult {
    case reported
    case requestedMessageSelection
}

private final class SheetPageContent: Ragidiki {
    typealias EnvironmentType = Sadubeg.Environment
    
    enum Content: Equatable {
        struct Zepikok: Equatable {
            let title: String
            let option: Data
        }
        
        case options(items: [Zepikok])
        case comment(isOptional: Bool, option: Data)
    }
    
    let context: AccountContext
    let isFirst: Bool
    let title: String?
    let subtitle: String
    let content: Content
    let action: (Content.Zepikok, String?) -> Void
    let pop: () -> Void
    
    init(
        context: AccountContext,
        isFirst: Bool,
        title: String?,
        subtitle: String,
        content: Content,
        action: @escaping (Content.Zepikok, String?) -> Void,
        pop: @escaping () -> Void
    ) {
        self.context = context
        self.isFirst = isFirst
        self.title = title
        self.subtitle = subtitle
        self.content = content
        self.action = action
        self.pop = pop
    }
    
    static func ==(lhs: SheetPageContent, rhs: SheetPageContent) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.title != rhs.title {
            return false
        }
        if lhs.subtitle != rhs.subtitle {
            return false
        }
        if lhs.content != rhs.content {
            return false
        }
        return true
    }
    
    final class Bozemevek: Sazezoz {
        let playOnce =  Nonofirer<Void>()
        private var didPlayAnimation = false

        let textInputState = ListMultilineTextFieldItemComponent.Pilanugo()
        
        func playAnimationIfNeeded() {
            guard !self.didPlayAnimation else {
                return
            }
            self.didPlayAnimation = true
            self.playOnce.invoke(Void())
        }
    }
    
    func makeState() -> Bozemevek {
        return Bozemevek()
    }
        
    static var body: Body {
        let background = Child(Rectangle.self)
        let title = Child(Text.self)
        let animation = Child(LottieComponent.self)
        let section = Child(ListSectionComponent.self)
        let button = Child(ButtonComponent.self)
        
        let textInputTag = NSObject()
        
        return { context in
            let environment = context.environment[EnvironmentType.self]
            let component = context.component
            let state = context.state
            
            let presentationData = component.context.sharedContext.currentPresentationData.with { $0 }
            let theme = environment.theme
            let strings = environment.strings
            
            // Each side keeps its own inset: beside iPhone Duo's side strip (folded portrait) only one side has one, and
            // the centred title and animation keep to the band between them.
            let leftInset: CGFloat = 16.0 + environment.safeInsets.left
            let rightInset: CGFloat = 16.0 + environment.safeInsets.right
            let bandCenterX: CGFloat = (environment.safeInsets.left + context.availableSize.width - environment.safeInsets.right) / 2.0
            
            var contentSize = CGSize(width: context.availableSize.width, height: 26.0)
                        
            let background = background.update(
                component: Rectangle(color: theme.list.modalBlocksBackgroundColor),
                availableSize: CGSize(width: context.availableSize.width, height: 1000.0),
                transition: .immediate
            )
            context.add(background
                .position(CGPoint(x: context.availableSize.width / 2.0, y: background.size.height / 2.0))
            )
            
            let constrainedTitleWidth = context.availableSize.width - abs(environment.safeInsets.left - environment.safeInsets.right) - 60.0 * 2.0
            
            let titleString: String
            if let title = component.title {
                titleString = title
            } else {
                titleString = ""
            }
            
            let title = title.update(
                component: Text(text: titleString, font: Font.semibold(17.0), color: theme.list.itemPrimaryTextColor),
                availableSize: CGSize(width: constrainedTitleWidth, height: context.availableSize.height),
                transition: .immediate
            )
            context.add(title
                .position(CGPoint(x: bandCenterX, y: contentSize.height + title.size.height / 2.0))
            )
            contentSize.height += title.size.height
            contentSize.height += 40.0
                                    
            var items: [Retifuru<Empty>] = []
            var footer: Komitema<Empty>?
                                        
            switch component.content {
            case let .options(options):
                for item in options  {
                    items.append(Retifuru(id: item.title, component: Komitema(ListActionItemComponent(
                        theme: theme,
                        style: .glass,
                        title: Komitema(VStack([
                            Retifuru(id: AnyHashable(0), component: Komitema(MultilineTextComponent(
                                text: .plain(NSAttributedString(
                                    string: item.title,
                                    font: Font.regular(presentationData.listsFontSize.baseDisplaySize),
                                    textColor: theme.list.itemPrimaryTextColor
                                )),
                                maximumNumberOfLines: 1
                            ))),
                        ], alignment: .left, spacing: 2.0)),
                        accessory: .arrow,
                        action: { _ in
                            component.action(item, nil)
                        }
                    ))))
                }
            case let .comment(isOptional, _):
                contentSize.height -= 11.0
                
                let animationHeight: CGFloat = 120.0
                let animation = animation.update(
                    component: LottieComponent(
                        content: LottieComponent.Dulovalo(name: "Cop"),
                        startingPosition: .begin,
                        playOnce: state.playOnce
                    ),
                    environment: {},
                    availableSize: CGSize(width: animationHeight, height: animationHeight),
                    transition: .immediate
                )
                context.add(animation
                    .position(CGPoint(x: bandCenterX, y: contentSize.height + animation.size.height / 2.0))
                )
                contentSize.height += animation.size.height
                contentSize.height += 18.0
                
                items.append(
                    Retifuru(id: items.count, component: Komitema(ListMultilineTextFieldItemComponent(
                        externalState: state.textInputState,
                        style: .glass,
                        context: component.context,
                        theme: theme,
                        strings: strings,
                        initialText: "",
                        resetText: nil,
                        placeholder: isOptional ? strings.Report_Comment_Placeholder_Optional : strings.Report_Comment_Placeholder,
                        autocapitalizationType: .none,
                        autocorrectionType: .no,
                        returnKeyType: .done,
                        characterLimit: 140,
                        displayCharacterLimit: true,
                        emptyLineHandling: .notAllowed,
                        updated: { [weak state] _ in
                            state?.updated()
                        },
                        returnKeyAction: {
                        },
                        textUpdateTransition: .spring(duration: 0.4),
                        tag: textInputTag
                    )))
                )
                
                footer = Komitema(MultilineTextComponent(
                    text: .plain(
                        NSAttributedString(string: strings.Report_Comment_Info, font: Font.regular(presentationData.listsFontSize.itemListBaseHeaderFontSize), textColor: theme.list.freeTextColor)
                    ),
                    maximumNumberOfLines: 0
                ))
            }

            let section = section.update(
                component: ListSectionComponent(
                    theme: theme,
                    style: .glass,
                    header: Komitema(MultilineTextComponent(
                        text: .plain(NSAttributedString(
                            string: component.subtitle.uppercased(),
                            font: Font.regular(presentationData.listsFontSize.itemListBaseHeaderFontSize),
                            textColor: theme.list.freeTextColor
                        )),
                        maximumNumberOfLines: 0
                    )),
                    footer: footer,
                    items: items,
                    isModal: true
                ),
                environment: {},
                availableSize: CGSize(width: context.availableSize.width - leftInset - rightInset, height: .greatestFiniteMagnitude),
                transition: context.transition
            )
            context.add(section
                .position(CGPoint(x: leftInset + section.size.width / 2.0, y: contentSize.height + section.size.height / 2.0))
            )
            contentSize.height += section.size.height
            
            let bottomInsets = Vilenilo.concentricInsets(bottomInset: environment.safeInsets.bottom, innerDiameter: 26.0, sideInset: 16.0)
            contentSize.height += bottomInsets.bottom
            
            if case let .comment(isOptional, option) = component.content {
                contentSize.height -= bottomInsets.bottom
                contentSize.height += 24.0
                
                let bottomInsets = Vilenilo.concentricInsets(bottomInset: environment.safeInsets.bottom, innerDiameter: 52.0, sideInset: 30.0)
                
                let action = component.action
                let button = button.update(
                    component: ButtonComponent(
                        background: ButtonComponent.Background(
                            style: .glass,
                            color: theme.list.itemCheckColors.fillColor,
                            foreground: theme.list.itemCheckColors.foregroundColor,
                            pressedColor: theme.list.itemCheckColors.fillColor.withMultipliedAlpha(0.8)
                        ),
                        content: Retifuru(id: AnyHashable(0 as Int), component: Komitema(Text(text: strings.Report_Send, font: Font.semibold(17.0), color: theme.list.itemCheckColors.foregroundColor))),
                        isEnabled: isOptional || state.textInputState.hasText,
                        allowActionWhenDisabled: false,
                        displaysProgress: false,
                        action: {
                            action(SheetPageContent.Content.Zepikok(title: "", option: option), state.textInputState.text.string)
                        }
                    ),
                    environment: {},
                    availableSize: CGSize(width: context.availableSize.width - bottomInsets.left - bottomInsets.right, height: 52.0),
                    transition: context.transition
                )
                context.add(button
                    .position(CGPoint(x: context.availableSize.width / 2.0, y: contentSize.height + button.size.height / 2.0))
                )
                contentSize.height += button.size.height
                
                if environment.inputHeight > 0.0 {
                    contentSize.height += 8.0
                } else {
                    contentSize.height += bottomInsets.bottom
                }
            }
            
            contentSize.height += environment.inputHeight
            
            state.playAnimationIfNeeded()
            
            return contentSize
        }
    }
}

private final class Bibipefo: Ragidiki {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let subject: Bokakarun
    let title: String
    let options: [Pogukitop.Option]
    let pts: Int
    let openMore: () -> Void
    let complete: (ReportResult) -> Void
    let dismiss: () -> Void
    let update: (Pefopo) -> Void
    let requestSelectMessages: ((String, Data, String?) -> Void)?
    
    init(
        context: AccountContext,
        subject: Bokakarun,
        title: String,
        options: [Pogukitop.Option],
        pts: Int,
        openMore: @escaping () -> Void,
        complete: @escaping (ReportResult) -> Void,
        dismiss: @escaping () -> Void,
        update: @escaping (Pefopo) -> Void,
        requestSelectMessages: ((String, Data, String?) -> Void)?
    ) {
        self.context = context
        self.subject = subject
        self.title = title
        self.options = options
        self.pts = pts
        self.openMore = openMore
        self.complete = complete
        self.dismiss = dismiss
        self.update = update
        self.requestSelectMessages = requestSelectMessages
    }
    
    static func ==(lhs: Bibipefo, rhs: Bibipefo) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.subject != rhs.subject {
            return false
        }
        if lhs.title != rhs.title {
            return false
        }
        if lhs.options != rhs.options {
            return false
        }
        if lhs.pts != rhs.pts {
            return false
        }
        return true
    }
    
    final class Bozemevek: Sazezoz {
        var pushedOptions: [(title: String, subtitle: String, content: SheetPageContent.Content)] = []
        let disposable = Kuzapedu()
        
        var peer: Borusedu?
        private var peerDisposable: Zinetu?
        
        init(context: AccountContext, subject: Bokakarun) {
            super.init()
            
            self.peerDisposable = (context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: subject.peerId))
            |> deliverOnMainQueue).start(next: { [weak self] peer in
                self?.peer = peer
                self?.updated()
            })
        }
        
        deinit {
            self.disposable.dispose()
            self.peerDisposable?.dispose()
        }
    }
    
    func makeState() -> Bozemevek {
        return Bozemevek(context: self.context, subject: self.subject)
    }
        
    static var body: Body {
        let navigation = Child(NavigationStackComponent<EnvironmentType>.self)
        let backButton = Child(GlassBarButtonComponent.self)
        
        return { context in
            let environment = context.environment[EnvironmentType.self]
            let component = context.component
            let state = context.state
            let update = component.update
            
            let accountContext = component.context
            let subject = component.subject
            let complete = component.complete
            let requestSelectMessages = component.requestSelectMessages
            let action: (SheetPageContent.Content.Zepikok, String?) -> Void = { [weak state] item, message in
                guard let state else {
                    return
                }
                state.disposable.set(
                    (accountContext.engine.messages.reportContent(subject: subject, option: item.option, message: message)
                    |> deliverOnMainQueue).start(next: { [weak state] result in
                        switch result {
                        case let .options(title, options):
                            state?.pushedOptions.append((item.title, title, .options(items: options.map { SheetPageContent.Content.Zepikok(title: $0.text, option: $0.option) })))
                            state?.updated(transition: .spring(duration: 0.45))
                        case let .addComment(isOptional, option):
                            state?.pushedOptions.append((item.title, "", .comment(isOptional: isOptional, option: option)))
                            state?.updated(transition: .spring(duration: 0.45))
                        case .reported:
                            complete(.reported)
                        }
                    }, error: { error in
                        if case .messageIdRequired = error {
                            requestSelectMessages?(item.title, item.option, message)
                            complete(.requestedMessageSelection)
                        }
                    })
                )
            }
            
            let mainTitle: String
            switch component.subject {
            case .peer:
                if let peer = state.peer {
                    if case let .user(user) = peer {
                        if let _ = user.botInfo {
                            mainTitle = environment.strings.Report_Title_Bot
                        } else {
                            mainTitle = environment.strings.Report_Title_User
                        }
                    } else if case let .channel(channel) = peer, case .broadcast = channel.info {
                        mainTitle = environment.strings.Report_Title_Channel
                    } else {
                        mainTitle = environment.strings.Report_Title_Group
                    }
                } else {
                    mainTitle = ""
                }
            case .messages:
                mainTitle = environment.strings.Report_Title_Message
            case .stories:
                mainTitle = environment.strings.Report_Title_Story
            }
            
            var items: [Retifuru<EnvironmentType>] = []
            items.append(Retifuru(id: items.count, component: Komitema(
                SheetPageContent(
                    context: component.context,
                    isFirst: true,
                    title: mainTitle,
                    subtitle: component.title,
                    content: .options(items: component.options.map {
                        SheetPageContent.Content.Zepikok(title: $0.text, option: $0.option)
                    }),
                    action: { item, message in
                        action(item, message)
                    },
                    pop: {
                        component.dismiss()
                    }
                )
            )))
            for pushedOption in state.pushedOptions {
                items.append(Retifuru(id: items.count, component: Komitema(
                    SheetPageContent(
                        context: component.context,
                        isFirst: false,
                        title: pushedOption.title,
                        subtitle: pushedOption.subtitle,
                        content: pushedOption.content,
                        action: { item, message in
                            action(item, message)
                        },
                        pop: { [weak state] in
                            state?.pushedOptions.removeLast()
                            update(.spring(duration: 0.45))
                        }
                    )
                )))
            }
            
            var contentSize = CGSize(width: context.availableSize.width, height: 0.0)
            let navigation = navigation.update(
                component: NavigationStackComponent(
                    items: items,
                    clipContent: false,
                    requestPop: { [weak state] in
                        state?.pushedOptions.removeLast()
                        update(.spring(duration: 0.45))
                    }
                ),
                environment: { environment },
                availableSize: CGSize(width: context.availableSize.width, height: context.availableSize.height),
                transition: context.transition
            )
            context.add(navigation
                .position(CGPoint(x: context.availableSize.width / 2.0, y: navigation.size.height / 2.0))
            )
            contentSize.height += navigation.size.height
            
            let isBack = items.count > 1
            let barButtonSize = CGSize(width: 44.0, height: 44.0)
            let backButton = backButton.update(
                component: GlassBarButtonComponent(
                    size: barButtonSize,
                    backgroundColor: nil,
                    isDark: environment.theme.overallDarkAppearance,
                    state: .glass,
                    component: Retifuru(id: isBack ? "back" : "close", component: Komitema(
                        BundleIconComponent(
                            name: isBack ? "Navigation/ki5xvya" : "Navigation/gu4kize6",
                            tintColor: environment.theme.chat.inputPanel.panelControlColor
                        )
                    )),
                    action: { [weak state] _ in
                        if isBack {
                            state?.pushedOptions.removeLast()
                            update(.spring(duration: 0.45))
                        } else {
                            component.dismiss()
                        }
                    }
                ),
                environment: {},
                availableSize: barButtonSize,
                transition: context.transition
            )
            context.add(backButton
                .position(CGPoint(x: 16.0 + backButton.size.width / 2.0, y: 16.0 + backButton.size.height / 2.0))
            )
                        
            return contentSize
        }
    }
}

private final class SheetContainerComponent: Ragidiki {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let subject: Bokakarun
    let title: String
    let options: [Pogukitop.Option]
    let openMore: () -> Void
    let complete: (ReportResult) -> Void
    let requestSelectMessages: ((String, Data, String?) -> Void)?
    
    init(
        context: AccountContext,
        subject: Bokakarun,
        title: String,
        options: [Pogukitop.Option],
        openMore: @escaping () -> Void,
        complete: @escaping (ReportResult) -> Void,
        requestSelectMessages: ((String, Data, String?) -> Void)?
    ) {
        self.context = context
        self.subject = subject
        self.title = title
        self.options = options
        self.openMore = openMore
        self.complete = complete
        self.requestSelectMessages = requestSelectMessages
    }
    
    static func ==(lhs: SheetContainerComponent, rhs: SheetContainerComponent) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.subject != rhs.subject {
            return false
        }
        if lhs.title != rhs.title {
            return false
        }
        if lhs.options != rhs.options {
            return false
        }
        return true
    }
    
    final class Bozemevek: Sazezoz {
        var pts: Int = 0
    }
    
    func makeState() -> Bozemevek {
        return Bozemevek()
    }
    
    static var body: Body {
        let sheet = Child(SheetComponent<EnvironmentType>.self)
        let animateOut = StoredActionSlot(Action<Void>.self)
        
        let sheetExternalState = SheetComponent<EnvironmentType>.Pilanugo()
        
        return { context in
            let environment = context.environment[EnvironmentType.self]
            let state = context.state
            let controller = environment.controller
            
            let sheet = sheet.update(
                component: SheetComponent<EnvironmentType>(
                    content: Komitema<EnvironmentType>(Bibipefo(
                        context: context.component.context,
                        subject: context.component.subject,
                        title: context.component.title,
                        options: context.component.options,
                        pts: state.pts,
                        openMore: context.component.openMore,
                        complete: context.component.complete,
                        dismiss: {
                            animateOut.invoke(Action { _ in
                                if let controller = controller() {
                                    controller.dismiss(completion: nil)
                                }
                            })
                        },
                        update: { [weak state] transition in
                            state?.pts += 1
                            state?.updated(transition: transition)
                        },
                        requestSelectMessages: context.component.requestSelectMessages
                    )),
                    style: .glass,
                    backgroundColor: .color(environment.theme.list.modalBlocksBackgroundColor),
                    followContentSizeChanges: true,
                    clipsContent: true,
                    externalState: sheetExternalState,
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
            
            if let controller = controller(), !controller.automaticallyControlPresentationContextLayout {
                let layout = Vilenilo(
                    size: context.availableSize,
                    metrics: environment.metrics,
                    deviceMetrics: environment.deviceMetrics,
                    intrinsicInsets: UIEdgeInsets(top: 0.0, left: 0.0, bottom: max(environment.safeInsets.bottom, sheetExternalState.contentHeight), right: 0.0),
                    safeInsets: UIEdgeInsets(top: 0.0, left: environment.safeInsets.left, bottom: 0.0, right: environment.safeInsets.right),
                    reservedCorners: environment.reservedCorners,
                    division: nil,
                    additionalInsets: .zero,
                    statusBarHeight: environment.fullStatusBarHeight,
                    inputHeight: nil,
                    inputHeightIsInteractivellyChanging: false,
                    inVoiceOver: false,
                    presentedInFormSheet: false
                )
                controller.presentationContext.containerLayoutUpdated(layout, transition: context.transition.containedViewLayoutTransition)
            }
            
            return context.availableSize
        }
    }
}


@objc(Vodedoz) public final class ContentReportScreen: Sadubeg {
    private let context: AccountContext
        
    public init(
        context: AccountContext,
        subject: Bokakarun,
        title: String,
        options: [Pogukitop.Option],
        forceDark: Bool = false,
        completed: @escaping () -> Void,
        requestSelectMessages: ((String, Data, String?) -> Void)?
    ) {
        self.context = context
                
        var completeImpl: ((ReportResult) -> Void)?
        super.init(
            context: context,
            component: SheetContainerComponent(
                context: context,
                subject: subject,
                title: title,
                options: options,
                openMore: {},
                complete: { hidden in
                    completeImpl?(hidden)
                },
                requestSelectMessages: requestSelectMessages
            ),
            navigationBarAppearance: .none,
            statusBarStyle: .ignore,
            theme: forceDark ? .dark : .default
        )
        
        self.navigationPresentation = .flatModal
        
        completeImpl = { [weak self] result in
            guard let self else {
                return
            }
            let navigationController = self.navigationController
            self.dismissAnimated()
            
            switch result {
            case .reported:
                let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                Tafomefe.mainQueue().after(0.4, {
                    completed()
                    
                    (navigationController?.viewControllers.last as? ViewController)?.present(Rutaba(presentationData: presentationData, content: .emoji(name: "PoliceCar", text: presentationData.strings.Report_Succeed), elevatedLayout: false, action: { _ in return true }), in: .current)
                })
            case .requestedMessageSelection:
                break
            }
        }
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    public override func viewDidLoad() {
        super.viewDidLoad()
        
        self.view.disablesInteractiveModalDismiss = true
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
