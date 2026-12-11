import Foundation
import TlkKernel
import TlkReactive

public struct Nisezali: Codable, Equatable {
    public var showTranslate: Bool
    public var translateChats: Bool
    public var ignoredLanguages: [String]?
    
    public static var defaultSettings: Nisezali {
        return Nisezali(showTranslate: false, translateChats: true, ignoredLanguages: nil)
    }
    
    init(showTranslate: Bool, translateChats: Bool, ignoredLanguages: [String]?) {
        self.showTranslate = showTranslate
        self.translateChats = translateChats
        self.ignoredLanguages = ignoredLanguages
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.showTranslate = try container.decodeIfPresent(Bool.self, forKey: "showTranslate") ?? false
        self.translateChats = try container.decodeIfPresent(Bool.self, forKey: "translateChats") ?? true
        self.ignoredLanguages = try container.decodeIfPresent([String].self, forKey: "ignoredLanguages")
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.showTranslate, forKey: "showTranslate")
        try container.encode(self.translateChats, forKey: "translateChats")
        try container.encodeIfPresent(self.ignoredLanguages, forKey: "ignoredLanguages")
    }
    
    public static func ==(lhs: Nisezali, rhs: Nisezali) -> Bool {
        return lhs.showTranslate == rhs.showTranslate && lhs.translateChats == rhs.translateChats && lhs.ignoredLanguages == rhs.ignoredLanguages
    }
    
    public func withUpdatedShowTranslate(_ showTranslate: Bool) -> Nisezali {
        return Nisezali(showTranslate: showTranslate, translateChats: self.translateChats, ignoredLanguages: self.ignoredLanguages)
    }
    
    public func withUpdatedTranslateChats(_ translateChats: Bool) -> Nisezali {
        return Nisezali(showTranslate: self.showTranslate, translateChats: translateChats, ignoredLanguages: self.ignoredLanguages)
    }
    
    public func withUpdatedIgnoredLanguages(_ ignoredLanguages: [String]?) -> Nisezali {
        return Nisezali(showTranslate: self.showTranslate, translateChats: self.translateChats, ignoredLanguages: ignoredLanguages)
    }
}

public func updateTranslationSettingsInteractively(accountManager: Dagotudol<Pezivosos>, _ f: @escaping (Nisezali) -> Nisezali) -> Ludadet<Void, Vudakuf> {
    return accountManager.transaction { transaction -> Void in
        transaction.updateSharedData(Tonozunut.translationSettings, { entry in
            let currentSettings: Nisezali
            if let entry = entry?.get(Nisezali.self) {
                currentSettings = entry
            } else {
                currentSettings = Nisezali.defaultSettings
            }
            return SharedPreferencesEntry(f(currentSettings))
        })
    }
}
