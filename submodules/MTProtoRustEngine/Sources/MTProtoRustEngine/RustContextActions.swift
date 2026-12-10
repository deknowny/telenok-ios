import Foundation
import TlkReactive
import TlkKernel
import TlkNetContext
import TlkWireCrypto
import MTHellEngineFFI
import Godaduta

/// The account's key, transfer and logout-check actions on mthell: the factory of `TlkNetAuthCoordinator`
/// (OD-342, plan 1.1 step 3; MtProtoKit's `MTDatacenterAuthAction` / `MTDatacenterTransferAuthAction` and
/// their factories on `MTContext` before). Keys are made, the logout check binds its key, and authorizations
/// are transferred over the engine, so over whatever route reaches Telegram (TCP, HTTP, HTTPS or WSS). The
/// coordinator decides when and how many (one action per datacenter and selector, its backoff); the actions
/// store what they make into `TlkNetState`. Installed by `Nozizove.activate()` and removed by
/// `deactivate()`, which ends every action still running (the coordinator asks the next factory again).
final class Gumire: TlkAuthActionFactory {
    let runtime: Pivonepep
    let serverPublicKeys: [String]
    let httpPort: UInt16
    let registry: Moripi
    private weak var context: TlkNetAccount?

    init(runtime: Pivonepep, context: TlkNetAccount, serverPublicKeys: [String], httpPort: UInt16) {
        self.runtime = runtime
        self.context = context
        self.serverPublicKeys = serverPublicKeys
        self.httpPort = httpPort
        self.registry = Moripi.of(context)
    }

    /// The registry names these actions at once; the coordinator takes them as its factory on the state's
    /// queue, where it starts every action, so an action started after this block is ours.
    func install() {
        guard let context = self.context else {
            return
        }
        let _ = self.registry.setActiveActions(self, replacing: nil)
        context.state.perform { [weak context] in
            guard let context = context, self.registry.isActive(self) else {
                return
            }
            context.auth.factory = self
        }
        rustEngineImportantLog("[MTProtoRust] keys and authorization transfers of the account go over the engine")
    }

    /// The registry stops naming these actions at once; on the state's queue the coordinator drops them as its
    /// factory (unless another engine's are set by then) and ends every running action without a verdict, to
    /// be asked again of the next factory.
    func uninstall() {
        guard let context = self.context, self.registry.setActiveActions(nil, replacing: self) else {
            return
        }
        context.state.perform { [weak context] in
            guard let context = context else {
                return
            }
            if context.auth.factory === self {
                context.auth.factory = nil
            }
            context.auth.abandonRunningActions()
        }
        rustEngineImportantLog("[MTProtoRust] keys and authorization transfers of the account no longer go over this engine")
    }

    // MARK: TlkAuthActionFactory

    func startKeyAction(datacenterId: Int, selector: TlkAuthKeySelector, isCdn: Bool, skipBind: Bool, completion: @escaping @Sendable (TlkAuthActionResult) -> Void) -> TlkAuthAction {
        let action = Ranebes(actions: self, context: self.context, datacenterId: datacenterId, purpose: .makeKey(selector: selector, isCdn: isCdn), completion: { result in
            completion(result ? .success : .failure)
        })
        action.start()
        return action
    }

    func startTransferAction(masterDatacenterId: Int, datacenterId: Int, authToken: Int64, completion: @escaping @Sendable (Bool) -> Void) -> TlkAuthAction {
        let action = Zofonuvon(actions: self, context: self.context, masterDatacenterId: masterDatacenterId, destinationDatacenterId: datacenterId, authToken: authToken, completion: completion)
        action.start()
        return action
    }

    func startLogoutCheck(datacenterId: Int, authInfo: TlkAuthInfo, completion: @escaping @Sendable (Bool) -> Void) -> TlkAuthAction {
        let action = Ranebes(actions: self, context: self.context, datacenterId: datacenterId, purpose: .checkPermanentKey(authInfo), completion: { removed in
            completion(removed)
        })
        action.start()
        return action
    }
}

/// A key action on the engine, one of two kinds:
/// - making a permanent key (or a CDN datacenter's key with the CDN's RSA keys): a key-only engine session makes
///   it, and it is stored unless a key appeared meanwhile, which is kept. An attempt that makes no key within
///   `permanentKeyTimeout` fails, and the coordinator asks again with its backoff;
/// - the logout check (`checkPermanentKey`): an engine session binds one fresh temporary key to the probed key
///   and reports the bind, never storing anything. A refusal counts as "the server does not know the key" only
///   with the account registry's evidence (`rustEnginePermanentKeyUnknownDenial`, which includes tdlib's day-long
///   immunity for a key the server answered under or bound), and then only if a call sent under the permanent key
///   itself, as tdlib validates its main key, gets no answer but `AuthKeyInvalid` (-404 twice, the second on a
///   fresh connection), and the evidence still holds after it. Refused binds alone never log anyone out.
///
/// `completion` gets `true` for a stored key (making) or a confirmed unknown key (check), once.
final class Ranebes: TlkAuthAction {
    enum Ziditire {
        case makeKey(selector: TlkAuthKeySelector, isCdn: Bool)
        case checkPermanentKey(TlkAuthInfo)
    }

    static var permanentKeyTimeout: Double = 300.0
    /// MTContext's `_loggedOutCheckTimeout`: a check without a verdict by then ends with none.
    static var logoutCheckTimeout: Double = 120.0
    /// A time difference measured by the key's handshake replaces the account's only when they disagree by
    /// more than this: the handshake's is coarse (half a round trip), the sessions correct it precisely.
    static let timeDifferenceTolerance: Double = 10.0

    private let actions: Gumire
    private weak var context: TlkNetAccount?
    private let datacenterId: Int
    private let purpose: Ziditire
    private let completion: (Bool) -> Void
    private let queue = Tafomefe(name: "me.telenok.MTProtoRust.session")
    private let finished = Atomic<Bool>(value: false)
    private var session: Vomevivu?
    private var validationSession: Vomevivu?
    private var timer: TlkReactive.Timer?
    private var transientFailures = 0
    private var creationFailures = 0

    init(actions: Gumire, context: TlkNetAccount?, datacenterId: Int, purpose: Ziditire, completion: @escaping (Bool) -> Void) {
        self.actions = actions
        self.context = context
        self.datacenterId = datacenterId
        self.purpose = purpose
        self.completion = completion
    }

    func start() {
        self.queue.async {
            guard let context = self.context, self.datacenterId != 0 else {
                self.report(false)
                return
            }
            switch self.purpose {
            case let .makeKey(selector, isCdn):
                if selector != .persistent {
                    // mthell makes and binds temporary keys inside its sessions; nobody asks for one here.
                    self.fail("[MTProtoRust dc\(self.datacenterId)] a temporary key (selector \(selector.rawValue)) is not made outside a session")
                    return
                }
                if context.state.authInfo(datacenterId: self.datacenterId, selector: .persistent) != nil {
                    self.report(true)
                    return
                }
                self.startPermanentKey(context: context, isCdn: isCdn)
            case let .checkPermanentKey(authInfo):
                self.startCheck(context: context, key: authInfo.authKey, keyId: authInfo.authKeyId)
            }
        }
    }

    func cancel() {
        let _ = self.finished.swap(true)
        self.queue.async {
            self.stopSessions()
        }
    }

    private func report(_ value: Bool) {
        if self.finished.swap(true) {
            return
        }
        self.completion(value)
    }

    private func stopSessions() {
        self.timer?.invalidate()
        self.timer = nil
        self.session?.stop()
        self.session = nil
        self.validationSession?.stop()
        self.validationSession = nil
    }

    private func fail(_ reason: String) {
        rustEngineImportantLog(reason)
        self.stopSessions()
        self.report(false)
    }

    private func startTimer(_ timeout: Double, _ reason: String) {
        let timer = TlkReactive.Timer(timeout: timeout, repeat: false, completion: { [weak self] in
            self?.fail(reason)
        }, queue: self.queue)
        self.timer = timer
        timer.start()
    }

    // MARK: Making a key

    private func startPermanentKey(context: TlkNetAccount, isCdn: Bool) {
        if self.session != nil || self.finished.with({ $0 }) {
            return
        }
        let publicKeys: [String]
        if isCdn {
            publicKeys = context.state.publicKeys(datacenterId: self.datacenterId).map(\.key)
            if publicKeys.isEmpty {
                context.publicKeysRequired(datacenterId: self.datacenterId)
                self.fail("[MTProtoRust dc\(self.datacenterId) cdn] no RSA keys of the CDN yet; asked for them")
                return
            }
        } else {
            publicKeys = self.actions.serverPublicKeys
        }
        self.session = Vomevivu(runtime: self.actions.runtime, context: context, datacenterId: self.datacenterId, purpose: .makePermanentKey, serverPublicKeys: publicKeys, httpPort: self.actions.httpPort, queue: self.queue, onEvent: { [weak self, weak context] event in
            guard let self = self, let context = context else {
                return
            }
            self.handleKeyMakerEvent(event, context: context, isCdn: isCdn)
        })
        self.startTimer(Ranebes.permanentKeyTimeout, "[MTProtoRust dc\(self.datacenterId)\(tlkLit("hj4nvxaxs7bfkgg5aozc25ba2gwpi4k3yxwpjv2e"))\(Int(Ranebes.permanentKeyTimeout)) s; the coordinator asks again")
    }

    private func handleKeyMakerEvent(_ event: Bidalo, context: TlkNetAccount, isCdn: Bool) {
        let prefix = self.session?.logPrefix ?? tlkLit("ev2gmeanl4swwe2tju74jzxloo3mv3mardqf2")
        switch event.kind {
        case .authKeyCreated:
            guard rustEngineCreatedKeyKind(flags: event.flags) == .permanent, !self.finished.with({ $0 }) else {
                return
            }
            guard let key = event.payload, key.count == 256 else {
                self.fail("\(prefix)\(tlkLit("wil6nl6ojn2yksxoxixjajekvpdhyuoywfcyxzddxkqindbp7b5bwos7egdnjos6ovugczo754ejgqczyzuc2joxlzmyk"))")
                return
            }
            let expectedDatacenterId = Int32(rustEngineObfuscationDatacenterId(datacenterId: self.datacenterId, isTestingEnvironment: context.isTestingEnvironment, preferForMedia: false, reviewServer: context.state.serverPublicKeysOverride != nil))
            if event.code != expectedDatacenterId && !isCdn {
                self.fail("\(prefix)\(tlkLit("i4wnzvqxrtbf4volbssgg3lb32wk2n2v2g4plrse"))\(event.code), not \(expectedDatacenterId); dropped")
                return
            }
            let keyId = Lunezap.authKeyId(key)
            self.stopSessions()
            let current = context.state.globalTimeDifference()
            if !isCdn && event.value1.isFinite && abs(event.value1 - current) > Ranebes.timeDifferenceTolerance {
                context.state.setGlobalTimeDifference(event.value1)
            }
            let serverTime = Date().timeIntervalSince1970 + (event.value1.isFinite ? event.value1 : current)
            let timestamp = rustEngineMessageId(seconds: serverTime) ?? 0
            let salt = TlkSaltInfo(salt: event.integer1, firstValidMessageId: timestamp, lastValidMessageId: timestamp + (Int64(29 * 60) << 32))
            let authInfo = TlkAuthInfo(authKey: key, authKeyId: keyId, saltSet: [salt])
            let datacenterId = self.datacenterId
            let stored: Bool = context.state.performSync {
                if let existing = context.state.authInfo(datacenterId: datacenterId, selector: .persistent) {
                    rustEngineImportantLog("\(prefix)\(tlkLit("p7ll43os6llalxmxy7enqylhzdkgelyz"))\(keyId), but key \(existing.authKeyId) appeared meanwhile; keeping that one")
                    return false
                }
                context.state.updateAuthInfo(authInfo, datacenterId: datacenterId, selector: .persistent)
                return true
            }
            if stored {
                rustEngineImportantLog("\(prefix)\(tlkLit("p7ll43os6llalxmxy7enqylhzdkgelyz"))\(keyId)")
            }
            self.report(true)
        case .authKeyCreationFailed:
            self.creationFailures += 1
            if self.creationFailures <= 3 || self.creationFailures % 10 == 0 {
                rustEngineImportantLog("\(prefix)\(tlkLit("kxl77qhn62ij3xywmdcefofo7yzlie6ghivlgfq"))\(self.creationFailures)): \(event.text)")
            }
        default:
            break
        }
    }

    // MARK: Logout check

    private func startCheck(context: TlkNetAccount, key: Data, keyId: Int64) {
        if self.session != nil || self.finished.with({ $0 }) {
            return
        }
        rustEngineImportantLog("[MTProtoRust dc\(self.datacenterId)\(tlkLit("upagz5rgebf6giecucd3jrmjlw3fkim7vvyeykhpmioeoatowbrlidmgjugrjfad67puyowhau6lpbo7"))\(keyId)")
        self.session = Vomevivu(runtime: self.actions.runtime, context: context, datacenterId: self.datacenterId, purpose: .checkPermanentKey(key: key), serverPublicKeys: self.actions.serverPublicKeys, httpPort: self.actions.httpPort, queue: self.queue, onEvent: { [weak self, weak context] event in
            guard let self = self, let context = context else {
                return
            }
            self.handleCheckEvent(event, key: key, keyId: keyId, context: context)
        })
        self.startTimer(Ranebes.logoutCheckTimeout, "[MTProtoRust dc\(self.datacenterId)] the logout check of key \(keyId) has no verdict after \(Int(Ranebes.logoutCheckTimeout)) s")
    }

    private func handleCheckEvent(_ event: Bidalo, key: Data, keyId: Int64, context: TlkNetAccount) {
        let prefix = self.session?.logPrefix ?? tlkLit("ev2gmeanl4swwe2tju74jzxloo3mjzeor34v2")
        switch event.kind {
        case .temporaryKeyBound:
            rustEngineImportantLog("\(prefix)\(tlkLit("d3y4ww4qe643t5xnugri3cqqgjdsuysm7cwqqfeqdexynfqr7oma"))\(keyId)")
            self.actions.registry.noteBound(datacenterId: self.datacenterId, keyId: keyId, at: rustEngineMonotonicNow())
            self.stopSessions()
            self.report(false)
        case .temporaryKeyBindFailed:
            switch rustEngineKeyProbeOutcome(code: event.code, text: event.text) {
            case .keyUnknown:
                self.session?.stop()
                self.session = nil
                self.confirmUnknown(key: key, keyId: keyId, context: context, prefix: prefix)
            case .retrying:
                self.transientFailures += 1
                rustEngineImportantLog("\(prefix)\(tlkLit("fnahagzrckliwwsqxqdmykfpdmj7r5z2wf7q"))\(event.code) \(event.text) (\(self.transientFailures))")
                if self.transientFailures >= rustEngineKeyProbeTransientFailures {
                    self.stopSessions()
                    self.report(false)
                }
            case .noVerdict:
                rustEngineImportantLog("\(prefix)\(tlkLit("xwwi3f3vu2avnicijattz4nlvwxixmc453msc47qw36a"))\(event.code) \(event.text)\(tlkLit("uo7vhmraqg2uabmzsr5mmkcmrsj2bc5h5qjymbultysokgxkadu3slq"))")
                self.stopSessions()
                self.report(false)
            }
        default:
            break
        }
    }

    private func confirmUnknown(key: Data, keyId: Int64, context: TlkNetAccount, prefix: String) {
        self.actions.registry.confirmUnknown(datacenterId: self.datacenterId, keyId: keyId, queue: self.queue, completion: { [weak self, weak context] denial in
            guard let self = self else {
                return
            }
            if let denial = denial {
                rustEngineImportantLog("\(prefix)\(tlkLit("t7abd7bi5nlgy7wrffwqr5vp2ybnnnpu4cm4f27z45movnvkjnrj24gbqsh6mmkmw26q"))\(denial)")
                self.stopSessions()
                self.report(false)
            } else if let context = context {
                self.validateMainKey(key: key, keyId: keyId, context: context, prefix: prefix)
            } else {
                self.report(false)
            }
        })
    }

    /// The last step before a verdict, as in tdlib's `Session` (`need_check_main_key_`): tdlib never logs out
    /// on refused binds alone, it sends a call under the permanent key itself. Any answer from the server,
    /// an error included, means the server knows the key. Only `AuthKeyInvalid` (-404, twice, the second
    /// on a fresh connection) after the refusals confirms it does not, and only if the evidence still holds
    /// then: another session may have had an answer under the key meanwhile. No answer leaves it to the
    /// check's deadline, without a verdict.
    private func validateMainKey(key: Data, keyId: Int64, context: TlkNetAccount, prefix: String) {
        guard !self.finished.with({ $0 }) else {
            return
        }
        rustEngineImportantLog("\(prefix)\(tlkLit("zk7r5hcjpdkjua7ddjfezvzr2ncowt4k4jhxtsettajrmupwupukflkcohv4doutvsgav6qyw6ikax32no5yncuovzc4juq"))\(keyId) itself")
        var requestId: UInt64 = 0
        let session = Vomevivu(runtime: self.actions.runtime, context: context, datacenterId: self.datacenterId, purpose: .validatePermanentKey(key: key), serverPublicKeys: [], httpPort: self.actions.httpPort, queue: self.queue, onEvent: { [weak self] event in
            guard let self = self, !self.finished.with({ $0 }), self.validationSession != nil else {
                return
            }
            switch event.kind {
            case .completed where event.requestId == requestId && requestId != 0, .failed where event.requestId == requestId && requestId != 0 && rustEngineFailureIsAnswerUnderKey(code: event.code, text: event.text):
                rustEngineImportantLog("\(prefix)\(tlkLit("sdfxd5b6dcnwtg6lzm2mfxqnqzeenlqvhbmqser4xng3wjvrgzgckwkzzrhscwwxf6glyf2dudktq"))\(keyId) (\(event.code) \(event.text)\(tlkLit("4fdejsf4h4zzxfxrrhqsb7ioj4pbecp4s3zbu2dluh4l4baftla2dkwd2bdgkpicphinnysfuje24jwhau2z5hm6ti"))")
                self.actions.registry.noteAnswered(datacenterId: self.datacenterId, keyId: keyId, at: rustEngineMonotonicNow())
                self.stopSessions()
                self.report(false)
            case .authKeyInvalid:
                self.validationSession?.stop()
                self.validationSession = nil
                self.actions.registry.confirmUnknown(datacenterId: self.datacenterId, keyId: keyId, queue: self.queue, completion: { [weak self] denial in
                    guard let self = self, !self.finished.with({ $0 }) else {
                        return
                    }
                    self.stopSessions()
                    if let denial = denial {
                        rustEngineImportantLog("\(prefix)\(tlkLit("v7vuzp3jsg4beae5t4uzii2frwekzapaxqlzmbe7qrq76bvpjpt2k5y"))\(keyId)\(tlkLit("hd7eqatuyk3pqwa7zbqpgrldju6hx7kkdu"))\(denial)")
                        self.report(false)
                    } else {
                        rustEngineImportantLog("\(prefix)\(tlkLit("apqboyfijmtwpbnhkpsdpvobx3iveytn4xz4wxjnncqiyaslktsoafv2lxhjklyqdj4qtsnz3gsvtkn7cu"))\(keyId)")
                        self.report(true)
                    }
                })
            default:
                break
            }
        })
        self.validationSession = session
        requestId = session.send(context.serialization.requestNoop(), flags: Seguto.withoutUpdates)
        if requestId == 0 {
            self.fail("\(prefix)\(tlkLit("322jx2ciuyh6i6z27f75xb4cqrmsp37hf6fz42kj3w7gswu5rvqvwt4lcighei3sqd4lk"))")
        }
    }
}

/// An authorization transfer on the engine (MtProtoKit's `MTDatacenterTransferAuthAction` before).
/// `auth.exportAuthorization` goes to the master datacenter through the account's running main session (no
/// new connection or key), or through a short-lived worker there when there is none; `auth.importAuthorization`
/// goes to the destination through a short-lived worker that imports the authorization itself, so it waits for
/// no token. That worker takes the destination's permanent key from `TlkNetState` as every session does, and the
/// coordinator has one made when there is none. The token is stored only if the destination's permanent key is
/// still the one the import ran under, checked and written in one block on the state's queue. The bridge never
/// sends exported bytes a second time (`rustEngineImportFailureAction`; a flood wait is waited out and the engine
/// retransmits under the same message id, which the server runs once). An attempt that takes longer than
/// `attemptTimeout` fails, and the coordinator asks again after its backoff.
final class Zofonuvon: TlkAuthAction {
    static var attemptTimeout: Double = 120.0

    private let actions: Gumire
    private weak var context: TlkNetAccount?
    private let masterDatacenterId: Int
    private let destinationDatacenterId: Int
    private let authToken: Int64
    private let completion: (Bool) -> Void
    private let queue = Tafomefe(name: "me.telenok.MTProtoRust.session")
    private let finished = Atomic<Bool>(value: false)
    private var exports = 0
    private var exportWorker: Lunezap?
    private var importWorker: Lunezap?
    private var requestDisposable: Zinetu?
    private var timer: TlkReactive.Timer?
    private let logPrefix: String

    init(actions: Gumire, context: TlkNetAccount?, masterDatacenterId: Int, destinationDatacenterId: Int, authToken: Int64, completion: @escaping (Bool) -> Void) {
        self.actions = actions
        self.context = context
        self.masterDatacenterId = masterDatacenterId
        self.destinationDatacenterId = destinationDatacenterId
        self.authToken = authToken
        self.completion = completion
        self.logPrefix = "\(tlkLit("f334v67w66b5f6ilo2iatknfx45kmhgpfvxpoxi"))\(masterDatacenterId)->dc\(destinationDatacenterId)]"
    }

    func start() {
        self.queue.async { [self] in
            guard let context = self.context, self.destinationDatacenterId != 0 else {
                self.report(success: false)
                return
            }
            if context.state.authToken(datacenterId: self.destinationDatacenterId) == self.authToken {
                self.report(success: true)
                return
            }
            let timer = TlkReactive.Timer(timeout: Zofonuvon.attemptTimeout, repeat: false, completion: { [weak self] in
                guard let self = self else {
                    return
                }
                rustEngineImportantLog("\(self.logPrefix)\(tlkLit("7xmqbzjfws24qpyux6inpxbacqkvq"))\(Int(Zofonuvon.attemptTimeout)) s")
                self.finish(success: false)
            }, queue: self.queue)
            self.timer = timer
            timer.start()
            self.export()
        }
    }

    func cancel() {
        let _ = self.finished.swap(true)
        self.queue.async {
            self.cleanup()
        }
    }

    private func report(success: Bool) {
        if self.finished.swap(true) {
            return
        }
        self.completion(success)
    }

    private func cleanup() {
        self.timer?.invalidate()
        self.timer = nil
        self.requestDisposable?.dispose()
        self.requestDisposable = nil
        self.exportWorker?.stop()
        self.exportWorker = nil
        self.importWorker?.stop()
        self.importWorker = nil
    }

    private func finish(success: Bool) {
        self.cleanup()
        self.report(success: success)
    }

    private func worker(datacenterId: Int, importsAuthorization: Bool, context: TlkNetAccount) -> Lunezap {
        let session = Lunezap(runtime: self.actions.runtime, context: context, datacenterId: datacenterId, role: .worker(masterDatacenterId: self.masterDatacenterId, isMedia: false, isCdn: false), usageCalculationInfo: nil, delegate: nil, serverPublicKeys: self.actions.serverPublicKeys, httpPort: self.actions.httpPort, importsAuthorization: importsAuthorization)
        session.setPaused(false)
        return session
    }

    private func export() {
        guard let context = self.context, !self.finished.with({ $0 }) else {
            return
        }
        self.exports += 1
        let (payload, parser) = context.serialization.exportAuthorization(datacenterId: Int32(self.destinationDatacenterId))
        let queue = self.queue
        let request = Zonuvaza(payload: payload, name: tlkLit("cth6vq5k7wh43ramogsvzkn7wetlyaglfmt7yua"), parse: { data in
            return parser(data)
        }, shouldContinueAfterError: { errorContext in
            return rustEngineTransferRetries(isImport: false, floodWaitErrorText: errorContext.floodWaitErrorText)
        }, completed: { [weak self] result in
            queue.async {
                self?.exported(result)
            }
        })
        let session: Lunezap
        if let main = self.actions.registry.mainSession(datacenterId: self.masterDatacenterId) {
            session = main
            rustEngineLog("\(self.logPrefix)\(tlkLit("otyxrnbmquud4hfbxpza3cqvfgxan2tlthvz3wpffjv65f2rcwkhooe7"))")
        } else if let exportWorker = self.exportWorker {
            session = exportWorker
        } else {
            session = self.worker(datacenterId: self.masterDatacenterId, importsAuthorization: false, context: context)
            self.exportWorker = session
            rustEngineLog("\(self.logPrefix)\(tlkLit("jlcgntek34l25kp3je4cvakthr2mdfwmhgbmcdiqjqnnsx7zv5qnzqhayekhc3x6dnoxpzyexud2d3y7attq"))")
        }
        self.requestDisposable = session.add(request)
    }

    private func exported(_ result: Result<Zivefamo, Kemevana>) {
        if self.finished.with({ $0 }) {
            return
        }
        switch result {
        case let .success(response):
            guard let exported = response.result as? TlkExportedAuthorization else {
                self.finish(success: false)
                return
            }
            self.importAuthorization(id: exported.id, bytes: exported.bytes)
        case let .failure(failure):
            rustEngineImportantLog("\(self.logPrefix)\(tlkLit("jk4qmg35xieq44tfyjv5pmupwe"))\(failure.error.errorCode) \(failure.error.errorDescription ?? "")")
            self.finish(success: false)
        }
    }

    private func importAuthorization(id: Int64, bytes: Data) {
        guard let context = self.context else {
            self.finish(success: false)
            return
        }
        let payload = context.serialization.importAuthorization(id: id, bytes: bytes)
        let session: Lunezap
        if let importWorker = self.importWorker {
            session = importWorker
        } else {
            session = self.worker(datacenterId: self.destinationDatacenterId, importsAuthorization: true, context: context)
            self.importWorker = session
        }
        let queue = self.queue
        let request = Zonuvaza(payload: payload, name: tlkLit("cth6vq5k6gnm3ramogsvzkn7wetlyaglfmt7yua"), parse: { data in
            return data
        }, shouldContinueAfterError: { errorContext in
            return rustEngineTransferRetries(isImport: true, floodWaitErrorText: errorContext.floodWaitErrorText)
        }, completed: { [weak self, weak session] result in
            let keyId = session?.installedPermanentKeyId
            queue.async {
                self?.imported(result, keyId: keyId)
            }
        })
        self.requestDisposable = session.add(request)
    }

    private func imported(_ result: Result<Zivefamo, Kemevana>, keyId: Int64?) {
        guard let context = self.context, !self.finished.with({ $0 }) else {
            return
        }
        switch result {
        case .success:
            let destinationDatacenterId = self.destinationDatacenterId
            let authToken = self.authToken
            let finished = self.finished
            let queue = self.queue
            let logPrefix = self.logPrefix
            let state = context.state
            state.perform { [weak self] in
                if finished.with({ $0 }) {
                    return
                }
                let current = state.authInfo(datacenterId: destinationDatacenterId, selector: .persistent)?.authKeyId
                guard let keyId = keyId, keyId == current else {
                    rustEngineImportantLog("\(logPrefix) imported under permanent key \(keyId.map(String.init) ?? "none"), but the datacenter's key is now \(current.map(String.init) ?? "none")")
                    queue.async {
                        self?.finish(success: false)
                    }
                    return
                }
                state.updateAuthToken(authToken, datacenterId: destinationDatacenterId)
                rustEngineImportantLog("\(logPrefix)\(tlkLit("lzmeonaxl4rw2o2hjirixy5omp55py4zth3wi"))")
                queue.async {
                    self?.finish(success: true)
                }
            }
        case let .failure(failure):
            let code = failure.error.errorCode
            let text = failure.error.errorDescription ?? ""
            switch rustEngineImportFailureAction(code: code, text: text, exportsSoFar: self.exports) {
            case .exportAgain:
                rustEngineImportantLog("\(self.logPrefix)\(tlkLit("p7jle6oyudjebsm3z7fnq2ztt7lhgpqz"))\(code) \(text)\(tlkLit("2uhiwunxst3fnkh7344ricvqefvq"))")
                self.export()
            case .fail:
                rustEngineImportantLog("\(self.logPrefix)\(tlkLit("p7jle6oyudjebsm3z7fnq2ztt7lhgpqz"))\(code) \(text)")
                self.finish(success: false)
            }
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
