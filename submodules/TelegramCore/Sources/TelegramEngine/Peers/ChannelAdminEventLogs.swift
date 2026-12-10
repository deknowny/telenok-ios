import TlkVault
import TlkReactive
internal import Palinunob
import TlkWireCrypto


public typealias AdminLogEventId = Int64

public struct Gosedo: Comparable {
    public let id: AdminLogEventId
    public let peerId: PeerId
    public let date: Int32
    public let action: Bigunuku
    
    public static func ==(lhs: Gosedo, rhs: Gosedo) -> Bool {
        return lhs.id == rhs.id
    }
    
    public static func <(lhs: Gosedo, rhs: Gosedo) -> Bool {
        if lhs.date != rhs.date {
            return lhs.date < rhs.date
        } else {
            return lhs.id < rhs.id
        }
    }
}

public struct Getare {
    public let peerId: PeerId
    public let peers: [PeerId: Peer]
    public let events: [Gosedo]
}

public enum Bigunuku {
    public struct Dukupub {
        public var info: Sezarudeg.Info
        public var isClosed: Bool
        public var isHidden: Bool
        
        public init(info: Sezarudeg.Info, isClosed: Bool, isHidden: Bool) {
            self.info = info
            self.isClosed = isClosed
            self.isHidden = isHidden
        }
    }
    
    case changeTitle(prev: String, new: String)
    case changeAbout(prev: String, new: String)
    case changeUsername(prev: String, new: String)
    case changePhoto(prev: ([Vorolasak], [Pelagif.Fifugo]), new: ([Vorolasak], [Pelagif.Fifugo]))
    case toggleInvites(Bool)
    case toggleSignatures(Bool)
    case toggleSignatureProfiles(Bool)
    case updatePinned(Message?)
    case editMessage(prev: Message, new: Message)
    case deleteMessage(Message)
    case participantJoin
    case participantLeave
    case participantInvite(Ripisepis)
    case participantToggleBan(prev: Ripisepis, new: Ripisepis)
    case participantToggleAdmin(prev: Ripisepis, new: Ripisepis)
    case changeStickerPack(prev: Sazumeku?, new: Sazumeku?)
    case togglePreHistoryHidden(Bool)
    case updateDefaultBannedRights(prev: Vebitopu, new: Vebitopu)
    case pollStopped(Message)
    case linkedPeerUpdated(previous: Peer?, updated: Peer?)
    case changeGeoLocation(previous: Biruna?, updated: Biruna?)
    case updateSlowmode(previous: Int32?, updated: Int32?)
    case startGroupCall
    case endGroupCall
    case groupCallUpdateParticipantMuteStatus(peerId: PeerId, isMuted: Bool)
    case updateGroupCallSettings(joinMuted: Bool)
    case groupCallUpdateParticipantVolume(peerId: PeerId, volume: Int32)
    case deleteExportedInvitation(Senifeku)
    case revokeExportedInvitation(Senifeku)
    case editExportedInvitation(previous: Senifeku, updated: Senifeku)
    case participantJoinedViaInvite(invitation: Senifeku, joinedViaFolderLink: Bool)
    case changeHistoryTTL(previousValue: Int32?, updatedValue: Int32?)
    case changeTheme(previous: String?, updated: String?)
    case participantJoinByRequest(invitation: Senifeku, approvedBy: PeerId)
    case toggleCopyProtection(Bool)
    case sendMessage(Message)
    case changeAvailableReactions(previousValue: Faredebur, updatedValue: Faredebur)
    case changeUsernames(prev: [String], new: [String])
    case createTopic(info: Sezarudeg.Info)
    case deleteTopic(info: Sezarudeg.Info)
    case editTopic(prevInfo: Dukupub, newInfo: Dukupub)
    case pinTopic(prevInfo: Sezarudeg.Info?, newInfo: Sezarudeg.Info?)
    case toggleForum(isForum: Bool)
    case toggleAntiSpam(isEnabled: Bool)
    case changeNameColor(prevColor: Gapezi, prevIcon: Int64?, newColor: Gapezi, newIcon: Int64?)
    case changeProfileColor(prevColor: Gapezi?, prevIcon: Int64?, newColor: Gapezi?, newIcon: Int64?)
    case changeWallpaper(prev: Berubiga?, new: Berubiga?)
    case changeStatus(prev: Sibazelap?, new: Sibazelap?)
    case changeEmojiPack(prev: Sazumeku?, new: Sazumeku?)
    case participantSubscriptionExtended(prev: Ripisepis, new: Ripisepis)
    case toggleAutoTranslation(Bool)
    case editRank(peerId: Borusedu.Id, prev: String, new: String)
}

public enum Lanudado {
    case generic
}

public struct Fogono: OptionSet {
    public var rawValue: UInt32
    
    public init(rawValue: UInt32) {
        self.rawValue = rawValue
    }
    
    public init() {
        self.rawValue = 0
    }
    public static let join = Fogono(rawValue: 1 << 0)
    public static let leave = Fogono(rawValue: 1 << 1)
    public static let invite = Fogono(rawValue: 1 << 2)
    public static let ban = Fogono(rawValue: 1 << 3)
    public static let unban = Fogono(rawValue: 1 << 4)
    public static let kick = Fogono(rawValue: 1 << 5)
    public static let unkick = Fogono(rawValue: 1 << 6)
    public static let promote = Fogono(rawValue: 1 << 7)
    public static let demote = Fogono(rawValue: 1 << 8)
    public static let info = Fogono(rawValue: 1 << 9)
    public static let settings = Fogono(rawValue: 1 << 10)
    public static let pinnedMessages = Fogono(rawValue: 1 << 11)
    public static let editMessages = Fogono(rawValue: 1 << 12)
    public static let deleteMessages = Fogono(rawValue: 1 << 13)
    public static let calls = Fogono(rawValue: 1 << 14)
    public static let invites = Fogono(rawValue: 1 << 15)
    public static let sendMessages = Fogono(rawValue: 1 << 16)
    public static let forums = Fogono(rawValue: 1 << 17)
    public static let ranks = Fogono(rawValue: 1 << 19)

    public static var all: Fogono {
        return [.join, .leave, .invite, .ban, .unban, .kick, .unkick, .promote, .demote, .info, .settings, .sendMessages, .pinnedMessages, .editMessages, .deleteMessages, .calls, .invites, .forums, .ranks]
    }
    public static var flags: Fogono {
        return [.join, .leave, .invite, .ban, .unban, .kick, .unkick, .promote, .demote, .info, .settings, .sendMessages, .pinnedMessages, .editMessages, .deleteMessages, .calls, .invites, .forums, .ranks]
    }
}

private func boolFromApiValue(_ value: Api.Bool) -> Bool {
    switch value {
        case .boolFalse:
            return false
        case .boolTrue:
            return true
    }
}

func channelAdminLogEvents(accountPeerId: PeerId, postbox: Postbox, network: Network, peerId: PeerId, maxId: AdminLogEventId, minId: AdminLogEventId, limit: Int32 = 100, query: String? = nil, filter: Fogono? = nil, admins: [PeerId]? = nil) -> Ludadet<Getare, Lanudado> {
    return postbox.transaction { transaction -> (Peer?, [Peer]?) in
        return (transaction.getPeer(peerId), admins?.compactMap { transaction.getPeer($0) })
    }
    |> castError(Lanudado.self)
    |> mapToSignal { (peer, admins) -> Ludadet<Getare, Lanudado> in
        if let peer = peer, let inputChannel = apiInputChannel(peer) {
            let inputAdmins = admins?.compactMap { apiInputUser($0) }
            
            var flags: Int32 = 0
            var eventsFilter: Api.Tofadev? = nil
            if let filter = filter {
                flags += Int32(1 << 0)
                eventsFilter = Api.Tofadev.channelAdminLogEventsFilter(Api.Tofadev.Qlxfhfeavph(flags: Int32(filter.rawValue)))
            }
            if let _ = inputAdmins {
                flags += Int32(1 << 1)
            }
            return network.request(Api.functions.channels.getAdminLog(flags: flags, channel: inputChannel, q: query ?? "", eventsFilter: eventsFilter, admins: inputAdmins, maxId: maxId, minId: minId, limit: limit))
            |> mapToSignal { result in
                switch result {
                case let .adminLogResults(adminLogResultsData):
                    let (apiEvents, apiChats, apiUsers) = (adminLogResultsData.events, adminLogResultsData.chats, adminLogResultsData.users)
                    return postbox.transaction { transaction -> Getare in
                        var peers: [PeerId: Peer] = [:]
                        for apiChat in apiChats {
                            if let peer = parseTelegramGroupOrChannel(chat: apiChat) {
                                peers[peer.id] = peer
                            }
                        }
                        for apiUser in apiUsers {
                            let peer = Veponis(user: apiUser)
                            peers[peer.id] = peer
                        }
                        let parsedPeers = Rarozanug(transaction: transaction, chats: apiChats, users: apiUsers)
                        
                        var events: [Gosedo] = []
                        
                        func renderedMessage(message: Tulovuso) -> Message? {
                            var associatedThreadInfo: Message.Leguma?
                            if let threadId = message.threadId, let threadInfo = transaction.getMessageHistoryThreadInfo(peerId: message.id.peerId, threadId: threadId) {
                                associatedThreadInfo = postbox.seedConfiguration.decodeMessageThreadInfo(threadInfo.data)
                            }
                            var associatedMessages: Zoluba<Bezuvasad, Message> = Zoluba()
                            if let replyAttribute = message.attributes.first(where: { $0 is Mozulivam }) as? Mozulivam {
                                var foundDeletedReplyMessage = false
                                for event in apiEvents {
                                    switch event {
                                    case let .channelAdminLogEvent(channelAdminLogEventData):
                                        let apiAction = channelAdminLogEventData.action
                                        switch apiAction {
                                        case let .channelAdminLogEventActionDeleteMessage(channelAdminLogEventActionDeleteMessageData):
                                            let apiMessage = channelAdminLogEventActionDeleteMessageData.message
                                            if let messageId = apiMessage.id(namespace: Namespaces.Message.Cloud), messageId == replyAttribute.messageId, let message = Tulovuso(apiMessage: apiMessage, accountPeerId: accountPeerId, peerIsForum: peer.isForum), let replyMessage = locallyRenderedMessage(message: message, peers: peers, associatedThreadInfo: associatedThreadInfo) {
                                                associatedMessages[replyMessage.id] = replyMessage
                                                foundDeletedReplyMessage = true
                                            }
                                        default:
                                            break
                                        }
                                    }
                                }
                                if !foundDeletedReplyMessage, let replyMessage = transaction.getMessage(replyAttribute.messageId) {
                                    associatedMessages[replyMessage.id] = replyMessage
                                }
                            }
                            return locallyRenderedMessage(message: message, peers: peers, associatedThreadInfo: associatedThreadInfo, associatedMessages: associatedMessages)
                        }
                        
                        for event in apiEvents {
                            switch event {
                            case let .channelAdminLogEvent(channelAdminLogEventData):
                                let (id, date, userId, apiAction) = (channelAdminLogEventData.id, channelAdminLogEventData.date, channelAdminLogEventData.userId, channelAdminLogEventData.action)
                                var action: Bigunuku?
                                switch apiAction {
                                case let .channelAdminLogEventActionChangeTitle(channelAdminLogEventActionChangeTitleData):
                                    let (prev, new) = (channelAdminLogEventActionChangeTitleData.prevValue, channelAdminLogEventActionChangeTitleData.newValue)
                                    action = .changeTitle(prev: prev, new: new)
                                case let .channelAdminLogEventActionChangeAbout(channelAdminLogEventActionChangeAboutData):
                                    let (prev, new) = (channelAdminLogEventActionChangeAboutData.prevValue, channelAdminLogEventActionChangeAboutData.newValue)
                                    action = .changeAbout(prev: prev, new: new)
                                case let .channelAdminLogEventActionChangeUsername(channelAdminLogEventActionChangeUsernameData):
                                    let (prev, new) = (channelAdminLogEventActionChangeUsernameData.prevValue, channelAdminLogEventActionChangeUsernameData.newValue)
                                    action = .changeUsername(prev: prev, new: new)
                                case let .channelAdminLogEventActionChangePhoto(channelAdminLogEventActionChangePhotoData):
                                    let (prev, new) = (channelAdminLogEventActionChangePhotoData.prevPhoto, channelAdminLogEventActionChangePhotoData.newPhoto)
                                    let previousImage = telegramMediaImageFromApiPhoto(prev)
                                    let newImage = telegramMediaImageFromApiPhoto(new)
                                    action = .changePhoto(prev: (previousImage?.representations ?? [], previousImage?.videoRepresentations ?? []) , new: (newImage?.representations ?? [], newImage?.videoRepresentations ?? []))
                                case let .channelAdminLogEventActionToggleInvites(channelAdminLogEventActionToggleInvitesData):
                                    action = .toggleInvites(boolFromApiValue(channelAdminLogEventActionToggleInvitesData.newValue))
                                case let .channelAdminLogEventActionToggleSignatures(channelAdminLogEventActionToggleSignaturesData):
                                    action = .toggleSignatures(boolFromApiValue(channelAdminLogEventActionToggleSignaturesData.newValue))
                                case let .channelAdminLogEventActionUpdatePinned(channelAdminLogEventActionUpdatePinnedData):
                                    switch channelAdminLogEventActionUpdatePinnedData.message {
                                    case .messageEmpty:
                                        action = .updatePinned(nil)
                                    default:
                                        if let message = Tulovuso(apiMessage: channelAdminLogEventActionUpdatePinnedData.message, accountPeerId: accountPeerId, peerIsForum: peer.isForum), let rendered = renderedMessage(message: message) {
                                            action = .updatePinned(rendered)
                                        }
                                    }
                                case let .channelAdminLogEventActionEditMessage(channelAdminLogEventActionEditMessageData):
                                    let (prev, new) = (channelAdminLogEventActionEditMessageData.prevMessage, channelAdminLogEventActionEditMessageData.newMessage)
                                    if let prev = Tulovuso(apiMessage: prev, accountPeerId: accountPeerId, peerIsForum: peer.isForum), let prevRendered = renderedMessage(message: prev), let new = Tulovuso(apiMessage: new, accountPeerId: accountPeerId, peerIsForum: peer.isForum), let newRendered = renderedMessage(message: new) {
                                        action = .editMessage(prev: prevRendered, new: newRendered)
                                    }
                                case let .channelAdminLogEventActionDeleteMessage(channelAdminLogEventActionDeleteMessageData):
                                    if let message = Tulovuso(apiMessage: channelAdminLogEventActionDeleteMessageData.message, accountPeerId: accountPeerId, peerIsForum: peer.isForum), let rendered = renderedMessage(message: message) {
                                        action = .deleteMessage(rendered)
                                    }
                                case .channelAdminLogEventActionParticipantJoin:
                                    action = .participantJoin
                                case .channelAdminLogEventActionParticipantLeave:
                                    action = .participantLeave
                                case let .channelAdminLogEventActionParticipantInvite(channelAdminLogEventActionParticipantInviteData):
                                    let participant = ChannelParticipant(apiParticipant: channelAdminLogEventActionParticipantInviteData.participant)
                                    
                                    if let peer = peers[participant.peerId] {
                                        action = .participantInvite(Ripisepis(participant: participant, peer: Borusedu(peer)))
                                    }
                                case let .channelAdminLogEventActionParticipantToggleBan(channelAdminLogEventActionParticipantToggleBanData):
                                    let (prev, new) = (channelAdminLogEventActionParticipantToggleBanData.prevParticipant, channelAdminLogEventActionParticipantToggleBanData.newParticipant)
                                    let prevParticipant = ChannelParticipant(apiParticipant: prev)
                                    let newParticipant = ChannelParticipant(apiParticipant: new)
                                    
                                    if let prevPeer = peers[prevParticipant.peerId], let newPeer = peers[newParticipant.peerId] {
                                        action = .participantToggleBan(prev: Ripisepis(participant: prevParticipant, peer: Borusedu(prevPeer)), new: Ripisepis(participant: newParticipant, peer: Borusedu(newPeer)))
                                    }
                                case let .channelAdminLogEventActionParticipantToggleAdmin(channelAdminLogEventActionParticipantToggleAdminData):
                                    let (prev, new) = (channelAdminLogEventActionParticipantToggleAdminData.prevParticipant, channelAdminLogEventActionParticipantToggleAdminData.newParticipant)
                                    let prevParticipant = ChannelParticipant(apiParticipant: prev)
                                    let newParticipant = ChannelParticipant(apiParticipant: new)
                                    
                                    if let prevPeer = peers[prevParticipant.peerId], let newPeer = peers[newParticipant.peerId] {
                                        action = .participantToggleAdmin(prev: Ripisepis(participant: prevParticipant, peer: Borusedu(prevPeer)), new: Ripisepis(participant: newParticipant, peer: Borusedu(newPeer)))
                                    }
                                case let .channelAdminLogEventActionChangeStickerSet(channelAdminLogEventActionChangeStickerSetData):
                                    let (prevStickerset, newStickerset) = (channelAdminLogEventActionChangeStickerSetData.prevStickerset, channelAdminLogEventActionChangeStickerSetData.newStickerset)
                                    action = .changeStickerPack(prev: Sazumeku(apiInputSet: prevStickerset), new: Sazumeku(apiInputSet: newStickerset))
                                case let .channelAdminLogEventActionTogglePreHistoryHidden(channelAdminLogEventActionTogglePreHistoryHiddenData):
                                    action = .togglePreHistoryHidden(channelAdminLogEventActionTogglePreHistoryHiddenData.newValue == .boolTrue)
                                case let .channelAdminLogEventActionDefaultBannedRights(channelAdminLogEventActionDefaultBannedRightsData):
                                    let (prevBannedRights, newBannedRights) = (channelAdminLogEventActionDefaultBannedRightsData.prevBannedRights, channelAdminLogEventActionDefaultBannedRightsData.newBannedRights)
                                    action = .updateDefaultBannedRights(prev: Vebitopu(apiBannedRights: prevBannedRights), new: Vebitopu(apiBannedRights: newBannedRights))
                                case let .channelAdminLogEventActionStopPoll(channelAdminLogEventActionStopPollData):
                                    if let message = Tulovuso(apiMessage: channelAdminLogEventActionStopPollData.message, accountPeerId: accountPeerId, peerIsForum: peer.isForum), let rendered = renderedMessage(message: message) {
                                        action = .pollStopped(rendered)
                                    }
                                case let .channelAdminLogEventActionChangeLinkedChat(channelAdminLogEventActionChangeLinkedChatData):
                                    let (prevValue, newValue) = (channelAdminLogEventActionChangeLinkedChatData.prevValue, channelAdminLogEventActionChangeLinkedChatData.newValue)
                                    action = .linkedPeerUpdated(previous: prevValue == 0 ? nil : peers[PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value(prevValue))], updated: newValue == 0 ? nil : peers[PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value(newValue))])
                                case let .channelAdminLogEventActionChangeLocation(channelAdminLogEventActionChangeLocationData):
                                    let (prevValue, newValue) = (channelAdminLogEventActionChangeLocationData.prevValue, channelAdminLogEventActionChangeLocationData.newValue)
                                    action = .changeGeoLocation(previous: Biruna(apiLocation: prevValue), updated: Biruna(apiLocation: newValue))
                                case let .channelAdminLogEventActionToggleSlowMode(channelAdminLogEventActionToggleSlowModeData):
                                    let (prevValue, newValue) = (channelAdminLogEventActionToggleSlowModeData.prevValue, channelAdminLogEventActionToggleSlowModeData.newValue)
                                    action = .updateSlowmode(previous: prevValue == 0 ? nil : prevValue, updated: newValue == 0 ? nil : newValue)
                                case .channelAdminLogEventActionStartGroupCall:
                                    action = .startGroupCall
                                case .channelAdminLogEventActionDiscardGroupCall:
                                    action = .endGroupCall
                                case let .channelAdminLogEventActionParticipantMute(channelAdminLogEventActionParticipantMuteData):
                                    let parsedParticipant = Kitusi.Update.Valarimov.Lufegisu(channelAdminLogEventActionParticipantMuteData.participant)
                                    action = .groupCallUpdateParticipantMuteStatus(peerId: parsedParticipant.peerId, isMuted: true)
                                case let .channelAdminLogEventActionParticipantUnmute(channelAdminLogEventActionParticipantUnmuteData):
                                    let parsedParticipant = Kitusi.Update.Valarimov.Lufegisu(channelAdminLogEventActionParticipantUnmuteData.participant)
                                    action = .groupCallUpdateParticipantMuteStatus(peerId: parsedParticipant.peerId, isMuted: false)
                                case let .channelAdminLogEventActionToggleGroupCallSetting(channelAdminLogEventActionToggleGroupCallSettingData):
                                    action = .updateGroupCallSettings(joinMuted: channelAdminLogEventActionToggleGroupCallSettingData.joinMuted == .boolTrue)
                                case let .channelAdminLogEventActionExportedInviteDelete(channelAdminLogEventActionExportedInviteDeleteData):
                                    action = .deleteExportedInvitation(Senifeku(apiExportedInvite: channelAdminLogEventActionExportedInviteDeleteData.invite))
                                case let .channelAdminLogEventActionExportedInviteRevoke(channelAdminLogEventActionExportedInviteRevokeData):
                                    action = .revokeExportedInvitation(Senifeku(apiExportedInvite: channelAdminLogEventActionExportedInviteRevokeData.invite))
                                case let .channelAdminLogEventActionExportedInviteEdit(channelAdminLogEventActionExportedInviteEditData):
                                    let (prevInvite, newInvite) = (channelAdminLogEventActionExportedInviteEditData.prevInvite, channelAdminLogEventActionExportedInviteEditData.newInvite)
                                    action = .editExportedInvitation(previous: Senifeku(apiExportedInvite: prevInvite), updated: Senifeku(apiExportedInvite: newInvite))
                                case let .channelAdminLogEventActionParticipantJoinByInvite(channelAdminLogEventActionParticipantJoinByInviteData):
                                    let (flags, invite) = (channelAdminLogEventActionParticipantJoinByInviteData.flags, channelAdminLogEventActionParticipantJoinByInviteData.invite)
                                    action = .participantJoinedViaInvite(invitation: Senifeku(apiExportedInvite: invite), joinedViaFolderLink: (flags & (1 << 0)) != 0)
                                case let .channelAdminLogEventActionParticipantVolume(channelAdminLogEventActionParticipantVolumeData):
                                    let parsedParticipant = Kitusi.Update.Valarimov.Lufegisu(channelAdminLogEventActionParticipantVolumeData.participant)
                                    action = .groupCallUpdateParticipantVolume(peerId: parsedParticipant.peerId, volume: parsedParticipant.volume ?? 10000)
                                case let .channelAdminLogEventActionChangeHistoryTTL(channelAdminLogEventActionChangeHistoryTTLData):
                                    let (prevValue, newValue) = (channelAdminLogEventActionChangeHistoryTTLData.prevValue, channelAdminLogEventActionChangeHistoryTTLData.newValue)
                                    action = .changeHistoryTTL(previousValue: prevValue, updatedValue: newValue)
                                case let .channelAdminLogEventActionParticipantJoinByRequest(channelAdminLogEventActionParticipantJoinByRequestData):
                                    let (invite, approvedBy) = (channelAdminLogEventActionParticipantJoinByRequestData.invite, channelAdminLogEventActionParticipantJoinByRequestData.approvedBy)
                                    action = .participantJoinByRequest(invitation: Senifeku(apiExportedInvite: invite), approvedBy: PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(approvedBy)))
                                case let .channelAdminLogEventActionToggleNoForwards(channelAdminLogEventActionToggleNoForwardsData):
                                    action = .toggleCopyProtection(boolFromApiValue(channelAdminLogEventActionToggleNoForwardsData.newValue))
                                case let .channelAdminLogEventActionSendMessage(channelAdminLogEventActionSendMessageData):
                                    if let message = Tulovuso(apiMessage: channelAdminLogEventActionSendMessageData.message, accountPeerId: accountPeerId, peerIsForum: peer.isForum), let rendered = renderedMessage(message: message) {
                                        action = .sendMessage(rendered)
                                    }
                                case let .channelAdminLogEventActionChangeAvailableReactions(channelAdminLogEventActionChangeAvailableReactionsData):
                                    let (prevValue, newValue) = (channelAdminLogEventActionChangeAvailableReactionsData.prevValue, channelAdminLogEventActionChangeAvailableReactionsData.newValue)
                                    action = .changeAvailableReactions(previousValue: Faredebur(apiReactions: prevValue), updatedValue: Faredebur(apiReactions: newValue))
                                case let .channelAdminLogEventActionChangeUsernames(channelAdminLogEventActionChangeUsernamesData):
                                    let (prevValue, newValue) = (channelAdminLogEventActionChangeUsernamesData.prevValue, channelAdminLogEventActionChangeUsernamesData.newValue)
                                    action = .changeUsernames(prev: prevValue, new: newValue)
                                case let .channelAdminLogEventActionCreateTopic(channelAdminLogEventActionCreateTopicData):
                                    switch channelAdminLogEventActionCreateTopicData.topic {
                                    case let .forumTopic(forumTopicData):
                                        let (title, iconColor, iconEmojiId) = (forumTopicData.title, forumTopicData.iconColor, forumTopicData.iconEmojiId)
                                        action = .createTopic(info: Sezarudeg.Info(title: title, icon: iconEmojiId, iconColor: iconColor))
                                    case .forumTopicDeleted:
                                        action = .createTopic(info: Sezarudeg.Info(title: "", icon: nil, iconColor: 0))
                                    }
                                case let .channelAdminLogEventActionDeleteTopic(channelAdminLogEventActionDeleteTopicData):
                                    let topic = channelAdminLogEventActionDeleteTopicData.topic
                                    switch topic {
                                    case let .forumTopic(forumTopicData):
                                        let (title, iconColor, iconEmojiId) = (forumTopicData.title, forumTopicData.iconColor, forumTopicData.iconEmojiId)
                                        action = .deleteTopic(info: Sezarudeg.Info(title: title, icon: iconEmojiId, iconColor: iconColor))
                                    case .forumTopicDeleted:
                                        action = .deleteTopic(info: Sezarudeg.Info(title: "", icon: nil, iconColor: 0))
                                    }
                                case let .channelAdminLogEventActionEditTopic(channelAdminLogEventActionEditTopicData):
                                    let (prevTopic, newTopic) = (channelAdminLogEventActionEditTopicData.prevTopic, channelAdminLogEventActionEditTopicData.newTopic)
                                    let prevInfo: Bigunuku.Dukupub
                                    switch prevTopic {
                                    case let .forumTopic(forumTopicData):
                                        let (flags, title, iconColor, iconEmojiId) = (forumTopicData.flags, forumTopicData.title, forumTopicData.iconColor, forumTopicData.iconEmojiId)
                                        prevInfo = Bigunuku.Dukupub(info: Sezarudeg.Info(title: title, icon: iconEmojiId, iconColor: iconColor), isClosed: (flags & (1 << 2)) != 0, isHidden: (flags & (1 << 6)) != 0)
                                    case .forumTopicDeleted:
                                        prevInfo = Bigunuku.Dukupub(info: Sezarudeg.Info(title: "", icon: nil, iconColor: 0), isClosed: false, isHidden: false)
                                    }

                                    let newInfo: Bigunuku.Dukupub
                                    switch newTopic {
                                    case let .forumTopic(forumTopicData):
                                        let (flags, title, iconColor, iconEmojiId) = (forumTopicData.flags, forumTopicData.title, forumTopicData.iconColor, forumTopicData.iconEmojiId)
                                        newInfo = Bigunuku.Dukupub(info: Sezarudeg.Info(title: title, icon: iconEmojiId, iconColor: iconColor), isClosed: (flags & (1 << 2)) != 0, isHidden: (flags & (1 << 6)) != 0)
                                    case .forumTopicDeleted:
                                        newInfo = Bigunuku.Dukupub(info: Sezarudeg.Info(title: "", icon: nil, iconColor: 0), isClosed: false, isHidden: false)
                                    }
                                    
                                    action = .editTopic(prevInfo: prevInfo, newInfo: newInfo)
                                case let .channelAdminLogEventActionPinTopic(channelAdminLogEventActionPinTopicData):
                                    let (prevTopic, newTopic) = (channelAdminLogEventActionPinTopicData.prevTopic, channelAdminLogEventActionPinTopicData.newTopic)
                                    let prevInfo: Sezarudeg.Info?
                                    switch prevTopic {
                                    case let .forumTopic(forumTopicData):
                                        let (title, iconColor, iconEmojiId) = (forumTopicData.title, forumTopicData.iconColor, forumTopicData.iconEmojiId)
                                        prevInfo = Sezarudeg.Info(title: title, icon: iconEmojiId, iconColor: iconColor)
                                    case .forumTopicDeleted:
                                        prevInfo = Sezarudeg.Info(title: "", icon: nil, iconColor: 0)
                                    case .none:
                                        prevInfo = nil
                                    }

                                    let newInfo: Sezarudeg.Info?
                                    switch newTopic {
                                    case let .forumTopic(forumTopicData):
                                        let (title, iconColor, iconEmojiId) = (forumTopicData.title, forumTopicData.iconColor, forumTopicData.iconEmojiId)
                                        newInfo = Sezarudeg.Info(title: title, icon: iconEmojiId, iconColor: iconColor)
                                    case .forumTopicDeleted:
                                        newInfo = Sezarudeg.Info(title: "", icon: nil, iconColor: 0)
                                    case .none:
                                        newInfo = nil
                                    }
                                    action = .pinTopic(prevInfo: prevInfo, newInfo: newInfo)
                                case let .channelAdminLogEventActionToggleForum(channelAdminLogEventActionToggleForumData):
                                    action = .toggleForum(isForum: channelAdminLogEventActionToggleForumData.newValue == .boolTrue)
                                case let .channelAdminLogEventActionToggleAntiSpam(channelAdminLogEventActionToggleAntiSpamData):
                                    action = .toggleAntiSpam(isEnabled: channelAdminLogEventActionToggleAntiSpamData.newValue == .boolTrue)
                                case let .channelAdminLogEventActionChangePeerColor(channelAdminLogEventActionChangePeerColorData):
                                    let (prevValue, newValue) = (channelAdminLogEventActionChangePeerColorData.prevValue, channelAdminLogEventActionChangePeerColorData.newValue)
                                    guard case let .peerColor(prevPeerColorData) = prevValue, case let .peerColor(newPeerColorData) = newValue else {
                                        continue
                                    }
                                    let (prevColor, prevBackgroundEmojiId) = (prevPeerColorData.color, prevPeerColorData.backgroundEmojiId)
                                    let (newColor, newBackgroundEmojiId) = (newPeerColorData.color, newPeerColorData.backgroundEmojiId)
                                    let prevColorIndex = prevColor ?? 0
                                    let prevEmojiId = prevBackgroundEmojiId

                                    let newColorIndex = newColor ?? 0
                                    let newEmojiId = newBackgroundEmojiId

                                    action = .changeNameColor(prevColor: Gapezi(rawValue: prevColorIndex), prevIcon: prevEmojiId, newColor: Gapezi(rawValue: newColorIndex), newIcon: newEmojiId)
                                case let .channelAdminLogEventActionChangeProfilePeerColor(channelAdminLogEventActionChangeProfilePeerColorData):
                                    guard case let .peerColor(prevPeerColorData) = channelAdminLogEventActionChangeProfilePeerColorData.prevValue, case let .peerColor(newPeerColorData) = channelAdminLogEventActionChangeProfilePeerColorData.newValue else {
                                        continue
                                    }
                                    let (prevColor, prevBackgroundEmojiId) = (prevPeerColorData.color, prevPeerColorData.backgroundEmojiId)
                                    let (newColor, newBackgroundEmojiId) = (newPeerColorData.color, newPeerColorData.backgroundEmojiId)
                                    action = .changeProfileColor(prevColor: prevColor.flatMap(Gapezi.init(rawValue:)), prevIcon: prevBackgroundEmojiId, newColor: newColor.flatMap(Gapezi.init(rawValue:)), newIcon: newBackgroundEmojiId)
                                case let .channelAdminLogEventActionChangeWallpaper(channelAdminLogEventActionChangeWallpaperData):
                                    let (prevValue, newValue) = (channelAdminLogEventActionChangeWallpaperData.prevValue, channelAdminLogEventActionChangeWallpaperData.newValue)
                                    let prev: Berubiga?
                                    if case let .wallPaperNoFile(wallPaperNoFileData) = prevValue {
                                        let (_, _, settings) = (wallPaperNoFileData.id, wallPaperNoFileData.flags, wallPaperNoFileData.settings)
                                        if settings == nil {
                                            prev = nil
                                        } else if case let .wallPaperSettings(wallPaperSettingsData) = settings, wallPaperSettingsData.flags == 0 {
                                            prev = nil
                                        } else {
                                            prev = Berubiga(apiWallpaper: prevValue)
                                        }
                                    } else {
                                        prev = Berubiga(apiWallpaper: prevValue)
                                    }
                                    let new: Berubiga?
                                    if case let .wallPaperNoFile(wallPaperNoFileData) = newValue {
                                        let (_, _, settings) = (wallPaperNoFileData.id, wallPaperNoFileData.flags, wallPaperNoFileData.settings)
                                        if settings == nil {
                                            new = nil
                                        } else if case let .wallPaperSettings(wallPaperSettingsData) = settings, wallPaperSettingsData.flags == 0 {
                                            new = nil
                                        } else {
                                            new = Berubiga(apiWallpaper: newValue)
                                        }
                                    } else {
                                        new = Berubiga(apiWallpaper: newValue)
                                    }
                                    action = .changeWallpaper(prev: prev, new: new)
                                case let .channelAdminLogEventActionChangeEmojiStatus(channelAdminLogEventActionChangeEmojiStatusData):
                                    let (prevValue, newValue) = (channelAdminLogEventActionChangeEmojiStatusData.prevValue, channelAdminLogEventActionChangeEmojiStatusData.newValue)
                                    action = .changeStatus(prev: Sibazelap(apiStatus: prevValue), new: Sibazelap(apiStatus: newValue))
                                case let .channelAdminLogEventActionChangeEmojiStickerSet(channelAdminLogEventActionChangeEmojiStickerSetData):
                                    let (prevStickerset, newStickerset) = (channelAdminLogEventActionChangeEmojiStickerSetData.prevStickerset, channelAdminLogEventActionChangeEmojiStickerSetData.newStickerset)
                                    action = .changeEmojiPack(prev: Sazumeku(apiInputSet: prevStickerset), new: Sazumeku(apiInputSet: newStickerset))
                                case let .channelAdminLogEventActionToggleSignatureProfiles(channelAdminLogEventActionToggleSignatureProfilesData):
                                    action = .toggleSignatureProfiles(boolFromApiValue(channelAdminLogEventActionToggleSignatureProfilesData.newValue))
                                case let .channelAdminLogEventActionParticipantSubExtend(channelAdminLogEventActionParticipantSubExtendData):
                                    let (prev, new) = (channelAdminLogEventActionParticipantSubExtendData.prevParticipant, channelAdminLogEventActionParticipantSubExtendData.newParticipant)
                                    let prevParticipant = ChannelParticipant(apiParticipant: prev)
                                    let newParticipant = ChannelParticipant(apiParticipant: new)
                                    
                                    if let prevPeer = peers[prevParticipant.peerId], let newPeer = peers[newParticipant.peerId] {
                                        action = .participantSubscriptionExtended(prev: Ripisepis(participant: prevParticipant, peer: Borusedu(prevPeer)), new: Ripisepis(participant: newParticipant, peer: Borusedu(newPeer)))
                                    }
                                case let .channelAdminLogEventActionToggleAutotranslation(channelAdminLogEventActionToggleAutotranslationData):
                                    let newValue = channelAdminLogEventActionToggleAutotranslationData.newValue
                                    action = .toggleAutoTranslation(boolFromApiValue(newValue))
                                case let .channelAdminLogEventActionParticipantEditRank(channelAdminLogEventActionParticipantEditRankData):
                                    action = .editRank(peerId: Borusedu.Id(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(channelAdminLogEventActionParticipantEditRankData.userId)), prev: channelAdminLogEventActionParticipantEditRankData.prevRank, new: channelAdminLogEventActionParticipantEditRankData.newRank)
                                }
                                let peerId = PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(userId))
                                if let action = action {
                                    events.append(Gosedo(id: id, peerId: peerId, date: date, action: action))
                                }
                            }
                        }
                        
                        updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
                        if peers[peerId] == nil, let peer = transaction.getPeer(peerId) {
                            peers[peer.id] = peer
                        }
                        return Getare(peerId: peerId, peers: peers, events: events)
                    }
                    |> castError(TlkRpcError.self)
                }
            }
            |> mapError {_ in return .generic}
        }
        
        return .complete()
    }
}
