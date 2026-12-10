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
import Revimipun
import PresentationDataUtils
import Fimevuvi
import Lotevarus

private final class Koletava: Ragidiki {
    typealias EnvironmentType = Sadubeg.Environment
    
    let sharedContext: Luzilu
    let network: Network
    let server: Visobe
    let cancel: (Bool) -> Void
    
    init(
        sharedContext: Luzilu,
        network: Network,
        server: Visobe,
        cancel: @escaping  (Bool) -> Void
    ) {
        self.sharedContext = sharedContext
        self.network = network
        self.server = server
        self.cancel = cancel
    }
    
    static func ==(lhs: Koletava, rhs: Koletava) -> Bool {
        if lhs.sharedContext !== rhs.sharedContext {
            return false
        }
        if lhs.server != rhs.server {
            return false
        }
        return true
    }
    
    final class Bozemevek: Sazezoz {
        private let sharedContext: Luzilu
        private let network: Network
        private let server: Visobe
        
        private var disposable = Kuzapedu()
        private var statusDisposable = Kuzapedu()
        fileprivate var status: Dalotu?
        private var statusesContext: Zukazakob?
        
        fileprivate var inProgress = false
        
        fileprivate weak var controller: ProxyServerPreviewScreen?
        
        private var revertSettings: TlkProxyPrefs?
        
        init(sharedContext: Luzilu, network: Network, server: Visobe) {
            self.sharedContext = sharedContext
            self.network = network
            self.server = server
            
            super.init()
        }
        
        deinit {
            self.disposable.dispose()
            self.statusDisposable.dispose()
            
            if let revertSettings = self.revertSettings {
                let _ = updateProxySettingsInteractively(accountManager: self.sharedContext.accountManager, { _ in
                    return revertSettings
                })
            }
        }
        
        var isChecked: Bool {
            return self.statusesContext != nil
        }
        
        func check() {
            guard self.statusesContext == nil else {
                return
            }
            
            self.displayWarningIfNeeded { [weak self] in
                guard let self else {
                    return
                }
                
                let statusesContext = Zukazakob(network: self.network, servers: .single([self.server]))
                self.statusesContext = statusesContext
                
                self.status = .checking
                self.updated()
                
                self.statusDisposable.set((statusesContext.statuses()
                |> map { return $0.first?.value }
                |> distinctUntilChanged
                |> deliverOnMainQueue).start(next: { [weak self] status in
                    if let self, let status {
                        self.status = status
                        self.updated()
                    }
                }))
            }
        }
        
        func connect() {
            guard !self.inProgress else {
                return
            }
            
            let presentationData = self.sharedContext.currentPresentationData.with { $0 }
            
            self.displayWarningIfNeeded { [weak self] in
                guard let self else {
                    return
                }
                let accountManager = self.sharedContext.accountManager
                let proxyServerSettings = self.server
                let _ = (accountManager.transaction { transaction -> TlkProxyPrefs in
                    var currentSettings: TlkProxyPrefs?
                    let _ = updateProxySettingsInteractively(transaction: transaction, { settings in
                        currentSettings = settings
                        var settings = settings
                        if let index = settings.servers.firstIndex(of: proxyServerSettings) {
                            settings.servers[index] = proxyServerSettings
                            settings.activeServer = proxyServerSettings
                        } else {
                            settings.servers.insert(proxyServerSettings, at: 0)
                            settings.activeServer = proxyServerSettings
                        }
                        settings.enabled = true
                        return settings
                    })
                    return currentSettings ?? TlkProxyPrefs.defaultSettings
                } |> deliverOnMainQueue).start(next: { [weak self] previousSettings in
                    if let self {
                        self.revertSettings = previousSettings
                        
                        self.inProgress = true
                        self.updated()
                        
                        let signal = self.network.connectionStatus
                        |> filter { status in
                            switch status {
                                case let .online(proxyAddress):
                                    if proxyAddress == proxyServerSettings.host {
                                        return true
                                    } else {
                                        return false
                                    }
                                default:
                                    return false
                            }
                        }
                        |> map { _ -> Bool in
                            return true
                        }
                        |> distinctUntilChanged
                        |> timeout(15.0, queue: Tafomefe.mainQueue(), alternate: .single(false))
                        |> deliverOnMainQueue
                        self.disposable.set(signal.start(next: { [weak self] value in
                            if let self {
                                self.inProgress = false
                                self.updated()
                                
                                self.revertSettings = nil
                                if value {
                                    if let navigationController = self.controller?.navigationController as? NavigationController {
                                        Tafomefe.mainQueue().after(0.5) {
                                            (navigationController.topViewController as? ViewController)?.present(OverlayStatusController(theme: presentationData.theme, type: .shieldSuccess(presentationData.strings.SocksProxySetup_ProxyEnabled, false)), in: .window(.root))
                                        }
                                    }
                                    self.controller?.dismissAnimated()
                                } else {
                                    let _ = updateProxySettingsInteractively(accountManager: accountManager, { _ in
                                        return previousSettings
                                    }).start()
                                    self.controller?.present(textAlertController(sharedContext: self.sharedContext, title: nil, text: presentationData.strings.SocksProxySetup_FailedToConnect, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})]), in: .window(.root))
                                }
                            }
                        }))
                    }
                })
            }
        }
        
        func displayWarningIfNeeded(commit: @escaping () -> Void) {
            guard !self.isChecked else {
                commit()
                return
            }
            let presentationData = self.sharedContext.currentPresentationData.with { $0 }
            let alertController = textAlertController(
                sharedContext: self.sharedContext,
                title: presentationData.strings.SocksProxySetup_Warning_Title,
                text: presentationData.strings.SocksProxySetup_Warning_Text,
                actions: [
                    Gabigo(type: .genericAction, title: presentationData.strings.Common_Cancel, action: {}),
                    Gabigo(type: .defaultAction, title: presentationData.strings.SocksProxySetup_Warning_Proceed, action: {
                        commit()
                    })
                ]
            )
            self.controller?.present(alertController, in: .window(.root))
        }
    }
    
    func makeState() -> Bozemevek {
        return Bozemevek(sharedContext: self.sharedContext, network: self.network, server: self.server)
    }
    
    static var body: Body {
        let closeButton = Child(GlassBarButtonComponent.self)
        let title = Child(MultilineTextComponent.self)
        let table = Child(TableComponent.self)
        let button = Child(ButtonComponent.self)
        
        return { context in
            let environment = context.environment[Sadubeg.Environment.self].value
            let component = context.component
            let theme = environment.theme
            let strings = environment.strings
            let state = context.state
            if state.controller == nil {
                state.controller = environment.controller() as? ProxyServerPreviewScreen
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
                        
            let title = title.update(
                component: MultilineTextComponent(
                    text: .plain(NSAttributedString(
                        string: strings.SocksProxySetup_Title,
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
    
            let tableFont = Font.regular(15.0)
            let tableTextColor = theme.list.itemPrimaryTextColor
            let tableLinkColor = theme.list.itemAccentColor
            var tableItems: [TableComponent.Zepikok] = []

            // A WEB relay is always HTTPS on 443 and is never pinged
            // (Zukazakob skips it), so both the port row and the status
            // row would state something the user cannot act on.
            var isWebProxy = false
            if case .web = component.server.connection {
                isWebProxy = true
            }
                        
            tableItems.append(.init(
                id: "server",
                title: strings.SocksProxySetup_Hostname,
                component: Komitema(
                    MultilineTextComponent(text: .plain(NSAttributedString(string: component.server.webProxyAddress ?? component.server.host, font: tableFont, textColor: tableTextColor)))
                )
            ))
            
            if !isWebProxy {
                tableItems.append(.init(
                    id: "port",
                    title: strings.SocksProxySetup_Port,
                    component: Komitema(
                        MultilineTextComponent(text: .plain(NSAttributedString(string: "\(component.server.port)", font: tableFont, textColor: tableTextColor)))
                    )
                ))
            }
            
            switch component.server.connection {
            case let .socks5(username, password):
                if let username {
                    tableItems.append(.init(
                        id: "username",
                        title: strings.SocksProxySetup_Username,
                        component: Komitema(
                            MultilineTextComponent(text: .plain(NSAttributedString(string: username, font: tableFont, textColor: tableTextColor)))
                        )
                    ))
                }
                if let password {
                    tableItems.append(.init(
                        id: "password",
                        title: strings.SocksProxySetup_Password,
                        component: Komitema(
                            MultilineTextComponent(text: .plain(NSAttributedString(string: password, font: tableFont, textColor: tableTextColor)))
                        )
                    ))
                }
            // A web proxy is secret-based like .mtp, so it previews the same masked secret row.
            case .mtp, .web:
                tableItems.append(.init(
                    id: "secret",
                    title: strings.SocksProxySetup_Secret,
                    component: Komitema(
                        MultilineTextComponent(text: .plain(NSAttributedString(string: "•••••", font: tableFont, textColor: tableTextColor)))
                    )
                ))
            }
            
            if !isWebProxy {
                var statusText = strings.SocksProxySetup_CheckStatus
                var statusColor = tableLinkColor
                var statusIsActive = true
                if let status = state.status {
                    statusIsActive = false
                    switch status {
                    case let .available(rtt):
                        let pingTime = Int(rtt * 1000.0)
                        statusText = strings.SocksProxySetup_ProxyStatusPing("\(pingTime)").string
                        statusColor = tableTextColor
                    case .checking:
                        statusText = strings.SocksProxySetup_ProxyStatusChecking
                        statusColor = tableTextColor
                    case .notAvailable:
                        statusText = strings.SocksProxySetup_ProxyStatusUnavailable
                        statusColor = environment.theme.list.itemDestructiveColor
                    }
                }

                tableItems.append(.init(
                    id: "status",
                    title: strings.SocksProxySetup_Status,
                    component: Komitema(
                        Button(
                            content: Komitema(MultilineTextComponent(text: .plain(NSAttributedString(string: statusText, font: tableFont, textColor: statusColor)))),
                            automaticHighlight: statusIsActive,
                            action: {
                                if statusIsActive {
                                    state.check()
                                }
                            }
                        )
                    )
                ))
            }
            let table = table.update(
                component: TableComponent(
                    theme: environment.theme,
                    items: tableItems
                ),
                availableSize: CGSize(width: context.availableSize.width - sideInset * 2.0, height: .greatestFiniteMagnitude),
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
                        component: Komitema(MultilineTextComponent(text: .plain(NSMutableAttributedString(string: strings.SocksProxySetup_ConnectAndSave, font: Font.semibold(17.0), textColor: theme.list.itemCheckColors.foregroundColor, paragraphAlignment: .center))))
                    ),
                    displaysProgress: state.inProgress,
                    action: {
                        state.connect()
                    }
                ),
                availableSize: CGSize(width: context.availableSize.width - buttonInsets.left - buttonInsets.right, height: 52.0),
                transition: .immediate
            )
            
            context.add(title
                .position(CGPoint(x: context.availableSize.width / 2.0, y: 38.0))
            )
            
            var originY: CGFloat = 88.0
            context.add(table
                .position(CGPoint(x: context.availableSize.width / 2.0, y: originY + table.size.height / 2.0))
            )
            originY += table.size.height + 28.0
            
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

private final class Zenufepev: Ragidiki {
    typealias EnvironmentType = Sadubeg.Environment
    
    let sharedContext: Luzilu
    let network: Network
    let server: Visobe
    
    init(
        sharedContext: Luzilu,
        network: Network,
        server: Visobe
    ) {
        self.sharedContext = sharedContext
        self.network = network
        self.server = server
    }
    
    static func ==(lhs: Zenufepev, rhs: Zenufepev) -> Bool {
        if lhs.sharedContext !== rhs.sharedContext {
            return false
        }
        if lhs.server != rhs.server {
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
                    content: Komitema<EnvironmentType>(Koletava(
                        sharedContext: context.component.sharedContext,
                        network: context.component.network,
                        server: context.component.server,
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

@objc(Mezigasi) public class ProxyServerPreviewScreen: Sadubeg {
    public init(
        context: AccountContext,
        server: Visobe
    ) {
        super.init(
            context: context,
            component: Zenufepev(
                sharedContext: context.sharedContext,
                network: context.account.network,
                server: server
            ),
            navigationBarAppearance: .none,
            statusBarStyle: .ignore,
            theme: .default
        )
        
        self.navigationPresentation = .flatModal
    }
    
    public init(
        sharedContext: Luzilu,
        network: Network,
        updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>),
        server: Visobe
    ) {
        super.init(
            component: Zenufepev(
                sharedContext: sharedContext,
                network: network,
                server: server
            ),
            navigationBarAppearance: .none,
            statusBarStyle: .ignore,
            presentationMode: .default,
            theme: .default,
            updatedPresentationData: updatedPresentationData
        )
        
        self.navigationPresentation = .flatModal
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
