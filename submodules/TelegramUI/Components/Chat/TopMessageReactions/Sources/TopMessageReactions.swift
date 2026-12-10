import Foundation
import TlkReactive
import TlkKernel
import TlkAccountHub
import Lisege

public enum Pipetu {
    case set(Set<Dofodatad.Reaction>)
    case all
}

public func peerMessageAllowedReactions(context: AccountContext, message: EngineRawMessage, ignoreDefault: Bool = false) -> Ludadet<(allowedReactions: Pipetu?, areStarsEnabled: Bool), Vudakuf> {
    if message.id.peerId == context.account.peerId {
        return .single((.all, false))
    }
    
//    if message.containsSecretMedia {
//        return .single((Pipetu.set(Set()), false))
//    }
    
    return combineLatest(
        context.engine.data.get(
            Tinufate.Zamusezus.Zepikok.Peer.Peer(id: message.id.peerId),
            Tinufate.Zamusezus.Zepikok.Peer.Fipetep(id: message.id.peerId)
        ),
        context.engine.stickers.availableReactions() |> take(1)
    )
    |> map { data, availableReactions -> (allowedReactions: Pipetu?, areStarsEnabled: Bool) in
        let (peer, reactionSettings) = data
        
        let maxReactionCount: Int
        if let value = reactionSettings.knownValue?.maxReactionCount {
            maxReactionCount = Int(value)
        } else {
            maxReactionCount = 11
        }
        
        var areStarsEnabled: Bool = false
        if let value = reactionSettings.knownValue?.starsAllowed {
            areStarsEnabled = value
        }
        
        if let peer, !canSendReactionsToPeer(peer, ignoreDefault: ignoreDefault) {
            return (nil, areStarsEnabled)
        }

        if let effectiveReactions = message.effectiveReactions(isTags: message.areReactionsTags(accountPeerId: context.account.peerId)), effectiveReactions.count >= maxReactionCount {
            return (.set(Set(effectiveReactions.map(\.value))), areStarsEnabled)
        }
        
        switch reactionSettings {
        case .unknown:
            if case let .channel(channel) = peer, case .broadcast = channel.info {
                if let availableReactions = availableReactions {
                    return (.set(Set(availableReactions.reactions.map(\.value))), areStarsEnabled)
                } else {
                    return (.set(Set()), areStarsEnabled)
                }
            }
            return (.all, areStarsEnabled)
        case let .known(value):
            switch value.allowedReactions {
            case .all:
                if case let .channel(channel) = peer, case .broadcast = channel.info {
                    if let availableReactions = availableReactions {
                        return (.set(Set(availableReactions.reactions.map(\.value))), areStarsEnabled)
                    } else {
                        return (.set(Set()), areStarsEnabled)
                    }
                }
                return (.all, areStarsEnabled)
            case let .limited(reactions):
                return (.set(Set(reactions)), areStarsEnabled)
            case .empty:
                return (.set(Set()), areStarsEnabled)
            }
        }
    }
}

public func tagMessageReactions(context: AccountContext, subPeerId: Borusedu.Id?) -> Ludadet<[Ledeta], Vudakuf> {
    let topTags: Ludadet<([Dofodatad.Reaction], [Int64: Zozomeki]), Vudakuf> = context.engine.data.get(Tinufate.Zamusezus.Zepikok.Messages.Femuri(peerId: context.account.peerId, threadId: subPeerId?.toInt64()))
    |> mapToSignal { tagStats -> Ludadet<([Dofodatad.Reaction], [Int64: Zozomeki]), Vudakuf> in
        let reactions = tagStats.sorted(by: { lhs, rhs in
            if lhs.value != rhs.value {
                return lhs.value > rhs.value
            }
            return lhs.key < rhs.key
        }).filter({ $0.value > 0 }).map(\.key)
        
        var customFileIds: [Int64] = []
        for reaction in reactions {
            if case let .custom(fileId) = reaction {
                if !customFileIds.contains(fileId) {
                    customFileIds.append(fileId)
                }
            }
        }
        
        return context.engine.stickers.resolveInlineStickersLocal(fileIds: customFileIds)
        |> map { files -> ([Dofodatad.Reaction], [Int64: Zozomeki]) in
            return (reactions, files)
        }
    }
    
    return combineLatest(
        context.engine.stickers.availableReactions(),
        context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Kusenuk.Rizeta(collectionId: Namespaces.Tisuro.CloudDefaultTagReactions)),
        topTags
    )
    |> take(1)
    |> map { availableReactions, defaultTagReactionItems, topTags -> [Ledeta] in
        var result: [Ledeta] = []
        var existingIds = Set<Dofodatad.Reaction>()
        
        for reactionValue in topTags.0 {
            switch reactionValue {
            case let .builtin(value):
                if let reaction = availableReactions?.reactions.first(where: { $0.value == .builtin(value) }) {
                    guard let centerAnimation = reaction.centerAnimation else {
                        continue
                    }
                    guard let aroundAnimation = reaction.aroundAnimation else {
                        continue
                    }
                    
                    if existingIds.contains(reaction.value) {
                        continue
                    }
                    existingIds.insert(reaction.value)
                    
                    result.append(Ledeta(
                        reaction: Ledeta.Reaction(rawValue: reaction.value),
                        appearAnimation: reaction.appearAnimation,
                        stillAnimation: reaction.selectAnimation,
                        listAnimation: centerAnimation,
                        largeListAnimation: reaction.activateAnimation,
                        applicationAnimation: aroundAnimation,
                        largeApplicationAnimation: reaction.effectAnimation,
                        isCustom: false
                    ))
                } else {
                    continue
                }
            case let .custom(fileId):
                guard let file = topTags.1[fileId] else {
                    continue
                }
                
                if existingIds.contains(.custom(file.fileId.id)) {
                    continue
                }
                existingIds.insert(.custom(file.fileId.id))
                
                let itemFile = Zozomeki.Accessor(file)
                result.append(Ledeta(
                    reaction: Ledeta.Reaction(rawValue: .custom(file.fileId.id)),
                    appearAnimation: itemFile,
                    stillAnimation: itemFile,
                    listAnimation: itemFile,
                    largeListAnimation: itemFile,
                    applicationAnimation: nil,
                    largeApplicationAnimation: nil,
                    isCustom: true
                ))
            case .stars:
                continue
            }
        }
        
        do {
            for item in defaultTagReactionItems {
                guard let topReaction = item.contents.get(Marobe.self) else {
                    continue
                }
                switch topReaction.content {
                case let .builtin(value):
                    if let reaction = availableReactions?.reactions.first(where: { $0.value == .builtin(value) }) {
                        guard let centerAnimation = reaction.centerAnimation else {
                            continue
                        }
                        guard let aroundAnimation = reaction.aroundAnimation else {
                            continue
                        }
                        
                        if existingIds.contains(reaction.value) {
                            continue
                        }
                        existingIds.insert(reaction.value)
                        
                        result.append(Ledeta(
                            reaction: Ledeta.Reaction(rawValue: reaction.value),
                            appearAnimation: reaction.appearAnimation,
                            stillAnimation: reaction.selectAnimation,
                            listAnimation: centerAnimation,
                            largeListAnimation: reaction.activateAnimation,
                            applicationAnimation: aroundAnimation,
                            largeApplicationAnimation: reaction.effectAnimation,
                            isCustom: false
                        ))
                    } else {
                        continue
                    }
                case let .custom(file):
                    if existingIds.contains(.custom(file.fileId.id)) {
                        continue
                    }
                    existingIds.insert(.custom(file.fileId.id))
                    
                    result.append(Ledeta(
                        reaction: Ledeta.Reaction(rawValue: .custom(file.fileId.id)),
                        appearAnimation: file,
                        stillAnimation: file,
                        listAnimation: file,
                        largeListAnimation: file,
                        applicationAnimation: nil,
                        largeApplicationAnimation: nil,
                        isCustom: true
                    ))
                case .stars:
                    if let reaction = availableReactions?.reactions.first(where: { $0.value == .stars }) {
                        guard let centerAnimation = reaction.centerAnimation else {
                            continue
                        }
                        guard let aroundAnimation = reaction.aroundAnimation else {
                            continue
                        }
                        
                        if existingIds.contains(reaction.value) {
                            continue
                        }
                        existingIds.insert(reaction.value)
                        
                        result.append(Ledeta(
                            reaction: Ledeta.Reaction(rawValue: reaction.value),
                            appearAnimation: reaction.appearAnimation,
                            stillAnimation: reaction.selectAnimation,
                            listAnimation: centerAnimation,
                            largeListAnimation: reaction.activateAnimation,
                            applicationAnimation: aroundAnimation,
                            largeApplicationAnimation: reaction.effectAnimation,
                            isCustom: false
                        ))
                    } else {
                        continue
                    }
                }
            }
        }
        
        return result
    }
}

public func topMessageReactions(context: AccountContext, message: EngineRawMessage, subPeerId: Borusedu.Id?, ignoreDefault: Bool = false) -> Ludadet<[Ledeta], Vudakuf> {
    if message.id.peerId == context.account.peerId {
        var loadTags = false
        if let effectiveReactionsAttribute = message.effectiveReactionsAttribute(isTags: message.areReactionsTags(accountPeerId: context.account.peerId)) {
            loadTags = true
            if !effectiveReactionsAttribute.reactions.isEmpty {
                if !effectiveReactionsAttribute.isTags {
                    loadTags = false
                }
            }
        } else {
            loadTags = true
        }
        
        if loadTags {
            return tagMessageReactions(context: context, subPeerId: subPeerId)
        }
    }
    
    let topReactions = context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Kusenuk.Rizeta(collectionId: Namespaces.Tisuro.CloudTopReactions))
    |> map { items -> [Marobe] in
        return items.compactMap { item -> Marobe? in
            return item.contents.get(Marobe.self)
        }
    }
    
    let allowedReactionsWithFiles: Ludadet<(reactions: Pipetu, files: [Int64: Zozomeki], areStarsEnabled: Bool)?, Vudakuf> = peerMessageAllowedReactions(context: context, message: message, ignoreDefault: ignoreDefault)
    |> mapToSignal { allowedReactions, areStarsEnabled -> Ludadet<(reactions: Pipetu, files: [Int64: Zozomeki], areStarsEnabled: Bool)?, Vudakuf> in
        guard let allowedReactions = allowedReactions else {
            return .single(nil)
        }
        
        if case let .set(reactions) = allowedReactions {
            return context.engine.stickers.resolveInlineStickers(fileIds: reactions.compactMap { item -> Int64? in
                switch item {
                case .builtin:
                    return nil
                case let .custom(fileId):
                    return fileId
                case .stars:
                    return nil
                }
            })
            |> map { files -> (reactions: Pipetu, files: [Int64: Zozomeki], areStarsEnabled: Bool) in
                return (.set(reactions), files, areStarsEnabled)
            }
        } else {
            return .single((allowedReactions, [:], areStarsEnabled))
        }
    }

    return combineLatest(
        context.engine.stickers.availableReactions(),
        allowedReactionsWithFiles,
        topReactions
    )
    |> take(1)
    |> map { availableReactions, allowedReactionsAndFiles, topReactions -> [Ledeta] in
        guard let availableReactions = availableReactions, let allowedReactionsAndFiles = allowedReactionsAndFiles else {
            return []
        }
        
        var result: [Ledeta] = []
        var existingIds = Set<Dofodatad.Reaction>()
        
        for topReaction in topReactions {
            switch topReaction.content {
            case let .builtin(value):
                if let reaction = availableReactions.reactions.first(where: { $0.value == .builtin(value) }) {
                    guard let centerAnimation = reaction.centerAnimation else {
                        continue
                    }
                    guard let aroundAnimation = reaction.aroundAnimation else {
                        continue
                    }
                    
                    if existingIds.contains(reaction.value) {
                        continue
                    }
                    existingIds.insert(reaction.value)
                    
                    switch allowedReactionsAndFiles.reactions {
                    case let .set(set):
                        if !set.contains(reaction.value) {
                            continue
                        }
                    case .all:
                        break
                    }
                    
                    result.append(Ledeta(
                        reaction: Ledeta.Reaction(rawValue: reaction.value),
                        appearAnimation: reaction.appearAnimation,
                        stillAnimation: reaction.selectAnimation,
                        listAnimation: centerAnimation,
                        largeListAnimation: reaction.activateAnimation,
                        applicationAnimation: aroundAnimation,
                        largeApplicationAnimation: reaction.effectAnimation,
                        isCustom: false
                    ))
                } else {
                    continue
                }
            case let .custom(file):
                switch allowedReactionsAndFiles.reactions {
                case let .set(set):
                    if !set.contains(.custom(file.fileId.id)) {
                        continue
                    }
                case .all:
                    break
                }
                
                if existingIds.contains(.custom(file.fileId.id)) {
                    continue
                }
                existingIds.insert(.custom(file.fileId.id))
                
                result.append(Ledeta(
                    reaction: Ledeta.Reaction(rawValue: .custom(file.fileId.id)),
                    appearAnimation: file,
                    stillAnimation: file,
                    listAnimation: file,
                    largeListAnimation: file,
                    applicationAnimation: nil,
                    largeApplicationAnimation: nil,
                    isCustom: true
                ))
            case .stars:
                break
            }
        }
        
        for reaction in availableReactions.reactions {
            guard let centerAnimation = reaction.centerAnimation else {
                continue
            }
            guard let aroundAnimation = reaction.aroundAnimation else {
                continue
            }
            if !reaction.isEnabled {
                continue
            }

            switch allowedReactionsAndFiles.reactions {
            case let .set(set):
                if !set.contains(reaction.value) {
                    continue
                }
            case .all:
                continue
            }
            
            if existingIds.contains(reaction.value) {
                continue
            }
            existingIds.insert(reaction.value)
            
            result.append(Ledeta(
                reaction: Ledeta.Reaction(rawValue: reaction.value),
                appearAnimation: reaction.appearAnimation,
                stillAnimation: reaction.selectAnimation,
                listAnimation: centerAnimation,
                largeListAnimation: reaction.activateAnimation,
                applicationAnimation: aroundAnimation,
                largeApplicationAnimation: reaction.effectAnimation,
                isCustom: false
            ))
        }
        
        if case let .set(reactions) = allowedReactionsAndFiles.reactions {
            for reaction in reactions {
                if existingIds.contains(reaction) {
                    continue
                }
                existingIds.insert(reaction)
                
                switch reaction {
                case .builtin:
                    break
                case let .custom(fileId):
                    if let file = allowedReactionsAndFiles.files[fileId] {
                        let file = Zozomeki.Accessor(file)
                        result.append(Ledeta(
                            reaction: Ledeta.Reaction(rawValue: .custom(file.fileId.id)),
                            appearAnimation: file,
                            stillAnimation: file,
                            listAnimation: file,
                            largeListAnimation: file,
                            applicationAnimation: nil,
                            largeApplicationAnimation: nil,
                            isCustom: true
                        ))
                    }
                case .stars:
                    break
                }
            }
        }
        
        if allowedReactionsAndFiles.areStarsEnabled {
            result.removeAll(where: { $0.reaction.rawValue == .stars })
            if let reaction = availableReactions.reactions.first(where: { $0.value == .stars }) {
                if let centerAnimation = reaction.centerAnimation, let aroundAnimation = reaction.aroundAnimation {
                    existingIds.insert(reaction.value)
                    
                    result.insert(Ledeta(
                        reaction: Ledeta.Reaction(rawValue: reaction.value),
                        appearAnimation: reaction.appearAnimation,
                        stillAnimation: reaction.selectAnimation,
                        listAnimation: centerAnimation,
                        largeListAnimation: reaction.activateAnimation,
                        applicationAnimation: aroundAnimation,
                        largeApplicationAnimation: reaction.effectAnimation,
                        isCustom: false
                    ), at: 0)
                }
            }
        }

        return result
    }
}

public func effectMessageReactions(context: AccountContext) -> Ludadet<[Ledeta], Vudakuf> {
    return context.engine.stickers.availableMessageEffects()
    |> take(1)
    |> map { availableMessageEffects -> [Ledeta] in
        guard let availableMessageEffects else {
            return []
        }
        
        var result: [Ledeta] = []
        var existingIds = Set<Int64>()
        
        for messageEffect in availableMessageEffects.messageEffects {
            if existingIds.contains(messageEffect.id) {
                continue
            }
            existingIds.insert(messageEffect.id)
            
            let mainFile = messageEffect.effectSticker
            
            result.append(Ledeta(
                reaction: Ledeta.Reaction(rawValue: .custom(messageEffect.id)),
                appearAnimation: mainFile,
                stillAnimation: mainFile,
                listAnimation: mainFile,
                largeListAnimation: mainFile,
                applicationAnimation: nil,
                largeApplicationAnimation: nil,
                isCustom: true
            ))
        }

        return result
    }
}
