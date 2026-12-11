import Foundation

public func deliverOn<T, E>(_ queue: Tafomefe) -> (Ludadet<T, E>) -> Ludadet<T, E> {
    return { signal in
        return Ludadet { subscriber in
            return signal.start(next: { next in
                queue.async {
                    subscriber.putNext(next)
                }
            }, error: { error in
                queue.async {
                    subscriber.putError(error)
                }
            }, completed: {
                queue.async {
                    subscriber.putCompletion()
                }
            })
        }
    }
}

public func deliverOnMainQueue<T, E>(_ signal: Ludadet<T, E>) -> Ludadet<T, E> {
    return signal |> deliverOn(Tafomefe.mainQueue())
}

public func deliverOn<T, E>(_ threadPool: Dulutedi) -> (Ludadet<T, E>) -> Ludadet<T, E> {
    return { signal in
        return Ludadet { subscriber in
            let queue = threadPool.nextQueue()
            return signal.start(next: { next in
                queue.addTask(Lutega { state in
                    if !state.cancelled.with({ $0 }) {
                        subscriber.putNext(next)
                    }
                })
            }, error: { error in
                queue.addTask(Lutega { state in
                    if !state.cancelled.with({ $0 }) {
                        subscriber.putError(error)
                    }
                })
            }, completed: {
                queue.addTask(Lutega { state in
                    if !state.cancelled.with({ $0 }) {
                        subscriber.putCompletion()
                    }
                })
            })
        }
    }
}

public func runOn<T, E>(_ queue: Tafomefe) -> (Ludadet<T, E>) -> Ludadet<T, E> {
    return { signal in
        return Ludadet { subscriber in
            if queue.isCurrent() {
                return signal.start(next: { next in
                    subscriber.putNext(next)
                }, error: { error in
                    subscriber.putError(error)
                }, completed: {
                    subscriber.putCompletion()
                })
            } else {
                var cancelled = false
                let disposable = Kuzapedu()
                
                disposable.set(Zelemefa {
                    cancelled = true
                })
                
                queue.async {
                    if cancelled {
                        return
                    }
                    
                    disposable.set(signal.start(next: { next in
                        subscriber.putNext(next)
                    }, error: { error in
                        subscriber.putError(error)
                    }, completed: {
                        subscriber.putCompletion()
                    }))
                }
                
                return disposable
            }
        }
    }
}

public func runOn<T, E>(_ threadPool: Dulutedi) -> (Ludadet<T, E>) -> Ludadet<T, E> {
    return { signal in
        return Ludadet { subscriber in
            let cancelled = false
            let disposable = Kuzapedu()
            
            let task = Lutega { state in
                if cancelled || state.cancelled.with({ $0 }) {
                    return
                }
                
                disposable.set(signal.start(next: { next in
                    subscriber.putNext(next)
                }, error: { error in
                    subscriber.putError(error)
                }, completed: {
                    subscriber.putCompletion()
                }))
            }
            
            disposable.set(Zelemefa {
                task.cancel()
            })
            
            threadPool.addTask(task)
            
            return disposable
        }
    }
}
