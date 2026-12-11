import Foundation
import TlkReactive
import TlkKernel
import TlkNetContext
import MTHellEngine
import TlkAccess
import TlkModel

/// TlkAccess's raw RPC on the app's network: one mthell session per DC on the sign-in network's `TlkNetAccount` (auth
/// keys, salts, addresses and the time difference stay the account's, as for every session of the app). The
/// sessions are workers of their own DC, so they import nothing and do not drive the account's connection state;
/// the old network's main session is left as it is.
public final class TlkEngineRPC: TlkRawRPC, @unchecked Sendable {
    private let engine: Mosoragav
    private let lock = NSLock()
    private var homeDC: Int32
    private var sessions: [Int32: Meregob] = [:]

    public init(context: TlkNetAccount, home: Int32, factory: Popovedo = Sudemalev()) {
        self.engine = factory.makeEngine(context: context)
        self.homeDC = home
    }

    /// The sign-in network of an unauthorized account (or the account's network for sessions and push).
    public convenience init(network: Network) {
        self.init(context: network.context, home: Int32(network.datacenterId))
    }

    deinit {
        for session in self.sessions.values {
            session.stop()
        }
    }

    public func home() async -> Int32 {
        return self.currentHome()
    }

    public func moveHome(to dc: Int32) async {
        self.lock.withLock {
            self.homeDC = dc
        }
    }

    public func invoke(_ body: Data, name: String, dc: Int32?) async throws -> Data {
        let session = self.session(for: dc ?? self.currentHome())
        let disposable = Kuzapedu()
        return try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Data, Error>) in
                let request = Zonuvaza(
                    payload: body,
                    name: name,
                    parse: { data in
                        return data
                    },
                    shouldContinueAfterError: { context in
                        // Short flood waits and a few server errors are retried by the engine; longer waits go to
                        // the screen (TlkSignInIssue.floodWait).
                        if context.floodWaitSeconds > 0 {
                            return context.floodWaitSeconds <= 5
                        }
                        return context.internalServerErrorCount < 3
                    },
                    completed: { result in
                        switch result {
                        case let .success(response):
                            if let data = response.result as? Data {
                                continuation.resume(returning: data)
                            } else {
                                continuation.resume(throwing: TlkRPCError(code: 500, message: tlkLit("h2icco2ttixgowsd6rbobbh2ym")))
                            }
                        case let .failure(failure):
                            continuation.resume(throwing: TlkRPCError(code: failure.error.errorCode, message: failure.error.errorDescription))
                        }
                    }
                )
                disposable.set(session.requestService.add(request))
            }
        } onCancel: {
            disposable.dispose()
        }
    }

    private func currentHome() -> Int32 {
        self.lock.lock()
        defer {
            self.lock.unlock()
        }
        return self.homeDC
    }

    private func session(for dc: Int32) -> Meregob {
        self.lock.lock()
        defer {
            self.lock.unlock()
        }
        if let session = self.sessions[dc] {
            return session
        }
        let session = self.engine.makeSession(datacenterId: Int(dc), role: .worker(masterDatacenterId: Int(dc), isMedia: false, isCdn: false), usageCalculationInfo: nil, delegate: nil)
        session.setPaused(false)
        session.setOnline(true)
        self.sessions[dc] = session
        return session
    }
}

/// Where the app gets the new core's sign-in, sessions and calls (K6 step 2).
public enum TlkAccessLink {
    public static func transport(network: Network, apiID: Int32, apiHash: String) -> TlkWireAuthTransport {
        return TlkWireAuthTransport(rpc: TlkEngineRPC(network: network), codec: TlkAuthCodec(apiID: apiID, apiHash: apiHash))
    }

    /// Sign-in on the unauthorized account's network. `logoutTokens` are the old app's stored future auth tokens.
    public static func signIn(network: Network, apiID: Int32, apiHash: String, logoutTokens: [Data]) -> TlkSignIn {
        let settings = TlkCodeSettings(allowAppHash: true, logoutTokens: logoutTokens)
        return TlkSignIn(transport: TlkAccessLink.transport(network: network, apiID: apiID, apiHash: apiHash), settings: settings)
    }

    /// «Devices» of a signed-in account; sign-out forgets its push key in `keyring`.
    public static func sessions(network: Network, apiID: Int32, apiHash: String, account: Int64, keyring: TlkPushKeyring?) -> TlkSessions {
        return TlkSessions(transport: TlkAccessLink.transport(network: network, apiID: apiID, apiHash: apiHash), account: account, keyring: keyring)
    }

    /// Call signaling of a signed-in account; its `ingest(update:)` takes `updatePhoneCall` from the update stream.
    public static func calls(network: Network, config: TlkCallConfig, peerOf: @escaping @Sendable (Int64) -> TlkPeerID) -> TlkCallSignals {
        return TlkCallSignals(rpc: TlkEngineRPC(network: network), config: config, peerOf: peerOf)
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
