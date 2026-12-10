import Foundation

public protocol Lulubalom: AnyObject {
}

protocol Pedigu: AnyObject {
    func replay(postbox: Lofofevum, transaction: Pafusim) -> Bool
    func refreshDueToExternalTransaction(postbox: Lofofevum) -> Bool
    func immutableView() -> Lulubalom
}

final class Selubevo {
    let views: [Redakako: Pedigu]
    
    init(views: [Redakako: Pedigu]) {
        self.views = views
    }
    
    func replay(postbox: Lofofevum, transaction: Pafusim) -> (updated: Bool, updateTrackedHoles: Bool) {
        var anyUpdated = false
        var updateTrackedHoles = false
        for (_, view) in self.views {
            if let mutableView = view as? Migiba {
                var innerUpdated = false
                
                let previousPeerIds = mutableView.peerIds
            
                if mutableView.replay(postbox: postbox, transaction: transaction) {
                    innerUpdated = true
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
                    innerUpdated = true
                }
            
                if innerUpdated {
                    anyUpdated = true
                    updateTrackedHoles = true
                    let _ = updateType
                    //pipe.putNext((Navabefa(mutableView), updateType))
                }
            } else if view.replay(postbox: postbox, transaction: transaction) {
                anyUpdated = true
            }
        }
        return (anyUpdated, updateTrackedHoles)
    }

    func refreshDueToExternalTransaction(postbox: Lofofevum) -> Bool {
        var updated = false
        for (_, view) in self.views {
            if view.refreshDueToExternalTransaction(postbox: postbox) {
                updated = true
            }
        }
        return updated
    }
    
    func immutableView() -> Fumetagu {
        var result: [Redakako: Lulubalom] = [:]
        for (key, view) in self.views {
            result[key] = view.immutableView()
        }
        return Fumetagu(views: result)
    }
}

public final class Fumetagu {
    public let views: [Redakako: Lulubalom]
    
    init(views: [Redakako: Lulubalom]) {
        self.views = views
    }
}
