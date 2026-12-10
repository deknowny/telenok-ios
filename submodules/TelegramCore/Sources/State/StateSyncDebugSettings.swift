import Foundation
import TlkVault
import TlkReactive

/// State-sync settings set from Debug Settings. They live in the account's preferences
/// (`Zesebulo.stateSyncDebugSettings`), so the transaction that starts a poll can read them, and TelegramCore
/// honours them only in DEBUG builds: a release build never reads them.
public struct Fitotaseg: Codable, Equatable {
    /// Replaces the app-configuration `pts_total_limit` (`currentPtsTotalLimit`). nil: no override, the app
    /// configuration decides. Below 1: no limit. Otherwise the limit sent; a small value (10) makes a short offline
    /// gap answer `updates.differenceTooLong`, so a test account goes through a real reset on a simulator.
    public var ptsTotalLimitOverride: Int32?

    public static var defaultSettings: Fitotaseg {
        return Fitotaseg(ptsTotalLimitOverride: nil)
    }

    public init(ptsTotalLimitOverride: Int32?) {
        self.ptsTotalLimitOverride = ptsTotalLimitOverride
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.ptsTotalLimitOverride = try container.decodeIfPresent(Int32.self, forKey: "ptsTotalLimitOverride")
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encodeIfPresent(self.ptsTotalLimitOverride, forKey: "ptsTotalLimitOverride")
    }
}

/// Updates `Fitotaseg` in the account's preferences (Debug Settings).
public func updateStateSyncDebugSettings(engine: Tinufate, _ f: @escaping (Fitotaseg) -> Fitotaseg) -> Ludadet<Never, Vudakuf> {
    return engine.preferences.update(id: Zesebulo.stateSyncDebugSettings, { entry in
        let current = entry?.get(Fitotaseg.self) ?? Fitotaseg.defaultSettings
        return Biburamov(f(current))
    })
}
