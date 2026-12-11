import Foundation

/// The account's signed-in devices as the «Devices» screen shows them: this one first, then the rest by last
/// activity; the ones awaiting confirmation («was it you?») separately.
public struct TlkSessionList: Hashable, Sendable {
    public var current: TlkSessionInfo?
    public var unconfirmed: [TlkSessionInfo]
    public var others: [TlkSessionInfo]
    /// Sessions inactive this many days end by themselves (`authorization_ttl_days`).
    public var ttlDays: Int32

    public init(sessions: [TlkSessionInfo], ttlDays: Int32) {
        self.current = sessions.first { $0.isCurrent }
        let rest = sessions.filter { !$0.isCurrent }.sorted {
            if $0.active != $1.active {
                return $0.active > $1.active
            }
            return $0.hash < $1.hash
        }
        self.unconfirmed = rest.filter { $0.isUnconfirmed }
        self.others = rest.filter { !$0.isUnconfirmed }
        self.ttlDays = ttlDays
    }
}

public enum TlkSessionsError: Error, Hashable, Sendable {
    /// This device's own session is ended with `signOut`, not `terminate`.
    case currentSession
    case unexpectedAnswer(String)
}

/// Sessions of the signed-in account and signing out, on the new core.
public actor TlkSessions {
    private let transport: any TlkAuthTransport
    private let keyring: TlkPushKeyring?
    private let account: Int64

    /// `keyring`: the push keys to forget on sign-out (the extension must stop opening this account's pushes).
    public init(transport: any TlkAuthTransport, account: Int64, keyring: TlkPushKeyring? = nil) {
        self.transport = transport
        self.account = account
        self.keyring = keyring
    }

    public func list() async throws -> TlkSessionList {
        switch try await self.transport.send(.getAuthorizations, dc: nil) {
        case let .sessions(sessions, ttlDays):
            return TlkSessionList(sessions: sessions, ttlDays: ttlDays)
        default:
            throw TlkSessionsError.unexpectedAnswer(tlkLit("ay55pxccrhjqsewzdgldm5di2w56ik2327y75syx"))
        }
    }

    public func terminate(_ hash: Int64) async throws {
        guard hash != 0 else {
            throw TlkSessionsError.currentSession
        }
        try await self.expectDone(.resetAuthorization(hash: hash), tlkLit("54pw2xlsq7kblsiz7wfwk2mnviiyjehnjdj6ldv23m"))
    }

    /// Ends every session but this one.
    public func terminateOthers() async throws {
        try await self.expectDone(.resetAuthorizations, tlkLit("cth6vq5k5kjm5tqkisiv3nnyvq626g66gyq72ti"))
    }

    /// Signs in the device that shows this QR code (`tg://login?token=…`, scanned here).
    public func approveLogin(link: String) async throws -> TlkSessionInfo {
        guard let token = TlkSessions.token(fromLink: link) else {
            throw TlkSessionsError.unexpectedAnswer("not a login link")
        }
        guard case let .session(session) = try await self.transport.send(.acceptLoginToken(token), dc: nil) else {
            throw TlkSessionsError.unexpectedAnswer(tlkLit("owvv4hzoqoq7gwcp25e6katzk4ew3zivkm"))
        }
        return session
    }

    /// Signs this device out (`auth.logOut`) and forgets its push key. An account the server already signed out
    /// counts as signed out. Returns the future auth token for the next sign-in, if the server gave one.
    @discardableResult
    public func signOut() async throws -> Data? {
        var token: Data?
        do {
            switch try await self.transport.send(.logOut, dc: nil) {
            case let .loggedOut(futureAuthToken):
                token = futureAuthToken
            case .done:
                token = nil
            default:
                throw TlkSessionsError.unexpectedAnswer("auth.logOut")
            }
        } catch let error as TlkRPCError where TlkAuthFailure(error) == .signedOut {
            token = nil
        }
        try self.keyring?.forget(account: self.account)
        return token
    }

    /// The token in a `tg://login?token=<base64url>` link.
    public static func token(fromLink link: String) -> Data? {
        guard let components = URLComponents(string: link), components.scheme == "tg", components.host == "login",
              let value = components.queryItems?.first(where: { $0.name == "token" })?.value, !value.isEmpty else {
            return nil
        }
        return TlkBase64URL.decode(value)
    }

    private func expectDone(_ call: TlkAuthCall, _ name: String) async throws {
        guard case .done = try await self.transport.send(call, dc: nil) else {
            throw TlkSessionsError.unexpectedAnswer(name)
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
