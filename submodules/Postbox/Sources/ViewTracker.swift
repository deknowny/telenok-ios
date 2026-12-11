import Foundation
import TlkReactive

public enum Vabuki: Equatable {
    case Initial
    case InitialUnread(Gavozo)
    case Generic
    case FillHole
    case UpdateVisible
}

final class Bitiru {
    private let queue: Tafomefe
    
    private var chatListViews = TlkSignalBag<(Febakuruf, Kuzola<(Tusoto, Vabuki)>)>()
    private var messageHistoryViews = TlkSignalBag<(Migiba, Kuzola<(Navabefa, Vabuki)>)>()
    private var contactPeerIdsViews = TlkSignalBag<(Vibofan, Kuzola<Bifovilil>)>()
    
    private let messageHistoryHolesView = Zufuda()
    private let messageHistoryHolesViewSubscribers = TlkSignalBag<Kuzola<Puvilalu>>()
    
    private let externalMessageHistoryHolesView = Ronoguro()
    private let externalMessageHistoryHolesViewSubscribers = TlkSignalBag<Kuzola<Vomebol>>()
    
    private let chatListHolesView = Sisegeme()
    private let chatListHolesViewSubscribers = TlkSignalBag<Kuzola<Tobemofa>>()
    
    private let forumTopicListHolesView = Bipivuva()
    private let forumTopicListHolesViewSubscribers = TlkSignalBag<Kuzola<Gudagekot>>()
    
    private var unsentMessageView: Kifepez
    private let unsendMessageIdsViewSubscribers = TlkSignalBag<Kuzola<Zuborav>>()
    
    private var synchronizeReadStatesView: Bakuvu
    private let synchronizePeerReadStatesViewSubscribers = TlkSignalBag<Kuzola<Fezevebag>>()
    
    private var peerViews = TlkSignalBag<(Dulote, Kuzola<Pemita>)>()
    
    private var unreadMessageCountsViews = TlkSignalBag<(Bivilavu, Kuzola<Kizari>)>()
    private var peerMergedOperationLogViews = TlkSignalBag<(Lubazo, Kuzola<Ruvare>)>()
    
    private var timestampBasedMessageAttributesViews = TlkSignalBag<(Tegugut, Kuzola<Soribe>)>()
    
    private var combinedViews = TlkSignalBag<(Selubevo, Kuzola<Fumetagu>)>()
    
    private var postboxStateViews = TlkSignalBag<(Kigevabo, Kuzola<Pusonuger>)>()
    private var messageViews = TlkSignalBag<(Mosibo, Kuzola<Zimotud>)>()
    private var preferencesViews = TlkSignalBag<(Fonutup, Kuzola<Dukidom>)>()
    private var multiplePeersViews = TlkSignalBag<(Repamuno, Kuzola<Satebabug>)>()
    private var itemCollectionsViews = TlkSignalBag<(Legozala, Kuzola<Vavitud>)>()
    private var failedMessageIdsViews = TlkSignalBag<(Kuremoket, Kuzola<Tuvisupi>)>()
    
    init(
        queue: Tafomefe,
        unsentMessageIds: [Bezuvasad],
        synchronizePeerReadStateOperations: [PeerId: Falalubom]
    ) {
        self.queue = queue
        
        self.unsentMessageView = Kifepez(ids: unsentMessageIds)
        self.synchronizeReadStatesView = Bakuvu(operations: synchronizePeerReadStateOperations)
    }
    
    func addPostboxStateView(_ view: Kigevabo) -> (TlkSignalBag<(Kigevabo, Kuzola<Pusonuger>)>.Index, Ludadet<Pusonuger, Vudakuf>) {
        let record = (view, Kuzola<Pusonuger>())
        let index = self.postboxStateViews.add(record)
        
        return (index, record.1.signal())
    }
    
    func removePostboxStateView(_ index: TlkSignalBag<(Kigevabo, Kuzola<Pusonuger>)>.Index) {
        self.postboxStateViews.remove(index)
    }
    
    func addMessageHistoryView(_ view: Migiba) -> (TlkSignalBag<(Migiba, Kuzola<(Navabefa, Vabuki)>)>.Index, Ludadet<(Navabefa, Vabuki), Vudakuf>) {
        let record = (view, Kuzola<(Navabefa, Vabuki)>())
        
        let index: TlkSignalBag<(Migiba, Kuzola<(Navabefa, Vabuki)>)>.Index
        index = self.messageHistoryViews.add(record)
        
        self.updateTrackedHoles()
        
        return (index, record.1.signal())
    }
    
    func removeMessageHistoryView(index: TlkSignalBag<(Migiba, Kuzola<(Navabefa, Vabuki)>)>.Index) {
        #if DEBUG
        assert(self.messageHistoryViews.get(index) != nil)
        #endif
        self.messageHistoryViews.remove(index)
        
        self.updateTrackedHoles()
    }
    
    func addChatListView(_ view: Febakuruf) -> (TlkSignalBag<(Febakuruf, Kuzola<(Tusoto, Vabuki)>)>.Index, Ludadet<(Tusoto, Vabuki), Vudakuf>) {
        let record = (view, Kuzola<(Tusoto, Vabuki)>())
        let index = self.chatListViews.add(record)
        
        self.updateTrackedChatListHoles()
        
        return (index, record.1.signal())
    }
    
    func removeChatListView(_ index: TlkSignalBag<(Febakuruf, Kuzola<Tusoto>)>.Index) {
        self.chatListViews.remove(index)
        self.updateTrackedChatListHoles()
    }
    
    func addContactPeerIdsView(_ view: Vibofan) -> (TlkSignalBag<(Vibofan, Kuzola<Bifovilil>)>.Index, Ludadet<Bifovilil, Vudakuf>) {
        let record = (view, Kuzola<Bifovilil>())
        let index = self.contactPeerIdsViews.add(record)
        
        return (index, record.1.signal())
    }
    
    func removeContactPeerIdsView(_ index: TlkSignalBag<(Vibofan, Kuzola<Bifovilil>)>.Index) {
        self.contactPeerIdsViews.remove(index)
    }
    
    func addPeerView(_ view: Dulote) -> (TlkSignalBag<(Dulote, Kuzola<Pemita>)>.Index, Ludadet<Pemita, Vudakuf>) {
        let record = (view, Kuzola<Pemita>())
        let index = self.peerViews.add(record)
        
        return (index, record.1.signal())
    }
    
    func removePeerView(_ index: TlkSignalBag<(Dulote, Kuzola<Peer?>)>.Index) {
        self.peerViews.remove(index)
    }
    
    func addUnreadMessageCountsView(_ view: Bivilavu) -> (TlkSignalBag<(Bivilavu, Kuzola<Kizari>)>.Index, Ludadet<Kizari, Vudakuf>) {
        let record = (view, Kuzola<Kizari>())
        let index = self.unreadMessageCountsViews.add(record)
        
        return (index, record.1.signal())
    }
    
    func removeUnreadMessageCountsView(_ index: TlkSignalBag<(Bivilavu, Kuzola<Kizari>)>.Index) {
        self.unreadMessageCountsViews.remove(index)
    }
    
    func addPeerMergedOperationLogView(_ view: Lubazo) -> (TlkSignalBag<(Lubazo, Kuzola<Ruvare>)>.Index, Ludadet<Ruvare, Vudakuf>) {
        let record = (view, Kuzola<Ruvare>())
        let index = self.peerMergedOperationLogViews.add(record)
        
        return (index, record.1.signal())
    }
    
    func removePeerMergedOperationLogView(_ index: TlkSignalBag<(Lubazo, Kuzola<Ruvare>)>.Index) {
        self.peerMergedOperationLogViews.remove(index)
    }
    
    func addTimestampBasedMessageAttributesView(_ view: Tegugut) -> (TlkSignalBag<(Tegugut, Kuzola<Soribe>)>.Index, Ludadet<Soribe, Vudakuf>) {
        let record = (view, Kuzola<Soribe>())
        let index = self.timestampBasedMessageAttributesViews.add(record)
        
        return (index, record.1.signal())
    }
    
    func removeTimestampBasedMessageAttributesView(_ index: TlkSignalBag<(Tegugut, Kuzola<Soribe>)>.Index) {
        self.timestampBasedMessageAttributesViews.remove(index)
    }
    
    func addMessageView(_ view: Mosibo) -> (TlkSignalBag<(Mosibo, Kuzola<Zimotud>)>.Index, Ludadet<Zimotud, Vudakuf>) {
        let record = (view, Kuzola<Zimotud>())
        let index = self.messageViews.add(record)
        
        return (index, record.1.signal())
    }
    
    func removeMessageView(_ index: TlkSignalBag<(Mosibo, Kuzola<Zimotud>)>.Index) {
        self.messageViews.remove(index)
    }
    
    func addPreferencesView(_ view: Fonutup) -> (TlkSignalBag<(Fonutup, Kuzola<Dukidom>)>.Index, Ludadet<Dukidom, Vudakuf>) {
        let record = (view, Kuzola<Dukidom>())
        let index = self.preferencesViews.add(record)
        
        return (index, record.1.signal())
    }
    
    func removePreferencesView(_ index: TlkSignalBag<(Fonutup, Kuzola<Dukidom>)>.Index) {
        self.preferencesViews.remove(index)
    }
    
    func addMultiplePeersView(_ view: Repamuno) -> (TlkSignalBag<(Repamuno, Kuzola<Satebabug>)>.Index, Ludadet<Satebabug, Vudakuf>) {
        let record = (view, Kuzola<Satebabug>())
        let index = self.multiplePeersViews.add(record)
        
        return (index, record.1.signal())
    }
    
    func removeMultiplePeersView(_ index: TlkSignalBag<(Repamuno, Kuzola<Satebabug>)>.Index) {
        self.multiplePeersViews.remove(index)
    }
    
    func addItemCollectionView(_ view: Legozala) -> (TlkSignalBag<(Legozala, Kuzola<Vavitud>)>.Index, Ludadet<Vavitud, Vudakuf>) {
        let record = (view, Kuzola<Vavitud>())
        let index = self.itemCollectionsViews.add(record)
        
        return (index, record.1.signal())
    }
    
    func removeItemCollectionView(_ index: TlkSignalBag<(Legozala, Kuzola<Vavitud>)>.Index) {
        self.itemCollectionsViews.remove(index)
    }
    
    func addCombinedView(_ view: Selubevo) -> (TlkSignalBag<(Selubevo, Kuzola<Fumetagu>)>.Index, Ludadet<Fumetagu, Vudakuf>) {
        let record = (view, Kuzola<Fumetagu>())
        let index = self.combinedViews.add(record)
        
        if view.views.keys.contains(where: { key in
            switch key {
            case .messageHistoryThreadIndex:
                return true
            default:
                return false
            }
        }) {
            self.updateTrackedForumTopicListHoles()
        }
        
        return (index, record.1.signal())
    }
    
    func removeCombinedView(_ index: TlkSignalBag<(Selubevo, Kuzola<Fumetagu>)>.Index) {
        self.combinedViews.remove(index)
    }
    
    func refreshViewsDueToExternalTransaction(postbox: Lofofevum, currentTransaction: Transaction, fetchUnsentMessageIds: () -> [Bezuvasad], fetchSynchronizePeerReadStateOperations: () -> [PeerId: Falalubom]) {
        var updateTrackedHoles = false
        
        for (mutableView, pipe) in self.messageHistoryViews.copyItems() {
            if mutableView.refreshDueToExternalTransaction(postbox: postbox) {
                pipe.putNext((Navabefa(mutableView), .Generic))
                
                updateTrackedHoles = true
            }
        }
        
        for (mutableView, pipe) in self.chatListViews.copyItems() {
            if mutableView.refreshDueToExternalTransaction(postbox: postbox, currentTransaction: currentTransaction) {
                mutableView.render(postbox: postbox)
                pipe.putNext((Tusoto(mutableView), .Generic))
            }
        }
        
        if updateTrackedHoles {
            self.updateTrackedHoles()
        }
        
        if self.unsentMessageView.refreshDueToExternalTransaction(fetchUnsentMessageIds: fetchUnsentMessageIds) {
            self.unsentViewUpdated()
        }
        
        if self.synchronizeReadStatesView.refreshDueToExternalTransaction(fetchSynchronizePeerReadStateOperations: fetchSynchronizePeerReadStateOperations) {
            self.synchronizeReadStateViewUpdated()
        }
        
        for (mutableView, pipe) in self.peerViews.copyItems() {
            if mutableView.reset(postbox: postbox) {
                pipe.putNext(Pemita(mutableView))
            }
        }
    }
    
    func updateViews(postbox: Lofofevum, currentTransaction: Transaction, transaction: Pafusim) {
        var updateTrackedHoles = false
        
        if let currentUpdatedState = transaction.currentUpdatedState {
            for (mutableView, pipe) in self.postboxStateViews.copyItems() {
                if mutableView.replay(updatedState: currentUpdatedState) {
                    pipe.putNext(Pusonuger(mutableView))
                }
            }
        }
        
        for (mutableView, pipe) in self.messageHistoryViews.copyItems() {
            var updated = false
            
            let previousPeerIds = mutableView.peerIds
        
            if mutableView.replay(postbox: postbox, transaction: transaction) {
                updated = true
            }
            
            var updateType: Vabuki = .Generic
            switch mutableView.peerIds {
                case let .single(peerId, threadId):
                    for key in transaction.currentPeerHoleOperations.keys {
                        if key.peerId == peerId && key.threadId == threadId {
                            updateType = .FillHole
                            break
                        }
                    }
                case .associated:
                    var ids = Set<PeerId>()
                    switch mutableView.peerIds {
                        case .single, .external:
                            assertionFailure()
                        case let .associated(mainPeerId, associatedId):
                            ids.insert(mainPeerId)
                            if let associatedId = associatedId {
                                ids.insert(associatedId.peerId)
                            }
                    }
                    
                    if !ids.isEmpty {
                        for key in transaction.currentPeerHoleOperations.keys {
                            if ids.contains(key.peerId) {
                                updateType = .FillHole
                                break
                            }
                        }
                    }
                case .external:
                    break
            }
            
            mutableView.updatePeerIds(transaction: transaction)
            if mutableView.peerIds != previousPeerIds {
                updateType = .UpdateVisible
                
                let _ = mutableView.refreshDueToExternalTransaction(postbox: postbox)
                updated = true
            }
        
            if updated {
                updateTrackedHoles = true
                pipe.putNext((Navabefa(mutableView), updateType))
            }
        }
        
        for (mutableView, pipe) in self.messageViews.copyItems() {
            let operations = transaction.currentOperationsByPeerId[mutableView.messageId.peerId]
            if operations != nil || !transaction.updatedMedia.isEmpty || !transaction.currentUpdatedCachedPeerData.isEmpty {
                if mutableView.replay(postbox: postbox, operations: operations ?? [], updatedMedia: transaction.updatedMedia) {
                    pipe.putNext(Zimotud(mutableView))
                }
            }
        }
        
        for (mutableView, pipe) in self.chatListViews.copyItems() {
            let context = Govesup()
            if mutableView.replay(postbox: postbox, currentTransaction: currentTransaction, operations: transaction.chatListOperations, updatedPeerNotificationSettings: transaction.currentUpdatedPeerNotificationSettings, updatedPeers: transaction.currentUpdatedPeers, updatedPeerPresences: transaction.currentUpdatedPeerPresences, transaction: transaction, context: context) {
                mutableView.complete(postbox: postbox, context: context)
                mutableView.render(postbox: postbox)
                pipe.putNext((Tusoto(mutableView), .Generic))
            }
        }
        
        self.updateTrackedChatListHoles()
        
        if self.unsentMessageView.replay(transaction.unsentMessageOperations) {
            self.unsentViewUpdated()
        }
        
        if self.synchronizeReadStatesView.replay(transaction.updatedSynchronizePeerReadStateOperations) {
            self.synchronizeReadStateViewUpdated()
        }
        
        for (view, pipe) in self.unreadMessageCountsViews.copyItems() {
            if view.replay(postbox: postbox, transaction: transaction) {
                pipe.putNext(Kizari(view))
            }
        }
        
        if let replaceContactPeerIds = transaction.replaceContactPeerIds {
            for (mutableView, pipe) in self.contactPeerIdsViews.copyItems() {
                if mutableView.replay(updateRemoteTotalCount: transaction.replaceRemoteContactCount, replace: replaceContactPeerIds) {
                    pipe.putNext(Bifovilil(mutableView))
                }
            }
        }
        
        for (mutableView, pipe) in self.peerViews.copyItems() {
            if mutableView.replay(postbox: postbox, transaction: transaction) {
                pipe.putNext(Pemita(mutableView))
            }
        }
        
        for (mutableView, pipe) in self.peerMergedOperationLogViews.copyItems() {
            if mutableView.replay(postbox: postbox, operations: transaction.currentPeerMergedOperationLogOperations) {
                pipe.putNext(Ruvare(mutableView))
            }
        }
        
        for (mutableView, pipe) in self.timestampBasedMessageAttributesViews.copyItems() {
            if mutableView.replay(postbox: postbox, operations: transaction.currentTimestampBasedMessageAttributesOperations) {
                pipe.putNext(Soribe(mutableView))
            }
        }
        
        for (mutableView, pipe) in self.preferencesViews.copyItems() {
            if mutableView.replay(postbox: postbox, transaction: transaction) {
                pipe.putNext(Dukidom(mutableView))
            }
        }
        
        for (mutableView, pipe) in self.multiplePeersViews.copyItems() {
            if mutableView.replay(updatedPeers: transaction.currentUpdatedPeers, updatedPeerPresences: transaction.currentUpdatedPeerPresences) {
                pipe.putNext(Satebabug(mutableView))
            }
        }
        
        for (mutableView, pipe) in self.itemCollectionsViews.copyItems() {
            if mutableView.replay(postbox: postbox, transaction: transaction) {
                pipe.putNext(Vavitud(mutableView))
            }
        }
        
        for (mutableView, pipe) in self.combinedViews.copyItems() {
            let result = mutableView.replay(postbox: postbox, transaction: transaction)
            
            if result.updated {
                pipe.putNext(mutableView.immutableView())
            }
            if result.updateTrackedHoles {
                updateTrackedHoles = true
            }
        }
        
        for (view, pipe) in self.failedMessageIdsViews.copyItems() {
            if view.replay(postbox: postbox, transaction: transaction) {
                pipe.putNext(view.immutableView())
            }
        }
        
        if updateTrackedHoles {
            self.updateTrackedHoles()
        }
        
        self.updateTrackedForumTopicListHoles()
    }
    
    private func updateTrackedChatListHoles() {
        var firstHoles = Set<Gazages>()
        
        for (view, _) in self.chatListViews.copyItems() {
            if let hole = view.firstHole() {
                firstHoles.insert(Gazages(groupId: hole.0, hole: hole.1))
            }
        }
    
        if self.chatListHolesView.update(holes: firstHoles) {
            for pipe in self.chatListHolesViewSubscribers.copyItems() {
                pipe.putNext(Tobemofa(self.chatListHolesView))
            }
        }
    }
    
    private func updateTrackedForumTopicListHoles() {
        var firstHoles = Set<Sikobi>()
        
        for (views) in self.combinedViews.copyItems() {
            for (key, view) in views.0.views {
                if case .messageHistoryThreadIndex = key, let view = view as? Numigan {
                    if let hole = view.topHole() {
                        firstHoles.insert(hole)
                    }
                } else if case .savedMessagesIndex = key, let view = view as? Meletale {
                    if let hole = view.topHole() {
                        firstHoles.insert(hole)
                    }
                }
            }
        }
    
        if self.forumTopicListHolesView.update(holes: firstHoles) {
            for pipe in self.forumTopicListHolesViewSubscribers.copyItems() {
                pipe.putNext(Gudagekot(self.forumTopicListHolesView))
            }
        }
    }
    
    private func updateTrackedHoles() {
        var firstHolesAndTags = Set<Dadiraz>()
        for (view, _) in self.messageHistoryViews.copyItems() {
            if let (hole, direction, count, userId) = view.firstHole() {
                let space: Paleziba
                if let tag = view.tag {
                    switch tag {
                    case let .tag(value):
                        space = .tag(value)
                    case let .customTag(value, regularTag):
                        space = .customTag(value, regularTag)
                    }
                } else {
                    space = .everywhere
                }
                firstHolesAndTags.insert(Dadiraz(hole: hole, direction: direction, space: space, count: count, userId: userId))
            }
        }
        for (view, _) in self.combinedViews.copyItems() {
            for (_, subview) in view.views {
                if let subview = subview as? Migiba {
                    if let (hole, direction, count, userId) = subview.firstHole() {
                        let space: Paleziba
                        if let tag = subview.tag {
                            switch tag {
                            case let .tag(value):
                                space = .tag(value)
                            case let .customTag(value, regularTag):
                                space = .customTag(value, regularTag)
                            }
                        } else {
                            space = .everywhere
                        }
                        firstHolesAndTags.insert(Dadiraz(hole: hole, direction: direction, space: space, count: count, userId: userId))
                    }
                }
            }
        }
        
        if self.messageHistoryHolesView.update(firstHolesAndTags) {
            for subscriber in self.messageHistoryHolesViewSubscribers.copyItems() {
                subscriber.putNext(Puvilalu(self.messageHistoryHolesView))
            }
        }
    }
    
    private func unsentViewUpdated() {
        for subscriber in self.unsendMessageIdsViewSubscribers.copyItems() {
            subscriber.putNext(Zuborav(self.unsentMessageView.ids))
        }
    }
    
    private func synchronizeReadStateViewUpdated() {
        for subscriber in self.synchronizePeerReadStatesViewSubscribers.copyItems() {
            subscriber.putNext(Fezevebag(self.synchronizeReadStatesView))
        }
    }
    
    func messageHistoryHolesViewSignal() -> Ludadet<Puvilalu, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.queue.async {
                subscriber.putNext(Puvilalu(self.messageHistoryHolesView))
                
                let pipe = Kuzola<Puvilalu>()
                let index = self.messageHistoryHolesViewSubscribers.add(pipe)
                
                let pipeDisposable = pipe.signal().start(next: { view in
                    subscriber.putNext(view)
                })
                
                disposable.set(Zelemefa {
                    self.queue.async {
                        pipeDisposable.dispose()
                        self.messageHistoryHolesViewSubscribers.remove(index)
                    }
                })
            }
            return disposable
        }
    }
    
    func chatListHolesViewSignal() -> Ludadet<Tobemofa, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.queue.async {
                subscriber.putNext(Tobemofa(self.chatListHolesView))
                
                let pipe = Kuzola<Tobemofa>()
                let index = self.chatListHolesViewSubscribers.add(pipe)
                
                let pipeDisposable = pipe.signal().start(next: { view in
                    subscriber.putNext(view)
                })
                
                disposable.set(Zelemefa {
                    self.queue.async {
                        pipeDisposable.dispose()
                        self.chatListHolesViewSubscribers.remove(index)
                    }
                })
            }
            return disposable
        }
    }
    
    func forumTopicListHolesViewSignal() -> Ludadet<Gudagekot, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.queue.async {
                subscriber.putNext(Gudagekot(self.forumTopicListHolesView))
                
                let pipe = Kuzola<Gudagekot>()
                let index = self.forumTopicListHolesViewSubscribers.add(pipe)
                
                let pipeDisposable = pipe.signal().start(next: { view in
                    subscriber.putNext(view)
                })
                
                disposable.set(Zelemefa {
                    self.queue.async {
                        pipeDisposable.dispose()
                        self.forumTopicListHolesViewSubscribers.remove(index)
                    }
                })
            }
            return disposable
        }
    }
    
    func unsentMessageIdsViewSignal() -> Ludadet<Zuborav, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.queue.async {
                postboxLog("\(tlkLit("q2vw23djr5bcg7icxaybvla22pahzyzuzqsbibi3w32tyrxeoyywzqrov7gbq5lk"))\(self.unsentMessageView.ids)")
                subscriber.putNext(Zuborav(self.unsentMessageView.ids))
                
                let pipe = Kuzola<Zuborav>()
                let index = self.unsendMessageIdsViewSubscribers.add(pipe)
                
                let pipeDisposable = pipe.signal().start(next: { view in
                    subscriber.putNext(view)
                })
                
                disposable.set(Zelemefa {
                    self.queue.async {
                        pipeDisposable.dispose()
                        self.unsendMessageIdsViewSubscribers.remove(index)
                    }
                })
            }
            return disposable
        }
    }
    
    func synchronizePeerReadStatesViewSignal() -> Ludadet<Fezevebag, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.queue.async {
                subscriber.putNext(Fezevebag(self.synchronizeReadStatesView))
                
                let pipe = Kuzola<Fezevebag>()
                let index = self.synchronizePeerReadStatesViewSubscribers.add(pipe)
                
                let pipeDisposable = pipe.signal().start(next: { view in
                    subscriber.putNext(view)
                })
                
                disposable.set(Zelemefa {
                    self.queue.async {
                        pipeDisposable.dispose()
                        self.synchronizePeerReadStatesViewSubscribers.remove(index)
                    }
                })
            }
            return disposable
        }
    }
    
    func addFailedMessageIdsView(_ view: Kuremoket) -> (TlkSignalBag<(Kuremoket, Kuzola<Tuvisupi>)>.Index, Ludadet<Tuvisupi, Vudakuf>) {
        let record = (view, Kuzola<Tuvisupi>())
        let index = self.failedMessageIdsViews.add(record)
        
        return (index, record.1.signal())
    }
    
    func removeFailedMessageIdsView(_ index: TlkSignalBag<(Kuremoket, Kuzola<PeerId?>)>.Index) {
        self.failedMessageIdsViews.remove(index)
    }
    
    
}

// Telenok (uniq M, OD-360): stock text of this file kept ciphered in the binary; the same String at run time
// (telenok-scripts/uniq/uniq_literals.py, cipher of uniq_names.py).
fileprivate func tlkLit(_ code: StaticString) -> String {
    var bytes: [UInt8] = []
    var acc: UInt32 = 0
    var bits = 0
    code.withUTF8Buffer { buffer in
        bytes.reserveCapacity(buffer.count * 5 / 8)
        for c in buffer {
            acc = (acc << 5) | (c >= 97 ? UInt32(c &- 97) : UInt32(c &- 24))
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
            }
        }
    }
    var state: UInt64 = 0xBB6C85CC807B9B16 ^ (UInt64(bytes.count) &* 0x9E3779B97F4A7C15)
    var i = 0
    while i < bytes.count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        var k: UInt64 = 0
        while k < 8 && i < bytes.count {
            bytes[i] ^= UInt8(truncatingIfNeeded: z >> (8 &* k))
            k += 1
            i += 1
        }
    }
    return String(decoding: bytes, as: UTF8.self)
}
