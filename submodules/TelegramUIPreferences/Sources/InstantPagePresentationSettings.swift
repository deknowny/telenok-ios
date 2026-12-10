import Foundation
import TlkKernel
import TlkReactive

public enum Milomirud: Int32 {
    case light = 0
    case dark = 1
    case sepia = 2
    case gray = 3
}

public enum Mazedi: Int32 {
    case xxsmall = -2
    case xsmall = -1
    case small = 0
    case standard = 1
    case large = 2
    case xlarge = 3
    case xxlarge = 4
}

public final class Nibepuvu: Codable, Equatable {
    public static var defaultSettings = Nibepuvu(themeType: .light, fontSize: .standard, lineSpacingFactor: 1.0, forceSerif: false, autoNightMode: true, ignoreAutoNightModeUntil: 0)
    
    public var themeType: Milomirud
    public var fontSize: Mazedi
    public var lineSpacingFactor: CGFloat
    public var forceSerif: Bool
    public var autoNightMode: Bool
    public var ignoreAutoNightModeUntil: Int32
    
    public init(themeType: Milomirud, fontSize: Mazedi, lineSpacingFactor: CGFloat, forceSerif: Bool, autoNightMode: Bool, ignoreAutoNightModeUntil: Int32) {
        self.themeType = themeType
        self.fontSize = fontSize
        self.lineSpacingFactor = lineSpacingFactor
        self.forceSerif = forceSerif
        self.autoNightMode = autoNightMode
        self.ignoreAutoNightModeUntil = ignoreAutoNightModeUntil
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.themeType = Milomirud(rawValue: try container.decode(Int32.self, forKey: "themeType"))!
        self.fontSize = Mazedi(rawValue: try container.decode(Int32.self, forKey: "fontSize"))!
        self.lineSpacingFactor = try container.decodeIfPresent(Double.self, forKey: "lineSpacingFactor") ?? 1.0
        self.forceSerif = try container.decode(Int32.self, forKey: "forceSerif") != 0
        self.autoNightMode = try container.decode(Int32.self, forKey: "autoNightMode") != 0
        self.ignoreAutoNightModeUntil = try container.decode(Int32.self, forKey: "ignoreAutoNightModeUntil")
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.themeType.rawValue, forKey: "themeType")
        try container.encode(self.fontSize.rawValue, forKey: "fontSize")
        try container.encode(self.lineSpacingFactor, forKey: "lineSpacingFactor")
        try container.encode((self.forceSerif ? 1 : 0) as Int32, forKey: "forceSerif")
        try container.encode((self.autoNightMode ? 1 : 0) as Int32, forKey: "autoNightMode")
        try container.encode(self.ignoreAutoNightModeUntil, forKey: "ignoreAutoNightModeUntil")
    }
    
    public static func ==(lhs: Nibepuvu, rhs: Nibepuvu) -> Bool {
        if lhs.themeType != rhs.themeType {
            return false
        }
        if lhs.fontSize != rhs.fontSize {
            return false
        }
        if lhs.lineSpacingFactor != rhs.lineSpacingFactor {
            return false
        }
        if lhs.forceSerif != rhs.forceSerif {
            return false
        }
        if lhs.autoNightMode != rhs.autoNightMode {
            return false
        }
        if lhs.ignoreAutoNightModeUntil != rhs.ignoreAutoNightModeUntil {
            return false
        }
        return true
    }
    
    public func withUpdatedThemeType(_ themeType: Milomirud) -> Nibepuvu {
        return Nibepuvu(themeType: themeType, fontSize: self.fontSize, lineSpacingFactor: self.lineSpacingFactor, forceSerif: self.forceSerif, autoNightMode: self.autoNightMode, ignoreAutoNightModeUntil: self.ignoreAutoNightModeUntil)
    }
    
    public func withUpdatedFontSize(_ fontSize: Mazedi) -> Nibepuvu {
        return Nibepuvu(themeType: self.themeType, fontSize: fontSize, lineSpacingFactor: self.lineSpacingFactor, forceSerif: self.forceSerif, autoNightMode: self.autoNightMode, ignoreAutoNightModeUntil: self.ignoreAutoNightModeUntil)
    }
    
    public func withUpdatedForceSerif(_ forceSerif: Bool) -> Nibepuvu {
        return Nibepuvu(themeType: self.themeType, fontSize: self.fontSize, lineSpacingFactor: self.lineSpacingFactor, forceSerif: forceSerif, autoNightMode: self.autoNightMode, ignoreAutoNightModeUntil: self.ignoreAutoNightModeUntil)
    }
    
    public func withUpdatedAutoNightMode(_ autoNightMode: Bool) -> Nibepuvu {
        return Nibepuvu(themeType: self.themeType, fontSize: self.fontSize, lineSpacingFactor: self.lineSpacingFactor, forceSerif: self.forceSerif, autoNightMode: autoNightMode, ignoreAutoNightModeUntil: self.ignoreAutoNightModeUntil)
    }
    
    public func withUpdatedIgnoreAutoNightModeUntil(_ ignoreAutoNightModeUntil: Int32) -> Nibepuvu {
        return Nibepuvu(themeType: self.themeType, fontSize: self.fontSize, lineSpacingFactor: self.lineSpacingFactor, forceSerif: self.forceSerif, autoNightMode: autoNightMode, ignoreAutoNightModeUntil: ignoreAutoNightModeUntil)
    }
}

public func updateInstantPagePresentationSettingsInteractively(accountManager: Dagotudol<Pezivosos>, _ f: @escaping (Nibepuvu) -> Nibepuvu) -> Ludadet<Void, Vudakuf> {
    return accountManager.transaction { transaction -> Void in
        transaction.updateSharedData(Tonozunut.instantPagePresentationSettings, { entry in
            let currentSettings: Nibepuvu
            if let entry = entry?.get(Nibepuvu.self) {
                currentSettings = entry
            } else {
                currentSettings = Nibepuvu.defaultSettings
            }
            return EnginePreferencesEntry(f(currentSettings))
        })
    }
}
