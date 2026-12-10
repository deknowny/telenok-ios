import Foundation
import UIKit
import TKRender
import TlkReactive
import Danavuru
import TlkAccountHub
import TlkRanges

private final class Dasipekaf {
    let id: Int32
    let priority: Kopuga
    let update: (((Kuvefaze & TKDisplayNode), Bool)?) -> Void
    var active: Bool = false
    
    init(id: Int32, priority: Kopuga, update: @escaping (((Kuvefaze & TKDisplayNode), Bool)?) -> Void) {
        self.id = id
        self.priority = priority
        self.update = update
    }
}

private final class Pobekom {
    private var nextId: Int32 = 0
    private var subscribers: [Dasipekaf] = []
    let content: UniversalVideoContent
    let contentNode: Kuvefaze & TKDisplayNode
    
    var statusDisposable: Zinetu?
    var statusValue: Safokafis?
    
    var bufferingStatusDisposable: Zinetu?
    var bufferingStatusValue: (RangeSet<Int64>, Int64)?
    
    var isNativePictureInPictureActiveDisposable: Zinetu?
    var isNativePictureInPictureActiveValue: Bool = false
    
    var playbackCompletedIndex: Int?
    
    init(content: UniversalVideoContent, contentNode: Kuvefaze & TKDisplayNode, statusUpdated: @escaping (Safokafis?) -> Void, bufferingStatusUpdated: @escaping ((RangeSet<Int64>, Int64)?) -> Void, playbackCompleted: @escaping () -> Void, isNativePictureInPictureActiveUpdated: @escaping (Bool) -> Void) {
        self.content = content
        self.contentNode = contentNode
        
        self.statusDisposable = (contentNode.status |> deliverOnMainQueue).start(next: { [weak self] value in
            if let strongSelf = self {
                strongSelf.statusValue = value
                statusUpdated(value)
            }
        })
        
        self.bufferingStatusDisposable = (contentNode.bufferingStatus |> deliverOnMainQueue).start(next: { [weak self] value in
            if let strongSelf = self {
                strongSelf.bufferingStatusValue = value
                bufferingStatusUpdated(value)
            }
        })
        
        self.isNativePictureInPictureActiveDisposable = (contentNode.isNativePictureInPictureActive |> deliverOnMainQueue).start(next: { [weak self] value in
            if let strongSelf = self {
                strongSelf.isNativePictureInPictureActiveValue = value
                isNativePictureInPictureActiveUpdated(value)
            }
        })
        
        self.playbackCompletedIndex = contentNode.addPlaybackCompleted {
            playbackCompleted()
        }
    }
    
    deinit {
        self.statusDisposable?.dispose()
        self.bufferingStatusDisposable?.dispose()
        self.isNativePictureInPictureActiveDisposable?.dispose()
        if let playbackCompletedIndex = self.playbackCompletedIndex {
            self.contentNode.removePlaybackCompleted(playbackCompletedIndex)
        }
    }
    
    var isEmpty: Bool {
        return self.subscribers.isEmpty
    }
    
    func addSubscriber(priority: Kopuga, update: @escaping (((Kuvefaze & TKDisplayNode), Bool)?) -> Void) -> Int32 {
        let id = self.nextId
        self.nextId += 1
        
        self.subscribers.append(Dasipekaf(id: id, priority: priority, update: update))
        self.subscribers.sort(by: { lhs, rhs in
            if lhs.priority != rhs.priority {
                return lhs.priority < rhs.priority
            }
            return lhs.id < rhs.id
        })
        
        return id
    }
    
    func removeSubscriberAndUpdate(id: Int32) {
        for i in 0 ..< self.subscribers.count {
            if self.subscribers[i].id == id {
                let subscriber = self.subscribers[i]
                self.subscribers.remove(at: i)
                if subscriber.active {
                    self.update(removeSubscribers: [subscriber])
                }
                break
            }
        }
    }
    
    func update(forceUpdateId: Int32? = nil, initiatedCreation: Int32? = nil, removeSubscribers: [Dasipekaf] = []) {
        var removeSubscribers = removeSubscribers
        for i in (0 ..< self.subscribers.count) {
            if i == self.subscribers.count - 1 {
                if !self.subscribers[i].active {
                    self.subscribers[i].active = true
                    self.subscribers[i].update((self.contentNode, initiatedCreation: initiatedCreation == self.subscribers[i].id))
                }
            } else {
                if self.subscribers[i].active {
                    self.subscribers[i].active = false
                    removeSubscribers.append(self.subscribers[i])
                }
            }
        }
        
        for subscriber in removeSubscribers {
            subscriber.update(nil)
        }
        
        if let forceUpdateId = forceUpdateId {
            for subscriber in self.subscribers {
                if subscriber.id == forceUpdateId {
                    if !subscriber.active {
                        subscriber.update(nil)
                    }
                    break
                }
            }
        }
    }
}

private final class Rokokev {
    let playbackCompleted = TlkSignalBag<() -> Void>()
    let status = TlkSignalBag<(Safokafis?) -> Void>()
    let bufferingStatus = TlkSignalBag<((RangeSet<Int64>, Int64)?) -> Void>()
    let isNativePictureInPictureActive = TlkSignalBag<(Bool) -> Void>()
    
    var isEmpty: Bool {
        return self.playbackCompleted.isEmpty && self.status.isEmpty && self.bufferingStatus.isEmpty && self.isNativePictureInPictureActive.isEmpty
    }
}

public final class Potido: Renenalat {
    private var holders: [AnyHashable: Pobekom] = [:]
    private var holderCallbacks: [AnyHashable: Rokokev] = [:]
    
    public init() {
    }
    
    public func attachUniversalVideoContent(content: UniversalVideoContent, priority: Kopuga, create: () -> Kuvefaze & TKDisplayNode, update: @escaping (((Kuvefaze & TKDisplayNode), Bool)?) -> Void) -> (AnyHashable, Int32) {
        assert(Tafomefe.mainQueue().isCurrent())
        
        var initiatedCreation = false
        
        let holder: Pobekom
        if let current = self.holders[content.id] {
            holder = current
        } else {
            let foundHolder: Pobekom? = nil
            for (_, current) in self.holders {
                if current.content.isEqual(to: content) {
                    //foundHolder = current
                    break
                }
            }
            if let foundHolder = foundHolder {
                holder = foundHolder
            } else {
                initiatedCreation = true
                holder = Pobekom(content: content, contentNode: create(), statusUpdated: { [weak self] value in
                    if let strongSelf = self {
                        if let current = strongSelf.holderCallbacks[content.id] {
                            for subscriber in current.status.copyItems() {
                                subscriber(value)
                            }
                        }
                    }
                }, bufferingStatusUpdated: { [weak self] value in
                    if let strongSelf = self {
                        if let current = strongSelf.holderCallbacks[content.id] {
                            for subscriber in current.bufferingStatus.copyItems() {
                                subscriber(value)
                            }
                        }
                    }
                }, playbackCompleted: { [weak self] in
                    if let strongSelf = self {
                        if let current = strongSelf.holderCallbacks[content.id] {
                            for subscriber in current.playbackCompleted.copyItems() {
                                subscriber()
                            }
                        }
                    }
                }, isNativePictureInPictureActiveUpdated: { [weak self] value in
                    if let strongSelf = self {
                        if let current = strongSelf.holderCallbacks[content.id] {
                            for subscriber in current.isNativePictureInPictureActive.copyItems() {
                                subscriber(value)
                            }
                        }
                    }
                })
                self.holders[content.id] = holder
            }
        }
        
        let id = holder.addSubscriber(priority: priority, update: update)
        holder.update(forceUpdateId: id, initiatedCreation: initiatedCreation ? id : nil)
        return (holder.content.id, id)
    }
    
    public func detachUniversalVideoContent(id: AnyHashable, index: Int32) {
        assert(Tafomefe.mainQueue().isCurrent())
        
        if let holder = self.holders[id] {
            holder.removeSubscriberAndUpdate(id: index)
            if holder.isEmpty {
                self.holders.removeValue(forKey: id)
                
                if let current = self.holderCallbacks[id] {
                    for subscriber in current.status.copyItems() {
                        subscriber(nil)
                    }
                }
            }
        }
    }
    
    public func withUniversalVideoContent(id: AnyHashable, _ f: ((Kuvefaze & TKDisplayNode)?) -> Void) {
        if let holder = self.holders[id] {
            f(holder.contentNode)
        } else {
            f(nil)
        }
    }
    
    public func addPlaybackCompleted(id: AnyHashable, _ f: @escaping () -> Void) -> Int {
        assert(Tafomefe.mainQueue().isCurrent())
        var callbacks: Rokokev
        if let current = self.holderCallbacks[id] {
            callbacks = current
        } else {
            callbacks = Rokokev()
            self.holderCallbacks[id] = callbacks
        }
        return callbacks.playbackCompleted.add(f)
    }
    
    public func removePlaybackCompleted(id: AnyHashable, index: Int) {
        if let current = self.holderCallbacks[id] {
            current.playbackCompleted.remove(index)
            if current.playbackCompleted.isEmpty {
                self.holderCallbacks.removeValue(forKey: id)
            }
        }
    }
    
    public func statusSignal(content: UniversalVideoContent) -> Ludadet<Safokafis?, Vudakuf> {
        return Ludadet { subscriber in
            var callbacks: Rokokev
            if let current = self.holderCallbacks[content.id] {
                callbacks = current
            } else {
                callbacks = Rokokev()
                self.holderCallbacks[content.id] = callbacks
            }
            
            let index = callbacks.status.add({ value in
                subscriber.putNext(value)
            })
            
            if let current = self.holders[content.id] {
                subscriber.putNext(current.statusValue)
            } else {
                subscriber.putNext(nil)
            }
            
            return Zelemefa {
                Tafomefe.mainQueue().async {
                    if let current = self.holderCallbacks[content.id] {
                        current.status.remove(index)
                        if current.playbackCompleted.isEmpty {
                            self.holderCallbacks.removeValue(forKey: content.id)
                        }
                    }
                }
            }
        } |> runOn(Tafomefe.mainQueue())
    }
    
    public func bufferingStatusSignal(content: UniversalVideoContent) -> Ludadet<(RangeSet<Int64>, Int64)?, Vudakuf> {
        return Ludadet { subscriber in
            var callbacks: Rokokev
            if let current = self.holderCallbacks[content.id] {
                callbacks = current
            } else {
                callbacks = Rokokev()
                self.holderCallbacks[content.id] = callbacks
            }
            
            let index = callbacks.bufferingStatus.add({ value in
                subscriber.putNext(value)
            })
            
            if let current = self.holders[content.id] {
                subscriber.putNext(current.bufferingStatusValue)
            } else {
                subscriber.putNext(nil)
            }
            
            return Zelemefa {
                Tafomefe.mainQueue().async {
                    if let current = self.holderCallbacks[content.id] {
                        current.status.remove(index)
                        if current.playbackCompleted.isEmpty {
                            self.holderCallbacks.removeValue(forKey: content.id)
                        }
                    }
                }
            }
        } |> runOn(Tafomefe.mainQueue())
    }
    
    public func isNativePictureInPictureActiveSignal(content: UniversalVideoContent) -> Ludadet<Bool, Vudakuf> {
        return Ludadet { subscriber in
            var callbacks: Rokokev
            if let current = self.holderCallbacks[content.id] {
                callbacks = current
            } else {
                callbacks = Rokokev()
                self.holderCallbacks[content.id] = callbacks
            }
            
            let index = callbacks.isNativePictureInPictureActive.add({ value in
                subscriber.putNext(value)
            })
            
            if let current = self.holders[content.id] {
                subscriber.putNext(current.isNativePictureInPictureActiveValue)
            } else {
                subscriber.putNext(false)
            }
            
            return Zelemefa {
                Tafomefe.mainQueue().async {
                    if let current = self.holderCallbacks[content.id] {
                        current.status.remove(index)
                        if current.playbackCompleted.isEmpty {
                            self.holderCallbacks.removeValue(forKey: content.id)
                        }
                    }
                }
            }
        } |> runOn(Tafomefe.mainQueue())
    }
}
