import XCTest
import TlkAccess

private func hex(_ text: String) -> Data {
    var out = [UInt8]()
    var iterator = text.makeIterator()
    while let high = iterator.next(), let low = iterator.next() {
        out.append(UInt8(String([high, low]), radix: 16)!)
    }
    return Data(out)
}

private func json(_ object: [String: Any]) -> Data {
    return try! JSONSerialization.data(withJSONObject: object, options: [.sortedKeys])
}

/// The push key, the payload cipher (an independent vector), the payload's meaning (the old extension's rules) and
/// the keyring the extension reads.
final class TlkPushTests: XCTestCase {
    /// secret[i] = 7·i + 3; the payload was made by Python (hashlib + OpenSSL AES blocks in IGE, checked on
    /// OpenSSL's own IGE vector) from {"loc-key":"READ_HISTORY","from_id":"777","max_id":"42"} with 20 padding bytes
    /// A0…B3.
    let vectorKey = TlkPushKey(secret: Data((0 ..< 256).map { UInt8(truncatingIfNeeded: $0 * 7 + 3) }))!
    let vectorPayload = hex("9ed6e6ef196cc931eb9beb30daebf8eddcc257189a3dea2af68758493d58d7ba74dc6ecac87f9274fe80ff0093be8b2817600fefada3deff689b16063c3bacf86cf6226bfedb36388138f35e0aa09c2885bda4b6d3fecf78af3fe4ae31a4ffb48a56eb7513bc10ba")
    let vectorJSON = Data(#"{"loc-key":"READ_HISTORY","from_id":"777","max_id":"42"}"#.utf8)

    func testKeyIDIsTheLowHalfOfSHA1() {
        XCTAssertEqual(self.vectorKey.id, hex("9ed6e6ef196cc931"))
        XCTAssertNil(TlkPushKey(secret: Data(count: 255)))
        XCTAssertEqual(TlkPushKey.generate().secret.count, 256)
        XCTAssertNotEqual(TlkPushKey.generate(), TlkPushKey.generate())
    }

    func testOpensTheIndependentVector() {
        XCTAssertEqual(TlkPushCipher.keyID(of: self.vectorPayload), self.vectorKey.id)
        XCTAssertEqual(TlkPushCipher.open(self.vectorPayload, with: self.vectorKey), self.vectorJSON)
        // Sealing with the same padding gives the same bytes.
        let padding = Data((0 ..< 20).map { UInt8(0xA0 + $0) })
        XCTAssertEqual(TlkPushCipher.seal(self.vectorJSON, with: self.vectorKey, padding: padding), self.vectorPayload)
    }

    func testRefusesOtherKeysAndDamagedBytes() {
        XCTAssertNil(TlkPushCipher.open(self.vectorPayload, with: TlkPushKey.generate()))
        var flipped = self.vectorPayload
        flipped[40] ^= 1
        XCTAssertNil(TlkPushCipher.open(flipped, with: self.vectorKey))
        var badMsgKey = self.vectorPayload
        badMsgKey[10] ^= 1
        XCTAssertNil(TlkPushCipher.open(badMsgKey, with: self.vectorKey))
        XCTAssertNil(TlkPushCipher.open(self.vectorPayload.prefix(30), with: self.vectorKey))
        XCTAssertNil(TlkPushCipher.open(self.vectorPayload.dropLast(1), with: self.vectorKey))
        XCTAssertNil(TlkPushCipher.keyID(of: Data([1, 2, 3])))
    }

    func testSealOpenRoundTripWithRandomPadding() {
        let key = TlkPushKey.generate()
        for length in [0, 1, 11, 12, 16, 100, 3000] {
            let body = Data((0 ..< length).map { UInt8(truncatingIfNeeded: $0) })
            XCTAssertEqual(TlkPushCipher.open(TlkPushCipher.seal(body, with: key), with: key), body, "length \(length)")
        }
    }

    func testPayloadFromUserInfo() {
        let userInfo: [AnyHashable: Any] = ["p": "-__-", "aps": ["mutable-content": 1]]
        XCTAssertEqual(TlkPushCipher.payload(userInfo: userInfo), Data([0xfb, 0xff, 0xfe]))
        XCTAssertNil(TlkPushCipher.payload(userInfo: ["aps": [:] as [String: Any]]))
    }

    // MARK: Meaning

    func testMessage() {
        let push = TlkPush.parse(json([
            "aps": ["alert": ["title": "Анна", "subtitle": "в группе", "body": "Привет"], "category": "r", "thread-id": "-100"],
            "chat_id": "100",
            "msg_id": "5",
            "silent": "1",
            "attachb64": "AQID",
        ]))
        guard case let .message(message)? = push else {
            return XCTFail("\(String(describing: push))")
        }
        XCTAssertEqual(message.peer, .group(100))
        XCTAssertEqual(message.messageID, 5)
        XCTAssertEqual(message.title, "Анна")
        XCTAssertEqual(message.subtitle, "в группе")
        XCTAssertEqual(message.body, "Привет")
        XCTAssertEqual(message.threadID, "-100")
        XCTAssertTrue(message.isSilent)
        XCTAssertFalse(message.isReaction)
        XCTAssertEqual(message.category, "r")
        XCTAssertEqual(message.presentationCategory, "gr")
        XCTAssertEqual(message.attachment, Data([1, 2, 3]))
        XCTAssertEqual(message.displayTitle, "Анна")
    }

    func testMessageVariants() {
        // A plain-string alert, a user, a topic title, a reaction.
        guard case let .message(plain)? = TlkPush.parse(json(["aps": ["alert": "Текст", "category": "m"], "from_id": "7"])) else {
            return XCTFail()
        }
        XCTAssertEqual(plain.peer, .user(7))
        XCTAssertEqual(plain.body, "Текст")
        XCTAssertEqual(plain.presentationCategory, "m")
        XCTAssertFalse(plain.isSilent)

        guard case let .message(topic)? = TlkPush.parse(json(["aps": ["alert": ["title": "Чат", "body": "x"]], "channel_id": "9", "topic_title": "Тема"])) else {
            return XCTFail()
        }
        XCTAssertEqual(topic.peer, .channel(9))
        XCTAssertEqual(topic.displayTitle, "Тема (Чат)")
        XCTAssertNil(topic.presentationCategory)

        guard case let .message(reaction)? = TlkPush.parse(json(["aps": ["alert": ["body": "👍"], "category": "r"], "chat_id": "3", "react_emoji": "👍", "msg_id": "8"])) else {
            return XCTFail()
        }
        XCTAssertTrue(reaction.isReaction)
        XCTAssertEqual(reaction.presentationCategory, "t")

        guard case let .message(story)? = TlkPush.parse(json(["aps": ["alert": ["body": "story"], "category": "str"], "from_id": "4", "story_id": "12"])) else {
            return XCTFail()
        }
        XCTAssertTrue(story.isReaction)
        XCTAssertEqual(story.storyID, 12)
        XCTAssertEqual(story.presentationCategory, "str")

        XCTAssertEqual(TlkPush.parse(json(["aps": ["badge": 1], "from_id": "4"])), .ignored(locKey: nil))
        XCTAssertEqual(TlkPush.parse(json(["aps": ["alert": "no peer"]])), .ignored(locKey: nil))
        XCTAssertNil(TlkPush.parse(Data("[1]".utf8)))
        XCTAssertNil(TlkPush.parse(Data("not json".utf8)))
    }

    func testServicePushes() {
        XCTAssertEqual(TlkPush.parse(self.vectorJSON), .readHistory(.user(777), upTo: 42))
        XCTAssertEqual(TlkPush.parse(json(["loc-key": "SESSION_REVOKE"])), .sessionRevoked)
        XCTAssertEqual(TlkPush.parse(json(["loc-key": "MESSAGE_MUTED", "channel_id": "5"])), .muted(.channel(5)))
        XCTAssertEqual(TlkPush.parse(json(["loc-key": "MESSAGE_DELETED", "from_id": "5", "msg_id": "9"])), .deleted(.user(5), messages: [9]))
        XCTAssertEqual(TlkPush.parse(json(["loc-key": "MESSAGE_DELETED", "chat_id": "5", "messages": "1,2,x,3"])), .deleted(.group(5), messages: [1, 2, 3]))
        XCTAssertEqual(TlkPush.parse(json(["loc-key": "READ_REACTION", "from_id": "5", "messages": "4,5"])), .readReactions(.user(5), messages: [4, 5]))
        XCTAssertEqual(TlkPush.parse(json(["loc-key": "READ_STORIES", "from_id": "5", "max_id": "11"])), .readStories(.user(5), upTo: 11))
        XCTAssertEqual(TlkPush.parse(json(["loc-key": "READ_HISTORY", "from_id": "5"])), .ignored(locKey: "READ_HISTORY"))
        XCTAssertEqual(TlkPush.parse(json(["loc-key": "MESSAGE_TEXT", "from_id": "5", "aps": ["alert": "x"]])), .ignored(locKey: "MESSAGE_TEXT"))
        XCTAssertEqual(TlkPush.parse(json(["loc-key": "MESSAGE_MUTED", "encryption_id": "6"])), .muted(.secretChat(6)))
    }

    func testCalls() {
        let call = TlkPush.parse(json(["loc-key": "PHONE_CALL_REQUEST", "from_id": "42", "call_id": "100", "call_ah": "-5", "updates": "AQID"]))
        guard case let .call(value)? = call else {
            return XCTFail("\(String(describing: call))")
        }
        XCTAssertEqual(value.id, 100)
        XCTAssertEqual(value.accessHash, -5)
        XCTAssertEqual(value.from, .user(42))
        XCTAssertEqual(value.updatesData, Data([1, 2, 3]))

        let group = TlkPush.parse(json(["loc-key": "CONF_VIDEOCALL_REQUEST", "from_id": "42", "call_id": "100", "msg_id": "7", "call_conference_from": "Аня", "call_participants_cnt": "3"]))
        XCTAssertEqual(group, .groupCall(TlkPushGroupCall(id: 100, from: .user(42), fromTitle: "Аня", memberCount: 3, isVideo: true, messageID: 7)))
        // Without the title the old extension did nothing with it either.
        XCTAssertEqual(TlkPush.parse(json(["loc-key": "CONF_CALL_REQUEST", "from_id": "42", "call_id": "100", "msg_id": "7"])), .ignored(locKey: "CONF_CALL_REQUEST"))
    }

    // MARK: Keyring

    func testKeyringFindsTheAccountAndForgetsIt() throws {
        let keyring = TlkPushKeyring(vault: TlkMemoryVault())
        let other = TlkPushKey.generate()
        XCTAssertTrue(try keyring.store(other, account: 1))
        XCTAssertTrue(try keyring.store(self.vectorKey, account: 2))
        XCTAssertFalse(try keyring.store(self.vectorKey, account: 2))

        let receipt = try keyring.receive(self.vectorPayload)
        XCTAssertEqual(receipt?.account, 2)
        XCTAssertEqual(receipt?.push, .readHistory(.user(777), upTo: 42))
        XCTAssertEqual(receipt?.json, self.vectorJSON)

        // A new key for the account replaces the old one.
        XCTAssertTrue(try keyring.store(TlkPushKey.generate(), account: 2))
        XCTAssertNil(try keyring.receive(self.vectorPayload))
        XCTAssertEqual(try keyring.entries().count, 2)

        try keyring.forget(account: 2)
        XCTAssertEqual(try keyring.entries().map(\.account), [1])
        XCTAssertNil(try keyring.receive(Data([1, 2])))
    }

    func testFileVaultSurvivesReopening() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent("tlk-access-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        try TlkPushKeyring(vault: TlkFileVault(directory: directory)).store(self.vectorKey, account: 9)
        let reopened = TlkPushKeyring(vault: TlkFileVault(directory: directory))
        XCTAssertEqual(try reopened.receive(self.vectorPayload)?.account, 9)

        let vault = TlkFileVault(directory: directory)
        XCTAssertThrowsError(try vault.write(Data(), as: "../escape"))
        XCTAssertThrowsError(try vault.read(".hidden"))
        try vault.write(Data("{".utf8), as: "push-keys.json")
        XCTAssertThrowsError(try reopened.entries())
        try vault.remove("push-keys.json")
        XCTAssertEqual(try reopened.entries(), [])
    }
}
