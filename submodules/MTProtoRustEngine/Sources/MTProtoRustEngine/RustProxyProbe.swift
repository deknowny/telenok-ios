import Foundation
import TlkReactive
import TlkNetContext
import MTHellEngineFFI
import Godaduta

/// The proxy check of the proxy list and the proxy preview (`Zukazakob`) on mthell: one engine
/// session through exactly the given proxy (mthell uses a proxy the host sets alone, `routes.rs`), plain TCP
/// (no HTTP or Telegram Web, which would answer without the proxy), that makes a key and throws it away.
/// A made key means the proxy carries MTProtocol to the datacenter. Nothing is stored and no request is sent:
/// the key exchange needs no account. Replaces MtProtoKit's `MTProxyConnectivity` (its `req_pq_multi` over
/// `MTTcpConnection`).
final class RustProxyProbe: Lanakig {
    private let runtime: Pivonepep
    private let queue: Tafomefe
    private let mailbox: Vuvubusar
    private let datacenterId: Int
    private let startedAt: Double
    private let completion: (Double?) -> Void
    private var handle: MTSessionHandle = 0
    private var timer: TlkReactive.Timer?
    private var isFinished = false
    private var logPrefix: String

    /// Only on `queue`. `completion` gets the round trip in seconds, or nil when the proxy did not carry a
    /// key exchange within `timeout`; it is called once, on `queue`, and never after `stop()`.
    init(runtime: Pivonepep, context: TlkNetAccount, datacenterId: Int, settings: TlkProxySettings, serverPublicKeys: [String], timeout: Double, queue: Tafomefe, completion: @escaping (Double?) -> Void) {
        self.runtime = runtime
        self.queue = queue
        self.mailbox = Vuvubusar(queue: queue)
        self.datacenterId = datacenterId
        self.completion = completion
        self.startedAt = rustEngineMonotonicNow()
        self.logPrefix = "[MTHell dc\(datacenterId) proxy probe \(settings.ip):\(settings.port)]"

        if settings.webProxy && !runtime.carriesWebProxy {
            // The proxy list does not ping WEB proxies (Zukazakob filters them); here for safety.
            self.isFinished = true
            queue.async {
                completion(nil)
            }
            return
        }

        var apiEnvironment = context.state.apiEnvironment
        apiEnvironment.proxySettings = settings
        let schemes = Lunezap.loadSchemes(context: context, datacenterId: datacenterId, isMedia: false, apiEnvironment: apiEnvironment)

        let arena = Lozilabel()
        var setup = MTSessionSetup()
        setup.datacenter_id = Int32(datacenterId)
        setup.obfuscation_dc_id = rustEngineObfuscationDatacenterId(datacenterId: datacenterId, isTestingEnvironment: context.isTestingEnvironment, preferForMedia: false, reviewServer: context.state.serverPublicKeysOverride != nil)
        setup.role = Zomafo.worker.rawValue
        setup.framing = UInt8(MTFramingAbridged)
        // A probe of the user's proxy asks that proxy: the simulated block is about the way without one.
        let addresses = Lunezap.makeAddresses(schemes, arena: arena, simulatedBlock: false)
        setup.addresses = arena.array(addresses)
        setup.address_count = addresses.count
        setup.proxy = Lunezap.makeProxy(settings, arena: arena)
        setup.environment = arena.value(Lunezap.makeEnvironment(apiEnvironment, layer: Lunezap.currentLayer(context), arena: arena))
        setup.time_difference = context.state.globalTimeDifference()
        setup.online = 0
        setup.paused = 0
        setup.keep_connected = 0
        setup.idle_disconnect_after = timeout
        setup.request_timeout = timeout
        let publicKeys = serverPublicKeys.map { arena.string($0) }
        setup.public_keys_pem = arena.array(publicKeys)
        setup.public_key_count = publicKeys.count
        setup.generate_key = 1
        setup.temp_key_expires_in = 0

        let mailbox = self.mailbox
        let handle: MTSessionHandle = withExtendedLifetime(arena) {
            return withUnsafePointer(to: &setup) { pointer in
                return runtime.createSession(setup: pointer, mailbox: mailbox)
            }
        }
        self.handle = handle
        if handle == 0 {
            rustEngineImportantLog("\(self.logPrefix)\(tlkLit("i424b3ceqlkfihgtaoeca4tf3o66q4k4yly73qaa"))")
            self.isFinished = true
            queue.async {
                completion(nil)
            }
            return
        }
        self.logPrefix = "[MTHell#\(handle) dc\(datacenterId) proxy probe]"
        if let engine = runtime.engine {
            // TCP only: Auto would also try HTTP and Telegram Web, which answer without the proxy.
            mt_session_set_transport(engine, handle, UInt8(MTTransportTcp), 80)
        }
        self.mailbox.attach(self)
        let timer = TlkReactive.Timer(timeout: timeout, repeat: false, completion: { [weak self] in
            self?.finish(nil, reason: "no key within \(Int(timeout)) s")
        }, queue: queue)
        self.timer = timer
        timer.start()
        rustEngineLog("\(self.logPrefix) started, \(addresses.count) addresses")
    }

    deinit {
        self.teardown()
    }

    /// Only on `queue`. Ends the check without calling `completion`.
    func stop() {
        self.isFinished = true
        self.teardown()
    }

    private func teardown() {
        self.timer?.invalidate()
        self.timer = nil
        if self.handle != 0 {
            self.runtime.destroySession(handle: self.handle)
            self.handle = 0
        }
    }

    private func finish(_ roundTrip: Double?, reason: String) {
        if self.isFinished {
            return
        }
        self.isFinished = true
        self.teardown()
        rustEngineLog("\(self.logPrefix) \(reason)")
        self.completion(roundTrip)
    }

    func handleEngineEvent(_ event: Bidalo) {
        if self.isFinished {
            return
        }
        switch event.kind {
        case .authKeyCreated:
            // The key is dropped here: it was made only to see the proxy carry the exchange.
            let elapsed = rustEngineMonotonicNow() - self.startedAt
            self.finish(rustEngineProxyProbeRoundTrip(keyExchangeSeconds: elapsed), reason: "reachable, key exchange \(Int(elapsed * 1000.0)) ms")
        case .authKeyCreationFailed:
            // mthell retries the exchange by itself until the timer ends the check.
            rustEngineLog("\(self.logPrefix) key exchange failed: \(event.text)")
        default:
            break
        }
    }
}

extension Nozizove {
    static let proxyProbeTimeout: Double = 10.0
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
