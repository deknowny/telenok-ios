import XCTest
import TelenokStrip

/// OD-340: the wallet, the debug companion and the intro tour are out of the app, and message widgets are behind a
/// build flag that is off by default.
final class TelenokStripTests: XCTestCase {
    /// A file of the source tree, from the test's runfiles (`data` in BUILD).
    private func source(_ path: String) throws -> String {
        let environment = ProcessInfo.processInfo.environment
        let root = try XCTUnwrap(environment["TEST_SRCDIR"], "run under bazel test")
        let workspace = environment["TEST_WORKSPACE"] ?? "_main"
        let url = URL(fileURLWithPath: root).appendingPathComponent(workspace).appendingPathComponent(path)
        return try String(contentsOf: url, encoding: .utf8)
    }

    /// The current name of the alert screen class (stock `Fipabumam`): uniq passes rename types (OD-349), so it is
    /// read from its declaration, the only `open class` of AlertComponent.swift.
    private func alertScreenName() throws -> String {
        let text = try self.source("submodules/TelegramUI/Components/AlertComponent/Sources/AlertComponent.swift")
        let pattern = try NSRegularExpression(pattern: "^open class ([A-Za-z_][A-Za-z0-9_]*)\\b", options: [.anchorsMatchLines])
        let matches = pattern.matches(in: text, range: NSRange(text.startIndex..., in: text))
        XCTAssertEqual(matches.count, 1, "one open class in AlertComponent.swift")
        let match = try XCTUnwrap(matches.first)
        return String(text[try XCTUnwrap(Range(match.range(at: 1), in: text))])
    }

    /// The name of the public final class of the file that is the alert screen (an `Fipabumam` subclass), if any.
    private func alertScreenSubclass(in text: String) throws -> String? {
        let alert = NSRegularExpression.escapedPattern(for: try self.alertScreenName())
        let pattern = try NSRegularExpression(pattern: "^public final class ([A-Za-z_][A-Za-z0-9_]*): " + alert + "\\b", options: [.anchorsMatchLines])
        guard let match = pattern.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)), let range = Range(match.range(at: 1), in: text) else {
            return nil
        }
        return String(text[range])
    }

    func testWidgetPlaceholderIsNeutralAndLocalized() {
        XCTAssertEqual(TelenokStrip.messageWidgetPlaceholder(languageCode: "ru"), "Виджет не поддерживается")
        XCTAssertEqual(TelenokStrip.messageWidgetPlaceholder(languageCode: "uk"), "Виджет не поддерживается")
        XCTAssertEqual(TelenokStrip.messageWidgetPlaceholder(languageCode: "en"), "Widget not supported")
        XCTAssertEqual(TelenokStrip.messageWidgetPlaceholder(languageCode: "de"), "Widget not supported")
        // No call to update the app: the build has no widgets on purpose.
        for code in ["ru", "en"] {
            let text = TelenokStrip.messageWidgetPlaceholder(languageCode: code).lowercased()
            XCTAssertFalse(text.contains("update"))
            XCTAssertFalse(text.contains("обнов"))
            XCTAssertFalse(text.contains("telegram"))
        }
    }

    func testLinkRoutingHasNoRemovedScreens() throws {
        let files = [
            "submodules/UrlHandling/Sources/UrlHandling.swift",
            "submodules/TelegramUI/Sources/OpenUrl.swift",
            "submodules/TelegramUI/Sources/OpenResolvedUrl.swift",
            "submodules/TelegramUI/Sources/AppDelegate.swift",
        ]
        let removed = [
            "DebugCompanionScreen",
            "\"companion\"",
            "import WalletContext",
            "WalletContext.",
            "makeWalletScreen",
            "makeWalletConnectScreen",
            "makeWalletTransferScreen",
            "sendGrams(transfer",
            "WalletSendRequest",
            "/sendgrams",
            "processTonConnectUrl",
            "import WalletSendScreen",
            // Passport and the card payment form (OD-340, strip2).
            "import PassportUI",
            "SecureIdAuthController",
            "parseSecureIdUrl",
            "SecureIdPlaintextFormController",
            "BotCheckoutController",
            "BotReceiptController",
        ]
        for file in files {
            let text = try self.source(file)
            XCTAssertFalse(text.isEmpty, file)
            for name in removed {
                XCTAssertFalse(text.contains(name), "\(file) still routes to a removed screen: \(name)")
            }
        }
    }

    func testMessageWidgetsAreOffByDefault() throws {
        let flags = try self.source("build-system/BUILD")
        let flag = try XCTUnwrap(flags.range(of: "name = \"telenokMessageWidgets\""))
        let declaration = flags[flag.upperBound...].prefix(200)
        XCTAssertTrue(declaration.contains("build_setting_default = False"), "the widget flag must default to off")

        // The widget runtime is reachable only through the flag: the bubble module's stub needs none of it.
        let bubble = try self.source("submodules/TelegramUI/Components/Chat/ChatMessageWidgetBubbleContentNode/BUILD")
        XCTAssertTrue(bubble.contains("\"//conditions:default\": STUB_SRCS"))
        XCTAssertTrue(bubble.contains("\"//conditions:default\": STUB_DEPS"))
        let stubDeps = try XCTUnwrap(bubble.range(of: "STUB_DEPS = ["))
        let stubDepsText = bubble[stubDeps.upperBound...].prefix(while: { $0 != "]" })
        XCTAssertFalse(stubDepsText.contains("MessageWidget"), "the stub must not link the widget runtime")
        XCTAssertFalse(stubDepsText.contains("widget-sandbox"))

        let telegramUI = try self.source("submodules/TelegramUI/BUILD")
        XCTAssertTrue(telegramUI.contains("\"//build-system:messageWidgetsEnabled\": [\"//submodules/TelegramUI/Components/MessageWidget/MessageWidget\"]"))
        XCTAssertEqual(telegramUI.components(separatedBy: "Components/MessageWidget/MessageWidget\"").count - 1, 1, "TelegramUI takes MessageWidget only under the flag")
        // Debug Settings' widget items (conformance set, games, stress kit) link the runtime only under the flag too.
        let debugSettings = try self.source("submodules/DebugSettingsUI/BUILD")
        let debugDeps = try XCTUnwrap(debugSettings.range(of: "\"//build-system:messageWidgetsEnabled\": ["))
        XCTAssertEqual(debugSettings.components(separatedBy: "Components/MessageWidget/").count - 1, debugSettings[debugDeps.upperBound...].components(separatedBy: "Components/MessageWidget/").count - 1, "DebugSettingsUI takes MessageWidget only under the flag")

        // OD-340: no wallet module is linked into the app.
        XCTAssertFalse(telegramUI.contains("WalletContext"))
        XCTAssertFalse(telegramUI.contains("Components/Wallet/"))
        XCTAssertFalse(telegramUI.contains("wallet-engine"))
    }

    func testCardPaymentAlertAndStarsOnly() {
        XCTAssertEqual(TelenokStrip.cardPaymentUnavailable(languageCode: "ru"), "Оплата картой недоступна")
        XCTAssertEqual(TelenokStrip.cardPaymentUnavailable(languageCode: "en"), "Card payments are not available")
        XCTAssertTrue(TelenokStrip.isPayableInApp(currency: "XTR"))
        for currency in ["USD", "EUR", "RUB", "TON", ""] {
            XCTAssertFalse(TelenokStrip.isPayableInApp(currency: currency), currency)
        }
        // The alert offers nothing to buy.
        for code in ["ru", "en"] {
            let text = TelenokStrip.cardPaymentUnavailable(languageCode: code).lowercased()
            XCTAssertFalse(text.contains("premium"))
            XCTAssertFalse(text.contains("купить"))
            XCTAssertFalse(text.contains("buy"))
        }
    }

    /// Every place a bot invoice is opened: no card checkout, no card receipt, no Stripe; Stars invoices still go to
    /// the Stars transfer screen.
    func testInvoiceEntryPointsHaveNoCardPaymentForm() throws {
        let files = [
            "submodules/TelegramUI/Sources/ChatController.swift",
            "submodules/TelegramUI/Sources/OpenResolvedUrl.swift",
            "submodules/WebUI/Sources/WebAppController.swift",
            "submodules/TelegramUI/Components/Chat/ChatRecentActionsController/Sources/ChatRecentActionsControllerNode.swift",
        ]
        for file in files {
            let text = try self.source(file)
            for name in ["BotCheckoutController", "BotReceiptController", "import Stripe", "PaymentCardEntryScreen", "AddPaymentMethodSheetScreen"] {
                XCTAssertFalse(text.contains(name), "\(file) still opens the card payment form: \(name)")
            }
            XCTAssertTrue(text.contains("TelenokStrip.cardPaymentUnavailable"), "\(file) must say card payments are unavailable")
        }
        for file in ["submodules/TelegramUI/Sources/ChatController.swift", "submodules/TelegramUI/Sources/OpenResolvedUrl.swift", "submodules/WebUI/Sources/WebAppController.swift"] {
            XCTAssertTrue(try self.source(file).contains("makeStarsTransferScreen"), "\(file): Stars invoices are still paid from the balance")
        }
    }

    /// The Apple Watch app, Passport and the card payment modules are not linked, and no settings item leads to them.
    func testWatchPassportAndPaymentModulesAreGone() throws {
        let app = try self.source("Telegram/BUILD")
        for name in ["watch_application", "TelegramWatchApp", "prebuilt_watchos", "embedWatchApp", "watchkitapp"] {
            XCTAssertFalse(app.contains(name), "Telegram/BUILD still embeds the watch app: \(name)")
        }
        let telegramUI = try self.source("submodules/TelegramUI/BUILD")
        let settingsUI = try self.source("submodules/SettingsUI/BUILD")
        let peerInfo = try self.source("submodules/TelegramUI/Components/PeerInfo/PeerInfoScreen/BUILD")
        for (file, text) in [("TelegramUI", telegramUI), ("SettingsUI", settingsUI), ("PeerInfoScreen", peerInfo)] {
            for module in ["//submodules/PassportUI", "//submodules/Stripe", "//submodules/PaymentMethodUI", "CreditCardInputComponent"] {
                XCTAssertFalse(text.contains(module), "\(file) still links \(module)")
            }
        }
        let items = try self.source("submodules/TelegramUI/Components/PeerInfo/PeerInfoScreen/Sources/PeerInfoSettingsItems.swift")
        XCTAssertFalse(items.contains("Settings_Passport"))
        XCTAssertFalse(items.contains("Settings_AppleWatch"))
        let actions = try self.source("submodules/TelegramUI/Components/PeerInfo/PeerInfoScreen/Sources/PeerInfoScreenSettingsActions.swift")
        XCTAssertFalse(actions.contains("SecureIdAuthController"))
        XCTAssertFalse(actions.contains("watchSettingsController"))
    }

    /// The widget test bundles (conformance set, games, stress kit) ship only in a DEBUG build with widgets on, never
    /// in the release build.
    func testWidgetTestBundlesOnlyInDebugWidgetBuilds() throws {
        let telegramUI = try self.source("submodules/TelegramUI/BUILD")
        let data = try XCTUnwrap(telegramUI.range(of: "    data = select({"))
        let end = try XCTUnwrap(telegramUI.range(of: "\n    }),", range: data.upperBound..<telegramUI.endIndex))
        let block = telegramUI[data.upperBound..<end.lowerBound]
        XCTAssertTrue(block.hasPrefix("\n        \"//build-system:messageWidgetsDebug\": ["), "the bundles sit under messageWidgetsDebug alone")
        XCTAssertTrue(block.contains("\"//conditions:default\": []"), "a build without the debug widget flag carries no widget bundle")
        XCTAssertEqual(telegramUI.components(separatedBy: "WidgetConformanceBundle").count - 1, 1)
        XCTAssertEqual(telegramUI.components(separatedBy: "WidgetStressBundle").count - 1, 1)
        XCTAssertEqual(telegramUI.components(separatedBy: "WidgetGamesBundle").count - 1, 1)
    }

    func testPurchaseMessagesOfferNothingToBuy() {
        XCTAssertEqual(TelenokStrip.premiumUnavailable(languageCode: "ru"), "Premium недоступен в Телёнке")
        XCTAssertEqual(TelenokStrip.premiumUnavailable(languageCode: "en"), "Premium is not available in Telenok")
        XCTAssertEqual(TelenokStrip.notEnoughStars(languageCode: "ru"), "Недостаточно звёзд")
        XCTAssertEqual(TelenokStrip.notEnoughStars(languageCode: "en"), "Not enough Stars")
        XCTAssertEqual(TelenokStrip.giftsUnavailable(languageCode: "ru"), "Покупка подарков недоступна")
        XCTAssertEqual(TelenokStrip.giftsUnavailable(languageCode: "en"), "Buying gifts is not available")
        for code in ["ru", "en", "de"] {
            for text in [TelenokStrip.premiumUnavailable(languageCode: code), TelenokStrip.notEnoughStars(languageCode: code), TelenokStrip.giftsUnavailable(languageCode: code)] {
                let lowered = text.lowercased()
                XCTAssertFalse(lowered.contains("купить"), text)
                XCTAssertFalse(lowered.contains("оформ"), text)
                XCTAssertFalse(lowered.contains("пополн"), text)
                XCTAssertFalse(lowered.contains("subscribe"), text)
                XCTAssertFalse(lowered.contains("top up"), text)
            }
        }
    }

    /// The shared context no longer makes a purchase screen: Premium's plans, the Stars top-up, the gift picker and
    /// store, auctions; the modules are not linked; the Premium screen that every old entry still opens has no
    /// purchase in it.
    func testNoPurchaseScreens() throws {
        let shared = try self.source("submodules/TelegramUI/Sources/SharedAccountContext.swift")
        for name in [" StarsPurchaseScreen(", " GiftOptionsScreen(", " GiftStoreScreen(", " PremiumDemoScreen(", " PremiumLimitsListScreen(", " GiftAuctionBidScreen(", " GiftAuctionViewScreen(", " GiftAuctionInfoScreen(", " GiftAuctionActiveBidsScreen(", " GiftAuctionWearPreviewScreen(", "import StarsPurchaseScreen", "import GiftOptionsScreen", "import GiftStoreScreen"] {
            XCTAssertFalse(shared.contains(name), "SharedAccountContext still makes a purchase screen: \(name)")
        }
        XCTAssertTrue(shared.contains("TelenokStrip.notEnoughStars"))
        XCTAssertTrue(shared.contains("TelenokStrip.giftsUnavailable"))

        let telegramUI = try self.source("submodules/TelegramUI/BUILD")
        for module in ["Stars/StarsPurchaseScreen", "Gifts/GiftOptionsScreen", "PremiumGiftAttachmentScreen", "Gifts/GiftStoreScreen"] {
            XCTAssertFalse(telegramUI.contains(module), "TelegramUI still links \(module)")
        }

        // No Apple Pay merchant IDs in the entitlements (they were Telegram's payment providers').
        XCTAssertFalse(try self.source("Telegram/BUILD").contains("in-app-payments"))

        let intro = try self.source("submodules/PremiumUI/Sources/PremiumIntroScreen.swift")
        XCTAssertNotNil(try self.alertScreenSubclass(in: intro), "the Premium screen is not the alert")
        XCTAssertTrue(intro.contains("TelenokStrip.premiumUnavailable"))
        for name in ["buyProduct", "SKProduct", "restorePurchases", "PremiumIntroScreenComponent", "PremiumProduct"] {
            XCTAssertFalse(intro.contains(name), "the Premium screen still sells: \(name)")
        }
    }

    /// strip3: a Premium perk's demo is the same «not available» alert, the giveaway form is gone, and no module
    /// links the gift demo or the gift setup (send a gift, pay for its upgrade) screens.
    func testNoPremiumDemoGiveawayOrGiftSetup() throws {
        let demo = try self.source("submodules/PremiumUI/Sources/PremiumDemoScreen.swift")
        let demoScreen = try XCTUnwrap(try self.alertScreenSubclass(in: demo), "the Premium demo is not the alert")
        // The shared context does not make the demo under its current name either (stock " Vumisesi(" in
        // testNoPurchaseScreens).
        XCTAssertFalse(try self.source("submodules/TelegramUI/Sources/SharedAccountContext.swift").contains(" " + demoScreen + "("))
        XCTAssertTrue(demo.contains("TelenokStrip.premiumUnavailable"))
        for name in ["DemoSheetComponent", "DemoSheetContent", "PhoneDemoComponent", "DemoPagerComponent", "InAppPurchaseManager", "makePremiumIntroController"] {
            XCTAssertFalse(demo.contains(name), "the Premium demo still leads to buying: \(name)")
        }

        // The giveaway form (CreateGiveawayController.swift) is deleted with its entries: the boost header has no
        // «Giveaway» button, the channel statistics no «Get boosts via gifts» row and no prepaid giveaways, and the
        // boost levels sheet no «or start a giveaway» text.
        XCTAssertThrowsError(try self.source("submodules/PremiumUI/Sources/CreateGiveawayController.swift"))
        let stats = try self.source("submodules/StatisticsUI/Sources/ChannelStatsController.swift")
        for name in ["createGiveawayController", "boostGifts", "boostPrepaid", "openGifts", "createPrepaidGiveaway", "giveawayGiftsPurchaseAvailable"] {
            XCTAssertFalse(stats.contains(name), "the channel statistics still start a giveaway: \(name)")
        }
        let header = try self.source("submodules/StatisticsUI/Sources/BoostHeaderItem.swift")
        XCTAssertFalse(header.contains("createGiveaway"))
        XCTAssertFalse(header.contains("ChannelBoost_Header_Giveaway"))
        let levels = try self.source("submodules/PremiumUI/Sources/PremiumBoostLevelsScreen.swift")
        XCTAssertFalse(levels.contains("openGift"))
        XCTAssertFalse(levels.contains("BoostByGiveawayDescription"))

        let premiumUI = try self.source("submodules/PremiumUI/BUILD")
        XCTAssertFalse(premiumUI.contains("PremiumUIBundle"), "the data-rain demo's Metal bundle went with the demo")

        let telegramUI = try self.source("submodules/TelegramUI/BUILD")
        let giftView = try self.source("submodules/TelegramUI/Components/Gifts/GiftViewScreen/BUILD")
        for module in ["Gifts/GiftDemoScreen", "Gifts/GiftSetupScreen"] {
            XCTAssertFalse(telegramUI.contains(module), "TelegramUI still links \(module)")
            XCTAssertFalse(giftView.contains(module), "GiftViewScreen still links \(module)")
        }

        let resolved = try self.source("submodules/TelegramUI/Sources/OpenResolvedUrl.swift")
        for name in ["GiftSetupScreen", "InAppPurchaseManager", "makeGiftOptionsController", "makePremiumGiftController"] {
            XCTAssertFalse(resolved.contains(name), "a link still opens a gift purchase: \(name)")
        }
        XCTAssertTrue(resolved.contains("TelenokStrip.giftsUnavailable"))
    }

    /// strip3: the gift view keeps viewing, wearing, selling and transferring a gift; buying one on resale, offering
    /// to buy one and a paid upgrade are gone. An upgrade the sender prepaid still runs.
    func testGiftViewHasNoPurchase() throws {
        let view = try self.source("submodules/TelegramUI/Components/Gifts/GiftViewScreen/Sources/GiftViewScreen.swift")
        for name in ["func commitBuy(", "func openGiftBuyOffer(", "func commitGiftBuyOffer(", "Gift_View_Context_BuyOffer", "buyStarGiftImpl(", "Gift_View_BuyFor", "AnyHashable(\"buy\")"] {
            XCTAssertFalse(view.contains(name), "the gift view still sells: \(name)")
        }
        XCTAssertTrue(view.contains("func presentGiftsUnavailable()"))
        XCTAssertTrue(view.contains("Gift_View_UpgradeForFree"), "a prepaid upgrade stays")
        XCTAssertTrue(view.contains("upgradeStarGift(formId: formId"), "a prepaid upgrade stays")
        // No payment form is fetched (resale buy, paid upgrade), no Stars/TON balance overlay with a top-up, and not
        // enough Stars to drop the original details is said instead of opening the purchase screen.
        for name in ["fetchBotPaymentForm", "starGiftResale", "upgradeForm", "buyForm", "starsTopUpOptions", "showBalance", "StarsBalanceOverlayComponent", "makeStarsPurchaseScreen"] {
            XCTAssertFalse(view.contains(name), "the gift view still pays: \(name)")
        }
        XCTAssertTrue(view.contains("TelenokStrip.notEnoughStars"))
        XCTAssertFalse(try self.source("submodules/TelegramUI/Components/Gifts/GiftViewScreen/BUILD").contains("StarsBalanceOverlayComponent"))

        // The resale buy path (GiftViewBuyGift.swift) and the gift store are deleted; the BUILD no longer links the store.
        XCTAssertFalse(try self.source("submodules/TelegramUI/Components/Gifts/GiftCraftScreen/BUILD").contains("GiftStoreScreen"))
    }

    /// strip3: a sign-up the server wants paid goes back to the phone number with a message; the App Store purchase
    /// screen and the purchase manager are not in the authorization flow, and nothing restores App Store purchases.
    func testPaidSignUpAndRestoreAreGone() throws {
        XCTAssertEqual(TelenokStrip.paidSignUpUnavailable(languageCode: "ru"), "Регистрация этого номера недоступна в Телёнке")
        XCTAssertEqual(TelenokStrip.paidSignUpUnavailable(languageCode: "en"), "Signing up with this number is not available in Telenok")
        for code in ["ru", "en"] {
            let text = TelenokStrip.paidSignUpUnavailable(languageCode: code).lowercased()
            for word in ["купить", "оплат", "premium", "buy", "pay"] {
                XCTAssertFalse(text.contains(word), text)
            }
        }

        let sequence = try self.source("submodules/AuthorizationUI/Sources/AuthorizationSequenceController.swift")
        // Sign-in on TlkSignIn: a paid sign-up arrives as AUTH_PAYMENT_REQUIRED and reads the message above.
        XCTAssertTrue(sequence.contains("if message == \"AUTH_PAYMENT_REQUIRED\" {\n                return TelenokStrip.paidSignUpUnavailable(languageCode: self.languageCode)"))
        for name in ["AuthorizationSequencePaymentScreen", "InAppPurchaseManager", "inAppPurchaseManager"] {
            XCTAssertFalse(sequence.contains(name), "sign-up still sells Premium: \(name)")
        }
        XCTAssertFalse(try self.source("submodules/AuthorizationUI/BUILD").contains("InAppPurchaseManager"))

        XCTAssertFalse(try self.source("submodules/TelegramUI/Sources/OpenUrl.swift").contains("restorePurchases"))
        let debug = try self.source("submodules/DebugSettingsUI/Sources/DebugController.swift")
        XCTAssertFalse(debug.contains("restorePurchases"))
        XCTAssertFalse(try self.source("submodules/DebugSettingsUI/BUILD").contains("InAppPurchaseManager"))
        let notices = try self.source("submodules/TelegramUI/Components/GlobalControlPanelsContext/Sources/GlobalControlPanelsContext.swift")
        for name in ["inAppPurchaseManager", ".premiumAnnualDiscount(", ".premiumUpgrade(", ".premiumRestore(", "return .single(.premiumGrace)", "return .single(.xmasPremiumGift)"] {
            XCTAssertFalse(notices.contains(name), "the chat list still offers Premium: \(name)")
        }
    }

    /// strip3: Passport went in strip2; the camera and the media picker keep no Passport capture (output, mode, entry).
    func testNoPassportCaptureInCameraOrPicker() throws {
        for file in ["submodules/MediaPickerUI/Sources/MediaPickerScreen.swift", "submodules/TelegramUI/Sources/ChatCameraFlow.swift"] {
            let text = try self.source(file)
            XCTAssertFalse(text.isEmpty, file)
            XCTAssertFalse(text.lowercased().contains("passport"), "\(file) still captures for Passport")
        }
    }

    /// hub 15533: no reCAPTCHA anywhere; its demand on sign-in reads «use another way», not «unknown error».
    func testRecaptchaIsGoneAndSignInOffersAnotherWay() throws {
        XCTAssertEqual(TelenokStrip.signInMethodUnavailable(languageCode: "ru"), "Этот способ входа недоступен, используйте другой")
        XCTAssertEqual(TelenokStrip.signInMethodUnavailable(languageCode: "en"), "This sign-in method is not available, please use another one")
        XCTAssertTrue(TelenokStrip.isSignInMethodUnavailable(errorText: "RECAPTCHA_UNAVAILABLE"))
        XCTAssertTrue(TelenokStrip.isSignInMethodUnavailable(errorText: "RECAPTCHA_CHECK_signup__abc"))
        XCTAssertFalse(TelenokStrip.isSignInMethodUnavailable(errorText: "PHONE_NUMBER_INVALID"))

        let sequence = try self.source("submodules/AuthorizationUI/Sources/AuthorizationSequenceController.swift")
        XCTAssertTrue(sequence.contains("TelenokStrip.isSignInMethodUnavailable(errorText:"))
        for path in [
            "submodules/TelegramUI/Sources/AppDelegate.swift",
            "submodules/TelegramUI/BUILD",
            "submodules/TelegramCore/Sources/Network/Network.swift"
        ] {
            let text = try self.source(path)
            XCTAssertFalse(text.contains("RecaptchaEnterprise"), path)
            XCTAssertFalse(text.contains("externalRecaptchaRequestVerification"), path)
            XCTAssertFalse(text.contains("case recaptcha("), path)
        }
    }
}
