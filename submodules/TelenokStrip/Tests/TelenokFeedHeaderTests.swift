import XCTest

/// Owner 01.12 (hub 15266, 15269): the feed of subscriptions has no «Написать» and no way to publish from it — no
/// button, no bot start, no menu item, no string (a person's posts are not in the feed, OD-340); it has no title
/// (owner 03.12, hub 16002): the posts start under the status bar.
final class TelenokFeedHeaderTests: XCTestCase {
    private func source(_ path: String) throws -> String {
        let environment = ProcessInfo.processInfo.environment
        let root = try XCTUnwrap(environment["TEST_SRCDIR"], "run under bazel test")
        let workspace = environment["TEST_WORKSPACE"] ?? "_main"
        let url = URL(fileURLWithPath: root).appendingPathComponent(workspace).appendingPathComponent(path)
        return try String(contentsOf: url, encoding: .utf8)
    }

    /// The Swift files of a source directory under the test's runfiles (a filegroup of the BUILD next to it).
    private func swiftFiles(in directory: String) throws -> [String] {
        let environment = ProcessInfo.processInfo.environment
        let root = try XCTUnwrap(environment["TEST_SRCDIR"], "run under bazel test")
        let workspace = environment["TEST_WORKSPACE"] ?? "_main"
        let url = URL(fileURLWithPath: root).appendingPathComponent(workspace).appendingPathComponent(directory)
        let names = try FileManager.default.contentsOfDirectory(atPath: url.path)
        return names.filter { $0.hasSuffix(".swift") }.sorted().map { directory + "/" + $0 }
    }

    func testTheFeedHasNoComposeEntry() throws {
        let screens = try self.swiftFiles(in: "submodules/TelegramUI/Components/TelenokFeedScreen/Sources")
        XCTAssertTrue(screens.contains("submodules/TelegramUI/Components/TelenokFeedScreen/Sources/TelenokFeedScreen.swift"), "\(screens)")
        let entries = [
            "submodules/TelegramUI/Sources/RootScreenController.swift",
            "submodules/TelegramUI/Sources/TelenokDebugAccount.swift",
        ]
        let feed = try self.swiftFiles(in: "submodules/TelenokFeed/Sources")
        XCTAssertFalse(feed.isEmpty)
        let removed = [
            "composeContent",
            "payload: \"post\"",
            "Telenok_Feed_NewPost",
            "NavigationBarComponent.Button(id: \"compose\"",
            "ChatControllerInitialBotStart(",
        ]
        // A chat opened with a bot start (the feed bot's `post` until 01.12) is a way to publish: none from the feed.
        let botStart = try NSRegularExpression(pattern: "botStart:(?! *nil\\b)")
        for file in screens + entries + feed {
            let text = try self.source(file)
            XCTAssertFalse(text.isEmpty, file)
            for name in removed {
                XCTAssertFalse(text.contains(name), "\(file) still has a way to publish from the feed: \(name)")
            }
            let range = NSRange(text.startIndex..., in: text)
            XCTAssertNil(botStart.firstMatch(in: text, range: range), "\(file) opens a chat with a bot start")
        }
        // The feed screens do not open the feed bot's chat (it signs the reader in and carries the fallback only).
        for file in screens + entries {
            let text = try self.source(file)
            XCTAssertFalse(text.contains("TelenokFeedSettings.botUsername"), "\(file) reaches the feed bot")
            XCTAssertFalse(text.contains("TelenokFeedAPI.botUsername"), "\(file) reaches the feed bot")
        }
    }

    /// The feed's settings menu (the long press at the top of the feed) has only the feed's look in a release build: the
    /// former «Написать» menu's test items are debug-only, and none of them leads to publishing.
    func testTheFeedsMenuHasOnlyTheLookInRelease() throws {
        let screen = try self.source("submodules/TelegramUI/Components/TelenokFeedScreen/Sources/TelenokFeedScreen.swift")
        let start = try XCTUnwrap(screen.range(of: "private func settingsMenu("))
        let debug = try XCTUnwrap(screen.range(of: "#if DEBUG", range: start.upperBound..<screen.endIndex))
        let release = screen[start.upperBound..<debug.lowerBound]
        // Counted by structure, not by the item type's name: uniq passes rename types (OD-349). The release part
        // appends to the menu once (`.action(...)`, in the loop over the looks) and adds nothing else.
        XCTAssertEqual(release.components(separatedBy: ".append(").count - 1, 1, "one append, in the loop over the looks")
        XCTAssertEqual(release.components(separatedBy: ".action(").count - 1, 1, "one item, in the loop over the looks")
        XCTAssertTrue(release.contains("Telenok_Feed_VisualityText"))
    }

    /// No string of the app asks to write a post to the feed.
    func testNoStringOffersToPublish() throws {
        let english = try self.source("Telegram/Telegram-iOS/en.lproj/Localizable.strings")
        let russian = try self.source("submodules/TelegramPresentationData/Sources/TelenokBrandStrings.swift")
        for (name, text) in [("en", english), ("ru", russian)] {
            for key in ["\"Telenok.Feed.NewPost", "\"Telenok.Feed.Compose", "\"Telenok.Feed.Write", "\"Telenok.Feed.Publish"] {
                XCTAssertFalse(text.contains(key), "\(name): \(key)")
            }
            for line in text.components(separatedBy: "\n") where line.contains("\"Telenok.") {
                XCTAssertFalse(line.contains("@telenokapp"), "\(name): \(line)")
            }
        }
        XCTAssertFalse(russian.contains("Написать пост"))
        XCTAssertFalse(english.contains("Write a post"))
    }

    func testTheFeedHasNoTitle() throws {
        let screen = try self.source("submodules/TelegramUI/Components/TelenokFeedScreen/Sources/TelenokFeedScreen.swift")
        XCTAssertFalse(screen.contains("Telenok_Feed_LargeTitle"))
        XCTAssertFalse(screen.contains("largeTitleNode"))
        XCTAssertFalse(screen.contains("ChatListHeaderComponent("))
        XCTAssertTrue(screen.contains("TelenokFeedHeaderLayout.listTopInset"))
        let english = try self.source("Telegram/Telegram-iOS/en.lproj/Localizable.strings")
        XCTAssertFalse(english.contains("Telenok.Feed.LargeTitle"))
        XCTAssertFalse(english.contains("\"Telenok.Feed.NewPost\""))
        let russian = try self.source("submodules/TelegramPresentationData/Sources/TelenokBrandStrings.swift")
        XCTAssertFalse(russian.contains("Telenok.Feed.LargeTitle"))
    }
}
