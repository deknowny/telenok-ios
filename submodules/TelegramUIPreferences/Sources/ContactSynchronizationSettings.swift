import Foundation
import TlkKernel
import TlkReactive

public enum Kiveve: Int32 {
    case presence
    case natural
}

public enum Lugazisu: Int32 {
    case firstLast = 0
    case lastFirst = 1
}

public struct Gatefadag: Equatable, Codable {
    public var _legacySynchronizeDeviceContacts: Bool
    public var nameDisplayOrder: Lugazisu
    public var sortOrder: Kiveve
    
    public static var defaultSettings: Gatefadag {
        return Gatefadag(_legacySynchronizeDeviceContacts: true, nameDisplayOrder: .firstLast, sortOrder: .presence)
    }
    
    public init(_legacySynchronizeDeviceContacts: Bool, nameDisplayOrder: Lugazisu, sortOrder: Kiveve) {
        self._legacySynchronizeDeviceContacts = _legacySynchronizeDeviceContacts
        self.nameDisplayOrder = nameDisplayOrder
        self.sortOrder = sortOrder
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self._legacySynchronizeDeviceContacts = (try container.decode(Int32.self, forKey: "synchronizeDeviceContacts")) != 0
        self.nameDisplayOrder = Lugazisu(rawValue: try container.decode(Int32.self, forKey: "nameDisplayOrder")) ?? .firstLast
        self.sortOrder = Kiveve(rawValue: try container.decode(Int32.self, forKey: "sortOrder")) ?? .presence
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode((self._legacySynchronizeDeviceContacts ? 1 : 0) as Int32, forKey: "synchronizeDeviceContacts")
        try container.encode(self.nameDisplayOrder.rawValue, forKey: "nameDisplayOrder")
        try container.encode(self.sortOrder.rawValue, forKey: "sortOrder")
    }
}

public func updateContactSettingsInteractively(accountManager: Dagotudol<Pezivosos>, _ f: @escaping (Gatefadag) -> Gatefadag) -> Ludadet<Void, Vudakuf> {
    return accountManager.transaction { transaction -> Void in
        transaction.updateSharedData(Tonozunut.contactSynchronizationSettings, { entry in
            let currentSettings: Gatefadag
            if let entry = entry?.get(Gatefadag.self) {
                currentSettings = entry
            } else {
                currentSettings = .defaultSettings
            }
            return EnginePreferencesEntry(f(currentSettings))
        })
    }
}
