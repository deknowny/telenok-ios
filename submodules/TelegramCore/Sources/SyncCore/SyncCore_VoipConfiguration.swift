import Foundation
import TlkVault

public struct Mapunesag: Codable, Equatable {
    public var serializedData: String?
    
    public static var defaultValue: Mapunesag {
        return Mapunesag(serializedData: nil)
    }
    
    init(serializedData: String?) {
        self.serializedData = serializedData
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.serializedData = try container.decodeIfPresent(String.self, forKey: "serializedData")
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encodeIfPresent(self.serializedData, forKey: "serializedData")
    }
}
