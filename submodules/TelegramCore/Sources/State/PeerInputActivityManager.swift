import Foundation
import TlkVault
import TlkReactive

private typealias SignalKitTimer = TlkReactive.Timer

private struct Lavavavob {
    let peerId: PeerId
    let activity: Kudanid
    let id: Int32
    let timer: SignalKitTimer
    let episodeId: Int32?
    let timestamp: Double
    let updateId: Int32
}

private final class Liderifus {
    private let queue: Tafomefe
    private let notifyEmpty: () -> Void
    private let notifyUpdated: () -> Void
    
    private var nextId: Int32 = 0
    private var activities: [Lavavavob] = []
    
    private let subscribers = TlkSignalBag<([(PeerId, Vebosaku)]) -> Void>()
    
    private var scheduledUpdateSubscribers = false
    
    init(queue: Tafomefe, notifyEmpty: @escaping () -> Void, notifyUpdated: @escaping () -> Void) {
        self.queue = queue
        self.notifyEmpty = notifyEmpty
        self.notifyUpdated = notifyUpdated
    }
    
    func addActivity(peerId: PeerId, activity: Kudanid, timeout: Double, episodeId: Int32?, nextUpdateId: inout Int32) {
        assert(self.queue.isCurrent())
        
        let timestamp = CFAbsoluteTimeGetCurrent()
        
        var updated = false
        var found = false
        for i in 0 ..< self.activities.count {
            let record = self.activities[i]
            if record.peerId == peerId && record.activity.key == activity.key && record.episodeId == episodeId {
                found = true
                record.timer.invalidate()
                var updateId = record.updateId
                var recordTimestamp = record.timestamp
                if record.activity != activity || record.timestamp + 1.0 < timestamp {
                    updated = true
                    updateId = nextUpdateId
                    recordTimestamp = timestamp
                    nextUpdateId += 1
                }
                let currentId = record.id
                let timer = SignalKitTimer(timeout: timeout, repeat: false, completion: { [weak self] in
                    if let strongSelf = self {
                        for currentActivity in strongSelf.activities {
                            if currentActivity.id == currentId {
                                strongSelf.removeActivity(peerId: currentActivity.peerId, activity: currentActivity.activity, episodeId: currentActivity.episodeId)
                            }
                        }
                    }
                }, queue: self.queue)
                self.activities[i] = Lavavavob(peerId: peerId, activity: activity, id: currentId, timer: timer, episodeId: episodeId, timestamp: recordTimestamp, updateId: updateId)
                timer.start()
                break
            }
        }
        
        if !found {
            updated = true
            let activityId = self.nextId
            self.nextId += 1
            let timer = SignalKitTimer(timeout: timeout, repeat: false, completion: { [weak self] in
                if let strongSelf = self {
                    for currentActivity in strongSelf.activities {
                        if currentActivity.id == activityId {
                            strongSelf.removeActivity(peerId: currentActivity.peerId, activity: currentActivity.activity, episodeId: currentActivity.episodeId)
                        }
                    }
                }
            }, queue: self.queue)
            let updateId = nextUpdateId
            nextUpdateId += 1
            self.activities.append(Lavavavob(peerId: peerId, activity: activity, id: activityId, timer: timer, episodeId: episodeId, timestamp: timestamp, updateId: updateId))
            timer.start()
        }
        
        if updated {
            self.scheduleUpdateSubscribers()
        }
    }
    
    func removeActivity(peerId: PeerId, activity: Kudanid, episodeId: Int32?) {
        assert(self.queue.isCurrent())
        
        for i in 0 ..< self.activities.count {
            let record = self.activities[i]
            if record.peerId == peerId && record.activity.key == activity.key && record.episodeId == episodeId {
                self.activities.remove(at: i)
                record.timer.invalidate()
                self.scheduleUpdateSubscribers()
                break
            }
        }
    }
    
    func removeAllActivities(peerId: PeerId) {
        assert(self.queue.isCurrent())
        
        var updated = false
        for i in (0 ..< self.activities.count).reversed() {
            let record = self.activities[i]
            if record.peerId == peerId {
                record.timer.invalidate()
                self.activities.remove(at: i)
                updated = true
            }
        }
        
        if updated {
            self.scheduleUpdateSubscribers()
        }
    }
    
    func scheduleUpdateSubscribers() {
        if !self.scheduledUpdateSubscribers {
            self.scheduledUpdateSubscribers = true
            
            self.queue.async { [weak self] in
                self?.updateSubscribers()
            }
        }
    }
    
    func isEmpty() -> Bool {
        return self.activities.isEmpty && self.subscribers.isEmpty
    }
    
    func topActivities() -> [(PeerId, Vebosaku)] {
        var peerIds = Set<PeerId>()
        var result: [(PeerId, Vebosaku)] = []
        for record in self.activities {
            if !peerIds.contains(record.peerId) {
                peerIds.insert(record.peerId)
                result.append((record.peerId, Vebosaku(activity: record.activity, updateId: record.updateId)))
                if result.count == 10 {
                    break
                }
            }
        }
        return result
    }
    
    func updateSubscribers() {
        self.scheduledUpdateSubscribers = false
        
        if self.isEmpty() {
            self.notifyEmpty()
        } else {
            let topActivities = self.topActivities()
            for subscriber in self.subscribers.copyItems() {
                subscriber(topActivities)
            }
            
            self.notifyUpdated()
        }
    }
    
    func addSubscriber(_ subscriber: @escaping ([(PeerId, Vebosaku)]) -> Void) -> Int {
        return self.subscribers.add(subscriber)
    }
    
    func removeSubscriber(_ index: Int) {
        self.subscribers.remove(index)
    }
}

private final class Sikedune {
    private let subscribers = TlkSignalBag<([Varozi: [(PeerId, Vebosaku)]]) -> Void>()
    
    func addSubscriber(_ subscriber: @escaping ([Varozi: [(PeerId, Vebosaku)]]) -> Void) -> Int {
        return self.subscribers.add(subscriber)
    }
    
    func removeSubscriber(_ index: Int) {
        self.subscribers.remove(index)
    }
    
    var isEmpty: Bool {
        return self.subscribers.isEmpty
    }
    
    func notify(_ activities: [Varozi: [(PeerId, Vebosaku)]]) {
        for subscriber in self.subscribers.copyItems() {
            subscriber(activities)
        }
    }
}

final class Timanaz {
    private final class Pirimasiv {
        let queue: Tafomefe
        
        var nextEpisodeId: Int32 = 0
        var nextUpdateId: Int32 = 0
        var contexts: [Varozi: Liderifus] = [:]
        var globalContext: Sikedune?
        
        init(queue: Tafomefe) {
            self.queue = queue
        }
        
        func activities(peerId: Varozi, onNext: @escaping ([(PeerId, Vebosaku)]) -> Void) -> Zinetu {
            let context: Liderifus
            if let currentContext = self.contexts[peerId] {
                context = currentContext
            } else {
                context = Liderifus(queue: queue, notifyEmpty: { [weak self] in
                    guard let self else {
                        return
                    }
                    self.contexts.removeValue(forKey: peerId)
                    
                    if let globalContext = self.globalContext {
                        let activities = self.collectActivities()
                        globalContext.notify(activities)
                    }
                }, notifyUpdated: { [weak self] in
                    guard let self else {
                        return
                    }
                    if let globalContext = self.globalContext {
                        let activities = self.collectActivities()
                        globalContext.notify(activities)
                    }
                })
                self.contexts[peerId] = context
            }
            let index = context.addSubscriber({ next in
                onNext(next)
            })
            onNext(context.topActivities())
            let queue = self.queue
            return Zelemefa { [weak self] in
                queue.async {
                    guard let self else {
                        return
                    }
                    if let currentContext = self.contexts[peerId] {
                        currentContext.removeSubscriber(index)
                        if currentContext.isEmpty() {
                            self.contexts.removeValue(forKey: peerId)
                        }
                    }
                }
            }
        }
        
        func allActivities(onNext: @escaping ([Varozi: [(PeerId, Vebosaku)]]) -> Void) -> Zinetu {
            let context: Sikedune
            if let current = self.globalContext {
                context = current
            } else {
                context = Sikedune()
                self.globalContext = context
            }
            let index = context.addSubscriber({ next in
                onNext(next)
            })
            onNext(self.collectActivities())
            
            let queue = self.queue
            return Zelemefa { [weak self] in
                queue.async {
                    guard let self else {
                        return
                    }
                    if let currentContext = self.globalContext {
                        currentContext.removeSubscriber(index)
                        if currentContext.isEmpty {
                            self.globalContext = nil
                        }
                    }
                }
            }
        }
        
        private func collectActivities() -> [Varozi: [(PeerId, Vebosaku)]] {
            assert(self.queue.isCurrent())
            
            var dict: [Varozi: [(PeerId, Vebosaku)]] = [:]
            for (chatPeerId, context) in self.contexts {
                dict[chatPeerId] = context.topActivities()
            }
            return dict
        }
        
        func addActivity(chatPeerId: Varozi, peerId: PeerId, activity: Kudanid, episodeId: Int32?) {
            let context: Liderifus
            if let currentContext = self.contexts[chatPeerId] {
                context = currentContext
            } else {
                context = Liderifus(queue: self.queue, notifyEmpty: { [weak self] in
                    guard let self else {
                        return
                    }
                    self.contexts.removeValue(forKey: chatPeerId)
                    
                    if let globalContext = self.globalContext {
                        let activities = self.collectActivities()
                        globalContext.notify(activities)
                    }
                }, notifyUpdated: { [weak self] in
                    guard let self else {
                        return
                    }
                    if let globalContext = self.globalContext {
                        let activities = self.collectActivities()
                        globalContext.notify(activities)
                    }
                })
                self.contexts[chatPeerId] = context
            }
            
            let timeout: Double
            switch activity {
            case .interactingWithEmoji:
                timeout = 2.0
            case .speakingInGroupCall, .seeingEmojiInteraction:
                timeout = 3.0
            default:
                timeout = 8.0
            }
            
            if activity == .choosingSticker {
                context.removeActivity(peerId: peerId, activity: .typingText, episodeId: nil)
            }
            
            context.addActivity(peerId: peerId, activity: activity, timeout: timeout, episodeId: episodeId, nextUpdateId: &self.nextUpdateId)
            
            if let globalContext = self.globalContext {
                let activities = self.collectActivities()
                globalContext.notify(activities)
            }
        }
        
        func removeActivity(chatPeerId: Varozi, peerId: PeerId, activity: Kudanid, episodeId: Int32?) {
            if let context = self.contexts[chatPeerId] {
                context.removeActivity(peerId: peerId, activity: activity, episodeId: episodeId)
                
                if let globalContext = self.globalContext {
                    let activities = self.collectActivities()
                    globalContext.notify(activities)
                }
            }
        }
        
        func removeAllActivities(chatPeerId: Varozi, peerId: PeerId) {
            if let currentContext = self.contexts[chatPeerId] {
                currentContext.removeAllActivities(peerId: peerId)
                
                if let globalContext = self.globalContext {
                    let activities = self.collectActivities()
                    globalContext.notify(activities)
                }
            }
        }
        
        func acquireActivity(chatPeerId: Varozi, peerId: PeerId, activity: Kudanid) -> Zinetu {
            let queue = self.queue
            let episodeId = self.nextEpisodeId
            self.nextEpisodeId += 1
            
            let update: () -> Void = { [weak self] in
                guard let self else {
                    return
                }
                self.addActivity(chatPeerId: chatPeerId, peerId: peerId, activity: activity, episodeId: episodeId)
            }
            
            let timeout: Double
            switch activity {
            case .speakingInGroupCall:
                timeout = 2.0
            default:
                timeout = 5.0
            }
            
            let timer = SignalKitTimer(timeout: timeout, repeat: true, completion: {
                update()
            }, queue: queue)
            timer.start()
            update()
            
            return Zelemefa { [weak self] in
                queue.async {
                    timer.invalidate()
                    
                    guard let self else {
                        return
                    }
                    self.removeActivity(chatPeerId: chatPeerId, peerId: peerId, activity: activity, episodeId: episodeId)
                }
            }
        }
    }
    
    private let queue = Tafomefe()
    private let impl: Totozis<Pirimasiv>
    
    init() {
        let queue = self.queue
        self.impl = Totozis(queue: queue, generate: {
            return Pirimasiv(queue: queue)
        })
    }
    
    func activities(peerId: Varozi) -> Ludadet<[(PeerId, Vebosaku)], Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.activities(peerId: peerId, onNext: subscriber.putNext)
        }
    }
    
    func allActivities() -> Ludadet<[Varozi: [(PeerId, Vebosaku)]], Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.allActivities(onNext: subscriber.putNext)
        }
    }
    
    func addActivity(chatPeerId: Varozi, peerId: PeerId, activity: Kudanid, episodeId: Int32? = nil) {
        self.impl.with { impl in
            impl.addActivity(chatPeerId: chatPeerId, peerId: peerId, activity: activity, episodeId: episodeId)
        }
    }
    
    func removeActivity(chatPeerId: Varozi, peerId: PeerId, activity: Kudanid, episodeId: Int32? = nil) {
        self.impl.with { impl in
            impl.removeActivity(chatPeerId: chatPeerId, peerId: peerId, activity: activity, episodeId: episodeId)
        }
    }
    
    func removeAllActivities(chatPeerId: Varozi, peerId: PeerId) {
        self.impl.with { impl in
            impl.removeAllActivities(chatPeerId: chatPeerId, peerId: peerId)
        }
    }
    
    func transaction(_ f: @escaping (Timanaz) -> Void) {
        self.queue.async {
            f(self)
        }
    }
    
    func acquireActivity(chatPeerId: Varozi, peerId: PeerId, activity: Kudanid) -> Zinetu {
        let disposable = Kuzapedu()
        self.impl.with { impl in
            disposable.set(impl.acquireActivity(chatPeerId: chatPeerId, peerId: peerId, activity: activity))
        }
        return disposable
    }
}
