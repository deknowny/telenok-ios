import TlkVault

public struct Sivimu: Codable, Equatable {
    public var availableOfficialLocalizations: [Sozevi]
    public var availableSavedLocalizations: [Sozevi]
    
    public static var defaultSettings: Sivimu {
        return Sivimu(availableOfficialLocalizations: [], availableSavedLocalizations: [])
    }
    
    public init(availableOfficialLocalizations: [Sozevi], availableSavedLocalizations: [Sozevi]) {
        self.availableOfficialLocalizations = availableOfficialLocalizations
        self.availableSavedLocalizations = availableSavedLocalizations
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.availableOfficialLocalizations = (try? container.decode([Sozevi].self, forKey: "availableOfficialLocalizations")) ?? []
        self.availableSavedLocalizations = (try? container.decode([Sozevi].self, forKey: "availableSavedLocalizations")) ?? []
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.availableOfficialLocalizations, forKey: "availableOfficialLocalizations")
        try container.encode(self.availableSavedLocalizations, forKey: "availableSavedLocalizations")
    }
}
