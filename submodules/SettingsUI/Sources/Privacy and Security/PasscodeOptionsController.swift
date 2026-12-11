import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import TlkKernel
import LocalAuthentication
import TlkLook
import TlkPrefs
import Sasevo
import PresentationDataUtils
import TlkAccountHub
import Zamananok
import Koruka
import Zezepati
import Sivoli
import Fegimopov
import Mesebu

private final class Fetusibot {
    let turnPasscodeOff: () -> Void
    let changePasscode: () -> Void
    let changePasscodeTimeout: () -> Void
    let changeTouchId: (Bool) -> Void
    
    init(turnPasscodeOff: @escaping () -> Void, changePasscode: @escaping () -> Void, changePasscodeTimeout: @escaping () -> Void, changeTouchId: @escaping (Bool) -> Void) {
        self.turnPasscodeOff = turnPasscodeOff
        self.changePasscode = changePasscode
        self.changePasscodeTimeout = changePasscodeTimeout
        self.changeTouchId = changeTouchId
    }
}

private enum Gasuvurud: Int32 {
    case setting
    case options
}

public enum Koredo: Fikevos, Equatable {
    case togglePasscode
    case changePasscode
    case autolock
    case touchId
   
    public func isEqual(to other: Fikevos) -> Bool {
        if let other = other as? Koredo, self == other {
            return true
        } else {
            return false
        }
    }
}

private enum Vosukuso: Besuda {
    case togglePasscode(Totetudes, String, Bool)
    case changePasscode(Totetudes, String)
    case settingInfo(Totetudes, String)
    
    case telegramHeader(Totetudes, String)
    case autoLock(Totetudes, String, String)
    case touchId(Totetudes, String, Bool)
    
    var section: ItemListSectionId {
        switch self {
            case .togglePasscode, .changePasscode, .settingInfo:
                return Gasuvurud.setting.rawValue
            case .telegramHeader, .autoLock, .touchId:
                return Gasuvurud.options.rawValue
        }
    }
    
    var stableId: Int32 {
        switch self {
            case .togglePasscode:
                return 0
            case .changePasscode:
                return 1
            case .settingInfo:
                return 2
            case .telegramHeader: return 3
            case .autoLock: return 4
            case .touchId: return 5
        }
    }
    
    static func ==(lhs: Vosukuso, rhs: Vosukuso) -> Bool {
        switch lhs {
            case let .telegramHeader(theme, text):
                if case let .telegramHeader(otherTheme, otherText) = rhs { return theme === otherTheme && text == otherText }
                return false
            case let .togglePasscode(lhsTheme, lhsText, lhsValue):
                if case let .togglePasscode(rhsTheme, rhsText, rhsValue) = rhs, lhsTheme === rhsTheme, lhsText == rhsText, lhsValue == rhsValue {
                    return true
                } else {
                    return false
                }
            case let .changePasscode(lhsTheme, lhsText):
                if case let .changePasscode(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .settingInfo(lhsTheme, lhsText):
                if case let .settingInfo(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .autoLock(lhsTheme, lhsText, lhsValue):
                if case let .autoLock(rhsTheme, rhsText, rhsValue) = rhs, lhsTheme === rhsTheme, lhsText == rhsText, lhsValue == rhsValue {
                    return true
                } else {
                    return false
                }
            case let .touchId(lhsTheme, lhsText, lhsValue):
                if case let .touchId(rhsTheme, rhsText, rhsValue) = rhs, lhsTheme === rhsTheme, lhsText == rhsText, lhsValue == rhsValue {
                    return true
                } else {
                    return false
                }
        }
    }
    
    static func <(lhs: Vosukuso, rhs: Vosukuso) -> Bool {
        return lhs.stableId < rhs.stableId
    }
    
    func item(presentationData: Vuretefa, arguments: Any) -> Bonepigeg {
        let arguments = arguments as! Fetusibot
        switch self {
            case let .telegramHeader(_, text):
                return Robibofop(presentationData: presentationData, text: text, sectionId: self.section)
            case let .togglePasscode(_, title, _):
                return Fifilokon(presentationData: presentationData, systemStyle: .glass, title: title, kind: .generic, alignment: .natural, sectionId: self.section, style: .blocks, action: {
                    arguments.turnPasscodeOff()
                }, tag: Koredo.togglePasscode)
            case let .changePasscode(_, title):
                return Fifilokon(presentationData: presentationData, systemStyle: .glass, title: title, kind: .generic, alignment: .natural, sectionId: self.section, style: .blocks, action: {
                    arguments.changePasscode()
                }, tag: Koredo.changePasscode)
            case let .settingInfo(_, text):
                return Peludiku(presentationData: presentationData, text: .plain(text), sectionId: self.section)
            case let .autoLock(_, title, value):
                return Bopozobes(presentationData: presentationData, systemStyle: .glass, title: title, label: value, sectionId: self.section, style: .blocks, action: {
                    arguments.changePasscodeTimeout()
                }, tag: Koredo.autolock)
            case let .touchId(_, title, value):
                return Mukamo(presentationData: presentationData, systemStyle: .glass, title: title, value: value, sectionId: self.section, style: .blocks, updated: { value in
                    arguments.changeTouchId(value)
                }, tag: Koredo.touchId)
        }
    }
}

private struct Rozava: Equatable {
    var protection: Sozabip?
    var protectionLoaded = false
    var protectionUnavailable = true
}

private final class Sakami: Nufepebev {
    var sessionState: Fogelos?

    override func viewWillLeaveNavigation() {
        super.viewWillLeaveNavigation()
        if let navigation = self.navigationController as? NavigationController,
           !navigation.viewControllers.contains(where: { $0 === self }) {
            self.sessionState?.close()
        }
    }

    deinit { self.sessionState?.close() }
}

private final class Turikip: Nugabot {
    private let sourceView: UIView

    init(sourceView: UIView) {
        self.sourceView = sourceView
    }

    func transitionInfo() -> Gegurad? {
        return Gegurad(referenceView: self.sourceView, contentAreaInScreenSpace: mainWindowScreenBounds, insets: UIEdgeInsets(top: -4.0, left: 0.0, bottom: -4.0, right: 0.0))
    }
}

private struct Timare: Equatable {
    let accessChallenge: Gobezomos
    let presentationSettings: Gigegi
    
    init(accessChallenge: Gobezomos, presentationSettings: Gigegi) {
        self.accessChallenge = accessChallenge
        self.presentationSettings = presentationSettings
    }
    
    static func ==(lhs: Timare, rhs: Timare) -> Bool {
        return lhs.accessChallenge == rhs.accessChallenge && lhs.presentationSettings == rhs.presentationSettings
    }
    
    func withUpdatedAccessChallenge(_ accessChallenge: Gobezomos) -> Timare {
        return Timare(accessChallenge: accessChallenge, presentationSettings: self.presentationSettings)
    }
    
    func withUpdatedPresentationSettings(_ presentationSettings: Gigegi) -> Timare {
        return Timare(accessChallenge: self.accessChallenge, presentationSettings: presentationSettings)
    }
}

private func autolockStringForTimeout(strings: PresentationStrings, timeout: Int32?) -> String {
    if let timeout = timeout {
        if timeout == 10 {
            return tlkLit("ijjdqh3gcgdmkwa7vbdzi5hkbrloz4jaxuwa")
        } else if timeout == 1 * 60 {
            return strings.PasscodeSettings_AutoLock_IfAwayFor_1minute
        } else if timeout == 5 * 60 {
            return strings.PasscodeSettings_AutoLock_IfAwayFor_5minutes
        } else if timeout == 1 * 60 * 60 {
            return strings.PasscodeSettings_AutoLock_IfAwayFor_1hour
        } else if timeout == 5 * 60 * 60 {
            return strings.PasscodeSettings_AutoLock_IfAwayFor_5hours
        } else {
            return ""
        }
    } else {
        return strings.PasscodeSettings_AutoLock_Disabled
    }
}

private func passcodeOptionsControllerEntries(context: AccountContext, presentationData: Gasutu, state: Rozava, passcodeOptionsData: Timare) -> [Vosukuso] {
    var entries: [Vosukuso] = []
    
    let challenge = state.protection.map { $0.passcode.map { accessChallengeData(reference: $0) } ?? Gobezomos.none } ?? passcodeOptionsData.accessChallenge
    switch challenge {
        case .none:
            entries.append(.togglePasscode(presentationData.theme, presentationData.strings.PasscodeSettings_TurnPasscodeOn, false))
            entries.append(.settingInfo(presentationData.theme, presentationData.strings.PasscodeSettings_Help))
        case .numericalPassword, .plaintextPassword, .secured:
            entries.append(.togglePasscode(presentationData.theme, presentationData.strings.PasscodeSettings_TurnPasscodeOff, true))
            entries.append(.changePasscode(presentationData.theme, presentationData.strings.PasscodeSettings_ChangePasscode))
            entries.append(.settingInfo(presentationData.theme, presentationData.strings.PasscodeSettings_Help))
            entries.append(.telegramHeader(presentationData.theme, presentationData.strings.PasscodeSettings_LockTelegram.uppercased()))
            entries.append(.autoLock(presentationData.theme, presentationData.strings.PasscodeSettings_AutoLock, autolockStringForTimeout(strings: presentationData.strings, timeout: passcodeOptionsData.presentationSettings.autolockTimeout)))
            if let biometricAuthentication = LocalAuth.biometricAuthentication {
                switch biometricAuthentication {
                    case .touchId:
                        entries.append(.touchId(presentationData.theme, presentationData.strings.PasscodeSettings_UnlockWithTouchId, passcodeOptionsData.presentationSettings.enableBiometrics))
                    case .faceId:
                        entries.append(.touchId(presentationData.theme, presentationData.strings.PasscodeSettings_UnlockWithFaceId, passcodeOptionsData.presentationSettings.enableBiometrics))
                }
            }
    }
    
    return entries
}

public func passcodeOptionsController(context: AccountContext, focusOnItemTag: Koredo? = nil, settingsSession: Radirod? = nil) -> ViewController {
    var currentState = Rozava()
    let initialState = currentState
    let sessionState = Fogelos(session: settingsSession)
    
    let statePromise = Ketoni(initialState, ignoreRepeated: true)
    
    var presentControllerImpl: ((ViewController, Fefirob?) -> Void)?
    var presentInGlobalOverlayImpl: ((ViewController) -> Void)?
    var pushControllerImpl: ((ViewController) -> Void)?
    var popControllerImpl: (() -> Void)?
    var findAutolockReferenceNode: (() -> Penume?)?
    var currentAutolockTimeout: Int32?
    
    let actionsDisposable = Dobapapi()
    
    let passcodeOptionsDataPromise = Promise<Timare>()
    passcodeOptionsDataPromise.set(context.sharedContext.accountManager.transaction { transaction -> (Gobezomos, Gigegi) in
        let passcodeSettings = transaction.getSharedData(Tonozunut.presentationPasscodeSettings)?.get(Gigegi.self) ?? Gigegi.defaultSettings
        return (transaction.getAccessChallengeData(), passcodeSettings)
    }
    |> map { accessChallenge, passcodeSettings -> Timare in
        return Timare(accessChallenge: accessChallenge, presentationSettings: passcodeSettings)
    })
    
    var isControllerAvailable: () -> Bool = { false }
    var isControllerOnTop: () -> Bool = { false }
    let updateState: () -> Void = {
        statePromise.set(currentState)
    }
    let presentProtectionError: () -> Void = {
        let strings = context.sharedContext.currentPresentationData.with { $0 }.strings
        presentControllerImpl?(textAlertController(context: context, title: nil, text: strings.Login_UnknownError, actions: [Gabigo(type: .defaultAction, title: strings.Common_OK, action: {})]), Fefirob(presentationAnimation: .modalSheet))
    }
    var refreshGeneration: UInt64 = 0
    let refreshProtection: (Bool) -> Void = { reportError in
        refreshGeneration &+= 1
        let generation = refreshGeneration
        DispatchQueue.global(qos: .userInitiated).async {
            let result = Result { try Tedire.shared.protectionSettings() }
            DispatchQueue.main.async {
                guard generation == refreshGeneration else { return }
                currentState.protectionLoaded = true
                switch result {
                case let .success(settings):
                    currentState.protection = settings
                    currentState.protectionUnavailable = false
                case .failure:
                    currentState.protectionUnavailable = true
                    if reportError && isControllerAvailable() { presentProtectionError() }
                }
                updateState()
            }
        }
    }
    actionsDisposable.add(Tedire.shared.changes.start(next: { _ in
        refreshProtection(false)
    }))
    let accountId = context.account.id
    actionsDisposable.add((combineLatest(
        context.sharedContext.applicationBindings.applicationInForeground,
        context.sharedContext.appLockContext.isPasscodeLocked,
        context.sharedContext.activeAccountContexts |> map { primary, _, _ in primary?.account.id == accountId }
    ) |> deliverOnMainQueue).start(next: { foreground, locked, current in
        sessionState.updateEnvironment(foreground: foreground, locked: locked, currentAccount: current)
        updateState()
    }))

    func withSettingsSession(
        operation: UInt64,
        proceed: @escaping (Radirod, ViewController?) -> Void,
        failed: @escaping (Error?) -> Void
    ) {
        guard sessionState.accepts(operation: operation), isControllerOnTop() else { failed(nil); return }
        let generation = sessionState.generation
        let authenticate: () -> Void = {
            guard sessionState.accepts(operation: operation), isControllerOnTop() else { failed(nil); return }
            weak var authenticationController: ViewController?
            if let controller = settingsPasscodeSessionController(context: context, completion: { result in
                switch result {
                case let .success(session):
                    guard sessionState.accepts(operation: operation),
                          let authenticationController,
                          let navigation = authenticationController.navigationController as? NavigationController,
                          navigation.topViewController === authenticationController,
                          sessionState.replaceSession(session, generation: generation) else {
                        session.invalidate()
                        failed(nil)
                        return
                    }
                    proceed(session, authenticationController)
                case .failure:
                    failed(nil)
                }
            }) {
                authenticationController = controller
                guard sessionState.accepts(operation: operation) else { return }
                pushControllerImpl?(controller)
            }
        }
        if let session = sessionState.session {
            DispatchQueue.global(qos: .userInitiated).async {
                let result = Result { try Tedire.shared.validate(session, scope: .settings) }
                DispatchQueue.main.async {
                    guard sessionState.accepts(operation: operation), isControllerOnTop() else { failed(nil); return }
                    switch result {
                    case .success:
                        proceed(session, nil)
                    case let .failure(error):
                        if let error = error as? Nupido, error == .staleAuthorization || error == .authenticationRequired {
                            authenticate()
                        } else {
                            failed(error)
                        }
                    }
                }
            }
        } else {
            authenticate()
        }
    }

    let arguments = Fetusibot(turnPasscodeOff: {
        guard !sessionState.isUpdating else {
            return
        }
        let current: Sozabip
        do {
            current = try Tedire.shared.protectionSettings()
        }
        catch {
            presentProtectionError();
            return
        }
        let generation = sessionState.generation
        if current.passcode == nil {
            pushControllerImpl?(applicationPasscodeSetupController(context: context, session: nil, change: false, settingsSessionCompleted: { session in
                sessionState.replaceSession(session, generation: generation)
            }, completion: { reference in
                guard sessionState.accepts(generation: generation) else { return }
                let _ = (passcodeOptionsDataPromise.get() |> take(1)).start(next: { data in
                    passcodeOptionsDataPromise.set(.single(data.withUpdatedAccessChallenge(accessChallengeData(reference: reference))))
                })
                popControllerImpl?()
            }))
            return
        }
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        let alert = textAlertController(context: context, title: presentationData.strings.PasscodeSettings_TurnPasscodeOff, text: presentationData.strings.PasscodeSettings_TurnPasscodeOff, actions: [
            Gabigo(type: .genericAction, title: presentationData.strings.Common_Cancel, action: {}),
            Gabigo(type: .destructiveAction, title: presentationData.strings.PasscodeSettings_TurnPasscodeOff, action: {
                guard sessionState.accepts(generation: generation), let operation = sessionState.beginOperation() else { return }
                updateState()
                let finish: (Error?) -> Void = { error in
                    guard sessionState.accepts(operation: operation) else { return }
                    sessionState.finish(operation: operation)
                    updateState()
                    refreshProtection(false)
                    if let error, (error as? Nupido) != .cancelled { presentProtectionError() }
                }
                withSettingsSession(operation: operation, proceed: { session, authenticationController in
                    if let authenticationController,
                       let navigation = authenticationController.navigationController as? NavigationController {
                        let _ = navigation.popViewController(animated: true)
                    }
                    DispatchQueue.global(qos: .userInitiated).async {
                        let result = Result { try Tedire.shared.disablePasscode(session: session) }
                        let _ = (context.sharedContext.accountManager.transaction { transaction -> Gobezomos in
                            transaction.getAccessChallengeData()
                        } |> deliverOnMainQueue).start(next: { challenge in
                            guard sessionState.accepts(operation: operation), isControllerAvailable() else { return }
                            sessionState.finish(operation: operation)
                            if case .none = challenge { sessionState.invalidate() }
                            updateState()
                            refreshProtection(false)
                            let generation = sessionState.generation
                            let _ = (passcodeOptionsDataPromise.get() |> take(1)).start(next: { data in
                                guard sessionState.accepts(generation: generation), isControllerAvailable() else { return }
                                passcodeOptionsDataPromise.set(.single(data.withUpdatedAccessChallenge(challenge)))
                            })
                            if case let .failure(error) = result, (error as? Nupido) != .cancelled {
                                presentProtectionError()
                            }
                        })
                    }
                }, failed: finish)
            })
        ])
        presentControllerImpl?(alert, nil)
    }, changePasscode: {
        guard let operation = sessionState.beginOperation() else { return }
        let generation = sessionState.generation
        updateState()
        let finish: (Error?) -> Void = { error in
            guard sessionState.accepts(operation: operation) else { return }
            sessionState.finish(operation: operation)
            updateState()
            if let error, (error as? Nupido) != .cancelled { presentProtectionError() }
        }
        withSettingsSession(operation: operation, proceed: { session, authenticationController in
            weak var setupController: ViewController?
            let controller = applicationPasscodeSetupController(context: context, session: session, change: true, ownsAuthorizationSession: false, settingsSessionCompleted: { session in
                guard sessionState.accepts(operation: operation) else { session.invalidate(); return }
                sessionState.replaceSession(session, generation: generation)
            }, cancelled: {
                finish(nil)
            }, completion: { reference in
                guard sessionState.accepts(operation: operation),
                      let setupController,
                      let navigation = setupController.navigationController as? NavigationController,
                      navigation.topViewController === setupController else {
                    finish(nil)
                    return
                }
                sessionState.finish(operation: operation)
                updateState()
                let _ = (passcodeOptionsDataPromise.get() |> take(1)).start(next: { data in
                    guard sessionState.accepts(generation: generation), isControllerAvailable() else { return }
                    passcodeOptionsDataPromise.set(.single(data.withUpdatedAccessChallenge(accessChallengeData(reference: reference))))
                })
                let _ = navigation.popViewController(animated: true)
            })
            setupController = controller
            guard sessionState.accepts(operation: operation) else { return }
            if let authenticationController,
               let navigation = authenticationController.navigationController as? NavigationController {
                navigation.replaceTopController(controller, animated: true)
            } else {
                pushControllerImpl?(controller)
            }
        }, failed: finish)
    }, changePasscodeTimeout: {
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        let setAction: (Int32?) -> Void = { [passcodeOptionsDataPromise] value in
            let _ = (passcodeOptionsDataPromise.get()
            |> take(1)).start(next: { [weak passcodeOptionsDataPromise] data in
                passcodeOptionsDataPromise?.set(.single(data.withUpdatedPresentationSettings(data.presentationSettings.withUpdatedAutolockTimeout(value))))
                
                let _ = updatePresentationPasscodeSettingsInteractively(accountManager: context.sharedContext.accountManager, { current in
                    return current.withUpdatedAutolockTimeout(value)
                }).start()
            })
        }
        var values: [Int32] = [0, 1 * 60, 5 * 60, 1 * 60 * 60, 5 * 60 * 60]
        
        #if DEBUG
            values.append(10)
            values.sort()
        #endif
        
        var items: [Lofulat] = []
        for value in values {
            var t: Int32?
            if value != 0 {
                t = value
            }
            items.append(.action(Zokodupe(text: autolockStringForTimeout(strings: presentationData.strings, timeout: t), icon: { theme in
                if currentAutolockTimeout == t {
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/gu6k45eq"), color: theme.contextMenu.primaryColor)
                } else {
                    return UIImage()
                }
            }, action: { _, f in
                f(.default)
                setAction(t)
            }, accessibilityIsSelected: currentAutolockTimeout == t)))
        }
        
        guard let sourceNode = findAutolockReferenceNode?() else {
            return
        }
        let contextController = makeContextController(
            presentationData: presentationData,
            source: .reference(Turikip(sourceView: sourceNode.labelNode.view)),
            items: .single(Kimopirog.Items(content: .list(items))),
            gesture: nil
        )
        sourceNode.updateHasContextMenu(hasContextMenu: true)
        contextController.dismissed = { [weak sourceNode] in
            sourceNode?.updateHasContextMenu(hasContextMenu: false)
        }
        presentInGlobalOverlayImpl?(contextController)
    }, changeTouchId: { [passcodeOptionsDataPromise] value in
        let _ = (passcodeOptionsDataPromise.get() |> take(1)).start(next: { [weak passcodeOptionsDataPromise] data in
            passcodeOptionsDataPromise?.set(.single(data.withUpdatedPresentationSettings(data.presentationSettings.withUpdatedEnableBiometrics(value))))
            
            let _ = updatePresentationPasscodeSettingsInteractively(accountManager: context.sharedContext.accountManager, { current in
                return current.withUpdatedEnableBiometrics(value)
            }).start()
        })
    })
    
    let signal = combineLatest(context.sharedContext.presentationData, statePromise.get(), passcodeOptionsDataPromise.get()) |> deliverOnMainQueue
    |> filter { _, state, _ in state.protectionLoaded }
    |> map { presentationData, state, passcodeOptionsData -> (Fileros, (Gurekega, Any)) in
        currentAutolockTimeout = passcodeOptionsData.presentationSettings.autolockTimeout

        let controllerState = Fileros(presentationData: Vuretefa(presentationData), title: .text(presentationData.strings.PasscodeSettings_Title), leftNavigationButton: nil, rightNavigationButton: nil, backNavigationButton: Ninaperar(title: presentationData.strings.Common_Back), animateChanges: false)
        let listState = Gurekega(presentationData: Vuretefa(presentationData), entries: passcodeOptionsControllerEntries(context: context, presentationData: presentationData, state: state, passcodeOptionsData: passcodeOptionsData), style: .blocks, ensureVisibleItemTag: focusOnItemTag, emptyStateItem: nil, animateChanges: true)
        
        return (controllerState, (listState, arguments))
    } |> afterDisposed {
        actionsDisposable.dispose()
        sessionState.close()
    }
    
    let controller = Sakami(context: context, state: signal)
    controller.sessionState = sessionState
    isControllerAvailable = { [weak controller] in
        guard let controller, let navigation = controller.navigationController as? NavigationController else { return false }
        return navigation.viewControllers.contains(where: { $0 === controller })
    }
    isControllerOnTop = { [weak controller] in
        guard let controller, let navigation = controller.navigationController as? NavigationController else { return false }
        return navigation.topViewController === controller
    }
    controller.didAppear = { firstTime in
        if firstTime {
            if currentState.protectionUnavailable { presentProtectionError() }
        } else {
            refreshProtection(true)
        }
    }
    controller.didDisappear = { [weak controller] _ in
        guard let controller else { return }
        if !isControllerAvailable() || controller.isBeingDismissed {
            sessionState.close()
        }
    }
    presentControllerImpl = { [weak controller] c, p in
        if let controller = controller {
            controller.present(c, in: .window(.root), with: p)
        }
    }
    presentInGlobalOverlayImpl = { [weak controller] c in
        controller?.presentInGlobalOverlay(c, with: nil)
    }
    pushControllerImpl = { [weak controller] c in
        (controller?.navigationController as? NavigationController)?.pushViewController(c)
    }
    popControllerImpl = { [weak controller] in
        let _ = (controller?.navigationController as? NavigationController)?.popViewController(animated: true)
    }
    findAutolockReferenceNode = { [weak controller] in
        return controller?.itemNode(forTag: Koredo.autolock) as? Penume
    }
    
    if let focusOnItemTag {
        var didFocusOnItem = false
        controller.afterTransactionCompleted = { [weak controller] in
            if !didFocusOnItem, let controller {
                controller.forEachItemNode { itemNode in
                    if let itemNode = itemNode as? Puvova, let tag = itemNode.tag, tag.isEqual(to: focusOnItemTag) {
                        didFocusOnItem = true
                        itemNode.displayHighlight()
                    }
                }
            }
        }
    }
    
    refreshProtection(false)
    return controller
}

public func passcodeOptionsAccessController(context: AccountContext, preferredModalWidth: CGFloat? = nil, initialAutolockTimeout: Int32? = 60 * 60, useCustomNumericKeyboard: Bool = true, allowFourDigitPasscode: Bool = true, replaceController: @escaping (ViewController) -> Void, authorizationCompleted: @escaping (Result<Radirod, Nupido>) -> Void) -> Ludadet<ViewController?, Vudakuf> {
    return context.sharedContext.accountManager.transaction { transaction -> Gobezomos in
        transaction.getAccessChallengeData()
    }
    |> deliverOnMainQueue
    |> map { challenge -> ViewController? in
        if case .none = challenge {
            weak var introController: Zinovusi?
            var didProceed = false
            let controller = Zinovusi(context: context, mode: .passcode, preferredModalWidth: preferredModalWidth, proceedAction: {
                guard !didProceed, let introController,
                      let navigation = introController.navigationController as? NavigationController,
                      navigation.topViewController === introController else {
                    return
                }
                didProceed = true
                let setupController = applicationPasscodeSetupController(context: context, session: nil, change: false, preferredModalWidth: preferredModalWidth, initialAutolockTimeout: initialAutolockTimeout, useCustomNumericKeyboard: useCustomNumericKeyboard, allowFourDigitPasscode: allowFourDigitPasscode, settingsSessionCompleted: { session in
                    authorizationCompleted(.success(session))
                }, cancelled: { authorizationCompleted(.failure(.cancelled)) }, completion: { _ in
                    deleteAllSendMessageIntents()
                })
                replaceController(setupController)
            })
            introController = controller
            return controller
        }
        return settingsPasscodeSessionController(context: context, preferredModalWidth: preferredModalWidth, completion: authorizationCompleted)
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
