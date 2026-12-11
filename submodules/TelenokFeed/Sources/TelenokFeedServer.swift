import Foundation
import Security
import TlkReactive
import TlkKernel
import TelenokFeedProtocol

/// The feed server's address: Telenok's production server, https://api.telenok.me. Debug builds only may change it
/// (UserDefaults, so `-telenok.feed.server.url https://…` works as a launch argument, or the «Сервер ленты» page):
/// an earlier default (`TelenokFeedAPI.legacyServers`) means production, an empty string no server, anything but an
/// https address no server either. A release build ignores the stored value.
public enum TelenokFeedSettings {
    public static let serverURLKey = "telenok.feed.server.url"

    public static var serverURL: URL? {
        #if DEBUG
        guard let stored = UserDefaults.standard.string(forKey: serverURLKey), !isLegacy(stored) else {
            return TelenokFeedAPI.defaultServer
        }
        return httpsURL(stored)
        #else
        return TelenokFeedAPI.defaultServer
        #endif
    }

    /// `value` as a server address: https with a host, else nil (never plain http: initData and tokens go there).
    static func httpsURL(_ value: String) -> URL? {
        let value = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !value.isEmpty, let url = URL(string: value), url.scheme?.lowercased() == "https", url.host != nil else {
            return nil
        }
        return url
    }

    /// The address as the settings page shows it.
    public static var serverAddress: String {
        guard let stored = UserDefaults.standard.string(forKey: serverURLKey), !isLegacy(stored) else {
            return TelenokFeedAPI.defaultServer.absoluteString
        }
        return stored
    }

    private static func isLegacy(_ value: String) -> Bool {
        return TelenokFeedAPI.legacyServers.contains(value.trimmingCharacters(in: .whitespacesAndNewlines))
    }

    public static func setServerURL(_ value: String) {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed == TelenokFeedAPI.defaultServer.absoluteString || isLegacy(trimmed) {
            UserDefaults.standard.removeObject(forKey: serverURLKey)
        } else {
            UserDefaults.standard.set(trimmed, forKey: serverURLKey)
        }
    }

    /// UserDefaults key of the feed bot's username, so a stand can use its test bot as a launch argument.
    public static let botUsernameKey = "telenok.feed.bot"

    /// The one feed bot of the app (default @telenokapp, TelenokFeedAPI.botUsername): its Mini App initData signs the
    /// reader in (TelenokFeedLink and TelenokFeedSession), its inline mode carries the fallback and the reposts.
    public static var botUsername: String {
        let value = (UserDefaults.standard.string(forKey: botUsernameKey) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        return value.isEmpty ? TelenokFeedAPI.botUsername : value
    }
}

/// The server's bearer tokens, one per Telegram account, in the keychain (this device only, after the first unlock,
/// so the feed can send its events from the background).
final class TelenokFeedTokens {
    static let shared = TelenokFeedTokens()

    private static let service = "telenok.feed.token"
    private let lock = NSLock()
    private var cache: [Int64: TelenokFeedToken?] = [:]

    func token(accountPeerId: Borusedu.Id) -> TelenokFeedToken? {
        let key = accountPeerId.id._internalGetInt64Value()
        self.lock.lock()
        defer { self.lock.unlock() }
        if let cached = self.cache[key] {
            return cached
        }
        let value = TelenokFeedTokens.read(account: "\(key)")
        self.cache[key] = .some(value)
        return value
    }

    func set(_ token: TelenokFeedToken?, accountPeerId: Borusedu.Id) {
        let key = accountPeerId.id._internalGetInt64Value()
        self.lock.lock()
        self.cache[key] = .some(token)
        self.lock.unlock()
        TelenokFeedTokens.write(token, account: "\(key)")
    }

    private static func read(account: String) -> TelenokFeedToken? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: TelenokFeedTokens.service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: AnyObject?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess, let data = result as? Data else {
            return nil
        }
        return TelenokFeedToken.fromStored(data)
    }

    private static func write(_ token: TelenokFeedToken?, account: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: TelenokFeedTokens.service,
            kSecAttrAccount as String: account
        ]
        SecItemDelete(query as CFDictionary)
        guard let token, let data = token.stored() else {
            return
        }
        var item = query
        item[kSecValueData as String] = data
        item[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        SecItemAdd(item as CFDictionary, nil)
    }
}
