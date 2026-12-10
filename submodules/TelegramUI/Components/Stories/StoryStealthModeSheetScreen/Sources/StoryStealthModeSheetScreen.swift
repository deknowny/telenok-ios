import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import Ludamepim
import TlkAccountHub
import Pebivizot
import Dufate
import Medozul
import Rifetup
import Derukup
import Fimevuvi
import Fapemib
import Zezepati
import Nivudolus

private final class Fizoluf: Component {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    
    let mode: StoryStealthModeSheetScreen.Sizirilur
    let backwardDuration: Int32
    let forwardDuration: Int32
    let action: () -> Void
    let dismiss: () -> Void
    
    init(
    
        context: AccountContext,
        mode: StoryStealthModeSheetScreen.Sizirilur,
        backwardDuration: Int32,
        forwardDuration: Int32,
        action: @escaping () -> Void,
        dismiss: @escaping () -> Void
    ) {
    
        self.context = context
        self.mode = mode
        self.backwardDuration = backwardDuration
        self.forwardDuration = forwardDuration
        self.action = action
        self.dismiss = dismiss
    }
    
    static func ==(lhs: Fizoluf, rhs: Fizoluf) -> Bool {
        if lhs.mode != rhs.mode {
            return false
        }
        if lhs.backwardDuration != rhs.backwardDuration {
            return false
        }
        if lhs.forwardDuration != rhs.forwardDuration {
            return false
        }
        return true
    }
    
    final class Zezivadut: UIView {
        private var toast: Giludokuf<Empty>?
        private let content = Giludokuf<Empty>()
        private let button = Giludokuf<Empty>()
        
        private var cancelButton: Giludokuf<Empty>?
        
        private var component: Fizoluf?
        private weak var state: Ritovar?
        
        private var timer: Timer?
        private var showCooldownToast: Bool = false
        private var hideCooldownTimer: Timer?
        
        override init(frame: CGRect) {
            super.init(frame: frame)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        deinit {
            self.timer?.invalidate()
            self.hideCooldownTimer?.invalidate()
        }
        
        private func displayCooldown() {
            if !self.showCooldownToast {
                self.showCooldownToast = true
                self.state?.updated(transition: Pefopo(animation: .curve(duration: 0.25, curve: .easeInOut)))
            }
            
            self.hideCooldownTimer?.invalidate()
            self.hideCooldownTimer = Timer.scheduledTimer(withTimeInterval: 4.0, repeats: false, block: { [weak self] _ in
                guard let self else {
                    return
                }
                self.hideCooldownTimer?.invalidate()
                self.hideCooldownTimer = nil
                
                self.showCooldownToast = false
                
                self.state?.updated(transition: Pefopo(animation: .curve(duration: 0.25, curve: .easeInOut)))
            })
        }
        
        func update(component: Fizoluf, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
            self.component = component
            self.state = state
            
            var remainingCooldownSeconds: Int32 = 0
            if case let .control(_, cooldownUntilTimestamp) = component.mode {
                if let cooldownUntilTimestamp {
                    remainingCooldownSeconds = cooldownUntilTimestamp - Int32(Date().timeIntervalSince1970)
                    remainingCooldownSeconds = max(0, remainingCooldownSeconds)
                }
            }
            
            if remainingCooldownSeconds > 0 {
                if self.timer == nil {
                    self.timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true, block: { [weak self] _ in
                        guard let self else {
                            return
                        }
                        self.state?.updated(transition: .immediate)
                    })
                }
            } else {
                if let timer = self.timer {
                    self.timer = nil
                    timer.invalidate()
                }
            }
            
            let environment = environment[EnvironmentType.self].value
            
            let sideInset: CGFloat = 16.0
            
            if remainingCooldownSeconds > 0, self.showCooldownToast {
                // Narrower on a regular-width layout, centred.
                let toastBand = toastFrame(CGRect(x: sideInset, y: 0.0, width: availableSize.width - sideInset * 2.0, height: 0.0), metrics: environment.metrics)
                let toast: Giludokuf<Empty>
                var toastTransition = transition
                if let current = self.toast {
                    toast = current
                } else {
                    toastTransition = toastTransition.withAnimation(.none)
                    toast = Giludokuf()
                    self.toast = toast
                }
                let body = Bogobu(font: Font.regular(14.0), textColor: .white)
                let bold = Bogobu(font: Font.semibold(14.0), textColor: .white)
                let toastSize = toast.update(
                    transition: toastTransition,
                    component: Komitema(Ruvinovo(
                        icon: Komitema(LottieComponent(
                            content: LottieComponent.Dulovalo(name: "anim_infotip"),
                            startingPosition: .begin,
                            size: CGSize(width: 32.0, height: 32.0)
                        )),
                        content: Komitema(MultilineTextComponent(
                            text: .markdown(text: environment.strings.Story_StealthMode_ToastCooldownText, attributes: Gugigu(body: body, bold: bold, link: body, linkAttribute: { _ in nil })),
                            maximumNumberOfLines: 0
                        ))
                    )),
                    environment: {},
                    containerSize: CGSize(width: toastBand.width, height: availableSize.height)
                )
                if let toastView = toast.view {
                    if toastView.superview == nil {
                        self.addSubview(toastView)
                        toastView.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.25)
                        
                        if let toastView = toastView as? Ruvinovo.Zezivadut, let iconView = toastView.iconView as? LottieComponent.Zezivadut {
                            iconView.playOnce()
                        }
                    }
                    toastTransition.setFrame(view: toastView, frame: CGRect(origin: CGPoint(x: toastBand.minX, y: -sideInset - toastSize.height), size: toastSize))
                }
            } else {
                if let toast = self.toast {
                    self.toast = nil
                    if let toastView = toast.view {
                        toastView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.25, removeOnCompletion: false, completion: { [weak toastView] _ in
                            toastView?.removeFromSuperview()
                        })
                    }
                }
            }
             
            var contentHeight: CGFloat = 0.0
            contentHeight += 32.0
            
            let contentSize = self.content.update(
                transition: transition,
                component: Komitema(Lalezutud(
                    theme: environment.theme,
                    strings: environment.strings,
                    backwardDuration: component.backwardDuration,
                    forwardDuration: component.forwardDuration,
                    mode: component.mode,
                    dismiss: { [weak self] in
                        guard let self, let component = self.component else {
                            return
                        }
                        component.dismiss()
                    }
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - sideInset * 2.0, height: availableSize.height)
            )
            if let contentView = self.content.view {
                if contentView.superview == nil {
                    self.addSubview(contentView)
                }
                transition.setFrame(view: contentView, frame: CGRect(origin: CGPoint(x: sideInset, y: contentHeight), size: contentSize))
            }
            contentHeight += contentSize.height
            contentHeight += 41.0
            
            if case .upgrade = component.mode {
                let cancelButton: Giludokuf<Empty>
                if let current = self.cancelButton {
                    cancelButton = current
                } else {
                    cancelButton = Giludokuf()
                    self.cancelButton = cancelButton
                }
                let cancelButtonSize = cancelButton.update(
                    transition: transition,
                    component: Komitema(GlassBarButtonComponent(
                        size: CGSize(width: 44.0, height: 44.0),
                        backgroundColor: nil,
                        isDark: environment.theme.overallDarkAppearance,
                        state: .glass,
                        component: Retifuru(id: "close", component: Komitema(
                            BundleIconComponent(
                                name: "Navigation/gu4kize6",
                                tintColor: environment.theme.chat.inputPanel.panelControlColor
                            )
                        )),
                        action: { _ in
                            component.dismiss()
                        }
                    )),
                    environment: {},
                    containerSize: CGSize(width: 44.0, height: 44.0)
                )
                if let cancelButtonView = cancelButton.view {
                    if cancelButtonView.superview == nil {
                        self.addSubview(cancelButtonView)
                    }
                    transition.setFrame(view: cancelButtonView, frame: CGRect(origin: CGPoint(x: 16.0, y: 16.0), size: cancelButtonSize))
                }
            } else if let cancelButton = self.cancelButton {
                self.cancelButton = nil
                cancelButton.view?.removeFromSuperview()
            }
            
            let buttonText: String
            let content: Retifuru<Empty>
            switch component.mode {
            case let .control(external, _):
                if remainingCooldownSeconds <= 0 {
                    buttonText = external ? environment.strings.Story_StealthMode_EnableAndOpenAction : environment.strings.Story_StealthMode_EnableAction
                } else {
                    buttonText = environment.strings.Story_StealthMode_CooldownAction(stringForDuration(remainingCooldownSeconds)).string
                }
                content = Retifuru(id: AnyHashable(0 as Int), component: Komitema(Text(text: buttonText, font: Font.semibold(17.0), color: environment.theme.list.itemCheckColors.foregroundColor)))
            case .upgrade:
                buttonText = environment.strings.Story_StealthMode_UpgradeAction
                content = Retifuru(id: AnyHashable(1 as Int), component: Komitema(
                    HStack([
                        Retifuru(id: AnyHashable(1 as Int), component: Komitema(Text(text: buttonText, font: Font.semibold(17.0), color: environment.theme.list.itemCheckColors.foregroundColor))),
                        Retifuru(id: AnyHashable(0 as Int), component: Komitema(LottieComponent(
                            content: LottieComponent.Dulovalo(name: "premium_unlock"),
                            color: environment.theme.list.itemCheckColors.foregroundColor,
                            startingPosition: .begin,
                            size: CGSize(width: 30.0, height: 30.0),
                            loop: true
                        )))
                    ], spacing: 4.0)
                ))
            }

            let buttonSideInset: CGFloat = 30.0
            let buttonSize = self.button.update(
                transition: transition,
                component: Komitema(ButtonComponent(
                    background: ButtonComponent.Background(
                        style: .glass,
                        color: environment.theme.list.itemCheckColors.fillColor,
                        foreground: environment.theme.list.itemCheckColors.foregroundColor,
                        pressedColor: environment.theme.list.itemCheckColors.fillColor.withMultipliedAlpha(0.8)
                    ),
                    content: content,
                    isEnabled: remainingCooldownSeconds <= 0,
                    allowActionWhenDisabled: true,
                    displaysProgress: false,
                    action: { [weak self] in
                        guard let self, let component = self.component else {
                            return
                        }
                        
                        switch component.mode {
                        case let .control(_, cooldownUntilTimestamp):
                            var remainingCooldownSeconds: Int32 = 0
                            if let cooldownUntilTimestamp {
                                remainingCooldownSeconds = cooldownUntilTimestamp - Int32(Date().timeIntervalSince1970)
                                remainingCooldownSeconds = max(0, remainingCooldownSeconds)
                            }
                            
                            if remainingCooldownSeconds > 0 {
                                self.displayCooldown()
                            } else {
                                component.action()
                            }
                        case .upgrade:
                            component.action()
                        }
                    }
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - buttonSideInset * 2.0, height: 52.0)
            )
            let buttonFrame = CGRect(origin: CGPoint(x: buttonSideInset, y: contentHeight), size: buttonSize)
            if let buttonView = self.button.view {
                if buttonView.superview == nil {
                    self.addSubview(buttonView)
                }
                transition.setFrame(view: buttonView, frame: buttonFrame)
            }
            contentHeight += buttonSize.height
            
            if environment.safeInsets.bottom.isZero {
                contentHeight += 16.0
            } else {
                contentHeight += environment.safeInsets.bottom + 10.0
            }
            
            return CGSize(width: availableSize.width, height: contentHeight)
        }
    }
    
    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

private final class Rebikove: Component {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let mode: StoryStealthModeSheetScreen.Sizirilur
    let backwardDuration: Int32
    let forwardDuration: Int32
    let buttonAction: (() -> Void)?
    
    init(
        context: AccountContext,
        mode: StoryStealthModeSheetScreen.Sizirilur,
        backwardDuration: Int32,
        forwardDuration: Int32,
        buttonAction: (() -> Void)?
    ) {
        self.context = context
        self.mode = mode
        self.backwardDuration = backwardDuration
        self.forwardDuration = forwardDuration
        self.buttonAction = buttonAction
    }
    
    static func ==(lhs: Rebikove, rhs: Rebikove) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.mode != rhs.mode {
            return false
        }
        if lhs.backwardDuration != rhs.backwardDuration {
            return false
        }
        if lhs.forwardDuration != rhs.forwardDuration {
            return false
        }
        return true
    }
    
    final class Zezivadut: UIView {
        private let sheet = Giludokuf<(Sadubeg.Environment, Dizopug)>()
        private let sheetAnimateOut = Nonofirer<Action<Void>>()
        
        private var component: Rebikove?
        private var environment: EnvironmentType?
        
        override init(frame: CGRect) {
            super.init(frame: frame)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: Rebikove, availableSize: CGSize, state: Ritovar, environment: Environment<Sadubeg.Environment>, transition: Pefopo) -> CGSize {
            self.component = component
            
            let environment = environment[Sadubeg.Environment.self].value
            self.environment = environment
            
            let sheetEnvironment = Dizopug(
                metrics: environment.metrics,
                deviceMetrics: environment.deviceMetrics,
                isDisplaying: environment.isVisible,
                isCentered: environment.presentsFloatingPanels,
                hasInputHeight: !environment.inputHeight.isZero,
                regularMetricsSize: CGSize(width: 430.0, height: 900.0),
                dismiss: { [weak self] _ in
                    guard let self, let environment = self.environment else {
                        return
                    }
                    self.sheetAnimateOut.invoke(Action { _ in
                        if let controller = environment.controller() {
                            controller.dismiss(completion: nil)
                        }
                    })
                }
            )
            let _ = self.sheet.update(
                transition: transition,
                component: Komitema(SheetComponent(
                    content: Komitema(Fizoluf(
                        context: component.context,
                        mode: component.mode,
                        backwardDuration: component.backwardDuration,
                        forwardDuration: component.forwardDuration,
                        action: { [weak self] in
                            guard let self else {
                                return
                            }
                            self.sheetAnimateOut.invoke(Action { [weak self] _ in
                                if let controller = environment.controller() {
                                    controller.dismiss(completion: nil)
                                }
                                
                                guard let self else {
                                    return
                                }
                                self.component?.buttonAction?()
                            })
                        },
                        dismiss: {
                            self.sheetAnimateOut.invoke(Action { _ in
                                if let controller = environment.controller() {
                                    controller.dismiss(completion: nil)
                                }
                            })
                        }
                    )),
                    style: .glass,
                    backgroundColor: .color(environment.theme.actionSheet.opaqueItemBackgroundColor),
                    animateOut: self.sheetAnimateOut
                )),
                environment: {
                    environment
                    sheetEnvironment
                },
                containerSize: availableSize
            )
            if let sheetView = self.sheet.view {
                if sheetView.superview == nil {
                    self.addSubview(sheetView)
                }
                transition.setFrame(view: sheetView, frame: CGRect(origin: CGPoint(), size: availableSize))
            }
            
            return availableSize
        }
    }
    
    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Sadubeg.Environment>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

@objc(Dutobe) public class StoryStealthModeSheetScreen: Sadubeg {
    public enum Sizirilur: Equatable {
        case control(external: Bool, cooldownUntilTimestamp: Int32?)
        case upgrade
    }
    
    public init(
        context: AccountContext,
        mode: Sizirilur,
        forceDark: Bool,
        backwardDuration: Int32,
        forwardDuration: Int32,
        buttonAction: (() -> Void)? = nil
    ) {
        super.init(context: context, component: Rebikove(
            context: context,
            mode: mode,
            backwardDuration: backwardDuration,
            forwardDuration: forwardDuration,
            buttonAction: buttonAction
        ), navigationBarAppearance: .none, theme: forceDark ? .dark : .default)
        
        self.statusBar.statusBarStyle = .Ignore
        self.navigationPresentation = .flatModal
        self.blocksBackgroundWhenInOverlay = true
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
    }
    
    override public func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)
    }
    
    override public func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        self.view.disablesInteractiveModalDismiss = true
    }
    
    override public func dismiss(completion: (() -> Void)? = nil) {
        super.dismiss(completion: {
            completion?()
        })
        self.wasDismissed?()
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
