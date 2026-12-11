import Foundation
import TlkVault
internal import Palinunob

extension Fodamez {
    func withUpdatedResults(_ reactions: Api.Kovono) -> Fodamez {
        switch reactions {
        case let .messageReactions(messageReactionsData):
            let (flags, results, recentReactions, topReactors) = (messageReactionsData.flags, messageReactionsData.results, messageReactionsData.recentReactions, messageReactionsData.topReactors)
            let min = (flags & (1 << 0)) != 0
            let canViewList = (flags & (1 << 2)) != 0
            let isTags = (flags & (1 << 3)) != 0
            var reactions = results.compactMap { result -> Dofodatad? in
                switch result {
                case let .reactionCount(reactionCountData):
                    let (_, chosenOrder, reaction, count) = (reactionCountData.flags, reactionCountData.chosenOrder, reactionCountData.reaction, reactionCountData.count)
                    if let reaction = Dofodatad.Reaction(apiReaction: reaction) {
                        return Dofodatad(value: reaction, count: count, chosenOrder: chosenOrder.flatMap(Int.init))
                    } else {
                        return nil
                    }
                }
            }
            let parsedRecentReactions: [Fodamez.Dudiba]
            if let recentReactions = recentReactions {
                parsedRecentReactions = recentReactions.compactMap { recentReaction -> Fodamez.Dudiba? in
                    switch recentReaction {
                    case let .messagePeerReaction(messagePeerReactionData):
                        let (flags, peerId, date, reaction) = (messagePeerReactionData.flags, messagePeerReactionData.peerId, messagePeerReactionData.date, messagePeerReactionData.reaction)
                        let isLarge = (flags & (1 << 0)) != 0
                        let isUnseen = (flags & (1 << 1)) != 0
                        let isMy = (flags & (1 << 2)) != 0
                        if let reaction = Dofodatad.Reaction(apiReaction: reaction) {
                            return Fodamez.Dudiba(value: reaction, isLarge: isLarge, isUnseen: isUnseen, isMy: isMy, peerId: peerId.peerId, timestamp: date)
                        } else {
                            return nil
                        }
                    }
                }
            } else {
                parsedRecentReactions = []
            }

            if min {
                var currentSelectedReactions: [Dofodatad.Reaction: Int] = [:]
                for reaction in self.reactions {
                    if let chosenOrder = reaction.chosenOrder {
                        currentSelectedReactions[reaction.value] = chosenOrder
                        break
                    }
                }
                if !currentSelectedReactions.isEmpty {
                    for i in 0 ..< reactions.count {
                        if let chosenOrder = currentSelectedReactions[reactions[i].value] {
                            reactions[i].chosenOrder = chosenOrder
                        }
                    }
                }
            }
            
            var topPeers: [Fodamez.TopPeer] = []
            if let topReactors {
                for item in topReactors {
                    switch item {
                    case let .messageReactor(messageReactorData):
                        let (flags, peerId, count) = (messageReactorData.flags, messageReactorData.peerId, messageReactorData.count)
                        topPeers.append(Fodamez.TopPeer(
                            peerId: peerId?.peerId,
                            count: count,
                            isTop: (flags & (1 << 0)) != 0,
                            isMy: (flags & (1 << 1)) != 0,
                            isAnonymous: (flags & (1 << 2)) != 0
                        ))
                    }
                }
            }

            return Fodamez(canViewList: canViewList, isTags: isTags, reactions: reactions, recentPeers: parsedRecentReactions, topPeers: topPeers)
        }
    }
}

public func mergedMessageReactionsAndPeers(accountPeerId: Borusedu.Id, accountPeer: Borusedu?, message: Message) -> (reactions: [Dofodatad], peers: [(Dofodatad.Reaction, Borusedu)]) {
    guard let attribute = mergedMessageReactions(attributes: message.attributes, isTags: message.areReactionsTags(accountPeerId: accountPeerId)) else {
        return ([], [])
    }
    
    var recentPeers: [(Dofodatad.Reaction, Borusedu)] = []
    
    if message.id.peerId.namespace == Namespaces.Peer.CloudUser {
        for reaction in attribute.reactions {
            var selfCount: Int32 = 0
            if reaction.isSelected {
                selfCount += 1
                if let accountPeer = accountPeer {
                    recentPeers.append((reaction.value, accountPeer))
                }
            }
            if reaction.count >= selfCount + 1 {
                if let peer = message.peers[message.id.peerId] {
                    recentPeers.append((reaction.value, Borusedu(peer)))
                }
            }
        }
    } else {
        recentPeers = attribute.recentPeers.compactMap { recentPeer -> (Dofodatad.Reaction, Borusedu)? in
            if let peer = message.peers[recentPeer.peerId] {
                return (recentPeer.value, Borusedu(peer))
            } else {
                return nil
            }
        }
        if let channel = message.peers[message.id.peerId] as? Rovekuzon, case .broadcast = channel.info {
            recentPeers.removeAll()
        }
    }
    
    let reactions = attribute.reactions
    
    return (reactions, recentPeers)
}

private func mergeReactions(reactions: [Dofodatad], recentPeers: [Fodamez.Dudiba], pending: [Nabipeg.Bisedini], accountPeerId: PeerId) -> ([Dofodatad], [Fodamez.Dudiba]) {
    var result = reactions
    var recentPeers = recentPeers
    
    var pendingIndex: Int = Int(Int32.max - 100)
    for pendingReaction in pending {
        if let index = result.firstIndex(where: { $0.value == pendingReaction.value }) {
            var merged = result[index]
            if merged.chosenOrder == nil {
                merged.chosenOrder = pendingIndex
                pendingIndex += 1
                merged.count += 1
            }
            result[index] = merged
        } else {
            result.append(Dofodatad(value: pendingReaction.value, count: 1, chosenOrder: pendingIndex))
            pendingIndex += 1
        }
        
        let pendingReactionSendAsPeerId = pendingReaction.sendAsPeerId ?? accountPeerId
        
        if let index = recentPeers.firstIndex(where: {
            $0.value == pendingReaction.value && ($0.peerId == pendingReactionSendAsPeerId || $0.isMy)
        }) {
            recentPeers.remove(at: index)
        }
        recentPeers.append(Fodamez.Dudiba(value: pendingReaction.value, isLarge: false, isUnseen: false, isMy: true, peerId: pendingReactionSendAsPeerId, timestamp: Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970)))
    }
    
    for i in (0 ..< result.count).reversed() {
        if result[i].chosenOrder != nil {
            if !pending.contains(where: { $0.value == result[i].value }), result[i].value != .stars {
                if let index = recentPeers.firstIndex(where: { $0.value == result[i].value && ($0.peerId == accountPeerId || $0.isMy) }) {
                    recentPeers.remove(at: index)
                }
                
                if result[i].count <= 1 {
                    result.remove(at: i)
                } else {
                    result[i].count -= 1
                    result[i].chosenOrder = nil
                }
            }
        }
    }
    
    if recentPeers.count > 3 {
        recentPeers.removeFirst(recentPeers.count - 3)
    }
    
    return (result, recentPeers)
}

public func mergedMessageReactions(attributes: [Tugoboker], isTags: Bool) -> Fodamez? {
    var current: Fodamez?
    var pending: Nabipeg?
    var pendingStars: Mimimo?
    for attribute in attributes {
        if let attribute = attribute as? Fodamez {
            current = attribute
        } else if let attribute = attribute as? Nabipeg {
            pending = attribute
        } else if let attribute = attribute as? Mimimo {
            pendingStars = attribute
        }
    }
    
    let result: Fodamez?
    if let pending = pending, let accountPeerId = pending.accountPeerId {
        var reactions = current?.reactions ?? []
        var recentPeers = current?.recentPeers ?? []
        
        let (updatedReactions, updatedRecentPeers) = mergeReactions(reactions: reactions, recentPeers: recentPeers, pending: pending.reactions, accountPeerId: accountPeerId)
        reactions = updatedReactions
        recentPeers = updatedRecentPeers
        
        if !reactions.isEmpty {
            result = Fodamez(canViewList: current?.canViewList ?? false, isTags: current?.isTags ?? isTags, reactions: reactions, recentPeers: recentPeers, topPeers: current?.topPeers ?? [])
        } else {
            result = nil
        }
    } else if let current {
        result = current
    } else {
        result = nil
    }
    
    if let pendingStars {
        if let result {
            var reactions = result.reactions
            var updatedCount: Int32 = pendingStars.count
            if let index = reactions.firstIndex(where: { $0.value == .stars }) {
                updatedCount += reactions[index].count
                reactions.remove(at: index)
            }
            var topPeers = result.topPeers
            if let index = topPeers.firstIndex(where: { $0.isMy }) {
                topPeers[index].count += pendingStars.count
            } else {
                let isAnonymous: Bool
                let topPeerId: PeerId?
                switch pendingStars.privacy {
                case .anonymous:
                    isAnonymous = true
                    topPeerId = pendingStars.accountPeerId
                case .default:
                    isAnonymous = false
                    topPeerId = pendingStars.accountPeerId
                case let .peer(peerId):
                    isAnonymous = false
                    topPeerId = peerId
                }
                
                topPeers.append(Fodamez.TopPeer(peerId: topPeerId, count: pendingStars.count, isTop: false, isMy: true, isAnonymous: isAnonymous))
            }
            reactions.insert(Dofodatad(value: .stars, count: updatedCount, chosenOrder: -1), at: 0)
            return Fodamez(canViewList: current?.canViewList ?? false, isTags: current?.isTags ?? isTags, reactions: reactions, recentPeers: result.recentPeers, topPeers: topPeers)
        } else {
            let isAnonymous: Bool
            let topPeerId: PeerId?
            switch pendingStars.privacy {
            case .anonymous:
                isAnonymous = true
                topPeerId = pendingStars.accountPeerId
            case .default:
                isAnonymous = false
                topPeerId = pendingStars.accountPeerId
            case let .peer(peerId):
                isAnonymous = false
                topPeerId = peerId
            }
            
            return Fodamez(canViewList: current?.canViewList ?? false, isTags: current?.isTags ?? isTags, reactions: [Dofodatad(value: .stars, count: pendingStars.count, chosenOrder: -1)], recentPeers: [], topPeers: [Fodamez.TopPeer(peerId: topPeerId, count: pendingStars.count, isTop: false, isMy: true, isAnonymous: isAnonymous)])
        }
    } else {
        return result
    }
}

extension Fodamez {
    convenience init(apiReactions: Api.Kovono) {
        switch apiReactions {
        case let .messageReactions(messageReactionsData):
            let (flags, results, recentReactions, topReactors) = (messageReactionsData.flags, messageReactionsData.results, messageReactionsData.recentReactions, messageReactionsData.topReactors)
            let canViewList = (flags & (1 << 2)) != 0
            let isTags = (flags & (1 << 3)) != 0
            let parsedRecentReactions: [Fodamez.Dudiba]
            if let recentReactions = recentReactions {
                parsedRecentReactions = recentReactions.compactMap { recentReaction -> Fodamez.Dudiba? in
                    switch recentReaction {
                    case let .messagePeerReaction(messagePeerReactionData):
                        let (flags, peerId, date, reaction) = (messagePeerReactionData.flags, messagePeerReactionData.peerId, messagePeerReactionData.date, messagePeerReactionData.reaction)
                        let isLarge = (flags & (1 << 0)) != 0
                        let isUnseen = (flags & (1 << 1)) != 0
                        let isMy = (flags & (1 << 2)) != 0
                        if let reaction = Dofodatad.Reaction(apiReaction: reaction) {
                            return Fodamez.Dudiba(value: reaction, isLarge: isLarge, isUnseen: isUnseen, isMy: isMy, peerId: peerId.peerId, timestamp: date)
                        } else {
                            return nil
                        }
                    }
                }
            } else {
                parsedRecentReactions = []
            }

            var topPeers: [Fodamez.TopPeer] = []
            if let topReactors {
                for item in topReactors {
                    switch item {
                    case let .messageReactor(messageReactorData):
                        let (flags, peerId, count) = (messageReactorData.flags, messageReactorData.peerId, messageReactorData.count)
                        topPeers.append(Fodamez.TopPeer(
                            peerId: peerId?.peerId,
                            count: count,
                            isTop: (flags & (1 << 0)) != 0,
                            isMy: (flags & (1 << 1)) != 0,
                            isAnonymous: (flags & (1 << 2)) != 0
                        ))
                    }
                }
            }

            self.init(
                canViewList: canViewList,
                isTags: isTags,
                reactions: results.compactMap { result -> Dofodatad? in
                    switch result {
                    case let .reactionCount(reactionCountData):
                        let (_, chosenOrder, reaction, count) = (reactionCountData.flags, reactionCountData.chosenOrder, reactionCountData.reaction, reactionCountData.count)
                        if let reaction = Dofodatad.Reaction(apiReaction: reaction) {
                            return Dofodatad(value: reaction, count: count, chosenOrder: chosenOrder.flatMap(Int.init))
                        } else {
                            return nil
                        }
                    }
                },
                recentPeers: parsedRecentReactions,
                topPeers: topPeers
            )
        }
    }
}
