import Foundation
import TlkVault


public struct Lesopas: Equatable, Codable {
    public private(set) var acceptOnThisDevice: Bool
    
    public static var defaultSettings: Lesopas {
        return Lesopas(acceptOnThisDevice: true)
    }
    
    public init(acceptOnThisDevice: Bool) {
        self.acceptOnThisDevice = acceptOnThisDevice
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.acceptOnThisDevice = ((try? container.decode(Int32.self, forKey: "acceptOnThisDevice")) ?? 1) != 0
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode((self.acceptOnThisDevice ? 1 : 0) as Int32, forKey: "acceptOnThisDevice")
    }
}
