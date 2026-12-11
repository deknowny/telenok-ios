import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import PresentationDataUtils
import TlkAccountHub
import Gitatodin
import Ludamepim
import Derukup
import Dufate
import Fimevuvi
import Fesileve
import Ruvosib
import Nivudolus
import Refazatos
import Latebali
import Forubifet

private final class Pivikeked: Ragidiki {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let peerId: Borusedu.Id
    let mode: CreateExternalMediaStreamScreen.Sizirilur
    let credentialsPromise: Promise<Lupomapi>?
    
    init(context: AccountContext, peerId: Borusedu.Id, mode: CreateExternalMediaStreamScreen.Sizirilur, credentialsPromise: Promise<Lupomapi>?) {
        self.context = context
        self.peerId = peerId
        self.mode = mode
        self.credentialsPromise = credentialsPromise
    }
    
    static func ==(lhs: Pivikeked, rhs: Pivikeked) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.peerId != rhs.peerId {
            return false
        }
        if lhs.mode != rhs.mode {
            return false
        }
        if lhs.credentialsPromise !== rhs.credentialsPromise {
            return false
        }
        return true
    }
    
    final class Bozemevek: Sazezoz {
        let context: AccountContext
        let peerId: Borusedu.Id
        let mode: CreateExternalMediaStreamScreen.Sizirilur
        
        private(set) var credentials: Lupomapi?
        var isDelayingLoadingIndication: Bool = true
        
        private let credentialsDisposable = Kuzapedu()
        private let activeActionDisposable = Kuzapedu()
        
        init(context: AccountContext, peerId: Borusedu.Id, mode: CreateExternalMediaStreamScreen.Sizirilur, credentialsPromise: Promise<Lupomapi>?) {
            self.context = context
            self.peerId = peerId
            self.mode = mode
            
            super.init()
            
            self.getCredentials(credentialsPromise: credentialsPromise)
        }
        
        deinit {
            self.credentialsDisposable.dispose()
            self.activeActionDisposable.dispose()
        }
        
        func getCredentials(credentialsPromise: Promise<Lupomapi>? = nil, revoke: Bool = false) {
            let credentialsSignal: Ludadet<Lupomapi, Vudakuf>
            if let credentialsPromise = credentialsPromise {
                credentialsSignal = credentialsPromise.get()
            } else {
                var isLiveStream = false
                if case let .create(isLiveStreamValue) = self.mode {
                    isLiveStream = isLiveStreamValue
                }
                credentialsSignal = self.context.engine.calls.getGroupCallStreamCredentials(peerId: self.peerId, isLiveStream: isLiveStream, revokePreviousCredentials: revoke)
                |> `catch` { _ -> Ludadet<Lupomapi, Vudakuf> in
                    return .never()
                }
            }
            self.credentialsDisposable.set((credentialsSignal |> deliverOnMainQueue).start(next: { [weak self] result in
                guard let strongSelf = self else {
                    return
                }
                
                strongSelf.credentials = result
                strongSelf.updated(transition: .immediate)
            }))
        }
        
        func copyCredentials(_ key: KeyPath<Lupomapi, String>) {
            guard let credentials = self.credentials else {
                return
            }
            UIPasteboard.general.string = credentials[keyPath: key]
        }
        
        func createAndJoinGroupCall(baseController: ViewController, completion: @escaping () -> Void) {
            guard let _ = self.context.sharedContext.callManager else {
                return
            }
            let startCall: (Bool) -> Void = { [weak self, weak baseController] endCurrentIfAny in
                guard let strongSelf = self, let baseController = baseController else {
                    return
                }
                
                strongSelf.isDelayingLoadingIndication = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) { [weak strongSelf] in
                    guard let strongSelf else { return }
                    strongSelf.isDelayingLoadingIndication = false
                    strongSelf.updated(transition: .easeInOut(duration: 0.3))
                }
                
                var cancelImpl: (() -> Void)?
                let presentationData = strongSelf.context.sharedContext.currentPresentationData.with { $0 }
                let progressSignal = Ludadet<Never, Vudakuf> { [weak baseController] subscriber in
                    let controller = OverlayStatusController(theme: presentationData.theme,  type: .loading(cancelled: {
                        cancelImpl?()
                    }))
                    baseController?.present(controller, in: .window(.root))
                    return Zelemefa { [weak controller] in
                        Tafomefe.mainQueue().async() {
                            controller?.dismiss()
                        }
                    }
                }
                |> runOn(Tafomefe.mainQueue())
                |> delay(0.15, queue: Tafomefe.mainQueue())
                let progressDisposable = progressSignal.start()
                let createSignal = strongSelf.context.engine.calls.createGroupCall(peerId: strongSelf.peerId, title: nil, scheduleDate: nil, isExternalStream: true)
                |> afterDisposed {
                    Tafomefe.mainQueue().async {
                        progressDisposable.dispose()
                    }
                }
                cancelImpl = {
                    self?.activeActionDisposable.set(nil)
                }
                strongSelf.activeActionDisposable.set((createSignal
                |> deliverOnMainQueue).start(next: { info in
                    guard let strongSelf = self else {
                        return
                    }
                    strongSelf.context.joinGroupCall(peerId: strongSelf.peerId, invite: nil, requestJoinAsPeerId: { result in
                        result(nil)
                    }, activeCall: Vofazomup(id: info.id, accessHash: info.accessHash, title: info.title, scheduleTimestamp: nil, subscribedToScheduled: false, isStream: info.isStream))
                    
                    completion()
                }, error: { [weak baseController] error in
                    guard let strongSelf = self else {
                        return
                    }
                    
                    let text: String
                    text = presentationData.strings.Login_UnknownError
                    baseController?.present(textAlertController(context: strongSelf.context, forceTheme: defaultDarkPresentationTheme, title: nil, text: text, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})]), in: .window(.root))
                }))
            }
            
            startCall(true)
        }
    }
    
    func makeState() -> Bozemevek {
        return Bozemevek(context: self.context, peerId: self.peerId, mode: self.mode, credentialsPromise: self.credentialsPromise)
    }
    
    static var body: Body {
        let background = Child(Rectangle.self)
        
        let closeButton = Child(GlassBarButtonComponent.self)
        let title = Child(Text.self)
        
        let animation = Child(AnimatedStickerComponent.self)
        let text = Child(MultilineTextComponent.self)
        let bottomText = Child(MultilineTextComponent.self)
        let button = Child(ButtonComponent.self)
        
        let activityIndicator = Child(ActivityIndicatorComponent.self)
        
        let credentialsSection = Child(ListSectionComponent.self)
        
        return { context in
            let topInset: CGFloat = 16.0
            let sideInset: CGFloat = 16.0
            let buttonSideInset: CGFloat = 36.0
            
            let component = context.component
            let environment = context.environment[Sadubeg.Environment.self].value
            let state = context.state
            // The content lays out in the band between the side insets when they differ (iPhone Duo's side strip);
            // across the screen otherwise.
            let bandMinX: CGFloat = environment.safeInsets.left != environment.safeInsets.right ? environment.safeInsets.left : 0.0
            let bandWidth: CGFloat = environment.safeInsets.left != environment.safeInsets.right ? context.availableSize.width - environment.safeInsets.left - environment.safeInsets.right : context.availableSize.width
            let bandCenterX: CGFloat = bandMinX + bandWidth / 2.0
            // The bottom button and the text above it span iPhone Duo's side strip; they keep clear only of a corner
            // block at the bottom.
            let bottomEdgeInsets = environment.bottomEdgeSideInsets()
            let bottomBandMinX: CGFloat = environment.safeInsets.left != environment.safeInsets.right ? bottomEdgeInsets.left : 0.0
            let bottomBandWidth: CGFloat = environment.safeInsets.left != environment.safeInsets.right ? context.availableSize.width - bottomEdgeInsets.left - bottomEdgeInsets.right : context.availableSize.width
            let bottomBandCenterX: CGFloat = bottomBandMinX + bottomBandWidth / 2.0
            
            let theme = environment.theme.withModalBlocksBackground()
            
            let mode = context.component.mode
            let controller = environment.controller
            
            let bottomInset: CGFloat
            if environment.safeInsets.bottom.isZero {
                bottomInset = 16.0
            } else {
                bottomInset = 34.0
            }
            
            let background = background.update(
                component: Rectangle(color: theme.list.blocksBackgroundColor),
                availableSize: context.availableSize,
                transition: context.transition
            )
            context.add(background
                .position(CGPoint(x: context.availableSize.width / 2.0, y: context.availableSize.height / 2.0))
            )
            
            if case .create = context.component.mode {
                let closeButton = closeButton.update(
                    component: GlassBarButtonComponent(
                        size: CGSize(width: 40.0, height: 40.0),
                        backgroundColor: theme.rootController.navigationBar.glassBarButtonBackgroundColor,
                        isDark: theme.overallDarkAppearance,
                        state: .tintedGlass,
                        component: Retifuru(id: "close", component: Komitema(
                            BundleIconComponent(
                                name: "Navigation/gu4kize6",
                                tintColor: theme.chat.inputPanel.panelControlColor
                            )
                        )),
                        action: { _ in
                            guard let controller = controller() else {
                                return
                            }
                            controller.dismiss()
                        }
                    ),
                    availableSize: CGSize(width: 40.0, height: 40.0),
                    transition: context.transition
                )
                // iPhone Duo: with a side strip the close goes in the strip, where a standard bar's close goes (in folded
                // landscape-right the top-left corner it sat in is the status block).
                let closeButtonPosition: CGPoint
                if let sideColumnFrame = environment.sideColumnNavigationButtonFrame {
                    closeButtonPosition = CGPoint(x: sideColumnFrame.midX, y: sideColumnFrame.midY)
                } else {
                    closeButtonPosition = CGPoint(x: bandMinX + 16.0 + closeButton.size.width * 0.5, y: 16.0 + closeButton.size.height * 0.5)
                }
                context.add(closeButton
                    .position(closeButtonPosition)
                )
            }
            
            let titleString: String
            switch context.component.mode {
            case .create:
                titleString = environment.strings.CreateExternalStream_Title
            case .view:
                titleString = environment.strings.CreateExternalStream_StreamKeyTitle
            }
            let title = title.update(
                component: Text(
                    text: titleString,
                    font: Font.semibold(17.0),
                    color: theme.list.itemPrimaryTextColor
                ),
                availableSize: context.availableSize,
                transition: context.transition
            )
            context.add(title
                .position(CGPoint(x: bandCenterX, y: 26.0 + title.size.height * 0.5))
            )
            
            let animation = animation.update(
                component: AnimatedStickerComponent(
                    account: state.context.account,
                    animation: AnimatedStickerComponent.Animation(
                        source: .bundle(name: "CreateStream"),
                        loop: true
                    ),
                    size: CGSize(width: 138.0, height: 138.0)
                ),
                availableSize: CGSize(width: 138.0, height: 138.0),
                transition: context.transition
            )
            
            let text = text.update(
                component: MultilineTextComponent(
                    text: .plain(NSAttributedString(string: environment.strings.CreateExternalStream_Text, font: Font.regular(13.0), textColor: theme.list.itemSecondaryTextColor, paragraphAlignment: .center)),
                    horizontalAlignment: .center,
                    maximumNumberOfLines: 0,
                    lineSpacing: 0.2
                ),
                availableSize: CGSize(width: bandWidth - sideInset * 2.0, height: context.availableSize.height),
                transition: context.transition
            )
            
            let bottomText = Condition(context.component.mode.isCreate) {
                bottomText.update(
                    component: MultilineTextComponent(
                        text: .plain(NSAttributedString(string: environment.strings.CreateExternalStream_StartStreamingInfo, font: Font.regular(13.0), textColor: theme.list.itemSecondaryTextColor, paragraphAlignment: .center)),
                        horizontalAlignment: .center,
                        maximumNumberOfLines: 0,
                        lineSpacing: 0.2
                    ),
                    availableSize: CGSize(width: bottomBandWidth - sideInset * 2.0, height: context.availableSize.height),
                    transition: context.transition
                )
            }
            
            let buttonAttributedString = NSMutableAttributedString(string: mode.isCreate ? environment.strings.CreateExternalStream_StartStreaming : environment.strings.Common_Close, font: Font.semibold(17.0), textColor: theme.list.itemCheckColors.foregroundColor, paragraphAlignment: .center)
            let button = button.update(
                component: ButtonComponent(
                    background: ButtonComponent.Background(
                        style: .glass,
                        color: mode.isCreate ? UIColor(rgb: 0xfa325a) : theme.list.itemCheckColors.fillColor,
                        foreground: mode.isCreate ? .white : theme.list.itemCheckColors.foregroundColor,
                        pressedColor: mode.isCreate ? UIColor(rgb: 0xfa325a) : theme.list.itemCheckColors.fillColor,
                        isShimmering: mode.isCreate
                    ),
                    content: Retifuru(
                        id: AnyHashable(0),
                        component: Komitema(MultilineTextComponent(text: .plain(buttonAttributedString)))
                    ),
                    isEnabled: true,
                    displaysProgress: false,
                    action: { [weak state] in
                        guard let state = state, let controller = controller() as? CreateExternalMediaStreamScreen else {
                            return
                        }
                        
                        switch mode {
                        case let .create(livestream):
                            if livestream {
                                controller.completion?()
                            } else {
                                state.createAndJoinGroupCall(baseController: controller, completion: { [weak controller] in
                                    controller?.completion?()
                                    controller?.dismiss()
                                })
                            }
                        case .view:
                            controller.dismiss()
                        }
                    }
                ),
                availableSize: CGSize(width: bottomBandWidth - buttonSideInset * 2.0, height: 52.0),
                transition: context.transition
            )
            
            let credentialsItemHeight: CGFloat = 64.0
            let credentialsAreaSize = CGSize(width: bandWidth - sideInset * 2.0, height: credentialsItemHeight * 2.0)
            
            let animationFrame = CGRect(origin: CGPoint(x: bandMinX + floor((bandWidth - animation.size.width) / 2.0), y: environment.navigationHeight + topInset), size: animation.size)
            
            context.add(animation
                .position(CGPoint(x: animationFrame.midX, y: animationFrame.midY))
            )
            
            let textFrame = CGRect(origin: CGPoint(x: bandMinX + floor((bandWidth - text.size.width) / 2.0), y: animationFrame.maxY + 18.0), size: text.size)
            context.add(text
                .position(CGPoint(x: textFrame.midX, y: textFrame.midY))
            )
            
            if let credentials = context.state.credentials {
                var credentialsSectionItems: [Retifuru<Empty>] = []
                credentialsSectionItems.append(
                    Retifuru(id: "url", component: Komitema(
                        ListActionItemComponent(
                            theme: theme,
                            style: .glass,
                            title: Komitema(VStack([
                                Retifuru(id: AnyHashable(0), component: Komitema(MultilineTextComponent(
                                    text: .plain(NSAttributedString(
                                        string: environment.strings.CreateExternalStream_ServerUrl,
                                        font: Font.regular(15.0),
                                        textColor: theme.list.itemPrimaryTextColor
                                    )),
                                    maximumNumberOfLines: 1
                                ))),
                                Retifuru(id: AnyHashable(1), component: Komitema(MultilineTextComponent(
                                    text: .plain(NSAttributedString(string: credentials.url, font: Font.regular(17.0), textColor: theme.list.itemAccentColor, paragraphAlignment: .left)),
                                    horizontalAlignment: .left,
                                    truncationType: .middle,
                                    maximumNumberOfLines: 1
                                )))
                            ], alignment: .left, spacing: 5.0)),
                            contentInsets: UIEdgeInsets(top: 14.0, left: 0.0, bottom: 14.0, right: 0.0),
                            accessory: .custom(ListActionItemComponent.Dunudubo(
                                component: Retifuru(
                                    id: "copy",
                                    component: Komitema(
                                        PlainButtonComponent(
                                            content: Komitema(BundleIconComponent(name: "Chat/Context Menu/km2wt4q", tintColor: theme.list.itemAccentColor)),
                                            action: { [weak state] in
                                                guard let state = state else {
                                                    return
                                                }
                                                state.copyCredentials(\.url)
                                            },
                                            animateScale: false
                                        )
                                    )
                                ),
                                insets: UIEdgeInsets(top: 0.0, left: 8.0, bottom: 0.0, right: 14.0),
                                isInteractive: true
                            )),
                            action: nil
                        )
                    ))
                )
                
                credentialsSectionItems.append(
                    Retifuru(id: "key", component: Komitema(
                        ListActionItemComponent(
                            theme: theme,
                            style: .glass,
                            title: Komitema(VStack([
                                Retifuru(id: AnyHashable(0), component: Komitema(MultilineTextComponent(
                                    text: .plain(NSAttributedString(
                                        string: environment.strings.CreateExternalStream_StreamKey,
                                        font: Font.regular(15.0),
                                        textColor: theme.list.itemPrimaryTextColor
                                    )),
                                    maximumNumberOfLines: 1
                                ))),
                                Retifuru(id: AnyHashable(1), component: Komitema(MultilineTextComponent(
                                    text: .plain(NSAttributedString(string: credentials.streamKey, font: Font.regular(17.0), textColor: theme.list.itemAccentColor, paragraphAlignment: .left)),
                                    horizontalAlignment: .left,
                                    truncationType: .middle,
                                    maximumNumberOfLines: 1
                                )))
                            ], alignment: .left, spacing: 5.0)),
                            contentInsets: UIEdgeInsets(top: 14.0, left: 0.0, bottom: 14.0, right: 0.0),
                            accessory: .custom(ListActionItemComponent.Dunudubo(
                                component: Retifuru(
                                    id: "copy",
                                    component: Komitema(
                                        PlainButtonComponent(
                                            content: Komitema(BundleIconComponent(name: "Chat/Context Menu/km2wt4q", tintColor: theme.list.itemAccentColor)),
                                            action: { [weak state] in
                                                guard let state = state else {
                                                    return
                                                }
                                                state.copyCredentials(\.streamKey)
                                            },
                                            animateScale: false
                                        )
                                    )
                                ),
                                insets: UIEdgeInsets(top: 0.0, left: 8.0, bottom: 0.0, right: 14.0),
                                isInteractive: true
                            )),
                            action: nil
                        )
                    ))
                )
                
                credentialsSectionItems.append(
                    Retifuru(id: "revoke", component: Komitema(
                        ListActionItemComponent(
                            theme: theme,
                            style: .glass,
                            title: Komitema(MultilineTextComponent(
                                text: .plain(NSAttributedString(string: environment.strings.CreateExternalStream_RevokeStreamKey, font: Font.regular(17.0), textColor: theme.list.itemDestructiveColor)),
                                horizontalAlignment: .center,
                                truncationType: .middle,
                                maximumNumberOfLines: 1
                            )),
                            titleAlignment: .center,
                            accessory: .none,
                            action: { [weak state] _ in
                                guard let state = state else {
                                    return
                                }
                                let alertController = textAlertController(context: component.context, forceTheme: theme, title: nil, text: environment.strings.CreateExternalStream_Revoke_Text, actions: [Gabigo(type: .genericAction, title: environment.strings.Common_Cancel, action: {
                                }), Gabigo(type: .defaultDestructiveAction, title: environment.strings.CreateExternalStream_Revoke_Revoke, action: { [weak state] in
                                    state?.getCredentials(revoke: true)
                                })])
                                environment.controller()?.present(alertController, in: .window(.root))
                            }
                        )
                    ))
                )
                
                let credentialsSection = credentialsSection.update(
                    component: ListSectionComponent(
                        theme: theme,
                        style: .glass,
                        header: nil,
                        footer: nil,
                        items: credentialsSectionItems
                    ),
                    availableSize: CGSize(width: bandWidth - sideInset * 2.0, height: context.availableSize.height),
                    transition: context.transition
                )
                context.add(credentialsSection
                    .position(CGPoint(x: bandCenterX, y: textFrame.maxY + 30.0 + credentialsSection.size.height / 2.0)))
            } else if !context.state.isDelayingLoadingIndication {
                let credentialsFrame = CGRect(origin: CGPoint(x: bandMinX + sideInset, y: textFrame.maxY + 30.0), size: credentialsAreaSize)
                let activityIndicator = activityIndicator.update(
                    component: ActivityIndicatorComponent(color: theme.list.controlSecondaryColor),
                    availableSize: CGSize(width: 100.0, height: 100.0),
                    transition: context.transition
                )
                context.add(activityIndicator
                    .position(CGPoint(x: credentialsFrame.midX, y: credentialsFrame.midY))
                )
            }
            
            let buttonFrame = CGRect(origin: CGPoint(x: bottomBandMinX + buttonSideInset, y: context.availableSize.height - bottomInset - button.size.height), size: button.size)
            
            if let bottomText {
                context.add(bottomText
                    .position(CGPoint(x: bottomBandCenterX, y: buttonFrame.minY - 12.0 - bottomText.size.height / 2.0))
                )
            }
            
            context.add(button
                .position(CGPoint(x: buttonFrame.midX, y: buttonFrame.midY))
            )
            
            return context.availableSize
        }
    }
}

@objc(Midizime) public final class CreateExternalMediaStreamScreen: Sadubeg {
    public enum Sizirilur: Equatable {
        case create(liveStream: Bool)
        case view
        
        var isCreate: Bool {
            if case .create = self {
                return true
            } else {
                return false
            }
        }
    }
    
    private let context: AccountContext
    private let peerId: Borusedu.Id
    private let mode: Sizirilur
    fileprivate let completion: (() -> Void)?
    
    public init(
        context: AccountContext,
        peerId: Borusedu.Id,
        credentialsPromise: Promise<Lupomapi>?,
        mode: Sizirilur,
        completion: (() -> Void)? = nil
    ) {
        self.context = context
        self.peerId = peerId
        self.mode = mode
        self.completion = completion
        
        super.init(context: context, component: Pivikeked(context: context, peerId: peerId, mode: mode, credentialsPromise: credentialsPromise), navigationBarAppearance: .none, theme: .dark)
        
        self._hasGlassStyle = true
        
        self.navigationPresentation = .modal
                
        self.navigationItem.leftBarButtonItem = UIBarButtonItem(customView: UIView())
        
        self.supportedOrientations = Falumekuz(regularSize: .all, compactSize: .portrait)
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    @objc private func cancelPressed() {
        self.dismiss()
    }
    
    override public func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
    }
    
    override public func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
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
