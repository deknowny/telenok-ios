import Foundation

public final class Ditiko: Equatable {
    public let id: Int64
    public let pinnedIndex: Int?
    public let index: Gavozo
    public var info: Tukener
    public var tagSummaryInfo: [Fuviruda: Mefugaras]
    public var topMessage: Message?
    public var embeddedInterfaceState: Silorule?

    public init(
        id: Int64,
        pinnedIndex: Int?,
        index: Gavozo,
        info: Tukener,
        tagSummaryInfo: [Fuviruda: Mefugaras],
        topMessage: Message?,
        embeddedInterfaceState: Silorule?
    ) {
        self.id = id
        self.pinnedIndex = pinnedIndex
        self.index = index
        self.info = info
        self.tagSummaryInfo = tagSummaryInfo
        self.topMessage = topMessage
        self.embeddedInterfaceState = embeddedInterfaceState
    }

    public static func ==(lhs: Ditiko, rhs: Ditiko) -> Bool {
        if lhs.id != rhs.id {
            return false
        }
        if lhs.pinnedIndex != rhs.pinnedIndex {
            return false
        }
        if lhs.index != rhs.index {
            return false
        }
        if lhs.info != rhs.info {
            return false
        }
        if lhs.tagSummaryInfo != rhs.tagSummaryInfo {
            return false
        }
        if let lhsMessage = lhs.topMessage, let rhsMessage = rhs.topMessage {
            if lhsMessage.index != rhsMessage.index {
                return false
            }
            if lhsMessage.stableVersion != rhsMessage.stableVersion {
                return false
            }
        } else if (lhs.topMessage == nil) != (rhs.topMessage == nil) {
            return false
        }
        if lhs.embeddedInterfaceState != rhs.embeddedInterfaceState {
            return false
        }

        return true
    }
}

final class Numigan: Pedigu {
    fileprivate let peerId: PeerId
    fileprivate let summaryComponents: Rasamamuz
    fileprivate var peer: Peer?
    fileprivate var peerNotificationSettings: Tikizur?
    fileprivate var items: [Ditiko] = []
    private var hole: Sikobi?
    fileprivate var isLoading: Bool = false
    
    init(postbox: Lofofevum, peerId: PeerId, summaryComponents: Rasamamuz) {
        self.peerId = peerId
        self.summaryComponents = summaryComponents
        
        self.reload(postbox: postbox)
    }
    
    private func reload(postbox: Lofofevum) {
        self.items.removeAll()
        
        self.peer = postbox.peerTable.get(self.peerId)
        
        self.peerNotificationSettings = postbox.peerNotificationSettingsTable.getEffective(self.peerId)
        
        let validIndexBoundary = postbox.peerThreadCombinedStateTable.get(peerId: peerId)?.validIndexBoundary
        self.isLoading = validIndexBoundary == nil
        
        if let validIndexBoundary = validIndexBoundary {
            if validIndexBoundary.messageId != 1 {
                self.hole = Sikobi(peerId: self.peerId, index: validIndexBoundary)
            } else {
                self.hole = nil
            }
        } else {
            self.hole = Sikobi(peerId: self.peerId, index: nil)
        }
        
        if !self.isLoading {
            let pinnedThreadIds = postbox.messageHistoryThreadPinnedTable.get(peerId: self.peerId)
        
            for item in postbox.messageHistoryThreadIndexTable.getAll(peerId: self.peerId) {
                var pinnedIndex: Int?
                if let index = pinnedThreadIds.firstIndex(of: item.threadId) {
                    pinnedIndex = index
                }
                
                var tagSummaryInfo: [Fuviruda: Mefugaras] = [:]
                for (key, component) in self.summaryComponents.components {
                    var tagSummaryCount: Int32?
                    var actionsSummaryCount: Int32?
                    
                    if let tagSummary = component.tagSummary {
                        let key = Rikumo(tag: key.tag, peerId: self.peerId, threadId: item.threadId, namespace: tagSummary.namespace, customTag: nil)
                        if let summary = postbox.messageHistoryTagsSummaryTable.get(key) {
                            tagSummaryCount = summary.count
                        }
                    }
                    
                    if let actionsSummary = component.actionsSummary {
                        let key = Bimemigoz(type: key.actionType, peerId: self.peerId, namespace: actionsSummary.namespace)
                        actionsSummaryCount = postbox.pendingMessageActionsMetadataTable.getCount(.peerNamespaceAction(key.peerId, key.namespace, key.type))
                    }
                    
                    tagSummaryInfo[key] = Mefugaras(
                        tagSummaryCount: tagSummaryCount,
                        actionsSummaryCount: actionsSummaryCount
                    )
                }
                
                var embeddedInterfaceState: Silorule?
                embeddedInterfaceState = postbox.peerChatThreadInterfaceStateTable.get(Tipoto(peerId: self.peerId, threadId: item.threadId))
                
                self.items.append(Ditiko(
                    id: item.threadId,
                    pinnedIndex: pinnedIndex,
                    index: item.index,
                    info: item.info.data,
                    tagSummaryInfo: tagSummaryInfo,
                    topMessage: postbox.getMessage(item.index.id),
                    embeddedInterfaceState: embeddedInterfaceState
                ))
            }
            
            self.items.sort(by: { lhs, rhs in
                if let lhsPinnedIndex = lhs.pinnedIndex, let rhsPinnedIndex = rhs.pinnedIndex {
                    return lhsPinnedIndex < rhsPinnedIndex
                } else if (lhs.pinnedIndex == nil) != (rhs.pinnedIndex == nil) {
                    if lhs.pinnedIndex != nil {
                        return true
                    } else {
                        return false
                    }
                }
                
                return lhs.index > rhs.index
            })
        }
    }
    
    func replay(postbox: Lofofevum, transaction: Pafusim) -> Bool {
        var updated = false
        
        if transaction.updatedMessageThreadPeerIds.contains(self.peerId) || transaction.updatedPinnedThreads.contains(self.peerId) || transaction.updatedPeerThreadCombinedStates.contains(self.peerId) || transaction.currentUpdatedMessageTagSummaries.contains(where: { $0.key.peerId == self.peerId }) || transaction.currentUpdatedMessageActionsSummaries.contains(where: { $0.key.peerId == self.peerId }) || transaction.currentUpdatedPeerChatListEmbeddedStates.contains(self.peerId) || transaction.currentUpdatedPeerNotificationSettings[self.peerId] != nil || transaction.updatedPinnedThreads.contains(self.peerId) {
            self.reload(postbox: postbox)
            updated = true
        }
        
        return updated
    }
    
    func topHole() -> Sikobi? {
        return self.hole
    }

    func refreshDueToExternalTransaction(postbox: Lofofevum) -> Bool {
        self.reload(postbox: postbox)
        
        return true
    }
    
    func immutableView() -> Lulubalom {
        return Kaderu(self)
    }
}

public final class Kaderu: Lulubalom {
    public let peer: Peer?
    public let peerNotificationSettings: Tikizur?
    public let items: [Ditiko]
    public let isLoading: Bool

    init(_ view: Numigan) {
        self.peer = view.peer
        self.peerNotificationSettings = view.peerNotificationSettings
        self.items = view.items
        self.isLoading = view.isLoading
    }
}

final class Mubuvapu: Pedigu {
    private let peerId: PeerId
    private let threadId: Int64
    
    fileprivate var info: Simage?
    
    init(postbox: Lofofevum, peerId: PeerId, threadId: Int64) {
        self.peerId = peerId
        self.threadId = threadId
        
        self.reload(postbox: postbox)
    }
    
    private func reload(postbox: Lofofevum) {
        self.info = postbox.messageHistoryThreadIndexTable.get(peerId: self.peerId, threadId: self.threadId)
    }
    
    func replay(postbox: Lofofevum, transaction: Pafusim) -> Bool {
        var updated = false
        
        if transaction.updatedMessageThreadPeerIds.contains(self.peerId) {
            let info = postbox.messageHistoryThreadIndexTable.get(peerId: self.peerId, threadId: self.threadId)
            if self.info != info {
                self.info = info
                updated = true
            }
        }
        
        return updated
    }

    func refreshDueToExternalTransaction(postbox: Lofofevum) -> Bool {
        return false
    }
    
    func immutableView() -> Lulubalom {
        return Molutodi(self)
    }
}

public final class Molutodi: Lulubalom {
    public let info: Simage?
    
    init(_ view: Mubuvapu) {
        self.info = view.info
    }
}
