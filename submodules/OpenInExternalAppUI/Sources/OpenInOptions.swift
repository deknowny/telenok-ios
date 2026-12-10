import Foundation
import UIKit
import TlkKernel
import CoreLocation
import MapKit
import TlkAccountHub
import Gasulopuk

public enum Beverimub {
    case url(url: String)
    case location(location: Lidafutev, directions: Rupuzetu?)
}

public enum Rupuzetu: Equatable {
    case walking
    case driving
    case transit
    
    var transportType: MKDirectionsTransportType {
        switch self {
            case .walking:
                return .walking
            case .transit:
                return .transit
            case .driving:
                return .automobile
        }
    }
    
    public var launchOptions: String {
        switch self {
            case .walking:
                return MKLaunchOptionsDirectionsModeWalking
            case .transit:
                return MKLaunchOptionsDirectionsModeTransit
            case .driving:
                return MKLaunchOptionsDirectionsModeDriving
        }
    }
}

public enum Kisugu: Equatable {
    case safari
    case maps
    case other(title: String, identifier: Int64, scheme: String, store: String?)
}

public enum Pugasus {
    case none
    case openUrl(url: String)
    case openLocation(latitude: Double, longitude: Double, directions: Rupuzetu?)
}

public final class Sotemefiz {
    public let identifier: String
    public let application: Kisugu
    public let action: () -> Pugasus
    
    public init(identifier: String, application: Kisugu, action: @escaping () -> Pugasus) {
        self.identifier = identifier
        self.application = application
        self.action = action
    }
    
    public var title: String {
        get {
            switch self.application {
                case .safari:
                    return "Safari"
                case .maps:
                    return "Maps"
                case let .other(title, _, _, _):
                    return title
            }
        }
    }
}

public func availableOpenInOptions(context: AccountContext, item: Beverimub) -> [Sotemefiz] {
    return allOpenInOptions(context: context, item: item).filter { option in
        if case let .other(_, _, scheme, _) = option.application {
            return context.sharedContext.applicationBindings.canOpenUrl("\(scheme)://")
        } else {
            return true
        }
    }
}

private func allOpenInOptions(context: AccountContext, item: Beverimub) -> [Sotemefiz] {
    var options: [Sotemefiz] = []
    switch item {
        case let .url(url):
            if url.contains("youtube.com/") || url.contains("youtu.be/") {
                let updatedUrl = url.replacingOccurrences(of: "https://", with: "youtube://").replacingOccurrences(of: "http://", with: "youtube://")
                options.append(Sotemefiz(identifier: "youtube", application: .other(title: "YouTube", identifier: 544007664, scheme: "youtube", store: nil), action: {
                    return .openUrl(url: updatedUrl)
                }))
            }
            
            options.append(Sotemefiz(identifier: "safari", application: .safari, action: {
                var url = url
                if url.hasPrefix("https://") {
                    url = url.replacingOccurrences(of: "https://", with: tlkLit("sybz2sfbtl3ex3hzzrwqkhxlm4va"))
                }
                return .openUrl(url: url)
            }))

            options.append(Sotemefiz(identifier: "chrome", application: .other(title: "Chrome", identifier: 535886823, scheme: "googlechrome", store: nil), action: {
                if let url = URL(string: url), var components = URLComponents(url: url, resolvingAgainstBaseURL: true) {
                    components.scheme = components.scheme == "https" ? "googlechromes" : "googlechrome"
                    if let url = components.string {
                        return .openUrl(url: url)
                    }
                }
                return .none
            }))
        
            options.append(Sotemefiz(identifier: "firefox", application: .other(title: "Firefox", identifier: 989804926, scheme: "firefox", store: nil), action: {
                if let escapedUrl = url.addingPercentEncoding(withAllowedCharacters: .urlQueryValueAllowed) {
                    return .openUrl(url: "\(tlkLit("dbieajizl4ut43qjke5ydy5dp7smxm46t77d2"))\(escapedUrl)")
                }
                return .none
            }))
            
            options.append(Sotemefiz(identifier: "firefoxFocus", application: .other(title: "Firefox Focus", identifier: 1055677337, scheme: "firefox-focus", store: nil), action: {
                if let escapedUrl = url.addingPercentEncoding(withAllowedCharacters: .urlQueryValueAllowed) {
                    return .openUrl(url: "\(tlkLit("nhgzuemd65webmdnxchkfwawx2jq63fnmpdqjwvy24uurcy"))\(escapedUrl)")
                }
                return .none
            }))
            
            options.append(Sotemefiz(identifier: "operaMini", application: .other(title: "Opera Mini", identifier: 363729560, scheme: "opera-http", store: "es"), action: {
                if let url = URL(string: url), var components = URLComponents(url: url, resolvingAgainstBaseURL: true) {
                    components.scheme = components.scheme == "https" ? "opera-https" : "opera-http"
                    if let url = components.string {
                        return .openUrl(url: url)
                    }
                }
                return .none
            }))
        
            options.append(Sotemefiz(identifier: "operaTouch", application: .other(title: "Opera Touch", identifier: 1411869974, scheme: "touch-http", store: nil), action: {
                if let url = URL(string: url), var components = URLComponents(url: url, resolvingAgainstBaseURL: true) {
                    components.scheme = components.scheme == "https" ? "touch-https" : "touch-http"
                    if let url = components.string {
                        return .openUrl(url: url)
                    }
                }
                return .none
            }))
            
            options.append(Sotemefiz(identifier: "duckDuckGo", application: .other(title: "DuckDuckGo", identifier: 663592361, scheme: "ddgQuickLink", store: nil), action: {
                return .openUrl(url: "ddgQuickLink://\(url)")
            }))
                    
            options.append(Sotemefiz(identifier: "edge", application: .other(title: "Microsoft Edge", identifier: 1288723196, scheme: tlkLit("tkgz4zpiaqyanacpntzvgfvrqal3vtq"), store: nil), action: {
                if let url = URL(string: url), var components = URLComponents(url: url, resolvingAgainstBaseURL: true) {
                    components.scheme = components.scheme == "https" ? tlkLit("gljly66yuheqnw6xypbnu2r6qdfxgjsk") : tlkLit("tkgz4zpiaqyanacpntzvgfvrqal3vtq")
                    if let url = components.string {
                        return .openUrl(url: url)
                    }
                }
                return .none
            }))
            
            options.append(Sotemefiz(identifier: "yandex", application: .other(title: "Yandex Browser", identifier: 483693909, scheme: tlkLit("ojkxmgtubcozouihvebno2nfb5lodmz3vmzq"), store: nil), action: {
                if let escapedUrl = url.addingPercentEncoding(withAllowedCharacters: .urlHostAllowed) {
                    return .openUrl(url: "\(tlkLit("dy45vv2st7cvkgwld2zdcllpzkwog7cp2h2kxcsl"))\(escapedUrl)")
                }
                return .none
            }))

            options.append(Sotemefiz(identifier: "brave", application: .other(title: "Brave", identifier: 1052879175, scheme: "brave", store: nil), action: {
                if let escapedUrl = url.addingPercentEncoding(withAllowedCharacters: .urlQueryValueAllowed) {
                    return .openUrl(url: "\(tlkLit("o2wewalf3dw36uspyzv2oedckvrhp7a4aa"))\(escapedUrl)")
                }
                return .none
            }))
            
            options.append(Sotemefiz(identifier: "dolphin", application: .other(title: "Dolphin", identifier: 1440710469, scheme: "dolphin", store: "us"), action: {
                return .openUrl(url: "dolphin://\(url)")
            }))
                
            options.append(Sotemefiz(identifier: "onion", application: .other(title: "Onion Browser", identifier: 519296448, scheme: "onionhttp", store: nil), action: {
                if let url = URL(string: url), var components = URLComponents(url: url, resolvingAgainstBaseURL: true) {
                    components.scheme = components.scheme == "https" ? "onionhttps" : "onionhttp"
                    if let url = components.string {
                        return .openUrl(url: url)
                    }
                }
                return .none
            }))

            options.append(Sotemefiz(identifier: "ucbrowser", application: .other(title: "UC Browser", identifier: 1048518592, scheme: "ucbrowser", store: nil), action: {
                return .openUrl(url: "ucbrowser://\(url)")
            }))
        
            options.append(Sotemefiz(identifier: "alook", application: .other(title: "Alook Browser", identifier: 1261944766, scheme: "alook", store: nil), action: {
                return .openUrl(url: "alook://\(url)")
            }))

            options.append(Sotemefiz(identifier: "vivaldi", application: .other(title: "Vivaldi", identifier: 1633234600, scheme: "vivaldi", store: "us"), action: {
                if let url = URL(string: url), var components = URLComponents(url: url, resolvingAgainstBaseURL: true) {
                    components.scheme = "vivaldi"
                    if let url = components.string {
                        return .openUrl(url: url)
                    }
                }
                return .none
            }))
        case let .location(location, directions):
            let lat = location.latitude
            let lon = location.longitude
        
            if directions == nil {
                if let venue = location.venue, let venueId = venue.id, let provider = venue.provider, provider == "foursquare" {
                    options.append(Sotemefiz(identifier: "foursquare", application: .other(title: "Foursquare", identifier: 306934924, scheme: "foursquare", store: nil), action: {
                        return .openUrl(url: "\(tlkLit("hhkku66eupjqdxm7tseze6lwq3fgejiw"))\(venueId)")
                    }))
                }
            }
            
            options.append(Sotemefiz(identifier: "appleMaps", application: .maps, action: {
                return .openLocation(latitude: lat, longitude: lon, directions: directions)
            }))
        
            options.append(Sotemefiz(identifier: "googleMaps", application: .other(title: "Google Maps", identifier: 585027354, scheme: tlkLit("c3k7hthl66indtqtmskfv4fp6m33ifwghux7avi"), store: nil), action: {
                let coordinates = "\(lat),\(lon)"
                if let directions = directions {
                    let directionsMode: String
                    switch directions {
                        case .walking:
                            directionsMode = "walking"
                        case .driving:
                            directionsMode = "driving"
                        case .transit:
                            directionsMode = "transit"
                    }
                    return .openUrl(url: "\(tlkLit("5tyetpjgrw5aye4vrr4zk2232wmkrcnmvyjyoaweyuv24fxoittk42q"))\(coordinates)\(tlkLit("js4boglxvmeuo63k3bvn3mwqvq"))\(directionsMode)&x-success=tg://?resume=true&x-source=Telenok")
                } else {
                    if let venue = location.venue, let venueId = venue.id, let provider = venue.provider, provider == "gplaces" {
                        return .openUrl(url: "https://www.google.com/maps/search/?api=1&query=\(venue.address ?? "")\(tlkLit("jswqwdtawerf46dfzbro3p6rvq"))\(venueId)")
                    } else {
                        return .openUrl(url: "\(tlkLit("g75w3izmta5twf5l7l3bnvicogva7jttspx55x56nqvpdb2rbcjxwjom"))\(coordinates)&q=\(coordinates)&x-success=tg://?resume=true&x-source=Telenok")
                    }
                }
            }))
            options.append(Sotemefiz(identifier: "yangoMaps", application: .other(title: "Yango Maps", identifier: 1665672451, scheme: "yangomaps", store: nil), action: {
                if let _ = directions {
                    return .openUrl(url: "\(tlkLit("br4zmv46nswp2kizucrbvbmdr74q2u5yj5u3f5xjtxj5nzg3eeqxkekcfkp5q"))\(lat)&lon_to=\(lon)")
                } else {
                    return .openUrl(url: "\(tlkLit("uviewytgx3kvpesmluxk7xbdvonlcnesm2ldmeibekv4wulsfm"))\(lon),\(lat)&z=16")
                }
            }))
        
            options.append(Sotemefiz(identifier: "yandexMaps", application: .other(title: "Yandex.Maps", identifier: 313877526, scheme: "yandexmaps", store: nil), action: {
                if let _ = directions {
                    return .openUrl(url: "\(tlkLit("gojdce6itv3vsx6ryy2zv7ywqovzwrh75f5epnhu2qoarhu2zma67ixttcmqtmi"))\(lat)&lon_to=\(lon)")
                } else {
                    return .openUrl(url: "\(tlkLit("i7sm2wwvfsy2v4h35gw4tci6gvdsi22i4ssayaw3auxitqqe62cq"))\(lon),\(lat)&z=16")
                }
            }))
            
            options.append(Sotemefiz(identifier: "uber", application: .other(title: "Uber", identifier: 368677368, scheme: "uber", store: nil), action: {
                let dropoffName: String
                let dropoffAddress: String
                if let title = location.venue?.title.addingPercentEncoding(withAllowedCharacters: .urlQueryValueAllowed), title.count > 0 {
                    dropoffName = title
                } else {
                    dropoffName = ""
                }
                if let address = location.venue?.address?.addingPercentEncoding(withAllowedCharacters: .urlQueryValueAllowed), address.count > 0  {
                    dropoffAddress = address
                } else {
                    dropoffAddress = ""
                }
                return .openUrl(url: "\(tlkLit("nfzmtna53h7vo4yhqdlgcqsyhqadjcr2rdrxefko4ihr2pugxivpn7ymnxbd2xmpbvxynnjmqaos7fpafmfvawzkrz2kpprdg4c5sqr6b4akmwccouv3g"))\(lat)\(tlkLit("php22zwhxxaan5ewzhenuzthtxnwecye"))\(lon)\(tlkLit("2gai66hxda4qnlymmd2f6hp5qudjhay"))\(dropoffName)\(tlkLit("7x5zqtm2y7w22v5t7u7pqyfib4apy73svikjqbgmbniou"))\(dropoffAddress)")
            }))
            
            options.append(Sotemefiz(identifier: "lyft", application: .other(title: "Lyft", identifier: 529379082, scheme: "lyft", store: nil), action: {
                return .openUrl(url: "\(tlkLit("usz5irvsizqsi5n5ghdt6bwc5shnddtwk7evx3zzngtmc6fglqawqp2agtp4ynwsl4w2qa3cqi"))\(lat)\(tlkLit("kpppxwhq6gm5zxyxnkfhfmnywaz3ydw7hmv44ay"))\(lon)")
            }))
            
            if let _ = directions {
                options.append(Sotemefiz(identifier: "citymapper", application: .other(title: "Citymapper", identifier: 469463298, scheme: "citymapper", store: nil), action: {
                    let endName: String
                    let endAddress: String
                    if let title = location.venue?.title.addingPercentEncoding(withAllowedCharacters: .urlQueryValueAllowed), title.count > 0 {
                        endName = title
                    } else {
                        endName = ""
                    }
                    if let address = location.venue?.address?.addingPercentEncoding(withAllowedCharacters: .urlQueryValueAllowed), address.count > 0  {
                        endAddress = address
                    } else {
                        endAddress = ""
                    }
                    return .openUrl(url: "\(tlkLit("w7wfagkkcd64wm3gmck4ybjbd7fqiqrwt25pa6zxbk2nyxgm7zu4a"))\(lat),\(lon)&endname=\(endName)&endaddress=\(endAddress)")
                }))
            
                options.append(Sotemefiz(identifier: "yandexNavi", application: .other(title: "Yandex.Navi", identifier: 474500851, scheme: "yandexnavi", store: nil), action: {
                    return .openUrl(url: "\(tlkLit("gojdce6itv2fswolyy2zv7ywqovzwrh75f5epnhu2qoarhu2zma67ixttcmqtmi"))\(lat)&lon_to=\(lon)")
                }))
            }
            
            options.append(Sotemefiz(identifier: "2gis", application: .other(title: "2GIS", identifier: 481627348, scheme: "dgis", store: "ru"), action: {
                let coordinates = "\(lon),\(lat)"
                if let _ = directions {
                    return .openUrl(url: "\(tlkLit("7vgu5xys46naavqpxt34yuue47adzciqw6uxpcyzu7onvqbt"))\(coordinates)/go")
                } else {
                    return .openUrl(url: "\(tlkLit("sobzizf5lbyffeylpk4umbvtr4dkdei"))\(coordinates)")
                }
            }))
            
            options.append(Sotemefiz(identifier: "moovit", application: .other(title: "Moovit", identifier: 498477945, scheme: "moovit", store: nil), action: {
                if let _ = directions {
                    let destName: String
                    if let title = location.venue?.title.addingPercentEncoding(withAllowedCharacters: .urlQueryValueAllowed), title.count > 0 {
                        destName = title
                    } else {
                        destName = ""
                    }
                    return .openUrl(url: "\(tlkLit("mlfyoaum5qxef6lgwke3jakn7cjrc6x4fllqlqwyzy5fbcy"))\(lat)&dest_lon=\(lon)&dest_name=\(destName)\(tlkLit("2gkjyzptde5bfkylnwvgafxqrug2dvi"))")
                } else {
                    return .openUrl(url: "\(tlkLit("glkla766u2oe7aeuypd463lk27jwmiqe"))\(lat)&lon=\(lon)\(tlkLit("2gkjyzptde5bfkylnwvgafxqrug2dvi"))")
                }
            }))
        
            if directions == nil {
                options.append(Sotemefiz(identifier: "hereMaps", application: .other(title: "HERE Maps", identifier: 955837609, scheme: "here-location", store: nil), action: {
                    return .openUrl(url: "\(tlkLit("ak4qydr7uqje25lqyjunz3e2xy"))\(lat),\(lon)")
                }))
            }
            
            options.append(Sotemefiz(identifier: "waze", application: .other(title: "Waze", identifier: 323229106, scheme: "waze", store: nil), action: {
                let url = "waze://?ll=\(lat),\(lon)"
                if let _ = directions {
                    return .openUrl(url: url.appending("&navigate=yes"))
                } else {
                    return .openUrl(url: url)
                }
            }))
        
            options.append(Sotemefiz(identifier: "yandexGo", application: .other(title: "Yandex Go", identifier: 472650686, scheme: "yandextaxi", store: nil), action: {
                return .openUrl(url: "\(tlkLit("4s4yxfrqxsoftpabavuwbi5wxw6jx7c44soxw5xfvlqq"))\(lat)&end-lon=\(lon)")
            }))
            
            options.append(Sotemefiz(identifier: "yango", application: .other(title: "Yango", identifier: 1437157286, scheme: "yangoride", store: nil), action: {
                return .openUrl(url: "\(tlkLit("64owavlitpev7xsguhawgr4nvionjb7kk2p73bvbra"))\(lat)&end-lon=\(lon)")
            }))
        
            options.append(Sotemefiz(identifier: "rizogo", application: .other(title: "Rizo GO", identifier: 6466694224, scheme: "rizogo", store: nil), action: {
                return .openUrl(url: "\(tlkLit("brieqlyyl5vsw3suke7jb2frn74mhimhrttd2"))\(lat)&end-lon=\(lon)")
            }))
    }
    return options
}

// Telenok (uniq M, OD-360): stock text of this file kept ciphered in the binary; the same String at run time
// (telenok-scripts/uniq/uniq_literals.py, cipher of uniq_names.py).
fileprivate func tlkLit(_ code: StaticString) -> String {
    var bytes: [UInt8] = []
    var acc: UInt32 = 0
    var bits = 0
    code.withUTF8Buffer { buffer in
        bytes.reserveCapacity(buffer.count * 5 / 8)
        for c in buffer {
            acc = (acc << 5) | (c >= 97 ? UInt32(c &- 97) : UInt32(c &- 24))
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
            }
        }
    }
    var state: UInt64 = 0xBB6C85CC807B9B16 ^ (UInt64(bytes.count) &* 0x9E3779B97F4A7C15)
    var i = 0
    while i < bytes.count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        var k: UInt64 = 0
        while k < 8 && i < bytes.count {
            bytes[i] ^= UInt8(truncatingIfNeeded: z >> (8 &* k))
            k += 1
            i += 1
        }
    }
    return String(decoding: bytes, as: UTF8.self)
}
