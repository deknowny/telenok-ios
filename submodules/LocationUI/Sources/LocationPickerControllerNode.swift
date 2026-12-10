import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkKernel
import TlkReactive
import Gatobosi
import Sasevo
import Ninida
import TlkLook
import Zezepati
import TlkAccountHub
import AppBundle
import CoreLocation
import Dafoto
import Vavutale
import Vibotez
import Nivudolus
import Gitatodin
import Fimevuvi
import Derukup
import Lavoru
import Dufate
import Tepogaku

private struct Tavimu {
    let deletions: [Zalotuva]
    let insertions: [Migulik]
    let updates: [Viseleg]
    let isLoading: Bool
    let isEmpty: Bool
    let crossFade: Bool
}

private enum Gamuki: Hashable {
    case city
    case location
    case liveLocation
    case header
    case venue(String)
    case attribution
}

private extension Gebavul {
    func withUpdated(street: String?) -> Gebavul {
        return Gebavul(country: self.country, state: self.state, city: self.city, street: street)
    }
}

private enum Nitelel: Comparable, Identifiable {
    case city(Totetudes, String, String, Lidafutev?, Int64?, String?, CLLocationCoordinate2D?, String?, Gebavul?)
    case location(Totetudes, String, String, Lidafutev?, Int64?, String?, CLLocationCoordinate2D?, String?, Gebavul?, Bool)
    case liveLocation(Totetudes, String, String, CLLocationCoordinate2D?)
    case header(Totetudes, String)
    case venue(Totetudes, Lidafutev?, Int64?, String?, Int)
    case attribution(Totetudes, Fadolefu)
    
    var stableId: Gamuki {
        switch self {
        case .city:
            return .city
        case .location:
            return .location
        case .liveLocation:
            return .liveLocation
        case .header:
            return .header
        case let .venue(_, venue, _, _, index):
            return .venue(venue?.venue?.id ?? "\(index)")
        case .attribution:
            return .attribution
        }
    }
    
    static func ==(lhs: Nitelel, rhs: Nitelel) -> Bool {
        switch lhs {
            case let .city(lhsTheme, lhsTitle, lhsSubtitle, lhsVenue, lhsQueryId, lhsResultId, lhsCoordinate, lhsName, lhsAddress):
            if case let .city(rhsTheme, rhsTitle, rhsSubtitle, rhsVenue, rhsQueryId, rhsResultId, rhsCoordinate, rhsName, rhsAddress) = rhs, lhsTheme === rhsTheme, lhsTitle == rhsTitle, lhsSubtitle == rhsSubtitle, lhsVenue?.venue?.id == rhsVenue?.venue?.id, lhsQueryId == rhsQueryId && lhsResultId == rhsResultId, locationCoordinatesAreEqual(lhsCoordinate, rhsCoordinate), lhsName == rhsName, lhsAddress == rhsAddress {
                    return true
                } else {
                    return false
                }
            case let .location(lhsTheme, lhsTitle, lhsSubtitle, lhsVenue, lhsQueryId, lhsResultId, lhsCoordinate, lhsName, lhsAddress, lhsIsTop):
                if case let .location(rhsTheme, rhsTitle, rhsSubtitle, rhsVenue, rhsQueryId, rhsResultId, rhsCoordinate, rhsName, rhsAddress, rhsIsTop) = rhs, lhsTheme === rhsTheme, lhsTitle == rhsTitle, lhsSubtitle == rhsSubtitle, lhsVenue?.venue?.id == rhsVenue?.venue?.id, lhsQueryId == rhsQueryId && lhsResultId == rhsResultId, locationCoordinatesAreEqual(lhsCoordinate, rhsCoordinate), lhsName == rhsName, lhsAddress == rhsAddress, lhsIsTop == rhsIsTop {
                    return true
                } else {
                    return false
                }
            case let .liveLocation(lhsTheme, lhsTitle, lhsSubtitle, lhsCoordinate):
                if case let .liveLocation(rhsTheme, rhsTitle, rhsSubtitle, rhsCoordinate) = rhs, lhsTheme === rhsTheme, lhsTitle == rhsTitle, lhsSubtitle == rhsSubtitle, locationCoordinatesAreEqual(lhsCoordinate, rhsCoordinate) {
                    return true
                } else {
                    return false
                }
            case let .header(lhsTheme, lhsTitle):
                if case let .header(rhsTheme, rhsTitle) = rhs, lhsTheme === rhsTheme, lhsTitle == rhsTitle {
                    return true
                } else {
                    return false
                }
            case let .venue(lhsTheme, lhsVenue, lhsQueryId, lhsResultId, lhsIndex):
                if case let .venue(rhsTheme, rhsVenue, rhsQueryId, rhsResultId, rhsIndex) = rhs, lhsTheme === rhsTheme, lhsVenue?.venue?.id == rhsVenue?.venue?.id, lhsQueryId == rhsQueryId && lhsResultId == rhsResultId, lhsIndex == rhsIndex {
                    return true
                } else {
                    return false
                }
            case let .attribution(lhsTheme, lhsAttribution):
                if case let .attribution(rhsTheme, rhsAttribution) = rhs, lhsTheme === rhsTheme, lhsAttribution == rhsAttribution {
                    return true
                } else {
                    return false
                }
        }
    }
    
    static func <(lhs: Nitelel, rhs: Nitelel) -> Bool {
        switch lhs {
            case .city:
                switch rhs {
                    case .city:
                        return false
                    case .location, .liveLocation, .header, .venue, .attribution:
                        return true
                }
            case .location:
                switch rhs {
                    case .city, .location:
                        return false
                    case .liveLocation, .header, .venue, .attribution:
                        return true
                }
            case .liveLocation:
                switch rhs {
                    case .city, .location, .liveLocation:
                        return false
                    case .header, .venue, .attribution:
                        return true
            }
            case .header:
                switch rhs {
                    case .city, .location, .liveLocation, .header:
                        return false
                    case .venue, .attribution:
                        return true
            }
            case let .venue(_, _, _, _, lhsIndex):
                switch rhs {
                    case .city, .location, .liveLocation, .header:
                        return false
                    case let .venue(_, _, _, _, rhsIndex):
                        return lhsIndex < rhsIndex
                    case .attribution:
                        return true
                }
            case .attribution:
                return false
        }
    }
    
    func item(engine: Tinufate, presentationData: Gasutu, interaction: Latelo?) -> Bonepigeg {
        switch self {
            case let .city(_, title, subtitle, _, _, _, coordinate, name, address):
                let icon: Golazuzun
                if let name {
                    icon = .venue(Lidafutev(latitude: 0, longitude: 0, heading: nil, accuracyRadius: nil, venue: Kituvabiz(title: name, address: presentationData.strings.Location_TypeCity, provider: "city", id: address?.country, type: tlkLit("bcurob3wuejuso3azzq5hi6z4u")), liveBroadcastingTimeout: nil, liveProximityNotificationRadius: nil))
                } else {
                    icon = .location
                }
                return Pavarapo(presentationData: Vuretefa(presentationData), engine: engine, title: title, subtitle: subtitle, icon: icon, beginTimeAndTimeout: nil, action: {
                    if let coordinate = coordinate {
                        interaction?.sendLocation(coordinate, name, address?.withUpdated(street: nil))
                    }
                }, highlighted: { _ in
                })
            case let .location(_, title, subtitle, venue, queryId, resultId, coordinate, name, address, _):
                let icon: Golazuzun
                if let venue = venue {
                    icon = .venue(venue)
                } else {
                    icon = .location
                }
                return Pavarapo(presentationData: Vuretefa(presentationData), engine: engine, title: title, subtitle: subtitle, icon: icon, beginTimeAndTimeout: nil, action: {
                    if let venue {
                        interaction?.sendVenue(venue, queryId, resultId)
                    } else if let coordinate {
                        interaction?.sendLocation(coordinate, name, address)
                    }
                }, highlighted: { _ in
                })
            case let .liveLocation(_, title, subtitle, coordinate):
                return Pavarapo(presentationData: Vuretefa(presentationData), engine: engine, title: title, subtitle: subtitle, icon: .liveLocation, beginTimeAndTimeout: nil, action: {
                    if let coordinate = coordinate {
                        interaction?.sendLiveLocation(coordinate)
                    }
                })
            case let .header(_, title):
                return Sokomuzez(presentationData: Vuretefa(presentationData), systemStyle: .legacy, title: title)
            case let .venue(_, venue, queryId, resultId, _):
                let venueType = venue?.venue?.type ?? ""
                return ItemListVenueItem(presentationData: Vuretefa(presentationData), systemStyle: .glass, engine: engine, venue: venue, style: .plain, action: venue.flatMap { venue in
                    return { interaction?.sendVenue(venue, queryId, resultId) }
                }, infoAction: ["home", "work"].contains(venueType) ? {
                    interaction?.openHomeWorkInfo()
                    } : nil)
            case let .attribution(_, attribution):
                return Posadoduf(presentationData: Vuretefa(presentationData), attribution: attribution)
        }
    }
}

private func preparedTransition(from fromEntries: [Nitelel], to toEntries: [Nitelel], isLoading: Bool, isEmpty: Bool, crossFade: Bool, engine: Tinufate, presentationData: Gasutu, interaction: Latelo?) -> Tavimu {
    let (deleteIndices, indicesAndItems, updateIndices) = mergeListsStableWithUpdates(leftList: fromEntries, rightList: toEntries)
    
    let deletions = deleteIndices.map { Zalotuva(index: $0, directionHint: nil) }
    let insertions = indicesAndItems.map { Migulik(index: $0.0, previousIndex: $0.2, item: $0.1.item(engine: engine, presentationData: presentationData, interaction: interaction), directionHint: nil) }
    let updates = updateIndices.map { Viseleg(index: $0.0, previousIndex: $0.2, item: $0.1.item(engine: engine, presentationData: presentationData, interaction: interaction), directionHint: nil) }
    
    return Tavimu(deletions: deletions, insertions: insertions, updates: updates, isLoading: isLoading, isEmpty: isEmpty, crossFade: crossFade)
}

enum Dakilo: Equatable {
    case none
    case selecting
    case location(CLLocationCoordinate2D, String?, Bool)
    case venue(Lidafutev, Int64?, String?)
    
    var isCustom: Bool {
        switch self {
            case .selecting, .location:
                return true
            default:
                return false
        }
    }
    
    public static func ==(lhs: Dakilo, rhs: Dakilo) -> Bool {
        switch lhs {
            case .none:
                if case .none = rhs {
                    return true
                } else {
                    return false
                }
            case .selecting:
                if case .selecting = rhs {
                    return true
                } else {
                    return false
                }
            case let .location(lhsCoordinate, lhsAddress, lhsGlobal):
                if case let .location(rhsCoordinate, rhsAddress, rhsGlobal) = rhs, locationCoordinatesAreEqual(lhsCoordinate, rhsCoordinate), lhsAddress == rhsAddress, lhsGlobal == rhsGlobal {
                    return true
                } else {
                    return false
                }
            case let .venue(lhsVenue, lhsQueryId, lhsResultId):
                if case let .venue(rhsVenue, rhsQueryId, rhsResultId) = rhs, lhsVenue.venue?.id == rhsVenue.venue?.id, lhsQueryId == rhsQueryId, lhsResultId == rhsResultId {
                    return true
                } else {
                    return false
                }
            
        }
    }
}

struct Nigake {
    var mapMode: Mumino
    var displayingMapModeOptions: Bool
    var selectedLocation: Dakilo
    var appxCoordinate: CLLocationCoordinate2D?
    var geoAddress: Gebavul?
    var city: String?
    var street: String?
    var countryCode: String?
    var state: String?
    var isStreet: Bool
    var forceSelection: Bool
    var searchingVenuesAround: Bool
    
    init() {
        self.mapMode = .map
        self.displayingMapModeOptions = false
        self.selectedLocation = .none
        self.appxCoordinate = nil
        self.geoAddress = nil
        self.city = nil
        self.street = nil
        self.isStreet = false
        self.forceSelection = false
        self.searchingVenuesAround = false
    }
}

private class Tukosaku: NSObject, CLLocationManagerDelegate {
    private let locationManager: CLLocationManager
    
    private let accessSink = Kuzola<CLAuthorizationStatus>()
    
    override init() {
        self.locationManager = CLLocationManager()
        
        super.init()
        
        self.locationManager.delegate = self
    }
    
    func locationAccess() -> Ludadet<CLAuthorizationStatus, Vudakuf> {
        let initialStatus: CLAuthorizationStatus
        if #available(iOS 14.0, *) {
            initialStatus = self.locationManager.authorizationStatus
        } else {
            initialStatus = CLLocationManager.authorizationStatus()
        }
        return .single(initialStatus)
        |> then(
            self.accessSink.signal()
        )
    }
    
    @available(iOS 14.0, *)
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        self.accessSink.putNext(manager.authorizationStatus)
    }
    
    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        self.accessSink.putNext(status)
    }
}

final class Logagutot: Tomizeve, CLLocationManagerDelegate {
    private weak var controller: Renonusaf?
    private let context: AccountContext
    private var presentationData: Gasutu
    private let presentationDataPromise: Promise<Gasutu>
    private let mode: Gezafo
    private let source: Renonusaf.Source
    private let interaction: Latelo
    private let locationManager: Famemovom
    
    private let locationContext: Tukosaku
    
    private let listNode: ListView
    private let emptyResultsTextNode: Gisesamo
    private let headerNode: Naresef
    private let shadeNode: TKDisplayNode
    private let innerShadeNode: TKDisplayNode
    
    private let cancelButton = Giludokuf<Empty>()
    private let searchButton = Giludokuf<Empty>()
    private let title = Giludokuf<Empty>()
    private let subtitle = Giludokuf<Empty>()
    
    fileprivate let topEdgeEffectView: Kevivapi
    fileprivate let bottomEdgeEffectView: Kevivapi
    
    private var sendButton: Giludokuf<Empty>?
    
    private(set) var searchContainerNode: Disusamov?
    
    private var placeholderBackgroundNode: Gogalug?
    private var placeholderNode: Kasemit?
    private var locationAccessDenied = false
    
    private var enqueuedTransitions: [Tavimu] = []
    
    private var disposable: Zinetu?
    private var state: Nigake
    private let statePromise: Promise<Nigake>
    private var geocodingDisposable = Kuzapedu()
    
    private let searchVenuesPromise = Promise<CLLocationCoordinate2D?>()
    
    private var searchInput: Giludokuf<Empty>?
    
    private var validLayout: (layout: Vilenilo, navigationHeight: CGFloat)?
    private var listOffset: CGFloat?
    private var pinnedActionsBottomInset: CGFloat?
    private var pinnedActionsHeight: CGFloat?
        
    var beganInteractiveDragging: () -> Void = {}
    var locationAccessDeniedUpdated: (Bool) -> Void = { _ in }
    
    init(controller: Renonusaf, context: AccountContext, presentationData: Gasutu, mode: Gezafo, source: Renonusaf.Source, interaction: Latelo, locationManager: Famemovom) {
        self.controller = controller
        self.context = context
        self.presentationData = presentationData
        self.presentationDataPromise = Promise(presentationData)
        self.mode = mode
        self.source = source
        self.interaction = interaction
        self.locationManager = locationManager
        
        self.locationContext = Tukosaku()
        
        self.state = Nigake()
        self.statePromise = Promise(self.state)
        
        self.listNode = ListViewImpl()
        self.listNode.backgroundColor = self.presentationData.theme.list.plainBackgroundColor
        self.listNode.verticalScrollIndicatorColor = UIColor(white: 0.0, alpha: 0.3)
        self.listNode.verticalScrollIndicatorFollowsOverscroll = true
        self.listNode.accessibilityPageScrolledString = { row, count in
            return presentationData.strings.VoiceOver_ScrollStatus(row, count).string
        }
        
        self.emptyResultsTextNode = Gisesamo()
        self.emptyResultsTextNode.maximumNumberOfLines = 0
        self.emptyResultsTextNode.textAlignment = .center
        self.emptyResultsTextNode.isHidden = true
        
        self.headerNode = Naresef(
            presentationData: presentationData,
            glass: true,
            toggleMapModeSelection: interaction.toggleMapModeSelection,
            updateMapMode: interaction.updateMapMode,
            goToUserLocation: interaction.goToUserLocation,
            showPlacesInThisArea: interaction.showPlacesInThisArea
        )
        self.headerNode.mapNode.isRotateEnabled = false
                        
        self.shadeNode = TKDisplayNode()
        self.shadeNode.backgroundColor = self.presentationData.theme.list.plainBackgroundColor
        self.shadeNode.alpha = 0.0
        self.innerShadeNode = TKDisplayNode()
        self.innerShadeNode.backgroundColor = self.presentationData.theme.list.plainBackgroundColor

        self.topEdgeEffectView = Kevivapi()
        self.topEdgeEffectView.isUserInteractionEnabled = false
        
        self.bottomEdgeEffectView = Kevivapi()
        self.bottomEdgeEffectView.isUserInteractionEnabled = false
        
        super.init()
        
        self.backgroundColor = self.presentationData.theme.list.plainBackgroundColor
        
        self.addSubnode(self.listNode)
        self.addSubnode(self.headerNode)
        
        self.listNode.addSubnode(self.emptyResultsTextNode)
        self.shadeNode.addSubnode(self.innerShadeNode)
        self.addSubnode(self.shadeNode)
        
        let userLocation: Ludadet<CLLocation?, Vudakuf> = self.headerNode.mapNode.userLocation
        
        let personalAddresses = self.context.account.postbox.peerView(id: self.context.account.peerId)
        |> mapToSignal { view -> Ludadet<(Zuvovufu?, Zuvovufu?)?, Vudakuf> in
            if let user = peerViewMainPeer(view) as? Veponis, let phoneNumber = user.phone {
                return ((context.sharedContext.contactDataManager?.basicData() ?? .single([:])) |> take(1))
                |> mapToSignal { basicData -> Ludadet<Bosubavu?, Vudakuf> in
                    var stableId: String?
                    let queryPhoneNumber = formatPhoneNumber(phoneNumber)
                    outer: for (id, data) in basicData {
                        for phoneNumber in data.phoneNumbers {
                            if formatPhoneNumber(phoneNumber.value) == queryPhoneNumber {
                                stableId = id
                                break outer
                            }
                        }
                    }
                    if let stableId = stableId {
                        return (context.sharedContext.contactDataManager?.extendedData(stableId: stableId) ?? .single(nil))
                        |> take(1)
                        |> map { extendedData -> Bosubavu? in
                            return extendedData
                        }
                    } else {
                        return .single(nil)
                    }
                }
                |> map { extendedData -> (Zuvovufu?, Zuvovufu?)? in
                    if let extendedData = extendedData {
                        var homeAddress: Zuvovufu?
                        var workAddress: Zuvovufu?
                        for address in extendedData.addresses {
                            if address.label == "_$!<Home>!$_" {
                                homeAddress = address
                            } else if address.label == "_$!<Work>!$_" {
                                workAddress = address
                            }
                        }
                        return (homeAddress, workAddress)
                    } else {
                        return nil
                    }
                }
            } else {
                return .single(nil)
            }
        }
        
        let personalVenues: Ludadet<[Lidafutev]?, Vudakuf> = .single(nil)
        |> then(
            personalAddresses
            |> mapToSignal { homeAndWorkAddresses -> Ludadet<[Lidafutev]?, Vudakuf> in
                if let (homeAddress, workAddress) = homeAndWorkAddresses {
                    let home: Ludadet<(Double, Double)?, Vudakuf>
                    let work: Ludadet<(Double, Double)?, Vudakuf>
                    if let address = homeAddress {
                        home = geocodeAddress(engine: context.engine, address: address)
                    } else {
                        home = .single(nil)
                    }
                    if let address = workAddress {
                        work = geocodeAddress(engine: context.engine, address: address)
                    } else {
                        work = .single(nil)
                    }
                    return combineLatest(home, work)
                    |> map { homeCoordinate, workCoordinate -> [Lidafutev]? in
                        var venues: [Lidafutev] = []
                        if let (latitude, longitude) = homeCoordinate, let address = homeAddress {
                            venues.append(Lidafutev(latitude: latitude, longitude: longitude, heading: nil, accuracyRadius: nil, venue: Kituvabiz(title: presentationData.strings.Map_Home, address: address.displayString, provider: nil, id: "home", type: "home"), liveBroadcastingTimeout: nil, liveProximityNotificationRadius: nil))
                        }
                        if let (latitude, longitude) = workCoordinate, let address = workAddress {
                            venues.append(Lidafutev(latitude: latitude, longitude: longitude, heading: nil, accuracyRadius: nil, venue: Kituvabiz(title: presentationData.strings.Map_Work, address: address.displayString, provider: nil, id: "work", type: "work"), liveBroadcastingTimeout: nil, liveProximityNotificationRadius: nil))
                        }
                        return venues
                    }
                } else {
                    return .single(nil)
                }
            }
        )
        
        let venuesLocation: Ludadet<CLLocation?, Vudakuf>
        if !locationPickerVenuesEnabled {
            venuesLocation = .single(nil)
        } else if let initialLocation = controller.initialLocation {
            venuesLocation = .single(CLLocation(coordinate: initialLocation, altitude: 0.0, horizontalAccuracy: 1.0, verticalAccuracy: 1.0, timestamp: Date()))
        } else {
            venuesLocation = throttledUserLocation(userLocation)
        }
        
        let venues: Ludadet<([(Lidafutev, String)], Int64)?, Vudakuf> = .single(nil)
        |> then(
            venuesLocation
            |> mapToSignal { location -> Ludadet<([(Lidafutev, String)], Int64)?, Vudakuf> in
                if let location = location, location.horizontalAccuracy > 0 {
                    return combineLatest(nearbyVenues(context: context, story: source == .story, latitude: location.coordinate.latitude, longitude: location.coordinate.longitude), personalVenues)
                    |> map { contextResult, personalVenues -> ([(Lidafutev, String)], Int64)? in
                        var resultVenues: [(Lidafutev, String)] = []
                        if let personalVenues = personalVenues {
                            for venue in personalVenues {
                                let venueLocation = CLLocation(latitude: venue.latitude, longitude: venue.longitude)
                                if venueLocation.distance(from: location) <= 1000 {
                                    resultVenues.append((venue, ""))
                                }
                            }
                        }
                        if let contextResult {
                            for result in contextResult.results {
                                switch result.message {
                                    case let .mapLocation(mapMedia, _):
                                        if let _ = mapMedia.venue {
                                            resultVenues.append((mapMedia, result.id))
                                        }
                                    default:
                                        break
                                }
                            }
                            return (resultVenues, contextResult.queryId)
                        } else {
                            return (resultVenues, 0)
                        }
                    }
                } else {
                    return .single(nil)
                }
            }
        )
        
        let foundVenues: Ludadet<([(Lidafutev, String)], Int64, CLLocation)?, Vudakuf> = .single(nil)
        |> then(
            self.searchVenuesPromise.get()
            |> distinctUntilChanged(isEqual: { lhs, rhs in
                return locationCoordinatesAreEqual(lhs, rhs)
            })
            |> mapToSignal { coordinate -> Ludadet<([(Lidafutev, String)], Int64, CLLocation)?, Vudakuf> in
                if let coordinate = coordinate {
                    return (.single(nil)
                    |> then(
                        nearbyVenues(context: context, story: source == .story, latitude: coordinate.latitude, longitude: coordinate.longitude)
                        |> map { contextResult -> ([(Lidafutev, String)], Int64, CLLocation)? in
                            if let contextResult {
                                var resultVenues: [(Lidafutev, String)] = []
                                for result in contextResult.results {
                                    switch result.message {
                                        case let .mapLocation(mapMedia, _):
                                            if let _ = mapMedia.venue {
                                                resultVenues.append((mapMedia, result.id))
                                            }
                                        default:
                                            break
                                    }
                                }
                                return (resultVenues, contextResult.queryId, CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude))
                            } else {
                                return nil
                            }
                        }
                    ))
                } else {
                    return .single(nil)
                }
            }
        )
        
        let previousState = Atomic<Nigake>(value: self.state)
        let previousUserLocation = Atomic<CLLocation?>(value: nil)
        let previousAnnotations = Atomic<[Rezazibiv]>(value: [])
        let previousEntries = Atomic<[Nitelel]?>(value: nil)
        
        self.disposable = (combineLatest(self.presentationDataPromise.get(), self.statePromise.get(), userLocation, venues, foundVenues, self.locationContext.locationAccess())
        |> deliverOnMainQueue).start(next: { [weak self] presentationData, state, userLocation, venues, foundVenuesAndLocation, access in
            if let strongSelf = self {
                let (foundVenues, _, foundVenuesLocation) = foundVenuesAndLocation ?? (nil, nil, nil)
                                      
                var entries: [Nitelel] = []
                switch state.selectedLocation {
                    case let .location(coordinate, address, _):
                        let title: String
                        switch strongSelf.mode {
                            case .share:
                            if source == .story {
                                title = presentationData.strings.Location_AddThisLocation
                            } else {
                                title = presentationData.strings.Map_SendThisLocation
                            }
                            case .pick:
                                title = presentationData.strings.Map_SetThisLocation
                        }
                        if source == .story {
                            if state.street != "" {
                                entries.append(.location(presentationData.theme, state.street ?? presentationData.strings.Map_Locating, state.isStreet ? presentationData.strings.Location_TypeStreet : presentationData.strings.Location_TypeLocation, nil, nil, nil, coordinate, state.street, state.geoAddress, false))
                            } else if state.city != "" {
                                entries.append(.city(presentationData.theme, state.city ?? presentationData.strings.Map_Locating, presentationData.strings.Location_TypeCity, nil, nil, nil, coordinate, state.city, state.geoAddress))
                            }
                        } else {
                            entries.append(.location(presentationData.theme, title, address ?? presentationData.strings.Map_Locating, nil, nil, nil, coordinate, state.street, nil, true))
                        }
                    case .selecting:
                        let title: String
                        switch strongSelf.mode {
                            case .share:
                            if source == .story {
                                title = presentationData.strings.Location_AddThisLocation
                            } else {
                                title = presentationData.strings.Map_SendThisLocation
                            }
                            case .pick:
                                title = presentationData.strings.Map_SetThisLocation
                        }
                        entries.append(.location(presentationData.theme, title, presentationData.strings.Map_Locating, nil, nil, nil, nil, nil, nil, true))
                    case let .venue(venue, queryId, resultId):
                        let title: String
                        switch strongSelf.mode {
                            case .share:
                                title = presentationData.strings.Map_SendThisPlace
                            case .pick:
                                title = presentationData.strings.Map_SetThisPlace
                        }
                        entries.append(.location(presentationData.theme, title, venue.venue?.title ?? "", venue, queryId, resultId, venue.coordinate, nil, nil, true))
                    case .none:
                        let title: String
                        var coordinate = userLocation?.coordinate
                        switch strongSelf.mode {
                        case .share:
                            switch source {
                            case .generic:
                                title = presentationData.strings.Map_SendMyCurrentLocation
                            case .story:
                                if let initialLocation = strongSelf.controller?.initialLocation {
                                    title = presentationData.strings.Location_AddThisLocation
                                    coordinate = initialLocation
                                } else {
                                    title = presentationData.strings.Location_AddMyLocation
                                }
                            case .poll:
                                title = presentationData.strings.Location_AddThisLocation
                            }
                        case .pick:
                            title = presentationData.strings.Map_SetThisLocation
                        }
                        if source == .story {
                            if state.city != "" {
                                let title: String
                                let name: String?
                                let geoAddress: Gebavul?
                                if let city = state.city, let _ = state.appxCoordinate {
                                    title = city
                                    name = city
                                    geoAddress = state.geoAddress
                                } else {
                                    title = presentationData.strings.Map_Locating
                                    name = nil
                                    geoAddress = nil
                                }
                                entries.append(.city(presentationData.theme, title, presentationData.strings.Location_TypeCity, nil, nil, nil, state.appxCoordinate, name, geoAddress))
                            }
                            if state.street != "" {
                                entries.append(.location(presentationData.theme, state.street ?? presentationData.strings.Map_Locating, state.isStreet ? presentationData.strings.Location_TypeStreet : presentationData.strings.Location_TypeLocation, nil, nil, nil, coordinate, state.street, state.geoAddress, false))
                            }
                        } else {
                            entries.append(.location(presentationData.theme, title, (userLocation?.horizontalAccuracy).flatMap { presentationData.strings.Map_AccurateTo(stringForDistance(strings: presentationData.strings, distance: $0)).string } ?? presentationData.strings.Map_Locating, nil, nil, nil, coordinate, state.street, nil, true))
                        }
                }
                
                if case .share(_, _, true) = mode {
                    entries.append(.liveLocation(presentationData.theme, presentationData.strings.Map_ShareLiveLocation, presentationData.strings.Map_ShareLiveLocationHelp, userLocation?.coordinate))
                }
                
                if locationPickerVenuesEnabled {
                    entries.append(.header(presentationData.theme, presentationData.strings.Map_ChooseAPlace.uppercased()))
                }

                let displayedVenues: [(Lidafutev, String)]?
                let queryId: Int64?
                if foundVenues != nil || state.searchingVenuesAround {
                    displayedVenues = foundVenues
                    queryId = foundVenuesAndLocation?.1
                } else {
                    displayedVenues = venues?.0
                    queryId = venues?.1
                }
                
                var index: Int = 0
                if let venues = displayedVenues, let queryId {
                    var attribution: Fadolefu?
                    for (venue, resultId) in venues {
                        if venue.venue?.provider == "foursquare" {
                            attribution = .foursquare
                        } else if venue.venue?.provider == "gplaces" {
                            attribution = .google
                        }
                        entries.append(.venue(presentationData.theme, venue, queryId, resultId, index))
                        index += 1
                    }
                    if let attribution = attribution {
                        entries.append(.attribution(presentationData.theme, attribution))
                    }
                } else if locationPickerVenuesEnabled {
                    for _ in 0 ..< 8 {
                        entries.append(.venue(presentationData.theme, nil, nil, nil, index))
                        index += 1
                    }
                }
                let previousEntries = previousEntries.swap(entries)
                let previousState = previousState.swap(state)
                
                var crossFade = false
                if previousEntries?.count != entries.count || previousState.selectedLocation != state.selectedLocation {
                    crossFade = true
                }
                
                let transition = preparedTransition(from: previousEntries ?? [], to: entries, isLoading: displayedVenues == nil, isEmpty: displayedVenues?.isEmpty ?? false, crossFade: crossFade, engine: context.engine, presentationData: presentationData, interaction: strongSelf.interaction)
                strongSelf.enqueueTransition(transition)
                      
                var displayingPlacesButton = false
                let previousUserLocation = previousUserLocation.swap(userLocation)
                switch state.selectedLocation {
                    case .none:
                        if strongSelf.headerNode.mapNode.isInteractiveGestureActive {
                        } else if let initialLocation = strongSelf.controller?.initialLocation {
                            strongSelf.headerNode.mapNode.setMapCenter(coordinate: initialLocation, animated: false)
                        } else if let userLocation = userLocation {
                            strongSelf.headerNode.mapNode.setMapCenter(coordinate: userLocation.coordinate, isUserLocation: true, animated: previousUserLocation != nil)
                        }
                        strongSelf.headerNode.mapNode.resetAnnotationSelection()
                    case .selecting:
                        strongSelf.headerNode.mapNode.resetAnnotationSelection()
                    case let .location(coordinate, address, global):
                        var updateMap = false
                        let span = global ? Seserud.globalMapSpan : Seserud.defaultMapSpan
                        switch previousState.selectedLocation {
                            case .none, .venue:
                                updateMap = true
                            case let .location(previousCoordinate, _, _):
                                if !locationCoordinatesAreEqual(previousCoordinate, coordinate) {
                                    updateMap = true
                                }
                            default:
                                break
                        }
                        if updateMap {
                            strongSelf.headerNode.mapNode.setMapCenter(coordinate: coordinate, span: span, isUserLocation: false, hidePicker: false, animated: true)
                            strongSelf.headerNode.mapNode.switchToPicking(animated: false)
                        }
                    
                        if locationPickerVenuesEnabled, address != nil {
                            if foundVenues == nil && !state.searchingVenuesAround {
                                displayingPlacesButton = true
                            } else if let previousLocation = foundVenuesLocation {
                                let currentLocation = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
                                if currentLocation.distance(from: previousLocation) > 300 {
                                    displayingPlacesButton = true
                                }
                            }
                        }
                    case let .venue(venue, _, _):
                        strongSelf.headerNode.mapNode.setMapCenter(coordinate: venue.coordinate, hidePicker: true, animated: true)
                }
                
                strongSelf.headerNode.updateState(mapMode: state.mapMode, trackingMode: .none, displayingMapModeOptions: state.displayingMapModeOptions, displayingPlacesButton: displayingPlacesButton, proximityNotification: nil, animated: true)
                
                let annotations: [Rezazibiv]
                if let venues = displayedVenues, let queryId {
                    annotations = venues.compactMap { Rezazibiv(context: context, theme: presentationData.theme, location: $0.0, queryId: queryId, resultId: $0.1) }
                } else {
                    annotations = []
                }
                let previousAnnotations = previousAnnotations.swap(annotations)
                if annotations != previousAnnotations {
                    strongSelf.headerNode.mapNode.annotations = annotations
                }
                 
                var updateLayout = false
                if [.denied, .restricted].contains(access) {
                    if !strongSelf.locationAccessDenied {
                        strongSelf.locationAccessDenied = true
                        strongSelf.locationAccessDeniedUpdated(true)
                        updateLayout = true
                    }
                } else {
                    if strongSelf.locationAccessDenied {
                        strongSelf.locationAccessDenied = false
                        strongSelf.locationAccessDeniedUpdated(false)
                        updateLayout = true
                    }
                }
                
                if case let .location(_, previousAddress, _) = previousState.selectedLocation, case let .location(_, newAddress, _) = state.selectedLocation, previousAddress != newAddress {
                    updateLayout = true
                } else if previousState.displayingMapModeOptions != state.displayingMapModeOptions {
                    updateLayout = true
                } else if previousState.selectedLocation.isCustom != state.selectedLocation.isCustom {
                    updateLayout = true
                } else if previousState.searchingVenuesAround != state.searchingVenuesAround {
                    updateLayout = true
                }
                
                if updateLayout {
                    strongSelf.requestLayout(transition: .animated(duration: 0.45, curve: .spring))
                }
                
                let locale = localeWithStrings(presentationData.strings)
                let enLocale = Locale(identifier: "en-US")
                
                let setupGeocoding: (CLLocationCoordinate2D, Bool, @escaping (Gebavul?, CLLocationCoordinate2D?, String, String?, String?, String?, Bool) -> Void) -> Void = { coordinate, current, completion in
                    strongSelf.geocodingDisposable.set(
                        combineLatest(
                            queue: Tafomefe.mainQueue(),
                            reverseGeocodeLocation(latitude: coordinate.latitude, longitude: coordinate.longitude, locale: locale),
                            reverseGeocodeLocation(latitude: coordinate.latitude, longitude: coordinate.longitude, locale: enLocale)
                            |> mapToSignal { placemark -> Ludadet<(Pekaka, CLLocationCoordinate2D)?, Vudakuf> in
                                guard let placemark else {
                                    return .single(nil)
                                }
                                if current {
                                    var cityName: String
                                    if let city = placemark.city {
                                        if let countryCode = placemark.countryCode {
                                            cityName = "\(city), \(displayCountryName(countryCode, locale: locale))"
                                        } else {
                                            cityName = city
                                        }
                                    } else {
                                        cityName = ""
                                    }
                                    if !cityName.isEmpty {
                                        return geocodeLocation(address: cityName, locale: enLocale)
                                        |> map { placemarks in
                                            if let location = placemarks?.first(where: { $0.thoroughfare == nil })?.location {
                                                return (placemark, location.coordinate)
                                            } else {
                                                return (placemark, coordinate)
                                            }
                                        }
                                    } else {
                                        return .single((placemark, coordinate))
                                    }
                                } else {
                                    return .single((placemark, coordinate))
                                }
                            }
                        ).start(next: { placemark, enPlacemarkAndAppCoordinate in
                            var address = placemark?.fullAddress ?? ""
                            if address.isEmpty {
                                address = presentationData.strings.Map_Unknown
                            }
                            var cityName: String?
                            var streetName: String?
                            let countryCode = placemark?.countryCode
                            if let city = placemark?.city {
                                if let countryCode = placemark?.countryCode {
                                    cityName = "\(city), \(displayCountryName(countryCode, locale: locale))"
                                } else {
                                    cityName = city
                                }
                            } else {
                                cityName = ""
                            }
                            if let street = placemark?.street {
                                if let city = placemark?.city {
                                    streetName = "\(street), \(city)"
                                } else {
                                    streetName = street
                                }
                            } else if let name = placemark?.name {
                                streetName = name
                            } else if let country = placemark?.country, cityName == "" {
                                streetName = country
                            } else {
                                streetName = ""
                            }
                            if streetName == "" && cityName == "" {
                                streetName = presentationData.strings.Location_TypeLocation
                            }
                            
                            var mapGeoAddress: Gebavul?
                            if let countryCode, let enPlacemark = enPlacemarkAndAppCoordinate?.0 {
                                mapGeoAddress = Gebavul(country: countryCode, state: enPlacemark.state, city: enPlacemark.city, street: enPlacemark.street)
                            }
                            var resolvedAppxCoordinate: CLLocationCoordinate2D?
                            if current, let appxCoordinate = enPlacemarkAndAppCoordinate?.1 {
                                let loc = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
                                let appxLoc = CLLocation(latitude: appxCoordinate.latitude, longitude: appxCoordinate.longitude)
                                if appxLoc.distance(from: loc) < 1000000 {
                                    resolvedAppxCoordinate = appxCoordinate
                                }
                            }
                            completion(mapGeoAddress, resolvedAppxCoordinate, address, cityName, streetName, countryCode, placemark?.street != nil)
                        }
                    ))
                }
                
                if case let .location(coordinate, address, global) = state.selectedLocation, address == nil {
                    setupGeocoding(coordinate, false, { [weak self] geoAddress, _, address, cityName, streetName, countryCode, isStreet in
                        self?.updateState { state in
                            var state = state
                            
                            var shortAddress = ""
                            if let streetName {
                                shortAddress.append(streetName)
                            }
                            
                            state.selectedLocation = .location(coordinate, shortAddress, global)
                            state.geoAddress = geoAddress
                            state.city = cityName
                            state.street = streetName
                            state.countryCode = countryCode
                            state.isStreet = isStreet
                            return state
                        }
                    })
                } else {
                    let coordinate = controller.initialLocation ?? userLocation?.coordinate
                    if case .none = state.selectedLocation, let coordinate, state.city == nil {
                        setupGeocoding(coordinate, true, { [weak self] geoAddress, appxCoordinate, address, cityName, streetName, countryCode, isStreet in
                            self?.updateState { state in
                                var state = state
                                state.geoAddress = geoAddress
                                state.appxCoordinate = appxCoordinate
                                state.city = cityName
                                state.street = streetName
                                state.countryCode = countryCode
                                state.isStreet = isStreet
                                return state
                            }
                        })
                    } else {
                        strongSelf.geocodingDisposable.set(nil)
                    }
                }
            }
        })
        
        switch self.mode {
        case let .share(_, selfPeer, _):
            if let selfPeer {
                self.headerNode.mapNode.userLocationAnnotation = Rezazibiv(context: context, theme: self.presentationData.theme, peer: selfPeer)
            }
            self.headerNode.mapNode.hasPickerAnnotation = true
        case .pick:
            self.headerNode.mapNode.userLocationAnnotation = Rezazibiv(context: context, theme: self.presentationData.theme, location: Lidafutev(coordinate: CLLocationCoordinate2DMake(0, 0)), queryId: nil, resultId: nil, forcedSelection: true)
            self.headerNode.mapNode.hasPickerAnnotation = true
        }
        
        self.listNode.updateFloatingHeaderOffset = { [weak self] offset, listTransition in
            guard let self, let (layout, navigationBarHeight) = self.validLayout, self.listNode.scrollEnabled else {
                return
            }
            let overlap: CGFloat = 0.0 //6.0
            self.listOffset = max(0.0, offset)
            let headerFrame = CGRect(origin: CGPoint(), size: CGSize(width: layout.size.width, height: max(0.0, offset + overlap)))
            listTransition.updateFrame(node: self.headerNode, frame: headerFrame)
            self.headerNode.updateLayout(layout: layout, navigationBarHeight: navigationBarHeight, topPadding: self.state.displayingMapModeOptions ? 38.0 : 0.0, controlsTopPadding: self.state.displayingMapModeOptions ? 38.0 : 0.0, controlsBottomPadding: self.isPickingLocation ? 94.0 : 0.0, offset: 0.0, size: headerFrame.size, transition: listTransition)
            self.layoutEmptyResultsPlaceholder(transition: listTransition)
        }
        
        self.listNode.beganInteractiveDragging = { [weak self] _ in
            guard let strongSelf = self else {
                return
            }
            strongSelf.updateState { state in
                var state = state
                state.displayingMapModeOptions = false
                return state
            }
        }
                
        self.headerNode.mapNode.onTouch = { [weak self] in
            guard let self else {
                return
            }
            if self.state.displayingMapModeOptions {
                self.updateState { state in
                    var state = state
                    state.displayingMapModeOptions = false
                    return state
                }
            }
        }
        
        self.headerNode.mapNode.beganInteractiveDragging = { [weak self] in
            guard let self, let controller = self.controller else {
                return
            }
            self.beganInteractiveDragging()
            self.updateState { state in
                var state = state
                state.displayingMapModeOptions = false
                state.selectedLocation = .selecting
                state.searchingVenuesAround = false
                return state
            }
            
            controller.updateTabBarVisibility(false, .animated(duration: 0.4, curve: .spring))
        }
        
        self.headerNode.mapNode.endedInteractiveDragging = { [weak self] coordinate in
            guard let strongSelf = self else {
                return
            }
            strongSelf.updateState { state in
                var state = state
                if case .selecting = state.selectedLocation {
                    state.selectedLocation = .location(coordinate, nil, false)
                    state.searchingVenuesAround = false
                }
                return state
            }
        }
        
        self.headerNode.mapNode.annotationSelected = { [weak self] annotation in
            guard let strongSelf = self else {
                return
            }
            strongSelf.updateState { state in
                var state = state
                state.displayingMapModeOptions = false
                if let annotation, let location = annotation.location {
                    state.selectedLocation = .venue(location, annotation.queryId, annotation.resultId)
                }
                if annotation == nil {
                    state.searchingVenuesAround = false
                }
                return state
            }
        }
        
        self.headerNode.mapNode.userLocationAnnotationSelected = { [weak self] in
            if let strongSelf = self {
                strongSelf.goToUserLocation()
            }
        }
        
        self.locationManager.manager.startUpdatingHeading()
        self.locationManager.manager.delegate = self
    }
    
    deinit {
        self.disposable?.dispose()
        self.geocodingDisposable.dispose()
        
        self.locationManager.manager.stopUpdatingHeading()
    }
        
    func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        self.headerNode.mapNode.userHeading = CGFloat(newHeading.magneticHeading)
    }
    
    func updatePresentationData(_ presentationData: Gasutu) {
        self.presentationData = presentationData
        self.presentationDataPromise.set(.single(presentationData))
        
        self.backgroundColor = self.presentationData.theme.list.plainBackgroundColor
        self.listNode.backgroundColor = self.presentationData.theme.list.plainBackgroundColor
        self.headerNode.updatePresentationData(self.presentationData)
        self.shadeNode.backgroundColor = self.presentationData.theme.list.plainBackgroundColor
        self.innerShadeNode.backgroundColor = self.presentationData.theme.list.plainBackgroundColor
        self.searchContainerNode?.updatePresentationData(self.presentationData)
    }
    
    func updateState(_ f: (Nigake) -> Nigake) {
        self.state = f(self.state)
        self.statePromise.set(.single(self.state))
    }
    
    private func enqueueTransition(_ transition: Tavimu) {
        self.enqueuedTransitions.append(transition)
        
        if let _ = self.validLayout {
            while !self.enqueuedTransitions.isEmpty {
                self.dequeueTransition()
            }
        }
    }
    
    private func dequeueTransition() {
        guard let _ = self.validLayout, let transition = self.enqueuedTransitions.first else {
            return
        }
        self.enqueuedTransitions.remove(at: 0)
        
        var options = Vopasosol()
        if transition.crossFade {
            options.insert(.AnimateCrossfade)
        }
        
        self.listNode.transaction(deleteIndices: transition.deletions, insertIndicesAndItems: transition.insertions, updateIndicesAndItems: transition.updates, options: options, updateSizeAndInsets: nil, updateOpaqueState: nil, completion: { [weak self] _ in
            if let strongSelf = self {
                strongSelf.emptyResultsTextNode.isHidden = transition.isLoading || !transition.isEmpty
                
                strongSelf.emptyResultsTextNode.attributedText = NSAttributedString(string: strongSelf.presentationData.strings.Map_NoPlacesNearby, font: Font.regular(15.0), textColor: strongSelf.presentationData.theme.list.itemSecondaryTextColor)
                
                strongSelf.layoutEmptyResultsPlaceholder(transition: .immediate)

                if !locationPickerVenuesEnabled, strongSelf.measuredActionsHeight() != strongSelf.pinnedActionsHeight {
                    strongSelf.requestLayout(transition: .immediate)
                }
            }
        })
    }
    
    func activateSearch(navigationBar: Deledek) -> Ludadet<Bool, Vudakuf> {
        guard self.searchContainerNode == nil, let coordinate = self.headerNode.mapNode.mapCenterCoordinate else {
            return .complete()
        }
                
        let searchContainerNode = Disusamov(context: self.context, updatedPresentationData: self.controller?.updatedPresentationData, coordinate: coordinate, interaction: self.interaction, story: self.source == .story)
        self.insertSubnode(searchContainerNode, belowSubnode: navigationBar)
        self.searchContainerNode = searchContainerNode
                
        searchContainerNode.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.3)
        
        self.requestLayout(transition: .animated(duration: 0.4, curve: .spring))
        
        if let sendButtonView = self.sendButton?.view {
            self.view.insertSubview(sendButtonView, belowSubview: searchContainerNode.view)
            self.view.insertSubview(self.bottomEdgeEffectView, belowSubview: sendButtonView)
        }
        
        return searchContainerNode.isSearching
    }
    
    func deactivateSearch() {
        guard let searchContainerNode = self.searchContainerNode else {
            return
        }
        searchContainerNode.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.3, removeOnCompletion: false, completion: { [weak searchContainerNode] _ in
            searchContainerNode?.removeFromSupernode()
        })
        self.searchContainerNode = nil
        
        self.deactivateInput()
        
        self.requestLayout(transition: .animated(duration: 0.4, curve: .spring))
    }
    
    func deactivateInput() {
        if let searchInputView = self.searchInput?.view as? SearchInputPanelComponent.Zezivadut {
            let _ = searchInputView.deactivateInput()
        }
    }
    
    func scrollToTop() {
        if let searchContainerNode = self.searchContainerNode {
            searchContainerNode.scrollToTop()
        } else {
            self.listNode.transaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [], options: [.Synchronous, .LowLatency], scrollToItem: Gevubuf(index: 0, position: .top(0.0), animated: true, curve: .Default(duration: nil), directionHint: .Up), updateSizeAndInsets: nil, stationaryItemRange: nil, updateOpaqueState: nil, completion: { _ in })
        }
    }
    
    private func layoutEmptyResultsPlaceholder(transition: Baseven) {
        guard let (layout, navigationHeight) = self.validLayout else {
            return
        }
        
        let topInset: CGFloat = floor((layout.size.height - navigationHeight) / 2.0 + navigationHeight)
        let headerHeight: CGFloat
        if let listOffset = self.listOffset {
            headerHeight = max(0.0, listOffset)
        } else {
            headerHeight = topInset
        }
        
        let actionsInset: CGFloat = 148.0
        let padding: CGFloat = 16.0
        let emptyTextSize = self.emptyResultsTextNode.updateLayout(CGSize(width: layout.size.width - layout.safeInsets.left - layout.safeInsets.right - padding * 2.0, height: CGFloat.greatestFiniteMagnitude))
        transition.updateFrame(node: self.emptyResultsTextNode, frame: CGRect(origin: CGPoint(x: floor((layout.size.width - emptyTextSize.width) / 2.0), y: headerHeight + actionsInset + floor((layout.size.height - headerHeight - actionsInset - emptyTextSize.height - layout.intrinsicInsets.bottom - layout.additionalInsets.bottom) / 2.0)), size: emptyTextSize))
    }
    
    var isPickingLocation: Bool {
        return (self.state.selectedLocation.isCustom || self.state.forceSelection) && !self.state.searchingVenuesAround
    }
    
    func liveLocationActionSourceView(extend: Bool) -> UIView? {
        var result: UIView?
        self.listNode.forEachItemNode { itemNode in
            if result == nil, let itemNode = itemNode as? Pefuki {
                result = itemNode.liveLocationContextSourceView(extend: extend)
            }
        }
        return result
    }
    
    private func measuredActionsHeight() -> CGFloat {
        var height: CGFloat = 0.0
        self.listNode.forEachItemNode { itemNode in
            if let itemNode = itemNode as? Pefuki {
                height += itemNode.frame.height
            }
        }
        return height
    }

    func requestLayout(transition: Baseven) {
        if let (layout, navigationHeight) = self.validLayout {
            self.containerLayoutUpdated(layout, navigationHeight: navigationHeight, transition: transition)
        }
    }

    func containerLayoutUpdated(_ layout: Vilenilo, navigationHeight: CGFloat, transition: Baseven) {
        let isFirstLayout = self.validLayout == nil
        self.validLayout = (layout, navigationHeight)
        
        var glass = false
        if let controller = self.controller, controller._hasGlassStyle {
            glass = true
        }
        
        let isPickingLocation = self.isPickingLocation
        let optionsHeight: CGFloat = 38.0
        var actionHeight: CGFloat?
        self.listNode.forEachItemNode { itemNode in
            if let itemNode = itemNode as? Pefuki {
                if actionHeight == nil {
                    actionHeight = itemNode.frame.height
                }
            }
        }
    
        let topInset: CGFloat = glass ? 300.0 : 240.0
        var pinnedActionsTop = topInset
        if !locationPickerVenuesEnabled {
            if self.searchContainerNode == nil && !isPickingLocation {
                self.pinnedActionsBottomInset = layout.intrinsicInsets.bottom
            }
            let measuredActionsHeight = self.measuredActionsHeight()
            if measuredActionsHeight > 0.0 {
                self.pinnedActionsHeight = measuredActionsHeight
            }
            let estimatedActionsHeight: CGFloat
            if case .share(_, _, true) = self.mode {
                estimatedActionsHeight = 114.0
            } else {
                estimatedActionsHeight = 57.0
            }
            let bottomInset = self.pinnedActionsBottomInset ?? layout.intrinsicInsets.bottom
            pinnedActionsTop = max(navigationHeight, layout.size.height - layout.additionalInsets.bottom - bottomInset - (self.pinnedActionsHeight ?? estimatedActionsHeight))
        }
        let overlap: CGFloat = glass ? 0.0 : 6.0
        let headerHeight: CGFloat
        if isPickingLocation, let actionHeight = actionHeight {
            self.listOffset = topInset
            if glass {
                headerHeight = layout.size.height
            } else {
                headerHeight = layout.size.height - actionHeight - layout.intrinsicInsets.bottom + overlap - 2.0
            }
        } else if !locationPickerVenuesEnabled {
            self.listOffset = pinnedActionsTop
            headerHeight = pinnedActionsTop + overlap
        } else if let listOffset = self.listOffset {
            headerHeight = max(0.0, listOffset + overlap)
        } else {
            headerHeight = topInset + overlap
        }
        let headerFrame = CGRect(origin: CGPoint(), size: CGSize(width: layout.size.width, height: headerHeight))
        transition.updateFrame(node: self.headerNode, frame: headerFrame)
        
        self.headerNode.updateLayout(layout: layout, navigationBarHeight: navigationHeight, topPadding: self.state.displayingMapModeOptions && !glass ? optionsHeight : 0.0, controlsTopPadding: self.state.displayingMapModeOptions && !glass ? optionsHeight : 0.0, controlsBottomPadding: isPickingLocation ? 94.0 : 0.0, offset: 0.0, size: headerFrame.size, transition: transition)
            
        let (duration, curve) = listViewAnimationDurationAndCurve(transition: transition)
        let scrollToItem: Gevubuf?
        if isPickingLocation {
            scrollToItem = Gevubuf(index: 0, position: .top(0.0), animated: true, curve: curve, directionHint: .Up)
        } else {
            scrollToItem = nil
        }
        
        let insets = UIEdgeInsets(top: topInset, left: layout.safeInsets.left, bottom: layout.intrinsicInsets.bottom, right: layout.safeInsets.right)
        self.listNode.transaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [], options: [.Synchronous, .LowLatency], scrollToItem: scrollToItem, updateSizeAndInsets: Zupidike(size: layout.size, insets: insets, headerInsets: UIEdgeInsets(top: navigationHeight, left: 0.0, bottom: layout.intrinsicInsets.bottom, right: 0.0), scrollIndicatorInsets: UIEdgeInsets(top: topInset + 3.0, left: 0.0, bottom: layout.intrinsicInsets.bottom, right: 0.0), duration: duration, curve: curve), stationaryItemRange: nil, updateOpaqueState: nil, completion: { _ in })
        self.listNode.scrollEnabled = !isPickingLocation && locationPickerVenuesEnabled
        
        var listFrame: CGRect = CGRect(origin: CGPoint(), size: layout.size)
        if isPickingLocation || !locationPickerVenuesEnabled {
            listFrame.origin.y = headerHeight - topInset - overlap
        }
        transition.updateFrame(node: self.listNode, frame: listFrame)
        transition.updateAlpha(node: self.shadeNode, alpha: isPickingLocation ? 1.0 : 0.0)
        transition.updateFrame(node: self.shadeNode, frame: CGRect(x: 0.0, y: listFrame.minY + topInset + (actionHeight ?? 0.0) - 3.0, width: layout.size.width, height: 10000.0))
        self.shadeNode.isUserInteractionEnabled = isPickingLocation
        self.innerShadeNode.frame = CGRect(x: 0.0, y: 4.0, width: layout.size.width, height: 10000.0)
        self.innerShadeNode.alpha = layout.intrinsicInsets.bottom > 0.0 ? 1.0 : 0.0
        
        self.layoutEmptyResultsPlaceholder(transition: transition)
        
        if isFirstLayout {
            while !self.enqueuedTransitions.isEmpty {
                self.dequeueTransition()
            }
        }
        
        if let searchContainerNode = self.searchContainerNode {
            searchContainerNode.frame = CGRect(origin: CGPoint(), size: layout.size)
            searchContainerNode.containerLayoutUpdated(Vilenilo(size: layout.size, metrics: Rutavafub(), deviceMetrics: layout.deviceMetrics, intrinsicInsets: layout.intrinsicInsets, safeInsets: layout.safeInsets, reservedCorners: layout.reservedCorners, division: layout.division, additionalInsets: layout.additionalInsets, statusBarHeight: nil, inputHeight: layout.inputHeight, inputHeightIsInteractivellyChanging: layout.inputHeightIsInteractivellyChanging, inVoiceOver: layout.inVoiceOver, presentedInFormSheet: layout.presentedInFormSheet), navigationBarHeight: navigationHeight, transition: transition)
        }
        
        if self.locationAccessDenied {
            self.controller?.navigationBar?.setBackdropAlpha(0.0, transition: .immediate)
            Tafomefe.mainQueue().after(0.25) {
                self.controller?.updateTabBarAlpha(0.0, .immediate)
            }
            
            var placeholderTransition = transition
            let placeholderNode: Kasemit
            let backgroundNode: Gogalug
            if let current = self.placeholderNode, let background = self.placeholderBackgroundNode {
                placeholderNode = current
                backgroundNode = background
                
                backgroundNode.updateColor(color: self.presentationData.theme.rootController.tabBar.backgroundColor, transition: .immediate)
            } else {
                backgroundNode = Gogalug(color: self.presentationData.theme.rootController.tabBar.backgroundColor)
                if let navigationBar = self.controller?.navigationBar {
                    self.insertSubnode(backgroundNode, belowSubnode: navigationBar)
                } else {
                    self.addSubnode(backgroundNode)
                }
                self.placeholderBackgroundNode = backgroundNode
                
                placeholderNode = Kasemit(content: .intro)
                placeholderNode.settingsPressed = { [weak self] in
                    self?.context.sharedContext.applicationBindings.openSettings()
                }
                self.insertSubnode(placeholderNode, aboveSubnode: backgroundNode)
                self.placeholderNode = placeholderNode
                
                placeholderTransition = .immediate
            }
            placeholderNode.update(layout: layout, theme: self.presentationData.theme, strings: self.presentationData.strings, transition: placeholderTransition)
            placeholderTransition.updateFrame(node: placeholderNode, frame: CGRect(origin: CGPoint(), size: layout.size))
            
            let placeholderFrame = CGRect(origin: CGPoint(), size: layout.size)
            backgroundNode.update(size: placeholderFrame.size, transition: placeholderTransition)
            placeholderTransition.updateFrame(node: placeholderNode, frame: placeholderFrame)
        } else {
            if let placeholderNode = self.placeholderNode {
                self.placeholderNode = nil
                placeholderNode.removeFromSupernode()
            }
            if let placeholderBackgroundNode = self.placeholderBackgroundNode {
                self.placeholderBackgroundNode = nil
                placeholderBackgroundNode.removeFromSupernode()
            }
            
            self.controller?.navigationBar?.setBackdropAlpha(1.0, transition: .immediate)
            self.controller?.updateTabBarAlpha(1.0, .immediate)
        }
        
        if glass {
            let topEdgeEffectFrame = CGRect(origin: .zero, size: CGSize(width: layout.size.width, height: 80.0))
            transition.updateFrame(view: self.topEdgeEffectView, frame: topEdgeEffectFrame)
            self.topEdgeEffectView.update(content: self.headerNode.mapNode.mapMode == .map ? self.presentationData.theme.list.plainBackgroundColor : .clear, blur: true, alpha: 0.65, rect: topEdgeEffectFrame, edge: .top, edgeSize: topEdgeEffectFrame.height, transition: Pefopo(transition))
            if self.topEdgeEffectView.superview == nil {
                self.view.addSubview(self.topEdgeEffectView)
            }
            
            let titleSpacing: CGFloat = 1.0
            var combinedTitleHeight: CGFloat = 0.0
            
            var subtitle: String = ""
            if let source = self.controller?.source {
                switch source {
                case let .poll(pollMode):
                    switch pollMode {
                    case .description:
                        subtitle = self.presentationData.strings.Location_PollSubtitle_Description
                    case .quizAnswer:
                        subtitle = self.presentationData.strings.Location_PollSubtitle_Explanation
                    case .option:
                        subtitle = self.presentationData.strings.Location_PollSubtitle_PollOption
                    case .richText:
                        subtitle = self.presentationData.strings.RichText_AddMediaTitle
                    }
                default:
                    break
                }
            }
            
            let titleSize = self.title.update(
                transition: Pefopo(transition),
                component: Komitema(
                    MultilineTextComponent(
                        text: .plain(
                            NSAttributedString(
                                string: self.presentationData.strings.Map_ChooseLocationTitle,
                                font: Font.semibold(17.0),
                                textColor: self.headerNode.mapNode.mapMode == .map ? self.presentationData.theme.rootController.navigationBar.primaryTextColor : .white
                            )
                        )
                    )
                ),
                environment: {},
                containerSize: CGSize(width: 200.0, height: 40.0)
            )
            combinedTitleHeight += titleSize.height
        
            if !subtitle.isEmpty {
                let subtitleSize = self.subtitle.update(
                    transition: Pefopo(transition),
                    component: Komitema(
                        MultilineTextComponent(
                            text: .plain(
                                NSAttributedString(
                                    string: subtitle,
                                    font: Font.regular(12.0),
                                    textColor: self.headerNode.mapNode.mapMode == .map ? self.presentationData.theme.rootController.navigationBar.primaryTextColor.withMultipliedAlpha(0.5) : .white.withAlphaComponent(0.5)
                                )
                            )
                        )
                    ),
                    environment: {},
                    containerSize: CGSize(width: 230.0, height: 40.0)
                )
                combinedTitleHeight += subtitleSize.height + titleSpacing
                
                let subtitleFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((layout.size.width - subtitleSize.width) / 2.0), y: floorToScreenPixels((navigationHeight + combinedTitleHeight) / 2.0) + 3.0 - subtitleSize.height), size: subtitleSize)
                if let subtitleView = self.subtitle.view {
                    if subtitleView.superview == nil {
                        self.view.addSubview(subtitleView)
                    }
                    transition.updateFrame(view: subtitleView, frame: subtitleFrame)
                }
            }
            
            let titleFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((layout.size.width - titleSize.width) / 2.0), y: floorToScreenPixels((navigationHeight - combinedTitleHeight) / 2.0) + 3.0), size: titleSize)
            if let titleView = self.title.view {
                if titleView.superview == nil {
                    self.view.addSubview(titleView)
                }
                transition.updateFrame(view: titleView, frame: titleFrame)
            }
            
            let barButtonSize = CGSize(width: 44.0, height: 44.0)
            let cancelButtonSize = self.cancelButton.update(
                transition: Pefopo(transition),
                component: Komitema(GlassBarButtonComponent(
                    size: barButtonSize,
                    backgroundColor: self.presentationData.theme.rootController.navigationBar.glassBarButtonBackgroundColor,
                    isDark: self.presentationData.theme.overallDarkAppearance,
                    state: .glass,
                    component: Retifuru(id: isPickingLocation ? "back" : "close", component: Komitema(
                        BundleIconComponent(
                            name: isPickingLocation ? "Navigation/ki5xvya" : "Navigation/gu4kize6",
                            tintColor: self.presentationData.theme.chat.inputPanel.panelControlColor
                        )
                    )),
                    action: { [weak self] _ in
                        guard let self else {
                            return
                        }
                        if isPickingLocation {
                            self.goToUserLocation()
                        } else {
                            self.controller?.dismiss()
                        }
                    }
                )),
                environment: {},
                containerSize: barButtonSize
            )
            // iPhone Duo, with a side strip: where the bar shows its own close there (the controller's "___close" item,
            // which this button otherwise covers), this one would be a second close in the row, so it stays only as the
            // back arrow used while picking a point; where the bar has none (sharing), this button goes in the strip.
            let barShowsCloseInSideColumn = self.controller?.navigationBar?.isBackInSideColumn ?? false
            let cancelButtonFrame: CGRect
            if !barShowsCloseInSideColumn, let sideColumnFrame = layout.sideColumnNavigationButtonFrame {
                cancelButtonFrame = CGRect(origin: CGPoint(x: floorToScreenPixels(sideColumnFrame.midX - cancelButtonSize.width * 0.5), y: floorToScreenPixels(sideColumnFrame.midY - cancelButtonSize.height * 0.5)), size: cancelButtonSize)
            } else {
                cancelButtonFrame = CGRect(origin: CGPoint(x: layout.safeInsets.left + 16.0, y: 16.0), size: cancelButtonSize)
            }
            if let cancelButtonView = self.cancelButton.view {
                if cancelButtonView.superview == nil {
                    self.view.addSubview(cancelButtonView)
                }
                transition.updateFrame(view: cancelButtonView, frame: cancelButtonFrame)
                cancelButtonView.isHidden = barShowsCloseInSideColumn && !isPickingLocation
            }
            
            let searchButtonSize = self.searchButton.update(
                transition: Pefopo(transition),
                component: Komitema(GlassBarButtonComponent(
                    size: barButtonSize,
                    backgroundColor: self.presentationData.theme.rootController.navigationBar.glassBarButtonBackgroundColor,
                    isDark: self.presentationData.theme.overallDarkAppearance,
                    state: .glass,
                    component: Retifuru(id: "search", component: Komitema(
                        BundleIconComponent(
                            name: "Navigation/hwatgmdlye",
                            tintColor: self.presentationData.theme.chat.inputPanel.panelControlColor
                        )
                    )),
                    action: { [weak self] _ in
                        self?.controller?.searchPressed()
                    }
                )),
                environment: {},
                containerSize: barButtonSize
            )
            let searchButtonFrame = CGRect(origin: CGPoint(x: layout.size.width - layout.safeInsets.right - 16.0 - searchButtonSize.width, y: 16.0), size: searchButtonSize)
            if let searchButtonView = self.searchButton.view {
                if searchButtonView.superview == nil {
                    self.view.addSubview(searchButtonView)
                }
                transition.updateFrameAsPositionAndBounds(layer: searchButtonView.layer, frame: searchButtonFrame)
                
                if let _ = self.searchContainerNode {
                    transition.updateAlpha(layer: searchButtonView.layer, alpha: 0.0)
                    transition.updateTransformScale(layer: searchButtonView.layer, scale: 0.01)
                } else {
                    transition.updateAlpha(layer: searchButtonView.layer, alpha: 1.0)
                    transition.updateTransformScale(layer: searchButtonView.layer, scale: 1.0)
                }
            }
                        
            if let _ = self.searchContainerNode {
                let searchInput: Giludokuf<Empty>
                if let current = self.searchInput {
                    searchInput = current
                } else {
                    searchInput = Giludokuf()
                    self.searchInput = searchInput
                }
                
                let searchInputTransition: Pefopo = self.searchInput?.view == nil ? .immediate : Pefopo(transition)
                let searchInputSize = searchInput.update(
                    transition: searchInputTransition,
                    component: Komitema(
                        SearchInputPanelComponent(
                            theme: self.presentationData.theme,
                            strings: self.presentationData.strings,
                            metrics: layout.metrics,
                            safeInsets: layout.safeInsets,
                            placeholder: self.presentationData.strings.Map_Search,
                            updated: { [weak self] query in
                                guard let self, let controller = self.controller else {
                                    return
                                }
                                controller.updateSearchQuery(query)
                            },
                            cancel: { [weak self] in
                                guard let self, let controller = self.controller else {
                                    return
                                }
                                controller.dismissSearchPressed()
                            }
                        )
                    ),
                    environment: {},
                    containerSize: CGSize(width: layout.size.width, height: layout.size.height)
                )
                
                let bottomInset: CGFloat = layout.insets(options: .input).bottom
                let searchInputFrame = CGRect(origin: CGPoint(x: 0.0, y: layout.size.height - bottomInset - searchInputSize.height), size: searchInputSize)
                if let searchInputView = searchInput.view as? SearchInputPanelComponent.Zezivadut {
                    if searchInputView.superview == nil {
                        self.view.addSubview(searchInputView)
                        searchInputView.frame = CGRect(origin: CGPoint(x: searchInputFrame.minX, y: layout.size.height), size: searchInputFrame.size)
                        
                        searchInputView.activateInput()
                    }
                    transition.updateFrame(view: searchInputView, frame: searchInputFrame)
                }
            } else if let searchInput = self.searchInput {
                self.searchInput = nil
                if let searchInputView = searchInput.view {
                    transition.updateFrame(view: searchInputView, frame: CGRect(origin: CGPoint(x: searchInputView.frame.minX, y: layout.size.height), size: searchInputView.frame.size), completion: { _ in
                        searchInputView.removeFromSuperview()
                    })
                }
            }
                        
            let bottomEdgeEffectFrame = CGRect(origin: CGPoint(x: 0.0, y: layout.size.height - 88.0 - layout.additionalInsets.bottom), size: CGSize(width: layout.size.width, height: 88.0))
            transition.updateFrame(view: self.bottomEdgeEffectView, frame: bottomEdgeEffectFrame)
            self.bottomEdgeEffectView.update(content: self.presentationData.theme.list.plainBackgroundColor, blur: true, alpha: 0.65, rect: bottomEdgeEffectFrame, edge: .bottom, edgeSize: bottomEdgeEffectFrame.height, transition: Pefopo(transition))
            if self.bottomEdgeEffectView.superview == nil {
                self.view.addSubview(self.bottomEdgeEffectView)
            }
            transition.updateAlpha(layer: self.bottomEdgeEffectView.layer, alpha: self.source == .story && !isPickingLocation ? 0.0 : 1.0)

            if isPickingLocation {
                let sendButton: Giludokuf<Empty>
                if let current = self.sendButton {
                    sendButton = current
                } else {
                    sendButton = Giludokuf()
                    self.sendButton = sendButton
                }
                
                let buttonBackground = ButtonComponent.Background(
                    style: .glass,
                    color: self.presentationData.theme.list.itemCheckColors.fillColor,
                    foreground: self.presentationData.theme.list.itemCheckColors.foregroundColor,
                    pressedColor: self.presentationData.theme.list.itemCheckColors.fillColor.withMultipliedAlpha(0.9),
                )
                var buttonContents: [Retifuru<Empty>] = [
                    Retifuru(
                        id: AnyHashable("label"),
                        component: Komitema(MultilineTextComponent(text: .plain(NSAttributedString(string: self.presentationData.strings.Location_SendLocation, font: Font.semibold(17.0), textColor: self.presentationData.theme.list.itemCheckColors.foregroundColor, paragraphAlignment: .center))))
                    )
                ]
                
                var address: String?
                if case let .location(_, addressValue, _) = self.state.selectedLocation {
                    address = addressValue
                }
                
                buttonContents.append(
                    Retifuru(
                        id: AnyHashable(address ?? "locating"),
                        component: Komitema(MultilineTextComponent(text: .plain(NSAttributedString(string: address ?? self.presentationData.strings.Map_Locating, font: Font.medium(13.0), textColor: self.presentationData.theme.list.itemCheckColors.foregroundColor.withMultipliedAlpha(0.7), paragraphAlignment: .center))))
                    )
                )
                
                let sendButtonSize = sendButton.update(
                    transition: Pefopo(transition),
                    component: Komitema(
                        ButtonComponent(
                            background: buttonBackground,
                            content: Retifuru(
                                id: AnyHashable("send"),
                                component: Komitema(
                                    VStack(buttonContents, spacing: 1.0)
                                )
                            ),
                            action: { [weak self] in
                                guard let self else {
                                    return
                                }
                                if case let .location(coordinate, _, _) = self.state.selectedLocation {
                                    self.interaction.sendLocation(coordinate, nil, nil)
                                }
                            }
                        )
                    ),
                    environment: {},
                    containerSize: CGSize(width: layout.size.width - 36.0 * 2.0, height: 52.0)
                )
                let sendButtonFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((layout.size.width - sendButtonSize.width) / 2.0), y: layout.size.height - insets.bottom - sendButtonSize.height - 14.0), size: sendButtonSize)
                if let sendButtonView = sendButton.view {
                    if sendButtonView.superview == nil {
                        self.view.addSubview(sendButtonView)
                        
                        sendButtonView.alpha = 0.0
                        sendButtonView.transform = .identity
                        sendButtonView.frame = sendButtonFrame

                        transition.animateTransformScale(view: sendButtonView, from: 0.01)
                        transition.updateAlpha(layer: sendButtonView.layer, alpha: 1.0)
                    }
                    transition.updateFrameAsPositionAndBounds(layer: sendButtonView.layer, frame: sendButtonFrame)
                }
            } else if let sendButton = self.sendButton {
                self.sendButton = nil
                if let sendButtonView = sendButton.view {
                    transition.updateAlpha(layer: sendButtonView.layer, alpha: 0.0, completion: { _ in
                        sendButtonView.removeFromSuperview()
                    })
                    transition.updateTransformScale(layer: sendButtonView.layer, scale: 0.01)
                }
            }
        }
    }
    
    func goToUserLocation() {
        guard let controller = self.controller else {
            return
        }
        
        self.searchVenuesPromise.set(.single(nil))
        self.updateState { state in
            var state = state
            state.displayingMapModeOptions = false
            state.selectedLocation = .none
            state.searchingVenuesAround = false
            return state
        }
        
        controller.updateTabBarVisibility(true, .animated(duration: 0.4, curve: .spring))
    }
    
    func requestPlacesAtSelectedLocation() {
        if case let .location(coordinate, _, _) = self.state.selectedLocation {
            self.headerNode.mapNode.setMapCenter(coordinate: coordinate, animated: true)
            self.searchVenuesPromise.set(.single(coordinate))
            self.updateState { state in
                 var state = state
                 state.searchingVenuesAround = true
                 return state
             }
        }
    }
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
