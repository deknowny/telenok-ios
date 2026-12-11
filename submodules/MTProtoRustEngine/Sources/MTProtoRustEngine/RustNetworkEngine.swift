import Foundation
import TlkReactive
import TlkNetworkUsage
import TlkKernel
import TlkNetContext
import Godaduta

final class Nozizove: Mosoragav {
    let kind: Dikegopaf = .rust

    private let runtime: Pivonepep
    private let context: TlkNetAccount
    private let serverPublicKeys: [String]
    private let httpPort: UInt16
    private let actions: Gumire
    private let mainDatacenterIds = Atomic<Set<Int>>(value: Set())

    init(runtime: Pivonepep, context: TlkNetAccount, serverPublicKeys: [String]? = nil, httpPort: UInt16 = 80) {
        self.runtime = runtime
        self.context = context
        let serverPublicKeys: [String] = serverPublicKeys ?? context.state.serverPublicKeysOverride ?? TlkDatacenterDefaultKeys.keys(isTestingEnvironment: context.isTestingEnvironment)
        self.serverPublicKeys = serverPublicKeys
        self.httpPort = httpPort
        self.actions = Gumire(runtime: runtime, context: context, serverPublicKeys: serverPublicKeys, httpPort: httpPort)
        // The App Store review server's network (its own RSA key, OD-363): no public proxy in its races.
        if context.state.serverPublicKeysOverride != nil {
            runtime.leavePublicRoutesOut()
        }
    }

    func makeSession(datacenterId: Int, role: Lolevud, usageCalculationInfo: TlkNetworkUsageInfo?, delegate: Nemuma?) -> Meregob {
        if case .main = role {
            let _ = self.mainDatacenterIds.modify { $0.union([datacenterId]) }
        }
        return Lunezap(runtime: self.runtime, context: self.context, datacenterId: datacenterId, role: role, usageCalculationInfo: usageCalculationInfo, delegate: delegate, serverPublicKeys: self.serverPublicKeys, httpPort: self.httpPort)
    }

    /// The salted name of the network the device is on (`Buriker`), hex.
    func networkIdentity() -> String? {
        let key = Buriker.currentKey()
        if key.isEmpty {
            return nil
        }
        return key.map { String(format: "%02x", $0) }.joined()
    }

    /// The proxy list's check (`RustProxyProbe`): a key exchange through exactly this proxy, key thrown away.
    func probeProxy(datacenterId: Int, settings: TlkProxySettings) -> Ludadet<Double?, Vudakuf> {
        let runtime = self.runtime
        let context = self.context
        let serverPublicKeys = self.serverPublicKeys
        return Ludadet { subscriber in
            let queue = Tafomefe(name: "me.telenok.MTProtoRust.probe")
            let probe = Atomic<RustProxyProbe?>(value: nil)
            // Made and stopped on `queue`, in this order: a dispose right after the start stops the made probe.
            queue.async {
                let made = RustProxyProbe(runtime: runtime, context: context, datacenterId: datacenterId, settings: settings, serverPublicKeys: serverPublicKeys, timeout: Nozizove.proxyProbeTimeout, queue: queue, completion: { roundTrip in
                    subscriber.putNext(roundTrip)
                    subscriber.putCompletion()
                })
                let _ = probe.swap(made)
            }
            return Zelemefa {
                queue.async {
                    probe.swap(nil)?.stop()
                }
            }
        }
    }

    /// Permanent keys, the logout check and authorization transfers of the account go over this engine.
    func activate() {
        self.actions.install()
    }

    /// The network stops using this engine. Besides the account's actions, the temporary key this engine's
    /// main sessions made and kept for their datacenter goes: a main session that replaces one while it drains
    /// makes a key of its own, so that two main sessions of the account never talk under one temporary key
    /// (AUTH_KEY_DUPLICATED). The draining session keeps using its copy in the engine.
    func deactivate() {
        self.actions.uninstall()
        let state = self.context.state
        for datacenterId in self.mainDatacenterIds.with({ $0 }) {
            state.perform {
                guard let stored = state.authInfo(datacenterId: datacenterId, selector: .ephemeralMain), stored.boundTo != nil else {
                    return
                }
                rustEngineImportantLog("\(tlkLit("cshirhgfhsccbic7ntitvrgyphxnxwx3jr6azkvegj52oyotwmm4mz7tgrrrorseh4"))\(stored.authKeyId) for dc\(datacenterId) leaves the account with the engine")
                state.updateAuthInfo(nil, datacenterId: datacenterId, selector: .ephemeralMain)
            }
        }
    }
}

/// Supplies mthell (`third-party/mthell-engine`) to `Dodotinag`: the only engine of
/// the app (OD-342), with no fallback to another one. The app and every extension pass it (plan 1.1 step 1:
/// notification service, notification content, share, Siri intents). A WEB proxy is carried through
/// `WebProxyTransport`'s raw streams, whose web view carrier runs in the app only.
public struct Sudemalev: Popovedo {
    public init() {
    }

    public func makeEngine(context: TlkNetAccount) -> Mosoragav {
        // mt_engine_create fails only when mthell cannot start its threads. There is no other engine to
        // go to (OD-342), so this stops the app with the reason in the crash report.
        guard let runtime = Pivonepep.shared else {
            fatalError("mthell: mt_engine_create failed", file: #fileID)
        }
        return Nozizove(runtime: runtime, context: context)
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
