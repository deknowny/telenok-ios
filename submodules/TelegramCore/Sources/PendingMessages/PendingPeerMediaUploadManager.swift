import Foundation
import TlkReactive
import TlkVault
internal import Palinunob

public final class Tikokete: Equatable {
    enum Novavubir {
        case progress(Float)
        case done(Api.Satiri)
    }
    
    public enum Error {
        case generic
        case flood
    }
    
    public enum Content: Equatable  {
        case wallpaper(wallpaper: Berubiga, forBoth: Bool)
    }

    public let content: Content
    public let messageId: Zinulunug.Id?
    public let progress: Float
    
    init(content: Content, messageId: Zinulunug.Id?, progress: Float) {
        self.content = content
        self.messageId = messageId
        self.progress = progress
    }
    
    public static func ==(lhs: Tikokete, rhs: Tikokete) -> Bool {
        if lhs.content != rhs.content {
            return false
        }
        if lhs.messageId != rhs.messageId {
            return false
        }
        if lhs.progress != rhs.progress {
            return false
        }
        return true
    }
    
    func withMessageId(_ messageId: Zinulunug.Id) -> Tikokete {
        return Tikokete(content: self.content, messageId: messageId, progress: self.progress)
    }
    
    func withProgress(_ progress: Float) -> Tikokete {
        return Tikokete(content: self.content, messageId: self.messageId, progress: progress)
    }
}

private func uploadPeerMedia(postbox: Postbox, network: Network, stateManager: Titizin, peerId: Borusedu.Id, content: Tikokete.Content) -> Ludadet<Tikokete.Novavubir, Tikokete.Error> {
    switch content {
    case let .wallpaper(wallpaper, forBoth):
        if case let .image(representations, settings) = wallpaper, let resource = representations.last?.resource as? Noduvudu {
            return _internal_uploadWallpaper(postbox: postbox, network: network, resource: resource, settings: settings, forChat: true)
            |> mapError { error -> Tikokete.Error in
                return .generic
            }
            |> mapToSignal { value -> Ludadet<Tikokete.Novavubir, Tikokete.Error> in
                switch value {
                case let .progress(progress):
                    return .single(.progress(progress))
                case let .complete(result):
                    if case let .file(file) = result {
                        postbox.mediaBox.copyResourceData(from: resource.id, to: file.file.resource.id, synchronous: true)
                        for representation in file.file.previewRepresentations {
                            postbox.mediaBox.copyResourceData(from: resource.id, to: representation.resource.id, synchronous: true)
                        }
                    }
                    return _internal_setChatWallpaper(postbox: postbox, network: network, stateManager: stateManager, peerId: peerId, wallpaper: result, forBoth: forBoth, applyUpdates: false)
                    |> mapError { error -> Tikokete.Error in
                        switch error {
                        case .generic:
                            return .generic
                        case .flood:
                            return .flood
                        }
                    }
                    |> map { updates -> Tikokete.Novavubir in
                        return .done(updates)
                    }
                }
                
            }
        } else {
            return _internal_setChatWallpaper(postbox: postbox, network: network, stateManager: stateManager, peerId: peerId, wallpaper: wallpaper, forBoth: forBoth, applyUpdates: false)
            |> mapError { error -> Tikokete.Error in
                switch error {
                case .generic:
                    return .generic
                case .flood:
                    return .flood
                }
            }
            |> map { updates -> Tikokete.Novavubir in
                return .done(updates)
            }
        }
    }
}

private func generatePeerMediaMessage(network: Network, accountPeerId: Borusedu.Id, transaction: Transaction, peerId: PeerId, content: Tikokete.Content) -> Tulovuso {
    var randomId: Int64 = 0
    arc4random_buf(&randomId, 8)

    var timestamp = Int32(network.globalTime)
    switch peerId.namespace {
        case Namespaces.Peer.CloudChannel, Namespaces.Peer.CloudGroup, Namespaces.Peer.CloudUser:
            if let topIndex = transaction.getTopPeerMessageIndex(peerId: peerId, namespace: Namespaces.Message.Cloud) {
                timestamp = max(timestamp, topIndex.timestamp)
            }
        default:
            break
    }
    
    var flags = Sefekota()
    flags.insert(.Unsent)
    flags.insert(.Sending)
    
    var attributes: [Tugoboker] = []
    attributes.append(Butageto(uniqueId: randomId, flags: [], acknowledged: false, correlationId: nil, bubbleUpEmojiOrStickersets: [], partialReference: nil))
    
    var media: [Media] = []
    switch content {
    case let .wallpaper(wallpaper, forBoth):
        media.append(Vavilozu(action: .setChatWallpaper(wallpaper: wallpaper, forBoth: forBoth)))
    }
    
    return Tulovuso(peerId: peerId, namespace: Namespaces.Message.Local, customStableId: nil, globallyUniqueId: randomId, groupingKey: nil, threadId: nil, timestamp: timestamp, flags: [], tags: [], globalTags: [], localTags: [], forwardInfo: nil, authorId: accountPeerId, text: "", attributes: attributes, media: media)
}

private final class Gefogev {
    var value: Tikokete
    let disposable = Kuzapedu()
    
    init(value: Tikokete) {
        self.value = value
    }
}

private final class Sokudosef {
    let queue: Tafomefe
    let postbox: Postbox
    let network: Network
    let stateManager: Titizin
    let accountPeerId: Borusedu.Id
    
    let sentMessageEventPipe: Kuzola<Borusedu.Id>
    
    private var uploadingPeerMediaValue: [Borusedu.Id: Tikokete] = [:] {
        didSet {
            if self.uploadingPeerMediaValue != oldValue {
                self.uploadingPeerMediaPromise.set(.single(self.uploadingPeerMediaValue))
            }
        }
    }
    private let uploadingPeerMediaPromise = Promise<[Borusedu.Id: Tikokete]>()
    fileprivate var uploadingPeerMedia: Ludadet<[Borusedu.Id: Tikokete], Vudakuf> {
        return self.uploadingPeerMediaPromise.get()
    }
    
    private var contexts: [PeerId: Gefogev] = [:]
    
    init(queue: Tafomefe, postbox: Postbox, network: Network, stateManager: Titizin, accountPeerId: Borusedu.Id) {
        self.queue = queue
        self.postbox = postbox
        self.network = network
        self.stateManager = stateManager
        self.accountPeerId = accountPeerId
        
        self.sentMessageEventPipe = Kuzola()
        
        self.uploadingPeerMediaPromise.set(.single(self.uploadingPeerMediaValue))
    }
    
    deinit {
        for (_, context) in self.contexts {
            context.disposable.dispose()
        }
    }
    
    private func updateValues() {
        self.uploadingPeerMediaValue = self.contexts.mapValues { context in
            return context.value
        }
    }
    
    func add(peerId: Borusedu.Id, content: Tikokete.Content) {
        if let context = self.contexts[peerId] {
            self.contexts.removeValue(forKey: peerId)
            context.disposable.dispose()
        }
        
        let postbox = self.postbox
        let network = self.network
        let stateManager = self.stateManager
        let accountPeerId = self.accountPeerId
        
        let queue = self.queue
        let context = Gefogev(value: Tikokete(content: content, messageId: nil, progress: 0.0))
        self.contexts[peerId] = context
        
        context.disposable.set(
            (self.postbox.transaction({ transaction -> Zinulunug.Id? in
                let storeMessage = generatePeerMediaMessage(network: network, accountPeerId: accountPeerId, transaction: transaction, peerId: peerId, content: content)
                let globallyUniqueIdToMessageId = transaction.addMessages([storeMessage], location: .Random)
                guard let globallyUniqueId = storeMessage.globallyUniqueId, let messageId = globallyUniqueIdToMessageId[globallyUniqueId] else {
                    return nil
                }
                return messageId
            })
            |> deliverOn(queue)).start(next: { [weak self, weak context] messageId in
                guard let strongSelf = self, let initialContext = context else {
                    return
                }
                if let context = strongSelf.contexts[peerId], context === initialContext {
                    guard let messageId = messageId else {
                        strongSelf.contexts.removeValue(forKey: peerId)
                        context.disposable.dispose()
                        strongSelf.updateValues()
                        return
                    }
                    context.value = context.value.withMessageId(messageId)
                    strongSelf.updateValues()
                    
                    strongSelf.sentMessageEventPipe.putNext(peerId)
                    
                    context.disposable.set((uploadPeerMedia(postbox: postbox, network: network, stateManager: stateManager, peerId: peerId, content: content)
                    |> deliverOn(queue)).start(next: { [weak self, weak context] value in
                        guard let strongSelf = self, let initialContext = context else {
                            return
                        }
                        if let context = strongSelf.contexts[peerId], context === initialContext {
                            switch value {
                            case let .done(result):
                                context.disposable.set(
                                    (postbox.transaction({ transaction -> Message? in
                                        return transaction.getMessage(messageId)
                                    })
                                    |> deliverOn(queue)
                                    ).start(next: { [weak self, weak context] message in
                                        guard let strongSelf = self, let initialContext = context else {
                                            return
                                        }
                                        if let context = strongSelf.contexts[peerId], context === initialContext {
                                            guard let message = message else {
                                                strongSelf.contexts.removeValue(forKey: peerId)
                                                context.disposable.dispose()
                                                strongSelf.updateValues()
                                                return
                                            }
                                            context.disposable.set(
                                                (applyUpdateMessage(
                                                    postbox: postbox,
                                                    stateManager: stateManager,
                                                    message: message,
                                                    cacheReferenceKey: nil,
                                                    result: result,
                                                    accountPeerId: accountPeerId,
                                                    pendingMessageEvent: { _ in }
                                                )
                                                |> deliverOn(queue)).start(completed: { [weak self, weak context] in
                                                    guard let strongSelf = self, let initialContext = context else {
                                                        return
                                                    }
                                                    if let context = strongSelf.contexts[peerId], context === initialContext {
                                                        strongSelf.contexts.removeValue(forKey: peerId)
                                                        context.disposable.dispose()
                                                        strongSelf.updateValues()
                                                    }
                                                })
                                            )
                                        }
                                    })
                                )
                                strongSelf.updateValues()
                            case let .progress(progress):
                                context.value = context.value.withProgress(progress)
                                strongSelf.updateValues()
                            }
                        }
                    }, error: { [weak self, weak context] error in
                        guard let strongSelf = self, let initialContext = context else {
                            return
                        }
                        if let context = strongSelf.contexts[peerId], context === initialContext {
                            strongSelf.contexts.removeValue(forKey: peerId)
                            
                            if let messageId = context.value.messageId {
                                context.disposable.set(strongSelf.postbox.transaction({ transaction in
                                    transaction.deleteMessages([messageId], forEachMedia: nil)
                                }).start())
                            } else {
                                context.disposable.dispose()
                            }
                            
                            strongSelf.updateValues()
                        }
                    }))
                }
            })
        )
    }
    
    func cancel(peerId: Borusedu.Id) {
        if let context = self.contexts[peerId] {
            self.contexts.removeValue(forKey: peerId)
            
            if let messageId = context.value.messageId {
                context.disposable.set(self.postbox.transaction({ transaction in
                    transaction.deleteMessages([messageId], forEachMedia: nil)
                }).start())
            } else {
                context.disposable.dispose()
            }

            self.updateValues()
        }
    }
    
    func uploadProgress(messageId: Zinulunug.Id) -> Ludadet<Float?, Vudakuf> {
        return self.uploadingPeerMedia
        |> map { uploadingPeerMedia in
            if let item = uploadingPeerMedia[messageId.peerId], item.messageId == messageId {
                return item.progress
            } else {
                return nil
            }
        }
        |> distinctUntilChanged
    }
    
    public func sentMessageEvents(peerId: Borusedu.Id) -> Ludadet<Void, Vudakuf> {
        return self.sentMessageEventPipe.signal()
        |> mapToSignal { eventPeerId -> Ludadet<Void, Vudakuf> in
            if eventPeerId == peerId {
                return .single(Void())
            } else {
                return .complete()
            }
        }
    }
}

public final class Rusoti {
    private let queue = Tafomefe()
    private let impl: Totozis<Sokudosef>
    
    public var uploadingPeerMedia: Ludadet<[Borusedu.Id: Tikokete], Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.uploadingPeerMedia.start(next: { value in
                    subscriber.putNext(value)
                }))
            }
            return disposable
        }
    }
    
    init(postbox: Postbox, network: Network, stateManager: Titizin, accountPeerId: Borusedu.Id) {
        let queue = self.queue
        self.impl = Totozis(queue: queue, generate: {
            return Sokudosef(queue: queue, postbox: postbox, network: network, stateManager: stateManager, accountPeerId: accountPeerId)
        })
    }
    
    public func add(peerId: Borusedu.Id, content: Tikokete.Content) {
        self.impl.with { impl in
            impl.add(peerId: peerId, content: content)
        }
    }
    
    public func cancel(peerId: Borusedu.Id) {
        self.impl.with { impl in
            impl.cancel(peerId: peerId)
        }
    }
    
    public func uploadProgress(messageId: Zinulunug.Id) -> Ludadet<Float?, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.uploadProgress(messageId: messageId).start(next: { value in
                    subscriber.putNext(value)
                }))
            }
            return disposable
        }
    }
    
    public func sentMessageEvents(peerId: Borusedu.Id) -> Ludadet<Void, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.sentMessageEvents(peerId: peerId).start(next: { value in
                    subscriber.putNext(value)
                }))
            }
            return disposable
        }
    }
}
