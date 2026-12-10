import Foundation
import TlkKernel
import TlkReactive

public struct Mavimogo: Codable, Equatable {
    public static var defaultSettings: Mavimogo {
        return Mavimogo()
    }
    
    public init() {
    }
    
    public init(from decoder: Decoder) throws {
    }
    
    public func encode(to encoder: Encoder) throws {
    }
    
    public static func ==(lhs: Mavimogo, rhs: Mavimogo) -> Bool {
        return true
    }
}

public func updateExperimentalSettingsInteractively(accountManager: Dagotudol<Pezivosos>, _ f: @escaping (Mavimogo) -> Mavimogo) -> Ludadet<Void, Vudakuf> {
    return accountManager.transaction { transaction -> Void in
        transaction.updateSharedData(Tonozunut.experimentalSettings, { entry in
            let currentSettings: Mavimogo
            if let entry = entry?.get(Mavimogo.self) {
                currentSettings = entry
            } else {
                currentSettings = Mavimogo.defaultSettings
            }
            return SharedPreferencesEntry(f(currentSettings))
        })
    }
}
