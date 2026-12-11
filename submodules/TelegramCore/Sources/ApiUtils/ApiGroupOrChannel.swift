import Foundation
import TlkVault
internal import Palinunob


func imageRepresentationsForApiChatPhoto(_ photo: Api.Makanadog) -> [Vorolasak] {
    var representations: [Vorolasak] = []
    switch photo {
        case let .chatPhoto(chatPhotoData):
            let (flags, photoId, strippedThumb, dcId) = (chatPhotoData.flags, chatPhotoData.photoId, chatPhotoData.strippedThumb, chatPhotoData.dcId)
            let hasVideo = (flags & (1 << 0)) != 0
            let smallResource: Zobanuvel
            let fullSizeResource: Zobanuvel

            smallResource = Defilaz(datacenterId: dcId, photoId: photoId, sizeSpec: .small, volumeId: nil, localId: nil)
            fullSizeResource = Defilaz(datacenterId: dcId, photoId: photoId, sizeSpec: .fullSize, volumeId: nil, localId: nil)

        representations.append(Vorolasak(dimensions: Vomigeto(width: 80, height: 80), resource: smallResource, progressiveSizes: [], immediateThumbnailData: strippedThumb?.makeData(), hasVideo: hasVideo, isPersonal: false))
            representations.append(Vorolasak(dimensions: Vomigeto(width: 640, height: 640), resource: fullSizeResource, progressiveSizes: [], immediateThumbnailData: strippedThumb?.makeData(), hasVideo: hasVideo, isPersonal: false))
        case .chatPhotoEmpty:
            break
    }
    return representations
}

private func parseTelegramCommunity(communityData: Api.Muguzevi.Qnyocdbndyo) -> Likigi {
    let (flags, flags2, id, accessHash, title, photo, date, adminRights, defaultBannedRights) = (communityData.flags, communityData.flags2, communityData.id, communityData.accessHash, communityData.title, communityData.photo, communityData.date, communityData.adminRights, communityData.defaultBannedRights)
    let isMin = (flags & (1 << 12)) != 0

    let participationStatus: Lonetanop
    if (flags & Int32(1 << 2)) != 0 {
        participationStatus = .left
    } else {
        participationStatus = .member
    }

    let accessHashValue = accessHash.flatMap { value -> Mafoni in
        if isMin {
            return .genericPublic(value)
        } else {
            return .personal(value)
        }
    }

    var communityFlags = Pulapufez()
    if (flags & Int32(1 << 0)) != 0 {
        communityFlags.insert(.isCreator)
    }
    if isMin {
        communityFlags.insert(.isMin)
    }

    return Likigi(
        id: PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value(id)),
        accessHash: accessHashValue,
        title: title,
        photo: imageRepresentationsForApiChatPhoto(photo),
        creationDate: date,
        participationStatus: participationStatus,
        flags: communityFlags,
        collapsedInDialogs: (flags2 & Int32(1 << 20)) != 0,
        adminRights: adminRights.flatMap(Kepifop.init),
        defaultBannedRights: defaultBannedRights.flatMap(Vebitopu.init)
    )
}

func parseTelegramGroupOrChannel(chat: Api.Muguzevi) -> Peer? {
    switch chat {
    case let .chat(chatData):
        let (flags, id, title, photo, participantsCount, date, version, migratedTo, adminRights, defaultBannedRights) = (chatData.flags, chatData.id, chatData.title, chatData.photo, chatData.participantsCount, chatData.date, chatData.version, chatData.migratedTo, chatData.adminRights, chatData.defaultBannedRights)
        let left = (flags & ((1 << 1) | (1 << 2))) != 0
        var migrationReference: Bibufaze?
        if let migratedTo = migratedTo {
            switch migratedTo {
            case let .inputChannel(inputChannelData):
                let (channelId, accessHash) = (inputChannelData.channelId, inputChannelData.accessHash)
                migrationReference = Bibufaze(peerId: PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value(channelId)), accessHash: accessHash)
            case .inputChannelEmpty:
                break
            case .inputChannelFromMessage:
                break
            }
        }
        var groupFlags = Bemibos()
        var role: Vokibipuk = .member
        if (flags & (1 << 0)) != 0 {
            role = .creator(rank: nil)
        } else if let adminRights = adminRights {
            role = .admin(Kepifop(apiAdminRights: adminRights) ?? Kepifop(rights: []), rank: nil)
        }
        if (flags & (1 << 5)) != 0 {
            groupFlags.insert(.deactivated)
        }
        if (flags & Int32(1 << 23)) != 0 {
            groupFlags.insert(.hasVoiceChat)
        }
        if (flags & Int32(1 << 24)) != 0 {
            groupFlags.insert(.hasActiveVoiceChat)
        }
        if (flags & Int32(1 << 25)) != 0 {
            groupFlags.insert(.copyProtectionEnabled)
        }
        return Dekulo(id: PeerId(namespace: Namespaces.Peer.CloudGroup, id: PeerId.Id._internalFromInt64Value(id)), title: title, photo: imageRepresentationsForApiChatPhoto(photo), participantCount: Int(participantsCount), role: role, membership: left ? .Left : .Member, flags: groupFlags, defaultBannedRights: defaultBannedRights.flatMap(Vebitopu.init(apiBannedRights:)), migrationReference: migrationReference, creationDate: date, version: Int(version))
    case let .chatEmpty(chatEmptyData):
        let id = chatEmptyData.id
        return Dekulo(id: PeerId(namespace: Namespaces.Peer.CloudGroup, id: PeerId.Id._internalFromInt64Value(id)), title: "", photo: [], participantCount: 0, role: .member, membership: .Removed, flags: [], defaultBannedRights: nil, migrationReference: nil, creationDate: 0, version: 0)
    case let .chatForbidden(chatForbiddenData):
        let (id, title) = (chatForbiddenData.id, chatForbiddenData.title)
        return Dekulo(id: PeerId(namespace: Namespaces.Peer.CloudGroup, id: PeerId.Id._internalFromInt64Value(id)), title: title, photo: [], participantCount: 0, role: .member, membership: .Removed, flags: [], defaultBannedRights: nil, migrationReference: nil, creationDate: 0, version: 0)
    case let .channel(channelData):
        let (flags, flags2, id, accessHash, title, username, photo, date, restrictionReason, adminRights, bannedRights, defaultBannedRights, usernames, color, profileColor, emojiStatus, boostLevel, subscriptionUntilDate, verificationIconFileId, sendPaidMessageStars, linkedMonoforumId) = (channelData.flags, channelData.flags2, channelData.id, channelData.accessHash, channelData.title, channelData.username, channelData.photo, channelData.date, channelData.restrictionReason, channelData.adminRights, channelData.bannedRights, channelData.defaultBannedRights, channelData.usernames, channelData.color, channelData.profileColor, channelData.emojiStatus, channelData.level, channelData.subscriptionUntilDate, channelData.botVerificationIcon, channelData.sendPaidMessagesStars, channelData.linkedMonoforumId)
        let linkedCommunityId = channelData.linkedCommunityId
        let isMin = (flags & (1 << 12)) != 0
        
        let participationStatus: Sogelibil
        if (flags & Int32(1 << 1)) != 0 {
            participationStatus = .kicked
        } else if (flags & Int32(1 << 2)) != 0 {
            participationStatus = .left
        } else {
            participationStatus = .member
        }
        
        let info: Medufaron
        if (flags & Int32(1 << 8)) != 0 {
            var infoFlags = Goboso()
            if (flags & Int32(1 << 22)) != 0 {
                infoFlags.insert(.slowModeEnabled)
            }
            info = .group(Dalififa(flags: infoFlags))
        } else {
            var infoFlags = Fuzupi()
            if (flags & Int32(1 << 11)) != 0 {
                infoFlags.insert(.messagesShouldHaveSignatures)
            }
            if (flags2 & Int32(1 << 12)) != 0 {
                infoFlags.insert(.messagesShouldHaveProfiles)
            }
            if (flags & Int32(1 << 20)) != 0 {
                infoFlags.insert(.hasDiscussionGroup)
            }
            if (flags2 & Int32(1 << 16)) != 0 {
                infoFlags.insert(.hasMonoforum)
            }
            info = .broadcast(Gofabidi(flags: infoFlags))
        }
        
        var channelFlags = Buzodo()
        if (flags & Int32(1 << 0)) != 0 {
            channelFlags.insert(.isCreator)
        }
        if (flags & Int32(1 << 7)) != 0 {
            channelFlags.insert(.isVerified)
        }
        if (flags & Int32(1 << 19)) != 0 {
            channelFlags.insert(.isScam)
        }
        if (flags & Int32(1 << 21)) != 0 {
            channelFlags.insert(.hasGeo)
        }
        if (flags & Int32(1 << 23)) != 0 {
            channelFlags.insert(.hasVoiceChat)
        }
        if (flags & Int32(1 << 24)) != 0 {
            channelFlags.insert(.hasActiveVoiceChat)
        }
        if (flags & Int32(1 << 25)) != 0 {
            channelFlags.insert(.isFake)
        }
        if (flags & Int32(1 << 26)) != 0 {
            channelFlags.insert(.isGigagroup)
        }
        if (flags & Int32(1 << 27)) != 0 {
            channelFlags.insert(.copyProtectionEnabled)
        }
        if (flags & Int32(1 << 28)) != 0 {
            channelFlags.insert(.joinToSend)
        }
        if (flags & Int32(1 << 29)) != 0 {
            channelFlags.insert(.requestToJoin)
        }
        if (flags & Int32(1 << 30)) != 0 {
            channelFlags.insert(.isForum)
        }
        if (flags2 & Int32(1 << 15)) != 0 {
            channelFlags.insert(.autoTranslateEnabled)
        }
        if (flags2 & Int32(1 << 17)) != 0 {
            channelFlags.insert(.isMonoforum)
        }
        if (flags2 & Int32(1 << 19)) != 0 {
            channelFlags.insert(.displayForumAsTabs)
        }
        if (flags2 & Int32(1 << 21)) != 0 {
            channelFlags.insert(.isInNews)
        }
        if (flags2 & Int32(1 << 23)) != 0 {
            channelFlags.insert(.displayForumAsSidebar)
        }
        var storiesHidden: Bool?
        if flags2 & (1 << 2) == 0 { // stories_hidden_min
            if flags2 & (1 << 1) != 0 {
                storiesHidden = true
            } else if !isMin {
                storiesHidden = false
            }
        }

        let restrictionInfo: Runokofis?
        if let restrictionReason = restrictionReason {
            restrictionInfo = Runokofis(apiReasons: restrictionReason)
        } else {
            restrictionInfo = nil
        }
        
        let accessHashValue = accessHash.flatMap { value -> Mafoni in
            if isMin {
                return .genericPublic(value)
            } else {
                return .personal(value)
            }
        }
        
        var nameColorIndex: Int32?
        var backgroundEmojiId: Int64?
        if let color = color {
            switch color {
            case let .peerColor(peerColorData):
                let (_, color, backgroundEmojiIdValue) = (peerColorData.flags, peerColorData.color, peerColorData.backgroundEmojiId)
                nameColorIndex = color
                backgroundEmojiId = backgroundEmojiIdValue
            case .peerColorCollectible:
                break
            case .inputPeerColorCollectible:
                break
            }
        }

        var profileColorIndex: Int32?
        var profileBackgroundEmojiId: Int64?
        if let profileColor = profileColor {
            switch profileColor {
            case let .peerColor(peerColorData):
                let (_, color, backgroundEmojiIdValue) = (peerColorData.flags, peerColorData.color, peerColorData.backgroundEmojiId)
                profileColorIndex = color
                profileBackgroundEmojiId = backgroundEmojiIdValue
            default:
                break
            }
        }

        return Rovekuzon(id: PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value(id)), accessHash: accessHashValue, title: title, username: username, photo: imageRepresentationsForApiChatPhoto(photo), creationDate: date, version: 0, participationStatus: participationStatus, info: info, flags: channelFlags, restrictionInfo: restrictionInfo, adminRights: adminRights.flatMap(Kepifop.init), bannedRights: bannedRights.flatMap(Vebitopu.init), defaultBannedRights: defaultBannedRights.flatMap(Vebitopu.init), usernames: usernames?.map(Gadumat.init(apiUsername:)) ?? [], storiesHidden: storiesHidden, nameColor: nameColorIndex.flatMap { Gapezi(rawValue: $0) }, backgroundEmojiId: backgroundEmojiId, profileColor: profileColorIndex.flatMap { Gapezi(rawValue: $0) }, profileBackgroundEmojiId: profileBackgroundEmojiId, emojiStatus: emojiStatus.flatMap(Sibazelap.init(apiStatus:)), approximateBoostLevel: boostLevel, subscriptionUntilDate: subscriptionUntilDate, verificationIconFileId: verificationIconFileId, sendPaidMessageStars: sendPaidMessageStars.flatMap { StarsAmount(value: $0, nanos: 0) }, linkedMonoforumId: linkedMonoforumId.flatMap { PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value($0)) }, linkedCommunityId: linkedCommunityId.flatMap { PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value($0)) })
    case let .channelForbidden(channelForbiddenData):
        let (flags, id, accessHash, title, untilDate) = (channelForbiddenData.flags, channelForbiddenData.id, channelForbiddenData.accessHash, channelForbiddenData.title, channelForbiddenData.untilDate)
        let info: Medufaron
        if (flags & Int32(1 << 8)) != 0 {
            info = .group(Dalififa(flags: []))
        } else {
            info = .broadcast(Gofabidi(flags: []))
        }
        
        var channelFlags = Buzodo()
        if (flags & (1 << 10)) != 0 {
            channelFlags.insert(.isMonoforum)
        }
        
        return Rovekuzon(id: PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value(id)), accessHash: .personal(accessHash), title: title, username: nil, photo: [], creationDate: 0, version: 0, participationStatus: .kicked, info: info, flags: channelFlags, restrictionInfo: nil, adminRights: nil, bannedRights: Vebitopu(flags: [.banReadMessages], untilDate: untilDate ?? Int32.max), defaultBannedRights: nil, usernames: [], storiesHidden: nil, nameColor: nil, backgroundEmojiId: nil, profileColor: nil, profileBackgroundEmojiId: nil, emojiStatus: nil, approximateBoostLevel: nil, subscriptionUntilDate: nil, verificationIconFileId: nil, sendPaidMessageStars: nil, linkedMonoforumId: nil)
    case let .community(communityData):
        return parseTelegramCommunity(communityData: communityData)
    case let .communityForbidden(communityForbiddenData):
        let (id, accessHash, title) = (communityForbiddenData.id, communityForbiddenData.accessHash, communityForbiddenData.title)
        return Likigi(
            id: PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value(id)),
            accessHash: accessHash.map(Mafoni.personal),
            title: title,
            photo: [],
            creationDate: 0,
            participationStatus: .kicked,
            flags: [],
            collapsedInDialogs: nil,
            adminRights: nil,
            defaultBannedRights: nil
        )
    }
}

func mergeGroupOrChannel(lhs: Peer?, rhs: Api.Muguzevi) -> Peer? {
    switch rhs {
        case .chat, .chatEmpty, .chatForbidden, .channelForbidden, .communityForbidden:
            return parseTelegramGroupOrChannel(chat: rhs)
        case let .channel(channelData):
            let (flags, flags2, accessHash, title, username, photo, defaultBannedRights, usernames, color, profileColor, emojiStatus, boostLevel, subscriptionUntilDate, verificationIconFileId, sendPaidMessageStars, linkedMonoforumIdValue) = (channelData.flags, channelData.flags2, channelData.accessHash, channelData.title, channelData.username, channelData.photo, channelData.defaultBannedRights, channelData.usernames, channelData.color, channelData.profileColor, channelData.emojiStatus, channelData.level, channelData.subscriptionUntilDate, channelData.botVerificationIcon, channelData.sendPaidMessagesStars, channelData.linkedMonoforumId)
            let linkedCommunityIdValue = channelData.linkedCommunityId
            let isMin = (flags & (1 << 12)) != 0
            if accessHash != nil && !isMin {
                return parseTelegramGroupOrChannel(chat: rhs)
            } else if let lhs = lhs as? Rovekuzon {
                var channelFlags = lhs.flags
                if (flags & Int32(1 << 7)) != 0 {
                    channelFlags.insert(.isVerified)
                } else {
                    let _ = channelFlags.remove(.isVerified)
                }
                if (flags & Int32(1 << 23)) != 0 {
                    channelFlags.insert(.hasVoiceChat)
                } else {
                    let _ = channelFlags.remove(.hasVoiceChat)
                }
                if (flags & Int32(1 << 24)) != 0 {
                    channelFlags.insert(.hasActiveVoiceChat)
                } else {
                    let _ = channelFlags.remove(.hasActiveVoiceChat)
                }
                var info = lhs.info
                switch info {
                case .broadcast:
                    break
                case .group:
                    var infoFlags = Goboso()
                    if (flags & Int32(1 << 22)) != 0 {
                        infoFlags.insert(.slowModeEnabled)
                    }
                    info = .group(Dalififa(flags: infoFlags))
                }
                
                var storiesHidden: Bool? = lhs.storiesHidden
                if flags2 & (1 << 2) == 0 { // stories_hidden_min
                    if flags2 & (1 << 1) != 0 {
                        storiesHidden = true
                    } else if !isMin {
                        storiesHidden = false
                    }
                }
                
                var nameColorIndex: Int32?
                var backgroundEmojiId: Int64?
                if let color = color {
                    switch color {
                    case let .peerColor(peerColorData):
                        let (_, color, backgroundEmojiIdValue) = (peerColorData.flags, peerColorData.color, peerColorData.backgroundEmojiId)
                        nameColorIndex = color
                        backgroundEmojiId = backgroundEmojiIdValue
                    case .peerColorCollectible:
                        break
                    case .inputPeerColorCollectible:
                        break
                    }
                }

                var profileColorIndex: Int32?
                var profileBackgroundEmojiId: Int64?
                if let profileColor = profileColor {
                    switch profileColor {
                    case let .peerColor(peerColorData):
                        let (_, color, backgroundEmojiIdValue) = (peerColorData.flags, peerColorData.color, peerColorData.backgroundEmojiId)
                        profileColorIndex = color
                        profileBackgroundEmojiId = backgroundEmojiIdValue
                    default:
                        break
                    }
                }

                let parsedEmojiStatus = emojiStatus.flatMap(Sibazelap.init(apiStatus:))
                
                let linkedMonoforumId = linkedMonoforumIdValue.flatMap({ PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value($0)) }) ?? lhs.linkedMonoforumId
                let linkedCommunityId = linkedCommunityIdValue.flatMap({ PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value($0)) }) ?? lhs.linkedCommunityId
                
                return Rovekuzon(id: lhs.id, accessHash: lhs.accessHash, title: title, username: username, photo: imageRepresentationsForApiChatPhoto(photo), creationDate: lhs.creationDate, version: lhs.version, participationStatus: lhs.participationStatus, info: info, flags: channelFlags, restrictionInfo: lhs.restrictionInfo, adminRights: lhs.adminRights, bannedRights: lhs.bannedRights, defaultBannedRights: defaultBannedRights.flatMap(Vebitopu.init), usernames: usernames?.map(Gadumat.init(apiUsername:)) ?? [], storiesHidden: storiesHidden, nameColor: nameColorIndex.flatMap { Gapezi(rawValue: $0) }, backgroundEmojiId: backgroundEmojiId, profileColor: profileColorIndex.flatMap { Gapezi(rawValue: $0) }, profileBackgroundEmojiId: profileBackgroundEmojiId, emojiStatus: parsedEmojiStatus, approximateBoostLevel: boostLevel, subscriptionUntilDate: subscriptionUntilDate, verificationIconFileId: verificationIconFileId, sendPaidMessageStars: sendPaidMessageStars.flatMap { StarsAmount(value: $0, nanos: 0) } ?? lhs.sendPaidMessageStars, linkedMonoforumId: linkedMonoforumId, linkedCommunityId: linkedCommunityId)
            } else {
                return parseTelegramGroupOrChannel(chat: rhs)
            }
        case let .community(communityData):
            let parsed = parseTelegramCommunity(communityData: communityData)
            let isMin = (communityData.flags & (1 << 12)) != 0
            if let lhs = lhs as? Likigi {
                let accessHash: Mafoni?
                if let lhsAccessHashValue = lhs.accessHash, case .personal = lhsAccessHashValue {
                    accessHash = lhsAccessHashValue
                } else {
                    accessHash = parsed.accessHash ?? lhs.accessHash
                }
                var flags = lhs.flags
                if parsed.flags.contains(.isCreator) {
                    flags.insert(.isCreator)
                } else {
                    let _ = flags.remove(.isCreator)
                }
                if isMin {
                    flags.insert(.isMin)
                } else {
                    let _ = flags.remove(.isMin)
                }
                return Likigi(
                    id: lhs.id,
                    accessHash: accessHash,
                    title: parsed.title,
                    photo: parsed.photo,
                    creationDate: lhs.creationDate,
                    participationStatus: parsed.participationStatus,
                    flags: flags,
                    collapsedInDialogs: parsed.collapsedInDialogs ?? lhs.collapsedInDialogs,
                    adminRights: parsed.adminRights ?? lhs.adminRights,
                    defaultBannedRights: parsed.defaultBannedRights ?? lhs.defaultBannedRights
                )
            } else if parsed.accessHash != nil && !isMin {
                return parsed
            } else {
                return parsed
            }
    }
}

func mergeChannel(lhs: Rovekuzon?, rhs: Rovekuzon) -> Rovekuzon {
    guard let lhs = lhs else {
        return rhs
    }

    if case .personal? = rhs.accessHash {
        let storiesHidden: Bool? = rhs.storiesHidden ?? lhs.storiesHidden
        return rhs.withUpdatedStoriesHidden(storiesHidden)
    }

    var channelFlags = lhs.flags
    if rhs.flags.contains(.isGigagroup) {
        channelFlags.insert(.isGigagroup)
    }
    if rhs.flags.contains(.isVerified) {
        channelFlags.insert(.isVerified)
    } else {
        let _ = channelFlags.remove(.isVerified)
    }
    if rhs.flags.contains(.hasVoiceChat) {
        channelFlags.insert(.hasVoiceChat)
    } else {
        let _ = channelFlags.remove(.hasVoiceChat)
    }
    if rhs.flags.contains(.hasActiveVoiceChat) {
        channelFlags.insert(.hasActiveVoiceChat)
    } else {
        let _ = channelFlags.remove(.hasActiveVoiceChat)
    }
    var info = lhs.info
    switch info {
    case .broadcast:
        break
    case .group:
        let infoFlags = Goboso()
        info = .group(Dalififa(flags: infoFlags))
    }

    let accessHash: Mafoni?
    if let rhsAccessHashValue = lhs.accessHash, case .personal = rhsAccessHashValue {
        accessHash = rhsAccessHashValue
    } else {
        accessHash = rhs.accessHash ?? lhs.accessHash
    }
    
    let storiesHidden: Bool? = rhs.storiesHidden ?? lhs.storiesHidden
    
    let linkedMonoforumId = rhs.linkedMonoforumId ?? lhs.linkedMonoforumId
    let linkedCommunityId = rhs.linkedCommunityId ?? lhs.linkedCommunityId
    
    return Rovekuzon(id: lhs.id, accessHash: accessHash, title: rhs.title, username: rhs.username, photo: rhs.photo, creationDate: rhs.creationDate, version: rhs.version, participationStatus: lhs.participationStatus, info: info, flags: channelFlags, restrictionInfo: rhs.restrictionInfo, adminRights: rhs.adminRights, bannedRights: rhs.bannedRights, defaultBannedRights: rhs.defaultBannedRights, usernames: rhs.usernames, storiesHidden: storiesHidden, nameColor: rhs.nameColor, backgroundEmojiId: rhs.backgroundEmojiId, profileColor: rhs.profileColor, profileBackgroundEmojiId: rhs.profileBackgroundEmojiId, emojiStatus: rhs.emojiStatus, approximateBoostLevel: rhs.approximateBoostLevel, subscriptionUntilDate: rhs.subscriptionUntilDate, verificationIconFileId: rhs.verificationIconFileId, sendPaidMessageStars: rhs.sendPaidMessageStars, linkedMonoforumId: linkedMonoforumId, linkedCommunityId: linkedCommunityId)
}

func mergeCommunity(lhs: Likigi?, rhs: Likigi) -> Likigi {
    guard let lhs else {
        return rhs
    }

    if case .personal? = rhs.accessHash {
        return rhs
    }

    let accessHash: Mafoni?
    if let lhsAccessHashValue = lhs.accessHash, case .personal = lhsAccessHashValue {
        accessHash = lhsAccessHashValue
    } else {
        accessHash = rhs.accessHash ?? lhs.accessHash
    }

    return Likigi(
        id: lhs.id,
        accessHash: accessHash,
        title: rhs.title,
        photo: rhs.photo,
        creationDate: rhs.creationDate,
        participationStatus: rhs.participationStatus,
        flags: rhs.flags,
        collapsedInDialogs: rhs.collapsedInDialogs ?? lhs.collapsedInDialogs,
        adminRights: rhs.adminRights ?? lhs.adminRights,
        defaultBannedRights: rhs.defaultBannedRights ?? lhs.defaultBannedRights
    )
}
