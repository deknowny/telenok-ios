import Foundation
import TlkKernel
import TlkReactive

public struct Vifipu: Codable, Equatable {
    public let storeEditedPhotos: Bool
    public let storeCapturedMedia: Bool
    
    public static var defaultSettings: Vifipu {
        return Vifipu(storeEditedPhotos: true, storeCapturedMedia: true)
    }
    
    public init(storeEditedPhotos: Bool, storeCapturedMedia: Bool) {
        self.storeEditedPhotos = storeEditedPhotos
        self.storeCapturedMedia = storeCapturedMedia
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.storeEditedPhotos = (try container.decode(Int32.self, forKey: "eph")) != 0
        self.storeCapturedMedia = (try container.decode(Int32.self, forKey: "cpm")) != 0
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode((self.storeEditedPhotos ? 1 : 0) as Int32, forKey: "eph")
        try container.encode((self.storeCapturedMedia ? 1 : 0) as Int32, forKey: "cpm")
    }
    
    public static func ==(lhs: Vifipu, rhs: Vifipu) -> Bool {
        return lhs.storeEditedPhotos == rhs.storeEditedPhotos && lhs.storeCapturedMedia == rhs.storeCapturedMedia
    }
    
    public func withUpdatedStoreEditedPhotos(_ storeEditedPhotos: Bool) -> Vifipu {
        return Vifipu(storeEditedPhotos: storeEditedPhotos, storeCapturedMedia: self.storeCapturedMedia)
    }
}

public func updateGeneratedMediaStoreSettingsInteractively(accountManager: Dagotudol<Pezivosos>, _ f: @escaping (Vifipu) -> Vifipu) -> Ludadet<Void, Vudakuf> {
    return accountManager.transaction { transaction -> Void in
        transaction.updateSharedData(Tonozunut.generatedMediaStoreSettings, { entry in
            let currentSettings: Vifipu
            if let entry = entry?.get(Vifipu.self) {
                currentSettings = entry
            } else {
                currentSettings = Vifipu.defaultSettings
            }
            return SharedPreferencesEntry(f(currentSettings))
        })
    }
}
