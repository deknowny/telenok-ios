import Foundation

/// The few TL calls the network core makes itself (MtProtoKit's `MTSerialization`), built by TelegramCore,
/// whose `Api` stays internal to it (OD-342, plan 1.1 step 3).
public protocol TlkNetSerialization: AnyObject {
    var currentLayer: Int32 { get }
    /// An incoming update or other message, as TelegramCore's update sinks take it (`BoxedMessage`); nil when
    /// the bytes do not parse.
    func parseMessage(_ data: Data) -> Any?
    /// `help.test`.
    func requestNoop() -> Data
    /// `auth.exportAuthorization` for `datacenterId` and the parser of its answer.
    func exportAuthorization(datacenterId: Int32) -> (payload: Data, parse: (Data) -> TlkExportedAuthorization?)
    /// `auth.importAuthorization`.
    func importAuthorization(id: Int64, bytes: Data) -> Data
    /// `help.getConfig` and the parser of its `dc_options` per datacenter (a backup address's answer).
    func requestConfig() -> (payload: Data, parse: (Data) -> [Int: [TlkDatacenterAddress]]?)
}

/// `auth.exportedAuthorization` (MtProtoKit's `MTExportedAuthorizationData`).
public struct TlkExportedAuthorization: Hashable, Sendable {
    public var id: Int64
    public var bytes: Data

    public init(id: Int64, bytes: Data) {
        self.id = id
        self.bytes = bytes
    }
}

/// A request the server holds until the client proves itself (sign-in): a silent APNS push with the nonce's
/// secret. The server's `RECAPTCHA_CHECK_` is not answered at all — the engine fails the call with
/// `RECAPTCHA_UNAVAILABLE` and sign-in offers another way (owner hub 15533).
public enum TlkNetVerification: Hashable, Sendable {
    case apns(nonce: String)
}

/// One account's network outside the sessions: `TlkNetState` (keys, addresses, environment), the key
/// coordinator, the TL calls the core makes itself, and the hooks TelegramCore fills in. What MtProtoKit's
/// `MTContext` object was to MtProtoKit and to mthell's bridge, without MtProtoKit (OD-342, plan 1.1 step 3).
///
/// The engine (mthell) takes it in `NetworkEngineFactory.makeEngine(context:)`, installs itself as the
/// coordinator's `factory` and reports transport successes and failures here; TelegramCore starts backup address
/// discovery from those reports and answers verification and CDN key requests.
public final class TlkNetAccount: @unchecked Sendable {
    public typealias Cancel = @Sendable () -> Void

    public let state: TlkNetState
    public let auth: TlkNetAuthCoordinator
    public let serialization: TlkNetSerialization

    private let lock = NSLock()
    private var verifyImpl: ((TlkNetVerification, @escaping (String?) -> Void) -> Cancel)?
    private var transportFailedImpl: ((Int) -> Void)?
    private var transportWorksImpl: ((Int) -> Void)?
    private var publicKeysRequiredImpl: ((Int) -> Void)?
    private var attachments: [String: AnyObject] = [:]

    public init(state: TlkNetState, serialization: TlkNetSerialization, auth: TlkNetAuthCoordinator? = nil) {
        self.state = state
        self.auth = auth ?? TlkNetAuthCoordinator(state: state)
        self.serialization = serialization
    }

    public var isTestingEnvironment: Bool {
        return self.state.isTestingEnvironment
    }

    // MARK: - Hooks (set by TelegramCore)

    /// Answers verification requests (`setExternalRequestVerification`). Without
    /// it a request is answered with nil at once. `completion` is called at most once; the returned cancel stops it.
    public func setVerification(_ f: ((TlkNetVerification, @escaping (String?) -> Void) -> Cancel)?) {
        self.lock.lock()
        self.verifyImpl = f
        self.lock.unlock()
    }

    public func verify(_ verification: TlkNetVerification, completion: @escaping (String?) -> Void) -> Cancel {
        self.lock.lock()
        let f = self.verifyImpl
        self.lock.unlock()
        guard let f = f else {
            completion(nil)
            return {}
        }
        return f(verification, completion)
    }

    /// Who hears that connections to a datacenter fail or work again: backup address discovery.
    public func setTransportObserver(failed: ((Int) -> Void)?, works: ((Int) -> Void)?) {
        self.lock.lock()
        self.transportFailedImpl = failed
        self.transportWorksImpl = works
        self.lock.unlock()
    }

    /// Who fetches the RSA keys of a CDN datacenter (`help.getCdnConfig`) into `state.updatePublicKeys`.
    public func setPublicKeysProvider(_ f: ((Int) -> Void)?) {
        self.lock.lock()
        self.publicKeysRequiredImpl = f
        self.lock.unlock()
    }

    // MARK: - Reports (from the engine)

    /// MTContext's `invalidateTransportScheme…`: the scheme failed for long enough that other addresses
    /// should be looked for.
    public func transportSchemeFailed(datacenterId: Int, scheme: TlkTransportScheme) {
        self.state.reportTransportSchemeFailure(datacenterId: datacenterId, scheme: scheme)
        self.lock.lock()
        let f = self.transportFailedImpl
        self.lock.unlock()
        f?(datacenterId)
    }

    /// MTContext's `revalidateTransportScheme…`: a connection that had problems works again.
    public func transportSchemeWorks(datacenterId: Int, scheme: TlkTransportScheme) {
        self.state.reportTransportSchemeSuccess(datacenterId: datacenterId, scheme: scheme)
        self.lock.lock()
        let f = self.transportWorksImpl
        self.lock.unlock()
        f?(datacenterId)
    }

    /// The datacenter's RSA keys are needed (a CDN key exchange) and none are known yet.
    public func publicKeysRequired(datacenterId: Int) {
        self.lock.lock()
        let f = self.publicKeysRequiredImpl
        self.lock.unlock()
        f?(datacenterId)
    }

    // MARK: - Engine attachments

    /// An object the engine keeps per account (its registry of sessions and key evidence), made once under `key`.
    public func attachment<T: AnyObject>(_ key: String, make: () -> T) -> T {
        self.lock.lock()
        defer {
            self.lock.unlock()
        }
        if let existing = self.attachments[key] as? T {
            return existing
        }
        let made = make()
        self.attachments[key] = made
        return made
    }
}

/// The RSA keys the client checks the server with in the key exchange (MtProtoKit's
/// `MTDatacenterAuthDefaultPublicKeys`), PEM.
public enum TlkDatacenterDefaultKeys {
    public static let production: [String] = [
        tlkLit("6eoaqkbeshywbkbykjjzd7dtrdqyugnvilmvgnzxmku5sdbldq") +
        tlkLit("eone7gtreh56ywsbqhttw73roy6abrjiigyx6fzuend76azuumkn2daediwnramkt363oisfjm5cpr5nx4cjjau5qko6aiydo7w4hwde") +
        tlkLit("lo6u3ol7atd6incsrxcdis2xnimvhvzlgtmtoazbkmwpwfz435h4mjdkpecp5kngrky4gzsalzyu535juio3fd6t56qjmatflgylr4de") +
        tlkLit("ldqwlhlrgwc6oudyscjus2j3gq2vbnlpmcqwyirjnuo7w737qj24chqwmy65vk5pt2w3aic4oncrff5lrv7otpuetwypgnkonoyi5ede") +
        tlkLit("iwzehilinxc7s7c4rd3w6ykdhuncn3ckjgwdobybjad7y7ydrui5ggiekjo3fv5esc53ciz4jryc7tgrvqvzfxg2wgs5ar27ftk25bte") +
        tlkLit("dlsur52qh7uzmvlh7xld6asnnngsf2kbl25doh3jfa3yo7azwry5ydb7kyx67j4tqst5gilcif3cv4xwua3ivwptwkmnobtgl653jtde") +
        tlkLit("plul5kwymc7cph2jm3jqzuokmxe4x2h6mewbr6pbb4a6i7ogwetiy4oibebc2yt7cu") +
        tlkLit("62zmod6h5xcy6lehyeg3kumjheu5cyztqu23gteskuqpu")
    ]

    public static let testing: [String] = [
        tlkLit("6eoaqkbeshywbkbykjjzd7dtrdqyugnvilmvgnzxmku5sdbldq") +
        tlkLit("eone7gtreh56ywsbqhtxi7shnatvfz2le2cumpdviawyopz2trip6piwiad6zfuk4264o5tvnnac736dsep67p73wgv6ckt5fxnl53le") +
        tlkLit("c6vddnkkocdpqkz7w7uuwurvenhq5r2dpgzwujzjoe5j27q5rzf4kl3jk44mlaxtsgxpi52vjrrdb2753u5zfhxsqgqmkiafktcibsle") +
        tlkLit("d27vhdl3o7qogt33wd6dirsvhyusnnbkn7owyfqinu2kobyjsftpaiynmav5vjuhrtqpg5tjmizs745m2v727hedt6tpkq2hotkzbede") +
        tlkLit("atqthk33chk7ms2ytxbueqkepriqnxtypspeypiwfq46mpd4v5a6acakmu3pxf47up74s2s4lm3dz3hjrz4lvn7tq7pmwbdfnk23hdte") +
        tlkLit("b6nvdptlfpoouxdvwtagy2sqgqxvhx3ipoag2nzsk4fkq7qhwjfmcoqxijp3zupor2h7iydamfqdnvgrrmuo5kgdwkp6cpidnpq3j4de") +
        tlkLit("ex3yxl7te2uczqdjjpwqbleuo3g274p5lm5dx55mcivzos6wwumi2v6ibebc2yt7cu") +
        tlkLit("62zmod6h5xcy6lehyeg3kumjheu5cyztqu23gteskuqpu")
    ]

    public static func keys(isTestingEnvironment: Bool) -> [String] {
        return isTestingEnvironment ? self.testing : self.production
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
