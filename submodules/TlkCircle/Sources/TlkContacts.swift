import Foundation

/// A phone number reduced to its digits: the key contacts are matched and imported by (as the old core did).
public enum TlkPhoneDigits {
    public static func normalize(_ value: String) -> String {
        var result = ""
        for character in value where character.isNumber {
            result.append(character)
        }
        return result
    }
}

/// The `hash` of `contacts.getContacts`: the saved count and the contacts' user ids, ascending, folded as the server
/// folds them. Equal to the server's → `contactsNotModified`.
public enum TlkContactHash {
    public static func make(savedCount: Int32, userIDs: [Int64]) -> Int64 {
        var acc: UInt64 = 0
        TlkContactHash.combine(&acc, UInt64(bitPattern: Int64(savedCount)))
        for id in userIDs.sorted() {
            TlkContactHash.combine(&acc, UInt64(bitPattern: id))
        }
        return Int64(bitPattern: acc)
    }

    static func combine(_ acc: inout UInt64, _ value: UInt64) {
        acc ^= (acc >> 21)
        acc ^= (acc << 35)
        acc ^= (acc >> 4)
        acc = acc &+ value
    }
}

/// The server's contact list of the account.
public struct TlkContactList: Hashable, Sendable {
    public var users: [TlkCircleUser]
    /// How many numbers this account's devices have imported (`contacts.contacts.saved_count`).
    public var savedCount: Int32

    public init(users: [TlkCircleUser] = [], savedCount: Int32 = 0) {
        self.users = users
        self.savedCount = savedCount
    }

    public var hash: Int64 {
        return TlkContactHash.make(savedCount: self.savedCount, userIDs: self.users.map(\.id))
    }

    /// Adds or replaces a user.
    public mutating func upsert(_ user: TlkCircleUser) {
        if let index = self.users.firstIndex(where: { $0.id == user.id }) {
            self.users[index] = user
        } else {
            self.users.append(user)
        }
    }
}

// MARK: - The device's address book

/// Telenok's own question «sync contacts?», asked before anything leaves the device. Without `.granted` nothing is
/// imported, whatever the system permission is.
public enum TlkContactConsent: String, Hashable, Sendable, Codable {
    case notAsked
    case granted
    case declined
}

/// The system's contacts permission, as the app reads it.
public enum TlkContactAccess: String, Hashable, Sendable, Codable {
    case notDetermined
    case denied
    case limited
    case authorized
}

public enum TlkContactSyncGate {
    /// Numbers may be read and sent only with the user's yes in the app and the system's permission.
    public static func canImport(consent: TlkContactConsent, access: TlkContactAccess) -> Bool {
        guard consent == .granted else {
            return false
        }
        return access == .authorized || access == .limited
    }

    /// The «!» on Settings ▸ Contacts: sync is on, the system permission is not given, the warning not dismissed.
    public static func showsWarning(consent: TlkContactConsent, access: TlkContactAccess, dismissed: Bool) -> Bool {
        return consent == .granted && access != .authorized && access != .limited && !dismissed
    }
}

/// One person of the device's address book, as imported: a number and the name it is saved under.
public struct TlkDeviceContact: Hashable, Sendable, Codable {
    /// Digits only.
    public var phone: String
    public var firstName: String
    public var lastName: String

    public init(phone: String, firstName: String, lastName: String) {
        self.phone = TlkPhoneDigits.normalize(phone)
        self.firstName = firstName
        self.lastName = lastName
    }

    /// One entry per number, the first one wins; entries without digits are dropped.
    public static func byPhone(_ contacts: [TlkDeviceContact]) -> [String: TlkDeviceContact] {
        var result: [String: TlkDeviceContact] = [:]
        for contact in contacts where !contact.phone.isEmpty && result[contact.phone] == nil {
            result[contact.phone] = contact
        }
        return result
    }
}

/// What happened to a number the last time it was sent.
public enum TlkImportRecord: Hashable, Sendable, Codable {
    /// Sent with this name; `userID` when the number belongs to an account; `importers` = how many others have it.
    case imported(TlkDeviceContact, importers: Int32, userID: Int64?)
    /// The server asked to send it again later.
    case retryLater
}

/// Which numbers were sent and how: kept between launches so only new and changed entries go out.
public struct TlkContactLedger: Hashable, Sendable, Codable {
    public var records: [String: TlkImportRecord]

    public init(records: [String: TlkImportRecord] = [:]) {
        self.records = records
    }
}

/// What one sync does: the numbers to send in order (new, then changed, then the ones to retry; each group by
/// number), the records to forget (no longer on the device) and the records settled without sending (the server
/// already has the contact under the same name).
public struct TlkContactSyncPlan: Hashable, Sendable {
    public var send: [TlkDeviceContact]
    public var forget: [String]
    public var settled: [String: TlkImportRecord]

    /// A number the server asked to retry, or that failed, is not sent again within a day.
    public static let retryInterval: Double = 24 * 60 * 60

    /// The same decision the old core made (`pushDeviceContacts`).
    /// - `contacts`: the server's contacts by number (digits).
    /// - `attempts`: when each number was last tried and failed or was deferred (seconds, same clock as `now`).
    public static func make(device: [String: TlkDeviceContact], ledger: TlkContactLedger, contacts: [String: TlkCircleUser], attempts: [String: Double], now: Double) -> TlkContactSyncPlan {
        var added = Set(device.keys)
        var updated = Set<String>()
        var retry = Set<String>()
        var forget: [String] = []
        for (phone, record) in ledger.records {
            added.remove(phone)
            guard let current = device[phone] else {
                forget.append(phone)
                continue
            }
            switch record {
            case let .imported(sent, _, _):
                if sent != current {
                    updated.insert(phone)
                }
            case .retryLater:
                retry.insert(phone)
            }
        }
        var order = added.sorted() + updated.sorted() + retry.sorted()
        var settled: [String: TlkImportRecord] = [:]
        for index in order.indices.reversed() {
            let phone = order[index]
            guard let contact = device[phone] else {
                order.remove(at: index)
                continue
            }
            if let user = contacts[phone], user.firstName == contact.firstName, user.lastName == contact.lastName {
                settled[phone] = .imported(contact, importers: 0, userID: user.id)
                order.remove(at: index)
                continue
            }
            if let attempt = attempts[phone], attempt + TlkContactSyncPlan.retryInterval > now {
                order.remove(at: index)
            }
        }
        return TlkContactSyncPlan(send: order.compactMap { device[$0] }, forget: forget.sorted(), settled: settled)
    }
}

/// Where the ledger lives between launches. Step 2 puts it next to the K4 store; tests keep it in memory.
public protocol TlkContactLedgerStore: Sendable {
    func load() throws -> TlkContactLedger
    func save(_ ledger: TlkContactLedger) throws
}

public final class TlkMemoryLedgerStore: TlkContactLedgerStore, @unchecked Sendable {
    private let lock = NSLock()
    private var ledger: TlkContactLedger

    public init(_ ledger: TlkContactLedger = TlkContactLedger()) {
        self.ledger = ledger
    }

    public func load() throws -> TlkContactLedger {
        self.lock.lock()
        defer { self.lock.unlock() }
        return self.ledger
    }

    public func save(_ ledger: TlkContactLedger) throws {
        self.lock.lock()
        defer { self.lock.unlock() }
        self.ledger = ledger
    }
}

/// The ledger as a JSON file, written atomically; on iOS readable after the first unlock (background sync).
public struct TlkFileLedgerStore: TlkContactLedgerStore {
    public let url: URL

    public init(url: URL) {
        self.url = url
    }

    public func load() throws -> TlkContactLedger {
        guard FileManager.default.fileExists(atPath: self.url.path) else {
            return TlkContactLedger()
        }
        return try JSONDecoder().decode(TlkContactLedger.self, from: Data(contentsOf: self.url))
    }

    public func save(_ ledger: TlkContactLedger) throws {
        try FileManager.default.createDirectory(at: self.url.deletingLastPathComponent(), withIntermediateDirectories: true)
        let data = try JSONEncoder().encode(ledger)
        #if os(iOS)
        try data.write(to: self.url, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
        #else
        try data.write(to: self.url, options: [.atomic])
        #endif
    }
}

/// Why a sync did not run.
public enum TlkContactSyncRefused: Error, Hashable, Sendable {
    /// No yes in the app, or no system permission.
    case noConsent
}

/// What a sync did.
public struct TlkContactSyncReport: Hashable, Sendable {
    public var sent: Int
    /// Sent numbers that belong to accounts.
    public var matched: Int
    public var deferred: Int
    public var settled: Int
    public var forgotten: Int

    public init(sent: Int = 0, matched: Int = 0, deferred: Int = 0, settled: Int = 0, forgotten: Int = 0) {
        self.sent = sent
        self.matched = matched
        self.deferred = deferred
        self.settled = settled
        self.forgotten = forgotten
    }
}

/// The account's contacts on the new core: the server list (refreshed by hash), adding and deleting, and the
/// address-book import — only with `TlkContactSyncGate.canImport`, only new and changed numbers, in batches.
public actor TlkContactBook {
    /// Numbers per `contacts.importContacts`, as before.
    public static let batchSize = 500

    private let transport: any TlkCircleTransport
    private let ledgerStore: any TlkContactLedgerStore
    private let clock: @Sendable () -> Double
    private var list = TlkContactList()
    private var attempts: [String: Double] = [:]

    public init(transport: any TlkCircleTransport, ledgerStore: any TlkContactLedgerStore, clock: @escaping @Sendable () -> Double = { Date().timeIntervalSince1970 }) {
        self.transport = transport
        self.ledgerStore = ledgerStore
        self.clock = clock
    }

    public var contacts: TlkContactList {
        return self.list
    }

    /// Fetches the list unless the server says it has not changed.
    @discardableResult
    public func refresh() async throws -> TlkContactList {
        switch try await self.transport.send(.getContacts(hash: self.list.hash)) {
        case .contactsNotModified:
            break
        case let .contacts(users, savedCount):
            self.list = TlkContactList(users: users, savedCount: savedCount)
        default:
            throw TlkCircleUnexpectedAnswer(tlkLit("htklc7owwhjbham5ypjp4yd5ttpgiisk"))
        }
        return self.list
    }

    /// Sends the address book's new and changed numbers. Refuses without consent and permission; nothing is read
    /// from `device` then.
    @discardableResult
    public func sync(device: [TlkDeviceContact], consent: TlkContactConsent, access: TlkContactAccess) async throws -> TlkContactSyncReport {
        guard TlkContactSyncGate.canImport(consent: consent, access: access) else {
            throw TlkContactSyncRefused.noConsent
        }
        var ledger = try self.ledgerStore.load()
        var byPhone: [String: TlkCircleUser] = [:]
        for user in self.list.users {
            if let phone = user.phone.map(TlkPhoneDigits.normalize), !phone.isEmpty {
                byPhone[phone] = user
            }
        }
        let plan = TlkContactSyncPlan.make(device: TlkDeviceContact.byPhone(device), ledger: ledger, contacts: byPhone, attempts: self.attempts, now: self.clock())
        var report = TlkContactSyncReport(settled: plan.settled.count, forgotten: plan.forget.count)
        for phone in plan.forget {
            ledger.records[phone] = nil
        }
        for (phone, record) in plan.settled {
            ledger.records[phone] = record
        }
        try self.ledgerStore.save(ledger)

        var start = 0
        while start < plan.send.count {
            let batch = Array(plan.send[start ..< min(start + TlkContactBook.batchSize, plan.send.count)])
            start += batch.count
            let input = batch.enumerated().map { index, contact in
                TlkPhoneContact(clientID: Int64(index), phone: contact.phone, firstName: contact.firstName, lastName: contact.lastName)
            }
            let now = self.clock()
            var result: TlkImportResult?
            do {
                if case let .imported(value) = try await self.transport.send(.importContacts(input)) {
                    result = value
                }
            } catch is CancellationError {
                throw CancellationError()
            } catch {
                result = nil
            }
            report.sent += batch.count
            guard let result else {
                for contact in batch {
                    ledger.records[contact.phone] = .retryLater
                    self.attempts[contact.phone] = now
                }
                report.deferred += batch.count
                try self.ledgerStore.save(ledger)
                continue
            }
            for user in result.users where result.imported.values.contains(user.id) {
                var contact = user
                contact.isContact = true
                self.list.upsert(contact)
            }
            for (index, contact) in batch.enumerated() {
                let clientID = Int64(index)
                if result.retry.contains(clientID) {
                    ledger.records[contact.phone] = .retryLater
                    self.attempts[contact.phone] = now
                    report.deferred += 1
                } else {
                    let userID = result.imported[clientID]
                    if userID != nil {
                        report.matched += 1
                    }
                    ledger.records[contact.phone] = .imported(contact, importers: result.importers[clientID] ?? 0, userID: userID)
                }
            }
            try self.ledgerStore.save(ledger)
        }
        return report
    }

    /// Adds an account seen in a chat; returns it as a contact.
    @discardableResult
    public func add(userID: Int64, firstName: String, lastName: String, sharePhone: Bool) async throws -> TlkCircleUser {
        guard case let .user(user) = try await self.transport.send(.addContact(userID: userID, firstName: firstName, lastName: lastName, sharePhone: sharePhone)) else {
            throw TlkCircleUnexpectedAnswer(tlkLit("ssfzgy7gcqvrhwqdnxzxohhstqbk3sq"))
        }
        var contact = user
        contact.isContact = true
        self.list.upsert(contact)
        return contact
    }

    public func delete(_ userIDs: [Int64]) async throws {
        guard !userIDs.isEmpty else {
            return
        }
        guard case .bool(true) = try await self.transport.send(.deleteContacts(userIDs)) else {
            throw TlkCircleUnexpectedAnswer(tlkLit("dvlfyna6kmsxo32clmtyd6pljh44t6ekr3thg"))
        }
        let removed = Set(userIDs)
        self.list.users.removeAll { removed.contains($0.id) }
    }

    /// «Delete synced contacts»: the server forgets every imported number, the ledger is emptied so a later sync
    /// (after a new yes) sends the book again.
    public func forgetSynced() async throws {
        guard case .bool(true) = try await self.transport.send(.resetSavedContacts) else {
            throw TlkCircleUnexpectedAnswer(tlkLit("ssfzgy7gcqvrhwqqntsfcb6prek2xwq"))
        }
        try self.ledgerStore.save(TlkContactLedger())
        self.attempts = [:]
        self.list.savedCount = 0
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
