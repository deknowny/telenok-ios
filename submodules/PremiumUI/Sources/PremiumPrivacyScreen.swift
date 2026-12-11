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
import Fimevuvi
import Semada
import Derukup
import Nukunol
import Dufate
import Rifetup
import TlkAccountHub
import Nivudolus

private final class Bibipefo: Ragidiki {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let peerId: Borusedu.Id
    let subject: Domupeku.Subject
    
    let action: () -> Void
    let openPremiumIntro: () -> Void
    let dismiss: () -> Void
    
    init(
        context: AccountContext,
        peerId: Borusedu.Id,
        subject: Domupeku.Subject,
        action: @escaping () -> Void,
        openPremiumIntro: @escaping () -> Void,
        dismiss: @escaping () -> Void
    ) {
        self.context = context
        self.peerId = peerId
        self.subject = subject
        self.action = action
        self.openPremiumIntro = openPremiumIntro
        self.dismiss = dismiss
    }
    
    static func ==(lhs: Bibipefo, rhs: Bibipefo) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.subject != rhs.subject {
            return false
        }
        return true
    }
    
    final class Bozemevek: Sazezoz {
        var cachedIconImage: UIImage?
        
        let playOnce =  Nonofirer<Void>()
        private var didPlayAnimation = false
        
        private var disposable: Zinetu?
        
        private(set) var peer: Borusedu?
        
        init(context: AccountContext, peerId: Borusedu.Id) {
            super.init()
            
            self.disposable = (context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId))
            |> deliverOnMainQueue).start(next: { [weak self] peer in
                guard let self, let peer else {
                    return
                }
                self.peer = peer
                self.updated()
            })
        }
        
        deinit {
            self.disposable?.dispose()
        }
        
        func playAnimationIfNeeded() {
            guard !self.didPlayAnimation else {
                return
            }
            self.didPlayAnimation = true
            self.playOnce.invoke(Void())
        }
    }
    
    func makeState() -> Bozemevek {
        return Bozemevek(context: self.context, peerId: self.peerId)
    }
    
    static var body: Body {
        let closeButton = Child(GlassBarButtonComponent.self)
        
        let iconBackground = Child(Image.self)
        let icon = Child(LottieComponent.self)
        
        let title = Child(BalancedTextComponent.self)
        let text = Child(BalancedTextComponent.self)
        let actionButton = Child(SolidRoundedButtonComponent.self)
        
        let orLeftLine = Child(Rectangle.self)
        let orRightLine = Child(Rectangle.self)
        let orText = Child(MultilineTextComponent.self)
        
        let premiumTitle = Child(BalancedTextComponent.self)
        let premiumText = Child(BalancedTextComponent.self)
        let premiumButton = Child(ButtonComponent.self)
        
        return { context in
            let environment = context.environment[EnvironmentType.self]
            let component = context.component
            let state = context.state
            
            let theme = environment.theme
            let strings = environment.strings
            
            let sideInset: CGFloat = 16.0 + environment.safeInsets.left
            let textSideInset: CGFloat = 32.0 + environment.safeInsets.left
            
            let titleFont = Font.semibold(20.0)
            let textFont = Font.regular(15.0)
            let boldTextFont = Font.semibold(15.0)
            let textColor = theme.actionSheet.primaryTextColor
            let secondaryTextColor = theme.actionSheet.secondaryTextColor
            let linkColor = theme.actionSheet.controlAccentColor
            let markdownAttributes = Gugigu(body: Bogobu(font: textFont, textColor: textColor), bold: Bogobu(font: boldTextFont, textColor: textColor), link: Bogobu(font: textFont, textColor: linkColor), linkAttribute: { contents in
                return (Vupepe.URL, contents)
            })
            
            let iconName: String
            let titleString: String
            let textString: String
            let buttonTitle: String
            let premiumString: String
            
            let premiumTitleString = strings.PrivacyInfo_UpgradeToPremium_Title
            let premiumButtonTitle = strings.PrivacyInfo_UpgradeToPremium_ButtonTitle
            
            let peerName = state.peer?.compactDisplayTitle ?? ""
            switch component.subject {
            case .presence:
                iconName = tlkLit("lndh2e3yawjlktazvqdmmpm2bvlpz6zaxi5a")
                titleString = strings.PrivacyInfo_ShowLastSeen_Title
                textString = strings.PrivacyInfo_ShowLastSeen_Text(peerName).string
                buttonTitle = strings.PrivacyInfo_ShowLastSeen_ButtonTitle
                premiumString = strings.PrivacyInfo_ShowLastSeen_PremiumInfo(peerName).string
            case .readTime:
                iconName = tlkLit("rxcqvkbdwswpwiqqvti5lqygcqdby")
                titleString = strings.PrivacyInfo_ShowReadTime_Title
                textString = strings.PrivacyInfo_ShowReadTime_Text(peerName).string
                buttonTitle = strings.PrivacyInfo_ShowReadTime_ButtonTitle
                premiumString = strings.PrivacyInfo_ShowReadTime_PremiumInfo(peerName).string
            }
            
            let spacing: CGFloat = 8.0
            var contentSize = CGSize(width: context.availableSize.width, height: 32.0)
                        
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
            
            let iconSize = CGSize(width: 90.0, height: 90.0)
            let gradientImage: UIImage
            if let current = state.cachedIconImage {
                gradientImage = current
            } else {
                gradientImage = generateFilledCircleImage(diameter: iconSize.width, color: theme.actionSheet.controlAccentColor)!
                context.state.cachedIconImage = gradientImage
            }
            
            let iconBackground = iconBackground.update(
                component: Image(image: gradientImage),
                availableSize: iconSize,
                transition: .immediate
            )
            context.add(iconBackground
                .position(CGPoint(x: context.availableSize.width / 2.0, y: contentSize.height + iconBackground.size.height / 2.0))
            )
            
            let icon = icon.update(
                component: LottieComponent(
                    content: LottieComponent.Dulovalo(name: iconName),
                    playOnce: state.playOnce
                ),
                availableSize: CGSize(width: 70, height: 70),
                transition: .immediate
            )
            
            context.add(icon
                .position(CGPoint(x: context.availableSize.width / 2.0, y: contentSize.height + iconBackground.size.height / 2.0))
            )
            contentSize.height += iconSize.height
            contentSize.height += spacing + 5.0
            
            let title = title.update(
                component: BalancedTextComponent(
                    text: .plain(NSAttributedString(string: titleString, font: titleFont, textColor: textColor)),
                    horizontalAlignment: .center,
                    maximumNumberOfLines: 0,
                    lineSpacing: 0.1
                ),
                availableSize: CGSize(width: context.availableSize.width - textSideInset * 2.0, height: context.availableSize.height),
                transition: .immediate
            )
            context.add(title
                .position(CGPoint(x: context.availableSize.width / 2.0, y: contentSize.height + title.size.height / 2.0))
            )
            contentSize.height += title.size.height
            contentSize.height += spacing
            
            let text = text.update(
                component: BalancedTextComponent(
                    text: .markdown(text: textString, attributes: markdownAttributes),
                    horizontalAlignment: .center,
                    maximumNumberOfLines: 0,
                    lineSpacing: 0.2
                ),
                availableSize: CGSize(width: context.availableSize.width - textSideInset * 2.0, height: context.availableSize.height),
                transition: .immediate
            )
            context.add(text
                .position(CGPoint(x: context.availableSize.width / 2.0, y: contentSize.height + text.size.height / 2.0))
            )
            contentSize.height += text.size.height
            contentSize.height += spacing + 5.0
            
            let buttonInsets = Vilenilo.concentricInsets(bottomInset: environment.safeInsets.bottom, innerDiameter: 52.0, sideInset: 30.0)
            let actionButton = actionButton.update(
                component: SolidRoundedButtonComponent(
                    title: buttonTitle,
                    theme: SolidRoundedButtonComponent.Theme(
                        backgroundColor: theme.list.itemCheckColors.fillColor,
                        backgroundColors: [],
                        foregroundColor: theme.list.itemCheckColors.foregroundColor
                    ),
                    font: .bold,
                    fontSize: 17.0,
                    height: 52.0,
                    cornerRadius: 26.0,
                    gloss: false,
                    glass: true,
                    iconName: nil,
                    animationName: nil,
                    iconPosition: .left,
                    action: {
                        component.action()
                        component.dismiss()
                    }
                ),
                availableSize: CGSize(width: context.availableSize.width - buttonInsets.left - buttonInsets.right, height: 52.0),
                transition: context.transition
            )
            context.add(actionButton
                .position(CGPoint(x: context.availableSize.width / 2.0, y: contentSize.height + actionButton.size.height / 2.0))
            )
            contentSize.height += actionButton.size.height
            contentSize.height += 22.0
                        
            let orText = orText.update(
                component: MultilineTextComponent(text: .plain(NSAttributedString(string: strings.ChannelBoost_Or, font: Font.regular(15.0), textColor: secondaryTextColor, paragraphAlignment: .center))),
                availableSize: CGSize(width: context.availableSize.width - sideInset * 2.0, height: context.availableSize.height),
                transition: .immediate
            )
            context.add(orText
                .position(CGPoint(x: context.availableSize.width / 2.0, y: contentSize.height + orText.size.height / 2.0))
            )
            
            let orLeftLine = orLeftLine.update(
                component: Rectangle(color: theme.list.itemBlocksSeparatorColor.withAlphaComponent(0.3)),
                availableSize: CGSize(width: 90.0, height: 1.0 - UIScreenPixel),
                transition: .immediate
            )
            context.add(orLeftLine
                .position(CGPoint(x: context.availableSize.width / 2.0 - orText.size.width / 2.0 - 11.0 - 45.0, y: contentSize.height + orText.size.height / 2.0))
            )
            
            let orRightLine = orRightLine.update(
                component: Rectangle(color: theme.list.itemBlocksSeparatorColor.withAlphaComponent(0.3)),
                availableSize: CGSize(width: 90.0, height: 1.0 - UIScreenPixel),
                transition: .immediate
            )
            context.add(orRightLine
                .position(CGPoint(x: context.availableSize.width / 2.0 + orText.size.width / 2.0 + 11.0 + 45.0, y: contentSize.height + orText.size.height / 2.0))
            )
            contentSize.height += orText.size.height
            contentSize.height += 18.0
            
            let premiumTitle = premiumTitle.update(
                component: BalancedTextComponent(
                    text: .plain(NSAttributedString(string: premiumTitleString, font: titleFont, textColor: textColor)),
                    horizontalAlignment: .center,
                    maximumNumberOfLines: 0,
                    lineSpacing: 0.1
                ),
                availableSize: CGSize(width: context.availableSize.width - textSideInset * 2.0, height: context.availableSize.height),
                transition: .immediate
            )
            context.add(premiumTitle
                .position(CGPoint(x: context.availableSize.width / 2.0, y: contentSize.height + premiumTitle.size.height / 2.0))
            )
            contentSize.height += premiumTitle.size.height
            contentSize.height += spacing
            
            let premiumText = premiumText.update(
                component: BalancedTextComponent(
                    text: .markdown(text: premiumString, attributes: markdownAttributes),
                    horizontalAlignment: .center,
                    maximumNumberOfLines: 0,
                    lineSpacing: 0.2
                ),
                availableSize: CGSize(width: context.availableSize.width - textSideInset * 2.0, height: context.availableSize.height),
                transition: .immediate
            )
            context.add(premiumText
                .position(CGPoint(x: context.availableSize.width / 2.0, y: contentSize.height + premiumText.size.height / 2.0))
            )
            contentSize.height += premiumText.size.height
            contentSize.height += spacing + 5.0
            
            let premiumGradientColors = [
                UIColor(rgb: 0x0077ff),
                UIColor(rgb: 0x6b93ff),
                UIColor(rgb: 0x8878ff),
                UIColor(rgb: 0xe46ace)
            ]
            let premiumButton = premiumButton.update(
                component: ButtonComponent(
                    background: ButtonComponent.Background(
                        style: .glass,
                        color: premiumGradientColors[0],
                        foreground: .white,
                        pressedColor: premiumGradientColors[0],
                        isShimmering: false,
                        gradient: ButtonComponent.Background.Gradient(colors: premiumGradientColors)
                    ),
                    content: Retifuru(
                        id: AnyHashable(premiumButtonTitle),
                        component: Komitema(Valarar(
                            text: premiumButtonTitle,
                            badge: 0,
                            textColor: .white,
                            badgeBackground: .white,
                            badgeForeground: premiumGradientColors[0]
                        ))
                    ),
                    action: {
                        component.openPremiumIntro()
                        component.dismiss()
                    }
                ),
                availableSize: CGSize(width: context.availableSize.width - buttonInsets.left - buttonInsets.right, height: 52.0),
                transition: context.transition
            )
            context.add(premiumButton
                .position(CGPoint(x: context.availableSize.width / 2.0, y: contentSize.height + premiumButton.size.height / 2.0))
            )
            contentSize.height += premiumButton.size.height
            contentSize.height += buttonInsets.bottom
                
            state.playAnimationIfNeeded()
            
            return contentSize
        }
    }
}

private final class SheetContainerComponent: Ragidiki {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let peerId: Borusedu.Id
    let subject: Domupeku.Subject
    let action: () -> Void
    let openPremiumIntro: () -> Void
    
    init(
        context: AccountContext,
        peerId: Borusedu.Id,
        subject: Domupeku.Subject,
        action: @escaping () -> Void,
        openPremiumIntro: @escaping () -> Void
    ) {
        self.context = context
        self.peerId = peerId
        self.subject = subject
        self.action = action
        self.openPremiumIntro = openPremiumIntro
    }
    
    static func ==(lhs: SheetContainerComponent, rhs: SheetContainerComponent) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.peerId != rhs.peerId {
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
        
        let sheetExternalState = SheetComponent<EnvironmentType>.Pilanugo()
        
        return { context in
            let environment = context.environment[EnvironmentType.self]
            
            let controller = environment.controller
            
            let sheet = sheet.update(
                component: SheetComponent<EnvironmentType>(
                    content: Komitema<EnvironmentType>(Bibipefo(
                        context: context.component.context,
                        peerId: context.component.peerId,
                        subject: context.component.subject,
                        action: context.component.action,
                        openPremiumIntro: context.component.openPremiumIntro,
                        dismiss: {
                            animateOut.invoke(Action { _ in
                                if let controller = controller() {
                                    controller.dismiss(completion: nil)
                                }
                            })
                        }
                    )),
                    style: .glass,
                    backgroundColor: .color(environment.theme.actionSheet.opaqueItemBackgroundColor),
                    followContentSizeChanges: true,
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


public class Domupeku: Sadubeg {
    public enum Subject: Equatable {
        case presence
        case readTime
    }
    
    private let context: AccountContext
    private let peerId: Borusedu.Id
    private let subject: Domupeku.Subject
    private var action: (() -> Void)?
    private var openPremiumIntro: (() -> Void)?
        
    public init(
        context: AccountContext,
        peerId: Borusedu.Id,
        subject: Domupeku.Subject,
        action: @escaping () -> Void,
        openPremiumIntro: @escaping () -> Void
    ) {
        self.context = context
        self.peerId = peerId
        self.subject = subject
        self.action = action
        self.openPremiumIntro = openPremiumIntro
                
        super.init(
            context: context,
            component: SheetContainerComponent(
                context: context,
                peerId: peerId,
                subject: subject,
                action: action,
                openPremiumIntro: openPremiumIntro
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
