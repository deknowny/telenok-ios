import Foundation

/// The account's cloud theme comes back after the device key was lost (t-telenok-ios-theme-carry). The lost key sets the
/// account databases aside (BuildConfig tlkSetAsideLostKeyData: `.tempkey.lost-<stamp>`, `account-*/postbox/db.lostkey-<stamp>`);
/// if the theme settings then stand at the default, the first theme list from the server (account.getThemes) puts the
/// account's cloud theme back. Once per reset: the reset handled is written beside the data, and a theme chosen after it
/// is never replaced.
public enum TlkAccountThemeCarry {
    public static let doneFileName = "tlk-account-theme-carry"

    public enum Decision: Equatable {
        /// No reset, or this reset was handled: nothing to do, nothing to record.
        case none
        /// The reset is handled without a theme (settings were changed, the account has no cloud theme).
        case keep
        /// Put this cloud theme back, then record the reset as handled.
        case apply(themeId: Int64)
    }

    /// The newest reset under `rootPath` ("reset-<stamp>"), or nil when the key was never lost.
    public static func resetMarker(rootPath: String) -> String? {
        let fileManager = FileManager.default
        guard let entries = try? fileManager.contentsOfDirectory(atPath: rootPath) else {
            return nil
        }
        var newest: Int?
        func consider(_ name: String, after head: String) {
            guard name.hasPrefix(head), let stamp = Int(name.dropFirst(head.count)) else {
                return
            }
            newest = max(newest ?? stamp, stamp)
        }
        for entry in entries {
            consider(entry, after: ".tempkey.lost-")
            if entry.hasPrefix("account-"), let inner = try? fileManager.contentsOfDirectory(atPath: rootPath + "/" + entry + "/postbox") {
                for name in inner {
                    consider(name, after: "db.lostkey-")
                }
            }
        }
        return newest.map { "reset-\($0)" }
    }

    /// The bytes the settings copy beside accounts-metadata (TlkSettingsBackup) holds for a shared-data key.
    public static func copiedSharedSetting(rootPath: String, key: Data) -> Data? {
        return TlkSettingsBackup.read(path: rootPath + "/" + TlkSettingsBackup.fileName)?[key]
    }

    public static func handledReset(rootPath: String) -> String? {
        guard let data = try? Data(contentsOf: URL(fileURLWithPath: rootPath + "/" + doneFileName)) else {
            return nil
        }
        return String(data: data, encoding: .utf8)
    }

    public static func recordHandled(_ marker: String, rootPath: String) {
        let _ = try? Data(marker.utf8).write(to: URL(fileURLWithPath: rootPath + "/" + doneFileName), options: .atomic)
    }

    /// - Parameters:
    ///   - resetMarker: `resetMarker(rootPath:)`.
    ///   - handled: `handledReset(rootPath:)`.
    ///   - settingsAreDefault: the theme settings still stand at the default (no theme chosen since the reset).
    ///   - accountThemeIds: the account's cloud themes in the server's order (newest first: saveTheme puts a theme at the
    ///     head, Themes.swift saveUnsaveTheme).
    ///   - copiedThemeId: the cloud theme the settings copy beside accounts-metadata (TlkSettingsBackup) had chosen.
    public static func decide(resetMarker: String?, handled: String?, settingsAreDefault: Bool, accountThemeIds: [Int64], copiedThemeId: Int64?) -> Decision {
        guard let resetMarker = resetMarker, resetMarker != handled else {
            return .none
        }
        guard settingsAreDefault, let newest = accountThemeIds.first else {
            return .keep
        }
        if accountThemeIds.count > 1, let copiedThemeId = copiedThemeId, accountThemeIds.contains(copiedThemeId) {
            return .apply(themeId: copiedThemeId)
        }
        return .apply(themeId: newest)
    }
}
