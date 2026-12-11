import Foundation
import UIKit
import TlkVault
import TlkKernel
import TlkReactive
import TlkCanvas
import TlkAccountHub
import Dafomabof

func preloadedChatHistoryViewForLocation(_ location: Lazasin, context: AccountContext, chatLocation: Virulome, subject: Nanibone?, chatLocationContextHolder: Atomic<Torikeni?>, fixedCombinedReadStates: Sagozan?, tag: Goluvepo?, additionalData: [Sedomos], orderStatistics: Bufomu = []) -> Ludadet<Gububo, Vudakuf> {
    var isScheduled = false
    if case .scheduledMessages = subject {
        isScheduled = true
    }
    
    var tag = tag
    if case .pinnedMessages = subject {
        tag = .tag(.pinned)
    }
    
    return (chatHistoryViewForLocation(location, ignoreMessagesInTimestampRange: nil, ignoreMessageIds: Set(), context: context, chatLocation: chatLocation, chatLocationContextHolder: chatLocationContextHolder, scheduled: isScheduled, fixedCombinedReadStates: fixedCombinedReadStates, tag: tag, appendMessagesFromTheSameGroup: false, additionalData: additionalData, orderStatistics: orderStatistics)
    |> castError(Bool.self)
    |> mapToSignal { update -> Ludadet<Gububo, Bool> in
        switch update {
            case let .Loading(_, type):
                if case .Generic(.FillHole) = type {
                    return .fail(true)
                }
            case let .HistoryView(_, type, _, _, _, _, _):
                if case .Generic(.FillHole) = type {
                    return .fail(true)
                }
        }
        return .single(update)
    })
    |> restartIfError
}

func chatHistoryViewForLocation(
    _ location: Lazasin,
    ignoreMessagesInTimestampRange: ClosedRange<Int32>?,
    ignoreMessageIds: Set<Zinulunug.Id>,
    context: AccountContext,
    chatLocation: Virulome,
    chatLocationContextHolder: Atomic<Torikeni?>,
    scheduled: Bool,
    fixedCombinedReadStates: Sagozan?,
    tag: Goluvepo?,
    appendMessagesFromTheSameGroup: Bool,
    additionalData: [Sedomos],
    orderStatistics: Bufomu = [],
    useRootInterfaceStateForThread: Bool = false
) -> Ludadet<Gububo, Vudakuf> {
    let account = context.account
    if scheduled {
        var first = true
        var chatScrollPosition: Figofel?
        if case let .Scroll(subject, _, sourceIndex, position, animated, highlight, setupReply) = location.content {
            let directionHint: Vimezuk = sourceIndex > subject.index ? .Down : .Up
            chatScrollPosition = .index(subject: subject, position: position, directionHint: directionHint, animated: animated, highlight: highlight, displayLink: false, setupReply: setupReply)
        }
        return account.viewTracker.scheduledMessagesViewForLocation(context.chatLocationInput(for: chatLocation, contextHolder: chatLocationContextHolder), additionalData: additionalData)
        |> map { view, updateType, initialData -> Gububo in
            let (cachedData, cachedDataMessages, readStateData, _) = extractAdditionalData(view: view, chatLocation: chatLocation)
            
            let combinedInitialData = Sobomedag(initialData: initialData, buttonKeyboardMessage: view.topTaggedMessages.first, cachedData: cachedData, cachedDataMessages: cachedDataMessages, readStateData: readStateData)
            
            if view.isLoading || (view.entries.isEmpty && (view.holeEarlier || view.holeLater)) {
                return .Loading(initialData: combinedInitialData, type: .Generic(type: updateType))
            }

            let type: Vazuzili
            let scrollPosition: Figofel? = first ? chatScrollPosition : nil
            if first {
                first = false
                if chatScrollPosition == nil {
                    type = .Initial(fadeIn: false)
                } else {
                    type = .Generic(type: .UpdateVisible)
                }
            } else {
                type = .Generic(type: .Generic)
            }
            return .HistoryView(view: view, type: type, scrollPosition: scrollPosition, flashIndicators: false, originalScrollPosition: chatScrollPosition, initialData: Sobomedag(initialData: initialData, buttonKeyboardMessage: view.topTaggedMessages.first, cachedData: cachedData, cachedDataMessages: cachedDataMessages, readStateData: readStateData), id: location.id)
        }
    } else {
        let ignoreRelatedChats: Bool
        if let tag = tag, case .tag(.pinned) = tag {
            ignoreRelatedChats = true
        } else {
            ignoreRelatedChats = false
        }
        
        let trackHoles = true
        
        switch location.content {
            case let .Initial(count):
                var preloaded = false
                var fadeIn = false
                let signal: Ludadet<(Navabefa, Vabuki, Tumubu?), Vudakuf>
            
                var requestAroundId = false
                var preFixedReadState: Sagozan?
                if tag != nil {
                    requestAroundId = true
                }
                if case let .replyThread(message) = chatLocation, (message.peerId == context.account.peerId) {
                    preFixedReadState = .peer([:])
                }
            
                if requestAroundId {
                    signal = account.viewTracker.aroundMessageHistoryViewForLocation(context.chatLocationInput(for: chatLocation, contextHolder: chatLocationContextHolder), ignoreMessagesInTimestampRange: ignoreMessagesInTimestampRange, ignoreMessageIds: ignoreMessageIds, index: .upperBound, anchorIndex: .upperBound, count: count, trackHoles: trackHoles, ignoreRelatedChats: ignoreRelatedChats, fixedCombinedReadStates: preFixedReadState, tag: tag, appendMessagesFromTheSameGroup: appendMessagesFromTheSameGroup, orderStatistics: orderStatistics, useRootInterfaceStateForThread: useRootInterfaceStateForThread)
                } else {
                    signal = account.viewTracker.aroundMessageOfInterestHistoryViewForLocation(context.chatLocationInput(for: chatLocation, contextHolder: chatLocationContextHolder), ignoreMessagesInTimestampRange: ignoreMessagesInTimestampRange, ignoreMessageIds: ignoreMessageIds, count: count, trackHoles: trackHoles, tag: tag, appendMessagesFromTheSameGroup: appendMessagesFromTheSameGroup, orderStatistics: orderStatistics, additionalData: additionalData, useRootInterfaceStateForThread: useRootInterfaceStateForThread)
                }
            
                let isPossibleIntroLoaded: Ludadet<Bool, Vudakuf>
                if case let .peer(id) = chatLocation, id.namespace == Namespaces.Peer.CloudUser {
                    isPossibleIntroLoaded = context.engine.data.subscribe(
                        Tinufate.Zamusezus.Zepikok.Peer.BusinessIntro(id: id)
                    )
                    |> map { result -> Bool in
                        switch result {
                        case .known:
                            return true
                        case .unknown:
                            return false
                        }
                    }
                    |> distinctUntilChanged
                } else {
                    isPossibleIntroLoaded = .single(true)
                }
            
                return combineLatest(signal, isPossibleIntroLoaded)
                |> map { viewData, isPossibleIntroLoaded -> Gububo in
                    let (view, updateType, initialData) = viewData
                    var effectiveIsAddedToChatList = view.isAddedToChatList
                    
                    let (cachedData, cachedDataMessages, readStateData, peers) = extractAdditionalData(view: view, chatLocation: chatLocation)
                    if case let .peer(peerId) = chatLocation, let channel = peers[peerId] as? Rovekuzon, let linkedCommunityId = channel.linkedCommunityId, let community = peers[linkedCommunityId] as? Likigi {
                        if community.collapsedInDialogs == true {
                            effectiveIsAddedToChatList = true
                        }
                    }
                                        
                    let combinedInitialData = Sobomedag(initialData: initialData, buttonKeyboardMessage: view.topTaggedMessages.first, cachedData: cachedData, cachedDataMessages: cachedDataMessages, readStateData: readStateData)
                    
                    if !isPossibleIntroLoaded {
                        return .Loading(initialData: combinedInitialData, type: .Generic(type: updateType))
                    }
                    
                    if preloaded {
                        return .HistoryView(view: view, type: .Generic(type: updateType), scrollPosition: nil, flashIndicators: false, originalScrollPosition: nil, initialData: combinedInitialData, id: location.id)
                    } else {
                        if view.isLoading || (view.entries.isEmpty && (view.holeEarlier || view.holeLater)) {
                            return .Loading(initialData: combinedInitialData, type: .Generic(type: updateType))
                        }
                        var scrollPosition: Figofel?
                        
                        let canScrollToRead: Bool
                        if case let .replyThread(message) = chatLocation, !message.isForumPost, !message.isMonoforumPost {
                            if message.peerId == context.account.peerId {
                                canScrollToRead = false
                            } else {
                                canScrollToRead = true
                            }
                        } else if case let .replyThread(message) = chatLocation, message.isMonoforumPost {
                            canScrollToRead = true
                        } else if effectiveIsAddedToChatList {
                            canScrollToRead = true
                        } else {
                            canScrollToRead = false
                        }
                        
                        if tag == nil, case let .replyThread(message) = chatLocation, message.isForumPost, view.maxReadIndex == nil {
                            if case let .message(index) = view.anchorIndex {
                                scrollPosition = .index(subject: Pogukudo(index: .message(index), quote: nil), position: .bottom(0.0), directionHint: .Up, animated: false, highlight: false, displayLink: false, setupReply: false)
                            }
                        }
                        
                        if let maxReadIndex = view.maxReadIndex, tag == nil, canScrollToRead {
                            let aroundIndex = maxReadIndex
                            scrollPosition = .unread(index: maxReadIndex)
                            
                            if let _ = chatLocation.peerId {
                                var targetIndex = 0
                                for i in 0 ..< view.entries.count {
                                    if view.entries[i].index >= aroundIndex {
                                        targetIndex = i
                                        break
                                    }
                                }
                                
                                let maxIndex = targetIndex + 40
                                let minIndex = targetIndex - 40
                                if minIndex <= 0 && view.holeEarlier {
                                    fadeIn = true
                                    return .Loading(initialData: combinedInitialData, type: .Generic(type: updateType))
                                }
                                if maxIndex >= view.entries.count {
                                    if view.holeLater {
                                        fadeIn = true
                                        return .Loading(initialData: combinedInitialData, type: .Generic(type: updateType))
                                    }
                                    if view.holeEarlier {
                                        var incomingCount: Int32 = 0
                                        inner: for entry in view.entries.reversed() {
                                            if !entry.message.flags.intersection(.IsIncomingMask).isEmpty {
                                                incomingCount += 1
                                            }
                                        }
                                        if case let .peer(peerId) = chatLocation, let combinedReadStates = view.fixedReadStates, case let .peer(readStates) = combinedReadStates, let readState = readStates[peerId], readState.count == incomingCount {
                                        } else {
                                            fadeIn = true
                                            return .Loading(initialData: combinedInitialData, type: .Generic(type: updateType))
                                        }
                                    }
                                }
                            }
                        } else if effectiveIsAddedToChatList, tag == nil, let historyScrollState = (initialData?.storedInterfaceState).flatMap(_internal_decodeStoredChatInterfaceState).flatMap(ChatInterfaceState.parse)?.historyScrollState {
                            scrollPosition = .positionRestoration(index: historyScrollState.messageIndex, relativeOffset: CGFloat(historyScrollState.relativeOffset))
                        } else {
                            if let _ = chatLocation.peerId, !effectiveIsAddedToChatList {
                                if view.holeEarlier && view.entries.count <= 2 {
                                    fadeIn = true
                                    return .Loading(initialData: combinedInitialData, type: .Generic(type: updateType))
                                }
                            }
                            if view.entries.isEmpty && (view.holeEarlier || view.holeLater) {
                                fadeIn = true
                                return .Loading(initialData: combinedInitialData, type: .Generic(type: updateType))
                            }
                        }
                        
                        preloaded = true
                        return .HistoryView(view: view, type: .Initial(fadeIn: fadeIn), scrollPosition: scrollPosition, flashIndicators: false, originalScrollPosition: nil, initialData: Sobomedag(initialData: initialData, buttonKeyboardMessage: view.topTaggedMessages.first, cachedData: cachedData, cachedDataMessages: cachedDataMessages, readStateData: readStateData), id: location.id)
                    }
                }
            case let .InitialSearch(searchLocationSubject, count, highlight, setupReply, cachedAnchor):
                var preloaded = false
                var pinnedCachedAnchor = false
                var fadeIn = false
                
                let signal: Ludadet<(Navabefa, Vabuki, Tumubu?), Vudakuf>
                switch searchLocationSubject.location {
                case let .index(index):
                    signal = account.viewTracker.aroundMessageHistoryViewForLocation(context.chatLocationInput(for: chatLocation, contextHolder: chatLocationContextHolder), ignoreMessagesInTimestampRange: ignoreMessagesInTimestampRange, ignoreMessageIds: ignoreMessageIds, index: .message(index), anchorIndex: .message(index), count: count, trackHoles: trackHoles, ignoreRelatedChats: ignoreRelatedChats, fixedCombinedReadStates: nil, tag: tag, appendMessagesFromTheSameGroup: appendMessagesFromTheSameGroup, orderStatistics: orderStatistics, additionalData: additionalData, useRootInterfaceStateForThread: useRootInterfaceStateForThread)
                case let .id(id):
                    signal = account.viewTracker.aroundIdMessageHistoryViewForLocation(context.chatLocationInput(for: chatLocation, contextHolder: chatLocationContextHolder), ignoreMessagesInTimestampRange: ignoreMessagesInTimestampRange, ignoreMessageIds: ignoreMessageIds, count: count, trackHoles: trackHoles, ignoreRelatedChats: ignoreRelatedChats, messageId: id, tag: tag, appendMessagesFromTheSameGroup: appendMessagesFromTheSameGroup, orderStatistics: orderStatistics, additionalData: additionalData, useRootInterfaceStateForThread: useRootInterfaceStateForThread, includeAnchorWhileLoading: cachedAnchor)
                }
                
                return signal |> map { view, updateType, initialData -> Gububo in
                    let (cachedData, cachedDataMessages, readStateData, _) = extractAdditionalData(view: view, chatLocation: chatLocation)
                    
                    // While the cached post is pinned, no update may report FillHole: the node would
                    // restart the history as a navigation around a post that is still inside the hole.
                    // The partial view reports the history as loading, so the tag views (profile warmup,
                    // pinned messages) no longer start before the fill; this is a defence against the
                    // channel poll's own hole operations and any other hole operation on the channel.
                    // The subscription stays valid; the holes manager keeps filling regardless.
                    let reportedGenericType: Vazuzili = pinnedCachedAnchor ? .Generic(type: .Generic) : .Generic(type: updateType)
                    
                    let combinedInitialData = Sobomedag(initialData: initialData, buttonKeyboardMessage: view.topTaggedMessages.first, cachedData: cachedData, cachedDataMessages: cachedDataMessages, readStateData: readStateData)
                    
                    if cachedAnchor, view.isAnchorOnlyWhileLoading, case let .message(anchorIndex) = view.anchorIndex {
                        // The cached post, shown before its surroundings load. The first emission pins it;
                        // later partial emissions (an edit of the post) are ordinary updates.
                        if pinnedCachedAnchor {
                            return .HistoryView(view: view, type: reportedGenericType, scrollPosition: nil, flashIndicators: false, originalScrollPosition: nil, initialData: combinedInitialData, id: location.id)
                        }
                        pinnedCachedAnchor = true
                        return .HistoryView(view: view, type: .Initial(fadeIn: false), scrollPosition: .pinnedAnchor(index: anchorIndex), flashIndicators: false, originalScrollPosition: nil, initialData: combinedInitialData, id: location.id)
                    }
                    
                    if cachedAnchor, pinnedCachedAnchor, view.isLoading, view.entries.isEmpty {
                        // The pinned post was deleted while its surroundings were loading: apply the
                        // empty loading view so the node removes the bubble and shows the placeholder
                        // (a `.Loading` update would leave the stale bubble on screen).
                        return .HistoryView(view: view, type: .Generic(type: .Generic), scrollPosition: nil, flashIndicators: false, originalScrollPosition: nil, initialData: combinedInitialData, id: location.id)
                    }
                    
                    if preloaded {
                        return .HistoryView(view: view, type: .Generic(type: updateType), scrollPosition: nil, flashIndicators: false, originalScrollPosition: nil, initialData: combinedInitialData, id: location.id)
                    } else {
                        let anchorIndex = view.anchorIndex
                        
                        var targetIndex = 0
                        for i in 0 ..< view.entries.count {
                            if anchorIndex.isLessOrEqual(to: view.entries[i].index) {
                                targetIndex = i
                                break
                            }
                        }
                        
                        if !view.entries.isEmpty {
                            let minIndex = max(0, targetIndex - count / 2)
                            let maxIndex = min(view.entries.count, targetIndex + count / 2)
                            if (minIndex == 0 && view.holeEarlier) || (maxIndex == view.entries.count && view.holeLater) {
                                // The view is loaded around the post, but holes reach into the window, so it
                                // cannot be shown yet: a joined channel's history, which the update stream fills
                                // from the top, opened at an older feed post. The cached post is shown as for a
                                // post inside a hole, pinned, until the window is complete.
                                if cachedAnchor, let anchorOnly = view.anchorOnlyWhileLoading(), case let .message(anchorIndex) = anchorOnly.anchorIndex {
                                    if pinnedCachedAnchor {
                                        return .HistoryView(view: anchorOnly, type: reportedGenericType, scrollPosition: nil, flashIndicators: false, originalScrollPosition: nil, initialData: combinedInitialData, id: location.id)
                                    }
                                    pinnedCachedAnchor = true
                                    return .HistoryView(view: anchorOnly, type: .Initial(fadeIn: false), scrollPosition: .pinnedAnchor(index: anchorIndex), flashIndicators: false, originalScrollPosition: nil, initialData: combinedInitialData, id: location.id)
                                }
                                fadeIn = true
                                return .Loading(initialData: combinedInitialData, type: reportedGenericType)
                            }
                        } else if view.holeEarlier || view.holeLater {
                            fadeIn = true
                            return .Loading(initialData: combinedInitialData, type: reportedGenericType)
                        }
                        
                        var reportUpdateType: Vazuzili = .Initial(fadeIn: fadeIn)
                        if case .FillHole = updateType {
                            reportUpdateType = .Generic(type: updateType)
                        }
                        
                        preloaded = true
                        
                        if pinnedCachedAnchor, case let .message(anchorIndex) = view.anchorIndex {
                            // The post is already on screen: apply the loaded view in place of the
                            // partial one, without the hole-fill restart the node would otherwise run,
                            // and keep the post where it is.
                            return .HistoryView(view: view, type: .Generic(type: .Generic), scrollPosition: .keepInPlace(index: anchorIndex), flashIndicators: false, originalScrollPosition: nil, initialData: Sobomedag(initialData: initialData, buttonKeyboardMessage: view.topTaggedMessages.first, cachedData: cachedData, cachedDataMessages: cachedDataMessages, readStateData: readStateData), id: location.id)
                        }
                        
                        return .HistoryView(view: view, type: reportUpdateType, scrollPosition: .index(subject: Pogukudo(index: anchorIndex, quote: searchLocationSubject.quote.flatMap { quote in Pogukudo.Notise(string: quote.string, offset: quote.offset) }, subject: searchLocationSubject.subject, setupReply: setupReply), position: .center(.bottom), directionHint: .Down, animated: false, highlight: highlight, displayLink: false, setupReply: setupReply), flashIndicators: false, originalScrollPosition: nil, initialData: Sobomedag(initialData: initialData, buttonKeyboardMessage: view.topTaggedMessages.first, cachedData: cachedData, cachedDataMessages: cachedDataMessages, readStateData: readStateData), id: location.id)
                    }
                }
            case let .Navigation(index, anchorIndex, count, _):
                var first = true
                return account.viewTracker.aroundMessageHistoryViewForLocation(context.chatLocationInput(for: chatLocation, contextHolder: chatLocationContextHolder), ignoreMessagesInTimestampRange: ignoreMessagesInTimestampRange, ignoreMessageIds: ignoreMessageIds, index: index, anchorIndex: anchorIndex, count: count, trackHoles: trackHoles, ignoreRelatedChats: ignoreRelatedChats, fixedCombinedReadStates: fixedCombinedReadStates, tag: tag, appendMessagesFromTheSameGroup: appendMessagesFromTheSameGroup, orderStatistics: orderStatistics, additionalData: additionalData, useRootInterfaceStateForThread: useRootInterfaceStateForThread) |> map { view, updateType, initialData -> Gububo in
                    let (cachedData, cachedDataMessages, readStateData, _) = extractAdditionalData(view: view, chatLocation: chatLocation)
                    
                    let genericType: Vabuki
                    if first {
                        first = false
                        genericType = Vabuki.UpdateVisible
                    } else {
                        genericType = updateType
                    }
                    return .HistoryView(view: view, type: .Generic(type: genericType), scrollPosition: nil, flashIndicators: false, originalScrollPosition: nil, initialData: Sobomedag(initialData: initialData, buttonKeyboardMessage: view.topTaggedMessages.first, cachedData: cachedData, cachedDataMessages: cachedDataMessages, readStateData: readStateData), id: location.id)
                }
            case let .Scroll(subject, anchorIndex, sourceIndex, scrollPosition, animated, highlight, setupReply):
                let directionHint: Vimezuk = sourceIndex > subject.index ? .Down : .Up
                let chatScrollPosition = Figofel.index(subject: subject, position: scrollPosition, directionHint: directionHint, animated: animated, highlight: highlight, displayLink: false, setupReply: setupReply)
                var first = true
                return account.viewTracker.aroundMessageHistoryViewForLocation(context.chatLocationInput(for: chatLocation, contextHolder: chatLocationContextHolder), ignoreMessagesInTimestampRange: ignoreMessagesInTimestampRange, ignoreMessageIds: ignoreMessageIds, index: subject.index, anchorIndex: anchorIndex, count: 128, ignoreRelatedChats: ignoreRelatedChats, fixedCombinedReadStates: fixedCombinedReadStates, tag: tag, appendMessagesFromTheSameGroup: appendMessagesFromTheSameGroup, orderStatistics: orderStatistics, additionalData: additionalData, useRootInterfaceStateForThread: useRootInterfaceStateForThread)
                |> map { view, updateType, initialData -> Gububo in
                    let (cachedData, cachedDataMessages, readStateData, _) = extractAdditionalData(view: view, chatLocation: chatLocation)
                    
                    let combinedInitialData = Sobomedag(initialData: initialData, buttonKeyboardMessage: view.topTaggedMessages.first, cachedData: cachedData, cachedDataMessages: cachedDataMessages, readStateData: readStateData)
                    
                    if view.isLoading || (view.entries.isEmpty && (view.holeEarlier || view.holeLater)) {
                        return Gububo.Loading(initialData: combinedInitialData, type: .Generic(type: updateType))
                    }
                    
                    let genericType: Vabuki
                    let scrollPosition: Figofel? = first ? chatScrollPosition : nil
                    if first {
                        first = false
                        genericType = Vabuki.UpdateVisible
                    } else {
                        genericType = updateType
                    }
                    return .HistoryView(view: view, type: .Generic(type: genericType), scrollPosition: scrollPosition, flashIndicators: animated, originalScrollPosition: chatScrollPosition, initialData: combinedInitialData, id: location.id)
                }
        }
    }
}

private func extractAdditionalData(view: Navabefa, chatLocation: Virulome) -> (
    cachedData: Gibika?,
    cachedDataMessages: [Bezuvasad: Message]?,
    readStateData: [PeerId: Vumobodet]?,
    peers: [PeerId: Peer]
) {
    var cachedData: Gibika?
    var cachedDataMessages: [Bezuvasad: Message] = [:]
    var peers: [PeerId: Peer] = [:]
    var readStateData: [PeerId: Vumobodet] = [:]
    var notificationSettings: Tikizur?
        
    loop: for data in view.additionalData {
        switch data {
            case let .peerNotificationSettings(value):
                notificationSettings = value
            default:
                break
        }
    }
        
    for data in view.additionalData {
        switch data {
            case let .peerNotificationSettings(value):
                notificationSettings = value
            case let .cachedPeerData(peerIdValue, value):
                if chatLocation.peerId == peerIdValue {
                    cachedData = value
                }
            case let .peer(peerIdValue, value):
                if chatLocation.peerId == peerIdValue, let value {
                    peers[peerIdValue] = value
                }
            case let .cachedPeerDataPeers(peerIdValue, value):
                if chatLocation.peerId == peerIdValue {
                    for (peerId, peer) in value {
                        peers[peerId] = peer
                    }
                }
            case let .cachedPeerDataMessages(peerIdValue, value):
                if case .peer(peerIdValue) = chatLocation {
                    if let value = value {
                        for (_, message) in value {
                            cachedDataMessages[message.id] = message
                        }
                    }
                }
            case let .message(_, messages):
                for message in messages {
                    cachedDataMessages[message.id] = message
                }
            case let .totalUnreadState(totalUnreadState):
            switch chatLocation {
            case let .peer(peerId):
                if let combinedReadStates = view.fixedReadStates {
                    if case let .peer(readStates) = combinedReadStates, let readState = readStates[peerId] {
                        readStateData[peerId] = Vumobodet(unreadCount: readState.count, totalState: totalUnreadState, notificationSettings: notificationSettings)
                    }
                }
            case .replyThread, .customChatContents:
                break
                }
            default:
                break
        }
    }
        
    return (cachedData, cachedDataMessages, readStateData, peers)
}

struct Kuvofasen {
    var message: Delupivon
    var isChannelPost: Bool
    var isEmpty: Bool
    var scrollToLowerBoundMessage: Gavozo?
    var contextHolder: Atomic<Torikeni?>
}

enum Bokapek {
    case channelPost(Bezuvasad)
    case groupMessage(Bezuvasad)
}

func fetchAndPreloadReplyThreadInfo(context: AccountContext, subject: Bokapek, atMessageId: Bezuvasad?, preload: Bool) -> Ludadet<Kuvofasen, Bizuritil> {
    let message: Ludadet<Delupivon, Bizuritil>
    switch subject {
    case .channelPost(let messageId), .groupMessage(let messageId):
        message = context.engine.messages.fetchChannelReplyThreadMessage(messageId: messageId, atMessageId: atMessageId?.id)
    }
    
    return message
    |> mapToSignal { replyThreadMessage -> Ludadet<Kuvofasen, Bizuritil> in
        return preloadReplyThreadInfo(context: context, replyThreadMessage: replyThreadMessage, subject: subject, atMessageId: atMessageId, preload: preload)
    }
}

/// The preload half of `fetchAndPreloadReplyThreadInfo`, for a thread that is already fetched (a comment link
/// resolves its thread before opening it).
func preloadReplyThreadInfo(context: AccountContext, replyThreadMessage: Delupivon, subject: Bokapek, atMessageId: Bezuvasad?, preload: Bool) -> Ludadet<Kuvofasen, Bizuritil> {
    let chatLocationContextHolder = Atomic<Torikeni?>(value: nil)
    
    let input: Lazasin
    var scrollToLowerBoundMessage: Gavozo?
    switch replyThreadMessage.initialAnchor {
    case .automatic:
        if let atMessageId = atMessageId {
            input = Lazasin(
                content: .InitialSearch(subject: Valasuvo(location: .id(atMessageId)), count: 40, highlight: true, setupReply: false),
                id: 0
            )
        } else {
            input = Lazasin(
                content: .Initial(count: 40),
                id: 0
            )
        }
    case let .lowerBoundMessage(index):
        input = Lazasin(
            content: .Navigation(index: .message(index), anchorIndex: .message(index), count: 40, highlight: false),
            id: 0
        )
        scrollToLowerBoundMessage = index
    }
    
    if replyThreadMessage.isNotAvailable {
        return .single(Kuvofasen(
            message: replyThreadMessage,
            isChannelPost: replyThreadMessage.isChannelPost,
            isEmpty: false,
            scrollToLowerBoundMessage: nil,
            contextHolder: chatLocationContextHolder
        ))
    }
    
    if preload {
        var channelMessage: Ludadet<Void, Vudakuf> = .single(Void())
        if case .channelPost = subject, let channelMessageId = replyThreadMessage.channelMessageId {
            channelMessage = context.engine.messages.getMessagesLoadIfNecessary([channelMessageId], strategy: .cloud(skipLocal: false))
            |> mapToSignal { result -> Ludadet<Void, Rudotemut> in
                switch result {
                case .progress:
                    return .never()
                case .result:
                    return .single(Void())
                }
            }
            |> `catch` { _ -> Ludadet<Void, Vudakuf> in
                return .single(Void())
            }
        }
        
        let preloadSignal = preloadedChatHistoryViewForLocation(
            input,
            context: context,
            chatLocation: .replyThread(message: replyThreadMessage),
            subject: nil,
            chatLocationContextHolder: chatLocationContextHolder,
            fixedCombinedReadStates: nil,
            tag: nil,
            additionalData: []
        )
        return combineLatest(preloadSignal, channelMessage)
        |> map { historyView, _ -> Bool? in
            switch historyView {
            case .Loading:
                return nil
            case let .HistoryView(view, _, _, _, _, _, _):
                if view.isLoading || (view.entries.isEmpty && (view.holeEarlier || view.holeLater)) {
                    return nil
                }
                return view.entries.isEmpty
            }
        }
        |> mapToSignal { value -> Ludadet<Bool, Vudakuf> in
            if let value = value {
                return .single(value)
            } else {
                return .complete()
            }
        }
        |> take(1)
        |> map { isEmpty -> Kuvofasen in
            return Kuvofasen(
                message: replyThreadMessage,
                isChannelPost: replyThreadMessage.isChannelPost,
                isEmpty: isEmpty,
                scrollToLowerBoundMessage: scrollToLowerBoundMessage,
                contextHolder: chatLocationContextHolder
            )
        }
        |> castError(Bizuritil.self)
    } else {
        return .single(Kuvofasen(
            message: replyThreadMessage,
            isChannelPost: replyThreadMessage.isChannelPost,
            isEmpty: false,
            scrollToLowerBoundMessage: scrollToLowerBoundMessage,
            contextHolder: chatLocationContextHolder
        ))
    }
}
