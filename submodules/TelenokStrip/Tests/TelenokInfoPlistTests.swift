import XCTest
import Foundation

/// OD-340: what the app and its extensions show and register in their Info.plist, read from the plists the build
/// generates (Telegram/BUILD's plist fragments, under the checkout's build configuration).
final class TelenokInfoPlistTests: XCTestCase {
    private func runfile(_ path: String) throws -> URL {
        let environment = ProcessInfo.processInfo.environment
        let root = try XCTUnwrap(environment["TEST_SRCDIR"], "run under bazel test")
        let workspace = environment["TEST_WORKSPACE"] ?? "_main"
        return URL(fileURLWithPath: root).appendingPathComponent(workspace).appendingPathComponent(path)
    }

    private func plist(_ name: String) throws -> [String: Any] {
        let data = try Data(contentsOf: self.runfile("Telegram/\(name).plist"))
        return try XCTUnwrap(PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any], name)
    }

    /// Every string in a plist value, recursively.
    private func strings(_ value: Any) -> [String] {
        if let value = value as? String {
            return [value]
        } else if let value = value as? [Any] {
            return value.flatMap { self.strings($0) }
        } else if let value = value as? [String: Any] {
            return value.values.flatMap { self.strings($0) }
        }
        return []
    }

    func testTheAppRegistersItsOwnSchemeAndNotTelegrams() throws {
        let plist = try self.plist("UrlTypesInfoPlist")
        let types = try XCTUnwrap(plist["CFBundleURLTypes"] as? [[String: Any]])
        let schemes = types.flatMap { ($0["CFBundleURLSchemes"] as? [String]) ?? [] }.map { $0.lowercased() }
        XCTAssertTrue(schemes.contains("telenok"), "\(schemes)")
        XCTAssertFalse(schemes.contains("tg"), "\(schemes)")
        XCTAssertFalse(schemes.contains("telegram"), "\(schemes)")
        let names = types.compactMap { $0["CFBundleURLName"] as? String }
        XCTAssertFalse(names.contains { $0.lowercased().contains("telegram") }, "\(names)")
    }

    func testNoDisplayedStringSaysTelegram() throws {
        for name in ["TelegramInfoPlist", "ShareInfoPlist", "NotificationServiceInfoPlist", "AppNameInfoPlist"] {
            let plist = try self.plist(name)
            for (key, value) in plist {
                let displayed = key.hasPrefix("CFBundleDisplayName") || key == "CFBundleName" || key.hasSuffix("UsageDescription")
                if displayed {
                    for string in self.strings(value) {
                        XCTAssertFalse(string.lowercased().contains("telegram"), "\(name): \(key) = \(string)")
                    }
                }
            }
            if let types = plist["UTImportedTypeDeclarations"] as? [[String: Any]] {
                for type in types {
                    let description = (type["UTTypeDescription"] as? String) ?? ""
                    XCTAssertFalse(description.lowercased().contains("telegram"), "\(name): UTTypeDescription = \(description)")
                }
            }
            if let identifier = plist["CFBundleIdentifier"] as? String {
                XCTAssertFalse(identifier.lowercased().contains("telegram"), "\(name): CFBundleIdentifier = \(identifier)")
            }
        }
        XCTAssertEqual(try self.plist("AppNameInfoPlist")["CFBundleDisplayName"] as? String, "Telenok")
        XCTAssertEqual(try self.plist("TelegramInfoPlist")["CFBundleDisplayName"] as? String, "Telenok")
    }

    /// The app is Telenok.app with the executable Telenok; its bundle id is the configuration's (me.telenok.app,
    /// never changed: an update must keep the installed app's data and login).
    func testTheAppBundleIsTelenok() throws {
        let build = try String(contentsOf: self.runfile("Telegram/BUILD"), encoding: .utf8)
        let start = try XCTUnwrap(build.range(of: "ios_application(\n    name = \"Telegram\","))
        let end = try XCTUnwrap(build.range(of: "\n)\n", range: start.upperBound ..< build.endIndex))
        let block = build[start.lowerBound ..< end.lowerBound]
        XCTAssertTrue(block.contains("bundle_name = \"Telenok\","))
        XCTAssertTrue(block.contains("bundle_id = \"{telegram_bundle_id}\".format("))
    }
}
