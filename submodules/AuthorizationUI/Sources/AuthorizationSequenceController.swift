import Foundation
import UIKit
import TlkCanvas
import TlkKernel
import TlkReactive
import MessageUI
import CoreTelephony
import TlkLook
import PresentationDataUtils
import Repeliv
import TlkAccountHub
import Vedizope
import Vavutale
import Tasemeka
import Febogi
import TelenokStrip
import ObjectiveC
import TlkAccess
import TlkAccessLink
import TlkEntry
import Mevavan

private var ObjCKey_Delegate: Int?

/// The sign-in sequence on Telenok's core (K6, docs/core-access.md): every step — phone, code (SMS, call, missed call,
/// another app, e-mail, Fragment, word, phrase), login e-mail setup, 2FA password, recovery, account reset, new account,
/// passkey — is TlkSignIn's over mthell (TlkAccessLink); this controller only shows the step's screen and passes
/// the user's input on. A finished sign-in goes into the account storage through `tlkCompleteSignIn`. No reCAPTCHA,
/// no Firebase, no Sign in with Apple (owner hub 15533, «nothing foreign stays»; me.telenok.app has no applesignin
/// entitlement, so the server's apple_signin_allowed flag is ignored).
/// Old: the TelegramCore sign-in (`sendAuthorizationCode`, `authorizeWithCode`, … in
/// submodules/TelegramCore/Sources/Authorization.swift@0b4df00a27) driven through `UnauthorizedAccountState`.
public final class Lakule: NavigationController {
    static func navigationBarTheme(_ theme: Totetudes) -> Zutedomi {
        return Zutedomi(overallDarkAppearance: theme.overallDarkAppearance, buttonColor: theme.chat.inputPanel.panelControlColor, disabledButtonColor: theme.intro.disabledTextColor, primaryTextColor: theme.intro.primaryTextColor, badgeBackgroundColor: theme.rootController.navigationBar.badgeBackgroundColor, badgeTextColor: theme.rootController.navigationBar.badgeTextColor, edgeEffectColor: .clear, accentButtonColor: theme.list.itemCheckColors.fillColor, accentDisabledButtonColor: theme.chat.inputPanel.panelControlDisabledColor, accentForegroundColor: theme.list.itemCheckColors.foregroundColor)
    }

    private let sharedContext: Luzilu
    private var account: Nefisul
    private let otherAccountPhoneNumbers: ((String, Bukola, Bool)?, [(String, Bukola, Bool)])
    private let apiId: Int32
    private let apiHash: String
    public var presentationData: Gasutu
    private let openUrl: (String) -> Void
    private let authorizationCompleted: () -> Void
    /// Telenok guest mode: sign-in opened from the guest screens starts at the number (no splash), slides up, and
    /// its close button returns to the guest screens.
    private let telenokGuestCancel: (() -> Void)?
    /// The flow; made anew for each number (with the stored future auth tokens).
    private var signIn: TlkSignIn?
    /// The sign-in's RPC: its home DC is where the two-step recovery (stock screens on Sosurelo) runs.
    private var signInRPC: (any TlkRawRPC)?
    /// The step on screen.
    private var step: TlkSignInStep = .phone(issue: nil)
    private var syncContacts = true
    /// The new account's photo and whether its contacts are told, kept until the sign-up finishes.
    private var signUpAvatar: Data?
    private var termsAccepted = false
    private var isCompleting = false
    private var didComplete = false
    /// The code before «another way», kept for «Back to entering the word/code» (tlkKeptPreviousCode), and
    /// whether that code is on screen now.
    private var previousCode: TlkSentCode?
    private var showsPreviousCode = false
    /// The e-mail recovery failed: the password screen offers the reset with «recovery failed» (stock suggestReset).
    private var suggestReset = false
    /// «Forgot password?» is waiting for the server; any error then is «recovery unavailable», as in the stock.
    private var forgotPending = false

    private var stateDisposable: Zinetu?
    private let actionDisposable = Kuzapedu()
    private var applicationStateDisposable: Zinetu?

    private var didPlayPresentationAnimation = false

    private let _ready = Promise<Bool>()
    override public var ready: Promise<Bool> {
        return self._ready
    }
    private var didSetReady = false

    public init(sharedContext: Luzilu, account: Nefisul, otherAccountPhoneNumbers: ((String, Bukola, Bool)?, [(String, Bukola, Bool)]), presentationData: Gasutu, openUrl: @escaping (String) -> Void, apiId: Int32, apiHash: String, authorizationCompleted: @escaping () -> Void, telenokGuestCancel: (() -> Void)? = nil) {
        self.sharedContext = sharedContext
        self.account = account
        self.otherAccountPhoneNumbers = otherAccountPhoneNumbers
        self.apiId = apiId
        self.apiHash = apiHash
        self.presentationData = presentationData
        self.openUrl = openUrl
        self.authorizationCompleted = authorizationCompleted
        self.telenokGuestCancel = telenokGuestCancel

        let navigationStatusBar: Nedasetu
        switch presentationData.theme.rootController.statusBarStyle {
        case .black:
            navigationStatusBar = .black
        case .white:
            navigationStatusBar = .white
        }

        super.init(mode: .single, theme: Ranedovit(statusBar: navigationStatusBar, navigationBar: Lakule.navigationBarTheme(presentationData.theme), emptyAreaColor: .black, separatorColor: .clear, opaqueBackgroundColor: .clear), isFlat: true)

        // The account's storage says when it became authorized (tlkCompleteSignIn, or another path such as a debug
        // account); the flow itself lives here.
        self.stateDisposable = (Sosurelo(account: account).auth.state()
        |> map { state -> Bool in
            if case .authorized = state {
                return true
            }
            return false
        }
        |> distinctUntilChanged
        |> deliverOnMainQueue).startStrict(next: { [weak self] isAuthorized in
            if isAuthorized {
                self?.completeOnce()
            }
        }).strict()

        self.applicationStateDisposable = (self.sharedContext.applicationBindings.applicationIsActive
        |> deliverOnMainQueue).start(next: { [weak self] isActive in
            guard let self else {
                return
            }
            for viewController in self.viewControllers {
                if let codeController = viewController as? Tobudopib {
                    codeController.updateAppIsActive(isActive)
                }
            }
        })

        self.apply(.phone(issue: nil))
        // A sign-in started for the other server (switchesServer) goes on with the number typed there. It takes the
        // place of that sign-in as it was (AppDelegate shows it over that one, which then goes at once): the same
        // number, the confirmation up and in progress, no slide-in. The code screen then comes as after any number.
        if let number = telenokReviewServerTakePendingNumber(accountId: account.id) {
            self.didPlayPresentationAnimation = true
            if let phoneController = self.viewControllers.first(where: { $0 is Mavopo }) as? Mavopo {
                phoneController.continueWithNumber(number)
            }
            DispatchQueue.main.async { [weak self] in
                self?.submitPhone(number)
            }
        }
    }

    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    deinit {
        self.stateDisposable?.dispose()
        self.actionDisposable.dispose()
        self.applicationStateDisposable?.dispose()
    }

    override public func loadView() {
        super.loadView()
        self.view.backgroundColor = self.presentationData.theme.list.plainBackgroundColor
    }

    // MARK: The flow

    private var languageCode: String {
        return self.presentationData.strings.primaryComponent.languageCode
    }

    /// A new flow on the account's sign-in network. `logoutTokens` are the future auth tokens of earlier sign-ins on
    /// this device: with one of them the server may sign the number in without a code.
    private func makeFlow(logoutTokens: [Data]) -> TlkSignIn {
        let transport = TlkAccessLink.transport(network: self.account.network, apiID: self.apiId, apiHash: self.apiHash)
        let flow = TlkSignIn(transport: transport, settings: TlkCodeSettings(allowMissedCall: true, logoutTokens: logoutTokens))
        self.signIn = flow
        self.signInRPC = transport.rpc
        return flow
    }

    private func currentFlow() -> TlkSignIn {
        if let signIn = self.signIn {
            return signIn
        }
        return self.makeFlow(logoutTokens: [])
    }

    /// Runs one action of the flow and shows the step it led to (on the main thread).
    private func perform(_ action: @escaping (TlkSignIn) async -> TlkSignInStep) {
        let flow = self.currentFlow()
        Task { @MainActor [weak self] in
            let step = await action(flow)
            guard let self, self.signIn === flow else {
                return
            }
            self.apply(step)
        }
    }

    /// The stored future auth tokens (this device's and iCloud's, newest first), none if the debug switch says so.
    private func loginTokens() -> Ludadet<[Data], Vudakuf> {
        if self.sharedContext.immediateExperimentalUISettings.disableReloginTokens {
            return .single([])
        }
        return self.sharedContext.accountManager.transaction { transaction -> [Data] in
            var tokens = transaction.getStoredLoginTokens()
            if let list = NSUbiquitousKeyValueStore.default.object(forKey: "T_SLTokens") as? [String] {
                for string in list {
                    if let data = Data(base64Encoded: string), !tokens.contains(data) {
                        tokens.insert(data, at: 0)
                    }
                }
            }
            return Array(tokens.prefix(20))
        }
    }

    private func restart() {
        if let signIn = self.signIn {
            Task {
                await signIn.back()
            }
        }
        self.signIn = nil
        self.signUpAvatar = nil
        self.termsAccepted = false
        self.previousCode = nil
        self.showsPreviousCode = false
        self.suggestReset = false
        self.forgotPending = false
        self.apply(.phone(issue: nil))
    }

    // MARK: Steps → screens

    private func apply(_ step: TlkSignInStep) {
        let previous = self.step
        self.step = step
        let forgotPending = self.forgotPending
        self.forgotPending = false

        switch step {
        case let .phone(issue):
            let phone = self.phoneEntryController(countryCode: Safabeli.defaultCountryCode(), number: "")
            phone.inProgress = false
            self.show([phone])
            if let issue {
                phone.dismissConfirmation()
                self.presentIssue(issue, on: phone, place: .phone)
            }
        case let .code(number, sent, issue):
            let phone = self.phoneEntryController(countryCode: Safabeli.defaultCountryCode(), number: "")
            phone.inProgress = false
            var controllers: [ViewController] = [phone]
            if case .verifyEmail = previous {
                controllers.append(self.emailSetupController())
            } else if case .setUpEmail = previous {
                controllers.append(self.emailSetupController())
            }
            if case let .code(_, earlier, _) = previous {
                if earlier.kind != sent.kind {
                    self.previousCode = tlkKeptPreviousCode(kept: self.previousCode, current: earlier, next: sent, isWord: { code in
                        switch code.kind {
                        case .smsWord, .smsPhrase:
                            return true
                        default:
                            return false
                        }
                    })
                    self.showsPreviousCode = false
                }
            } else {
                self.previousCode = nil
                self.showsPreviousCode = false
            }
            let code: Tobudopib
            if self.showsPreviousCode, let earlier = self.previousCode {
                code = self.codeEntryController(number: number, sent: earlier, emailSetup: nil, previous: sent, isPrevious: true)
            } else {
                code = self.codeEntryController(number: number, sent: sent, emailSetup: nil, previous: self.previousCode, isPrevious: false)
            }
            code.inProgress = false
            controllers.append(code)
            self.show(controllers)
            if let issue {
                self.presentCodeIssue(issue, on: code, kind: sent.kind)
            }
        case let .setUpEmail(_, issue):
            let phone = self.phoneEntryController(countryCode: Safabeli.defaultCountryCode(), number: "")
            phone.inProgress = false
            let email = self.emailSetupController()
            email.inProgress = false
            self.show([phone, email])
            if let issue {
                self.presentIssue(issue, on: email, place: .email)
            }
        case let .verifyEmail(number, pattern, length, issue):
            let phone = self.phoneEntryController(countryCode: Safabeli.defaultCountryCode(), number: "")
            let email = self.emailSetupController()
            email.inProgress = false
            let sent = TlkSentCode(phoneCodeHash: "", kind: .email(pattern: pattern), length: length)
            let code = self.codeEntryController(number: number, sent: sent, emailSetup: pattern)
            code.inProgress = false
            self.show([phone, email, code])
            if let issue {
                self.presentCodeIssue(issue, on: code, kind: sent.kind)
            }
        case let .password(hint, _, issue):
            if case let .resetAfter(seconds)? = issue {
                let reset = self.awaitingAccountResetController(protectedUntil: Int32(Date().timeIntervalSince1970) + seconds)
                reset.inProgress = false
                self.show([reset])
                return
            }
            let password = self.passwordEntryController(hint: hint ?? "", suggestReset: self.suggestReset)
            password.inProgress = false
            self.show([password])
            if forgotPending, issue != nil {
                // Stock 4586e98de3 (controller.forgot): requestTwoStepVerificationPasswordRecoveryCode failing for any
                // reason is «recovery unavailable», and the screen then offers the reset.
                password.present(textAlertController(sharedContext: self.sharedContext, title: nil, text: self.presentationData.strings.TwoStepAuth_RecoveryUnavailable, actions: [Gabigo(type: .defaultAction, title: self.presentationData.strings.Common_OK, action: {})]), in: .window(.root))
                password.didForgotWithNoRecovery = true
            } else if let issue {
                self.presentIssue(issue, on: password, place: .password)
                if case .invalidPassword = issue {
                    password.passwordIsInvalid()
                }
            }
        case let .recovery(emailPattern, issue):
            if case let .resetAfter(seconds)? = issue {
                let reset = self.awaitingAccountResetController(protectedUntil: Int32(Date().timeIntervalSince1970) + seconds)
                reset.inProgress = false
                self.show([reset])
                return
            }
            if let issue {
                if let current = self.viewControllers.last as? ViewController {
                    self.presentIssue(issue, on: current, place: .code)
                }
                return
            }
            self.showPasswordRecovery(emailPattern: emailPattern)
        case let .signUp(_, terms, issue):
            if let terms, terms.popup, !self.termsAccepted {
                self.presentTermsOfService(terms)
                return
            }
            let signUp = self.signUpController(terms: terms)
            signUp.inProgress = false
            self.show([signUp])
            if let issue {
                self.presentIssue(issue, on: signUp, place: .signUp)
            }
        case let .signedIn(authorization):
            self.complete(authorization)
        }
    }

    private func show(_ controllers: [ViewController]) {
        if controllers.count == self.viewControllers.count && zip(controllers, self.viewControllers).allSatisfy({ $0 === $1 }) {
            return
        }
        self.setViewControllers(controllers, animated: !self.viewControllers.isEmpty)
    }

    // MARK: Finishing

    private func complete(_ authorization: TlkAuthorization) {
        guard !self.isCompleting else {
            return
        }
        guard let user = authorization.user else {
            self.restart()
            self.presentText(self.presentationData.strings.Login_UnknownError)
            return
        }
        self.isCompleting = true
        let reloginNotice = authorization.reloginDays.flatMap { days in
            return EngineCodableEntry(Sekomun(value: days)).flatMap { entry in
                return (Dazosotig.forcedPasswordSetupKey(), entry)
            }
        }
        self.actionDisposable.set((tlkCompleteSignIn(accountManager: self.sharedContext.accountManager, account: self.account, masterDatacenterId: authorization.dc, userTL: user, futureAuthToken: authorization.futureAuthToken, isNewAccount: authorization.isNewAccount, avatarData: self.signUpAvatar, reloginNotice: reloginNotice, syncContacts: self.syncContacts)
        |> deliverOnMainQueue).startStrict(next: { [weak self] done in
            guard let self else {
                return
            }
            self.isCompleting = false
            if done {
                if let code = self.viewControllers.last as? Tobudopib {
                    code.animateSuccess()
                }
                self.completeOnce()
            } else {
                self.restart()
                self.presentText(self.presentationData.strings.Login_UnknownError)
            }
        }))
    }

    private func completeOnce() {
        guard !self.didComplete else {
            return
        }
        self.didComplete = true
        self.authorizationCompleted()
    }

    // MARK: Issues

    private enum IssuePlace {
        case phone
        case code
        case email
        case password
        case signUp
    }

    private func issueText(_ issue: TlkSignInIssue, place: IssuePlace) -> String {
        let strings = self.presentationData.strings
        switch issue {
        case .invalidPhone:
            return strings.Login_InvalidPhoneError
        case .bannedPhone:
            return strings.Login_PhoneBannedError
        case .tooManyAttempts:
            switch place {
            case .phone:
                return strings.Login_PhoneFloodError
            case .password:
                return strings.LoginPassword_FloodError
            default:
                return strings.Login_CodeFloodError
            }
        case .floodWait:
            return place == .password ? strings.LoginPassword_FloodError : strings.Login_CodeFloodError
        case .invalidCode:
            return strings.Login_InvalidCodeError
        case .expiredCode:
            return strings.Login_CodeExpired
        case .invalidPassword:
            return strings.LoginPassword_InvalidPasswordError
        case .invalidName:
            return strings.Login_InvalidFirstNameError
        case .invalidEmail:
            return strings.Login_InvalidEmailError
        case .resetAfter:
            return strings.Login_ResetAccountProtected_LimitExceeded
        case let .failed(message):
            if TelenokStrip.isSignInMethodUnavailable(errorText: message) {
                // The server wants a reCAPTCHA for this way; Telenok has none (hub 15533): ask for another way.
                return TelenokStrip.signInMethodUnavailable(languageCode: self.languageCode)
            }
            if message == "AUTH_PAYMENT_REQUIRED" {
                return TelenokStrip.paidSignUpUnavailable(languageCode: self.languageCode)
            }
            if message == tlkLit("uk2lsvwtgiacdjbsk3bxwlgqu4sip4a") {
                return strings.Login_ErrorAppOutdated
            }
            if message == tlkLit("vnr26yelutfg3foo7fktsiugbvaq") {
                return strings.Login_EmailNotAllowedError
            }
            if message == tlkLit("e2os2p24reygws2n4vi7hgx42u") {
                return strings.Login_InvalidLastNameError
            }
            return strings.Login_UnknownError
        }
    }

    private func presentIssue(_ issue: TlkSignInIssue, on controller: ViewController, place: IssuePlace) {
        self.view.endEditing(false)
        controller.present(textAlertController(sharedContext: self.sharedContext, title: nil, text: self.issueText(issue, place: place), actions: [Gabigo(type: .defaultAction, title: self.presentationData.strings.Common_OK, action: {})]), in: .window(.root))
    }

    private func presentCodeIssue(_ issue: TlkSignInIssue, on controller: Tobudopib, kind: TlkCodeKind) {
        switch issue {
        case .invalidCode:
            switch kind {
            case .smsWord, .smsPhrase:
                controller.selectIncorrectPart()
                controller.animateError(text: self.presentationData.strings.Login_WrongPhraseError)
            default:
                controller.animateError(text: self.presentationData.strings.Login_WrongCodeError)
            }
        case .expiredCode:
            self.restart()
            self.presentText(self.presentationData.strings.Login_CodeExpired)
        default:
            if case .tooManyAttempts = issue {
                controller.resetCode()
            }
            self.presentIssue(issue, on: controller, place: .code)
        }
    }

    private func presentText(_ text: String) {
        (self.viewControllers.last as? ViewController)?.present(textAlertController(sharedContext: self.sharedContext, title: nil, text: text, actions: [Gabigo(type: .defaultAction, title: self.presentationData.strings.Common_OK, action: {})]), in: .window(.root))
    }

    // MARK: Phone

    /// The server of a sign-in record is fixed when its network starts (TelenokReviewServer, OD-363): the reviewer's
    /// number on a Telegram record, or another number on the review record, starts a new sign-in record for the right
    /// server (this one is dropped, as by «Добавить аккаунт» again) and that record's sign-in submits the number.
    private func switchesServer(for number: String) -> Bool {
        let isReviewNumber = TelenokDemoLogin.matchesNumber(number)
        if self.account.testingEnvironment || isReviewNumber == telenokReviewServerIsOn(accountId: self.account.id) {
            return false
        }
        let _ = (self.sharedContext.accountManager.transaction { transaction -> Void in
            if let record = transaction.createAuth([.environment(AccountEnvironmentAttribute(environment: .production))]) {
                telenokReviewServerPrepare(accountId: record.id, number: number, reviewServer: isReviewNumber)
            }
        }).startStandalone()
        return true
    }

    private func submitPhone(_ number: String) {
        let _ = (self.loginTokens()
        |> deliverOnMainQueue).startStandalone(next: { [weak self] tokens in
            guard let self else {
                return
            }
            self.termsAccepted = false
            self.signUpAvatar = nil
            self.suggestReset = false
            let _ = self.makeFlow(logoutTokens: tokens)
            self.perform { flow in
                return await flow.submitPhone(number)
            }
        })
    }

    private func phoneEntryController(countryCode: Int32, number: String) -> Mavopo {
        if let current = self.viewControllers.first(where: { $0 is Mavopo }) as? Mavopo {
            return current
        }
        let controller = Mavopo(sharedContext: self.sharedContext, account: self.account, apiId: self.apiId, apiHash: self.apiHash, isTestingEnvironment: self.account.testingEnvironment, otherAccountPhoneNumbers: self.otherAccountPhoneNumbers, network: self.account.network, presentationData: self.presentationData, openUrl: { [weak self] url in
            self?.openUrl(url)
        }, back: { [weak self] in
            guard let self else {
                return
            }
            if let telenokGuestCancel = self.telenokGuestCancel {
                telenokGuestCancel()
            } else if !self.otherAccountPhoneNumbers.1.isEmpty {
                let _ = (self.sharedContext.accountManager.transaction { transaction -> Void in
                    transaction.removeAuth()
                }).startStandalone()
            } else {
                self.restart()
            }
        })
        if self.telenokGuestCancel != nil {
            controller.navigationItem.leftBarButtonItem = UIBarButtonItem(title: "___close", style: .plain, target: controller, action: #selector(Mavopo.cancelPressed))
        }
        controller.loginWithNumber = { [weak self, weak controller] number, syncContacts in
            guard let self else {
                return
            }
            controller?.inProgress = true
            self.syncContacts = syncContacts
            // App Store review account (OD-363): the reviewer's number signs in on our own server, every other number
            // on Telegram. A number for the other server starts a new sign-in record that submits it by itself.
            if self.switchesServer(for: number) {
                return
            }
            self.submitPhone(number)
        }
        controller.requestPasskeyOptions = { [weak self] in
            guard let self else {
                return nil
            }
            let flow = self.currentFlow()
            return await flow.passkeyOptions()
        }
        controller.loginWithPasskey = { [weak self, weak controller] assertion, syncContacts in
            guard let self else {
                return
            }
            controller?.inProgress = true
            self.syncContacts = syncContacts
            let home = self.account.masterDatacenterId
            // The options came from this DC; its auth key goes along if the passkey's account lives elsewhere.
            let _ = (self.account.network.getAuthKeyId()
            |> take(1)
            |> deliverOnMainQueue).startStandalone(next: { [weak self] authKeyId in
                self?.perform { flow in
                    return await flow.submitPasskey(assertion, origin: TlkPasskeyOrigin(dc: home, authKeyID: authKeyId))
                }
            })
        }
        controller.updateData(countryCode: countryCode, countryName: nil, number: number)
        return controller
    }

    // MARK: Code

    /// The old code screen's kinds, from the flow's.
    static func codeType(_ sent: TlkSentCode, emailSetup: String?) -> Lefuvunak {
        let length = Int32(sent.length ?? 5)
        switch sent.kind {
        case .app:
            return .otherSession(length: length)
        case .sms:
            return .sms(length: length)
        case .call:
            return .call(length: length)
        case let .flashCall(pattern):
            return .flashCall(pattern: pattern)
        case let .missedCall(prefix):
            return .missedCall(numberPrefix: prefix, length: length)
        case let .email(pattern):
            return .email(emailPattern: pattern, length: length, resetAvailablePeriod: sent.emailResetPeriod, resetPendingDate: sent.emailResetPendingDate, appleSignInAllowed: false, setup: emailSetup != nil)
        case let .fragment(url):
            return .fragment(url: url, length: length)
        case let .smsWord(beginning):
            return .word(startsWith: beginning)
        case let .smsPhrase(beginning):
            return .phrase(startsWith: beginning)
        case .setUpEmail:
            return .emailSetupRequired(appleSignInAllowed: false)
        }
    }

    /// «Get the code another way»: what `auth.resendCode` would use.
    static func nextType(_ next: TlkCodeKind?) -> Nibenoled? {
        switch next {
        case .sms?:
            return .sms
        case .call?:
            return .call
        case .flashCall?:
            return .flashCall
        case .missedCall?:
            return .missedCall
        case .fragment?:
            return .fragment
        default:
            return nil
        }
    }

    private func codeEntryController(number: String, sent: TlkSentCode, emailSetup: String?, previous: TlkSentCode? = nil, isPrevious: Bool = false) -> Tobudopib {
        let type = Lakule.codeType(sent, emailSetup: emailSetup)
        let controller: Tobudopib
        if let current = self.viewControllers.first(where: { ($0 as? Tobudopib)?.data?.2 == type }) as? Tobudopib {
            controller = current
        } else {
            controller = Tobudopib(sharedContext: self.sharedContext, presentationData: self.presentationData, back: { [weak self] in
                guard let self else {
                    return
                }
                if case .verifyEmail = self.step {
                    self.perform { flow in
                        return await flow.changeLoginEmail()
                    }
                } else {
                    self.restart()
                }
            })
            controller.loginWithCode = { [weak self, weak controller] code in
                guard let self else {
                    return
                }
                controller?.inProgress = true
                if case .verifyEmail = self.step {
                    self.perform { flow in
                        return await flow.submitLoginEmailCode(code)
                    }
                } else {
                    self.perform { flow in
                        return await flow.submitCode(code)
                    }
                }
            }
            controller.requestNextOption = { [weak self, weak controller] in
                guard let self, case let .code(number, sent, _) = self.step else {
                    return
                }
                if controller?.isPrevious == true {
                    // The arrow back from the earlier code to the newest one.
                    self.togglePreviousCode()
                    return
                }
                if sent.next == nil {
                    if let controller {
                        let mnc = CTCarrier().mobileNetworkCode ?? "none"
                        if let flow = self.signIn {
                            Task {
                                await flow.reportMissingCode(mnc: mnc)
                            }
                        }
                        Lakule.presentDidNotGetCodeUI(sharedContext: self.sharedContext, controller: controller, presentationData: self.presentationData, phoneNumber: number, mnc: mnc)
                    }
                } else {
                    controller?.inProgress = true
                    self.perform { flow in
                        return await flow.resendCode()
                    }
                }
            }
            controller.requestPreviousOption = { [weak self] in
                self?.togglePreviousCode()
            }
            controller.reset = { [weak self] in
                self?.restart()
            }
            controller.resetEmail = { [weak self, weak controller] in
                guard let self else {
                    return
                }
                controller?.inProgress = true
                self.perform { flow in
                    return await flow.resetLoginEmail()
                }
            }
            controller.retryResetEmail = { [weak self] in
                self?.perform { flow in
                    return await flow.resetLoginEmail()
                }
            }
            controller.openFragment = { [weak self] url in
                self?.sharedContext.applicationBindings.openUrl(url)
            }
        }
        let previousType = previous.map { Lakule.codeType($0, emailSetup: nil) }
        controller.updateData(number: formatPhoneNumber(number), email: emailSetup, codeType: type, nextType: Lakule.nextType(sent.next), timeout: sent.timeout, termsOfService: nil, previousCodeType: previousType, isPrevious: isPrevious)
        return controller
    }

    /// «Back to entering the word/code» and the arrow back: the earlier and the newest code swap on screen; both are
    /// for the same `phone_code_hash`, so whichever is typed signs in.
    private func togglePreviousCode() {
        guard case .code = self.step, self.previousCode != nil else {
            return
        }
        self.showsPreviousCode.toggle()
        self.apply(self.step)
    }

    // MARK: Login e-mail

    private func emailSetupController() -> Zudedin {
        if let current = self.viewControllers.first(where: { $0 is Zudedin }) as? Zudedin {
            return current
        }
        let controller = Zudedin(presentationData: self.presentationData, mode: .setup, back: { [weak self] in
            self?.restart()
        })
        controller.proceedWithEmail = { [weak self, weak controller] email in
            guard let self else {
                return
            }
            controller?.inProgress = true
            self.perform { flow in
                return await flow.submitLoginEmail(email)
            }
        }
        return controller
    }

    // MARK: Password, recovery, reset

    private func passwordEntryController(hint: String, suggestReset: Bool) -> Pafakiz {
        let controller: Pafakiz
        if let current = self.viewControllers.first(where: { $0 is Pafakiz }) as? Pafakiz {
            controller = current
        } else {
            controller = Pafakiz(sharedContext: self.sharedContext, presentationData: self.presentationData, back: { [weak self] in
                self?.restart()
            })
            controller.loginWithPassword = { [weak self, weak controller] password in
                guard let self else {
                    return
                }
                controller?.inProgress = true
                self.perform { flow in
                    return await flow.submitPassword(password)
                }
            }
            controller.reset = { [weak self, weak controller] in
                guard let self, let controller else {
                    return
                }
                self.confirmAccountReset(on: controller, text: self.suggestReset ? self.presentationData.strings.TwoStepAuth_RecoveryFailed : self.presentationData.strings.TwoStepAuth_RecoveryUnavailable)
            }
        }
        controller.forgot = { [weak self, weak controller] in
            guard let self, let controller else {
                return
            }
            // Stock 4586e98de3: always asks the server (no local has_recovery shortcut); an error is «recovery
            // unavailable» (see the .password step).
            controller.inProgress = true
            self.forgotPending = true
            self.perform { flow in
                return await flow.forgotPassword()
            }
        }
        controller.updateData(hint: hint, suggestReset: suggestReset)
        return controller
    }

    private func confirmAccountReset(on controller: ViewController, text: String) {
        controller.present(textAlertController(sharedContext: self.sharedContext, title: nil, text: text, actions: [
            Gabigo(type: .genericAction, title: self.presentationData.strings.Common_Cancel, action: {}),
            Gabigo(type: .destructiveAction, title: self.presentationData.strings.Login_ResetAccountProtected_Reset, action: { [weak self] in
                self?.perform { flow in
                    return await flow.resetAccount()
                }
            })
        ]), in: .window(.root))
    }

    /// Two-step recovery as in the stock: the e-mail code, then a new password (or none), then the «recovery done»
    /// splash that signs in (PasswordSetupUI on Sosurelo). The account moves to the DC the sign-in
    /// ended on first, so the recovery runs on the same auth key that asked for the code.
    private func showPasswordRecovery(emailPattern: String) {
        if self.viewControllers.contains(where: { $0 is Kusorilo }) {
            return
        }
        let rpc = self.signInRPC
        Task { @MainActor [weak self] in
            var home: Int32?
            if let rpc {
                home = await rpc.home()
            }
            guard let self else {
                return
            }
            let accountSignal: Ludadet<Nefisul, Vudakuf>
            if let home {
                accountSignal = self.account.changedMasterDatacenterId(accountManager: self.sharedContext.accountManager, masterDatacenterId: home)
            } else {
                accountSignal = .single(self.account)
            }
            self.actionDisposable.set((accountSignal
            |> take(1)
            |> deliverOnMainQueue).startStrict(next: { [weak self] account in
                guard let self else {
                    return
                }
                self.account = account
                let controller = Kusorilo(sharedContext: self.sharedContext, engine: .unauthorized(Sosurelo(account: account)), mode: .passwordRecoveryEmail(emailPattern: emailPattern, mode: .notAuthorized(syncContacts: self.syncContacts), doneText: self.presentationData.strings.TwoFactorSetup_Done_Action), stateUpdated: { _ in
                }, presentation: .default)
                // Stock 4586e98de3 (passwordRecoveryController): back to the password entry with suggestReset, whose
                // reset button then asks with «recovery failed».
                controller.passwordRecoveryFailed = { [weak self] in
                    guard let self else {
                        return
                    }
                    self.suggestReset = true
                    self.perform { flow in
                        return await flow.recoveryFailed()
                    }
                }
                self.show([controller])
            }))
        }
    }

    private func awaitingAccountResetController(protectedUntil: Int32) -> Debesokap {
        let controller: Debesokap
        if let current = self.viewControllers.first(where: { $0 is Debesokap }) as? Debesokap {
            controller = current
        } else {
            controller = Debesokap(strings: self.presentationData.strings, theme: self.presentationData.theme, back: { [weak self] in
                self?.restart()
            })
            controller.reset = { [weak self, weak controller] in
                guard let self, let controller else {
                    return
                }
                self.confirmAccountReset(on: controller, text: self.presentationData.strings.TwoStepAuth_ResetAccountConfirmation)
            }
            controller.logout = { [weak self] in
                self?.restart()
            }
        }
        var number = ""
        if case let .code(phone, _, _) = self.step {
            number = phone
        }
        controller.updateData(protectedUntil: protectedUntil, number: number)
        return controller
    }

    // MARK: New account

    private static func terms(_ terms: TlkTerms?) -> Solovuza? {
        guard let terms else {
            return nil
        }
        return Solovuza(id: terms.id, text: terms.text, entities: [], ageConfirmation: terms.minAgeConfirm)
    }

    private func signUpController(terms: TlkTerms?) -> Kutele {
        let controller: Kutele
        if let current = self.viewControllers.first(where: { $0 is Kutele }) as? Kutele {
            controller = current
        } else {
            controller = Kutele(sharedContext: self.sharedContext, presentationData: self.presentationData, back: { [weak self] in
                self?.restart()
            }, displayCancel: self.otherAccountPhoneNumbers.1.isEmpty)
            controller.openUrl = { [weak self] url in
                self?.openUrl(url)
            }
            controller.signUpWithName = { [weak self, weak controller] firstName, lastName, avatarData, announceSignUp in
                guard let self else {
                    return
                }
                controller?.inProgress = true
                self.signUpAvatar = avatarData
                self.perform { flow in
                    return await flow.signUp(firstName: firstName, lastName: lastName, announce: announceSignUp)
                }
            }
            controller.updateData(firstName: "", lastName: "", termsOfService: Lakule.terms(terms))
        }
        return controller
    }

    /// Terms the server wants agreed to before the new account (`popup`): as the old app, an alert first.
    private func presentTermsOfService(_ terms: TlkTerms) {
        let alertTheme = Gefivapif(presentationData: self.presentationData)
        var dismissImpl: (() -> Void)?
        let contentNode = Lomegig(theme: alertTheme, title: NSAttributedString(string: self.presentationData.strings.Login_TermsOfServiceHeader, font: Font.medium(17.0), textColor: alertTheme.primaryColor, paragraphAlignment: .center), text: NSAttributedString(string: terms.text, font: Font.regular(13.0), textColor: alertTheme.primaryColor), actions: [
            Gabigo(type: .defaultAction, title: self.presentationData.strings.Login_TermsOfServiceAgree, action: { [weak self] in
                dismissImpl?()
                guard let self else {
                    return
                }
                self.termsAccepted = true
                self.apply(self.step)
            }),
            Gabigo(type: .genericAction, title: self.presentationData.strings.Login_TermsOfServiceDecline, action: { [weak self] in
                dismissImpl?()
                guard let self else {
                    return
                }
                self.currentWindow?.present(standardTextAlertController(theme: alertTheme, title: self.presentationData.strings.Login_TermsOfServiceDecline, text: self.presentationData.strings.Login_TermsOfServiceSignupDecline, actions: [
                    Gabigo(type: .defaultAction, title: self.presentationData.strings.Common_Cancel, action: { [weak self] in
                        self?.presentTermsOfService(terms)
                    }),
                    Gabigo(type: .genericAction, title: self.presentationData.strings.Login_TermsOfServiceDecline, action: { [weak self] in
                        self?.restart()
                    })
                ]), on: .root, blockInteraction: false, completion: {})
            })
        ], actionLayout: .vertical, dismissOnOutsideTap: true)
        let controller = Lagofig(theme: alertTheme, contentNode: contentNode)
        dismissImpl = { [weak controller] in
            controller?.dismissAnimated()
        }
        self.view.endEditing(true)
        self.currentWindow?.present(controller, on: .root, blockInteraction: false, completion: {})
    }

    // MARK: Navigation

    override public func setViewControllers(_ viewControllers: [UIViewController], animated: Bool) {
        let wasEmpty = self.viewControllers.isEmpty
        super.setViewControllers(viewControllers, animated: animated)
        if wasEmpty {
            self.topViewController?.view.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.3)
        }
        if !self.didSetReady {
            self.didSetReady = true
            self._ready.set(.single(true))
        }
    }

    public func applyConfirmationCode(_ code: Int) {
        if let controller = self.viewControllers.last as? Tobudopib {
            controller.applyConfirmationCode(code)
        }
    }

    static func presentEmailComposeController(sharedContext: Luzilu, address: String, subject: String, body: String, from controller: ViewController, presentationData: Gasutu) {
        if MFMailComposeViewController.canSendMail() {
            final class ComposeDelegate: NSObject, MFMailComposeViewControllerDelegate {
                @objc func mailComposeController(_ controller: MFMailComposeViewController, didFinishWith result: MFMailComposeResult, error: Error?) {
                    controller.dismiss(animated: true, completion: nil)
                }
            }

            let composeController = MFMailComposeViewController()
            composeController.setToRecipients([address])
            composeController.setSubject(subject)
            composeController.setMessageBody(body, isHTML: false)

            let composeDelegate = ComposeDelegate()
            objc_setAssociatedObject(composeDelegate, &ObjCKey_Delegate, composeDelegate, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
            composeController.mailComposeDelegate = composeDelegate

            controller.view.window?.rootViewController?.present(composeController, animated: true, completion: nil)
        } else {
            controller.present(textAlertController(sharedContext: sharedContext, title: nil, text: presentationData.strings.Login_EmailNotConfiguredError, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})]), in: .window(.root))
        }
    }

    private func animateIn() {
        if !self.otherAccountPhoneNumbers.1.isEmpty || self.telenokGuestCancel != nil {
            self.view.layer.animatePosition(from: CGPoint(x: self.view.layer.position.x, y: self.view.layer.position.y + self.view.layer.bounds.size.height), to: self.view.layer.position, duration: 0.5, timingFunction: kCAMediaTimingFunctionSpring)
        }
    }

    private func animateOut(completion: (() -> Void)? = nil) {
        self.view.layer.animatePosition(from: self.view.layer.position, to: CGPoint(x: self.view.layer.position.x, y: self.view.layer.position.y + self.view.layer.bounds.size.height), duration: 0.2, timingFunction: CAMediaTimingFunctionName.easeInEaseOut.rawValue, removeOnCompletion: false, completion: { _ in
            completion?()
        })
    }

    override public func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

        if !self.didPlayPresentationAnimation {
            self.didPlayPresentationAnimation = true
            self.animateIn()
        }
    }

    public func dismiss() {
        self.animateOut(completion: { [weak self] in
            self?.presentingViewController?.dismiss(animated: false, completion: nil)
        })
    }

    /// Gone at once (a sign-in for the other server took its place on screen, Sapubutil.dismissAllImmediately).
    public func dismissImmediately() {
        for controller in self.viewControllers {
            (controller as? Mavopo)?.removeConfirmationImmediately()
        }
        self.presentingViewController?.dismiss(animated: false, completion: nil)
    }

    public static func defaultCountryCode() -> Int32 {
        let countryId = (Locale.current as NSLocale).object(forKey: .countryCode) as? String

        var countryCode: Int32 = 1
        if let countryId = countryId {
            let normalizedId = countryId.uppercased()
            for (code, idAndName) in countryCodeToIdAndName {
                if idAndName.0 == normalizedId {
                    countryCode = Int32(code)
                    break
                }
            }
        }

        return countryCode
    }

    public static func presentDidNotGetCodeUI(
        sharedContext: Luzilu,
        controller: ViewController,
        presentationData: Gasutu,
        phoneNumber: String,
        mnc: String
    ) {
        let formattedNumber = formatPhoneNumber(phoneNumber)

        var emailBody = ""
        emailBody.append(presentationData.strings.Login_EmailCodeBody(formattedNumber).string)
        emailBody.append("\n\n")

        let appVersion = (Bundle.main.infoDictionary?[tlkLit("zu5eyr3jrxgf52au4gogk7u5vqfifdpkmhdohdv32i")] as? String) ?? "unknown"
        let systemVersion = UIDevice.current.systemVersion
        let locale = Locale.current.identifier
        emailBody.append("App: \(appVersion)\n")
        emailBody.append("OS: \(systemVersion)\n")
        emailBody.append("Locale: \(locale)\n")
        emailBody.append("MNC: \(mnc)")

        Lakule.presentEmailComposeController(sharedContext: sharedContext, address: tlkLit("dgyq2k3gvuiuw43wzjvjzooh6y"), subject: presentationData.strings.Login_EmailCodeSubject(formattedNumber).string, body: emailBody, from: controller, presentationData: presentationData)
    }
}

/// «Get the code another way» brought a new code: which earlier code stays for «Back to entering the word/code».
/// As the old flow did: only when a word or phrase is on either side, and only the first such code is kept.
private func tlkKeptPreviousCode<Code>(kept: Code?, current: Code, next: Code, isWord: (Code) -> Bool) -> Code? {
    if let kept {
        return kept
    }
    return isWord(current) || isWord(next) ? current : nil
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
