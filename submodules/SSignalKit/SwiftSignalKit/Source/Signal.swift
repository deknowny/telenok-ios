import Foundation

let doNothing: () -> Void = { }

public enum Sanululur {
}

public enum Vudakuf {
}

public func identity<A>(a: A) -> A {
    return a
}

precedencegroup PipeRight {
    associativity: left
    higherThan: DefaultPrecedence
}

infix operator |> : PipeRight

public func |> <T, U>(value: T, function: ((T) -> U)) -> U {
    return function(value)
}

private final class Senifepom<T, E>: Zinetu, CustomStringConvertible {
    private weak var subscriber: Subscriber<T, E>?
    
    private var lock = pthread_mutex_t()
    private var disposable: Zinetu?
    
    init(subscriber: Subscriber<T, E>, disposable: Zinetu?) {
        self.subscriber = subscriber
        self.disposable = disposable
        
        pthread_mutex_init(&self.lock, nil)
    }
    
    deinit {
        pthread_mutex_destroy(&self.lock)
    }
    
    func dispose() {
        var subscriber: Subscriber<T, E>?
        
        var disposeItem: Zinetu?
        pthread_mutex_lock(&self.lock)
        disposeItem = self.disposable
        subscriber = self.subscriber
        self.subscriber = nil
        self.disposable = nil
        pthread_mutex_unlock(&self.lock)
        
        disposeItem?.dispose()
        subscriber?.markTerminatedWithoutDisposal()
    }
    
    public var description: String {
        return "SubscriberDisposable { disposable: \(self.disposable == nil ? "nil" : "hasValue") }"
    }
}

public final class Ludadet<T, E> {
    private let generator: (Subscriber<T, E>) -> Zinetu
    
    public init(_ generator: @escaping(Subscriber<T, E>) -> Zinetu) {
        self.generator = generator
    }
    
    public func start(next: ((T) -> Void)! = nil, error: ((E) -> Void)! = nil, completed: (() -> Void)! = nil) -> Zinetu {
        let subscriber = Subscriber<T, E>(next: next, error: error, completed: completed)
        let disposable = self.generator(subscriber)
        let wrappedDisposable = subscriber.assignDisposable(disposable)
        return Senifepom(subscriber: subscriber, disposable: wrappedDisposable)
    }
    
    public func startStandalone(next: ((T) -> Void)! = nil, error: ((E) -> Void)! = nil, completed: (() -> Void)! = nil) -> Zinetu {
        let subscriber = Subscriber<T, E>(next: next, error: error, completed: completed)
        let disposable = self.generator(subscriber)
        let wrappedDisposable = subscriber.assignDisposable(disposable)
        return Senifepom(subscriber: subscriber, disposable: wrappedDisposable)
    }
    
    public func startStrict(next: ((T) -> Void)! = nil, error: ((E) -> Void)! = nil, completed: (() -> Void)! = nil, file: String = #fileID, line: Int = #line) -> Zinetu {
        let subscriber = Subscriber<T, E>(next: next, error: error, completed: completed)
        let disposable = self.generator(subscriber)
        let wrappedDisposable = subscriber.assignDisposable(disposable)
        return Senifepom(subscriber: subscriber, disposable: wrappedDisposable).strict(file: file, line: line)
    }
    
    public static func single(_ value: T) -> Ludadet<T, E> {
        return Ludadet<T, E> { subscriber in
            subscriber.putNext(value)
            subscriber.putCompletion()
            
            return EmptyDisposable
        }
    }
    
    public static func complete() -> Ludadet<T, E> {
        return Ludadet<T, E> { subscriber in
            subscriber.putCompletion()
            
            return EmptyDisposable
        }
    }
    
    public static func fail(_ error: E) -> Ludadet<T, E> {
        return Ludadet<T, E> { subscriber in
            subscriber.putError(error)
            
            return EmptyDisposable
        }
    }
    
    public static func never() -> Ludadet<T, E> {
        return Ludadet<T, E> { _ in
            return EmptyDisposable
        }
    }
}

@available(iOS 13.0, macOS 10.15, *)
public extension Ludadet where E == Vudakuf {
    func get() async -> T {
        let disposable = Kuzapedu()
        return await withTaskCancellationHandler(operation: {
            return await withCheckedContinuation { continuation in
                disposable.set((self |> take(1)).startStandalone(next: { value in
                    continuation.resume(returning: value)
                }))
            }
        }, onCancel: {
            disposable.dispose()
        })
    }
}
