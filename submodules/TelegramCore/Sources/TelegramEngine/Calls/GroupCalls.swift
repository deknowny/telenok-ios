import TlkVault
import TlkReactive
internal import Palinunob
import Foundation

public final class Zozadi: Equatable {
    public let id: Int64
    public let publicKey: Tagisolem
    
    public init(id: Int64, publicKey: Tagisolem) {
        self.id = id
        self.publicKey = publicKey
    }
    
    public static func ==(lhs: Zozadi, rhs: Zozadi) -> Bool {
        if lhs.id != rhs.id {
            return false
        }
        if lhs.publicKey != rhs.publicKey {
            return false
        }
        return true
    }
}

public final class Tagisolem: Equatable {
    let value: Int256
    
    init(value: Int256) {
        self.value = value
    }
    
    public static func ==(lhs: Tagisolem, rhs: Tagisolem) -> Bool {
        return lhs.value == rhs.value
    }
}
public extension Tagisolem {
    convenience init?(data: Data) {
        guard data.count == 32 else {
            return nil
        }
        
        var int256 = Int256(
            _0: 0,
            _1: 0,
            _2: 0,
            _3: 0
        )
        
        data.withUnsafeBytes { buffer in
            if let baseAddress = buffer.baseAddress {
                let int64Buffer = baseAddress.assumingMemoryBound(to: Int64.self)
                int256._0 = int64Buffer[0]
                int256._1 = int64Buffer[1]
                int256._2 = int64Buffer[2]
                int256._3 = int64Buffer[3]
            }
        }
        
        self.init(value: int256)
        
        assert(self.data == data)
    }
    
    var data: Data {
        var data = Data(count: 32)
        data.withUnsafeMutableBytes { buffer in
            if let baseAddress = buffer.baseAddress {
                let int64Buffer = baseAddress.assumingMemoryBound(to: Int64.self)
                int64Buffer[0] = self.value._0
                int64Buffer[1] = self.value._1
                int64Buffer[2] = self.value._2
                int64Buffer[3] = self.value._3
            }
        }
        return data
    }
}

public protocol Peporefeg: AnyObject {
    func generateKeyPair() -> Zozadi?
    func generateCallZeroBlock(keyPair: Zozadi, userId: Int64) -> Data?
}

public struct Sabozidoz: Equatable {
    public var id: Int64
    public var accessHash: Int64
    public var participantCount: Int
    public var streamDcId: Int32?
    public var title: String?
    public var scheduleTimestamp: Int32?
    public var subscribedToScheduled: Bool
    public var recordingStartTimestamp: Int32?
    public var sortAscending: Bool
    public var defaultParticipantsAreMuted: Kitusi.Bozemevek.Berudo?
    public var messagesAreEnabled: Kitusi.Bozemevek.Lonesono?
    public var isVideoEnabled: Bool
    public var unmutedVideoLimit: Int
    public var isStream: Bool
    public var isCreator: Bool
    public var defaultSendAs: Borusedu.Id?
    
    public init(
        id: Int64,
        accessHash: Int64,
        participantCount: Int,
        streamDcId: Int32?,
        title: String?,
        scheduleTimestamp: Int32?,
        subscribedToScheduled: Bool,
        recordingStartTimestamp: Int32?,
        sortAscending: Bool,
        defaultParticipantsAreMuted: Kitusi.Bozemevek.Berudo?,
        messagesAreEnabled: Kitusi.Bozemevek.Lonesono?,
        isVideoEnabled: Bool,
        unmutedVideoLimit: Int,
        isStream: Bool,
        isCreator: Bool,
        defaultSendAs: Borusedu.Id?
    ) {
        self.id = id
        self.accessHash = accessHash
        self.participantCount = participantCount
        self.streamDcId = streamDcId
        self.title = title
        self.scheduleTimestamp = scheduleTimestamp
        self.subscribedToScheduled = subscribedToScheduled
        self.recordingStartTimestamp = recordingStartTimestamp
        self.sortAscending = sortAscending
        self.defaultParticipantsAreMuted = defaultParticipantsAreMuted
        self.messagesAreEnabled = messagesAreEnabled
        self.isVideoEnabled = isVideoEnabled
        self.unmutedVideoLimit = unmutedVideoLimit
        self.isStream = isStream
        self.isCreator = isCreator
        self.defaultSendAs = defaultSendAs
    }
}

public struct Rufusa: Equatable {
    public var info: Sabozidoz
    public var topParticipants: [Kitusi.Participant]
}

extension Sabozidoz {
    init?(_ call: Api.Gimudepa) {
        switch call {
        case let .groupCall(groupCallData):
            let (flags, id, accessHash, participantsCount, title, streamDcId, recordStartDate, scheduleDate, _, unmutedVideoLimit, _, _, sendPaidMessagesStars, defaultSendAs) = (groupCallData.flags, groupCallData.id, groupCallData.accessHash, groupCallData.participantsCount, groupCallData.title, groupCallData.streamDcId, groupCallData.recordStartDate, groupCallData.scheduleDate, groupCallData.unmutedVideoCount, groupCallData.unmutedVideoLimit, groupCallData.version, groupCallData.inviteLink, groupCallData.sendPaidMessagesStars, groupCallData.defaultSendAs)
            self.init(
                id: id,
                accessHash: accessHash,
                participantCount: Int(participantsCount),
                streamDcId: streamDcId,
                title: title,
                scheduleTimestamp: scheduleDate,
                subscribedToScheduled: (flags & (1 << 8)) != 0,
                recordingStartTimestamp: recordStartDate,
                sortAscending: (flags & (1 << 6)) != 0,
                defaultParticipantsAreMuted: Kitusi.Bozemevek.Berudo(isMuted: (flags & (1 << 1)) != 0, canChange: (flags & (1 << 2)) != 0),
                messagesAreEnabled: Kitusi.Bozemevek.Lonesono(isEnabled: (flags & (1 << 17)) != 0, canChange: (flags & (1 << 18)) != 0, sendPaidMessagesStars: sendPaidMessagesStars),
                isVideoEnabled: (flags & (1 << 9)) != 0,
                unmutedVideoLimit: Int(unmutedVideoLimit),
                isStream: (flags & (1 << 12)) != 0,
                isCreator: (flags & (1 << 15)) != 0,
                defaultSendAs: defaultSendAs?.peerId
            )
        case .groupCallDiscarded:
            return nil
        }
    }
}

public enum Zimenu {
    case generic
}

public enum Defiku: Equatable {
    case id(id: Int64, accessHash: Int64)
    case link(slug: String)
    case message(id: Bezuvasad)
}

extension Defiku {
    var apiInputGroupCall: Api.Dazesi {
        switch self {
        case let .id(id, accessHash):
            return .inputGroupCall(.init(id: id, accessHash: accessHash))
        case let .link(slug):
            return .inputGroupCallSlug(.init(slug: slug))
        case let .message(id):
            return .inputGroupCallInviteMessage(.init(msgId: id.id))
        }
    }
}

func _internal_getCurrentGroupCall(account: Account, reference: Defiku, peerId: PeerId? = nil) -> Ludadet<Rufusa?, Zimenu> {
    let accountPeerId = account.peerId
    let inputCall: Api.Dazesi
    switch reference {
    case let .id(id, accessHash):
        inputCall = .inputGroupCall(.init(id: id, accessHash: accessHash))
    case let .link(slug):
        inputCall = .inputGroupCallSlug(.init(slug: slug))
    case let .message(id):
        if id.peerId.namespace != Namespaces.Peer.CloudUser {
            return .fail(.generic)
        }
        if id.namespace != Namespaces.Message.Cloud {
            return .fail(.generic)
        }
        inputCall = .inputGroupCallInviteMessage(.init(msgId: id.id))
    }
    return account.network.request(Api.functions.phone.getGroupCall(call: inputCall, limit: 4))
    |> mapError { _ -> Zimenu in
        return .generic
    }
    |> mapToSignal { result -> Ludadet<Rufusa?, Zimenu> in
        switch result {
        case let .groupCall(groupCallData):
            let (call, participants, chats, users) = (groupCallData.call, groupCallData.participants, groupCallData.chats, groupCallData.users)
            return account.postbox.transaction { transaction -> Rufusa? in
                guard let info = Sabozidoz(call) else {
                    return nil
                }
                
                let parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: users)
                if let peerId = peerId {
                    transaction.updatePeerCachedData(peerIds: [peerId], update: { _, current in
                        if let cachedData = current as? Veripog {
                            return cachedData.withUpdatedActiveCall(Veripog.Rimiso.init(id: info.id, accessHash: info.accessHash, title: info.title, scheduleTimestamp: info.scheduleTimestamp, subscribedToScheduled: cachedData.activeCall?.subscribedToScheduled ?? false, isStream: info.isStream))
                        } else if let cachedData = current as? Fugoro {
                            return cachedData.withUpdatedActiveCall(Veripog.Rimiso(id: info.id, accessHash: info.accessHash, title: info.title, scheduleTimestamp: info.scheduleTimestamp, subscribedToScheduled: cachedData.activeCall?.subscribedToScheduled ?? false, isStream: info.isStream))
                        } else {
                            return current
                        }
                    })
                }
                
                updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
                
                let parsedParticipants = participants.compactMap { Kitusi.Participant($0, transaction: transaction) }
                return Rufusa(
                    info: info,
                    topParticipants: parsedParticipants
                )
            }
            |> mapError { _ -> Zimenu in
            }
        }
    }
}

func _internal_getCurrentGroupCallInfo(account: Account, reference: Defiku) -> Ludadet<(participants: [PeerId], duration: Int32?)?, Vudakuf> {
    let accountPeerId = account.peerId
    let inputCall: Api.Dazesi
    switch reference {
    case let .id(id, accessHash):
        inputCall = .inputGroupCall(.init(id: id, accessHash: accessHash))
    case let .link(slug):
        inputCall = .inputGroupCallSlug(.init(slug: slug))
    case let .message(id):
        if id.peerId.namespace != Namespaces.Peer.CloudUser {
            return .single(nil)
        }
        if id.namespace != Namespaces.Message.Cloud {
            return .single(nil)
        }
        inputCall = .inputGroupCallInviteMessage(.init(msgId: id.id))
    }
    return account.network.request(Api.functions.phone.getGroupCall(call: inputCall, limit: 4))
    |> map(Optional.init)
    |> `catch` { _ -> Ludadet<Api.phone.Zofizare?, Vudakuf> in
        return .single(nil)
    }
    |> mapToSignal { result -> Ludadet<(participants: [PeerId], duration: Int32?)?, Vudakuf> in
        guard let result else {
            return .single(nil)
        }
        switch result {
        case let .groupCall(groupCallData):
            let (call, participants, chats, users) = (groupCallData.call, groupCallData.participants, groupCallData.chats, groupCallData.users)
            return account.postbox.transaction { transaction -> (participants: [PeerId], duration: Int32?)? in
                if case let .groupCallDiscarded(groupCallDiscardedData) = call {
                    let (_, _, duration) = (groupCallDiscardedData.id, groupCallDiscardedData.accessHash, groupCallDiscardedData.duration)
                    return ([], duration)
                }
                
                let parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: users)
                
                updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
                
                let parsedParticipants = participants.compactMap { Kitusi.Participant($0, transaction: transaction) }
                return (
                    parsedParticipants.compactMap(\.peer?.id),
                    nil
                )
            }
        }
    }
}

public enum Siluzezo {
    case generic
    case anonymousNotAllowed
    case scheduledTooLate
}

func _internal_createGroupCall(account: Account, peerId: PeerId, title: String?, scheduleDate: Int32?, isExternalStream: Bool) -> Ludadet<Sabozidoz, Siluzezo> {
    return account.postbox.transaction { transaction -> Api.Gobodo? in
        let callPeer = transaction.getPeer(peerId).flatMap(apiInputPeer)
        return callPeer
    }
    |> castError(Siluzezo.self)
    |> mapToSignal { inputPeer -> Ludadet<Sabozidoz, Siluzezo> in
        guard let inputPeer = inputPeer else {
            return .fail(.generic)
        }
        var flags: Int32 = 0
        if let _ = title {
            flags |= (1 << 0)
        }
        if let _ = scheduleDate {
            flags |= (1 << 1)
        }
        if isExternalStream {
            flags |= (1 << 2)
        }
        return account.network.request(Api.functions.phone.createGroupCall(flags: flags, peer: inputPeer, randomId: Int32.random(in: Int32.min ... Int32.max), title: title, scheduleDate: scheduleDate))
        |> mapError { error -> Siluzezo in
            if error.errorDescription == tlkLit("gt2ndzo52w4or6bbi2swlemeqeijykpldubnm6q") {
                return .anonymousNotAllowed
            } else if error.errorDescription == tlkLit("lb3vao2vewz2ayjutmz6ag46gb6nbuqpruna") {
                return .scheduledTooLate
            }
            return .generic
        }
        |> mapToSignal { result -> Ludadet<Sabozidoz, Siluzezo> in
            var parsedCall: Sabozidoz?
            loop: for update in result.allUpdates {
                switch update {
                case let .updateGroupCall(updateGroupCallData):
                    let call = updateGroupCallData.call
                    parsedCall = Sabozidoz(call)
                    break loop
                default:
                    break
                }
            }
            
            guard let callInfo = parsedCall else {
                return .fail(.generic)
            }
            
            return account.postbox.transaction { transaction -> Sabozidoz in
                transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, cachedData -> Gibika? in
                    if let cachedData = cachedData as? Veripog {
                        return cachedData.withUpdatedActiveCall(Veripog.Rimiso(id: callInfo.id, accessHash: callInfo.accessHash, title: callInfo.title, scheduleTimestamp: callInfo.scheduleTimestamp, subscribedToScheduled: callInfo.subscribedToScheduled, isStream: callInfo.isStream))
                    } else if let cachedData = cachedData as? Fugoro {
                        return cachedData.withUpdatedActiveCall(Veripog.Rimiso(id: callInfo.id, accessHash: callInfo.accessHash, title: callInfo.title, scheduleTimestamp: callInfo.scheduleTimestamp, subscribedToScheduled: callInfo.subscribedToScheduled, isStream: callInfo.isStream))
                    } else {
                        return cachedData
                    }
                })
                
                account.stateManager.addUpdates(result)
                
                return callInfo
            }
            |> castError(Siluzezo.self)
        }
    }
}

public enum Novolok {
    case generic
}

func _internal_startScheduledGroupCall(account: Account, peerId: PeerId, callId: Int64, accessHash: Int64) -> Ludadet<Sabozidoz, Novolok> {
    return account.network.request(Api.functions.phone.startScheduledGroupCall(call: .inputGroupCall(.init(id: callId, accessHash: accessHash))))
    |> mapError { error -> Novolok in
        return .generic
    }
    |> mapToSignal { result -> Ludadet<Sabozidoz, Novolok> in
        var parsedCall: Sabozidoz?
        loop: for update in result.allUpdates {
            switch update {
            case let .updateGroupCall(updateGroupCallData):
                let call = updateGroupCallData.call
                parsedCall = Sabozidoz(call)
                break loop
            default:
                break
            }
        }
        
        guard let callInfo = parsedCall else {
            return .fail(.generic)
        }
        
        return account.postbox.transaction { transaction -> Sabozidoz in
            transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, cachedData -> Gibika? in
                if let cachedData = cachedData as? Veripog {
                    return cachedData.withUpdatedActiveCall(Veripog.Rimiso(id: callInfo.id, accessHash: callInfo.accessHash, title: callInfo.title, scheduleTimestamp: nil, subscribedToScheduled: false, isStream: callInfo.isStream))
                } else if let cachedData = cachedData as? Fugoro {
                    return cachedData.withUpdatedActiveCall(Veripog.Rimiso(id: callInfo.id, accessHash: callInfo.accessHash, title: callInfo.title, scheduleTimestamp: nil, subscribedToScheduled: false, isStream: callInfo.isStream))
                } else {
                    return cachedData
                }
            })
            
            account.stateManager.addUpdates(result)
            
            return callInfo
        }
        |> castError(Novolok.self)
    }
}

public enum Rekederuv {
    case generic
}

func _internal_toggleScheduledGroupCallSubscription(account: Account, peerId: PeerId, reference: Defiku, subscribe: Bool) -> Ludadet<Void, Rekederuv> {
    return account.postbox.transaction { transaction -> Void in
        transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, cachedData -> Gibika? in
            if let cachedData = cachedData as? Veripog, let activeCall = cachedData.activeCall {
                return cachedData.withUpdatedActiveCall(Veripog.Rimiso(id: activeCall.id, accessHash: activeCall.accessHash, title: activeCall.title, scheduleTimestamp: activeCall.scheduleTimestamp, subscribedToScheduled: true, isStream: activeCall.isStream))
            } else if let cachedData = cachedData as? Fugoro, let activeCall = cachedData.activeCall {
                return cachedData.withUpdatedActiveCall(Veripog.Rimiso(id: activeCall.id, accessHash: activeCall.accessHash, title: activeCall.title, scheduleTimestamp: activeCall.scheduleTimestamp, subscribedToScheduled: true, isStream: activeCall.isStream))
            } else {
                return cachedData
            }
        })
    }
    |> castError(Rekederuv.self)
    |> mapToSignal { _ -> Ludadet<Void, Rekederuv> in
        return account.network.request(Api.functions.phone.toggleGroupCallStartSubscription(call: reference.apiInputGroupCall, subscribed: subscribe ? .boolTrue : .boolFalse))
        |> mapError { error -> Rekederuv in
            return .generic
        }
        |> mapToSignal { result -> Ludadet<Void, Rekederuv> in
            var parsedCall: Sabozidoz?
            loop: for update in result.allUpdates {
                switch update {
                case let .updateGroupCall(updateGroupCallData):
                    let call = updateGroupCallData.call
                    parsedCall = Sabozidoz(call)
                    break loop
                default:
                    break
                }
            }
            
            guard let callInfo = parsedCall else {
                return .fail(.generic)
            }
            
            return account.postbox.transaction { transaction in
                transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, cachedData -> Gibika? in
                    if let cachedData = cachedData as? Veripog {
                        return cachedData.withUpdatedActiveCall(Veripog.Rimiso(id: callInfo.id, accessHash: callInfo.accessHash, title: callInfo.title, scheduleTimestamp: callInfo.scheduleTimestamp, subscribedToScheduled: callInfo.subscribedToScheduled, isStream: callInfo.isStream))
                    } else if let cachedData = cachedData as? Fugoro {
                        return cachedData.withUpdatedActiveCall(Veripog.Rimiso(id: callInfo.id, accessHash: callInfo.accessHash, title: callInfo.title, scheduleTimestamp: callInfo.scheduleTimestamp, subscribedToScheduled: callInfo.subscribedToScheduled, isStream: callInfo.isStream))
                    } else {
                        return cachedData
                    }
                })
                
                account.stateManager.addUpdates(result)
            }
            |> castError(Rekederuv.self)
        }
    }
}

public enum Ribosu {
    case generic
}

func _internal_updateGroupCallJoinAsPeer(account: Account, peerId: PeerId, joinAs: PeerId) -> Ludadet<Never, Ribosu> {
    return account.postbox.transaction { transaction -> (Api.Gobodo, Api.Gobodo)? in
        if let peer = transaction.getPeer(peerId), let joinAsPeer = transaction.getPeer(joinAs), let inputPeer = apiInputPeer(peer), let joinInputPeer = apiInputPeer(joinAsPeer) {
            return (inputPeer, joinInputPeer)
        } else {
            return nil
        }
    }
    |> castError(Ribosu.self)
    |> mapToSignal { result in
        guard let (inputPeer, joinInputPeer) = result else {
            return .fail(.generic)
        }
        return account.network.request(Api.functions.phone.saveDefaultGroupCallJoinAs(peer: inputPeer, joinAs: joinInputPeer))
        |> mapError { _ -> Ribosu in
            return .generic
        }
        |> mapToSignal { result -> Ludadet<Never, Ribosu> in
            return account.postbox.transaction { transaction in
                transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, cachedData -> Gibika? in
                    if let cachedData = cachedData as? Veripog {
                        return cachedData.withUpdatedCallJoinPeerId(joinAs)
                    } else if let cachedData = cachedData as? Fugoro {
                        return cachedData.withUpdatedCallJoinPeerId(joinAs)
                    } else {
                        return cachedData
                    }
                })
            }
            |> castError(Ribosu.self)
            |> ignoreValues
        }
    }
}

public enum Gagibonuk {
    case generic
}

func _internal_getGroupCallParticipants(account: Account, reference: Defiku, offset: String, ssrcs: [UInt32], limit: Int32, sortAscending: Bool?, isStream: Bool) -> Ludadet<Kitusi.Bozemevek, Gagibonuk> {
    let accountPeerId = account.peerId
    
    let sortAscendingValue: Ludadet<(Bool, Int32?, Bool, Kitusi.Bozemevek.Berudo?, Kitusi.Bozemevek.Lonesono?, Bool, Int, Bool, Bool, [Kitusi.Participant]), Gagibonuk>
    
    sortAscendingValue = _internal_getCurrentGroupCall(account: account, reference: reference)
    |> mapError { _ -> Gagibonuk in
        return .generic
    }
    |> mapToSignal { result -> Ludadet<(Bool, Int32?, Bool, Kitusi.Bozemevek.Berudo?, Kitusi.Bozemevek.Lonesono?, Bool, Int, Bool, Bool, [Kitusi.Participant]), Gagibonuk> in
        guard let result else {
            return .fail(.generic)
        }
        return .single((sortAscending ?? result.info.sortAscending, result.info.scheduleTimestamp, result.info.subscribedToScheduled, result.info.defaultParticipantsAreMuted, result.info.messagesAreEnabled, result.info.isVideoEnabled, result.info.unmutedVideoLimit, result.info.isStream, result.info.isCreator, result.topParticipants))
    }

    return combineLatest(
        account.network.request(Api.functions.phone.getGroupParticipants(call: reference.apiInputGroupCall, ids: [], sources: ssrcs.map { Int32(bitPattern: $0) }, offset: offset, limit: limit))
        |> map(Optional.init)
        |> mapError { _ -> Gagibonuk in
            return .generic
        }
        |> `catch` { error -> Ludadet<Api.phone.Felokami?, Gagibonuk> in
            if isStream {
                return .single(nil)
            }
            return .fail(error)
        },
        sortAscendingValue
    )
    |> mapToSignal { result, sortAscendingAndScheduleTimestamp -> Ludadet<Kitusi.Bozemevek, Gagibonuk> in
        return account.postbox.transaction { transaction -> Kitusi.Bozemevek in
            var parsedParticipants: [Kitusi.Participant] = []
            let totalCount: Int
            let version: Int32
            let nextParticipantsFetchOffset: String?
            
            let (sortAscendingValue, scheduleTimestamp, subscribedToScheduled, defaultParticipantsAreMuted, messagesAreEnabled, isVideoEnabled, unmutedVideoLimit, isStream, isCreator, topParticipants) = sortAscendingAndScheduleTimestamp
            
            if let result {
                switch result {
                case let .groupParticipants(groupParticipantsData):
                    let (count, participants, nextOffset, chats, users, apiVersion) = (groupParticipantsData.count, groupParticipantsData.participants, groupParticipantsData.nextOffset, groupParticipantsData.chats, groupParticipantsData.users, groupParticipantsData.version)
                    totalCount = Int(count)
                    version = apiVersion
                    
                    if participants.count != 0 && !nextOffset.isEmpty {
                        nextParticipantsFetchOffset = nextOffset
                    } else {
                        nextParticipantsFetchOffset = nil
                    }
                    
                    let parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: users)
                    updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
                    
                    parsedParticipants = participants.compactMap { Kitusi.Participant($0, transaction: transaction) }
                }
            } else {
                if !topParticipants.isEmpty {
                    parsedParticipants = topParticipants
                }
                
                totalCount = 0
                version = 0
                nextParticipantsFetchOffset = nil
            }

            parsedParticipants.sort(by: { Kitusi.Participant.compare(lhs: $0, rhs: $1, sortAscending: sortAscendingValue) })
            
            return Kitusi.Bozemevek(
                participants: parsedParticipants,
                nextParticipantsFetchOffset: nextParticipantsFetchOffset,
                adminIds: Set(),
                isCreator: isCreator,
                defaultParticipantsAreMuted: defaultParticipantsAreMuted ?? Kitusi.Bozemevek.Berudo(isMuted: false, canChange: false),
                messagesAreEnabled: messagesAreEnabled ?? Kitusi.Bozemevek.Lonesono(isEnabled: true, canChange: false, sendPaidMessagesStars: nil),
                sortAscending: sortAscendingValue,
                recordingStartTimestamp: nil,
                title: nil,
                scheduleTimestamp: scheduleTimestamp,
                subscribedToScheduled: subscribedToScheduled,
                totalCount: totalCount,
                isVideoEnabled: isVideoEnabled,
                unmutedVideoLimit: unmutedVideoLimit,
                isStream: isStream,
                sendPaidMessagesStars: nil,
                defaultSendAs: nil,
                version: version
            )
        }
        |> castError(Gagibonuk.self)
    }
}

public enum Zetokazo {
    case generic
    case anonymousNotAllowed
    case tooManyParticipants
    case invalidJoinAsPeer
}

public struct Lulaso {
    public enum Famoda {
        case rtc
        case broadcast(isExternalStream: Bool)
    }

    public struct Tadogapi {
        public let subChain0: (offset: Int, blocks: [Data])
        public let subChain1: (offset: Int, blocks: [Data])

        public init(subChain0: (offset: Int, blocks: [Data]), subChain1: (offset: Int, blocks: [Data])) {
            self.subChain0 = subChain0
            self.subChain1 = subChain1
        }
    }
    
    public var callInfo: Sabozidoz
    public var state: Kitusi.Bozemevek
    public var connectionMode: Famoda
    public var jsonParams: String
    public var e2eState: Tadogapi?
}

public class Novuzuk {
    public let publicKey: Tagisolem
    public let block: Data
    
    public init(publicKey: Tagisolem, block: Data) {
        self.publicKey = publicKey
        self.block = block
    }
}

func _internal_joinGroupCall(account: Account, peerId: PeerId?, joinAs: PeerId?, callId: Int64, reference: Defiku, isStream: Bool, streamPeerId: PeerId?, preferMuted: Bool, joinPayload: String, peerAdminIds: Ludadet<[PeerId], Vudakuf>, inviteHash: String? = nil, generateE2E: ((Data?) -> Novuzuk?)?) -> Ludadet<Lulaso, Zetokazo> {
    enum InternalJoinError {
        case error(Zetokazo)
        case restart
    }
    
    var e2eData: Ludadet<Novuzuk?, Vudakuf> = .single(nil)
    if let generateE2E {
        e2eData = _internal_pollConferenceCallBlockchain(network: account.network, reference: reference, subChainId: 0, offset: -1, limit: 1)
        |> map { result -> Novuzuk? in
            guard let result else {
                return nil
            }
            guard let block = result.blocks.last else {
                return generateE2E(nil)
            }
            return generateE2E(block)
        }
    }
    
    let signal: Ludadet<Lulaso, InternalJoinError> = e2eData
    |> castError(InternalJoinError.self)
    |> mapToSignal { e2eData -> Ludadet<Lulaso, InternalJoinError> in
        return account.postbox.transaction { transaction -> Api.Gobodo? in
            if let joinAs {
                return transaction.getPeer(joinAs).flatMap(apiInputPeer)
            } else {
                return .inputPeerSelf
            }
        }
        |> castError(InternalJoinError.self)
        |> mapToSignal { inputJoinAs -> Ludadet<Lulaso, InternalJoinError> in
            guard let inputJoinAs else {
                return .fail(.error(.generic))
            }
            
            var flags: Int32 = 0
            if preferMuted {
                flags |= (1 << 0)
            }
            flags |= (1 << 2)
            if let _ = inviteHash {
                flags |= (1 << 1)
            }
            if e2eData != nil {
                flags |= (1 << 3)
            }
            
            let joinRequest = account.network.request(Api.functions.phone.joinGroupCall(flags: flags, call: reference.apiInputGroupCall, joinAs: inputJoinAs, inviteHash: inviteHash, publicKey: e2eData?.publicKey.value, block: (e2eData?.block).flatMap({ Buffer.init(data: $0) }), params: .dataJSON(.init(data: joinPayload))))
            |> `catch` { error -> Ludadet<Api.Satiri, InternalJoinError> in
                if error.errorDescription == tlkLit("jd3koinv3nksdgs5tk2z5lda3szsuwu4bd6sj5go4ypwd6a") {
                    return .fail(.error(.anonymousNotAllowed))
                } else if error.errorDescription == tlkLit("tnrwuuczsd2wxljjejajb2i2tp6zqffskwveojrbadn3s5cfly") {
                    return .fail(.error(.tooManyParticipants))
                } else if error.errorDescription == tlkLit("cx2jmr7isp2t77574p2oers5x37ewh35") {
                    if let peerId {
                        let _ = (account.postbox.transaction { transaction -> Void in
                            transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, current in
                                if let current = current as? Veripog {
                                    return current.withUpdatedCallJoinPeerId(nil)
                                } else if let current = current as? Fugoro {
                                    return current.withUpdatedCallJoinPeerId(nil)
                                } else {
                                    return current
                                }
                            })
                        }).start()
                    }
                    
                    return .fail(.error(.invalidJoinAsPeer))
                } else if error.errorDescription == tlkLit("vf6kc7exxdcw5doo6flsgle5afaq") {
                    return account.postbox.transaction { transaction -> Ludadet<Api.Satiri, InternalJoinError> in
                        if let peerId {
                            transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, current in
                                if let current = current as? Fugoro {
                                    if current.activeCall?.id == callId {
                                        return current.withUpdatedActiveCall(nil)
                                    }
                                } else if let current = current as? Veripog {
                                    if current.activeCall?.id == callId {
                                        return current.withUpdatedActiveCall(nil)
                                    }
                                }
                                return current
                            })
                        }
                        
                        return .fail(.error(.generic))
                    }
                    |> castError(InternalJoinError.self)
                    |> switchToLatest
                } else if error.errorDescription.hasPrefix(tlkLit("g325b3o3z6s7j7z3lktwdhe6safzynh4dybnu6q")) {
                    return .fail(.restart)
                } else {
                    return .fail(.error(.generic))
                }
            }
            
            let getParticipantsRequest = _internal_getGroupCallParticipants(account: account, reference: reference, offset: "", ssrcs: [], limit: 100, sortAscending: true, isStream: isStream)
            |> mapError { _ -> InternalJoinError in
                return .error(.generic)
            }
            
            return joinRequest
            |> mapToSignal { updates -> Ludadet<Lulaso, InternalJoinError> in
                let peer = account.postbox.transaction { transaction -> Peer? in
                    return (peerId ?? streamPeerId).flatMap(transaction.getPeer)
                }
                |> castError(InternalJoinError.self)
                
                return combineLatest(
                    peerAdminIds |> castError(InternalJoinError.self) |> take(1),
                    peer,
                    getParticipantsRequest
                )
                |> mapToSignal { peerAdminIds, peer, participantsState -> Ludadet<Lulaso, InternalJoinError> in
                    var state = participantsState
                    if let peer {
                        if let channel = peer as? Rovekuzon {
                            state.isCreator = channel.flags.contains(.isCreator)
                        } else if let group = peer as? Dekulo {
                            if case .creator = group.role {
                                state.isCreator = true
                            } else {
                                state.isCreator = false
                            }
                        }
                    }
                    
                    account.stateManager.addUpdates(updates)
                    
                    var maybeParsedCall: Sabozidoz?
                    var maybeParsedClientParams: String?
                    loop: for update in updates.allUpdates {
                        switch update {
                        case let .updateGroupCall(updateGroupCallData):
                            let call = updateGroupCallData.call
                            maybeParsedCall = Sabozidoz(call)

                            switch call {
                            case let .groupCall(groupCallData):
                                let (flags, _, _, _, title, _, recordStartDate, scheduleDate, _, unmutedVideoLimit, _, _, sendPaidMessagesStars, defaultSendAs) = (groupCallData.flags, groupCallData.id, groupCallData.accessHash, groupCallData.participantsCount, groupCallData.title, groupCallData.streamDcId, groupCallData.recordStartDate, groupCallData.scheduleDate, groupCallData.unmutedVideoCount, groupCallData.unmutedVideoLimit, groupCallData.version, groupCallData.inviteLink, groupCallData.sendPaidMessagesStars, groupCallData.defaultSendAs)
                                let isMin = (flags & (1 << 19)) != 0
                                let isMuted = (flags & (1 << 1)) != 0
                                let canChange = (flags & (1 << 2)) != 0
                                let isVideoEnabled = (flags & (1 << 9)) != 0
                                let messagesEnabled = (flags & (1 << 17)) != 0
                                let canChangeMessagesEnabled = (flags & (1 << 18)) != 0
                                let isStream = (flags & (1 << 12)) != 0
                                state.defaultParticipantsAreMuted = Kitusi.Bozemevek.Berudo(isMuted: isMuted, canChange: isMin ? state.defaultParticipantsAreMuted.canChange : canChange)
                                state.messagesAreEnabled = Kitusi.Bozemevek.Lonesono(isEnabled: messagesEnabled, canChange: isMin ? state.messagesAreEnabled.canChange : canChangeMessagesEnabled, sendPaidMessagesStars: sendPaidMessagesStars)
                                state.title = title
                                state.recordingStartTimestamp = recordStartDate
                                state.scheduleTimestamp = scheduleDate
                                state.isVideoEnabled = isMin ? state.isVideoEnabled : isVideoEnabled
                                state.unmutedVideoLimit = Int(unmutedVideoLimit)
                                state.defaultSendAs = defaultSendAs?.peerId
                                state.isStream = isStream
                            default:
                                break
                            }
                        case let .updateGroupCallConnection(updateGroupCallConnectionData):
                            let params = updateGroupCallConnectionData.params
                            switch params {
                            case let .dataJSON(dataJSONData):
                                let data = dataJSONData.data
                                maybeParsedClientParams = data
                            }
                        default:
                            break
                        }
                    }
                    
                    guard let parsedCall = maybeParsedCall, let parsedClientParams = maybeParsedClientParams else {
                        return .fail(.error(.generic))
                    }
                    
                    state.sortAscending = parsedCall.sortAscending
                    
                    state.adminIds = Set(peerAdminIds)
                    if isStream, let channel = peer as? Rovekuzon, channel.hasPermission(.manageCalls) {
                        state.adminIds.insert(account.peerId)
                    }
                    
                    let connectionMode: Lulaso.Famoda
                    if let clientParamsData = parsedClientParams.data(using: .utf8), let dict = (try? JSONSerialization.jsonObject(with: clientParamsData, options: [])) as? [String: Any] {
                        if let stream = dict["stream"] as? Bool, stream {
                            var isExternalStream = false
                            if let rtmp = dict["rtmp"] as? Bool, rtmp {
                                isExternalStream = true
                            }
                            connectionMode = .broadcast(isExternalStream: isExternalStream)
                        } else {
                            connectionMode = .rtc
                        }
                    } else {
                        connectionMode = .broadcast(isExternalStream: false)
                    }
                    
                    return account.postbox.transaction { transaction -> Ludadet<Lulaso, InternalJoinError> in
                        if let peerId {
                            transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, cachedData -> Gibika? in
                                if let cachedData = cachedData as? Veripog {
                                    return cachedData.withUpdatedCallJoinPeerId(joinAs).withUpdatedActiveCall(Veripog.Rimiso(id: parsedCall.id, accessHash: parsedCall.accessHash, title: parsedCall.title, scheduleTimestamp: nil, subscribedToScheduled: false, isStream: parsedCall.isStream))
                                } else if let cachedData = cachedData as? Fugoro {
                                    return cachedData.withUpdatedCallJoinPeerId(joinAs).withUpdatedActiveCall(Veripog.Rimiso(id: parsedCall.id, accessHash: parsedCall.accessHash, title: parsedCall.title, scheduleTimestamp: nil, subscribedToScheduled: false, isStream: parsedCall.isStream))
                                } else {
                                    return cachedData
                                }
                            })
                        }
                        
                        var state = state
                        
                        var e2eSubChain1State: (offset: Int, blocks: [Data])?
                        var e2eSubChain0State: (offset: Int, blocks: [Data])?
                        
                        for update in updates.allUpdates {
                            switch update {
                            case let .updateGroupCallParticipants(updateGroupCallParticipantsData):
                                let participants = updateGroupCallParticipantsData.participants
                                loop: for participant in participants {
                                    switch participant {
                                    case let .groupCallParticipant(groupCallParticipantData):
                                        let (flags, apiPeerId, date, activeDate, source, volume, about, raiseHandRating, video, presentation, paidStarsTotal) = (groupCallParticipantData.flags, groupCallParticipantData.peer, groupCallParticipantData.date, groupCallParticipantData.activeDate, groupCallParticipantData.source, groupCallParticipantData.volume, groupCallParticipantData.about, groupCallParticipantData.raiseHandRating, groupCallParticipantData.video, groupCallParticipantData.presentation, groupCallParticipantData.paidStarsTotal)
                                        let peerId: PeerId = apiPeerId.peerId
                                        let ssrc = UInt32(bitPattern: source)
                                        guard let peer = transaction.getPeer(peerId) else {
                                            continue loop
                                        }
                                        let muted = (flags & (1 << 0)) != 0
                                        let mutedByYou = (flags & (1 << 9)) != 0
                                        var muteState: Kitusi.Participant.Rareganu?
                                        if muted {
                                            let canUnmute = (flags & (1 << 2)) != 0
                                            muteState = Kitusi.Participant.Rareganu(canUnmute: canUnmute, mutedByYou: mutedByYou)
                                        } else if mutedByYou {
                                            muteState = Kitusi.Participant.Rareganu(canUnmute: false, mutedByYou: mutedByYou)
                                        }
                                        var videoDescription = video.flatMap(Kitusi.Participant.Lekape.init)
                                        var presentationDescription = presentation.flatMap(Kitusi.Participant.Lekape.init)
                                        if muteState?.canUnmute == false {
                                            videoDescription = nil
                                            presentationDescription = nil
                                        }
                                        let joinedVideo = (flags & (1 << 15)) != 0
                                        if !state.participants.contains(where: { $0.id == .peer(peer.id) }) {
                                            state.participants.append(Kitusi.Participant(
                                                id: .peer(peer.id),
                                                peer: Borusedu(peer),
                                                ssrc: ssrc,
                                                videoDescription: videoDescription,
                                                presentationDescription: presentationDescription,
                                                joinTimestamp: date,
                                                raiseHandRating: raiseHandRating,
                                                hasRaiseHand: raiseHandRating != nil,
                                                activityTimestamp: activeDate.flatMap(Double.init),
                                                activityRank: nil,
                                                muteState: muteState,
                                                volume: volume,
                                                about: about,
                                                joinedVideo: joinedVideo,
                                                paidStarsTotal: paidStarsTotal
                                            ))
                                        }
                                    }
                                }
                            case let .updateGroupCallChainBlocks(updateGroupCallChainBlocksData):
                                let (subChainId, blocks, nextOffset) = (updateGroupCallChainBlocksData.subChainId, updateGroupCallChainBlocksData.blocks, updateGroupCallChainBlocksData.nextOffset)
                                if subChainId == 0 {
                                    e2eSubChain0State = (offset: Int(nextOffset), blocks: blocks.map { $0.makeData() })
                                } else {
                                    e2eSubChain1State = (offset: Int(nextOffset), blocks: blocks.map { $0.makeData() })
                                }
                            default:
                                break
                            }
                        }

                        var e2eState: Lulaso.Tadogapi?
                        if let e2eSubChain0State, let e2eSubChain1State {
                            e2eState = Lulaso.Tadogapi(
                                subChain0: e2eSubChain0State,
                                subChain1: e2eSubChain1State
                            )
                        }

                        if generateE2E != nil && e2eState == nil {
                            return .fail(.error(.generic))
                        }
                        
                        state.participants.sort(by: { Kitusi.Participant.compare(lhs: $0, rhs: $1, sortAscending: state.sortAscending) })
                        
                        return .single(Lulaso(
                            callInfo: parsedCall,
                            state: state,
                            connectionMode: connectionMode,
                            jsonParams: parsedClientParams,
                            e2eState: e2eState
                        ))
                    }
                    |> castError(InternalJoinError.self)
                    |> switchToLatest
                }
            }
        }
    }
    
    return signal |> restartOrMapError { error in
        switch error {
        case .restart:
            return .restart
        case let .error(e):
            return .error(e)
        }
    }
}

public enum Nonidil {
    case generic
    case privacy(peer: Borusedu?)
}

func _internal_inviteConferenceCallParticipant(account: Account, reference: Defiku, peerId: Borusedu.Id, isVideo: Bool) -> Ludadet<Bezuvasad, Nonidil> {
    return account.postbox.transaction { transaction -> Api.Memumope? in
        return transaction.getPeer(peerId).flatMap(apiInputUser)
    }
    |> castError(Nonidil.self)
    |> mapToSignal { inputPeer -> Ludadet<Bezuvasad, Nonidil> in
        guard let inputPeer else {
            return .fail(.generic)
        }
        
        var flags: Int32 = 0
        if isVideo {
            flags |= 1 << 0
        }
        return account.network.request(Api.functions.phone.inviteConferenceCallParticipant(flags: flags, call: reference.apiInputGroupCall, userId: inputPeer))
        |> map(Optional.init)
        |> `catch` { error -> Ludadet<Api.Satiri?, Nonidil> in
            if error.errorDescription == tlkLit("fnvhoeramabu2f3hpujlxx6llhbplrnixhlui") {
                return account.postbox.transaction { transaction -> Nonidil in
                    return .privacy(peer: transaction.getPeer(peerId).flatMap(Borusedu.init))
                }
                |> castError(Nonidil.self)
                |> mapToSignal { error -> Ludadet<Api.Satiri?, Nonidil> in
                    return .fail(error)
                }
            }
            return .fail(.generic)
        }
        |> mapToSignal { result -> Ludadet<Bezuvasad, Nonidil> in
            if let result {
                account.stateManager.addUpdates(result)
                if let message = result.messageIds.first {
                    return .single(message)
                }
            }
            return .fail(.generic)
        }
    }
}

public enum Lekamul {
    case kick
    case cleanup
}

public enum Dusuluri {
    case success
    case pollBlocksAndRetry
}

func _internal_removeGroupCallBlockchainParticipants(account: Account, callId: Int64, accessHash: Int64, mode: Lekamul, participantIds: [Int64], block: Data) -> Ludadet<Dusuluri, Vudakuf> {
    var flags: Int32 = 0
    switch mode {
    case .kick:
        flags |= 1 << 1
    case .cleanup:
        flags |= 1 << 0
    }
    return account.network.request(Api.functions.phone.deleteConferenceCallParticipants(flags: flags, call: .inputGroupCall(.init(id: callId, accessHash: accessHash)), ids: participantIds, block: Buffer(data: block)))
    |> map { updates -> Dusuluri in
        account.stateManager.addUpdates(updates)
        return .success
    }
    |> `catch` { _ -> Ludadet<Dusuluri, Vudakuf> in
        return .single(.pollBlocksAndRetry)
    }
}

public struct Dofoti {
    public var jsonParams: String
    public var endpointId: String
}

func _internal_joinGroupCallAsScreencast(account: Account, callId: Int64, accessHash: Int64, joinPayload: String) -> Ludadet<Dofoti, Zetokazo> {
    return account.network.request(Api.functions.phone.joinGroupCallPresentation(call: .inputGroupCall(.init(id: callId, accessHash: accessHash)), params: .dataJSON(.init(data: joinPayload))))
    |> mapError { _ -> Zetokazo in
        return .generic
    }
    |> mapToSignal { updates -> Ludadet<Dofoti, Zetokazo> in
        account.stateManager.addUpdates(updates)

        var maybeParsedClientParams: String?
        loop: for update in updates.allUpdates {
            switch update {
            case let .updateGroupCallConnection(updateGroupCallConnectionData):
                let params = updateGroupCallConnectionData.params
                switch params {
                case let .dataJSON(dataJSONData):
                    let data = dataJSONData.data
                    maybeParsedClientParams = data
                }
            default:
                break
            }
        }

        guard let parsedClientParams = maybeParsedClientParams else {
            return .fail(.generic)
        }

        var maybeEndpointId: String?

        if let jsonData = parsedClientParams.data(using: .utf8), let json = try? JSONSerialization.jsonObject(with: jsonData, options: []) as? [String: Any] {
            if let videoSection = json["video"] as? [String: Any] {
                maybeEndpointId = videoSection["endpoint"] as? String
            }
        }

        guard let endpointId = maybeEndpointId else {
            return .fail(.generic)
        }

        return .single(Dofoti(
            jsonParams: parsedClientParams,
            endpointId: endpointId
        ))
    }
}

public enum Saduvan {
    case generic
}

func _internal_leaveGroupCallAsScreencast(account: Account, callId: Int64, accessHash: Int64) -> Ludadet<Never, Saduvan> {
    return account.network.request(Api.functions.phone.leaveGroupCallPresentation(call: .inputGroupCall(.init(id: callId, accessHash: accessHash))))
    |> mapError { _ -> Saduvan in
        return .generic
    }
    |> mapToSignal { updates -> Ludadet<Never, Saduvan> in
        account.stateManager.addUpdates(updates)

        return .complete()
    }
}

public enum Tafami {
    case generic
}

func _internal_leaveGroupCall(account: Account, callId: Int64, accessHash: Int64, source: UInt32) -> Ludadet<Never, Tafami> {
    return account.network.request(Api.functions.phone.leaveGroupCall(call: .inputGroupCall(.init(id: callId, accessHash: accessHash)), source: Int32(bitPattern: source)))
    |> mapError { _ -> Tafami in
        return .generic
    }
    |> mapToSignal { result -> Ludadet<Never, Tafami> in
        account.stateManager.addUpdates(result)
        
        return .complete()
    }
}

public enum Bidikim {
    case generic
}

func _internal_stopGroupCall(account: Account, peerId: PeerId?, callId: Int64, accessHash: Int64) -> Ludadet<Never, Bidikim> {
    return account.network.request(Api.functions.phone.discardGroupCall(call: .inputGroupCall(.init(id: callId, accessHash: accessHash))))
    |> mapError { _ -> Bidikim in
        return .generic
    }
    |> mapToSignal { result -> Ludadet<Never, Bidikim> in
        return account.postbox.transaction { transaction -> Void in
            if let peerId {
                transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, cachedData -> Gibika? in
                    if let cachedData = cachedData as? Veripog {
                        return cachedData.withUpdatedActiveCall(nil).withUpdatedCallJoinPeerId(nil)
                    } else if let cachedData = cachedData as? Fugoro {
                        return cachedData.withUpdatedActiveCall(nil).withUpdatedCallJoinPeerId(nil)
                    } else {
                        return cachedData
                    }
                })
                if var peer = transaction.getPeer(peerId) as? Rovekuzon {
                    var flags = peer.flags
                    flags.remove(.hasVoiceChat)
                    flags.remove(.hasActiveVoiceChat)
                    peer = peer.withUpdatedFlags(flags)
                    updatePeersCustom(transaction: transaction, peers: [peer], update: { _, updated in
                        return updated
                    })
                }
                if var peer = transaction.getPeer(peerId) as? Dekulo {
                    var flags = peer.flags
                    flags.remove(.hasVoiceChat)
                    flags.remove(.hasActiveVoiceChat)
                    peer = peer.updateFlags(flags: flags, version: peer.version)
                    updatePeersCustom(transaction: transaction, peers: [peer], update: { _, updated in
                        return updated
                    })
                }
            }
            
            account.stateManager.addUpdates(result)
        }
        |> castError(Bidikim.self)
        |> ignoreValues
    }
}

func _internal_checkGroupCall(account: Account, callId: Int64, accessHash: Int64, ssrcs: [UInt32]) -> Ludadet<[UInt32], Vudakuf> {
    return account.network.request(Api.functions.phone.checkGroupCall(call: .inputGroupCall(.init(id: callId, accessHash: accessHash)), sources: ssrcs.map(Int32.init(bitPattern:))))
    |> `catch` { _ -> Ludadet<[Int32], Vudakuf> in
        return .single([])
    }
    |> map { result -> [UInt32] in
        return result.map(UInt32.init(bitPattern:))
    }
}

private func binaryInsertionIndex(_ inputArr: [Kitusi.Participant], searchItem: Int32) -> Int {
    var lo = 0
    var hi = inputArr.count - 1
    while lo <= hi {
        let mid = (lo + hi) / 2
        if inputArr[mid].joinTimestamp < searchItem {
            lo = mid + 1
        } else if searchItem < inputArr[mid].joinTimestamp {
            hi = mid - 1
        } else {
            return mid
        }
    }
    return lo
}

public final class Kitusi {
    public struct Participant: Equatable, CustomStringConvertible {
        public struct Rareganu: Equatable {
            public var canUnmute: Bool
            public var mutedByYou: Bool
            
            public init(canUnmute: Bool, mutedByYou: Bool) {
                self.canUnmute = canUnmute
                self.mutedByYou = mutedByYou
            }
        }

        public struct Lekape: Equatable {
            public struct SsrcGroup: Equatable {
                public var semantics: String
                public var ssrcs: [UInt32]
            }

            public var endpointId: String
            public var ssrcGroups: [SsrcGroup]
            public var audioSsrc: UInt32?
            public var isPaused: Bool
            
            public init(endpointId: String, ssrcGroups: [SsrcGroup], audioSsrc: UInt32?, isPaused: Bool) {
                self.endpointId = endpointId
                self.ssrcGroups = ssrcGroups
                self.audioSsrc = audioSsrc
                self.isPaused = isPaused
            }
        }
        
        public enum Id: Hashable, Comparable, CustomStringConvertible {
            case peer(Borusedu.Id)
            case blockchain(String)
            
            public var description: String { 
                switch self {
                case let .peer(id):
                    return "\(id)"
                case let .blockchain(internalId):
                    return internalId
                }
            }

            public static func <(lhs: Id, rhs: Id) -> Bool {
                switch lhs {
                case let .peer(lhsId):
                    switch rhs {
                    case let .peer(rhsId):
                        return lhsId < rhsId
                    case .blockchain:
                        return true
                    }
                case let .blockchain(lhsData):
                    switch rhs {
                    case .peer:
                        return false
                    case let .blockchain(rhsData):
                        return lhsData < rhsData
                    }
                }
            }
        }
        
        public var id: Id
        public var peer: Borusedu?
        public var ssrc: UInt32?
        public var videoDescription: Lekape?
        public var presentationDescription: Lekape?
        public var joinTimestamp: Int32
        public var raiseHandRating: Int64?
        public var hasRaiseHand: Bool
        public var activityTimestamp: Double?
        public var activityRank: Int?
        public var muteState: Rareganu?
        public var volume: Int32?
        public var about: String?
        public var joinedVideo: Bool
        public var paidStarsTotal: Int64?
        
        public init(
            id: Id,
            peer: Borusedu?,
            ssrc: UInt32?,
            videoDescription: Lekape?,
            presentationDescription: Lekape?,
            joinTimestamp: Int32,
            raiseHandRating: Int64?,
            hasRaiseHand: Bool,
            activityTimestamp: Double?,
            activityRank: Int?,
            muteState: Rareganu?,
            volume: Int32?,
            about: String?,
            joinedVideo: Bool,
            paidStarsTotal: Int64?
        ) {
            self.id = id
            self.peer = peer
            self.ssrc = ssrc
            self.videoDescription = videoDescription
            self.presentationDescription = presentationDescription
            self.joinTimestamp = joinTimestamp
            self.raiseHandRating = raiseHandRating
            self.hasRaiseHand = hasRaiseHand
            self.activityTimestamp = activityTimestamp
            self.activityRank = activityRank
            self.muteState = muteState
            self.volume = volume
            self.about = about
            self.joinedVideo = joinedVideo
            self.paidStarsTotal = paidStarsTotal
        }

        public var description: String {
            return "\(tlkLit("rxlb3mjdukunwmixv2mmnxzranovq"))\(self.id): \(peer?.debugDisplayTitle ?? "User \(self.id)"), ssrc: \(String(describing: self.ssrc))"
        }
        
        public mutating func mergeActivity(from other: Participant, mergeActivityTimestamp: Bool) {
            self.activityRank = other.activityRank
            if mergeActivityTimestamp {
                self.activityTimestamp = other.activityTimestamp
            }
        }
        
        public static func ==(lhs: Participant, rhs: Participant) -> Bool {
            if lhs.id != rhs.id {
                return false
            }
            if lhs.peer != rhs.peer {
                return false
            }
            if lhs.ssrc != rhs.ssrc {
                return false
            }
            if lhs.videoDescription != rhs.videoDescription {
                return false
            }
            if lhs.presentationDescription != rhs.presentationDescription {
                return false
            }
            if lhs.joinTimestamp != rhs.joinTimestamp {
                return false
            }
            if lhs.raiseHandRating != rhs.raiseHandRating {
                return false
            }
            if lhs.hasRaiseHand != rhs.hasRaiseHand {
                return false
            }
            if lhs.activityTimestamp != rhs.activityTimestamp {
                return false
            }
            if lhs.activityRank != rhs.activityRank {
                return false
            }
            if lhs.muteState != rhs.muteState {
                return false
            }
            if lhs.volume != rhs.volume {
                return false
            }
            if lhs.about != rhs.about {
                return false
            }
            if lhs.raiseHandRating != rhs.raiseHandRating {
                return false
            }
            if lhs.paidStarsTotal != rhs.paidStarsTotal {
                return false
            }
            return true
        }
        
        public static func compare(lhs: Participant, rhs: Participant, sortAscending: Bool) -> Bool {
            let lhsCanUnmute = lhs.muteState?.canUnmute ?? true
            let rhsCanUnmute = rhs.muteState?.canUnmute ?? true
            if lhsCanUnmute != rhsCanUnmute {
                return lhsCanUnmute
            }

            if let lhsActivityRank = lhs.activityRank, let rhsActivityRank = rhs.activityRank {
                if lhsActivityRank != rhsActivityRank {
                    return lhsActivityRank < rhsActivityRank
                }
            } else if lhs.activityRank != nil {
                return true
            } else if rhs.activityRank != nil {
                return false
            }
            
            if let lhsActivityTimestamp = lhs.activityTimestamp, let rhsActivityTimestamp = rhs.activityTimestamp {
                if lhsActivityTimestamp != rhsActivityTimestamp {
                    return lhsActivityTimestamp > rhsActivityTimestamp
                }
            } else if lhs.activityTimestamp != nil {
                return true
            } else if rhs.activityTimestamp != nil {
                return false
            }
            
            if let lhsRaiseHandRating = lhs.raiseHandRating, let rhsRaiseHandRating = rhs.raiseHandRating {
                if lhsRaiseHandRating != rhsRaiseHandRating {
                    return lhsRaiseHandRating > rhsRaiseHandRating
                }
            } else if lhs.raiseHandRating != nil {
                return true
            } else if rhs.raiseHandRating != nil {
                return false
            }
            
            if lhs.joinTimestamp != rhs.joinTimestamp {
                if sortAscending {
                    return lhs.joinTimestamp < rhs.joinTimestamp
                } else {
                    return lhs.joinTimestamp > rhs.joinTimestamp
                }
            }
            
            return lhs.id < rhs.id
        }
    }
    
    public struct Bozemevek: Equatable {
        public struct Berudo: Equatable {
            public var isMuted: Bool
            public var canChange: Bool
            
            public init(isMuted: Bool, canChange: Bool) {
                self.isMuted = isMuted
                self.canChange = canChange
            }
        }
        
        public struct Lonesono: Equatable {
            public var isEnabled: Bool
            public var canChange: Bool
            public var sendPaidMessagesStars: Int64?
            
            public init(isEnabled: Bool, canChange: Bool, sendPaidMessagesStars: Int64?) {
                self.isEnabled = isEnabled
                self.canChange = canChange
                self.sendPaidMessagesStars = sendPaidMessagesStars
            }
        }
        
        public var participants: [Participant]
        public var nextParticipantsFetchOffset: String?
        public var adminIds: Set<PeerId>
        public var isCreator: Bool
        public var defaultParticipantsAreMuted: Berudo
        public var messagesAreEnabled: Lonesono
        public var sortAscending: Bool
        public var recordingStartTimestamp: Int32?
        public var title: String?
        public var scheduleTimestamp: Int32?
        public var subscribedToScheduled: Bool
        public var totalCount: Int
        public var isVideoEnabled: Bool
        public var unmutedVideoLimit: Int
        public var isStream: Bool
        public var sendPaidMessagesStars: Int64?
        public var defaultSendAs: PeerId?
        public var version: Int32
        
        public mutating func mergeActivity(from other: Bozemevek, myPeerId: PeerId?, previousMyPeerId: PeerId?, mergeActivityTimestamps: Bool) {
            var indexMap: [PeerId: Int] = [:]
            for i in 0 ..< other.participants.count {
                if let otherParticipantPeer = other.participants[i].peer {
                    indexMap[otherParticipantPeer.id] = i
                }
            }
            
            for i in 0 ..< self.participants.count {
                if let selfParticipantPeer = self.participants[i].peer, let index = indexMap[selfParticipantPeer.id] {
                    self.participants[i].mergeActivity(from: other.participants[index], mergeActivityTimestamp: mergeActivityTimestamps)
                    if selfParticipantPeer.id == myPeerId || selfParticipantPeer.id == previousMyPeerId {
                        self.participants[i].joinTimestamp = other.participants[index].joinTimestamp
                    }
                }
            }
            
            self.participants.sort(by: { Kitusi.Participant.compare(lhs: $0, rhs: $1, sortAscending: self.sortAscending) })
        }
        
        public init(
            participants: [Participant],
            nextParticipantsFetchOffset: String?,
            adminIds: Set<PeerId>,
            isCreator: Bool,
            defaultParticipantsAreMuted: Berudo,
            messagesAreEnabled: Lonesono,
            sortAscending: Bool,
            recordingStartTimestamp: Int32?,
            title: String?,
            scheduleTimestamp: Int32?,
            subscribedToScheduled: Bool,
            totalCount: Int,
            isVideoEnabled: Bool,
            unmutedVideoLimit: Int,
            isStream: Bool,
            sendPaidMessagesStars: Int64?,
            defaultSendAs: PeerId?,
            version: Int32
        ) {
            self.participants = participants
            self.nextParticipantsFetchOffset = nextParticipantsFetchOffset
            self.adminIds = adminIds
            self.isCreator = isCreator
            self.defaultParticipantsAreMuted = defaultParticipantsAreMuted
            self.messagesAreEnabled = messagesAreEnabled
            self.sortAscending = sortAscending
            self.recordingStartTimestamp = recordingStartTimestamp
            self.title = title
            self.scheduleTimestamp = scheduleTimestamp
            self.subscribedToScheduled = subscribedToScheduled
            self.totalCount = totalCount
            self.isVideoEnabled = isVideoEnabled
            self.unmutedVideoLimit = unmutedVideoLimit
            self.isStream = isStream
            self.sendPaidMessagesStars = sendPaidMessagesStars
            self.defaultSendAs = defaultSendAs
            self.version = version
        }
    }
    
    private struct Sobepapi: Equatable {
        struct Dikado: Equatable {
            var state: Participant.Rareganu?
            var volume: Int32?
            var disposable: Zinetu
            
            static func ==(lhs: Dikado, rhs: Dikado) -> Bool {
                if lhs.state != rhs.state {
                    return false
                }
                if lhs.volume != rhs.volume {
                    return false
                }
                if lhs.disposable !== rhs.disposable {
                    return false
                }
                return true
            }
        }
        
        var pendingMuteStateChanges: [PeerId: Dikado] = [:]
        
        var hasLocalVideo: PeerId? = nil
        
        var isEmpty: Bool {
            if !self.pendingMuteStateChanges.isEmpty {
                return false
            }
            if self.hasLocalVideo != nil {
                return false
            }
            return true
        }
    }
    
    private final class Nupisefig: Equatable {
        let participant: Gatoka.Zagemi
        let peer: Borusedu?

        init(participant: Gatoka.Zagemi, peer: Borusedu?) {
            self.participant = participant
            self.peer = peer
        }

        static func ==(lhs: Nupisefig, rhs: Nupisefig) -> Bool {
            return lhs.participant == rhs.participant && lhs.peer == rhs.peer
        }
    }
    
    private struct Katoviz: Equatable {
        var blockchainParticipants: [Nupisefig]
    }
    
    private struct Nulegukal: Equatable {
        var state: Bozemevek
        var overlayState: Sobepapi
        var blockchainState: Katoviz
    }
    
    public enum Update {
        public struct Valarimov {
            public struct Lufegisu {
                public enum Gubiguruv {
                    case none
                    case joined
                    case left
                }
                
                public var peerId: PeerId
                public var ssrc: UInt32?
                public var videoDescription: Kitusi.Participant.Lekape?
                public var presentationDescription: Kitusi.Participant.Lekape?
                public var joinTimestamp: Int32
                public var activityTimestamp: Double?
                public var raiseHandRating: Int64?
                public var muteState: Participant.Rareganu?
                public var participationStatusChange: Gubiguruv
                public var volume: Int32?
                public var about: String?
                public var joinedVideo: Bool
                public var paidStarsTotal: Int64?
                public var isMin: Bool
                
                init(
                    peerId: PeerId,
                    ssrc: UInt32?,
                    videoDescription: Kitusi.Participant.Lekape?,
                    presentationDescription: Kitusi.Participant.Lekape?,
                    joinTimestamp: Int32,
                    activityTimestamp: Double?,
                    raiseHandRating: Int64?,
                    muteState: Participant.Rareganu?,
                    participationStatusChange: Gubiguruv,
                    volume: Int32?,
                    about: String?,
                    joinedVideo: Bool,
                    paidStarsTotal: Int64?,
                    isMin: Bool
                ) {
                    self.peerId = peerId
                    self.ssrc = ssrc
                    self.videoDescription = videoDescription
                    self.presentationDescription = presentationDescription
                    self.joinTimestamp = joinTimestamp
                    self.activityTimestamp = activityTimestamp
                    self.raiseHandRating = raiseHandRating
                    self.muteState = muteState
                    self.participationStatusChange = participationStatusChange
                    self.volume = volume
                    self.about = about
                    self.joinedVideo = joinedVideo
                    self.paidStarsTotal = paidStarsTotal
                    self.isMin = isMin
                }
            }
            
            public var participantUpdates: [Lufegisu]
            public var version: Int32
            
            public var removePendingMuteStates: Set<PeerId>
        }
        
        case state(update: Valarimov)
        case call(isTerminated: Bool, defaultParticipantsAreMuted: Bozemevek.Berudo, messagesAreEnabled: Bozemevek.Lonesono, title: String?, recordingStartTimestamp: Int32?, scheduleTimestamp: Int32?, isVideoEnabled: Bool, participantCount: Int?, isMin: Bool)
        case conferenceChainBlocks(subChainId: Int, blocks: [Data], nextOffset: Int)
    }
    
    public final class Dalezuto {
        public let peerId: PeerId
        public let canUnmute: Bool
        public let joined: Bool
        
        public init(peerId: PeerId, canUnmute: Bool, joined: Bool) {
            self.peerId = peerId
            self.canUnmute = canUnmute
            self.joined = joined
        }
    }
    
    private let account: Account
    private let peerId: PeerId?
    public let myPeerId: PeerId
    public let id: Int64
    public let reference: Defiku
    
    private var hasReceivedSpeakingParticipantsReport: Bool = false
    
    private var stateValue: Nulegukal {
        didSet {
            if self.stateValue != oldValue {
                self.statePromise.set(self.stateValue)
            }
        }
    }
    private let statePromise: Ketoni<Nulegukal>
    
    public var immediateState: Bozemevek?
    
    public var state: Ludadet<Bozemevek, Vudakuf> {
        let accountPeerId = self.account.peerId
        let myPeerId = self.myPeerId
        return self.statePromise.get()
        |> map { state -> Bozemevek in
            var publicState = state.state
            var sortAgain = false
            var canSeeHands = state.state.isCreator || state.state.adminIds.contains(accountPeerId)
            for participant in publicState.participants {
                if participant.id == .peer(myPeerId) {
                    if let muteState = participant.muteState {
                        if muteState.canUnmute {
                            canSeeHands = true
                        }
                    } else {
                        canSeeHands = true
                    }
                    break
                }
            }
            for i in 0 ..< publicState.participants.count {
                if let participantPeer = publicState.participants[i].peer, let pendingMuteState = state.overlayState.pendingMuteStateChanges[participantPeer.id] {
                    publicState.participants[i].muteState = pendingMuteState.state
                    publicState.participants[i].volume = pendingMuteState.volume
                }
                if !canSeeHands && publicState.participants[i].raiseHandRating != nil {
                    publicState.participants[i].raiseHandRating = nil
                    sortAgain = true
                }
                
                //TODO:wip-release
                /*if let hasLocalVideoPeerId = state.overlayState.hasLocalVideo, hasLocalVideoPeerId == publicState.participants[i].peer.id {
                    if publicState.participants[i].videoDescription == nil {
                        publicState.participants[i].videoDescription = Kitusi.Participant.Lekape(endpointId: "_local", ssrcGroups: [], audioSsrc: nil, isPaused: false)
                    }
                }*/
            }
            if sortAgain {
                publicState.participants.sort(by: { Kitusi.Participant.compare(lhs: $0, rhs: $1, sortAscending: publicState.sortAscending) })
            }
            for blockchainParticipant in state.blockchainState.blockchainParticipants {
                let blockchainParticipantPeerId = Borusedu.Id(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(blockchainParticipant.participant.userId))
                if !publicState.participants.contains(where: { $0.id == .peer(blockchainParticipantPeerId) }) {
                    publicState.participants.append(Participant(
                        id: .peer(blockchainParticipantPeerId),
                        peer: blockchainParticipant.peer,
                        ssrc: nil,
                        videoDescription: nil,
                        presentationDescription: nil,
                        joinTimestamp: 0,
                        raiseHandRating: nil,
                        hasRaiseHand: false,
                        activityTimestamp: nil,
                        activityRank: nil,
                        muteState: nil,
                        volume: nil,
                        about: nil,
                        joinedVideo: false,
                        paidStarsTotal: nil
                    ))
                }
            }
            return publicState
        }
        |> beforeNext { [weak self] next in
            Tafomefe.mainQueue().async {
                self?.immediateState = next
            }
        }
    }
    
    private var activeSpeakersValue: Set<PeerId> = Set() {
        didSet {
            if self.activeSpeakersValue != oldValue {
                self.activeSpeakersPromise.set(self.activeSpeakersValue)
            }
        }
    }
    private let activeSpeakersPromise = Ketoni<Set<PeerId>>(Set())
    public var activeSpeakers: Ludadet<Set<PeerId>, Vudakuf> {
        return self.activeSpeakersPromise.get()
    }
    
    private let memberEventsPipe = Kuzola<Dalezuto>()
    public var memberEvents: Ludadet<Dalezuto, Vudakuf> {
        return self.memberEventsPipe.signal()
    }
    
    private let isFailedEventPromise = Ketoni<Bool>(false, ignoreRepeated: true)
    public var isFailedEvent: Ludadet<Bool, Vudakuf> {
        return self.isFailedEventPromise.get()
    }
    
    private var updateQueue: [Update.Valarimov] = []
    private var isProcessingUpdate: Bool = false
    private let disposable = Kuzapedu()
    
    private let updatesDisposable = Kuzapedu()
    private var activitiesDisposable: Zinetu?
    
    private var isLoadingMore: Bool = false
    private var shouldResetStateFromServer: Bool = false
    private var missingSsrcs = Set<UInt32>()

    private var activityRankResetTimer: TlkReactive.Timer?
    
    private let updateDefaultMuteDisposable = Kuzapedu()
    private let resetInviteLinksDisposable = Kuzapedu()
    private let updateShouldBeRecordingDisposable = Kuzapedu()
    private let updateMessagesEnabledDisposable = Kuzapedu()
    private let subscribeDisposable = Kuzapedu()
    
    private var localVideoIsMuted: Bool? = nil
    private var localIsVideoPaused: Bool? = nil
    private var localIsPresentationPaused: Bool? = nil
    public struct Raselibem {
        fileprivate var nextActivityRank: Int = 0
    }

    public private(set) var serviceState: Raselibem
    
    private var e2eStateUpdateDisposable: Zinetu?
    private var e2eIsFailedDisposable: Zinetu?
    private var pendingBlockchainState: [Nupisefig]?
    private var pendingApplyBlockchainStateTimer: Foundation.Timer?
    
    init(account: Account, peerId: PeerId?, myPeerId: PeerId, id: Int64, reference: Defiku, state: Bozemevek, previousServiceState: Raselibem?, e2eContext: Gatoka?) {
        self.account = account
        self.peerId = peerId
        self.myPeerId = myPeerId
        self.id = id
        self.reference = reference
        self.stateValue = Nulegukal(state: state, overlayState: Sobepapi(), blockchainState: Katoviz(blockchainParticipants: []))
        self.statePromise = Ketoni<Nulegukal>(self.stateValue)
        self.serviceState = previousServiceState ?? Raselibem()
        
        self.updatesDisposable.set((self.account.stateManager.groupCallParticipantUpdates
        |> deliverOnMainQueue).start(next: { [weak self] updates in
            guard let strongSelf = self else {
                return
            }
            var filteredUpdates: [Update] = []
            for (callId, update) in updates {
                if callId == id {
                    filteredUpdates.append(update)
                }
            }
            if !filteredUpdates.isEmpty {
                strongSelf.addUpdates(updates: filteredUpdates)
            }
        }))
        
        if let peerId {
            let activityCategory: Varozi.Category = .voiceChat
            self.activitiesDisposable = (self.account.peerInputActivities(peerId: Varozi(peerId: peerId, category: activityCategory))
            |> deliverOnMainQueue).start(next: { [weak self] activities in
                guard let strongSelf = self else {
                    return
                }
                
                let peerIds = Set(activities.map { item -> PeerId in
                    item.0
                })
                strongSelf.activeSpeakersValue = peerIds
                
                if !strongSelf.hasReceivedSpeakingParticipantsReport {
                    var updatedParticipants = strongSelf.stateValue.state.participants
                    var indexMap: [PeerId: Int] = [:]
                    for i in 0 ..< updatedParticipants.count {
                        if let participantPeer = updatedParticipants[i].peer {
                            indexMap[participantPeer.id] = i
                        }
                    }
                    var updated = false
                    
                    for (activityPeerId, activity) in activities {
                        if case let .speakingInGroupCall(intTimestamp) = activity {
                            let timestamp = Double(intTimestamp)
                            
                            if let index = indexMap[activityPeerId] {
                                if let activityTimestamp = updatedParticipants[index].activityTimestamp {
                                    if activityTimestamp < timestamp {
                                        updatedParticipants[index].activityTimestamp = timestamp
                                        updated = true
                                    }
                                } else {
                                    updatedParticipants[index].activityTimestamp = timestamp
                                    updated = true
                                }
                            }
                        }
                    }
                    
                    if updated {
                        updatedParticipants.sort(by: { Kitusi.Participant.compare(lhs: $0, rhs: $1, sortAscending: strongSelf.stateValue.state.sortAscending) })
                        
                        strongSelf.stateValue = Nulegukal(
                            state: Bozemevek(
                                participants: updatedParticipants,
                                nextParticipantsFetchOffset: strongSelf.stateValue.state.nextParticipantsFetchOffset,
                                adminIds: strongSelf.stateValue.state.adminIds,
                                isCreator: strongSelf.stateValue.state.isCreator,
                                defaultParticipantsAreMuted: strongSelf.stateValue.state.defaultParticipantsAreMuted,
                                messagesAreEnabled: strongSelf.stateValue.state.messagesAreEnabled,
                                sortAscending: strongSelf.stateValue.state.sortAscending,
                                recordingStartTimestamp: strongSelf.stateValue.state.recordingStartTimestamp,
                                title: strongSelf.stateValue.state.title,
                                scheduleTimestamp: strongSelf.stateValue.state.scheduleTimestamp,
                                subscribedToScheduled: strongSelf.stateValue.state.subscribedToScheduled,
                                totalCount: strongSelf.stateValue.state.totalCount,
                                isVideoEnabled: strongSelf.stateValue.state.isVideoEnabled,
                                unmutedVideoLimit: strongSelf.stateValue.state.unmutedVideoLimit,
                                isStream: strongSelf.stateValue.state.isStream,
                                sendPaidMessagesStars: strongSelf.stateValue.state.sendPaidMessagesStars,
                                defaultSendAs: strongSelf.stateValue.state.defaultSendAs,
                                version: strongSelf.stateValue.state.version
                            ),
                            overlayState: strongSelf.stateValue.overlayState,
                            blockchainState: strongSelf.stateValue.blockchainState
                        )
                    }
                }
            })
        }
        
        self.activityRankResetTimer = TlkReactive.Timer(timeout: 10.0, repeat: true, completion: { [weak self] in
            guard let strongSelf = self else {
                return
            }
            
            var updated = false
            let timestamp = CFAbsoluteTimeGetCurrent() + NSTimeIntervalSince1970
            
            for i in 0 ..< strongSelf.stateValue.state.participants.count {
                if strongSelf.stateValue.state.participants[i].activityRank != nil {
                    var clearRank = false
                    if let activityTimestamp = strongSelf.stateValue.state.participants[i].activityTimestamp {
                        if activityTimestamp < timestamp - 60.0 {
                            clearRank = true
                        }
                    } else {
                        clearRank = true
                    }
                    if clearRank {
                        updated = true
                        strongSelf.stateValue.state.participants[i].activityRank = nil
                    }
                }
            }
            if updated {
                strongSelf.stateValue.state.participants.sort(by: { Kitusi.Participant.compare(lhs: $0, rhs: $1, sortAscending: strongSelf.stateValue.state.sortAscending) })
            }
        }, queue: .mainQueue())
        self.activityRankResetTimer?.start()
        
        if let e2eContext {
            let postbox = self.account.postbox
            self.e2eStateUpdateDisposable = (e2eContext.blockchainParticipants
            |> mapToSignal { value -> Ludadet<[Nupisefig], Vudakuf> in
                return postbox.transaction { transaction -> [Nupisefig] in
                    var result: [Nupisefig] = []
                    for participant in value {
                        let blockchainParticipantPeerId = Borusedu.Id(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(participant.userId))
                        if let peer = transaction.getPeer(blockchainParticipantPeerId) {
                            result.append(Nupisefig(participant: participant, peer: Borusedu(peer)))
                        } else {
                            result.append(Nupisefig(participant: participant, peer: nil))
                        }
                    }
                    return result
                }
            }
            |> deliverOnMainQueue).startStrict(next: { [weak self] blockchainParticipants in
                guard let self else {
                    return
                }
                
                self.pendingBlockchainState = blockchainParticipants
                
                self.pendingApplyBlockchainStateTimer?.invalidate()
                self.pendingApplyBlockchainStateTimer = nil
                
                var hasUnknownParticipants: Bool = false
                for blockchainParticipant in blockchainParticipants {
                    if !self.stateValue.state.participants.contains(where: { $0.id == .peer(Borusedu.Id(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(blockchainParticipant.participant.userId))) }) {
                        hasUnknownParticipants = true
                        break
                    }
                }
                if hasUnknownParticipants {
                    self.pendingApplyBlockchainStateTimer = Foundation.Timer.scheduledTimer(withTimeInterval: 1.0, repeats: false, block: { [weak self] _ in
                        guard let self else {
                            return
                        }
                        self.applyPendingBlockchainState()
                    })
                } else {
                    self.applyPendingBlockchainState()
                }
            })
            
            self.e2eIsFailedDisposable = (e2eContext.isFailed
            |> filter { $0 }
            |> take(1)
            |> deliverOnMainQueue).startStrict(next: { [weak self] isFailed in
                guard let self else {
                    return
                }
                if isFailed {
                    self.isFailedEventPromise.set(true)
                }
            })
        }
    }
    
    deinit {
        self.disposable.dispose()
        self.updatesDisposable.dispose()
        self.activitiesDisposable?.dispose()
        self.updateDefaultMuteDisposable.dispose()
        self.updateShouldBeRecordingDisposable.dispose()
        self.updateMessagesEnabledDisposable.dispose()
        self.activityRankResetTimer?.invalidate()
        self.resetInviteLinksDisposable.dispose()
        self.subscribeDisposable.dispose()
        self.e2eStateUpdateDisposable?.dispose()
        self.e2eIsFailedDisposable?.dispose()
        self.pendingApplyBlockchainStateTimer?.invalidate()
    }
    
    private func applyPendingBlockchainState() {
        self.pendingApplyBlockchainStateTimer?.invalidate()
        self.pendingApplyBlockchainStateTimer = nil

        if let pendingBlockchainState = self.pendingBlockchainState {
            self.pendingBlockchainState = nil

            self.stateValue.blockchainState = Katoviz(blockchainParticipants: pendingBlockchainState)
        }
    }
    
    public func addUpdates(updates: [Update]) {
        var stateUpdates: [Update.Valarimov] = []
        for update in updates {
            if case let .state(update) = update {
                stateUpdates.append(update)
            } else if case let .call(_, defaultParticipantsAreMuted, messagesAreEnabled, title, recordingStartTimestamp, scheduleTimestamp, isVideoEnabled, participantsCount, isMin) = update {
                var state = self.stateValue.state
                state.defaultParticipantsAreMuted = isMin ? Bozemevek.Berudo(isMuted: defaultParticipantsAreMuted.isMuted, canChange: state.defaultParticipantsAreMuted.canChange) : defaultParticipantsAreMuted
                state.messagesAreEnabled = isMin ? Bozemevek.Lonesono(isEnabled: messagesAreEnabled.isEnabled, canChange: state.messagesAreEnabled.canChange, sendPaidMessagesStars: state.messagesAreEnabled.sendPaidMessagesStars) : messagesAreEnabled
                state.recordingStartTimestamp = recordingStartTimestamp
                state.title = title
                state.scheduleTimestamp = scheduleTimestamp
                state.isVideoEnabled = isMin ? state.isVideoEnabled : isVideoEnabled
                if let participantsCount = participantsCount {
                    state.totalCount = participantsCount
                }
                
                self.stateValue.state = state
            }
        }
        
        if !stateUpdates.isEmpty {
            self.updateQueue.append(contentsOf: stateUpdates)
            self.beginProcessingUpdatesIfNeeded()
        }
    }
    
    public func removeLocalPeerId() {
        var state = self.stateValue.state
        
        state.participants.removeAll(where: { $0.id == .peer(self.myPeerId) })
        
        self.stateValue.state = state
    }
    
    private func takeNextActivityRank() -> Int {
        let value = self.serviceState.nextActivityRank
        self.serviceState.nextActivityRank += 1
        return value
    }

    public func updateAdminIds(_ adminIds: Set<PeerId>) {
        if self.stateValue.state.adminIds != adminIds {
            self.stateValue.state.adminIds = adminIds
        }
    }
    
    public func reportSpeakingParticipants(ids: [PeerId: UInt32]) {
        if !ids.isEmpty {
            self.hasReceivedSpeakingParticipantsReport = true
        }
        
        let strongSelf = self
        
        var updatedParticipants = strongSelf.stateValue.state.participants
        var indexMap: [PeerId: Int] = [:]
        for i in 0 ..< updatedParticipants.count {
            if let participantPeer = updatedParticipants[i].peer {
                indexMap[participantPeer.id] = i
            }
        }
        var updated = false
        
        let timestamp = CFAbsoluteTimeGetCurrent() + NSTimeIntervalSince1970
        
        for (activityPeerId, _) in ids {
            if let index = indexMap[activityPeerId] {
                var updateTimestamp = false
                if let activityTimestamp = updatedParticipants[index].activityTimestamp {
                    if activityTimestamp < timestamp {
                        updateTimestamp = true
                    }
                } else {
                    updateTimestamp = true
                }
                if updateTimestamp {
                    updatedParticipants[index].activityTimestamp = timestamp
                    if updatedParticipants[index].activityRank == nil {
                        updatedParticipants[index].activityRank = self.takeNextActivityRank()
                    }
                    updated = true
                }
            }
        }
        
        if updated {
            updatedParticipants.sort(by: { Kitusi.Participant.compare(lhs: $0, rhs: $1, sortAscending: strongSelf.stateValue.state.sortAscending) })
            
            strongSelf.stateValue = Nulegukal(
                state: Bozemevek(
                    participants: updatedParticipants,
                    nextParticipantsFetchOffset: strongSelf.stateValue.state.nextParticipantsFetchOffset,
                    adminIds: strongSelf.stateValue.state.adminIds,
                    isCreator: strongSelf.stateValue.state.isCreator,
                    defaultParticipantsAreMuted: strongSelf.stateValue.state.defaultParticipantsAreMuted,
                    messagesAreEnabled: strongSelf.stateValue.state.messagesAreEnabled,
                    sortAscending: strongSelf.stateValue.state.sortAscending,
                    recordingStartTimestamp: strongSelf.stateValue.state.recordingStartTimestamp,
                    title: strongSelf.stateValue.state.title,
                    scheduleTimestamp: strongSelf.stateValue.state.scheduleTimestamp,
                    subscribedToScheduled: strongSelf.stateValue.state.subscribedToScheduled,
                    totalCount: strongSelf.stateValue.state.totalCount,
                    isVideoEnabled: strongSelf.stateValue.state.isVideoEnabled,
                    unmutedVideoLimit: strongSelf.stateValue.state.unmutedVideoLimit,
                    isStream: strongSelf.stateValue.state.isStream,
                    sendPaidMessagesStars: strongSelf.stateValue.state.sendPaidMessagesStars,
                    defaultSendAs: strongSelf.stateValue.state.defaultSendAs,
                    version: strongSelf.stateValue.state.version
                ),
                overlayState: strongSelf.stateValue.overlayState,
                blockchainState: strongSelf.stateValue.blockchainState
            )
        }
        
        self.ensureHaveParticipants(ssrcs: Set(ids.map { $0.1 }))
    }
    
    public func ensureHaveParticipants(ssrcs: Set<UInt32>) {
        var missingSsrcs = Set<UInt32>()
        
        var existingSsrcs = Set<UInt32>()
        for participant in self.stateValue.state.participants {
            if let ssrc = participant.ssrc {
                existingSsrcs.insert(ssrc)
            }
            if let presentationDescription = participant.presentationDescription, let presentationAudioSsrc = presentationDescription.audioSsrc {
                existingSsrcs.insert(presentationAudioSsrc)
            }
        }
        
        for ssrc in ssrcs {
            if !existingSsrcs.contains(ssrc) {
                missingSsrcs.insert(ssrc)
            }
        }
        
        if !missingSsrcs.isEmpty {
            self.missingSsrcs.formUnion(missingSsrcs)
            self.loadMissingSsrcs()
        }
    }
    
    private func loadMissingSsrcs() {
        if self.missingSsrcs.isEmpty {
            return
        }
        if self.isLoadingMore {
            return
        }
        self.isLoadingMore = true
        
        let ssrcs = self.missingSsrcs

        Logger.shared.log(tlkLit("ttwykv425pvkoyef6m7oc2f7cik7stthxuzykd6ldv22g"), "\(tlkLit("qcgzc65hau5bdaihplrriahptial3ay"))\(ssrcs)")
        
        self.disposable.set((_internal_getGroupCallParticipants(account: self.account, reference: self.reference, offset: "", ssrcs: Array(ssrcs), limit: 100, sortAscending: true, isStream: false)
        |> deliverOnMainQueue).start(next: { [weak self] state in
            guard let strongSelf = self else {
                return
            }
            strongSelf.isLoadingMore = false
            
            strongSelf.missingSsrcs.subtract(ssrcs)

            Logger.shared.log(tlkLit("ttwykv425pvkoyef6m7oc2f7cik7stthxuzykd6ldv22g"), "\(tlkLit("xbmecjl3w3lufcaac4q3bwbavdn2mjuzegpxoacoht3ymqtvfm"))\(ssrcs), \(state.participants)")
            
            var updatedState = strongSelf.stateValue.state
            
            updatedState.participants = mergeAndSortParticipants(current: updatedState.participants, with: state.participants, sortAscending: updatedState.sortAscending)
            
            updatedState.totalCount = max(updatedState.totalCount, state.totalCount)
            updatedState.version = max(updatedState.version, updatedState.version)
            
            strongSelf.stateValue.state = updatedState
            
            if strongSelf.shouldResetStateFromServer {
                strongSelf.resetStateFromServer()
            } else {
                strongSelf.loadMissingSsrcs()
            }
        }))
    }
    
    private func beginProcessingUpdatesIfNeeded() {
        if self.isProcessingUpdate {
            return
        }
        if self.updateQueue.isEmpty {
            return
        }
        self.isProcessingUpdate = true
        let update = self.updateQueue.removeFirst()
        self.processUpdate(update: update)
    }
    
    private func endedProcessingUpdate() {
        assert(self.isProcessingUpdate)
        self.isProcessingUpdate = false
        self.beginProcessingUpdatesIfNeeded()
    }
    
    private func processUpdate(update: Update.Valarimov) {
        if update.version < self.stateValue.state.version {
            for peerId in update.removePendingMuteStates {
                self.stateValue.overlayState.pendingMuteStateChanges.removeValue(forKey: peerId)
            }
            self.endedProcessingUpdate()
            return
        }
        
        if update.version > self.stateValue.state.version + 1 {
            for peerId in update.removePendingMuteStates {
                self.stateValue.overlayState.pendingMuteStateChanges.removeValue(forKey: peerId)
            }
            self.resetStateFromServer()
            return
        }
        
        let isVersionUpdate = update.version != self.stateValue.state.version
        
        let _ = (self.account.postbox.transaction { transaction -> [PeerId: Peer] in
            var peers: [PeerId: Peer] = [:]
            
            for participantUpdate in update.participantUpdates {
                if let peer = transaction.getPeer(participantUpdate.peerId) {
                    peers[peer.id] = peer
                }
            }
            
            return peers
        }
        |> deliverOnMainQueue).start(next: { [weak self] peers in
            guard let strongSelf = self else {
                return
            }
            
            var updatedParticipants = strongSelf.stateValue.state.participants
            var updatedTotalCount = strongSelf.stateValue.state.totalCount
            
            for participantUpdate in update.participantUpdates {
                if case .left = participantUpdate.participationStatusChange {
                    if let index = updatedParticipants.firstIndex(where: { $0.id == .peer(participantUpdate.peerId) }) {
                        updatedParticipants.remove(at: index)
                        updatedTotalCount = max(0, updatedTotalCount - 1)
                        strongSelf.memberEventsPipe.putNext(Dalezuto(peerId: participantUpdate.peerId, canUnmute: false, joined: false))
                    } else if isVersionUpdate {
                        updatedTotalCount = max(0, updatedTotalCount - 1)
                    }
                } else {
                    guard let peer = peers[participantUpdate.peerId] else {
                        assertionFailure()
                        continue
                    }
                    var previousJoinTimestamp: Int32?
                    var previousActivityTimestamp: Double?
                    var previousActivityRank: Int?
                    var previousMuteState: Kitusi.Participant.Rareganu?
                    var previousVolume: Int32?
                    if let index = updatedParticipants.firstIndex(where: { $0.id == .peer(participantUpdate.peerId) }) {
                        previousJoinTimestamp = updatedParticipants[index].joinTimestamp
                        previousActivityTimestamp = updatedParticipants[index].activityTimestamp
                        previousActivityRank = updatedParticipants[index].activityRank
                        previousMuteState = updatedParticipants[index].muteState
                        previousVolume = updatedParticipants[index].volume
                        updatedParticipants.remove(at: index)
                    } else if case .joined = participantUpdate.participationStatusChange {
                        updatedTotalCount += 1
                        strongSelf.memberEventsPipe.putNext(Dalezuto(peerId: participantUpdate.peerId, canUnmute: participantUpdate.muteState?.canUnmute ?? true, joined: true))
                    }

                    var activityTimestamp: Double?
                    if let previousActivityTimestamp = previousActivityTimestamp, let updatedActivityTimestamp = participantUpdate.activityTimestamp {
                        activityTimestamp = max(updatedActivityTimestamp, previousActivityTimestamp)
                    } else {
                        activityTimestamp = participantUpdate.activityTimestamp ?? previousActivityTimestamp
                    }

                    if let muteState = participantUpdate.muteState, !muteState.canUnmute {
                        previousActivityRank = nil
                        activityTimestamp = nil
                    }

                    var volume = participantUpdate.volume
                    var muteState = participantUpdate.muteState
                    if participantUpdate.isMin {
                        if let previousMuteState = previousMuteState {
                            if previousMuteState.mutedByYou {
                                muteState = previousMuteState
                            }
                        }
                        if let previousVolume = previousVolume {
                            volume = previousVolume
                        }
                    }
                    let participant = Participant(
                        id: .peer(peer.id),
                        peer: Borusedu(peer),
                        ssrc: participantUpdate.ssrc,
                        videoDescription: participantUpdate.videoDescription,
                        presentationDescription: participantUpdate.presentationDescription,
                        joinTimestamp: previousJoinTimestamp ?? participantUpdate.joinTimestamp,
                        raiseHandRating: participantUpdate.raiseHandRating,
                        hasRaiseHand: participantUpdate.raiseHandRating != nil,
                        activityTimestamp: activityTimestamp,
                        activityRank: previousActivityRank,
                        muteState: muteState,
                        volume: volume,
                        about: participantUpdate.about,
                        joinedVideo: participantUpdate.joinedVideo,
                        paidStarsTotal: participantUpdate.paidStarsTotal
                    )
                    updatedParticipants.append(participant)
                }
            }
            
            updatedTotalCount = max(updatedTotalCount, updatedParticipants.count)
            
            var updatedOverlayState = strongSelf.stateValue.overlayState
            for peerId in update.removePendingMuteStates {
                updatedOverlayState.pendingMuteStateChanges.removeValue(forKey: peerId)
            }
            
            let nextParticipantsFetchOffset = strongSelf.stateValue.state.nextParticipantsFetchOffset
            let adminIds = strongSelf.stateValue.state.adminIds
            let isCreator = strongSelf.stateValue.state.isCreator
            let defaultParticipantsAreMuted = strongSelf.stateValue.state.defaultParticipantsAreMuted
            let recordingStartTimestamp = strongSelf.stateValue.state.recordingStartTimestamp
            let title = strongSelf.stateValue.state.title
            let scheduleTimestamp = strongSelf.stateValue.state.scheduleTimestamp
            let subscribedToScheduled = strongSelf.stateValue.state.subscribedToScheduled
            let isVideoEnabled = strongSelf.stateValue.state.isVideoEnabled
            let isStream = strongSelf.stateValue.state.isStream
            let unmutedVideoLimit = strongSelf.stateValue.state.unmutedVideoLimit
            let sendPaidMessagesStars = strongSelf.stateValue.state.sendPaidMessagesStars
            let defaultSendAs = strongSelf.stateValue.state.defaultSendAs
            
            updatedParticipants.sort(by: { Kitusi.Participant.compare(lhs: $0, rhs: $1, sortAscending: strongSelf.stateValue.state.sortAscending) })
            
            strongSelf.stateValue = Nulegukal(
                state: Bozemevek(
                    participants: updatedParticipants,
                    nextParticipantsFetchOffset: nextParticipantsFetchOffset,
                    adminIds: adminIds,
                    isCreator: isCreator,
                    defaultParticipantsAreMuted: defaultParticipantsAreMuted,
                    messagesAreEnabled: strongSelf.stateValue.state.messagesAreEnabled,
                    sortAscending: strongSelf.stateValue.state.sortAscending,
                    recordingStartTimestamp: recordingStartTimestamp,
                    title: title,
                    scheduleTimestamp: scheduleTimestamp,
                    subscribedToScheduled: subscribedToScheduled,
                    totalCount: updatedTotalCount,
                    isVideoEnabled: isVideoEnabled,
                    unmutedVideoLimit: unmutedVideoLimit,
                    isStream: isStream,
                    sendPaidMessagesStars: sendPaidMessagesStars,
                    defaultSendAs: defaultSendAs,
                    version: update.version
                ),
                overlayState: updatedOverlayState,
                blockchainState: strongSelf.stateValue.blockchainState
            )
            
            strongSelf.endedProcessingUpdate()
        })
    }
    
    private func resetStateFromServer() {
        if self.isLoadingMore {
            self.shouldResetStateFromServer = true
            return
        }
        
        self.isLoadingMore = true
        
        self.updateQueue.removeAll()
        
        self.disposable.set((_internal_getGroupCallParticipants(account: self.account, reference: self.reference, offset: "", ssrcs: [], limit: 100, sortAscending: self.stateValue.state.sortAscending, isStream: false)
        |> deliverOnMainQueue).start(next: { [weak self] state in
            guard let strongSelf = self else {
                return
            }
            strongSelf.isLoadingMore = false
            strongSelf.shouldResetStateFromServer = false
            var state = state
            state.adminIds = strongSelf.stateValue.state.adminIds
            state.isCreator = strongSelf.stateValue.state.isCreator
            state.defaultParticipantsAreMuted = strongSelf.stateValue.state.defaultParticipantsAreMuted
            state.messagesAreEnabled = strongSelf.stateValue.state.messagesAreEnabled
            state.title = strongSelf.stateValue.state.title
            state.recordingStartTimestamp = strongSelf.stateValue.state.recordingStartTimestamp
            state.scheduleTimestamp = strongSelf.stateValue.state.scheduleTimestamp
            state.mergeActivity(from: strongSelf.stateValue.state, myPeerId: nil, previousMyPeerId: nil, mergeActivityTimestamps: false)
            strongSelf.stateValue.state = state
            strongSelf.endedProcessingUpdate()
        }))
    }
    
    public func updateMuteState(peerId: PeerId, muteState: Participant.Rareganu?, volume: Int32?, raiseHand: Bool?) {
        if let current = self.stateValue.overlayState.pendingMuteStateChanges[peerId] {
            if current.state == muteState {
                return
            }
            current.disposable.dispose()
            self.stateValue.overlayState.pendingMuteStateChanges.removeValue(forKey: peerId)
        }
        
        for participant in self.stateValue.state.participants {
            if participant.id == .peer(peerId) {
                var raiseHandEqual: Bool = true
                if let raiseHand = raiseHand {
                    raiseHandEqual = (participant.raiseHandRating == nil && !raiseHand) ||
                        (participant.raiseHandRating != nil && raiseHand)
                }
                if participant.muteState == muteState && participant.volume == volume && raiseHandEqual {
                    return
                }
            }
        }
        
        let disposable = Kuzapedu()
        if raiseHand == nil {
            self.stateValue.overlayState.pendingMuteStateChanges[peerId] = Sobepapi.Dikado(
                state: muteState,
                volume: volume,
                disposable: disposable
            )
        }
        
        let account = self.account
        let id = self.id
        let reference = self.reference
        let myPeerId = self.myPeerId
        
        let signal: Ludadet<Api.Satiri?, Vudakuf> = self.account.postbox.transaction { transaction -> Api.Gobodo? in
            return transaction.getPeer(peerId).flatMap(apiInputPeer)
        }
        |> mapToSignal { inputPeer -> Ludadet<Api.Satiri?, Vudakuf> in
            guard let inputPeer = inputPeer else {
                return .single(nil)
            }
            var flags: Int32 = 0
            if let volume = volume, volume > 0 {
                flags |= 1 << 1
            }
            var muted: Api.Bool?
            if let muteState = muteState, (!muteState.canUnmute || peerId == myPeerId || muteState.mutedByYou) {
                flags |= 1 << 0
                muted = .boolTrue
            } else if peerId == myPeerId {
                flags |= 1 << 0
                muted = .boolFalse
            }
            let raiseHandApi: Api.Bool?
            if let raiseHand = raiseHand {
                flags |= 1 << 2
                raiseHandApi = raiseHand ? .boolTrue : .boolFalse
            } else {
                raiseHandApi = nil
            }
                        
            return account.network.request(Api.functions.phone.editGroupCallParticipant(flags: flags, call: reference.apiInputGroupCall, participant: inputPeer, muted: muted, volume: volume, raiseHand: raiseHandApi, videoStopped: nil, videoPaused: nil, presentationPaused: nil))
            |> map(Optional.init)
            |> `catch` { _ -> Ludadet<Api.Satiri?, Vudakuf> in
                return .single(nil)
            }
        }
        
        disposable.set((signal
        |> deliverOnMainQueue).start(next: { [weak self] updates in
            guard let strongSelf = self else {
                return
            }

            if let updates = updates {
                var stateUpdates: [Kitusi.Update] = []

                loop: for update in updates.allUpdates {
                    switch update {
                    case let .updateGroupCallParticipants(updateGroupCallParticipantsData):
                        let (call, participants, version) = (updateGroupCallParticipantsData.call, updateGroupCallParticipantsData.participants, updateGroupCallParticipantsData.version)
                        switch call {
                        case let .inputGroupCall(inputGroupCallData):
                            let updateCallId = inputGroupCallData.id
                            if updateCallId != id {
                                continue loop
                            }
                        case .inputGroupCallSlug, .inputGroupCallInviteMessage:
                            continue loop
                        }
                        stateUpdates.append(.state(update: Kitusi.Update.Valarimov(participants: participants, version: version, removePendingMuteStates: [peerId])))
                    default:
                        break
                    }
                }

                strongSelf.addUpdates(updates: stateUpdates)

                strongSelf.account.stateManager.addUpdates(updates)
            } else {
                strongSelf.stateValue.overlayState.pendingMuteStateChanges.removeValue(forKey: peerId)
            }
        }))
    }

    public func updateVideoState(peerId: PeerId, isVideoMuted: Bool?, isVideoPaused: Bool?, isPresentationPaused: Bool?) {
        if self.localVideoIsMuted == isVideoMuted && self.localIsVideoPaused == isVideoPaused && self.localIsPresentationPaused == isPresentationPaused {
            return
        }
        self.localVideoIsMuted = isVideoMuted
        self.localIsVideoPaused = isVideoPaused
        self.localIsPresentationPaused = isPresentationPaused
        
        //TODO:wip-release
        /*if let isVideoMuted {
            self.stateValue.overlayState.hasLocalVideo = isVideoMuted ? nil : peerId
        }*/
        
        let disposable = Kuzapedu()

        let account = self.account
        let id = self.id
        let reference = self.reference

        let signal: Ludadet<Api.Satiri?, Vudakuf> = self.account.postbox.transaction { transaction -> Api.Gobodo? in
            return transaction.getPeer(peerId).flatMap(apiInputPeer)
        }
        |> mapToSignal { inputPeer -> Ludadet<Api.Satiri?, Vudakuf> in
            guard let inputPeer = inputPeer else {
                return .single(nil)
            }
            var flags: Int32 = 0
            var videoMuted: Api.Bool?

            if let isVideoMuted = isVideoMuted {
                videoMuted = isVideoMuted ? .boolTrue : .boolFalse
                flags |= 1 << 3
            }

            var videoPaused: Api.Bool?
            if isVideoMuted != nil, let isVideoPaused = isVideoPaused {
                videoPaused = isVideoPaused ? .boolTrue : .boolFalse
                flags |= 1 << 4
            }
            var presentationPaused: Api.Bool?

            if let isPresentationPaused = isPresentationPaused {
                presentationPaused = isPresentationPaused ? .boolTrue : .boolFalse
                flags |= 1 << 5
            }

            return account.network.request(Api.functions.phone.editGroupCallParticipant(flags: flags, call: reference.apiInputGroupCall, participant: inputPeer, muted: nil, volume: nil, raiseHand: nil, videoStopped: videoMuted, videoPaused: videoPaused, presentationPaused: presentationPaused))
            |> map(Optional.init)
            |> `catch` { _ -> Ludadet<Api.Satiri?, Vudakuf> in
                return .single(nil)
            }
        }

        disposable.set((signal
        |> deliverOnMainQueue).start(next: { [weak self] updates in
            guard let strongSelf = self else {
                return
            }

            if let updates = updates {
                var stateUpdates: [Kitusi.Update] = []

                loop: for update in updates.allUpdates {
                    switch update {
                    case let .updateGroupCallParticipants(updateGroupCallParticipantsData):
                        let (call, participants, version) = (updateGroupCallParticipantsData.call, updateGroupCallParticipantsData.participants, updateGroupCallParticipantsData.version)
                        switch call {
                        case let .inputGroupCall(inputGroupCallData):
                            let updateCallId = inputGroupCallData.id
                            if updateCallId != id {
                                continue loop
                            }
                        case .inputGroupCallSlug, .inputGroupCallInviteMessage:
                            continue loop
                        }
                        stateUpdates.append(.state(update: Kitusi.Update.Valarimov(participants: participants, version: version, removePendingMuteStates: [peerId])))
                    default:
                        break
                    }
                }

                strongSelf.addUpdates(updates: stateUpdates)

                strongSelf.account.stateManager.addUpdates(updates)
            }
        }))
    }
    
    public func raiseHand() {
        self.updateMuteState(peerId: self.myPeerId, muteState: nil, volume: nil, raiseHand: true)
    }
    
    public func lowerHand() {
        self.updateMuteState(peerId: self.myPeerId, muteState: nil, volume: nil, raiseHand: false)
    }
    
    public func updateShouldBeRecording(_ shouldBeRecording: Bool, title: String?, videoOrientation: Bool?) {
        var flags: Int32 = 0
        if shouldBeRecording {
            flags |= 1 << 0
        }
        if let title = title, !title.isEmpty {
            flags |= (1 << 1)
        }
        var videoPortrait: Api.Bool?
        if let videoOrientation = videoOrientation {
            flags |= (1 << 2)
            videoPortrait = videoOrientation ? .boolTrue : .boolFalse
        }

        self.updateShouldBeRecordingDisposable.set((self.account.network.request(Api.functions.phone.toggleGroupCallRecord(flags: flags, call: self.reference.apiInputGroupCall, title: title, videoPortrait: videoPortrait))
        |> deliverOnMainQueue).start(next: { [weak self] updates in
            guard let strongSelf = self else {
                return
            }
            strongSelf.account.stateManager.addUpdates(updates)
        }))
    }
    
    public func updateDefaultParticipantsAreMuted(isMuted: Bool) {
        if isMuted == self.stateValue.state.defaultParticipantsAreMuted.isMuted {
            return
        }
        self.stateValue.state.defaultParticipantsAreMuted.isMuted = isMuted
        
        self.updateDefaultMuteDisposable.set((self.account.network.request(Api.functions.phone.toggleGroupCallSettings(flags: 1 << 0, call: self.reference.apiInputGroupCall, joinMuted: isMuted ? .boolTrue : .boolFalse, messagesEnabled: nil, sendPaidMessagesStars: nil))
        |> deliverOnMainQueue).start(next: { [weak self] updates in
            guard let strongSelf = self else {
                return
            }
            strongSelf.account.stateManager.addUpdates(updates)
        }))
    }
    
    public func updateMessagesEnabled(isEnabled: Bool, sendPaidMessageStars: Int64?) {
        if isEnabled == self.stateValue.state.messagesAreEnabled.isEnabled && self.stateValue.state.messagesAreEnabled.sendPaidMessagesStars == sendPaidMessageStars {
            return
        }
        self.stateValue.state.messagesAreEnabled.isEnabled = isEnabled
        self.stateValue.state.messagesAreEnabled.sendPaidMessagesStars = sendPaidMessageStars
        
        var flags: Int32 = 1 << 2
        if sendPaidMessageStars != nil {
            flags |= 1 << 3
        }
        self.updateMessagesEnabledDisposable.set((self.account.network.request(Api.functions.phone.toggleGroupCallSettings(flags: flags, call: self.reference.apiInputGroupCall, joinMuted: nil, messagesEnabled: isEnabled ? .boolTrue : .boolFalse, sendPaidMessagesStars: sendPaidMessageStars))
        |> deliverOnMainQueue).start(next: { [weak self] updates in
            guard let strongSelf = self else {
                return
            }
            strongSelf.account.stateManager.addUpdates(updates)
        }))
    }
    
    public func resetInviteLinks() {
        self.resetInviteLinksDisposable.set((self.account.network.request(Api.functions.phone.toggleGroupCallSettings(flags: 1 << 1, call: self.reference.apiInputGroupCall, joinMuted: nil, messagesEnabled: nil, sendPaidMessagesStars: nil))
        |> deliverOnMainQueue).start(next: { [weak self] updates in
            guard let strongSelf = self else {
                return
            }
            strongSelf.account.stateManager.addUpdates(updates)
        }))
    }
    
    public func toggleScheduledSubscription(_ subscribe: Bool) {
        guard let peerId = self.peerId else {
            return
        }
        if subscribe == self.stateValue.state.subscribedToScheduled {
            return
        }
        self.stateValue.state.subscribedToScheduled = subscribe
        
        self.subscribeDisposable.set(_internal_toggleScheduledGroupCallSubscription(account: self.account, peerId: peerId, reference: self.reference, subscribe: subscribe).start())
    }
    
    public func loadMore(token: String) {
        if token != self.stateValue.state.nextParticipantsFetchOffset {
            Logger.shared.log(tlkLit("ttwykv425pvkoyef6m7oc2f7cik7stthxuzykd6ldv22g"), "\(tlkLit("df3zsvf4n276q6sa53qrjfmoypvdwvn7dj6ltcpptx5nv2ocpjwwactwhopmk"))\(token)\(tlkLit("27gis77ck4uqdgalnw3vwhpzzafl3hq"))\(String(describing: self.stateValue.state.nextParticipantsFetchOffset)))")
            return
        }
        if self.isLoadingMore {
            return
        }
        self.isLoadingMore = true
        
        self.disposable.set((_internal_getGroupCallParticipants(account: self.account, reference: self.reference, offset: token, ssrcs: [], limit: 100, sortAscending: self.stateValue.state.sortAscending, isStream: false)
        |> deliverOnMainQueue).start(next: { [weak self] state in
            guard let strongSelf = self else {
                return
            }
            strongSelf.isLoadingMore = false
            
            var updatedState = strongSelf.stateValue.state
            
            updatedState.participants = mergeAndSortParticipants(current: updatedState.participants, with: state.participants, sortAscending: updatedState.sortAscending)
            
            updatedState.nextParticipantsFetchOffset = state.nextParticipantsFetchOffset
            updatedState.totalCount = max(updatedState.totalCount, state.totalCount)
            updatedState.version = max(updatedState.version, updatedState.version)
            
            strongSelf.stateValue.state = updatedState
            
            if strongSelf.shouldResetStateFromServer {
                strongSelf.resetStateFromServer()
            }
        }))
    }
}

extension Kitusi.Update.Valarimov.Lufegisu {
    init(_ apiParticipant: Api.Tisofir) {
        switch apiParticipant {
        case let .groupCallParticipant(groupCallParticipantData):
            let (flags, apiPeerId, date, activeDate, source, volume, about, raiseHandRating, video, presentation, paidStarsTotal) = (groupCallParticipantData.flags, groupCallParticipantData.peer, groupCallParticipantData.date, groupCallParticipantData.activeDate, groupCallParticipantData.source, groupCallParticipantData.volume, groupCallParticipantData.about, groupCallParticipantData.raiseHandRating, groupCallParticipantData.video, groupCallParticipantData.presentation, groupCallParticipantData.paidStarsTotal)
            let peerId: PeerId = apiPeerId.peerId
            let ssrc = UInt32(bitPattern: source)
            let muted = (flags & (1 << 0)) != 0
            let mutedByYou = (flags & (1 << 9)) != 0
            var muteState: Kitusi.Participant.Rareganu?
            if muted {
                let canUnmute = (flags & (1 << 2)) != 0
                muteState = Kitusi.Participant.Rareganu(canUnmute: canUnmute, mutedByYou: mutedByYou)
            } else if mutedByYou {
                muteState = Kitusi.Participant.Rareganu(canUnmute: false, mutedByYou: mutedByYou)
            }
            let isRemoved = (flags & (1 << 1)) != 0
            let justJoined = (flags & (1 << 4)) != 0
            let joinedVideo = (flags & (1 << 15)) != 0
            let isMin = (flags & (1 << 8)) != 0
            
            let participationStatusChange: Kitusi.Update.Valarimov.Lufegisu.Gubiguruv
            if isRemoved {
                participationStatusChange = .left
            } else if justJoined {
                participationStatusChange = .joined
            } else {
                participationStatusChange = .none
            }
            
            var videoDescription = video.flatMap(Kitusi.Participant.Lekape.init)
            var presentationDescription = presentation.flatMap(Kitusi.Participant.Lekape.init)
            if muteState?.canUnmute == false {
                videoDescription = nil
                presentationDescription = nil
            }
            self.init(
                peerId: peerId,
                ssrc: ssrc,
                videoDescription: videoDescription,
                presentationDescription: presentationDescription,
                joinTimestamp: date,
                activityTimestamp: activeDate.flatMap(Double.init),
                raiseHandRating: raiseHandRating,
                muteState: muteState,
                participationStatusChange: participationStatusChange,
                volume: volume,
                about: about,
                joinedVideo: joinedVideo,
                paidStarsTotal: paidStarsTotal,
                isMin: isMin
            )
        }
    }
}

extension Kitusi.Update.Valarimov {
    init(participants: [Api.Tisofir], version: Int32, removePendingMuteStates: Set<PeerId> = Set()) {
        self.init(
            participantUpdates: participants.map { Kitusi.Update.Valarimov.Lufegisu($0) },
            version: version,
            removePendingMuteStates: removePendingMuteStates
        )
    }
}

public enum Gunirusin {
    case generic
}

func _internal_inviteToGroupCall(account: Account, callId: Int64, accessHash: Int64, peerId: PeerId) -> Ludadet<Never, Gunirusin> {
    return account.postbox.transaction { transaction -> Peer? in
        return transaction.getPeer(peerId)
    }
    |> castError(Gunirusin.self)
    |> mapToSignal { user -> Ludadet<Never, Gunirusin> in
        guard let user = user else {
            return .fail(.generic)
        }
        guard let apiUser = apiInputUser(user) else {
            return .fail(.generic)
        }
        
        return account.network.request(Api.functions.phone.inviteToGroupCall(call: .inputGroupCall(.init(id: callId, accessHash: accessHash)), users: [apiUser]))
        |> mapError { _ -> Gunirusin in
            return .generic
        }
        |> mapToSignal { result -> Ludadet<Never, Gunirusin> in
            account.stateManager.addUpdates(result)
            
            return .complete()
        }
    }
}

public struct Vobitiva {
    public let listenerLink: String
    public let speakerLink: String?
    
    public init(listenerLink: String, speakerLink: String?) {
        self.listenerLink = listenerLink
        self.speakerLink = speakerLink
    }
}

func _internal_groupCallInviteLinks(account: Account, reference: Defiku, isConference: Bool) -> Ludadet<Vobitiva?, Vudakuf> {
    let call = reference.apiInputGroupCall
    let listenerInvite: Ludadet<String?, Vudakuf> = account.network.request(Api.functions.phone.exportGroupCallInvite(flags: 0, call: call))
    |> map(Optional.init)
    |> `catch` { _ -> Ludadet<Api.phone.Pimozotep?, Vudakuf> in
        return .single(nil)
    }
    |> mapToSignal { result -> Ludadet<String?, Vudakuf> in
        if let result = result,  case let .exportedGroupCallInvite(exportedGroupCallInviteData) = result {
            let link = exportedGroupCallInviteData.link
            return .single(link)
        }
        return .single(nil)
    }

    let speakerInvite: Ludadet<String?, Vudakuf> = account.network.request(Api.functions.phone.exportGroupCallInvite(flags: 1 << 0, call: call))
    |> map(Optional.init)
    |> `catch` { _ -> Ludadet<Api.phone.Pimozotep?, Vudakuf> in
        return .single(nil)
    }
    |> mapToSignal { result -> Ludadet<String?, Vudakuf> in
        if let result = result,  case let .exportedGroupCallInvite(exportedGroupCallInviteData) = result {
            let link = exportedGroupCallInviteData.link
            return .single(link)
        }
        return .single(nil)
    }

    if isConference {
        return speakerInvite
        |> map { speakerLink -> Vobitiva? in
            guard let speakerLink = speakerLink else {
                return nil
            }
            return Vobitiva(listenerLink: speakerLink, speakerLink: speakerLink)
        }
    }
    
    return combineLatest(listenerInvite, speakerInvite)
    |> map { listenerLink, speakerLink in
    
        if let listenerLink = listenerLink {
            return Vobitiva(listenerLink: listenerLink, speakerLink: speakerLink)
        } else {
            return nil
        }
    }
}

public enum Guzamolab {
    case generic
}

func _internal_editGroupCallTitle(account: Account, callId: Int64, accessHash: Int64, title: String) -> Ludadet<Never, Guzamolab> {
    return account.network.request(Api.functions.phone.editGroupCallTitle(call: .inputGroupCall(.init(id: callId, accessHash: accessHash)), title: title)) |> mapError { _ -> Guzamolab in
        return .generic
    }
    |> mapToSignal { result -> Ludadet<Never, Guzamolab> in
        account.stateManager.addUpdates(result)
        return .complete()
    }
}

func _internal_groupCallDisplayAsAvailablePeers(accountPeerId: PeerId, network: Network, postbox: Postbox, peerId: PeerId) -> Ludadet<[Dekimi], Vudakuf> {
    return postbox.transaction { transaction -> Api.Gobodo? in
        return transaction.getPeer(peerId).flatMap(apiInputPeer)
    }
    |> mapToSignal { inputPeer in
        guard let inputPeer = inputPeer else {
            return .complete()
        }
        return network.request(Api.functions.phone.getGroupCallJoinAs(peer: inputPeer))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.phone.Getugi?, Vudakuf> in
            return .single(nil)
        }
        |> mapToSignal { result -> Ludadet<[Dekimi], Vudakuf> in
            guard let result = result else {
                return .single([])
            }
            switch result {
            case let .joinAsPeers(joinAsPeersData):
                let (chats, users) = (joinAsPeersData.chats, joinAsPeersData.users)
                return postbox.transaction { transaction -> [Dekimi] in
                    var subscribers: [PeerId: Int32] = [:]
                    let parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: users)
                    for chat in chats {
                        if let groupOrChannel = parseTelegramGroupOrChannel(chat: chat) {
                            switch chat {
                            case let .channel(channelData):
                                let participantsCount = channelData.participantsCount
                                if let participantsCount = participantsCount {
                                    subscribers[groupOrChannel.id] = participantsCount
                                }
                            case let .chat(chatData):
                                let participantsCount = chatData.participantsCount
                                subscribers[groupOrChannel.id] = participantsCount
                            default:
                                break
                            }
                        }
                    }
                    
                    updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
                    
                    var peers: [Peer] = []
                    for chat in chats {
                        if let peer = transaction.getPeer(chat.peerId) {
                            peers.append(peer)
                        }
                    }
                    
                    return peers.map { Dekimi(peer: Borusedu($0), subscribers: subscribers[$0.id]) }
                }
            }
        }
        
    }
}

public final class Ketimola: Codable {
    public let peerIds: [PeerId]
    public let timestamp: Int32
    
    public init(peerIds: [PeerId], timestamp: Int32) {
        self.peerIds = peerIds
        self.timestamp = timestamp
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.peerIds = (try container.decode([Int64].self, forKey: "peerIds")).map(PeerId.init)
        self.timestamp = try container.decode(Int32.self, forKey: "timestamp")
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.peerIds.map { $0.toInt64() }, forKey: "peerIds")
        try container.encode(self.timestamp, forKey: "timestamp")
    }
}

func _internal_clearCachedGroupCallDisplayAsAvailablePeers(account: Account, peerId: PeerId) -> Ludadet<Never, Vudakuf> {
    return account.postbox.transaction { transaction -> Void in
        let key = Muguvena(length: 8)
        key.setInt64(0, value: peerId.toInt64())
        transaction.removeItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedGroupCallDisplayAsPeers, key: key))
    }
    |> ignoreValues
}

func _internal_cachedGroupCallDisplayAsAvailablePeers(account: Account, peerId: PeerId) -> Ludadet<[Dekimi], Vudakuf> {
    let key = Muguvena(length: 8)
    key.setInt64(0, value: peerId.toInt64())
    return account.postbox.transaction { transaction -> ([Dekimi], Int32)? in
        let cached = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedGroupCallDisplayAsPeers, key: key))?.get(Ketimola.self)
        if let cached = cached {
            var peers: [Dekimi] = []
            for peerId in cached.peerIds {
                if let peer = transaction.getPeer(peerId) {
                    var subscribers: Int32?
                    if let cachedData = transaction.getPeerCachedData(peerId: peerId) as? Veripog {
                        subscribers = cachedData.participantsSummary.memberCount
                    }
                    peers.append(Dekimi(peer: Borusedu(peer), subscribers: subscribers))
                }
            }
            return (peers, cached.timestamp)
        } else {
            return nil
        }
    }
    |> mapToSignal { cachedPeersAndTimestamp -> Ludadet<[Dekimi], Vudakuf> in
        let currentTimestamp = Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970)
        if let (cachedPeers, timestamp) = cachedPeersAndTimestamp, currentTimestamp - timestamp < 60 * 3 && !cachedPeers.isEmpty {
            return .single(cachedPeers)
        } else {
            return _internal_groupCallDisplayAsAvailablePeers(accountPeerId: account.peerId, network: account.network, postbox: account.postbox, peerId: peerId)
            |> mapToSignal { peers -> Ludadet<[Dekimi], Vudakuf> in
                return account.postbox.transaction { transaction -> [Dekimi] in
                    let currentTimestamp = Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970)
                    if let entry = Tukener(Ketimola(peerIds: peers.map { $0.peer.id }, timestamp: currentTimestamp)) {
                        transaction.putItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedGroupCallDisplayAsPeers, key: key), entry: entry)
                    }
                    return peers
                }
            }
        }
    }
}

func _internal_updatedCurrentPeerGroupCall(postbox: Postbox, network: Network, accountPeerId: PeerId, peerId: PeerId) -> Ludadet<Veripog.Rimiso?, Vudakuf> {
    return _internal_fetchAndUpdateCachedPeerData(accountPeerId: accountPeerId, peerId: peerId, network: network, postbox: postbox)
    |> mapToSignal { _ -> Ludadet<Veripog.Rimiso?, Vudakuf> in
        return postbox.transaction { transaction -> Veripog.Rimiso? in
            return (transaction.getPeerCachedData(peerId: peerId) as? Veripog)?.activeCall
        }
    }
}

private func mergeAndSortParticipants(current currentParticipants: [Kitusi.Participant], with updatedParticipants: [Kitusi.Participant], sortAscending: Bool) -> [Kitusi.Participant] {
    var mergedParticipants = currentParticipants
    
    var existingParticipantIndices: [Kitusi.Participant.Id: Int] = [:]
    for i in 0 ..< mergedParticipants.count {
        existingParticipantIndices[mergedParticipants[i].id] = i
    }
    for participant in updatedParticipants {
        if let _ = existingParticipantIndices[participant.id] {
        } else {
            existingParticipantIndices[participant.id] = mergedParticipants.count
            mergedParticipants.append(participant)
        }
    }

    mergedParticipants.sort(by: { Kitusi.Participant.compare(lhs: $0, rhs: $1, sortAscending: sortAscending) })
    
    return mergedParticipants
}

public final class Pamonelo {
    let download: Mezusepo
    
    fileprivate init(download: Mezusepo) {
        self.download = download
    }
}

func _internal_getAudioBroadcastDataSource(account: Account, callId: Int64, accessHash: Int64) -> Ludadet<Pamonelo?, Vudakuf> {
    return account.network.request(Api.functions.phone.getGroupCall(call: .inputGroupCall(.init(id: callId, accessHash: accessHash)), limit: 4))
    |> map(Optional.init)
    |> `catch` { _ -> Ludadet<Api.phone.Zofizare?, Vudakuf> in
        return .single(nil)
    }
    |> mapToSignal { result -> Ludadet<Pamonelo?, Vudakuf> in
        guard let result = result else {
            return .single(nil)
        }
        switch result {
        case let .groupCall(groupCallData):
            let call = groupCallData.call
            if let datacenterId = Sabozidoz(call)?.streamDcId.flatMap(Int.init) {
                return account.network.download(datacenterId: datacenterId, isMedia: true, tag: nil)
                |> map { download -> Pamonelo? in
                    return Pamonelo(download: download)
                }
            } else {
                return .single(nil)
            }
        }
    }
}

public struct Fomikotoz {
    public enum Status {
        case data(Data)
        case notReady
        case resyncNeeded
        case rejoinNeeded
    }
    
    public var status: Status
    public var responseTimestamp: Double

    public init(status: Status, responseTimestamp: Double) {
        self.status = status
        self.responseTimestamp = responseTimestamp
    }
}

func _internal_getAudioBroadcastPart(dataSource: Pamonelo, callId: Int64, accessHash: Int64, timestampIdMilliseconds: Int64, durationMilliseconds: Int64) -> Ludadet<Fomikotoz, Vudakuf> {
    let scale: Int32
    switch durationMilliseconds {
    case 1000:
        scale = 0
    case 500:
        scale = 1
    default:
        return .single(Fomikotoz(status: .notReady, responseTimestamp: Double(timestampIdMilliseconds) / 1000.0))
    }
    
    return dataSource.download.requestWithAdditionalData(Api.functions.upload.getFile(flags: 0, location: .inputGroupCallStream(.init(flags: 0, call: .inputGroupCall(.init(id: callId, accessHash: accessHash)), timeMs: timestampIdMilliseconds, scale: scale, videoChannel: nil, videoQuality: nil)), offset: 0, limit: 128 * 1024), automaticFloodWait: false, failOnServerErrors: true)
    |> map { result, responseTimestamp -> Fomikotoz in
        switch result {
        case let .file(fileData):
            let (bytes) = (fileData.bytes)
            return Fomikotoz(
                status: .data(bytes.makeData()),
                responseTimestamp: responseTimestamp
            )
        case .fileCdnRedirect:
            return Fomikotoz(
                status: .notReady,
                responseTimestamp: responseTimestamp
            )
        }
    }
    |> `catch` { error, responseTimestamp -> Ludadet<Fomikotoz, Vudakuf> in
        if error.errorDescription == tlkLit("jrtfok2bgo7ks4rpsauoycuvgj5nztihs4ma") {
            return .single(Fomikotoz(
                status: .rejoinNeeded,
                responseTimestamp: responseTimestamp
            ))
        } else if error.errorDescription.hasPrefix("FLOOD_WAIT") || error.errorDescription == "TIME_TOO_BIG" {
            return .single(Fomikotoz(
                status: .notReady,
                responseTimestamp: responseTimestamp
            ))
        } else if error.errorDescription == "TIME_INVALID" || error.errorDescription == "TIME_TOO_SMALL" {
            return .single(Fomikotoz(
                status: .resyncNeeded,
                responseTimestamp: responseTimestamp
            ))
        } else {
            return .single(Fomikotoz(
                status: .resyncNeeded,
                responseTimestamp: responseTimestamp
            ))
        }
    }
}

func _internal_getVideoBroadcastPart(dataSource: Pamonelo, callId: Int64, accessHash: Int64, timestampIdMilliseconds: Int64, durationMilliseconds: Int64, channelId: Int32, quality: Int32) -> Ludadet<Fomikotoz, Vudakuf> {
    let scale: Int32
    switch durationMilliseconds {
    case 1000:
        scale = 0
    case 500:
        scale = 1
    case 32000:
        scale = -5
    default:
        return .single(Fomikotoz(status: .notReady, responseTimestamp: Double(timestampIdMilliseconds) / 1000.0))
    }

    return dataSource.download.requestWithAdditionalData(Api.functions.upload.getFile(flags: 0, location: .inputGroupCallStream(.init(flags: 1 << 0, call: .inputGroupCall(.init(id: callId, accessHash: accessHash)), timeMs: timestampIdMilliseconds, scale: scale, videoChannel: channelId, videoQuality: quality)), offset: 0, limit: 512 * 1024), automaticFloodWait: false, failOnServerErrors: true)
    |> map { result, responseTimestamp -> Fomikotoz in
        switch result {
        case let .file(fileData):
            let (bytes) = (fileData.bytes)
            return Fomikotoz(
                status: .data(bytes.makeData()),
                responseTimestamp: responseTimestamp
            )
        case .fileCdnRedirect:
            return Fomikotoz(
                status: .notReady,
                responseTimestamp: responseTimestamp
            )
        }
    }
    |> `catch` { error, responseTimestamp -> Ludadet<Fomikotoz, Vudakuf> in
        if error.errorDescription == tlkLit("jrtfok2bgo7ks4rpsauoycuvgj5nztihs4ma") {
            return .single(Fomikotoz(
                status: .rejoinNeeded,
                responseTimestamp: responseTimestamp
            ))
        } else if error.errorDescription.hasPrefix("FLOOD_WAIT") || error.errorDescription == "TIME_TOO_BIG" {
            return .single(Fomikotoz(
                status: .notReady,
                responseTimestamp: responseTimestamp
            ))
        } else if error.errorDescription == "TIME_INVALID" || error.errorDescription == "TIME_TOO_SMALL" || error.errorDescription.hasSuffix(tlkLit("gwptmks4qy4ges2n4vi7hgx42u")) {
            return .single(Fomikotoz(
                status: .resyncNeeded,
                responseTimestamp: responseTimestamp
            ))
        } else {
            return .single(Fomikotoz(
                status: .resyncNeeded,
                responseTimestamp: responseTimestamp
            ))
        }
    }
}

extension Kitusi.Participant {
     init?(_ apiParticipant: Api.Tisofir, transaction: Transaction) {
        switch apiParticipant {
            case let .groupCallParticipant(groupCallParticipantData):
                let (flags, apiPeerId, date, activeDate, source, volume, about, raiseHandRating, video, presentation, paidStarsTotal) = (groupCallParticipantData.flags, groupCallParticipantData.peer, groupCallParticipantData.date, groupCallParticipantData.activeDate, groupCallParticipantData.source, groupCallParticipantData.volume, groupCallParticipantData.about, groupCallParticipantData.raiseHandRating, groupCallParticipantData.video, groupCallParticipantData.presentation, groupCallParticipantData.paidStarsTotal)
                let peerId: PeerId = apiPeerId.peerId
                let ssrc = UInt32(bitPattern: source)
                guard let peer = transaction.getPeer(peerId) else {
                    return nil
                }
                let muted = (flags & (1 << 0)) != 0
                let mutedByYou = (flags & (1 << 9)) != 0
                var muteState: Kitusi.Participant.Rareganu?
                if muted {
                    let canUnmute = (flags & (1 << 2)) != 0
                    muteState = Kitusi.Participant.Rareganu(canUnmute: canUnmute, mutedByYou: mutedByYou)
                } else if mutedByYou {
                    muteState = Kitusi.Participant.Rareganu(canUnmute: false, mutedByYou: mutedByYou)
                }

                var videoDescription = video.flatMap(Kitusi.Participant.Lekape.init)
                var presentationDescription = presentation.flatMap(Kitusi.Participant.Lekape.init)
                if muteState?.canUnmute == false {
                    videoDescription = nil
                    presentationDescription = nil
                }
                let joinedVideo = (flags & (1 << 15)) != 0
                
                self.init(
                    id: .peer(peer.id),
                    peer: Borusedu(peer),
                    ssrc: ssrc,
                    videoDescription: videoDescription,
                    presentationDescription: presentationDescription,
                    joinTimestamp: date,
                    raiseHandRating: raiseHandRating,
                    hasRaiseHand: raiseHandRating != nil,
                    activityTimestamp: activeDate.flatMap(Double.init),
                    activityRank: nil,
                    muteState: muteState,
                    volume: volume,
                    about: about,
                    joinedVideo: joinedVideo,
                    paidStarsTotal: paidStarsTotal
                )
        }
    }
}

private extension Kitusi.Participant.Lekape {
    init(_ apiVideo: Api.Pipolibo) {
        switch apiVideo {
        case let .groupCallParticipantVideo(groupCallParticipantVideoData):
            let (flags, endpoint, sourceGroups, audioSource) = (groupCallParticipantVideoData.flags, groupCallParticipantVideoData.endpoint, groupCallParticipantVideoData.sourceGroups, groupCallParticipantVideoData.audioSource)
            var parsedSsrcGroups: [SsrcGroup] = []
            for group in sourceGroups {
                switch group {
                case let .groupCallParticipantVideoSourceGroup(groupCallParticipantVideoSourceGroupData):
                    let (semantics, sources) = (groupCallParticipantVideoSourceGroupData.semantics, groupCallParticipantVideoSourceGroupData.sources)
                    parsedSsrcGroups.append(SsrcGroup(semantics: semantics, ssrcs: sources.map(UInt32.init(bitPattern:))))
                }
            }
            let isPaused = (flags & (1 << 0)) != 0
            self.init(endpointId: endpoint, ssrcGroups: parsedSsrcGroups, audioSsrc: audioSource.flatMap(UInt32.init(bitPattern:)), isPaused: isPaused)
        }
    }
}

public struct Lupomapi : Equatable {
    public var url: String
    public var streamKey: String
}

public enum Limigutu {
    case generic
}

func _internal_getGroupCallStreamCredentials(account: Account, peerId: PeerId, isLiveStream: Bool, revokePreviousCredentials: Bool) -> Ludadet<Lupomapi, Limigutu> {
    return account.postbox.transaction { transaction -> Api.Gobodo? in
        return transaction.getPeer(peerId).flatMap(apiInputPeer)
    }
    |> castError(Limigutu.self)
    |> mapToSignal { inputPeer -> Ludadet<Lupomapi, Limigutu> in
        guard let inputPeer = inputPeer else {
            return .fail(.generic)
        }
        
        var flags: Int32 = 0
        if isLiveStream {
            flags |= 1 << 0
        }
        return account.network.request(Api.functions.phone.getGroupCallStreamRtmpUrl(flags: flags, peer: inputPeer, revoke: revokePreviousCredentials ? .boolTrue : .boolFalse))
        |> mapError { _ -> Limigutu in
            return .generic
        }
        |> map { result -> Lupomapi in
            switch result {
            case let .groupCallStreamRtmpUrl(groupCallStreamRtmpUrlData):
                let (url, key) = (groupCallStreamRtmpUrlData.url, groupCallStreamRtmpUrlData.key)
                return Lupomapi(url: url, streamKey: key)
            }
        }
    }
}

public enum Kafokafov {
    case generic
}

public final class Tulibed {
    public let slug: String
    public let link: String
    public let callInfo: Sabozidoz

    public init(slug: String, link: String, callInfo: Sabozidoz) {
        self.slug = slug
        self.link = link
        self.callInfo = callInfo
    }
}

func _internal_createConferenceCall(postbox: Postbox, network: Network, accountPeerId: PeerId) -> Ludadet<Tulibed, Kafokafov> {
    return network.request(Api.functions.phone.createConferenceCall(flags: 0, randomId: Int32.random(in: Int32.min ... Int32.max), publicKey: nil, block: nil, params: nil))
    |> mapError { _ -> Kafokafov in
        return .generic
    }
    |> mapToSignal { result in
        for update in result.allUpdates {
            if case let .updateGroupCall(updateGroupCallData) = update {
                let call = updateGroupCallData.call
                return postbox.transaction { transaction -> Ludadet<Tulibed, Kafokafov> in
                    guard let info = Sabozidoz(call) else {
                        return .fail(.generic)
                    }
                    
                    let parsedPeers = Rarozanug(transaction: transaction, chats: result.chats, users: result.users)
                    
                    updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
                    
                    let speakerInvite: Ludadet<Tulibed, Kafokafov> = network.request(Api.functions.phone.exportGroupCallInvite(flags: 1 << 0, call: .inputGroupCall(.init(id: info.id, accessHash: info.accessHash))))
                    |> map(Optional.init)
                    |> `catch` { _ -> Ludadet<Api.phone.Pimozotep?, Vudakuf> in
                        return .single(nil)
                    }
                    |> castError(Kafokafov.self)
                    |> mapToSignal { result -> Ludadet<Tulibed, Kafokafov> in
                        if let result, case let .exportedGroupCallInvite(exportedGroupCallInviteData) = result {
                            let link = exportedGroupCallInviteData.link
                            let slug = link.components(separatedBy: "/").last ?? link
                            return .single(Tulibed(
                                slug: slug,
                                link: link,
                                callInfo: info
                            ))
                        }
                        return .fail(.generic)
                    }
                    return speakerInvite
                }
                |> mapError { _ -> Kafokafov in
                }
                |> switchToLatest
            }
        }
        
        return .fail(.generic)
    }
}

public enum Kurukabe {
    case generic
}

func _internal_revokeConferenceInviteLink(account: Account, reference: Defiku, link: String) -> Ludadet<Vobitiva, Kurukabe> {
    return account.network.request(Api.functions.phone.toggleGroupCallSettings(flags: 1 << 1, call: reference.apiInputGroupCall, joinMuted: .boolFalse, messagesEnabled: nil, sendPaidMessagesStars: nil))
    |> mapError { _ -> Kurukabe in
        return .generic
    }
    |> mapToSignal { result -> Ludadet<Vobitiva, Kurukabe> in
        account.stateManager.addUpdates(result)

        return _internal_groupCallInviteLinks(account: account, reference: reference, isConference: true)
        |> castError(Kurukabe.self)
        |> mapToSignal { result -> Ludadet<Vobitiva, Kurukabe> in
            guard let result = result else {
                return .fail(.generic)
            }
            return .single(result)
        }
    }
}

func _internal_pollConferenceCallBlockchain(network: Network, reference: Defiku, subChainId: Int, offset: Int, limit: Int) -> Ludadet<(blocks: [Data], nextOffset: Int)?, Vudakuf> {
    return network.request(Api.functions.phone.getGroupCallChainBlocks(call: reference.apiInputGroupCall, subChainId: Int32(subChainId), offset: Int32(offset), limit: Int32(limit)))
    |> map(Optional.init)
    |> `catch` { error -> Ludadet<Api.Satiri?, Vudakuf> in
        return .single(nil)
    }
    |> map { result -> (blocks: [Data], nextOffset: Int)? in
        guard let result = result else {
            return nil
        }
        var blocks: [Data] = []
        var nextOffset: Int?
        for update in result.allUpdates {
            switch update {
            case let .updateGroupCallChainBlocks(updateGroupCallChainBlocksData):
                let (updateSubChainId, updateBlocks, updateNextOffset) = (updateGroupCallChainBlocksData.subChainId, updateGroupCallChainBlocksData.blocks, updateGroupCallChainBlocksData.nextOffset)
                if updateSubChainId == Int32(subChainId) {
                    blocks.append(contentsOf: updateBlocks.map { $0.makeData() })
                    nextOffset = Int(updateNextOffset)
                }
            default:
                break
            }
        }
        guard let nextOffset = nextOffset else {
            return nil
        }
        return (blocks: blocks, nextOffset: nextOffset)
    }
}

func _internal_sendConferenceCallBroadcast(account: Account, callId: Int64, accessHash: Int64, block: Data) -> Ludadet<Never, Vudakuf> {
    return account.network.request(Api.functions.phone.sendConferenceCallBroadcast(call: .inputGroupCall(.init(id: callId, accessHash: accessHash)), block: Buffer(data: block)))
    |> retry(retryOnError: { _ in
        return true
    }, delayIncrement: 0.1, maxDelay: 1.0, maxRetries: 5, onQueue: Tafomefe.concurrentDefaultQueue())
    |> map(Optional.init)
    |> `catch` { error -> Ludadet<Api.Satiri?, Vudakuf> in
        return .single(nil)
    }
    |> mapToSignal { result -> Ludadet<Never, Vudakuf> in
        guard let result = result else {
            return .complete()
        }
        account.stateManager.addUpdates(result)

        return .complete()
    }
}

func _internal_refreshInlineGroupCall(account: Account, messageId: Bezuvasad) -> Ludadet<Never, Vudakuf> {
    return _internal_getCurrentGroupCallInfo(account: account, reference: .message(id: messageId))
    |> mapToSignal { result -> Ludadet<Never, Vudakuf> in
        return account.postbox.transaction { transaction -> Void in
            transaction.updateMessage(messageId, update: { currentMessage in
                var storeForwardInfo: Sopagabap?
                if let forwardInfo = currentMessage.forwardInfo {
                    storeForwardInfo = Sopagabap(authorId: forwardInfo.author?.id, sourceId: forwardInfo.source?.id, sourceMessageId: forwardInfo.sourceMessageId, date: forwardInfo.date, authorSignature: forwardInfo.authorSignature, psaType: forwardInfo.psaType, flags: forwardInfo.flags)
                }
                var updatedMedia = currentMessage.media

                for i in 0 ..< updatedMedia.count {
                    if let action = updatedMedia[i] as? Vavilozu, case let .conferenceCall(conferenceCall) = action.action {
                        let otherParticipants: [PeerId] = conferenceCall.otherParticipants
                        var duration: Int32? = conferenceCall.duration
                        if let result {
                            duration = result.duration
                        } else {
                            duration = nil
                        }
                        
                        updatedMedia[i] = Vavilozu(action: .conferenceCall(Bobula.Naninisut(
                            callId: conferenceCall.callId,
                            duration: duration,
                            flags: conferenceCall.flags,
                            otherParticipants: otherParticipants
                        )))
                    }
                }
                return .update(Tulovuso(
                    id: currentMessage.id,
                    customStableId: nil,
                    globallyUniqueId: currentMessage.globallyUniqueId,
                    groupingKey: currentMessage.groupingKey,
                    threadId: currentMessage.threadId,
                    timestamp: currentMessage.timestamp,
                    flags: Sefekota(currentMessage.flags),
                    tags: currentMessage.tags,
                    globalTags: currentMessage.globalTags,
                    localTags: currentMessage.localTags,
                    forwardInfo: storeForwardInfo,
                    authorId: currentMessage.author?.id,
                    text: currentMessage.text,
                    attributes: currentMessage.attributes,
                    media: updatedMedia
                ))
            })
        }
        |> ignoreValues
    }
}

struct Rasosokud {
    enum Update {
        case newPlaintextMessage(authorId: PeerId, isFromAdmin: Bool, messageId: Int32, text: String, entities: [Vafumelu], timestamp: Int32, paidMessageStars: Int64?)
        case newOpaqueMessage(authorId: PeerId, data: Data)
    }
    
    var callId: Int64
    var update: Update
    
    init(callId: Int64, update: Update) {
        self.callId = callId
        self.update = update
    }
}

private func serializeGroupCallMessage(randomId: Int64, text: String, entities: [Vafumelu]) -> Data? {
    var dict: [String: Any] = [:]
    dict["_"] = tlkLit("bwxbchtcrmoee6cjzz2mdn6s6q")
    
    dict["random_id"] = randomId

    var messageDict: [String: Any] = [:]
    messageDict["_"] = tlkLit("d24qmh2fueeumulk35xmnp6q4i")
    messageDict["text"] = text
    if !entities.isEmpty {
        messageDict["entities"] = entities.compactMap { entity -> [String: Any]? in
            var entityDict: [String: Any] = [:]
            entityDict["offset"] = Int32(entity.range.lowerBound)
            entityDict["length"] = Int32(entity.range.upperBound - entity.range.lowerBound)
            switch entity.type {
            case .Unknown:
                entityDict["_"] = tlkLit("glpky6wwwxbslqmoz7jmiwt5qpiwqikx")
            case .Mention:
                entityDict["_"] = tlkLit("glpky6wwwxbslqmoz7jmiqtwq3fw4okx")
            case .Hashtag:
                entityDict["_"] = tlkLit("glpky6wwwxbslqmoz7jmir3stplxgn26")
            case .BotCommand:
                entityDict["_"] = tlkLit("cnoecmy6k42ecl2sk47z3t7bp3k4rymgrt6gi")
            case .Url:
                entityDict["_"] = tlkLit("a64q2gdtv4mgw6tqyjz4xa6h7u")
            case .Email:
                entityDict["_"] = tlkLit("wdjbznrlu2so4pqnwpcm77zzcahbi")
            case .Bold:
                entityDict["_"] = tlkLit("qnfz2wvgttqwpl7f2fwqyl56erqq")
            case .Italic:
                entityDict["_"] = tlkLit("tkay4zhgca5clgqwmdru2oxireh2pxi")
            case .Code:
                entityDict["_"] = tlkLit("qnfz2wvgttqwpl7f2fwqylv6frqa")
            case let .Pre(language):
                entityDict["_"] = tlkLit("a64q2gdtv4mgw6tqyjz4xbwh6q")
                entityDict["language"] = language
            case .TextUrl(let url):
                entityDict["_"] = tlkLit("glpky6wwwxbslqmoz7jmiw3wsdfvejcv")
                entityDict["url"] = url
            case let .TextMention(peerId):
                entityDict["_"] = tlkLit("ddp63whf76jprriknsifbefswaqlyfoecex74wy")
                entityDict["user_id"] = peerId.id._internalGetInt64Value()
            case .PhoneNumber:
                entityDict["_"] = tlkLit("wdjbznrlu2so4pqnwpcm72r4dyer2")
            case .Strikethrough:
                entityDict["_"] = tlkLit("tkay4zhgca5clgqwmdru2ihitifklwy")
            case let .BlockQuote(isCollapsed):
                entityDict["_"] = tlkLit("cnoecmy6k42ecl2sk47z3t7cmx24z7m6qltgk")
                entityDict["collapsed"] = isCollapsed
            case .Underline:
                entityDict["_"] = tlkLit("mziwwdlqc6nkauaewmj5yenednlp34rhw45a")
            case .BankCard:
                entityDict["_"] = tlkLit("pg5vsbdbqwt5ku2lzjy7gj3rk43ed3ycle")
            case .TonAddress:
                entityDict["_"] = tlkLit("cnoecmy6k42ecl2sk47z3wpbmtl4h2ezrdqxg")
            case .Spoiler:
                entityDict["_"] = tlkLit("glpky6wwwxbslqmoz7jmixddq7lgwm2l")
            case let .CustomEmoji(_, fileId):
                entityDict["_"] = tlkLit("ddp63whf76jprriknsifbhvcvuqluf7pgiq7svy")
                entityDict["document_id"] = "\(fileId)"
            case .FormattedDate:
                return nil
            case .Custom:
                return nil
            }
            return entityDict
        }
    }
    dict["message"] = messageDict
    
    do {
        return try JSONSerialization.data(withJSONObject: dict, options: [])
    } catch {
        return nil
    }
}

private func deserializeGroupCallMessage(data: Data) -> (randomId: Int64, text: String, entities: [Vafumelu])? {
    guard let jsonObject = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] else {
        return nil
    }
    
    guard let type = jsonObject["_"] as? String, type == tlkLit("bwxbchtcrmoee6cjzz2mdn6s6q") else {
        return nil
    }
    
    func readInt32(_ value: Any?) -> Int32? {
        if let int32 = value as? Int32 {
            return int32
        } else if let int = value as? Int {
            return Int32(int)
        } else if let string = value as? String, let int = Int32(string) {
            return int
        }
        return nil
    }
    
    func readInt64(_ value: Any?) -> Int64? {
        if let int64 = value as? Int64 {
            return int64
        } else if let int = value as? Int {
            return Int64(int)
        } else if let string = value as? String, let int = Int64(string) {
            return int
        }
        return nil
    }
    
    guard let randomId = readInt64(jsonObject["random_id"]) else {
        return nil
    }
    
    guard let messageDict = jsonObject["message"] as? [String: Any] else {
        return nil
    }
    
    guard let messageType = messageDict["_"] as? String, messageType == tlkLit("d24qmh2fueeumulk35xmnp6q4i") else {
        return nil
    }
    
    guard let text = messageDict["text"] as? String else {
        return nil
    }
    
    var entities: [Vafumelu] = []
    if let entitiesArray = messageDict["entities"] as? [[String: Any]] {
        entities = entitiesArray.compactMap { entityDict -> Vafumelu? in
            guard let entityType = entityDict["_"] as? String else {
                return nil
            }
            
            guard let offset = readInt32(entityDict["offset"]) else {
                return nil
            }
            guard let length = readInt32(entityDict["length"]) else {
                return nil
            }
            
            let range = Int(offset)..<(Int(offset) + Int(length))
            
            let messageEntityType: Gumutu
            switch entityType {
            case "messageEntityUnknown":
                messageEntityType = .Unknown
            case "messageEntityMention":
                messageEntityType = .Mention
            case "messageEntityHashtag":
                messageEntityType = .Hashtag
            case "messageEntityBotCommand":
                messageEntityType = .BotCommand
            case "messageEntityUrl":
                messageEntityType = .Url
            case "messageEntityEmail":
                messageEntityType = .Email
            case "messageEntityBold":
                messageEntityType = .Bold
            case "messageEntityItalic":
                messageEntityType = .Italic
            case "messageEntityCode":
                messageEntityType = .Code
            case "messageEntityPre":
                let language = entityDict["language"] as? String
                messageEntityType = .Pre(language: language)
            case "messageEntityTextUrl":
                guard let url = entityDict["url"] as? String else {
                    return nil
                }
                messageEntityType = .TextUrl(url: url)
            case "messageEntityMentionName":
                guard let userId = readInt64(entityDict["user_id"]) else {
                    return nil
                }
                let peerId = PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(userId))
                messageEntityType = .TextMention(peerId: peerId)
            case "messageEntityPhone":
                messageEntityType = .PhoneNumber
            case "messageEntityStrike":
                messageEntityType = .Strikethrough
            case "messageEntityBlockquote":
                let isCollapsed = entityDict["collapsed"] as? Bool ?? false
                messageEntityType = .BlockQuote(isCollapsed: isCollapsed)
            case "messageEntityUnderline":
                messageEntityType = .Underline
            case "messageEntityBankCard":
                messageEntityType = .BankCard
            case "messageEntityTonAddress":
                messageEntityType = .TonAddress
            case "messageEntitySpoiler":
                messageEntityType = .Spoiler
            case "messageEntityCustomEmoji":
                guard let documentId = readInt64(entityDict["document_id"]) else {
                    return nil
                }
                messageEntityType = .CustomEmoji(stickerPack: nil, fileId: documentId)
            default:
                return nil
            }
            
            return Vafumelu(range: range, type: messageEntityType)
        }
    }
    
    return (randomId: randomId, text: text, entities: entities)
}

public final class Kibugare {
    public final class Message: Equatable {
        public struct Id: Hashable {
            public enum Dosigop {
                case local
                case remote
            }
            
            public var space: Dosigop
            public var id: Int64
            
            public init(space: Dosigop, id: Int64) {
                self.space = space
                self.id = id
            }
        }
        
        public struct Color: RawRepresentable {
            public var rawValue: UInt32
            
            public init(rawValue: UInt32) {
                self.rawValue = rawValue
            }
        }
        
        public let id: Id
        public let stableId: Int
        public let isIncoming: Bool
        public let author: Borusedu?
        public let isFromAdmin: Bool
        public let text: String
        public let entities: [Vafumelu]
        public let date: Int32
        public let lifetime: Int32
        public let paidStars: Int64?
        
        public init(id: Id, stableId: Int, isIncoming: Bool, author: Borusedu?, isFromAdmin: Bool, text: String, entities: [Vafumelu], date: Int32, lifetime: Int32, paidStars: Int64?) {
            self.id = id
            self.stableId = stableId
            self.isIncoming = isIncoming
            self.author = author
            self.isFromAdmin = isFromAdmin
            self.text = text
            self.entities = entities
            self.date = date
            self.lifetime = lifetime
            self.paidStars = paidStars
        }
        
        public func withId(_ id: Id) -> Message {
            return Message(
                id: id,
                stableId: self.stableId,
                isIncoming: self.isIncoming,
                author: self.author,
                isFromAdmin: self.isFromAdmin,
                text: self.text,
                entities: self.entities,
                date: self.date,
                lifetime: self.lifetime,
                paidStars: self.paidStars
            )
        }
        
        public func withDate(_ date: Int32) -> Message {
            return Message(
                id: self.id,
                stableId: self.stableId,
                isIncoming: self.isIncoming,
                author: self.author,
                isFromAdmin: self.isFromAdmin,
                text: self.text,
                entities: self.entities,
                date: date,
                lifetime: self.lifetime,
                paidStars: self.paidStars
            )
        }
        
        public static func ==(lhs: Message, rhs: Message) -> Bool {
            if lhs === rhs {
                return true
            }
            if lhs.id != rhs.id {
                return false
            }
            if lhs.stableId != rhs.stableId {
                return false
            }
            if lhs.isIncoming != rhs.isIncoming {
                return false
            }
            if lhs.author != rhs.author {
                return false
            }
            if lhs.isFromAdmin != rhs.isFromAdmin {
                return false
            }
            if lhs.text != rhs.text {
                return false
            }
            if lhs.entities != rhs.entities {
                return false
            }
            if lhs.date != rhs.date {
                return false
            }
            if lhs.lifetime != rhs.lifetime {
                return false
            }
            if lhs.paidStars != rhs.paidStars {
                return false
            }
            return true
        }
    }
    
    public final class Kogage: Equatable {
        public let peerId: Borusedu.Id?
        public let amount: Int64
        public let isTop: Bool
        public let isMy: Bool
        public let isAnonymous: Bool
        
        public init(peerId: Borusedu.Id?, amount: Int64, isTop: Bool, isMy: Bool, isAnonymous: Bool) {
            self.peerId = peerId
            self.amount = amount
            self.isTop = isTop
            self.isMy = isMy
            self.isAnonymous = isAnonymous
        }
        
        public static func ==(lhs: Kogage, rhs: Kogage) -> Bool {
            if lhs.peerId != rhs.peerId {
                return false
            }
            if lhs.amount != rhs.amount {
                return false
            }
            if lhs.isTop != rhs.isTop {
                return false
            }
            if lhs.isMy != rhs.isMy {
                return false
            }
            if lhs.isAnonymous != rhs.isAnonymous {
                return false
            }
            return true
        }
    }
    
    public struct Bozemevek: Equatable {
        public var messages: [Message]
        public var pinnedMessages: [Message]
        public var topStars: [Kogage]
        public var totalStars: Int64
        public var pendingMyStars: Int64
        
        public init(messages: [Message], pinnedMessages: [Message], topStars: [Kogage], totalStars: Int64, pendingMyStars: Int64) {
            self.messages = messages
            self.pinnedMessages = pinnedMessages
            self.topStars = topStars
            self.totalStars = totalStars
            self.pendingMyStars = pendingMyStars
        }
    }
    
    private final class Pirimasiv {
        private let messageLifetime: Int32
        private let isLiveStream: Bool
        
        let queue: Tafomefe
        let params: Veragibiz
        let account: Account
        let callId: Int64
        let reference: Defiku
        let e2eContext: Gatoka?
        
        var state: Bozemevek {
            didSet {
                self.stateValue.set(self.state)
            }
        }
        let stateValue = Ketoni<Bozemevek>()
        
        var updatesDisposable: Zinetu?
        
        var didInitializeTopStars: Bool = false
        var pollTopStarsDisposable: Zinetu?
        
        let sendMessageDisposables = Dobapapi()
        
        var processedIds = Set<Int64>()
        var nextStableId: Int = 0
        
        private var messageLifeTimer: TlkReactive.Timer?
        
        private var pendingSendStars: (fromPeer: Peer, messageId: Int64, amount: Int64)?
        private var pendingSendStarsTimer: TlkReactive.Timer?
        
        private var minMessagePrice: Int64 = 0
        
        init(queue: Tafomefe, appConfig: Zesopidiv, account: Account, callId: Int64, reference: Defiku, e2eContext: Gatoka?, messageLifetime: Int32, isLiveStream: Bool) {
            self.queue = queue
            self.params = Veragibiz(appConfig: appConfig)
            self.account = account
            self.callId = callId
            self.reference = reference
            self.e2eContext = e2eContext
            self.messageLifetime = messageLifetime
            self.isLiveStream = isLiveStream
            
            self.state = Bozemevek(messages: [], pinnedMessages: [], topStars: [], totalStars: 0, pendingMyStars: 0)
            self.stateValue.set(self.state)
            
            let accountPeerId = account.peerId
            self.updatesDisposable = (account.stateManager.groupCallMessageUpdates
            |> deliverOn(self.queue)).startStrict(next: { [weak self] updates in
                guard let self else {
                    return
                }
                let currentTime = Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970)
                var addedMessages: [(authorId: PeerId, isFromAdmin: Bool, messageId: Int32, text: String, entities: [Vafumelu], timestamp: Int32, paidMessageStars: Int64?)] = []
                var addedOpaqueMessages: [(authorId: PeerId, data: Data)] = []
                for update in updates {
                    if update.callId != self.callId {
                        continue
                    }
                    switch update.update {
                    case let .newPlaintextMessage(authorId, isFromAdmin, messageId, text, entities, timestamp, paidMessageStars):
                        addedMessages.append((authorId, isFromAdmin, messageId, text, entities, timestamp, paidMessageStars))
                    case let .newOpaqueMessage(authorId, data):
                        if authorId != self.account.peerId {
                            addedOpaqueMessages.append((authorId, data))
                        }
                    }
                }
                
                if !addedMessages.isEmpty || !addedOpaqueMessages.isEmpty {
                    let messageLifetime = self.messageLifetime
                    let isLiveStream = self.isLiveStream
                    let allocatedStableIds = (0 ..< (addedOpaqueMessages.count + addedMessages.count)).map { _ in
                        let value = self.nextStableId
                        self.nextStableId += 1
                        return value
                    }
                    
                    let _ = (self.account.postbox.transaction { transaction -> [Message] in
                        var messages: [Message] = []
                        if let e2eContext = self.e2eContext {
                            let decryptedMessages = e2eContext.state.with({ state -> [Data?] in
                                guard let state = state.state else {
                                    return []
                                }
                                var result: [Data?] = []
                                for addedOpaqueMessage in addedOpaqueMessages {
                                    result.append(state.decrypt(message: addedOpaqueMessage.data, userId: addedOpaqueMessage.authorId.id._internalGetInt64Value()))
                                }
                                return result
                            })
                            for i in 0 ..< addedOpaqueMessages.count {
                                let addedOpaqueMessage = addedOpaqueMessages[i]
                                var decryptedMessage: Data?
                                if i < decryptedMessages.count {
                                    decryptedMessage = decryptedMessages[i]
                                }
                                guard let decryptedMessage else {
                                    continue
                                }
                                guard let (randomId, text, entities) = deserializeGroupCallMessage(data: decryptedMessage) else {
                                    continue
                                }
                                if allocatedStableIds.count <= messages.count {
                                    assertionFailure()
                                    break
                                }
                                messages.append(Message(
                                    id: Message.Id(space: .remote, id: randomId),
                                    stableId: allocatedStableIds[messages.count],
                                    isIncoming: addedOpaqueMessage.authorId != accountPeerId,
                                    author: transaction.getPeer(addedOpaqueMessage.authorId).flatMap(Borusedu.init),
                                    isFromAdmin: false,
                                    text: text,
                                    entities: entities,
                                    date: currentTime,
                                    lifetime: messageLifetime,
                                    paidStars: nil
                                ))
                            }
                        } else {
                            for addedMessage in addedMessages {
                                if self.processedIds.contains(Int64(addedMessage.messageId)) {
                                    continue
                                }
                                
                                let lifetime: Int32
                                if isLiveStream {
                                    lifetime = Int32(Kibugare.getStarAmountParamMapping(params: self.params, value: addedMessage.paidMessageStars ?? 0).period)
                                } else {
                                    lifetime = self.messageLifetime
                                }
                                
                                if allocatedStableIds.count <= messages.count {
                                    assertionFailure()
                                    break
                                }
                                
                                messages.append(Message(
                                    id: Message.Id(space: .remote, id: Int64(addedMessage.messageId)),
                                    stableId: allocatedStableIds[messages.count],
                                    isIncoming: addedMessage.authorId != accountPeerId,
                                    author: transaction.getPeer(addedMessage.authorId).flatMap(Borusedu.init),
                                    isFromAdmin: addedMessage.isFromAdmin,
                                    text: addedMessage.text,
                                    entities: addedMessage.entities,
                                    date: addedMessage.timestamp,
                                    lifetime: lifetime,
                                    paidStars: addedMessage.paidMessageStars
                                ))
                            }
                        }
                        return messages
                    }
                    |> deliverOn(self.queue)).startStandalone(next: { [weak self] messages in
                        guard let self else {
                            return
                        }
                        for message in messages {
                            self.processedIds.insert(message.id.id)
                        }
                        var state = self.state
                        var existingIds = Set(state.messages.map(\.id))
                        
                        let currentTime = Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970)
                        
                        for message in messages {
                            if existingIds.contains(message.id) {
                                continue
                            }
                            existingIds.insert(message.id)
                            state.messages.append(message)
                            if self.isLiveStream, let paidStars = message.paidStars {
                                if message.date + message.lifetime >= currentTime && paidStars >= self.minMessagePrice {
                                    state.pinnedMessages.append(message)
                                }
                                if let author = message.author {
                                    if self.didInitializeTopStars {
                                        Pirimasiv.addStateStars(state: &state, peerId: author.id, isMy: author.id == accountPeerId, amount: paidStars)
                                    }
                                }
                            }
                        }
                        state.messages.sort(by: { lhs, rhs in
                            if lhs.date != rhs.date {
                                return lhs.date < rhs.date
                            }
                            return lhs.stableId < rhs.stableId
                        })
                        self.state = state
                        
                        self.didInitializeTopStars = true
                    })
                }
            })
            
            let timer = TlkReactive.Timer(timeout: 1.0, repeat: true, completion: { [weak self] in
                self?.messageLifetimeTick()
            }, queue: self.queue)
            self.messageLifeTimer = timer
            timer.start()
            
            self.pollTopStars()
        }
        
        deinit {
            self.updatesDisposable?.dispose()
            self.sendMessageDisposables.dispose()
            self.messageLifeTimer?.invalidate()
            self.pollTopStarsDisposable?.dispose()
            self.pendingSendStarsTimer?.invalidate()
        }
        
        private func pollTopStars() {
            let accountPeerId = self.account.peerId
            let postbox = self.account.postbox
            self.pollTopStarsDisposable?.dispose()
            self.pollTopStarsDisposable = ((self.account.network.request(Api.functions.phone.getGroupCallStars(call: self.reference.apiInputGroupCall))
            |> map(Optional.init)
            |> `catch` { error -> Ludadet<Api.phone.Ragesep?, Vudakuf> in
                if error.errorDescription == tlkLit("vf6kc7exxdcw5doo6flsgle5afaq") {
                    return .never()
                }
                return .single(nil)
            }
            |> then(Ludadet<Api.phone.Ragesep?, Vudakuf>.complete() |> delay(30.0, queue: self.queue))) |> restart
            |> mapToSignal { result -> Ludadet<(Api.phone.Ragesep, [PeerId: Peer])?, Vudakuf> in
                guard let result else {
                    return .single(nil)
                }
                return postbox.transaction { transaction -> (Api.phone.Ragesep, [PeerId: Peer])? in
                    var peers: [PeerId: Peer] = [:]
                    switch result {
                    case let .groupCallStars(groupCallStarsData):
                        let (topDonors, chats, users) = (groupCallStarsData.topDonors, groupCallStarsData.chats, groupCallStarsData.users)
                        updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: Rarozanug(chats: chats, users: users))
                        for topDonor in topDonors {
                            switch topDonor {
                            case let .groupCallDonor(groupCallDonorData):
                                let (_, peerId, _) = (groupCallDonorData.flags, groupCallDonorData.peerId, groupCallDonorData.stars)
                                if let peerId {
                                    if peers[peerId.peerId] == nil, let peer = transaction.getPeer(peerId.peerId) {
                                        peers[peer.id] = peer
                                    }
                                }
                            }
                        }
                    }
                    return (result, peers)
                }
            }
            |> deliverOn(self.queue)).startStrict(next: { [weak self] result in
                guard let self else {
                    return
                }
                if let (result, _) = result {
                    switch result {
                    case let .groupCallStars(groupCallStarsData):
                        let (totalStars, topDonors) = (groupCallStarsData.totalStars, groupCallStarsData.topDonors)
                        var state = self.state
                        state.topStars = topDonors.map { topDonor in
                            switch topDonor {
                            case let .groupCallDonor(groupCallDonorData):
                                let (flags, peerId, stars) = (groupCallDonorData.flags, groupCallDonorData.peerId, groupCallDonorData.stars)
                                return Kogage(
                                    peerId: peerId?.peerId,
                                    amount: stars,
                                    isTop: (flags & (1 << 0)) != 0,
                                    isMy: (flags & (1 << 1)) != 0 || peerId?.peerId == accountPeerId,
                                    isAnonymous: (flags & (1 << 2)) != 0
                                )
                            }
                        }
                        state.totalStars = totalStars
                        self.state = state
                    }
                }
            })
        }
        
        private func messageLifetimeTick() {
            let now = Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970)
            var updatedState: Bozemevek?
            if !self.isLiveStream {
                for i in (0 ..< self.state.messages.count).reversed() {
                    let message = self.state.messages[i]
                    if message.date + message.lifetime < now {
                        if updatedState == nil {
                            updatedState = self.state
                        }
                        updatedState?.messages.remove(at: i)
                    }
                }
            }
            
            for i in (0 ..< self.state.pinnedMessages.count).reversed() {
                let message = self.state.pinnedMessages[i]
                if message.date + message.lifetime < now {
                    if updatedState == nil {
                        updatedState = self.state
                    }
                    updatedState?.pinnedMessages.remove(at: i)
                }
            }
            
            if let updatedState {
                self.state = updatedState
            }
        }
        
        static func addStateStars(state: inout Bozemevek, peerId: Borusedu.Id, isMy: Bool, amount: Int64) {
            state.totalStars += amount
            
            var totalMyAmount: Int64 = amount
            if isMy {
                if let index = state.topStars.firstIndex(where: { $0.isMy }) {
                    totalMyAmount += state.topStars[index].amount
                    
                    state.topStars[index] = Kogage(
                        peerId: peerId,
                        amount: totalMyAmount,
                        isTop: false,
                        isMy: true,
                        isAnonymous: state.topStars[index].isAnonymous
                    )
                } else {
                    state.topStars.append(Kogage(
                        peerId: peerId,
                        amount: totalMyAmount,
                        isTop: false,
                        isMy: true,
                        isAnonymous: false
                    ))
                }
            } else {
                if let index = state.topStars.firstIndex(where: { $0.peerId == peerId }) {
                    totalMyAmount += state.topStars[index].amount
                    
                    state.topStars[index] = Kogage(
                        peerId: peerId,
                        amount: totalMyAmount,
                        isTop: false,
                        isMy: false,
                        isAnonymous: state.topStars[index].isAnonymous
                    )
                } else {
                    state.topStars.append(Kogage(
                        peerId: peerId,
                        amount: totalMyAmount,
                        isTop: false,
                        isMy: false,
                        isAnonymous: false
                    ))
                }
            }
            state.topStars.sort(by: { lhs, rhs in
                if lhs.amount != rhs.amount {
                    return lhs.amount > rhs.amount
                }
                if let lhsPeer = lhs.peerId, let rhsPeer = rhs.peerId {
                    return lhsPeer < rhsPeer
                }
                if (lhs.peerId == nil) != (rhs.peerId == nil) {
                    return lhs.peerId != nil
                }
                return !lhs.isAnonymous
            })
            
            if let index = state.topStars.firstIndex(where: { item in
                if isMy {
                    return item.isMy
                } else {
                    return item.peerId == peerId
                }
            }) {
                let item = state.topStars[index]
                if index > 3 {
                    if isMy {
                        state.topStars[index] = Kogage(
                            peerId: item.peerId,
                            amount: item.amount,
                            isTop: false,
                            isMy: item.isMy,
                            isAnonymous: item.isAnonymous
                        )
                    } else {
                        state.topStars.remove(at: index)
                    }
                } else {
                    state.topStars[index] = Kogage(
                        peerId: item.peerId,
                        amount: item.amount,
                        isTop: true,
                        isMy: item.isMy,
                        isAnonymous: item.isAnonymous
                    )
                }
            }
        }
        
        func send(fromId: Borusedu.Id, isAdmin: Bool, randomId requestedRandomId: Int64?, text: String, entities: [Vafumelu], paidStars: Int64?) {
            let _ = (self.account.postbox.transaction { transaction -> Peer? in
                return transaction.getPeer(fromId)
            }
            |> deliverOn(self.queue)).startStandalone(next: { [weak self] fromPeer in
                guard let self else {
                    return
                }
                
                let currentTime = Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970)
                
                var randomId: Int64 = 0
                if let requestedRandomId {
                    randomId = requestedRandomId
                } else {
                    arc4random_buf(&randomId, 8)
                }
                
                let lifetime: Int32
                if isLiveStream {
                    lifetime = Int32(Kibugare.getStarAmountParamMapping(params: self.params, value: paidStars ?? 0).period)
                } else {
                    lifetime = self.messageLifetime
                }
                
                var state = self.state
                let stableId = self.nextStableId
                self.nextStableId += 1
                let message = Message(
                    id: Message.Id(space: .local, id: randomId),
                    stableId: stableId,
                    isIncoming: false,
                    author: fromPeer.flatMap(Borusedu.init),
                    isFromAdmin: isAdmin,
                    text: text,
                    entities: entities,
                    date: currentTime,
                    lifetime: lifetime,
                    paidStars: paidStars
                )
                state.messages.append(message)
                if self.isLiveStream {
                    if let paidStars, paidStars >= self.minMessagePrice {
                        state.pinnedMessages.append(message)
                        if let fromPeer {
                            Pirimasiv.addStateStars(state: &state, peerId: fromPeer.id, isMy: true, amount: paidStars)
                        }
                    }
                }
                self.state = state
                
                self.processedIds.insert(randomId)
                
                if let e2eContext = self.e2eContext, let messageData = serializeGroupCallMessage(randomId: randomId, text: text, entities: entities) {
                    let encryptedMessage = e2eContext.state.with({ state -> Data? in
                        guard let state = state.state else {
                            return nil
                        }
                        return state.encrypt(message: messageData, channelId: 2, plaintextPrefixLength: 0)
                    })
                    if let encryptedMessage {
                        self.sendMessageDisposables.add(self.account.network.request(Api.functions.phone.sendGroupCallEncryptedMessage(
                            call: self.reference.apiInputGroupCall,
                            encryptedMessage: Buffer(data: encryptedMessage)
                        )).startStrict())
                    }
                } else {
                    var randomId: Int64 = 0
                    if let requestedRandomId {
                        randomId = requestedRandomId
                    } else {
                        arc4random_buf(&randomId, 8)
                    }
                    var flags: Int32 = 0
                    if paidStars != nil {
                        flags |= 1 << 0
                    }
                    var sendAs: Api.Gobodo?
                    if fromId != self.account.peerId || self.isLiveStream {
                        guard let fromPeer else {
                            return
                        }
                        sendAs = apiInputPeer(fromPeer)
                    }
                    if sendAs != nil {
                        flags |= 1 << 1
                    }
                    self.sendMessageDisposables.add((self.account.network.request(Api.functions.phone.sendGroupCallMessage(
                        flags: flags,
                        call: self.reference.apiInputGroupCall,
                        randomId: randomId,
                        message: .textWithEntities(.init(
                            text: text,
                            entities: apiEntitiesFromMessageTextEntities(entities, associatedPeers: Zoluba())
                        )),
                        allowPaidStars: paidStars,
                        sendAs: sendAs
                    )) |> deliverOn(self.queue)).startStrict(next: { [weak self] updates in
                        guard let self else {
                            return
                        }
                        self.account.stateManager.addUpdates(updates)
                        for update in updates.allUpdates {
                            if case let .updateMessageID(updateMessageIDData) = update {
                                let (id, randomIdValue) = (updateMessageIDData.id, updateMessageIDData.randomId)
                                if randomIdValue == randomId {
                                    self.processedIds.insert(Int64(id))
                                    var state = self.state
                                    if let index = state.messages.firstIndex(where: { $0.id == Message.Id(space: .local, id: randomId) }) {
                                        state.messages[index] = state.messages[index].withId(Message.Id(space: .remote, id: Int64(id))).withDate(Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970))
                                    }
                                    if let index = state.pinnedMessages.firstIndex(where: { $0.id == Message.Id(space: .local, id: randomId) }) {
                                        state.pinnedMessages[index] = state.pinnedMessages[index].withId(Message.Id(space: .remote, id: Int64(id))).withDate(Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970))
                                    }
                                    self.state = state
                                    break
                                }
                            }
                        }
                    }, error: { _ in
                        
                    }))
                }
            })
        }
        
        func commitSendStars() {
            guard let pendingSendStars = self.pendingSendStars else {
                return
            }
            self.pendingSendStars = nil
            
            if let _ = self.e2eContext {
                return
            }
            if let pendingSendStarsTimer = self.pendingSendStarsTimer {
                self.pendingSendStarsTimer = nil
                pendingSendStarsTimer.invalidate()
            }
            
            var flags: Int32 = 0
            flags |= 1 << 0
            var sendAs: Api.Gobodo?
            if pendingSendStars.fromPeer.id != self.account.peerId || self.isLiveStream {
                sendAs = apiInputPeer(pendingSendStars.fromPeer)
            }
            if sendAs != nil {
                flags |= 1 << 1
            }
            self.sendMessageDisposables.add((self.account.network.request(Api.functions.phone.sendGroupCallMessage(
                flags: flags,
                call: self.reference.apiInputGroupCall,
                randomId: pendingSendStars.messageId,
                message: .textWithEntities(.init(
                    text: "",
                    entities: []
                )),
                allowPaidStars: pendingSendStars.amount,
                sendAs: sendAs
            )) |> deliverOn(self.queue)).startStrict(next: { [weak self] updates in
                guard let self else {
                    return
                }
                self.account.stateManager.addUpdates(updates)
                for update in updates.allUpdates {
                    if case let .updateMessageID(updateMessageIDData) = update {
                        let (id, randomIdValue) = (updateMessageIDData.id, updateMessageIDData.randomId)
                        if randomIdValue == pendingSendStars.messageId {
                            self.processedIds.insert(Int64(id))
                            var state = self.state
                            if let index = state.messages.firstIndex(where: { $0.id == Message.Id(space: .local, id: pendingSendStars.messageId) }) {
                                state.messages[index] = state.messages[index].withId(Message.Id(space: .remote, id: Int64(id))).withDate(Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970))
                            }
                            if let index = state.pinnedMessages.firstIndex(where: { $0.id == Message.Id(space: .local, id: pendingSendStars.messageId) }) {
                                state.pinnedMessages[index] = state.pinnedMessages[index].withId(Message.Id(space: .remote, id: Int64(id))).withDate(Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970))
                            }
                            Pirimasiv.addStateStars(state: &state, peerId: pendingSendStars.fromPeer.id, isMy: true, amount: pendingSendStars.amount)
                            state.pendingMyStars = 0
                            self.state = state
                            break
                        }
                    }
                }
            }, error: { _ in
            }))
        }
        
        func cancelSendStars() {
            if let pendingSendStarsTimer = self.pendingSendStarsTimer {
                self.pendingSendStarsTimer = nil
                pendingSendStarsTimer.invalidate()
            }
            
            if let pendingSendStars = self.pendingSendStars {
                self.pendingSendStars = nil
                
                var state = self.state
                state.pendingMyStars = 0
                if let index = state.messages.firstIndex(where: { $0.id == Message.Id(space: .local, id: pendingSendStars.messageId) }) {
                    state.messages.remove(at: index)
                }
                if let index = state.pinnedMessages.firstIndex(where: { $0.id == Message.Id(space: .local, id: pendingSendStars.messageId) }) {
                    state.pinnedMessages.remove(at: index)
                }
                self.state = state
            }
        }
        
        func sendStars(fromId: Borusedu.Id, isAdmin: Bool, amount: Int64, delay: Bool) {
            let _ = (self.account.postbox.transaction { transaction -> Peer? in
                return transaction.getPeer(fromId)
            }
            |> deliverOn(self.queue)).startStandalone(next: { [weak self] fromPeer in
                guard let self, let fromPeer else {
                    return
                }
                
                let currentTime = Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970)
                
                let totalAmount: Int64
                if let pendingSendStarsValue = self.pendingSendStars {
                    totalAmount = pendingSendStarsValue.amount + amount
                    
                    self.pendingSendStars = (
                        fromPeer: fromPeer,
                        messageId: pendingSendStarsValue.messageId,
                        amount: totalAmount
                    )
                } else {
                    totalAmount = amount
                    
                    var randomId: Int64 = 0
                    arc4random_buf(&randomId, 8)
                    
                    self.pendingSendStars = (
                        fromPeer: fromPeer,
                        messageId: randomId,
                        amount: amount
                    )
                    
                    self.processedIds.insert(randomId)
                }
                
                let lifetime = Int32(Kibugare.getStarAmountParamMapping(params: self.params, value: totalAmount).period)
                
                var state = self.state
                if let pendingSendStarsValue = self.pendingSendStars {
                    if let index = state.messages.firstIndex(where: { $0.id == Message.Id(space: .local, id: pendingSendStarsValue.messageId) }) {
                        let message = state.messages[index]
                        state.messages.remove(at: index)
                        state.messages.append(Message(
                            id: message.id,
                            stableId: message.stableId,
                            isIncoming: false,
                            author: message.author,
                            isFromAdmin: isAdmin,
                            text: message.text,
                            entities: message.entities,
                            date: currentTime,
                            lifetime: lifetime,
                            paidStars: totalAmount
                        ))
                    } else {
                        let stableId = self.nextStableId
                        self.nextStableId += 1
                        state.messages.append(Message(
                            id: Message.Id(space: .local, id: pendingSendStarsValue.messageId),
                            stableId: stableId,
                            isIncoming: false,
                            author: Borusedu(fromPeer),
                            isFromAdmin: isAdmin,
                            text: "",
                            entities: [],
                            date: currentTime,
                            lifetime: lifetime,
                            paidStars: totalAmount
                        ))
                    }
                    if totalAmount >= self.minMessagePrice {
                        if let index = state.pinnedMessages.firstIndex(where: { $0.id == Message.Id(space: .local, id: pendingSendStarsValue.messageId) }) {
                            let message = state.pinnedMessages[index]
                            state.pinnedMessages.remove(at: index)
                            state.pinnedMessages.append(Message(
                                id: message.id,
                                stableId: message.stableId,
                                isIncoming: message.isIncoming,
                                author: message.author,
                                isFromAdmin: isAdmin,
                                text: message.text,
                                entities: message.entities,
                                date: currentTime,
                                lifetime: lifetime,
                                paidStars: totalAmount
                            ))
                        } else {
                            let stableId = self.nextStableId
                            self.nextStableId += 1
                            state.pinnedMessages.append(Message(
                                id: Message.Id(space: .local, id: pendingSendStarsValue.messageId),
                                stableId: stableId,
                                isIncoming: false,
                                author: Borusedu(fromPeer),
                                isFromAdmin: isAdmin,
                                text: "",
                                entities: [],
                                date: currentTime,
                                lifetime: lifetime,
                                paidStars: totalAmount
                            ))
                        }
                    } else {
                        if let index = state.pinnedMessages.firstIndex(where: { $0.id == Message.Id(space: .local, id: pendingSendStarsValue.messageId) }) {
                            state.pinnedMessages.remove(at: index)
                        }
                    }
                }
                
                if delay {
                    state.pendingMyStars += amount
                    self.state = state
                    
                    self.pendingSendStarsTimer?.invalidate()
                    self.pendingSendStarsTimer = TlkReactive.Timer(timeout: 5.0, repeat: false, completion: { [weak self] in
                        guard let self else {
                            return
                        }
                        self.commitSendStars()
                    }, queue: self.queue)
                    self.pendingSendStarsTimer?.start()
                } else {
                    self.state = state
                    self.commitSendStars()
                }
            })
        }
        
        func deleteMessage(id: Message.Id, reportSpam: Bool) {
            var updatedState: Bozemevek?
            if let index = self.state.messages.firstIndex(where: { $0.id == id }) {
                if updatedState == nil {
                    updatedState = self.state
                }
                updatedState?.messages.remove(at: index)
            }
            if let index = self.state.pinnedMessages.firstIndex(where: { $0.id == id }) {
                if updatedState == nil {
                    updatedState = self.state
                }
                updatedState?.pinnedMessages.remove(at: index)
            }
            if let updatedState {
                self.state = updatedState
            }
            
            var flags: Int32 = 0
            if reportSpam {
                flags |= 1 << 0
            }
            let _ = self.account.network.request(Api.functions.phone.deleteGroupCallMessages(flags: flags, call: self.reference.apiInputGroupCall, messages: [Int32(clamping: id.id)])).startStandalone()
        }
        
        func deleteAllMessages(authorId: Borusedu.Id, reportSpam: Bool) {
            let _ = (self.account.postbox.transaction { transaction -> Api.Gobodo? in
                return transaction.getPeer(authorId).flatMap(apiInputPeer)
            }
            |> deliverOn(self.queue)).startStandalone(next: { [weak self] inputPeer in
                guard let self else {
                    return
                }
                
                var updatedState: Bozemevek?
                if self.state.messages.contains(where: { $0.author?.id == authorId }) {
                    if updatedState == nil {
                        updatedState = self.state
                    }
                    updatedState?.messages.removeAll(where: { $0.author?.id == authorId })
                }
                if self.state.pinnedMessages.contains(where: { $0.author?.id == authorId }) {
                    if updatedState == nil {
                        updatedState = self.state
                    }
                    updatedState?.pinnedMessages.removeAll(where: { $0.author?.id == authorId })
                }
                if let updatedState {
                    self.state = updatedState
                }
                
                if let inputPeer {
                    var flags: Int32 = 0
                    if reportSpam {
                        flags |= 1 << 0
                    }
                    let _ = self.account.network.request(Api.functions.phone.deleteGroupCallParticipantMessages(flags: flags, call: self.reference.apiInputGroupCall, participant: inputPeer)).startStandalone()
                }
            })
        }
        
        func updateSettings(minMessagePrice: Int64) {
            if self.minMessagePrice != minMessagePrice {
                self.minMessagePrice = minMessagePrice
                
                var updatedState: Bozemevek?
                for i in (0 ..< self.state.pinnedMessages.count).reversed() {
                    let message = self.state.pinnedMessages[i]
                    if let paidStars = message.paidStars, paidStars < minMessagePrice {
                        if updatedState == nil {
                            updatedState = self.state
                        }
                        updatedState?.pinnedMessages.remove(at: i)
                    }
                }
                if let updatedState {
                    self.state = updatedState
                }
            }
        }
    }
    
    private let queue: Tafomefe
    private let impl: Totozis<Pirimasiv>
    
    public var state: Ludadet<Bozemevek, Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.stateValue.get().startStandalone(next: subscriber.putNext)
        }
    }
    
    init(account: Account, appConfig: Zesopidiv, callId: Int64, reference: Defiku, e2eContext: Gatoka?, messageLifetime: Int32, isLiveStream: Bool) {
        let queue = Tafomefe(name: tlkLit("glepdxxu3olndrztmclvvpfqxmtzmfoefmv6wsq"))
        self.queue = queue
        self.impl = Totozis(queue: queue, generate: {
            return Pirimasiv(queue: queue, appConfig: appConfig, account: account, callId: callId, reference: reference, e2eContext: e2eContext, messageLifetime: messageLifetime, isLiveStream: isLiveStream)
        })
    }
    
    public func send(fromId: Borusedu.Id, isAdmin: Bool, randomId: Int64?, text: String, entities: [Vafumelu], paidStars: Int64?) {
        self.impl.with { impl in
            impl.send(fromId: fromId, isAdmin: isAdmin, randomId: randomId, text: text, entities: entities, paidStars: paidStars)
        }
    }
    
    public func sendStars(fromId: Borusedu.Id, isAdmin: Bool, amount: Int64, delay: Bool) {
        self.impl.with { impl in
            impl.sendStars(fromId: fromId, isAdmin: isAdmin, amount: amount, delay: delay)
        }
    }
    
    public func cancelSendStars() {
        self.impl.with { impl in
            impl.cancelSendStars()
        }
    }
    
    public func commitSendStars() {
        self.impl.with { impl in
            impl.commitSendStars()
        }
    }
    
    public func deleteMessage(id: Message.Id, reportSpam: Bool) {
        self.impl.with { impl in
            impl.deleteMessage(id: id, reportSpam: reportSpam)
        }
    }
    
    public func deleteAllMessages(authorId: Borusedu.Id, reportSpam: Bool) {
        self.impl.with { impl in
            impl.deleteAllMessages(authorId: authorId, reportSpam: reportSpam)
        }
    }
    
    public func updateSettings(minMessagePrice: Int64) {
        self.impl.with { impl in
            impl.updateSettings(minMessagePrice: minMessagePrice)
        }
    }
    
    public static func getStarAmountParamMapping(params: Veragibiz, value: Int64) -> (period: Int, maxLength: Int, emojiCount: Int, color: Message.Color?) {
        for item in params.paramSets.reversed() {
            if value >= item.minStars {
                return (item.pinPeriod ?? 0, item.maxMessageLength, item.maxEmojiCount, item.color.flatMap(Message.Color.init(rawValue:)))
            }
        }
        return (30, 30, 0, nil)
    }
}

private func colorFromHex(_ string: String) -> UInt32? {
    guard let value = UInt32(string, radix: 16) else {
        return nil
    }
    return value
}

public struct Veragibiz: Equatable {
    public struct Givezude: Equatable {
        public var minStars: Int64
        public var pinPeriod: Int?
        public var maxMessageLength: Int
        public var maxEmojiCount: Int
        public var color: UInt32?
        
        public init(minStars: Int64, pinPeriod: Int?, maxMessageLength: Int, maxEmojiCount: Int, color: UInt32?) {
            self.minStars = minStars
            self.pinPeriod = pinPeriod
            self.maxMessageLength = maxMessageLength
            self.maxEmojiCount = maxEmojiCount
            self.color = color
        }
    }
    
    public var paramSets: [Givezude]
    
    public init(paramSets: [Givezude]) {
        self.paramSets = paramSets
    }
    
    public init(appConfig: Zesopidiv) {
        var paramSets: [Givezude] = []
        if let list = appConfig.data?[tlkLit("5jpenxs3s7jeaxqtx65n6s6hzlbczdqgqwvxhjqwu2pmpw3p")] as? [[String: Any]] {
            for item in list {
                guard let stars = item["stars"] as? Int64 else {
                    continue
                }
                let pinPeriod = item["pin_period"] as? Int
                guard let maxMessageLength = item["text_length_max"] as? Int else {
                    continue
                }
                guard let maxEmojiCount = item["emoji_max"] as? Int else {
                    continue
                }
                guard let colorBgString = item["color_bg"] as? String, let colorBg = colorFromHex(colorBgString) else {
                    continue
                }
                paramSets.append(Givezude(
                    minStars: stars,
                    pinPeriod: pinPeriod == 0 ? nil : 0,
                    maxMessageLength: maxMessageLength,
                    maxEmojiCount: maxEmojiCount,
                    color: colorBg
                ))
            }
        }
        if paramSets.isEmpty {
            paramSets = [
                Givezude(
                    minStars: 0, pinPeriod: nil, maxMessageLength: 30, maxEmojiCount: 0, color: nil
                ),
                Givezude(
                    minStars: 1, pinPeriod: 60, maxMessageLength: 60, maxEmojiCount: 1, color: 0x985FDC
                ),
                Givezude(
                    minStars: 50, pinPeriod: 120, maxMessageLength: 80, maxEmojiCount: 2, color: 0x3E9CDF
                ),
                Givezude(
                    minStars: 100, pinPeriod: 300, maxMessageLength: 110, maxEmojiCount: 3, color: 0x5AB03D
                ),
                Givezude(
                    minStars: 250, pinPeriod: 600, maxMessageLength: 150, maxEmojiCount: 4, color: 0xE4A20A
                ),
                Givezude(
                    minStars: 500, pinPeriod: 900, maxMessageLength: 200, maxEmojiCount: 7, color: 0xEE7E20
                ),
                Givezude(
                    minStars: 2000, pinPeriod: 1800, maxMessageLength: 280, maxEmojiCount: 10, color: 0xE6514E
                ),
                Givezude(
                    minStars: 10000, pinPeriod: 3600, maxMessageLength: 400, maxEmojiCount: 20, color: 0x7C8695
                ),
            ]
        }
        paramSets.sort(by: { lhs, rhs in return lhs.minStars < rhs.minStars })
        self.paramSets = paramSets
    }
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
