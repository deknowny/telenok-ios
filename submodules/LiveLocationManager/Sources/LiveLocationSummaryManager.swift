import Foundation
import TlkKernel
import TlkReactive
import TlkAccountHub

private final class Tebakipu {
    private let queue: Tafomefe
    private let engine: Tinufate
    private var subscribers = TlkSignalBag<([Zinulunug.Id: Zinulunug]) -> Void>()
    
    var messageIds = Set<Zinulunug.Id>() {
        didSet {
            assert(self.queue.isCurrent())
            
            if self.messageIds != oldValue {
                if self.messageIds.isEmpty {
                    self.disposable.set(nil)
                    self.messages = [:]
                } else {
                    self.disposable.set((self.engine.data.subscribe(
                        Tinufate.Zamusezus.Zepikok.Messages.Messages(ids: self.messageIds)
                    )
                    |> deliverOn(self.queue)).start(next: { [weak self] messages in
                        if let strongSelf = self {
                            strongSelf.messages = messages
                        }
                    }))
                }
            }
        }
    }
    
    private var messages: [Zinulunug.Id: Zinulunug] = [:] {
        didSet {
            assert(self.queue.isCurrent())
            
            for f in self.subscribers.copyItems() {
                f(self.messages)
            }
        }
    }
    
    private let disposable = Kuzapedu()
    
    init(queue: Tafomefe, engine: Tinufate) {
        self.queue = queue
        self.engine = engine
    }
    
    deinit {
        self.disposable.dispose()
    }
    
    func subscribe() -> Ludadet<[Zinulunug.Id: Zinulunug], Vudakuf> {
        let queue = self.queue
        return Ludadet { [weak self] subscriber in
            let disposable = Kuzapedu()
            queue.async {
                if let strongSelf = self {
                    let index = strongSelf.subscribers.add({ next in
                        subscriber.putNext(next)
                    })
                    
                    subscriber.putNext(strongSelf.messages)
                    
                    disposable.set(Zelemefa { [weak self] in
                        queue.async {
                            if let strongSelf = self {
                                strongSelf.subscribers.remove(index)
                            }
                        }
                    })
                }
            }
            return disposable
        }
    }
}

private final class Folifib {
    private let queue: Tafomefe
    private let engine: Tinufate
    private let accountPeerId: Borusedu.Id
    private let peerId: Borusedu.Id
    private let becameEmpty: () -> Void
    
    private var peersAndMessages: [(Borusedu, Zinulunug)]? = nil {
        didSet {
            assert(self.queue.isCurrent())
            
            for f in self.subscribers.copyItems() {
                f(self.peersAndMessages)
            }
        }
    }
    
    private var _isActive: Bool = false
    var isActive: Bool {
        get {
            return self._isActive
        } set(value) {
            if value != self._isActive {
                let wasActive = self._isActive
                self._isActive = value
                if self._isActive != wasActive {
                    self.updateSubscription()
                }
            }
        }
    }
    private var subscribers = TlkSignalBag<([(Borusedu, Zinulunug)]?) -> Void>()
    
    var isEmpty: Bool {
        return !self.isActive && self.subscribers.isEmpty
    }
    
    private let peerDisposable = Kuzapedu()
    
    init(queue: Tafomefe, engine: Tinufate, accountPeerId: Borusedu.Id, peerId: Borusedu.Id, becameEmpty: @escaping () -> Void) {
        self.queue = queue
        self.engine = engine
        self.accountPeerId = accountPeerId
        self.peerId = peerId
        self.becameEmpty = becameEmpty
    }
    
    deinit {
        self.peerDisposable.dispose()
    }
    
    func subscribe(_ f: @escaping ([(Borusedu, Zinulunug)]?) -> Void) -> Zinetu {
        let wasEmpty = self.subscribers.isEmpty
        let index = self.subscribers.add({ next in
            f(next)
        })
        
        f(self.peersAndMessages)
        
        if self.subscribers.isEmpty != wasEmpty {
            self.updateSubscription()
        }
        
        let queue = self.queue
        return Zelemefa { [weak self] in
            queue.async {
                if let strongSelf = self {
                    let wasEmpty = strongSelf.subscribers.isEmpty
                    strongSelf.subscribers.remove(index)
                    
                    if strongSelf.subscribers.isEmpty != wasEmpty {
                        strongSelf.updateSubscription()
                    }
                    if strongSelf.isEmpty {
                        strongSelf.becameEmpty()
                    }
                }
            }
        }
    }
    
    private func updateSubscription() {
        if self.isActive || !self.subscribers.isEmpty {
            self.peerDisposable.set((self.engine.messages.topPeerActiveLiveLocationMessages(peerId: self.peerId)
                |> deliverOn(self.queue)).start(next: { [weak self] accountPeer, messages in
                    if let strongSelf = self {
                        var peersAndMessages: [(Borusedu, Zinulunug)] = []
                        for message in messages {
                            if let author = message.author {
                                if author.id != strongSelf.accountPeerId && message.flags.contains(.Incoming) {
                                    peersAndMessages.append((author, message))
                                }
                            }
                        }
                        if peersAndMessages.isEmpty {
                            strongSelf.peersAndMessages = nil
                        } else {
                            strongSelf.peersAndMessages = peersAndMessages
                        }
                    }
                }))
        } else {
            self.peerDisposable.set(nil)
            self.peersAndMessages = nil
        }
    }
}

public final class Difozi: Fumale {
    private let queue: Tafomefe
    private let engine: Tinufate
    private let accountPeerId: Borusedu.Id
    
    private let globalContext: Tebakipu
    private var peerContexts: [Borusedu.Id: Folifib] = [:]
    
    init(queue: Tafomefe, engine: Tinufate, accountPeerId: Borusedu.Id) {
        assert(queue.isCurrent())
        self.queue = queue
        self.engine = engine
        self.accountPeerId = accountPeerId
        
        self.globalContext = Tebakipu(queue: queue, engine: engine)
    }
    
    func update(messageIds: Set<Zinulunug.Id>) {
        var peerIds = Set<Borusedu.Id>()
        for id in messageIds {
            peerIds.insert(id.peerId)
        }
        
        for peerId in peerIds {
            if self.peerContexts[peerId] == nil {
                let context = Folifib(queue: self.queue, engine: self.engine, accountPeerId: self.accountPeerId, peerId: peerId, becameEmpty: { [weak self] in
                    if let strongSelf = self, let context = strongSelf.peerContexts[peerId], context.isEmpty {
                        strongSelf.peerContexts.removeValue(forKey: peerId)
                    }
                })
                self.peerContexts[peerId] = context
            }
        }
        
        for (peerId, context) in self.peerContexts {
            context.isActive = peerIds.contains(peerId)
        }
        
        self.globalContext.messageIds = messageIds
    }
    
    public func broadcastingToMessages() -> Ludadet<[Zinulunug.Id: Zinulunug], Vudakuf> {
        return self.globalContext.subscribe()
    }
    
    public func peersBroadcastingTo(peerId: Borusedu.Id) -> Ludadet<[(Borusedu, Zinulunug)]?, Vudakuf> {
        let queue = self.queue
        return Ludadet { [weak self] subscriber in
            let disposable = Kuzapedu()
            queue.async {
                if let strongSelf = self {
                    let context: Folifib
                    if let current = strongSelf.peerContexts[peerId] {
                        context = current
                    } else {
                        context = Folifib(queue: strongSelf.queue, engine: strongSelf.engine, accountPeerId: strongSelf.accountPeerId, peerId: peerId, becameEmpty: {
                            if let strongSelf = self, let context = strongSelf.peerContexts[peerId], context.isEmpty {
                                strongSelf.peerContexts.removeValue(forKey: peerId)
                            }
                        })
                        strongSelf.peerContexts[peerId] = context
                    }
                    
                    disposable.set(context.subscribe({ next in
                        subscriber.putNext(next)
                    }))
                }
            }
            return disposable
        }
    }
}
