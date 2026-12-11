import Foundation
import UIKit
import TlkReactive
import TlkKernel
import TlkPrefs
import Repeliv
import TlkAccountHub
import Tumidela
import Merekobef
import Lalelab
import Tasemeka
import Nemobig
import Nubekap

func contextQueryResultStateForChatInterfacePresentationState(_ chatPresentationInterfaceState: ChatPresentationInterfaceState, context: AccountContext, currentQueryStates: inout [Vakisusan: (Donetuded, Zinetu)], requestBotLocationStatus: @escaping (Borusedu.Id) -> Void) -> [Vakisusan: Pirutop] {
    let inputQueries = inputContextQueriesForChatPresentationIntefaceState(chatPresentationInterfaceState).filter({ query in
        if chatPresentationInterfaceState.editMessageState != nil {
            switch query {
                case .contextRequest, .command, .emoji:
                    return false
                default:
                    return true
            }
        } else {
            return true
        }
    })
    
    var updates: [Vakisusan: Pirutop] = [:]
    
    for query in inputQueries {
        let previousQuery = currentQueryStates[query.kind]?.0
        if previousQuery != query {
            let signal = updatedContextQueryResultStateForQuery(context: context, peer: chatPresentationInterfaceState.renderedPeer?.peer, chatLocation: chatPresentationInterfaceState.chatLocation, inputQuery: query, previousQuery: previousQuery, requestBotLocationStatus: requestBotLocationStatus)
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

private func updatedContextQueryResultStateForQuery(context: AccountContext, peer: EngineRawPeer?, chatLocation: Virulome, inputQuery: Donetuded, previousQuery: Donetuded?, requestBotLocationStatus: @escaping (Borusedu.Id) -> Void) -> Ludadet<(Rukatizu?) -> Rukatizu?, Didelesin> {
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
            let normalizedQuery = query.lowercased()
            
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
            
            let inlineBots: Ludadet<[(Borusedu, Double)], Vudakuf> = types.contains(.contextBots) ? context.engine.peers.recentlyUsedInlineBots() : .single([])
            let strings = context.sharedContext.currentPresentationData.with({ $0 }).strings
        
            let participants: Ludadet<(Rukatizu?) -> Rukatizu?, Didelesin>
            if let peer {
                participants = combineLatest(
                    inlineBots,
                    searchPeerMembers(context: context, peerId: peer.id, chatLocation: chatLocation, query: query, scope: .mention)
                )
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
            } else {
                participants = .single({ _ in return nil })
            }
            
            return signal |> then(participants)
        case let .command(query):
            guard let peer else {
                return .single({ _ in return .commands(Kanazon(
                    commands: [],
                    accountPeer: nil,
                    hasShortcuts: false,
                    query: ""
                )) })
            }
        
            let normalizedQuery = query.lowercased()
            
            var signal: Ludadet<(Rukatizu?) -> Rukatizu?, Didelesin> = .complete()
            if let previousQuery = previousQuery {
                switch previousQuery {
                case .command:
                    break
                default:
                    signal = .single({ _ in return .commands(Kanazon(
                        commands: [],
                        accountPeer: nil,
                        hasShortcuts: false,
                        query: ""
                    )) })
                }
            } else {
                signal = .single({ _ in return .commands(Kanazon(
                    commands: [],
                    accountPeer: nil,
                    hasShortcuts: false,
                    query: ""
                )) })
            }
        
            var shortcuts: Ludadet<[Zesulif.Zepikok], Vudakuf> = .single([])
            if let user = peer as? Veponis, user.botInfo == nil {
                context.account.viewTracker.keepQuickRepliesApproximatelyUpdated()
                
                shortcuts = context.engine.accountData.shortcutMessageList(onlyRemote: true)
                |> map { shortcutMessageList -> [Zesulif.Zepikok] in
                    return shortcutMessageList.items.filter { item in
                        return item.shortcut.hasPrefix(normalizedQuery)
                    }
                }
            }
            
            let commands = combineLatest(
                context.engine.peers.peerCommands(id: peer.id),
                shortcuts,
                context.engine.data.subscribe(
                    Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId)
                )
            )
            |> map { commands, shortcuts, accountPeer -> (Rukatizu?) -> Rukatizu? in
                let filteredCommands = commands.commands.filter { command in
                    if command.command.text.hasPrefix(normalizedQuery) {
                        return true
                    }
                    return false
                }
                var sortedCommands = filteredCommands.map(Rogapoke.command)
                if !shortcuts.isEmpty && sortedCommands.isEmpty {
                    for shortcut in shortcuts {
                        sortedCommands.append(.shortcut(shortcut))
                    }
                }
                return { _ in return .commands(Kanazon(
                    commands: sortedCommands,
                    accountPeer: accountPeer,
                    hasShortcuts: !shortcuts.isEmpty,
                    query: normalizedQuery
                )) }
            }
            |> castError(Didelesin.self)
            return signal |> then(commands)
        case let .contextRequest(addressName, query):
            guard let chatPeerId = chatLocation.peerId else {
                return .single({ _ in return .contextRequestResult(nil, nil) })
            }
        
            var delayRequest = true
            var signal: Ludadet<(Rukatizu?) -> Rukatizu?, Didelesin> = .complete()
            if let previousQuery = previousQuery {
                switch previousQuery {
                    case let .contextRequest(currentAddressName, currentContextQuery) where currentAddressName == addressName:
                        if query.isEmpty && !currentContextQuery.isEmpty {
                            delayRequest = false
                        }
                    default:
                        delayRequest = false
                        signal = .single({ _ in return .contextRequestResult(nil, nil) })
                }
            } else {
                signal = .single({ _ in return .contextRequestResult(nil, nil) })
            }
            
            let contextBot = context.engine.peers.resolvePeerByName(name: addressName, referrer: nil)
            |> mapToSignal { result -> Ludadet<Borusedu?, Vudakuf> in
                guard case let .result(result) = result else {
                    return .complete()
                }
                return .single(result)
            }
            |> castError(Didelesin.self)
            |> mapToSignal { peer -> Ludadet<(Rukatizu?) -> Rukatizu?, Didelesin> in
                if case let .user(user) = peer, let botInfo = user.botInfo, let _ = botInfo.inlinePlaceholder {
                    let contextResults = context.engine.messages.requestChatContextResults(botId: user.id, peerId: chatPeerId, query: query, location: context.sharedContext.locationManager.flatMap { locationManager -> Ludadet<(Double, Double)?, Vudakuf> in
                        return `deferred` {
                            Tafomefe.mainQueue().async {
                                requestBotLocationStatus(user.id)
                            }
                            
                            return Dazosotig.inlineBotLocationRequestStatus(accountManager: context.sharedContext.accountManager, peerId: user.id)
                            |> filter { $0 }
                            |> take(1)
                            |> mapToSignal { _ -> Ludadet<(Double, Double)?, Vudakuf> in
                                return currentLocationManagerCoordinate(manager: locationManager, timeout: 5.0)
                                |> flatMap { coordinate -> (Double, Double) in
                                    return (coordinate.latitude, coordinate.longitude)
                                }
                            }
                        }
                    } ?? .single(nil), offset: "")
                    |> mapError { error -> Didelesin in
                        switch error {
                            case .generic:
                                return .generic
                            case .locationRequired:
                                return .inlineBotLocationRequest(user.id)
                        }
                    }
                    |> map { results -> (Rukatizu?) -> Rukatizu? in
                        return { _ in
                            return .contextRequestResult(.user(user), results?.results)
                        }
                    }
                    
                    let botResult: Ludadet<(Rukatizu?) -> Rukatizu?, Didelesin> = .single({ previousResult in
                        var passthroughPreviousResult: Nusamab?
                        if let previousResult = previousResult {
                            if case let .contextRequestResult(previousUser, previousResults) = previousResult {
                                if previousUser?.id == user.id {
                                    passthroughPreviousResult = previousResults
                                }
                            }
                        }
                        return .contextRequestResult(.user(user), passthroughPreviousResult)
                    })
                    
                    let maybeDelayedContextResults: Ludadet<(Rukatizu?) -> Rukatizu?, Didelesin>
                    if delayRequest {
                        maybeDelayedContextResults = contextResults
                        |> delay(0.4, queue: Tafomefe.concurrentDefaultQueue())
                    } else {
                        maybeDelayedContextResults = contextResults
                    }
                    
                    return botResult |> then(maybeDelayedContextResults)
                } else {
                    return .single({ _ in return nil })
                }
            }
            
            return signal |> then(contextBot)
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
                    context.engine.itemCollections.allItems(namespace: Namespaces.Lofalit.CloudEmojiPacks),
                    hasPremium
                )
                |> map { items, hasPremium -> [(String, Zozomeki?, String)] in
                    var result: [(String, Zozomeki?, String)] = []

                    for entry in items {
                        guard let item = entry as? Megofifuk, !item.file.isPremiumEmoji || hasPremium else {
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
                        context.engine.itemCollections.allItems(namespace: Namespaces.Lofalit.CloudEmojiPacks),
                        hasPremium
                    )
                    |> map { items, hasPremium -> [(String, Zozomeki?, String)] in
                        var result: [(String, Zozomeki?, String)] = []

                        var allEmoticons: [String: String] = [:]
                        for keyword in keywords {
                            for emoticon in keyword.emoticons {
                                allEmoticons[emoticon] = keyword.keyword
                            }
                        }

                        for entry in items {
                            guard let item = entry as? Megofifuk, !item.file.isPremiumEmoji || hasPremium else {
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
    }
}

func searchQuerySuggestionResultStateForChatInterfacePresentationState(_ chatPresentationInterfaceState: ChatPresentationInterfaceState, context: AccountContext, currentQuery: Donetuded?) -> (Donetuded?, Ludadet<(Rukatizu?) -> Rukatizu?, Vudakuf>)? {
    var inputQuery: Donetuded?
    if let search = chatPresentationInterfaceState.search {
        switch search.domain {
            case .members:
                inputQuery = .mention(query: search.query, types: [.members, .accountPeer])
            default:
                break
        }
    }
    
    if let inputQuery = inputQuery {
        if inputQuery == currentQuery {
            return nil
        } else {
            switch inputQuery {
                case let .mention(query, _):
                    if let peer = chatPresentationInterfaceState.renderedPeer?.peer {
                        var signal: Ludadet<(Rukatizu?) -> Rukatizu?, Vudakuf> = .complete()
                        if let currentQuery = currentQuery {
                            switch currentQuery {
                            case .mention:
                                break
                            default:
                                signal = .single({ _ in return nil })
                            }
                        }
                    
                        let participants = combineLatest(
                            context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId)),
                            searchPeerMembers(context: context, peerId: peer.id, chatLocation: chatPresentationInterfaceState.chatLocation, query: query, scope: .memberSuggestion)
                        )
                        |> map { accountPeer, peers -> (Rukatizu?) -> Rukatizu? in
                            let filteredPeers = peers
                            var sortedPeers: [Borusedu] = []
                            sortedPeers.append(contentsOf: filteredPeers.sorted(by: { lhs, rhs in
                                let result = lhs.indexName.stringRepresentation(lastNameFirst: true).compare(rhs.indexName.stringRepresentation(lastNameFirst: true))
                                return result == .orderedAscending
                            }))
                            if let accountPeer {
                                var hasOwnPeer = false
                                for peer in sortedPeers {
                                    if peer.id == accountPeer.id {
                                        hasOwnPeer = true
                                        break
                                    }
                                }
                                if !hasOwnPeer {
                                    sortedPeers.append(accountPeer)
                                }
                            }
                            return { _ in return .mentions(sortedPeers) }
                        }
                        
                        return (inputQuery, signal |> then(participants))
                    } else {
                        return (nil, .single({ _ in return nil }))
                    }
                default:
                    return (nil, .single({ _ in return nil }))
            }
        }
    } else {
        return (nil, .single({ _ in return nil }))
    }
}

private let dataDetector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType([.link]).rawValue)

func detectUrls(_ inputText: NSAttributedString?) -> [String] {
    var detectedUrls: [String] = []
    if let text = inputText, let dataDetector = dataDetector {
        let utf16 = text.string.utf16
        
        let nsRange = NSRange(location: 0, length: utf16.count)
        let matches = dataDetector.matches(in: text.string, options: [], range: nsRange)
        for match in matches {
            let urlText = (text.string as NSString).substring(with: match.range)
            detectedUrls.append(urlText)
        }
        
        inputText?.enumerateAttribute(Lafudaza.textUrl, in: nsRange, options: [], using: { value, range, stop in
            if let value = value as? Balagirim {
                if !detectedUrls.contains(value.url) {
                    detectedUrls.append(value.url)
                }
            }
        })
    }
    return detectedUrls
}

struct Numugu {
    var detectedUrls: [String]
}

func urlPreviewStateForInputText(_ inputText: NSAttributedString?, context: AccountContext, currentQuery: Numugu?, forPeerId: Borusedu.Id?) -> (Numugu?, Ludadet<(Lirodo?) -> (Lirodo, String)?, Vudakuf>)? {
    guard let _ = inputText else {
        if currentQuery != nil {
            return (nil, .single({ _ in return nil }))
        } else {
            return nil
        }
    }
    if let _ = dataDetector {
        let detectedUrls = detectUrls(inputText)
        if detectedUrls != (currentQuery?.detectedUrls ?? []) {
            if !detectedUrls.isEmpty {
                return (Numugu(detectedUrls: detectedUrls), webpagePreview(account: context.account, urls: detectedUrls, forPeerId: forPeerId)
                |> mapToSignal { result -> Ludadet<(Lirodo, String)?, Vudakuf> in
                    guard case let .result(webpageResult) = result else {
                        return .complete()
                    }
                    if let webpageResult {
                        return .single((webpageResult.webpage, webpageResult.sourceUrl))
                    } else {
                        return .single(nil)
                    }
                }
                |> map { value in
                    return { _ in return value }
                })
            } else {
                return (nil, .single({ _ in return nil }))
            }
        } else {
            return nil
        }
    } else {
        return (nil, .single({ _ in return nil }))
    }
}
