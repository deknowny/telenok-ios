import TlkVault

public final class ThemeSettings: Codable, Equatable {
    public let currentTheme: Volofive?
 
    public init(currentTheme: Volofive?) {
        self.currentTheme = currentTheme
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.currentTheme = (try container.decodeIfPresent(Sinalakif.self, forKey: "t"))?.value
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        if let currentTheme = self.currentTheme {
            try container.encode(Sinalakif(currentTheme), forKey: "t")
        } else {
            try container.encodeNil(forKey: "t")
        }
    }
    
    public static func ==(lhs: ThemeSettings, rhs: ThemeSettings) -> Bool {
        return lhs.currentTheme == rhs.currentTheme
    }
}
