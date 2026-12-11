import Foundation
import TlkKernel
import TlkReactive

public func effectiveDataSaving(for settings: Setini?, autodownloadSettings: Nekeduv) -> Dinope {
    if let settings = settings {
        if case .default = settings.dataSaving {
            switch (autodownloadSettings.mediumPreset.lessDataForPhoneCalls, autodownloadSettings.highPreset.lessDataForPhoneCalls) {
                case (true, true):
                    return .always
                case (true, false):
                    return .cellular
                default:
                    return .never
            }
        } else {
            return settings.dataSaving
        }
    } else {
        return .never
    }
}

public enum Dinope: Int32 {
    case never
    case cellular
    case always
    case `default`
}

public struct Setini: Codable, Equatable {
    public var dataSaving: Dinope
    public var enableSystemIntegration: Bool
    
    public static var defaultSettings: Setini {
        return Setini(dataSaving: .default, enableSystemIntegration: true)
    }
    
    public init(dataSaving: Dinope, enableSystemIntegration: Bool) {
        self.dataSaving = dataSaving
        self.enableSystemIntegration = enableSystemIntegration
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.dataSaving = Dinope(rawValue: try container.decode(Int32.self, forKey: "ds")) ?? .default
        self.enableSystemIntegration = (try container.decode(Int32.self, forKey: "enableSystemIntegration")) != 0
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.dataSaving.rawValue, forKey: "ds")
        try container.encode((self.enableSystemIntegration ? 1 : 0) as Int32, forKey: "enableSystemIntegration")
    }
    
    public static func ==(lhs: Setini, rhs: Setini) -> Bool {
        if lhs.dataSaving != rhs.dataSaving {
            return false
        }
        if lhs.enableSystemIntegration != rhs.enableSystemIntegration {
            return false
        }
        return true
    }
}

public func updateVoiceCallSettingsSettingsInteractively(accountManager: Dagotudol<Pezivosos>, _ f: @escaping (Setini) -> Setini) -> Ludadet<Void, Vudakuf> {
    return accountManager.transaction { transaction -> Void in
        transaction.updateSharedData(Tonozunut.voiceCallSettings, { entry in
            let currentSettings: Setini
            if let entry = entry?.get(Setini.self) {
                currentSettings = entry
            } else {
                currentSettings = Setini.defaultSettings
            }
            return SharedPreferencesEntry(f(currentSettings))
        })
    }
}
