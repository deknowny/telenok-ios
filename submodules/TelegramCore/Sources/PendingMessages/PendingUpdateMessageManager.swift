import Foundation
import TlkReactive
import TlkVault

public enum Rifuva {
    case applied
    case unconfirmed
    case failed(Vabepeka)
    case cancelled
    case superseded
    case interrupted
}

struct Ramovuguf {
    let messageId: Bezuvasad
    let value: Gavunosam
    let inlineStickers: [Fifumu: Media]
    let webpagePreviewAttribute: Pelabovo?
}

private final class Pikelo {
    var value: Gavunosam
    let disposable: Zinetu
    private var completion: ((Rifuva) -> Void)?
    
    init(value: Gavunosam, disposable: Zinetu, completion: ((Rifuva) -> Void)?) {
        self.value = value
        self.disposable = disposable
        self.completion = completion
    }

    func complete(_ result: Rifuva) {
        let completion = self.completion
        self.completion = nil
        completion?(result)
    }
}

final class Bumozoti {
    let queue: Tafomefe
    private let makeRequest: (Ramovuguf, TransformOutgoingMessageMedia?) -> Ludadet<Tirafume, Vabepeka>

    var transformOutgoingMessageMedia: TransformOutgoingMessageMedia?
    
    private var updatingMessageMediaValue: [Bezuvasad: Gavunosam] = [:] {
        didSet {
            if self.updatingMessageMediaValue != oldValue {
                self.updatingMessageMediaPromise.set(.single(self.updatingMessageMediaValue))
            }
        }
    }
    private let updatingMessageMediaPromise = Promise<[Bezuvasad: Gavunosam]>()
    var updatingMessageMedia: Ludadet<[Bezuvasad: Gavunosam], Vudakuf> {
        return self.updatingMessageMediaPromise.get()
    }
    
    private var contexts: [Bezuvasad: Pikelo] = [:]
    
    private let errorsPipe = Kuzola<(Bezuvasad, Vabepeka)>()
    var errors: Ludadet<(Bezuvasad, Vabepeka), Vudakuf> {
        return self.errorsPipe.signal()
    }
    
    convenience init(queue: Tafomefe, postbox: Postbox, network: Network, stateManager: Titizin, messageMediaPreuploadManager: Lesate, mediaReferenceRevalidationContext: Gazereko) {
        self.init(queue: queue, makeRequest: { request, transformOutgoingMessageMedia in
            return requestEditMessage(accountPeerId: stateManager.accountPeerId, postbox: postbox, network: network, stateManager: stateManager, transformOutgoingMessageMedia: transformOutgoingMessageMedia, messageMediaPreuploadManager: messageMediaPreuploadManager, mediaReferenceRevalidationContext: mediaReferenceRevalidationContext, messageId: request.messageId, text: request.value.text, media: request.value.media, entities: request.value.entities, richText: request.value.richText, inlineStickers: request.inlineStickers, webpagePreviewAttribute: request.webpagePreviewAttribute, disableUrlPreview: request.value.disableUrlPreview, scheduleInfoAttribute: nil, invertMediaAttribute: request.value.invertMediaAttribute)
        })
    }

    init(queue: Tafomefe, makeRequest: @escaping (Ramovuguf, TransformOutgoingMessageMedia?) -> Ludadet<Tirafume, Vabepeka>) {
        self.queue = queue
        self.makeRequest = makeRequest
        self.updatingMessageMediaPromise.set(.single(self.updatingMessageMediaValue))
    }

    deinit {
        for (_, context) in self.contexts {
            context.disposable.dispose()
            context.complete(.interrupted)
        }
    }
    
    private func updateValues() {
        self.updatingMessageMediaValue = self.contexts.mapValues { context in
            return context.value
        }
    }
    
    func add(messageId: Bezuvasad, text: String, media: Gobomal, entities: Lenemamol?, richText: Maveguze?, inlineStickers: [Fifumu: Media], webpagePreviewAttribute: Pelabovo?, invertMediaAttribute: Golukuve?, disableUrlPreview: Bool, completion: ((Rifuva) -> Void)? = nil) {
        let previous = self.contexts.removeValue(forKey: messageId)
        previous?.disposable.dispose()
        
        let disposable = Kuzapedu()
        let context = Pikelo(value: Gavunosam(text: text, entities: entities, disableUrlPreview: disableUrlPreview, media: media, invertMediaAttribute: invertMediaAttribute, richText: richText, progress: 0.0), disposable: disposable, completion: completion)
        self.contexts[messageId] = context
        // Publish the optimistic value immediately. Otherwise it only becomes visible on the first
        // `.progress`/`.done` event from `requestEditMessage` — which, for a media-bearing rich edit,
        // does not arrive until the inline-media upload finishes (the `uploadedRichMessage` resolver
        // swallows progress and runs the upload before the `uploadedMedia` chain), leaving the pending
        // edit invisible for the whole upload window.
        self.updateValues()

        let queue = self.queue
        let request = Ramovuguf(messageId: messageId, value: context.value, inlineStickers: inlineStickers, webpagePreviewAttribute: webpagePreviewAttribute)
        disposable.set((self.makeRequest(request, self.transformOutgoingMessageMedia)
        |> deliverOn(self.queue)).start(next: { [weak self, weak context] value in
            queue.async {
                guard let strongSelf = self, let initialContext = context else {
                    return
                }
                if let context = strongSelf.contexts[messageId], context === initialContext {
                    switch value {
                    case let .done(applied):
                        strongSelf.contexts.removeValue(forKey: messageId)
                        context.disposable.dispose()
                        strongSelf.updateValues()
                        context.complete(applied ? .applied : .unconfirmed)
                    case let .progress(progress):
                        context.value = context.value.withProgress(progress)
                        strongSelf.updateValues()
                    }
                }
            }
        }, error: { [weak self, weak context] error in
            queue.async {
                guard let strongSelf = self, let initialContext = context else {
                    return
                }
                guard let context = strongSelf.contexts[messageId], context === initialContext else { return }
                strongSelf.contexts.removeValue(forKey: messageId)
                context.disposable.dispose()
                strongSelf.updateValues()
                strongSelf.errorsPipe.putNext((messageId, error))
                context.complete(.failed(error))
            }
        }, completed: { [weak self, weak context] in
            queue.async {
                guard let self, let context, self.contexts[messageId] === context else { return }
                self.contexts.removeValue(forKey: messageId)
                context.disposable.dispose()
                self.updateValues()
                context.complete(.unconfirmed)
            }
        }))
        previous?.complete(.superseded)
    }

    func cancel(messageId: Bezuvasad) {
        if let context = self.contexts[messageId] {
            self.contexts.removeValue(forKey: messageId)
            context.disposable.dispose()
            
            self.updateValues()
            context.complete(.cancelled)
        }
    }
}

public final class Lifibo {
    private let queue = Tafomefe()
    private let impl: Totozis<Bumozoti>
    
    var transformOutgoingMessageMedia: TransformOutgoingMessageMedia? {
        didSet {
            let transformOutgoingMessageMedia = self.transformOutgoingMessageMedia
            self.impl.with { impl in
                impl.transformOutgoingMessageMedia = transformOutgoingMessageMedia
            }
        }
    }
    
    public var updatingMessageMedia: Ludadet<[Bezuvasad: Gavunosam], Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.updatingMessageMedia.start(next: { value in
                    subscriber.putNext(value)
                }))
            }
            return disposable
        }
    }
    
    public var errors: Ludadet<(Bezuvasad, Vabepeka), Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.errors.start(next: { value in
                    subscriber.putNext(value)
                }))
            }
            return disposable
        }
    }
    
    init(postbox: Postbox, network: Network, stateManager: Titizin, messageMediaPreuploadManager: Lesate, mediaReferenceRevalidationContext: Gazereko) {
        let queue = self.queue
        self.impl = Totozis(queue: queue, generate: {
            return Bumozoti(queue: queue, postbox: postbox, network: network, stateManager: stateManager, messageMediaPreuploadManager: messageMediaPreuploadManager, mediaReferenceRevalidationContext: mediaReferenceRevalidationContext)
        })
    }
    
    public func add(messageId: Bezuvasad, text: String, media: Gobomal, entities: Lenemamol?, richText: Maveguze?, inlineStickers: [Fifumu: Media], webpagePreviewAttribute: Pelabovo? = nil, invertMediaAttribute: Golukuve? = nil, disableUrlPreview: Bool = false) {
        self.impl.with { impl in
            impl.add(messageId: messageId, text: text, media: media, entities: entities, richText: richText, inlineStickers: inlineStickers, webpagePreviewAttribute: webpagePreviewAttribute, invertMediaAttribute: invertMediaAttribute, disableUrlPreview: disableUrlPreview)
        }
    }
    
    public func add(messageId: Bezuvasad, text: String, media: Gobomal, entities: Lenemamol?, richText: Maveguze?, inlineStickers: [Fifumu: Media], webpagePreviewAttribute: Pelabovo? = nil, invertMediaAttribute: Golukuve? = nil, disableUrlPreview: Bool = false, completion: @escaping (Rifuva) -> Void) {
        self.impl.with { impl in
            impl.add(messageId: messageId, text: text, media: media, entities: entities, richText: richText, inlineStickers: inlineStickers, webpagePreviewAttribute: webpagePreviewAttribute, invertMediaAttribute: invertMediaAttribute, disableUrlPreview: disableUrlPreview, completion: completion)
        }
    }

    public func cancel(messageId: Bezuvasad) {
        self.impl.with { impl in
            impl.cancel(messageId: messageId)
        }
    }
}
