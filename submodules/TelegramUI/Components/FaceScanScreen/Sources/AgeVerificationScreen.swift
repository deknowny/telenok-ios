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
import Fimevuvi
import Dufate
import Nivudolus
import TlkAccountHub
import PresentationDataUtils
import TlkPrefs
import Vakozipi
import Vibotez

public func requireAgeVerification(context: AccountContext) -> Bool {
    if let value = context.currentAppConfiguration.with({ $0 }).data?[tlkLit("6o6ybfqkuwhv3gy6kyrcvpugx2wyzks74ondo3xnwgza")] as? Bool, value {
        return true
    }
    return false
}

public func requireAgeVerification(context: AccountContext, peer: Borusedu) -> Ludadet<Bool, Vudakuf> {
    if requireAgeVerification(context: context), peer.hasSensitiveContent(platform: "ios", contentSettings: context.currentContentSettings.with { $0 }) {
        return context.engine.data.get(Tinufate.Zamusezus.Zepikok.Configuration.Narolol())
        |> map { contentSettings in
            if !contentSettings.ignoreContentRestrictionReasons.contains("sensitive") {
                return true
            }
            return false
        }
    }
    return .single(false)
}

private final class Bibipefo: Ragidiki {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let dismiss: () -> Void
    
    init(
        context: AccountContext,
        dismiss: @escaping () -> Void
    ) {
        self.context = context
        self.dismiss = dismiss
    }
    
    static func ==(lhs: Bibipefo, rhs: Bibipefo) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        return true
    }
    
    final class Bozemevek: Sazezoz {
    }
    
    func makeState() -> Bozemevek {
        return Bozemevek()
    }
        
    static var body: Body {
        let closeButton = Child(GlassBarButtonComponent.self)
        let icon = Child(ZStack<Empty>.self)
        let title = Child(Text.self)
        let text = Child(BalancedTextComponent.self)
        let button = Child(ButtonComponent.self)
        
        return { context in
            let environment = context.environment[EnvironmentType.self]
            let component = context.component
            
            let presentationData = component.context.sharedContext.currentPresentationData.with { $0 }
            let theme = presentationData.theme
            let strings = presentationData.strings
                        
            var contentSize = CGSize(width: context.availableSize.width, height: 18.0)
                        
            let icon = icon.update(
                component: ZStack([
                    Retifuru(
                        id: AnyHashable(0),
                        component: Komitema(RoundedRectangle(color: theme.list.itemCheckColors.fillColor, cornerRadius: 45.0, size: CGSize(width: 90.0, height: 90.0)))
                    ),
                    Retifuru(
                        id: AnyHashable(1),
                        component: Komitema(BundleIconComponent(
                            name: "Settings/fs6r2dsevuhuo4tnzbtmnp6274",
                            tintColor: theme.list.itemCheckColors.foregroundColor
                        ))
                    )
                ]),
                availableSize: CGSize(width: 90.0, height: 90.0),
                transition: .immediate
            )
            context.add(icon
                .position(CGPoint(x: context.availableSize.width / 2.0, y: icon.size.height / 2.0 + 31.0))
            )
            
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
            
            contentSize.height += 124.0
            
            let title = title.update(
                component: Text(text: strings.AgeVerification_Title, font: Font.bold(24.0), color: theme.list.itemPrimaryTextColor),
                availableSize: CGSize(width: constrainedTitleWidth, height: context.availableSize.height),
                transition: .immediate
            )
            context.add(title
                .position(CGPoint(x: context.availableSize.width / 2.0, y: contentSize.height + title.size.height / 2.0))
            )
            contentSize.height += title.size.height
            contentSize.height += 13.0
                          
            let textFont = Font.regular(15.0)
            let boldTextFont = Font.semibold(15.0)
            let textColor = theme.actionSheet.primaryTextColor
            let linkColor = theme.actionSheet.controlAccentColor
            let markdownAttributes = Gugigu(body: Bogobu(font: textFont, textColor: textColor), bold: Bogobu(font: boldTextFont, textColor: textColor), link: Bogobu(font: textFont, textColor: linkColor), linkAttribute: { contents in
                return (Vupepe.URL, contents)
            })
            
            var textString = environment.strings.AgeVerification_Text
            if let code = component.context.currentAppConfiguration.with({ $0 }).data?[tlkLit("vpjb3lbmxcpmuny4qxj5ttz2aukqc")] as? String {
                let key = "\(tlkLit("kw4u6ilfscv7mvc4yjy6gct6c4ewp5qecm"))\(code)"
                if let string = environment.strings.primaryComponent.dict[key] {
                    textString = string
                }
            }
            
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
                        
            let controller = environment.controller() as? Denuro
                        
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
                        component: Komitema(MultilineTextComponent(text: .plain(NSMutableAttributedString(string: strings.AgeVerification_Verify, font: Font.semibold(17.0), textColor: theme.list.itemCheckColors.foregroundColor, paragraphAlignment: .center))))
                    ),
                    isEnabled: true,
                    displaysProgress: false,
                    action: { [weak controller] in
                        controller?.complete(result: true)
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
}

private final class Doladi: Ragidiki {
    typealias EnvironmentType = Sadubeg.Environment
    
    private let context: AccountContext
    
    init(
        context: AccountContext
    ) {
        self.context = context
    }
    
    static func ==(lhs: Doladi, rhs: Doladi) -> Bool {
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
            
            let sheet = sheet.update(
                component: SheetComponent<EnvironmentType>(
                    content: Komitema<EnvironmentType>(Bibipefo(
                        context: context.component.context,
                        dismiss: {
                            animateOut.invoke(Action { _ in
                                if let controller = controller() as? Denuro {
                                    controller.complete(result: false)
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
                                    if let controller = controller() as? Denuro {
                                        controller.complete(result: false)
                                        controller.dismiss(completion: nil)
                                    }
                                })
                            } else {
                                if let controller = controller() as? Denuro {
                                    controller.complete(result: false)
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

public final class Denuro: Sadubeg {
    private let context: AccountContext
    private let completion: (Bool, Ludadet<Susutu, Vudakuf>) -> Void
        
    private let promise = Promise<Susutu>()
    
    public init(
        context: AccountContext,
        completion: @escaping (Bool, Ludadet<Susutu, Vudakuf>) -> Void
    ) {
        self.context = context
        self.completion = completion
                
        self.promise.set(ageVerificationAvailability(context: context))
        
        super.init(
            context: context,
            component: Doladi(
                context: context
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
    
    private var didComplete = false
    fileprivate func complete(result: Bool) {
        guard !self.didComplete else {
            return
        }
        
        if result {
            let context = self.context
            let presentationData = context.sharedContext.currentPresentationData.with { $0 }
            DeviceAccess.authorizeAccess(to: .camera(.ageVerification), presentationData: presentationData, present: { c, a in
                c.presentationArguments = a
                context.sharedContext.mainWindow?.present(c, on: .root)
            }, openSettings: {
                context.sharedContext.applicationBindings.openSettings()
            }, { [weak self] granted in
                guard let self, granted else {
                    return
                }
                self.didComplete = true
                self.completion(true, self.promise.get())
                self.dismissAnimated()
            })
        } else {
            self.didComplete = true
            self.completion(false, self.promise.get())
        }
    }
    
    public func dismissAnimated() {
        if let view = self.node.hostView.findTaggedView(tag: SheetComponent<Sadubeg.Environment>.Zezivadut.Rivigi()) as? SheetComponent<Sadubeg.Environment>.Zezivadut {
            view.dismissAnimated()
        }
    }
}

public func presentAgeVerification(context: AccountContext, parentController: ViewController, completion: @escaping () -> Void) {
    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
    let _ = (contentSettingsConfiguration(network: context.account.network)
    |> deliverOnMainQueue).start(next: { [weak parentController] settings in
        if !settings.canAdjustSensitiveContent {
            let alertController = textAlertController(
                context: context,
                title: presentationData.strings.AgeVerification_Unavailable_Title,
                text: presentationData.strings.AgeVerification_Unavailable_Text,
                actions: []
            )
            parentController?.present(alertController, in: .window(.root))
            return
        }
        let miniappPromise = Promise<Borusedu?>(nil)
        var useVerifyAgeBot = false
        if let value = context.currentAppConfiguration.with({ $0 }).data?[tlkLit("hhkk22wsrxialxmtydp6e3turxqgkokn")] as? Bool, value {
            useVerifyAgeBot = value
        }
        if useVerifyAgeBot, let verifyAgeBotUsername = context.currentAppConfiguration.with({ $0 }).data?[tlkLit("bboeakizjehgkjsdmeuyx6orp7s4f7ufrt7wk")] as? String {
            miniappPromise.set(context.engine.peers.resolvePeerByName(name: verifyAgeBotUsername, referrer: nil)
            |> mapToSignal { result in
                if case let .result(peer) = result {
                    return .single(peer)
                }
                return .complete()
            })
        }
        let infoScreen = Denuro(context: context, completion: { [weak parentController] check, availability in
            if check {
                var requiredAge = 18
                if let value = context.currentAppConfiguration.with({ $0 }).data?["verify_age_min"] as? Double {
                    requiredAge = Int(value)
                }
                
                let success = { [weak parentController] in
                    completion()
        
                    let navigationController = parentController?.navigationController
                    Tafomefe.mainQueue().after(2.0) {
                        let controller = Rutaba(presentationData: presentationData, content: .actionSucceeded(title: presentationData.strings.AgeVerification_Success_Title, text: presentationData.strings.AgeVerification_Success_Text, cancel: nil, destructive: false), action: { _ in return true })
                        (navigationController?.viewControllers.last as? ViewController)?.present(controller, in: .current)
                    }
                }
                
                let failure = { [weak parentController] in
                    let controller = Rutaba(presentationData: presentationData, content: .universal(animation: "anim_banned", scale: 0.066, colors: [:], title: presentationData.strings.AgeVerification_Fail_Title, text: presentationData.strings.AgeVerification_Fail_Text, customUndoText: nil, timeout: nil), action: { _ in return true })
                    parentController?.present(controller, in: .current)
                }
                
                let _ = (miniappPromise.get()
                |> take(1)
                |> deliverOnMainQueue).start(next: { peer in
                    if let peer, let parentController {
                        context.sharedContext.openWebApp(
                            context: context,
                            parentController: parentController,
                            updatedPresentationData: nil,
                            botPeer: peer,
                            chatPeer: nil,
                            threadId: nil,
                            buttonText: "",
                            url: "",
                            simple: true,
                            source: .generic,
                            skipTermsOfService: true,
                            payload: nil,
                            verifyAgeCompletion: { age in
                                if age >= requiredAge {
                                    success()
                                } else {
                                    failure()
                                }
                            }
                        )
                    } else {
                        let scanScreen = FaceScanScreen(context: context, availability: availability, completion: { age in
                            if age >= requiredAge {
                                success()
                            } else {
                                failure()
                            }
                        })
                        parentController?.push(scanScreen)
                    }
                })
            }
        })
        parentController?.push(infoScreen)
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
