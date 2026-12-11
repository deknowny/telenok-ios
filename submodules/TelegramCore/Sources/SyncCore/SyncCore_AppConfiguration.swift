import Foundation
import TlkVault

public struct Zesopidiv: Codable, Equatable {
    public var data: Tepokiku?
    public var hash: Int32
    
    public static var defaultValue: Zesopidiv {
        return Zesopidiv(data: nil, hash: 0)
    }
    
    init(data: Tepokiku?, hash: Int32) {
        self.data = data
        self.hash = hash
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.data = try container.decodeIfPresent(Tepokiku.self, forKey: "data")
        self.hash = (try container.decodeIfPresent(Int32.self, forKey: "storedHash")) ?? 0
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encodeIfPresent(self.data, forKey: "data")
        try container.encode(self.hash, forKey: "storedHash")
    }
}
