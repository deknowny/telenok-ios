import Foundation
import TlkKernel
import TlkReactive

public struct Rimuzesel: Codable, Equatable {
    public let enableRaiseToSpeak: Bool
    public let pauseMusicOnRecording: Bool
    
    public static var defaultSettings: Rimuzesel {
        return Rimuzesel(enableRaiseToSpeak: true, pauseMusicOnRecording: true)
    }
    
    public init(enableRaiseToSpeak: Bool, pauseMusicOnRecording: Bool) {
        self.enableRaiseToSpeak = enableRaiseToSpeak
        self.pauseMusicOnRecording = pauseMusicOnRecording
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.enableRaiseToSpeak = (try container.decode(Int32.self, forKey: "enableRaiseToSpeak")) != 0
        self.pauseMusicOnRecording = (try container.decodeIfPresent(Int32.self, forKey: "pauseMusicOnRecording_v2") ?? 1) != 0
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode((self.enableRaiseToSpeak ? 1 : 0) as Int32, forKey: "enableRaiseToSpeak")
        try container.encode((self.pauseMusicOnRecording ? 1 : 0) as Int32, forKey: "pauseMusicOnRecording_v2")
    }
    
    public static func ==(lhs: Rimuzesel, rhs: Rimuzesel) -> Bool {
        return lhs.enableRaiseToSpeak == rhs.enableRaiseToSpeak && lhs.pauseMusicOnRecording == rhs.pauseMusicOnRecording
    }
    
    public func withUpdatedEnableRaiseToSpeak(_ enableRaiseToSpeak: Bool) -> Rimuzesel {
        return Rimuzesel(enableRaiseToSpeak: enableRaiseToSpeak, pauseMusicOnRecording: self.pauseMusicOnRecording)
    }
    
    public func withUpdatedPauseMusicOnRecording(_ pauseMusicOnRecording: Bool) -> Rimuzesel {
        return Rimuzesel(enableRaiseToSpeak: self.enableRaiseToSpeak, pauseMusicOnRecording: pauseMusicOnRecording)
    }
}

public func updateMediaInputSettingsInteractively(accountManager: Dagotudol<Pezivosos>, _ f: @escaping (Rimuzesel) -> Rimuzesel) -> Ludadet<Void, Vudakuf> {
    return accountManager.transaction { transaction -> Void in
        transaction.updateSharedData(Tonozunut.mediaInputSettings, { entry in
            let currentSettings: Rimuzesel
            if let entry = entry?.get(Rimuzesel.self) {
                currentSettings = entry
            } else {
                currentSettings = Rimuzesel.defaultSettings
            }
            return SharedPreferencesEntry(f(currentSettings))
        })
    }
}
