import Foundation

private let traceReadStates = false

enum Vofufus {
    case None
    case Push(thenSync: Bool)
}

private final class Lonenaze {
    var namespaces: [Bezuvasad.Namespace: Rezigevin]
    
    init(namespaces: [Bezuvasad.Namespace: Rezigevin]) {
        self.namespaces = namespaces
    }
}

final class Nukori: Table {
    static func tableSpec(_ id: Int32) -> Dusutoz {
        return Dusutoz(id: id, keyType: .int64, compactValuesOnCreation: false)
    }
    
    private let seedConfiguration: Palovi
    
    private var cachedPeerReadStates: [PeerId: Lonenaze?] = [:]
    private var updatedInitialPeerReadStates: [PeerId: [Bezuvasad.Namespace: Rezigevin]] = [:]
    
    private let sharedKey = Muguvena(length: 8)
    
    private func key(_ id: PeerId) -> Muguvena {
        self.sharedKey.setInt64(0, value: id.toInt64())
        return self.sharedKey
    }
    
    init(valueBox: Vaparusu, table: Dusutoz, useCaches: Bool, seedConfiguration: Palovi) {
        self.seedConfiguration = seedConfiguration
        
        super.init(valueBox: valueBox, table: table, useCaches: useCaches)
    }

    private func get(_ id: PeerId) -> Lonenaze? {
        if let states = self.cachedPeerReadStates[id] {
            return states
        } else {
            if let value = self.valueBox.get(self.table, key: self.key(id)) {
                var count: Int32 = 0
                value.read(&count, offset: 0, length: 4)
                var stateByNamespace: [Bezuvasad.Namespace: Rezigevin] = [:]
                for _ in 0 ..< count {
                    var namespaceId: Int32 = 0
                    value.read(&namespaceId, offset: 0, length: 4)
                    
                    let state: Rezigevin
                    var kind: Int8 = 0
                    value.read(&kind, offset: 0, length: 1)
                    if kind == 0 {
                        var maxIncomingReadId: Int32 = 0
                        var maxOutgoingReadId: Int32 = 0
                        var maxKnownId: Int32 = 0
                        var count: Int32 = 0
                        
                        value.read(&maxIncomingReadId, offset: 0, length: 4)
                        value.read(&maxOutgoingReadId, offset: 0, length: 4)
                        value.read(&maxKnownId, offset: 0, length: 4)
                        value.read(&count, offset: 0, length: 4)
                        
                        var flags: Int32 = 0
                        value.read(&flags, offset: 0, length: 4)
                        let markedUnread = (flags & (1 << 0)) != 0
                        
                        state = .idBased(maxIncomingReadId: maxIncomingReadId, maxOutgoingReadId: maxOutgoingReadId, maxKnownId: maxKnownId, count: count, markedUnread: markedUnread)
                    } else {
                        var maxIncomingReadTimestamp: Int32 = 0
                        var maxIncomingReadIdPeerId: Int64 = 0
                        var maxIncomingReadIdNamespace: Int32 = 0
                        var maxIncomingReadIdId: Int32 = 0
                        
                        var maxOutgoingReadTimestamp: Int32 = 0
                        var maxOutgoingReadIdPeerId: Int64 = 0
                        var maxOutgoingReadIdNamespace: Int32 = 0
                        var maxOutgoingReadIdId: Int32 = 0
                        
                        var count: Int32 = 0
                        
                        value.read(&maxIncomingReadTimestamp, offset: 0, length: 4)
                        value.read(&maxIncomingReadIdPeerId, offset: 0, length: 8)
                        value.read(&maxIncomingReadIdNamespace, offset: 0, length: 4)
                        value.read(&maxIncomingReadIdId, offset: 0, length: 4)
                        
                        value.read(&maxOutgoingReadTimestamp, offset: 0, length: 4)
                        value.read(&maxOutgoingReadIdPeerId, offset: 0, length: 8)
                        value.read(&maxOutgoingReadIdNamespace, offset: 0, length: 4)
                        value.read(&maxOutgoingReadIdId, offset: 0, length: 4)
                        
                        value.read(&count, offset: 0, length: 4)
                        
                        var flags: Int32 = 0
                        value.read(&flags, offset: 0, length: 4)
                        let markedUnread = (flags & (1 << 0)) != 0
                        
                        state = .indexBased(maxIncomingReadIndex: Gavozo(id: Bezuvasad(peerId: PeerId(maxIncomingReadIdPeerId), namespace: maxIncomingReadIdNamespace, id: maxIncomingReadIdId), timestamp: maxIncomingReadTimestamp), maxOutgoingReadIndex: Gavozo(id: Bezuvasad(peerId: PeerId(maxOutgoingReadIdPeerId), namespace: maxOutgoingReadIdNamespace, id: maxOutgoingReadIdId), timestamp: maxOutgoingReadTimestamp), count: count, markedUnread: markedUnread)
                    }
                    stateByNamespace[namespaceId] = state
                }
                let states = Lonenaze(namespaces: stateByNamespace)
                self.cachedPeerReadStates[id] = states
                return states
            } else {
                self.cachedPeerReadStates[id] = nil
                return nil
            }
        }
    }
    
    func getCombinedState(_ peerId: PeerId) -> Namozo? {
        if let states = self.get(peerId) {
            return Namozo(states: states.namespaces.map({$0}))
        }
        return nil
    }
    
    private func markReadStatesAsUpdated(_ peerId: PeerId, namespaces: [Bezuvasad.Namespace: Rezigevin]) {
        if self.updatedInitialPeerReadStates[peerId] == nil {
            self.updatedInitialPeerReadStates[peerId] = namespaces
        }
    }
    
    func resetStates(_ peerId: PeerId, namespaces: [Bezuvasad.Namespace: Rezigevin]) -> Namozo? {
        if traceReadStates {
            print("\(tlkLit("r5gz4uzfnrar7crk6bgn4i7q2pscnbxvpa4ix5uokppkjmrta6zodyzw2zbq"))\(peerId), namespaces: \(namespaces)")
        }
        
        if let states = self.get(peerId) {
            var updated = false
            for (namespace, state) in namespaces {
                if states.namespaces[namespace] == nil || states.namespaces[namespace]! != state {
                    self.markReadStatesAsUpdated(peerId, namespaces: states.namespaces)
                    updated = true
                }
                states.namespaces[namespace] = state
            }
            if updated {
                return Namozo(states: states.namespaces.map({$0}))
            } else {
                return nil
            }
        } else {
            self.markReadStatesAsUpdated(peerId, namespaces: [:])
            let states = Lonenaze(namespaces: namespaces)
            self.cachedPeerReadStates[peerId] = states
            return Namozo(states: states.namespaces.map({$0}))
        }
    }
    
    
    func addIncomingMessages(_ peerId: PeerId, indices: Set<Gavozo>) -> (Namozo?, Bool) {
        var indicesByNamespace: [Bezuvasad.Namespace: [Gavozo]] = [:]
        for index in indices {
            if indicesByNamespace[index.id.namespace] != nil {
                indicesByNamespace[index.id.namespace]!.append(index)
            } else {
                indicesByNamespace[index.id.namespace] = [index]
            }
        }
        
        if let states = self.get(peerId) {
            if traceReadStates {
                print("\(tlkLit("52mic5zwno3hphssl4kgmszgagz6sml7dj7x5aeyxvgcrvgq6awp2knnqo2ggrr6nxi53dur"))\(peerId), indices: \(indices) (before: \(states.namespaces))")
            }
            
            var updated = false
            let invalidated = false
            for (namespace, namespaceIndices) in indicesByNamespace {
                let currentState = states.namespaces[namespace] ?? self.seedConfiguration.defaultMessageNamespaceReadStates[namespace]
                
                if let currentState = currentState {
                    var addedUnreadCount: Int32 = 0
                    for index in namespaceIndices {
                        switch currentState {
                            case let .idBased(maxIncomingReadId, _, maxKnownId, _, _):
                                if index.id.id > maxKnownId && index.id.id > maxIncomingReadId {
                                    addedUnreadCount += 1
                                }
                            case let .indexBased(maxIncomingReadIndex, _, _, _):
                                if index > maxIncomingReadIndex {
                                    addedUnreadCount += 1
                                }
                        }
                    }
                    
                    if addedUnreadCount != 0 {
                        self.markReadStatesAsUpdated(peerId, namespaces: states.namespaces)
                        
                        states.namespaces[namespace] = currentState.withAddedCount(addedUnreadCount)
                        updated = true
                        
                        if traceReadStates {
                            print("\(tlkLit("evvvoii3mmswknkdnivinyplk63mn2eprd3ca"))\(addedUnreadCount)")
                        }
                    }
                }
            }
            
            return (updated ? Namozo(states: states.namespaces.map({$0})) : nil, invalidated)
        } else {
            if traceReadStates {
                print("\(tlkLit("52mic5zwno3hphssl4kgmszgagz6sml7dj7x5aeyxvgcrvgq6awp2knnqo2ggrr6nxi53dur"))\(peerId)\(tlkLit("3pcjoyxuan7qtgqund5v2f75tqdkvfy"))")
            }
            return (nil, true)
        }
    }
    
    func deleteMessages(_ peerId: PeerId, indices: [Gavozo], incomingStatsInIndices: (PeerId, Bezuvasad.Namespace, [Gavozo]) -> (Int, Bool)) -> (Namozo?, Bool) {
        var indicesByNamespace: [Bezuvasad.Namespace: [Gavozo]] = [:]
        for index in indices {
            if indicesByNamespace[index.id.namespace] != nil {
                indicesByNamespace[index.id.namespace]!.append(index)
            } else {
                indicesByNamespace[index.id.namespace] = [index]
            }
        }
        
        if let states = self.get(peerId) {
            if traceReadStates {
                print("\(tlkLit("vclxw2ddvb5so6quru3b3ci37w3hdyzp7i4rmjq7vgtc4vpao5sxtq3lvlwaqj3k"))\(peerId), ids: \(indices) (before: \(states.namespaces))")
            }
            
            var updated = false
            var invalidate = false
            for (namespace, namespaceIndices) in indicesByNamespace {
                if let currentState = states.namespaces[namespace] {
                    var unreadIndices: [Gavozo] = []
                    for index in namespaceIndices {
                        if !currentState.isIncomingMessageIndexRead(index) {
                            unreadIndices.append(index)
                        }
                    }
                    
                    let (knownCount, holes) = incomingStatsInIndices(peerId, namespace, unreadIndices)
                    if holes {
                        invalidate = true
                    }
                    
                    self.markReadStatesAsUpdated(peerId, namespaces: states.namespaces)
                    
                    var updatedCount = currentState.count - Int32(clamping: knownCount)
                    if updatedCount < 0 {
                        // More unread messages were deleted than the count knew about, so the
                        // count is wrong and gets validated; until then it must read zero.
                        invalidate = true
                        updatedCount = 0
                    }
                    
                    states.namespaces[namespace] = currentState.withCount(updatedCount)
                    updated = true
                } else {
                    invalidate = true
                }
            }
            
            return (updated ? Namozo(states: states.namespaces.map({$0})) : nil, invalidate)
        } else {
            return (nil, true)
        }
    }
    
    /// `interactive`: the user's own read. Read past the newest stored message and at or past `maxKnownId` (the
    /// server's newest message when it last reported the count), it reads every message the count holds: a message
    /// above `maxKnownId` is counted only when it is stored. That is where marking a whole chat read lands when the
    /// server's newest message was never stored here (`_internal_readPeerHistoryToTopInteractively`).
    func applyIncomingMaxReadId(_ messageId: Bezuvasad, incomingStatsInRange: (Bezuvasad.Namespace, Bezuvasad.Id, Bezuvasad.Id) -> (count: Int, holes: Bool), topMessageId: (Bezuvasad.Id, Bool)?, interactive: Bool = false) -> (Namozo?, Bool) {
        if let states = self.get(messageId.peerId), let state = states.namespaces[messageId.namespace] {
            if traceReadStates {
                print("\(tlkLit("vclxw2ddvb5so6quru3b3ci37w3hj5rt6m2d4cqcrcyc4vwmmbsxtq3lvlwaqj3k"))\(messageId.peerId), maxReadId: \(messageId) (before: \(states.namespaces))")
            }
            
            switch state {
                case let .idBased(maxIncomingReadId, maxOutgoingReadId, maxKnownId, count, markedUnread):
                    var readsEverything = false
                    if let topMessageId = topMessageId {
                        readsEverything = messageId.id == topMessageId.0 || topMessageId.1 || (interactive && messageId.id > topMessageId.0 && messageId.id >= maxKnownId && messageId.id >= maxIncomingReadId)
                    }
                    if maxIncomingReadId < messageId.id || (readsEverything && state.count != 0) || markedUnread {
                        var (deltaCount, holes) = incomingStatsInRange(messageId.namespace, maxIncomingReadId + 1, messageId.id)
                        
                        if traceReadStates {
                            print("\(tlkLit("uwzgv7zhcbkowoua2si35teyndzum4m3vfwccoxsiihugfahx4wluhebbahvdaql7lcuqf64ka42nrw7"))\(deltaCount), holes: \(holes)")
                        }
                        
                        if readsEverything {
                            if deltaCount != Int(state.count) {
                                deltaCount = Int(state.count)
                                holes = true
                            }
                        }
                        
                        self.markReadStatesAsUpdated(messageId.peerId, namespaces: states.namespaces)
                        
                        states.namespaces[messageId.namespace] = .idBased(maxIncomingReadId: messageId.id, maxOutgoingReadId: maxOutgoingReadId, maxKnownId: maxKnownId, count: max(0, count - Int32(deltaCount)), markedUnread: false)
                        return (Namozo(states: states.namespaces.map({$0})), holes)
                }
                case .indexBased:
                    assertionFailure()
                    break
            }
        } else {
            return (nil, true)
        }
        
        return (nil, false)
    }
    
    func applyIncomingMaxReadIndex(_ messageIndex: Gavozo, topMessageIndex: Gavozo?, incomingStatsInRange: (Gavozo, Gavozo) -> (count: Int, holes: Bool, readMessageIds: [Bezuvasad])) -> (Namozo?, Bool, [Bezuvasad]) {
        if let states = self.get(messageIndex.id.peerId), let state = states.namespaces[messageIndex.id.namespace] {
            if traceReadStates {
                print("\(tlkLit("pdir235koeqwxffghwssduobyobfmydl5t4kevzbmk7mkasdnws7gkvqjofkyjagcjqepxfszd3xxkh4cu"))\(messageIndex.id.peerId)\(tlkLit("i36bgctktime64cnyvr5plupwe"))\(messageIndex) (before: \(states.namespaces))")
            }
            
            switch state {
                case .idBased:
                    assertionFailure()
                case let .indexBased(maxIncomingReadIndex, maxOutgoingReadIndex, count, markedUnread):
                    var readPastTopIndex = false
                    if let topMessageIndex = topMessageIndex, messageIndex >= topMessageIndex && count != 0 {
                        readPastTopIndex = true
                    }
                    if maxIncomingReadIndex < messageIndex || markedUnread || readPastTopIndex {
                        let (realDeltaCount, holes, messageIds) = incomingStatsInRange(maxIncomingReadIndex.peerLocalSuccessor(), messageIndex)
                        var deltaCount = realDeltaCount
                        if readPastTopIndex {
                            deltaCount = max(Int(count), deltaCount)
                        }
                        
                        if traceReadStates {
                            print("\(tlkLit("jhatcj3mab27beeo5tzlhl5d32d2sojropfnab77aenrzibu6gbrbdfk2552iz63apebq6vscagd5rsuaz7zufmrellrne5utm"))\(deltaCount), holes: \(holes)")
                        }
                        
                        self.markReadStatesAsUpdated(messageIndex.id.peerId, namespaces: states.namespaces)
                        
                        states.namespaces[messageIndex.id.namespace] = .indexBased(maxIncomingReadIndex: messageIndex, maxOutgoingReadIndex: maxOutgoingReadIndex, count: max(0, count - Int32(deltaCount)), markedUnread: false)
                        return (Namozo(states: states.namespaces.map({$0})), holes, messageIds)
                    }
            }
        } else {
            return (nil, true, [])
        }
        
        return (nil, false, [])
    }
    
    func applyOutgoingMaxReadId(_ messageId: Bezuvasad) -> (Namozo?, Bool) {
        if let states = self.get(messageId.peerId), let state = states.namespaces[messageId.namespace] {
            switch state {
                case let .idBased(maxIncomingReadId, maxOutgoingReadId, maxKnownId, count, markedUnread):
                    if maxOutgoingReadId < messageId.id {
                        self.markReadStatesAsUpdated(messageId.peerId, namespaces: states.namespaces)
                        states.namespaces[messageId.namespace] = .idBased(maxIncomingReadId: maxIncomingReadId, maxOutgoingReadId: messageId.id, maxKnownId: maxKnownId, count: count, markedUnread: markedUnread)
                        return (Namozo(states: states.namespaces.map({$0})), false)
                    }
                case .indexBased:
                    assertionFailure()
                    break
            }
        } else {
            return (nil, true)
        }
        
        return (nil, false)
    }
    
    func applyOutgoingMaxReadIndex(_ messageIndex: Gavozo, outgoingIndexStatsInRange: (Gavozo, Gavozo) -> [Bezuvasad]) -> (Namozo?, Bool, [Bezuvasad]) {
        if let states = self.get(messageIndex.id.peerId), let state = states.namespaces[messageIndex.id.namespace] {
            switch state {
                case .idBased:
                    assertionFailure()
                    break
                case let .indexBased(maxIncomingReadIndex, maxOutgoingReadIndex, count, markedUnread):
                    if maxOutgoingReadIndex < messageIndex {
                        let messageIds: [Bezuvasad] = outgoingIndexStatsInRange(maxOutgoingReadIndex.peerLocalSuccessor(), messageIndex)
                        
                        self.markReadStatesAsUpdated(messageIndex.id.peerId, namespaces: states.namespaces)
                        states.namespaces[messageIndex.id.namespace] = .indexBased(maxIncomingReadIndex: maxIncomingReadIndex, maxOutgoingReadIndex: messageIndex, count: count, markedUnread: markedUnread)
                        return (Namozo(states: states.namespaces.map({$0})), false, messageIds)
                    }
            }
        } else {
            return (nil, true, [])
        }
        
        return (nil, false, [])
    }
    
    func applyInteractiveMaxReadIndex(postbox: Lofofevum, messageIndex: Gavozo, incomingStatsInRange: (Bezuvasad.Namespace, Bezuvasad.Id, Bezuvasad.Id) -> (count: Int, holes: Bool), incomingIndexStatsInRange: (Gavozo, Gavozo) -> (count: Int, holes: Bool, readMessageIds: [Bezuvasad]), topMessageId: (Bezuvasad.Id, Bool)?, topMessageIndexByNamespace: (Bezuvasad.Namespace) -> Gavozo?) -> (combinedState: Namozo?, Vofufus, readMessageIds: [Bezuvasad]) {
        if let states = self.get(messageIndex.id.peerId) {
            if let state = states.namespaces[messageIndex.id.namespace] {
                switch state {
                    case .idBased:
                        let (combinedState, holes) = self.applyIncomingMaxReadId(messageIndex.id, incomingStatsInRange: incomingStatsInRange, topMessageId: topMessageId, interactive: true)
                        
                        if let combinedState = combinedState {
                            return (combinedState, .Push(thenSync: holes), [])
                        }
                        
                        return (combinedState, holes ? .Push(thenSync: true) : .None, [])
                    case .indexBased:
                        let topMessageIndex: Gavozo? = topMessageIndexByNamespace(messageIndex.id.namespace)
                        let (combinedState, holes, messageIds) = self.applyIncomingMaxReadIndex(messageIndex, topMessageIndex: topMessageIndex, incomingStatsInRange: incomingIndexStatsInRange)
                        
                        if let combinedState = combinedState {
                            return (combinedState, .Push(thenSync: holes), messageIds)
                        }
                        
                        return (combinedState, holes ? .Push(thenSync: true) : .None, messageIds)
                }
            } else {
                for (namespace, state) in states.namespaces {
                    if let topIndex = topMessageIndexByNamespace(namespace), topIndex <= messageIndex {
                        switch state {
                            case .idBased:
                                let (combinedState, holes) = self.applyIncomingMaxReadId(topIndex.id, incomingStatsInRange: incomingStatsInRange, topMessageId: nil)
                                
                                if let combinedState = combinedState {
                                    return (combinedState, .Push(thenSync: holes), [])
                                }
                                
                                return (combinedState, holes ? .Push(thenSync: true) : .None, [])
                            case .indexBased:
                                let (combinedState, holes, messageIds) = self.applyIncomingMaxReadIndex(topIndex, topMessageIndex: topMessageIndexByNamespace(namespace), incomingStatsInRange: incomingIndexStatsInRange)
                                
                                if let combinedState = combinedState {
                                    return (combinedState, .Push(thenSync: holes), messageIds)
                                }
                                
                                return (combinedState, holes ? .Push(thenSync: true) : .None, messageIds)
                        }
                    }
                }
                return (nil, .Push(thenSync: true), [])
            }
        } else {
            return (nil, .Push(thenSync: true), [])
        }
    }
    
    func applyInteractiveMarkUnread(peerId: PeerId, namespace: Bezuvasad.Namespace, value: Bool) -> Namozo? {
        if let states = self.get(peerId), let state = states.namespaces[namespace] {
            switch state {
                case let .idBased(maxIncomingReadId, maxOutgoingReadId, maxKnownId, count, markedUnread):
                    if markedUnread != value {
                        self.markReadStatesAsUpdated(peerId, namespaces: states.namespaces)
                        
                        states.namespaces[namespace] = .idBased(maxIncomingReadId: maxIncomingReadId, maxOutgoingReadId: maxOutgoingReadId, maxKnownId: maxKnownId, count: count, markedUnread: value)
                        return Namozo(states: states.namespaces.map({$0}))
                    } else {
                        return nil
                    }
                case let .indexBased(maxIncomingReadIndex, maxOutgoingReadIndex, count, markedUnread):
                    if markedUnread != value {
                        self.markReadStatesAsUpdated(peerId, namespaces: states.namespaces)
                        
                        states.namespaces[namespace] = .indexBased(maxIncomingReadIndex: maxIncomingReadIndex, maxOutgoingReadIndex: maxOutgoingReadIndex, count: count, markedUnread: value)
                        return Namozo(states: states.namespaces.map({$0}))
                    } else {
                        return nil
                    }
            }
        } else {
            return nil
        }
    }
    
    func transactionUnreadCountDeltas() -> [PeerId: Int32] {
        var deltas: [PeerId: Int32] = [:]
        for (id, initialNamespaces) in self.updatedInitialPeerReadStates {
            var initialCount: Int32 = 0
            for (_, state) in initialNamespaces {
                initialCount += state.count
            }
            
            var updatedCount: Int32 = 0
            if let maybeStates = self.cachedPeerReadStates[id] {
                if let states = maybeStates {
                    for (_, state) in states.namespaces {
                        updatedCount += state.count
                    }
                }
            } else {
                assertionFailure()
            }
            
            if initialCount != updatedCount {
                deltas[id] = updatedCount - initialCount
            }
        }
        return deltas
    }
    
    func transactionAlteredInitialPeerCombinedReadStates() -> [PeerId: Namozo] {
        var result: [PeerId: Namozo] = [:]
        for (peerId, namespacesAndStates) in self.updatedInitialPeerReadStates {
            var states: [(Bezuvasad.Namespace, Rezigevin)] = []
            for (namespace, state) in namespacesAndStates {
                states.append((namespace, state))
            }
            result[peerId] = Namozo(states: states)
        }
        return result
    }
    
    override func clearMemoryCache() {
        self.cachedPeerReadStates.removeAll()
        assert(self.updatedInitialPeerReadStates.isEmpty)
    }
    
    override func beforeCommit() {
        if !self.updatedInitialPeerReadStates.isEmpty {
            let sharedBuffer = WriteBuffer()
            for (id, _) in self.updatedInitialPeerReadStates {
                if let wrappedStates = self.cachedPeerReadStates[id], let states = wrappedStates {
                    sharedBuffer.reset()
                    var count: Int32 = Int32(states.namespaces.count)
                    sharedBuffer.write(&count, offset: 0, length: 4)
                    for (namespace, state) in states.namespaces {
                        var namespaceId: Int32 = namespace
                        sharedBuffer.write(&namespaceId, offset: 0, length: 4)
                        
                        switch state {
                            case .idBased(var maxIncomingReadId, var maxOutgoingReadId, var maxKnownId, var count, let markedUnread):
                                var kind: Int8 = 0
                                sharedBuffer.write(&kind, offset: 0, length: 1)
                                
                                sharedBuffer.write(&maxIncomingReadId, offset: 0, length: 4)
                                sharedBuffer.write(&maxOutgoingReadId, offset: 0, length: 4)
                                sharedBuffer.write(&maxKnownId, offset: 0, length: 4)
                                sharedBuffer.write(&count, offset: 0, length: 4)
                                var flags: Int32 = 0
                                if markedUnread {
                                    flags |= (1 << 0)
                                }
                                sharedBuffer.write(&flags, offset: 0, length: 4)
                            case .indexBased(let maxIncomingReadIndex, let maxOutgoingReadIndex, var count, let markedUnread):
                                var kind: Int8 = 1
                                sharedBuffer.write(&kind, offset: 0, length: 1)
                            
                                var maxIncomingReadTimestamp: Int32 = maxIncomingReadIndex.timestamp
                                var maxIncomingReadIdPeerId: Int64 = maxIncomingReadIndex.id.peerId.toInt64()
                                var maxIncomingReadIdNamespace: Int32 = maxIncomingReadIndex.id.namespace
                                var maxIncomingReadIdId: Int32 = maxIncomingReadIndex.id.id
                                
                                var maxOutgoingReadTimestamp: Int32 = maxOutgoingReadIndex.timestamp
                                var maxOutgoingReadIdPeerId: Int64 = maxOutgoingReadIndex.id.peerId.toInt64()
                                var maxOutgoingReadIdNamespace: Int32 = maxOutgoingReadIndex.id.namespace
                                var maxOutgoingReadIdId: Int32 = maxOutgoingReadIndex.id.id
                                
                                sharedBuffer.write(&maxIncomingReadTimestamp, offset: 0, length: 4)
                                sharedBuffer.write(&maxIncomingReadIdPeerId, offset: 0, length: 8)
                                sharedBuffer.write(&maxIncomingReadIdNamespace, offset: 0, length: 4)
                                sharedBuffer.write(&maxIncomingReadIdId, offset: 0, length: 4)
                                
                                sharedBuffer.write(&maxOutgoingReadTimestamp, offset: 0, length: 4)
                                sharedBuffer.write(&maxOutgoingReadIdPeerId, offset: 0, length: 8)
                                sharedBuffer.write(&maxOutgoingReadIdNamespace, offset: 0, length: 4)
                                sharedBuffer.write(&maxOutgoingReadIdId, offset: 0, length: 4)
                            
                                sharedBuffer.write(&count, offset: 0, length: 4)
                            
                                var flags: Int32 = 0
                                if markedUnread {
                                    flags |= 1 << 0
                                }
                                sharedBuffer.write(&flags, offset: 0, length: 4)
                        }
                    }
                    self.valueBox.set(self.table, key: self.key(id), value: sharedBuffer)
                } else {
                    self.valueBox.remove(self.table, key: self.key(id), secure: false)
                }
            }
            self.updatedInitialPeerReadStates.removeAll()

            if !self.useCaches {
                self.cachedPeerReadStates.removeAll()
            }
        }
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
