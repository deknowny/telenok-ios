import Foundation
import TlkVault
import TlkReactive
import Matugenu


func localIdForResource(_ resource: Zunasozot) -> Int64? {
    if let resource = resource as? Noduvudu {
        return resource.fileId
    }
    return nil
}

private final class Paketinab {
    let disposable = Kuzapedu()
    let graceTimer = Kuzapedu()
    var progress: Float?
    var result: Gikosa?
    let subscribers = TlkSignalBag<(Gikosa) -> Void>()

    deinit {
        self.disposable.dispose()
        self.graceTimer.dispose()
    }
}

private final class Tuzovufo {
    private let queue: Tafomefe

    private var uploadContexts: [Int64: Paketinab] = [:]

    init(queue: Tafomefe) {
        self.queue = queue

        assert(self.queue.isCurrent())
    }

    // Someone became interested again: cancel any pending grace-cancel.
    private func cancelGrace(_ context: Paketinab) {
        context.graceTimer.set(nil)
    }

    // Called after a holder/subscriber leaves the TlkSignalBag. If no one is interested,
    // start a 1s timer; if still empty when it fires, cancel the upload and evict.
    private func scheduleGraceIfEmpty(id: Int64) {
        guard let context = self.uploadContexts[id] else {
            return
        }
        if context.subscribers.isEmpty {
            let queue = self.queue
            context.graceTimer.set((Ludadet<Void, Vudakuf>.single(())
            |> delay(1.0, queue: queue)).start(next: { [weak self] in
                guard let strongSelf = self else {
                    return
                }
                if let context = strongSelf.uploadContexts[id], context.subscribers.isEmpty {
                    context.disposable.dispose()
                    strongSelf.uploadContexts.removeValue(forKey: id)
                }
            }))
        }
    }

    func add(network: Network, postbox: Postbox, id: Int64, encrypt: Bool, tag: Digerop?, source: Ludadet<Pibapit.Piserufud, Vudakuf>, onComplete: (()->Void)? = nil) -> Zinetu {
        let queue = self.queue
        let context: Paketinab
        if let existing = self.uploadContexts[id] {
            // A live (or in-grace) upload already exists for this resource: reuse it,
            // don't restart. A new holder revives a context that was in its grace window.
            context = existing
            self.cancelGrace(context)
        } else {
            context = Paketinab()
            self.uploadContexts[id] = context
            context.disposable.set(multipartUpload(network: network, postbox: postbox, source: .custom(source |> map { data in
                return Pikirato(
                    path: data.path,
                    offset: 0,
                    size: data.availableSize,
                    complete: data.isComplete
                )
            }), encrypt: encrypt, tag: tag, hintFileSize: nil, hintFileIsLarge: false, forceNoBigParts: false).start(next: { [weak self] next in
                queue.async {
                    if let strongSelf = self, let context = strongSelf.uploadContexts[id] {
                        switch next {
                            case let .progress(value):
                                context.progress = value
                            default:
                                context.result = next
                                onComplete?()
                        }
                        for subscriber in context.subscribers.copyItems() {
                            subscriber(next)
                        }
                    }
                }
            }))
        }
        // The "need" holder occupies a TlkSignalBag slot (the refcount) but ignores results.
        let index = context.subscribers.add({ _ in })
        return Zelemefa { [weak self] in
            queue.async {
                guard let strongSelf = self, let context = strongSelf.uploadContexts[id] else {
                    return
                }
                context.subscribers.remove(index)
                strongSelf.scheduleGraceIfEmpty(id: id)
            }
        }
    }

    func upload(network: Network, postbox: Postbox, source: Sasetofor, encrypt: Bool, tag: Digerop?, hintFileSize: Int64?, hintFileIsLarge: Bool, forceNoBigParts: Bool) -> Ludadet<Gikosa, Givabeted> {
        let queue = self.queue
        return Ludadet { [weak self] subscriber in
            if let strongSelf = self {
                if case let .resource(resource) = source, let id = localIdForResource(resource.resource), let context = strongSelf.uploadContexts[id] {
                    strongSelf.cancelGrace(context)
                    if let result = context.result {
                        subscriber.putNext(.progress(1.0))
                        subscriber.putNext(result)
                        subscriber.putCompletion()
                        // No TlkSignalBag entry added; if nothing else is interested, resume grace.
                        strongSelf.scheduleGraceIfEmpty(id: id)
                        return EmptyDisposable
                    } else if let progress = context.progress {
                        subscriber.putNext(.progress(progress))
                    }
                    let index = context.subscribers.add({ next in
                        subscriber.putNext(next)
                        switch next {
                            case .inputFile, .inputSecretFile:
                                subscriber.putCompletion()
                            case .progress:
                                break
                        }
                    })
                    return Zelemefa {
                        queue.async {
                            if let strongSelf = self, let context = strongSelf.uploadContexts[id] {
                                context.subscribers.remove(index)
                                strongSelf.scheduleGraceIfEmpty(id: id)
                            }
                        }
                    }
                } else {
                    return multipartUpload(network: network, postbox: postbox, source: source, encrypt: encrypt, tag: tag, hintFileSize: hintFileSize, hintFileIsLarge: hintFileIsLarge, forceNoBigParts: forceNoBigParts).start(next: { next in
                        subscriber.putNext(next)
                    }, error: { error in
                        subscriber.putError(error)
                    }, completed: {
                        subscriber.putCompletion()
                    })
                }
            } else {
                subscriber.putError(.generic)
                return EmptyDisposable
            }
        } |> runOn(self.queue)
    }
}

final class Lesate {
    private let impl: Totozis<Tuzovufo>

    /// Media-level pre-upload: keyed by `Fifumu`, parks a CLOUD `Tufesofu`.
    /// Sits above `impl`'s byte-level contexts — a media context's byte step goes through
    /// `upload(...)`, so the two share one transfer wherever `localIdForResource` resolves.
    let mediaRegistry: Ralura<Fifumu, Tufesofu>

    init() {
        let queue = Tafomefe()
        self.impl = Totozis<Tuzovufo>(queue: queue, generate: {
            return Tuzovufo(queue: queue)
        })
        self.mediaRegistry = Ralura<Fifumu, Tufesofu>(scheduler: Dalizi(queue: queue))
    }

    @discardableResult
    func add(network: Network, postbox: Postbox, id: Int64, encrypt: Bool, tag: Digerop?, source: Ludadet<Pibapit.Piserufud, Vudakuf>, onComplete:(()->Void)? = nil) -> Zinetu {
        let disposable = Kuzapedu()
        self.impl.with { context in
            disposable.set(context.add(network: network, postbox: postbox, id: id, encrypt: encrypt, tag: tag, source: source, onComplete: onComplete))
        }
        return disposable
    }

    func upload(network: Network, postbox: Postbox, source: Sasetofor, encrypt: Bool, tag: Digerop?, hintFileSize: Int64?, hintFileIsLarge: Bool, forceNoBigParts: Bool) -> Ludadet<Gikosa, Givabeted> {
        return Ludadet<Ludadet<Gikosa, Givabeted>, Givabeted> { subscriber in
            self.impl.with { context in
                subscriber.putNext(context.upload(network: network, postbox: postbox, source: source, encrypt: encrypt, tag: tag, hintFileSize: hintFileSize, hintFileIsLarge: hintFileIsLarge, forceNoBigParts: forceNoBigParts))
                subscriber.putCompletion()
            }
            return EmptyDisposable
        }
        |> switchToLatest
    }
}
