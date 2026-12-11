import XCTest
import TlkCircle

final class TlkPrivacyTests: XCTestCase {
    func testReadingRulesAsTheOldCoreDid() {
        // Everybody, except some users and a group's members.
        let everybody = TlkVisibility(rules: [.disallowUsers([7, 3]), .disallowChats([40]), .allowAll])
        XCTAssertEqual(everybody.audience, .everybody)
        XCTAssertEqual(everybody.neverShare, [.user(3), .user(7), .chat(40)])
        XCTAssertEqual(everybody.alwaysShare, [])

        // Contacts, both lists, Premium and bots.
        let contacts = TlkVisibility(rules: [.allowUsers([5]), .disallowUsers([6]), .allowContacts, .allowPremium, .allowBots])
        XCTAssertEqual(contacts.audience, .contacts)
        XCTAssertEqual(contacts.alwaysShare, [.user(5)])
        XCTAssertEqual(contacts.neverShare, [.user(6)])
        XCTAssertTrue(contacts.premium)
        XCTAssertTrue(contacts.bots)
        XCTAssertFalse(contacts.closeFriends)

        // Nobody with close friends; «never» is meaningless there and dropped.
        let nobody = TlkVisibility(rules: [.allowUsers([9]), .disallowUsers([8]), .disallowAll, .allowCloseFriends])
        XCTAssertEqual(nobody.audience, .nobody)
        XCTAssertEqual(nobody.alwaysShare, [.user(9)])
        XCTAssertEqual(nobody.neverShare, [])
        XCTAssertTrue(nobody.closeFriends)

        // No base rule at all reads as «nobody»; the last base rule wins.
        XCTAssertEqual(TlkVisibility(rules: []).audience, .nobody)
        XCTAssertEqual(TlkVisibility(rules: [.allowContacts, .allowAll]).audience, .everybody)
        XCTAssertEqual(TlkVisibility(rules: [.allowAll, .allowContacts]).audience, .contacts)
        // «Disallow bots» is the default, not a change.
        XCTAssertFalse(TlkVisibility(rules: [.allowContacts, .disallowBots]).bots)
    }

    func testEverybodyDropsWhatItCannotHold() {
        let visibility = TlkVisibility(rules: [.allowUsers([1]), .allowAll, .allowPremium, .allowBots, .allowCloseFriends])
        XCTAssertEqual(visibility, TlkVisibility(audience: .everybody))
    }

    func testWritingRulesInTheOldOrder() {
        let nobody = TlkVisibility(audience: .nobody, alwaysShare: [.chat(20), .user(3), .user(1)], closeFriends: true, premium: true, bots: true)
        XCTAssertEqual(nobody.rules, [.allowUsers([1, 3]), .allowChats([20]), .disallowAll, .allowCloseFriends, .allowPremium, .allowBots])

        let contacts = TlkVisibility(audience: .contacts, alwaysShare: [.user(2)], neverShare: [.user(4), .chat(30)], premium: true)
        XCTAssertEqual(contacts.rules, [.allowUsers([2]), .disallowUsers([4]), .disallowChats([30]), .allowContacts, .allowPremium])

        let everybody = TlkVisibility(audience: .everybody, neverShare: [.chat(50), .user(5)])
        XCTAssertEqual(everybody.rules, [.disallowUsers([5]), .disallowChats([50]), .allowAll])

        XCTAssertEqual(TlkVisibility(audience: .everybody).rules, [.allowAll])
        XCTAssertEqual(TlkVisibility(audience: .nobody).rules, [.disallowAll])
        XCTAssertEqual(TlkVisibility(audience: .contacts).rules, [.allowContacts])
    }

    func testEveryCombinationSurvivesTheRoundTrip() {
        let lists: [Set<TlkPrivacyMember>] = [[], [.user(1)], [.chat(2)], [.user(3), .chat(4), .user(-5)]]
        for audience in TlkAudience.allCases {
            for always in lists {
                for never in lists {
                    for flags in 0 ..< 8 {
                        var visibility = TlkVisibility(audience: audience)
                        visibility.setAlwaysShare(always)
                        visibility.setNeverShare(never.subtracting(always))
                        visibility.setCloseFriends(flags & 1 != 0)
                        visibility.setPremium(flags & 2 != 0)
                        visibility.setBots(flags & 4 != 0)
                        XCTAssertEqual(TlkVisibility(rules: visibility.rules), visibility, "\(visibility)")
                    }
                }
            }
        }
    }

    func testAMemberIsNeverInBothLists() {
        var visibility = TlkVisibility(audience: .contacts, neverShare: [.user(1), .user(2)])
        visibility.setAlwaysShare([.user(1)])
        XCTAssertEqual(visibility.alwaysShare, [.user(1)])
        XCTAssertEqual(visibility.neverShare, [.user(2)])
        visibility.setNeverShare([.user(1)])
        XCTAssertEqual(visibility.alwaysShare, [])
        XCTAssertEqual(visibility.neverShare, [.user(1)])

        // Switching the base keeps what the new base can hold.
        visibility.setAudience(.everybody)
        XCTAssertEqual(visibility.neverShare, [.user(1)])
        visibility.setAudience(.nobody)
        XCTAssertEqual(visibility.neverShare, [])
    }

    func testPhoneDiscovery() {
        XCTAssertTrue(TlkPrivacyOverview.phoneDiscovery(rules: [.allowAll]))
        XCTAssertFalse(TlkPrivacyOverview.phoneDiscovery(rules: [.allowContacts]))
        XCTAssertFalse(TlkPrivacyOverview.phoneDiscovery(rules: []))
        XCTAssertEqual(TlkPrivacyOverview.phoneDiscoveryRules(true), [.allowAll])
        XCTAssertEqual(TlkPrivacyOverview.phoneDiscoveryRules(false), [.allowContacts])
        XCTAssertFalse(TlkPrivacyKey.visibilityKeys.contains(.phoneDiscovery))
        XCTAssertEqual(TlkPrivacyKey.visibilityKeys.count, TlkPrivacyKey.allCases.count - 1)
    }

    func testLoadReadsEveryKeyAndTheSelfDestructPeriod() async throws {
        let server = TlkCircleFakeServer()
        await server.setPrivacy(.lastSeen, [.allowContacts, .disallowUsers([9])])
        await server.setPrivacy(.phoneDiscovery, [.allowContacts])
        let privacy = TlkPrivacy(transport: server)
        let overview = try await privacy.load()
        XCTAssertEqual(overview.visibility.count, TlkPrivacyKey.visibilityKeys.count)
        XCTAssertEqual(overview.visibility[.lastSeen], TlkVisibility(audience: .contacts, neverShare: [.user(9)]))
        XCTAssertEqual(overview.visibility[.bio], TlkVisibility(audience: .everybody))
        XCTAssertFalse(overview.phoneDiscovery)
        XCTAssertEqual(overview.accountTTLDays, 180)
        let calls = await server.recorded()
        XCTAssertEqual(calls.count, TlkPrivacyKey.allCases.count + 1)
        XCTAssertEqual(calls.last, .getAccountTTL)
    }

    func testWritesSendNormalizedRulesAndKeepTheOverviewInStep() async throws {
        let server = TlkCircleFakeServer()
        let privacy = TlkPrivacy(transport: server)
        _ = try await privacy.load()
        await server.clearCalls()

        let wanted = TlkVisibility(audience: .nobody, alwaysShare: [.user(4)], closeFriends: true)
        let stored = try await privacy.set(.profilePhoto, wanted)
        XCTAssertEqual(stored, wanted)
        try await privacy.setPhoneDiscovery(false)
        try await privacy.setAccountTTL(days: 365)
        let calls = await server.recorded()
        XCTAssertEqual(calls, [
            .setPrivacy(.profilePhoto, [.allowUsers([4]), .disallowAll, .allowCloseFriends]),
            .setPrivacy(.phoneDiscovery, [.allowContacts]),
            .setAccountTTL(days: 365),
        ])
        let current = await privacy.current
        XCTAssertEqual(current?.visibility[.profilePhoto], wanted)
        XCTAssertEqual(current?.phoneDiscovery, false)
        XCTAssertEqual(current?.accountTTLDays, 365)
    }

    func testAFailedWriteLeavesTheOverview() async throws {
        let server = TlkCircleFakeServer()
        let privacy = TlkPrivacy(transport: server)
        let before = try await privacy.load()
        await server.setFailPrivacyWrites(true)
        do {
            try await privacy.set(.calls, TlkVisibility(audience: .nobody))
            XCTFail("the write should fail")
        } catch let error as TlkCircleServerError {
            XCTAssertEqual(TlkCircleFailure(error), .other(error))
        }
        let after = await privacy.current
        XCTAssertEqual(after, before)
    }

    func testTheSelfDestructChoices() {
        XCTAssertEqual(TlkPrivacyOverview.accountTTLChoices, [30, 90, 180, 365, 548, 730])
    }
}
