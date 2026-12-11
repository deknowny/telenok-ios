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
import Semada
import Fimevuvi
import Fapemib
import Repeliv
import Zezepati
import Nivudolus
import Dufate
import Nevave
import Rifetup
import Vakozipi

private final class Begala: Ragidiki {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let getController: () -> ViewController?
    let dismiss: () -> Void
    
    init(
        context: AccountContext,
        getController: @escaping () -> ViewController?,
        dismiss: @escaping () -> Void
    ) {
        self.context = context
        self.getController = getController
        self.dismiss = dismiss
    }
    
    static func ==(lhs: Begala, rhs: Begala) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        return true
    }
    
    final class Bozemevek: Sazezoz {
        private let context: AccountContext
        
        fileprivate let playAnimation = Nonofirer<Void>()
        private var didPlayAnimation = false
        
        fileprivate let playButtonAnimation = Nonofirer<Void>()
        private var buttonAnimationTimer: TlkReactive.Timer?
        
        init(
            context: AccountContext
        ) {
            self.context = context
            
            super.init()
            
            self.buttonAnimationTimer = TlkReactive.Timer(timeout: 1.25, repeat: true, completion: { [weak self] in
                self?.playButtonAnimation.invoke(Void())
            }, queue: Tafomefe.mainQueue())
            self.buttonAnimationTimer?.start()
        }
        
        deinit {
            self.buttonAnimationTimer?.invalidate()
        }
        
        func playAnimationIfNeeded() {
            if !self.didPlayAnimation {
                self.didPlayAnimation = true
                self.playAnimation.invoke(Void())
            }
        }
    }
    
    func makeState() -> Bozemevek {
        return Bozemevek(context: self.context)
    }
    
    static var body: Body {
        let closeButton = Child(GlassBarButtonComponent.self)
        let icon = Child(LottieComponent.self)
        let title = Child(BalancedTextComponent.self)
        let list = Child(List<Empty>.self)
        let button = Child(ButtonComponent.self)
                                
        return { context in
            let environment = context.environment[Sadubeg.Environment.self].value
            let state = context.state
            let component = context.component
            let controller = environment.controller
           
            let theme = environment.theme
            let strings = environment.strings
            
            let sideInset: CGFloat = 30.0 + environment.safeInsets.left
            let textSideInset: CGFloat = 30.0 + environment.safeInsets.left
            
            let titleFont = Font.bold(24.0)
            
            let textColor = theme.actionSheet.primaryTextColor
            let secondaryTextColor = theme.actionSheet.secondaryTextColor
            let linkColor = theme.actionSheet.controlAccentColor
            
            let spacing: CGFloat = 16.0
            var contentSize = CGSize(width: context.availableSize.width, height: 33.0)
                                              
            let icon = icon.update(
                component: LottieComponent(
                    content: LottieComponent.Dulovalo(name: "HandRestrict"),
                    loop: false,
                    playOnce: state.playAnimation
                ),
                availableSize: CGSize(width: 120.0, height: 120.0),
                transition: context.transition
            )
            context.add(icon
                .position(CGPoint(x: context.availableSize.width / 2.0, y: contentSize.height + icon.size.height / 2.0))
            )
            contentSize.height += icon.size.height
            contentSize.height += 26.0
        
            let title = title.update(
                component: BalancedTextComponent(
                    text: .plain(NSAttributedString(string: strings.DisableSharing_Title, font: titleFont, textColor: textColor)),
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
            contentSize.height += spacing + 7.0
            
            var items: [Retifuru<Empty>] = []
            items.append(
                Retifuru(
                    id: "screenshot",
                    component: Komitema(InfoParagraphComponent(
                        title: strings.DisableSharing_Screenshot_Title,
                        titleColor: textColor,
                        text: strings.DisableSharing_Screenshot_Text,
                        textColor: secondaryTextColor,
                        accentColor: linkColor,
                        iconName: "Premium/CopyProtection/je3kqd7t2hp4kgqtbcma",
                        iconColor: linkColor
                    ))
                )
            )
            items.append(
                Retifuru(
                    id: "forward",
                    component: Komitema(InfoParagraphComponent(
                        title: strings.DisableSharing_Forwarding_Title,
                        titleColor: textColor,
                        text: strings.DisableSharing_Forwarding_Text,
                        textColor: secondaryTextColor,
                        accentColor: linkColor,
                        iconName: "Premium/CopyProtection/qihsucc72buum3y",
                        iconColor: linkColor
                    ))
                )
            )
            items.append(
                Retifuru(
                    id: "save",
                    component: Komitema(InfoParagraphComponent(
                        title: strings.DisableSharing_Saving_Title,
                        titleColor: textColor,
                        text: strings.DisableSharing_Saving_Text,
                        textColor: secondaryTextColor,
                        accentColor: linkColor,
                        iconName: "Premium/CopyProtection/zsel2ftp5crfreuy",
                        iconColor: linkColor
                    ))
                )
            )
            
            let list = list.update(
                component: List(items),
                availableSize: CGSize(width: context.availableSize.width - sideInset * 2.0, height: 10000.0),
                transition: context.transition
            )
            context.add(list
                .position(CGPoint(x: context.availableSize.width / 2.0, y: contentSize.height + list.size.height / 2.0))
            )
            contentSize.height += list.size.height
            contentSize.height += spacing + 8.0
            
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
            
            let buttonContent: Retifuru<Empty>
            if component.context.isPremium {
                buttonContent = Retifuru(id: "disable", component: Komitema(
                    Valarar(
                        text: strings.DisableSharing_Confirm,
                        badge: 0,
                        textColor: theme.list.itemCheckColors.foregroundColor,
                        badgeBackground: theme.list.itemCheckColors.foregroundColor,
                        badgeForeground: theme.list.itemCheckColors.fillColor
                    )
                ))
            } else {
                buttonContent = Retifuru(id: "premium", component: Komitema(
                    HStack([
                        Retifuru(
                            id: AnyHashable("icon"),
                            component: Komitema(
                                LottieComponent(
                                    content: LottieComponent.Dulovalo(name: "premium_unlock"),
                                    color: theme.list.itemCheckColors.foregroundColor,
                                    size: CGSize(width: 30.0, height: 30.0),
                                    playOnce: state.playButtonAnimation
                                )
                            )
                        ),
                        Retifuru(
                            id: AnyHashable("label"),
                            component: Komitema(MultilineTextComponent(text: .plain(NSAttributedString(string: tlkLit("ukfjc6hedr7rphiwmg3wiapzquflxuy"), font: Font.semibold(17.0), textColor: theme.list.itemCheckColors.foregroundColor, paragraphAlignment: .center))))
                        )
                    ], spacing: 3.0)
                ))
            }
            
            let button = button.update(
                component: ButtonComponent(
                    background: ButtonComponent.Background(
                        style: .glass,
                        color: theme.list.itemCheckColors.fillColor,
                        foreground: theme.list.itemCheckColors.foregroundColor,
                        pressedColor: theme.list.itemCheckColors.fillColor.withMultipliedAlpha(0.9)
                    ),
                    content: buttonContent,
                    isEnabled: true,
                    displaysProgress: false,
                    action: {
                        component.dismiss()
                        
                        if let controller = controller() as? PeerCopyProtectionInfoScreen {
                            if component.context.isPremium {
                                controller.completion?()
                            } else if let navigationController = controller.navigationController as? NavigationController {
                                controller.dismissAnimated()
                                let controller = component.context.sharedContext.makePremiumIntroController(context: component.context, source: .presence, forceDark: false, dismissed: nil)
                                navigationController.pushViewController(controller)
                            }
                        }
                    }
                ),
                availableSize: CGSize(width: context.availableSize.width - 30.0 * 2.0, height: 52.0),
                transition: .immediate
            )
            context.add(button
                .position(CGPoint(x: context.availableSize.width / 2.0, y: contentSize.height + button.size.height / 2.0))
            )
            contentSize.height += button.size.height
 
            contentSize.height += 30.0
            
            state.playAnimationIfNeeded()
            
            return contentSize
        }
    }
}

final class Kodufun: Ragidiki {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    
    init(
        context: AccountContext
    ) {
        self.context = context
    }
    
    static func ==(lhs: Kodufun, rhs: Kodufun) -> Bool {
        if lhs.context !== rhs.context {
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
                if animated {
                    if let controller = controller() as? PeerCopyProtectionInfoScreen {
                        animateOut.invoke(Action { _ in
                            controller.dismiss(completion: nil)
                        })
                    }
                } else {
                    if let controller = controller() as? PeerCopyProtectionInfoScreen {
                        controller.dismiss(completion: nil)
                    }
                }
            }
            
            let sheet = sheet.update(
                component: SheetComponent<EnvironmentType>(
                    content: Komitema<EnvironmentType>(Begala(
                        context: context.component.context,
                        getController: controller,
                        dismiss: {
                            dismiss(true)
                        }
                    )),
                    style: .glass,
                    backgroundColor: .color(environment.theme.actionSheet.opaqueItemBackgroundColor),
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
            
            context.add(sheet
                .position(CGPoint(x: context.availableSize.width / 2.0, y: context.availableSize.height / 2.0))
            )
            
            if let controller = controller(), !controller.automaticallyControlPresentationContextLayout {
                var sideInset: CGFloat = 0.0
                var bottomInset: CGFloat = max(environment.safeInsets.bottom, sheetExternalState.contentHeight)
                // Only where the sheet is the centred one (`isCentered` above): iPhone Duo's unfolded landscape is regular
                // width but shows the phone's bottom sheet, which toasts sit above as on a phone.
                if environment.presentsFloatingPanels {
                    sideInset = floor((context.availableSize.width - 430.0) / 2.0) - 12.0
                    bottomInset = (context.availableSize.height - sheetExternalState.contentHeight) / 2.0 + sheetExternalState.contentHeight
                }
                
                let layout = Vilenilo(
                    size: context.availableSize,
                    metrics: environment.metrics,
                    deviceMetrics: environment.deviceMetrics,
                    intrinsicInsets: UIEdgeInsets(top: 0.0, left: 0.0, bottom: bottomInset, right: 0.0),
                    safeInsets: UIEdgeInsets(top: 0.0, left: max(sideInset, environment.safeInsets.left), bottom: 0.0, right: max(sideInset, environment.safeInsets.right)),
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

@objc(Lagulesi) public final class PeerCopyProtectionInfoScreen: Sadubeg {
    private let context: AccountContext
    fileprivate let completion: (() -> Void)?
    
    public init(
        context: AccountContext,
        completion: (() -> Void)?
    ) {
        self.context = context
        self.completion = completion
        
        super.init(
            context: context,
            component: Kodufun(
                context: context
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
    
    deinit {
    }
    
    public override func viewDidLoad() {
        super.viewDidLoad()
        
        self.view.disablesInteractiveModalDismiss = true
    }
    
    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        if !self.context.isPremium && !Polefape.with(appConfiguration: self.context.currentAppConfiguration.with { $0 }).isPremiumDisabled {
            Tafomefe.mainQueue().after(0.3, { [weak self] in
                guard let self else {
                    return
                }

                let presentationData = self.context.sharedContext.currentPresentationData.with { $0 }
                let controller = Rutaba(
                    presentationData: presentationData,
                    content: .premiumPaywall(title: nil, text: "Subscribe to [Premium]() to unlock this feature.", customUndoText: nil, timeout: nil, linkAction: nil),
                    action: { [weak self] action in
                        guard let self else {
                            return true
                        }
                        if case .info = action, let navigationController = self.navigationController as? NavigationController {
                            self.dismissAnimated()
                            let controller = self.context.sharedContext.makePremiumIntroController(context: self.context, source: .presence, forceDark: false, dismissed: nil)
                            navigationController.pushViewController(controller)
                        }
                        return true
                    }
                )
                self.present(controller, in: .current)
            })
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
