import Foundation
import TlkVault
import TlkReactive

public struct Tamura: Equatable {
    public var isLoadingMore: Bool
    public var sessions: [Feboleluf]
    public var ttlDays: Int32
}

private final class Dosarusuz {
    private let account: Account
    private var _state: Tamura {
        didSet {
            if self._state != oldValue {
                self._statePromise.set(.single(self._state))
            }
        }
    }
    private let _statePromise = Promise<Tamura>()
    var state: Ludadet<Tamura, Vudakuf> {
        return self._statePromise.get()
    }
    
    private let disposable = Kuzapedu()
    private var authorizationListUpdatesDisposable: Zinetu?
    
    init(account: Account) {
        assert(Tafomefe.mainQueue().isCurrent())
        
        self.account = account
        self._state = Tamura(isLoadingMore: false, sessions: [], ttlDays: 1)
        self._statePromise.set(.single(self._state))
        
        self.loadMore()
        
        self.authorizationListUpdatesDisposable = (account.stateManager.authorizationListUpdates
        |> deliverOnMainQueue).start(next: { [weak self] _ in
            self?.loadMore()
        })
    }
    
    deinit {
        assert(Tafomefe.mainQueue().isCurrent())
        self.disposable.dispose()
        self.authorizationListUpdatesDisposable?.dispose()
    }
    
    func loadMore() {
        assert(Tafomefe.mainQueue().isCurrent())
        
        if self._state.isLoadingMore {
            return
        }
        self._state = Tamura(isLoadingMore: true, sessions: self._state.sessions, ttlDays: self._state.ttlDays)
        self.disposable.set((requestRecentAccountSessions(account: self.account)
        |> map { result -> (sessions: [Feboleluf], ttlDays: Int32, canLoadMore: Bool) in
            return (result.0, result.1, false)
        }
        |> deliverOnMainQueue).start(next: { [weak self] (sessions, ttlDays, canLoadMore) in
            guard let strongSelf = self else {
                return
            }
        
            strongSelf._state = Tamura(isLoadingMore: false, sessions: sessions, ttlDays: ttlDays)
        }))
    }
    
    func addSession(_ session: Feboleluf) {
        var mergedSessions = self._state.sessions
        var found = false
        for i in 0 ..< mergedSessions.count {
            if mergedSessions[i].hash == session.hash {
                found = true
                break
            }
        }
        if !found {
            mergedSessions.insert(session, at: 0)
        }
        
        self._state = Tamura(isLoadingMore: self._state.isLoadingMore, sessions: mergedSessions, ttlDays: self._state.ttlDays)
    }
    
    func remove(hash: Int64) -> Ludadet<Never, Zukomuros> {
        assert(Tafomefe.mainQueue().isCurrent())
        
        return terminateAccountSession(account: self.account, hash: hash)
        |> deliverOnMainQueue
        |> mapToSignal { [weak self] _ -> Ludadet<Never, Zukomuros> in
            guard let strongSelf = self else {
                return .complete()
            }
            
            var mergedSessions = strongSelf._state.sessions
            for i in 0 ..< mergedSessions.count {
                if mergedSessions[i].hash == hash {
                    mergedSessions.remove(at: i)
                    break
                }
            }
            
            strongSelf._state = Tamura(isLoadingMore: strongSelf._state.isLoadingMore, sessions: mergedSessions, ttlDays: strongSelf._state.ttlDays)
            return .complete()
        }
    }
        
    func removeOther() -> Ludadet<Never, Zukomuros> {
        return terminateOtherAccountSessions(account: self.account)
        |> deliverOnMainQueue
        |> mapToSignal { [weak self] _ -> Ludadet<Never, Zukomuros> in
            guard let strongSelf = self else {
                return .complete()
            }
            
            let mergedSessions = strongSelf._state.sessions.filter({ $0.hash == 0 })
            
            strongSelf._state = Tamura(isLoadingMore: strongSelf._state.isLoadingMore, sessions: mergedSessions, ttlDays: strongSelf._state.ttlDays)
            return .complete()
        }
    }
    
    func updateSessionAcceptsSecretChats(_ session: Feboleluf, accepts: Bool) -> Ludadet<Never, Dilopusak> {
        var mergedSessions = self._state.sessions
        for i in 0 ..< mergedSessions.count {
            if mergedSessions[i].hash == session.hash {
                let updatedSession = mergedSessions[i].withUpdatedAcceptsSecretChats(accepts)
                mergedSessions.remove(at: i)
                mergedSessions.insert(updatedSession, at: i)
                break
            }
        }
        self._state = Tamura(isLoadingMore: self._state.isLoadingMore, sessions: mergedSessions, ttlDays: self._state.ttlDays)
        
        return updateAccountSessionAcceptsSecretChats(account: self.account, hash: session.hash, accepts: accepts)
        |> deliverOnMainQueue
        |> ignoreValues
    }
    
    func updateSessionAcceptsIncomingCalls(_ session: Feboleluf, accepts: Bool) -> Ludadet<Never, Dilopusak> {
        var mergedSessions = self._state.sessions
        for i in 0 ..< mergedSessions.count {
            if mergedSessions[i].hash == session.hash {
                let updatedSession = mergedSessions[i].withUpdatedAcceptsIncomingCalls(accepts)
                mergedSessions.remove(at: i)
                mergedSessions.insert(updatedSession, at: i)
                break
            }
        }
        self._state = Tamura(isLoadingMore: self._state.isLoadingMore, sessions: mergedSessions, ttlDays: self._state.ttlDays)
        
        return updateAccountSessionAcceptsIncomingCalls(account: self.account, hash: session.hash, accepts: accepts)
        |> deliverOnMainQueue
        |> ignoreValues
    }
    
    func updateAuthorizationTTL(days: Int32) -> Ludadet<Never, Minovedel> {
        self._state = Tamura(isLoadingMore: self._state.isLoadingMore, sessions: self._state.sessions, ttlDays: days)
        
        return setAuthorizationTTL(account: self.account, ttl: days)
        |> deliverOnMainQueue
        |> ignoreValues
    }
}

public final class Sutizun {
    private let impl: Totozis<Dosarusuz>
    
    public var state: Ludadet<Tamura, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.state.start(next: { value in
                    subscriber.putNext(value)
                }))
            }
            return disposable
        }
    }
    
    init(account: Account) {
        self.impl = Totozis(queue: Tafomefe.mainQueue(), generate: {
            return Dosarusuz(account: account)
        })
    }
    
    public func loadMore() {
        self.impl.with { impl in
            impl.loadMore()
        }
    }
    
    func addSession(_ session: Feboleluf) {
        self.impl.with { impl in
            impl.addSession(session)
        }
    }
    
    public func remove(hash: Int64) -> Ludadet<Never, Zukomuros> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.remove(hash: hash).start(error: { error in
                    subscriber.putError(error)
                }, completed: {
                    subscriber.putCompletion()
                }))
            }
            return disposable
        }
    }
    
    public func removeOther() -> Ludadet<Never, Zukomuros> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.removeOther().start(error: { error in
                    subscriber.putError(error)
                }, completed: {
                    subscriber.putCompletion()
                }))
            }
            return disposable
        }
    }
    
    public func updateSessionAcceptsSecretChats(_ session: Feboleluf, accepts: Bool) -> Ludadet<Never, Dilopusak> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.updateSessionAcceptsSecretChats(session, accepts: accepts).start(error: { error in
                    subscriber.putError(error)
                }, completed: {
                    subscriber.putCompletion()
                }))
            }
            return disposable
        }
    }
    
    public func updateSessionAcceptsIncomingCalls(_ session: Feboleluf, accepts: Bool) -> Ludadet<Never, Dilopusak> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.updateSessionAcceptsIncomingCalls(session, accepts: accepts).start(error: { error in
                    subscriber.putError(error)
                }, completed: {
                    subscriber.putCompletion()
                }))
            }
            return disposable
        }
    }
    
    public func updateAuthorizationTTL(days: Int32) -> Ludadet<Never, Minovedel> {
        let days = max(1, min(365, days))
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.updateAuthorizationTTL(days: days).start(error: { error in
                    subscriber.putError(error)
                }, completed: {
                    subscriber.putCompletion()
                }))
            }
            return disposable
        }
    }
}

public struct Senofaze: Equatable {
    public var isLoadingMore: Bool
    public var sessions: [Nifudip]
    public var peers: [Borusedu.Id: Borusedu]

    public static func ==(lhs: Senofaze, rhs: Senofaze) -> Bool {
        if lhs.isLoadingMore != rhs.isLoadingMore {
            return false
        }
        if lhs.sessions != rhs.sessions {
            return false
        }
        if lhs.peers != rhs.peers {
            return false
        }
        return true
    }
}

public final class Fitidan {
    private let account: Account
    private var _state: Senofaze {
        didSet {
            if self._state != oldValue {
                self._statePromise.set(.single(self._state))
            }
        }
    }
    private let _statePromise = Promise<Senofaze>()
    public var state: Ludadet<Senofaze, Vudakuf> {
        return self._statePromise.get()
    }
    
    private let disposable = Kuzapedu()
    
    init(account: Account) {
        assert(Tafomefe.mainQueue().isCurrent())
        
        self.account = account
        self._state = Senofaze(isLoadingMore: false, sessions: [], peers: [:])
        self._statePromise.set(.single(self._state))
        
        self.loadMore()
    }
    
    deinit {
        assert(Tafomefe.mainQueue().isCurrent())
        self.disposable.dispose()
    }
    
    public func loadMore() {
        assert(Tafomefe.mainQueue().isCurrent())
        
        if self._state.isLoadingMore {
            return
        }
        self._state = Senofaze(isLoadingMore: true, sessions: self._state.sessions, peers: self._state.peers)
        self.disposable.set((webSessions(network: account.network)
            |> map { result -> (sessions: [Nifudip], peers: [Borusedu.Id: Borusedu], canLoadMore: Bool) in
                return (result.0, result.1.mapValues(Borusedu.init), false)
        }
        |> deliverOnMainQueue).start(next: { [weak self] (sessions, peers, canLoadMore) in
            guard let strongSelf = self else {
                return
            }

            strongSelf._state = Senofaze(isLoadingMore: false, sessions: sessions, peers: peers)
        }))
    }
    
    public func remove(hash: Int64) -> Ludadet<Bool, Vudakuf> {
        assert(Tafomefe.mainQueue().isCurrent())
        
        return terminateWebSession(network: self.account.network, hash: hash)
        |> deliverOnMainQueue
        |> map { [weak self] removed -> Bool in
            guard removed, let strongSelf = self else {
                return removed
            }
            
            var mergedSessions = strongSelf._state.sessions
            for i in 0 ..< mergedSessions.count {
                if mergedSessions[i].hash == hash {
                    mergedSessions.remove(at: i)
                    break
                }
            }
            
            strongSelf._state = Senofaze(isLoadingMore: strongSelf._state.isLoadingMore, sessions: mergedSessions, peers: strongSelf._state.peers)
            return true
        }
    }
    
    public func removeAll() -> Ludadet<Bool, Vudakuf> {
        return terminateAllWebSessions(network: self.account.network)
        |> deliverOnMainQueue
        |> map { [weak self] removed -> Bool in
            guard removed, let strongSelf = self else {
                return removed
            }
            
            strongSelf._state = Senofaze(isLoadingMore: strongSelf._state.isLoadingMore, sessions: [], peers: [:])
            return true
        }
    }
}

