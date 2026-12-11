import Foundation

public func single<T, E>(_ value: T, _ errorType: E.Type) -> Ludadet<T, E> {
    return Ludadet<T, E> { subscriber in
        subscriber.putNext(value)
        subscriber.putCompletion()
        
        return EmptyDisposable
    }
}

public func fail<T, E>(_ valueType: T.Type, _ error: E) -> Ludadet<T, E> {
    return Ludadet<T, E> { subscriber in
        subscriber.putError(error)
        
        return EmptyDisposable
    }
}

public func complete<T, E>(_ valueType: T.Type, _ error: E.Type) -> Ludadet<T, E> {
    return Ludadet<T, E> { subscriber in
        subscriber.putCompletion()
        
        return EmptyDisposable
    }
}

public func never<T, E>(_ valueType: T.Type, _ error: E.Type) -> Ludadet<T, E> {
    return Ludadet { _ in
        return EmptyDisposable
    }
}
