import Foundation
import UIKit
import TlkCanvas
import TlkKernel
import TlkReactive
import TlkLook
import TlkAccountHub
import AppBundle
import CoreLocation
import PresentationDataUtils
import Vibotez
import Betogeto
import Repalinal

public enum Gezafo {
    case share(peer: Borusedu?, selfPeer: Borusedu?, hasLiveLocation: Bool)
    case pick
}

class Latelo {
    let sendLocation: (CLLocationCoordinate2D, String?, Gebavul?) -> Void
    let sendLiveLocation: (CLLocationCoordinate2D) -> Void
    let sendVenue: (Lidafutev, Int64?, String?) -> Void
    let toggleMapModeSelection: () -> Void
    let updateMapMode: (Mumino) -> Void
    let goToUserLocation: () -> Void
    let goToCoordinate: (CLLocationCoordinate2D, Bool) -> Void
    let openSearch: () -> Void
    let updateSearchQuery: (String) -> Void
    let dismissSearch: () -> Void
    let dismissInput: () -> Void
    let openHomeWorkInfo: () -> Void
    let showPlacesInThisArea: () -> Void
    
    init(sendLocation: @escaping (CLLocationCoordinate2D, String?, Gebavul?) -> Void, sendLiveLocation: @escaping (CLLocationCoordinate2D) -> Void, sendVenue: @escaping (Lidafutev, Int64?, String?) -> Void, toggleMapModeSelection: @escaping () -> Void, updateMapMode: @escaping (Mumino) -> Void, goToUserLocation: @escaping () -> Void, goToCoordinate: @escaping (CLLocationCoordinate2D, Bool) -> Void, openSearch: @escaping () -> Void, updateSearchQuery: @escaping (String) -> Void, dismissSearch: @escaping () -> Void, dismissInput: @escaping () -> Void, openHomeWorkInfo: @escaping () -> Void, showPlacesInThisArea: @escaping ()-> Void) {
        self.sendLocation = sendLocation
        self.sendLiveLocation = sendLiveLocation
        self.sendVenue = sendVenue
        self.toggleMapModeSelection = toggleMapModeSelection
        self.updateMapMode = updateMapMode
        self.goToUserLocation = goToUserLocation
        self.goToCoordinate = goToCoordinate
        self.openSearch = openSearch
        self.updateSearchQuery = updateSearchQuery
        self.dismissSearch = dismissSearch
        self.dismissInput = dismissInput
        self.openHomeWorkInfo = openHomeWorkInfo
        self.showPlacesInThisArea = showPlacesInThisArea
    }
}

let locationPickerVenuesEnabled = false

public final class Renonusaf: ViewController, Gobetize {
    public enum Source: Equatable {
        public enum PollMode: Equatable {
            case description
            case quizAnswer
            case option
            case richText
        }
        
        case generic
        case story
        case poll(PollMode)
    }
    
    private var controllerNode: Logagutot {
        return self.displayNode as! Logagutot
    }
    
    private let context: AccountContext
    private let mode: Gezafo
    let source: Source
    let initialLocation: CLLocationCoordinate2D?
    private let completion: (Lidafutev, Int64?, String?, String?, String?) -> Void
    private var presentationData: Gasutu
    private var presentationDataDisposable: Zinetu?
    let updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)?
    
    private var searchNavigationContentNode: Norudep?
    private var isSearchingDisposable = Kuzapedu()
    
    private let locationManager = Famemovom()
    private var permissionDisposable: Zinetu?
    
    private var interaction: Latelo?
    
    public var requestAttachmentMenuExpansion: () -> Void = {}
    public var updateNavigationStack: (@escaping ([Gobetize]) -> ([Gobetize], Ronaka?)) -> Void = { _ in }
    public var parentController: () -> ViewController? = {
        return nil
    }
    public var updateTabBarAlpha: (CGFloat, Baseven) -> Void = { _, _ in }
    public var updateTabBarVisibility: (Bool, Baseven) -> Void = { _, _ in }
    public var cancelPanGesture: () -> Void = { }
    public var isContainerPanning: () -> Bool = { return false }
    public var isContainerExpanded: () -> Bool = { return false }
    public var isMinimized: Bool = false
    
    private let style: Style
    public enum Style {
        case glass
        case legacy
    }
    
    public init(
        context: AccountContext,
        style: Style = .legacy,
        updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? = nil,
        mode: Gezafo,
        source: Source = .generic,
        initialLocation: CLLocationCoordinate2D? = nil,
        completion: @escaping (Lidafutev, Int64?, String?, String?, String?) -> Void
    ) {
        self.context = context
        self.style = style
        self.mode = mode
        self.source = source
        self.initialLocation = initialLocation
        self.completion = completion
        self.presentationData = updatedPresentationData?.initial ?? context.sharedContext.currentPresentationData.with { $0 }
        self.updatedPresentationData = updatedPresentationData
        
        let navigationBarPresentationData = Zitaralav(theme: Zutedomi(rootControllerTheme: self.presentationData.theme, edgeEffectColor: style == .glass ? .clear : nil), strings: Nidela(presentationStrings: self.presentationData.strings))
        
        super.init(navigationBarPresentationData: navigationBarPresentationData)
        
        self.navigationPresentation = .modal
        self._hasGlassStyle = true
        
        if case .share = mode {
            self.navigationItem.leftBarButtonItem = UIBarButtonItem(customView: UIView())
        } else {
            self.navigationItem.leftBarButtonItem = UIBarButtonItem(title: "___close", style: .plain, target: self, action: #selector(self.cancelPressed))
        }
        self.updateBarButtons()
        
        self.presentationDataDisposable = ((updatedPresentationData?.signal ?? context.sharedContext.presentationData)
        |> deliverOnMainQueue).start(next: { [weak self] presentationData in
            guard let strongSelf = self, strongSelf.presentationData.theme !== presentationData.theme else {
                return
            }
            strongSelf.presentationData = presentationData
            
            let navigationBarPresentationData = Zitaralav(theme: Zutedomi(rootControllerTheme: strongSelf.presentationData.theme, edgeEffectColor: style == .glass ? .clear : nil), strings: Nidela(presentationStrings: strongSelf.presentationData.strings))
            
            strongSelf.navigationBar?.updatePresentationData(navigationBarPresentationData, transition: .immediate)
            strongSelf.searchNavigationContentNode?.updatePresentationData(strongSelf.presentationData)
            
            strongSelf.updateBarButtons()
            
            if strongSelf.isNodeLoaded {
                strongSelf.controllerNode.updatePresentationData(presentationData)
            }
        })
                        
        self.interaction = Latelo(sendLocation: { [weak self] coordinate, name, geoAddress in
            guard let strongSelf = self else {
                return
            }
            strongSelf.completion(
                Lidafutev(
                    latitude: coordinate.latitude,
                    longitude: coordinate.longitude,
                    heading: nil,
                    accuracyRadius: nil,
                    venue: nil,
                    address: geoAddress,
                    liveBroadcastingTimeout: nil,
                    liveProximityNotificationRadius: nil
                ),
                nil,
                nil,
                name,
                geoAddress?.country
            )
            strongSelf.dismiss()
        }, sendLiveLocation: { [weak self] coordinate in
            guard let strongSelf = self else {
                return
            }
            DeviceAccess.authorizeAccess(to: .location(.live), locationManager: strongSelf.locationManager, presentationData: strongSelf.presentationData, present: { c, a in
                strongSelf.present(c, in: .window(.root), with: a)
            }, openSettings: {
                strongSelf.context.sharedContext.applicationBindings.openSettings()
            }, { [weak self] authorized in
                guard let strongSelf = self, authorized else {
                    return
                }
                var title = strongSelf.presentationData.strings.Map_LiveLocationGroupNewDescription
                if case let .share(peer, _, _) = strongSelf.mode, let peer = peer, case .user = peer {
                    title = strongSelf.presentationData.strings.Map_LiveLocationPrivateNewDescription(peer.compactDisplayTitle).string
                }
                
                let sourceView = strongSelf.controllerNode.liveLocationActionSourceView(extend: false) ?? strongSelf.view
                let controller = makeLiveLocationDurationContextController(
                    presentationData: strongSelf.presentationData,
                    sourceView: sourceView!,
                    title: title,
                    selectPeriod: { [weak self] period in
                        guard let self else {
                            return
                        }
                        self.completion(Lidafutev(coordinate: coordinate, liveBroadcastingTimeout: period), nil, nil, nil, nil)
                        self.dismiss()
                    }
                )
                strongSelf.presentInGlobalOverlay(controller)
            })
        }, sendVenue: { [weak self] venue, queryId, resultId in
            guard let strongSelf = self else {
                return
            }
            let venueType = venue.venue?.type ?? ""
            if ["home", "work"].contains(venueType) {
                completion(Lidafutev(latitude: venue.latitude, longitude: venue.longitude, heading: nil, accuracyRadius: nil, venue: nil, liveBroadcastingTimeout: nil, liveProximityNotificationRadius: nil), nil, nil, nil, nil)
            } else {
                completion(venue, queryId, resultId, venue.venue?.address, nil)
            }
            strongSelf.dismiss()
        }, toggleMapModeSelection: { [weak self] in
            guard let strongSelf = self else {
                return
            }
            strongSelf.controllerNode.updateState { state in
                var state = state
                state.displayingMapModeOptions = !state.displayingMapModeOptions
                return state
            }
        }, updateMapMode: { [weak self] mode in
            guard let strongSelf = self else {
                return
            }
            strongSelf.controllerNode.updateState { state in
                var state = state
                state.mapMode = mode
                state.displayingMapModeOptions = false
                return state
            }
        }, goToUserLocation: { [weak self] in
            guard let strongSelf = self else {
                return
            }
            strongSelf.controllerNode.goToUserLocation()
        }, goToCoordinate: { [weak self] coordinate, zoomOut in
            guard let strongSelf = self else {
                return
            }
            strongSelf.controllerNode.updateState { state in
                var state = state
                state.displayingMapModeOptions = false
                state.selectedLocation = .location(coordinate, nil, zoomOut)
                state.searchingVenuesAround = false
                return state
            }
        }, openSearch: { [weak self] in
            guard let self, let interaction = self.interaction, let navigationBar = self.navigationBar else {
                return
            }
            self.controllerNode.updateState { state in
                var state = state
                state.displayingMapModeOptions = false
                return state
            }
            
            switch style {
            case .glass:
                let _ = self.controllerNode.activateSearch(navigationBar: navigationBar)
                self.updateTabBarVisibility(false, .animated(duration: 0.4, curve: .spring))
            case .legacy:
                let contentNode = Norudep(presentationData: self.presentationData, interaction: interaction)
                self.searchNavigationContentNode = contentNode
                navigationBar.setContentNode(contentNode, animated: true)
                let isSearching = self.controllerNode.activateSearch(navigationBar: navigationBar)
                contentNode.activate()

                self.isSearchingDisposable.set((isSearching
                |> deliverOnMainQueue).start(next: { [weak self] value in
                    if let strongSelf = self, let searchNavigationContentNode = strongSelf.searchNavigationContentNode {
                        searchNavigationContentNode.updateActivity(value)
                    }
                }))
            }
        }, updateSearchQuery: { [weak self] query in
            guard let strongSelf = self else {
                return
            }
            strongSelf.controllerNode.searchContainerNode?.searchTextUpdated(text: query)
        }, dismissSearch: { [weak self] in
            guard let self, let navigationBar = self.navigationBar else {
                return
            }
            self.isSearchingDisposable.set(nil)
            self.searchNavigationContentNode?.deactivate()
            self.searchNavigationContentNode = nil
            navigationBar.setContentNode(nil, animated: true)
            self.controllerNode.deactivateSearch()
            
            if !self.controllerNode.isPickingLocation {
                self.updateTabBarVisibility(true, .animated(duration: 0.4, curve: .spring))
            }
        }, dismissInput: { [weak self] in
            guard let self else {
                return
            }
            self.searchNavigationContentNode?.deactivate()
            self.controllerNode.deactivateInput()
        }, openHomeWorkInfo: { [weak self] in
            guard let strongSelf = self else {
                return
            }
            let controller = textAlertController(context: strongSelf.context, updatedPresentationData: updatedPresentationData, title: strongSelf.presentationData.strings.Map_HomeAndWorkTitle, text: strongSelf.presentationData.strings.Map_HomeAndWorkInfo, actions: [Gabigo(type: .defaultAction, title: strongSelf.presentationData.strings.Common_OK, action: {})])
            strongSelf.present(controller, in: .window(.root))
        }, showPlacesInThisArea: { [weak self] in
            guard let strongSelf = self else {
                return
            }
            strongSelf.controllerNode.requestPlacesAtSelectedLocation()
        })
        
        self.scrollToTop = { [weak self] in
            if let strongSelf = self {
                strongSelf.controllerNode.scrollToTop()
            }
        }
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
        self.presentationDataDisposable?.dispose()
        self.permissionDisposable?.dispose()
        self.isSearchingDisposable.dispose()
    }
    
    private var locationAccessDenied = false
    private func updateBarButtons() {
        if self.locationAccessDenied {
            self.navigationItem.rightBarButtonItem = nil
        } else {
            if case .glass = self.style {
                
            } else {
                self.navigationItem.rightBarButtonItem = UIBarButtonItem(image: Kesulol.navigationCompactSearchIcon(self.presentationData.theme), style: .plain, target: self, action: #selector(self.searchPressed))
                self.navigationItem.rightBarButtonItem?.accessibilityLabel = self.presentationData.strings.Common_Search
            }
        }
    }
    
    override public func loadDisplayNode() {
        super.loadDisplayNode()
        guard let interaction = self.interaction else {
            return
        }
        
        self.displayNode = Logagutot(controller: self, context: self.context, presentationData: self.presentationData, mode: self.mode, source: self.source, interaction: interaction, locationManager: self.locationManager)
        self.displayNodeDidLoad()
        self.controllerNode.beganInteractiveDragging = { [weak self] in
            self?.requestAttachmentMenuExpansion()
        }
        self.controllerNode.locationAccessDeniedUpdated = { [weak self] denied in
            self?.locationAccessDenied = denied
            self?.updateBarButtons()
        }
        
        self.permissionDisposable = (DeviceAccess.authorizationStatus(subject: .location(.send))
        |> deliverOnMainQueue).start(next: { [weak self] next in
            guard let strongSelf = self else {
                return
            }
            switch next {
                case .notDetermined:
                    DeviceAccess.authorizeAccess(to: .location(.send), locationManager: strongSelf.locationManager, presentationData: strongSelf.presentationData, present: { c, a in
                        strongSelf.present(c, in: .window(.root), with: a)
                    }, openSettings: {
                        strongSelf.context.sharedContext.applicationBindings.openSettings()
                    })
                case .denied:
                    strongSelf.controllerNode.updateState { state in
                        var state = state
                        state.forceSelection = true
                        return state
                }
                default:
                    break
            }
        })
        
        self.navigationBar?.passthroughTouches = false
    }
    
    override public func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)
    
        self.controllerNode.containerLayoutUpdated(layout, navigationHeight: self.navigationLayout(layout: layout).navigationFrame.maxY, transition: transition)
    }
    
    @objc private func cancelPressed() {
        self.dismiss()
    }
    
    @objc(k18c69e74) func searchPressed() {
        self.requestAttachmentMenuExpansion()
        
        self.interaction?.openSearch()
    }
    
    func dismissSearchPressed() {
        self.interaction?.dismissSearch()
    }
    
    func updateSearchQuery(_ query: String) {
        self.interaction?.updateSearchQuery(query)
    }
    
    public func resetForReuse() {
        self.interaction?.updateMapMode(.map)
        self.interaction?.dismissSearch()
        self.scrollToTop?()
    }
    
    public var mediaPickerContext: Ronaka? {
        return Barodusuv()
    }
}

private final class Barodusuv: Ronaka {
}

public func storyLocationPickerController(
    context: AccountContext,
    location: CLLocationCoordinate2D?,
    dismissed: @escaping () -> Void,
    completion: @escaping (Lidafutev, Int64?, String?, String?, String?) -> Void
) -> ViewController {
    let presentationData = context.sharedContext.currentPresentationData.with({ $0 }).withUpdated(theme: defaultDarkColorPresentationTheme)
    let updatedPresentationData: (Gasutu, Ludadet<Gasutu, Vudakuf>) = (presentationData, .single(presentationData))
    let controller = Memeguk(context: context, updatedPresentationData: updatedPresentationData, style: .glass, chatLocation: nil, buttons: [.standalone], initialButton: .standalone, fromMenu: false, hasTextInput: false)
    controller.requestController = { _, present in
        let locationPickerController = Renonusaf(context: context, style: .glass, updatedPresentationData: updatedPresentationData, mode: .share(peer: nil, selfPeer: nil, hasLiveLocation: false), source: .story, initialLocation: location, completion: { location, queryId, resultId, address, countryCode in
            completion(location, queryId, resultId, address, countryCode)
        })
        present(locationPickerController, locationPickerController.mediaPickerContext)
        return true
    }
    controller.navigationPresentation = .flatModal
    controller.supportedOrientations = Falumekuz(regularSize: .all, compactSize: .portrait)
    controller.didDismiss = {
        dismissed()
    }
    return controller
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
