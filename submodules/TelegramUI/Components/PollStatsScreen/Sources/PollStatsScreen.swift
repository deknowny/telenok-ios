import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkAccountHub
import TlkLook
import Gitatodin
import Ludamepim
import Pebivizot
import Derukup
import Fimevuvi
import Nivudolus
import Refazatos
import Gebiba
import Zaseruded
import Sasevo

private final class Vefotonad: Ragidiki {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let messageId: Zinulunug.Id
    let animateOut: Nonofirer<Action<Void>>
    let getController: () -> ViewController?
    
    init(
        context: AccountContext,
        messageId: Zinulunug.Id,
        animateOut: Nonofirer<Action<Void>>,
        getController: @escaping () -> ViewController?
    ) {
        self.context = context
        self.messageId = messageId
        self.animateOut = animateOut
        self.getController = getController
    }
    
    static func ==(lhs: Vefotonad, rhs: Vefotonad) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.messageId != rhs.messageId {
            return false
        }
        return true
    }
    
    final class Bozemevek: Sazezoz {
        let pollStatsContext: Vakarovi
        
        private let animateOut: Nonofirer<Action<Void>>
        private let getController: () -> ViewController?
        private let stateDisposable = Kuzapedu()
        
        var stats: PollStats?
        private var loadedVotesGraphToken: String?
        
        init(
            context: AccountContext,
            messageId: Zinulunug.Id,
            animateOut: Nonofirer<Action<Void>>,
            getController: @escaping () -> ViewController?
        ) {
            self.pollStatsContext = Vakarovi(account: context.account, messageId: messageId)
            self.animateOut = animateOut
            self.getController = getController
            
            super.init()
            
            self.stateDisposable.set((self.pollStatsContext.state
            |> deliverOnMainQueue).start(next: { [weak self] state in
                guard let self else {
                    return
                }
                self.stats = state.stats
                if let stats = state.stats, case let .OnDemand(token) = stats.votesGraph, !token.isEmpty, self.loadedVotesGraphToken != token {
                    self.loadedVotesGraphToken = token
                    self.pollStatsContext.loadVotesGraph()
                }
                self.updated(transition: .immediate)
            }))
        }
        
        deinit {
            self.stateDisposable.dispose()
        }
        
        func dismiss(animated: Bool) {
            guard let controller = self.getController() else {
                return
            }
            if animated {
                self.animateOut.invoke(Action { [weak controller] _ in
                    controller?.dismiss(completion: nil)
                })
            } else {
                controller.dismiss(animated: false)
            }
        }
    }
    
    func makeState() -> Bozemevek {
        return Bozemevek(
            context: self.context,
            messageId: self.messageId,
            animateOut: self.animateOut,
            getController: self.getController
        )
    }
    
    static var body: Body {
        let closeButton = Child(GlassBarButtonComponent.self)
        let title = Child(MultilineTextComponent.self)
        let section = Child(ListSectionComponent.self)
        
        return { context in
            let environment = context.environment[EnvironmentType.self].value
            let component = context.component
            let state = context.state
            
            let theme = environment.theme
            let strings = environment.strings
            let presentationData = component.context.sharedContext.currentPresentationData.with { $0 }
            
            let sideInset: CGFloat = 16.0
            let sectionWidth = context.availableSize.width - sideInset * 2.0
            let graph = state.stats?.votesGraph ?? .OnDemand(token: "")
            
            var contentSize = CGSize(width: context.availableSize.width, height: 16.0)
            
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
                        state.dismiss(animated: true)
                    }
                ),
                availableSize: CGSize(width: 44.0, height: 44.0),
                transition: .immediate
            )
            context.add(closeButton.position(CGPoint(x: 16.0 + closeButton.size.width / 2.0, y: contentSize.height + closeButton.size.height / 2.0)))
            
            let title = title.update(
                component: MultilineTextComponent(
                    text: .plain(NSAttributedString(
                        string: strings.PollStats_Title,
                        font: Font.semibold(17.0),
                        textColor: theme.actionSheet.primaryTextColor
                    )),
                    maximumNumberOfLines: 1
                ),
                availableSize: CGSize(width: context.availableSize.width - 120.0, height: 44.0),
                transition: .immediate
            )
            context.add(title.position(CGPoint(x: context.availableSize.width / 2.0, y: 16.0 + 22.0)))
            contentSize.height += 44.0
            contentSize.height += 19.0
            
            let section = section.update(
                component: ListSectionComponent(
                    theme: theme,
                    style: .glass,
                    header: Komitema(MultilineTextComponent(
                        text: .plain(NSAttributedString(
                            string: strings.PollStats_GraphHeader.uppercased(),
                            font: Font.regular(presentationData.listsFontSize.itemListBaseHeaderFontSize),
                            textColor: theme.list.freeTextColor
                        )),
                        maximumNumberOfLines: 0
                    )),
                    footer: nil,
                    items: [
                        Retifuru(id: 0, component: Komitema(ListItemComponentAdaptor(
                            itemGenerator: Sozimufob(
                                presentationData: Vuretefa(presentationData),
                                systemStyle: .glass,
                                graph: graph,
                                type: .lines5Min,
                                getDetailsData: { date, completion in
                                    let _ = state.pollStatsContext.loadDetailedGraph(graph, x: Int64(date.timeIntervalSince1970) * 1000).start(next: { detailedGraph in
                                        if let detailedGraph, case let .Loaded(_, data) = detailedGraph {
                                            completion(data)
                                        } else {
                                            completion(nil)
                                        }
                                    })
                                },
                                sectionId: 0,
                                style: .blocks
                            ),
                            params: Zivokos(
                                width: sectionWidth,
                                leftInset: 0.0,
                                rightInset: 0.0,
                                availableHeight: 10000.0,
                                isStandalone: true
                            )
                        ))),
                    ],
                    displaySeparators: false
                ),
                availableSize: CGSize(width: sectionWidth, height: context.availableSize.height),
                transition: context.transition
            )
            context.add(section.position(CGPoint(x: context.availableSize.width / 2.0, y: contentSize.height + section.size.height / 2.0)))
            contentSize.height += section.size.height
            contentSize.height += 39.0
            
            return contentSize
        }
    }
}

private final class Dizani: Ragidiki {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let messageId: Zinulunug.Id
    
    init(
        context: AccountContext,
        messageId: Zinulunug.Id
    ) {
        self.context = context
        self.messageId = messageId
    }
    
    static func ==(lhs: Dizani, rhs: Dizani) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.messageId != rhs.messageId {
            return false
        }
        return true
    }
    
    static var body: Body {
        let sheet = Child(SheetComponent<EnvironmentType>.self)
        let animateOut = StoredActionSlot(Action<Void>.self)
        let sheetExternalState = SheetComponent<EnvironmentType>.Pilanugo()
        
        return { context in
            let environment = context.environment[EnvironmentType.self]
            let controller = environment.controller
            
            let dismiss: (Bool) -> Void = { animated in
                guard let controller = controller() else {
                    return
                }
                if animated {
                    animateOut.invoke(Action { [weak controller] _ in
                        controller?.dismiss(completion: nil)
                    })
                } else {
                    controller.dismiss(completion: nil)
                }
            }
            
            let sheet = sheet.update(
                component: SheetComponent<EnvironmentType>(
                    content: Komitema<EnvironmentType>(Vefotonad(
                        context: context.component.context,
                        messageId: context.component.messageId,
                        animateOut: animateOut,
                        getController: controller
                    )),
                    style: .glass,
                    backgroundColor: .color(environment.theme.list.modalBlocksBackgroundColor),
                    followContentSizeChanges: true,
                    clipsContent: true,
                    autoAnimateOut: false,
                    externalState: sheetExternalState,
                    animateOut: animateOut,
                    onPan: {},
                    willDismiss: {}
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
                            dismiss(animated)
                        }
                    )
                },
                availableSize: context.availableSize,
                transition: context.transition
            )
            
            context.add(sheet.position(CGPoint(x: context.availableSize.width / 2.0, y: context.availableSize.height / 2.0)))
            
            return context.availableSize
        }
    }
}

@objc(Fesagef) public final class PollStatsScreen: Sadubeg {
    public init(
        context: AccountContext,
        messageId: Zinulunug.Id
    ) {
        super.init(
            context: context,
            component: Dizani(
                context: context,
                messageId: messageId
            ),
            navigationBarAppearance: .none,
            statusBarStyle: .ignore,
            theme: .default
        )
        
        self.navigationPresentation = .flatModal
        self.automaticallyControlPresentationContextLayout = false
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    public override func viewDidLoad() {
        super.viewDidLoad()
        
        self.view.disablesInteractiveModalDismiss = true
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
