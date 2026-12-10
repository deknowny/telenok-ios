import Foundation

/// Why the current step did not move on: what the screen says under its field.
public enum TlkSignInIssue: Hashable, Sendable {
    case invalidPhone
    case bannedPhone
    case tooManyAttempts
    case invalidCode
    case expiredCode
    case invalidPassword
    case invalidName
    case floodWait(seconds: Int32)
    case invalidEmail
    /// The account can be reset only after this many seconds (`2FA_CONFIRM_WAIT_X`).
    case resetAfter(seconds: Int32)
    /// The server refused something the flow cannot explain (the RPC message), or the network failed.
    case failed(String)
}

/// Where sign-in is. Each sign-in screen (S7) shows one step; the flow moves between them.
public enum TlkSignInStep: Hashable, Sendable {
    case phone(issue: TlkSignInIssue?)
    case code(phone: String, sent: TlkSentCode, issue: TlkSignInIssue?)
    case password(hint: String?, hasRecovery: Bool, issue: TlkSignInIssue?)
    case recovery(emailPattern: String, issue: TlkSignInIssue?)
    case signUp(phone: String, terms: TlkTerms?, issue: TlkSignInIssue?)
    /// The server wants a login e-mail before it sends the code (`sentCodeTypeSetUpEmailRequired`).
    case setUpEmail(phone: String, issue: TlkSignInIssue?)
    /// The code to confirm the new login e-mail went to it.
    case verifyEmail(phone: String, emailPattern: String, length: Int, issue: TlkSignInIssue?)
    case signedIn(TlkAuthorization)
}

/// The sign-in flow on the new core: phone → code → (password | sign-up) → signed in; DC migration
/// along the way. Every action returns the step it led to and also publishes it to `steps()`. An action that does
/// not fit the current step leaves it as it is.
public actor TlkSignIn {
    static let maxMigrations = 3

    private let transport: any TlkAuthTransport
    private let settings: TlkCodeSettings
    private var step: TlkSignInStep = .phone(issue: nil)
    private var phone: String?
    private var sent: TlkSentCode?
    /// The password step the e-mail recovery left, for `recoveryFailed`.
    private var passwordBeforeRecovery: (hint: String?, hasRecovery: Bool)?
    private var observers: [UUID: AsyncStream<TlkSignInStep>.Continuation] = [:]

    public init(transport: any TlkAuthTransport, settings: TlkCodeSettings = TlkCodeSettings()) {
        self.transport = transport
        self.settings = settings
    }

    public var current: TlkSignInStep {
        return self.step
    }

    /// The current step, then every later one.
    public func steps() -> AsyncStream<TlkSignInStep> {
        let id = UUID()
        let (stream, continuation) = AsyncStream.makeStream(of: TlkSignInStep.self, bufferingPolicy: .bufferingNewest(1))
        continuation.yield(self.step)
        self.observers[id] = continuation
        continuation.onTermination = { _ in
            Task { await self.dropObserver(id) }
        }
        return stream
    }

    // MARK: Phone and code

    @discardableResult
    public func submitPhone(_ phone: String) async -> TlkSignInStep {
        let digits = phone.filter { $0.isNumber }
        guard !digits.isEmpty else {
            return self.move(.phone(issue: .invalidPhone))
        }
        do {
            switch try await self.call(.sendCode(phone: digits, settings: self.settings)) {
            case let .sentCode(sent):
                self.phone = digits
                self.sent = sent
                if sent.kind == .setUpEmail {
                    return self.move(.setUpEmail(phone: digits, issue: nil))
                }
                return self.move(.code(phone: digits, sent: sent, issue: nil))
            case let .signedIn(authorization):
                return self.move(.signedIn(authorization))
            default:
                return self.move(.phone(issue: .failed("auth.sendCode: unexpected answer")))
            }
        } catch {
            return self.move(.phone(issue: TlkSignIn.issue(error)))
        }
    }

    @discardableResult
    public func submitCode(_ code: String) async -> TlkSignInStep {
        guard case .code = self.step, let phone = self.phone, let sent = self.sent else {
            return self.step
        }
        let digits = code.trimmingCharacters(in: .whitespacesAndNewlines)
        let call: TlkAuthCall
        if case .email = sent.kind {
            call = .signInWithEmail(phone: phone, hash: sent.phoneCodeHash, code: digits)
        } else {
            call = .signIn(phone: phone, hash: sent.phoneCodeHash, code: digits)
        }
        do {
            return try await self.finish(self.call(call))
        } catch let error as TlkRPCError {
            switch TlkAuthFailure(error) {
            case .passwordNeeded:
                return await self.openPassword()
            case .restart:
                return self.restart()
            default:
                return self.move(.code(phone: phone, sent: sent, issue: TlkSignIn.issue(error)))
            }
        } catch {
            return self.move(.code(phone: phone, sent: sent, issue: TlkSignIn.issue(error)))
        }
    }

    /// Asks for the code again the next way (`sent.next`).
    @discardableResult
    public func resendCode() async -> TlkSignInStep {
        guard case .code = self.step, let phone = self.phone, let sent = self.sent, sent.next != nil else {
            return self.step
        }
        do {
            guard case let .sentCode(next) = try await self.call(.resendCode(phone: phone, hash: sent.phoneCodeHash)) else {
                return self.move(.code(phone: phone, sent: sent, issue: .failed("auth.resendCode: unexpected answer")))
            }
            self.sent = next
            return self.move(.code(phone: phone, sent: next, issue: nil))
        } catch let error as TlkRPCError where TlkAuthFailure(error) == .restart {
            return self.restart()
        } catch {
            return self.move(.code(phone: phone, sent: sent, issue: TlkSignIn.issue(error)))
        }
    }

    /// Back to the phone number; the sent code is cancelled (`auth.cancelCode`, its answer does not matter).
    @discardableResult
    public func back() async -> TlkSignInStep {
        if let phone = self.phone, let sent = self.sent {
            _ = try? await self.transport.send(.cancelCode(phone: phone, hash: sent.phoneCodeHash), dc: nil)
        }
        self.phone = nil
        self.sent = nil
        return self.move(.phone(issue: nil))
    }

    /// «Didn't get the code?» with no other way left: the server hears it with the mobile network code
    /// (`auth.reportMissingCode`); the step stays, the answer does not matter.
    public func reportMissingCode(mnc: String) async {
        guard case .code = self.step, let phone = self.phone, let sent = self.sent else {
            return
        }
        _ = try? await self.transport.send(.reportMissingCode(phone: phone, hash: sent.phoneCodeHash, mnc: mnc), dc: nil)
    }

    /// The login e-mail is lost: the code goes another way (`auth.resetLoginEmail`). Only for a code sent by e-mail.
    @discardableResult
    public func resetLoginEmail() async -> TlkSignInStep {
        guard case .code = self.step, let phone = self.phone, let sent = self.sent, case .email = sent.kind else {
            return self.step
        }
        do {
            switch try await self.call(.resetLoginEmail(phone: phone, hash: sent.phoneCodeHash)) {
            case let .sentCode(next):
                self.sent = next
                return self.move(.code(phone: phone, sent: next, issue: nil))
            case let .signedIn(authorization):
                return self.move(.signedIn(authorization))
            default:
                return self.move(.code(phone: phone, sent: sent, issue: .failed("auth.resetLoginEmail: unexpected answer")))
            }
        } catch let error as TlkRPCError where TlkAuthFailure(error) == .restart {
            return self.restart()
        } catch {
            return self.move(.code(phone: phone, sent: sent, issue: TlkSignIn.issue(error)))
        }
    }

    // MARK: Login e-mail

    /// Sends a code to the login e-mail the server asked for.
    @discardableResult
    public func submitLoginEmail(_ email: String) async -> TlkSignInStep {
        guard case .setUpEmail = self.step, let phone = self.phone, let sent = self.sent else {
            return self.step
        }
        let address = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard address.contains("@") else {
            return self.move(.setUpEmail(phone: phone, issue: .invalidEmail))
        }
        do {
            guard case let .emailCodeSent(pattern, length) = try await self.call(.sendLoginEmailCode(phone: phone, hash: sent.phoneCodeHash, email: address)) else {
                return self.move(.setUpEmail(phone: phone, issue: .failed("account.sendVerifyEmailCode: unexpected answer")))
            }
            return self.move(.verifyEmail(phone: phone, emailPattern: pattern, length: length, issue: nil))
        } catch let error as TlkRPCError where TlkAuthFailure(error) == .restart {
            return self.restart()
        } catch {
            return self.move(.setUpEmail(phone: phone, issue: TlkSignIn.issue(error)))
        }
    }

    /// Confirms the login e-mail; the sign-in code then goes out (usually to that e-mail).
    @discardableResult
    public func submitLoginEmailCode(_ code: String) async -> TlkSignInStep {
        guard case let .verifyEmail(phone, pattern, length, _) = self.step, let sent = self.sent else {
            return self.step
        }
        do {
            switch try await self.call(.verifyLoginEmail(phone: phone, hash: sent.phoneCodeHash, code: code.trimmingCharacters(in: .whitespacesAndNewlines))) {
            case let .emailVerified(_, next):
                self.sent = next
                return self.move(.code(phone: phone, sent: next, issue: nil))
            case let .signedIn(authorization):
                return self.move(.signedIn(authorization))
            default:
                return self.move(.verifyEmail(phone: phone, emailPattern: pattern, length: length, issue: .failed("account.verifyEmail: unexpected answer")))
            }
        } catch let error as TlkRPCError where TlkAuthFailure(error) == .restart {
            return self.restart()
        } catch {
            return self.move(.verifyEmail(phone: phone, emailPattern: pattern, length: length, issue: TlkSignIn.issue(error)))
        }
    }

    /// Back from the e-mail steps to the e-mail field.
    @discardableResult
    public func changeLoginEmail() -> TlkSignInStep {
        guard case let .verifyEmail(phone, _, _, _) = self.step else {
            return self.step
        }
        return self.move(.setUpEmail(phone: phone, issue: nil))
    }

    // MARK: Two-step password

    @discardableResult
    public func submitPassword(_ password: String) async -> TlkSignInStep {
        guard case let .password(hint, hasRecovery, _) = self.step else {
            return self.step
        }
        // A challenge serves one attempt; a stale one (SRP_ID_INVALID) is fetched once more.
        for attempt in 0 ..< 2 {
            do {
                guard case let .password(info) = try await self.call(.getPassword), let algo = info.algo, let challenge = info.challenge else {
                    return self.move(.password(hint: hint, hasRecovery: hasRecovery, issue: .failed("account.getPassword: no SRP parameters")))
                }
                let proof: TlkSRPProof
                do {
                    proof = try TlkSRP.proof(password: password, algo: algo, challenge: challenge)
                } catch {
                    return self.move(.password(hint: info.hint, hasRecovery: info.hasRecovery, issue: .failed("SRP: \(error)")))
                }
                return try await self.finish(self.call(.checkPassword(proof)))
            } catch let error as TlkRPCError where TlkAuthFailure(error) == .staleChallenge && attempt == 0 {
                continue
            } catch {
                return self.move(.password(hint: hint, hasRecovery: hasRecovery, issue: TlkSignIn.issue(error)))
            }
        }
        return self.move(.password(hint: hint, hasRecovery: hasRecovery, issue: .failed("SRP_ID_INVALID")))
    }

    /// «Forgot password»: the code goes to the recovery e-mail.
    @discardableResult
    public func forgotPassword() async -> TlkSignInStep {
        guard case let .password(hint, hasRecovery, _) = self.step else {
            return self.step
        }
        do {
            guard case let .recoveryEmail(pattern) = try await self.call(.requestPasswordRecovery) else {
                return self.move(.password(hint: hint, hasRecovery: hasRecovery, issue: .failed("auth.requestPasswordRecovery: unexpected answer")))
            }
            self.passwordBeforeRecovery = (hint, hasRecovery)
            return self.move(.recovery(emailPattern: pattern, issue: nil))
        } catch {
            return self.move(.password(hint: hint, hasRecovery: hasRecovery, issue: TlkSignIn.issue(error)))
        }
    }

    /// The e-mail recovery gave up (the stock TwoFactorDataInputScreen's `passwordRecoveryFailed`): back to the
    /// password, as the stock does (passwordEntry with suggestReset), where the account reset is offered.
    /// Stock: submodules/AuthorizationUI/Sources/AuthorizationSequenceController.swift@4586e98de3 passwordRecoveryController.
    @discardableResult
    public func recoveryFailed() async -> TlkSignInStep {
        guard case .recovery = self.step, let saved = self.passwordBeforeRecovery else {
            return self.step
        }
        return self.move(.password(hint: saved.hint, hasRecovery: saved.hasRecovery, issue: nil))
    }

    @discardableResult
    public func submitRecoveryCode(_ code: String) async -> TlkSignInStep {
        guard case let .recovery(pattern, _) = self.step else {
            return self.step
        }
        do {
            return try await self.finish(self.call(.recoverPassword(code: code.trimmingCharacters(in: .whitespacesAndNewlines))))
        } catch {
            return self.move(.recovery(emailPattern: pattern, issue: TlkSignIn.issue(error)))
        }
    }

    /// The password is forgotten and cannot be recovered: the account is deleted (`account.deleteAccount`, as the
    /// old app's «Reset account»), and the same number gets a new code to make a new one. The server may make it wait
    /// a week first (`2FA_CONFIRM_WAIT_X` → issue `.resetAfter`).
    @discardableResult
    public func resetAccount() async -> TlkSignInStep {
        switch self.step {
        case .password, .recovery:
            break
        default:
            return self.step
        }
        do {
            _ = try await self.call(.deleteAccount(reason: TlkSignIn.resetReason))
        } catch let error as TlkRPCError {
            if case let .resetWait(seconds) = TlkAuthFailure(error) {
                return self.move(self.step.with(issue: .resetAfter(seconds: seconds)))
            }
            return self.move(self.step.with(issue: TlkSignIn.issue(error)))
        } catch {
            return self.move(self.step.with(issue: TlkSignIn.issue(error)))
        }
        guard let phone = self.phone else {
            return self.restart()
        }
        self.phone = nil
        self.sent = nil
        return await self.submitPhone(phone)
    }

    /// The reason the old app sends with the reset.
    static let resetReason = "Forgot password"

    // MARK: New account

    /// `announce` false: the contacts who have the number are not told the account appeared.
    @discardableResult
    public func signUp(firstName: String, lastName: String, announce: Bool = true) async -> TlkSignInStep {
        guard case let .signUp(phone, terms, _) = self.step, let sent = self.sent else {
            return self.step
        }
        let first = firstName.trimmingCharacters(in: .whitespacesAndNewlines)
        let last = lastName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !first.isEmpty else {
            return self.move(.signUp(phone: phone, terms: terms, issue: .invalidName))
        }
        do {
            let call: TlkAuthCall = announce ? .signUp(phone: phone, hash: sent.phoneCodeHash, firstName: first, lastName: last) : .signUpSilently(phone: phone, hash: sent.phoneCodeHash, firstName: first, lastName: last)
            return try await self.finish(self.call(call))
        } catch let error as TlkRPCError where TlkAuthFailure(error) == .restart {
            return self.restart()
        } catch {
            return self.move(.signUp(phone: phone, terms: terms, issue: TlkSignIn.issue(error)))
        }
    }

    // MARK: Passkey

    /// What the device's passkey must sign (`auth.initPasskeyLogin`), as WebAuthn request options JSON; nil when the
    /// server offers no passkey sign-in. Asked at the home DC; the step does not change.
    public func passkeyOptions() async -> String? {
        guard case let .passkeyOptions(json)? = try? await self.call(.initPasskeyLogin) else {
            return nil
        }
        return json
    }

    /// Signs in with the passkey's assertion. When the passkey's account lives on another DC (its user handle says
    /// so), the home moves there and `origin` — the DC and auth key the options came from — goes along, as the
    /// server wants. A 2FA password may follow.
    @discardableResult
    public func submitPasskey(_ assertion: TlkPasskeyAssertion, origin: TlkPasskeyOrigin) async -> TlkSignInStep {
        guard case .phone = self.step else {
            return self.step
        }
        var from: TlkPasskeyOrigin?
        if let dc = assertion.datacenter, dc != origin.dc {
            await self.transport.moveHome(to: dc)
            from = origin
        }
        do {
            return try await self.finish(self.call(.finishPasskeyLogin(assertion, from: from)))
        } catch let error as TlkRPCError where TlkAuthFailure(error) == .passwordNeeded {
            return await self.openPassword()
        } catch {
            return self.move(.phone(issue: TlkSignIn.issue(error)))
        }
    }

    // MARK: Internals

    private func finish(_ reply: TlkAuthReply) async -> TlkSignInStep {
        switch reply {
        case let .authorization(authorization), let .signedIn(authorization), let .loginTokenSuccess(authorization):
            return self.move(.signedIn(authorization))
        case let .signUpRequired(terms):
            guard let phone = self.phone else {
                return self.restart()
            }
            return self.move(.signUp(phone: phone, terms: terms, issue: nil))
        default:
            return self.move(.phone(issue: .failed("unexpected answer: \(reply)")))
        }
    }

    private func openPassword() async -> TlkSignInStep {
        do {
            guard case let .password(info) = try await self.call(.getPassword) else {
                return self.move(.phone(issue: .failed("account.getPassword: unexpected answer")))
            }
            return self.move(.password(hint: info.hint, hasRecovery: info.hasRecovery, issue: nil))
        } catch {
            return self.move(.phone(issue: TlkSignIn.issue(error)))
        }
    }

    private func restart() -> TlkSignInStep {
        self.phone = nil
        self.sent = nil
        return self.move(.phone(issue: nil))
    }

    /// Sends at home, following `*_MIGRATE_X` (the home moves, the call repeats) up to a few times.
    private func call(_ call: TlkAuthCall) async throws -> TlkAuthReply {
        var migrations = 0
        while true {
            do {
                return try await self.transport.send(call, dc: nil)
            } catch let error as TlkRPCError {
                if case let .migrate(dc) = TlkAuthFailure(error), migrations < TlkSignIn.maxMigrations {
                    migrations += 1
                    await self.transport.moveHome(to: dc)
                    continue
                }
                throw error
            }
        }
    }

    private func move(_ step: TlkSignInStep) -> TlkSignInStep {
        self.step = step
        for continuation in self.observers.values {
            continuation.yield(step)
        }
        return step
    }

    private func dropObserver(_ id: UUID) {
        self.observers[id] = nil
    }

    static func issue(_ error: any Error) -> TlkSignInIssue {
        guard let error = error as? TlkRPCError else {
            return .failed(String(describing: error))
        }
        switch TlkAuthFailure(error) {
        case .invalidPhone:
            return .invalidPhone
        case .bannedPhone:
            return .bannedPhone
        case .tooManyAttempts:
            return .tooManyAttempts
        case .invalidCode:
            return .invalidCode
        case .expiredCode:
            return .expiredCode
        case .invalidPassword:
            return .invalidPassword
        case .invalidName:
            return .invalidName
        case let .floodWait(seconds):
            return .floodWait(seconds: seconds)
        case .invalidEmail:
            return .invalidEmail
        case let .resetWait(seconds):
            return .resetAfter(seconds: seconds)
        default:
            return .failed(error.message)
        }
    }
}

extension TlkSignInStep {
    /// The same step with another issue under its field (steps without one stay as they are).
    func with(issue: TlkSignInIssue?) -> TlkSignInStep {
        switch self {
        case .phone:
            return .phone(issue: issue)
        case let .code(phone, sent, _):
            return .code(phone: phone, sent: sent, issue: issue)
        case let .password(hint, hasRecovery, _):
            return .password(hint: hint, hasRecovery: hasRecovery, issue: issue)
        case let .recovery(pattern, _):
            return .recovery(emailPattern: pattern, issue: issue)
        case let .signUp(phone, terms, _):
            return .signUp(phone: phone, terms: terms, issue: issue)
        case let .setUpEmail(phone, _):
            return .setUpEmail(phone: phone, issue: issue)
        case let .verifyEmail(phone, pattern, length, _):
            return .verifyEmail(phone: phone, emailPattern: pattern, length: length, issue: issue)
        case .signedIn:
            return self
        }
    }
}
