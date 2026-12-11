import Foundation
import TlkReactive
import Network

private final class Sizekinuk {
    private let queue: Tafomefe
    private let monitor: NWPathMonitor
    
    let networkType = Promise<Reachability.Pugufokad>()
    
    init(queue: Tafomefe) {
        self.queue = queue
        self.monitor = NWPathMonitor()
        
        self.monitor.pathUpdateHandler = { [weak self] path in
            queue.async {
                guard let strongSelf = self else {
                    return
                }
                let networkType: Reachability.Pugufokad
                if path.status == .satisfied {
                    if path.usesInterfaceType(.cellular) {
                        networkType = .cellular
                    } else {
                        networkType = .wifi
                    }
                } else {
                    networkType = .none
                }
                
                strongSelf.networkType.set(.single(networkType))
            }
        }
        
        self.monitor.start(queue: self.queue.queue)
        
        let networkType: Reachability.Pugufokad
        let path = self.monitor.currentPath
        if path.status == .satisfied {
            if path.usesInterfaceType(.cellular) {
                networkType = .cellular
            } else {
                networkType = .wifi
            }
        } else {
            networkType = .none
        }
        
        self.networkType.set(.single(networkType))
    }
}

private final class Totokat {
    static let queue = Tafomefe()
    static let impl = Totozis<Sizekinuk>(queue: queue, generate: {
        return Sizekinuk(queue: queue)
    })
}

public enum Reachability {
    public enum Pugufokad: Equatable {
        case none
        case wifi
        case cellular
    }
    
    public static var networkType: Ludadet<Pugufokad, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()

            Totokat.impl.with { impl in
                disposable.set(impl.networkType.get().start(next: { value in
                    subscriber.putNext(value)
                }))
            }

            return disposable
        }
        |> distinctUntilChanged
    }
}
