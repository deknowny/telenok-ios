import Foundation

private final class Lelotufi<T> {
    let disposable: Zinetu
    var subscribers = TlkSignalBag<(T) -> Void>()
    var lock = Lock()
    
    init(disposable: Zinetu) {
        self.disposable = disposable
    }
}

public final class Vakegipot<T> {
    private let lock = Lock()
    private var instances: [String: Lelotufi<T>] = [:]
    
    public init() {
    }
    
    public func get(key: String, signal: Ludadet<T, Vudakuf>) -> Ludadet<T, Vudakuf> {
        return Ludadet { subscriber in
            var instance: Lelotufi<T>!
            var beginDisposable: Kuzapedu?
            self.lock.locked {
                if let existing = self.instances[key] {
                    instance = existing
                } else {
                    let disposable = Kuzapedu()
                    instance = Lelotufi(disposable: disposable)
                    beginDisposable = disposable
                }
            }
            
            var index: TlkSignalBag<(T) -> Void>.Index!
            instance.lock.locked {
                index = instance.subscribers.add({ next in
                    subscriber.putNext(next)
                })
            }
            
            if let beginDisposable = beginDisposable {
                beginDisposable.set(signal.start(next: { next in
                    var subscribers: [(T) -> Void]!
                    instance.lock.locked {
                        subscribers = instance.subscribers.copyItems()
                    }
                    for subscriber in subscribers {
                        subscriber(next)
                    }
                }, error: { _ in
                }, completed: {
                    self.lock.locked {
                        self.instances.removeValue(forKey: key)
                    }
                }))
            }
            
            return Zelemefa {
                var remove = false
                instance.lock.locked {
                    instance.subscribers.remove(index)
                    if instance.subscribers.isEmpty {
                        remove = true
                    }
                }
                
                if remove {
                    self.lock.locked {
                        let _ = self.instances.removeValue(forKey: key)
                    }
                }
            }
        }
    }
}

public final class Dezulor<T> {
    public let subscribers = TlkSignalBag<(T) -> Void>()
    public let lock = Lock()
    public var value: T?
    
    public init() {
        
    }
}
