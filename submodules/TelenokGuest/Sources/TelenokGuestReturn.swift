import Foundation

/// Which tab a guest was on when they tapped «Подключить Telegram»: after signing in the app opens there. Kept in
/// UserDefaults because signing in replaces the whole screen tree (the unauthorized context gives way to the
/// account's), and the code or the 2FA step can outlive the process.
public struct TelenokGuestReturn: Codable, Equatable {
    public enum Tab: String, Codable {
        case feed
        case calls
        case chats
        case profile
    }

    public var tab: Tab
    public var savedAt: Date

    public init(tab: Tab, savedAt: Date = Date()) {
        self.tab = tab
        self.savedAt = savedAt
    }

    private static let key = "telenok.guest.return"

    public func save() {
        if let data = try? JSONEncoder().encode(self) {
            UserDefaults.standard.set(data, forKey: TelenokGuestReturn.key)
        }
    }

    /// The saved place, once: reading it clears it. A day old place is dropped (the person came back another time).
    public static func take(now: Date = Date()) -> TelenokGuestReturn? {
        guard let data = UserDefaults.standard.data(forKey: TelenokGuestReturn.key) else {
            return nil
        }
        UserDefaults.standard.removeObject(forKey: TelenokGuestReturn.key)
        guard let value = try? JSONDecoder().decode(TelenokGuestReturn.self, from: data), now.timeIntervalSince(value.savedAt) < 24.0 * 60.0 * 60.0 else {
            return nil
        }
        return value
    }
}

/// Guest mode: on unless `telenok.guest` is false (a stand can launch with `-telenok.guest NO` to get Telegram's own
/// sign-in screen first).
public enum TelenokGuestMode {
    public static var isEnabled: Bool {
        return UserDefaults.standard.object(forKey: "telenok.guest") as? Bool ?? true
    }
}
