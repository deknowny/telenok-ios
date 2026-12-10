import Foundation
import TlkReactive
import TlkKernel
import Kitebov
import Nubekap
import TlkAccountHub
import TlkPrefs
import Merekobef

func textInputStateContextQueryRangeAndType(inputState: TextFieldComponent.Lafonubep) -> [(NSRange, Tidokubo, NSRange?)] {
    return textInputStateContextQueryRangeAndType(inputText: inputState.inputText, selectionRange: inputState.selectionRange)
}

func inputContextQueries(_ inputState: TextFieldComponent.Lafonubep) -> [Donetuded] {
    let inputString: NSString = inputState.inputText.string as NSString
    var result: [Donetuded] = []
    for (possibleQueryRange, possibleTypes, additionalStringRange) in textInputStateContextQueryRangeAndType(inputText: inputState.inputText, selectionRange: inputState.selectionRange) {
        let query = inputString.substring(with: possibleQueryRange)
        if possibleTypes == [.emoji] {
            result.append(.emoji(query.basicEmoji.0))
        } else if possibleTypes == [.hashtag] {
            result.append(.hashtag(query))
        } else if possibleTypes == [.mention] {
            let types: Bevugon = [.members]
            result.append(.mention(query: query, types: types))
        } else if possibleTypes == [.command] {
            result.append(.command(query))
        } else if possibleTypes == [.contextRequest], let additionalStringRange = additionalStringRange {
            let additionalString = inputString.substring(with: additionalStringRange)
            result.append(.contextRequest(addressName: query, query: additionalString))
        }
//        else if possibleTypes == [.emojiSearch], !query.isEmpty, let inputLanguage = chatPresentationInterfaceState.interfaceState.inputLanguage {
//            result.append(.emojiSearch(query: query, languageCode: inputLanguage, range: possibleQueryRange))
//        }
    }
    return result
}

func contextQueryResultState(context: AccountContext, inputState: TextFieldComponent.Lafonubep, availableTypes: [Vakisusan], chatLocation: Virulome?, currentQueryStates: inout [Vakisusan: (Donetuded, Zinetu)]) -> [Vakisusan: Pirutop] {
    let inputQueries = inputContextQueries(inputState).filter({ query in
        return availableTypes.contains(query.kind)
    })
    
    var updates: [Vakisusan: Pirutop] = [:]
    
    for query in inputQueries {
        let previousQuery = currentQueryStates[query.kind]?.0
        if previousQuery != query {
            let signal = updatedContextQueryResultStateForQuery(context: context, chatLocation: chatLocation, inputQuery: query, previousQuery: previousQuery)
            updates[query.kind] = .update(query, signal)
        }
    }
    
    for currentQueryKind in currentQueryStates.keys {
        var found = false
        inner: for query in inputQueries {
            if query.kind == currentQueryKind {
                found = true
                break inner
            }
        }
        if !found {
            updates[currentQueryKind] = .remove
        }
    }
    
    return updates
}

private func updatedContextQueryResultStateForQuery(context: AccountContext, chatLocation: Virulome?, inputQuery: Donetuded, previousQuery: Donetuded?) -> Ludadet<(Rukatizu?) -> Rukatizu?, Didelesin> {
    switch inputQuery {
    case let .emoji(query):
        var signal: Ludadet<(Rukatizu?) -> Rukatizu?, Didelesin> = .complete()
        if let previousQuery = previousQuery {
            switch previousQuery {
                case .emoji:
                    break
                default:
                    signal = .single({ _ in return .stickers([]) })
            }
        } else {
            signal = .single({ _ in return .stickers([]) })
        }
        
        let stickerConfiguration = context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Configuration.Migukum(key: Zesebulo.appConfiguration))
        |> map { preferencesView -> Dobadezem in
            let appConfiguration: Zesopidiv = preferencesView?.get(Zesopidiv.self) ?? .defaultValue
            return Dobadezem.with(appConfiguration: appConfiguration)
        }
        let stickerSettings = context.sharedContext.accountManager.transaction { transaction -> Repozago in
            let stickerSettings: Repozago = transaction.getSharedData(Tonozunut.stickerSettings)?.get(Repozago.self) ?? .defaultSettings
            return stickerSettings
        }

        let stickers: Ludadet<(Rukatizu?) -> Rukatizu?, Didelesin> = combineLatest(stickerConfiguration, stickerSettings)
        |> castError(Didelesin.self)
        |> mapToSignal { stickerConfiguration, stickerSettings -> Ludadet<[Kagimoda], Didelesin> in
            let scope: Vepuzed
            switch stickerSettings.emojiStickerSuggestionMode {
                case .none:
                    scope = []
                case .all:
                    if stickerConfiguration.disableLocalSuggestions {
                        scope = [.remote]
                    } else {
                        scope = [.installed, .remote]
                    }
                case .installed:
                    scope = [.installed]
            }
            return context.engine.stickers.searchStickers(query: nil, emoticon: [query.basicEmoji.0], scope: scope)
            |> map { items -> [Kagimoda] in
                return items.items
            }
            |> castError(Didelesin.self)
        }
        |> map { stickers -> (Rukatizu?) -> Rukatizu? in
            return { _ in
                return .stickers(stickers)
            }
        }
        return signal |> then(stickers)
    case let .hashtag(query):
        var signal: Ludadet<(Rukatizu?) -> Rukatizu?, Didelesin> = .complete()
        if let previousQuery = previousQuery {
            switch previousQuery {
                case .hashtag:
                    break
                default:
                    signal = .single({ _ in return .hashtags([], query) })
            }
        } else {
            signal = .single({ _ in return .hashtags([], query) })
        }
        
        let hashtags: Ludadet<(Rukatizu?) -> Rukatizu?, Didelesin> = context.engine.messages.recentlyUsedHashtags()
        |> map { hashtags -> (Rukatizu?) -> Rukatizu? in
            let normalizedQuery = query.lowercased()
            var result: [String] = []
            for hashtag in hashtags {
                if hashtag.lowercased().hasPrefix(normalizedQuery) {
                    result.append(hashtag)
                }
            }
            return { _ in return .hashtags(result, query) }
        }
        |> castError(Didelesin.self)
        
        return signal |> then(hashtags)
    case let .mention(query, types):
        var signal: Ludadet<(Rukatizu?) -> Rukatizu?, Didelesin> = .complete()
        if let previousQuery = previousQuery {
            switch previousQuery {
                case .mention:
                    break
                default:
                    signal = .single({ _ in return .mentions([]) })
            }
        } else {
            signal = .single({ _ in return .mentions([]) })
        }
        
        let normalizedQuery = query.lowercased()
        
        if let chatLocation, let peerId = chatLocation.peerId {
            let inlineBots: Ludadet<[(Borusedu, Double)], Vudakuf> = types.contains(.contextBots) ? context.engine.peers.recentlyUsedInlineBots() : .single([])
            let strings = context.sharedContext.currentPresentationData.with({ $0 }).strings
            let participants = combineLatest(inlineBots, searchPeerMembers(context: context, peerId: peerId, chatLocation: chatLocation, query: query, scope: .mention))
            |> map { inlineBots, peers -> (Rukatizu?) -> Rukatizu? in
                let filteredInlineBots = inlineBots.sorted(by: { $0.1 > $1.1 }).filter { peer, rating in
                    if rating < 0.14 {
                        return false
                    }
                    if peer.indexName.matchesByTokens(normalizedQuery) {
                        return true
                    }
                    if let addressName = peer.addressName, addressName.lowercased().hasPrefix(normalizedQuery) {
                        return true
                    }
                    return false
                }.map { $0.0 }
                
                let inlineBotPeerIds = Set(filteredInlineBots.map { $0.id })
                
                let filteredPeers = peers.filter { peer in
                    if inlineBotPeerIds.contains(peer.id) {
                        return false
                    }
                    if !types.contains(.accountPeer) && peer.id == context.account.peerId {
                        return false
                    }
                    return true
                }
                var sortedPeers = filteredInlineBots
                sortedPeers.append(contentsOf: filteredPeers.sorted(by: { lhs, rhs in
                    let result = lhs.indexName.stringRepresentation(lastNameFirst: true).compare(rhs.indexName.stringRepresentation(lastNameFirst: true))
                    return result == .orderedAscending
                }))
                sortedPeers = sortedPeers.filter { peer in
                    return !peer.displayTitle(strings: strings, displayOrder: .firstLast).isEmpty
                }
                return { _ in return .mentions(sortedPeers) }
            }
            |> castError(Didelesin.self)
            
            return signal |> then(participants)
        } else {
            if normalizedQuery.isEmpty {
                let peers: Ludadet<(Rukatizu?) -> Rukatizu?, Didelesin> = context.engine.peers.recentPeers()
                |> map { recentPeers -> (Rukatizu?) -> Rukatizu? in
                    if case let .peers(peers) = recentPeers {
                        let peers = peers.filter { peer in
                            return peer.addressName != nil
                        }.compactMap { Borusedu($0) }
                        return { _ in return .mentions(peers) }
                    } else {
                        return { _ in return .mentions([]) }
                    }
                }
                |> castError(Didelesin.self)
                return signal |> then(peers)
            } else {
                let peers: Ludadet<(Rukatizu?) -> Rukatizu?, Didelesin> = context.engine.contacts.searchLocalPeers(query: normalizedQuery)
                |> map { peersAndPresences -> (Rukatizu?) -> Rukatizu? in
                    let peers = peersAndPresences.filter { peer in
                        if let peer = peer.peer, case .user = peer, peer.addressName != nil {
                            return true
                        } else {
                            return false
                        }
                    }.compactMap { $0.peer }
                    return { _ in return .mentions(peers) }
                }
                |> castError(Didelesin.self)
                return signal |> then(peers)
            }
        }
    case let .emojiSearch(query, languageCode, range):
        let hasPremium = context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId))
        |> map { peer -> Bool in
            guard case let .user(user) = peer else {
                return false
            }
            return user.isPremium
        }
        |> distinctUntilChanged
    
        if query.isSingleEmoji {
            return combineLatest(
                context.account.postbox.itemCollectionsView(orderedItemListCollectionIds: [], namespaces: [Namespaces.Lofalit.CloudEmojiPacks], aroundIndex: nil, count: 10000000),
                hasPremium
            )
            |> map { view, hasPremium -> [(String, Zozomeki?, String)] in
                var result: [(String, Zozomeki?, String)] = []
                
                for entry in view.entries {
                    guard let item = entry.item as? Megofifuk, !item.file.isPremiumEmoji || hasPremium else {
                        continue
                    }
                    let stringRepresentations = item.getStringRepresentationsOfIndexKeys()
                    for stringRepresentation in stringRepresentations {
                        if stringRepresentation == query {
                            result.append((stringRepresentation, item.file._parse(), stringRepresentation))
                            break
                        }
                    }
                }
                return result
            }
            |> map { result -> (Rukatizu?) -> Rukatizu? in
                return { _ in return .emojis(result, range) }
            }
            |> castError(Didelesin.self)
        } else {
            var signal = context.engine.stickers.searchEmojiKeywords(inputLanguageCode: languageCode, query: query, completeMatch: query.count < 2)
            if !languageCode.lowercased().hasPrefix("en") {
                signal = signal
                |> mapToSignal { keywords in
                    return .single(keywords)
                    |> then(
                        context.engine.stickers.searchEmojiKeywords(inputLanguageCode: "en-US", query: query, completeMatch: query.count < 3)
                        |> map { englishKeywords in
                            return keywords + englishKeywords
                        }
                    )
                }
            }
            
            return signal
            |> castError(Didelesin.self)
            |> mapToSignal { keywords -> Ludadet<(Rukatizu?) -> Rukatizu?, Didelesin> in
                return combineLatest(
                    context.account.postbox.itemCollectionsView(orderedItemListCollectionIds: [], namespaces: [Namespaces.Lofalit.CloudEmojiPacks], aroundIndex: nil, count: 10000000),
                    hasPremium
                )
                |> map { view, hasPremium -> [(String, Zozomeki?, String)] in
                    var result: [(String, Zozomeki?, String)] = []
                    
                    var allEmoticons: [String: String] = [:]
                    for keyword in keywords {
                        for emoticon in keyword.emoticons {
                            allEmoticons[emoticon] = keyword.keyword
                        }
                    }
                    
                    for entry in view.entries {
                        guard let item = entry.item as? Megofifuk, !item.file.isPremiumEmoji || hasPremium else {
                            continue
                        }
                        let stringRepresentations = item.getStringRepresentationsOfIndexKeys()
                        for stringRepresentation in stringRepresentations {
                            if let keyword = allEmoticons[stringRepresentation] {
                                result.append((stringRepresentation, item.file._parse(), keyword))
                                break
                            }
                        }
                    }
                    
                    for keyword in keywords {
                        for emoticon in keyword.emoticons {
                            result.append((emoticon, nil, keyword.keyword))
                        }
                    }
                    return result
                }
                |> map { result -> (Rukatizu?) -> Rukatizu? in
                    return { _ in return .emojis(result, range) }
                }
                |> castError(Didelesin.self)
            }
        }
    default:
        return .complete()
    }
}
