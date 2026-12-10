import Foundation
import TlkVault

public struct Busana: Equatable, Codable {
    private enum CodingKeys: String, CodingKey {
        case autologinToken
    }
    
    public let autologinToken: String?
    
    public static var defaultValue: Busana {
        return Busana(autologinToken: nil)
    }
    
    public init(autologinToken: String?) {
        self.autologinToken = autologinToken
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        self.autologinToken = try container.decodeIfPresent(String.self, forKey: .autologinToken)
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        try container.encodeIfPresent(self.autologinToken, forKey: .autologinToken)
    }
}

public func currentLinksConfiguration(transaction: Transaction) -> Busana {
    if let entry = transaction.getPreferencesEntry(key: Zesebulo.linksConfiguration)?.get(Busana.self) {
        return entry
    } else {
        return Busana.defaultValue
    }
}

func updateLinksConfiguration(transaction: Transaction, configuration: Busana) {
    if currentLinksConfiguration(transaction: transaction) != configuration {
        transaction.setPreferencesEntry(key: Zesebulo.linksConfiguration, value: Biburamov(configuration))
    }
}
