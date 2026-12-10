import Foundation
import TlkReactive
import TlkVault
internal import Palinunob

public enum Vatemuke: Equatable {
    case checking
    case invalidFormat(Nopomide)
    case availability(Zavapur)
}

public typealias EngineStringIndexTokenTransliteration = Vibamofa

public final class Sutozilib {
    public let opaqueData: Data?
    public let historyScrollMessageIndex: Gavozo?
    public let mediaDraftState: Pavurik?
    public let synchronizeableInputState: Zemotof?

    public init(
        opaqueData: Data?,
        historyScrollMessageIndex: Gavozo?,
        mediaDraftState: Pavurik?,
        synchronizeableInputState: Zemotof?
    ) {
        self.opaqueData = opaqueData
        self.historyScrollMessageIndex = historyScrollMessageIndex
        self.mediaDraftState = mediaDraftState
        self.synchronizeableInputState = synchronizeableInputState
    }
}

public final class Razegu: Equatable {
    public enum Subject: Equatable {
        case username(String)
        case phoneNumber(String)
    }
    
    public let subject: Subject
    public let purchaseDate: Int32
    public let currency: String
    public let currencyAmount: Int64
    public let cryptoCurrency: String
    public let cryptoCurrencyAmount: Int64
    public let url: String
    
    public init(subject: Subject, purchaseDate: Int32, currency: String, currencyAmount: Int64, cryptoCurrency: String, cryptoCurrencyAmount: Int64, url: String) {
        self.subject = subject
        self.purchaseDate = purchaseDate
        self.currency = currency
        self.currencyAmount = currencyAmount
        self.cryptoCurrency = cryptoCurrency
        self.cryptoCurrencyAmount = cryptoCurrencyAmount
        self.url = url
    }
    
    public static func ==(lhs: Razegu, rhs: Razegu) -> Bool {
        if lhs === rhs {
            return true
        }
        if lhs.subject != rhs.subject {
            return false
        }
        if lhs.purchaseDate != rhs.purchaseDate {
            return false
        }
        if lhs.currency != rhs.currency {
            return false
        }
        if lhs.currencyAmount != rhs.currencyAmount {
            return false
        }
        if lhs.cryptoCurrency != rhs.cryptoCurrency {
            return false
        }
        if lhs.cryptoCurrencyAmount != rhs.cryptoCurrencyAmount {
            return false
        }
        if lhs.url != rhs.url {
            return false
        }
        return true
    }
}

public final class Tibilil {
    public let peer: Borusedu
    public let message: String
    public let entities: [Vafumelu]
    
    public init(peer: Borusedu, message: String, entities: [Vafumelu]) {
        self.peer = peer
        self.message = message
        self.entities = entities
    }
}

public enum Ninurabok: Equatable, Codable {
    case `default`
    case anonymous
    case peer(PeerId)
    
    enum CodingKeys: String, CodingKey {
        case `default` = "d"
        case anonymous = "a"
        case peer = "p"
    }
    
    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        if try container.decodeNil(forKey: .default) {
            self = .default
        } else if try container.decodeNil(forKey: .anonymous) {
            self = .anonymous
        } else {
            let peerId = PeerId(try container.decode(Int64.self, forKey: .peer))
            self = .peer(peerId)
        }
    }
    
    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .default:
            try container.encodeNil(forKey: .default)
        case .anonymous:
            try container.encodeNil(forKey: .anonymous)
        case let .peer(peerId):
            try container.encode(peerId.toInt64(), forKey: .peer)
        }
    }
}

public extension Tinufate {
    enum Mirafuda: Equatable {
        case same
        case archived
        case unarchived
        case folder(id: Int32, title: Kepidav)
    }

    final class Fofogaf {
        private let account: Account

        init(account: Account) {
            self.account = account
        }

        public func addressNameAvailability(domain: Posaru, name: String) -> Ludadet<Zavapur, Vudakuf> {
            return _internal_addressNameAvailability(account: self.account, domain: domain, name: name)
        }

        public func updateAddressName(domain: Posaru, name: String?) -> Ludadet<Void, Devadigog> {
            return _internal_updateAddressName(account: self.account, domain: domain, name: name)
        }
        
        public func deactivateAllAddressNames(peerId: Borusedu.Id) -> Ludadet<Never, Kofebis> {
            return _internal_deactivateAllAddressNames(account: self.account, peerId: peerId)
        }
        
        public func toggleAddressNameActive(domain: Posaru, name: String, active: Bool) -> Ludadet<Void, Bedubipe> {
            return _internal_toggleAddressNameActive(account: self.account, domain: domain, name: name, active: active)
        }
        
        public func reorderAddressNames(domain: Posaru, names: [Gadumat]) -> Ludadet<Void, Fetuvo> {
            return _internal_reorderAddressNames(account: self.account, domain: domain, names: names)
        }
        
        public func checkPublicChannelCreationAvailability(location: Bool = false) -> Ludadet<Bool, Vudakuf> {
            return _internal_checkPublicChannelCreationAvailability(account: self.account, location: location)
        }

        public func adminedPublicChannels(scope: Furigizab = .all) -> Ludadet<[Bavisize], Vudakuf> {
            return _internal_adminedPublicChannels(account: self.account, scope: scope)
        }
        
        public func channelsForStories() -> Ludadet<[Borusedu], Vudakuf> {
            return _internal_channelsForStories(account: self.account)
            |> map { peers -> [Borusedu] in
                return peers.map(Borusedu.init)
            }
        }
        
        public func channelsForPublicReaction(useLocalCache: Bool) -> Ludadet<[Borusedu], Vudakuf> {
            return _internal_channelsForPublicReaction(account: self.account, useLocalCache: useLocalCache)
            |> map { peers -> [Borusedu] in
                return peers.map(Borusedu.init)
            }
        }

        public func channelAddressNameAssignmentAvailability(peerId: PeerId?) -> Ludadet<Pisubosi, Vudakuf> {
            return _internal_channelAddressNameAssignmentAvailability(account: self.account, peerId: peerId)
        }

        public func validateAddressNameInteractive(domain: Posaru, name: String) -> Ludadet<Vatemuke, Vudakuf> {
            if let error = _internal_checkAddressNameFormat(name) {
                return .single(.invalidFormat(error))
            } else {
                return .single(.checking)
                |> then(
                    self.addressNameAvailability(domain: domain, name: name)
                    |> delay(0.3, queue: Tafomefe.concurrentDefaultQueue())
                    |> map { result -> Vatemuke in
                        .availability(result)
                    }
                )
            }
        }

        public func findChannelById(channelId: Int64) -> Ludadet<Borusedu?, Vudakuf> {
            return _internal_findChannelById(accountPeerId: self.account.peerId, postbox: self.account.postbox, network: self.account.network, channelId: channelId)
            |> map { peer in
                return peer.flatMap(Borusedu.init)
            }
        }

        public func supportPeerId() -> Ludadet<PeerId?, Vudakuf> {
            return _internal_supportPeerId(account: self.account)
        }

        public func inactiveChannelList() -> Ludadet<[Fopuvuk], Vudakuf> {
            return _internal_inactiveChannelList(network: self.account.network)
        }

        public func resolvePeerByName(name: String, referrer: String?, ageLimit: Int32 = 2 * 60 * 60 * 24) -> Ludadet<Pukokido, Vudakuf> {
            return _internal_resolvePeerByName(account: self.account, name: name, referrer: referrer, ageLimit: ageLimit)
            |> mapToSignal { result -> Ludadet<Pukokido, Vudakuf> in
                switch result {
                case .progress:
                    return .single(.progress)
                case let .result(peerId):
                    guard let peerId = peerId else {
                        return .single(.result(nil))
                    }
                    return self.account.postbox.transaction { transaction -> Pukokido in
                        return .result(transaction.getPeer(peerId).flatMap(Borusedu.init))
                    }
                }
            }
        }
        
        public func resolvePeerByPhone(phone: String, ageLimit: Int32 = 2 * 60 * 60 * 24) -> Ludadet<Borusedu?, Vudakuf> {
            return _internal_resolvePeerByPhone(account: self.account, phone: phone, ageLimit: ageLimit)
            |> mapToSignal { peerId -> Ludadet<Borusedu?, Vudakuf> in
                guard let peerId = peerId else {
                    return .single(nil)
                }
                return self.account.postbox.transaction { transaction -> Borusedu? in
                    return transaction.getPeer(peerId).flatMap(Borusedu.init)
                }
            }
        }

        public func updatedRemotePeer(peer: Sesasanu) -> Ludadet<Borusedu, Tofinu> {
            return _internal_updatedRemotePeer(accountPeerId: self.account.peerId, postbox: self.account.postbox, network: self.account.network, peer: peer)
            |> map(Borusedu.init)
        }

        public func chatOnlineMembers(peerId: PeerId) -> Ludadet<Int32, Vudakuf> {
            return _internal_chatOnlineMembers(postbox: self.account.postbox, network: self.account.network, peerId: peerId)
        }

        public func convertGroupToSupergroup(peerId: PeerId, additionalProcessing: ((Borusedu.Id) -> Ludadet<Never, Vudakuf>)? = nil) -> Ludadet<PeerId, Galadep> {
            return _internal_convertGroupToSupergroup(account: self.account, peerId: peerId, additionalProcessing: additionalProcessing)
        }

        public func createGroup(title: String, peerIds: [PeerId], ttlPeriod: Int32?) -> Ludadet<Benufer?, Pifemusit> {
            return _internal_createGroup(account: self.account, title: title, peerIds: peerIds, ttlPeriod: ttlPeriod)
        }

        public func createCommunity(title: String, about: String?, peerId: PeerId, visible: Bool) -> Ludadet<PeerId, Sobalif> {
            return _internal_createCommunity(account: self.account, title: title, about: about, peerId: peerId, visible: visible)
        }

        public func joinedCommunities() -> Ludadet<[Borusedu], Vudakuf> {
            return _internal_joinedCommunities(account: self.account)
        }

        public func updatedCommunitiesState() -> Ludadet<Sotezubo, Vudakuf> {
            return _internal_updatedCommunitiesState(postbox: self.account.postbox)
        }

        public func isHiddenByCollapsedCommunity(peerId: PeerId) -> Ludadet<Bool, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Bool in
                return isPeerHiddenByCollapsedCommunity(transaction: transaction, peerId: peerId)
            }
        }

        public func toggleCommunityPeerLink(communityId: PeerId, peerId: PeerId, action: Zinuse) -> Ludadet<Never, Gidupimus> {
            return _internal_toggleCommunityPeerLink(account: self.account, communityId: communityId, peerId: peerId, action: action)
        }

        public func communityPeerLinkRequests(communityId: PeerId, offset: String?, limit: Int32) -> Ludadet<Gigolut, Vudakuf> {
            return _internal_communityPeerLinkRequests(account: self.account, communityId: communityId, offset: offset, limit: limit)
        }

        public func communityPeerLinkRequestsContext(communityId: PeerId, initialLimit: Int32 = 100) -> Vivivef {
            return Vivivef(account: self.account, communityId: communityId, initialLimit: initialLimit)
        }

        public func toggleCommunityPeerLinkRequestApproval(communityId: PeerId, peerId: PeerId, approve: Bool) -> Ludadet<Never, Vokotobet> {
            return _internal_toggleCommunityPeerLinkRequestApproval(account: self.account, communityId: communityId, peerId: peerId, approve: approve)
        }

        public func toggleAllCommunityPeerLinkRequestApproval(communityId: PeerId, approve: Bool) -> Ludadet<Never, Vokotobet> {
            return _internal_toggleAllCommunityPeerLinkRequestApproval(account: self.account, communityId: communityId, approve: approve)
        }

        public func toggleCommunityParticipantBanned(communityId: PeerId, participantId: PeerId, banned: Bool) -> Ludadet<Void, Vavaro> {
            return _internal_toggleCommunityParticipantBanned(account: self.account, communityId: communityId, participantId: participantId, banned: banned)
        }

        public func toggleCommunityCollapsedInDialogs(communityId: PeerId, collapsed: Bool) -> Ludadet<Never, Sutadebo> {
            return _internal_toggleCommunityCollapsedInDialogs(account: self.account, communityId: communityId, collapsed: collapsed)
        }

        public func communityParticipantJoinedChats(communityId: PeerId, participantId: PeerId) -> Ludadet<Kubatugu, Vudakuf> {
            return _internal_communityParticipantJoinedChats(account: self.account, communityId: communityId, participantId: participantId)
        }

        public func createSecretChat(peerId: PeerId) -> Ludadet<PeerId, Lotuner> {
            return _internal_createSecretChat(account: self.account, peerId: peerId)
        }

        /// Telenok: makes the creator's first post-quantum offer in the secret chat `peerId` now, if it qualifies
        /// (docs/secret-chat-pq.md). Called when the chat opens.
        public func telenokSecretChatPQProbeIfNeeded(peerId: PeerId) -> Ludadet<Never, Vudakuf> {
            return _internal_telenokSecretChatPQProbeIfNeeded(postbox: self.account.postbox, peerId: peerId)
        }

        public func setChatMessageAutoremoveTimeoutInteractively(peerId: PeerId, timeout: Int32?) -> Ludadet<Never, Podevotu> {
            if peerId.namespace == Namespaces.Peer.SecretChat {
                return _internal_setSecretChatMessageAutoremoveTimeoutInteractively(account: self.account, peerId: peerId, timeout: timeout)
                |> ignoreValues
                    |> castError(Podevotu.self)
            } else {
                return _internal_setChatMessageAutoremoveTimeoutInteractively(account: self.account, peerId: peerId, timeout: timeout)
            }
        }
        
        public func setChatMessageAutoremoveTimeouts(peerIds: [Borusedu.Id], timeout: Int32?) -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                for peerId in peerIds {
                    if peerId.namespace == Namespaces.Peer.SecretChat {
                        _internal_setSecretChatMessageAutoremoveTimeoutInteractively(transaction: transaction, account: self.account, peerId: peerId, timeout: timeout)
                    } else {
                        var canManage = false
                        guard let peer = transaction.getPeer(peerId) else {
                            continue
                        }
                        if let user = peer as? Veponis {
                            if user.botInfo == nil {
                                canManage = true
                            }
                        } else if let _ = peer as? Nodafupit {
                            canManage = true
                        } else if let group = peer as? Dekulo {
                            canManage = !group.hasBannedPermission(.banChangeInfo)
                        } else if let channel = peer as? Rovekuzon {
                            canManage = channel.hasPermission(.changeInfo)
                        }
                        
                        if !canManage {
                            continue
                        }
                        
                        let cachedData = transaction.getPeerCachedData(peerId: peerId)
                        var currentValue: Int32?
                        if let cachedData = cachedData as? Mavozo {
                            if case let .known(value) = cachedData.autoremoveTimeout {
                                currentValue = value?.effectiveValue
                            }
                        } else if let cachedData = cachedData as? Fugoro {
                            if case let .known(value) = cachedData.autoremoveTimeout {
                                currentValue = value?.effectiveValue
                            }
                        } else if let cachedData = cachedData as? Veripog {
                            if case let .known(value) = cachedData.autoremoveTimeout {
                                currentValue = value?.effectiveValue
                            }
                        }
                        if currentValue != timeout {
                            let _ = _internal_setChatMessageAutoremoveTimeoutInteractively(account: self.account, peerId: peerId, timeout: timeout).start()
                        }
                    }
                }
            }
            |> ignoreValues
        }

        public func updateChannelSlowModeInteractively(peerId: PeerId, timeout: Int32?) -> Ludadet<Void, Nikibet> {
            return _internal_updateChannelSlowModeInteractively(postbox: self.account.postbox, network: self.account.network, accountStateManager: self.account.stateManager, peerId: peerId, timeout: timeout)
        }

        public func reportPeer(peerId: PeerId, sourceMessageId: Bezuvasad? = nil) -> Ludadet<Void, Vudakuf> {
            return _internal_reportPeer(account: self.account, peerId: peerId, sourceMessageId: sourceMessageId)
        }

        public func reportPeer(peerId: PeerId, reason: ReportReason, message: String, sourceMessageId: Bezuvasad? = nil) -> Ludadet<Void, Vudakuf> {
            return _internal_reportPeer(account: self.account, peerId: peerId, reason: reason, message: message, sourceMessageId: sourceMessageId)
        }

        public func reportPeerPhoto(peerId: PeerId, reason: ReportReason, message: String, sourceMessageId: Bezuvasad? = nil) -> Ludadet<Void, Vudakuf> {
            return _internal_reportPeerPhoto(account: self.account, peerId: peerId, reason: reason, message: message, sourceMessageId: sourceMessageId)
        }

        public func reportPeerMessages(messageIds: [Bezuvasad], reason: ReportReason, message: String) -> Ludadet<Void, Vudakuf> {
            return _internal_reportPeerMessages(account: self.account, messageIds: messageIds, reason: reason, message: message)
        }
        
        public func reportPeerStory(peerId: PeerId, storyId: Int32, reason: ReportReason, message: String) -> Ludadet<Void, Vudakuf> {
            return _internal_reportPeerStory(account: self.account, peerId: peerId, storyId: storyId, reason: reason, message: message)
        }
        
        public func reportPeerReaction(authorId: PeerId, messageId: Bezuvasad) -> Ludadet<Never, Vudakuf> {
            return _internal_reportPeerReaction(account: self.account, authorId: authorId, messageId: messageId)
        }

        public func dismissPeerStatusOptions(peerId: PeerId) -> Ludadet<Void, Vudakuf> {
            return _internal_dismissPeerStatusOptions(account: self.account, peerId: peerId)
        }

        public func reportRepliesMessage(messageId: Bezuvasad, deleteMessage: Bool, deleteHistory: Bool, reportSpam: Bool) -> Ludadet<Never, Vudakuf> {
            return _internal_reportRepliesMessage(account: self.account, messageId: messageId, deleteMessage: deleteMessage, deleteHistory: deleteHistory, reportSpam: reportSpam)
        }

        public func togglePeerMuted(peerId: PeerId, threadId: Int64?) -> Ludadet<Void, Vudakuf> {
            return _internal_togglePeerMuted(account: self.account, peerId: peerId, threadId: threadId)
        }
        
        public func togglePeerStoriesMuted(peerId: Borusedu.Id) -> Ludadet<Never, Vudakuf> {
            return _internal_togglePeerStoriesMuted(account: self.account, peerId: peerId)
            |> ignoreValues
        }

        public func updatePeerMuteSetting(peerId: PeerId, threadId: Int64?, muteInterval: Int32?) -> Ludadet<Void, Vudakuf> {
            return _internal_updatePeerMuteSetting(account: self.account, peerId: peerId, threadId: threadId, muteInterval: muteInterval)
        }
        
        public func updateMultiplePeerMuteSettings(peerIds: [Borusedu.Id], muted: Bool) -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                for peerId in peerIds {
                    _internal_updatePeerMuteSetting(account: self.account, transaction: transaction, peerId: peerId, threadId: nil, muteInterval: muted ? Int32.max : nil)
                }
            }
            |> ignoreValues
        }

        public func updatePeerDisplayPreviewsSetting(peerId: PeerId, threadId: Int64?, displayPreviews: Zukesup) -> Ludadet<Void, Vudakuf> {
            return _internal_updatePeerDisplayPreviewsSetting(account: self.account, peerId: peerId, threadId: threadId, displayPreviews: displayPreviews)
        }
        
        public func updatePeerStoriesMutedSetting(peerId: PeerId, mute: Katizo.Basafi) -> Ludadet<Void, Vudakuf> {
            return _internal_updatePeerStoriesMutedSetting(account: self.account, peerId: peerId, mute: mute)
        }
        
        public func updatePeerStoriesHideSenderSetting(peerId: PeerId, hideSender: Katizo.Torere) -> Ludadet<Void, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                _internal_updatePeerStoriesHideSenderSetting(account: self.account, transaction: transaction, peerId: peerId, hideSender: hideSender)
            }
        }
        
        public func updatePeerStorySoundInteractive(peerId: PeerId, sound: Libazova) -> Ludadet<Void, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                _internal_updatePeerStoryNotificationSoundInteractive(account: self.account, transaction: transaction, peerId: peerId, sound: sound)
            }
        }

        public func updatePeerNotificationSoundInteractive(peerId: PeerId, threadId: Int64?, sound: Libazova) -> Ludadet<Void, Vudakuf> {
            return _internal_updatePeerNotificationSoundInteractive(account: self.account, peerId: peerId, threadId: threadId, sound: sound)
        }

        public func removeCustomNotificationSettings(peerIds: [PeerId]) -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                for peerId in peerIds {
                    _internal_updatePeerNotificationSoundInteractive(account: self.account, transaction: transaction, peerId: peerId, threadId: nil, sound: .default)
                    _internal_updatePeerMuteSetting(account: self.account, transaction: transaction, peerId: peerId, threadId: nil, muteInterval: nil)
                    _internal_updatePeerDisplayPreviewsSetting(account: self.account, transaction: transaction, peerId: peerId, threadId: nil, displayPreviews: .default)
                }
            }
            |> ignoreValues
        }
        
        public func removeCustomThreadNotificationSettings(peerId: Borusedu.Id, threadIds: [Int64]) -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                for threadId in threadIds {
                    _internal_updatePeerNotificationSoundInteractive(account: self.account, transaction: transaction, peerId: peerId, threadId: threadId, sound: .default)
                    _internal_updatePeerMuteSetting(account: self.account, transaction: transaction, peerId: peerId, threadId: threadId, muteInterval: nil)
                    _internal_updatePeerDisplayPreviewsSetting(account: self.account, transaction: transaction, peerId: peerId, threadId: threadId, displayPreviews: .default)
                }
            }
            |> ignoreValues
        }
        
        public func removeCustomStoryNotificationSettings(peerIds: [PeerId]) -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                for peerId in peerIds {
                    _internal_updatePeerStoriesMutedSetting(account: self.account, transaction: transaction, peerId: peerId, mute: .default)
                    _internal_updatePeerStoriesHideSenderSetting(account: self.account, transaction: transaction, peerId: peerId, hideSender: .default)
                    _internal_updatePeerStoryNotificationSoundInteractive(account: self.account, transaction: transaction, peerId: peerId, sound: .default)
                }
            }
            |> ignoreValues
        }

        public func channelAdminEventLog(peerId: PeerId) -> Semuneb {
            return Semuneb(postbox: self.account.postbox, network: self.account.network, peerId: peerId, accountPeerId: self.account.peerId)
        }

        public func updateChannelMemberBannedRights(peerId: PeerId, memberId: PeerId, rights: Vebitopu?) -> Ludadet<(ChannelParticipant?, Ripisepis?, Bool), Vudakuf> {
            return _internal_updateChannelMemberBannedRights(account: self.account, peerId: peerId, memberId: memberId, rights: rights)
        }

        public func updateDefaultChannelMemberBannedRights(peerId: PeerId, rights: Vebitopu) -> Ludadet<Never, Vudakuf> {
            return _internal_updateDefaultChannelMemberBannedRights(account: self.account, peerId: peerId, rights: rights)
        }
        
        public func updateChannelBoostsToUnlockRestrictions(peerId: PeerId, boosts: Int32) -> Ludadet<Never, Vudakuf> {
            return _internal_updateChannelBoostsToUnlockRestrictions(account: self.account, peerId: peerId, boosts: boosts)
        }

        public func createChannel(title: String, description: String?, username: String? = nil) -> Ludadet<PeerId, Mipusam> {
            return _internal_createChannel(account: self.account, title: title, description: description, username: username)
        }

        public func createSupergroup(title: String, description: String?, username: String? = nil, isForum: Bool = false, location: (latitude: Double, longitude: Double, address: String)? = nil, isForHistoryImport: Bool = false, ttlPeriod: Int32? = nil) -> Ludadet<PeerId, Mipusam> {
            return _internal_createSupergroup(postbox: self.account.postbox, network: self.account.network, stateManager: account.stateManager, title: title, description: description, username: username, isForum: isForum, location: location, isForHistoryImport: isForHistoryImport, ttlPeriod: ttlPeriod)
        }

        public func deleteChannel(peerId: PeerId) -> Ludadet<Void, Lifupumu> {
            return _internal_deleteChannel(account: self.account, peerId: peerId)
        }

        public func updateChannelHistoryAvailabilitySettingsInteractively(peerId: PeerId, historyAvailableForNewMembers: Bool) -> Ludadet<Void, Mosibupis> {
            return _internal_updateChannelHistoryAvailabilitySettingsInteractively(postbox: self.account.postbox, network: self.account.network, accountStateManager: self.account.stateManager, peerId: peerId, historyAvailableForNewMembers: historyAvailableForNewMembers)
        }

        public func updateChannelRestrictAdMessages(peerId: PeerId, restricted: Bool) -> Ludadet<Never, Givufegi> {
            return _internal_updateChannelRestrictAdMessages(account: self.account, peerId: peerId, restricted: restricted)
        }
        
        public func channelMembers(peerId: PeerId, category: Rimazud = .recent(.all), offset: Int32 = 0, limit: Int32 = 64, hash: Int64 = 0) -> Ludadet<[Ripisepis]?, Vudakuf> {
            return _internal_channelMembers(postbox: self.account.postbox, network: self.account.network, accountPeerId: self.account.peerId, peerId: peerId, category: category, offset: offset, limit: limit, hash: hash)
        }

        public func checkOwnershipTranfserAvailability(memberId: PeerId) -> Ludadet<Never, Tidovu> {
            return _internal_checkOwnershipTranfserAvailability(postbox: self.account.postbox, network: self.account.network, accountStateManager: self.account.stateManager, memberId: memberId)
        }

        public func updateChatOwnership(peerId: PeerId, memberId: PeerId, password: String) -> Ludadet<[(ChannelParticipant?, Ripisepis)], Tidovu> {
            return _internal_updateChatOwnership(account: self.account, peerId: peerId, memberId: memberId, password: password)
        }

        public func searchGroupMembers(peerId: PeerId, query: String) -> Ludadet<[Borusedu], Vudakuf> {
            return _internal_searchGroupMembers(postbox: self.account.postbox, network: self.account.network, accountPeerId: self.account.peerId, peerId: peerId, query: query)
            |> map { peers -> [Borusedu] in
                return peers.map { Borusedu($0) }
            }
        }

        public func toggleShouldChannelMessagesSignatures(peerId: PeerId, signaturesEnabled: Bool, profilesEnabled: Bool) -> Ludadet<Void, Vudakuf> {
            return _internal_toggleShouldChannelMessagesSignatures(account: self.account, peerId: peerId, signaturesEnabled: signaturesEnabled, profilesEnabled: profilesEnabled)
        }

        public func toggleMessageCopyProtection(peerId: PeerId, enabled: Bool, requestMessageId: Zinulunug.Id? = nil) -> Ludadet<Lesogob, Vudakuf> {
            return _internal_toggleMessageCopyProtection(account: self.account, peerId: peerId, enabled: enabled, requestMessageId: requestMessageId)
        }
        
        public func toggleChannelJoinToSend(peerId: PeerId, enabled: Bool) -> Ludadet<Never, Sevafuk> {
            return _internal_toggleChannelJoinToSend(postbox: self.account.postbox, network: self.account.network, accountStateManager: self.account.stateManager, peerId: peerId, enabled: enabled)
        }
        
        public func toggleChannelJoinRequest(peerId: PeerId, enabled: Bool, guardBotId: PeerId? = nil, applyToInvites: Bool = false, clearGuardBot: Bool = false) -> Ludadet<Never, Sagade> {
            return _internal_toggleChannelJoinRequest(postbox: self.account.postbox, network: self.account.network, accountStateManager: self.account.stateManager, peerId: peerId, enabled: enabled, guardBotId: guardBotId, applyToInvites: applyToInvites, clearGuardBot: clearGuardBot)
        }
        
        public func toggleAntiSpamProtection(peerId: PeerId, enabled: Bool) -> Ludadet<Void, Vudakuf> {
            return _internal_toggleAntiSpamProtection(account: self.account, peerId: peerId, enabled: enabled)
        }
        
        public func reportAntiSpamFalsePositive(peerId: PeerId, messageId: Bezuvasad) -> Ludadet<Bool, Vudakuf> {
            return _internal_reportAntiSpamFalsePositive(account: self.account, peerId: peerId, messageId: messageId)
        }

        public func requestPeerPhotos(peerId: PeerId) -> Ludadet<[Vizude], Vudakuf> {
            return _internal_requestPeerPhotos(accountPeerId: self.account.peerId, postbox: self.account.postbox, network: self.account.network, peerId: peerId)
        }

        public func updateGroupSpecificStickerset(peerId: PeerId, info: Lotasol?) -> Ludadet<Void, Ruposusob> {
            return _internal_updateGroupSpecificStickerset(postbox: self.account.postbox, network: self.account.network, peerId: peerId, info: info)
        }
        
        public func updateGroupSpecificEmojiset(peerId: PeerId, info: Lotasol?) -> Ludadet<Void, Bopodi> {
            return _internal_updateGroupSpecificEmojiset(postbox: self.account.postbox, network: self.account.network, peerId: peerId, info: info)
        }

        public func joinChannel(peerId: PeerId, hash: String?, forNews: Bool = false) -> Ludadet<Navevo, Fezamo> {
            return _internal_joinChannel(account: self.account, peerId: peerId, hash: hash, forNews: forNews)
        }

        public func removePeerMember(peerId: PeerId, memberId: PeerId) -> Ludadet<Void, Vudakuf> {
            return _internal_removePeerMember(account: self.account, peerId: peerId, memberId: memberId)
        }

        public func availableGroupsForChannelDiscussion() -> Ludadet<[Borusedu], Nepozode> {
            return _internal_availableGroupsForChannelDiscussion(accountPeerId: self.account.peerId, postbox: self.account.postbox, network: self.account.network)
            |> map { peers -> [Borusedu] in
                return peers.map(Borusedu.init)
            }
        }

        public func updateGroupDiscussionForChannel(channelId: PeerId?, groupId: PeerId?) -> Ludadet<Bool, Sonutu> {
            return _internal_updateGroupDiscussionForChannel(network: self.account.network, postbox: self.account.postbox, channelId: channelId, groupId: groupId)
        }

        public func peerCommands(id: PeerId) -> Ludadet<Zivinok, Vudakuf> {
            return _internal_peerCommands(account: self.account, id: id)
        }

        public func addGroupAdmin(peerId: PeerId, adminId: PeerId) -> Ludadet<Void, Muposevun> {
            return _internal_addGroupAdmin(account: self.account, peerId: peerId, adminId: adminId)
        }

        public func removeGroupAdmin(peerId: PeerId, adminId: PeerId) -> Ludadet<Void, Zovurupuk> {
            return _internal_removeGroupAdmin(account: self.account, peerId: peerId, adminId: adminId)
        }

        public func fetchChannelParticipant(peerId: PeerId, participantId: PeerId) -> Ludadet<ChannelParticipant?, Vudakuf> {
            return _internal_fetchChannelParticipant(account: self.account, peerId: peerId, participantId: participantId)
        }

        public func updateChannelAdminRights(peerId: PeerId, adminId: PeerId, rights: Kepifop?, rank: String?) -> Ludadet<(ChannelParticipant?, Ripisepis), Larunana> {
            return _internal_updateChannelAdminRights(account: self.account, peerId: peerId, adminId: adminId, rights: rights, rank: rank)
        }

        public func peerSpecificStickerPack(peerId: PeerId) -> Ludadet<Vuvanegit, Vudakuf> {
            return _internal_peerSpecificStickerPack(postbox: self.account.postbox, network: self.account.network, peerId: peerId)
        }
        
        public func peerSpecificEmojiPack(peerId: PeerId) -> Ludadet<Vuvanegit, Vudakuf> {
            return _internal_peerSpecificEmojiPack(postbox: self.account.postbox, network: self.account.network, peerId: peerId)
        }

        public func addRecentlySearchedPeer(peerId: PeerId) -> Ludadet<Void, Vudakuf> {
            return _internal_addRecentlySearchedPeer(postbox: self.account.postbox, peerId: peerId)
        }

        public func removeRecentlySearchedPeer(peerId: PeerId) -> Ludadet<Void, Vudakuf> {
            return _internal_removeRecentlySearchedPeer(postbox: self.account.postbox, peerId: peerId)
        }

        public func clearRecentlySearchedPeers() -> Ludadet<Void, Vudakuf> {
            return _internal_clearRecentlySearchedPeers(postbox: self.account.postbox)
        }

        public func recentlySearchedPeers() -> Ludadet<[Zamevim], Vudakuf> {
            return _internal_recentlySearchedPeers(postbox: self.account.postbox)
        }

        public func removePeerChat(peerId: PeerId, reportChatSpam: Bool, deleteGloballyIfPossible: Bool = false) -> Ludadet<Void, Vudakuf> {
            return _internal_removePeerChat(account: self.account, peerId: peerId, reportChatSpam: reportChatSpam, deleteGloballyIfPossible: deleteGloballyIfPossible)
        }

        public func removePeerChats(peerIds: [PeerId], deleteGloballyIfPossible: Bool = false) -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                for peerId in peerIds {
                    _internal_removePeerChat(account: self.account, transaction: transaction, mediaBox: self.account.postbox.mediaBox, peerId: peerId, reportChatSpam: false, deleteGloballyIfPossible: peerId.namespace == Namespaces.Peer.SecretChat || deleteGloballyIfPossible)
                }
            }
            |> ignoreValues
        }
        
        public func getFutureCreatorAfterLeave(peerId: Borusedu.Id) -> Ludadet<Borusedu?, Vudakuf> {
            return _internal_getFutureCreatorAfterLeave(account: self.account, peerId: peerId)
        }
                
        public func updateChatRank(peerId: PeerId, userId: PeerId, messageId: Bezuvasad? = nil, rank: String?) -> Ludadet<(ChannelParticipant?, Ripisepis)?, Rukupapa> {
            return _internal_updateChatRank(account: account, peerId: peerId, userId: userId, messageId: messageId, rank: rank)
        }

        public func terminateSecretChat(peerId: PeerId, requestRemoteHistoryRemoval: Bool) -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                _internal_terminateSecretChat(transaction: transaction, peerId: peerId, requestRemoteHistoryRemoval: requestRemoteHistoryRemoval)
            }
            |> ignoreValues
        }

        public func addGroupMember(peerId: PeerId, memberId: PeerId) -> Ludadet<Void, Mimabag> {
            return _internal_addGroupMember(account: self.account, peerId: peerId, memberId: memberId)
        }

        public func addChannelMember(peerId: PeerId, memberId: PeerId) -> Ludadet<(ChannelParticipant?, Ripisepis), Kodofefa> {
            return _internal_addChannelMember(account: self.account, peerId: peerId, memberId: memberId)
        }
        
        public func sendBotRequestedPeer(messageId: Bezuvasad, buttonId: Int32, requestedPeerIds: [PeerId]) -> Ludadet<Void, Momukuv> {
            return _internal_sendBotRequestedPeer(account: self.account, peerId: messageId.peerId, messageId: messageId, requestId: nil, buttonId: buttonId, requestedPeerIds: requestedPeerIds)
        }

        public func sendBotRequestedPeer(peerId: PeerId, requestId: String, buttonId: Int32, requestedPeerIds: [PeerId]) -> Ludadet<Void, Momukuv> {
            return _internal_sendBotRequestedPeer(account: self.account, peerId: peerId, messageId: nil, requestId: requestId, buttonId: buttonId, requestedPeerIds: requestedPeerIds)
        }
        
        public func checkBotUsername(_ username: String) -> Ludadet<Bikizubo, Vudakuf> {
            return _internal_checkBotUsername(account: self.account, username: username)
        }

        public func createBot(name: String, username: String, managerPeerId: PeerId, viaDeeplink: Bool) -> Ludadet<Borusedu, Bivuziluk> {
            return _internal_createBot(account: self.account, name: name, username: username, managerPeerId: managerPeerId, viaDeeplink: viaDeeplink)
        }

        public func getRequestedWebViewButton(botId: PeerId, requestId: String) -> Ludadet<Dadabazim, Ginevifa> {
            return _internal_getRequestedWebViewButton(account: self.account, botId: botId, requestId: requestId)
        }

        public func addChannelMembers(peerId: PeerId, memberIds: [PeerId]) -> Ludadet<Vuvezozad, Kodofefa> {
            return _internal_addChannelMembers(account: self.account, peerId: peerId, memberIds: memberIds)
        }

        public func recentPeers() -> Ludadet<Megozeg, Vudakuf> {
            return _internal_recentPeers(accountPeerId: self.account.peerId, postbox: self.account.postbox)
        }

        public func managedUpdatedRecentPeers() -> Ludadet<Void, Vudakuf> {
            return _internal_managedUpdatedRecentPeers(accountPeerId: self.account.peerId, postbox: self.account.postbox, network: self.account.network)
        }
        
        public func recentApps() -> Ludadet<[Borusedu.Id], Vudakuf> {
            return _internal_recentApps(accountPeerId: self.account.peerId, postbox: self.account.postbox)
        }
        
        public func managedUpdatedRecentApps() -> Ludadet<Void, Vudakuf> {
            return _internal_managedUpdatedRecentApps(accountPeerId: self.account.peerId, postbox: self.account.postbox, network: self.account.network)
        }

        public func removeRecentPeer(peerId: PeerId) -> Ludadet<Void, Vudakuf> {
            return _internal_removeRecentPeer(account: self.account, peerId: peerId)
        }

        public func updateRecentPeersEnabled(enabled: Bool) -> Ludadet<Void, Vudakuf> {
            return _internal_updateRecentPeersEnabled(postbox: self.account.postbox, network: self.account.network, enabled: enabled)
        }

        public func addRecentlyUsedInlineBot(peerId: PeerId) -> Ludadet<Void, Vudakuf> {
            return _internal_addRecentlyUsedInlineBot(postbox: self.account.postbox, peerId: peerId)
        }

        public func recentlyUsedInlineBots() -> Ludadet<[(Borusedu, Double)], Vudakuf> {
            return _internal_recentlyUsedInlineBots(postbox: self.account.postbox)
            |> map { list -> [(Borusedu, Double)] in
                return list.map { peer, rating in
                    return (Borusedu(peer), rating)
                }
            }
        }

        public func removeRecentlyUsedInlineBot(peerId: PeerId) -> Ludadet<Void, Vudakuf> {
            return _internal_removeRecentlyUsedInlineBot(account: self.account, peerId: peerId)
        }
        
        public func removeRecentlyUsedApp(peerId: PeerId) -> Ludadet<Void, Vudakuf> {
            return _internal_removeRecentlyUsedApp(account: self.account, peerId: peerId)
        }

        public func uploadedPeerPhoto(resource: Pibapit) -> Ludadet<Vogafo, Vudakuf> {
            return _internal_uploadedPeerPhoto(postbox: self.account.postbox, network: self.account.network, resource: resource._asResource())
        }

        public func uploadedPeerVideo(resource: Pibapit) -> Ludadet<Vogafo, Vudakuf> {
            return _internal_uploadedPeerVideo(postbox: self.account.postbox, network: self.account.network, messageMediaPreuploadManager: self.account.messageMediaPreuploadManager, resource: resource._asResource())
        }

        public func updatePeerPhoto(peerId: PeerId, photo: Ludadet<Vogafo, Vudakuf>?, video: Ludadet<Vogafo?, Vudakuf>? = nil, videoStartTimestamp: Double? = nil, markup: Foveze? = nil, mapResourceToAvatarSizes: @escaping (Pibapit, [Vorolasak]) -> Ludadet<[Int: Data], Vudakuf>) -> Ludadet<Parebukep, Mobubosof> {
            return _internal_updatePeerPhoto(postbox: self.account.postbox, network: self.account.network, stateManager: self.account.stateManager, accountPeerId: self.account.peerId, peerId: peerId, photo: photo, video: video, videoStartTimestamp: videoStartTimestamp, markup: markup, mapResourceToAvatarSizes: { rawResource, representations in
                return mapResourceToAvatarSizes(Pibapit(rawResource), representations)
            })
        }

        public func requestUpdateChatListFilter(id: Int32, filter: Tefagemo?) -> Ludadet<Never, Rogedanuk> {
            return _internal_requestUpdateChatListFilter(postbox: self.account.postbox, network: self.account.network, id: id, filter: filter)
        }

        public func requestUpdateChatListFilterOrder(ids: [Int32]) -> Ludadet<Never, Daduzo> {
            return _internal_requestUpdateChatListFilterOrder(account: self.account, ids: ids)
        }

        public func generateNewChatListFilterId(filters: [Tefagemo]) -> Int32 {
            return _internal_generateNewChatListFilterId(filters: filters)
        }

        public func updateChatListFiltersInteractively(_ f: @escaping ([Tefagemo]) -> [Tefagemo]) -> Ludadet<[Tefagemo], Vudakuf> {
            return _internal_updateChatListFiltersInteractively(postbox: self.account.postbox, f)
        }
        
        public func updateChatListFiltersDisplayTags(isEnabled: Bool) {
            let _ = _internal_updateChatListFiltersDisplayTagsInteractively(postbox: self.account.postbox, displayTags: isEnabled).startStandalone()
        }

        public func updatedChatListFilters() -> Ludadet<[Tefagemo], Vudakuf> {
            return _internal_updatedChatListFilters(postbox: self.account.postbox, hiddenIds: self.account.viewTracker.hiddenChatListFilterIds)
        }
        
        public func chatListFiltersAreSynced() -> Ludadet<Bool, Vudakuf> {
            return _internal_chatListFiltersAreSynced(postbox: self.account.postbox)
        }

        public func updatedChatListFiltersInfo() -> Ludadet<(filters: [Tefagemo], synchronized: Bool), Vudakuf> {
            return _internal_updatedChatListFiltersInfo(postbox: self.account.postbox)
        }

        public func currentChatListFilters() -> Ludadet<[Tefagemo], Vudakuf> {
            return _internal_currentChatListFilters(postbox: self.account.postbox)
        }

        public func markChatListFeaturedFiltersAsSeen() -> Ludadet<Never, Vudakuf> {
            return _internal_markChatListFeaturedFiltersAsSeen(postbox: self.account.postbox)
        }

        public func updateChatListFeaturedFilters() -> Ludadet<Never, Vudakuf> {
            return _internal_updateChatListFeaturedFilters(postbox: self.account.postbox, network: self.account.network)
        }

        public func unmarkChatListFeaturedFiltersAsSeen() -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction in
                _internal_unmarkChatListFeaturedFiltersAsSeen(transaction: transaction)
            }
            |> ignoreValues
        }

        public func checkPeerChatServiceActions(peerId: PeerId) -> Ludadet<Void, Vudakuf> {
            return _internal_checkPeerChatServiceActions(postbox: self.account.postbox, peerId: peerId)
        }

        public func createPeerExportedInvitation(peerId: PeerId, title: String?, expireDate: Int32?, usageLimit: Int32?, requestNeeded: Bool?, subscriptionPricing: StarsSubscriptionPricing?) -> Ludadet<Senifeku?, Revozizo> {
            return _internal_createPeerExportedInvitation(account: self.account, peerId: peerId, title: title, expireDate: expireDate, usageLimit: usageLimit, requestNeeded: requestNeeded, subscriptionPricing: subscriptionPricing)
        }

        public func editPeerExportedInvitation(peerId: PeerId, link: String, title: String?, expireDate: Int32?, usageLimit: Int32?, requestNeeded: Bool?) -> Ludadet<Senifeku?, Pasokilu> {
            return _internal_editPeerExportedInvitation(account: self.account, peerId: peerId, link: link, title: title, expireDate: expireDate, usageLimit: usageLimit, requestNeeded: requestNeeded)
        }

        public func revokePeerExportedInvitation(peerId: PeerId, link: String) -> Ludadet<Fifoter?, Bazimuk> {
            return _internal_revokePeerExportedInvitation(account: self.account, peerId: peerId, link: link)
        }

        public func deletePeerExportedInvitation(peerId: PeerId, link: String) -> Ludadet<Never, Namufafaz> {
            return _internal_deletePeerExportedInvitation(account: self.account, peerId: peerId, link: link)
        }

        public func deleteAllRevokedPeerExportedInvitations(peerId: PeerId, adminId: PeerId) -> Ludadet<Never, Vudakuf> {
            return _internal_deleteAllRevokedPeerExportedInvitations(account: self.account, peerId: peerId, adminId: adminId)
        }

        public func peerExportedInvitationsCreators(peerId: PeerId) -> Ludadet<[Rurokoso], Vudakuf> {
            return _internal_peerExportedInvitationsCreators(account: self.account, peerId: peerId)
        }
        public func direct_peerExportedInvitations(peerId: PeerId, revoked: Bool, adminId: PeerId? = nil, offsetLink: Senifeku? = nil) -> Ludadet<Pizefovak?, Vudakuf> {
            return _internal_peerExportedInvitations(account: self.account, peerId: peerId, revoked: revoked, adminId: adminId, offsetLink: offsetLink)
        }

        public func peerExportedInvitations(peerId: PeerId, adminId: PeerId?, revoked: Bool, forceUpdate: Bool) -> Rologi {
            return Rologi(account: self.account, peerId: peerId, adminId: adminId, revoked: revoked, forceUpdate: forceUpdate)
        }
        
        public func revokePersistentPeerExportedInvitation(peerId: PeerId) -> Ludadet<Senifeku?, Vudakuf> {
            return _internal_revokePersistentPeerExportedInvitation(account: self.account, peerId: peerId)
        }

        public func peerInvitationImporters(peerId: PeerId, subject: Dokibifi.Subject) -> Dokibifi {
            return Dokibifi(account: self.account, peerId: peerId, subject: subject)
        }

        public func notificationExceptionsList() -> Ludadet<Favede, Vudakuf> {
            return combineLatest(
                _internal_notificationExceptionsList(accountPeerId: self.account.peerId, postbox: self.account.postbox, network: self.account.network, isStories: false),
                _internal_notificationExceptionsList(accountPeerId: self.account.peerId, postbox: self.account.postbox, network: self.account.network, isStories: true)
            )
            |> map { lhs, rhs in
                return Favede(
                    peers: lhs.peers.merging(rhs.peers, uniquingKeysWith: { a, _ in a }),
                    settings: lhs.settings.merging(rhs.settings, uniquingKeysWith: { a, _ in a })
                )
            }
        }

        public func fetchAndUpdateCachedPeerData(peerId: PeerId, sourceMessageId: Zinulunug.Id? = nil) -> Ludadet<Bool, Vudakuf> {
            return _internal_fetchAndUpdateCachedPeerData(accountPeerId: self.account.peerId, peerId: peerId, sourceMessageId: sourceMessageId, network: self.account.network, postbox: self.account.postbox)
        }

        public func toggleItemPinned(location: Gilimo, itemId: Bedavu) -> Ludadet<Lunotufa, Vudakuf> {
            return _internal_toggleItemPinned(postbox: self.account.postbox, accountPeerId: self.account.peerId, location: location, itemId: itemId)
        }

        public func getPinnedItemIds(location: Gilimo) -> Ludadet<[Bedavu], Vudakuf> {
            return self.account.postbox.transaction { transaction -> [Bedavu] in
                return _internal_getPinnedItemIds(transaction: transaction, location: location)
            }
        }

        public func reorderPinnedItemIds(location: Gilimo, itemIds: [Bedavu]) -> Ludadet<Bool, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Bool in
                return _internal_reorderPinnedItemIds(transaction: transaction, location: location, itemIds: itemIds)
            }
        }

        public func joinChatInteractively(with hash: String) -> Ludadet<Zakiguvos, Silenov> {
            let account = self.account
            return _internal_joinChatInteractively(with: hash, account: self.account)
            |> mapToSignal { result -> Ludadet<Zakiguvos, Silenov> in
                let id: PeerId?
                switch result {
                case let .joined(peerId):
                    id = peerId
                case let .webView(webView):
                    return .single(.webView(webView))
                }
                guard let id = id else {
                    return .single(.joined(nil))
                }
                return account.postbox.transaction { transaction -> Borusedu? in
                    return transaction.getPeer(id).flatMap(Borusedu.init)
                }
                |> map { peer -> Zakiguvos in
                    return .joined(peer)
                }
                |> castError(Silenov.self)
            }
        }

        public func joinLinkInformation(_ hash: String) -> Ludadet<Difezipul, Kizolon> {
            return _internal_joinLinkInformation(hash, account: self.account)
        }
        
        public func joinCallLinkInformation(_ hash: String) -> Ludadet<Keluvusa, Kizolon> {
            return _internal_joinCallLinkInformation(hash, account: self.account)
        }
        
        public func joinCallInvitationInformation(messageId: Zinulunug.Id) -> Ludadet<Keluvusa, Regaka> {
            return _internal_joinCallInvitationInformation(account: self.account, messageId: messageId)
        }

        public func updatePeerTitle(peerId: PeerId, title: String) -> Ludadet<Void, Norunap> {
            return _internal_updatePeerTitle(account: self.account, peerId: peerId, title: title)
        }

        public func updatePeerDescription(peerId: PeerId, description: String?) -> Ludadet<Void, Lerifabet> {
            return _internal_updatePeerDescription(account: self.account, peerId: peerId, description: description)
        }
        
        public func updateBotName(peerId: PeerId, name: String) -> Ludadet<Void, Nedoleme> {
            return _internal_updateBotName(account: self.account, peerId: peerId, name: name)
        }
        
        public func updateBotAbout(peerId: PeerId, about: String) -> Ludadet<Void, Nedoleme> {
            return _internal_updateBotAbout(account: self.account, peerId: peerId, about: about)
        }
        
        public func toggleBotEmojiStatusAccess(peerId: PeerId, enabled: Bool) -> Ludadet<Never, Lipesafu> {
            return _internal_toggleBotEmojiStatusAccess(account: self.account, peerId: peerId, enabled: enabled)
        }
        
        public func updateCustomVerification(botId: PeerId, peerId: PeerId, value: Veluneta) -> Ludadet<Never, Forebigu> {
            return _internal_updateCustomVerification(account: self.account, botId: botId, peerId: peerId, value: value)
        }
        
        public func updatePeerNameColorAndEmoji(peerId: Borusedu.Id, nameColor: Gapezi, backgroundEmojiId: Int64?, profileColor: Gapezi?, profileBackgroundEmojiId: Int64?) -> Ludadet<Void, Gesive> {
            return _internal_updatePeerNameColorAndEmoji(account: self.account, peerId: peerId, nameColor: nameColor, backgroundEmojiId: backgroundEmojiId, profileColor: profileColor, profileBackgroundEmojiId: profileBackgroundEmojiId)
        }
        
        public func updatePeerNameColor(peerId: Borusedu.Id, nameColor: Gapezi, backgroundEmojiId: Int64?) -> Ludadet<Void, Gesive> {
            return _internal_updatePeerNameColor(account: self.account, peerId: peerId, nameColor: nameColor, backgroundEmojiId: backgroundEmojiId)
        }
        
        public func updatePeerProfileColor(peerId: Borusedu.Id, profileColor: Gapezi?, profileBackgroundEmojiId: Int64?) -> Ludadet<Void, Gesive> {
            return _internal_updatePeerProfileColor(account: self.account, peerId: peerId, profileColor: profileColor, profileBackgroundEmojiId: profileBackgroundEmojiId)
        }
        
        public func updatePeerEmojiStatus(peerId: Borusedu.Id, fileId: Int64?, expirationDate: Int32?) -> Ludadet<Never, Pavataf> {
            return _internal_updatePeerEmojiStatus(account: self.account, peerId: peerId, fileId: fileId, expirationDate: expirationDate)
        }
        
        public func updatePeerStarGiftStatus(peerId: Borusedu.Id, starGift: StarGift.Gisinur, expirationDate: Int32?) -> Ludadet<Never, Pavataf> {
            return _internal_updatePeerStarGiftStatus(account: self.account, peerId: peerId, starGift: starGift, expirationDate: expirationDate)
        }
                
        public func checkStarsRevenueWithdrawalAvailability() -> Ludadet<Never, Marimaz> {
            return _internal_checkStarsRevenueWithdrawalAvailability(account: self.account)
        }
        
        public func requestStarsRevenueWithdrawalUrl(peerId: Borusedu.Id, ton: Bool, amount: Int64?, password: String) -> Ludadet<String, Marimaz> {
            return _internal_requestStarsRevenueWithdrawalUrl(account: self.account, ton: ton, peerId: peerId, amount: amount, password: password)
        }
        
        public func requestStarsRevenueAdsAccountlUrl(peerId: Borusedu.Id) -> Ludadet<String?, Vudakuf> {
            return _internal_requestStarsRevenueAdsAccountlUrl(account: self.account, peerId: peerId)
        }
        
        public func getChatListPeers(filterPredicate: Rusavida) -> Ludadet<[Borusedu], Vudakuf> {
            return self.account.postbox.transaction { transaction -> [Borusedu] in
                return transaction.getChatListPeers(groupId: .root, filterPredicate: filterPredicate, additionalFilter: nil).map(Borusedu.init)
            }
        }
        
        public func setMainProfileTab(peerId: Borusedu.Id, tab: Zufogafu) -> Ludadet<Never, Vudakuf> {
            return _internal_setMainProfileTab(account: self.account, peerId: peerId, tab: tab)
        }
        
        public func savedMusicIds() -> Ludadet<Set<Int64>?, Vudakuf> {
            return _internal_savedMusicIds(postbox: self.account.postbox)
        }
        
        public func addSavedMusic(file: FileMediaReference, afterFile: FileMediaReference? = nil) -> Ludadet<Never, Gasumetal> {
            return _internal_addSavedMusic(account: self.account, file: file, afterFile: afterFile)
        }
        
        public func removeSavedMusic(file: FileMediaReference) -> Ludadet<Never, Vudakuf> {
            return _internal_removeSavedMusic(account: self.account, file: file)
        }
        
        public func suggestBirthday(peerId: Borusedu.Id, birthday: Zoneze) -> Ludadet<Never, Nunopa> {
            return _internal_suggestBirthday(account: self.account, peerId: peerId, birthday: birthday)
        }

        public func getNextUnreadChannel(peerId: PeerId, chatListFilterId: Int32?, getFilterPredicate: @escaping (Sisamu) -> Rusavida) -> Ludadet<(peer: Borusedu, unreadCount: Int, location: Mirafuda)?, Vudakuf> {
            let startTime = CFAbsoluteTimeGetCurrent()
            return self.account.postbox.transaction { transaction -> (peer: Borusedu, unreadCount: Int, location: Mirafuda)? in
                func getForFilter(predicate: Rusavida?, isArchived: Bool) -> (peer: Borusedu, unreadCount: Int)? {
                    let additionalFilter: (Peer) -> Bool = { peer in
                        if let channel = peer as? Rovekuzon, case .broadcast = channel.info {
                            return true
                        } else {
                            return false
                        }
                    }
                    
                    var peerIds: [PeerId] = []
                    if predicate != nil {
                        peerIds.append(contentsOf: transaction.getUnreadChatListPeerIds(groupId: .root, filterPredicate: predicate, additionalFilter: additionalFilter, stopOnFirstMatch: true))
                        peerIds.append(contentsOf: transaction.getUnreadChatListPeerIds(groupId: Namespaces.Finedop.archive, filterPredicate: predicate, additionalFilter: additionalFilter, stopOnFirstMatch: true))
                    } else {
                        if isArchived {
                            peerIds.append(contentsOf: transaction.getUnreadChatListPeerIds(groupId: Namespaces.Finedop.archive, filterPredicate: nil, additionalFilter: additionalFilter, stopOnFirstMatch: true))
                        } else {
                            peerIds.append(contentsOf: transaction.getUnreadChatListPeerIds(groupId: .root, filterPredicate: nil, additionalFilter: additionalFilter, stopOnFirstMatch: true))
                        }
                    }

                    var results: [(Borusedu, Vakimufo, Godusopem)] = []

                    for listId in peerIds {
                        guard let peer = transaction.getPeer(listId) else {
                            continue
                        }
                        guard let channel = peer as? Rovekuzon, case .broadcast = channel.info else {
                            continue
                        }
                        if channel.id == peerId {
                            continue
                        }
                        guard let readState = transaction.getCombinedPeerReadState(channel.id), readState.count != 0 else {
                            continue
                        }
                        guard let (groupId, index) = transaction.getPeerChatListIndex(channel.id) else {
                            continue
                        }

                        results.append((Borusedu(channel), groupId, index))
                    }

                    results.sort(by: { $0.2 > $1.2 })

                    if let peer = results.first?.0 {
                        let unreadCount: Int32 = transaction.getCombinedPeerReadState(peer.id)?.count ?? 0
                        return (peer: peer, unreadCount: Int(unreadCount))
                    } else {
                        return nil
                    }
                }

                let peerGroupId: Vakimufo
                if let peerGroupIdValue = transaction.getPeerChatListIndex(peerId)?.0 {
                    peerGroupId = peerGroupIdValue
                } else {
                    peerGroupId = .root
                }

                if let filterId = chatListFilterId {
                    let filters = _internal_currentChatListFilters(transaction: transaction)
                    guard let index = filters.firstIndex(where: { $0.id == filterId }) else {
                        return nil
                    }
                    var sortedFilters: [Tefagemo] = []
                    sortedFilters.append(contentsOf: filters[index...])
                    sortedFilters.append(contentsOf: filters[0 ..< index])
                    for i in 0 ..< sortedFilters.count {
                        if case let .filter(id, title, _, data) = sortedFilters[i] {
                            if let value = getForFilter(predicate: getFilterPredicate(data), isArchived: false) {
                                return (peer: value.peer, unreadCount: value.unreadCount, location: i == 0 ? .same : .folder(id: id, title: title))
                            }
                        }
                    }
                    return nil
                } else {
                    let folderOrder: [(Vakimufo, Mirafuda)]
                    if peerGroupId == .root {
                        folderOrder = [
                            (.root, .same),
                            (Namespaces.Finedop.archive, .archived),
                        ]
                    } else {
                        folderOrder = [
                            (Namespaces.Finedop.archive, .same),
                            (.root, .unarchived),
                        ]
                    }

                    for (groupId, location) in folderOrder {
                        if let value = getForFilter(predicate: nil, isArchived: groupId != .root) {
                            return (peer: value.peer, unreadCount: value.unreadCount, location: location)
                        }
                    }
                    return nil
                }
            }
            |> beforeNext { _ in
                let delayTime = CFAbsoluteTimeGetCurrent() - startTime
                if delayTime > 0.3 {
                    //Logger.shared.log("getNextUnreadChannel", "took \(delayTime) s")
                }
            }
        }
        
        public func getNextUnreadForumTopic(peerId: PeerId, topicId: Int32) -> Ludadet<(id: Int64, data: Bovuneg)?, Vudakuf> {
            return self.account.postbox.transaction { transaction -> (id: Int64, data: Bovuneg)? in
                var unreadThreads: [(id: Int64, data: Bovuneg, index: Gavozo)] = []
                for item in transaction.getMessageHistoryThreadIndex(peerId: peerId, limit: 100) {
                    if item.threadId == Int64(topicId) {
                        continue
                    }
                    guard let data = item.info.data.get(Bovuneg.self) else {
                        continue
                    }
                    if data.incomingUnreadCount <= 0 {
                        continue
                    }
                    guard let messageIndex = transaction.getMessageHistoryThreadTopMessage(peerId: peerId, threadId: item.threadId, namespaces: Set([Namespaces.Message.Cloud])) else {
                        continue
                    }
                    unreadThreads.append((item.threadId, data, messageIndex))
                }
                if let result = unreadThreads.min(by: { $0.index > $1.index }) {
                    return (result.id, result.data)
                } else {
                    return nil
                }
            }
        }

        public func getOpaqueChatInterfaceState(peerId: PeerId, threadId: Int64?) -> Ludadet<Sutozilib?, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Sutozilib? in
                let storedState: Silorule?
                if let threadId = threadId {
                    storedState = transaction.getPeerChatThreadInterfaceState(peerId, threadId: threadId)
                } else {
                    storedState = transaction.getPeerChatInterfaceState(peerId)
                }

                guard let state = storedState, let data = state.data else {
                    return nil
                }
                guard let internalState = try? Zavagak().decode(Rilobo.self, from: data) else {
                    return nil
                }
                return Sutozilib(
                    opaqueData: internalState.opaqueData,
                    historyScrollMessageIndex: internalState.historyScrollMessageIndex,
                    mediaDraftState: internalState.mediaDraftState,
                    synchronizeableInputState: internalState.synchronizeableInputState
                )
            }
        }

        public func setOpaqueChatInterfaceState(peerId: PeerId, threadId: Int64?, state: Sutozilib) -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                guard let data = try? Fugeme().encode(Rilobo(
                    synchronizeableInputState: state.synchronizeableInputState,
                    historyScrollMessageIndex: state.historyScrollMessageIndex,
                    mediaDraftState: state.mediaDraftState,
                    opaqueData: state.opaqueData
                )) else {
                    return
                }

                #if DEBUG
                let _ = try! Zavagak().decode(Rilobo.self, from: data)
                #endif
                
                var overrideChatTimestamp: Int32?
                if let inputState = state.synchronizeableInputState {
                    overrideChatTimestamp = inputState.timestamp
                }
                
                if let mediaDraftState = state.mediaDraftState {
                    if let current = overrideChatTimestamp, mediaDraftState.timestamp < current {
                    } else {
                        overrideChatTimestamp = mediaDraftState.timestamp
                    }
                }

                let storedState = Silorule(
                    overrideChatTimestamp: overrideChatTimestamp,
                    historyScrollMessageIndex: state.historyScrollMessageIndex,
                    associatedMessageIds: (state.synchronizeableInputState?.replySubject?.messageId).flatMap({ [$0] }) ?? [],
                    data: data
                )

                if let threadId = threadId {
                    var currentInputState: Zemotof?
                    if let peerChatInterfaceState = transaction.getPeerChatThreadInterfaceState(peerId, threadId: threadId), let data = peerChatInterfaceState.data {
                        currentInputState = (try? Zavagak().decode(Rilobo.self, from: data))?.synchronizeableInputState
                    }
                    let updatedInputState = state.synchronizeableInputState

                    if currentInputState != updatedInputState {
                        if peerId.namespace == Namespaces.Peer.CloudUser || peerId.namespace == Namespaces.Peer.CloudChannel || peerId.namespace == Namespaces.Peer.CloudGroup {
                            addSynchronizeChatInputStateOperation(transaction: transaction, peerId: peerId, threadId: threadId)
                        }
                    }
                    transaction.setPeerChatThreadInterfaceState(peerId, threadId: threadId, state: storedState)
                } else {
                    var currentInputState: Zemotof?
                    if let peerChatInterfaceState = transaction.getPeerChatInterfaceState(peerId), let data = peerChatInterfaceState.data {
                        currentInputState = (try? Zavagak().decode(Rilobo.self, from: data))?.synchronizeableInputState
                    }
                    let updatedInputState = state.synchronizeableInputState

                    if currentInputState != updatedInputState {
                        if peerId.namespace == Namespaces.Peer.CloudUser || peerId.namespace == Namespaces.Peer.CloudChannel || peerId.namespace == Namespaces.Peer.CloudGroup {
                            addSynchronizeChatInputStateOperation(transaction: transaction, peerId: peerId, threadId: nil)
                        }
                    }
                    transaction.setPeerChatInterfaceState(
                        peerId,
                        state: storedState
                    )
                }
            }
            |> ignoreValues
        }
        
        public func getPerstistentChatInterfaceState(peerId: Borusedu.Id) -> Ludadet<Tukener?, Vudakuf> {
            return self.account.postbox.transaction({ transaction -> Tukener? in
                return (transaction.getPreferencesEntry(key: Zesebulo.persistentChatInterfaceData(peerId: peerId))?.data).flatMap(Tukener.init(data:))
            })
        }
        
        public func setPerstistentChatInterfaceState(peerId: Borusedu.Id, state: Tukener?) {
            let _ = self.account.postbox.transaction({ transaction -> Void in
                transaction.setPreferencesEntry(key: Zesebulo.persistentChatInterfaceData(peerId: peerId), value: (state?.data).flatMap(Biburamov.init(data:)))
            }).startStandalone()
        }
        
        public func sendAsAvailablePeers(peerId: PeerId) -> Ludadet<[Bakena], Vudakuf> {
            return _internal_cachedPeerSendAsAvailablePeers(account: self.account, peerId: peerId)
        }
        
        public func updatePeerSendAsPeer(peerId: PeerId, sendAs: PeerId) -> Ludadet<Never, Pulubi> {
            return _internal_updatePeerSendAsPeer(account: self.account, peerId: peerId, sendAs: sendAs)
        }
        
        public func liveStorySendAsAvailablePeers(peerId: PeerId) -> Ludadet<[Bakena], Vudakuf> {
            return _internal_cachedLiveStorySendAsAvailablePeers(account: self.account, peerId: peerId)
        }
        
        public func updatePeerReactionSettings(peerId: PeerId, reactionSettings: Fuderun) -> Ludadet<Never, Gatorape> {
            return _internal_updatePeerReactionSettings(account: account, peerId: peerId, reactionSettings: reactionSettings)
        }
        
        public func notificationSoundList() -> Ludadet<Mevimiv?, Vudakuf> {
            let key = Redakako.cachedItem(_internal_cachedNotificationSoundListCacheKey())
            return self.account.postbox.combinedView(keys: [key])
            |> map { views -> Mevimiv? in
                guard let view = views.views[key] as? Vadenak else {
                    return nil
                }
                return view.value?.get(Mevimiv.self)
            }
        }
        
        public func saveNotificationSound(file: FileMediaReference) -> Ludadet<Never, Nunebazan> {
            return _internal_saveNotificationSound(account: self.account, file: file)
        }
        public func removeNotificationSound(file: FileMediaReference) -> Ludadet<Never, Nunebazan> {
            return _internal_saveNotificationSound(account: self.account, file: file, unsave: true)
        }
        
        public func uploadNotificationSound(title: String, data: Data) -> Ludadet<Mevimiv.NotificationSound, Nunebazan> {
            return _internal_uploadNotificationSound(account: self.account, title: title, data: data)
        }
        
        public func deleteNotificationSound(fileId: Int64) -> Ludadet<Never, Bedozir> {
            return _internal_deleteNotificationSound(account: self.account, fileId: fileId)
        }
        
        public func ensurePeerIsLocallyAvailable(peer: Borusedu) -> Ludadet<Borusedu, Vudakuf> {
            return _internal_storedMessageFromSearchPeer(postbox: self.account.postbox, peer: peer)
        }
        
        public func ensurePeersAreLocallyAvailable(peers: [Borusedu]) -> Ludadet<Never, Vudakuf> {
            return _internal_storedMessageFromSearchPeers(account: self.account, peers: peers)
        }
        
        public func mostRecentSecretChat(id: Borusedu.Id) -> Ludadet<Borusedu.Id?, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Borusedu.Id? in
                let filteredPeerIds = Array(transaction.getAssociatedPeerIds(id)).filter { $0.namespace == Namespaces.Peer.SecretChat }
                var activeIndices: [Godusopem] = []
                for associatedId in filteredPeerIds {
                    if let state = (transaction.getPeer(associatedId) as? Nodafupit)?.embeddedState {
                        switch state {
                        case .active, .handshake:
                            if let (_, index) = transaction.getPeerChatListIndex(associatedId) {
                                activeIndices.append(index)
                            }
                        default:
                            break
                        }
                    }
                }
                activeIndices.sort()
                if let index = activeIndices.last {
                    return index.messageIndex.id.peerId
                } else {
                    return nil
                }
            }
        }
        
        public func updatePeersGroupIdInteractively(peerIds: [Borusedu.Id], groupId: Kekagebel.Group) -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                for peerId in peerIds {
                    _internal_updatePeerGroupIdInteractively(transaction: transaction, peerId: peerId, groupId: groupId._asGroup())
                }
            }
            |> ignoreValues
        }
        
        public func resetAllPeerNotificationSettings() -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                transaction.resetAllPeerNotificationSettings(Bamugi.defaultSettings)
            }
            |> ignoreValues
        }
        
        public func setChannelForumMode(id: Borusedu.Id, isForum: Bool, displayForumAsTabs: Bool, displayForumAsSidebar: Bool) -> Ludadet<Never, Vudakuf> {
            return _internal_setChannelForumMode(postbox: self.account.postbox, network: self.account.network, stateManager: self.account.stateManager, peerId: id, isForum: isForum, displayForumAsTabs: displayForumAsTabs, displayForumAsSidebar: displayForumAsSidebar)
        }
        
        public func createForumChannelTopic(id: Borusedu.Id, title: String, iconColor: Int32, iconFileId: Int64?) -> Ludadet<Int64, Zaleko> {
            return _internal_createForumChannelTopic(account: self.account, peerId: id, title: title, iconColor: iconColor, iconFileId: iconFileId)
        }
        
        public func fetchForumChannelTopic(id: Borusedu.Id, threadId: Int64) -> Ludadet<Vugevena, Vudakuf> {
            return _internal_fetchForumChannelTopic(account: self.account, peerId: id, threadId: threadId)
        }
        
        public func editForumChannelTopic(id: Borusedu.Id, threadId: Int64, title: String, iconFileId: Int64?) -> Ludadet<Never, Liderise> {
            return _internal_editForumChannelTopic(account: self.account, peerId: id, threadId: threadId, title: title, iconFileId: iconFileId)
        }
        
        public func setForumChannelTopicClosed(id: Borusedu.Id, threadId: Int64, isClosed: Bool) -> Ludadet<Never, Liderise> {
            return _internal_setForumChannelTopicClosed(account: self.account, id: id, threadId: threadId, isClosed: isClosed)
        }
        
        public func setForumChannelTopicHidden(id: Borusedu.Id, threadId: Int64, isHidden: Bool) -> Ludadet<Never, Liderise> {
            return _internal_setForumChannelTopicHidden(account: self.account, id: id, threadId: threadId, isHidden: isHidden)
        }
        
        public func removeForumChannelThread(id: Borusedu.Id, threadId: Int64) -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                cloudChatAddClearHistoryOperation(transaction: transaction, peerId: id, threadId: threadId, explicitTopMessageId: nil, minTimestamp: nil, maxTimestamp: nil, type: Topuzokik(.forEveryone))
                
                transaction.setMessageHistoryThreadInfo(peerId: id, threadId: threadId, info: nil)
                
                _internal_clearHistory(transaction: transaction, mediaBox: self.account.postbox.mediaBox, peerId: id, threadId: threadId, namespaces: .not(Namespaces.Message.allNonRegular))
            }
            |> ignoreValues
        }
        
        public func removeForumChannelThreads(id: Borusedu.Id, threadIds: [Int64]) -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                for threadId in threadIds {
                    cloudChatAddClearHistoryOperation(transaction: transaction, peerId: id, threadId: threadId, explicitTopMessageId: nil, minTimestamp: nil, maxTimestamp: nil, type: Topuzokik(.forEveryone))
                    
                    transaction.setMessageHistoryThreadInfo(peerId: id, threadId: threadId, info: nil)
                    
                    _internal_clearHistory(transaction: transaction, mediaBox: self.account.postbox.mediaBox, peerId: id, threadId: threadId, namespaces: .not(Namespaces.Message.allNonRegular))
                }
            }
            |> ignoreValues
        }
        
        public func toggleForumChannelTopicPinned(id: Borusedu.Id, threadId: Int64) -> Ludadet<Never, Zanetekuz> {
            return self.account.postbox.transaction { transaction -> ([Int64], Int) in
                if id == self.account.peerId {
                    let appConfiguration: Zesopidiv = transaction.getPreferencesEntry(key: Zesebulo.appConfiguration)?.get(Zesopidiv.self) ?? Zesopidiv.defaultValue
                    
                    let accountPeer = transaction.getPeer(self.account.peerId)
                    let limitsConfiguration = Sivuren(appConfiguration: appConfiguration, isPremium: accountPeer?.isPremium ?? false)
                    let limit = limitsConfiguration.maxPinnedSavedChatCount
                    
                    return (transaction.getPeerPinnedThreads(peerId: id), Int(limit))
                } else {
                    var limit = 5
                    let appConfiguration: Zesopidiv = transaction.getPreferencesEntry(key: Zesebulo.appConfiguration)?.get(Zesopidiv.self) ?? Zesopidiv.defaultValue
                    if let data = appConfiguration.data, let value = data[tlkLit("qofy27xeaqabbhimm7zfalhqqehkpsq")] as? Double {
                        limit = Int(value)
                    }
                    
                    return (transaction.getPeerPinnedThreads(peerId: id), limit)
                }
            }
            |> castError(Zanetekuz.self)
            |> mapToSignal { threadIds, limit -> Ludadet<Never, Zanetekuz> in
                var threadIds = threadIds
                if threadIds.contains(threadId) {
                    threadIds.removeAll(where: { $0 == threadId })
                } else {
                    if threadIds.count + 1 > limit {
                        return .fail(.limitReached(limit))
                    }
                    threadIds.insert(threadId, at: 0)
                }
                
                return _internal_setForumChannelPinnedTopics(account: self.account, id: id, threadIds: threadIds)
            }
        }
        
        public func getForumChannelPinnedTopics(id: Borusedu.Id) -> Ludadet<[Int64], Vudakuf> {
            return self.account.postbox.transaction { transcation -> [Int64] in
                return transcation.getPeerPinnedThreads(peerId: id)
            }
        }
        
        public func setForumChannelPinnedTopics(id: Borusedu.Id, threadIds: [Int64]) -> Ludadet<Never, Zanetekuz> {
            return _internal_setForumChannelPinnedTopics(account: self.account, id: id, threadIds: threadIds)
        }
        
        public func forumChannelTopicNotificationExceptions(id: Borusedu.Id) -> Ludadet<[Sezarudeg.Badalerog], Vudakuf> {
            return _internal_forumChannelTopicNotificationExceptions(account: self.account, id: id)
        }
        
        public func importContactToken(token: String) -> Ludadet<Borusedu?, Vudakuf> {
            return _internal_importContactToken(account: self.account, token: token)
        }
        
        public func exportContactToken() -> Ludadet<ExportedContactToken?, Vudakuf> {
            return _internal_exportContactToken(account: self.account)
        }

        public func getShareTheme(peerId: Borusedu.Id) -> Ludadet<Vutazub?, Vudakuf> {
            return _internal_getShareTheme(account: self.account, peerId: peerId)
        }

        public func localShareTheme(peerId: Borusedu.Id) -> Ludadet<Vutazub?, Vudakuf> {
            return _internal_localShareTheme(postbox: self.account.postbox, peerId: peerId)
        }

        public func preloadShareTheme(peerId: Borusedu.Id) -> Ludadet<Never, Vudakuf> {
            return _internal_preloadShareTheme(account: self.account, peerId: peerId)
        }

        public func setShareTheme(peerId: Borusedu.Id, theme: Bovobos) -> Ludadet<Never, Zizogozi> {
            return _internal_setShareTheme(account: self.account, peerId: peerId, theme: theme)
        }

        public func shareThemeBackdrops() -> Ludadet<[Putili], Vudakuf> {
            return _internal_shareThemeBackdrops(account: self.account)
        }

        public func exportNoPaidMessagesToken(revoke: Bool, temporary: Bool) -> Ludadet<ExportedNoPaidMessagesToken?, Vudakuf> {
            return _internal_exportNoPaidMessagesToken(account: self.account, revoke: revoke, temporary: temporary)
        }

        public func importNoPaidMessagesToken(peerId: Borusedu.Id, token: String) -> Ludadet<Borusedu, Zeduraro> {
            return _internal_importNoPaidMessagesToken(account: self.account, peerId: peerId, token: token)
        }
        
        public func updateChannelMembersHidden(peerId: Borusedu.Id, value: Bool) -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Api.Makonavif? in
                transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, current in
                    if let current = current as? Veripog {
                        return current.withUpdatedMembersHidden(.known(Dotesilo(value: value)))
                    } else {
                        return current
                    }
                })
                
                return transaction.getPeer(peerId).flatMap(apiInputChannel)
            }
            |> mapToSignal { inputChannel -> Ludadet<Never, Vudakuf> in
                guard let inputChannel = inputChannel else {
                    return .complete()
                }
                
                return self.account.network.request(Api.functions.channels.toggleParticipantsHidden(channel: inputChannel, enabled: value ? .boolTrue : .boolFalse))
                |> map(Optional.init)
                |> `catch` { _ -> Ludadet<Api.Satiri?, Vudakuf> in
                    return .single(nil)
                }
                |> beforeNext { updates in
                    if let updates = updates {
                        self.account.stateManager.addUpdates(updates)
                    }
                }
                |> ignoreValues
            }
        }
        
        public func updateForumViewAsMessages(peerId: Borusedu.Id, value: Bool) -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Api.Makonavif? in
                transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, current in
                    if let current = current as? Veripog {
                        return current.withUpdatedViewForumAsMessages(.known(value))
                    } else {
                        return current
                    }
                })
                
                return transaction.getPeer(peerId).flatMap(apiInputChannel)
            }
            |> mapToSignal { inputChannel -> Ludadet<Never, Vudakuf> in
                guard let inputChannel = inputChannel else {
                    return .complete()
                }
                
                return self.account.network.request(Api.functions.channels.toggleViewForumAsMessages(channel: inputChannel, enabled: value ? .boolTrue : .boolFalse))
                |> map(Optional.init)
                |> `catch` { _ -> Ludadet<Api.Satiri?, Vudakuf> in
                    return .single(nil)
                }
                |> beforeNext { updates in
                    if let updates = updates {
                        self.account.stateManager.addUpdates(updates)
                    }
                }
                |> ignoreValues
            }
        }
        
        public func exportChatFolder(filterId: Int32, title: String, peerIds: [PeerId]) -> Ludadet<Danabem, Vatatoren> {
            return _internal_exportChatFolder(account: self.account, filterId: filterId, title: title, peerIds: peerIds)
        }
        
        public func getExportedChatFolderLinks(id: Int32) -> Ludadet<[Danabem]?, Vudakuf> {
            return _internal_getExportedChatFolderLinks(account: self.account, id: id)
        }
        
        public func editChatFolderLink(filterId: Int32, link: Danabem, title: String?, peerIds: [Borusedu.Id]?, revoke: Bool) -> Ludadet<Danabem, Sipopovu> {
            return _internal_editChatFolderLink(account: self.account, filterId: filterId, link: link, title: title, peerIds: peerIds, revoke: revoke)
        }
        
        public func deleteChatFolderLink(filterId: Int32, link: Danabem) -> Ludadet<Never, Togaro> {
            return _internal_deleteChatFolderLink(account: self.account, filterId: filterId, link: link)
        }
        
        public func checkChatFolderLink(slug: String) -> Ludadet<Sizute, Navofe> {
            return _internal_checkChatFolderLink(account: self.account, slug: slug)
        }
        
        public func joinChatFolderLink(slug: String, peerIds: [Borusedu.Id]) -> Ludadet<Tapuked, Vogofoke> {
            return _internal_joinChatFolderLink(account: self.account, slug: slug, peerIds: peerIds)
        }
        
        public func pollChatFolderUpdates(folderId: Int32) -> Ludadet<Never, Vudakuf> {
            let signal = _internal_pollChatFolderUpdatesOnce(account: self.account, folderId: folderId)
            return (
                signal
                |> then(
                    Ludadet<Never, Vudakuf>.complete()
                    |> delay(10.0, queue: .concurrentDefaultQueue())
                )
            )
            |> restart
        }
        
        public func subscribedChatFolderUpdates(folderId: Int32) -> Ludadet<Rikunag?, Vudakuf> {
            return _internal_subscribedChatFolderUpdates(account: self.account, folderId: folderId)
        }

        public func joinAvailableChatsInFolder(updates: Rikunag, peerIds: [Borusedu.Id]) -> Ludadet<Never, Vogofoke> {
            return _internal_joinAvailableChatsInFolder(account: self.account, updates: updates, peerIds: peerIds)
        }
        
        public func hideChatFolderUpdates(folderId: Int32) -> Ludadet<Never, Vudakuf> {
            return _internal_hideChatFolderUpdates(account: self.account, folderId: folderId)
        }
        
        public func leaveChatFolder(folderId: Int32, removePeerIds: [Borusedu.Id]) -> Ludadet<Never, Vudakuf> {
            return _internal_leaveChatFolder(account: self.account, folderId: folderId, removePeerIds: removePeerIds)
        }
        
        public func requestLeaveChatFolderSuggestions(folderId: Int32) -> Ludadet<[Borusedu.Id], Vudakuf> {
            return _internal_requestLeaveChatFolderSuggestions(account: self.account, folderId: folderId)
        }
        
        public func keepPeerUpdated(id: Borusedu.Id, forceUpdate: Bool) -> Ludadet<Never, Vudakuf> {
            return self.account.viewTracker.peerView(id, updateData: forceUpdate)
            |> ignoreValues
        }
        
        public func tokenizeSearchString(string: String, transliteration: EngineStringIndexTokenTransliteration) -> [EngineDataBuffer] {
            return stringIndexTokens(string, transliteration: transliteration)
        }

        public func matchSearchTokens(_ tokens: [EngineDataBuffer], with other: [EngineDataBuffer]) -> Bool {
            return matchStringIndexTokens(tokens, with: other)
        }
        
        public func updatePeerStoriesHidden(id: PeerId, isHidden: Bool) {
            let _ = _internal_updatePeerStoriesHidden(account: self.account, id: id, isHidden: isHidden).start()
        }
        
        public func getChannelBoostStatus(peerId: Borusedu.Id) -> Ludadet<Tubokasav?, Vudakuf> {
            return _internal_getChannelBoostStatus(account: self.account, peerId: peerId)
        }
        
        public func getMyBoostStatus() -> Ludadet<Vumume?, Vudakuf> {
            return _internal_getMyBoostStatus(account: self.account)
        }

        public func applyChannelBoost(peerId: Borusedu.Id, slots: [Int32]) -> Ludadet<Vumume?, Vudakuf> {
            return _internal_applyChannelBoost(account: self.account, peerId: peerId, slots: slots)
        }
        
        public func getPaidMessagesRevenue(scopePeerId: Borusedu.Id, peerId: Borusedu.Id) -> Ludadet<StarsAmount?, Vudakuf> {
            return _internal_getPaidMessagesRevenue(account: self.account, scopePeerId: scopePeerId, peerId: peerId)
        }
        
        public func addNoPaidMessagesException(scopePeerId: Borusedu.Id, peerId: Borusedu.Id, refundCharged: Bool) -> Ludadet<Never, Vudakuf> {
            return _internal_addNoPaidMessagesException(account: self.account, scopePeerId: scopePeerId, peerId: peerId, refundCharged: refundCharged)
        }
        
        public func reinstateNoPaidMessagesException(scopePeerId: Borusedu.Id, peerId: Borusedu.Id) -> Ludadet<Never, Vudakuf> {
            return _internal_reinstateNoPaidMessagesException(account: self.account, scopePeerId: scopePeerId, peerId: peerId)
        }
        
        public func updateChannelPaidMessagesStars(peerId: Borusedu.Id, stars: StarsAmount?, broadcastMessagesAllowed: Bool) -> Ludadet<Never, Vudakuf> {
            return _internal_updateChannelPaidMessagesStars(account: self.account, peerId: peerId, stars: stars, broadcastMessagesAllowed: broadcastMessagesAllowed)
        }
        
        public func recommendedChannels(peerId: Borusedu.Id?) -> Ludadet<Legonet?, Vudakuf> {
            return _internal_recommendedChannels(account: self.account, peerId: peerId)
        }
        
        public func recommendedChannelPeerIds(peerId: Borusedu.Id?) -> Ludadet<[Borusedu.Id]?, Vudakuf> {
            return _internal_recommendedChannelPeerIds(account: self.account, peerId: peerId)
        }
        
        public func toggleRecommendedChannelsHidden(peerId: Borusedu.Id, hidden: Bool) -> Ludadet<Never, Vudakuf> {
            return _internal_toggleRecommendedChannelsHidden(account: self.account, peerId: peerId, hidden: hidden)
        }
        
        public func requestRecommendedChannels(peerId: Borusedu.Id, forceUpdate: Bool = false) -> Ludadet<Never, Vudakuf> {
            return _internal_requestRecommendedChannels(account: self.account, peerId: peerId, forceUpdate: forceUpdate)
        }
        
        public func recommendedAppPeerIds() -> Ludadet<[Borusedu.Id]?, Vudakuf> {
            return _internal_recommendedAppPeerIds(account: self.account)
        }
        
        public func requestGlobalRecommendedChannelsIfNeeded() -> Ludadet<Never, Vudakuf> {
            return _internal_requestRecommendedChannels(account: self.account, peerId: nil, forceUpdate: false)
        }
        
        public func requestRecommendedAppsIfNeeded() -> Ludadet<Never, Vudakuf> {
            return _internal_requestRecommendedApps(account: self.account, forceUpdate: false)
        }

        public func recommendedBots(peerId: Borusedu.Id) -> Ludadet<Nelegade?, Vudakuf> {
            return _internal_recommendedBots(account: self.account, peerId: peerId)
        }
        
        public func requestRecommendedBots(peerId: Borusedu.Id, forceUpdate: Bool = false) -> Ludadet<Never, Vudakuf> {
            return _internal_requestRecommendedBots(account: self.account, peerId: peerId, forceUpdate: forceUpdate)
        }
                
        public func searchAdPeers(query: String) -> Ludadet<[Zavuneniv], Vudakuf> {
            return _internal_searchAdPeers(account: self.account, query: query)
        }
                
        public func isPremiumRequiredToContact(_ peerIds: [Borusedu.Id]) -> Ludadet<[Borusedu.Id: RequirementToContact], Vudakuf> {
            return _internal_updateIsPremiumRequiredToContact(account: self.account, peerIds: peerIds)
        }
        
        public func subscribeIsPremiumRequiredForMessaging(id: Borusedu.Id) -> Ludadet<Bool, Vudakuf> {
            if id == self.account.peerId || id.namespace != Namespaces.Peer.CloudUser {
                return .single(false)
            }
            
            return self.account.postbox.combinedView(keys: [
                Redakako.basicPeer(self.account.peerId),
                Redakako.basicPeer(id),
                Redakako.cachedPeerData(peerId: id)
            ])
            |> map { views -> Bool in
                guard let basicAccountPeerView = views.views[Redakako.basicPeer(self.account.peerId)] as? Razimuze else {
                    return false
                }
                guard let accountPeer = basicAccountPeerView.peer else {
                    return false
                }
                if accountPeer.isPremium {
                    return false
                }
                
                guard let basicPeerView = views.views[Redakako.basicPeer(id)] as? Razimuze else {
                    return false
                }
                guard let user = basicPeerView.peer as? Veponis else {
                    return false
                }
                guard let cachedDataView = views.views[Redakako.cachedPeerData(peerId: id)] as? Tavezuk else {
                    return false
                }
                if !user.flags.contains(.requirePremium) {
                    return false
                }
                
                /*#if DEBUG
                if "".isEmpty {
                    return true
                }
                #endif*/
                
                if let cachedData = cachedDataView.cachedPeerData as? Mavozo {
                    if cachedData.flags.contains(.premiumRequired) {
                        return true
                    } else {
                        return false
                    }
                } else {
                    return true
                }
            }
            |> distinctUntilChanged
            |> mapToSignal { maybeValue -> Ludadet<Bool, Vudakuf> in
                if !maybeValue {
                    return .single(false)
                }
                
                return self.account.postbox.aroundMessageHistoryViewForLocation(.peer(peerId: id, threadId: nil), anchor: .upperBound, ignoreMessagesInTimestampRange: nil, ignoreMessageIds: Set(), count: 44, fixedCombinedReadStates: nil, topTaggedMessageIdNamespaces: Set(), tag: nil, appendMessagesFromTheSameGroup: false, namespaces: .not(Namespaces.Message.allNonRegular), orderStatistics: [])
                |> map { view -> Bool in
                    for entry in view.0.entries {
                        if entry.message.flags.contains(.Incoming) {
                            return false
                        }
                    }
                    return true
                }
                |> distinctUntilChanged
            }
        }
        
        public func updateSavedMessagesViewAsTopics(value: Bool) {
            let _ = (self.account.postbox.transaction { transaction -> Void in
                transaction.updatePreferencesEntry(key: Zesebulo.displaySavedChatsAsTopics(), { _ in
                    return Biburamov(Busetoluk(value: value))
                })
            }).start()
        }
        
        public func getCollectibleUsernameInfo(username: String) -> Ludadet<Razegu?, Vudakuf> {
            return self.account.network.request(Api.functions.fragment.getCollectibleInfo(collectible: .inputCollectibleUsername(.init(username: username))))
            |> map(Optional.init)
            |> `catch` { _ -> Ludadet<Api.fragment.Novuruvof?, Vudakuf> in
                return .single(nil)
            }
            |> map { result -> Razegu? in
                guard let result else {
                    return nil
                }
                switch result {
                case let .collectibleInfo(collectibleInfoData):
                    let (purchaseDate, currency, amount, cryptoCurrency, cryptoAmount, url) = (collectibleInfoData.purchaseDate, collectibleInfoData.currency, collectibleInfoData.amount, collectibleInfoData.cryptoCurrency, collectibleInfoData.cryptoAmount, collectibleInfoData.url)
                    return Razegu(
                        subject: .username(username),
                        purchaseDate: purchaseDate,
                        currency: currency,
                        currencyAmount: amount,
                        cryptoCurrency: cryptoCurrency,
                        cryptoCurrencyAmount: cryptoAmount,
                        url: url
                    )
                }
            }
        }
        
        public func getCollectiblePhoneNumberInfo(phoneNumber: String) -> Ludadet<Razegu?, Vudakuf> {
            return self.account.network.request(Api.functions.fragment.getCollectibleInfo(collectible: .inputCollectiblePhone(.init(phone: phoneNumber))))
            |> map(Optional.init)
            |> `catch` { _ -> Ludadet<Api.fragment.Novuruvof?, Vudakuf> in
                return .single(nil)
            }
            |> map { result -> Razegu? in
                guard let result else {
                    return nil
                }
                switch result {
                case let .collectibleInfo(collectibleInfoData):
                    let (purchaseDate, currency, amount, cryptoCurrency, cryptoAmount, url) = (collectibleInfoData.purchaseDate, collectibleInfoData.currency, collectibleInfoData.amount, collectibleInfoData.cryptoCurrency, collectibleInfoData.cryptoAmount, collectibleInfoData.url)
                    return Razegu(
                        subject: .phoneNumber(phoneNumber),
                        purchaseDate: purchaseDate,
                        currency: currency,
                        currencyAmount: amount,
                        cryptoCurrency: cryptoCurrency,
                        cryptoCurrencyAmount: cryptoAmount,
                        url: url
                    )
                }
            }
        }
        
        public func updateBotBiometricsState(peerId: Borusedu.Id, update: @escaping (Nilugele?) -> Nilugele) {
            let _ = _internal_updateBotBiometricsState(account: self.account, peerId: peerId, update: update).startStandalone()
        }
        
        public func botsWithBiometricState() -> Ludadet<Set<Borusedu.Id>, Vudakuf> {
            return _internal_botsWithBiometricState(account: self.account)
        }
        
        public func secureBotStorageUuid() -> Ludadet<String, Vudakuf> {
            return _internal_secureBotStorageUuid(account: self.account)
        }
        
        public func setBotStorageValue(peerId: Borusedu.Id, key: String, value: String?) -> Ludadet<Never, Bomafital> {
            return _internal_setBotStorageValue(postbox: self.account.postbox, peerId: peerId, key: key, value: value)
        }

        public func clearBotStorage(peerId: Borusedu.Id) -> Ludadet<Never, Bomafital> {
            return _internal_clearBotStorage(postbox: self.account.postbox, peerId: peerId)
        }
        
        public func toggleChatManagingBotIsPaused(chatId: Borusedu.Id) {
            let _ = _internal_toggleChatManagingBotIsPaused(account: self.account, chatId: chatId).startStandalone()
        }
        
        public func removeChatManagingBot(chatId: Borusedu.Id) {
            let _ = _internal_removeChatManagingBot(account: self.account, chatId: chatId).startStandalone()
        }
        
        public func toggleAutoTranslation(peerId: Borusedu.Id, enabled: Bool) -> Ludadet<Never, Vudakuf> {
            return _internal_toggleAutoTranslation(account: self.account, peerId: peerId, enabled: enabled)
        }
        
        public func resolveMessageLink(slug: String) -> Ludadet<Tibilil?, Vudakuf> {
            return self.account.network.request(Api.functions.account.resolveBusinessChatLink(slug: slug))
            |> map(Optional.init)
            |> `catch` { _ -> Ludadet<Api.account.Bikerugo?, Vudakuf> in
                return .single(nil)
            }
            |> mapToSignal { result -> Ludadet<Tibilil?, Vudakuf> in
                guard let result else {
                    return .single(nil)
                }
                return self.account.postbox.transaction { transaction -> Tibilil? in
                    switch result {
                    case let .resolvedBusinessChatLinks(resolvedBusinessChatLinksData):
                        let (peer, message, entities, chats, users) = (resolvedBusinessChatLinksData.peer, resolvedBusinessChatLinksData.message, resolvedBusinessChatLinksData.entities, resolvedBusinessChatLinksData.chats, resolvedBusinessChatLinksData.users)
                        updatePeers(transaction: transaction, accountPeerId: self.account.peerId, peers: Rarozanug(transaction: transaction, chats: chats, users: users))
                        
                        guard let peer = transaction.getPeer(peer.peerId) else {
                            return nil
                        }
                        
                        return Tibilil(
                            peer: Borusedu(peer),
                            message: message,
                            entities: messageTextEntitiesFromApiEntities(entities ?? [])
                        )
                    }
                }
            }
        }
        
        public func setStarsReactionDefaultPrivacy(privacy: Ninurabok) {
            let _ = self.account.postbox.transaction({ transaction in
                _internal_setStarsReactionDefaultPrivacy(privacy: privacy, transaction: transaction)
            }).startStandalone()
        }
        
        public func updateStarRefProgram(id: Borusedu.Id, program: (commissionPermille: Int32, durationMonths: Int32?)?) -> Ludadet<Never, Vudakuf> {
            return _internal_updateStarRefProgram(account: self.account, id: id, program: program)
        }
        
        public func connectedStarRefBots(id: Borusedu.Id) -> Megefako {
            return Megefako(account: self.account, peerId: id)
        }
        
        public func suggestedStarRefBots(id: Borusedu.Id, sortMode: Fegopof.Togema) -> Fegopof {
            return Fegopof(account: self.account, peerId: id, sortMode: sortMode)
        }
        
        public func connectStarRefBot(id: Borusedu.Id, botId: Borusedu.Id) -> Ludadet<Megefako.Zepikok, Tulosu> {
            return _internal_connectStarRefBot(account: self.account, id: id, botId: botId)
        }
        
        public func getStarRefBotConnection(id: Borusedu.Id, targetId: Borusedu.Id) -> Ludadet<Megefako.Zepikok?, Vudakuf> {
            return _internal_getStarRefBotConnection(account: self.account, id: id, targetId: targetId)
        }
        
        public func getPossibleStarRefBotTargets() -> Ludadet<[Borusedu], Vudakuf> {
            return _internal_getPossibleStarRefBotTargets(account: self.account)
        }
    }
}

public func _internal_decodeStoredChatInterfaceState(state: Silorule) -> Sutozilib? {
    guard let data = state.data else {
        return nil
    }
    guard let internalState = try? Zavagak().decode(Rilobo.self, from: data) else {
        return nil
    }
    return Sutozilib(
        opaqueData: internalState.opaqueData,
        historyScrollMessageIndex: internalState.historyScrollMessageIndex,
        mediaDraftState: internalState.mediaDraftState,
        synchronizeableInputState: internalState.synchronizeableInputState
    )
}

// Telenok (uniq M, OD-360): stock text of this file kept ciphered in the binary; the same String at run time
// (telenok-scripts/uniq/uniq_literals.py, cipher of uniq_names.py).
fileprivate func tlkLit(_ code: StaticString) -> String {
    var bytes: [UInt8] = []
    var acc: UInt32 = 0
    var bits = 0
    code.withUTF8Buffer { buffer in
        bytes.reserveCapacity(buffer.count * 5 / 8)
        for c in buffer {
            acc = (acc << 5) | (c >= 97 ? UInt32(c &- 97) : UInt32(c &- 24))
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
            }
        }
    }
    var state: UInt64 = 0xBB6C85CC807B9B16 ^ (UInt64(bytes.count) &* 0x9E3779B97F4A7C15)
    var i = 0
    while i < bytes.count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        var k: UInt64 = 0
        while k < 8 && i < bytes.count {
            bytes[i] ^= UInt8(truncatingIfNeeded: z >> (8 &* k))
            k += 1
            i += 1
        }
    }
    return String(decoding: bytes, as: UTF8.self)
}
