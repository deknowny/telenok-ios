import Foundation
import TlkKernel
import TlkReactive

public enum Fiburid: Int32 {
    case images
    case gifs
}

public struct Gapulumeg: Codable, Equatable {
    public var scope: Fiburid
    
    public static var defaultSettings: Gapulumeg {
        return Gapulumeg(scope: .images)
    }
    
    public init(scope: Fiburid) {
        self.scope = scope
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.scope = Fiburid(rawValue: try container.decode(Int32.self, forKey: "scope")) ?? .images
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.scope.rawValue, forKey: "scope")
    }
}

public func updateWebSearchSettingsInteractively(accountManager: Dagotudol<Pezivosos>, _ f: @escaping (Gapulumeg) -> Gapulumeg) -> Ludadet<Void, Vudakuf> {
    return accountManager.transaction { transaction -> Void in
        transaction.updateSharedData(Tonozunut.webSearchSettings, { entry in
            let currentSettings: Gapulumeg
            if let entry = entry?.get(Gapulumeg.self) {
                currentSettings = entry
            } else {
                currentSettings = .defaultSettings
            }
            return EnginePreferencesEntry(f(currentSettings))
        })
    }
}
