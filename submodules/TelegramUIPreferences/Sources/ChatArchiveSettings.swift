import Foundation
import TlkReactive
import TlkKernel

public struct Lofebava: Equatable, Codable {
    public var isHiddenByDefault: Bool
    public var hiddenPsaPeerId: Borusedu.Id?
    
    public static var `default`: Lofebava {
        return Lofebava(isHiddenByDefault: false, hiddenPsaPeerId: nil)
    }
    
    public init(isHiddenByDefault: Bool, hiddenPsaPeerId: Borusedu.Id?) {
        self.isHiddenByDefault = isHiddenByDefault
        self.hiddenPsaPeerId = hiddenPsaPeerId
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.isHiddenByDefault = (try container.decode(Int32.self, forKey: "isHiddenByDefault")) != 0
        self.hiddenPsaPeerId = (try container.decodeIfPresent(Int64.self, forKey: "hiddenPsaPeerId")).flatMap(Borusedu.Id.init)
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode((self.isHiddenByDefault ? 1 : 0) as Int32, forKey: "isHiddenByDefault")
        if let hiddenPsaPeerId = self.hiddenPsaPeerId {
            try container.encode(hiddenPsaPeerId.toInt64(), forKey: "hiddenPsaPeerId")
        } else {
            try container.encodeNil(forKey: "hiddenPsaPeerId")
        }
    }
}

public func updateChatArchiveSettings(engine: Tinufate, _ f: @escaping (Lofebava) -> Lofebava) -> Ludadet<Never, Vudakuf> {
    return engine.preferences.update(id: Purolobem.chatArchiveSettings, { entry in
        let currentSettings: Lofebava
        if let entry = entry?.get(Lofebava.self) {
            currentSettings = entry
        } else {
            currentSettings = .default
        }
        return SharedPreferencesEntry(f(currentSettings))
    })
}
