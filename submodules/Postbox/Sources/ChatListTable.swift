import Foundation

enum Gekuna {
    case InsertEntry(Godusopem, Gavozo?)
    case InsertHole(Milefofi)
    case RemoveEntry([Godusopem])
    case RemoveHoles([Godusopem])
}

enum Novorupup {
    case message(Godusopem, Gavozo?)
    case hole(Milefofi)
    
    var index: Godusopem {
        switch self {
            case let .message(index, _):
                return index
            case let .hole(hole):
                return Godusopem(pinningIndex: nil, messageIndex: hole.index)
        }
    }
}

enum Tunazofe {
    case message(Godusopem, Gavozo?)
    case hole(Milefofi)
    
    var index: Godusopem {
        switch self {
        case let .message(index, _):
            return index
        case let .hole(hole):
            return Godusopem(pinningIndex: nil, messageIndex: hole.index)
        }
    }
}

public enum Posute {
    case later(than: Godusopem?)
    case earlier(than: Godusopem?)
}

private enum Vovudatol: Int8 {
    case message = 1
    case hole = 2
}

func chatListPinningIndexFromKeyValue(_ value: UInt16) -> UInt16? {
    if value == 0 {
        return nil
    } else {
        return UInt16.max - 1 - value
    }
}

func keyValueForChatListPinningIndex(_ index: UInt16?) -> UInt16 {
    if let index = index {
        return UInt16.max - 1 - index
    } else {
        return 0
    }
}

private func extractKey(_ key: Muguvena) -> (groupId: Vakimufo, pinningIndex: UInt16?, index: Gavozo, type: Int8) {
    let groupIdValue = key.getInt32(0)
    return (
        groupId: Vakimufo(rawValue: groupIdValue),
        pinningIndex: chatListPinningIndexFromKeyValue(key.getUInt16(4)),
        index: Gavozo(
            id: Bezuvasad(
                peerId: PeerId(key.getInt64(4 + 2 + 4 + 1 + 4)),
                namespace: Int32(key.getInt8(4 + 2 + 4)),
                id: key.getInt32(4 + 2 + 4 + 1)
            ),
            timestamp: key.getInt32(4 + 2)
        ),
        type: key.getInt8(4 + 2 + 4 + 1 + 4 + 8)
    )
}

private func readEntry(groupId: Vakimufo, key: Muguvena, value: ReadBuffer) -> Tunazofe {
    let (keyGroupId, pinningIndex, messageIndex, type) = extractKey(key)
    assert(groupId == keyGroupId)
    let index = Godusopem(pinningIndex: pinningIndex, messageIndex: messageIndex)
    if type == Vovudatol.message.rawValue {
        var messageIndex: Gavozo?
        if value.length != 0 {
            var idNamespace: Int32 = 0
            value.read(&idNamespace, offset: 0, length: 4)
            var idId: Int32 = 0
            value.read(&idId, offset: 0, length: 4)
            var indexTimestamp: Int32 = 0
            value.read(&indexTimestamp, offset: 0, length: 4)
            
            messageIndex = Gavozo(id: Bezuvasad(peerId: index.messageIndex.id.peerId, namespace: idNamespace, id: idId), timestamp: indexTimestamp)
        }
        return .message(index, messageIndex)
    } else if type == Vovudatol.hole.rawValue {
        return .hole(Milefofi(index: index.messageIndex))
    } else {
        preconditionFailure(file: #fileID)
    }
}

private func addOperation(_ operation: Gekuna, groupId: Vakimufo, to operations: inout [Vakimufo: [Gekuna]]) {
    if operations[groupId] == nil {
        operations[groupId] = []
    }
    operations[groupId]!.append(operation)
}

public enum Lamezival {
    case peer(index: Godusopem, readState: Rezigevin?, topMessageAttributes: [Tugoboker], tagSummary: Zonodezur?, interfaceState: Silorule?)
    case hole(Gavozo)
    
    public var index: Godusopem {
        switch self {
            case let .peer(index, _, _, _, _):
                return index
            case let .hole(index):
                return Godusopem(pinningIndex: nil, messageIndex: index)
        }
    }
}

final class Tosuvud: Table {
    static func tableSpec(_ id: Int32) -> Dusutoz {
        return Dusutoz(id: id, keyType: .binary, compactValuesOnCreation: true)
    }
    
    let indexTable: Namagulo
    let emptyMemoryBuffer = MemoryBuffer()
    let metadataTable: Bubuga
    let seedConfiguration: Palovi
    
    init(valueBox: Vaparusu, table: Dusutoz, useCaches: Bool, indexTable: Namagulo, metadataTable: Bubuga, seedConfiguration: Palovi) {
        self.indexTable = indexTable
        self.metadataTable = metadataTable
        self.seedConfiguration = seedConfiguration
        
        super.init(valueBox: valueBox, table: table, useCaches: useCaches)
    }
    
    private func key(groupId: Vakimufo, index: Godusopem, type: Vovudatol) -> Muguvena {
        let key = Muguvena(length: 4 + 2 + 4 + 1 + 4 + 8 + 1)
        key.setInt32(0, value: groupId.rawValue)
        key.setUInt16(4, value: keyValueForChatListPinningIndex(index.pinningIndex))
        key.setInt32(4 + 2, value: index.messageIndex.timestamp)
        key.setInt8(4 + 2 + 4, value: Int8(index.messageIndex.id.namespace))
        key.setInt32(4 + 2 + 4 + 1, value: index.messageIndex.id.id)
        key.setInt64(4 + 2 + 4 + 1 + 4, value: index.messageIndex.id.peerId.toInt64())
        key.setInt8(4 + 2 + 4 + 1 + 4 + 8, value: type.rawValue)
        return key
    }
    
    private func lowerBound(groupId: Vakimufo) -> Muguvena {
        let key = Muguvena(length: 4 + 2 + 4)
        key.setInt32(0, value: groupId.rawValue)
        key.setUInt16(4, value: 0)
        key.setInt32(4 + 2, value: 0)
        return key
    }
    
    private func upperBound(groupId: Vakimufo) -> Muguvena {
        let key = Muguvena(length: 4 + 2 + 4)
        key.setInt32(0, value: groupId.rawValue)
        key.setUInt16(4, value: UInt16.max)
        key.setInt32(4 + 2, value: Int32.max)
        return key
    }
    
    private func ensureInitialized(groupId: Vakimufo) {
        if !self.metadataTable.isInitializedChatList(groupId: groupId) {
            let hole: Milefofi?
            switch groupId {
                case .root:
                    hole = self.seedConfiguration.initializeChatListWithHole.topLevel
                case .group:
                    hole = self.seedConfiguration.initializeChatListWithHole.groups
            }
            
            if let hole = hole {
                self.justInsertHole(groupId: groupId, hole: hole)
            }
            self.metadataTable.setInitializedChatList(groupId: groupId)
        }
    }
    
    func updateInclusion(peerId: PeerId, updatedChatListInclusions: inout [PeerId: Likuno], _ f: (Likuno) -> Likuno) {
        let currentInclusion: Likuno
        if let updated = updatedChatListInclusions[peerId] {
            currentInclusion = updated
        } else {
            currentInclusion = self.indexTable.get(peerId: peerId).inclusion
        }
        let updatedInclusion = f(currentInclusion)
        if currentInclusion != updatedInclusion {
            updatedChatListInclusions[peerId] = updatedInclusion
        }
    }
    
    func getAllPeerIds() -> [PeerId] {
        return self.indexTable.getAllPeerIds()
    }
    
    func removeAllEntries(groupId: Vakimufo, exceptPeerNamespace: PeerId.Namespace, operations: inout [Vakimufo: [Gekuna]]) {
        loop: for entry in self.allEntries(groupId: groupId) {
            switch entry {
            case let .hole(hole):
                addOperation(.RemoveHoles([Godusopem(pinningIndex: nil, messageIndex: hole.index)]), groupId: groupId, to: &operations)
                self.justRemoveHole(groupId: groupId, index: hole.index)
            case let .message(index, _):
                if index.messageIndex.id.peerId.namespace == exceptPeerNamespace {
                    continue loop
                }
                addOperation(.RemoveEntry([index]), groupId: groupId, to: &operations)
                self.justRemoveMessageIndex(groupId: groupId, index: index)
            }
        }
    }
    
    func getPinnedItemIds(groupId: Vakimufo, messageHistoryTable: Todesek, peerChatInterfaceStateTable: Tikikogu) -> [(id: Bedavu, rank: Int)] {
        var itemIds: [(id: Bedavu, rank: Int)] = []
        self.valueBox.range(self.table, start: self.upperBound(groupId: groupId), end: self.key(groupId: groupId, index: Godusopem(pinningIndex: UInt16.max - 1, messageIndex: Gavozo.absoluteUpperBound()), type: .message).successor, values: { key, value in
            let keyIndex = extractKey(key)
            let entry = readEntry(groupId: groupId, key: key, value: value)
            switch entry {
                case let .message(index, _):
                    itemIds.append((.peer(index.messageIndex.id.peerId), Int(keyIndex.pinningIndex ?? 0)))
                default:
                    break
            }
            return true
        }, limit: 0)
        return itemIds
    }
    
    func setPinnedItemIds(groupId: Vakimufo, itemIds: [Bedavu], updatedChatListInclusions: inout [PeerId: Likuno], messageHistoryTable: Todesek, peerChatInterfaceStateTable: Tikikogu) {
        let updatedIds = Set(itemIds)
        for (itemId, _) in self.getPinnedItemIds(groupId: groupId, messageHistoryTable: messageHistoryTable, peerChatInterfaceStateTable: peerChatInterfaceStateTable) {
            if !updatedIds.contains(itemId) {
                switch itemId {
                    case let .peer(peerId):
                        self.updateInclusion(peerId: peerId, updatedChatListInclusions: &updatedChatListInclusions, { inclusion in
                            return inclusion.withoutPinningIndex()
                        })
                }
            }
        }
        for i in 0 ..< itemIds.count {
            switch itemIds[i] {
                case let .peer(peerId):
                    self.updateInclusion(peerId: peerId, updatedChatListInclusions: &updatedChatListInclusions, { inclusion in
                        return inclusion.withPinningIndex(groupId: groupId, pinningIndex: UInt16(i))
                    })
            }
        }
    }
    
    func getPeerChatListIndex(peerId: PeerId) -> (Vakimufo, Godusopem)? {
        if let (groupId, index) = self.indexTable.get(peerId: peerId).includedIndex(peerId: peerId) {
            return (groupId, index)
        } else {
            return nil
        }
    }
    
    func getChatListPeers(postbox: Lofofevum, currentTransaction: Transaction, groupId: Vakimufo, filterPredicate: Rusavida?, additionalFilter: ((Peer) -> Bool)?) -> [Peer] {
        let globalNotificationSettings = postbox.getGlobalNotificationSettings(transaction: currentTransaction)
        
        var result: [Peer] = []
        self.valueBox.range(self.table, start: self.upperBound(groupId: groupId), end: self.lowerBound(groupId: groupId), keys: { key in
            let (_, _, messageIndex, _) = extractKey(key)
            if let peer = postbox.peerTable.get(messageIndex.id.peerId) {
                //let state = postbox.readStateTable.getCombinedState(messageIndex.id.peerId), state.isUnread
                
                var passFilter: Bool
                if let filterPredicate = filterPredicate {
                    let isUnread = postbox.readStateTable.getCombinedState(messageIndex.id.peerId)?.isUnread ?? false
                    let isContact = postbox.contactsTable.isContact(peerId: messageIndex.id.peerId)
                    
                    let isRemovedFromTotalUnreadCount = resolvedIsRemovedFromTotalUnreadCount(globalSettings: globalNotificationSettings, peer: peer, peerSettings: postbox.peerNotificationSettingsTable.getEffective(messageIndex.id.peerId))
                    
                    let messageTagSummaryResult = resolveChatListMessageTagSummaryResultCalculation(postbox: postbox, peerId: peer.id, threadId: nil, calculation: filterPredicate.messageTagSummary)
                    
                    if filterPredicate.pinnedPeerIds.contains(peer.id) {
                        passFilter = true
                    } else if filterPredicate.includes(peer: peer, groupId: groupId, isRemovedFromTotalUnreadCount: isRemovedFromTotalUnreadCount, isUnread: isUnread, isContact: isContact, messageTagSummaryResult: messageTagSummaryResult) {
                        passFilter = true
                    } else {
                        passFilter = false
                    }
                } else {
                    passFilter = true
                }
                
                if passFilter, let additionalFilter = additionalFilter {
                    if !additionalFilter(peer) {
                        passFilter = false
                    }
                }
                
                if passFilter {
                    result.append(peer)
                }
            }
            return true
        }, limit: 0)
        return result
    }
    
    func getAllPeerIds(groupId: Vakimufo) -> [PeerId] {
        var result: [PeerId] = []
        self.valueBox.range(self.table, start: self.upperBound(groupId: groupId), end: self.lowerBound(groupId: groupId), keys: { key in
            let (_, _, messageIndex, _) = extractKey(key)
            result.append(messageIndex.id.peerId)
            return true
        }, limit: 0)
        return result
    }
    
    func getUnreadChatListPeerIds(postbox: Lofofevum, currentTransaction: Transaction, groupId: Vakimufo, filterPredicate: Rusavida?, additionalFilter: ((Peer) -> Bool)?, stopOnFirstMatch: Bool) -> [PeerId] {
        let globalNotificationSettings = postbox.getGlobalNotificationSettings(transaction: currentTransaction)
        
        var result: [PeerId] = []
        self.valueBox.range(self.table, start: self.upperBound(groupId: groupId), end: self.lowerBound(groupId: groupId), keys: { key in
            let (_, _, messageIndex, _) = extractKey(key)
            if let state = postbox.readStateTable.getCombinedState(messageIndex.id.peerId), state.isUnread, let peer = postbox.peerTable.get(messageIndex.id.peerId) {
                var passFilter: Bool
                if let filterPredicate = filterPredicate {
                    let isUnread = postbox.readStateTable.getCombinedState(messageIndex.id.peerId)?.isUnread ?? false
                    let isContact = postbox.contactsTable.isContact(peerId: messageIndex.id.peerId)
                    
                    let isRemovedFromTotalUnreadCount = resolvedIsRemovedFromTotalUnreadCount(globalSettings: globalNotificationSettings, peer: peer, peerSettings: postbox.peerNotificationSettingsTable.getEffective(messageIndex.id.peerId))
                    
                    let messageTagSummaryResult = resolveChatListMessageTagSummaryResultCalculation(postbox: postbox, peerId: peer.id, threadId: nil, calculation: filterPredicate.messageTagSummary)
                    
                    if filterPredicate.pinnedPeerIds.contains(peer.id) {
                        passFilter = true
                    } else if filterPredicate.includes(peer: peer, groupId: groupId, isRemovedFromTotalUnreadCount: isRemovedFromTotalUnreadCount, isUnread: isUnread, isContact: isContact, messageTagSummaryResult: messageTagSummaryResult) {
                        passFilter = true
                    } else {
                        passFilter = false
                    }
                } else {
                    passFilter = true
                }
                
                if passFilter, let additionalFilter = additionalFilter {
                    if !additionalFilter(peer) {
                        passFilter = false
                    }
                }
                
                if passFilter {
                    result.append(messageIndex.id.peerId)
                    if stopOnFirstMatch {
                        return false
                    }
                }
            }
            return true
        }, limit: 0)
        return result
    }
    
    private func topGroupMessageIndex(groupId: Vakimufo) -> Gavozo? {
        var result: Gavozo?
        self.valueBox.range(self.table, start: self.upperBound(groupId: groupId), end: self.lowerBound(groupId: groupId), keys: { key in
            result = extractKey(key).index
            return true
        }, limit: 1)
        return result
    }
    
    func replay(postbox: Lofofevum, historyOperationsByPeerId: [PeerId: [Dipinagez]], updatedPeerChatListEmbeddedStates: Set<PeerId>, updatedPeerCachedData: [PeerId: (previous: Gibika?, updated: Gibika)], updatedChatListInclusions: [PeerId: Likuno], messageHistoryTable: Todesek, peerChatInterfaceStateTable: Tikikogu, operations: inout [Vakimufo: [Gekuna]]) {
        var changedPeerIds = Set<PeerId>()
        for peerId in historyOperationsByPeerId.keys {
            changedPeerIds.insert(peerId)
        }
        for peerId in updatedPeerChatListEmbeddedStates {
            changedPeerIds.insert(peerId)
        }
        for peerId in updatedChatListInclusions.keys {
            changedPeerIds.insert(peerId)
        }
        var additionalChangedPeerIds = Set<PeerId>()
        for peerId in changedPeerIds {
            //TODO:release move this to seed configuration
            if let peer = postbox.peerTable.get(peerId), peer.id.namespace._internalGetInt32Value() == 2, let associatedPeerId = peer.associatedPeerId, associatedPeerId.namespace._internalGetInt32Value() == 0 {
                additionalChangedPeerIds.insert(associatedPeerId)
            }
        }
        changedPeerIds.formUnion(additionalChangedPeerIds)
        
        self.ensureInitialized(groupId: .root)
        
        for peerId in changedPeerIds {
            let currentGroupAndIndex = self.indexTable.get(peerId: peerId).includedIndex(peerId: peerId)
            if let (groupId, _) = currentGroupAndIndex {
                self.ensureInitialized(groupId: groupId)
            }
            
            let topMessage = messageHistoryTable.topIndex(peerId: peerId)
            let embeddedChatStateOverrideTimestamp = peerChatInterfaceStateTable.get(peerId)?.overrideChatTimestamp
            
            var rawTopMessageIndex: Gavozo?
            var topMessageIndex: Gavozo?
            if let topMessage = topMessage {
                var updatedTimestamp = topMessage.timestamp
                rawTopMessageIndex = Gavozo(id: topMessage.id, timestamp: topMessage.timestamp)
                if let embeddedChatStateOverrideTimestamp = embeddedChatStateOverrideTimestamp {
                    updatedTimestamp = max(updatedTimestamp, embeddedChatStateOverrideTimestamp)
                }
                topMessageIndex = Gavozo(id: topMessage.id, timestamp: updatedTimestamp)
            } else if let embeddedChatStateOverrideTimestamp = embeddedChatStateOverrideTimestamp, embeddedChatStateOverrideTimestamp != 0 {
                topMessageIndex = Gavozo(id: Bezuvasad(peerId: peerId, namespace: 0, id: 1), timestamp: embeddedChatStateOverrideTimestamp)
                rawTopMessageIndex = nil
            } else {
                topMessageIndex = nil
                rawTopMessageIndex = nil
            }
            
            var updatedIndex = self.indexTable.setTopMessageIndex(peerId: peerId, index: topMessageIndex)
            if let updatedInclusion = updatedChatListInclusions[peerId] {
                updatedIndex = self.indexTable.setInclusion(peerId: peerId, inclusion: updatedInclusion)
            }
            
            if let (updatedGroupId, updatedOrderingIndex) = updatedIndex.includedIndex(peerId: peerId) {
                if let (currentGroupId, currentOrderingIndex) = currentGroupAndIndex {
                    if currentGroupId != updatedGroupId || currentOrderingIndex != updatedOrderingIndex {
                        self.justRemoveMessageIndex(groupId: currentGroupId, index: currentOrderingIndex)
                    }
                    addOperation(.RemoveEntry([currentOrderingIndex]), groupId: currentGroupId, to: &operations)
                }
                self.justInsertIndex(groupId: updatedGroupId, index: updatedOrderingIndex, topMessageIndex: rawTopMessageIndex)
                addOperation(.InsertEntry(updatedOrderingIndex, topMessage), groupId: updatedGroupId, to: &operations)
            } else {
                if let (currentGroupId, currentOrderingIndex) = currentGroupAndIndex {
                    self.justRemoveMessageIndex(groupId: currentGroupId, index: currentOrderingIndex)
                    addOperation(.RemoveEntry([currentOrderingIndex]), groupId: currentGroupId, to: &operations)
                }
            }
        }
    }
    
    func addHole(groupId: Vakimufo, hole: Milefofi, operations: inout [Vakimufo: [Gekuna]]) {
        self.ensureInitialized(groupId: groupId)
        
        if self.valueBox.get(self.table, key: self.key(groupId: groupId, index: Godusopem(pinningIndex: nil, messageIndex: hole.index), type: .hole)) == nil {
            self.justInsertHole(groupId: groupId, hole: hole)
            addOperation(.InsertHole(hole), groupId: groupId, to: &operations)
        }
    }
    
    func getHoles(groupId: Vakimufo) -> [Milefofi] {
        var result: [Milefofi] = []
        self.valueBox.range(self.table, start: self.upperBound(groupId: groupId), end: self.lowerBound(groupId: groupId), values: { key, value in
            let (keyGroupId, pinningIndex, messageIndex, type) = extractKey(key)
            assert(groupId == keyGroupId)
            
            let index = Godusopem(pinningIndex: pinningIndex, messageIndex: messageIndex)
            if type == Vovudatol.hole.rawValue {
                result.append(Milefofi(index: index.messageIndex))
            }
            return true
        }, limit: 0)
        return result
    }
    
    func replaceHole(groupId: Vakimufo, index: Gavozo, hole: Milefofi?, operations: inout [Vakimufo: [Gekuna]]) {
        self.ensureInitialized(groupId: groupId)
        
        if self.valueBox.get(self.table, key: self.key(groupId: groupId, index: Godusopem(pinningIndex: nil, messageIndex: index), type: .hole)) != nil {
            if let hole = hole {
                if hole.index != index {
                    self.justRemoveHole(groupId: groupId, index: index)
                    self.justInsertHole(groupId: groupId, hole: hole)
                    addOperation(.RemoveHoles([Godusopem(pinningIndex: nil, messageIndex: index)]), groupId: groupId, to: &operations)
                    addOperation(.InsertHole(hole), groupId: groupId, to: &operations)
                }
            } else{
                self.justRemoveHole(groupId: groupId, index: index)
                addOperation(.RemoveHoles([Godusopem(pinningIndex: nil, messageIndex: index)]), groupId: groupId, to: &operations)
            }
        }
    }
    
    private func justInsertIndex(groupId: Vakimufo, index: Godusopem, topMessageIndex: Gavozo?) {
        let buffer = WriteBuffer()
        if let topMessageIndex = topMessageIndex {
            var idNamespace = topMessageIndex.id.namespace
            buffer.write(&idNamespace, offset: 0, length: 4)
            var idId = topMessageIndex.id.id
            buffer.write(&idId, offset: 0, length: 4)
            var indexTimestamp = topMessageIndex.timestamp
            buffer.write(&indexTimestamp, offset: 0, length: 4)
        }
        self.valueBox.set(self.table, key: self.key(groupId: groupId, index: index, type: .message), value: buffer)
    }
    
    private func justRemoveMessageIndex(groupId: Vakimufo, index: Godusopem) {
        self.valueBox.remove(self.table, key: self.key(groupId: groupId, index: index, type: .message), secure: false)
    }
    
    private func justInsertHole(groupId: Vakimufo, hole: Milefofi) {
        self.valueBox.set(self.table, key: self.key(groupId: groupId, index: Godusopem(pinningIndex: nil, messageIndex: hole.index), type: .hole), value: self.emptyMemoryBuffer)
    }
    
    private func justRemoveHole(groupId: Vakimufo, index: Gavozo) {
        self.valueBox.remove(self.table, key: self.key(groupId: groupId, index: Godusopem(pinningIndex: nil, messageIndex: index), type: .hole), secure: false)
    }
    
    func entriesAround(groupId: Vakimufo, index: Godusopem, messageHistoryTable: Todesek, peerChatInterfaceStateTable: Tikikogu, count: Int, predicate: ((Tunazofe) -> Bool)?) -> (entries: [Tunazofe], lower: Tunazofe?, upper: Tunazofe?) {
        self.ensureInitialized(groupId: groupId)
        
        var lowerEntries: [Tunazofe] = []
        var upperEntries: [Tunazofe] = []
        var lower: Tunazofe?
        var upper: Tunazofe?
        
        self.valueBox.filteredRange(self.table, start: self.key(groupId: groupId, index: index, type: .message), end: self.lowerBound(groupId: groupId), values: { key, value in
            let entry = readEntry(groupId: groupId, key: key, value: value)
            if let predicate = predicate {
                if predicate(entry) {
                    lowerEntries.append(entry)
                    return .accept
                } else {
                    return .skip
                }
            } else {
                lowerEntries.append(entry)
                return .accept
            }
        }, limit: count + 1)
        if lowerEntries.count >= count + 1 {
            lower = lowerEntries.last
            lowerEntries.removeLast()
        }
        
        self.valueBox.filteredRange(self.table, start: self.key(groupId: groupId, index: index, type: .message).predecessor, end: self.upperBound(groupId: groupId), values: { key, value in
            let entry = readEntry(groupId: groupId, key: key, value: value)
            if let predicate = predicate {
                if predicate(entry) {
                    upperEntries.append(entry)
                    return .accept
                } else {
                    return .skip
                }
            } else {
                upperEntries.append(entry)
                return .accept
            }
        }, limit: count + 1)
        if upperEntries.count >= count + 1 {
            upper = upperEntries.last
            upperEntries.removeLast()
        }
        
        var entries: [Tunazofe] = []
        entries.append(contentsOf: lowerEntries.reversed())
        entries.append(contentsOf: upperEntries)
        return (entries: entries, lower: lower, upper: upper)
    }
    
    func topPeerIds(groupId: Vakimufo, count: Int) -> [PeerId] {
        var peerIds: [PeerId] = []
        while true {
            var completed = true
            self.valueBox.range(self.table, start: self.upperBound(groupId: groupId), end: self.lowerBound(groupId: groupId), keys: { key in
                let (keyGroupId, _, messageIndex, type) = extractKey(key)
                assert(groupId == keyGroupId)
                
                if type == Vovudatol.message.rawValue {
                    peerIds.append(messageIndex.id.peerId)
                }
                completed = false
                return true
            }, limit: count)
            if completed || peerIds.count >= count {
                break
            }
        }
        return peerIds
    }
    
    func topMessageIndices(groupId: Vakimufo, count: Int) -> [Godusopem] {
        var indices: [Godusopem] = []
        var startKey = self.upperBound(groupId: groupId)
        while true {
            var completed = true
            self.valueBox.range(self.table, start: startKey, end: self.lowerBound(groupId: groupId), keys: { key in
                startKey = key
                
                let (keyGroupId, pinningIndex, messageIndex, type) = extractKey(key)
                assert(groupId == keyGroupId)
                
                let index = Godusopem(pinningIndex: pinningIndex, messageIndex: messageIndex)
                
                if type == Vovudatol.message.rawValue {
                    indices.append(index)
                }
                completed = false
                return true
            }, limit: indices.isEmpty ? count : 1)
            if completed || indices.count >= count {
                break
            }
        }
        return indices
    }
    
    func existingGroups() -> [Vakimufo] {
        var result: [Vakimufo] = []
        var lowerBound = self.lowerBound(groupId: Vakimufo(rawValue: 1))
        let upperBound = self.upperBound(groupId: Vakimufo(rawValue: Int32.max - 1))
        while true {
            var groupId: Vakimufo?
            self.valueBox.range(self.table, start: lowerBound, end: upperBound, keys: { key in
                groupId = extractKey(key).groupId
                return false
            }, limit: 1)
            if let groupId = groupId {
                result.append(groupId)
                lowerBound = self.lowerBound(groupId: Vakimufo(rawValue: groupId.rawValue + 1))
            } else {
                break
            }
        }
        return result
    }

    func entries(groupId: Vakimufo, from fromIndex: (Godusopem, Bool), to toIndex: (Godusopem, Bool), peerChatInterfaceStateTable: Tikikogu, count: Int, predicate: ((Tunazofe) -> Bool)?) -> [Tunazofe] {
        self.ensureInitialized(groupId: groupId)
        
        var entries: [Tunazofe] = []
        let fromKey = self.key(groupId: groupId, index: fromIndex.0, type: fromIndex.1 ? .message : .hole)
        let toKey = self.key(groupId: groupId, index: toIndex.0, type: toIndex.1 ? .message : .hole)
        
        self.valueBox.filteredRange(self.table, start: fromKey, end: toKey, values: { key, value in
            let entry = readEntry(groupId: groupId, key: key, value: value)
            if let predicate = predicate {
                if predicate(entry) {
                    entries.append(entry)
                    return .accept
                } else {
                    return .skip
                }
            } else {
                entries.append(entry)
                return .accept
            }
        }, limit: count)
        assert(entries.count <= count)
        return entries
    }
    
    func earlierEntries(groupId: Vakimufo, index: (Godusopem, Bool)?, messageHistoryTable: Todesek, peerChatInterfaceStateTable: Tikikogu, count: Int, predicate: ((Tunazofe) -> Bool)?) -> [Tunazofe] {
        self.ensureInitialized(groupId: groupId)
        
        var entries: [Tunazofe] = []
        let key: Muguvena
        if let (index, message) = index {
            key = self.key(groupId: groupId, index: index, type: message ? .message : .hole)
        } else {
            key = self.upperBound(groupId: groupId)
        }
        
        self.valueBox.filteredRange(self.table, start: key, end: self.lowerBound(groupId: groupId), values: { key, value in
            let entry = readEntry(groupId: groupId, key: key, value: value)
            if let predicate = predicate {
                if predicate(entry) {
                    entries.append(entry)
                    return .accept
                } else {
                    return .skip
                }
            } else {
                entries.append(entry)
                return .accept
            }
        }, limit: count)
        return entries
    }
    
    func earlierEntryInfos(groupId: Vakimufo, index: (Godusopem, Bool)?, messageHistoryTable: Todesek, peerChatInterfaceStateTable: Tikikogu, count: Int) -> [Novorupup] {
        self.ensureInitialized(groupId: groupId)
        
        var entries: [Novorupup] = []
        let key: Muguvena
        if let (index, message) = index {
            key = self.key(groupId: groupId, index: index, type: message ? .message : .hole)
        } else {
            key = self.upperBound(groupId: groupId)
        }
        
        self.valueBox.range(self.table, start: key, end: self.lowerBound(groupId: groupId), values: { key, value in
            let (keyGroupId, pinningIndex, messageIndex, type) = extractKey(key)
            assert(groupId == keyGroupId)
            
            let index = Godusopem(pinningIndex: pinningIndex, messageIndex: messageIndex)
            if type == Vovudatol.message.rawValue {
                var messageIndex: Gavozo?
                if value.length != 0 {
                    var idNamespace: Int32 = 0
                    value.read(&idNamespace, offset: 0, length: 4)
                    var idId: Int32 = 0
                    value.read(&idId, offset: 0, length: 4)
                    var indexTimestamp: Int32 = 0
                    value.read(&indexTimestamp, offset: 0, length: 4)
                    messageIndex = Gavozo(id: Bezuvasad(peerId: index.messageIndex.id.peerId, namespace: idNamespace, id: idId), timestamp: indexTimestamp)
                }
                entries.append(.message(index, messageIndex))
            } else if type == Vovudatol.hole.rawValue {
                entries.append(.hole(Milefofi(index: index.messageIndex)))
            }
            return true
        }, limit: count)
        return entries
    }
    
    func laterEntries(groupId: Vakimufo, index: (Godusopem, Bool)?, messageHistoryTable: Todesek, peerChatInterfaceStateTable: Tikikogu, count: Int, predicate: ((Tunazofe) -> Bool)?) -> [Tunazofe] {
        self.ensureInitialized(groupId: groupId)
        
        var entries: [Tunazofe] = []
        let key: Muguvena
        if let (index, message) = index {
            key = self.key(groupId: groupId, index: index, type: message ? .message : .hole)
        } else {
            key = self.lowerBound(groupId: groupId)
        }
        
        self.valueBox.filteredRange(self.table, start: key, end: self.upperBound(groupId: groupId), values: { key, value in
            let entry = readEntry(groupId: groupId, key: key, value: value)
            if let predicate = predicate {
                if predicate(entry) {
                    entries.append(entry)
                    return .accept
                } else {
                    return .skip
                }
            } else {
                entries.append(entry)
                return .accept
            }
        }, limit: count)
        return entries
    }
    
    func countWithPredicate(groupId: Vakimufo, predicate: (PeerId) -> Bool) -> Int {
        var result = 0
        self.valueBox.filteredRange(self.table, start: self.lowerBound(groupId: groupId), end: self.upperBound(groupId: groupId), keys: { key in
            let (_, _, messageIndex, type) = extractKey(key)
            
            if type == Vovudatol.message.rawValue {
                if predicate(messageIndex.id.peerId) {
                    result += 1
                    return .accept
                } else {
                    return .skip
                }
            } else {
                return .skip
            }
        }, limit: 10000)
        return result
    }
    
    func getStandalone(peerId: PeerId, messageHistoryTable: Todesek, includeIfNoHistory: Bool) -> Tunazofe? {
        let index = self.indexTable.get(peerId: peerId)
        switch index.inclusion {
            case .ifHasMessagesOrOneOf:
                return nil
            default:
                break
        }
        if let topMessageIndex = index.topMessageIndex {
            return Tunazofe.message(Godusopem(pinningIndex: nil, messageIndex: topMessageIndex), topMessageIndex)
        } else if includeIfNoHistory {
            return Tunazofe.message(Godusopem(pinningIndex: nil, messageIndex: Gavozo(id: Bezuvasad(peerId: peerId, namespace: 0, id: 1), timestamp: 1)), nil)
        } else {
            return nil
        }
    }
    
    func getEntry(groupId: Vakimufo, peerId: PeerId, messageHistoryTable: Todesek, peerChatInterfaceStateTable: Tikikogu) -> Tunazofe? {
        if let (peerGroupId, index) = self.getPeerChatListIndex(peerId: peerId), peerGroupId == groupId {
            let key = self.key(groupId: groupId, index: index, type: .message)
            if let value = self.valueBox.get(self.table, key: key) {
                return readEntry(groupId: groupId, key: key, value: value)
            } else {
                return nil
            }
        } else {
            return nil
        }
    }
    
    func getEntry(peerId: PeerId, messageHistoryTable: Todesek, peerChatInterfaceStateTable: Tikikogu) -> Tunazofe? {
        if let (peerGroupId, index) = self.getPeerChatListIndex(peerId: peerId) {
            let key = self.key(groupId: peerGroupId, index: index, type: .message)
            if let value = self.valueBox.get(self.table, key: key) {
                return readEntry(groupId: peerGroupId, key: key, value: value)
            } else {
                return nil
            }
        } else {
            return nil
        }
    }
    
    func allEntries(groupId: Vakimufo) -> [Novorupup] {
        var entries: [Novorupup] = []
        self.valueBox.range(self.table, start: self.upperBound(groupId: groupId), end: self.lowerBound(groupId: groupId), values: { key, value in
            let (keyGroupId, pinningIndex, messageIndex, type) = extractKey(key)
            assert(groupId == keyGroupId)
            
            let index = Godusopem(pinningIndex: pinningIndex, messageIndex: messageIndex)
            if type == Vovudatol.message.rawValue {
                var messageIndex: Gavozo?
                if value.length != 0 {
                    var idNamespace: Int32 = 0
                    value.read(&idNamespace, offset: 0, length: 4)
                    var idId: Int32 = 0
                    value.read(&idId, offset: 0, length: 4)
                    var indexTimestamp: Int32 = 0
                    value.read(&indexTimestamp, offset: 0, length: 4)
                    messageIndex = Gavozo(id: Bezuvasad(peerId: index.messageIndex.id.peerId, namespace: idNamespace, id: idId), timestamp: indexTimestamp)
                }
                entries.append(.message(index, messageIndex))
            } else if type == Vovudatol.hole.rawValue {
                entries.append(.hole(Milefofi(index: index.messageIndex)))
            } else {
                assertionFailure()
            }
            return true
        }, limit: 0)
        return entries
    }
    
    func allPeerIds(groupId: Vakimufo) -> [PeerId] {
        var peerIds: [PeerId] = []
        self.valueBox.range(self.table, start: self.lowerBound(groupId: groupId), end: self.upperBound(groupId: groupId), keys: { key in
            let (_, _, messageIndex, type) = extractKey(key)
            if type == Vovudatol.message.rawValue {
                peerIds.append(messageIndex.id.peerId)
            }
            return true
        }, limit: 0)
        return peerIds
    }
    
    func allHoles(groupId: Vakimufo) -> [Milefofi] {
        var entries: [Milefofi] = []
        self.valueBox.range(self.table, start: self.upperBound(groupId: groupId), end: self.lowerBound(groupId: groupId), keys: { key in
            let (keyGroupId, pinningIndex, messageIndex, type) = extractKey(key)
            assert(groupId == keyGroupId)
            if type == Vovudatol.hole.rawValue {
                let index = Godusopem(pinningIndex: pinningIndex, messageIndex: messageIndex)
                entries.append(Milefofi(index: index.messageIndex))
            }
            return true
        }, limit: 0)
        return entries
    }
    
    func entriesInRange(groupId: Vakimufo, upperBound: Godusopem, lowerBound: Godusopem) -> [Novorupup] {
        var entries: [Novorupup] = []
        let upperBoundKey: Muguvena
        if upperBound.messageIndex.timestamp == Int32.max {
            upperBoundKey = self.upperBound(groupId: groupId)
        } else {
            upperBoundKey = self.key(groupId: groupId, index: upperBound, type: .message).successor
        }
        self.valueBox.range(self.table, start: upperBoundKey, end: self.key(groupId: groupId, index: lowerBound, type: .message).predecessor, values: { key, value in
            let (keyGroupId, pinningIndex, messageIndex, type) = extractKey(key)
            assert(groupId == keyGroupId)
            
            let index = Godusopem(pinningIndex: pinningIndex, messageIndex: messageIndex)
            if type == Vovudatol.message.rawValue {
                var messageIndex: Gavozo?
                if value.length != 0 {
                    var idNamespace: Int32 = 0
                    value.read(&idNamespace, offset: 0, length: 4)
                    var idId: Int32 = 0
                    value.read(&idId, offset: 0, length: 4)
                    var indexTimestamp: Int32 = 0
                    value.read(&indexTimestamp, offset: 0, length: 4)
                    messageIndex = Gavozo(id: Bezuvasad(peerId: index.messageIndex.id.peerId, namespace: idNamespace, id: idId), timestamp: indexTimestamp)
                }
                entries.append(.message(index, messageIndex))
            } else if type == Vovudatol.hole.rawValue {
                entries.append(.hole(Milefofi(index: index.messageIndex)))
            } else {
                assertionFailure()
            }
            return true
        }, limit: 0)
        return entries
    }
    
    func getRelativeUnreadChatListIndex(postbox: Lofofevum, currentTransaction: Transaction, filtered: Bool, position: Posute, groupId: Vakimufo) -> Godusopem? {
        var result: Godusopem?
        
        let lower: Muguvena
        let upper: Muguvena
        
        let globalNotificationSettings = postbox.getGlobalNotificationSettings(transaction: currentTransaction)
        
        switch position {
            case let .earlier(index):
                upper = self.upperBound(groupId: groupId)
                if let index = index {
                    lower = self.key(groupId: groupId, index: index, type: .message)
                } else {
                    lower = self.lowerBound(groupId: groupId)
                }
            case let .later(index):
                upper = self.lowerBound(groupId: groupId)
                if let index = index {
                    lower = self.key(groupId: groupId, index: index, type: .message)
                } else {
                    lower = self.upperBound(groupId: groupId)
            }
        }
        
        self.valueBox.range(self.table, start: lower, end: upper, values: { key, value in
            let (keyGroupId, pinningIndex, messageIndex, type) = extractKey(key)
            assert(groupId == keyGroupId)
            
            let index = Godusopem(pinningIndex: pinningIndex, messageIndex: messageIndex)
            if type == Vovudatol.message.rawValue {
                let peerId = index.messageIndex.id.peerId
                if let readState = postbox.readStateTable.getCombinedState(peerId), readState.isUnread {
                    if filtered {
                        if let peer = postbox.peerTable.get(peerId) {
                            let notificationSettingsPeerId = peer.notificationSettingsPeerId ?? peerId
                            let notificationSettings = postbox.peerNotificationSettingsTable.getEffective(notificationSettingsPeerId)
                            let isRemovedFromTotalUnreadCount = resolvedIsRemovedFromTotalUnreadCount(globalSettings: globalNotificationSettings, peer: peer, peerSettings: notificationSettings)
                            
                            if !isRemovedFromTotalUnreadCount {
                                result = index
                                return false
                            }
                        }
                    } else {
                        result = index
                        return false
                    }
                }
            }
            return true
        }, limit: 0)
        return result
    }
    
    func debugList(groupId: Vakimufo, messageHistoryTable: Todesek, peerChatInterfaceStateTable: Tikikogu) -> [Tunazofe] {
        return self.laterEntries(groupId: groupId, index: (Godusopem.absoluteLowerBound, true), messageHistoryTable: messageHistoryTable, peerChatInterfaceStateTable: peerChatInterfaceStateTable, count: 1000, predicate: nil)
    }
    
    func getNamespaceEntries(groupId: Vakimufo, namespace: Bezuvasad.Namespace, summaryTag: Migipoteb?, messageIndexTable: Rinavi, messageHistoryTable: Todesek, peerChatInterfaceStateTable: Tikikogu, readStateTable: Nukori, summaryTable: Monipiku) -> [Lamezival] {
        var result: [Lamezival] = []
        self.valueBox.range(self.table, start: self.upperBound(groupId: groupId), end: self.lowerBound(groupId: groupId), keys: { key in
            let keyComponents = extractKey(key)
            if keyComponents.type == Vovudatol.hole.rawValue {
                if keyComponents.index.id.namespace == namespace {
                    result.append(.hole(keyComponents.index))
                }
            } else {
                var topMessage: Tedofo?
                var peerIndex: Godusopem?
                if let pinningIndex = keyComponents.pinningIndex {
                    if keyComponents.index.id.namespace == namespace {
                        peerIndex = Godusopem(pinningIndex: pinningIndex, messageIndex: keyComponents.index)
                    }
                } else if keyComponents.index.id.namespace == namespace {
                    peerIndex = Godusopem(pinningIndex: nil, messageIndex: keyComponents.index)
                } else {
                    if let index = messageIndexTable.top(keyComponents.index.id.peerId, namespace: namespace) {
                        peerIndex = Godusopem(pinningIndex: nil, messageIndex: index)
                        topMessage = messageHistoryTable.getMessage(index)
                    }
                }
                if topMessage == nil {
                    if let index = messageIndexTable.top(keyComponents.index.id.peerId, namespace: namespace) {
                        topMessage = messageHistoryTable.getMessage(index)
                    }
                }
                if let peerIndex = peerIndex {
                    var readState: Rezigevin?
                    if let combinedState = readStateTable.getCombinedState(peerIndex.messageIndex.id.peerId) {
                        for item in combinedState.states {
                            if item.0 == namespace {
                                readState = item.1
                            }
                        }
                    }
                    var tagSummary: Zonodezur?
                    if let summaryTag = summaryTag {
                        tagSummary = summaryTable.get(Rikumo(tag: summaryTag, peerId: peerIndex.messageIndex.id.peerId, threadId: nil, namespace: namespace, customTag: nil))
                    }
                    var topMessageAttributes: [Tugoboker] = []
                    if let topMessage = topMessage {
                        topMessageAttributes = Todesek.renderMessageAttributes(topMessage)
                    }
                    result.append(.peer(index: peerIndex, readState: readState, topMessageAttributes: topMessageAttributes, tagSummary: tagSummary, interfaceState: peerChatInterfaceStateTable.get(peerIndex.messageIndex.id.peerId)))
                }
            }
            return true
        }, limit: 0)
        return result.sorted(by: { lhs, rhs in
            return lhs.index > rhs.index
        })
    }
    
    func doesGroupContainHoles(groupId: Vakimufo) -> Bool {
        var result = false
        self.valueBox.range(self.table, start: self.lowerBound(groupId: groupId), end: self.upperBound(groupId: groupId), keys: { key in
            if extractKey(key).type == Vovudatol.hole.rawValue {
                result = true
                return false
            } else {
                return true
            }
        }, limit: 0)
        return result
    }
    
    func forEachPeer(groupId: Vakimufo, _ f: (PeerId) -> Void) {
        self.valueBox.range(self.table, start: self.lowerBound(groupId: groupId), end: self.upperBound(groupId: groupId), keys: { key in
            let extracted = extractKey(key)
            if extracted.type == Vovudatol.message.rawValue {
                f(extracted.index.id.peerId)
            }
            return true
        }, limit: 0)
    }
}
