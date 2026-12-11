import Foundation
import MTHellEngineFFI
import Godaduta

enum Tutitifav: UInt32 {
    case completed = 1
    case failed = 2
    case acknowledged = 3
    case progress = 4
    case floodWaitReported = 5
    case authorizationRequired = 6
    case softAuthReset = 7
    case authTokenRequired = 8
    case temporaryKeyRejected = 9
    case initHashStored = 10
    case initHashCleared = 11
    case verificationRequired = 12
    case updatesReset = 13
    case update = 14
    case timeDifferenceUpdated = 15
    case saltsUpdated = 16
    case pong = 17
    case connectionState = 18
    case authKeyRequired = 19
    case authKeyInvalid = 20
    case authKeyCreated = 21
    case authKeyCreationFailed = 22
    case transportFlood = 23
    case networkUsage = 24
    case addressResult = 25
    case closed = 26
    case retryDecisionRequired = 27
    case connectionDropped = 29
    case temporaryKeyBound = 30
    case temporaryKeyBindFailed = 31
    case permanentKeyInvalid = 32
    case temporaryKeyInUse = 33
    case temporaryKeyDropped = 34
    case routeMemoryChanged = 35
    case released = 36
    /// mthell only, session 0: a newer signed connectivity config to keep (RustConnectivityConfig).
    case connectivityConfig = 37
    /// mthell only, session 0: aggregate connection counters per hello profile and route kind (RustHelloStats).
    case helloStats = 40
    /// mthell only (ABI 6), session 0: the relay's day ledger to keep (TlkNearby.storeLedger, OD-355).
    case relayLedger = 41
    /// mthell only (ABI 6), session 0: what this device may send through phones nearby is used up.
    case relayLimit = 42

    /// The server sent the session something (for the local health check): an answer other than a
    /// completion (which the session times itself), an update, a pong, a bind's answer.
    var isServerActivity: Bool {
        switch self {
        case .failed, .acknowledged, .progress, .authorizationRequired, .softAuthReset, .authTokenRequired, .temporaryKeyRejected, .initHashStored, .verificationRequired, .updatesReset, .update, .timeDifferenceUpdated, .saltsUpdated, .pong, .retryDecisionRequired, .temporaryKeyBound, .temporaryKeyBindFailed:
            return true
        default:
            return false
        }
    }
}

struct Bidalo {
    let rawKind: UInt32
    let requestId: UInt64
    let code: Int32
    let flags: UInt32
    let text: String
    let text2: String
    let payload: Data?
    let value1: Double
    let value2: Double
    let integer1: Int64
    let integer2: Int64
    let salts: [Pokebo]

    var kind: Tutitifav? {
        return Tutitifav(rawValue: self.rawKind)
    }

    init(_ event: UnsafePointer<MTEvent>) {
        let raw = event.pointee
        self.rawKind = raw.kind.rawValue
        self.requestId = raw.request_id
        self.code = raw.code
        self.flags = raw.flags
        self.text = rustEngineString(raw.text)
        self.text2 = rustEngineString(raw.text2)
        self.payload = rustEngineTakePayload(raw.payload)
        self.value1 = raw.value1
        self.value2 = raw.value2
        self.integer1 = raw.integer1
        self.integer2 = raw.integer2
        var salts: [Pokebo] = []
        if let pointer = raw.salts, raw.salt_count > 0 {
            salts.reserveCapacity(raw.salt_count)
            for index in 0 ..< raw.salt_count {
                let entry = pointer[index]
                salts.append(Pokebo(salt: entry.salt, validSince: entry.valid_since, validUntil: entry.valid_until))
            }
        }
        self.salts = salts
    }
}
