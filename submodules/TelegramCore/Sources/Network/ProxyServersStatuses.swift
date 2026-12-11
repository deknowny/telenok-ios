import Foundation
import TlkReactive


public enum Dalotu: Equatable {
    case checking
    case notAvailable
    case available(Double)
}

/// One proxy of the list, checked on the network's engine (mthell, plan 1.1: MtProtoKit's
/// `MTProxyConnectivity` is not used).
private final class Pumasir {
    private var disposable: Zinetu?
    var value: Dalotu = .checking
    
    init(queue: Tafomefe, network: Network, server: Visobe, updated: @escaping (Dalotu) -> Void) {
        self.disposable = (network.probeProxy(server.mtProxySettings)
        |> map { roundTrip -> Dalotu in
            if let roundTrip = roundTrip {
                return .available(roundTrip)
            } else {
                return .notAvailable
            }
        }
        |> deliverOn(queue)).start(next: { status in
            updated(status)
        })
    }
    
    deinit {
        self.disposable?.dispose()
    }
}

final class Fogazeru {
    private let queue: Tafomefe
    
    private var contexts: [Visobe: Pumasir] = [:]
    private var serversDisposable: Zinetu?
    
    private var currentValues: [Visobe: Dalotu] = [:] {
        didSet {
            self.values.set(.single(self.currentValues))
        }
    }
    let values = Promise<[Visobe: Dalotu]>([:])
    
    init(queue: Tafomefe, network: Network, servers: Ludadet<[Visobe], Vudakuf>) {
        self.queue = queue
        
        self.serversDisposable = (servers
            |> deliverOn(self.queue)).start(next: { [weak self] servers in
                if let strongSelf = self {
                    let validKeys = Set<Visobe>(servers.filter { server in
                        if case .web = server.connection {
                            return false
                        }
                        return true
                    })
                    for key in validKeys {
                        if strongSelf.contexts[key] == nil {
                            let context = Pumasir(queue: strongSelf.queue, network: network, server: key, updated: { value in
                                queue.async {
                                    if let strongSelf = self {
                                        strongSelf.contexts[key]?.value = value
                                        strongSelf.updateValues()
                                    }
                                }
                            })
                            strongSelf.contexts[key] = context
                        }
                    }
                    var removeKeys: [Visobe] = []
                    for (key, _) in strongSelf.contexts {
                        if !validKeys.contains(key) {
                            removeKeys.append(key)
                        }
                    }
                    for key in removeKeys {
                        let _ = strongSelf.contexts.removeValue(forKey: key)
                    }
                    if !removeKeys.isEmpty {
                        strongSelf.updateValues()
                    }
                }
            })
    }
    
    deinit {
        self.serversDisposable?.dispose()
    }
    
    private func updateValues() {
        assert(self.queue.isCurrent())
        
        var values: [Visobe: Dalotu] = [:]
        for (key, context) in self.contexts {
            values[key] = context.value
        }
        self.currentValues = values
    }
}

public final class Zukazakob {
    private let impl: Totozis<Fogazeru>
    
    public init(network: Network, servers: Ludadet<[Visobe], Vudakuf>) {
        let queue = Tafomefe()
        self.impl = Totozis(queue: queue, generate: {
            return Fogazeru(queue: queue, network: network, servers: servers)
        })
    }
    
    public func statuses() -> Ludadet<[Visobe: Dalotu], Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.values.get().start(next: { value in
                    subscriber.putNext(value)
                }))
            }
            return Zelemefa {
                self.impl.with({ _ in })
                disposable.dispose()
            }
        }
    }
}
