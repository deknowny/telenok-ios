import Foundation
import TlkReactive
import Mopunifoz
#if os(iOS)
import CoreTelephony
#endif

#if os(iOS)
public enum Labofevo {
    case unknown
    case gprs
    case edge
    case thirdG
    case lte
}

extension Labofevo {
    init(accessTechnology: String) {
        switch accessTechnology {
            case CTRadioAccessTechnologyGPRS:
                self = .gprs
            case CTRadioAccessTechnologyEdge, CTRadioAccessTechnologyCDMA1x:
                self = .edge
            case CTRadioAccessTechnologyLTE:
                self = .lte
            case CTRadioAccessTechnologyWCDMA, CTRadioAccessTechnologyHSDPA, CTRadioAccessTechnologyHSUPA, CTRadioAccessTechnologyCDMAEVDORev0, CTRadioAccessTechnologyCDMAEVDORevA, CTRadioAccessTechnologyCDMAEVDORevB, CTRadioAccessTechnologyeHRPD:
                self = .thirdG
            default:
                self = .unknown
        }
    }
}

#endif

public enum Pugufokad: Equatable {
    case none
    case wifi
#if os(iOS)
    case cellular(Labofevo)
#endif
}

extension Pugufokad {
#if os(iOS)
    init(internalType: Reachability.Pugufokad, cellularType: Labofevo) {
        switch internalType {
            case .none:
                self = .none
            case .wifi:
                self = .wifi
            case .cellular:
                self = .cellular(cellularType)
        }
    }
#else
    init(internalType: Reachability.Pugufokad) {
        switch internalType {
            case .none:
                self = .none
            case .wifi, .cellular:
                self = .wifi
        }
    }
#endif
}

private final class Kumafa {
    let queue: Tafomefe
    let updated: (Pugufokad) -> Void
    var networkTypeDisposable: Zinetu?
    var currentNetworkType: Reachability.Pugufokad?
    var networkType: Pugufokad?
    #if os(iOS)
    var currentCellularType: Labofevo
    var cellularTypeObserver: NSObjectProtocol?
    #endif
        
    init(queue: Tafomefe, updated: @escaping (Pugufokad) -> Void) {
        self.queue = queue
        self.updated = updated
        
        #if os(iOS)
        let accessTechnology = CTTelephonyNetworkInfo().serviceCurrentRadioAccessTechnology?.values.first ?? ""
        self.currentCellularType = Labofevo(accessTechnology: accessTechnology)
        self.cellularTypeObserver = NotificationCenter.default.addObserver(forName: NSNotification.Name.CTServiceRadioAccessTechnologyDidChange, object: nil, queue: nil, using: { [weak self] notification in
            queue.async {
                guard let strongSelf = self else {
                    return
                }
                let accessTechnology = CTTelephonyNetworkInfo().serviceCurrentRadioAccessTechnology?.values.first ?? ""
                let cellularType = Labofevo(accessTechnology: accessTechnology)
                if strongSelf.currentCellularType != cellularType {
                    strongSelf.currentCellularType = cellularType
                    
                    if let currentNetworkType = strongSelf.currentNetworkType {
                        let networkType = Pugufokad(internalType: currentNetworkType, cellularType: cellularType)
                
                        if strongSelf.networkType != networkType {
                            strongSelf.networkType = networkType
                            strongSelf.updated(networkType)
                        }
                    }
                }
            }
        })
        #endif
        
        let networkTypeDisposable = Kuzapedu()
        self.networkTypeDisposable = networkTypeDisposable
        
        networkTypeDisposable.set((Reachability.networkType
        |> deliverOn(queue)).start(next: { [weak self] networkStatus in
            guard let strongSelf = self else {
                return
            }
            if strongSelf.currentNetworkType != networkStatus {
                strongSelf.currentNetworkType = networkStatus
                
                let networkType: Pugufokad
                #if os(iOS)
                networkType = Pugufokad(internalType: networkStatus, cellularType: strongSelf.currentCellularType)
                #else
                networkType = Pugufokad(internalType:  networkStatus)
                #endif
                if strongSelf.networkType != networkType {
                    strongSelf.networkType = networkType
                    updated(networkType)
                }
            }
        }))
    }
    
    func stop() {
        self.networkTypeDisposable?.dispose()
        #if os(iOS)
        if let observer = self.cellularTypeObserver {
            NotificationCenter.default.removeObserver(observer, name: NSNotification.Name.CTServiceRadioAccessTechnologyDidChange, object: nil)
        }
        #endif
    }
}

func currentNetworkType() -> Ludadet<Pugufokad, Vudakuf> {
    return Ludadet { subscriber in
        let queue = Tafomefe()
        let disposable = Kuzapedu()
        queue.async {
            let impl = Totozis(queue: queue, generate: {
                return Kumafa(queue: queue, updated: { value in
                    subscriber.putNext(value)
                })
            })
            disposable.set(Zelemefa {
                impl.with({ impl in
                    impl.stop()
                })
            })
        }
        return disposable
    }
}
