import XCTest
import TlkCircle

final class TlkAccountTests: XCTestCase {
    func testUsernameRulesAsBefore() {
        let cases: [(String, TlkUsernameProblem?)] = [
            ("annlee", nil),
            ("Ann_Lee9", nil),
            ("abcd", nil),
            ("_ann", .startsWithUnderscore),
            ("ann_", .endsWithUnderscore),
            ("an_", .tooShort),
            ("9ann", .startsWithDigit),
            ("ann lee", .invalidCharacters),
            ("аннa", .invalidCharacters),
            ("abc", .tooShort),
            ("", .tooShort),
            (String(repeating: "a", count: 32), nil),
            (String(repeating: "a", count: 33), .tooLong),
        ]
        for (value, problem) in cases {
            XCTAssertEqual(TlkUsernameRule.check(value), problem, value)
        }
        XCTAssertNil(TlkUsernameRule.check("", allowEmpty: true))
        XCTAssertEqual(TlkUsernameRule.check("abc", allowEmpty: true), .tooShort)
    }

    func testCheckUsername() async throws {
        let server = TlkCircleFakeServer()
        let me = await server.me
        let editor = TlkAccountEditor(transport: server, profile: TlkOwnProfile(user: me))
        let invalid = try await editor.checkUsername("9abc")
        XCTAssertEqual(invalid, .invalid(.startsWithDigit))
        let current = try await editor.checkUsername("AnnLee")
        XCTAssertEqual(current, .available)
        var calls = await server.recorded()
        XCTAssertEqual(calls, [])

        let free = try await editor.checkUsername("freename")
        XCTAssertEqual(free, .available)
        let taken = try await editor.checkUsername("taken1")
        XCTAssertEqual(taken, .taken)
        let fragment = try await editor.checkUsername("fragment")
        XCTAssertEqual(fragment, .purchasable)
        calls = await server.recorded()
        XCTAssertEqual(calls, [.checkUsername("freename"), .checkUsername("taken1"), .checkUsername("fragment")])
    }

    func testSetUsername() async throws {
        let server = TlkCircleFakeServer()
        let me = await server.me
        let editor = TlkAccountEditor(transport: server, profile: TlkOwnProfile(user: me))
        do {
            try await editor.setUsername("_x")
            XCTFail("an invalid username was sent")
        } catch let error as TlkUsernameRefused {
            XCTAssertEqual(error.problem, .startsWithUnderscore)
        }
        // The same name again is not an error.
        var profile = try await editor.setUsername("annlee")
        XCTAssertEqual(profile.user.username, "annlee")
        profile = try await editor.setUsername("newname")
        XCTAssertEqual(profile.user.username, "newname")
        do {
            try await editor.setUsername("taken1")
            XCTFail("a taken username was accepted")
        } catch let error as TlkCircleServerError {
            XCTAssertEqual(TlkCircleFailure(error), .usernameTaken)
        }
        profile = try await editor.setUsername("")
        XCTAssertNil(profile.user.username)
        let calls = await server.recorded()
        XCTAssertEqual(calls, [.updateUsername("annlee"), .updateUsername("newname"), .updateUsername("taken1"), .updateUsername("")])
    }

    func testNameAndBio() async throws {
        let server = TlkCircleFakeServer()
        let me = await server.me
        let editor = TlkAccountEditor(transport: server, profile: TlkOwnProfile(user: me))
        do {
            try await editor.setName(first: "  ", last: "X")
            XCTFail("an empty first name was sent")
        } catch let error as TlkProfileProblem {
            XCTAssertEqual(error, .emptyFirstName)
        }
        // Unchanged after trimming: no call.
        try await editor.setName(first: " Ann ", last: "Lee\n")
        var calls = await server.recorded()
        XCTAssertEqual(calls, [])

        let renamed = try await editor.setName(first: " Anna", last: "")
        XCTAssertEqual(renamed.user.firstName, "Anna")
        XCTAssertEqual(renamed.user.lastName, "")
        XCTAssertThrowsError(try TlkAccountEditor.cleanName(first: String(repeating: "a", count: 65), last: ""))

        do {
            try await editor.setAbout(String(repeating: "b", count: 71))
            XCTFail("a long bio was sent")
        } catch let error as TlkProfileProblem {
            XCTAssertEqual(error, .aboutTooLong(limit: 70))
        }
        let withBio = try await editor.setAbout(" Hello ", limit: TlkProfileLimits.aboutLengthPremium)
        XCTAssertEqual(withBio.about, "Hello")
        calls = await server.recorded()
        XCTAssertEqual(calls, [
            .updateProfile(firstName: "Anna", lastName: "", about: nil),
            .updateProfile(firstName: nil, lastName: nil, about: "Hello"),
        ])
    }

    func testBlockList() async throws {
        let server = TlkCircleFakeServer()
        await server.setBlocked((1 ... 120).map { TlkCircleUser(id: Int64($0)) })
        let list = TlkBlockList(transport: server)
        var current = try await list.loadMore()
        XCTAssertEqual(current.users.count, 50)
        XCTAssertEqual(current.total, 120)
        XCTAssertTrue(current.canLoadMore)
        _ = try await list.loadMore()
        current = try await list.loadMore()
        XCTAssertEqual(current.users.map(\.id), (1 ... 120).map { Int64($0) })
        XCTAssertFalse(current.canLoadMore)
        await server.clearCalls()
        _ = try await list.loadMore()
        let noCalls = await server.recorded()
        XCTAssertEqual(noCalls, [])

        try await list.block(TlkCircleUser(id: 500, firstName: "Spam"))
        current = await list.current
        XCTAssertEqual(current.users.first?.id, 500)
        XCTAssertEqual(current.total, 121)
        // Blocking someone already there moves them up without counting twice.
        try await list.block(TlkCircleUser(id: 60))
        current = await list.current
        XCTAssertEqual(current.users.prefix(2).map(\.id), [60, 500])
        XCTAssertEqual(current.total, 121)
        try await list.unblock(500)
        current = await list.current
        XCTAssertEqual(current.total, 120)
        XCTAssertFalse(current.users.contains { $0.id == 500 })

        await server.setFailBlock(true)
        do {
            try await list.block(TlkCircleUser(id: 777))
            XCTFail("the block should fail")
        } catch is TlkCircleServerError {
        }
        let after = await list.current
        XCTAssertEqual(after, current)
    }

    func testPagesThatOverlapAreNotDuplicated() {
        var list = TlkBlockedList()
        list.append(page: [TlkCircleUser(id: 1), TlkCircleUser(id: 2)], total: 3)
        list.append(page: [TlkCircleUser(id: 2), TlkCircleUser(id: 3)], total: 3)
        XCTAssertEqual(list.users.map(\.id), [1, 2, 3])
        XCTAssertFalse(list.canLoadMore)
    }

    func testTheSettingsRootSummary() {
        let profile = TlkOwnProfile(user: TlkCircleUser(id: 1, firstName: "A", username: "abcd", hasPhoto: true))
        let summary = TlkCircleSummary.make(profile: profile, consent: .granted, access: .denied, warningDismissed: false, otherSessions: 3)
        XCTAssertEqual(summary, TlkCircleSummary(hasPhoto: true, hasUsername: true, contactsWarning: true, otherSessionsCount: 3))
        let bare = TlkCircleSummary.make(profile: TlkOwnProfile(user: TlkCircleUser(id: 1, username: "")), consent: .declined, access: .denied, warningDismissed: false, otherSessions: nil)
        XCTAssertEqual(bare, TlkCircleSummary(hasPhoto: false, hasUsername: false, contactsWarning: false, otherSessionsCount: nil))
    }

    func testErrorsMeanWhatTheySay() {
        XCTAssertEqual(TlkCircleFailure(TlkCircleServerError(code: 420, message: "FLOOD_WAIT_42")), .floodWait(seconds: 42))
        XCTAssertEqual(TlkCircleFailure(TlkCircleServerError(code: 400, message: "USERNAME_OCCUPIED")), .usernameTaken)
        XCTAssertEqual(TlkCircleFailure(TlkCircleServerError(code: 400, message: "USERNAME_NOT_MODIFIED")), .usernameUnchanged)
        XCTAssertEqual(TlkCircleFailure(TlkCircleServerError(code: 400, message: "ABOUT_TOO_LONG")), .aboutTooLong)
        XCTAssertEqual(TlkCircleFailure(TlkCircleServerError(code: 401, message: "SESSION_REVOKED")), .signedOut)
    }

    func testTheSwitch() {
        XCTAssertFalse(TlkCircleSwitch.isOnInBuild)
        XCTAssertFalse(TlkCircleSwitch.isOn(environment: [:], stored: nil))
        XCTAssertTrue(TlkCircleSwitch.isOn(environment: [:], stored: true))
        XCTAssertTrue(TlkCircleSwitch.isOn(environment: ["TLK_CIRCLE": "1"], stored: false))
        XCTAssertFalse(TlkCircleSwitch.isOn(environment: ["TLK_CIRCLE": "0"], stored: true))
    }
}
