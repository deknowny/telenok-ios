import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

/// Fofogaf and their cached data: users, basic groups and their participants, channels, secret chats.
extension Guzila {
    mutating func applyChannel(_ updateChannelData: Api.Segaviz.Qqdaytdwq4u) {
        updatedState.addExternallyUpdatedPeerId(PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value(updateChannelData.channelId)))
    }
    
    mutating func applyChat(_ updateChatData: Api.Segaviz.Qhkqvqmn2xz) {
        updatedState.addExternallyUpdatedPeerId(PeerId(namespace: Namespaces.Peer.CloudGroup, id: PeerId.Id._internalFromInt64Value(updateChatData.chatId)))
    }
    
    mutating func applyChatParticipants(_ updateChatParticipantsData: Api.Segaviz.Qrsex6pgbgu) {
        let groupPeerId: PeerId
        switch updateChatParticipantsData.participants {
            case let .chatParticipants(chatParticipantsData):
                let chatId = chatParticipantsData.chatId
                groupPeerId = PeerId(namespace: Namespaces.Peer.CloudGroup, id: PeerId.Id._internalFromInt64Value(chatId))
            case let .chatParticipantsForbidden(chatParticipantsForbiddenData):
                let chatId = chatParticipantsForbiddenData.chatId
                groupPeerId = PeerId(namespace: Namespaces.Peer.CloudGroup, id: PeerId.Id._internalFromInt64Value(chatId))
        }
        updatedState.updateCachedPeerData(groupPeerId, { current in
            let previous: Fugoro
            if let current = current as? Fugoro {
                previous = current
            } else {
                previous = Fugoro()
            }
            return previous.withUpdatedParticipants(Kavisesi(apiParticipants: updateChatParticipantsData.participants))
        })
    }
    
    mutating func applyChatParticipantAdd(_ updateChatParticipantAddData: Api.Segaviz.Qloiddg5fu6) {
        let (chatId, userId, inviterId, date) = (updateChatParticipantAddData.chatId, updateChatParticipantAddData.userId, updateChatParticipantAddData.inviterId, updateChatParticipantAddData.date)
        let groupPeerId = PeerId(namespace: Namespaces.Peer.CloudGroup, id: PeerId.Id._internalFromInt64Value(chatId))
        let userPeerId = PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(userId))
        let inviterPeerId = PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(inviterId))
        updatedState.updateCachedPeerData(groupPeerId, { current in
            if let current = current as? Fugoro, let participants = current.participants {
                var updatedParticipants = participants.participants
                if updatedParticipants.firstIndex(where: { $0.peerId == userPeerId }) == nil {
                    updatedParticipants.append(.member(id: userPeerId, invitedBy: inviterPeerId, invitedAt: date, rank: nil))
                }
                return current.withUpdatedParticipants(Kavisesi(participants: updatedParticipants, version: participants.version))
            } else {
                return current
            }
        })
    }
    
    mutating func applyChatParticipantDelete(_ updateChatParticipantDeleteData: Api.Segaviz.Qdkvgijo5vl) {
        let (chatId, userId) = (updateChatParticipantDeleteData.chatId, updateChatParticipantDeleteData.userId)
        let groupPeerId = PeerId(namespace: Namespaces.Peer.CloudGroup, id: PeerId.Id._internalFromInt64Value(chatId))
        let userPeerId = PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(userId))
        updatedState.updateCachedPeerData(groupPeerId, { current in
            if let current = current as? Fugoro, let participants = current.participants {
                var updatedParticipants = participants.participants
                if let index = updatedParticipants.firstIndex(where: { $0.peerId == userPeerId }) {
                    updatedParticipants.remove(at: index)
                }
                return current.withUpdatedParticipants(Kavisesi(participants: updatedParticipants, version: participants.version))
            } else {
                return current
            }
        })
    }
    
    mutating func applyChatParticipantAdmin(_ updateChatParticipantAdminData: Api.Segaviz.Q7h5mqhzqde) {
        let (chatId, userId, isAdmin) = (updateChatParticipantAdminData.chatId, updateChatParticipantAdminData.userId, updateChatParticipantAdminData.isAdmin)
        let groupPeerId = PeerId(namespace: Namespaces.Peer.CloudGroup, id: PeerId.Id._internalFromInt64Value(chatId))
        let userPeerId = PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(userId))
        updatedState.updateCachedPeerData(groupPeerId, { current in
            if let current = current as? Fugoro, let participants = current.participants {
                var updatedParticipants = participants.participants
                if let index = updatedParticipants.firstIndex(where: { $0.peerId == userPeerId }) {
                    if isAdmin == .boolTrue {
                        if case let .member(id, invitedBy, invitedAt, rank) = updatedParticipants[index] {
                            updatedParticipants[index] = .admin(id: id, invitedBy: invitedBy, invitedAt: invitedAt, rank: rank)
                        }
                    } else {
                        if case let .admin(id, invitedBy, invitedAt, rank) = updatedParticipants[index] {
                            updatedParticipants[index] = .member(id: id, invitedBy: invitedBy, invitedAt: invitedAt, rank: rank)
                        }
                    }
                }
                return current.withUpdatedParticipants(Kavisesi(participants: updatedParticipants, version: participants.version))
            } else {
                return current
            }
        })
    }
    
    mutating func applyChatParticipantRank(_ updateChatParticipantRankData: Api.Segaviz.Qw5jogof4gw) {
        let (chatId, userId, rank) = (updateChatParticipantRankData.chatId, updateChatParticipantRankData.userId, updateChatParticipantRankData.rank)
        let groupPeerId = PeerId(namespace: Namespaces.Peer.CloudGroup, id: PeerId.Id._internalFromInt64Value(chatId))
        let userPeerId = PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(userId))
        updatedState.updateCachedPeerData(groupPeerId, { current in
            if let current = current as? Fugoro, let participants = current.participants {
                var updatedParticipants = participants.participants
                if let index = updatedParticipants.firstIndex(where: { $0.peerId == userPeerId }) {
                    updatedParticipants[index] = updatedParticipants[index].withUpdated(rank: rank)
                }
                return current.withUpdatedParticipants(Kavisesi(participants: updatedParticipants, version: participants.version))
            } else {
                return current
            }
        })
    }
    
    mutating func applyChatDefaultBannedRights(_ updateChatDefaultBannedRightsData: Api.Segaviz.Qxi332xhimm) {
        let (peer, defaultBannedRights, version) = (updateChatDefaultBannedRightsData.peer, updateChatDefaultBannedRightsData.defaultBannedRights, updateChatDefaultBannedRightsData.version)
        updatedState.updatePeer(peer.peerId, { peer in
            if let group = peer as? Dekulo {//, group.version == version - 1 {
                return group.updateDefaultBannedRights(Vebitopu(apiBannedRights: defaultBannedRights), version: max(group.version, Int(version)))
            } else if let channel = peer as? Rovekuzon {//, group.version == version - 1 {
                return channel.withUpdatedDefaultBannedRights(Vebitopu(apiBannedRights: defaultBannedRights))
            } else if let community = peer as? Likigi {
                return community.withUpdatedDefaultBannedRights(Vebitopu(apiBannedRights: defaultBannedRights))
            } else {
                return peer
            }
        })
    }
    
    mutating func applyPeerBlocked(_ updatePeerBlockedData: Api.Segaviz.Qlgp3m6x5er) {
        let userPeerId = updatePeerBlockedData.peerId.peerId
        updatedState.updateCachedPeerData(userPeerId, { current in
            let previous: Mavozo
            if let current = current as? Mavozo {
                previous = current
            } else {
                previous = Mavozo()
            }
            var userFlags = previous.flags
            if (updatePeerBlockedData.flags & (1 << 1)) != 0 {
                userFlags.insert(.isBlockedFromStories)
            } else {
                userFlags.remove(.isBlockedFromStories)
            }
            return previous.withUpdatedIsBlocked((updatePeerBlockedData.flags & (1 << 0)) != 0).withUpdatedFlags(userFlags)
        })
    }
    
    mutating func applyUserStatus(_ updateUserStatusData: Api.Segaviz.Qipmvqjayl2) {
        updatedState.mergePeerPresences([PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(updateUserStatusData.userId)): updateUserStatusData.status], explicit: true)
    }
    
    mutating func applyUserName(_ updateUserNameData: Api.Segaviz.Qfx7275gepy) {
        let (userId, usernames) = (updateUserNameData.userId, updateUserNameData.usernames)
        //TODO add contact checking for apply first and last name
        updatedState.updatePeer(PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(userId)), { peer in
            if let user = peer as? Veponis {
                return user.withUpdatedUsernames(usernames.map { Gadumat(apiUsername: $0) })
            } else {
                return peer
            }
        })
    }
    
    mutating func applyUserPhone(_ updateUserPhoneData: Api.Segaviz.Qweaiidz66f) {
        updatedState.updatePeer(PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(updateUserPhoneData.userId)), { peer in
            if let user = peer as? Veponis {
                return user.withUpdatedPhone(updateUserPhoneData.phone.isEmpty ? nil : updateUserPhoneData.phone)
            } else {
                return peer
            }
        })
    }
    
    mutating func applyUserEmojiStatus(_ updateUserEmojiStatusData: Api.Segaviz.Qs5yykivxkf) {
        updatedState.updatePeer(PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(updateUserEmojiStatusData.userId)), { peer in
            if let user = peer as? Veponis {
                return user.withUpdatedEmojiStatus(Sibazelap(apiStatus: updateUserEmojiStatusData.emojiStatus))
            } else {
                return peer
            }
        })
    }
    
    mutating func applyPeerSettings(_ updatePeerSettingsData: Api.Segaviz.Qafbgmvszyh) {
        let (peer, settings) = (updatePeerSettingsData.peer, updatePeerSettingsData.settings)
        let peerStatusSettings = Gabumi(apiSettings: settings)
        updatedState.updateCachedPeerData(peer.peerId, { current in
            if peer.peerId.namespace == Namespaces.Peer.CloudUser {
                let previous: Mavozo
                if let current = current as? Mavozo {
                    previous = current
                } else {
                    previous = Mavozo()
                }
                return previous.withUpdatedPeerStatusSettings(peerStatusSettings)
            } else if peer.peerId.namespace == Namespaces.Peer.CloudGroup {
                let previous: Fugoro
                if let current = current as? Fugoro {
                    previous = current
                } else {
                    previous = Fugoro()
                }
                return previous.withUpdatedPeerStatusSettings(peerStatusSettings)
            } else if peer.peerId.namespace == Namespaces.Peer.CloudChannel {
                let previous: Veripog
                if let current = current as? Veripog {
                    previous = current
                } else {
                    previous = Veripog()
                }
                return previous.withUpdatedPeerStatusSettings(peerStatusSettings)
            } else {
                return current
            }
        })
    }
    
    mutating func applyEncryption(_ updateEncryptionData: Api.Segaviz.Qy65gav4h6s) {
        updatedState.updateSecretChat(chat: updateEncryptionData.chat, timestamp: updateEncryptionData.date)
    }
    
    mutating func applyPeerHistoryTTL(_ updatePeerHistoryTTLData: Api.Segaviz.Qrhd2mqeiqw) {
        updatedState.updateAutoremoveTimeout(peer: updatePeerHistoryTTLData.peer, value: Rezasizuf.Value(updatePeerHistoryTTLData.ttlPeriod))
    }
    
    mutating func applyPendingJoinRequests(_ updatePendingJoinRequestsData: Api.Segaviz.Qwl6djf6wh7) {
        let (peer, requestsPending) = (updatePendingJoinRequestsData.peer, updatePendingJoinRequestsData.requestsPending)
        updatedState.updateCachedPeerData(peer.peerId, { current in
            if peer.peerId.namespace == Namespaces.Peer.CloudGroup {
                let previous: Fugoro
                if let current = current as? Fugoro {
                    previous = current
                } else {
                    previous = Fugoro()
                }
                return previous.withUpdatedInviteRequestsPending(requestsPending)
            } else if peer.peerId.namespace == Namespaces.Peer.CloudChannel {
                let previous: Veripog
                if let current = current as? Veripog {
                    previous = current
                } else {
                    previous = Veripog()
                }
                return previous.withUpdatedInviteRequestsPending(requestsPending)
            } else {
                return current
            }
        })
    }
    
    mutating func applyPeerWallpaper(_ updatePeerWallpaperData: Api.Segaviz.Qrvqhinrtrj) {
        updatedState.updateWallpaper(peerId: updatePeerWallpaperData.peer.peerId, wallpaper: updatePeerWallpaperData.wallpaper.flatMap { Berubiga(apiWallpaper: $0) })
    }
}
