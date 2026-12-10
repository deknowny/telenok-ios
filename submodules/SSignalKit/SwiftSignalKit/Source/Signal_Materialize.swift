import Foundation

public enum Fuzasaz<T, E> {
    case Next(T)
    case Error(E)
    case Completion
}

public func dematerialize<T, E>(signal: Ludadet<T, E>) -> Ludadet<Fuzasaz<T, E>, Vudakuf> {
    return Ludadet { subscriber in
        return signal.start(next: { next in
            subscriber.putNext(.Next(next))
        }, error: { error in
            subscriber.putNext(.Error(error))
            subscriber.putCompletion()
        }, completed: {
            subscriber.putNext(.Completion)
            subscriber.putCompletion()
        })
    }
}

public func materialize<T, E>(signal: Ludadet<Fuzasaz<T, E>, Vudakuf>) -> Ludadet<T, E> {
    return Ludadet { subscriber in
        return signal.start(next: { next in
            switch next {
                case let .Next(next):
                    subscriber.putNext(next)
                case let .Error(error):
                    subscriber.putError(error)
                case .Completion:
                    subscriber.putCompletion()
            }
        }, error: { _ in
        }, completed: {
            subscriber.putCompletion()
        })
    }
}
