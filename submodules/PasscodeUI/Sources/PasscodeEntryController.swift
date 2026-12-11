import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import TlkKernel
import TlkLook
import TlkPrefs
import TlkAccountHub
import Zamananok
import Zezepati
import Mesebu
import LocalAuthentication
import TlkUtils

public final class Gezipuse {
    let animated: Bool
    let fadeIn: Bool
    let lockIconInitialFrame: () -> CGRect
    let cancel: (() -> Void)?
    let modalPresentation: Bool
    let displayAppLock: Bool
    
    public init(animated: Bool = true, fadeIn: Bool = false, lockIconInitialFrame: @escaping () -> CGRect = { return CGRect() }, cancel: (() -> Void)? = nil, modalPresentation: Bool = false, displayAppLock: Bool = true) {
        self.animated = animated
        self.fadeIn = fadeIn
        self.lockIconInitialFrame = lockIconInitialFrame
        self.cancel = cancel
        self.modalPresentation = modalPresentation
        self.displayAppLock = displayAppLock
    }
}

public enum Zanivup {
    case none
    case enabled(Data?)
}

public final class Lifele: ViewController {
    private var controllerNode: Zetevo {
        return self.displayNode as! Zetevo
    }
    
    private let applicationBindings: Topaga
    private let accountManager: Dagotudol<Pezivosos>
    private var energyUsageSettings: Devonepir?
    private let appLockContext: Gasaga
    private let presentationDataSignal: Ludadet<Gasutu, Vudakuf>
    
    private var presentationData: Gasutu
    private var presentationDataDisposable: Zinetu?
        
    private let challengeData: Gobezomos
    private let authenticationScope: Radirod.Scope
    private let authenticationLifetime: Radirod.Lifetime
    private let biometricReason: String
    private let authenticateBiometrics: ((LAContext) throws -> Radirod)?
    private let biometrics: Zanivup
    private let arguments: Gezipuse
    
    public var presentationCompleted: (() -> Void)?
    public var completed: (() -> Void)?
    public var authenticated: ((Radirod) -> Void)?
    private var authenticationLifecycle: Pibanom
    private var authenticationContext: LAContext?
    private var checkingCode = false
    private var cooldownRequestId: UInt64 = 0
    private let authenticationDismissal = Pesagomut()
    private var removingController = false
    private var leavingNavigation = false
    private var navigationRemovalCompleted: (() -> Void)?
    private var isPasscodeLocked = false
    private let credentialLockDisposable = Kuzapedu()
    
    private let biometricsDisposable = Kuzapedu()
    private let biometricAuthenticationDisposable = Kuzapedu()
    private var hasOngoingBiometricsRequest = false
    private var skipNextBiometricsRequest = false
    private var biometricPresentationFallback: (@MainActor () -> Void)?
    
    private var inBackgroundDisposable: Zinetu?
    
    public init(applicationBindings: Topaga, accountManager: Dagotudol<Pezivosos>, appLockContext: Gasaga, presentationData: Gasutu, presentationDataSignal: Ludadet<Gasutu, Vudakuf>, statusBarHost: Fedutupus?, challengeData: Gobezomos, biometrics: Zanivup, arguments: Gezipuse, authenticationScope: Radirod.Scope = .appUnlock, authenticationLifetime: Radirod.Lifetime = .standard, biometricReason: String = "", authenticateBiometrics: ((LAContext) throws -> Radirod)? = nil) {
        self.applicationBindings = applicationBindings
        self.accountManager = accountManager
        self.appLockContext = appLockContext
        self.presentationData = presentationData
        self.presentationDataSignal = presentationDataSignal
        self.challengeData = challengeData
        self.authenticationScope = authenticationScope
        self.authenticationLifetime = authenticationLifetime
        self.biometricReason = biometricReason
        self.authenticateBiometrics = authenticateBiometrics
        self.biometrics = biometrics
        self.arguments = arguments
        self.authenticationLifecycle = Pibanom(isMainApp: applicationBindings.isMainApp)
        
        super.init(navigationBarPresentationData: nil)
        
        self.supportedOrientations = Falumekuz(regularSize: .all, compactSize: .portrait)
        self.statusBar.updateStatusBarStyle(.White, animated: false)
        
        self.presentationDataDisposable = (presentationDataSignal
        |> deliverOnMainQueue).start(next: { [weak self] presentationData in
            if let strongSelf = self, strongSelf.isNodeLoaded {
                strongSelf.controllerNode.updatePresentationData(presentationData)
            }
        })
        
        self.inBackgroundDisposable = (applicationBindings.applicationInForeground
        |> deliverOnMainQueue).start(next: { [weak self] value in
            guard let strongSelf = self else {
                return
            }
            if strongSelf.authenticationLifecycle.updateApplicationInForeground(value) {
                strongSelf.skipNextBiometricsRequest = false
                strongSelf.authenticationContext?.invalidate()
                strongSelf.authenticationContext = nil
                strongSelf.biometricsDisposable.set(nil)
                strongSelf.biometricAuthenticationDisposable.set(nil)
                strongSelf.checkingCode = false
                strongSelf.hasOngoingBiometricsRequest = false
                if strongSelf.isNodeLoaded {
                    strongSelf.controllerNode.isUserInteractionEnabled = strongSelf.authenticationDismissal.phase == .active
                    strongSelf.controllerNode.resetInput()
                }
                if strongSelf.authenticated != nil {
                    strongSelf.dismiss()
                }
            }
            if value, strongSelf.applicationBindings.isMainApp, strongSelf.isNodeLoaded {
                strongSelf.refreshCredentialCooldown()
            }
        })
        self.credentialLockDisposable.set((appLockContext.isPasscodeLocked |> deliverOnMainQueue).start(next: { [weak self] locked in
            guard let self else { return }
            self.isPasscodeLocked = locked
            if locked, self.authenticated != nil { self.dismiss() }
        }))
    }
    
    deinit {
        self.presentationDataDisposable?.dispose()
        self.biometricsDisposable.dispose()
        self.biometricAuthenticationDisposable.dispose()
        self.inBackgroundDisposable?.dispose()
        self.credentialLockDisposable.dispose()
        self.authenticationLifecycle.dismiss()
        self.authenticationContext?.invalidate()
        let cancelled = self.arguments.cancel
        self.authenticationDismissal.finish(.failure(.cancelled), stopAuthentication: {}, removeController: { $0() }, completed: { _ in cancelled?() })
        self.authenticationDismissal.didRemoveController()
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    override public func loadDisplayNode() {
        let passcodeType: Pepomu
        switch self.challengeData.passcodeKind {
        case .digits4: passcodeType = .digits4
        case .digits6: passcodeType = .digits6
        default: passcodeType = .alphanumeric
        }
        let biometricsType: Gapubigu?
        if case let .enabled(data) = self.biometrics {
            if #available(iOSApplicationExtension 9.0, iOS 9.0, *) {
                #if targetEnvironment(simulator)
                biometricsType = .touchId
                #else
                if self.authenticateBiometrics != nil || data == LocalAuth.evaluatedPolicyDomainState || (data == nil && !self.applicationBindings.isMainApp) {
                    biometricsType = LocalAuth.biometricAuthentication
                } else {
                    biometricsType = nil
                }
                #endif
            } else {
                biometricsType = LocalAuth.biometricAuthentication
            }
        } else {
            biometricsType = nil
        }
        self.displayNode = Zetevo(accountManager: self.accountManager, presentationData: self.presentationData, theme: self.presentationData.theme, strings: self.presentationData.strings, wallpaper: self.presentationData.chatWallpaper, passcodeType: passcodeType, biometricsType: biometricsType, arguments: self.arguments, modalPresentation: self.arguments.modalPresentation)
        self.displayNodeDidLoad()
        
        self.refreshCredentialCooldown()
        self.controllerNode.checkPasscode = { [weak self] passcode in
            self?.verifyCode(passcode)
        }
        self.controllerNode.cancelRequested = { [weak self] in
            self?.finishAuthentication(.failure(.cancelled), down: true)
        }
        self.controllerNode.requestBiometrics = { [weak self] in
            if let strongSelf = self {
                strongSelf.requestBiometrics(force: true)
            }
        }
    }
    
    private func refreshCredentialCooldown() {
        guard self.isNodeLoaded, !self.checkingCode, self.authenticationLifecycle.canAuthenticate else { return }
        self.cooldownRequestId &+= 1
        let requestId = self.cooldownRequestId
        let generation = self.authenticationLifecycle.generation
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let result = Result { try Tedire.shared.cooldownRemaining() }
            DispatchQueue.main.async {
                guard let self, self.cooldownRequestId == requestId,
                      self.authenticationLifecycle.acceptsResult(generation: generation) else { return }
                switch result {
                case let .success(remaining):
                    self.updateCredentialCooldown(remaining)
                case .failure:
                    self.controllerNode.updateCredentialError(true)
                }
            }
        }
    }

    private func updateCredentialCooldown(_ remaining: Int) {
        self.controllerNode.updateCredentialError(false)
        if remaining > 0 {
            var boot: Int32 = 0
            let uptime = tlkDeviceUptimeSeconds(bootTime: &boot)
            self.controllerNode.updateInvalidAttempts(Zibusezi(count: 6, bootTimestamp: boot, uptime: uptime - 60 + Int32(remaining)))
        } else {
            self.controllerNode.updateInvalidAttempts(nil)
        }
    }

    private func verifyCode(_ code: String) {
        guard !self.checkingCode, self.authenticationLifecycle.canAuthenticate else { return }
        self.checkingCode = true
        self.cooldownRequestId &+= 1
        self.controllerNode.updateCredentialError(false)
        self.controllerNode.isUserInteractionEnabled = false
        let generation = self.authenticationLifecycle.generation
        let challenge = self.challengeData
        let scope = self.authenticationScope
        let lifetime = self.authenticationLifetime
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let result: Result<Radirod, Error> = Result {
                switch challenge {
                case let .numericalPassword(value):
                    _ = try Tedire.shared.migrateLegacy(code: value, kind: value.count == 6 ? .digits6 : .digits4)
                case let .plaintextPassword(value):
                    _ = try Tedire.shared.migrateLegacy(code: value, kind: .alphanumeric)
                case .none, .secured: break
                }
                let reference = passcodeCredentialReference(from: challenge)
                return try Tedire.shared.verify(code, reference: reference, scope: scope, lifetime: lifetime)
            }
            DispatchQueue.main.async {
                guard let self, self.authenticationLifecycle.acceptsResult(generation: generation) else {
                    if case let .success(session) = result { session.invalidate() }
                    return
                }
                self.checkingCode = false
                self.controllerNode.isUserInteractionEnabled = true
                switch result {
                case let .success(session):
                    if self.authenticated != nil {
                        self.finishAuthentication(.success(session))
                    } else {
                        session.invalidate()
                        if self.completed != nil {
                            self.finishAuthentication(.success(nil))
                        } else {
                            self.appLockContext.unlock()
                        }
                        let isMainApp = self.applicationBindings.isMainApp
                        let _ = updatePresentationPasscodeSettingsInteractively(accountManager: self.accountManager, { settings in
                            isMainApp ? settings.withUpdatedBiometricsDomainState(LocalAuth.evaluatedPolicyDomainState) : settings.withUpdatedShareBiometricsDomainState(LocalAuth.evaluatedPolicyDomainState)
                        }).start()
                    }
                case let .failure(error):
                    switch error as? Nupido ?? .unavailable {
                    case .invalidCode:
                        self.controllerNode.animateError()
                        self.controllerNode.announceIncorrectPasscode()
                        self.refreshCredentialCooldown()
                    case let .cooldown(remaining):
                        self.controllerNode.resetInput()
                        self.updateCredentialCooldown(remaining)
                    default:
                        self.controllerNode.resetInput()
                        self.controllerNode.updateCredentialError(true)
                    }
                }
            }
        }
    }

    func requestBiometricsBeforePresentation(fallback: @escaping @MainActor () -> Void) {
        guard self.authenticationDismissal.phase == .active else { return }
        guard self.authenticationLifecycle.canAuthenticate, !self.isPasscodeLocked else {
            self.finishAuthentication(.failure(.cancelled), animated: false)
            return
        }
        // A fallback presentation must not automatically retry biometrics.
        self.presentationCompleted = nil
        guard case .enabled = self.biometrics, self.authenticateBiometrics != nil else {
            fallback()
            return
        }
        self.biometricPresentationFallback = fallback
        self.requestSecureBiometrics()
    }

    private func requestSecureBiometrics() {
        guard !self.hasOngoingBiometricsRequest, self.authenticationLifecycle.canAuthenticate,
              let authenticateBiometrics = self.authenticateBiometrics else { return }
        self.hasOngoingBiometricsRequest = true
        let generation = self.authenticationLifecycle.generation
        let context = LAContext()
        context.localizedReason = self.biometricReason
        context.localizedFallbackTitle = ""
        context.touchIDAuthenticationAllowableReuseDuration = 0
        self.authenticationContext = context
        let scope = self.authenticationScope
        let lifetime = self.authenticationLifetime
        let biometricAuthentication = self.appLockContext.beginBiometricAuthentication()
        self.biometricAuthenticationDisposable.set(biometricAuthentication)
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let result = Result {
                try validatedPasscodeBiometricSession(authenticateBiometrics(context), scope: scope, lifetime: lifetime)
            }
            DispatchQueue.main.async {
                biometricAuthentication.dispose()
                guard let self, self.authenticationLifecycle.acceptsResult(generation: generation) else {
                    if case let .success(session) = result { session.invalidate() }
                    context.invalidate()
                    return
                }
                self.authenticationContext = nil
                self.hasOngoingBiometricsRequest = false
                context.invalidate()
                if case let .success(session) = result, self.authenticated != nil {
                    self.finishAuthentication(.success(session))
                } else {
                    if case let .success(session) = result { session.invalidate() }
                    if let fallback = self.biometricPresentationFallback {
                        self.biometricPresentationFallback = nil
                        fallback()
                    } else {
                        self.controllerNode.animateError()
                        self.ensureInputFocused()
                    }
                }
            }
        }
    }

    override public func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

        guard self.authenticationDismissal.phase == .active else {
            // A presentation queued before cancellation must not revive input.
            self.removeController(completion: {})
            return
        }
        if self.authenticated != nil, !self.authenticationLifecycle.canAuthenticate || self.isPasscodeLocked {
            self.finishAuthentication(.failure(.cancelled), animated: false)
            return
        }
        
        self.view.disablesInteractiveTransitionGestureRecognizer = true
        
        self.controllerNode.activateInput()
        if self.arguments.animated {
            self.controllerNode.animateIn(iconFrame: self.arguments.lockIconInitialFrame(), completion: { [weak self] in
                guard let self, self.authenticationLifecycle.canAuthenticate else { return }
                self.presentationCompleted?()
            })
        } else {
            self.controllerNode.initialAppearance(fadeIn: self.arguments.fadeIn)
            self.presentationCompleted?()
        }
    }
    
    public func ensureInputFocused() {
        guard self.authenticationLifecycle.canAuthenticate else { return }
        self.controllerNode.activateInput()
    }
    
    public func requestBiometrics(force: Bool = false) {
        guard self.authenticationLifecycle.canAuthenticate else { return }
        if self.authenticateBiometrics != nil {
            guard case .enabled = self.biometrics else { return }
            self.requestSecureBiometrics()
            return
        }
        guard case let .enabled(data) = self.biometrics, let _ = LocalAuth.biometricAuthentication else {
            return
        }
        
        if #available(iOSApplicationExtension 9.0, iOS 9.0, *) {
            if data == nil && self.applicationBindings.isMainApp {
                return
            }
        }
        
        if self.skipNextBiometricsRequest {
            self.skipNextBiometricsRequest = false
            if !force {
                return
            }
        }
        
        if self.hasOngoingBiometricsRequest {
            if !force {
                return
            }
        }
        
        self.hasOngoingBiometricsRequest = true
        let generation = self.authenticationLifecycle.generation
        let biometricAuthentication = self.appLockContext.beginBiometricAuthentication()
        self.biometricAuthenticationDisposable.set(biometricAuthentication)
        
        self.biometricsDisposable.set((LocalAuth.auth(reason: self.presentationData.strings.EnterPasscode_TouchId) |> deliverOnMainQueue).start(next: { [weak self] result, evaluatedPolicyDomainState in
            biometricAuthentication.dispose()
            guard let strongSelf = self, strongSelf.authenticationLifecycle.acceptsResult(generation: generation) else {
                return
            }
            
            if #available(iOSApplicationExtension 9.0, iOS 9.0, *) {
                if case let .enabled(storedDomainState) = strongSelf.biometrics, evaluatedPolicyDomainState != nil {
                    if !strongSelf.applicationBindings.isMainApp && storedDomainState == nil {
                        let _ = updatePresentationPasscodeSettingsInteractively(accountManager: strongSelf.accountManager, { settings in
                            return settings.withUpdatedShareBiometricsDomainState(LocalAuth.evaluatedPolicyDomainState)
                        }).start()
                    } else if storedDomainState != evaluatedPolicyDomainState {
                        strongSelf.controllerNode.hideBiometrics()
                        return
                    }
                }
            }
            
            if result {
                strongSelf.controllerNode.animateSuccess()
                
                if strongSelf.completed != nil {
                    Tafomefe.mainQueue().after(1.5) { [weak self] in
                        guard let self, self.authenticationLifecycle.acceptsResult(generation: generation) else {
                            return
                        }
                        self.finishAuthentication(.success(nil))
                    }
                    strongSelf.hasOngoingBiometricsRequest = false
                } else {
                    strongSelf.appLockContext.unlock()
                    strongSelf.hasOngoingBiometricsRequest = false
                }
            } else {
                strongSelf.hasOngoingBiometricsRequest = false
                strongSelf.skipNextBiometricsRequest = true
            }
        }))
    }
    
    override public func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)
        
        self.controllerNode.containerLayoutUpdated(layout, navigationBarHeight: self.navigationLayout(layout: layout).navigationFrame.maxY, transition: transition)
    }
    
    public override func dismiss(completion: (() -> Void)? = nil) {
        if let completion { self.authenticationDismissal.afterRemoval(completion) }
        self.finishAuthentication(.failure(.cancelled))
    }

    public override func dismiss(animated flag: Bool, completion: (() -> Void)? = nil) {
        if let completion { self.authenticationDismissal.afterRemoval(completion) }
        self.finishAuthentication(.failure(.cancelled), animated: flag)
    }

    public override func viewWillLeaveNavigation() {
        super.viewWillLeaveNavigation()
        guard !self.removingController,
              let navigation = self.navigationController as? NavigationController,
              !navigation.viewControllers.contains(where: { $0 === self }) else { return }
        self.leavingNavigation = true
        self.finishAuthentication(.failure(.cancelled))
    }

    public override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        if let completed = self.navigationRemovalCompleted {
            self.navigationRemovalCompleted = nil
            completed()
        } else if self.leavingNavigation {
            self.authenticationDismissal.didRemoveController()
        } else if !self.removingController {
            let navigation = self.navigationController as? NavigationController
            let removedFromNavigation = navigation.map { navigation in
                !navigation.viewControllers.contains(where: { $0 === self })
            } ?? false
            if removedFromNavigation || self.view.superview == nil {
                // The owner has already removed us. Do not ask it to dismiss
                // again (its modal container may still be finishing teardown).
                self.leavingNavigation = true
                self.finishAuthentication(.failure(.cancelled), animated: false)
                self.authenticationDismissal.didRemoveController()
            }
        }
    }

    private func stopAuthentication() {
        self.authenticationLifecycle.dismiss()
        self.biometricPresentationFallback = nil
        self.authenticationContext?.invalidate()
        self.authenticationContext = nil
        self.biometricsDisposable.set(nil)
        self.biometricAuthenticationDisposable.set(nil)
        self.checkingCode = false
        self.hasOngoingBiometricsRequest = false
        if self.isNodeLoaded {
            self.controllerNode.isUserInteractionEnabled = false
            self.view.endEditing(true)
        }
    }

    private func finishAuthentication(_ result: Pesagomut.Outcome, down: Bool = false, animated: Bool = true) {
        let authenticated = self.authenticated
        let completed = self.completed
        let cancelled = self.arguments.cancel
        self.authenticationDismissal.finish(result, stopAuthentication: {
            self.stopAuthentication()
        }, removeController: { completion in
            // Navigation already owns this transition; wait for disappearance.
            guard !self.leavingNavigation else { return }
            if animated, self.isNodeLoaded, self.view.superview != nil {
                self.controllerNode.animateOut(down: down) { [self] in
                    self.removeController(completion: completion)
                }
            } else {
                self.removeController(completion: completion)
            }
        }, completed: { result in
            switch result {
            case let .success(session?):
                if let authenticated { authenticated(session) } else { session.invalidate() }
            case .success(nil):
                completed?()
            case .failure:
                cancelled?()
            }
        })
    }

    private func removeController(completion: @escaping () -> Void) {
        self.removingController = true
        if self.isNodeLoaded { self.view.endEditing(true) }
        if let navigation = self.navigationController as? NavigationController {
            self.navigationRemovalCompleted = completion
            navigation.filterController(self, animated: false)
            // A pending/unloaded controller has no disappearance callback.
            // Otherwise wait for viewDidDisappear, including deferred updates.
            if !self.isNodeLoaded || self.view.superview == nil {
                let completed = self.navigationRemovalCompleted
                self.navigationRemovalCompleted = nil
                completed?()
            }
        } else if let presenting = self.presentingViewController {
            presenting.dismiss(animated: false, completion: completion)
        } else {
            completion()
        }
    }
}

// Ordinary app/Share authorization stays separate from the settings-session flow.
public func passcodeEntryController(
    context: AccountContext,
    animateIn: Bool = true,
    modalPresentation: Bool = false,
    completion: @escaping (Bool) -> Void
) -> Ludadet<ViewController?, Vudakuf> {
    return passcodeEntryController(
        accountManager: context.sharedContext.accountManager,
        applicationBindings: context.sharedContext.applicationBindings,
        presentationData: context.sharedContext.currentPresentationData.with { $0 },
        updatedPresentationData: context.sharedContext.presentationData,
        statusBarHost: context.sharedContext.mainWindow?.statusBarHost,
        appLockContext: context.sharedContext.appLockContext,
        animateIn: animateIn,
        modalPresentation: modalPresentation,
        completion: completion
    )
}

public func passcodeEntryController(
    accountManager: Dagotudol<Pezivosos>,
    applicationBindings: Topaga,
    presentationData: Gasutu,
    updatedPresentationData: Ludadet<Gasutu, Vudakuf>,
    statusBarHost: Fedutupus?,
    appLockContext: Gasaga,
    animateIn: Bool = true,
    modalPresentation: Bool = false,
    completion: @escaping (Bool) -> Void
) -> Ludadet<ViewController?, Vudakuf> {
    return accountManager.transaction { transaction -> Gobezomos in
        return transaction.getAccessChallengeData()
    }
    |> mapToSignal { accessChallengeData -> Ludadet<(Gobezomos, Gigegi?), Vudakuf> in
        return accountManager.transaction { transaction -> (Gobezomos, Gigegi?) in
            let passcodeSettings = transaction.getSharedData(Tonozunut.presentationPasscodeSettings)?.get(Gigegi.self)
            return (accessChallengeData, passcodeSettings)
        }
    }
    |> deliverOnMainQueue
    |> map { (challenge, passcodeSettings) -> ViewController? in
        if case .none = challenge {
            completion(true)
            return nil
        } else {
            let biometrics: Zanivup
            #if targetEnvironment(simulator)
            biometrics = .enabled(nil)
            #else
            if let passcodeSettings = passcodeSettings, passcodeSettings.enableBiometrics {
                biometrics = .enabled(applicationBindings.isMainApp ? passcodeSettings.biometricsDomainState : passcodeSettings.shareBiometricsDomainState)
            } else {
                biometrics = .none
            }
            #endif
            let controller = Lifele(applicationBindings: applicationBindings, accountManager: accountManager, appLockContext: appLockContext, presentationData: presentationData, presentationDataSignal: updatedPresentationData, statusBarHost: statusBarHost, challengeData: challenge, biometrics: biometrics, arguments: Gezipuse(animated: false, fadeIn: true, cancel: {
                completion(false)
            }, modalPresentation: modalPresentation))
            controller.presentationCompleted = { [weak controller] in
                Tafomefe.mainQueue().after(0.5, { [weak controller] in
                    controller?.requestBiometrics()
                })
            }
            controller.completed = {
                completion(true)
            }
            return controller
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
