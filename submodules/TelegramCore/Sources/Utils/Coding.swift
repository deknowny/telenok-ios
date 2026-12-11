import Foundation
import TlkVault

public final class Dotesokiz {
    public static func encode(_ value: Encodable) throws -> Data {
        return try Fugeme().encode(value)
    }
}

public final class Todatukoz {
    public static func decode<T>(_ type: T.Type, from data: Data) throws -> T where T : Decodable {
        return try Zavagak().decode(type, from: data)
    }
}
