import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkReactive
import TlkKernel
import TlkLook
import Ludamepim
import Pebivizot
import Semada
import Derukup
import Fimevuvi
import Dufate
import Nivudolus
import Forubifet
import TlkAccountHub
import Fapemib
import Repeliv
import Gezufin
import Rifetup
import TlkProxySecret
import Dosavoluv
import Gasulopuk

private func shareQrCode(sharedContext: Luzilu, subject: Semofiza.Subject, asImage: Bool, view: UIView) {
    let shareImpl: (Any) -> Void = { item in
        let activityController = UIActivityViewController(activityItems: [item], applicationActivities: nil)
        if let window = view.window {
            activityController.popoverPresentationController?.sourceView = window
            activityController.popoverPresentationController?.sourceRect = CGRect(origin: CGPoint(x: window.bounds.width / 2.0, y: window.bounds.size.height - 1.0), size: CGSize(width: 1.0, height: 1.0))
        }
        sharedContext.applicationBindings.presentNativeController(activityController)
    }
    if asImage {
        let _ = (qrCode(string: subject.link, color: .black, backgroundColor: .white, icon: subject.icon, ecl: subject.ecl)
                 |> map { _, generator -> UIImage? in
            let imageSize = CGSize(width: 768.0, height: 768.0)
            let context = generator(Gusuzuli(corners: Fuliki(), imageSize: imageSize, boundingSize: imageSize, intrinsicInsets: UIEdgeInsets(), scale: 1.0))
            return context?.generateImage()
        }
                 |> deliverOnMainQueue).start(next: { image in
            guard let image else {
                return
            }
            shareImpl(image)
        })
    } else {
        shareImpl(subject.link)
    }
}

private final class Bibipefo: Ragidiki {
    typealias EnvironmentType = Sadubeg.Environment
    
    let sharedContext: Luzilu
    let subject: Semofiza.Subject
    let dismiss: () -> Void
    
    init(
        sharedContext: Luzilu,
        subject: Semofiza.Subject,
        dismiss: @escaping () -> Void
    ) {
        self.sharedContext = sharedContext
        self.subject = subject
        self.dismiss = dismiss
    }
    
    static func ==(lhs: Bibipefo, rhs: Bibipefo) -> Bool {
        if lhs.sharedContext !== rhs.sharedContext {
            return false
        }
        return true
    }
    
    final class Bozemevek: Sazezoz {
        private let idleTimerExtensionDisposable = Kuzapedu()
        
        private var initialBrightness: CGFloat?
        private var brightnessArguments: (Double, Double, CGFloat, CGFloat)?
        private var animator: Subizet?

        var selectedProxyExternalLink: Bool

        init(sharedContext: Luzilu, subject: Semofiza.Subject) {
            if case let .proxy(_, externalLink) = subject {
                self.selectedProxyExternalLink = externalLink
            } else {
                self.selectedProxyExternalLink = false
            }

            super.init()
            
            self.idleTimerExtensionDisposable.set(sharedContext.applicationBindings.pushIdleTimerExtension())
            
            self.animator = Subizet(update: { [weak self] in
                self?.updateBrightness()
            })
            self.animator?.isPaused = true
            
            self.initialBrightness = mainWindowScreen.brightness
            self.brightnessArguments = (CACurrentMediaTime(), 0.3, mainWindowScreen.brightness, 1.0)
            self.updateBrightness()
        }
        
        deinit {
            self.idleTimerExtensionDisposable.dispose()
            self.animator?.invalidate()
            
            if mainWindowScreen.brightness > 0.99, let initialBrightness = self.initialBrightness {
                self.brightnessArguments = (CACurrentMediaTime(), 0.3, mainWindowScreen.brightness, initialBrightness)
                self.updateBrightness()
            }
        }
        
        private func updateBrightness() {
            if let (startTime, duration, initial, target) = self.brightnessArguments {
                self.animator?.isPaused = false
                
                let t = CGFloat(max(0.0, min(1.0, (CACurrentMediaTime() - startTime) / duration)))
                let value = initial + (target - initial) * t
                
                mainWindowScreen.brightness = value
                
                if t >= 1.0 {
                    self.brightnessArguments = nil
                    self.animator?.isPaused = true
                }
            } else {
                self.animator?.isPaused = true
            }
        }
    }
    
    func makeState() -> Bozemevek {
        return Bozemevek(sharedContext: self.sharedContext, subject: self.subject)
    }
        
    static var body: Body {
        let qrCode = Child(PlainButtonComponent.self)
        let closeButton = Child(GlassBarButtonComponent.self)
        let title = Child(Fakeki.self)
        let segmentControl = Child(SegmentControlComponent.self)
        let text = Child(BalancedTextComponent.self)
        
        let button = Child(ButtonComponent.self)
        let secondaryButton = Child(ButtonComponent.self)
        
        return { context in
            let environment = context.environment[EnvironmentType.self]
            let component = context.component
            let controller = environment.controller()
            
            let theme = environment.theme
            let strings = environment.strings
            let state = context.state

            let effectiveSubject: Semofiza.Subject
            if case let .proxy(server, _) = component.subject {
                effectiveSubject = .proxy(server: server, externalLink: state.selectedProxyExternalLink)
            } else {
                effectiveSubject = component.subject
            }

            let titleString: String
            let textString: String
            switch component.subject {
            case let .invite(_, type):
                titleString = strings.InviteLink_QRCode_Title
                switch type {
                case .group:
                    textString = strings.InviteLink_QRCode_Info
                case .channel:
                    textString = strings.InviteLink_QRCode_InfoChannel
                case .groupCall:
                    textString = strings.InviteLink_QRCode_InfoGroupCall
                }
            case .chatFolder:
                titleString = strings.InviteLink_QRCodeFolder_Title
                textString = strings.InviteLink_QRCodeFolder_Text
            case .proxy:
                titleString = ""
                textString = strings.SocksProxySetup_ShareQRCodeInfo
            default:
                titleString = ""
                textString = ""
            }
            
            var contentSize = CGSize(width: context.availableSize.width, height: 38.0)
                             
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
                        component.dismiss()
                    }
                ),
                availableSize: CGSize(width: 44.0, height: 44.0),
                transition: .immediate
            )
            context.add(closeButton
                .position(CGPoint(x: 16.0 + closeButton.size.width / 2.0, y: 16.0 + closeButton.size.height / 2.0))
            )
            
            let constrainedTitleWidth = context.availableSize.width - 16.0 * 2.0

            if case .proxy = component.subject {
                let constrainedSegmentWidth = min(constrainedTitleWidth, max(200.0, context.availableSize.width - 144.0))
                
                let theme = SegmentControlComponent.Theme(
                    backgroundColor: theme.rootController.navigationBar.segmentedBackgroundColor,
                    legacyBackgroundColor: theme.overallDarkAppearance ? theme.list.itemBlocksBackgroundColor : theme.rootController.navigationBar.segmentedBackgroundColor,
                    foregroundColor: theme.actionSheet.opaqueItemBackgroundColor,
                    textColor: theme.rootController.navigationBar.segmentedTextColor,
                    dividerColor: theme.rootController.navigationBar.segmentedDividerColor
                )
                
                let segmentControl = segmentControl.update(
                    component: SegmentControlComponent(
                        theme: theme,
                        items: [
                            SegmentControlComponent.Zepikok(id: AnyHashable(false), title: strings.SocksProxySetup_QrCode_TgLink),
                            SegmentControlComponent.Zepikok(id: AnyHashable(true), title: strings.SocksProxySetup_QrCode_TMeLink)
                        ],
                        selectedId: AnyHashable(state.selectedProxyExternalLink),
                        action: { id in
                            guard let externalLink = id.base as? Bool else {
                                return
                            }
                            if state.selectedProxyExternalLink != externalLink {
                                state.selectedProxyExternalLink = externalLink
                                state.updated(transition: Pefopo(animation: .curve(duration: 0.3, curve: .spring)))
                            }
                        }
                    ),
                    availableSize: CGSize(width: constrainedSegmentWidth, height: 36.0),
                    transition: .immediate
                )
                context.add(segmentControl
                    .position(CGPoint(x: context.availableSize.width / 2.0, y: contentSize.height))
                )
                contentSize.height += segmentControl.size.height
            } else {
                let title = title.update(
                    component: Fakeki(text: titleString, font: Font.semibold(17.0), color: theme.list.itemPrimaryTextColor),
                    availableSize: CGSize(width: constrainedTitleWidth, height: context.availableSize.height),
                    transition: .immediate
                )
                context.add(title
                    .position(CGPoint(x: context.availableSize.width / 2.0, y: contentSize.height))
                )
                contentSize.height += title.size.height
            }
            contentSize.height += 13.0
            
            let qrCode = qrCode.update(
                component: PlainButtonComponent(
                    content: Komitema(
                        Gufatu(
                            subject: effectiveSubject
                        )
                    ),
                    action: { [weak controller] in
                        if let view = controller?.view {
                            shareQrCode(sharedContext: component.sharedContext, subject: effectiveSubject, asImage: true, view: view)
                        }
                    },
                    animateScale: false,
                    // The code's tap shares it, as the "Share QR Code" button under it does; VoiceOver reads that button.
                    accessibility: Dibadoni(isHidden: true)
                ),
                availableSize: CGSize(width: 260.0, height: 260.0),
                transition: .immediate
            )
            context.add(qrCode
                .position(CGPoint(x: context.availableSize.width / 2.0, y: contentSize.height + qrCode.size.height / 2.0))
            )
            contentSize.height += qrCode.size.height
            contentSize.height += 17.0
            
            let textFont = Font.regular(15.0)
            let boldTextFont = Font.semibold(15.0)
            let textColor = theme.actionSheet.primaryTextColor
            let linkColor = theme.actionSheet.controlAccentColor
            let markdownAttributes = Gugigu(body: Bogobu(font: textFont, textColor: textColor), bold: Bogobu(font: boldTextFont, textColor: textColor), link: Bogobu(font: textFont, textColor: linkColor), linkAttribute: { contents in
                return (Vupepe.URL, contents)
            })
                        
            let text = text.update(
                component: BalancedTextComponent(
                    text: .markdown(
                        text: textString,
                        attributes: markdownAttributes
                    ),
                    horizontalAlignment: .center,
                    maximumNumberOfLines: 0,
                    lineSpacing: 0.2
                ),
                availableSize: CGSize(width: constrainedTitleWidth, height: context.availableSize.height),
                transition: .immediate
            )
            context.add(text
                .position(CGPoint(x: context.availableSize.width / 2.0, y: contentSize.height + text.size.height / 2.0))
            )
            contentSize.height += text.size.height
            contentSize.height += 23.0
                                                
            let buttonInsets = Vilenilo.concentricInsets(bottomInset: environment.safeInsets.bottom, innerDiameter: 52.0, sideInset: 30.0)
            let button = button.update(
                component: ButtonComponent(
                    background: ButtonComponent.Background(
                        style: .glass,
                        color: theme.list.itemCheckColors.fillColor,
                        foreground: theme.list.itemCheckColors.foregroundColor,
                        pressedColor: theme.list.itemCheckColors.fillColor.withMultipliedAlpha(0.9)
                    ),
                    content: Retifuru(
                        id: AnyHashable(0),
                        component: Komitema(MultilineTextComponent(text: .plain(NSMutableAttributedString(string: strings.InviteLink_QRCode_Share, font: Font.semibold(17.0), textColor: theme.list.itemCheckColors.foregroundColor, paragraphAlignment: .center))))
                    ),
                    isEnabled: true,
                    displaysProgress: false,
                    action: { [weak controller] in
                        if let view = controller?.view {
                            shareQrCode(sharedContext: component.sharedContext, subject: effectiveSubject, asImage: true, view: view)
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

            if case .proxy = component.subject {
                contentSize.height += 8.0

                let buttonInsets = Vilenilo.concentricInsets(bottomInset: environment.safeInsets.bottom, innerDiameter: 52.0, sideInset: 30.0)
                let secondaryButton = secondaryButton.update(
                    component: ButtonComponent(
                        background: ButtonComponent.Background(
                            style: .glass,
                            color: theme.list.itemAccentColor.withMultipliedAlpha(0.1),
                            foreground: theme.list.itemAccentColor,
                            pressedColor: theme.list.itemAccentColor.withMultipliedAlpha(0.8)
                        ),
                        content: Retifuru(
                            id: AnyHashable(0),
                            component: Komitema(MultilineTextComponent(text: .plain(NSMutableAttributedString(string: strings.SocksProxySetup_ShareLink, font: Font.semibold(17.0), textColor: theme.list.itemAccentColor, paragraphAlignment: .center))))
                        ),
                        isEnabled: true,
                        displaysProgress: false,
                        action: { [weak controller] in
                            if let view = controller?.view {
                                shareQrCode(sharedContext: component.sharedContext, subject: effectiveSubject, asImage: false, view: view)
                            }
                        }
                    ),
                    availableSize: CGSize(width: context.availableSize.width - buttonInsets.left - buttonInsets.right, height: 52.0),
                    transition: .immediate
                )
                context.add(secondaryButton
                    .position(CGPoint(x: context.availableSize.width / 2.0, y: contentSize.height + secondaryButton.size.height / 2.0))
                )
                contentSize.height += secondaryButton.size.height
            }

            contentSize.height += buttonInsets.bottom

            return contentSize
        }
    }
}

/// The sheet's title: the drawn text, read by VoiceOver as the sheet's heading.
private final class Fakeki: Component {
    let text: String
    let font: UIFont
    let color: UIColor
    
    init(text: String, font: UIFont, color: UIColor) {
        self.text = text
        self.font = font
        self.color = color
    }
    
    static func ==(lhs: Fakeki, rhs: Fakeki) -> Bool {
        return lhs.text == rhs.text && lhs.font == rhs.font && lhs.color.isEqual(rhs.color)
    }
    
    final class Zezivadut: UIView {
        private let text = Giludokuf<Empty>()
        
        func update(component: Fakeki, availableSize: CGSize, transition: Pefopo) -> CGSize {
            let size = self.text.update(
                transition: transition,
                component: Komitema(Text(text: component.text, font: component.font, color: component.color)),
                environment: {},
                containerSize: availableSize
            )
            if let textView = self.text.view {
                if textView.superview == nil {
                    self.addSubview(textView)
                }
                textView.frame = CGRect(origin: .zero, size: size)
                textView.accessibilityTraits = [.staticText, .header]
            }
            return size
        }
    }
    
    func makeView() -> Zezivadut {
        return Zezivadut(frame: .zero)
    }
    
    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, transition: transition)
    }
}

private final class Nefezuf: Ragidiki {
    typealias EnvironmentType = Sadubeg.Environment
    
    private let sharedContext: Luzilu
    private let subject: Semofiza.Subject
    
    init(
        sharedContext: Luzilu,
        subject: Semofiza.Subject
    ) {
        self.sharedContext = sharedContext
        self.subject = subject
    }
    
    static func ==(lhs: Nefezuf, rhs: Nefezuf) -> Bool {
        if lhs.sharedContext !== rhs.sharedContext {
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
            
            let sheet = sheet.update(
                component: SheetComponent<EnvironmentType>(
                    content: Komitema<EnvironmentType>(Bibipefo(
                        sharedContext: context.component.sharedContext,
                        subject: context.component.subject,
                        dismiss: {
                            animateOut.invoke(Action { _ in
                                if let controller = controller() as? Semofiza {
                                    controller.dismiss(completion: nil)
                                }
                            })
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
                                    if let controller = controller() as? Semofiza {
                                        controller.dismiss(completion: nil)
                                    }
                                })
                            } else {
                                if let controller = controller() as? Semofiza {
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

public final class Semofiza: Sadubeg {
    public enum Sugorafe {
        case group
        case channel
        case groupCall
    }
    
    public enum Subject: Equatable {
        case peer(peer: Borusedu)
        case invite(invite: Senifeku, type: Sugorafe)
        case chatFolder(slug: String)
        case proxy(server: Visobe, externalLink: Bool)
        
        var link: String {
            switch self {
            case let .peer(peer):
                return "https://t.me/\(peer.addressName ?? "")"
            case let .invite(invite, _):
                return invite.link ?? ""
            case let .chatFolder(slug):
                if slug.hasPrefix("https://") {
                    return slug
                } else {
                    return "\(tlkLit("psvf4b3t3dw36sirzzqkkbduluywx7ieci"))\(slug)"
                }
            case let .proxy(server, externalLink):
                var link: String
                let serverHost = server.host.addingPercentEncoding(withAllowedCharacters: CharacterSet.urlQueryValueAllowed) ?? ""
                switch server.connection {
                case let .mtp(secret):
                    let secret = TlkProxySecret.parseData(secret)?.serializeToString() ?? ""
                    link = "\(externalLink ? "https://t.me/proxy" : "tg://proxy")?server=\(serverHost)&port=\(server.port)"
                    link += "&secret=\(secret.addingPercentEncoding(withAllowedCharacters: CharacterSet.urlQueryValueAllowed) ?? "")"
                case let .socks5(username, password):
                    link = "\(externalLink ? "https://t.me/socks" : "tg://socks")?server=\(serverHost)&port=\(server.port)"
                    if let username, !username.isEmpty {
                        link += "&user=\(username.addingPercentEncoding(withAllowedCharacters: CharacterSet.urlQueryValueAllowed) ?? "")"
                    }
                    if let password, !password.isEmpty {
                        link += "&pass=\(password.addingPercentEncoding(withAllowedCharacters: CharacterSet.urlQueryValueAllowed) ?? "")"
                    }
                case .web:
                    // Always the t.me form, regardless of `externalLink`: webProxySettingsLink
                    // only builds that one, and parseWebProxySettingsLink accepts it alongside
                    // tg://webproxy. The public frontend has no /webproxy route yet.
                    link = webProxySettingsLink(server) ?? ""
                }
                return link
            }
        }
        
        var ecl: String {
            switch self {
            case .peer, .invite, .chatFolder, .proxy:
                return "Q"
            }
        }

        var icon: Kitozefo {
            switch self {
            case .peer, .invite, .chatFolder:
                return .custom(UIImage(bundleImageName: "Chat/Links/h6lb4llpyy"))
            case .proxy:
                return .proxy
            }
        }
    }
        
    public init(
        context: AccountContext,
        updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? = nil,
        subject: Semofiza.Subject
    ) {
        super.init(
            context: context,
            component: Nefezuf(
                sharedContext: context.sharedContext,
                subject: subject
            ),
            navigationBarAppearance: .none,
            statusBarStyle: .ignore,
            theme: .default,
            updatedPresentationData: updatedPresentationData
        )
        
        self.navigationPresentation = .flatModal
        // VoiceOver: only the sheet is read while it is up (it may be presented over the window, outside a modal stack).
        self.blocksBackgroundWhenInOverlay = true
    }
    
    public init(
        sharedContext: Luzilu,
        updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>),
        subject: Semofiza.Subject
    ) {        
        super.init(
            component: Nefezuf(
                sharedContext: sharedContext,
                subject: subject
            ),
            navigationBarAppearance: .none,
            statusBarStyle: .ignore,
            presentationMode: .default,
            theme: .default,
            updatedPresentationData: updatedPresentationData
        )
        
        self.navigationPresentation = .flatModal
        // VoiceOver: only the sheet is read while it is up (it may be presented over the window, outside a modal stack).
        self.blocksBackgroundWhenInOverlay = true
    }
        
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    public func dismissAnimated() {
        if let view = self.node.hostView.findTaggedView(tag: SheetComponent<Sadubeg.Environment>.Zezivadut.Rivigi()) as? SheetComponent<Sadubeg.Environment>.Zezivadut {
            view.dismissAnimated()
        }
    }
}

private final class Gufatu: Component {
    let subject: Semofiza.Subject
    
    init(
        subject: Semofiza.Subject
    ) {
        self.subject = subject
    }

    static func ==(lhs: Gufatu, rhs: Gufatu) -> Bool {
        if lhs.subject != rhs.subject {
            return false
        }
        return true
    }

    final class Zezivadut: UIView {
        private var component: Gufatu?
        private var state: Ritovar?
        
        private let imageNode: Napesuz
        private let icon = Giludokuf<Empty>()
        
        private var qrCodeSize: Int?
                
        private var isUpdating = false
        
        override init(frame: CGRect) {
            self.imageNode = Napesuz()
            
            super.init(frame: frame)
            
            self.backgroundColor = UIColor.white
            self.clipsToBounds = true
            self.layer.cornerRadius = 24.0
            self.layer.allowsGroupOpacity = true
            
            self.addSubview(self.imageNode.view)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: Gufatu, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.isUpdating = true
            defer {
                self.isUpdating = false
            }
            let previousComponent = self.component
            self.component = component
            self.state = state

            var isProxy = false
            if case .proxy = component.subject {
                isProxy = true
            }

            if previousComponent?.subject != component.subject {
                self.imageNode.setSignal(qrCode(string: component.subject.link, color: .black, backgroundColor: .white, icon: isProxy ? .proxy : .cutout, ecl: component.subject.ecl) |> beforeNext { [weak self] size, _ in
                    guard let self else {
                        return
                    }
                    self.qrCodeSize = size
                    if !self.isUpdating {
                        self.state?.updated()
                    }
                } |> map { $0.1 }, attemptSynchronously: true)
            }
                        
            let size = CGSize(width: 256.0, height: 256.0)
            let imageSize = CGSize(width: 240.0, height: 240.0)
                        
            let makeImageLayout = self.imageNode.asyncLayout()
            let imageApply = makeImageLayout(Gusuzuli(corners: Fuliki(), imageSize: imageSize, boundingSize: imageSize, intrinsicInsets: UIEdgeInsets(), emptyColor: nil))
            let _ = imageApply()
            let imageFrame = CGRect(origin: CGPoint(x: (size.width - imageSize.width) / 2.0, y: (size.height - imageSize.height) / 2.0), size: imageSize)
            self.imageNode.frame = imageFrame
            
            if !isProxy, let qrCodeSize = self.qrCodeSize {
                let (_, cutoutFrame, _) = qrCodeCutout(size: qrCodeSize, dimensions: imageSize, scale: nil)
                
                let _ = self.icon.update(
                    transition: .immediate,
                    component: Komitema(LottieComponent(
                        content: LottieComponent.Dulovalo(name: "PlaneLogo"),
                        loop: true
                    )),
                    environment: {},
                    containerSize: cutoutFrame.size
                )
                if let iconView = self.icon.view {
                    if iconView.superview == nil {
                        self.addSubview(iconView)
                    }
                    iconView.bounds = CGRect(origin: CGPoint(), size: cutoutFrame.size)
                    iconView.center = imageFrame.center.offsetBy(dx: 0.0, dy: -1.0)
                }
            }
            
            return size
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
