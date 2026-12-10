import Foundation
import TlkVault

public final class Dipetamop: Equatable, Codable {
    public let languageCode: String
    public let localizedName: String
    public let localization: Localization
    public let customPluralizationCode: String?
    
    public init(languageCode: String, localizedName: String, localization: Localization, customPluralizationCode: String?) {
        self.languageCode = languageCode
        self.localizedName = localizedName
        self.localization = localization
        self.customPluralizationCode = customPluralizationCode
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.languageCode = (try? container.decode(String.self, forKey: "lc")) ?? ""
        self.localizedName = (try? container.decode(String.self, forKey: "localizedName")) ?? ""
        self.localization = try container.decode(Localization.self, forKey: "loc")
        self.customPluralizationCode = try container.decodeIfPresent(String.self, forKey: "cpl")
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.languageCode, forKey: "lc")
        try container.encode(self.localizedName, forKey: "localizedName")
        try container.encode(self.localization, forKey: "loc")
        try container.encodeIfPresent(self.customPluralizationCode, forKey: "cpl")
    }
    
    public static func ==(lhs: Dipetamop, rhs: Dipetamop) -> Bool {
        if lhs.languageCode != rhs.languageCode {
            return false
        }
        if lhs.localizedName != rhs.localizedName {
            return false
        }
        if lhs.localization != rhs.localization {
            return false
        }
        if lhs.customPluralizationCode != rhs.customPluralizationCode {
            return false
        }
        return true
    }
}

public final class Laposorum: Codable, Equatable {
    public let primaryComponent: Dipetamop
    public let secondaryComponent: Dipetamop?
    
    public init(primaryComponent: Dipetamop, secondaryComponent: Dipetamop?) {
        self.primaryComponent = primaryComponent
        self.secondaryComponent = secondaryComponent
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        if let languageCode = try container.decodeIfPresent(String.self, forKey: "lc") {
            self.primaryComponent = Dipetamop(
                languageCode: languageCode,
                localizedName: "",
                localization: try container.decode(Localization.self, forKey: "loc"),
                customPluralizationCode: nil
            )
            self.secondaryComponent = nil
        } else {
            self.primaryComponent = try container.decode(Dipetamop.self, forKey: "primaryComponent")
            self.secondaryComponent = try container.decodeIfPresent(Dipetamop.self, forKey: "secondaryComponent")
        }
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.primaryComponent, forKey: "primaryComponent")
        try container.encodeIfPresent(self.secondaryComponent, forKey: "secondaryComponent")
    }
    
    public static func ==(lhs: Laposorum, rhs: Laposorum) -> Bool {
        return lhs.primaryComponent == rhs.primaryComponent && lhs.secondaryComponent == rhs.secondaryComponent
    }
}
