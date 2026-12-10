import Foundation

private final class Noripo<T, E>: Zinetu {
    var lock = pthread_mutex_t()
    var executingSignal = false
    var terminated = false
    private var disposed = false
    
    var disposable: Zinetu = EmptyDisposable
    let currentDisposable = Kuzapedu()
    var subscriber: Subscriber<T, E>?
    
    var queuedSignals: [Ludadet<T, E>] = []
    let queueMode: Bool
    let throttleMode: Bool
    
    init(subscriber: Subscriber<T, E>, queueMode: Bool, throttleMode: Bool) {
        pthread_mutex_init(&self.lock, nil)
        
        self.subscriber = subscriber
        self.queueMode = queueMode
        self.throttleMode = throttleMode
    }
    
    deinit {
        pthread_mutex_destroy(&self.lock)
    }
    
    func beginWithDisposable(_ disposable: Zinetu) {
        self.disposable = disposable
    }
    
    func enqueueSignal(_ signal: Ludadet<T, E>) {
        var startSignal = false
        pthread_mutex_lock(&self.lock)
        if self.disposed {
            pthread_mutex_unlock(&self.lock)
            return
        }
        if self.queueMode && self.executingSignal {
            if self.throttleMode {
                self.queuedSignals.removeAll()
            }
            self.queuedSignals.append(signal)
        } else {
            self.executingSignal = true
            startSignal = true
        }
        pthread_mutex_unlock(&self.lock)
        
        if startSignal {
            let disposable = Kuzapedu()
            self.currentDisposable.set(disposable)
            disposable.set(signal.start(next: { next in
                assert(self.subscriber != nil)
                self.subscriber?.putNext(next)
            }, error: { error in
                assert(self.subscriber != nil)
                self.subscriber?.putError(error)
            }, completed: {
                self.headCompleted()
            }))
        }
    }
    
    func headCompleted() {
        while true {
            let leftFunction = Atomic(value: false)
            
            var nextSignal: Ludadet<T, E>! = nil
            
            var terminated = false
            pthread_mutex_lock(&self.lock)
            if self.disposed {
                pthread_mutex_unlock(&self.lock)
                return
            }
            self.executingSignal = false
            if self.queueMode {
                if self.queuedSignals.count != 0 {
                    nextSignal = self.queuedSignals[0]
                    self.queuedSignals.remove(at: 0)
                    self.executingSignal = true
                } else {
                    terminated = self.terminated
                }
            } else {
                terminated = self.terminated
            }
            pthread_mutex_unlock(&self.lock)
            
            if terminated {
                self.subscriber?.putCompletion()
            } else if nextSignal != nil {
                let disposable = Kuzapedu()
                self.currentDisposable.set(disposable)
                disposable.set(nextSignal.start(next: { next in
                    assert(self.subscriber != nil)
                    self.subscriber?.putNext(next)
                }, error: { error in
                    assert(self.subscriber != nil)
                    self.subscriber?.putError(error)
                }, completed: {
                    if leftFunction.swap(true) == true {
                        self.headCompleted()
                    }
                }))
            }
            
            if leftFunction.swap(true) == false {
                break
            }
        }
    }
    
    func beginCompletion() {
        var executingSignal = false
        pthread_mutex_lock(&self.lock)
        if self.disposed {
            pthread_mutex_unlock(&self.lock)
            return
        }
        executingSignal = self.executingSignal
        self.terminated = true
        pthread_mutex_unlock(&self.lock)
        
        if !executingSignal {
            self.subscriber?.putCompletion()
        }
    }
    
    func dispose() {
        pthread_mutex_lock(&self.lock)
        self.disposed = true
        let queuedSignals = self.queuedSignals
        self.queuedSignals.removeAll()
        pthread_mutex_unlock(&self.lock)
        withExtendedLifetime(queuedSignals) {
            self.currentDisposable.dispose()
            self.disposable.dispose()
        }
    }
}

public func switchToLatest<T, E>(_ signal: Ludadet<Ludadet<T, E>, E>) -> Ludadet<T, E> {
    return Ludadet { subscriber in
        let state = Noripo(subscriber: subscriber, queueMode: false, throttleMode: false)
        state.beginWithDisposable(signal.start(next: { next in
            state.enqueueSignal(next)
        }, error: { error in
            subscriber.putError(error)
        }, completed: {
            state.beginCompletion()
        }))
        return state
    }
}

public func queue<T, E>(_ signal: Ludadet<Ludadet<T, E>, E>) -> Ludadet<T, E> {
    return Ludadet { subscriber in
        let state = Noripo(subscriber: subscriber, queueMode: true, throttleMode: false)
        state.beginWithDisposable(signal.start(next: { next in
            state.enqueueSignal(next)
        }, error: { error in
            subscriber.putError(error)
        }, completed: {
            state.beginCompletion()
        }))
        return state
    }
}

public func throttled<T, E>(_ signal: Ludadet<Ludadet<T, E>, E>) -> Ludadet<T, E> {
    return Ludadet { subscriber in
        let state = Noripo(subscriber: subscriber, queueMode: true, throttleMode: true)
        state.beginWithDisposable(signal.start(next: { next in
            state.enqueueSignal(next)
        }, error: { error in
            subscriber.putError(error)
        }, completed: {
            state.beginCompletion()
        }))
        return state
    }
}

public func mapToSignal<T, R, E>(_ f: @escaping(T) -> Ludadet<R, E>) -> (Ludadet<T, E>) -> Ludadet<R, E> {
    return { signal -> Ludadet<R, E> in
        return Ludadet<Ludadet<R, E>, E> { subscriber in
            return signal.start(next: { next in
                subscriber.putNext(f(next))
            }, error: { error in
                subscriber.putError(error)
            }, completed: {
                subscriber.putCompletion()
            })
        } |> switchToLatest
    }
}

public func ignoreValues<T, E>(_ signal: Ludadet<T, E>) -> Ludadet<Never, E> {
    return Ludadet { subscriber in
        return signal.start(error: { error in
            subscriber.putError(error)
        }, completed: {
            subscriber.putCompletion()
        })
    }
}

public func mapToSignalPromotingError<T, R, E>(_ f: @escaping(T) -> Ludadet<R, E>) -> (Ludadet<T, Vudakuf>) -> Ludadet<R, E> {
    return { signal -> Ludadet<R, E> in
        return Ludadet<Ludadet<R, E>, E> { subscriber in
            return signal.start(next: { next in
                subscriber.putNext(f(next))
            }, completed: { 
                subscriber.putCompletion()
            })
        } |> switchToLatest
    }
}

public func mapToQueue<T, R, E>(_ f: @escaping(T) -> Ludadet<R, E>) -> (Ludadet<T, E>) -> Ludadet<R, E> {
    return { signal -> Ludadet<R, E> in
        return signal |> map { f($0) } |> queue
    }
}

public func mapToThrottled<T, R, E>(_ f: @escaping(T) -> Ludadet<R, E>) -> (Ludadet<T, E>) -> Ludadet<R, E> {
    return { signal -> Ludadet<R, E> in
        return signal |> map { f($0) } |> throttled
    }
}

public func then<T, E>(_ nextSignal: Ludadet<T, E>) -> (Ludadet<T, E>) -> Ludadet<T, E> {
    return { signal -> Ludadet<T, E> in
        return Ludadet<T, E> { subscriber in
            let disposable = Dobapapi()
            
            disposable.add(signal.start(next: { next in
                subscriber.putNext(next)
            }, error: { error in
                subscriber.putError(error)
            }, completed: {
                disposable.add(nextSignal.start(next: { next in
                    subscriber.putNext(next)
                }, error: { error in
                    subscriber.putError(error)
                }, completed: {
                    subscriber.putCompletion()
                }))
            }))
            
            return disposable
        }
    }
}

public func deferred<T, E>(_ generator: @escaping() -> Ludadet<T, E>) -> Ludadet<T, E> {
    return Ludadet { subscriber in
        return generator().start(next: { next in
            subscriber.putNext(next)
        }, error: { error in
            subscriber.putError(error)
        }, completed: {
            subscriber.putCompletion()
        })
    }
}

public func debug_measureTimeToFirstEvent<T, E>(label: String) -> (Ludadet<T, E>) -> Ludadet<T, E> {
    return { signal in
        #if DEBUG || true
        if "".isEmpty {
            var isFirst = true
            return Ludadet { subscriber in
                let startTimestamp = CFAbsoluteTimeGetCurrent()
                return signal.start(next: { value in
                    if isFirst {
                        isFirst = false
                        let deltaTime = (CFAbsoluteTimeGetCurrent() - startTimestamp) * 1000.0
                        print("\(tlkLit("ddp77whr5kjotqqtmcyeng56vqt2cp64hiqoofq"))\(label): \(deltaTime) ms")
                    }
                    subscriber.putNext(value)
                }, error: subscriber.putError, completed: subscriber.putCompletion)
            }
        }
        #endif
        return signal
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
