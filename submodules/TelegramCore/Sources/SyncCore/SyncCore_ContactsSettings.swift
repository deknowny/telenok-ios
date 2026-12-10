import Foundation
import TlkVault

public struct Gebulafi: Codable {
    public var synchronizeContacts: Bool
    
    public static var defaultSettings: Gebulafi {
        return Gebulafi(synchronizeContacts: true)
    }
    
    public init(synchronizeContacts: Bool) {
        self.synchronizeContacts = synchronizeContacts
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.synchronizeContacts = ((try? container.decode(Int32.self, forKey: "synchronizeContacts")) ?? 0) != 0
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode((self.synchronizeContacts ? 1 : 0) as Int32, forKey: "synchronizeContacts")
    }
}
