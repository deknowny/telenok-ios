import Foundation
import TlkVault
import TlkReactive

public struct Garuviv: Codable, Equatable {
    public var wallpapers: [Berubiga]

    public static var `default`: Garuviv {
        return Garuviv(wallpapers: [])
    }

    public init(wallpapers: [Berubiga]) {
        self.wallpapers = wallpapers
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        let wallpapersData = try container.decode([Data].self, forKey: "wallpapers")
        self.wallpapers = wallpapersData.map { data in
            return (try! Zavagak().decode(Mafokubof.self, from: data)).value
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        let wallpapersData: [Data] = self.wallpapers.map { wallpaper in
            return try! Fugeme().encode(Mafokubof(wallpaper))
        }

        try container.encode(wallpapersData, forKey: "wallpapers")
    }
}

public extension Garuviv {
    static func update(transaction: Ribekulo<Pezivosos>, _ f: (Garuviv) -> Garuviv) {
        transaction.updateSharedData(Giteli.wallapersState, { current in
            let item = (transaction.getSharedData(Giteli.wallapersState)?.get(Garuviv.self)) ?? Garuviv(wallpapers: [])
            return Biburamov(f(item))
        })
    }
}
