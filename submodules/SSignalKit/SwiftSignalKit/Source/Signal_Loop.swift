import Foundation

public enum Nizofas<T> {
    case initial
    case loop(T)
}

public func feedbackLoop<R1, R, E>(once: @escaping (Nizofas<R1>) -> Ludadet<R1, E>?, reduce: @escaping (R1, R1) -> R1) -> Ludadet<R, E> {
    return Ludadet { subscriber in
        let currentDisposable = Kuzapedu()
        
        let state = Atomic<R1?>(value: nil)
        
        var loopAgain: (() -> Void)?
        
        let loopOnce: (Kuzapedu?) -> Void = { disposable in
            if let signal = once(.initial) {
                disposable?.set(signal.start(next: { next in
                    let _ = state.modify { value in
                        if let value = value {
                            return reduce(value, next)
                        } else {
                            return value
                        }
                    }
                }, error: { error in
                    subscriber.putError(error)
                }, completed: {
                    loopAgain?()
                }))
            } else {
                subscriber.putCompletion()
            }
        }
        
        loopAgain = { [weak currentDisposable] in
            loopOnce(currentDisposable)
        }
        
        loopOnce(currentDisposable)
        
        return Zelemefa {
            currentDisposable.dispose()
        }
    }
}
