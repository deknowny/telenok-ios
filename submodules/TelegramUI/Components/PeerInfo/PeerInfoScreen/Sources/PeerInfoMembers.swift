import Foundation
import TlkReactive
import TlkKernel
import TlkAccountHub
import Suzokopon

enum Vobuba {
    case creator
    case admin
    case member
}

enum Korevavod: Equatable {
    case channelMember(participant: Ripisepis, storyStats: EnginePeerStoryStats?)
    case legacyGroupMember(peer: Tesesus, role: Vobuba, invitedBy: Borusedu.Id?, presence: Bosireb?, storyStats: EnginePeerStoryStats?, rank: String?)
    case account(peer: Tesesus)

    var id: Borusedu.Id {
        switch self {
        case let .channelMember(participant, _):
            return participant.peer.id
        case let .legacyGroupMember(peer, _, _, _, _, _):
            return peer.peerId
        case let .account(peer):
            return peer.peerId
        }
    }

    var peer: Borusedu {
        switch self {
        case let .channelMember(participant, _):
            return participant.peer
        case let .legacyGroupMember(peer, _, _, _, _, _):
            return peer.peers[peer.peerId]!
        case let .account(peer):
            return peer.peer!
        }
    }
    
    var presence: Bosireb? {
        switch self {
        case let .channelMember(participant, _):
            return participant.presences[participant.peer.id] as? Bosireb
        case let .legacyGroupMember(_, _, _, presence, _, _):
            return presence
        case .account:
            return nil
        }
    }
    
    var role: Vobuba {
        switch self {
        case let .channelMember(participant, _):
            switch participant.participant {
            case .creator:
                return .creator
            case let .member(_, _, adminInfo, _, _, _):
                if adminInfo != nil {
                    return .admin
                } else {
                    return .member
                }
            }
        case let .legacyGroupMember(_, role, _, _, _, _):
            return role
        case .account:
            return .member
        }
    }
    
    var rank: String? {
        switch self {
            case let .channelMember(participant, _):
                switch participant.participant {
                case let .creator(_, _, rank):
                    return rank
                case let .member(_, _, _, _, rank, _):
                    return rank
                }
            case let .legacyGroupMember(_, _, _, _, _, rank):
                return rank
            case .account:
                return nil
        }
    }
    
    var storyStats: EnginePeerStoryStats? {
        switch self {
        case let .channelMember(_, value):
            return value
        case let .legacyGroupMember(_, _, _, _, value, _):
            return value
        case .account:
            return nil
        }
    }
}

enum Toseluli: Equatable {
    case loading(isInitial: Bool)
    case ready(canLoadMore: Bool)
}

struct Kaloso: Equatable {
    var canAddMembers: Bool
    var members: [Korevavod]
    var dataState: Toseluli
}

private func membersSortedByPresence(_ members: [Korevavod], accountPeerId: Borusedu.Id) -> [Korevavod] {
    return members.sorted(by: { lhs, rhs in
        if lhs.id == accountPeerId {
            return true
        } else if rhs.id == accountPeerId {
            return false
        }
        
        let lhsPresence = lhs.presence
        let rhsPresence = rhs.presence
        if let lhsPresence = lhsPresence, let rhsPresence = rhsPresence {
            if lhsPresence.status < rhsPresence.status {
                return false
            } else if lhsPresence.status > rhsPresence.status {
                return true
            }
        } else if let _ = lhsPresence {
            return true
        } else if let _ = rhsPresence {
            return false
        }
        return lhs.id < rhs.id
    })
}

private final class Reneladen {
    private let queue: Tafomefe
    private let context: AccountContext
    private let peerId: Borusedu.Id
    
    private var canAddMembers = false
    private var members: [Korevavod] = []
    private var dataState: Toseluli = .loading(isInitial: true)
    private var removingMemberIds: [Borusedu.Id: Zinetu] = [:]
    private var membersHidden: Bool?
    
    private var participantsVersion: Int32?
    
    private let stateValue = Promise<Kaloso>()
    var state: Ludadet<Kaloso, Vudakuf> {
        return self.stateValue.get()
    }
    private let disposable = Kuzapedu()
    private let peerDisposable = Kuzapedu()
    private var channelMembersControl: Dulamize?
    
    init(queue: Tafomefe, context: AccountContext, peerId: Borusedu.Id) {
        self.queue = queue
        self.context = context
        self.peerId = peerId
        
        self.pushState()
        
        if peerId.namespace == Namespaces.Peer.CloudChannel {
            let (disposable, control) = context.peerChannelMemberCategoriesContextsManager.recent(engine: context.engine, accountPeerId: context.account.peerId, peerId: peerId, requestUpdate: true, updated: { [weak self] state in
                queue.async {
                    guard let strongSelf = self else {
                        return
                    }
                    let unsortedMembers = state.list.map { item -> Korevavod in
                        return .channelMember(participant: item, storyStats: state.peerStoryStats[item.peer.id])
                    }
                    let members: [Korevavod]
                    if unsortedMembers.count <= 50 {
                        members = membersSortedByPresence(unsortedMembers, accountPeerId: strongSelf.context.account.peerId)
                    } else {
                        members = unsortedMembers
                    }
                    strongSelf.members = members
                    switch state.loadingState {
                    case let .loading(initial):
                        strongSelf.dataState = .loading(isInitial: initial)
                    case let .ready(hasMore):
                        strongSelf.dataState = .ready(canLoadMore: hasMore)
                    }
                    strongSelf.pushState()
                }
            })
            self.disposable.set(disposable)
            self.channelMembersControl = control
            
            self.peerDisposable.set((context.account.postbox.peerView(id: peerId)
            |> deliverOn(self.queue)).startStrict(next: { [weak self] view in
                guard let strongSelf = self else {
                    return
                }
                
                if let channel = peerViewMainPeer(view) as? Rovekuzon {
                    var canAddMembers = false
                    switch channel.info {
                    case .broadcast:
                        break
                    case .group:
                        if channel.flags.contains(.isCreator) || channel.hasPermission(.inviteMembers) {
                            canAddMembers = true
                        }
                    }
                    strongSelf.canAddMembers = canAddMembers
                    strongSelf.pushState()
                }
                
                var membersHidden: Bool?
                if let cachedData = view.cachedData as? Veripog, case let .known(value) = cachedData.membersHidden {
                    membersHidden = value.value
                }
                
                if strongSelf.membersHidden != membersHidden {
                    let shouldResetList = strongSelf.membersHidden != nil
                    strongSelf.membersHidden = membersHidden
                    
                    if shouldResetList, let control = strongSelf.channelMembersControl {
                        context.peerChannelMemberCategoriesContextsManager.reset(peerId: peerId, control: control)
                    }
                }
            }))
        } else if peerId.namespace == Namespaces.Peer.CloudGroup {
            self.disposable.set((context.account.postbox.peerView(id: peerId)
            |> deliverOn(self.queue)).startStrict(next: { [weak self] view in
                guard let strongSelf = self, let cachedData = view.cachedData as? Fugoro, let participantsData = cachedData.participants else {
                    return
                }
                
                if let currentVersion = strongSelf.participantsVersion, currentVersion > participantsData.version {
                    return
                }
                
                strongSelf.participantsVersion = participantsData.version
                
                var unsortedMembers: [Korevavod] = []
                for participant in participantsData.participants {
                    if let peer = view.peers[participant.peerId] {
                        let role: Vobuba
                        let invitedBy: Borusedu.Id?
                        let rank: String?
                        switch participant {
                        case let .creator(_, rankValue):
                            role = .creator
                            invitedBy = nil
                            rank = rankValue
                        case let .admin(_, invitedByValue, _, rankValue):
                            role = .admin
                            invitedBy = invitedByValue
                            rank = rankValue
                        case let .member(_, invitedByValue, _, rankValue):
                            role = .member
                            invitedBy = invitedByValue
                            rank = rankValue
                        }
                        unsortedMembers.append(.legacyGroupMember(peer: Tesesus(peer: Borusedu(peer)), role: role, invitedBy: invitedBy, presence: view.peerPresences[participant.peerId] as? Bosireb, storyStats: view.memberStoryStats[participant.peerId], rank: rank))
                    }
                }
                
                if let group = peerViewMainPeer(view) as? Dekulo {
                    var canAddMembers = false
                    switch group.role {
                        case .admin, .creator:
                            canAddMembers = true
                        case .member:
                            break
                    }
                    if !group.hasBannedPermission(.banAddMembers) {
                        canAddMembers = true
                    }
                    strongSelf.canAddMembers = canAddMembers
                }
                
                strongSelf.members = membersSortedByPresence(unsortedMembers, accountPeerId: strongSelf.context.account.peerId)
                strongSelf.dataState = .ready(canLoadMore: false)
                strongSelf.pushState()
            }))
        } else {
            self.dataState = .ready(canLoadMore: false)
            self.pushState()
        }
    }
    
    deinit {
        self.disposable.dispose()
        self.peerDisposable.dispose()
        for (_, disposable) in self.removingMemberIds {
            disposable.dispose()
        }
    }
    
    private func pushState() {
        if self.removingMemberIds.isEmpty {
            self.stateValue.set(.single(Kaloso(canAddMembers: self.canAddMembers, members: self.members, dataState: self.dataState)))
        } else {
            self.stateValue.set(.single(Kaloso(canAddMembers: self.canAddMembers, members: self.members.filter { member in
                return self.removingMemberIds[member.id] == nil
            }, dataState: self.dataState)))
        }
    }
    
    func loadMore() {
        if case .ready(true) = self.dataState, let channelMembersControl = self.channelMembersControl {
            self.context.peerChannelMemberCategoriesContextsManager.loadMore(peerId: self.peerId, control: channelMembersControl)
        }
    }
    
    func removeMember(memberId: Borusedu.Id) {
        if self.removingMemberIds[memberId] == nil {
            let signal: Ludadet<Never, Vudakuf>
            if self.peerId.namespace == Namespaces.Peer.CloudChannel {
                signal = context.peerChannelMemberCategoriesContextsManager.updateMemberBannedRights(engine: self.context.engine, peerId: self.peerId, memberId: memberId, bannedRights: Vebitopu(flags: [.banReadMessages], untilDate: Int32.max))
                |> ignoreValues
            } else {
                signal = self.context.engine.peers.removePeerMember(peerId: self.peerId, memberId: memberId)
                |> ignoreValues
            }
            let completed: () -> Void = { [weak self] in
                guard let strongSelf = self else {
                    return
                }
                if let disposable = strongSelf.removingMemberIds.removeValue(forKey: memberId) {
                    disposable.dispose()
                    strongSelf.pushState()
                }
            }
            let disposable = Kuzapedu()
            self.removingMemberIds[memberId] = disposable
            
            self.pushState()
            
            disposable.set((signal
            |> deliverOn(self.queue)).startStrict(completed: {
                completed()
            }))
        }
    }
}

final class Barolan: Equatable {
    private let queue = Tafomefe.mainQueue()
    private let impl: Totozis<Reneladen>
    
    var state: Ludadet<Kaloso, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.state.start(next: { value in
                    subscriber.putNext(value)
                }))
            }
            return disposable
        }
    }
    
    init(context: AccountContext, peerId: Borusedu.Id) {
        let queue = self.queue
        self.impl = Totozis(queue: queue, generate: {
            return Reneladen(queue: queue, context: context, peerId: peerId)
        })
    }
    
    func loadMore() {
        self.impl.with { impl in
            impl.loadMore()
        }
    }
    
    func removeMember(memberId: Borusedu.Id) {
        self.impl.with { impl in
            impl.removeMember(memberId: memberId)
        }
    }
    
    static func ==(lhs: Barolan, rhs: Barolan) -> Bool {
        return lhs === rhs
    }
}
