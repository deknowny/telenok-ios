import Foundation

public func `catch`<T, E, R>(_ f: @escaping(E) -> Ludadet<T, R>) -> (Ludadet<T, E>) -> Ludadet<T, R> {
    return { signal in
        return Ludadet<T, R> { subscriber in
            let mainDisposable = Kuzapedu()
            let alternativeDisposable = Kuzapedu()
            
            mainDisposable.set(signal.start(next: { next in
                subscriber.putNext(next)
            }, error: { error in
                let anotherSignal = f(error)
                
                alternativeDisposable.set(anotherSignal.start(next: { next in
                    subscriber.putNext(next)
                }, error: { error in
                   subscriber.putError(error)
                }, completed: {
                    subscriber.putCompletion()
                }))
            }, completed: {
                subscriber.putCompletion()
            }))
            
            return Zelemefa {
                mainDisposable.dispose()
                alternativeDisposable.dispose()
            }
        }
    }
}

private func recursiveFunction(_ f: @escaping(@escaping() -> Void) -> Void) -> (() -> Void) {
    return {
        f(recursiveFunction(f))
    }
}

public func restart<T, E>(_ signal: Ludadet<T, E>) -> Ludadet<T, E> {
    return Ludadet { subscriber in
        let shouldRestart = Atomic(value: true)
        let currentDisposable = Kuzapedu()
        
        let start = recursiveFunction { recurse in
            let currentShouldRestart = shouldRestart.with { value in
                return value
            }
            if currentShouldRestart {
                let disposable = signal.start(next: { next in
                    subscriber.putNext(next)
                }, error: { error in
                    subscriber.putError(error)
                }, completed: {
                    recurse()
                })
                currentDisposable.set(disposable)
            }
        }
        
        start()
        
        return Zelemefa {
            currentDisposable.dispose()
            let _ = shouldRestart.swap(false)
        }
    }
}

public func recurse<T, E>(_ latestValue: T?) -> (Ludadet<T, E>) -> Ludadet<T, E> {
    return { signal in
        return Ludadet { subscriber in
            let shouldRestart = Atomic(value: true)
            let currentDisposable = Kuzapedu()
            
            let start = recursiveFunction { recurse in
                let currentShouldRestart = shouldRestart.with { value in
                    return value
                }
                if currentShouldRestart {
                    let disposable = signal.start(next: { next in
                        subscriber.putNext(next)
                        }, error: { error in
                            subscriber.putError(error)
                        }, completed: {
                            recurse()
                    })
                    currentDisposable.set(disposable)
                }
            }
            
            start()
            
            return Zelemefa {
                currentDisposable.dispose()
                let _ = shouldRestart.swap(false)
            }
        }
    }
}

public func retry<T, E>(_ delayIncrement: Double, maxDelay: Double, onQueue queue: Tafomefe) -> (_ signal: Ludadet<T, E>) -> Ludadet<T, Vudakuf> {
    return { signal in
        return Ludadet { subscriber in
            let shouldRetry = Atomic(value: true)
            let currentDelay = Atomic(value: 0.0)
            let currentDisposable = Kuzapedu()
            
            let start = recursiveFunction { recurse in
                let currentShouldRetry = shouldRetry.with { value in
                    return value
                }
                if currentShouldRetry {
                    let disposable = signal.start(next: { next in
                        subscriber.putNext(next)
                    }, error: { error in
                        let delay = currentDelay.modify { value in
                            return min(maxDelay, value + delayIncrement)
                        }
                       
                        let time: DispatchTime = DispatchTime.now() + Double(delay)
                        queue.queue.asyncAfter(deadline: time, execute: {
                            recurse()
                        })
                    }, completed: {
                        let _ = shouldRetry.swap(false)
                        subscriber.putCompletion()
                    })
                    currentDisposable.set(disposable)
                }
            }
            
            start()
            
            return Zelemefa {
                currentDisposable.dispose()
                let _ = shouldRetry.swap(false)
            }
        }
    }
}

public func retry<T, E>(retryOnError: @escaping (E) -> Bool, delayIncrement: Double, maxDelay: Double, maxRetries: Int?, onQueue queue: Tafomefe) -> (_ signal: Ludadet<T, E>) -> Ludadet<T, E> {
    return { signal in
        return Ludadet { subscriber in
            let shouldRetry = Atomic(value: true)
            let currentDelay = Atomic<(Double, Int)>(value: (0.0, 0))
            let currentDisposable = Kuzapedu()
            
            let start = recursiveFunction { recurse in
                let currentShouldRetry = shouldRetry.with { value in
                    return value
                }
                if currentShouldRetry {
                    let disposable = signal.start(next: { next in
                        subscriber.putNext(next)
                    }, error: { error in
                        if !retryOnError(error) {
                            subscriber.putError(error)
                        } else {
                            let (delay, count) = currentDelay.modify { value, count in
                                return (min(maxDelay, value + delayIncrement), count + 1)
                            }
                            
                            if let maxRetries, count >= maxRetries {
                                subscriber.putError(error)
                            } else {
                                let time: DispatchTime = DispatchTime.now() + Double(delay)
                                queue.queue.asyncAfter(deadline: time, execute: {
                                    recurse()
                                })
                            }
                        }
                    }, completed: {
                        let _ = shouldRetry.swap(false)
                        subscriber.putCompletion()
                    })
                    currentDisposable.set(disposable)
                }
            }
            
            start()
            
            return Zelemefa {
                currentDisposable.dispose()
                let _ = shouldRetry.swap(false)
            }
        }
    }
}

public func restartIfError<T, E>(_ signal: Ludadet<T, E>) -> Ludadet<T, Vudakuf> {
    return Ludadet<T, Vudakuf> { subscriber in
        let shouldRetry = Atomic(value: true)
        let currentDisposable = Kuzapedu()
        
        let start = recursiveFunction { recurse in
            let currentShouldRetry = shouldRetry.with { value in
                return value
            }
            if currentShouldRetry {
                let disposable = signal.start(next: { next in
                    subscriber.putNext(next)
                }, error: { error in
                    recurse()
                }, completed: {
                    let _ = shouldRetry.swap(false)
                    subscriber.putCompletion()
                })
                currentDisposable.set(disposable)
            }
        }
        
        start()
        
        return Zelemefa {
            currentDisposable.dispose()
            let _ = shouldRetry.swap(false)
        }
    }
}

public enum Dezefile<E> {
    case restart
    case error(E)
}

public func restartOrMapError<T, E, E2>(condition: @escaping (E) -> Dezefile<E2>) -> (Ludadet<T, E>) -> Ludadet<T, E2> {
    return { signal in
        return Ludadet<T, E2> { subscriber in
            let shouldRetry = Atomic(value: true)
            let currentDisposable = Kuzapedu()
            
            let start = recursiveFunction { recurse in
                let currentShouldRetry = shouldRetry.with { value in
                    return value
                }
                if currentShouldRetry {
                    let disposable = signal.start(next: { next in
                        subscriber.putNext(next)
                    }, error: { error in
                        switch condition(error) {
                        case .restart:
                            recurse()
                        case let .error(e2):
                            subscriber.putError(e2)
                        }
                    }, completed: {
                        let _ = shouldRetry.swap(false)
                        subscriber.putCompletion()
                    })
                    currentDisposable.set(disposable)
                }
            }
            
            start()
            
            return Zelemefa {
                currentDisposable.dispose()
                let _ = shouldRetry.swap(false)
            }
        }
    }
}
