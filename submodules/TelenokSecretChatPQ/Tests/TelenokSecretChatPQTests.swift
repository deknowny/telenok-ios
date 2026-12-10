import XCTest
import CryptoKit
@testable import TelenokSecretChatPQ

/// A KEM with ML-KEM-768's sizes whose secrets only the private key recovers; enough for the state machine.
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
        return (privateKey, Self.expand(privateKey, count: TelenokPQMessage.publicKeyLength))
    }

    func encapsulate(publicKey: Data) throws -> (sharedSecret: Data, ciphertext: Data) {
        let secret = Data((0 ..< 32).map { _ in UInt8.random(in: 0 ... 255) })
        let mask = Data(SHA256.hash(data: publicKey))
        var ciphertext = Data(zip(secret, mask).map { $0 ^ $1 })
        ciphertext.append(Data(count: TelenokPQMessage.ciphertextLength - 32))
        return (secret, ciphertext)
    }

    func decapsulate(privateKey: Data, ciphertext: Data) throws -> Data {
        let mask = Data(SHA256.hash(data: Self.expand(privateKey, count: TelenokPQMessage.publicKeyLength)))
        return Data(zip(ciphertext.prefix(32), mask).map { $0 ^ $1 })
    }
}

/// One side of a secret chat, as far as the hybrid goes: its state, its context and the keys it has installed.
private struct Side {
    var state = TelenokPQState()
    var context: TelenokPQContext
    var currentKey: Data
    var currentFingerprint: Int64

    init(kem: TelenokKEM?, creator: Bool, initialKey: Data) {
        self.context = TelenokPQContext(kem: kem, isChatCreator: creator, chatId: 4242, now: 1_000_000)
        self.currentKey = initialKey
        self.currentFingerprint = TelenokPQCrypto.keyFingerprint(initialKey)
    }

    mutating func install(_ key: Data) {
        self.currentKey = key
        self.currentFingerprint = TelenokPQCrypto.keyFingerprint(key)
    }

    /// The first message under the current key reaches the peer.
    mutating func receivesMessageUnder(_ fingerprint: Int64) -> Bool {
        let (state, established) = TelenokPQMachine.didDecrypt(self.state, fingerprint: fingerprint)
        self.state = state
        return established
    }
}

private func randomKey() -> Data {
    return Data((0 ..< 256).map { _ in UInt8.random(in: 0 ... 255) })
}

/// How the responder behaves: a Telenok runs the machine, a stock client drops the payload and answers with DH.
private enum Responder {
    case telenok
    case stock
}

/// One PFS rekey `exchangeId` from `initiator` to `responder`, the payloads in the order the sequence layer delivers
/// them. Returns the initiator's resolution (`nil` when the initiator made no offer and nothing PQ happened).
@discardableResult
private func rekey(_ initiator: inout Side, _ responder: inout Side, exchangeId: Int64, responderKind: Responder = .telenok, dropAccept: Bool = false) -> TelenokPQAcceptResolution {
    let dhKey = randomKey()
    let (initiatorState, offer) = TelenokPQMachine.startExchange(initiator.state, exchangeId: exchangeId, context: initiator.context)
    initiator.state = initiatorState

    // Responder: the offer (if any), then requestKey.
    let responderFingerprint: Int64
    let responderKey: Data
    var acceptPayload: Data?
    switch responderKind {
    case .stock:
        responderKey = dhKey
        responderFingerprint = TelenokPQCrypto.keyFingerprint(dhKey)
    case .telenok:
        if let offer {
            responder.state = TelenokPQMachine.receive(responder.state, payload: offer, context: responder.context)
        }
        let (state, response) = TelenokPQMachine.respond(responder.state, exchangeId: exchangeId, context: responder.context)
        responder.state = state
        switch response {
        case .abort:
            initiator.state = TelenokPQMachine.abortExchange(initiator.state, exchangeId: exchangeId)
            return .reject
        case .classical:
            break
        case let .hybrid(payload):
            acceptPayload = payload
        }
        responderKey = TelenokPQMachine.responderKey(responder.state, exchangeId: exchangeId, dhKey: dhKey, context: responder.context)
        responderFingerprint = TelenokPQCrypto.keyFingerprint(responderKey)
    }

    // Initiator: the accept payload (if any), then acceptKey.
    if let acceptPayload, !dropAccept {
        initiator.state = TelenokPQMachine.receive(initiator.state, payload: acceptPayload, context: initiator.context)
    }
    let (state, resolution) = TelenokPQMachine.resolveAccept(initiator.state, exchangeId: exchangeId, dhKey: dhKey, remoteFingerprint: responderFingerprint, context: initiator.context)
    initiator.state = state
    switch resolution {
    case let .hybrid(key, fingerprint), let .classical(key, fingerprint):
        initiator.install(key)
        // commitKey reaches the responder, which installs its accepted key.
        if responderKind == .telenok {
            responder.state = TelenokPQMachine.responderCommitted(responder.state, exchangeId: exchangeId, fingerprint: fingerprint)
        }
        responder.install(responderKey)
    case .reject:
        responder.state = TelenokPQMachine.abortExchange(responder.state, exchangeId: exchangeId)
    }
    return resolution
}

final class TelenokPQWireTests: XCTestCase {
    func testOfferAndAcceptRoundTrip() {
        let publicKey = Data(repeating: 7, count: TelenokPQMessage.publicKeyLength)
        let ciphertext = Data(repeating: 9, count: TelenokPQMessage.ciphertextLength)
        for message in [TelenokPQMessage.offer(exchangeId: -5, publicKey: publicKey), .accept(exchangeId: Int64.max, ciphertext: ciphertext)] {
            let data = message.serialize()
            XCTAssertEqual(data.prefix(6), Data("TLNKPQ".utf8))
            XCTAssertEqual(TelenokPQMessage.parse(data), message)
        }
        XCTAssertEqual(TelenokPQMessage.offer(exchangeId: 1, publicKey: publicKey).serialize().count, 18 + 1184)
        XCTAssertEqual(TelenokPQMessage.accept(exchangeId: 1, ciphertext: ciphertext).serialize().count, 18 + 1088)
    }

    func testHeaderIsLittleEndian() {
        let data = TelenokPQMessage.offer(exchangeId: 0x0102030405060708, publicKey: Data(count: 1184)).serialize()
        XCTAssertEqual([UInt8](data[6 ..< 18]), [1, 1, 8, 7, 6, 5, 4, 3, 2, 1, 0xa0, 0x04])
    }

    func testOrdinaryRandomBytesAndOtherVersionsAreIgnored() {
        XCTAssertNil(TelenokPQMessage.parse(Data((0 ..< 15).map { _ in UInt8.random(in: 0 ... 255) })))
        XCTAssertNil(TelenokPQMessage.parse(Data()))
        let valid = TelenokPQMessage.accept(exchangeId: 3, ciphertext: Data(count: 1088)).serialize()
        var otherVersion = valid
        otherVersion[6] = 2
        XCTAssertNil(TelenokPQMessage.parse(otherVersion))
        var otherKind = valid
        otherKind[7] = 3
        XCTAssertNil(TelenokPQMessage.parse(otherKind))
        XCTAssertNil(TelenokPQMessage.parse(valid.dropLast()))
        XCTAssertNil(TelenokPQMessage.parse(valid + Data([0])))
        // An accept-sized body declared as an offer.
        var wrongSize = valid
        wrongSize[7] = 1
        XCTAssertNil(TelenokPQMessage.parse(wrongSize))
    }
}

final class TelenokPQCryptoTests: XCTestCase {
    /// Cross-checked with an independent HKDF (Python hmac/hashlib) over the same inputs.
    func testHybridKeyVector() {
        let key = TelenokPQCrypto.hybridKey(dhKey: Data((0 ..< 256).map { UInt8($0) }), sharedSecret: Data(repeating: 0xAA, count: 32), chatId: 0x0102030405060708, exchangeId: -2, publicKey: Data(repeating: 1, count: 1184), ciphertext: Data(repeating: 2, count: 1088))
        XCTAssertEqual(key.count, 256)
        XCTAssertEqual(hex(key.prefix(32)), "6befb5399535440b6871b0743aabc296f2adeacfda780dc666c8ecb2e8753815")
        XCTAssertEqual(hex(key.suffix(32)), "3e536b0a2ec1aea0a6c1f9be7c7769ff987931c776f601f3ff34efb494598ccf")
        XCTAssertEqual(TelenokPQCrypto.keyFingerprint(key), 8892986552021672556)
    }

    func testFingerprintMatchesTelegram() {
        XCTAssertEqual(TelenokPQCrypto.keyFingerprint(Data((0 ..< 256).map { UInt8($0) })), -3972359982579920590)
    }

    func testEveryInputChangesTheKey() {
        let dh = randomKey()
        let ss = Data(repeating: 3, count: 32)
        let pk = Data(repeating: 1, count: 1184)
        let ct = Data(repeating: 2, count: 1088)
        let base = TelenokPQCrypto.hybridKey(dhKey: dh, sharedSecret: ss, chatId: 1, exchangeId: 2, publicKey: pk, ciphertext: ct)
        XCTAssertNotEqual(base, dh)
        XCTAssertNotEqual(base, TelenokPQCrypto.hybridKey(dhKey: randomKey(), sharedSecret: ss, chatId: 1, exchangeId: 2, publicKey: pk, ciphertext: ct))
        XCTAssertNotEqual(base, TelenokPQCrypto.hybridKey(dhKey: dh, sharedSecret: Data(repeating: 4, count: 32), chatId: 1, exchangeId: 2, publicKey: pk, ciphertext: ct))
        XCTAssertNotEqual(base, TelenokPQCrypto.hybridKey(dhKey: dh, sharedSecret: ss, chatId: 9, exchangeId: 2, publicKey: pk, ciphertext: ct))
        XCTAssertNotEqual(base, TelenokPQCrypto.hybridKey(dhKey: dh, sharedSecret: ss, chatId: 1, exchangeId: 3, publicKey: pk, ciphertext: ct))
        XCTAssertNotEqual(base, TelenokPQCrypto.hybridKey(dhKey: dh, sharedSecret: ss, chatId: 1, exchangeId: 2, publicKey: Data(repeating: 5, count: 1184), ciphertext: ct))
        XCTAssertNotEqual(base, TelenokPQCrypto.hybridKey(dhKey: dh, sharedSecret: ss, chatId: 1, exchangeId: 2, publicKey: pk, ciphertext: Data(repeating: 6, count: 1088)))
    }

    func testCryptoKitMLKEM768() throws {
        guard #available(macOS 26.0, iOS 26.0, *) else {
            throw XCTSkip("ML-KEM needs macOS/iOS 26")
        }
        let kem = CryptoKitMLKEM768()
        let (privateKey, publicKey) = try kem.generate()
        XCTAssertEqual(publicKey.count, TelenokPQMessage.publicKeyLength)
        XCTAssertEqual(privateKey.count, 64)
        let (secret, ciphertext) = try kem.encapsulate(publicKey: publicKey)
        XCTAssertEqual(secret.count, 32)
        XCTAssertEqual(ciphertext.count, TelenokPQMessage.ciphertextLength)
        XCTAssertEqual(try kem.decapsulate(privateKey: privateKey, ciphertext: ciphertext), secret)
        // ML-KEM rejects implicitly: a changed ciphertext yields a different secret, not an error.
        var tampered = ciphertext
        tampered[0] ^= 1
        XCTAssertNotEqual(try kem.decapsulate(privateKey: privateKey, ciphertext: tampered), secret)
    }

    func testSystemKEMIsAvailableOnThisHost() {
        if #available(macOS 26.0, iOS 26.0, *) {
            XCTAssertNotNil(TelenokPQCrypto.systemKEM())
        } else {
            XCTAssertNil(TelenokPQCrypto.systemKEM())
        }
    }
}

final class TelenokPQStateTests: XCTestCase {
    func testStorageRoundTrip() {
        var state = TelenokPQState()
        XCTAssertEqual(TelenokPQState(serialized: state.serialize()), state)
        state.status = .probing
        state.visualizationFromHybrid = true
        state.offer = TelenokPQState.Offer(exchangeId: -1, privateKey: Data(repeating: 1, count: 64), publicKey: Data(repeating: 2, count: 1184), createdAt: 77)
        state.receivedOffer = TelenokPQState.Received(exchangeId: 5, data: Data(repeating: 3, count: 1184))
        state.receivedAccept = TelenokPQState.Received(exchangeId: -1, data: Data(repeating: 4, count: 1088))
        state.responder = TelenokPQState.Responder(exchangeId: 5, sharedSecret: Data(repeating: 5, count: 32), publicKey: Data(repeating: 6, count: 1184), ciphertext: Data(repeating: 7, count: 1088))
        state.hybridFingerprints = [1, -2, Int64.min]
        let data = state.serialize()
        XCTAssertEqual(TelenokPQState(serialized: data), state)
        XCTAssertNil(TelenokPQState(serialized: data.dropLast()))
        XCTAssertNil(TelenokPQState(serialized: data + Data([0])))
        XCTAssertNil(TelenokPQState(serialized: Data([9]) + data.dropFirst()))
    }

    func testKeepsTheNewestHybridFingerprints() {
        var state = TelenokPQState()
        for fingerprint in 0 ..< 20 {
            state.addHybridFingerprint(Int64(fingerprint))
        }
        state.addHybridFingerprint(19)
        XCTAssertEqual(state.hybridFingerprints, Array(12 ..< 20).map(Int64.init))
    }
}

final class TelenokPQMachineTests: XCTestCase {
    private func telenokPair(kemA: TelenokKEM? = FakeKEM(), kemB: TelenokKEM? = FakeKEM()) -> (Side, Side) {
        let initial = randomKey()
        return (Side(kem: kemA, creator: true, initialKey: initial), Side(kem: kemB, creator: false, initialKey: initial))
    }

    /// The first exchange, then the confirming message each way (the responder's noop after commit, the creator's
    /// noop after it).
    private func establish(_ a: inout Side, _ b: inout Side) {
        XCTAssertTrue(TelenokPQMachine.wantsProbe(a.state, context: a.context))
        guard case .hybrid = rekey(&a, &b, exchangeId: 100) else {
            return XCTFail("first exchange is not hybrid")
        }
        XCTAssertEqual(a.currentKey, b.currentKey)
        XCTAssertFalse(TelenokPQMachine.showsBadge(a.state, currentKeyFingerprint: a.currentFingerprint))
        XCTAssertTrue(a.receivesMessageUnder(b.currentFingerprint))
        XCTAssertTrue(b.receivesMessageUnder(a.currentFingerprint))
    }

    func testNormalPathEstablishesTheSameHybridKeyAndBadgeOnBothSides() {
        var (a, b) = telenokPair()
        let classical = a.currentKey
        establish(&a, &b)
        XCTAssertNotEqual(a.currentKey, classical)
        XCTAssertEqual(a.state.status, .established)
        XCTAssertEqual(b.state.status, .established)
        XCTAssertTrue(TelenokPQMachine.showsBadge(a.state, currentKeyFingerprint: a.currentFingerprint))
        XCTAssertTrue(TelenokPQMachine.showsBadge(b.state, currentKeyFingerprint: b.currentFingerprint))
        XCTAssertNil(a.state.offer)
        XCTAssertNil(b.state.responder)
        // A message under the old classical key does not establish anything.
        XCTAssertFalse(TelenokPQMachine.didDecrypt(TelenokPQState(), fingerprint: TelenokPQCrypto.keyFingerprint(classical)).becameEstablished)
    }

    func testRealMLKEMEndToEnd() throws {
        guard #available(macOS 26.0, iOS 26.0, *) else {
            throw XCTSkip("ML-KEM needs macOS/iOS 26")
        }
        var (a, b) = telenokPair(kemA: CryptoKitMLKEM768(), kemB: CryptoKitMLKEM768())
        establish(&a, &b)
        XCTAssertEqual(a.currentKey, b.currentKey)
        XCTAssertTrue(TelenokPQMachine.showsBadge(b.state, currentKeyFingerprint: b.currentFingerprint))
    }

    func testStockPeerGetsOneOfferThenNothing() {
        var (a, b) = telenokPair()
        let resolution = rekey(&a, &b, exchangeId: 1, responderKind: .stock)
        guard case .classical = resolution else {
            return XCTFail("a stock answer must be taken classically, got \(resolution)")
        }
        XCTAssertEqual(a.currentKey, b.currentKey)
        XCTAssertEqual(a.state.status, .declined)
        XCTAssertFalse(TelenokPQMachine.wantsProbe(a.state, context: a.context))
        XCTAssertNil(TelenokPQMachine.startExchange(a.state, exchangeId: 2, context: a.context).offerPayload)
        XCTAssertFalse(TelenokPQMachine.showsBadge(a.state, currentKeyFingerprint: a.currentFingerprint))
    }

    /// Every new chat the creator makes offers, whoever the peer is: nothing asks a server who runs Telenok, and a
    /// stock client ignores the offer (`testStockPeerGetsOneOfferThenNothing`).
    func testCreatorOffersInEveryNewChat() {
        for _ in 0 ..< 3 {
            let (a, _) = telenokPair()
            XCTAssertEqual(a.state.status, .none)
            XCTAssertTrue(TelenokPQMachine.wantsProbe(a.state, context: a.context))
            let (state, offer) = TelenokPQMachine.startExchange(a.state, exchangeId: 1, context: a.context)
            XCTAssertNotNil(offer.flatMap(TelenokPQMessage.parse))
            XCTAssertEqual(state.status, .probing)
            // The offer is out: no second probe while it is pending.
            XCTAssertFalse(TelenokPQMachine.wantsProbe(state, context: a.context))
        }
    }

    func testBelowIOS26StaysClassical() {
        // We cannot do ML-KEM: no offer at all.
        var (a, b) = telenokPair(kemA: nil)
        XCTAssertFalse(TelenokPQMachine.wantsProbe(a.state, context: a.context))
        XCTAssertNil(TelenokPQMachine.startExchange(a.state, exchangeId: 1, context: a.context).offerPayload)
        // The peer cannot: it ignores the offer, answers classically, and the chat is declined.
        var (c, d) = telenokPair(kemB: nil)
        guard case .classical = rekey(&c, &d, exchangeId: 2) else {
            return XCTFail("expected a classical answer")
        }
        XCTAssertEqual(c.state.status, .declined)
        XCTAssertNil(d.state.receivedOffer)
        XCTAssertNil(d.state.responder)
        _ = rekey(&a, &b, exchangeId: 3)
        XCTAssertEqual(a.currentKey, b.currentKey)
    }

    func testOnlyTheCreatorProbes() {
        let (_, b) = telenokPair()
        XCTAssertFalse(TelenokPQMachine.wantsProbe(b.state, context: b.context))
        XCTAssertNil(TelenokPQMachine.startExchange(b.state, exchangeId: 1, context: b.context).offerPayload)
    }

    func testLostAcceptPayloadRejectsTheExchangeAndKeepsTheOldKey() {
        var (a, b) = telenokPair()
        let before = a.currentKey
        XCTAssertEqual(rekey(&a, &b, exchangeId: 1, dropAccept: true), .reject)
        XCTAssertEqual(a.currentKey, before)
        XCTAssertEqual(b.currentKey, before)
        XCTAssertNil(a.state.offer)
        XCTAssertNil(b.state.responder)
        // The creator may try again.
        XCTAssertEqual(a.state.status, .none)
        XCTAssertTrue(TelenokPQMachine.wantsProbe(a.state, context: a.context))
        guard case .hybrid = rekey(&a, &b, exchangeId: 2) else {
            return XCTFail("the retry is not hybrid")
        }
    }

    func testTamperedCiphertextIsRejected() throws {
        guard #available(macOS 26.0, iOS 26.0, *) else {
            throw XCTSkip("ML-KEM needs macOS/iOS 26")
        }
        var (a, b) = telenokPair(kemA: CryptoKitMLKEM768(), kemB: CryptoKitMLKEM768())
        let dhKey = randomKey()
        let (stateA, offer) = TelenokPQMachine.startExchange(a.state, exchangeId: 1, context: a.context)
        a.state = stateA
        b.state = TelenokPQMachine.receive(b.state, payload: offer!, context: b.context)
        let (stateB, response) = TelenokPQMachine.respond(b.state, exchangeId: 1, context: b.context)
        b.state = stateB
        guard case var .hybrid(payload) = response else {
            return XCTFail("expected a hybrid response")
        }
        let fingerprint = TelenokPQCrypto.keyFingerprint(TelenokPQMachine.responderKey(b.state, exchangeId: 1, dhKey: dhKey, context: b.context))
        payload[payload.count - 1] ^= 0xff
        a.state = TelenokPQMachine.receive(a.state, payload: payload, context: a.context)
        XCTAssertEqual(TelenokPQMachine.resolveAccept(a.state, exchangeId: 1, dhKey: dhKey, remoteFingerprint: fingerprint, context: a.context).1, .reject)
    }

    func testDuplicatesAndResendsAreIdempotent() {
        var (a, b) = telenokPair()
        let dhKey = randomKey()
        let (stateA, offer) = TelenokPQMachine.startExchange(a.state, exchangeId: 7, context: a.context)
        a.state = stateA
        b.state = TelenokPQMachine.receive(b.state, payload: offer!, context: b.context)
        let onceB = b.state
        b.state = TelenokPQMachine.receive(b.state, payload: offer!, context: b.context)
        XCTAssertEqual(b.state, onceB)
        let (stateB, response) = TelenokPQMachine.respond(b.state, exchangeId: 7, context: b.context)
        b.state = stateB
        guard case let .hybrid(payload) = response else {
            return XCTFail("expected a hybrid response")
        }
        // acceptKey is rebuilt on a resend: the same key each time.
        let key1 = TelenokPQMachine.responderKey(b.state, exchangeId: 7, dhKey: dhKey, context: b.context)
        let key2 = TelenokPQMachine.responderKey(b.state, exchangeId: 7, dhKey: dhKey, context: b.context)
        XCTAssertEqual(key1, key2)
        a.state = TelenokPQMachine.receive(a.state, payload: payload, context: a.context)
        let onceA = a.state
        a.state = TelenokPQMachine.receive(a.state, payload: payload, context: a.context)
        XCTAssertEqual(a.state, onceA)
        let (resolvedA, resolution) = TelenokPQMachine.resolveAccept(a.state, exchangeId: 7, dhKey: dhKey, remoteFingerprint: TelenokPQCrypto.keyFingerprint(key1), context: a.context)
        XCTAssertEqual(resolution, .hybrid(key: key1, fingerprint: TelenokPQCrypto.keyFingerprint(key1)))
        // A payload of a finished exchange changes nothing.
        XCTAssertEqual(TelenokPQMachine.receive(resolvedA, payload: payload, context: a.context), resolvedA)
        // A payload for an exchange we never offered is dropped.
        let foreign = TelenokPQMessage.accept(exchangeId: 99, ciphertext: Data(count: 1088)).serialize()
        XCTAssertEqual(TelenokPQMachine.receive(resolvedA, payload: foreign, context: a.context), resolvedA)
    }

    /// Both sides start a rekey at once (both past the use threshold). Telegram keeps the exchange with the smaller
    /// id: the other side aborts its own and accepts it. The hybrid follows the surviving exchange.
    func testSimultaneousStart() {
        var (a, b) = telenokPair()
        establish(&a, &b)
        let dhKey = randomKey()
        let (stateA, offerA) = TelenokPQMachine.startExchange(a.state, exchangeId: 10, context: a.context)
        a.state = stateA
        let (stateB, offerB) = TelenokPQMachine.startExchange(b.state, exchangeId: 20, context: b.context)
        b.state = stateB
        XCTAssertNotNil(offerA)
        XCTAssertNotNil(offerB)
        // A receives B's offer and requestKey(20): 20 > 10, A ignores the request (keeps its own exchange).
        a.state = TelenokPQMachine.receive(a.state, payload: offerB!, context: a.context)
        // B receives A's offer and requestKey(10): 10 < 20, B aborts 20 and accepts 10.
        b.state = TelenokPQMachine.abortExchange(b.state, exchangeId: 20)
        XCTAssertNil(b.state.offer)
        b.state = TelenokPQMachine.receive(b.state, payload: offerA!, context: b.context)
        let (respondedB, response) = TelenokPQMachine.respond(b.state, exchangeId: 10, context: b.context)
        b.state = respondedB
        guard case let .hybrid(payload) = response else {
            return XCTFail("expected a hybrid response")
        }
        let keyB = TelenokPQMachine.responderKey(b.state, exchangeId: 10, dhKey: dhKey, context: b.context)
        // A gets B's abort of 20 (nothing of A's) and then the accept of 10.
        a.state = TelenokPQMachine.abortExchange(a.state, exchangeId: 20)
        XCTAssertNil(a.state.receivedOffer)
        a.state = TelenokPQMachine.receive(a.state, payload: payload, context: a.context)
        let (resolvedA, resolution) = TelenokPQMachine.resolveAccept(a.state, exchangeId: 10, dhKey: dhKey, remoteFingerprint: TelenokPQCrypto.keyFingerprint(keyB), context: a.context)
        a.state = resolvedA
        XCTAssertEqual(resolution, .hybrid(key: keyB, fingerprint: TelenokPQCrypto.keyFingerprint(keyB)))
        b.state = TelenokPQMachine.responderCommitted(b.state, exchangeId: 10, fingerprint: TelenokPQCrypto.keyFingerprint(keyB))
        XCTAssertTrue(TelenokPQMachine.showsBadge(a.state, currentKeyFingerprint: TelenokPQCrypto.keyFingerprint(keyB)))
        XCTAssertTrue(TelenokPQMachine.showsBadge(b.state, currentKeyFingerprint: TelenokPQCrypto.keyFingerprint(keyB)))
    }

    /// Every PFS rekey of a hybrid chat is hybrid, from either side, with a fresh ML-KEM exchange; the badge stays.
    func testEveryRekeyIsHybrid() {
        var (a, b) = telenokPair()
        establish(&a, &b)
        var seen = Set<Data>([a.currentKey])
        for round in 0 ..< 6 {
            let exchangeId = Int64(1000 + round)
            let resolution = round % 2 == 0 ? rekey(&a, &b, exchangeId: exchangeId) : rekey(&b, &a, exchangeId: exchangeId)
            guard case .hybrid = resolution else {
                return XCTFail("rekey \(round) is not hybrid: \(resolution)")
            }
            XCTAssertEqual(a.currentKey, b.currentKey)
            XCTAssertFalse(seen.contains(a.currentKey))
            seen.insert(a.currentKey)
            XCTAssertTrue(TelenokPQMachine.showsBadge(a.state, currentKeyFingerprint: a.currentFingerprint))
            XCTAssertTrue(TelenokPQMachine.showsBadge(b.state, currentKeyFingerprint: b.currentFingerprint))
        }
    }

    /// A hybrid chat refuses a classical rekey either way: no downgrade.
    func testNoDowngradeAfterEstablished() {
        var (a, b) = telenokPair()
        establish(&a, &b)
        let key = a.currentKey
        // The peer requests a rekey without an offer: we abort it.
        let (_, response) = TelenokPQMachine.respond(a.state, exchangeId: 50, context: a.context)
        XCTAssertEqual(response, .abort)
        // Our rekey is answered classically: rejected, the key stays.
        let (stateA, _) = TelenokPQMachine.startExchange(a.state, exchangeId: 51, context: a.context)
        let dhKey = randomKey()
        let (afterA, resolution) = TelenokPQMachine.resolveAccept(stateA, exchangeId: 51, dhKey: dhKey, remoteFingerprint: TelenokPQCrypto.keyFingerprint(dhKey), context: a.context)
        XCTAssertEqual(resolution, .reject)
        XCTAssertEqual(afterA.status, .established)
        XCTAssertNil(afterA.offer)
        XCTAssertEqual(a.currentKey, key)
    }

    func testUnansweredOfferTimesOut() {
        var (a, b) = telenokPair()
        let (stateA, offer) = TelenokPQMachine.startExchange(a.state, exchangeId: 1, context: a.context)
        XCTAssertNotNil(offer)
        a.state = stateA
        XCTAssertEqual(TelenokPQMachine.expire(a.state, now: a.context.now + TelenokPQMachine.offerTimeout - 1).status, .probing)
        a.state = TelenokPQMachine.expire(a.state, now: a.context.now + TelenokPQMachine.offerTimeout)
        XCTAssertEqual(a.state.status, .declined)
        XCTAssertFalse(TelenokPQMachine.wantsProbe(a.state, context: a.context))
        // Declined: the chat's next rekey of ours is classical, with no new offer.
        var later = a
        later.context.now += TelenokPQMachine.offerTimeout
        let (declinedState, noOffer) = TelenokPQMachine.startExchange(later.state, exchangeId: 2, context: later.context)
        XCTAssertNil(noOffer)
        XCTAssertEqual(declinedState.status, .declined)
        // A late answer to the one offer still makes the chat hybrid (only an accept ever does).
        b.state = TelenokPQMachine.receive(b.state, payload: offer!, context: b.context)
        let (stateB, response) = TelenokPQMachine.respond(b.state, exchangeId: 1, context: b.context)
        b.state = stateB
        guard case let .hybrid(payload) = response else {
            return XCTFail("expected a hybrid response")
        }
        let dhKey = randomKey()
        let keyB = TelenokPQMachine.responderKey(b.state, exchangeId: 1, dhKey: dhKey, context: b.context)
        a.state = TelenokPQMachine.receive(a.state, payload: payload, context: a.context)
        let (resolved, resolution) = TelenokPQMachine.resolveAccept(a.state, exchangeId: 1, dhKey: dhKey, remoteFingerprint: TelenokPQCrypto.keyFingerprint(keyB), context: a.context)
        XCTAssertEqual(resolution, .hybrid(key: keyB, fingerprint: TelenokPQCrypto.keyFingerprint(keyB)))
        XCTAssertTrue(TelenokPQMachine.didDecrypt(resolved, fingerprint: TelenokPQCrypto.keyFingerprint(keyB)).becameEstablished)
    }
}

private func hex(_ data: Data) -> String {
    return data.map { String(format: "%02x", $0) }.joined()
}
