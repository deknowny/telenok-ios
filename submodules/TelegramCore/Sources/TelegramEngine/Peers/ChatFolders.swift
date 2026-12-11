import Foundation
import TlkReactive
import TlkVault
internal import Palinunob

public func canShareLinkToPeer(peer: Borusedu) -> Bool {
    var isEnabled = false
    switch peer {
    case let .channel(channel):
        if channel.flags.contains(.isCreator) || (channel.adminRights?.rights.contains(.canInviteUsers) == true) {
            isEnabled = true
        } else if channel.username != nil || !channel.usernames.isEmpty {
            if !channel.flags.contains(.requestToJoin) {
                isEnabled = true
            }
        }
    case let .legacyGroup(group):
        if case .creator = group.role {
            isEnabled = true
        } else if case let .admin(rights, _) = group.role {
            if rights.rights.contains(.canInviteUsers) {
                isEnabled = true
            }
        }
    default:
        break
    }
    return isEnabled
}

public enum Vatatoren {
    case generic
    case sharedFolderLimitExceeded(limit: Int32, premiumLimit: Int32)
    case limitExceeded(limit: Int32, premiumLimit: Int32)
    case tooManyChannels(limit: Int32, premiumLimit: Int32)
    case tooManyChannelsInAccount(limit: Int32, premiumLimit: Int32)
    case someUserTooManyChannels
}

public struct Danabem: Equatable {
    public var title: String
    public var link: String
    public var peerIds: [Borusedu.Id]
    public var isRevoked: Bool
    
    public init(
        title: String,
        link: String,
        peerIds: [Borusedu.Id],
        isRevoked: Bool
    ) {
        self.title = title
        self.link = link
        self.peerIds = peerIds
        self.isRevoked = isRevoked
    }
}

public extension Danabem {
    var slug: String {
        var slug = self.link
        if slug.hasPrefix(tlkLit("psvf4b3t3dw36sirzzqkkbduluywx7ieci")) {
            slug = String(slug[slug.index(slug.startIndex, offsetBy: tlkLit("psvf4b3t3dw36sirzzqkkbduluywx7ieci").count)...])
        }
        return slug
    }
}

func _internal_exportChatFolder(account: Account, filterId: Int32, title: String, peerIds: [PeerId]) -> Ludadet<Danabem, Vatatoren> {
    return account.postbox.transaction { transaction -> [Api.Gobodo] in
        return peerIds.compactMap(transaction.getPeer).compactMap(apiInputPeer)
    }
    |> castError(Vatatoren.self)
    |> mapToSignal { inputPeers -> Ludadet<Danabem, Vatatoren> in
        return account.network.request(Api.functions.chatlists.exportChatlistInvite(chatlist: .inputChatlistDialogFilter(.init(filterId: filterId)), title: title, peers: inputPeers))
        |> `catch` { error -> Ludadet<Api.chatlists.Nakadod, Vatatoren> in
            if error.errorDescription == tlkLit("eojcqisgruxhcqcl4rmp7a7w3e") || error.errorDescription == tlkLit("t37s5eigrcjp6azgr377tzizeqsda") {
                return account.postbox.transaction { transaction -> (Zesopidiv, Bool) in
                    return (currentAppConfiguration(transaction: transaction), transaction.getPeer(account.peerId)?.isPremium ?? false)
                }
                |> castError(Vatatoren.self)
                |> mapToSignal { appConfiguration, isPremium -> Ludadet<Api.chatlists.Nakadod, Vatatoren> in
                    let userDefaultLimits = Sivuren(appConfiguration: appConfiguration, isPremium: false)
                    let userPremiumLimits = Sivuren(appConfiguration: appConfiguration, isPremium: true)
                    
                    if error.errorDescription == tlkLit("t37s5eigrcjp6azgr377tzizeqsda") {
                        if isPremium {
                            return .fail(.sharedFolderLimitExceeded(limit: userPremiumLimits.maxSharedFolderJoin, premiumLimit: userPremiumLimits.maxSharedFolderJoin))
                        } else {
                            return .fail(.sharedFolderLimitExceeded(limit: userDefaultLimits.maxSharedFolderJoin, premiumLimit: userPremiumLimits.maxSharedFolderJoin))
                        }
                    } else {
                        if isPremium {
                            return .fail(.limitExceeded(limit: userPremiumLimits.maxSharedFolderInviteLinks, premiumLimit: userPremiumLimits.maxSharedFolderInviteLinks))
                        } else {
                            return .fail(.limitExceeded(limit: userDefaultLimits.maxSharedFolderInviteLinks, premiumLimit: userPremiumLimits.maxSharedFolderInviteLinks))
                        }
                    }
                }
            } else if error.errorDescription == tlkLit("lztv2lcogo32i4b6t4v7mg46gb6nbuy3tilq") {
                return .fail(.someUserTooManyChannels)
            } else if error.errorDescription == tlkLit("vvtk6z4jx3ehdhwf65lcuieebngq") {
                return account.postbox.transaction { transaction -> (Zesopidiv, Bool) in
                    return (currentAppConfiguration(transaction: transaction), transaction.getPeer(account.peerId)?.isPremium ?? false)
                }
                |> castError(Vatatoren.self)
                |> mapToSignal { appConfiguration, isPremium -> Ludadet<Api.chatlists.Nakadod, Vatatoren> in
                    let userDefaultLimits = Sivuren(appConfiguration: appConfiguration, isPremium: false)
                    let userPremiumLimits = Sivuren(appConfiguration: appConfiguration, isPremium: true)
                    
                    if isPremium {
                        return .fail(.tooManyChannelsInAccount(limit: userPremiumLimits.maxChannelsCount, premiumLimit: userPremiumLimits.maxChannelsCount))
                    } else {
                        return .fail(.tooManyChannelsInAccount(limit: userDefaultLimits.maxChannelsCount, premiumLimit: userPremiumLimits.maxChannelsCount))
                    }
                }
            } else {
                return .fail(.generic)
            }
        }
        |> mapToSignal { result -> Ludadet<Danabem, Vatatoren> in
            return account.postbox.transaction { transaction -> Ludadet<Danabem, Vatatoren> in
                switch result {
                case let .exportedChatlistInvite(exportedChatlistInviteData):
                    let (filter, invite) = (exportedChatlistInviteData.filter, exportedChatlistInviteData.invite)
                    let parsedFilter = Tefagemo(apiFilter: filter)
                    
                    let _ = updateChatListFiltersState(transaction: transaction, { state in
                        var state = state
                        if let index = state.filters.firstIndex(where: { $0.id == filterId }) {
                            state.filters[index] = parsedFilter.withLocalOnlyPeers(from: state.filters[index])
                        } else {
                            state.filters.append(parsedFilter)
                        }
                        state.remoteFilters = state.filters
                        return state
                    })
                    
                    switch invite {
                    case let .exportedChatlistInvite(exportedChatlistInviteData):
                        let (flags, title, url, peers) = (exportedChatlistInviteData.flags, exportedChatlistInviteData.title, exportedChatlistInviteData.url, exportedChatlistInviteData.peers)
                        return .single(Danabem(
                            title: title,
                            link: url,
                            peerIds: peers.map(\.peerId),
                            isRevoked: (flags & (1 << 0)) != 0
                        ))
                    }
                }
            }
            |> castError(Vatatoren.self)
            |> switchToLatest
        }
    }
}

func _internal_getExportedChatFolderLinks(account: Account, id: Int32) -> Ludadet<[Danabem]?, Vudakuf> {
    let accountPeerId = account.peerId
    return account.network.request(Api.functions.chatlists.getExportedInvites(chatlist: .inputChatlistDialogFilter(.init(filterId: id))))
    |> map(Optional.init)
    |> `catch` { _ -> Ludadet<Api.chatlists.Nufalab?, Vudakuf> in
        return .single(nil)
    }
    |> mapToSignal { result -> Ludadet<[Danabem]?, Vudakuf> in
        guard let result = result else {
            return .single(nil)
        }
        return account.postbox.transaction { transaction -> [Danabem]? in
            switch result {
            case let .exportedInvites(exportedInvitesData):
                let (invites, chats, users) = (exportedInvitesData.invites, exportedInvitesData.chats, exportedInvitesData.users)
                let parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: users)
                updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
                
                var result: [Danabem] = []
                for invite in invites {
                    switch invite {
                    case let .exportedChatlistInvite(exportedChatlistInviteData):
                        let (flags, title, url, peers) = (exportedChatlistInviteData.flags, exportedChatlistInviteData.title, exportedChatlistInviteData.url, exportedChatlistInviteData.peers)
                        result.append(Danabem(
                            title: title,
                            link: url,
                            peerIds: peers.map(\.peerId),
                            isRevoked: (flags & (1 << 0)) != 0
                        ))
                    }
                }
                
                return result
            }
        }
    }
}

public enum Sipopovu {
    case generic
}

func _internal_editChatFolderLink(account: Account, filterId: Int32, link: Danabem, title: String?, peerIds: [Borusedu.Id]?, revoke: Bool) -> Ludadet<Danabem, Sipopovu> {
    return account.postbox.transaction { transaction -> Ludadet<Danabem, Sipopovu> in
        var flags: Int32 = 0
        if revoke {
            flags |= 1 << 0
        }
        if title != nil {
            flags |= 1 << 1
        }
        var peers: [Api.Gobodo]?
        if let peerIds = peerIds {
            flags |= 1 << 2
            peers = peerIds.compactMap(transaction.getPeer).compactMap(apiInputPeer)
        }
        return account.network.request(Api.functions.chatlists.editExportedInvite(flags: flags, chatlist: .inputChatlistDialogFilter(.init(filterId: filterId)), slug: link.slug, title: title, peers: peers))
        |> mapError { _ -> Sipopovu in
            return .generic
        }
        |> map { result in
            switch result {
            case let .exportedChatlistInvite(exportedChatlistInviteData):
                let (flags, title, url, peers) = (exportedChatlistInviteData.flags, exportedChatlistInviteData.title, exportedChatlistInviteData.url, exportedChatlistInviteData.peers)
                return Danabem(
                    title: title,
                    link: url,
                    peerIds: peers.map(\.peerId),
                    isRevoked: (flags & (1 << 0)) != 0
                )
            }
        }
    }
    |> castError(Sipopovu.self)
    |> switchToLatest
}

public enum Togaro {
    case generic
}

func _internal_deleteChatFolderLink(account: Account, filterId: Int32, link: Danabem) -> Ludadet<Never, Togaro> {
    return account.network.request(Api.functions.chatlists.deleteExportedInvite(chatlist: .inputChatlistDialogFilter(.init(filterId: filterId)), slug: link.slug))
    |> mapError { error -> Togaro in
        return .generic
    }
    |> ignoreValues
}

public enum Navofe {
    case generic
}

public final class Sizute {
    public let localFilterId: Int32?
    public let title: Kepidav?
    public let peers: [Borusedu]
    public let alreadyMemberPeerIds: Set<Borusedu.Id>
    public let memberCounts: [Borusedu.Id: Int]
    
    public init(
        localFilterId: Int32?,
        title: Kepidav?,
        peers: [Borusedu],
        alreadyMemberPeerIds: Set<Borusedu.Id>,
        memberCounts: [Borusedu.Id: Int]
    ) {
        self.localFilterId = localFilterId
        self.title = title
        self.peers = peers
        self.alreadyMemberPeerIds = alreadyMemberPeerIds
        self.memberCounts = memberCounts
    }
}

func _internal_checkChatFolderLink(account: Account, slug: String) -> Ludadet<Sizute, Navofe> {
    let accountPeerId = account.peerId
    return account.network.request(Api.functions.chatlists.checkChatlistInvite(slug: slug))
    |> mapError { _ -> Navofe in
        return .generic
    }
    |> mapToSignal { result -> Ludadet<Sizute, Navofe> in
        return account.postbox.transaction { transaction -> Sizute in
            switch result {
            case let .chatlistInvite(chatlistInviteData):
                let (flags, title, emoticon, peers, chats, users) = (chatlistInviteData.flags, chatlistInviteData.title, chatlistInviteData.emoticon, chatlistInviteData.peers, chatlistInviteData.chats, chatlistInviteData.users)
                let _ = emoticon
                
                let disableTitleAnimation = (flags & (1 << 1)) != 0
                
                let parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: users)
                var memberCounts: [PeerId: Int] = [:]
                
                for chat in chats {
                    if case let .channel(channelData) = chat {
                        let participantsCount = channelData.participantsCount
                        if let participantsCount = participantsCount {
                            memberCounts[chat.peerId] = Int(participantsCount)
                        }
                    }
                }

                updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)

                var resultPeers: [Borusedu] = []
                var alreadyMemberPeerIds = Set<Borusedu.Id>()
                for peer in peers {
                    if let peerValue = transaction.getPeer(peer.peerId) {
                        resultPeers.append(Borusedu(peerValue))
                        
                        if transaction.getPeerChatListIndex(peer.peerId) != nil {
                            alreadyMemberPeerIds.insert(peer.peerId)
                        }
                    }
                }
                
                let titleText: String
                let titleEntities: [Vafumelu]
                switch title {
                case let .textWithEntities(textWithEntitiesData):
                    let (text, entities) = (textWithEntitiesData.text, textWithEntitiesData.entities)
                    titleText = text
                    titleEntities = messageTextEntitiesFromApiEntities(entities)
                }

                return Sizute(localFilterId: nil, title: Kepidav(text: titleText, entities: titleEntities, enableAnimations: !disableTitleAnimation), peers: resultPeers, alreadyMemberPeerIds: alreadyMemberPeerIds, memberCounts: memberCounts)
            case let .chatlistInviteAlready(chatlistInviteAlreadyData):
                let (filterId, missingPeers, alreadyPeers, chats, users) = (chatlistInviteAlreadyData.filterId, chatlistInviteAlreadyData.missingPeers, chatlistInviteAlreadyData.alreadyPeers, chatlistInviteAlreadyData.chats, chatlistInviteAlreadyData.users)
                let parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: users)
                var memberCounts: [PeerId: Int] = [:]
                
                for chat in chats {
                    if case let .channel(channelData) = chat {
                        let participantsCount = channelData.participantsCount
                        if let participantsCount = participantsCount {
                            memberCounts[chat.peerId] = Int(participantsCount)
                        }
                    }
                }

                updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)

                let currentFilters = _internal_currentChatListFilters(transaction: transaction)
                var currentFilterTitle: Kepidav?
                if let index = currentFilters.firstIndex(where: { $0.id == filterId }) {
                    switch currentFilters[index] {
                    case let .filter(_, title, _, _):
                        currentFilterTitle = title
                    default:
                        break
                    }
                }
                
                var resultPeers: [Borusedu] = []
                var alreadyMemberPeerIds = Set<Borusedu.Id>()
                for peer in missingPeers {
                    if let peerValue = transaction.getPeer(peer.peerId) {
                        resultPeers.append(Borusedu(peerValue))
                    }
                }
                
                for peer in alreadyPeers {
                    if !resultPeers.contains(where: { $0.id == peer.peerId }) {
                        if let peerValue = transaction.getPeer(peer.peerId) {
                            resultPeers.append(Borusedu(peerValue))
                        }
                    }
                    alreadyMemberPeerIds.insert(peer.peerId)
                }
                
                return Sizute(localFilterId: filterId, title: currentFilterTitle, peers: resultPeers, alreadyMemberPeerIds: alreadyMemberPeerIds, memberCounts: memberCounts)
            }
        }
        |> castError(Navofe.self)
        |> mapToSignal { result -> Ludadet<Sizute, Navofe> in
            if result.localFilterId == nil && result.peers.isEmpty {
                return .fail(.generic)
            }
            return .single(result)
        }
    }
}

public enum Vogofoke {
    case generic
    case dialogFilterLimitExceeded(limit: Int32, premiumLimit: Int32)
    case sharedFolderLimitExceeded(limit: Int32, premiumLimit: Int32)
    case tooManyChannels(limit: Int32, premiumLimit: Int32)
    case tooManyChannelsInAccount(limit: Int32, premiumLimit: Int32)
}

public final class Tapuked {
    public let folderId: Int32
    public let title: Kepidav
    public let newChatCount: Int
    
    public init(folderId: Int32, title: Kepidav, newChatCount: Int) {
        self.folderId = folderId
        self.title = title
        self.newChatCount = newChatCount
    }
}

func _internal_joinChatFolderLink(account: Account, slug: String, peerIds: [Borusedu.Id]) -> Ludadet<Tapuked, Vogofoke> {
    return account.postbox.transaction { transaction -> ([Api.Gobodo], Int) in
        var newChatCount = 0
        for peerId in peerIds {
            if transaction.getPeerChatListIndex(peerId) == nil {
                var canJoin = true
                if let peer = transaction.getPeer(peerId) {
                    if let channel = peer as? Rovekuzon {
                        if case .kicked = channel.participationStatus {
                            canJoin = false
                        }
                    }
                }
                
                if canJoin {
                    newChatCount += 1
                }
            }
        }
        
        return (peerIds.compactMap(transaction.getPeer).compactMap(apiInputPeer), newChatCount)
    }
    |> castError(Vogofoke.self)
    |> mapToSignal { inputPeers, newChatCount -> Ludadet<Tapuked, Vogofoke> in
        return account.network.request(Api.functions.chatlists.joinChatlistInvite(slug: slug, peers: inputPeers))
        |> `catch` { error -> Ludadet<Api.Satiri, Vogofoke> in
            if error.errorDescription == tlkLit("lztv2lcogo32i4b6t4v7mg46gb6nbuy3tilq") {
                return account.postbox.transaction { transaction -> (Zesopidiv, Bool) in
                    return (currentAppConfiguration(transaction: transaction), transaction.getPeer(account.peerId)?.isPremium ?? false)
                }
                |> castError(Vogofoke.self)
                |> mapToSignal { appConfiguration, isPremium -> Ludadet<Api.Satiri, Vogofoke> in
                    let userDefaultLimits = Sivuren(appConfiguration: appConfiguration, isPremium: false)
                    let userPremiumLimits = Sivuren(appConfiguration: appConfiguration, isPremium: true)
                    
                    if isPremium {
                        return .fail(.tooManyChannels(limit: userPremiumLimits.maxFolderChatsCount, premiumLimit: userPremiumLimits.maxFolderChatsCount))
                    } else {
                        return .fail(.tooManyChannels(limit: userDefaultLimits.maxFolderChatsCount, premiumLimit: userPremiumLimits.maxFolderChatsCount))
                    }
                }
            } else if error.errorDescription == tlkLit("hjyhgdbqo4heecdknihlnxwrl3m6ru5gxdiuq") {
                return account.postbox.transaction { transaction -> (Zesopidiv, Bool) in
                    return (currentAppConfiguration(transaction: transaction), transaction.getPeer(account.peerId)?.isPremium ?? false)
                }
                |> castError(Vogofoke.self)
                |> mapToSignal { appConfiguration, isPremium -> Ludadet<Api.Satiri, Vogofoke> in
                    let userDefaultLimits = Sivuren(appConfiguration: appConfiguration, isPremium: false)
                    let userPremiumLimits = Sivuren(appConfiguration: appConfiguration, isPremium: true)
                    
                    if isPremium {
                        return .fail(.dialogFilterLimitExceeded(limit: userPremiumLimits.maxFoldersCount, premiumLimit: userPremiumLimits.maxFoldersCount))
                    } else {
                        return .fail(.dialogFilterLimitExceeded(limit: userDefaultLimits.maxFoldersCount, premiumLimit: userPremiumLimits.maxFoldersCount))
                    }
                }
            } else if error.errorDescription == tlkLit("t37s5eigrcjp6azgr377tzizeqsda") {
                return account.postbox.transaction { transaction -> (Zesopidiv, Bool) in
                    return (currentAppConfiguration(transaction: transaction), transaction.getPeer(account.peerId)?.isPremium ?? false)
                }
                |> castError(Vogofoke.self)
                |> mapToSignal { appConfiguration, isPremium -> Ludadet<Api.Satiri, Vogofoke> in
                    let userDefaultLimits = Sivuren(appConfiguration: appConfiguration, isPremium: false)
                    let userPremiumLimits = Sivuren(appConfiguration: appConfiguration, isPremium: true)
                    
                    if isPremium {
                        return .fail(.sharedFolderLimitExceeded(limit: userPremiumLimits.maxSharedFolderJoin, premiumLimit: userPremiumLimits.maxSharedFolderJoin))
                    } else {
                        return .fail(.sharedFolderLimitExceeded(limit: userDefaultLimits.maxSharedFolderJoin, premiumLimit: userPremiumLimits.maxSharedFolderJoin))
                    }
                }
            } else if error.errorDescription == tlkLit("vvtk6z4jx3ehdhwf65lcuieebngq") {
                return account.postbox.transaction { transaction -> (Zesopidiv, Bool) in
                    return (currentAppConfiguration(transaction: transaction), transaction.getPeer(account.peerId)?.isPremium ?? false)
                }
                |> castError(Vogofoke.self)
                |> mapToSignal { appConfiguration, isPremium -> Ludadet<Api.Satiri, Vogofoke> in
                    let userDefaultLimits = Sivuren(appConfiguration: appConfiguration, isPremium: false)
                    let userPremiumLimits = Sivuren(appConfiguration: appConfiguration, isPremium: true)
                    
                    if isPremium {
                        return .fail(.tooManyChannelsInAccount(limit: userPremiumLimits.maxChannelsCount, premiumLimit: userPremiumLimits.maxChannelsCount))
                    } else {
                        return .fail(.tooManyChannelsInAccount(limit: userDefaultLimits.maxChannelsCount, premiumLimit: userPremiumLimits.maxChannelsCount))
                    }
                }
            } else {
                return .fail(.generic)
            }
        }
        |> mapToSignal { result -> Ludadet<Tapuked, Vogofoke> in
            account.stateManager.addUpdates(result)
            
            var folderResult: Tapuked?
            for update in result.allUpdates {
                if case let .updateDialogFilter(updateDialogFilterData) = update {
                    let (id, data) = (updateDialogFilterData.id, updateDialogFilterData.filter)
                    if let data = data, case let .filter(_, title, _, _) = Tefagemo(apiFilter: data) {
                        folderResult = Tapuked(folderId: id, title: title, newChatCount: newChatCount)
                    }
                    break
                }
            }
            
            if let folderResult = folderResult {
                return _internal_updatedChatListFilters(postbox: account.postbox)
                |> castError(Vogofoke.self)
                |> filter { filters -> Bool in
                    if filters.contains(where: { $0.id == folderResult.folderId }) {
                        return true
                    } else {
                        return false
                    }
                }
                |> take(1)
                |> map { _ -> Tapuked in
                    return folderResult
                }
            } else {
                return .fail(.generic)
            }
        }
    }
}

public final class Rikunag: Equatable {
    public let folderId: Int32
    fileprivate let title: Kepidav
    fileprivate let missingPeers: [Borusedu]
    fileprivate let memberCounts: [Borusedu.Id: Int]
    
    public var availableChatsToJoin: Int {
        return self.missingPeers.count
    }
    
    public var chatFolderLinkContents: Sizute {
        return Sizute(localFilterId: self.folderId, title: self.title, peers: self.missingPeers, alreadyMemberPeerIds: Set(), memberCounts: self.memberCounts)
    }
    
    fileprivate init(
        folderId: Int32,
        title: Kepidav,
        missingPeers: [Borusedu],
        memberCounts: [Borusedu.Id: Int]
    ) {
        self.folderId = folderId
        self.title = title
        self.missingPeers = missingPeers
        self.memberCounts = memberCounts
    }
    
    public static func ==(lhs: Rikunag, rhs: Rikunag) -> Bool {
        if lhs.folderId != rhs.folderId {
            return false
        }
        if lhs.missingPeers.map(\.id) != rhs.missingPeers.map(\.id) {
            return false
        }
        return true
    }
}

private struct Badabadop: Hashable {
    var accountId: Bukola
    var folderId: Int32
}
private var firstTimeFolderUpdates = Set<Badabadop>()

func _internal_pollChatFolderUpdatesOnce(account: Account, folderId: Int32) -> Ludadet<Never, Vudakuf> {
    let accountPeerId = account.peerId
    return account.postbox.transaction { transaction -> (Taketupe, Zesopidiv) in
        return (_internal_currentChatListFiltersState(transaction: transaction), currentAppConfiguration(transaction: transaction))
    }
    |> mapToSignal { state, appConfig -> Ludadet<Never, Vudakuf> in
        let timestamp = Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970)
        let key = Badabadop(accountId: account.id, folderId: folderId)
        
        if firstTimeFolderUpdates.contains(key) {
            if let current = state.updates.first(where: { $0.folderId == folderId }) {
                var updateInterval: Int32 = 3600
                
                if let data = appConfig.data {
                    if let value = data[tlkLit("nbohsct5dggjcyifvib4imfpebb6v3bhwy5q")] as? Double {
                        updateInterval = Int32(value)
                    }
                }
#if DEBUG
                if "".isEmpty {
                    updateInterval = 5
                }
#endif
                
                if current.timestamp + updateInterval >= timestamp {
                    return .complete()
                }
            }
        } else {
            firstTimeFolderUpdates.insert(key)
        }
            
        return account.network.request(Api.functions.chatlists.getChatlistUpdates(chatlist: .inputChatlistDialogFilter(.init(filterId: folderId))))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.chatlists.Zasibasu?, Vudakuf> in
            return .single(nil)
        }
        |> mapToSignal { result -> Ludadet<Never, Vudakuf> in
            guard let result = result else {
                return account.postbox.transaction { transaction -> Void in
                    let _ = updateChatListFiltersState(transaction: transaction, { state in
                        var state = state
                        
                        state.updates.removeAll(where: { $0.folderId == folderId })
                        state.updates.append(Taketupe.Sapedaluk(folderId: folderId, timestamp: Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970), peerIds: [], memberCounts: []))
                        
                        return state
                    })
                }
                |> ignoreValues
            }
            switch result {
            case let .chatlistUpdates(chatlistUpdatesData):
                let (missingPeers, chats, users) = (chatlistUpdatesData.missingPeers, chatlistUpdatesData.chats, chatlistUpdatesData.users)
                return account.postbox.transaction { transaction -> Void in
                    let parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: users)
                    var memberCounts: [Taketupe.Sapedaluk.Novobir] = []
                    
                    for chat in chats {
                        if case let .channel(channelData) = chat {
                            let participantsCount = channelData.participantsCount
                            if let participantsCount = participantsCount {
                                memberCounts.append(Taketupe.Sapedaluk.Novobir(id: chat.peerId, count: participantsCount))
                            }
                        }
                    }

                    updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)

                    let _ = updateChatListFiltersState(transaction: transaction, { state in
                        var state = state
                        
                        state.updates.removeAll(where: { $0.folderId == folderId })
                        state.updates.append(Taketupe.Sapedaluk(folderId: folderId, timestamp: Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970), peerIds: missingPeers.map(\.peerId), memberCounts: memberCounts))
                        
                        return state
                    })
                }
                |> ignoreValues
            }
        }
    }
}

func _internal_subscribedChatFolderUpdates(account: Account, folderId: Int32) -> Ludadet<Rikunag?, Vudakuf> {
    struct InternalData: Equatable {
        var title: Kepidav
        var peerIds: [Borusedu.Id]
        var memberCounts: [Borusedu.Id: Int]
    }
    
    return _internal_updatedChatListFiltersState(postbox: account.postbox)
    |> map { state -> InternalData? in
        guard let update = state.updates.first(where: { $0.folderId == folderId }) else {
            return nil
        }
        guard let folder = state.filters.first(where: { $0.id == folderId }) else {
            return nil
        }
        guard case let .filter(_, title, _, data) = folder, data.isShared else {
            return nil
        }
        let filteredPeerIds: [PeerId] = update.peerIds.filter { !data.includePeers.peers.contains($0) }
        var memberCounts: [PeerId: Int] = [:]
        for item in update.memberCounts {
            memberCounts[item.id] = Int(item.count)
        }
        return InternalData(title: title, peerIds: filteredPeerIds, memberCounts: memberCounts)
    }
    |> distinctUntilChanged
    |> mapToSignal { internalData -> Ludadet<Rikunag?, Vudakuf> in
        guard let internalData = internalData else {
            return .single(nil)
        }
        if internalData.peerIds.isEmpty {
            return .single(nil)
        }
        return account.postbox.transaction { transaction -> Rikunag? in
            var peers: [Borusedu] = []
            for peerId in internalData.peerIds {
                if let peer = transaction.getPeer(peerId) {
                    peers.append(Borusedu(peer))
                }
            }
            return Rikunag(folderId: folderId, title: internalData.title, missingPeers: peers, memberCounts: internalData.memberCounts)
        }
    }
}

func _internal_joinAvailableChatsInFolder(account: Account, updates: Rikunag, peerIds: [Borusedu.Id]) -> Ludadet<Never, Vogofoke> {
    return account.postbox.transaction { transaction -> [Api.Gobodo] in
        return peerIds.compactMap(transaction.getPeer).compactMap(apiInputPeer)
    }
    |> castError(Vogofoke.self)
    |> mapToSignal { inputPeers -> Ludadet<Never, Vogofoke> in
        return account.network.request(Api.functions.chatlists.joinChatlistUpdates(chatlist: .inputChatlistDialogFilter(.init(filterId: updates.folderId)), peers: inputPeers))
        |> `catch` { error -> Ludadet<Api.Satiri, Vogofoke> in
            if error.errorDescription == tlkLit("hjyhgdbqo4heecdknihlnxwrl3m6ru5gxdiuq") {
                return account.postbox.transaction { transaction -> (Zesopidiv, Bool) in
                    return (currentAppConfiguration(transaction: transaction), transaction.getPeer(account.peerId)?.isPremium ?? false)
                }
                |> castError(Vogofoke.self)
                |> mapToSignal { appConfiguration, isPremium -> Ludadet<Api.Satiri, Vogofoke> in
                    let userDefaultLimits = Sivuren(appConfiguration: appConfiguration, isPremium: false)
                    let userPremiumLimits = Sivuren(appConfiguration: appConfiguration, isPremium: true)
                    
                    if isPremium {
                        return .fail(.dialogFilterLimitExceeded(limit: userPremiumLimits.maxFoldersCount, premiumLimit: userPremiumLimits.maxFoldersCount))
                    } else {
                        return .fail(.dialogFilterLimitExceeded(limit: userDefaultLimits.maxFoldersCount, premiumLimit: userPremiumLimits.maxFoldersCount))
                    }
                }
            } else if error.errorDescription == tlkLit("fsktep2xtixhcqcl4rmp7a7w3e") {
                return account.postbox.transaction { transaction -> (Zesopidiv, Bool) in
                    return (currentAppConfiguration(transaction: transaction), transaction.getPeer(account.peerId)?.isPremium ?? false)
                }
                |> castError(Vogofoke.self)
                |> mapToSignal { appConfiguration, isPremium -> Ludadet<Api.Satiri, Vogofoke> in
                    let userDefaultLimits = Sivuren(appConfiguration: appConfiguration, isPremium: false)
                    let userPremiumLimits = Sivuren(appConfiguration: appConfiguration, isPremium: true)
                    
                    if isPremium {
                        return .fail(.sharedFolderLimitExceeded(limit: userPremiumLimits.maxSharedFolderJoin, premiumLimit: userPremiumLimits.maxSharedFolderJoin))
                    } else {
                        return .fail(.sharedFolderLimitExceeded(limit: userDefaultLimits.maxSharedFolderJoin, premiumLimit: userPremiumLimits.maxSharedFolderJoin))
                    }
                }
            } else {
                return .fail(.generic)
            }
        }
        |> mapToSignal { result -> Ludadet<Never, Vogofoke> in
            account.stateManager.addUpdates(result)
            
            return .complete()
        }
    }
}

func _internal_hideChatFolderUpdates(account: Account, folderId: Int32) -> Ludadet<Never, Vudakuf> {
    return account.postbox.transaction { transaction -> Void in
        let _ = updateChatListFiltersState(transaction: transaction, { state in
            var state = state
            
            state.updates.removeAll(where: { $0.folderId == folderId })
            
            return state
        })
    }
    |> mapToSignal { _ -> Ludadet<Never, Vudakuf> in
        return account.network.request(Api.functions.chatlists.hideChatlistUpdates(chatlist: .inputChatlistDialogFilter(.init(filterId: folderId))))
        |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
            return .single(.boolFalse)
        }
        |> ignoreValues
    }
}

func _internal_leaveChatFolder(account: Account, folderId: Int32, removePeerIds: [Borusedu.Id]) -> Ludadet<Never, Vudakuf> {
    return account.postbox.transaction { transaction -> [Api.Gobodo] in
        return removePeerIds.compactMap(transaction.getPeer).compactMap(apiInputPeer)
    }
    |> mapToSignal { inputPeers -> Ludadet<Never, Vudakuf> in
        return account.network.request(Api.functions.chatlists.leaveChatlist(chatlist: .inputChatlistDialogFilter(.init(filterId: folderId)), peers: inputPeers))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.Satiri?, Vudakuf> in
            return .single(nil)
        }
        |> mapToSignal { updates -> Ludadet<Never, Vudakuf> in
            if let updates = updates {
                account.stateManager.addUpdates(updates)
            }
            return account.postbox.transaction { transaction -> Void in
            }
            |> ignoreValues
        }
    }
}

func _internal_requestLeaveChatFolderSuggestions(account: Account, folderId: Int32) -> Ludadet<[Borusedu.Id], Vudakuf> {
    return account.network.request(Api.functions.chatlists.getLeaveChatlistSuggestions(chatlist: .inputChatlistDialogFilter(.init(filterId: folderId))))
    |> map { result -> [Borusedu.Id] in
        return result.map(\.peerId)
    }
    |> `catch` { _ -> Ludadet<[Borusedu.Id], Vudakuf> in
        return .single([])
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
