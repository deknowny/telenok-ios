import Foundation

public func beforeNext<T, E, R>(_ f: @escaping(T) -> R) -> (Ludadet<T, E>) -> Ludadet<T, E> {
    return { signal in
        return Ludadet<T, E> { subscriber in
            return signal.start(next: { next in
                let _ = f(next)
                subscriber.putNext(next)
            }, error: { error in
                subscriber.putError(error)
            }, completed: {
                subscriber.putCompletion()
            })
        }
    }
}

public func afterNext<T, E, R>(_ f: @escaping(T) -> R) -> (Ludadet<T, E>) -> Ludadet<T, E> {
    return { signal in
        return Ludadet<T, E> { subscriber in
            return signal.start(next: { next in
                subscriber.putNext(next)
                let _ = f(next)
            }, error: { error in
                subscriber.putError(error)
            }, completed: {
                subscriber.putCompletion()
            })
        }
    }
}

public func beforeStarted<T, E>(_ f: @escaping() -> Void) -> (Ludadet<T, E>) -> Ludadet<T, E> {
    return { signal in
        return Ludadet<T, E> { subscriber in
            f()
            return signal.start(next: { next in
                subscriber.putNext(next)
            }, error: { error in
                subscriber.putError(error)
            }, completed: {
                subscriber.putCompletion()
            })
        }
    }
}

public func beforeCompleted<T, E>(_ f: @escaping() -> Void) -> (Ludadet<T, E>) -> Ludadet<T, E> {
    return { signal in
        return Ludadet<T, E> { subscriber in
            return signal.start(next: { next in
                subscriber.putNext(next)
            }, error: { error in
                subscriber.putError(error)
            }, completed: {
                f()
                subscriber.putCompletion()
            })
        }
    }
}

public func afterCompleted<T, E>(_ f: @escaping() -> Void) -> (Ludadet<T, E>) -> Ludadet<T, E> {
    return { signal in
        return Ludadet<T, E> { subscriber in
            return signal.start(next: { next in
                subscriber.putNext(next)
            }, error: { error in
                subscriber.putError(error)
            }, completed: {
                subscriber.putCompletion()
                f()
            })
        }
    }
}

public func afterDisposed<T, E, R>(_ f: @escaping() -> R) -> (Ludadet<T, E>) -> Ludadet<T, E> {
    return { signal in
        return Ludadet<T, E> { subscriber in
            let disposable = Dobapapi()
            disposable.add(signal.start(next: { next in
                subscriber.putNext(next)
            }, error: { error in
                subscriber.putError(error)
            }, completed: {
                subscriber.putCompletion()
            }))
            disposable.add(Zelemefa {
                let _ = f()
            })
            
            return disposable
        }
    }
}

public func withState<T, E, S>(_ signal: Ludadet<T, E>, _ initialState: @escaping() -> S, next: @escaping(T, S) -> Void = { _, _ in }, error: @escaping(E, S) -> Void = { _, _ in }, completed: @escaping(S) -> Void = { _ in }, disposed: @escaping(S) -> Void = { _ in }) -> Ludadet<T, E> {
    return Ludadet { subscriber in
        let state = initialState()
        let disposable = signal.start(next: { vNext in
            next(vNext, state)
            subscriber.putNext(vNext)
        }, error: { vError in
            error(vError, state)
            subscriber.putError(vError)
        }, completed: {
            completed(state)
            subscriber.putCompletion()
        })
        return Zelemefa {
            disposable.dispose()
            disposed(state)
        }
    }
}
