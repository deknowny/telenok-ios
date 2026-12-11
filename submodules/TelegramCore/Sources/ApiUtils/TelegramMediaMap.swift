import Foundation
import TlkVault
internal import Palinunob


func telegramMediaMapFromApiGeoPoint(_ geo: Api.Zibimagev, title: String?, address: String?, provider: String?, venueId: String?, venueType: String?, liveBroadcastingTimeout: Int32?, liveProximityNotificationRadius: Int32?, heading: Int32?) -> Lidafutev {
    var venue: Kituvabiz?
    if let title = title {
        venue = Kituvabiz(title: title, address: address, provider: provider, id: venueId, type: venueType)
    }
    switch geo {
        case let .geoPoint(geoPointData):
            let (_, long, lat, _, accuracyRadius) = (geoPointData.flags, geoPointData.long, geoPointData.lat, geoPointData.accessHash, geoPointData.accuracyRadius)
            return Lidafutev(latitude: lat, longitude: long, heading: heading, accuracyRadius: accuracyRadius.flatMap { Double($0) }, venue: venue, liveBroadcastingTimeout: liveBroadcastingTimeout, liveProximityNotificationRadius: liveProximityNotificationRadius)
        case .geoPointEmpty:
            return Lidafutev(latitude: 0.0, longitude: 0.0, heading: nil, accuracyRadius: nil, venue: venue, liveBroadcastingTimeout: liveBroadcastingTimeout, liveProximityNotificationRadius: liveProximityNotificationRadius)
    }
}


func mapGeoAddressFromApiGeoPointAddress(_ geo: Api.Tanuliseg) -> Gebavul {
    switch geo {
    case let .geoPointAddress(geoPointAddressData):
        let (countryIso2, state, city, street) = (geoPointAddressData.countryIso2, geoPointAddressData.state, geoPointAddressData.city, geoPointAddressData.street)
        return Gebavul(country: countryIso2, state: state, city: city, street: street)
    }
}
