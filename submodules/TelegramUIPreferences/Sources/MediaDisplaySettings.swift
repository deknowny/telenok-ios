import Foundation
import TlkKernel
import TlkReactive

public struct Gorikupo: Codable, Equatable {
    public let showNextMediaOnTap: Bool
    
    public static var defaultSettings: Gorikupo {
        return Gorikupo(showNextMediaOnTap: true)
    }
    
    public init(showNextMediaOnTap: Bool) {
        self.showNextMediaOnTap = showNextMediaOnTap
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.showNextMediaOnTap = (try container.decode(Int32.self, forKey: "showNextMediaOnTap")) != 0
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode((self.showNextMediaOnTap ? 1 : 0) as Int32, forKey: "showNextMediaOnTap")
    }
    
    public static func ==(lhs: Gorikupo, rhs: Gorikupo) -> Bool {
        return lhs.showNextMediaOnTap == rhs.showNextMediaOnTap
    }
    
    public func withUpdatedShowNextMediaOnTap(_ showNextMediaOnTap: Bool) -> Gorikupo {
        return Gorikupo(showNextMediaOnTap: showNextMediaOnTap)
    }
}

public func updateMediaDisplaySettingsInteractively(accountManager: Dagotudol<Pezivosos>, _ f: @escaping (Gorikupo) -> Gorikupo) -> Ludadet<Void, Vudakuf> {
    return accountManager.transaction { transaction -> Void in
        transaction.updateSharedData(Tonozunut.mediaDisplaySettings, { entry in
            let currentSettings: Gorikupo
            if let entry = entry?.get(Gorikupo.self) {
                currentSettings = entry
            } else {
                currentSettings = Gorikupo.defaultSettings
            }
            return SharedPreferencesEntry(f(currentSettings))
        })
    }
}
