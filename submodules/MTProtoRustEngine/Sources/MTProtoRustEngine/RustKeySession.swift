import Foundation
import TlkReactive
import TlkNetContext
import MTHellEngineFFI
import Godaduta

private final class Losirer: TlkNetStateListener {
    weak var session: Vomevivu?

    func netStateTransportSchemesUpdated(datacenterId: Int, shouldReset: Bool) {
        guard let session = self.session else {
            return
        }
        session.queue.async { [weak session] in
            session?.transportSchemesUpdated(datacenterId: datacenterId)
        }
    }

    func netStateApiEnvironmentUpdated(_ apiEnvironment: TlkApiEnvironment) {
        guard let session = self.session else {
            return
        }
        session.queue.async { [weak session] in
            session?.apiEnvironmentUpdated(apiEnvironment)
        }
    }
}

/// An engine session for the account's key actions (`Ranebes`). It makes the datacenter's permanent key, or binds one
/// fresh temporary key to a given permanent key to learn whether the server still knows it, sending no
/// request either way. For the logout check's last step, it sends one call under a permanent key itself.
/// It reaches the datacenter as the account's sessions do (its main addresses, the context's proxy, Auto
/// transport with Telegram Web), so keys come over HTTP, HTTPS or WSS when TCP is blocked. Nothing it makes
/// is stored by it: the action that owns it stores and reports.
final class Vomevivu: Lanakig {
    enum Ziditire {
        case makePermanentKey
        case checkPermanentKey(key: Data)
        /// Talks under the permanent key itself, without PFS, as tdlib's `Session` validates its main key
        /// after a refused bind: any answer means the server knows the key, and only `AuthKeyInvalid`
        /// (-404 twice, the second on a fresh connection) means it does not.
        case validatePermanentKey(key: Data)
    }

    /// Lifetime of the temporary key a check binds; the key is thrown away after the bind.
    static let checkKeyLifetime: Int32 = 3600

    let queue: Tafomefe
    private let runtime: Pivonepep
    private let engine: OpaquePointer?
    private weak var context: TlkNetAccount?
    private let datacenterId: Int
    private let mailbox: Vuvubusar
    private let listener = Losirer()
    private let onEvent: (Bidalo) -> Void
    private var handle: MTSessionHandle = 0
    private var apiEnvironment: TlkApiEnvironment
    private var addressFingerprint: [String]
    private var requestedSchemes = false
    private var holdsForUnsupportedProxy = false
    private var isStopped = false
    let logPrefix: String

    init(runtime: Pivonepep, context: TlkNetAccount, datacenterId: Int, purpose: Ziditire, serverPublicKeys: [String], httpPort: UInt16, queue: Tafomefe, onEvent: @escaping (Bidalo) -> Void) {
        self.runtime = runtime
        self.engine = runtime.engine
        self.context = context
        self.datacenterId = datacenterId
        self.queue = queue
        self.onEvent = onEvent
        self.mailbox = Vuvubusar(queue: queue)
        self.apiEnvironment = context.state.apiEnvironment

        let schemes = Lunezap.loadSchemes(context: context, datacenterId: datacenterId, isMedia: false, apiEnvironment: self.apiEnvironment)
        self.addressFingerprint = Lunezap.fingerprint(schemes)
        self.holdsForUnsupportedProxy = (self.apiEnvironment.proxySettings?.webProxy ?? false) && !runtime.carriesWebProxy
        let purposeName: String
        switch purpose {
        case .makePermanentKey:
            purposeName = "key maker"
        case .checkPermanentKey:
            purposeName = "key check"
        case .validatePermanentKey:
            purposeName = "key validation"
        }

        let arena = Lozilabel()
        var setup = MTSessionSetup()
        setup.datacenter_id = Int32(datacenterId)
        setup.obfuscation_dc_id = rustEngineObfuscationDatacenterId(datacenterId: datacenterId, isTestingEnvironment: context.isTestingEnvironment, preferForMedia: false, reviewServer: context.state.serverPublicKeysOverride != nil)
        setup.role = Zomafo.worker.rawValue
        setup.framing = UInt8(MTFramingAbridged)
        let addresses = Lunezap.makeAddresses(schemes, arena: arena)
        setup.addresses = arena.array(addresses)
        setup.address_count = addresses.count
        setup.proxy = Lunezap.makeProxy(self.apiEnvironment.proxySettings, arena: arena)
        setup.environment = arena.value(Lunezap.makeEnvironment(self.apiEnvironment, layer: Lunezap.currentLayer(context), arena: arena))
        setup.time_difference = context.state.globalTimeDifference()
        setup.online = 0
        setup.paused = self.holdsForUnsupportedProxy ? 1 : 0
        setup.keep_connected = 0
        setup.idle_disconnect_after = 60.0
        setup.request_timeout = 5.0
        switch purpose {
        case .makePermanentKey, .checkPermanentKey:
            let publicKeys = serverPublicKeys.map { arena.string($0) }
            setup.public_keys_pem = arena.array(publicKeys)
            setup.public_key_count = publicKeys.count
        case .validatePermanentKey:
            break
        }
        switch purpose {
        case .makePermanentKey:
            setup.generate_key = 1
            setup.temp_key_expires_in = 0
        case let .checkPermanentKey(key):
            setup.auth_key = arena.bytes(key)
            setup.generate_key = 0
            setup.pfs_lifetime = Vomevivu.checkKeyLifetime
            setup.pfs_make_permanent_key = 0
        case let .validatePermanentKey(key):
            setup.auth_key = arena.bytes(key)
            setup.generate_key = 0
            setup.pfs_lifetime = 0
        }

        let mailbox = self.mailbox
        let handle: MTSessionHandle = withExtendedLifetime(arena) {
            return withUnsafePointer(to: &setup) { pointer in
                return runtime.createSession(setup: pointer, mailbox: mailbox)
            }
        }
        self.handle = handle
        self.logPrefix = "[MTProtoRust#\(handle) dc\(datacenterId) \(purposeName)]"
        self.mailbox.attach(self)
        self.listener.session = self
        context.state.addListener(self.listener)

        if handle == 0 {
            rustEngineImportantLog("\(self.logPrefix)\(tlkLit("i424b3ceqlkfihgtaoeca4tf3o66q4k4yly73qaa"))")
            return
        }
        rustEngineImportantLog("\(self.logPrefix) created, \(addresses.count) addresses\(self.holdsForUnsupportedProxy ? ", waiting: a WEB proxy this engine cannot carry" : "")")
        rustRouteLog("\(self.logPrefix) \(addresses.count) addresses, transport tcp\(RustRouteDebug.simulatesBlock ? ", direct blocked (simulated)" : "")")
        if let engine = self.engine {
            mt_session_set_transport(engine, handle, rustEngineSessionTransport, httpPort)
            // The review server (own keys) has no web endpoint: Telegram's would only fail.
            if #available(macOS 10.14, iOS 12.0, *), context.state.serverPublicKeysOverride == nil {
                Lunezap.setWebEndpoint(engine: engine, handle: handle, isTestingEnvironment: context.isTestingEnvironment)
            }
        }
        if schemes.isEmpty {
            // `loadSchemes` found no address: `TlkNetState` asked its listeners to discover some.
            self.requestedSchemes = true
        }
    }

    deinit {
        self.teardown()
    }

    /// Only on `queue`.
    func stop() {
        self.teardown()
    }

    private func teardown() {
        if self.isStopped {
            return
        }
        self.isStopped = true
        self.runtime.destroySession(handle: self.handle)
        self.context?.state.removeListener(self.listener)
    }

    /// Sends one call; only on `queue`. Its answer comes as an event with the returned request id (0: not sent).
    func send(_ payload: Data, flags: UInt32) -> UInt64 {
        guard !self.isStopped, let engine = self.engine, self.handle != 0 else {
            return 0
        }
        let requestId = self.runtime.nextRequestId()
        if requestId == 0 {
            return 0
        }
        payload.withUnsafeBytes { bytes in
            var request = RustEngineFFIRequest()
            request.id = requestId
            request.body = MTBytes(data: bytes.baseAddress?.assumingMemoryBound(to: UInt8.self), length: bytes.count)
            request.flags = flags
            request.expected_response_size = 0
            request.invoke_after = 0
            mt_session_send(engine, self.handle, &request)
        }
        return requestId
    }

    func handleEngineEvent(_ event: Bidalo) {
        if self.isStopped {
            return
        }
        self.onEvent(event)
    }

    fileprivate func transportSchemesUpdated(datacenterId: Int) {
        guard !self.isStopped, datacenterId == self.datacenterId, let engine = self.engine, self.handle != 0, let context = self.context else {
            return
        }
        let schemes = Lunezap.loadSchemes(context: context, datacenterId: self.datacenterId, isMedia: false, apiEnvironment: self.apiEnvironment)
        if schemes.isEmpty {
            self.requestedSchemes = true
            return
        }
        self.requestedSchemes = false
        let fingerprint = Lunezap.fingerprint(schemes)
        if fingerprint == self.addressFingerprint {
            return
        }
        self.addressFingerprint = fingerprint
        let arena = Lozilabel()
        let addresses = Lunezap.makeAddresses(schemes, arena: arena)
        withExtendedLifetime(arena) {
            mt_session_set_addresses(engine, self.handle, arena.array(addresses), addresses.count)
        }
        rustEngineLog("\(self.logPrefix) addresses updated: \(fingerprint.joined(separator: ", "))")
    }

    fileprivate func apiEnvironmentUpdated(_ apiEnvironment: TlkApiEnvironment) {
        guard !self.isStopped, let engine = self.engine, self.handle != 0 else {
            return
        }
        let previous = self.apiEnvironment
        self.apiEnvironment = apiEnvironment
        if previous.proxySettings == apiEnvironment.proxySettings {
            return
        }
        let arena = Lozilabel()
        var proxy = Lunezap.makeProxy(apiEnvironment.proxySettings, arena: arena)
        withExtendedLifetime(arena) {
            mt_session_set_proxy(engine, self.handle, &proxy)
        }
        let holds = (apiEnvironment.proxySettings?.webProxy ?? false) && !self.runtime.carriesWebProxy
        if holds != self.holdsForUnsupportedProxy {
            self.holdsForUnsupportedProxy = holds
            mt_session_set_paused(engine, self.handle, holds ? 1 : 0)
        }
        rustEngineLog("\(self.logPrefix) proxy changed")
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
