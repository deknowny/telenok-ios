import XCTest
import TlkCircle

/// A clock the test moves.
private final class TestClock: @unchecked Sendable {
    private let lock = NSLock()
    private var value: Double = 1_000_000

    func now() -> Double {
        self.lock.lock()
        defer { self.lock.unlock() }
        return self.value
    }

    func advance(_ seconds: Double) {
        self.lock.lock()
        defer { self.lock.unlock() }
        self.value += seconds
    }
}

final class TlkContactsTests: XCTestCase {
    func testHashMatchesTheServersFold() {
        // Reference values computed independently (Python, 64-bit wrapping) from the documented fold.
        XCTAssertEqual(TlkContactHash.make(savedCount: 3, userIDs: [5, 1, 3]), 5014316602488914188)
        XCTAssertEqual(TlkContactHash.make(savedCount: 0, userIDs: []), 0)
        XCTAssertEqual(TlkContactHash.make(savedCount: 2, userIDs: [7_000_000_001, -5]), -1151659254231591549)
    }

    func testPhoneDigits() {
        XCTAssertEqual(TlkPhoneDigits.normalize("+7 (912) 345-67-89"), "79123456789")
        XCTAssertEqual(TlkPhoneDigits.normalize("abc"), "")
        XCTAssertEqual(TlkDeviceContact(phone: "+1 555 0100", firstName: "A", lastName: "").phone, "15550100")
    }

    func testNothingIsReadOrSentWithoutAYes() async throws {
        let combinations: [(TlkContactConsent, TlkContactAccess, Bool)] = [
            (.notAsked, .authorized, false),
            (.declined, .authorized, false),
            (.granted, .denied, false),
            (.granted, .notDetermined, false),
            (.granted, .limited, true),
            (.granted, .authorized, true),
        ]
        for (consent, access, allowed) in combinations {
            XCTAssertEqual(TlkContactSyncGate.canImport(consent: consent, access: access), allowed, "\(consent) \(access)")
        }

        let server = TlkCircleFakeServer()
        let ledger = TlkMemoryLedgerStore()
        let book = TlkContactBook(transport: server, ledgerStore: ledger)
        let device = [TlkDeviceContact(phone: "100", firstName: "A", lastName: "")]
        for consent in [TlkContactConsent.notAsked, .declined] {
            do {
                try await book.sync(device: device, consent: consent, access: .authorized)
                XCTFail("sync ran without consent")
            } catch let error as TlkContactSyncRefused {
                XCTAssertEqual(error, .noConsent)
            }
        }
        let calls = await server.recorded()
        XCTAssertEqual(calls, [])
        XCTAssertEqual(try ledger.load(), TlkContactLedger())
    }

    func testTheContactsWarning() {
        XCTAssertTrue(TlkContactSyncGate.showsWarning(consent: .granted, access: .denied, dismissed: false))
        XCTAssertFalse(TlkContactSyncGate.showsWarning(consent: .granted, access: .denied, dismissed: true))
        XCTAssertFalse(TlkContactSyncGate.showsWarning(consent: .granted, access: .authorized, dismissed: false))
        XCTAssertFalse(TlkContactSyncGate.showsWarning(consent: .declined, access: .denied, dismissed: false))
        XCTAssertFalse(TlkContactSyncGate.showsWarning(consent: .notAsked, access: .notDetermined, dismissed: false))
    }

    func testThePlanSendsNewThenChangedThenRetries() {
        let device = TlkDeviceContact.byPhone([
            TlkDeviceContact(phone: "300", firstName: "New", lastName: "B"),
            TlkDeviceContact(phone: "200", firstName: "New", lastName: "A"),
            TlkDeviceContact(phone: "500", firstName: "Renamed", lastName: ""),
            TlkDeviceContact(phone: "600", firstName: "Same", lastName: ""),
            TlkDeviceContact(phone: "700", firstName: "Retry", lastName: ""),
            TlkDeviceContact(phone: "800", firstName: "Known", lastName: "One"),
            TlkDeviceContact(phone: "900", firstName: "Recent", lastName: ""),
            TlkDeviceContact(phone: "", firstName: "No number", lastName: ""),
            TlkDeviceContact(phone: "200", firstName: "Duplicate", lastName: ""),
        ])
        XCTAssertEqual(device["200"]?.firstName, "New")
        XCTAssertNil(device[""])
        let ledger = TlkContactLedger(records: [
            "500": .imported(TlkDeviceContact(phone: "500", firstName: "Old", lastName: ""), importers: 0, userID: nil),
            "600": .imported(TlkDeviceContact(phone: "600", firstName: "Same", lastName: ""), importers: 1, userID: nil),
            "700": .retryLater,
            "900": .retryLater,
            "400": .imported(TlkDeviceContact(phone: "400", firstName: "Gone", lastName: ""), importers: 0, userID: nil),
        ])
        let contacts = ["800": TlkCircleUser(id: 8, firstName: "Known", lastName: "One", phone: "800")]
        let now = 5_000_000.0
        let plan = TlkContactSyncPlan.make(device: device, ledger: ledger, contacts: contacts, attempts: ["900": now - 60, "700": now - 2 * 86_400], now: now)
        XCTAssertEqual(plan.send.map(\.phone), ["200", "300", "500", "700"])
        XCTAssertEqual(plan.forget, ["400"])
        XCTAssertEqual(plan.settled, ["800": .imported(device["800"]!, importers: 0, userID: 8)])
    }

    func testSyncSendsInBatchesAndRemembersWhatItSent() async throws {
        let server = TlkCircleFakeServer()
        await server.setAccounts(["10": TlkCircleUser(id: 10), "11": TlkCircleUser(id: 11)])
        await server.setDeferred(["12"])
        let ledgerStore = TlkMemoryLedgerStore()
        let clock = TestClock()
        let book = TlkContactBook(transport: server, ledgerStore: ledgerStore, clock: { clock.now() })
        var device = (0 ..< 1201).map { TlkDeviceContact(phone: String(100_000 + $0), firstName: "P\($0)", lastName: "") }
        device.append(TlkDeviceContact(phone: "10", firstName: "Ten", lastName: ""))
        device.append(TlkDeviceContact(phone: "11", firstName: "Eleven", lastName: "X"))
        device.append(TlkDeviceContact(phone: "12", firstName: "Twelve", lastName: ""))

        let report = try await book.sync(device: device, consent: .granted, access: .authorized)
        XCTAssertEqual(report.sent, 1204)
        XCTAssertEqual(report.matched, 2)
        XCTAssertEqual(report.deferred, 1)
        let sizes = await server.importBatchSizes()
        XCTAssertEqual(sizes, [500, 500, 204])
        let ledger = try ledgerStore.load()
        XCTAssertEqual(ledger.records.count, 1204)
        XCTAssertEqual(ledger.records["12"], .retryLater)
        XCTAssertEqual(ledger.records["10"], .imported(TlkDeviceContact(phone: "10", firstName: "Ten", lastName: ""), importers: 0, userID: 10))
        XCTAssertEqual(ledger.records["100000"], .imported(TlkDeviceContact(phone: "100000", firstName: "P0", lastName: ""), importers: 2, userID: nil))
        let contacts = await book.contacts
        XCTAssertEqual(Set(contacts.users.map(\.id)), [10, 11])
        XCTAssertTrue(contacts.users.allSatisfy(\.isContact))

        // Nothing changed: nothing is sent, the deferred number waits a day.
        await server.clearCalls()
        let again = try await book.sync(device: device, consent: .granted, access: .authorized)
        XCTAssertEqual(again.sent, 0)
        let noCalls = await server.recorded()
        XCTAssertEqual(noCalls, [])

        // A day later the deferred number goes again; a renamed entry goes too.
        clock.advance(86_401)
        await server.setDeferred([])
        device[0].firstName = "Renamed"
        let later = try await book.sync(device: device, consent: .granted, access: .authorized)
        XCTAssertEqual(later.sent, 2)
        let laterCalls = await server.recorded()
        XCTAssertEqual(laterCalls, [.importContacts([
            TlkPhoneContact(clientID: 0, phone: "100000", firstName: "Renamed", lastName: ""),
            TlkPhoneContact(clientID: 1, phone: "12", firstName: "Twelve", lastName: ""),
        ])])
    }

    func testAFailedBatchIsRetriedTheNextDay() async throws {
        let server = TlkCircleFakeServer()
        await server.setFailImports(true)
        let ledgerStore = TlkMemoryLedgerStore()
        let clock = TestClock()
        let book = TlkContactBook(transport: server, ledgerStore: ledgerStore, clock: { clock.now() })
        let device = [TlkDeviceContact(phone: "1", firstName: "A", lastName: ""), TlkDeviceContact(phone: "2", firstName: "B", lastName: "")]
        let report = try await book.sync(device: device, consent: .granted, access: .authorized)
        XCTAssertEqual(report.deferred, 2)
        XCTAssertEqual(try ledgerStore.load().records, ["1": .retryLater, "2": .retryLater])

        await server.setFailImports(false)
        let soon = try await book.sync(device: device, consent: .granted, access: .authorized)
        XCTAssertEqual(soon.sent, 0)
        clock.advance(86_401)
        let later = try await book.sync(device: device, consent: .granted, access: .authorized)
        XCTAssertEqual(later.sent, 2)
        XCTAssertEqual(later.deferred, 0)
    }

    func testRemovedEntriesAreForgottenNotDeleted() async throws {
        let server = TlkCircleFakeServer()
        let ledgerStore = TlkMemoryLedgerStore()
        let book = TlkContactBook(transport: server, ledgerStore: ledgerStore)
        try await book.sync(device: [TlkDeviceContact(phone: "1", firstName: "A", lastName: ""), TlkDeviceContact(phone: "2", firstName: "B", lastName: "")], consent: .granted, access: .authorized)
        await server.clearCalls()
        let report = try await book.sync(device: [TlkDeviceContact(phone: "1", firstName: "A", lastName: "")], consent: .granted, access: .authorized)
        XCTAssertEqual(report.forgotten, 1)
        let records = try ledgerStore.load().records
        XCTAssertEqual(Array(records.keys), ["1"])
        let calls = await server.recorded()
        XCTAssertEqual(calls, [])
    }

    func testRefreshUsesTheHash() async throws {
        let server = TlkCircleFakeServer()
        await server.setContacts([TlkCircleUser(id: 2, isContact: true), TlkCircleUser(id: 1, isContact: true)], savedCount: 4)
        let book = TlkContactBook(transport: server, ledgerStore: TlkMemoryLedgerStore())
        let first = try await book.refresh()
        XCTAssertEqual(first.users.map(\.id), [2, 1])
        XCTAssertEqual(first.savedCount, 4)
        _ = try await book.refresh()
        let calls = await server.recorded()
        XCTAssertEqual(calls, [.getContacts(hash: 0), .getContacts(hash: TlkContactHash.make(savedCount: 4, userIDs: [1, 2]))])
    }

    func testAddDeleteAndForgetSynced() async throws {
        let server = TlkCircleFakeServer()
        let ledgerStore = TlkMemoryLedgerStore()
        let book = TlkContactBook(transport: server, ledgerStore: ledgerStore)
        let added = try await book.add(userID: 42, firstName: "Bo", lastName: "", sharePhone: false)
        XCTAssertTrue(added.isContact)
        var list = await book.contacts
        XCTAssertEqual(list.users.map(\.id), [42])
        try await book.delete([42])
        list = await book.contacts
        XCTAssertEqual(list.users, [])
        try await book.delete([])

        let device = [TlkDeviceContact(phone: "1", firstName: "A", lastName: "")]
        try await book.sync(device: device, consent: .granted, access: .authorized)
        try await book.forgetSynced()
        XCTAssertEqual(try ledgerStore.load(), TlkContactLedger())
        await server.clearCalls()
        let again = try await book.sync(device: device, consent: .granted, access: .authorized)
        XCTAssertEqual(again.sent, 1)
        let calls = await server.recorded()
        XCTAssertEqual(calls.count, 1)
    }

    func testTheLedgerFileRoundTrip() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent("tlk-circle-\(UUID().uuidString)")
        let store = TlkFileLedgerStore(url: directory.appendingPathComponent("contacts.json"))
        XCTAssertEqual(try store.load(), TlkContactLedger())
        let ledger = TlkContactLedger(records: [
            "1": .imported(TlkDeviceContact(phone: "1", firstName: "A", lastName: "B"), importers: 3, userID: 9),
            "2": .retryLater,
        ])
        try store.save(ledger)
        XCTAssertEqual(try store.load(), ledger)
        try FileManager.default.removeItem(at: directory)
    }
}
