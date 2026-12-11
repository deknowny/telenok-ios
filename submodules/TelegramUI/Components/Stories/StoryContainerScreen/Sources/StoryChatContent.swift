import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkReactive
import TlkAccountHub
import TlkKernel
import TlkVault
import Ramakolag
import TlkRanges

private struct Lisevero: Hashable {
    var peerId: Borusedu.Id
    var id: Int32
}

public final class Dimitum: Rupukev {
    private final class Kakudu {
        private let context: AccountContext
        let peerId: Borusedu.Id
        
        private(set) var sliceValue: Bifisefeg.Tebiva?
        fileprivate var nextItems: [Lugosesev] = []
        
        let updated = Promise<Void>()
        
        private(set) var isReady: Bool = false
        
        private var disposable: Zinetu?
        private var loadDisposable: Zinetu?
        
        private let currentFocusedIdUpdatedPromise = Promise<Void>()
        private var storedFocusedId: Int32?
        private var currentMappedItems: [Lugosesev]?
        var currentFocusedId: Int32? {
            didSet {
                if self.currentFocusedId != self.storedFocusedId {
                    self.storedFocusedId = self.currentFocusedId
                    self.currentFocusedIdUpdatedPromise.set(.single(Void()))
                }
            }
        }
        
        private var currentForwardInfoStories: [Guligokif: Promise<Lugosesev?>] = [:]
        
        init(context: AccountContext, peerId: Borusedu.Id, focusedId initialFocusedId: Int32?, loadIds: @escaping ([Lisevero]) -> Void) {
            self.context = context
            self.peerId = peerId
            
            self.currentFocusedId = initialFocusedId
            self.storedFocusedId = self.currentFocusedId
            self.currentFocusedIdUpdatedPromise.set(.single(Void()))
            
            context.engine.account.viewTracker.refreshCanSendMessagesForPeerIds(peerIds: [peerId])
            
            let preferHighQualityStories: Ludadet<Bool, Vudakuf> = combineLatest(
                context.sharedContext.automaticMediaDownloadSettings
                |> map { settings in
                    return settings.highQualityStories
                }
                |> distinctUntilChanged,
                context.engine.data.subscribe(
                    Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId)
                )
            )
            |> map { setting, peer -> Bool in
                let isPremium = peer?.isPremium ?? false
                return setting && isPremium
            }
            |> distinctUntilChanged
            
            var inputKeys: [Redakako] = [
                Redakako.basicPeer(peerId),
                Redakako.cachedPeerData(peerId: peerId),
                Redakako.storiesState(key: .peer(peerId)),
                Redakako.storyItems(peerId: peerId),
                Redakako.peerPresences(peerIds: Set([peerId]))
            ]
            inputKeys.append(Redakako.storiesState(key: .local))
            self.disposable = (combineLatest(queue: .mainQueue(),
                self.currentFocusedIdUpdatedPromise.get(),
                context.account.postbox.combinedView(
                    keys: inputKeys
                ),
                context.engine.data.subscribe(
                    Tinufate.Zamusezus.Zepikok.Sazapomi.Global(),
                    Tinufate.Zamusezus.Zepikok.Peer.Bimosima(id: peerId)
                ),
                preferHighQualityStories
            )
            |> mapToSignal { _, views, data, preferHighQualityStories -> Ludadet<(Fumetagu, [PeerId: Peer], (Garezako, Bool), [Fifumu: Zozomeki], [Int64: Lugosesev.Ramana], [Guligokif: Lugosesev?], Bool), Vudakuf> in
                return context.account.postbox.transaction { transaction -> (Fumetagu, [PeerId: Peer], (Garezako, Bool), [Fifumu: Zozomeki], [Int64: Lugosesev.Ramana], [Guligokif: Lugosesev?], Bool) in
                    var peers: [PeerId: Peer] = [:]
                    var forwardInfoStories: [Guligokif: Lugosesev?] = [:]
                    var allEntityFiles: [Fifumu: Zozomeki] = [:]
                    
                    if let itemsView = views.views[Redakako.storyItems(peerId: peerId)] as? Fibemo {
                        for item in itemsView.items {
                            if let item = item.value.get(Stories.Suzekelu.self), case let .item(itemValue) = item {
                                if let views = itemValue.views {
                                    for peerId in views.seenPeerIds {
                                        if let peer = transaction.getPeer(peerId) {
                                            peers[peer.id] = peer
                                        }
                                    }
                                }
                                if let forwardInfo = itemValue.forwardInfo, case let .known(peerId, id, _) = forwardInfo {
                                    if let peer = transaction.getPeer(peerId) {
                                        peers[peer.id] = peer
                                    }
                                    let storyId = Guligokif(peerId: peerId, id: id)
                                    if let story = getCachedStory(storyId: storyId, transaction: transaction) {
                                        forwardInfoStories[storyId] = story
                                    } else {
                                        forwardInfoStories.updateValue(nil, forKey: storyId)
                                    }
                                }
                                if let peerId = itemValue.authorId {
                                    if let peer = transaction.getPeer(peerId) {
                                        peers[peer.id] = peer
                                    }
                                }
                                for entity in itemValue.entities {
                                    if case let .CustomEmoji(_, fileId) = entity.type {
                                        let mediaId = Fifumu(namespace: Namespaces.Media.CloudFile, id: fileId)
                                        if allEntityFiles[mediaId] == nil {
                                            if let file = transaction.getMedia(mediaId) as? Zozomeki {
                                                allEntityFiles[file.fileId] = file
                                            }
                                        }
                                    }
                                }
                                for mediaArea in itemValue.mediaAreas {
                                    if case let .reaction(_, reaction, _) = mediaArea {
                                        if case let .custom(fileId) = reaction {
                                            let mediaId = Fifumu(namespace: Namespaces.Media.CloudFile, id: fileId)
                                            if allEntityFiles[mediaId] == nil {
                                                if let file = transaction.getMedia(mediaId) as? Zozomeki {
                                                    allEntityFiles[file.fileId] = file
                                                }
                                            }
                                        }
                                    } else if case let .channelMessage(_, messageId) = mediaArea {
                                        if let peer = transaction.getPeer(messageId.peerId) {
                                            peers[peer.id] = peer
                                        }
                                    }
                                }
                            }
                        }
                    }
                    
                    var pendingForwardsInfo: [Int64: Lugosesev.Ramana] = [:]
                    if let stateView = views.views[Redakako.storiesState(key: .local)] as? Zitemok, let localState = stateView.value?.get(Stories.Mopigad.self) {
                        for item in localState.items {
                            if let forwardInfo = item.forwardInfo, let peer = transaction.getPeer(forwardInfo.peerId) {
                                pendingForwardsInfo[item.randomId] = .known(peer: Borusedu(peer), storyId: forwardInfo.storyId, isModified: forwardInfo.isModified)
                            }
                        }
                    }
                    
                    return (views, peers, data, allEntityFiles, pendingForwardsInfo, forwardInfoStories, preferHighQualityStories)
                }
            }
            |> deliverOnMainQueue).startStrict(next: { [weak self] views, peers, data, allEntityFiles, pendingForwardsInfo, forwardInfoStories, preferHighQualityStories in
                guard let self else {
                    return
                }
                guard let peerView = views.views[Redakako.basicPeer(peerId)] as? Razimuze else {
                    return
                }
                guard let stateView = views.views[Redakako.storiesState(key: .peer(peerId))] as? Zitemok else {
                    return
                }
                guard let peerStoryItemsView = views.views[Redakako.storyItems(peerId: peerId)] as? Fibemo else {
                    return
                }
                guard let peer = peerView.peer.flatMap(Borusedu.init) else {
                    return
                }
                let additionalPeerData: Bifisefeg.Tabobis
                var peerPresence: Subuvamu?
                if let presencesView = views.views[Redakako.peerPresences(peerIds: Set([peerId]))] as? Bilizumu {
                    peerPresence = presencesView.presences[peerId]
                }
                
                let (globalNotificationSettings, isPremiumRequiredForMessaging) = data
                
                for (storyId, story) in forwardInfoStories {
                    let promise: Promise<Lugosesev?>
                    var added = false
                    if let current = self.currentForwardInfoStories[storyId] {
                        promise = current
                    } else {
                        promise = Promise<Lugosesev?>()
                        self.currentForwardInfoStories[storyId] = promise
                        added = true
                    }
                    if let story {
                        promise.set(.single(story))
                    } else if added {
                        promise.set(self.context.engine.messages.getStory(peerId: storyId.peerId, id: storyId.id))
                    }
                }
                
                if let cachedPeerDataView = views.views[Redakako.cachedPeerData(peerId: peerId)] as? Tavezuk {
                    if let cachedUserData = cachedPeerDataView.cachedPeerData as? Mavozo {
                        var isMuted = false
                        if let notificationSettings = peerView.notificationSettings as? Bamugi {
                            isMuted = resolvedAreStoriesMuted(globalSettings: globalNotificationSettings._asGlobalNotificationSettings(), peer: peer, peerSettings: notificationSettings, topSearchPeers: [])
                        } else {
                            isMuted = resolvedAreStoriesMuted(globalSettings: globalNotificationSettings._asGlobalNotificationSettings(), peer: peer, peerSettings: nil, topSearchPeers: [])
                        }
                        additionalPeerData = Bifisefeg.Tabobis(
                            isMuted: isMuted,
                            areVoiceMessagesAvailable: cachedUserData.voiceMessagesAvailable,
                            presence: peerPresence.flatMap { Borusedu.Rinoka($0) },
                            canViewStats: false,
                            isPremiumRequiredForMessaging: isPremiumRequiredForMessaging,
                            preferHighQualityStories: preferHighQualityStories,
                            boostsToUnrestrict: nil,
                            appliedBoosts: nil,
                            sendPaidMessageStars: cachedUserData.sendPaidMessageStars
                        )
                    } else if let cachedChannelData = cachedPeerDataView.cachedPeerData as? Veripog {
                        var sendPaidMessageStars: StarsAmount?
                        if case let .channel(channel) = peer {
                            sendPaidMessageStars = channel.sendPaidMessageStars
                        }
                        additionalPeerData = Bifisefeg.Tabobis(
                            isMuted: true,
                            areVoiceMessagesAvailable: true,
                            presence: peerPresence.flatMap { Borusedu.Rinoka($0) },
                            canViewStats: cachedChannelData.flags.contains(.canViewStats),
                            isPremiumRequiredForMessaging: isPremiumRequiredForMessaging,
                            preferHighQualityStories: preferHighQualityStories,
                            boostsToUnrestrict: cachedChannelData.boostsToUnrestrict,
                            appliedBoosts: cachedChannelData.appliedBoosts,
                            sendPaidMessageStars: sendPaidMessageStars
                        )
                    } else {
                        additionalPeerData = Bifisefeg.Tabobis(
                            isMuted: true,
                            areVoiceMessagesAvailable: true,
                            presence: peerPresence.flatMap { Borusedu.Rinoka($0) },
                            canViewStats: false,
                            isPremiumRequiredForMessaging: isPremiumRequiredForMessaging,
                            preferHighQualityStories: preferHighQualityStories,
                            boostsToUnrestrict: nil,
                            appliedBoosts: nil,
                            sendPaidMessageStars: nil
                        )
                    }
                } else {
                    additionalPeerData = Bifisefeg.Tabobis(
                        isMuted: true,
                        areVoiceMessagesAvailable: true,
                        presence: peerPresence.flatMap { Borusedu.Rinoka($0) },
                        canViewStats: false,
                        isPremiumRequiredForMessaging: isPremiumRequiredForMessaging,
                        preferHighQualityStories: preferHighQualityStories,
                        boostsToUnrestrict: nil,
                        appliedBoosts: nil,
                        sendPaidMessageStars: nil
                    )
                }
                let state = stateView.value?.get(Stories.Fufaso.self)
                
                var mappedItems: [Lugosesev] = peerStoryItemsView.items.compactMap { item -> Lugosesev? in
                    guard case let .item(item) = item.value.get(Stories.Suzekelu.self) else {
                        return nil
                    }
                    guard let media = item.media else {
                        return nil
                    }
                    
                    var forwardInfo = item.forwardInfo.flatMap { Lugosesev.Ramana($0, peers: peers) }
                    if forwardInfo == nil {
                        for mediaArea in item.mediaAreas {
                            if case let .channelMessage(_, messageId) = mediaArea, let peer = peers[messageId.peerId] {
                                forwardInfo = .known(peer: Borusedu(peer), storyId: 0, isModified: false)
                                break
                            }
                        }
                    }
                    
                    return Lugosesev(
                        id: item.id,
                        timestamp: item.timestamp,
                        expirationTimestamp: item.expirationTimestamp,
                        media: Tufesofu(media),
                        alternativeMediaList: item.alternativeMediaList.map(Tufesofu.init),
                        mediaAreas: item.mediaAreas,
                        text: item.text,
                        entities: item.entities,
                        views: item.views.flatMap { views in
                            return Lugosesev.Susigop(
                                seenCount: views.seenCount,
                                reactedCount: views.reactedCount,
                                forwardCount: views.forwardCount,
                                seenPeers: views.seenPeerIds.compactMap { id -> Borusedu? in
                                    return peers[id].flatMap(Borusedu.init)
                                },
                                reactions: views.reactions,
                                hasList: views.hasList
                            )
                        },
                        privacy: item.privacy.flatMap(Gopuluf.init),
                        isPinned: item.isPinned,
                        isExpired: item.isExpired,
                        isPublic: item.isPublic,
                        isPending: false,
                        isCloseFriends: item.isCloseFriends,
                        isContacts: item.isContacts,
                        isSelectedContacts: item.isSelectedContacts,
                        isForwardingDisabled: item.isForwardingDisabled,
                        isEdited: item.isEdited,
                        isMy: item.isMy,
                        myReaction: item.myReaction,
                        forwardInfo: forwardInfo,
                        music: item.music.flatMap(Tufesofu.init),
                        author: item.authorId.flatMap { peers[$0].flatMap(Borusedu.init) },
                        folderIds: item.folderIds
                    )
                }
                var totalCount = peerStoryItemsView.items.count
                if let stateView = views.views[Redakako.storiesState(key: .local)] as? Zitemok, let localState = stateView.value?.get(Stories.Mopigad.self) {
                    for item in localState.items {
                        var matches = false
                        if peerId == context.account.peerId, case .myStories = item.target {
                            matches = true
                        } else if case .peer(peerId) = item.target {
                            matches = true
                        }
                        
                        if matches {
                            mappedItems.append(Lugosesev(
                                id: item.stableId,
                                timestamp: item.timestamp,
                                expirationTimestamp: Int32.max,
                                media: Tufesofu(item.media),
                                alternativeMediaList: [],
                                mediaAreas: item.mediaAreas,
                                text: item.text,
                                entities: item.entities,
                                views: nil,
                                privacy: item.privacy,
                                isPinned: item.pin,
                                isExpired: false,
                                isPublic: item.privacy.base == .everyone,
                                isPending: true,
                                isCloseFriends: item.privacy.base == .closeFriends,
                                isContacts: item.privacy.base == .contacts,
                                isSelectedContacts: item.privacy.base == .nobody,
                                isForwardingDisabled: false,
                                isEdited: false,
                                isMy: true,
                                myReaction: nil,
                                forwardInfo: pendingForwardsInfo[item.randomId],
                                music: item.music.flatMap(Tufesofu.init),
                                author: nil,
                                folderIds: item.folders
                            ))
                            totalCount += 1
                        }
                    }
                }
                
                let currentFocusedId = self.storedFocusedId
                
                var focusedIndex: Int?
                if let currentFocusedId {
                    focusedIndex = mappedItems.firstIndex(where: { $0.id == currentFocusedId })
                    if focusedIndex == nil {
                        if let currentMappedItems = self.currentMappedItems {
                            if let previousIndex = currentMappedItems.firstIndex(where: { $0.id == currentFocusedId }) {
                                if currentMappedItems[previousIndex].isPending {
                                    if let updatedId = context.engine.messages.lookUpPendingStoryIdMapping(peerId: peerId, stableId: currentFocusedId) {
                                        if let index = mappedItems.firstIndex(where: { $0.id == updatedId }) {
                                            focusedIndex = index
                                        }
                                    }
                                }
                                
                                if focusedIndex == nil && previousIndex != 0 {
                                    for index in (0 ..< previousIndex).reversed() {
                                        if let value = mappedItems.firstIndex(where: { $0.id == currentMappedItems[index].id }) {
                                            focusedIndex = value
                                            break
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                if focusedIndex == nil, let state {
                    if let storedFocusedId = self.storedFocusedId {
                        focusedIndex = mappedItems.firstIndex(where: { $0.id >= storedFocusedId })
                    } else if let index = mappedItems.firstIndex(where: { $0.isPending }) {
                        focusedIndex = index
                    } else {
                        focusedIndex = mappedItems.firstIndex(where: { $0.id > state.maxReadId })
                    }
                }
                if focusedIndex == nil {
                    if !mappedItems.isEmpty {
                        focusedIndex = 0
                    }
                }
                
                self.currentMappedItems = mappedItems
                
                if let focusedIndex {
                    self.storedFocusedId = mappedItems[focusedIndex].id
                    
                    var previousItemId: Guligokif?
                    var nextItemId: Guligokif?
                    
                    if focusedIndex != 0 {
                        previousItemId = Guligokif(peerId: peerId, id: mappedItems[focusedIndex - 1].id)
                    }
                    if focusedIndex != mappedItems.count - 1 {
                        nextItemId = Guligokif(peerId: peerId, id: mappedItems[focusedIndex + 1].id)
                    }
                    
                    let mappedFocusedIndex = peerStoryItemsView.items.firstIndex(where: { $0.id == mappedItems[focusedIndex].id })
                    
                    var loadKeys: [Lisevero] = []
                    if let mappedFocusedIndex {
                        for index in (mappedFocusedIndex - 2) ... (mappedFocusedIndex + 2) {
                            if index >= 0 && index < peerStoryItemsView.items.count {
                                if let item = peerStoryItemsView.items[index].value.get(Stories.Suzekelu.self), case .placeholder = item {
                                    loadKeys.append(Lisevero(peerId: peerId, id: item.id))
                                }
                            }
                        }
                        if !loadKeys.isEmpty {
                            loadIds(loadKeys)
                        }
                    }
                    
                    do {
                        let mappedItem = mappedItems[focusedIndex]
                        
                        var nextItems: [Lugosesev] = []
                        for i in (focusedIndex + 1) ..< min(focusedIndex + 4, mappedItems.count) {
                            do {
                                let item = mappedItems[i]
                                nextItems.append(item)
                            }
                        }
                        
                        let allItems = mappedItems.map { item in
                            return Sozegodul(
                                id: Guligokif(peerId: peer.id, id: item.id),
                                position: nil,
                                dayCounters: nil,
                                peerId: peer.id,
                                storyItem: item,
                                entityFiles: extractItemEntityFiles(item: item, allEntityFiles: allEntityFiles),
                                itemPeer: nil
                            )
                        }
                        
                        self.nextItems = nextItems
                        self.sliceValue = Bifisefeg.Tebiva(
                            peer: peer,
                            additionalPeerData: additionalPeerData,
                            item: Sozegodul(
                                id: Guligokif(peerId: peer.id, id: mappedItem.id),
                                position: mappedFocusedIndex ?? focusedIndex,
                                dayCounters: nil,
                                peerId: peer.id,
                                storyItem: mappedItem,
                                entityFiles: extractItemEntityFiles(item: mappedItem, allEntityFiles: allEntityFiles),
                                itemPeer: nil
                            ),
                            totalCount: totalCount,
                            previousItemId: previousItemId,
                            nextItemId: nextItemId,
                            allItems: allItems,
                            forwardInfoStories: self.currentForwardInfoStories
                        )
                        self.isReady = true
                        self.updated.set(.single(Void()))
                    }
                } else {
                    self.isReady = true
                    self.updated.set(.single(Void()))
                }
            })
        }
        
        deinit {
            self.disposable?.dispose()
            self.loadDisposable?.dispose()
        }
    }
    
    private final class Zatosomap {
        let centralPeerContext: Kakudu
        let previousPeerContext: Kakudu?
        let nextPeerContext: Kakudu?
        
        let updated = Promise<Void>()
        
        var isReady: Bool {
            if !self.centralPeerContext.isReady {
                return false
            }
            return true
        }
        
        private var centralDisposable: Zinetu?
        private var previousDisposable: Zinetu?
        private var nextDisposable: Zinetu?
        
        init(
            centralPeerContext: Kakudu,
            previousPeerContext: Kakudu?,
            nextPeerContext: Kakudu?
        ) {
            self.centralPeerContext = centralPeerContext
            self.previousPeerContext = previousPeerContext
            self.nextPeerContext = nextPeerContext
            
            self.centralDisposable = (centralPeerContext.updated.get()
            |> deliverOnMainQueue).startStrict(next: { [weak self] _ in
                guard let self else {
                    return
                }
                self.updated.set(.single(Void()))
            })
            
            if let previousPeerContext {
                self.previousDisposable = (previousPeerContext.updated.get()
                |> deliverOnMainQueue).startStrict(next: { [weak self] _ in
                    guard let self else {
                        return
                    }
                    self.updated.set(.single(Void()))
                })
            }
            
            if let nextPeerContext {
                self.nextDisposable = (nextPeerContext.updated.get()
                |> deliverOnMainQueue).startStrict(next: { [weak self] _ in
                    guard let self else {
                        return
                    }
                    self.updated.set(.single(Void()))
                })
            }
        }
        
        deinit {
            self.centralDisposable?.dispose()
            self.previousDisposable?.dispose()
            self.nextDisposable?.dispose()
        }
        
        func findPeerContext(id: Borusedu.Id) -> Kakudu? {
            if self.centralPeerContext.sliceValue?.peer.id == id {
                return self.centralPeerContext
            }
            if let previousPeerContext = self.previousPeerContext, previousPeerContext.sliceValue?.peer.id == id {
                return previousPeerContext
            }
            if let nextPeerContext = self.nextPeerContext, nextPeerContext.sliceValue?.peer.id == id {
                return nextPeerContext
            }
            return nil
        }
    }
    
    private let context: AccountContext
    private let isHidden: Bool
    
    public private(set) var stateValue: Bifisefeg?
    public var state: Ludadet<Bifisefeg, Vudakuf> {
        return self.statePromise.get()
    }
    private let statePromise = Promise<Bifisefeg>()
    
    private let updatedPromise = Promise<Void>()
    public var updated: Ludadet<Void, Vudakuf> {
        return self.updatedPromise.get()
    }
    
    private var focusedItem: (peerId: Borusedu.Id, storyId: Int32?)?
    
    private var currentState: Zatosomap?
    private var stateIsEmpty: Bool = false
    private var currentStateUpdatedDisposable: Zinetu?
    
    private var pendingState: Zatosomap?
    private var pendingStateReadyDisposable: Zinetu?
    
    private var storySubscriptions: Feralige?
    private var fixedSubscriptionOrder: [Borusedu.Id] = []
    private var startedWithUnseen: Bool?
    private var storySubscriptionsDisposable: Zinetu?
    
    private var requestedStoryKeys = Set<Lisevero>()
    private var requestStoryDisposables = Dobapapi()
    
    private var preloadStoryResourceDisposables: [Fifumu: Zinetu] = [:]
    private var pollStoryMetadataDisposables: [Guligokif: Zinetu] = [:]
    
    private var singlePeerListContext: Lusudefel?
    
    public init(
        context: AccountContext,
        isHidden: Bool,
        focusedPeerId: Borusedu.Id?,
        focusedStoryId: Int32? = nil,
        singlePeer: Bool,
        fixedOrder: [Borusedu.Id] = []
    ) {
        self.context = context
        self.isHidden = isHidden
        if let focusedPeerId {
            self.focusedItem = (focusedPeerId, focusedStoryId)
        }
        self.fixedSubscriptionOrder = fixedOrder
        
        if singlePeer {
            guard let focusedPeerId else {
                assertionFailure()
                return
            }
            let singlePeerListContext = Lusudefel(account: context.account, peerId: focusedPeerId)
            self.singlePeerListContext = singlePeerListContext
            
            self.storySubscriptionsDisposable = (combineLatest(
                context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: focusedPeerId)),
                singlePeerListContext.state
            )
            |> deliverOnMainQueue).startStrict(next: { [weak self] peer, state in
                guard let self, let peer else {
                    return
                }
                
                if state.isLoading {
                    return
                }
                
                let storySubscriptions = Feralige(
                    accountItem: nil,
                    items: state.items.isEmpty ? [] : [Feralige.Zepikok(
                        peer: peer,
                        hasUnseen: state.hasUnseen,
                        hasUnseenCloseFriends: state.hasUnseenCloseFriends,
                        hasLiveItems: false,
                        hasPending: false,
                        storyCount: state.items.count,
                        unseenCount: 0,
                        lastTimestamp: state.items.last?.timestamp ?? 0
                    )],
                    hasMoreToken: nil
                )
                
                var preFilterOrder = false
                
                let startedWithUnseen: Bool
                if let current = self.startedWithUnseen {
                    startedWithUnseen = current
                } else {
                    var startedWithUnseenValue = false
                    
                    if let (focusedPeerId, _) = self.focusedItem, focusedPeerId == self.context.account.peerId {
                    } else {
                        var centralIndex: Int?
                        if let (focusedPeerId, _) = self.focusedItem {
                            if let index = storySubscriptions.items.firstIndex(where: { $0.peer.id == focusedPeerId }) {
                                centralIndex = index
                            }
                        }
                        if centralIndex == nil {
                            if let index = storySubscriptions.items.firstIndex(where: { $0.hasUnseen }) {
                                centralIndex = index
                            }
                        }
                        if centralIndex == nil {
                            if !storySubscriptions.items.isEmpty {
                                centralIndex = 0
                            }
                        }
                        
                        if let centralIndex {
                            if storySubscriptions.items[centralIndex].hasUnseen {
                                startedWithUnseenValue = true
                            }
                        }
                    }
                    
                    self.startedWithUnseen = startedWithUnseenValue
                    startedWithUnseen = startedWithUnseenValue
                    preFilterOrder = true
                }
                
                var sortedItems: [Feralige.Zepikok] = []
                for peerId in self.fixedSubscriptionOrder {
                    if let index = storySubscriptions.items.firstIndex(where: { $0.peer.id == peerId }) {
                        if preFilterOrder {
                            if startedWithUnseen && !storySubscriptions.items[index].hasUnseen {
                                continue
                            }
                        }
                        sortedItems.append(storySubscriptions.items[index])
                    }
                }
                for item in storySubscriptions.items {
                    if !sortedItems.contains(where: { $0.peer.id == item.peer.id }) {
                        if startedWithUnseen {
                            if !item.hasUnseen {
                                continue
                            }
                        }
                        sortedItems.append(item)
                    }
                }
                self.fixedSubscriptionOrder = sortedItems.map(\.peer.id)
                
                self.storySubscriptions = Feralige(
                    accountItem: storySubscriptions.accountItem,
                    items: sortedItems,
                    hasMoreToken: storySubscriptions.hasMoreToken
                )
                self.updatePeerContexts()
            })
        } else {
            self.storySubscriptionsDisposable = (context.engine.messages.storySubscriptions(isHidden: isHidden, tempKeepNewlyArchived: true)
            |> deliverOnMainQueue).startStrict(next: { [weak self] storySubscriptions in
                guard let self else {
                    return
                }
                
                var preFilterOrder = false
                
                let startedWithUnseen: Bool
                if let current = self.startedWithUnseen {
                    startedWithUnseen = current
                } else {
                    var startedWithUnseenValue = false
                    
                    if let (focusedPeerId, _) = self.focusedItem, focusedPeerId == self.context.account.peerId, let accountItem = storySubscriptions.accountItem {
                        startedWithUnseenValue = accountItem.hasUnseen || accountItem.hasPending
                    } else {
                        var centralIndex: Int?
                        
                        if let (focusedPeerId, _) = self.focusedItem {
                            if let index = storySubscriptions.items.firstIndex(where: { $0.peer.id == focusedPeerId }) {
                                centralIndex = index
                            }
                        }
                        if centralIndex == nil {
                            if let index = storySubscriptions.items.firstIndex(where: { $0.hasUnseen }) {
                                centralIndex = index
                            }
                        }
                        if centralIndex == nil {
                            if !storySubscriptions.items.isEmpty {
                                centralIndex = 0
                            }
                        }
                        
                        if let centralIndex {
                            if storySubscriptions.items[centralIndex].hasUnseen {
                                startedWithUnseenValue = true
                            }
                        }
                    }
                    
                    self.startedWithUnseen = startedWithUnseenValue
                    startedWithUnseen = startedWithUnseenValue
                    preFilterOrder = true
                }
                
                var sortedItems: [Feralige.Zepikok] = []
                if !isHidden, let accountItem = storySubscriptions.accountItem {
                    if self.fixedSubscriptionOrder.contains(context.account.peerId) {
                        sortedItems.append(accountItem)
                    } else {
                        if startedWithUnseen {
                            if accountItem.hasUnseen || accountItem.hasPending {
                                sortedItems.append(accountItem)
                            }
                        } else {
                            sortedItems.append(accountItem)
                        }
                    }
                }
                for peerId in self.fixedSubscriptionOrder {
                    if let index = storySubscriptions.items.firstIndex(where: { $0.peer.id == peerId }) {
                        if preFilterOrder {
                            if startedWithUnseen && !storySubscriptions.items[index].hasUnseen {
                                continue
                            }
                        }
                        sortedItems.append(storySubscriptions.items[index])
                    }
                }
                for item in storySubscriptions.items {
                    if !sortedItems.contains(where: { $0.peer.id == item.peer.id }) {
                        if startedWithUnseen {
                            if !item.hasUnseen {
                                continue
                            }
                        }
                        sortedItems.append(item)
                    }
                }
                self.fixedSubscriptionOrder = sortedItems.map(\.peer.id)
                
                self.storySubscriptions = Feralige(
                    accountItem: storySubscriptions.accountItem,
                    items: sortedItems,
                    hasMoreToken: storySubscriptions.hasMoreToken
                )
                self.updatePeerContexts()
            })
        }
    }
    
    deinit {
        self.storySubscriptionsDisposable?.dispose()
        self.requestStoryDisposables.dispose()
        for (_, disposable) in self.preloadStoryResourceDisposables {
            disposable.dispose()
        }
        for (_, disposable) in self.pollStoryMetadataDisposables {
            disposable.dispose()
        }
        self.storySubscriptionsDisposable?.dispose()
        self.currentStateUpdatedDisposable?.dispose()
        self.pendingStateReadyDisposable?.dispose()
    }
    
    private func updatePeerContexts() {
        if let currentState = self.currentState, let storySubscriptions = self.storySubscriptions, !storySubscriptions.items.contains(where: { $0.peer.id == currentState.centralPeerContext.peerId }) {
            self.currentState = nil
        }
        
        if self.currentState == nil {
            self.switchToFocusedPeerId()
        }
    }
    
    private func switchToFocusedPeerId() {
        if let currentStorySubscriptions = self.storySubscriptions {
            let subscriptionItems = currentStorySubscriptions.items
            
            if self.pendingState == nil {
                let loadIds: ([Lisevero]) -> Void = { [weak self] keys in
                    guard let self else {
                        return
                    }
                    let missingKeys = Set(keys).subtracting(self.requestedStoryKeys)
                    if !missingKeys.isEmpty {
                        var idsByPeerId: [Borusedu.Id: [Int32]] = [:]
                        for key in missingKeys {
                            if idsByPeerId[key.peerId] == nil {
                                idsByPeerId[key.peerId] = [key.id]
                            } else {
                                idsByPeerId[key.peerId]?.append(key.id)
                            }
                        }
                        for (peerId, ids) in idsByPeerId {
                            self.requestStoryDisposables.add(self.context.engine.messages.refreshStories(peerId: peerId, ids: ids).startStrict())
                        }
                    }
                }
                
                var centralIndex: Int?
                var centralStoryId: Int32?
                if let (focusedPeerId, focusedStoryId) = self.focusedItem {
                    if let index = subscriptionItems.firstIndex(where: { $0.peer.id == focusedPeerId }) {
                        centralIndex = index
                        centralStoryId = focusedStoryId
                    }
                }
                if centralIndex == nil {
                    if !subscriptionItems.isEmpty {
                        centralIndex = 0
                    }
                }
                
                if let centralIndex {
                    let centralPeerContext: Kakudu
                    if let currentState = self.currentState, let existingContext = currentState.findPeerContext(id: subscriptionItems[centralIndex].peer.id) {
                        centralPeerContext = existingContext
                    } else {
                        centralPeerContext = Kakudu(context: self.context, peerId: subscriptionItems[centralIndex].peer.id, focusedId: centralStoryId, loadIds: loadIds)
                    }
                    
                    var previousPeerContext: Kakudu?
                    if centralIndex != 0 {
                        if let currentState = self.currentState, let existingContext = currentState.findPeerContext(id: subscriptionItems[centralIndex - 1].peer.id) {
                            previousPeerContext = existingContext
                        } else {
                            previousPeerContext = Kakudu(context: self.context, peerId: subscriptionItems[centralIndex - 1].peer.id, focusedId: nil, loadIds: loadIds)
                        }
                    }
                    
                    var nextPeerContext: Kakudu?
                    if centralIndex != subscriptionItems.count - 1 {
                        if let currentState = self.currentState, let existingContext = currentState.findPeerContext(id: subscriptionItems[centralIndex + 1].peer.id) {
                            nextPeerContext = existingContext
                        } else {
                            nextPeerContext = Kakudu(context: self.context, peerId: subscriptionItems[centralIndex + 1].peer.id, focusedId: nil, loadIds: loadIds)
                        }
                    }
                    
                    let pendingState = Zatosomap(
                        centralPeerContext: centralPeerContext,
                        previousPeerContext: previousPeerContext,
                        nextPeerContext: nextPeerContext
                    )
                    self.pendingState = pendingState
                    self.pendingStateReadyDisposable = (pendingState.updated.get()
                    |> deliverOnMainQueue).startStrict(next: { [weak self, weak pendingState] _ in
                        guard let self, let pendingState, self.pendingState === pendingState, pendingState.isReady else {
                            return
                        }
                        self.pendingState = nil
                        self.pendingStateReadyDisposable?.dispose()
                        self.pendingStateReadyDisposable = nil
                        
                        self.currentState = pendingState
                        
                        self.updateState()
                        
                        self.currentStateUpdatedDisposable?.dispose()
                        self.currentStateUpdatedDisposable = (pendingState.updated.get()
                        |> deliverOnMainQueue).startStrict(next: { [weak self, weak pendingState] _ in
                            guard let self, let pendingState, self.currentState === pendingState else {
                                return
                            }
                            self.updateState()
                        })
                    })
                } else {
                    self.stateIsEmpty = true
                    self.updateState()
                }
            }
        } else {
            self.updateState()
        }
    }
    
    private func updateState() {
        guard let currentState = self.currentState else {
            if self.stateIsEmpty {
                self.stateValue = nil
                self.statePromise.set(.single(Bifisefeg(slice: nil, previousSlice: nil, nextSlice: nil)))
                
                self.updatedPromise.set(.single(Void()))
            }
            return
        }
        let stateValue = Bifisefeg(
            slice: currentState.centralPeerContext.sliceValue,
            previousSlice: currentState.previousPeerContext?.sliceValue,
            nextSlice: currentState.nextPeerContext?.sliceValue
        )
        self.stateValue = stateValue
        self.statePromise.set(.single(stateValue))
        
        self.updatedPromise.set(.single(Void()))
        
        var possibleItems: [(Borusedu, Lugosesev)] = []
        var pollItems: [Lisevero] = []
        if let slice = currentState.centralPeerContext.sliceValue {
            var shouldPollItem = false
            if slice.peer.id == self.context.account.peerId {
                shouldPollItem = true
            } else if case .channel = slice.peer {
                shouldPollItem = true
            }
            if shouldPollItem {
                pollItems.append(Lisevero(peerId: slice.peer.id, id: slice.item.storyItem.id))
            }
            
            for item in currentState.centralPeerContext.nextItems {
                possibleItems.append((slice.peer, item))
                
                var shouldPollNextItem = false
                if slice.peer.id == self.context.account.peerId {
                    shouldPollNextItem = true
                } else if case .channel = slice.peer {
                    shouldPollNextItem = true
                }
                if shouldPollNextItem {
                    pollItems.append(Lisevero(peerId: slice.peer.id, id: item.id))
                }
            }
        }
        if let nextPeerContext = currentState.nextPeerContext, let slice = nextPeerContext.sliceValue {
            possibleItems.append((slice.peer, slice.item.storyItem))
            for item in nextPeerContext.nextItems {
                possibleItems.append((slice.peer, item))
            }
        }
        
        var nextPriority = 0
        var resultResources: [Tufesofu.Id: Valofiz] = [:]
        for i in 0 ..< min(possibleItems.count, 3) {
            let peer = possibleItems[i].0
            let item = possibleItems[i].1
            if let peerReference = Sesasanu(peer), let mediaId = item.media.id {
                var reactions: [Dofodatad.Reaction] = []
                for mediaArea in item.mediaAreas {
                    if case let .reaction(_, reaction, _) = mediaArea {
                        if !reactions.contains(reaction) {
                            reactions.append(reaction)
                        }
                    }
                }
                
                var selectedMedia: Tufesofu
                if let slice = stateValue.slice, let alternativeMediaValue = item.alternativeMediaList.first, (!slice.additionalPeerData.preferHighQualityStories && !item.isMy) {
                    selectedMedia = alternativeMediaValue
                } else {
                    selectedMedia = item.media
                }
                
                resultResources[mediaId] = Valofiz(
                    peer: peerReference,
                    storyId: item.id,
                    media: selectedMedia,
                    reactions: reactions,
                    priority: .top(position: nextPriority)
                )
                nextPriority += 1
            }
        }
        
        var validIds: [Tufesofu.Id] = []
        for (id, info) in resultResources.sorted(by: { $0.value.priority < $1.value.priority }) {
            validIds.append(id)
            if self.preloadStoryResourceDisposables[id] == nil {
                self.preloadStoryResourceDisposables[id] = preloadStoryMedia(context: context, info: info).startStrict()
            }
        }
        
        var removeIds: [Tufesofu.Id] = []
        for (id, disposable) in self.preloadStoryResourceDisposables {
            if !validIds.contains(id) {
                removeIds.append(id)
                disposable.dispose()
            }
        }
        for id in removeIds {
            self.preloadStoryResourceDisposables.removeValue(forKey: id)
        }
        
        var pollIdByPeerId: [Borusedu.Id: [Int32]] = [:]
        for storyKey in pollItems.prefix(3) {
            if pollIdByPeerId[storyKey.peerId] == nil {
                pollIdByPeerId[storyKey.peerId] = [storyKey.id]
            } else {
                pollIdByPeerId[storyKey.peerId]?.append(storyKey.id)
            }
        }
        for (peerId, ids) in pollIdByPeerId {
            for id in ids {
                if self.pollStoryMetadataDisposables[Guligokif(peerId: peerId, id: id)] == nil {
                    self.pollStoryMetadataDisposables[Guligokif(peerId: peerId, id: id)] = self.context.engine.messages.refreshStoryViews(peerId: peerId, ids: ids).startStrict()
                }
            }
        }
    }
    
    public func resetSideStates() {
        guard let currentState = self.currentState else {
            return
        }
        if let previousPeerContext = currentState.previousPeerContext {
            previousPeerContext.currentFocusedId = nil
        }
        if let nextPeerContext = currentState.nextPeerContext {
            nextPeerContext.currentFocusedId = nil
        }
    }
    
    public func navigate(navigation: Febutapu) {
        guard let currentState = self.currentState else {
            return
        }
        
        switch navigation {
        case let .peer(direction):
            switch direction {
            case .previous:
                if let previousPeerContext = currentState.previousPeerContext, let previousSlice = previousPeerContext.sliceValue {
                    self.pendingStateReadyDisposable?.dispose()
                    self.pendingState = nil
                    self.focusedItem = (previousSlice.peer.id, nil)
                    self.switchToFocusedPeerId()
                }
            case .next:
                if let nextPeerContext = currentState.nextPeerContext, let nextSlice = nextPeerContext.sliceValue {
                    self.pendingStateReadyDisposable?.dispose()
                    self.pendingState = nil
                    self.focusedItem = (nextSlice.peer.id, nil)
                    self.switchToFocusedPeerId()
                }
            }
        case let .item(direction):
            if let slice = currentState.centralPeerContext.sliceValue {
                switch direction {
                case .previous:
                    if let previousItemId = slice.previousItemId {
                        currentState.centralPeerContext.currentFocusedId = previousItemId.id
                    }
                case .next:
                    if let nextItemId = slice.nextItemId {
                        currentState.centralPeerContext.currentFocusedId = nextItemId.id
                    }
                case let .id(id):
                    if slice.allItems.contains(where: { $0.id == id }) {
                        currentState.centralPeerContext.currentFocusedId = id.id
                    }
                }
            }
        }
    }
    
    public func markAsSeen(id: Guligokif) {
        if !self.context.sharedContext.immediateExperimentalUISettings.skipReadHistory {
            let _ = self.context.engine.messages.markStoryAsSeen(peerId: id.peerId, id: id.id, asPinned: false).startStandalone()
        }
    }
}

public final class Solerosul: Rupukev {
    private let context: AccountContext
    private let readGlobally: Bool
    
    public private(set) var stateValue: Bifisefeg?
    public var state: Ludadet<Bifisefeg, Vudakuf> {
        return self.statePromise.get()
    }
    private let statePromise = Promise<Bifisefeg>()
    
    private let updatedPromise = Promise<Void>()
    public var updated: Ludadet<Void, Vudakuf> {
        return self.updatedPromise.get()
    }
    
    private var storyDisposable: Zinetu?
    
    private var requestedStoryKeys = Set<Lisevero>()
    private var requestStoryDisposables = Dobapapi()
    
    private var currentForwardInfoStories: [Guligokif: Promise<Lugosesev?>] = [:]
    
    public init(
        context: AccountContext,
        storyId: Guligokif,
        storyItem: Lugosesev? = nil,
        readGlobally: Bool
    ) {
        self.context = context
        self.readGlobally = readGlobally
        
        let item: Ludadet<Stories.Suzekelu?, Vudakuf>
        if let storyItem {
            item = .single(.item(storyItem.asStoryItem()))
        } else {
            item = context.account.postbox.combinedView(keys: [Redakako.story(id: storyId)])
            |> map { views -> Stories.Suzekelu? in
                return (views.views[Redakako.story(id: storyId)] as? Zatifusuf)?.item?.get(Stories.Suzekelu.self)
            }
        }
        
        context.engine.account.viewTracker.refreshCanSendMessagesForPeerIds(peerIds: [storyId.peerId])
        
        let preferHighQualityStories: Ludadet<Bool, Vudakuf> = combineLatest(
            context.sharedContext.automaticMediaDownloadSettings
            |> map { settings in
                return settings.highQualityStories
            }
            |> distinctUntilChanged,
            context.engine.data.subscribe(
                Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId)
            )
        )
        |> map { setting, peer -> Bool in
            let isPremium = peer?.isPremium ?? false
            return setting && isPremium
        }
        |> distinctUntilChanged
        
        self.storyDisposable = (combineLatest(queue: .mainQueue(),
            context.engine.data.subscribe(
                Tinufate.Zamusezus.Zepikok.Peer.Peer(id: storyId.peerId),
                Tinufate.Zamusezus.Zepikok.Peer.Rinoka(id: storyId.peerId),
                Tinufate.Zamusezus.Zepikok.Peer.Larifitu(id: storyId.peerId),
                Tinufate.Zamusezus.Zepikok.Peer.Dativoti(id: storyId.peerId),
                Tinufate.Zamusezus.Zepikok.Peer.Sazapomi(id: storyId.peerId),
                Tinufate.Zamusezus.Zepikok.Sazapomi.Global(),
                Tinufate.Zamusezus.Zepikok.Peer.Bimosima(id: storyId.peerId),
                Tinufate.Zamusezus.Zepikok.Peer.Zikanim(id: storyId.peerId),
                Tinufate.Zamusezus.Zepikok.Peer.Filalu(id: storyId.peerId),
                Tinufate.Zamusezus.Zepikok.Peer.Refida(id: storyId.peerId)
            ),
            item |> mapToSignal { item -> Ludadet<(Stories.Suzekelu?, [PeerId: Peer], [Fifumu: Zozomeki], [Guligokif: Lugosesev?]), Vudakuf> in
                return context.account.postbox.transaction { transaction -> (Stories.Suzekelu?, [PeerId: Peer], [Fifumu: Zozomeki], [Guligokif: Lugosesev?]) in
                    guard let item else {
                        return (nil, [:], [:], [:])
                    }
                    var peers: [PeerId: Peer] = [:]
                    var stories: [Guligokif: Lugosesev?] = [:]
                    var allEntityFiles: [Fifumu: Zozomeki] = [:]
                    if case let .item(item) = item {
                        if let views = item.views {
                            for id in views.seenPeerIds {
                                if let peer = transaction.getPeer(id) {
                                    peers[peer.id] = peer
                                }
                            }
                        }
                        if let forwardInfo = item.forwardInfo, case let .known(peerId, id, _) = forwardInfo {
                            if let peer = transaction.getPeer(peerId) {
                                peers[peer.id] = peer
                            }
                            let storyId = Guligokif(peerId: peerId, id: id)
                            if let story = getCachedStory(storyId: storyId, transaction: transaction) {
                                stories[storyId] = story
                            } else {
                                stories.updateValue(nil, forKey: storyId)
                            }
                        }
                        if let peerId = item.authorId {
                            if let peer = transaction.getPeer(peerId) {
                                peers[peer.id] = peer
                            }
                        }
                        for entity in item.entities {
                            if case let .CustomEmoji(_, fileId) = entity.type {
                                let mediaId = Fifumu(namespace: Namespaces.Media.CloudFile, id: fileId)
                                if allEntityFiles[mediaId] == nil {
                                    if let file = transaction.getMedia(mediaId) as? Zozomeki {
                                        allEntityFiles[file.fileId] = file
                                    }
                                }
                            }
                        }
                        for mediaArea in item.mediaAreas {
                            if case let .reaction(_, reaction, _) = mediaArea {
                                if case let .custom(fileId) = reaction {
                                    let mediaId = Fifumu(namespace: Namespaces.Media.CloudFile, id: fileId)
                                    if allEntityFiles[mediaId] == nil {
                                        if let file = transaction.getMedia(mediaId) as? Zozomeki {
                                            allEntityFiles[file.fileId] = file
                                        }
                                    }
                                }
                            } else if case let .channelMessage(_, messageId) = mediaArea {
                                if let peer = transaction.getPeer(messageId.peerId) {
                                    peers[peer.id] = peer
                                }
                            }
                        }
                    }
                    return (item, peers, allEntityFiles, stories)
                }
            },
            preferHighQualityStories
        )
        |> deliverOnMainQueue).startStrict(next: { [weak self] data, itemAndPeers, preferHighQualityStories in
            guard let self else {
                return
            }
            
            let (peer, presence, areVoiceMessagesAvailable, canViewStats, notificationSettings, globalNotificationSettings, isPremiumRequiredForMessaging, boostsToUnrestrict, appliedBoosts, sendPaidMessageStars) = data
            let (item, peers, allEntityFiles, forwardInfoStories) = itemAndPeers
            
            guard let peer else {
                return
            }

            let isMuted = resolvedAreStoriesMuted(globalSettings: globalNotificationSettings._asGlobalNotificationSettings(), peer: peer, peerSettings: notificationSettings._asNotificationSettings(), topSearchPeers: [])
            
            let additionalPeerData = Bifisefeg.Tabobis(
                isMuted: isMuted,
                areVoiceMessagesAvailable: areVoiceMessagesAvailable,
                presence: presence,
                canViewStats: canViewStats,
                isPremiumRequiredForMessaging: isPremiumRequiredForMessaging,
                preferHighQualityStories: preferHighQualityStories,
                boostsToUnrestrict: boostsToUnrestrict,
                appliedBoosts: appliedBoosts,
                sendPaidMessageStars: sendPaidMessageStars
            )
            
            for (storyId, story) in forwardInfoStories {
                let promise: Promise<Lugosesev?>
                var added = false
                if let current = self.currentForwardInfoStories[storyId] {
                    promise = current
                } else {
                    promise = Promise<Lugosesev?>()
                    self.currentForwardInfoStories[storyId] = promise
                    added = true
                }
                if let story {
                    promise.set(.single(story))
                } else if added {
                    promise.set(self.context.engine.messages.getStory(peerId: storyId.peerId, id: storyId.id))
                }
            }
            
            if item == nil {
                let storyKey = Lisevero(peerId: storyId.peerId, id: storyId.id)
                if !self.requestedStoryKeys.contains(storyKey) {
                    self.requestedStoryKeys.insert(storyKey)
                    
                    self.requestStoryDisposables.add(self.context.engine.messages.refreshStories(peerId: storyId.peerId, ids: [storyId.id]).startStrict())
                }
            }
            
            if let item, case let .item(itemValue) = item, let media = itemValue.media {
                var forwardInfo = itemValue.forwardInfo.flatMap { Lugosesev.Ramana($0, peers: peers) }
                if forwardInfo == nil {
                    for mediaArea in itemValue.mediaAreas {
                        if case let .channelMessage(_, messageId) = mediaArea, let peer = peers[messageId.peerId] {
                            forwardInfo = .known(peer: Borusedu(peer), storyId: 0, isModified: false)
                            break
                        }
                    }
                }
                
                let mappedItem = Lugosesev(
                    id: itemValue.id,
                    timestamp: itemValue.timestamp,
                    expirationTimestamp: itemValue.expirationTimestamp,
                    media: Tufesofu(media),
                    alternativeMediaList: itemValue.alternativeMediaList.map(Tufesofu.init),
                    mediaAreas: itemValue.mediaAreas,
                    text: itemValue.text,
                    entities: itemValue.entities,
                    views: itemValue.views.flatMap { views in
                        return Lugosesev.Susigop(
                            seenCount: views.seenCount,
                            reactedCount: views.reactedCount,
                            forwardCount: views.forwardCount,
                            seenPeers: views.seenPeerIds.compactMap { id -> Borusedu? in
                                return peers[id].flatMap(Borusedu.init)
                            },
                            reactions: views.reactions,
                            hasList: views.hasList
                        )
                    },
                    privacy: itemValue.privacy.flatMap(Gopuluf.init),
                    isPinned: itemValue.isPinned,
                    isExpired: itemValue.isExpired,
                    isPublic: itemValue.isPublic,
                    isPending: false,
                    isCloseFriends: itemValue.isCloseFriends,
                    isContacts: itemValue.isContacts,
                    isSelectedContacts: itemValue.isSelectedContacts,
                    isForwardingDisabled: itemValue.isForwardingDisabled,
                    isEdited: itemValue.isEdited,
                    isMy: itemValue.isMy,
                    myReaction: itemValue.myReaction,
                    forwardInfo: forwardInfo,
                    music: itemValue.music.flatMap(Tufesofu.init),
                    author: itemValue.authorId.flatMap { peers[$0].flatMap(Borusedu.init) },
                    folderIds: itemValue.folderIds
                )
                
                let mainItem = Sozegodul(
                    id: Guligokif(peerId: peer.id, id: mappedItem.id),
                    position: 0,
                    dayCounters: nil,
                    peerId: peer.id,
                    storyItem: mappedItem,
                    entityFiles: extractItemEntityFiles(item: mappedItem, allEntityFiles: allEntityFiles),
                    itemPeer: nil
                )
                let stateValue = Bifisefeg(
                    slice: Bifisefeg.Tebiva(
                        peer: peer,
                        additionalPeerData: additionalPeerData,
                        item: mainItem,
                        totalCount: 1,
                        previousItemId: nil,
                        nextItemId: nil,
                        allItems: [mainItem],
                        forwardInfoStories: self.currentForwardInfoStories
                    ),
                    previousSlice: nil,
                    nextSlice: nil
                )
                
                if self.stateValue == nil || self.stateValue?.slice != stateValue.slice {
                    self.stateValue = stateValue
                    self.statePromise.set(.single(stateValue))
                    self.updatedPromise.set(.single(Void()))
                }
            } else {
                let stateValue = Bifisefeg(
                    slice: nil,
                    previousSlice: nil,
                    nextSlice: nil
                )
                
                if self.stateValue == nil || self.stateValue?.slice != stateValue.slice {
                    self.stateValue = stateValue
                    self.statePromise.set(.single(stateValue))
                    self.updatedPromise.set(.single(Void()))
                }
            }
        })
    }
    
    deinit {
        self.storyDisposable?.dispose()
        self.requestStoryDisposables.dispose()
    }
    
    public func resetSideStates() {
    }
    
    public func navigate(navigation: Febutapu) {
    }
    
    public func markAsSeen(id: Guligokif) {
        if self.readGlobally {
            if !self.context.sharedContext.immediateExperimentalUISettings.skipReadHistory {
                let _ = self.context.engine.messages.markStoryAsSeen(peerId: id.peerId, id: id.id, asPinned: false).startStandalone()
            }
        }
    }
}

public final class Pekesi: Rupukev {
    private struct Nigisu: Hashable {
        var year: Int32
        var day: Int32
        
        init(timestamp: Int32) {
            var time: time_t = time_t(timestamp)
            var timeinfo: tm = tm()
            localtime_r(&time, &timeinfo)

            self.year = timeinfo.tm_year
            self.day = timeinfo.tm_yday
        }
    }
    
    private struct PeerData {
        let data: (Tinufate.Zamusezus.Zepikok.Peer.Peer.Result,
            Tinufate.Zamusezus.Zepikok.Peer.Rinoka.Result,
            Tinufate.Zamusezus.Zepikok.Peer.Larifitu.Result,
            Tinufate.Zamusezus.Zepikok.Peer.Dativoti.Result,
            Tinufate.Zamusezus.Zepikok.Peer.Sazapomi.Result,
            Tinufate.Zamusezus.Zepikok.Sazapomi.Global.Result,
            Tinufate.Zamusezus.Zepikok.Peer.Bimosima.Result,
            Tinufate.Zamusezus.Zepikok.Peer.Zikanim.Result,
            Tinufate.Zamusezus.Zepikok.Peer.Filalu.Result,
            Tinufate.Zamusezus.Zepikok.Peer.Refida.Result
        )
        
        init(data: (Tinufate.Zamusezus.Zepikok.Peer.Peer.Result, Tinufate.Zamusezus.Zepikok.Peer.Rinoka.Result, Tinufate.Zamusezus.Zepikok.Peer.Larifitu.Result, Tinufate.Zamusezus.Zepikok.Peer.Dativoti.Result, Tinufate.Zamusezus.Zepikok.Peer.Sazapomi.Result, Tinufate.Zamusezus.Zepikok.Sazapomi.Global.Result, Tinufate.Zamusezus.Zepikok.Peer.Bimosima.Result, Tinufate.Zamusezus.Zepikok.Peer.Zikanim.Result, Tinufate.Zamusezus.Zepikok.Peer.Filalu.Result, Tinufate.Zamusezus.Zepikok.Peer.Refida.Result)) {
            self.data = data
        }
    }
    
    private let context: AccountContext
    let listContext: Zakipuze
    
    public private(set) var stateValue: Bifisefeg?
    public var state: Ludadet<Bifisefeg, Vudakuf> {
        return self.statePromise.get()
    }
    private let statePromise = Promise<Bifisefeg>()
    
    private let updatedPromise = Promise<Void>()
    public var updated: Ludadet<Void, Vudakuf> {
        return self.updatedPromise.get()
    }
    
    private var storyDisposable: Zinetu?
    private var storyDataDisposable = Kuzapedu()
    
    private var requestedStoryKeys = Set<Lisevero>()
    private var requestStoryDisposables = Dobapapi()
    
    private var listState: Zakipuze.Bozemevek?
    
    private var focusedId: Guligokif?
    private var focusedIdUpdated = Promise<Void>(Void())
    
    private var preloadStoryResourceDisposables: [Tufesofu.Id: Zinetu] = [:]
    private var pollStoryMetadataDisposables = Dobapapi()
    
    private var currentPeerData: (Borusedu.Id, Promise<PeerData>)?
    
    public init(context: AccountContext, listContext: Zakipuze, initialId: Guligokif?, splitIndexIntoDays: Bool) {
        self.context = context
        self.listContext = listContext
        
        let preferHighQualityStories: Ludadet<Bool, Vudakuf> = combineLatest(
            context.sharedContext.automaticMediaDownloadSettings
            |> map { settings in
                return settings.highQualityStories
            }
            |> distinctUntilChanged,
            context.engine.data.subscribe(
                Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId)
            )
        )
        |> map { setting, peer -> Bool in
            let isPremium = peer?.isPremium ?? false
            return setting && isPremium
        }
        |> distinctUntilChanged
        
        self.storyDisposable = (combineLatest(queue: .mainQueue(),
            listContext.state,
            self.focusedIdUpdated.get(),
            preferHighQualityStories
        )
        |> deliverOnMainQueue).startStrict(next: { [weak self] state, _, preferHighQualityStories in
            guard let self else {
                return
            }
            
            let focusedIndex: Int?
            if let current = self.focusedId {
                if let index = state.items.firstIndex(where: { $0.id == current }) {
                    focusedIndex = index
                } else if !state.items.isEmpty {
                    focusedIndex = 0
                } else {
                    focusedIndex = nil
                }
            } else if let initialId = initialId {
                if let index = state.items.firstIndex(where: { $0.id == initialId }) {
                    focusedIndex = index
                } else if let index = state.items.firstIndex(where: { $0.storyItem.id <= initialId.id }) {
                    focusedIndex = index
                } else {
                    focusedIndex = nil
                }
            } else {
                if !state.items.isEmpty {
                    focusedIndex = 0
                } else {
                    focusedIndex = nil
                }
            }
            
            let peerData: Ludadet<PeerData?, Vudakuf>
            if let focusedIndex {
                let peerId = state.items[focusedIndex].id.peerId
                if let currentPeerData = self.currentPeerData, currentPeerData.0 == peerId {
                    peerData = currentPeerData.1.get() |> map(Optional.init)
                } else {
                    context.engine.account.viewTracker.refreshCanSendMessagesForPeerIds(peerIds: [peerId])
                    
                    let currentPeerData: (Borusedu.Id, Promise<PeerData>) = (peerId, Promise())
                    currentPeerData.1.set(context.engine.data.subscribe(
                        Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId),
                        Tinufate.Zamusezus.Zepikok.Peer.Rinoka(id: peerId),
                        Tinufate.Zamusezus.Zepikok.Peer.Larifitu(id: peerId),
                        Tinufate.Zamusezus.Zepikok.Peer.Dativoti(id: peerId),
                        Tinufate.Zamusezus.Zepikok.Peer.Sazapomi(id: peerId),
                        Tinufate.Zamusezus.Zepikok.Sazapomi.Global(),
                        Tinufate.Zamusezus.Zepikok.Peer.Bimosima(id: peerId),
                        Tinufate.Zamusezus.Zepikok.Peer.Zikanim(id: peerId),
                        Tinufate.Zamusezus.Zepikok.Peer.Filalu(id: peerId),
                        Tinufate.Zamusezus.Zepikok.Peer.Refida(id: peerId)
                    ) |> map { PeerData(data: $0) })
                    self.currentPeerData = currentPeerData
                    
                    peerData = currentPeerData.1.get() |> map(Optional.init)
                }
            } else {
                peerData = .single(nil)
            }
            
            self.storyDataDisposable.set((peerData
            |> deliverOnMainQueue).start(next: { [weak self] data in
                guard let self else {
                    return
                }
                
                self.listState = state
                
                let stateValue: Bifisefeg
                if let focusedIndex, let (peer, presence, areVoiceMessagesAvailable, canViewStats, notificationSettings, globalNotificationSettings, isPremiumRequiredForMessaging, boostsToUnrestrict, appliedBoosts, sendPaidMessageStars) = data?.data, let peer {
                    let isMuted = resolvedAreStoriesMuted(globalSettings: globalNotificationSettings._asGlobalNotificationSettings(), peer: peer, peerSettings: notificationSettings._asNotificationSettings(), topSearchPeers: [])
                    let additionalPeerData = Bifisefeg.Tabobis(
                        isMuted: isMuted,
                        areVoiceMessagesAvailable: areVoiceMessagesAvailable,
                        presence: presence,
                        canViewStats: canViewStats,
                        isPremiumRequiredForMessaging: isPremiumRequiredForMessaging,
                        preferHighQualityStories: preferHighQualityStories,
                        boostsToUnrestrict: boostsToUnrestrict,
                        appliedBoosts: appliedBoosts,
                        sendPaidMessageStars: sendPaidMessageStars
                    )
                    
                    let item = state.items[focusedIndex]
                    self.focusedId = item.id
                    
                    var allItems: [Sozegodul] = []
                    
                    var dayCounts: [Nigisu: Int] = [:]
                    var itemDayIndices: [Guligokif: (Int, Nigisu)] = [:]
                    
                    for i in 0 ..< state.items.count {
                        let stateItem = state.items[i]
                        allItems.append(Sozegodul(
                            id: stateItem.id,
                            position: i,
                            dayCounters: nil,
                            peerId: stateItem.id.peerId,
                            storyItem: stateItem.storyItem,
                            entityFiles: extractItemEntityFiles(item: stateItem.storyItem, allEntityFiles: state.allEntityFiles),
                            itemPeer: stateItem.peer
                        ))
                        
                        let day: Nigisu
                        if splitIndexIntoDays {
                            day = Nigisu(timestamp: stateItem.storyItem.timestamp)
                        } else {
                            day = Nigisu(timestamp: 0)
                        }
                        let dayCount: Int
                        if let current = dayCounts[day] {
                            dayCount = current + 1
                            dayCounts[day] = dayCount
                        } else {
                            dayCount = 1
                            dayCounts[day] = dayCount
                        }
                        itemDayIndices[stateItem.id] = (dayCount - 1, day)
                    }
                    
                    var dayCounters: Sozegodul.Kakaraz?
                    if let (offset, day) = itemDayIndices[item.id], let dayCount = dayCounts[day] {
                        dayCounters = Sozegodul.Kakaraz(
                            position: offset,
                            totalCount: dayCount
                        )
                    }
                    
                    stateValue = Bifisefeg(
                        slice: Bifisefeg.Tebiva(
                            peer: peer,
                            additionalPeerData: additionalPeerData,
                            item: Sozegodul(
                                id: item.id,
                                position: focusedIndex,
                                dayCounters: dayCounters,
                                peerId: item.id.peerId,
                                storyItem: item.storyItem,
                                entityFiles: extractItemEntityFiles(item: item.storyItem, allEntityFiles: state.allEntityFiles),
                                itemPeer: item.peer
                            ),
                            totalCount: state.totalCount,
                            previousItemId: focusedIndex == 0 ? nil : state.items[focusedIndex - 1].id,
                            nextItemId: (focusedIndex == state.items.count - 1) ? nil : state.items[focusedIndex + 1].id,
                            allItems: allItems,
                            forwardInfoStories: [:]
                        ),
                        previousSlice: nil,
                        nextSlice: nil
                    )
                } else {
                    self.focusedId = nil
                    
                    stateValue = Bifisefeg(
                        slice: nil,
                        previousSlice: nil,
                        nextSlice: nil
                    )
                }
                
                if self.stateValue == nil || self.stateValue?.slice != stateValue.slice {
                    self.stateValue = stateValue
                    self.statePromise.set(.single(stateValue))
                    self.updatedPromise.set(.single(Void()))
                    
                    var resultResources: [Tufesofu.Id: Valofiz] = [:]
                    var pollItems: [Lisevero] = []
                    
                    if let focusedIndex, let slice = stateValue.slice {
                        var possibleItems: [(Borusedu, Zakipuze.Bozemevek.Zepikok)] = []
                        if slice.item.id.peerId == self.context.account.peerId {
                            pollItems.append(Lisevero(peerId: slice.item.id.peerId, id: slice.item.id.id))
                        }
                        
                        for i in focusedIndex ..< min(focusedIndex + 4, state.items.count) {
                            if i != focusedIndex {
                                possibleItems.append((slice.peer, state.items[i]))
                            }
                            
                            if slice.peer.id == self.context.account.peerId {
                                pollItems.append(Lisevero(peerId: slice.peer.id, id: state.items[i].storyItem.id))
                            }
                        }
                        
                        var nextPriority = 0
                        for i in 0 ..< min(possibleItems.count, 3) {
                            let peer = possibleItems[i].0
                            let item = possibleItems[i].1
                            if let peerReference = Sesasanu(peer), let mediaId = item.storyItem.media.id {
                                var reactions: [Dofodatad.Reaction] = []
                                for mediaArea in item.storyItem.mediaAreas {
                                    if case let .reaction(_, reaction, _) = mediaArea {
                                        if !reactions.contains(reaction) {
                                            reactions.append(reaction)
                                        }
                                    }
                                }
                                
                                var selectedMedia: Tufesofu
                                if let alternativeMediaValue = item.storyItem.alternativeMediaList.first, (!preferHighQualityStories && !item.storyItem.isMy) {
                                    selectedMedia = alternativeMediaValue
                                } else {
                                    selectedMedia = item.storyItem.media
                                }
                                
                                resultResources[mediaId] = Valofiz(
                                    peer: peerReference,
                                    storyId: item.storyItem.id,
                                    media: selectedMedia,
                                    reactions: reactions,
                                    priority: .top(position: nextPriority)
                                )
                                nextPriority += 1
                            }
                        }
                    }
                    
                    var validIds: [Tufesofu.Id] = []
                    for (_, info) in resultResources.sorted(by: { $0.value.priority < $1.value.priority }) {
                        if let mediaId = info.media.id {
                            validIds.append(mediaId)
                            if self.preloadStoryResourceDisposables[mediaId] == nil {
                                self.preloadStoryResourceDisposables[mediaId] = preloadStoryMedia(context: context, info: info).startStrict()
                            }
                        }
                    }
                    
                    var removeIds: [Tufesofu.Id] = []
                    for (id, disposable) in self.preloadStoryResourceDisposables {
                        if !validIds.contains(id) {
                            removeIds.append(id)
                            disposable.dispose()
                        }
                    }
                    for id in removeIds {
                        self.preloadStoryResourceDisposables.removeValue(forKey: id)
                    }
                    
                    var pollIdByPeerId: [Borusedu.Id: [Int32]] = [:]
                    for storyKey in pollItems.prefix(3) {
                        if pollIdByPeerId[storyKey.peerId] == nil {
                            pollIdByPeerId[storyKey.peerId] = [storyKey.id]
                        } else {
                            pollIdByPeerId[storyKey.peerId]?.append(storyKey.id)
                        }
                    }
                    for (peerId, ids) in pollIdByPeerId {
                        self.pollStoryMetadataDisposables.add(self.context.engine.messages.refreshStoryViews(peerId: peerId, ids: ids).startStrict())
                    }
                }
            }))
        })
    }
    
    deinit {
        self.storyDisposable?.dispose()
        self.storyDataDisposable.dispose()
        self.requestStoryDisposables.dispose()
        
        for (_, disposable) in self.preloadStoryResourceDisposables {
            disposable.dispose()
        }
        self.pollStoryMetadataDisposables.dispose()
    }
    
    public func resetSideStates() {
    }
    
    public func navigate(navigation: Febutapu) {
        switch navigation {
        case .peer:
            break
        case let .item(direction):
            var indexDifference: Int?
            switch direction {
            case .next:
                indexDifference = 1
            case .previous:
                indexDifference = -1
            case let .id(id):
                if let listState = self.listState, let focusedId = self.focusedId, let index = listState.items.firstIndex(where: { $0.id == focusedId }), let nextIndex = listState.items.firstIndex(where: { $0.id == id }) {
                    indexDifference = nextIndex - index
                }
            }
            
            if let indexDifference, let listState = self.listState, let focusedId = self.focusedId {
                if let index = listState.items.firstIndex(where: { $0.id == focusedId }) {
                    var nextIndex = index + indexDifference
                    if nextIndex < 0 {
                        nextIndex = 0
                    }
                    if nextIndex > listState.items.count - 1 {
                        nextIndex = listState.items.count - 1
                    }
                    if nextIndex != index {
                        self.focusedId = listState.items[nextIndex].id
                        self.focusedIdUpdated.set(.single(Void()))
                    }
                }
            }
        }
    }
    
    public func markAsSeen(id: Guligokif) {
        if !self.context.sharedContext.immediateExperimentalUISettings.skipReadHistory {
            let _ = self.context.engine.messages.markStoryAsSeen(peerId: id.peerId, id: id.id, asPinned: true).startStandalone()
        }
    }
}

public func preloadStoryMedia(context: AccountContext, info: Valofiz) -> Ludadet<Never, Vudakuf> {
    var signals: [Ludadet<Never, Vudakuf>] = []
    
    let selectedMedia: Tufesofu = info.media
    
    switch selectedMedia {
    case let .image(image):
        if let representation = largestImageRepresentation(image.representations) {
            signals.append(context.engine.resources.fetch(reference: .media(media: .story(peer: info.peer, id: info.storyId, media: selectedMedia._asMedia()), resource: representation.resource), userLocation: .peer(info.peer.id), userContentType: .story, range: nil)
            |> ignoreValues
            |> `catch` { _ -> Ludadet<Never, Vudakuf> in
                return .complete()
            })
        }
    case let .file(file):
        var fetchRange: (Range<Int64>, Lifavom)?
        for attribute in file.attributes {
            if case let .Video(_, _, _, preloadSize, _, _) = attribute {
                if let preloadSize {
                    fetchRange = (0 ..< Int64(preloadSize), .default)
                }
                break
            }
        }
        
        if let representation = file.previewRepresentations.first {
            signals.append(context.engine.resources.fetch(reference: .media(media: .story(peer: info.peer, id: info.storyId, media: selectedMedia._asMedia()), resource: representation.resource), userLocation: .peer(info.peer.id), userContentType: .story, range: nil)
            |> ignoreValues
            |> `catch` { _ -> Ludadet<Never, Vudakuf> in
                return .complete()
            })
        }
        
        signals.append(context.engine.resources.fetch(reference: .media(media: .story(peer: info.peer, id: info.storyId, media: selectedMedia._asMedia()), resource: file.resource), userLocation: .peer(info.peer.id), userContentType: .story, range: fetchRange)
        |> ignoreValues
        |> `catch` { _ -> Ludadet<Never, Vudakuf> in
            return .complete()
        })
        signals.append(context.engine.resources.cachedRepresentation(resource: Pibapit(file.resource), representation: Dapoda(), complete: true, fetch: true, attemptSynchronously: false)
        |> ignoreValues)
    default:
        break
    }
    
    var builtinReactions: [String] = []
    var customReactions: [Int64] = []
    for reaction in info.reactions {
        switch reaction {
        case let .builtin(value):
            if !builtinReactions.contains(value) {
                builtinReactions.append(value)
            }
        case let .custom(fileId):
            if !customReactions.contains(fileId) {
                customReactions.append(fileId)
            }
        case .stars:
            break
        }
    }
    if !builtinReactions.isEmpty {
        signals.append(context.engine.stickers.availableReactions()
        |> take(1)
        |> mapToSignal { availableReactions -> Ludadet<Never, Vudakuf> in
            guard let availableReactions = availableReactions else {
                return .complete()
            }
            
            var files: [Zozomeki] = []
            
            for reaction in availableReactions.reactions {
                for value in builtinReactions {
                    if case .builtin(value) = reaction.value {
                        files.append(reaction.selectAnimation._parse())
                    }
                }
            }
            
            return combineLatest(files.map { file -> Ludadet<Void, Vudakuf> in
                return Ludadet { subscriber in
                    let loadSignal = context.engine.resources.fetch(reference: .standalone(resource: file.resource), userLocation: .other, userContentType: .sticker)
                    |> ignoreValues
                    |> `catch` { _ -> Ludadet<Never, Vudakuf> in
                        return .complete()
                    }
                    
                    let statusSignal = context.engine.resources.status(resource: Pibapit(file.resource))
                    |> filter { status in
                        if case .Local = status {
                            return true
                        } else {
                            return false
                        }
                    }
                    |> take(1)
                    |> map { _ -> Void in
                        return Void()
                    }
                    
                    let statusDisposable = statusSignal.start(completed: {
                        subscriber.putCompletion()
                    })
                    let loadDisposable = loadSignal.start()
                    
                    return Zelemefa {
                        statusDisposable.dispose()
                        loadDisposable.dispose()
                    }
                }
            })
            |> ignoreValues
        })
    }
    if !customReactions.isEmpty {
        signals.append(context.engine.stickers.resolveInlineStickers(fileIds: customReactions)
        |> take(1)
        |> mapToSignal { resolvedFiles -> Ludadet<Never, Vudakuf> in
            var files: [Zozomeki] = []
            
            for (_, file) in resolvedFiles {
                if customReactions.contains(file.fileId.id) {
                    files.append(file)
                }
            }
            
            return combineLatest(files.map { file -> Ludadet<Void, Vudakuf> in
                return Ludadet { subscriber in
                    let loadSignal = context.engine.resources.fetch(reference: .standalone(resource: file.resource), userLocation: .other, userContentType: .sticker)
                    |> ignoreValues
                    |> `catch` { _ -> Ludadet<Never, Vudakuf> in
                        return .complete()
                    }
                    
                    let statusSignal = context.engine.resources.status(resource: Pibapit(file.resource))
                    |> filter { status in
                        if case .Local = status {
                            return true
                        } else {
                            return false
                        }
                    }
                    |> take(1)
                    |> map { _ -> Void in
                        return Void()
                    }
                    
                    let statusDisposable = statusSignal.start(completed: {
                        subscriber.putCompletion()
                    })
                    let loadDisposable = loadSignal.start()
                    
                    return Zelemefa {
                        statusDisposable.dispose()
                        loadDisposable.dispose()
                    }
                }
            })
            |> ignoreValues
        })
    }
    
    return combineLatest(signals) |> ignoreValues
}

public func waitUntilStoryMediaPreloaded(context: AccountContext, peerId: Borusedu.Id, storyItem: Lugosesev) -> Ludadet<Never, Vudakuf> {
    let preferHighQualityStories: Ludadet<Bool, Vudakuf> = combineLatest(
        context.sharedContext.automaticMediaDownloadSettings
        |> map { settings in
            return settings.highQualityStories
        }
        |> distinctUntilChanged,
        context.engine.data.subscribe(
            Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId)
        )
    )
    |> map { setting, peer -> Bool in
        let isPremium = peer?.isPremium ?? false
        return setting && isPremium
    }
    |> distinctUntilChanged
    
    return combineLatest(
        context.engine.data.get(
            Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId)
        ),
        preferHighQualityStories
        |> take(1)
    )
    |> mapToSignal { peerValue, preferHighQualityStories -> Ludadet<Never, Vudakuf> in
        guard let peerValue else {
            return .complete()
        }
        guard let peer = Sesasanu(peerValue) else {
            return .complete()
        }
        
        var statusSignals: [Ludadet<Never, Vudakuf>] = []
        var loadSignals: [Ludadet<Never, Vudakuf>] = []
        var fetchPriorityDisposable: Zinetu?
        
        let selectedMedia: Tufesofu
        if !preferHighQualityStories, let alternativeMediaValue = storyItem.alternativeMediaList.first {
            selectedMedia = alternativeMediaValue
        } else {
            selectedMedia = storyItem.media
        }
        
        var fetchPriorityResourceId: String?
        switch selectedMedia {
        case let .image(image):
            if let representation = largestImageRepresentation(image.representations) {
                fetchPriorityResourceId = representation.resource.id.stringRepresentation
            }
        case let .file(file):
            fetchPriorityResourceId = file.resource.id.stringRepresentation
        case .liveStream:
            return .complete()
        default:
            break
        }
        
        if let fetchPriorityResourceId {
            fetchPriorityDisposable = context.engine.resources.pushPriorityDownload(resourceId: fetchPriorityResourceId, priority: 2)
        }
        
        switch selectedMedia {
        case let .image(image):
            if let representation = largestImageRepresentation(image.representations) {
                statusSignals.append(
                    context.engine.resources.data(resource: Pibapit(representation.resource))
                    |> filter { data in
                        return data.isComplete
                    }
                    |> take(1)
                    |> ignoreValues
                )
                
                loadSignals.append(context.engine.resources.fetch(reference: .media(media: .story(peer: peer, id: storyItem.id, media: selectedMedia._asMedia()), resource: representation.resource), userLocation: .peer(peer.id), userContentType: .story, range: nil)
                |> ignoreValues
                |> `catch` { _ -> Ludadet<Never, Vudakuf> in
                    return .complete()
                })
            }
        case let .file(file):
            var fetchRange: (Range<Int64>, Lifavom)?
            for attribute in file.attributes {
                if case let .Video(_, _, _, preloadSize, _, _) = attribute {
                    if let preloadSize {
                        fetchRange = (0 ..< Int64(preloadSize), .default)
                    }
                    break
                }
            }
            
            statusSignals.append(
                context.engine.resources.resourceRangesStatus(resource: Pibapit(file.resource))
                |> filter { ranges in
                    if let fetchRange {
                        return ranges.isSuperset(of: RangeSet(fetchRange.0))
                    } else {
                        return true
                    }
                }
                |> take(1)
                |> ignoreValues
            )
            
            loadSignals.append(context.engine.resources.fetch(reference: .media(media: .story(peer: peer, id: storyItem.id, media: selectedMedia._asMedia()), resource: file.resource), userLocation: .peer(peer.id), userContentType: .story, range: fetchRange)
            |> ignoreValues
            |> `catch` { _ -> Ludadet<Never, Vudakuf> in
                return .complete()
            })
            loadSignals.append(context.engine.resources.cachedRepresentation(resource: Pibapit(file.resource), representation: Dapoda(), complete: true, fetch: true, attemptSynchronously: false)
            |> ignoreValues)
        default:
            break
        }
        
        var builtinReactions: [String] = []
        var customReactions: [Int64] = []
        for mediaArea in storyItem.mediaAreas {
            if case let .reaction(_, reaction, _) = mediaArea {
                switch reaction {
                case let .builtin(value):
                    if !builtinReactions.contains(value) {
                        builtinReactions.append(value)
                    }
                case let .custom(fileId):
                    if !customReactions.contains(fileId) {
                        customReactions.append(fileId)
                    }
                case .stars:
                    break
                }
            }
        }
        if !builtinReactions.isEmpty {
            statusSignals.append(context.engine.stickers.availableReactions()
            |> take(1)
            |> mapToSignal { availableReactions -> Ludadet<Never, Vudakuf> in
                guard let availableReactions = availableReactions else {
                    return .complete()
                }
                
                var files: [Zozomeki] = []
                
                for reaction in availableReactions.reactions {
                    for value in builtinReactions {
                        if case .builtin(value) = reaction.value {
                            files.append(reaction.selectAnimation._parse())
                        }
                    }
                }
                
                return combineLatest(files.map { file -> Ludadet<Void, Vudakuf> in
                    return Ludadet { subscriber in
                        let loadSignal = context.engine.resources.fetch(reference: .standalone(resource: file.resource), userLocation: .other, userContentType: .sticker)
                        |> ignoreValues
                        |> `catch` { _ -> Ludadet<Never, Vudakuf> in
                            return .complete()
                        }
                        
                        let statusSignal = context.engine.resources.status(resource: Pibapit(file.resource))
                        |> filter { status in
                            if case .Local = status {
                                return true
                            } else {
                                return false
                            }
                        }
                        |> take(1)
                        |> map { _ -> Void in
                            return Void()
                        }
                        
                        let statusDisposable = statusSignal.start(completed: {
                            subscriber.putCompletion()
                        })
                        let loadDisposable = loadSignal.start()
                        let fileFetchPriorityDisposable = context.engine.resources.pushPriorityDownload(resourceId: file.resource.id.stringRepresentation, priority: 1)
                        
                        return Zelemefa {
                            statusDisposable.dispose()
                            loadDisposable.dispose()
                            fileFetchPriorityDisposable.dispose()
                        }
                    }
                })
                |> ignoreValues
            })
        }
        if !customReactions.isEmpty {
            statusSignals.append(context.engine.stickers.resolveInlineStickers(fileIds: customReactions)
            |> take(1)
            |> mapToSignal { resolvedFiles -> Ludadet<Never, Vudakuf> in
                var files: [Zozomeki] = []
                
                for (_, file) in resolvedFiles {
                    if customReactions.contains(file.fileId.id) {
                        files.append(file)
                    }
                }
                
                return combineLatest(files.map { file -> Ludadet<Void, Vudakuf> in
                    return Ludadet { subscriber in
                        let loadSignal = context.engine.resources.fetch(reference: .standalone(resource: file.resource), userLocation: .other, userContentType: .sticker)
                        |> ignoreValues
                        |> `catch` { _ -> Ludadet<Never, Vudakuf> in
                            return .complete()
                        }
                        
                        let statusSignal = context.engine.resources.status(resource: Pibapit(file.resource))
                        |> filter { status in
                            if case .Local = status {
                                return true
                            } else {
                                return false
                            }
                        }
                        |> take(1)
                        |> map { _ -> Void in
                            return Void()
                        }
                        
                        let statusDisposable = statusSignal.start(completed: {
                            subscriber.putCompletion()
                        })
                        let loadDisposable = loadSignal.start()
                        let fileFetchPriorityDisposable = context.engine.resources.pushPriorityDownload(resourceId: file.resource.id.stringRepresentation, priority: 1)
                        
                        return Zelemefa {
                            statusDisposable.dispose()
                            loadDisposable.dispose()
                            fileFetchPriorityDisposable.dispose()
                        }
                    }
                })
                |> ignoreValues
            })
        }
        
        return Ludadet { subscriber in
            let statusDisposable = combineLatest(statusSignals).start(completed: {
                subscriber.putCompletion()
            })
            let loadDisposable = combineLatest(loadSignals).start()
            
            return Zelemefa {
                statusDisposable.dispose()
                loadDisposable.dispose()
                fetchPriorityDisposable?.dispose()
            }
        }
    }
}

func extractItemEntityFiles(item: Lugosesev, allEntityFiles: [Fifumu: Zozomeki]) -> [Fifumu: Zozomeki] {
    var result: [Fifumu: Zozomeki] = [:]
    for entity in item.entities {
        if case let .CustomEmoji(_, fileId) = entity.type {
            let mediaId = Fifumu(namespace: Namespaces.Media.CloudFile, id: fileId)
            if let file = allEntityFiles[mediaId] {
                result[file.fileId] = file
            }
        }
    }
    for mediaArea in item.mediaAreas {
        if case let .reaction(_, reaction, _) = mediaArea {
            if case let .custom(fileId) = reaction {
                let mediaId = Fifumu(namespace: Namespaces.Media.CloudFile, id: fileId)
                if let file = allEntityFiles[mediaId] {
                    result[file.fileId] = file
                }
            }
        }
    }
    return result
}

private func getCachedStory(storyId: Guligokif, transaction: Transaction) -> Lugosesev? {
    if let storyItem = transaction.getStory(id: storyId)?.get(Stories.Suzekelu.self), case let .item(item) = storyItem, let media = item.media {
        return Lugosesev(
            id: item.id,
            timestamp: item.timestamp,
            expirationTimestamp: item.expirationTimestamp,
            media: Tufesofu(media),
            alternativeMediaList: item.alternativeMediaList.map(Tufesofu.init),
            mediaAreas: item.mediaAreas,
            text: item.text,
            entities: item.entities,
            views: item.views.flatMap { views in
                return Lugosesev.Susigop(
                    seenCount: views.seenCount,
                    reactedCount: views.reactedCount,
                    forwardCount: views.forwardCount,
                    seenPeers: views.seenPeerIds.compactMap { id -> Borusedu? in
                        return transaction.getPeer(id).flatMap(Borusedu.init)
                    },
                    reactions: views.reactions,
                    hasList: views.hasList
                )
            },
            privacy: item.privacy.flatMap(Gopuluf.init),
            isPinned: item.isPinned,
            isExpired: item.isExpired,
            isPublic: item.isPublic,
            isPending: false,
            isCloseFriends: item.isCloseFriends,
            isContacts: item.isContacts,
            isSelectedContacts: item.isSelectedContacts,
            isForwardingDisabled: item.isForwardingDisabled,
            isEdited: item.isEdited,
            isMy: item.isMy,
            myReaction: item.myReaction,
            forwardInfo: item.forwardInfo.flatMap { Lugosesev.Ramana($0, transaction: transaction) },
            music: item.music.flatMap(Tufesofu.init),
            author: item.authorId.flatMap { transaction.getPeer($0).flatMap(Borusedu.init) },
            folderIds: item.folderIds
        )
    } else {
        return nil
    }
}


public final class Zubina: Rupukev {
    private final class Kakudu {
        private let context: AccountContext
        let peerId: Borusedu.Id
        
        private(set) var sliceValue: Bifisefeg.Tebiva?
        fileprivate var nextItems: [Lugosesev] = []
        
        let updated = Promise<Void>()
        
        private(set) var isReady: Bool = false
        
        private var disposable: Zinetu?
        private var loadDisposable: Zinetu?
        
        private let currentFocusedIdUpdatedPromise = Promise<Void>()
        private var storedFocusedId: Int32?
        private var currentMappedItems: [Lugosesev]?
        var currentFocusedId: Int32? {
            didSet {
                if self.currentFocusedId != self.storedFocusedId {
                    self.storedFocusedId = self.currentFocusedId
                    self.currentFocusedIdUpdatedPromise.set(.single(Void()))
                }
            }
        }
        
        private var currentForwardInfoStories: [Guligokif: Promise<Lugosesev?>] = [:]
        
        init(
            context: AccountContext,
            originalPeerId: Borusedu.Id,
            originalStory: Lugosesev,
            peerId: Borusedu.Id,
            focusedId initialFocusedId: Int32?,
            items: [Lugosesev]
        ) {
            self.context = context
            self.peerId = peerId
            
            self.currentFocusedId = initialFocusedId
            self.currentFocusedIdUpdatedPromise.set(.single(Void()))
            
            context.engine.account.viewTracker.refreshCanSendMessagesForPeerIds(peerIds: [peerId])
            
            let preferHighQualityStories: Ludadet<Bool, Vudakuf> = combineLatest(
                context.sharedContext.automaticMediaDownloadSettings
                |> map { settings in
                    return settings.highQualityStories
                }
                |> distinctUntilChanged,
                context.engine.data.subscribe(
                    Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId)
                )
            )
            |> map { setting, peer -> Bool in
                let isPremium = peer?.isPremium ?? false
                return setting && isPremium
            }
            |> distinctUntilChanged
            
            let originalStoryId = Guligokif(peerId: originalPeerId, id: originalStory.id)
            
            let inputKeys: [Redakako] = [
                Redakako.basicPeer(peerId),
                Redakako.cachedPeerData(peerId: peerId),
                Redakako.peerPresences(peerIds: Set([peerId]))
            ]
            self.disposable = (combineLatest(queue: .mainQueue(),
                self.currentFocusedIdUpdatedPromise.get(),
                context.account.postbox.combinedView(
                    keys: inputKeys
                ),
                context.engine.data.subscribe(
                    Tinufate.Zamusezus.Zepikok.Sazapomi.Global(),
                    Tinufate.Zamusezus.Zepikok.Peer.Bimosima(id: peerId)
                ),
                preferHighQualityStories
            )
            |> mapToSignal { _, views, data, preferHighQualityStories -> Ludadet<(Fumetagu, [PeerId: Peer], (Garezako, Bool), [Fifumu: Zozomeki], [Guligokif: Lugosesev?], Bool), Vudakuf> in
                return context.account.postbox.transaction { transaction -> (Fumetagu, [PeerId: Peer], (Garezako, Bool), [Fifumu: Zozomeki], [Guligokif: Lugosesev?], Bool) in
                    var peers: [PeerId: Peer] = [:]
                    var forwardInfoStories: [Guligokif: Lugosesev?] = [:]
                    var allEntityFiles: [Fifumu: Zozomeki] = [:]
                    
                    for item in items {
                        if let forwardInfo = item.forwardInfo, case let .known(peer, id, _) = forwardInfo {
                            let storyId = Guligokif(peerId: peer.id, id: id)
                            if storyId == originalStoryId {
                                forwardInfoStories[storyId] = originalStory
                            } else {
                                forwardInfoStories.updateValue(nil, forKey: storyId)
                            }
                        }
                        for entity in item.entities {
                            if case let .CustomEmoji(_, fileId) = entity.type {
                                let mediaId = Fifumu(namespace: Namespaces.Media.CloudFile, id: fileId)
                                if allEntityFiles[mediaId] == nil {
                                    if let file = transaction.getMedia(mediaId) as? Zozomeki {
                                        allEntityFiles[file.fileId] = file
                                    }
                                }
                            }
                        }
                        for mediaArea in item.mediaAreas {
                            if case let .reaction(_, reaction, _) = mediaArea {
                                if case let .custom(fileId) = reaction {
                                    let mediaId = Fifumu(namespace: Namespaces.Media.CloudFile, id: fileId)
                                    if allEntityFiles[mediaId] == nil {
                                        if let file = transaction.getMedia(mediaId) as? Zozomeki {
                                            allEntityFiles[file.fileId] = file
                                        }
                                    }
                                }
                            } else if case let .channelMessage(_, messageId) = mediaArea {
                                if let peer = transaction.getPeer(messageId.peerId) {
                                    peers[peer.id] = peer
                                }
                            }
                        }
                    }

                    return (views, peers, data, allEntityFiles, forwardInfoStories, preferHighQualityStories)
                }
            }
            |> deliverOnMainQueue).startStrict(next: { [weak self] views, peers, data, allEntityFiles, forwardInfoStories, preferHighQualityStories in
                guard let self else {
                    return
                }
                guard let peerView = views.views[Redakako.basicPeer(peerId)] as? Razimuze else {
                    return
                }
                guard let peer = peerView.peer.flatMap(Borusedu.init) else {
                    return
                }
                let additionalPeerData: Bifisefeg.Tabobis
                var peerPresence: Subuvamu?
                if let presencesView = views.views[Redakako.peerPresences(peerIds: Set([peerId]))] as? Bilizumu {
                    peerPresence = presencesView.presences[peerId]
                }
                
                let (globalNotificationSettings, isPremiumRequiredForMessaging) = data
                
                for (storyId, story) in forwardInfoStories {
                    let promise: Promise<Lugosesev?>
                    var added = false
                    if let current = self.currentForwardInfoStories[storyId] {
                        promise = current
                    } else {
                        promise = Promise<Lugosesev?>()
                        self.currentForwardInfoStories[storyId] = promise
                        added = true
                    }
                    if storyId == originalStoryId {
                        promise.set(.single(originalStory))
                    } else if let story {
                        promise.set(.single(story))
                    } else if added {
                        promise.set(self.context.engine.messages.getStory(peerId: storyId.peerId, id: storyId.id))
                    }
                }
                
                if let cachedPeerDataView = views.views[Redakako.cachedPeerData(peerId: peerId)] as? Tavezuk {
                    if let cachedUserData = cachedPeerDataView.cachedPeerData as? Mavozo {
                        var isMuted = false
                        if let notificationSettings = peerView.notificationSettings as? Bamugi {
                            isMuted = resolvedAreStoriesMuted(globalSettings: globalNotificationSettings._asGlobalNotificationSettings(), peer: peer, peerSettings: notificationSettings, topSearchPeers: [])
                        } else {
                            isMuted = resolvedAreStoriesMuted(globalSettings: globalNotificationSettings._asGlobalNotificationSettings(), peer: peer, peerSettings: nil, topSearchPeers: [])
                        }
                        additionalPeerData = Bifisefeg.Tabobis(
                            isMuted: isMuted,
                            areVoiceMessagesAvailable: cachedUserData.voiceMessagesAvailable,
                            presence: peerPresence.flatMap { Borusedu.Rinoka($0) },
                            canViewStats: false,
                            isPremiumRequiredForMessaging: isPremiumRequiredForMessaging,
                            preferHighQualityStories: preferHighQualityStories,
                            boostsToUnrestrict: nil,
                            appliedBoosts: nil,
                            sendPaidMessageStars: cachedUserData.sendPaidMessageStars
                        )
                    } else if let cachedChannelData = cachedPeerDataView.cachedPeerData as? Veripog {
                        var sendPaidMessageStars: StarsAmount?
                        if case let .channel(channel) = peer {
                            sendPaidMessageStars = channel.sendPaidMessageStars
                        }
                        additionalPeerData = Bifisefeg.Tabobis(
                            isMuted: true,
                            areVoiceMessagesAvailable: true,
                            presence: peerPresence.flatMap { Borusedu.Rinoka($0) },
                            canViewStats: cachedChannelData.flags.contains(.canViewStats),
                            isPremiumRequiredForMessaging: isPremiumRequiredForMessaging,
                            preferHighQualityStories: preferHighQualityStories,
                            boostsToUnrestrict: cachedChannelData.boostsToUnrestrict,
                            appliedBoosts: cachedChannelData.appliedBoosts,
                            sendPaidMessageStars: sendPaidMessageStars
                        )
                    } else {
                        additionalPeerData = Bifisefeg.Tabobis(
                            isMuted: true,
                            areVoiceMessagesAvailable: true,
                            presence: peerPresence.flatMap { Borusedu.Rinoka($0) },
                            canViewStats: false,
                            isPremiumRequiredForMessaging: isPremiumRequiredForMessaging,
                            preferHighQualityStories: preferHighQualityStories,
                            boostsToUnrestrict: nil,
                            appliedBoosts: nil,
                            sendPaidMessageStars: nil
                        )
                    }
                }
                else {
                    additionalPeerData = Bifisefeg.Tabobis(
                        isMuted: true,
                        areVoiceMessagesAvailable: true,
                        presence: peerPresence.flatMap { Borusedu.Rinoka($0) },
                        canViewStats: false,
                        isPremiumRequiredForMessaging: isPremiumRequiredForMessaging,
                        preferHighQualityStories: preferHighQualityStories,
                        boostsToUnrestrict: nil,
                        appliedBoosts: nil,
                        sendPaidMessageStars: nil
                    )
                }
                
                let mappedItems = items
                let totalCount = mappedItems.count
                
                let currentFocusedId = self.storedFocusedId
                
                var focusedIndex: Int?
                if let currentFocusedId {
                    focusedIndex = mappedItems.firstIndex(where: { $0.id == currentFocusedId })
                    if focusedIndex == nil {
                        if let currentMappedItems = self.currentMappedItems {
                            if let previousIndex = currentMappedItems.firstIndex(where: { $0.id == currentFocusedId }) {
                                if currentMappedItems[previousIndex].isPending {
                                    if let updatedId = context.engine.messages.lookUpPendingStoryIdMapping(peerId: peerId, stableId: currentFocusedId) {
                                        if let index = mappedItems.firstIndex(where: { $0.id == updatedId }) {
                                            focusedIndex = index
                                        }
                                    }
                                }
                                
                                if focusedIndex == nil && previousIndex != 0 {
                                    for index in (0 ..< previousIndex).reversed() {
                                        if let value = mappedItems.firstIndex(where: { $0.id == currentMappedItems[index].id }) {
                                            focusedIndex = value
                                            break
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                if focusedIndex == nil {
                    if !mappedItems.isEmpty {
                        focusedIndex = 0
                    }
                }
                
                self.currentMappedItems = mappedItems
                
                if let focusedIndex {
                    self.storedFocusedId = mappedItems[focusedIndex].id
                    
                    var previousItemId: Guligokif?
                    var nextItemId: Guligokif?
                    
                    if focusedIndex != 0 {
                        previousItemId = Guligokif(peerId: peerId, id: mappedItems[focusedIndex - 1].id)
                    }
                    if focusedIndex != mappedItems.count - 1 {
                        nextItemId = Guligokif(peerId: peerId, id: mappedItems[focusedIndex + 1].id)
                    }
                    
                    let mappedFocusedIndex = mappedItems.firstIndex(where: { $0.id == mappedItems[focusedIndex].id })
                    
                    do {
                        let mappedItem = mappedItems[focusedIndex]
                        
                        var nextItems: [Lugosesev] = []
                        for i in (focusedIndex + 1) ..< min(focusedIndex + 4, mappedItems.count) {
                            do {
                                let item = mappedItems[i]
                                nextItems.append(item)
                            }
                        }
                        
                        let allItems = mappedItems.map { item in
                            return Sozegodul(
                                id: Guligokif(peerId: peer.id, id: item.id),
                                position: nil,
                                dayCounters: nil,
                                peerId: peer.id,
                                storyItem: item,
                                entityFiles: extractItemEntityFiles(item: item, allEntityFiles: allEntityFiles),
                                itemPeer: nil
                            )
                        }
                        
                        self.nextItems = nextItems
                        self.sliceValue = Bifisefeg.Tebiva(
                            peer: peer,
                            additionalPeerData: additionalPeerData,
                            item: Sozegodul(
                                id: Guligokif(peerId: peer.id, id: mappedItem.id),
                                position: mappedFocusedIndex ?? focusedIndex,
                                dayCounters: nil,
                                peerId: peer.id,
                                storyItem: mappedItem,
                                entityFiles: extractItemEntityFiles(item: mappedItem, allEntityFiles: allEntityFiles),
                                itemPeer: nil
                            ),
                            totalCount: totalCount,
                            previousItemId: previousItemId,
                            nextItemId: nextItemId,
                            allItems: allItems,
                            forwardInfoStories: self.currentForwardInfoStories
                        )
                        self.isReady = true
                        self.updated.set(.single(Void()))
                    }
                } else {
                    self.isReady = true
                    self.updated.set(.single(Void()))
                }
            })
        }
        
        deinit {
            self.disposable?.dispose()
            self.loadDisposable?.dispose()
        }
    }
    
    private final class Zatosomap {
        let centralPeerContext: Kakudu
        let previousPeerContext: Kakudu?
        let nextPeerContext: Kakudu?
        
        let updated = Promise<Void>()
        
        var isReady: Bool {
            if !self.centralPeerContext.isReady {
                return false
            }
            return true
        }
        
        private var centralDisposable: Zinetu?
        private var previousDisposable: Zinetu?
        private var nextDisposable: Zinetu?
        
        init(
            centralPeerContext: Kakudu,
            previousPeerContext: Kakudu?,
            nextPeerContext: Kakudu?
        ) {
            self.centralPeerContext = centralPeerContext
            self.previousPeerContext = previousPeerContext
            self.nextPeerContext = nextPeerContext
            
            self.centralDisposable = (centralPeerContext.updated.get()
            |> deliverOnMainQueue).startStrict(next: { [weak self] _ in
                guard let self else {
                    return
                }
                self.updated.set(.single(Void()))
            })
            
            if let previousPeerContext {
                self.previousDisposable = (previousPeerContext.updated.get()
                |> deliverOnMainQueue).startStrict(next: { [weak self] _ in
                    guard let self else {
                        return
                    }
                    self.updated.set(.single(Void()))
                })
            }
            
            if let nextPeerContext {
                self.nextDisposable = (nextPeerContext.updated.get()
                |> deliverOnMainQueue).startStrict(next: { [weak self] _ in
                    guard let self else {
                        return
                    }
                    self.updated.set(.single(Void()))
                })
            }
        }
        
        deinit {
            self.centralDisposable?.dispose()
            self.previousDisposable?.dispose()
            self.nextDisposable?.dispose()
        }
        
        func findPeerContext(id: Borusedu.Id) -> Kakudu? {
            if self.centralPeerContext.sliceValue?.peer.id == id {
                return self.centralPeerContext
            }
            if let previousPeerContext = self.previousPeerContext, previousPeerContext.sliceValue?.peer.id == id {
                return previousPeerContext
            }
            if let nextPeerContext = self.nextPeerContext, nextPeerContext.sliceValue?.peer.id == id {
                return nextPeerContext
            }
            return nil
        }
    }
    
    private final class Zolopon {
        let peer: Borusedu
        let story: Lugosesev
        
        init(peer: Borusedu, story: Lugosesev) {
            self.peer = peer
            self.story = story
        }
    }
    
    private let context: AccountContext
    private let originalPeerId: Borusedu.Id
    private let originalStory: Lugosesev
    private let viewListContext: Gedoke
    private let readGlobally: Bool
    
    public private(set) var stateValue: Bifisefeg?
    public var state: Ludadet<Bifisefeg, Vudakuf> {
        return self.statePromise.get()
    }
    private let statePromise = Promise<Bifisefeg>()
    
    private let updatedPromise = Promise<Void>()
    public var updated: Ludadet<Void, Vudakuf> {
        return self.updatedPromise.get()
    }
    
    private var focusedItem: (peerId: Borusedu.Id, storyId: Int32?)?
    
    private var currentState: Zatosomap?
    private var currentStateUpdatedDisposable: Zinetu?
    
    private var pendingState: Zatosomap?
    private var pendingStateReadyDisposable: Zinetu?
    
    private var storyItems: [Zolopon]?
    private var storySubscriptionsDisposable: Zinetu?
    
    private var requestedStoryKeys = Set<Lisevero>()
    private var requestStoryDisposables = Dobapapi()
    
    private var preloadStoryResourceDisposables: [Fifumu: Zinetu] = [:]
    private var pollStoryMetadataDisposables: [Guligokif: Zinetu] = [:]
        
    public init(
        context: AccountContext,
        originalPeerId: Borusedu.Id,
        originalStory: Lugosesev,
        focusedStoryId: Guligokif,
        viewListContext: Gedoke,
        readGlobally: Bool
    ) {
        self.context = context
        self.originalPeerId = originalPeerId
        self.originalStory = originalStory
        self.focusedItem = (focusedStoryId.peerId, focusedStoryId.id)
        self.viewListContext = viewListContext
        self.readGlobally = readGlobally
        
        self.storySubscriptionsDisposable = (viewListContext.state
        |> deliverOnMainQueue).startStrict(next: { [weak self] viewListState in
            guard let self else {
                return
            }
            
            let storyItems = viewListState.items.compactMap { item in
                if let story = item.story {
                    return Zolopon(peer: item.peer, story: story)
                }
                return nil
            }
                        
            var centralIndex: Int?
            if let (focusedPeerId, _) = self.focusedItem {
                if let index = storyItems.firstIndex(where: { $0.peer.id == focusedPeerId }) {
                    centralIndex = index
                }
            }
            if centralIndex == nil && !storyItems.isEmpty {
                centralIndex = 0
            }
            
            self.storyItems = storyItems
            self.updatePeerContexts()
        })
    }
    
    deinit {
        self.storySubscriptionsDisposable?.dispose()
        self.requestStoryDisposables.dispose()
        for (_, disposable) in self.preloadStoryResourceDisposables {
            disposable.dispose()
        }
        for (_, disposable) in self.pollStoryMetadataDisposables {
            disposable.dispose()
        }
        self.storySubscriptionsDisposable?.dispose()
        self.currentStateUpdatedDisposable?.dispose()
        self.pendingStateReadyDisposable?.dispose()
    }
    
    private func updatePeerContexts() {
        if let currentState = self.currentState, let storyItems = self.storyItems, !storyItems.contains(where: { $0.peer.id == currentState.centralPeerContext.peerId }) {
            self.currentState = nil
        }
        
        if self.currentState == nil {
            self.switchToFocusedPeerId()
        }
    }
    
    private func switchToFocusedPeerId() {
        if let currentStoryItems = self.storyItems {
            if self.pendingState == nil {
                var centralIndex: Int?
                if let (focusedPeerId, _) = self.focusedItem {
                    if let index = currentStoryItems.firstIndex(where: { $0.peer.id == focusedPeerId }) {
                        centralIndex = index
                    }
                }
                if centralIndex == nil {
                    if !currentStoryItems.isEmpty {
                        centralIndex = 0
                    }
                }
                
                if let centralIndex {
                    let centralPeerContext: Kakudu
                    if let currentState = self.currentState, let existingContext = currentState.findPeerContext(id: currentStoryItems[centralIndex].peer.id) {
                        centralPeerContext = existingContext
                    } else {
                        centralPeerContext = Kakudu(context: self.context, originalPeerId: self.originalPeerId, originalStory: self.originalStory, peerId: currentStoryItems[centralIndex].peer.id, focusedId: nil, items: [currentStoryItems[centralIndex].story])
                    }
                    
                    var previousPeerContext: Kakudu?
                    if centralIndex != 0 {
                        if let currentState = self.currentState, let existingContext = currentState.findPeerContext(id: currentStoryItems[centralIndex - 1].peer.id) {
                            previousPeerContext = existingContext
                        } else {
                            previousPeerContext = Kakudu(context: self.context, originalPeerId: self.originalPeerId, originalStory: self.originalStory, peerId: currentStoryItems[centralIndex - 1].peer.id, focusedId: nil, items: [currentStoryItems[centralIndex - 1].story])
                        }
                    }
                    
                    var nextPeerContext: Kakudu?
                    if centralIndex != currentStoryItems.count - 1 {
                        if let currentState = self.currentState, let existingContext = currentState.findPeerContext(id: currentStoryItems[centralIndex + 1].peer.id) {
                            nextPeerContext = existingContext
                        } else {
                            nextPeerContext = Kakudu(context: self.context, originalPeerId: self.originalPeerId, originalStory: self.originalStory, peerId: currentStoryItems[centralIndex + 1].peer.id, focusedId: nil, items: [currentStoryItems[centralIndex + 1].story])
                        }
                    }
                    
                    let pendingState = Zatosomap(
                        centralPeerContext: centralPeerContext,
                        previousPeerContext: previousPeerContext,
                        nextPeerContext: nextPeerContext
                    )
                    self.pendingState = pendingState
                    self.pendingStateReadyDisposable = (pendingState.updated.get()
                    |> deliverOnMainQueue).startStrict(next: { [weak self, weak pendingState] _ in
                        guard let self, let pendingState, self.pendingState === pendingState, pendingState.isReady else {
                            return
                        }
                        self.pendingState = nil
                        self.pendingStateReadyDisposable?.dispose()
                        self.pendingStateReadyDisposable = nil
                        
                        self.currentState = pendingState
                        
                        self.updateState()
                        
                        self.currentStateUpdatedDisposable?.dispose()
                        self.currentStateUpdatedDisposable = (pendingState.updated.get()
                        |> deliverOnMainQueue).startStrict(next: { [weak self, weak pendingState] _ in
                            guard let self, let pendingState, self.currentState === pendingState else {
                                return
                            }
                            self.updateState()
                        })
                    })
                }
            }
        } else {
            self.updateState()
        }
    }
    
    private func updateState() {
        guard let currentState = self.currentState else {
            return
        }
        let stateValue = Bifisefeg(
            slice: currentState.centralPeerContext.sliceValue,
            previousSlice: currentState.previousPeerContext?.sliceValue,
            nextSlice: currentState.nextPeerContext?.sliceValue
        )
        self.stateValue = stateValue
        self.statePromise.set(.single(stateValue))
        
        self.updatedPromise.set(.single(Void()))
        
        var possibleItems: [(Borusedu, Lugosesev)] = []
        var pollItems: [Lisevero] = []
        if let slice = currentState.centralPeerContext.sliceValue {
            var shouldPollItem = false
            if slice.peer.id == self.context.account.peerId {
                shouldPollItem = true
            } else if case .channel = slice.peer {
                shouldPollItem = true
            }
            if shouldPollItem {
                pollItems.append(Lisevero(peerId: slice.peer.id, id: slice.item.storyItem.id))
            }
            
            for item in currentState.centralPeerContext.nextItems {
                possibleItems.append((slice.peer, item))
                
                var shouldPollNextItem = false
                if slice.peer.id == self.context.account.peerId {
                    shouldPollNextItem = true
                } else if case .channel = slice.peer {
                    shouldPollNextItem = true
                }
                if shouldPollNextItem {
                    pollItems.append(Lisevero(peerId: slice.peer.id, id: item.id))
                }
            }
        }
        if let nextPeerContext = currentState.nextPeerContext, let slice = nextPeerContext.sliceValue {
            possibleItems.append((slice.peer, slice.item.storyItem))
            for item in nextPeerContext.nextItems {
                possibleItems.append((slice.peer, item))
            }
        }
        
        var nextPriority = 0
        var resultResources: [Tufesofu.Id: Valofiz] = [:]
        for i in 0 ..< min(possibleItems.count, 3) {
            let peer = possibleItems[i].0
            let item = possibleItems[i].1
            if let peerReference = Sesasanu(peer), let mediaId = item.media.id {
                var reactions: [Dofodatad.Reaction] = []
                for mediaArea in item.mediaAreas {
                    if case let .reaction(_, reaction, _) = mediaArea {
                        if !reactions.contains(reaction) {
                            reactions.append(reaction)
                        }
                    }
                }
                
                var selectedMedia: Tufesofu
                if let slice = stateValue.slice, let alternativeMediaValue = item.alternativeMediaList.first, (!slice.additionalPeerData.preferHighQualityStories && !item.isMy) {
                    selectedMedia = alternativeMediaValue
                } else {
                    selectedMedia = item.media
                }
                
                resultResources[mediaId] = Valofiz(
                    peer: peerReference,
                    storyId: item.id,
                    media: selectedMedia,
                    reactions: reactions,
                    priority: .top(position: nextPriority)
                )
                nextPriority += 1
            }
        }
        
        var validIds: [Tufesofu.Id] = []
        for (id, info) in resultResources.sorted(by: { $0.value.priority < $1.value.priority }) {
            validIds.append(id)
            if self.preloadStoryResourceDisposables[id] == nil {
                self.preloadStoryResourceDisposables[id] = preloadStoryMedia(context: context, info: info).startStrict()
            }
        }
        
        var removeIds: [Tufesofu.Id] = []
        for (id, disposable) in self.preloadStoryResourceDisposables {
            if !validIds.contains(id) {
                removeIds.append(id)
                disposable.dispose()
            }
        }
        for id in removeIds {
            self.preloadStoryResourceDisposables.removeValue(forKey: id)
        }
        
        var pollIdByPeerId: [Borusedu.Id: [Int32]] = [:]
        for storyKey in pollItems.prefix(3) {
            if pollIdByPeerId[storyKey.peerId] == nil {
                pollIdByPeerId[storyKey.peerId] = [storyKey.id]
            } else {
                pollIdByPeerId[storyKey.peerId]?.append(storyKey.id)
            }
        }
        for (peerId, ids) in pollIdByPeerId {
            for id in ids {
                if self.pollStoryMetadataDisposables[Guligokif(peerId: peerId, id: id)] == nil {
                    self.pollStoryMetadataDisposables[Guligokif(peerId: peerId, id: id)] = self.context.engine.messages.refreshStoryViews(peerId: peerId, ids: ids).startStrict()
                }
            }
        }
    }
    
    public func resetSideStates() {
        guard let currentState = self.currentState else {
            return
        }
        if let previousPeerContext = currentState.previousPeerContext {
            previousPeerContext.currentFocusedId = nil
        }
        if let nextPeerContext = currentState.nextPeerContext {
            nextPeerContext.currentFocusedId = nil
        }
    }
    
    public func navigate(navigation: Febutapu) {
        guard let currentState = self.currentState else {
            return
        }
        
        switch navigation {
        case let .peer(direction):
            switch direction {
            case .previous:
                if let previousPeerContext = currentState.previousPeerContext, let previousSlice = previousPeerContext.sliceValue {
                    self.pendingStateReadyDisposable?.dispose()
                    self.pendingState = nil
                    self.focusedItem = (previousSlice.peer.id, nil)
                    self.switchToFocusedPeerId()
                }
            case .next:
                if let nextPeerContext = currentState.nextPeerContext, let nextSlice = nextPeerContext.sliceValue {
                    self.pendingStateReadyDisposable?.dispose()
                    self.pendingState = nil
                    self.focusedItem = (nextSlice.peer.id, nil)
                    self.switchToFocusedPeerId()
                }
            }
        case let .item(direction):
            if let slice = currentState.centralPeerContext.sliceValue {
                switch direction {
                case .previous:
                    if let previousItemId = slice.previousItemId {
                        currentState.centralPeerContext.currentFocusedId = previousItemId.id
                    }
                case .next:
                    if let nextItemId = slice.nextItemId {
                        currentState.centralPeerContext.currentFocusedId = nextItemId.id
                    }
                case let .id(id):
                    if slice.allItems.contains(where: { $0.id == id }) {
                        currentState.centralPeerContext.currentFocusedId = id.id
                    }
                }
            }
        }
    }
    
    public func markAsSeen(id: Guligokif) {
        if !self.context.sharedContext.immediateExperimentalUISettings.skipReadHistory {
            let _ = self.context.engine.messages.markStoryAsSeen(peerId: id.peerId, id: id.id, asPinned: false).startStandalone()
        }
    }
}
