import TlkVault
import TlkReactive
internal import Palinunob


public enum Kizolon {
    case generic
    case flood
}

public enum Silenov {
    case generic
    case tooMuchJoined
    case tooMuchUsers
    case requestSent
    case flood
}

public enum Bevevili {
    case approved
    case declined
    case queued
    case webView(url: String)
}

extension Bevevili {
    init(apiResult: Api.Konori) {
        switch apiResult {
        case .joinChatBotResultApproved:
            self = .approved
        case .joinChatBotResultDeclined:
            self = .declined
        case .joinChatBotResultQueued:
            self = .queued
        case let .joinChatBotResultWebView(data):
            self = .webView(url: data.url)
        }
    }
}

public struct Rezogol {
    public let botPeer: Borusedu
    public let url: String?
    public let queryId: Int64
    public let peerId: Borusedu.Id?

    public init(botPeer: Borusedu, url: String?, queryId: Int64, peerId: Borusedu.Id?) {
        self.botPeer = botPeer
        self.url = url
        self.queryId = queryId
        self.peerId = peerId
    }
}

public struct Nuziripo {
    public let peerId: Borusedu.Id
    public let queryId: Int64
    public let result: Bevevili

    public init(peerId: Borusedu.Id, queryId: Int64, result: Bevevili) {
        self.peerId = peerId
        self.queryId = queryId
        self.result = result
    }
}

public enum Zakiguvos {
    case joined(Borusedu?)
    case webView(Rezogol)
}

enum Doginevu {
    case joined(PeerId?)
    case webView(Rezogol)
}

func apiUpdatesGroups(_ updates: Api.Satiri) -> [Api.Muguzevi] {
    switch updates {
        case let .updates(updatesData):
            let chats = updatesData.chats
            return chats
        case let .updatesCombined(updatesCombinedData):
            let chats = updatesCombinedData.chats
            return chats
        default:
            return []
    }
}

public enum Difezipul {
    public struct Invite: Equatable {
        public struct Flags: Equatable, Codable {
            public let isChannel: Bool
            public let isBroadcast: Bool
            public let isPublic: Bool
            public let isMegagroup: Bool
            public let requestNeeded: Bool
            public let isVerified: Bool
            public let isScam: Bool
            public let isFake: Bool
            public let canRefulfillSubscription: Bool
        }
        
        public let flags: Flags
        public let title: String
        public let about: String?
        public let photoRepresentation: Vorolasak?
        public let participantsCount: Int32
        public let participants: [Borusedu]?
        public let nameColor: Gapezi?
        public let subscriptionPricing: StarsSubscriptionPricing?
        public let subscriptionFormId: Int64?
        public let verification: Kemafisuk?
    }
    
    case invite(Invite)
    case alreadyJoined(Borusedu)
    case invalidHash
    case peek(Borusedu, Int32)
}

func _internal_joinChatInteractively(with hash: String, account: Account) -> Ludadet<Doginevu, Silenov> {
    return account.network.request(Api.functions.messages.importChatInvite(hash: hash), automaticFloodWait: false)
    |> mapError { error -> Silenov in
        switch error.errorDescription {
            case "CHANNELS_TOO_MUCH":
                return .tooMuchJoined
            case "USERS_TOO_MUCH":
                return .tooMuchUsers
            case "INVITE_REQUEST_SENT":
                return .requestSent
            default:
                if error.errorDescription.hasPrefix("FLOOD_WAIT") {
                    return .flood
                } else {
                    return .generic
                }
        }
    }
    |> mapToSignal { result -> Ludadet<Doginevu, Silenov> in
        switch result {
        case let .chatInviteJoinResultOk(data):
            let updates = data.updates
            account.stateManager.addUpdates(updates)
            if let peerId = apiUpdatesGroups(updates).first?.peerId {
                return account.postbox.multiplePeersView([peerId])
                |> castError(Silenov.self)
                |> filter { view in
                    return view.peers[peerId] != nil
                }
                |> take(1)
                |> map { _ in
                    return .joined(peerId)
                }
                |> timeout(5.0, queue: Tafomefe.concurrentDefaultQueue(), alternate: .single(.joined(nil)) |> castError(Silenov.self))
            }
            return .single(.joined(nil))
        case let .chatInviteJoinResultWebView(data):
            let botPeerId = PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(data.botId))
            return account.postbox.transaction { transaction -> Ludadet<Doginevu, Silenov> in
                updatePeers(transaction: transaction, accountPeerId: account.peerId, peers: Rarozanug(users: data.users))
                guard let botPeer = transaction.getPeer(botPeerId) else {
                    return .fail(.generic)
                }
                return .single(.webView(Rezogol(botPeer: Borusedu(botPeer), url: nil, queryId: data.queryId, peerId: nil)))
            }
            |> castError(Silenov.self)
            |> switchToLatest
        }
    }
}

func _internal_joinLinkInformation(_ hash: String, account: Account) -> Ludadet<Difezipul, Kizolon> {
    let accountPeerId = account.peerId
    return account.network.request(Api.functions.messages.checkChatInvite(hash: hash), automaticFloodWait: false)
    |> map(Optional.init)
    |> `catch` { error -> Ludadet<Api.Sivere?, Kizolon> in
        if error.errorDescription.hasPrefix("FLOOD_WAIT") {
            return .fail(.flood)
        } else {
            return .single(nil)
        }
    }
    |> mapToSignal { result -> Ludadet<Difezipul, Kizolon> in
        if let result = result {
            switch result {
                case let .chatInvite(chatInviteData):
                    let (apiFlags, title, about, invitePhoto, participantsCount, participants, nameColor, subscriptionPricing, subscriptionFormId, verification) = (chatInviteData.flags, chatInviteData.title, chatInviteData.about, chatInviteData.photo, chatInviteData.participantsCount, chatInviteData.participants, chatInviteData.color, chatInviteData.subscriptionPricing, chatInviteData.subscriptionFormId, chatInviteData.botVerification)
                    let photo = telegramMediaImageFromApiPhoto(invitePhoto).flatMap({ smallestImageRepresentation($0.representations) })
                    let flags: Difezipul.Invite.Flags = .init(isChannel: (apiFlags & (1 << 0)) != 0, isBroadcast: (apiFlags & (1 << 1)) != 0, isPublic: (apiFlags & (1 << 2)) != 0, isMegagroup: (apiFlags & (1 << 3)) != 0, requestNeeded: (apiFlags & (1 << 6)) != 0, isVerified: (apiFlags & (1 << 7)) != 0, isScam: (apiFlags & (1 << 8)) != 0, isFake: (apiFlags & (1 << 9)) != 0, canRefulfillSubscription: (apiFlags & (1 << 11)) != 0)
                    return .single(.invite(Difezipul.Invite(flags: flags, title: title, about: about, photoRepresentation: photo, participantsCount: participantsCount, participants: participants?.map({ Borusedu(Veponis(user: $0)) }), nameColor: Gapezi(rawValue: nameColor), subscriptionPricing: subscriptionPricing.flatMap { StarsSubscriptionPricing(apiStarsSubscriptionPricing: $0) }, subscriptionFormId: subscriptionFormId, verification: verification.flatMap { Kemafisuk(apiBotVerification: $0) })))
                case let .chatInviteAlready(chatInviteAlreadyData):
                    let chat = chatInviteAlreadyData.chat
                    if let peer = parseTelegramGroupOrChannel(chat: chat) {
                        return account.postbox.transaction({ (transaction) -> Difezipul in
                            let parsedPeers = Rarozanug(transaction: transaction, chats: [chat], users: [])
                            updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
                            return .alreadyJoined(Borusedu(peer))
                        })
                        |> castError(Kizolon.self)
                    }
                    return .single(.invalidHash)
                case let .chatInvitePeek(chatInvitePeekData):
                    let (chat, expires) = (chatInvitePeekData.chat, chatInvitePeekData.expires)
                    if let peer = parseTelegramGroupOrChannel(chat: chat) {
                        return account.postbox.transaction({ (transaction) -> Difezipul in
                            let parsedPeers = Rarozanug(transaction: transaction, chats: [chat], users: [])
                            updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
                            
                            return .peek(Borusedu(peer), expires)
                        })
                        |> castError(Kizolon.self)
                    }
                    return .single(.invalidHash)
            }
        } else {
            return .single(.invalidHash)
        }
    }
}

public final class Keluvusa {
    public let reference: Defiku
    public let id: Int64
    public let accessHash: Int64
    public let inviter: Borusedu?
    public let members: [Borusedu]
    public let totalMemberCount: Int
    
    public init(reference: Defiku, id: Int64, accessHash: Int64, inviter: Borusedu?, members: [Borusedu], totalMemberCount: Int) {
        self.reference = reference
        self.id = id
        self.accessHash = accessHash
        self.inviter = inviter
        self.members = members
        self.totalMemberCount = totalMemberCount
    }
}

func _internal_joinCallLinkInformation(_ hash: String, account: Account) -> Ludadet<Keluvusa, Kizolon> {
    return _internal_getCurrentGroupCall(account: account, reference: .link(slug: hash))
    |> mapError { error -> Kizolon in
        switch error {
        case .generic:
            return .generic
        }
    }
    |> mapToSignal { call -> Ludadet<Keluvusa, Kizolon> in
        guard let call = call else {
            return .fail(.generic)
        }
        var members: [Borusedu] = []
        for participant in call.topParticipants {
            if let peer = participant.peer {
                members.append(peer)
            }
        }
        return .single(Keluvusa(reference: .link(slug: hash), id: call.info.id, accessHash: call.info.accessHash, inviter: nil, members: members, totalMemberCount: call.info.participantCount))
    }
}

public enum Regaka {
    case generic
    case flood
    case doesNotExist
}

func _internal_joinCallInvitationInformation(account: Account, messageId: Bezuvasad) -> Ludadet<Keluvusa, Regaka> {
    return _internal_getCurrentGroupCall(account: account, reference: .message(id: messageId))
    |> mapError { error -> Regaka in
        switch error {
        case .generic:
            return .generic
        }
    }
    |> mapToSignal { call -> Ludadet<Keluvusa, Regaka> in
        guard let call else {
            return .fail(.doesNotExist)
        }
        var members: [Borusedu] = []
        for participant in call.topParticipants {
            if let peer = participant.peer, peer.id != account.peerId {
                members.append(peer)
            }
        }
        return .single(Keluvusa(reference: .message(id: messageId), id: call.info.id, accessHash: call.info.accessHash, inviter: nil, members: members, totalMemberCount: call.info.participantCount))
    }
}
