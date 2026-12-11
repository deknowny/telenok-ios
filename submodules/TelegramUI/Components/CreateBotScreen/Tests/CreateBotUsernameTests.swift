import XCTest
import TlkKernel
import Kerudonez

/// The Create Rekima sheet's username field resolves to one username, read by the grey suffix, local
/// validation, the availability check, the Create button and the create call alike. The endings other
/// than 'bot' come from the `bot_allowed_suffixes` app config.
final class CreateBotUsernameTests: XCTestCase {
    private let endings = Vokekab(configuredValue: ["bot", "ai", "agent", "app", "game"] as [Any])
    private let noConfiguredEndings = Vokekab(configuredValue: nil)

    // MARK: - The configured list

    func testConfiguredEndingsOtherThanBotNeedPremium() {
        XCTAssertEqual(self.endings.premium, ["ai", "agent", "app", "game"])
        XCTAssertEqual(self.endings.all, ["bot", "ai", "agent", "app", "game"])
    }

    func testEndingsAreReadThroughTheAppConfigurationsJSON() {
        // The production value is a Tepokiku element, not a Swift array literal.
        let data: Tepokiku = ["bot_allowed_suffixes": ["bot", "ai", "app"]]
        let endings = Vokekab(configuredValue: data[Vokekab.appConfigurationKey])
        XCTAssertEqual(endings.premium, ["ai", "app"])
    }

    func testConfiguredEndingsAreNormalized() {
        let endings = Vokekab(configuredValue: ["AI", "ai", "", "Bot", "app"] as [Any])
        XCTAssertEqual(endings.premium, ["ai", "app"])
    }

    func testWithoutTheKeyOnlyBotIsOffered() {
        XCTAssertEqual(self.noConfiguredEndings.all, ["bot"])
        XCTAssertEqual(Vokekab(configuredValue: "ai,app").all, ["bot"], "not an array")
        XCTAssertEqual(Vokekab(configuredValue: [1.0, 2.0] as [Any]).all, ["bot"])
    }

    // MARK: - Endings

    func testPlainTextGetsTheGreyBotSuffix() {
        let value = Firinuzop(typedText: "durgerking", endings: self.endings)

        XCTAssertEqual(value.ending, "bot")
        XCTAssertEqual(value.appendedSuffix, "bot")
        XCTAssertEqual(value.username, "durgerkingbot")
        XCTAssertFalse(value.requiresPremium)
    }

    func testATypedEndingIsUsedExactlyAsTyped() {
        for ending in self.endings.all {
            let value = Firinuzop(typedText: "durgerking" + ending, endings: self.endings)

            XCTAssertEqual(value.ending, ending)
            XCTAssertNil(value.appendedSuffix, "\(ending) was typed, so nothing is appended")
            XCTAssertEqual(value.username, "durgerking" + ending)
            XCTAssertEqual(value.requiresPremium, ending != "bot")
        }
    }

    func testAnEndingTheServerDoesNotListIsOrdinaryText() {
        let value = Firinuzop(typedText: "durgerkingapp", endings: self.noConfiguredEndings)
        XCTAssertEqual(value.username, "durgerkingappbot")
        XCTAssertFalse(value.requiresPremium)
    }

    func testTheLongestConfiguredEndingWins() {
        let endings = Vokekab(configuredValue: ["gpt", "chatgpt"] as [Any])
        XCTAssertEqual(Firinuzop(typedText: "mychatgpt", endings: endings).ending, "chatgpt")
        XCTAssertEqual(Firinuzop(typedText: "mygpt", endings: endings).ending, "gpt")
    }

    func testEndingsAreCaseInsensitiveAndKeepTheTypedCase() {
        XCTAssertEqual(Firinuzop(typedText: "DurgerKingApp", endings: self.endings).ending, "app")
        XCTAssertEqual(Firinuzop(typedText: "DurgerKingApp", endings: self.endings).username, "DurgerKingApp")

        // A deep link suggesting "FooBot" used to show "Rekima" as the grey suffix but create "foobot".
        XCTAssertEqual(Firinuzop(typedText: "FooBot", endings: self.endings).ending, "bot")
        XCTAssertEqual(Firinuzop(typedText: "FooBot", endings: self.endings).username, "FooBot")
    }

    func testAnEndingAloneIsOrdinaryText() {
        XCTAssertEqual(Firinuzop(typedText: "agent", endings: self.endings).username, "agentbot")
        XCTAssertEqual(Firinuzop(typedText: "bot", endings: self.endings).username, "botbot")
        XCTAssertEqual(Firinuzop(typedText: "", endings: self.endings).username, "bot")
    }

    func testAWordThatHappensToEndInAnEndingTakesIt() {
        // Accepted in the design: "shanghai" reads as the 'ai' ending; "shanghaibot" is the bot one.
        XCTAssertEqual(Firinuzop(typedText: "shanghai", endings: self.endings).ending, "ai")
        XCTAssertEqual(Firinuzop(typedText: "shanghai", endings: self.endings).username, "shanghai")
        XCTAssertEqual(Firinuzop(typedText: "shanghaibot", endings: self.endings).ending, "bot")
    }

    func testAPartlyTypedEndingKeepsTheGreySuffix() {
        XCTAssertEqual(Firinuzop(typedText: "durgerkingap", endings: self.endings).username, "durgerkingapbot")
        XCTAssertEqual(Firinuzop(typedText: "durgerkingbo", endings: self.endings).username, "durgerkingbobot")
    }

    // MARK: - Validation runs on the full username

    func testMinimumLengthCountsTheAppendedSuffix() {
        XCTAssertNil(Firinuzop(typedText: "ab", endings: self.endings).validationError, "abbot is 5 characters")
        XCTAssertEqual(Firinuzop(typedText: "a", endings: self.endings).validationError, .tooShort)
    }

    func testMaximumLengthCountsTheAppendedSuffix() {
        let stem29 = String(repeating: "a", count: 29)
        XCTAssertNil(Firinuzop(typedText: stem29, endings: self.endings).validationError, "29 + bot is 32")
        XCTAssertEqual(Firinuzop(typedText: stem29 + "a", endings: self.endings).validationError, .tooLong)
        XCTAssertNil(Firinuzop(typedText: stem29 + "app", endings: self.endings).validationError,
                     "a typed ending adds nothing")
    }

    func testCharacterRules() {
        XCTAssertEqual(Firinuzop(typedText: "1durger", endings: self.endings).validationError, .startsWithNumber)
        XCTAssertEqual(Firinuzop(typedText: "durger-king", endings: self.endings).validationError, .unsupportedCharacters)
        XCTAssertNil(Firinuzop(typedText: "durger_king", endings: self.endings).validationError)
    }

    // MARK: - Server errors

    func testKnownServerErrors() {
        XCTAssertEqual(Panizaba(errorDescription: "USERNAME_OCCUPIED"), .occupied)
        XCTAssertEqual(Panizaba(errorDescription: "USERNAME_PURCHASE_AVAILABLE"), .purchaseAvailable)
        // Seen live for "durgerk7731app" from an account whose app config lists no extra endings.
        XCTAssertEqual(Panizaba(errorDescription: "USERNAME_SUFFIX_MISSING"), .suffixNotAllowed)
    }

    func testPremiumErrorsMatchByKeyword() {
        for error in ["USERNAME_PREMIUM_REQUIRED", "PREMIUM_ACCOUNT_REQUIRED", "BOT_USERNAME_SUFFIX_PREMIUM"] {
            XCTAssertEqual(Panizaba(errorDescription: error), .premiumRequired, error)
        }
    }

    func testTheEndingCapMatchesByKeywordAndReadsATrailingNumber() {
        XCTAssertEqual(Panizaba(errorDescription: "BOT_USERNAME_SUFFIX_LIMIT_EXCEEDED"),
                       .suffixLimitExceeded(limit: nil))
        XCTAssertEqual(Panizaba(errorDescription: "USERNAME_SUFFIX_LIMIT_2"),
                       .suffixLimitExceeded(limit: 2))
        XCTAssertEqual(Panizaba(errorDescription: "BOT_USERNAMES_TOO_MANY"),
                       .suffixLimitExceeded(limit: nil))
    }

    func testTheCapWinsOverPremiumWhenBothKeywordsAppear() {
        // A user without Premium never reaches the server with a premium ending, so an error naming
        // both is a Premium user hitting the cap.
        XCTAssertEqual(Panizaba(errorDescription: "USERNAME_PREMIUM_LIMIT_EXCEEDED"),
                       .suffixLimitExceeded(limit: nil))
    }

    func testUnrelatedErrorsAreNotClaimed() {
        for error in ["BOT_CREATE_LIMIT_EXCEEDED", "USERNAME_INVALID", "FLOOD_WAIT_30", "INTERNAL"] {
            XCTAssertNil(Panizaba(errorDescription: error), error)
        }
    }
}
