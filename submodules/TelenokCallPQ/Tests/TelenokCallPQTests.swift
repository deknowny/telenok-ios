import XCTest
import CryptoKit
import TelenokSecretChatPQ
@testable import TelenokCallPQ

/// A KEM with ML-KEM-768's sizes whose secrets only the private key recovers; enough for the exchange.
private struct FakeKEM: TelenokKEM {
    static func expand(_ seed: Data, count: Int) -> Data {
        var out = Data()
        var counter: UInt32 = 0
        while out.count < count {
            var block = seed
            appendLittleEndian(&block, counter)
            out.append(Data(SHA256.hash(data: block)))
            counter += 1
        }
        return out.prefix(count)
    }

    func generate() throws -> (privateKey: Data, publicKey: Data) {
        let privateKey = Data((0 ..< 32).map { _ in UInt8.random(in: 0 ... 255) })
        return (privateKey, Self.expand(privateKey, count: TelenokCallPQFrame.publicKeyLength))
    }

    func encapsulate(publicKey: Data) throws -> (sharedSecret: Data, ciphertext: Data) {
        let secret = Data((0 ..< 32).map { _ in UInt8.random(in: 0 ... 255) })
        let mask = Data(SHA256.hash(data: publicKey))
        var ciphertext = Data(zip(secret, mask).map { $0 ^ $1 })
        ciphertext.append(Data(count: TelenokCallPQFrame.ciphertextLength - 32))
        return (secret, ciphertext)
    }

    func decapsulate(privateKey: Data, ciphertext: Data) throws -> Data {
        let mask = Data(SHA256.hash(data: Self.expand(privateKey, count: TelenokCallPQFrame.publicKeyLength)))
        return Data(zip(ciphertext.prefix(32), mask).map { $0 ^ $1 })
    }
}

private struct BrokenKEM: TelenokKEM {
    struct Failure: Error {}

    func generate() throws -> (privateKey: Data, publicKey: Data) {
        return try FakeKEM().generate()
    }

    func encapsulate(publicKey: Data) throws -> (sharedSecret: Data, ciphertext: Data) {
        return try FakeKEM().encapsulate(publicKey: publicKey)
    }

    func decapsulate(privateKey: Data, ciphertext: Data) throws -> Data {
        throw Failure()
    }
}

private let callId: Int64 = 0x1234_5678_9abc
private let dhKey = Data((0 ..< 256).map { UInt8($0) })
/// What a stock engine sends: an SCTP packet from port 5000 to 5000 (V3) or a msg_key-led packet (V1/V2).
private let engineData1 = Data([0x13, 0x88, 0x13, 0x88] + [UInt8](repeating: 7, count: 60))
private let engineData2 = Data((0 ..< 80).map { UInt8(($0 * 31) & 0xff) })

private func sent(_ actions: [TelenokCallPQAction]) -> [Data] {
    return actions.compactMap { action in
        if case let .send(data) = action {
            return data
        }
        return nil
    }
}

private func outcome(_ actions: [TelenokCallPQAction]) -> TelenokCallPQOutcome? {
    for action in actions {
        if case let .resolve(outcome) = action {
            return outcome
        }
    }
    return nil
}

private func delivered(_ actions: [TelenokCallPQAction]) -> [Data] {
    return actions.compactMap { action in
        if case let .deliverToEngine(data) = action {
            return data
        }
        return nil
    }
}

private func gates(kem: TelenokKEM = FakeKEM(), callerStrict: Bool = false, calleeStrict: Bool = false) -> (caller: TelenokCallPQGate, callee: TelenokCallPQGate) {
    return (
        TelenokCallPQGate(role: .caller, callId: callId, dhKey: dhKey, kem: kem, strict: callerStrict),
        TelenokCallPQGate(role: .callee, callId: callId, dhKey: dhKey, kem: kem, strict: calleeStrict)
    )
}

final class TelenokCallPQFrameTests: XCTestCase {
    func testFramesRoundTripPerDirection() throws {
        let toCallee = TelenokCallPQKeys.signalKey(dhKey: dhKey, callId: callId, direction: .callerToCallee)
        let toCaller = TelenokCallPQKeys.signalKey(dhKey: dhKey, callId: callId, direction: .calleeToCaller)
        let publicKey = Data(repeating: 3, count: TelenokCallPQFrame.publicKeyLength)
        let offer = try TelenokCallPQFrame.offer(publicKey: publicKey).seal(key: toCallee)
        XCTAssertEqual(TelenokCallPQFrame.open(offer, key: toCallee), .offer(publicKey: publicKey))
        // Reflected back, or read with another call's key: nothing.
        XCTAssertNil(TelenokCallPQFrame.open(offer, key: toCaller))
        let otherCall = TelenokCallPQKeys.signalKey(dhKey: dhKey, callId: callId + 1, direction: .callerToCallee)
        XCTAssertNil(TelenokCallPQFrame.open(offer, key: otherCall))

        let ciphertext = Data(repeating: 9, count: TelenokCallPQFrame.ciphertextLength)
        let accept = try TelenokCallPQFrame.accept(ciphertext: ciphertext).seal(key: toCaller)
        XCTAssertEqual(TelenokCallPQFrame.open(accept, key: toCaller), .accept(ciphertext: ciphertext))
        let decline = try TelenokCallPQFrame.decline.seal(key: toCaller)
        XCTAssertEqual(TelenokCallPQFrame.open(decline, key: toCaller), .decline)
    }

    func testTamperedOrResizedFramesDoNotOpen() throws {
        let key = TelenokCallPQKeys.signalKey(dhKey: dhKey, callId: callId, direction: .callerToCallee)
        let frame = try TelenokCallPQFrame.offer(publicKey: Data(repeating: 1, count: TelenokCallPQFrame.publicKeyLength)).seal(key: key)
        var flipped = frame
        flipped[flipped.count - 1] ^= 1
        XCTAssertNil(TelenokCallPQFrame.open(flipped, key: key))
        // The header is authenticated: an offer relabelled as an accept does not open.
        var relabelled = frame
        relabelled[12] = 0xA2
        XCTAssertNil(TelenokCallPQFrame.open(relabelled, key: key))
        XCTAssertNil(TelenokCallPQFrame.open(frame.prefix(40), key: key))
        // A body of the wrong size is refused even when sealed correctly.
        let short = try TelenokCallPQFrame.offer(publicKey: Data(repeating: 1, count: 100)).seal(key: key)
        XCTAssertNil(TelenokCallPQFrame.open(short, key: key))
    }

    /// The bytes a stock tgcalls sees: an SCTP common header with verification tag 0 and a non-zero checksum, followed by
    /// a chunk that is not INIT (dcsctp drops it), and too short or long-tagged for a msg_key match (V1/V2 drop it).
    func testHeaderIsDiscardedByStockSignaling() throws {
        let key = TelenokCallPQKeys.signalKey(dhKey: dhKey, callId: callId, direction: .callerToCallee)
        for frame in [TelenokCallPQFrame.offer(publicKey: Data(count: TelenokCallPQFrame.publicKeyLength)), .accept(ciphertext: Data(count: TelenokCallPQFrame.ciphertextLength)), .decline] {
            let data = try frame.seal(key: key)
            let bytes = [UInt8](data)
            XCTAssertEqual(Data(bytes[0 ..< 4]), Data("TLPQ".utf8))
            XCTAssertEqual(bytes[4 ..< 8].map { $0 }, [0, 0, 0, 0], "SCTP verification tag")
            XCTAssertNotEqual(bytes[8 ..< 12].map { $0 }, [0, 0, 0, 0], "SCTP checksum must not be the zero-checksum marker")
            XCTAssertNotEqual(bytes[12], 1, "the first chunk must not be INIT")
            XCTAssertTrue(TelenokCallPQFrame.hasHeader(data))
        }
        XCTAssertFalse(TelenokCallPQFrame.hasHeader(engineData1))
        XCTAssertFalse(TelenokCallPQFrame.hasHeader(engineData2))
        XCTAssertFalse(TelenokCallPQFrame.hasHeader(Data("TLPQ".utf8)))
    }

    func testHybridKeyBindsEverything() {
        let publicKey = Data(repeating: 1, count: TelenokCallPQFrame.publicKeyLength)
        let ciphertext = Data(repeating: 2, count: TelenokCallPQFrame.ciphertextLength)
        let secret = Data(repeating: 5, count: 32)
        let key = TelenokCallPQKeys.hybridKey(dhKey: dhKey, sharedSecret: secret, callId: callId, publicKey: publicKey, ciphertext: ciphertext)
        XCTAssertEqual(key.count, 256)
        XCTAssertNotEqual(key, dhKey)
        XCTAssertEqual(key, TelenokCallPQKeys.hybridKey(dhKey: dhKey, sharedSecret: secret, callId: callId, publicKey: publicKey, ciphertext: ciphertext))
        XCTAssertNotEqual(key, TelenokCallPQKeys.hybridKey(dhKey: dhKey, sharedSecret: Data(repeating: 6, count: 32), callId: callId, publicKey: publicKey, ciphertext: ciphertext))
        XCTAssertNotEqual(key, TelenokCallPQKeys.hybridKey(dhKey: Data(repeating: 0, count: 256), sharedSecret: secret, callId: callId, publicKey: publicKey, ciphertext: ciphertext))
        XCTAssertNotEqual(key, TelenokCallPQKeys.hybridKey(dhKey: dhKey, sharedSecret: secret, callId: callId + 1, publicKey: publicKey, ciphertext: ciphertext))
        XCTAssertNotEqual(key, TelenokCallPQKeys.hybridKey(dhKey: dhKey, sharedSecret: secret, callId: callId, publicKey: Data(repeating: 7, count: TelenokCallPQFrame.publicKeyLength), ciphertext: ciphertext))

        let seed = TelenokCallPQKeys.visualSeed(hybridKey: key)
        let classical = Data(repeating: 4, count: 32)
        XCTAssertEqual(TelenokCallPQKeys.visualHash(seed: seed, classicalVisualHash: classical).count, 32)
        XCTAssertNotEqual(TelenokCallPQKeys.visualHash(seed: seed, classicalVisualHash: classical), classical)
    }
}

final class TelenokCallPQGateTests: XCTestCase {
    func testTwoTelenoksAgreeOnTheHybridKey() throws {
        let (caller, callee) = gates()
        let offer = sent(caller.start(now: 0))
        XCTAssertEqual(offer.count, 1)
        XCTAssertNil(caller.outcome)
        XCTAssertEqual(caller.deadline, 4.0)

        XCTAssertTrue(callee.start(now: 0.1).isEmpty)
        let calleeActions = callee.receive(offer[0], now: 0.2)
        let accept = sent(calleeActions)
        XCTAssertEqual(accept.count, 1)
        // The accept is sent before the callee resolves, so it leaves before the callee's engine data.
        XCTAssertEqual(calleeActions.first, .send(accept[0]))
        guard case let .hybrid(calleeKey, calleeSeed)? = outcome(calleeActions) else {
            return XCTFail("callee: \(calleeActions)")
        }

        let callerActions = caller.receive(accept[0], now: 0.4)
        guard case let .hybrid(callerKey, callerSeed)? = outcome(callerActions) else {
            return XCTFail("caller: \(callerActions)")
        }
        XCTAssertEqual(callerKey, calleeKey)
        XCTAssertEqual(callerSeed, calleeSeed)
        XCTAssertEqual(callerKey.count, 256)
        XCTAssertNotEqual(callerKey, dhKey)
        XCTAssertNil(caller.deadline)

        // From now on engine data goes straight through; a replayed accept changes nothing.
        XCTAssertEqual(caller.receive(engineData1, now: 0.5), [.deliverToEngine(engineData1)])
        XCTAssertTrue(caller.receive(accept[0], now: 0.6).isEmpty)
        XCTAssertTrue(callee.receive(offer[0], now: 0.6).isEmpty)
    }

    func testEngineDataWaitsForTheDecisionAndKeepsItsOrder() {
        let (caller, callee) = gates()
        let offer = sent(caller.start(now: 0))
        _ = callee.start(now: 0)
        let accept = sent(callee.receive(offer[0], now: 0.1))
        // Reordered on the way: the callee's engine data reaches the caller before the accept.
        XCTAssertTrue(caller.receive(engineData1, now: 0.2).isEmpty)
        XCTAssertTrue(caller.receive(engineData2, now: 0.3).isEmpty)
        let actions = caller.receive(accept[0], now: 0.4)
        XCTAssertEqual(delivered(actions), [engineData1, engineData2])
        if case .hybrid? = outcome(actions) {
        } else {
            XCTFail("\(actions)")
        }
        // The decision comes before the data it releases.
        XCTAssertEqual(actions.firstIndex { if case .resolve = $0 { return true }; return false }, 0)
    }

    func testStockCalleeFallsBackShortlyAfterItsEngineSpeaks() {
        let (caller, _) = gates()
        _ = caller.start(now: 0)
        XCTAssertTrue(caller.receive(engineData1, now: 1.0).isEmpty)
        XCTAssertEqual(caller.deadline!, 1.6, accuracy: 1e-9)
        XCTAssertTrue(caller.tick(now: 1.5).isEmpty)
        XCTAssertTrue(caller.receive(engineData2, now: 1.55).isEmpty)
        let actions = caller.tick(now: 1.6)
        XCTAssertEqual(actions, [.resolve(.classical(.peerEngineFirst)), .deliverToEngine(engineData1), .deliverToEngine(engineData2)])
    }

    func testSilentCalleeFallsBackAfterTheAnswerWait() {
        let (caller, _) = gates()
        _ = caller.start(now: 10)
        XCTAssertTrue(caller.tick(now: 13.9).isEmpty)
        XCTAssertEqual(caller.tick(now: 14), [.resolve(.classical(.timeout))])
    }

    func testStockCallerIsSeenAtOnce() {
        let (_, callee) = gates()
        _ = callee.start(now: 0)
        XCTAssertEqual(callee.receive(engineData1, now: 0.05), [.resolve(.classical(.peerEngineFirst)), .deliverToEngine(engineData1)])
        // Engine data that came before the gate started counts too.
        let early = TelenokCallPQGate(role: .callee, callId: callId, dhKey: dhKey, kem: FakeKEM(), strict: false)
        XCTAssertTrue(early.receive(engineData1, now: 0).isEmpty)
        XCTAssertEqual(early.start(now: 0.01), [.resolve(.classical(.peerEngineFirst)), .deliverToEngine(engineData1)])
    }

    func testLateOfferGetsADeclineAndBothRunTheDHKey() {
        let (caller, callee) = gates()
        _ = callee.start(now: 0)
        XCTAssertEqual(callee.tick(now: 2.0), [.resolve(.classical(.timeout))])
        let offer = sent(caller.start(now: 2.5))
        let decline = sent(callee.receive(offer[0], now: 2.6))
        XCTAssertEqual(decline.count, 1)
        XCTAssertTrue(callee.receive(offer[0], now: 2.7).isEmpty, "one decline per call")
        XCTAssertEqual(caller.receive(decline[0], now: 2.8), [.resolve(.classical(.declined))])
    }

    func testAcceptAfterAClassicalStartAbortsTheCall() {
        let (caller, callee) = gates()
        let offer = sent(caller.start(now: 0))
        XCTAssertEqual(caller.tick(now: 4), [.resolve(.classical(.timeout))])
        _ = callee.start(now: 3.9)
        let accept = sent(callee.receive(offer[0], now: 4.1))
        let actions = caller.receive(accept[0], now: 4.2)
        XCTAssertEqual(actions.count, 1)
        if case .abort = actions[0] {
        } else {
            XCTFail("\(actions)")
        }
    }

    func testStrictCallerNeverStartsOnTheDHKey() {
        let (caller, callee) = gates(callerStrict: true)
        let offer = sent(caller.start(now: 0))
        // The peer's engine speaking is no reason to give up.
        XCTAssertTrue(caller.receive(engineData1, now: 0.5).isEmpty)
        XCTAssertTrue(caller.tick(now: 4).isEmpty)
        // A decline from a known peer fails the call.
        _ = callee.start(now: 0)
        _ = callee.tick(now: 2)
        let decline = sent(callee.receive(offer[0], now: 2.1))
        guard case .failed? = outcome(caller.receive(decline[0], now: 2.2)) else {
            return XCTFail("strict caller took a decline")
        }

        let (silentCaller, _) = gates(callerStrict: true)
        _ = silentCaller.start(now: 0)
        XCTAssertEqual(silentCaller.deadline, 8)
        guard case .failed? = outcome(silentCaller.tick(now: 8)) else {
            return XCTFail("strict caller fell back")
        }
    }

    func testStrictCalleeWaitsForTheOfferAndFailsWithout() {
        let (caller, callee) = gates(calleeStrict: true)
        _ = callee.start(now: 0)
        XCTAssertTrue(callee.receive(engineData1, now: 0.1).isEmpty)
        XCTAssertTrue(callee.tick(now: 2).isEmpty)
        let offer = sent(caller.start(now: 3))
        let actions = callee.receive(offer[0], now: 3.1)
        guard case .hybrid? = outcome(actions) else {
            return XCTFail("\(actions)")
        }
        // The engine data held while waiting is released after the decision.
        XCTAssertEqual(delivered(actions), [engineData1])

        let (_, lonely) = gates(calleeStrict: true)
        _ = lonely.start(now: 0)
        XCTAssertTrue(lonely.receive(engineData1, now: 1).isEmpty)
        XCTAssertEqual(outcome(lonely.tick(now: 8)), .failed("no post-quantum answer from a peer that had one before"))
        XCTAssertTrue(lonely.receive(engineData2, now: 9).isEmpty, "a failed call feeds no engine")
    }

    func testForgedFramesAreNeitherObeyedNorPassedOn() throws {
        let (caller, callee) = gates()
        _ = caller.start(now: 0)
        _ = callee.start(now: 0)
        // A decline sealed without the call's DH key (a server that does not have it) does nothing.
        let wrongKey = TelenokCallPQKeys.signalKey(dhKey: Data(repeating: 9, count: 256), callId: callId, direction: .calleeToCaller)
        let forged = try TelenokCallPQFrame.decline.seal(key: wrongKey)
        XCTAssertTrue(caller.receive(forged, now: 0.1).isEmpty)
        XCTAssertNil(caller.outcome)
        // Our own offer reflected back to us is not an answer either.
        let offer = sent(TelenokCallPQGate(role: .caller, callId: callId, dhKey: dhKey, kem: FakeKEM(), strict: false).start(now: 0))
        XCTAssertTrue(caller.receive(offer[0], now: 0.2).isEmpty)
        XCTAssertNil(caller.outcome)
        // A frame from the wrong direction does not move the callee to the DH key.
        let decline = try TelenokCallPQFrame.decline.seal(key: TelenokCallPQKeys.signalKey(dhKey: dhKey, callId: callId, direction: .calleeToCaller))
        XCTAssertTrue(callee.receive(decline, now: 0.3).isEmpty)
        XCTAssertNil(callee.outcome)
    }

    func testABrokenAcceptFailsInsteadOfFallingBack() {
        let caller = TelenokCallPQGate(role: .caller, callId: callId, dhKey: dhKey, kem: BrokenKEM(), strict: false)
        let callee = TelenokCallPQGate(role: .callee, callId: callId, dhKey: dhKey, kem: FakeKEM(), strict: false)
        let offer = sent(caller.start(now: 0))
        _ = callee.start(now: 0)
        let accept = sent(callee.receive(offer[0], now: 0.1))
        guard case .failed? = outcome(caller.receive(accept[0], now: 0.2)) else {
            return XCTFail("caller fell back to the DH key after the callee went hybrid")
        }
    }

    func testDifferentDHKeysNeverMeet() {
        // A man in the middle of the DH handshake shows in the emoji, and the exchange does not even run.
        let caller = TelenokCallPQGate(role: .caller, callId: callId, dhKey: dhKey, kem: FakeKEM(), strict: false)
        let callee = TelenokCallPQGate(role: .callee, callId: callId, dhKey: Data(repeating: 1, count: 256), kem: FakeKEM(), strict: false)
        let offer = sent(caller.start(now: 0))
        _ = callee.start(now: 0)
        XCTAssertTrue(callee.receive(offer[0], now: 0.1).isEmpty)
        XCTAssertNil(callee.outcome)
    }

    func testSystemKEMRunsTheRealExchange() throws {
        guard #available(macOS 26.0, iOS 26.0, *) else {
            XCTAssertNil(TelenokCallPQGate.system(role: .caller, callId: callId, dhKey: dhKey, strict: false))
            return
        }
        let caller = try XCTUnwrap(TelenokCallPQGate.system(role: .caller, callId: callId, dhKey: dhKey, strict: false))
        let callee = try XCTUnwrap(TelenokCallPQGate.system(role: .callee, callId: callId, dhKey: dhKey, strict: false))
        XCTAssertNil(TelenokCallPQGate.system(role: .caller, callId: callId, dhKey: Data(count: 32), strict: false))
        let offer = sent(caller.start(now: 0))
        _ = callee.start(now: 0)
        let calleeActions = callee.receive(offer[0], now: 0.1)
        let callerActions = caller.receive(sent(calleeActions)[0], now: 0.2)
        guard case let .hybrid(a, _)? = outcome(callerActions), case let .hybrid(b, _)? = outcome(calleeActions) else {
            return XCTFail("\(callerActions) \(calleeActions)")
        }
        XCTAssertEqual(a, b)
    }
}

final class TelenokCallPQBoardTests: XCTestCase {
    func testBoardTellsObserversAndForgets() {
        let board = TelenokCallPQBoard()
        var seen: [TelenokCallPQBoard.Status] = []
        board.setStrict(callId: 1, true)
        XCTAssertTrue(board.isStrict(callId: 1))
        XCTAssertFalse(board.isStrict(callId: 2))
        board.update(callId: 1, status: .pending)
        let cancel = board.observe(callId: 1) { seen.append($0) }
        board.update(callId: 1, status: .hybrid(visualSeed: Data([1])))
        board.update(callId: 2, status: .classical)
        cancel()
        board.update(callId: 1, status: .failed)
        XCTAssertEqual(seen, [.pending, .hybrid(visualSeed: Data([1]))])
        board.remove(callId: 1)
        XCTAssertNil(board.status(callId: 1))
        XCTAssertFalse(board.isStrict(callId: 1))
    }

    func testHistoryKeepsTheNewestHybridCalls() throws {
        let suite = "telenok.calls.pq.tests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer {
            defaults.removePersistentDomain(forName: suite)
        }
        let history = TelenokCallPQHistory(defaults: defaults)
        XCTAssertFalse(history.contains(callId: 7))
        history.insert(callId: 7)
        history.insert(callId: 7)
        XCTAssertTrue(history.contains(callId: 7))
        XCTAssertFalse(history.contains(callId: 8))
        XCTAssertEqual((defaults.array(forKey: TelenokCallPQHistory.key) ?? []).count, 1)
        for id in 100 ..< Int64(100 + TelenokCallPQHistory.limit) {
            history.insert(callId: id)
        }
        XCTAssertFalse(history.contains(callId: 7), "the oldest call leaves when the log is full")
        XCTAssertTrue(history.contains(callId: 100))
        XCTAssertEqual(telenokCallPQLogLabel(languageCode: "ru"), "постквантовый")
        XCTAssertEqual(telenokCallPQLogLabel(languageCode: "en"), "post-quantum")
    }

    func testPeersAreRememberedPerAccount() throws {
        let suite = "telenok.calls.pq.tests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer {
            defaults.removePersistentDomain(forName: suite)
        }
        let peers = TelenokCallPQPeers(defaults: defaults, accountPeerId: 1)
        XCTAssertFalse(peers.contains(42))
        peers.insert(42)
        peers.insert(42)
        peers.insert(-7)
        XCTAssertTrue(peers.contains(42))
        XCTAssertTrue(peers.contains(-7))
        XCTAssertFalse(TelenokCallPQPeers(defaults: defaults, accountPeerId: 2).contains(42))
    }
}
