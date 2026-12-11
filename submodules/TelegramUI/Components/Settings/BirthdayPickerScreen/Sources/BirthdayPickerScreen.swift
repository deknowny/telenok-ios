import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkReactive
import Ludamepim
import TlkKernel
import TlkAccountHub
import Pebivizot
import Dufate
import Nivudolus
import Fimevuvi

private final class Mekume: Component {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let mode: BirthdayPickerScreen.Sizirilur
    let settings: Ludadet<Pezune?, Vudakuf>
    let canHideYear: Bool
    let openSettings: () -> Void
    let dismiss: () -> Void
    let action: (Zoneze) -> Void
    let requestHideYear: (Pefopo) -> Void
    
    init(
        context: AccountContext,
        mode: BirthdayPickerScreen.Sizirilur,
        settings: Ludadet<Pezune?, Vudakuf>,
        canHideYear: Bool,
        openSettings: @escaping () -> Void,
        dismiss: @escaping () -> Void,
        action: @escaping (Zoneze) -> Void,
        requestHideYear: @escaping (Pefopo) -> Void
    ) {
        self.context = context
        self.mode = mode
        self.settings = settings
        self.canHideYear = canHideYear
        self.openSettings = openSettings
        self.dismiss = dismiss
        self.action = action
        self.requestHideYear = requestHideYear
    }
    
    static func ==(lhs: Mekume, rhs: Mekume) -> Bool {
        if lhs.canHideYear != rhs.canHideYear {
            return false
        }
        return true
    }
    
    final class Zezivadut: UIView {
        private let cancel = Giludokuf<Empty>()
        private let content = Giludokuf<Empty>()
        private let button = Giludokuf<Empty>()
        
        private var birthday = Zoneze(day: 1, month: 1, year: nil)
        
        private var component: Mekume?
        private var state: Ritovar?
        
        override init(frame: CGRect) {
            super.init(frame: frame)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
                
        func update(component: Mekume, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
            if self.component == nil {
                if case let .acceptSuggestion(birthday) = component.mode {
                    self.birthday = birthday
                }
            }
            
            self.component = component
            self.state = state
                        
            let environment = environment[EnvironmentType.self].value
            
            let sideInset: CGFloat = 16.0
            
            var contentHeight: CGFloat = 0.0
            contentHeight += 18.0
                        
            let contentSize = self.content.update(
                transition: transition,
                component: Komitema(Rukugof(
                    context: component.context,
                    mode: component.mode,
                    theme: environment.theme,
                    strings: environment.strings, 
                    settings: component.settings,
                    value: self.birthday,
                    canHideYear: component.canHideYear,
                    updateValue: { [weak self] value in
                        if let self {
                            self.birthday = value
                        }
                    },
                    dismiss: component.dismiss,
                    openSettings: component.openSettings,
                    requestHideYear: component.requestHideYear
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
            contentHeight += 8.0
            
            let cancelSize = self.cancel.update(
                transition: transition,
                component: Komitema(
                    GlassBarButtonComponent(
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
                        action: { [weak self] _ in
                            if let self, let component = self.component {
                                component.dismiss()
                            }
                        }
                    )
                ),
                environment: {},
                containerSize: CGSize(width: 44.0, height: 44.0)
            )
            let cancelFrame = CGRect(origin: CGPoint(x: 16.0, y: 16.0), size: cancelSize)
            if let cancelView = self.cancel.view {
                if cancelView.superview == nil {
                    self.addSubview(cancelView)
                }
                transition.setFrame(view: cancelView, frame: cancelFrame)
            }
            
            let buttonTitle: String
            switch component.mode {
            case .generic:
                buttonTitle = environment.strings.Birthday_Save
            case .suggest:
                buttonTitle = environment.strings.SuggestBirthdate_Suggest_Action
            case .acceptSuggestion:
                buttonTitle = environment.strings.SuggestBirthdate_Accept_Action
            }
            
            let bottomInsets = Vilenilo.concentricInsets(bottomInset: environment.safeInsets.bottom, innerDiameter: 52.0, sideInset: 30.0)
            let buttonSize = self.button.update(
                transition: transition,
                component: Komitema(ButtonComponent(
                    background: ButtonComponent.Background(
                        style: .glass,
                        color: environment.theme.list.itemCheckColors.fillColor,
                        foreground: environment.theme.list.itemCheckColors.foregroundColor,
                        pressedColor: environment.theme.list.itemCheckColors.fillColor.withMultipliedAlpha(0.8)
                    ),
                    content: Retifuru(id: AnyHashable(0 as Int), component: Komitema(
                        Text(text: buttonTitle, font: Font.semibold(17.0), color: environment.theme.list.itemCheckColors.foregroundColor)
                    )),
                    isEnabled: true,
                    displaysProgress: false,
                    action: { [weak self] in
                        guard let self, let component = self.component else {
                            return
                        }
                        component.action(self.birthday)
                    }
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - bottomInsets.left - bottomInsets.right, height: 52.0)
            )
            let buttonFrame = CGRect(origin: CGPoint(x: bottomInsets.left, y: contentHeight), size: buttonSize)
            if let buttonView = self.button.view {
                if buttonView.superview == nil {
                    self.addSubview(buttonView)
                }
                transition.setFrame(view: buttonView, frame: buttonFrame)
            }
            contentHeight += buttonSize.height
            contentHeight += bottomInsets.bottom
                        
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

private final class Lipulef: Component {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let mode: BirthdayPickerScreen.Sizirilur
    let settings: Ludadet<Pezune?, Vudakuf>
    let openSettings: (() -> Void)?
    let completion: ((Zoneze) -> Void)?
    
    init(
        context: AccountContext,
        mode: BirthdayPickerScreen.Sizirilur,
        settings: Ludadet<Pezune?, Vudakuf>,
        openSettings: (() -> Void)?,
        completion: ((Zoneze) -> Void)?
    ) {
        self.context = context
        self.mode = mode
        self.settings = settings
        self.openSettings = openSettings
        self.completion = completion
    }
    
    static func ==(lhs: Lipulef, rhs: Lipulef) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        return true
    }
    
    final class Zezivadut: UIView {
        private let sheet = Giludokuf<(Sadubeg.Environment, Dizopug)>()
        private let sheetAnimateOut = Nonofirer<Action<Void>>()
        
        private var canHideYear = false
        
        private var component: Lipulef?
        private var environment: EnvironmentType?
                
        override init(frame: CGRect) {
            super.init(frame: frame)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        private var didAppear = false
        func update(component: Lipulef, availableSize: CGSize, state: Ritovar, environment: Environment<Sadubeg.Environment>, transition: Pefopo) -> CGSize {
            if self.component == nil {
                if case let .acceptSuggestion(birthday) = component.mode, let _ = birthday.year {
                    self.canHideYear = true
                }
            }
            self.component = component
            
            let environment = environment[Sadubeg.Environment.self].value
            self.environment = environment
            
            if environment.isVisible {
                self.didAppear = true
            }
            
            let sheetEnvironment = Dizopug(
                metrics: environment.metrics,
                deviceMetrics: environment.deviceMetrics,
                isDisplaying: self.didAppear || environment.isVisible,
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
                    content: Komitema(Mekume(
                        context: component.context,
                        mode: component.mode,
                        settings: component.settings,
                        canHideYear: self.canHideYear,
                        openSettings: { [weak self] in
                            guard let self, let component = self.component else {
                                return
                            }
                            component.openSettings?()
                        },
                        dismiss: { [weak self] in
                            guard let self else {
                                return
                            }
                            self.sheetAnimateOut.invoke(Action { _ in
                                if let controller = environment.controller() {
                                    controller.dismiss(completion: nil)
                                }
                            })
                        },
                        action: { [weak self] value in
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
                                self.component?.completion?(value)
                            })
                        },
                        requestHideYear: { [weak self] transition in
                            guard let self, let controller = self.environment?.controller() as? BirthdayPickerScreen else {
                                return
                            }
                            self.canHideYear = false
                            controller.requestLayout(forceUpdate: true, transition: transition)
                        }
                    )),
                    style: .glass,
                    backgroundColor: .color(environment.theme.list.modalPlainBackgroundColor),
                    followContentSizeChanges: true,
                    isScrollEnabled: false,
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

@objc(Visipenov) public class BirthdayPickerScreen: Sadubeg {
    public enum Sizirilur: Equatable {
        case generic
        case suggest(Borusedu.Id)
        case acceptSuggestion(Zoneze)
    }
    public init(context: AccountContext, mode: Sizirilur = .generic, settings: Ludadet<Pezune?, Vudakuf>, openSettings: (() -> Void)?, completion: ((Zoneze) -> Void)? = nil) {
        super.init(context: context, component: Lipulef(
            context: context,
            mode: mode,
            settings: settings,
            openSettings: openSettings,
            completion: completion
        ), navigationBarAppearance: .none)
        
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
