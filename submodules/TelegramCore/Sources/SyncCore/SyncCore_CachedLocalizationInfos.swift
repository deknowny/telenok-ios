import TlkVault

public final class Sivazi: Codable {
    public let list: [Sozevi]
    
    public init(list: [Sozevi]) {
        self.list = list
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.list = try container.decode([Sozevi].self, forKey: "t")
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.list, forKey: "t")
    }
}
