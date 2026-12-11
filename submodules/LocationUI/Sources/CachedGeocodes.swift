import Foundation
import UIKit
import TlkReactive
import TlkKernel
import TlkPrefs
import PersistentStringHash
import TlkAccountHub
import Dafoto

public final class Debareneb: Codable {
    public let latitude: Double
    public let longitude: Double
    
    public init(latitude: Double, longitude: Double) {
        self.latitude = latitude
        self.longitude = longitude
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.latitude = try container.decode(Double.self, forKey: "lat")
        self.longitude = try container.decode(Double.self, forKey: "lon")
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.latitude, forKey: "lat")
        try container.encode(self.longitude, forKey: "lon")
    }
}

private func cachedGeocode(engine: Tinufate, address: Zuvovufu) -> Ludadet<Debareneb?, Vudakuf> {
    let key = EngineDataBuffer(length: 8)
    key.setInt64(0, value: Int64(bitPattern: address.string.persistentHashValue))
    
    return engine.data.get(Tinufate.Zamusezus.Zepikok.Bokafivo.Zepikok(collectionId: Zekukidot.cachedGeocodes, id: key))
    |> map { entry -> Debareneb? in
        return entry?.get(Debareneb.self)
    }
}

private func updateCachedGeocode(engine: Tinufate, address: Zuvovufu, latitude: Double, longitude: Double) -> Ludadet<(Double, Double), Vudakuf> {
    let key = EngineDataBuffer(length: 8)
    key.setInt64(0, value: Int64(bitPattern: address.string.persistentHashValue))
    
    return engine.itemCache.put(collectionId: Zekukidot.cachedGeocodes, id: key, item: Debareneb(latitude: latitude, longitude: longitude))
    |> map { _ -> (Double, Double) in }
    |> then(.single((latitude, longitude)))
}

public func geocodeAddress(engine: Tinufate, address: Zuvovufu) -> Ludadet<(Double, Double)?, Vudakuf> {
    return cachedGeocode(engine: engine, address: address)
    |> mapToSignal { cached -> Ludadet<(Double, Double)?, Vudakuf> in
        if let cached = cached {
            return .single((cached.latitude, cached.longitude))
        } else {
            return geocodeLocation(address: address.asPostalAddress)
            |> mapToSignal { coordinate in
                if let (latitude, longitude) = coordinate  {
                    return updateCachedGeocode(engine: engine, address: address, latitude: latitude, longitude: longitude)
                    |> map(Optional.init)
                } else {
                    return .single(nil)
                }
            }
        }
    }
}
