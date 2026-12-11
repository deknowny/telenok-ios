import XCTest
import Foundation

/// The app's embedded frameworks carry Telenok's names (TlkSignals, TlkStore, TlkCore, TlkUI) while their
/// Swift modules keep the upstream ones (SwiftSignalKit, Postbox, TelegramCore, TelegramUI; MtProtoKit is gone, OD-342). Data written by an
/// older build must read in a newer one, so nothing persisted may depend on the bundle name, and the class names that
/// are persisted must stay what they were.
final class TelenokNamesTests: XCTestCase {
    private func source(_ path: String) throws -> String {
        let environment = ProcessInfo.processInfo.environment
        let root = try XCTUnwrap(environment["TEST_SRCDIR"], "run under bazel test")
        let workspace = environment["TEST_WORKSPACE"] ?? "_main"
        let url = URL(fileURLWithPath: root).appendingPathComponent(workspace).appendingPathComponent(path)
        return try String(contentsOf: url, encoding: .utf8)
    }

    /// One `ios_framework` block of Telegram/BUILD, by target name.
    private func framework(_ name: String, in build: String) throws -> Substring {
        let start = try XCTUnwrap(build.range(of: "ios_framework(\n    name = \"\(name)\","), name)
        let end = try XCTUnwrap(build.range(of: "\n)\n", range: start.upperBound ..< build.endIndex), name)
        return build[start.lowerBound ..< end.lowerBound]
    }

    func testFrameworkBundlesHaveTelenokNamesAndModulesKeepTheirs() throws {
        let build = try self.source("Telegram/BUILD")
        let frameworks: [(target: String, bundle: String, module: String)] = [
            ("SwiftSignalKitFramework", "TlkSignals", "//submodules/SSignalKit/SwiftSignalKit:SwiftSignalKit"),
            ("PostboxFramework", "TlkStore", "//submodules/Postbox:Postbox"),
            ("TelegramCoreFramework", "TlkCore", "//submodules/TelegramCore:TelegramCore"),
            ("TelegramUIFramework", "TlkUI", "//submodules/TelegramUI:TelegramUI"),
        ]
        for (target, bundle, module) in frameworks {
            let block = try self.framework(target, in: build)
            XCTAssertTrue(block.contains("bundle_name = \"\(bundle)\","), "\(target) is \(bundle).framework in the app")
            XCTAssertTrue(block.contains("bundle_id = \"{telegram_bundle_id}.\(bundle)\""), "\(target)'s bundle id ends in \(bundle)")
            XCTAssertTrue(block.contains("\"\(module)\""), "\(target) still links the module \(module) under its own name")
        }
        // The app, its extensions, App Group and keychain group are not renamed: an update must keep the login.
        XCTAssertTrue(build.contains("telegram_bundle_id = telegram_bundle_id"))
        XCTAssertFalse(build.contains("<string>{telegram_bundle_id}.TelegramUI</string>"))
        XCTAssertFalse(build.contains("<string>{telegram_bundle_id}.TelegramCore</string>"))
    }

    /// Postbox keys a persisted object by the murmur hash of `"\(type)"`, the bare type name: no module in it, so the
    /// stored data does not depend on any module or bundle name.
    func testPostboxTypeHashUsesTheBareTypeName() throws {
        let coding = try self.source("submodules/Postbox/Sources/Coding.swift")
        XCTAssertTrue(coding.contains("let string = \"\\(type)\""))
        XCTAssertTrue(coding.contains("let string = \"\\(type(of: value))\""))
        XCTAssertFalse(coding.contains("String(reflecting:"), "a module-qualified name would change every stored hash")
        XCTAssertFalse(coding.contains("NSStringFromClass"))

        struct StoredThing {}
        XCTAssertEqual("\(StoredThing.self)", "StoredThing")
        XCTAssertFalse("\(StoredThing.self)".contains("."), "string interpolation of a type carries no module")
    }

    /// Classes the system or an archive finds by name keep a fixed Objective-C name, never the module-mangled one.
    func testPersistedAndSystemClassNamesArePinned() throws {
        let appDelegate = try self.source("submodules/TelegramUI/Sources/AppDelegate.swift")
        let sceneDelegate = try self.source("submodules/TelegramUI/Sources/SceneDelegate.swift")
        XCTAssertTrue(appDelegate.contains("@objc(Sibimekap) class AppDelegate"))
        XCTAssertTrue(sceneDelegate.contains("@objc(Ginutuk) final class SceneDelegate"))

        // Why the pin matters: an unpinned Swift class is archived under its module-qualified name, which a module
        // rename would change; a pinned one is not.
        XCTAssertTrue(NSStringFromClass(UnpinnedArchived.self).contains("UnpinnedArchived"))
        XCTAssertTrue(NSStringFromClass(UnpinnedArchived.self).contains("."))
        XCTAssertEqual(NSStringFromClass(PinnedArchived.self), "TelenokPinnedArchived")
        let data = try NSKeyedArchiver.archivedData(withRootObject: PinnedArchived(), requiringSecureCoding: true)
        let plist = try XCTUnwrap(PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any])
        let objects = try XCTUnwrap(plist["$objects"] as? [Any])
        let classNames = objects.compactMap { ($0 as? [String: Any])?["$classname"] as? String }
        XCTAssertEqual(classNames, ["TelenokPinnedArchived"])
        let unarchiver = try NSKeyedUnarchiver(forReadingFrom: data)
        unarchiver.requiresSecureCoding = true
        XCTAssertNotNil(unarchiver.decodeObject(of: PinnedArchived.self, forKey: NSKeyedArchiveRootObjectKey))
    }
}

// Internal, not private: a private class gets a mangled runtime name, an internal one "Module.Class".
final class UnpinnedArchived: NSObject {}

@objc(TelenokPinnedArchived)
private final class PinnedArchived: NSObject, NSSecureCoding {
    static var supportsSecureCoding: Bool { true }
    override init() {}
    init?(coder: NSCoder) {}
    func encode(with coder: NSCoder) {}
}
