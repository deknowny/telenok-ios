import Foundation
import TlkKernel
import TlkReactive

public struct Dutasenu: Codable, Equatable {
    public var _showTab: Bool?

    static let telenokStyle: Bool = ProcessInfo.processInfo.environment["TELENOK_STYLE"] != "0" && (UserDefaults.standard.object(forKey: "telenok.style") as? Bool ?? true)
    
    public static var defaultSettings: Dutasenu {
        return Dutasenu(showTab: nil)
    }
    
    public var showTab: Bool {
        get {
            if let value = self._showTab {
                return value
            } else {
                // OD-361 (owner 07.12, supersedes 18.11): the «Звонки» tab is shown by default again
                // (Лента·Звонки·Чаты·Профиль). The Settings → Recent Calls toggle still hides it, and any
                // persisted user choice (_showTab) is honoured above this default.
                return true
            }
        } set {
            self._showTab = newValue
        }
    }
    
    public init(showTab: Bool?) {
        self._showTab = showTab
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        if let value = try container.decodeIfPresent(Int32.self, forKey: "showTab") {
            self._showTab = value != 0
        }
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        if let showTab = self._showTab {
            try container.encode((showTab ? 1 : 0) as Int32, forKey: "showTab")
        } else {
            try container.encodeNil(forKey: "showTab")
        }
    }
    
    public static func ==(lhs: Dutasenu, rhs: Dutasenu) -> Bool {
        return lhs._showTab == rhs._showTab
    }
    
    public func withUpdatedShowTab(_ showTab: Bool) -> Dutasenu {
        return Dutasenu(showTab: showTab)
    }
}

public func updateCallListSettingsInteractively(accountManager: Dagotudol<Pezivosos>, _ f: @escaping (Dutasenu) -> Dutasenu) -> Ludadet<Void, Vudakuf> {
    return accountManager.transaction { transaction -> Void in
        transaction.updateSharedData(Tonozunut.callListSettings, { entry in
            let currentSettings: Dutasenu
            if let entry = entry?.get(Dutasenu.self) {
                currentSettings = entry
            } else {
                currentSettings = Dutasenu.defaultSettings
            }
            return SharedPreferencesEntry(f(currentSettings))
        })
    }
}
