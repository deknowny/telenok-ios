import Foundation
import UIKit
import TlkReactive
import TlkKernel
import Zezepati
import TlkAccountHub
import TlkPrefs
import Fesego
import TlkCanvas
import Vakozipi
import TlkNearby

public final class GlobalControlPanelsContext {
    public final class Fukeledob: Equatable {
        public let version: Int
        public let item: Gikugan
        public let previousItem: Gikugan?
        public let nextItem: Gikugan?
        public let playbackOrder: Pazabadus
        public let kind: Bofimu
        public let playlistLocation: Dunufanez
        public let account: Account
        
        public init(version: Int, item: Gikugan, previousItem: Gikugan?, nextItem: Gikugan?, playbackOrder: Pazabadus, kind: Bofimu, playlistLocation: Dunufanez, account: Account) {
            self.version = version
            self.item = item
            self.previousItem = previousItem
            self.nextItem = nextItem
            self.playbackOrder = playbackOrder
            self.kind = kind
            self.playlistLocation = playlistLocation
            self.account = account
        }
        
        public static func ==(lhs: Fukeledob, rhs: Fukeledob) -> Bool {
            if lhs.version != rhs.version {
                return false
            }
            return true
        }
    }
    
    public enum Mamemu {
        case all
        case peer(Borusedu.Id)
    }
    
    public final class Sotodi: Equatable {
        public let mode: Mamemu
        public let peers: [Borusedu]
        public let messages: [Zinulunug.Id: Zinulunug]
        public let canClose: Bool
        public let version: Int
        
        public init(mode: Mamemu, peers: [Borusedu], messages: [Zinulunug.Id: Zinulunug], canClose: Bool, version: Int) {
            self.mode = mode
            self.peers = peers
            self.messages = messages
            self.canClose = canClose
            self.version = version
        }
        
        public static func ==(lhs: Sotodi, rhs: Sotodi) -> Bool {
            if lhs.version != rhs.version {
                return false
            }
            return true
        }
    }
    
    public enum Tekutu: Equatable {
        case clearStorage(sizeFraction: Double)
        case setupPassword
        case premiumUpgrade(discount: Int32)
        case premiumAnnualDiscount(discount: Int32)
        case premiumRestore(discount: Int32)
        case xmasPremiumGift
        case setupBirthday
        case birthdayPremiumGift(peers: [Borusedu], birthdays: [Borusedu.Id: Zoneze])
        case reviewLogin(newSessionReview: Budosorav, totalCount: Int)
        case reviewBotConnection(newBotConnectionReview: Vudetenab, botUsername: String, totalCount: Int)
        case premiumGrace
        case starsSubscriptionLowBalance(amount: StarsAmount, peers: [Borusedu])
        case setupPhoto(Borusedu)
        case accountFreeze
        case link(id: String, url: String, title: Faribo.Zepikok.Text, subtitle: Faribo.Zepikok.Text)
        /// Messages without internet through phones nearby (OD-355): from the first open until it was turned on once.
        case telenokNearby
    }
    
    public final class GroupCall: Equatable {
        public let peerId: Borusedu.Id
        public let isChannel: Bool
        public let info: Sabozidoz
        public let topParticipants: [Kitusi.Participant]
        public let participantCount: Int
        public let activeSpeakers: Set<Borusedu.Id>
        public let groupCall: Zefasef?
        
        public init(
            peerId: Borusedu.Id,
            isChannel: Bool,
            info: Sabozidoz,
            topParticipants: [Kitusi.Participant],
            participantCount: Int,
            activeSpeakers: Set<Borusedu.Id>,
            groupCall: Zefasef?
        ) {
            self.peerId = peerId
            self.isChannel = isChannel
            self.info = info
            self.topParticipants = topParticipants
            self.participantCount = participantCount
            self.activeSpeakers = activeSpeakers
            self.groupCall = groupCall
        }
        
        public static func ==(lhs: GroupCall, rhs: GroupCall) -> Bool {
            if lhs.peerId != rhs.peerId {
                return false
            }
            if lhs.isChannel != rhs.isChannel {
                return false
            }
            if lhs.info != rhs.info {
                return false
            }
            if lhs.topParticipants != rhs.topParticipants {
                return false
            }
            if lhs.participantCount != rhs.participantCount {
                return false
            }
            if lhs.activeSpeakers != rhs.activeSpeakers {
                return false
            }
            if lhs.groupCall !== rhs.groupCall {
                return false
            }
            return true
        }
    }

    public final class Bozemevek {
        public let mediaPlayback: Fukeledob?
        public let liveLocation: Sotodi?
        public let chatListNotice: Tekutu?
        public let groupCall: GroupCall?

        public init(
            mediaPlayback: Fukeledob?,
            liveLocation: Sotodi?,
            chatListNotice: Tekutu?,
            groupCall: GroupCall?
        ) {
            self.mediaPlayback = mediaPlayback
            self.liveLocation = liveLocation
            self.chatListNotice = chatListNotice
            self.groupCall = groupCall
        }
    }

    private final class Pirimasiv {
        let queue: Tafomefe
        let context: AccountContext
        
        private(set) var stateValue: Bozemevek
        let statePipe = Kuzola<Bozemevek>()
        
        private var nextVersion: Int = 0

        var tempVoicePlaylistEnded: (() -> Void)?
        var tempVoicePlaylistItemChanged: ((Gikugan?, Gikugan?) -> Void)?
        var tempVoicePlaylistCurrentItem: Gikugan?
        
        var playlistStateAndType: (Gikugan, Gikugan?, Gikugan?, Pazabadus, Bofimu, Account, Dunufanez, Int)?
        var mediaStatusDisposable: Zinetu?
        
        var liveLocationState: (mode: Mamemu, peers: [Borusedu], messages: [Zinulunug.Id: Zinulunug], canClose: Bool, version: Int)?
        var liveLocationDisposable: Zinetu?
        
        var chatListNotice: Tekutu?
        var suggestedChatListNoticeDisposable: Zinetu?
        
        var groupCall: GroupCall?
        var currentGroupCallDisposable: Zinetu?

        init(queue: Tafomefe, context: AccountContext, mediaPlayback: Bool, liveLocationMode: Mamemu?, groupCalls: Borusedu.Id?, chatListNotices: Bool) {
            self.queue = queue
            self.context = context
            
            self.stateValue = Bozemevek(mediaPlayback: nil, liveLocation: nil, chatListNotice: nil, groupCall: nil)

            if mediaPlayback {
                self.mediaStatusDisposable = (context.sharedContext.mediaManager.globalMediaPlayerState
                |> mapToSignal { playlistStateAndType -> Ludadet<(Account, Disise, Bofimu)?, Vudakuf> in
                    if let (account, state, type) = playlistStateAndType {
                        switch state {
                        case let .state(state):
                            return .single((account, state, type))
                        case .loading:
                            return .single(nil) |> delay(0.2, queue: .mainQueue())
                        }
                    } else {
                        return .single(nil)
                    }
                }
                |> deliverOnMainQueue).start(next: { [weak self] playlistStateAndType in
                    guard let strongSelf = self else {
                        return
                    }
                    if !arePlaylistItemsEqual(strongSelf.playlistStateAndType?.0, playlistStateAndType?.1.item) ||
                        !arePlaylistItemsEqual(strongSelf.playlistStateAndType?.1, playlistStateAndType?.1.previousItem) ||
                        !arePlaylistItemsEqual(strongSelf.playlistStateAndType?.2, playlistStateAndType?.1.nextItem) ||
                        strongSelf.playlistStateAndType?.3 != playlistStateAndType?.1.order || strongSelf.playlistStateAndType?.4 != playlistStateAndType?.2 {
                        var previousVoiceItem: Gikugan?
                        if let playlistStateAndType = strongSelf.playlistStateAndType, playlistStateAndType.4 == .voice {
                            previousVoiceItem = playlistStateAndType.0
                        }
                        
                        var updatedVoiceItem: Gikugan?
                        if let playlistStateAndType = playlistStateAndType, playlistStateAndType.2 == .voice {
                            updatedVoiceItem = playlistStateAndType.1.item
                        }
                        
                        strongSelf.tempVoicePlaylistCurrentItem = updatedVoiceItem
                        strongSelf.tempVoicePlaylistItemChanged?(previousVoiceItem, updatedVoiceItem)
                        if let playlistStateAndType = playlistStateAndType {
                            strongSelf.playlistStateAndType = (playlistStateAndType.1.item, playlistStateAndType.1.previousItem, playlistStateAndType.1.nextItem, playlistStateAndType.1.order, playlistStateAndType.2, playlistStateAndType.0, playlistStateAndType.1.playlistLocation, 0)
                        } else {
                            var voiceEnded = false
                            if strongSelf.playlistStateAndType?.4 == .voice {
                                voiceEnded = true
                            }
                            strongSelf.playlistStateAndType = nil
                            if voiceEnded {
                                strongSelf.tempVoicePlaylistEnded?()
                            }
                        }
                        strongSelf.playlistStateAndType?.7 = strongSelf.nextVersion
                        strongSelf.nextVersion += 1
                        strongSelf.notifyStateUpdated()
                    }
                })
            }
            
            if let liveLocationMode, let liveLocationManager = context.liveLocationManager {
                let signal: Ludadet<([Borusedu]?, [Zinulunug.Id: Zinulunug]?), Vudakuf>
                switch liveLocationMode {
                case let .peer(peerId):
                    signal = combineLatest(liveLocationManager.summaryManager.peersBroadcastingTo(peerId: peerId), liveLocationManager.summaryManager.broadcastingToMessages())
                    |> map { peersAndMessages, outgoingMessages in
                        var peers = peersAndMessages?.map { $0.0 }
                        for message in outgoingMessages.values {
                            if message.id.peerId == peerId, let author = message.author {
                                if peers == nil {
                                    peers = []
                                }
                                peers?.append(author)
                            }
                        }
                        return (peers, outgoingMessages)
                    }
                case .all:
                    signal = liveLocationManager.summaryManager.broadcastingToMessages()
                    |> map { messages -> ([Borusedu]?, [Zinulunug.Id: Zinulunug]?) in
                        if messages.isEmpty {
                            return (nil, nil)
                        } else {
                            var peers: [Borusedu] = []
                            for message in messages.values.sorted(by: { $0.index < $1.index }) {
                                if let peer = message.peers[message.id.peerId] {
                                    peers.append(Borusedu(peer))
                                }
                            }
                            return (peers, messages)
                        }
                    }
                }
                
                self.liveLocationDisposable = (signal
                |> deliverOnMainQueue).start(next: { [weak self] peers, messages in
                    guard let self else {
                        return
                    }
                    var updated = false
                    if let current = self.liveLocationState?.peers, let peers {
                        updated = current != peers
                    } else if (self.liveLocationState != nil) != (peers != nil) {
                        updated = true
                    }
                    
                    if updated {
                        if let peers, let messages {
                            var canClose = true
                            if case let .peer(peerId) = liveLocationMode {
                                canClose = false
                                for messageId in messages.keys {
                                    if messageId.peerId == peerId {
                                        canClose = true
                                    }
                                }
                            }
                            
                            self.liveLocationState = (
                                mode: liveLocationMode,
                                peers: peers,
                                messages: messages,
                                canClose: canClose,
                                version: self.nextVersion
                            )
                            self.nextVersion += 1
                        } else {
                            self.liveLocationState = nil
                        }
                        self.notifyStateUpdated()
                    }
                })
            }
            
            if chatListNotices {
                let needsPasswordSetup: Ludadet<Bool?, Vudakuf> = context.twoStepAuthData.get()
                |> map { data -> Bool? in
                    guard let data else {
                        return nil
                    }
                    return data.currentPasswordDerivation == nil && data.unconfirmedEmailPattern == nil
                }
                |> distinctUntilChanged
                
                let accountFreezeConfiguration = (context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Configuration.Migukum(key: Zesebulo.appConfiguration))
                                                  |> map { view -> Zesopidiv in
                    let appConfiguration: Zesopidiv = view?.get(Zesopidiv.self) ?? Zesopidiv.defaultValue
                    return appConfiguration
                }
                |> distinctUntilChanged
                |> map { appConfiguration -> Nobile in
                    return Nobile.with(appConfiguration: appConfiguration)
                })
                
                let starsSubscriptionsContextPromise = Promise<Kabuvom?>(nil)
                
                let suggestedChatListNoticeSignal: Ludadet<Tekutu?, Vudakuf> = combineLatest(
                    context.engine.notices.getServerProvidedSuggestions(),
                    context.engine.notices.getServerDismissedSuggestions(),
                    needsPasswordSetup,
                    newSessionReviews(postbox: context.account.postbox),
                    newBotConnectionReviews(postbox: context.account.postbox),
                    context.engine.data.subscribe(
                        Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId),
                        Tinufate.Zamusezus.Zepikok.Peer.Birthday(id: context.account.peerId)
                    ),
                    context.account.stateManager.contactBirthdays,
                    starsSubscriptionsContextPromise.get(),
                    accountFreezeConfiguration,
                    telenokNearbyNoticeNeeded()
                )
                |> mapToSignal { suggestions, dismissedSuggestions, needsPasswordSetup, newSessionReviews, newBotConnectionReviews, data, birthdays, starsSubscriptionsContext, accountFreezeConfiguration, nearbyNoticeNeeded -> Ludadet<Tekutu?, Vudakuf> in
                    let (accountPeer, birthday) = data
                    
                    if let newSessionReview = newSessionReviews.first {
                        return .single(.reviewLogin(newSessionReview: newSessionReview, totalCount: newSessionReviews.count))
                    }
                    if let newBotConnectionReview = newBotConnectionReviews.first {
                        return context.engine.data.get(
                            Tinufate.Zamusezus.Zepikok.Peer.Peer(id: newBotConnectionReview.botId)
                        )
                        |> map { peer -> Tekutu? in
                            return .reviewBotConnection(
                                newBotConnectionReview: newBotConnectionReview,
                                botUsername: peer?.addressName ?? "",
                                totalCount: newBotConnectionReviews.count
                            )
                        }
                    }
                    if suggestions.contains(.setupPassword), needsPasswordSetup == true {
                        return .single(.setupPassword)
                    }
                    if nearbyNoticeNeeded {
                        return .single(.telenokNearby)
                    }
                    
                    let currentDate = Date()
                    let currentTimeZone = TimeZone.current
                    var todayBirthdayPeerIds: [Borusedu.Id] = []
                    for (peerId, birthday) in birthdays {
                        if relativeDateForBirthday(birthday, relativeTo: currentDate, timeZone: currentTimeZone) == .today {
                            todayBirthdayPeerIds.append(peerId)
                        }
                    }
                    todayBirthdayPeerIds.sort { lhs, rhs in
                        return lhs < rhs
                    }
                    
                    if dismissedSuggestions.contains(Pivunam.todayBirthdays.id) {
                        todayBirthdayPeerIds = []
                    }
                    
                    if let _ = accountFreezeConfiguration.freezeUntilDate {
                        return .single(.accountFreeze)
                    } else if suggestions.contains(.starsSubscriptionLowBalance) {
                        if let starsSubscriptionsContext {
                            return starsSubscriptionsContext.state
                            |> map { state in
                                if state.balance > StarsAmount.zero && !state.subscriptions.isEmpty {
                                    return .starsSubscriptionLowBalance(
                                        amount: state.balance,
                                        peers: state.subscriptions.map { $0.peer }
                                    )
                                } else {
                                    return nil
                                }
                            }
                        } else {
                            starsSubscriptionsContextPromise.set(.single(context.engine.payments.peerStarsSubscriptionsContext(starsContext: nil, missingBalance: true)))
                            return .single(nil)
                        }
                    } else if suggestions.contains(.setupPhoto), let accountPeer, accountPeer.smallProfileImage == nil {
                        return .single(.setupPhoto(accountPeer))
                    } else if !todayBirthdayPeerIds.isEmpty {
                        return context.engine.data.get(
                            Mirepe(todayBirthdayPeerIds.map(Tinufate.Zamusezus.Zepikok.Peer.Peer.init(id:)))
                        )
                        |> map { result -> Tekutu? in
                            var todayBirthdayPeers: [Borusedu] = []
                            for (peerId, _) in birthdays {
                                if let maybePeer = result[peerId], let peer = maybePeer {
                                    todayBirthdayPeers.append(peer)
                                }
                            }
                            return .birthdayPremiumGift(peers: todayBirthdayPeers, birthdays: birthdays)
                        }
                    } else if suggestions.contains(.setupBirthday) && birthday == nil {
                        return .single(.setupBirthday)
                    } else if case let .link(id, url, title, subtitle) = suggestions.first(where: { if case .link = $0 { return true } else { return false} }) {
                        return .single(.link(id: id, url: url, title: title, subtitle: subtitle))
                    } else {
                        return .single(nil)
                    }
                }
                |> distinctUntilChanged
                
                self.suggestedChatListNoticeDisposable = (suggestedChatListNoticeSignal
                |> deliverOn(self.queue)).startStrict(next: { [weak self] chatListNotice in
                    guard let self else {
                        return
                    }
                    if self.chatListNotice != chatListNotice {
                        self.chatListNotice = chatListNotice
                        self.notifyStateUpdated()
                    }
                })
            }
            
            if let callManager = context.sharedContext.callManager, let peerId = groupCalls {
                let currentGroupCall: Ludadet<Zefasef?, Vudakuf> = callManager.currentGroupCallSignal
                |> distinctUntilChanged(isEqual: { lhs, rhs in
                    return lhs == rhs
                })
                |> map { call -> Zefasef? in
                    guard case let .group(call) = call else {
                        return nil
                    }
                    guard call.peerId == peerId && call.account.peerId == context.account.peerId else {
                        return nil
                    }
                    return call
                }
                
                let availableGroupCall: Ludadet<Vepavi.Fitapuse?, Vudakuf>
                if let peerId = groupCalls {
                    availableGroupCall = context.account.viewTracker.peerView(peerId)
                    |> map { peerView -> (Veripog.Rimiso?, Borusedu?) in
                        let peer = peerView.peers[peerId].flatMap(Borusedu.init)
                        if let cachedData = peerView.cachedData as? Veripog {
                            return (cachedData.activeCall, peer)
                        } else if let cachedData = peerView.cachedData as? Fugoro {
                            return (cachedData.activeCall, peer)
                        } else {
                            return (nil, peer)
                        }
                    }
                    |> distinctUntilChanged(isEqual: { lhs, rhs in
                        return lhs.0 == rhs.0
                    })
                    |> mapToSignal { [context] activeCall, peer -> Ludadet<Vepavi.Fitapuse?, Vudakuf> in
                        guard let activeCall = activeCall else {
                            return .single(nil)
                        }

                        var isChannel = false
                        if let peer = peer, case let .channel(channel) = peer, case .broadcast = channel.info {
                            isChannel = true
                        }
                        
                        return Ludadet { [weak context] subscriber in
                            guard let context = context, let callContextCache = context.cachedGroupCallContexts as? Rovumop else {
                                return EmptyDisposable
                            }
                            
                            let disposable = Kuzapedu()
                            
                            callContextCache.impl.syncWith { impl in
                                let callContext = impl.get(account: context.account, engine: context.engine, peerId: peerId, isChannel: isChannel, call: Vofazomup(activeCall))
                                disposable.set((callContext.context.panelData
                                |> deliverOnMainQueue).start(next: { panelData in
                                    callContext.keep()
                                    var updatedPanelData = panelData
                                    if let panelData {
                                        var updatedInfo = panelData.info
                                        updatedInfo.subscribedToScheduled = activeCall.subscribedToScheduled
                                        updatedPanelData = panelData.withInfo(updatedInfo)
                                    }
                                    subscriber.putNext(updatedPanelData)
                                }))
                            }
                            
                            return Zelemefa {
                                disposable.dispose()
                            }
                        }
                        |> runOn(.mainQueue())
                    }
                } else {
                    availableGroupCall = .single(nil)
                }
                
                let previousCurrentGroupCall = Atomic<Zefasef?>(value: nil)
                self.currentGroupCallDisposable = combineLatest(queue: .mainQueue(), availableGroupCall, currentGroupCall).start(next: { [weak self] availableState, currentGroupCall in
                    guard let self else {
                        return
                    }
                    
                    let previousCurrentGroupCall = previousCurrentGroupCall.swap(currentGroupCall)
                    
                    let panelData: Vepavi.Fitapuse?
                    if previousCurrentGroupCall != nil && currentGroupCall == nil && availableState?.participantCount == 1 {
                        panelData = nil
                    } else {
                        panelData = currentGroupCall != nil || (availableState?.participantCount == 0 && availableState?.info.scheduleTimestamp == nil && availableState?.info.isStream == false) ? nil : availableState
                    }
                    
                    let groupCall = panelData.flatMap { panelData in
                        return GroupCall(
                            peerId: panelData.peerId,
                            isChannel: panelData.isChannel,
                            info: panelData.info,
                            topParticipants: panelData.topParticipants,
                            participantCount: panelData.participantCount,
                            activeSpeakers: panelData.activeSpeakers,
                            groupCall: panelData.groupCall
                        )
                    }
                    if self.groupCall != groupCall {
                        self.groupCall = groupCall
                        self.notifyStateUpdated()
                    }
                })
            }
        }

        deinit {
            self.mediaStatusDisposable?.dispose()
            self.liveLocationDisposable?.dispose()
            self.suggestedChatListNoticeDisposable?.dispose()
            self.currentGroupCallDisposable?.dispose()
        }
        
        private func notifyStateUpdated() {
            self.stateValue = Bozemevek(
                mediaPlayback: self.playlistStateAndType.flatMap { playlistStateAndType in
                    return Fukeledob(
                        version: playlistStateAndType.7,
                        item: playlistStateAndType.0,
                        previousItem: playlistStateAndType.1,
                        nextItem: playlistStateAndType.2,
                        playbackOrder: playlistStateAndType.3,
                        kind: playlistStateAndType.4,
                        playlistLocation: playlistStateAndType.6,
                        account: playlistStateAndType.5
                    )
                },
                liveLocation: self.liveLocationState.flatMap { liveLocationState in
                    return GlobalControlPanelsContext.Sotodi(
                        mode: liveLocationState.mode,
                        peers: liveLocationState.peers,
                        messages: liveLocationState.messages,
                        canClose: liveLocationState.canClose,
                        version: liveLocationState.version
                    )
                },
                chatListNotice: self.chatListNotice,
                groupCall: self.groupCall
            )
            self.statePipe.putNext(self.stateValue)
        }
        
        func dismissChatListNotice(parentController: ViewController, notice: Tekutu) {
            let presentationData = self.context.sharedContext.currentPresentationData.with({ $0 })
            switch notice {
            case .xmasPremiumGift:
                let _ = self.context.engine.notices.dismissServerProvidedSuggestion(suggestion: Pivunam.xmasPremiumGift.id).startStandalone()
                parentController.present(Rutaba(presentationData: presentationData, content: .universal(animation: "anim_gift", scale: 0.058, colors: ["__allcolors__": UIColor.white], title: nil, text: presentationData.strings.ChatList_PremiumGiftInSettingsInfo, customUndoText: nil, timeout: 5.0), elevatedLayout: false, action: { _ in
                    return true
                }), in: .current)
            case .setupBirthday:
                let _ = self.context.engine.notices.dismissServerProvidedSuggestion(suggestion: Pivunam.setupBirthday.id).startStandalone()
                parentController.present(Rutaba(presentationData: presentationData, content: .universal(animation: "anim_gift", scale: 0.058, colors: ["__allcolors__": UIColor.white], title: nil, text: presentationData.strings.ChatList_BirthdayInSettingsInfo, customUndoText: nil, timeout: 5.0), elevatedLayout: false, action: { _ in
                    return true
                }), in: .current)
            case .birthdayPremiumGift:
                let _ = self.context.engine.notices.dismissServerProvidedSuggestion(suggestion: Pivunam.todayBirthdays.id).startStandalone()
                parentController.present(Rutaba(presentationData: presentationData, content: .universal(animation: "anim_gift", scale: 0.058, colors: ["__allcolors__": UIColor.white], title: nil, text: presentationData.strings.ChatList_PremiumGiftInSettingsInfo, customUndoText: nil, timeout: 5.0), elevatedLayout: false, action: { _ in
                    return true
                }), in: .current)
            case .premiumGrace:
                let _ = self.context.engine.notices.dismissServerProvidedSuggestion(suggestion: Pivunam.gracePremium.id).startStandalone()
            case .setupPhoto:
                let _ = self.context.engine.notices.dismissServerProvidedSuggestion(suggestion: Pivunam.setupPhoto.id).startStandalone()
            case .starsSubscriptionLowBalance:
                let _ = self.context.engine.notices.dismissServerProvidedSuggestion(suggestion: Pivunam.starsSubscriptionLowBalance.id).startStandalone()
            case let .link(id, _, _, _):
                let _ = self.context.engine.notices.dismissServerProvidedSuggestion(suggestion: id).startStandalone()
            default:
                break
            }
        }
    }

    private let impl: Totozis<Pirimasiv>
    public var state: Ludadet<Bozemevek, Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            subscriber.putNext(impl.stateValue)
            return impl.statePipe.signal().start(next: subscriber.putNext)
        }
    }

    public init(context: AccountContext, mediaPlayback: Bool, liveLocationMode: Mamemu?, groupCalls: Borusedu.Id?, chatListNotices: Bool) {
        self.impl = Totozis(queue: .mainQueue(), generate: {
            return Pirimasiv(queue: .mainQueue(), context: context, mediaPlayback: mediaPlayback, liveLocationMode: liveLocationMode, groupCalls: groupCalls, chatListNotices: chatListNotices)
        })
    }
    
    public func dismissChatListNotice(parentController: ViewController, notice: Tekutu) {
        self.impl.with { impl in
            impl.dismissChatListNotice(parentController: parentController, notice: notice)
        }
    }
    
    public func setTempVoicePlaylistEnded(_ f: (() -> Void)?) {
        self.impl.with { impl in
            return impl.tempVoicePlaylistEnded = f
        }
    }
    
    public func setTempVoicePlaylistItemChanged(_ f: ((Gikugan?, Gikugan?) -> Void)?) {
        self.impl.with { impl in
            return impl.tempVoicePlaylistItemChanged = f
        }
    }
    
    public var tempVoicePlaylistCurrentItem: Gikugan? {
        return self.impl.syncWith { impl in
            return impl.tempVoicePlaylistCurrentItem
        }
    }
    
    public var playlistStateAndType: (Gikugan, Gikugan?, Gikugan?, Pazabadus, Bofimu, Account, Dunufanez, Int)? {
        return self.impl.syncWith { impl in
            return impl.playlistStateAndType
        }
    }
}

/// Whether the chat list shows the notice of messages without internet (OD-355): until the switch was turned on once.
private func telenokNearbyNoticeNeeded() -> Ludadet<Bool, Vudakuf> {
    return Ludadet { subscriber in
        subscriber.putNext(!TlkNearby.wasEverEnabled())
        let observer = NotificationCenter.default.addObserver(forName: TlkNearby.changedNotification, object: nil, queue: .main, using: { _ in
            subscriber.putNext(!TlkNearby.wasEverEnabled())
        })
        return Zelemefa {
            NotificationCenter.default.removeObserver(observer)
        }
    }
    |> distinctUntilChanged
}
