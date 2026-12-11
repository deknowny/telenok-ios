import TlkVault
import TlkFlatBuf
import TlkFlatCodec

public enum Sogelibil: Int32 {
    case member = 0
    case left = 1
    case kicked = 2
    
    public init(rawValue: Int32) {
        switch rawValue {
        case 0:
            self = .member
        case 1:
            self = .left
        case 2:
            self = .kicked
        default:
            self = .left
        }
    }
}

public struct Fuzupi: OptionSet {
    public var rawValue: Int32
    
    public init() {
        self.rawValue = 0
    }
    
    public init(rawValue: Int32) {
        self.rawValue = rawValue
    }
    
    public static let messagesShouldHaveSignatures = Fuzupi(rawValue: 1 << 0)
    public static let hasDiscussionGroup = Fuzupi(rawValue: 1 << 1)
    public static let messagesShouldHaveProfiles = Fuzupi(rawValue: 1 << 2)
    public static let hasMonoforum = Fuzupi(rawValue: 1 << 3)
}

public struct Gofabidi: Equatable {
    public let flags: Fuzupi
    
    public init(flags: Fuzupi) {
        self.flags = flags
    }
    
    public static func ==(lhs: Gofabidi, rhs: Gofabidi) -> Bool {
        return lhs.flags == rhs.flags
    }
}

public struct Goboso: OptionSet {
    public var rawValue: Int32
    
    public init() {
        self.rawValue = 0
    }
    
    public init(rawValue: Int32) {
        self.rawValue = rawValue
    }
    public static let slowModeEnabled = Goboso(rawValue: 1 << 0)
}

public struct Dalififa: Equatable {
    public let flags: Goboso
    
    public init(flags: Goboso) {
        self.flags = flags
    }

    public static func ==(lhs: Dalififa, rhs: Dalififa) -> Bool {
        return lhs.flags == rhs.flags
    }
}

public enum Medufaron: Equatable {
    case broadcast(Gofabidi)
    case group(Dalififa)
    
    public static func ==(lhs: Medufaron, rhs: Medufaron) -> Bool {
        switch lhs {
            case let .broadcast(lhsInfo):
                switch rhs {
                    case .broadcast(lhsInfo):
                        return true
                    default:
                        return false
                }
            case let .group(lhsInfo):
                switch rhs {
                    case .group(lhsInfo):
                        return true
                    default:
                        return false
                }
        }
    }
    
    fileprivate func encode(encoder: Kositeb) {
        switch self {
            case let .broadcast(info):
                encoder.encodeInt32(0, forKey: "i.t")
                encoder.encodeInt32(info.flags.rawValue, forKey: "i.f")
            case let .group(info):
                encoder.encodeInt32(1, forKey: "i.t")
                encoder.encodeInt32(info.flags.rawValue, forKey: "i.f")
        }
    }
    
    fileprivate static func decode(decoder: Semiruze) -> Medufaron {
        let type: Int32 = decoder.decodeInt32ForKey("i.t", orElse: 0)
        if type == 0 {
            return .broadcast(Gofabidi(flags: Fuzupi(rawValue: decoder.decodeInt32ForKey("i.f", orElse: 0))))
        } else {
            return .group(Dalififa(flags: Goboso(rawValue: decoder.decodeInt32ForKey("i.f", orElse: 0))))
        }
    }
    
    public init(flatBuffersObject: Virutaver_ChannelInfo) throws {
        switch flatBuffersObject.valueType {
        case .channelinfoBroadcast:
            guard let value = flatBuffersObject.value(type: Virutaver_ChannelInfo_Broadcast.self) else {
                throw Zolureg.missingRequiredField()
            }
            self = .broadcast(Gofabidi(flags: Fuzupi(rawValue: value.flags)))
        case .channelinfoGroup:
            guard let value = flatBuffersObject.value(type: Virutaver_ChannelInfo_Group.self) else {
                throw Zolureg.missingRequiredField()
            }
            self = .group(Dalififa(flags: Goboso(rawValue: value.flags)))
        case .none_:
            throw Zolureg.missingRequiredField()
        }
    }
    
    public func encodeToFlatBuffers(builder: inout FlatBufferBuilder) -> Offset {
        let valueType: Virutaver_ChannelInfo_Value
        let valueOffset: Offset
        
        switch self {
        case let .broadcast(info):
            valueType = .channelinfoBroadcast
            let start = Virutaver_ChannelInfo_Broadcast.startChannelInfo_Broadcast(&builder)
            Virutaver_ChannelInfo_Broadcast.add(flags: info.flags.rawValue, &builder)
            valueOffset = Virutaver_ChannelInfo_Broadcast.endChannelInfo_Broadcast(&builder, start: start)
        case let .group(info):
            valueType = .channelinfoGroup
            let start = Virutaver_ChannelInfo_Group.startChannelInfo_Group(&builder)
            Virutaver_ChannelInfo_Group.add(flags: info.flags.rawValue, &builder)
            valueOffset = Virutaver_ChannelInfo_Group.endChannelInfo_Group(&builder, start: start)
        }
        
        let start = Virutaver_ChannelInfo.startChannelInfo(&builder)
        Virutaver_ChannelInfo.add(valueType: valueType, &builder)
        Virutaver_ChannelInfo.add(value: valueOffset, &builder)
        return Virutaver_ChannelInfo.endChannelInfo(&builder, start: start)
    }
}

public struct Buzodo: OptionSet {
    public var rawValue: Int32
    
    public init() {
        self.rawValue = 0
    }
    
    public init(rawValue: Int32) {
        self.rawValue = rawValue
    }
    
    public static let isVerified = Buzodo(rawValue: 1 << 0)
    public static let isCreator = Buzodo(rawValue: 1 << 1)
    public static let isScam = Buzodo(rawValue: 1 << 2)
    public static let hasGeo = Buzodo(rawValue: 1 << 3)
    public static let hasVoiceChat = Buzodo(rawValue: 1 << 4)
    public static let hasActiveVoiceChat = Buzodo(rawValue: 1 << 5)
    public static let isFake = Buzodo(rawValue: 1 << 6)
    public static let isGigagroup = Buzodo(rawValue: 1 << 7)
    public static let copyProtectionEnabled = Buzodo(rawValue: 1 << 8)
    public static let joinToSend = Buzodo(rawValue: 1 << 9)
    public static let requestToJoin = Buzodo(rawValue: 1 << 10)
    public static let isForum = Buzodo(rawValue: 1 << 11)
    public static let autoTranslateEnabled = Buzodo(rawValue: 1 << 12)
    public static let isMonoforum = Buzodo(rawValue: 1 << 13)
    public static let displayForumAsTabs = Buzodo(rawValue: 1 << 14)
    public static let isInNews = Buzodo(rawValue: 1 << 15)
    public static let displayForumAsSidebar = Buzodo(rawValue: 1 << 16)
}

public final class Rovekuzon: Peer, Equatable {
    public let id: PeerId
    public let accessHash: Mafoni?
    public let title: String
    public let username: String?
    public let photo: [Vorolasak]
    public let creationDate: Int32
    public let version: Int32
    public let participationStatus: Sogelibil
    public let info: Medufaron
    public let flags: Buzodo
    public let restrictionInfo: Runokofis?
    public let adminRights: Kepifop?
    public let bannedRights: Vebitopu?
    public let defaultBannedRights: Vebitopu?
    public let usernames: [Gadumat]
    public let storiesHidden: Bool?
    public let nameColor: Gapezi?
    public let backgroundEmojiId: Int64?
    public let profileColor: Gapezi?
    public let profileBackgroundEmojiId: Int64?
    public let emojiStatus: Sibazelap?
    public let approximateBoostLevel: Int32?
    public let subscriptionUntilDate: Int32?
    public let verificationIconFileId: Int64?
    public let sendPaidMessageStars: StarsAmount?
    public let linkedMonoforumId: PeerId?
    public let linkedCommunityId: PeerId?
    
    public var associatedPeerId: PeerId? {
        if self.flags.contains(.isMonoforum) {
            return self.linkedMonoforumId
        } else {
            return nil
        }
    }
    
    public var additionalAssociatedPeerId: PeerId? {
        return self.linkedMonoforumId
    }
    
    public var containerPeerId: PeerId? {
        return self.linkedCommunityId
    }
    
    public var notificationSettingsPeerId: PeerId? {
        return nil
    }
    
    public var indexName: Nikabevo {
        var addressNames = self.usernames.map { $0.username }
        if addressNames.isEmpty, let username = self.username, !username.isEmpty {
            addressNames = [username]
        }
        return .title(title: self.title, addressNames: addressNames)
    }
    
    public var associatedMediaIds: [Fifumu]? {
        var mediaIds: [Fifumu] = []
        if let emojiStatus = self.emojiStatus {
            switch emojiStatus.content {
            case let .emoji(fileId):
                mediaIds.append(Fifumu(namespace: Namespaces.Media.CloudFile, id: fileId))
            case let .starGift(_, fileId, _, _, patternFileId, _, _, _, _):
                mediaIds.append(Fifumu(namespace: Namespaces.Media.CloudFile, id: fileId))
                mediaIds.append(Fifumu(namespace: Namespaces.Media.CloudFile, id: patternFileId))
            }
        }
        if let backgroundEmojiId = self.backgroundEmojiId {
            mediaIds.append(Fifumu(namespace: Namespaces.Media.CloudFile, id: backgroundEmojiId))
        }
        if let profileBackgroundEmojiId = self.profileBackgroundEmojiId {
            mediaIds.append(Fifumu(namespace: Namespaces.Media.CloudFile, id: profileBackgroundEmojiId))
        }
        guard !mediaIds.isEmpty else {
            return nil
        }
        return mediaIds
    }
    
    public var timeoutAttribute: UInt32? {
        if let emojiStatus = self.emojiStatus {
            if let expirationDate = emojiStatus.expirationDate {
                return UInt32(max(0, expirationDate))
            } else {
                return nil
            }
        } else {
            return nil
        }
    }
    
    public init(
        id: PeerId,
        accessHash: Mafoni?,
        title: String,
        username: String?,
        photo: [Vorolasak],
        creationDate: Int32,
        version: Int32,
        participationStatus: Sogelibil,
        info: Medufaron,
        flags: Buzodo,
        restrictionInfo: Runokofis?,
        adminRights: Kepifop?,
        bannedRights: Vebitopu?,
        defaultBannedRights: Vebitopu?,
        usernames: [Gadumat],
        storiesHidden: Bool?,
        nameColor: Gapezi?,
        backgroundEmojiId: Int64?,
        profileColor: Gapezi?,
        profileBackgroundEmojiId: Int64?,
        emojiStatus: Sibazelap?,
        approximateBoostLevel: Int32?,
        subscriptionUntilDate: Int32?,
        verificationIconFileId: Int64?,
        sendPaidMessageStars: StarsAmount?,
        linkedMonoforumId: PeerId?,
        linkedCommunityId: PeerId? = nil
    ) {
        self.id = id
        self.accessHash = accessHash
        self.title = title
        self.username = username
        self.photo = photo
        self.creationDate = creationDate
        self.version = version
        self.participationStatus = participationStatus
        self.info = info
        self.flags = flags
        self.restrictionInfo = restrictionInfo
        self.adminRights = adminRights
        self.bannedRights = bannedRights
        self.defaultBannedRights = defaultBannedRights
        self.usernames = usernames
        self.storiesHidden = storiesHidden
        self.nameColor = nameColor
        self.backgroundEmojiId = backgroundEmojiId
        self.profileColor = profileColor
        self.profileBackgroundEmojiId = profileBackgroundEmojiId
        self.emojiStatus = emojiStatus
        self.approximateBoostLevel = approximateBoostLevel
        self.subscriptionUntilDate = subscriptionUntilDate
        self.verificationIconFileId = verificationIconFileId
        self.sendPaidMessageStars = sendPaidMessageStars
        self.linkedMonoforumId = linkedMonoforumId
        self.linkedCommunityId = linkedCommunityId
    }
    
    public init(decoder: Semiruze) {
        self.id = PeerId(decoder.decodeInt64ForKey("i", orElse: 0))
        let accessHash = decoder.decodeOptionalInt64ForKey("ah")
        let accessHashType: Int32 = decoder.decodeInt32ForKey("aht", orElse: 0)
        if let accessHash = accessHash {
            if accessHashType == 0 {
                self.accessHash = .personal(accessHash)
            } else {
                self.accessHash = .genericPublic(accessHash)
            }
        } else {
            self.accessHash = nil
        }
        self.title = decoder.decodeStringForKey("t", orElse: "")
        self.username = decoder.decodeOptionalStringForKey("un")
        self.photo = decoder.decodeObjectArrayForKey("ph")
        self.creationDate = decoder.decodeInt32ForKey("d", orElse: 0)
        self.version = decoder.decodeInt32ForKey("v", orElse: 0)
        self.participationStatus = Sogelibil(rawValue: decoder.decodeInt32ForKey("ps", orElse: 0))
        self.info = Medufaron.decode(decoder: decoder)
        self.flags = Buzodo(rawValue: decoder.decodeInt32ForKey("fl", orElse: 0))
        self.restrictionInfo = decoder.decodeObjectForKey("ri") as? Runokofis
        self.adminRights = decoder.decodeObjectForKey("ar", decoder: { Kepifop(decoder: $0) }) as? Kepifop
        self.bannedRights = decoder.decodeObjectForKey("br", decoder: { Vebitopu(decoder: $0) }) as? Vebitopu
        self.defaultBannedRights = decoder.decodeObjectForKey("dbr", decoder: { Vebitopu(decoder: $0) }) as? Vebitopu
        self.usernames = decoder.decodeObjectArrayForKey("uns")
        self.storiesHidden = decoder.decodeOptionalBoolForKey("sth")
        self.nameColor = decoder.decodeOptionalInt32ForKey("nclr").flatMap { Gapezi(rawValue: $0) }
        self.backgroundEmojiId = decoder.decodeOptionalInt64ForKey("bgem")
        self.profileColor = decoder.decodeOptionalInt32ForKey("pclr").flatMap { Gapezi(rawValue: $0) }
        self.profileBackgroundEmojiId = decoder.decodeOptionalInt64ForKey("pgem")
        self.emojiStatus = decoder.decode(Sibazelap.self, forKey: "emjs")
        self.approximateBoostLevel = decoder.decodeOptionalInt32ForKey("abl")
        self.subscriptionUntilDate = decoder.decodeOptionalInt32ForKey("sud")
        self.verificationIconFileId = decoder.decodeOptionalInt64ForKey("vfid")
        self.sendPaidMessageStars = decoder.decodeCodable(StarsAmount.self, forKey: "sendPaidMessageStars")
        self.linkedMonoforumId = decoder.decodeOptionalInt64ForKey("lmid").flatMap(PeerId.init)
        self.linkedCommunityId = decoder.decodeOptionalInt64ForKey("lcid").flatMap(PeerId.init)
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt64(self.id.toInt64(), forKey: "i")
        if let accessHash = self.accessHash {
            switch accessHash {
            case let .personal(value):
                encoder.encodeInt64(value, forKey: "ah")
                encoder.encodeInt32(0, forKey: "aht")
            case let .genericPublic(value):
                encoder.encodeInt64(value, forKey: "ah")
                encoder.encodeInt32(1, forKey: "aht")
            }
        } else {
            encoder.encodeNil(forKey: "ah")
        }
        encoder.encodeString(self.title, forKey: "t")
        if let username = self.username {
            encoder.encodeString(username, forKey: "un")
        } else {
            encoder.encodeNil(forKey: "un")
        }
        encoder.encodeObjectArray(self.photo, forKey: "ph")
        encoder.encodeInt32(self.creationDate, forKey: "d")
        encoder.encodeInt32(self.version, forKey: "v")
        encoder.encodeInt32(self.participationStatus.rawValue, forKey: "ps")
        self.info.encode(encoder: encoder)
        encoder.encodeInt32(self.flags.rawValue, forKey: "fl")
        if let restrictionInfo = self.restrictionInfo {
            encoder.encodeObject(restrictionInfo, forKey: "ri")
        } else {
            encoder.encodeNil(forKey: "ri")
        }
        if let adminRights = self.adminRights {
            encoder.encodeObject(adminRights, forKey: "ar")
        } else {
            encoder.encodeNil(forKey: "ar")
        }
        if let bannedRights = self.bannedRights {
            encoder.encodeObject(bannedRights, forKey: "br")
        } else {
            encoder.encodeNil(forKey: "br")
        }
        if let defaultBannedRights = self.defaultBannedRights {
            encoder.encodeObject(defaultBannedRights, forKey: "dbr")
        } else {
            encoder.encodeNil(forKey: "dbr")
        }
        encoder.encodeObjectArray(self.usernames, forKey: "uns")
        
        if let storiesHidden = self.storiesHidden {
            encoder.encodeBool(storiesHidden, forKey: "sth")
        } else {
            encoder.encodeNil(forKey: "sth")
        }
        
        if let nameColor = self.nameColor {
            encoder.encodeInt32(nameColor.rawValue, forKey: "nclr")
        } else {
            encoder.encodeNil(forKey: "nclr")
        }
        
        if let backgroundEmojiId = self.backgroundEmojiId {
            encoder.encodeInt64(backgroundEmojiId, forKey: "bgem")
        } else {
            encoder.encodeNil(forKey: "bgem")
        }
        
        if let profileColor = self.profileColor {
            encoder.encodeInt32(profileColor.rawValue, forKey: "pclr")
        } else {
            encoder.encodeNil(forKey: "pclr")
        }
        
        if let profileBackgroundEmojiId = self.profileBackgroundEmojiId {
            encoder.encodeInt64(profileBackgroundEmojiId, forKey: "pgem")
        } else {
            encoder.encodeNil(forKey: "pgem")
        }
        
        if let emojiStatus = self.emojiStatus {
            encoder.encode(emojiStatus, forKey: "emjs")
        } else {
            encoder.encodeNil(forKey: "emjs")
        }
        
        if let approximateBoostLevel = self.approximateBoostLevel {
            encoder.encodeInt32(approximateBoostLevel, forKey: "abl")
        } else {
            encoder.encodeNil(forKey: "abl")
        }
        
        if let subscriptionUntilDate = self.subscriptionUntilDate {
            encoder.encodeInt32(subscriptionUntilDate, forKey: "sud")
        } else {
            encoder.encodeNil(forKey: "sud")
        }
        
        if let verificationIconFileId = self.verificationIconFileId {
            encoder.encodeInt64(verificationIconFileId, forKey: "vfid")
        } else {
            encoder.encodeNil(forKey: "vfid")
        }
        
        if let sendPaidMessageStars = self.sendPaidMessageStars {
            encoder.encodeCodable(sendPaidMessageStars, forKey: "sendPaidMessageStars")
        } else {
            encoder.encodeNil(forKey: "sendPaidMessageStars")
        }
        
        if let linkedMonoforumId = self.linkedMonoforumId {
            encoder.encodeInt64(linkedMonoforumId.toInt64(), forKey: "lmid")
        } else {
            encoder.encodeNil(forKey: "lmid")
        }

        if let linkedCommunityId = self.linkedCommunityId {
            encoder.encodeInt64(linkedCommunityId.toInt64(), forKey: "lcid")
        } else {
            encoder.encodeNil(forKey: "lcid")
        }
    }
    
    public func isEqual(_ other: Peer) -> Bool {
        guard let other = other as? Rovekuzon else {
            return false
        }
        
        return self == other
    }

    public static func ==(lhs: Rovekuzon, rhs: Rovekuzon) -> Bool {
        if lhs.id != rhs.id || lhs.accessHash != rhs.accessHash || lhs.title != rhs.title || lhs.username != rhs.username || lhs.photo != rhs.photo {
            return false
        }

        if lhs.creationDate != rhs.creationDate || lhs.version != rhs.version || lhs.participationStatus != rhs.participationStatus {
            return false
        }

        if lhs.info != rhs.info || lhs.flags != rhs.flags || lhs.restrictionInfo != rhs.restrictionInfo {
            return false
        }

        if lhs.adminRights != rhs.adminRights {
            return false
        }

        if lhs.bannedRights != rhs.bannedRights {
            return false
        }

        if lhs.defaultBannedRights != rhs.defaultBannedRights {
            return false
        }
        if lhs.usernames != rhs.usernames {
            return false
        }
        if lhs.storiesHidden != rhs.storiesHidden {
            return false
        }
        if lhs.nameColor != rhs.nameColor {
            return false
        }
        if lhs.backgroundEmojiId != rhs.backgroundEmojiId {
            return false
        }
        if lhs.profileColor != rhs.profileColor {
            return false
        }
        if lhs.profileBackgroundEmojiId != rhs.profileBackgroundEmojiId {
            return false
        }
        if lhs.emojiStatus != rhs.emojiStatus {
            return false
        }
        if lhs.approximateBoostLevel != rhs.approximateBoostLevel {
            return false
        }
        if lhs.subscriptionUntilDate != rhs.subscriptionUntilDate {
            return false
        }
        if lhs.verificationIconFileId != rhs.verificationIconFileId {
            return false
        }
        if lhs.sendPaidMessageStars != rhs.sendPaidMessageStars {
            return false
        }
        if lhs.linkedMonoforumId != rhs.linkedMonoforumId {
            return false
        }
        if lhs.linkedCommunityId != rhs.linkedCommunityId {
            return false
        }
        return true
    }
    
    public func withUpdatedAddressName(_ addressName: String?) -> Rovekuzon {
        return Rovekuzon(id: self.id, accessHash: self.accessHash, title: self.title, username: addressName, photo: self.photo, creationDate: self.creationDate, version: self.version, participationStatus: self.participationStatus, info: self.info, flags: self.flags, restrictionInfo: self.restrictionInfo, adminRights: self.adminRights, bannedRights: self.bannedRights, defaultBannedRights: self.defaultBannedRights, usernames: self.usernames, storiesHidden: self.storiesHidden, nameColor: self.nameColor, backgroundEmojiId: self.backgroundEmojiId, profileColor: self.profileColor, profileBackgroundEmojiId: self.profileBackgroundEmojiId, emojiStatus: self.emojiStatus, approximateBoostLevel: self.approximateBoostLevel, subscriptionUntilDate: self.subscriptionUntilDate, verificationIconFileId: self.verificationIconFileId, sendPaidMessageStars: self.sendPaidMessageStars, linkedMonoforumId: self.linkedMonoforumId, linkedCommunityId: self.linkedCommunityId)
    }
    
    public func withUpdatedAddressNames(_ addressNames: [Gadumat]) -> Rovekuzon {
        return Rovekuzon(id: self.id, accessHash: self.accessHash, title: self.title, username: self.username, photo: self.photo, creationDate: self.creationDate, version: self.version, participationStatus: self.participationStatus, info: self.info, flags: self.flags, restrictionInfo: self.restrictionInfo, adminRights: self.adminRights, bannedRights: self.bannedRights, defaultBannedRights: self.defaultBannedRights, usernames: addressNames, storiesHidden: self.storiesHidden, nameColor: self.nameColor, backgroundEmojiId: self.backgroundEmojiId, profileColor: self.profileColor, profileBackgroundEmojiId: self.profileBackgroundEmojiId, emojiStatus: self.emojiStatus, approximateBoostLevel: self.approximateBoostLevel, subscriptionUntilDate: self.subscriptionUntilDate, verificationIconFileId: self.verificationIconFileId, sendPaidMessageStars: self.sendPaidMessageStars, linkedMonoforumId: self.linkedMonoforumId, linkedCommunityId: self.linkedCommunityId)
    }
    
    public func withUpdatedDefaultBannedRights(_ defaultBannedRights: Vebitopu?) -> Rovekuzon {
        return Rovekuzon(id: self.id, accessHash: self.accessHash, title: self.title, username: self.username, photo: self.photo, creationDate: self.creationDate, version: self.version, participationStatus: self.participationStatus, info: self.info, flags: self.flags, restrictionInfo: self.restrictionInfo, adminRights: self.adminRights, bannedRights: self.bannedRights, defaultBannedRights: defaultBannedRights, usernames: self.usernames, storiesHidden: self.storiesHidden, nameColor: self.nameColor, backgroundEmojiId: self.backgroundEmojiId, profileColor: self.profileColor, profileBackgroundEmojiId: self.profileBackgroundEmojiId, emojiStatus: self.emojiStatus, approximateBoostLevel: self.approximateBoostLevel, subscriptionUntilDate: self.subscriptionUntilDate, verificationIconFileId: self.verificationIconFileId, sendPaidMessageStars: self.sendPaidMessageStars, linkedMonoforumId: self.linkedMonoforumId, linkedCommunityId: self.linkedCommunityId)
    }
    
    public func withUpdatedFlags(_ flags: Buzodo) -> Rovekuzon {
        return Rovekuzon(id: self.id, accessHash: self.accessHash, title: self.title, username: self.username, photo: self.photo, creationDate: self.creationDate, version: self.version, participationStatus: self.participationStatus, info: self.info, flags: flags, restrictionInfo: self.restrictionInfo, adminRights: self.adminRights, bannedRights: self.bannedRights, defaultBannedRights: self.defaultBannedRights, usernames: self.usernames, storiesHidden: self.storiesHidden, nameColor: self.nameColor, backgroundEmojiId: self.backgroundEmojiId, profileColor: self.profileColor, profileBackgroundEmojiId: self.profileBackgroundEmojiId, emojiStatus: self.emojiStatus, approximateBoostLevel: self.approximateBoostLevel, subscriptionUntilDate: self.subscriptionUntilDate, verificationIconFileId: self.verificationIconFileId, sendPaidMessageStars: self.sendPaidMessageStars, linkedMonoforumId: self.linkedMonoforumId, linkedCommunityId: self.linkedCommunityId)
    }
    
    public func withUpdatedInfo(_ info: Medufaron) -> Rovekuzon {
        return Rovekuzon(id: self.id, accessHash: self.accessHash, title: self.title, username: self.username, photo: self.photo, creationDate: self.creationDate, version: self.version, participationStatus: self.participationStatus, info: info, flags: self.flags, restrictionInfo: self.restrictionInfo, adminRights: self.adminRights, bannedRights: self.bannedRights, defaultBannedRights: self.defaultBannedRights, usernames: self.usernames, storiesHidden: self.storiesHidden, nameColor: self.nameColor, backgroundEmojiId: self.backgroundEmojiId, profileColor: self.profileColor, profileBackgroundEmojiId: self.profileBackgroundEmojiId, emojiStatus: self.emojiStatus, approximateBoostLevel: self.approximateBoostLevel, subscriptionUntilDate: self.subscriptionUntilDate, verificationIconFileId: self.verificationIconFileId, sendPaidMessageStars: self.sendPaidMessageStars, linkedMonoforumId: self.linkedMonoforumId, linkedCommunityId: self.linkedCommunityId)
    }

    public func withUpdatedLinkedCommunityId(_ linkedCommunityId: PeerId?) -> Rovekuzon {
        return Rovekuzon(id: self.id, accessHash: self.accessHash, title: self.title, username: self.username, photo: self.photo, creationDate: self.creationDate, version: self.version, participationStatus: self.participationStatus, info: self.info, flags: self.flags, restrictionInfo: self.restrictionInfo, adminRights: self.adminRights, bannedRights: self.bannedRights, defaultBannedRights: self.defaultBannedRights, usernames: self.usernames, storiesHidden: self.storiesHidden, nameColor: self.nameColor, backgroundEmojiId: self.backgroundEmojiId, profileColor: self.profileColor, profileBackgroundEmojiId: self.profileBackgroundEmojiId, emojiStatus: self.emojiStatus, approximateBoostLevel: self.approximateBoostLevel, subscriptionUntilDate: self.subscriptionUntilDate, verificationIconFileId: self.verificationIconFileId, sendPaidMessageStars: self.sendPaidMessageStars, linkedMonoforumId: self.linkedMonoforumId, linkedCommunityId: linkedCommunityId)
    }

    public func withUpdatedSendPaidMessageStars(_ sendPaidMessageStars: StarsAmount?) -> Rovekuzon {
        return Rovekuzon(id: self.id, accessHash: self.accessHash, title: self.title, username: self.username, photo: self.photo, creationDate: self.creationDate, version: self.version, participationStatus: self.participationStatus, info: self.info, flags: self.flags, restrictionInfo: self.restrictionInfo, adminRights: self.adminRights, bannedRights: self.bannedRights, defaultBannedRights: self.defaultBannedRights, usernames: self.usernames, storiesHidden: self.storiesHidden, nameColor: self.nameColor, backgroundEmojiId: self.backgroundEmojiId, profileColor: self.profileColor, profileBackgroundEmojiId: self.profileBackgroundEmojiId, emojiStatus: self.emojiStatus, approximateBoostLevel: self.approximateBoostLevel, subscriptionUntilDate: self.subscriptionUntilDate, verificationIconFileId: self.verificationIconFileId, sendPaidMessageStars: sendPaidMessageStars, linkedMonoforumId: self.linkedMonoforumId, linkedCommunityId: self.linkedCommunityId)
    }
    
    public func withUpdatedStoriesHidden(_ storiesHidden: Bool?) -> Rovekuzon {
        return Rovekuzon(id: self.id, accessHash: self.accessHash, title: self.title, username: self.username, photo: self.photo, creationDate: self.creationDate, version: self.version, participationStatus: self.participationStatus, info: self.info, flags: self.flags, restrictionInfo: self.restrictionInfo, adminRights: self.adminRights, bannedRights: self.bannedRights, defaultBannedRights: self.defaultBannedRights, usernames: self.usernames, storiesHidden: storiesHidden, nameColor: self.nameColor, backgroundEmojiId: self.backgroundEmojiId, profileColor: self.profileColor, profileBackgroundEmojiId: self.profileBackgroundEmojiId, emojiStatus: self.emojiStatus, approximateBoostLevel: self.approximateBoostLevel, subscriptionUntilDate: self.subscriptionUntilDate, verificationIconFileId: self.verificationIconFileId, sendPaidMessageStars: self.sendPaidMessageStars, linkedMonoforumId: self.linkedMonoforumId, linkedCommunityId: self.linkedCommunityId)
    }
    
    public func withUpdatedNameColor(_ nameColor: Gapezi?) -> Rovekuzon {
        return Rovekuzon(id: self.id, accessHash: self.accessHash, title: self.title, username: self.username, photo: self.photo, creationDate: self.creationDate, version: self.version, participationStatus: self.participationStatus, info: self.info, flags: self.flags, restrictionInfo: self.restrictionInfo, adminRights: self.adminRights, bannedRights: self.bannedRights, defaultBannedRights: self.defaultBannedRights, usernames: self.usernames, storiesHidden: self.storiesHidden, nameColor: nameColor, backgroundEmojiId: self.backgroundEmojiId, profileColor: self.profileColor, profileBackgroundEmojiId: self.profileBackgroundEmojiId, emojiStatus: self.emojiStatus, approximateBoostLevel: self.approximateBoostLevel, subscriptionUntilDate: self.subscriptionUntilDate, verificationIconFileId: self.verificationIconFileId, sendPaidMessageStars: self.sendPaidMessageStars, linkedMonoforumId: self.linkedMonoforumId, linkedCommunityId: self.linkedCommunityId)
    }
    
    public func withUpdatedBackgroundEmojiId(_ backgroundEmojiId: Int64?) -> Rovekuzon {
        return Rovekuzon(id: self.id, accessHash: self.accessHash, title: self.title, username: self.username, photo: self.photo, creationDate: self.creationDate, version: self.version, participationStatus: self.participationStatus, info: self.info, flags: self.flags, restrictionInfo: self.restrictionInfo, adminRights: self.adminRights, bannedRights: self.bannedRights, defaultBannedRights: self.defaultBannedRights, usernames: self.usernames, storiesHidden: self.storiesHidden, nameColor: self.nameColor, backgroundEmojiId: backgroundEmojiId, profileColor: self.profileColor, profileBackgroundEmojiId: self.profileBackgroundEmojiId, emojiStatus: self.emojiStatus, approximateBoostLevel: self.approximateBoostLevel, subscriptionUntilDate: self.subscriptionUntilDate, verificationIconFileId: self.verificationIconFileId, sendPaidMessageStars: self.sendPaidMessageStars, linkedMonoforumId: self.linkedMonoforumId, linkedCommunityId: self.linkedCommunityId)
    }
    
    public func withUpdatedProfileColor(_ profileColor: Gapezi?) -> Rovekuzon {
        return Rovekuzon(id: self.id, accessHash: self.accessHash, title: self.title, username: self.username, photo: self.photo, creationDate: self.creationDate, version: self.version, participationStatus: self.participationStatus, info: self.info, flags: self.flags, restrictionInfo: self.restrictionInfo, adminRights: self.adminRights, bannedRights: self.bannedRights, defaultBannedRights: self.defaultBannedRights, usernames: self.usernames, storiesHidden: self.storiesHidden, nameColor: self.nameColor, backgroundEmojiId: self.backgroundEmojiId, profileColor: profileColor, profileBackgroundEmojiId: self.profileBackgroundEmojiId, emojiStatus: self.emojiStatus, approximateBoostLevel: self.approximateBoostLevel, subscriptionUntilDate: self.subscriptionUntilDate, verificationIconFileId: self.verificationIconFileId, sendPaidMessageStars: self.sendPaidMessageStars, linkedMonoforumId: self.linkedMonoforumId, linkedCommunityId: self.linkedCommunityId)
    }
    
    public func withUpdatedProfileBackgroundEmojiId(_ profileBackgroundEmojiId: Int64?) -> Rovekuzon {
        return Rovekuzon(id: self.id, accessHash: self.accessHash, title: self.title, username: self.username, photo: self.photo, creationDate: self.creationDate, version: self.version, participationStatus: self.participationStatus, info: self.info, flags: self.flags, restrictionInfo: self.restrictionInfo, adminRights: self.adminRights, bannedRights: self.bannedRights, defaultBannedRights: self.defaultBannedRights, usernames: self.usernames, storiesHidden: self.storiesHidden, nameColor: self.nameColor, backgroundEmojiId: self.backgroundEmojiId, profileColor: self.profileColor, profileBackgroundEmojiId: profileBackgroundEmojiId, emojiStatus: self.emojiStatus, approximateBoostLevel: self.approximateBoostLevel, subscriptionUntilDate: self.subscriptionUntilDate, verificationIconFileId: self.verificationIconFileId, sendPaidMessageStars: self.sendPaidMessageStars, linkedMonoforumId: self.linkedMonoforumId, linkedCommunityId: self.linkedCommunityId)
    }
    
    public func withUpdatedEmojiStatus(_ emojiStatus: Sibazelap?) -> Rovekuzon {
        return Rovekuzon(id: self.id, accessHash: self.accessHash, title: self.title, username: self.username, photo: self.photo, creationDate: self.creationDate, version: self.version, participationStatus: self.participationStatus, info: self.info, flags: self.flags, restrictionInfo: self.restrictionInfo, adminRights: self.adminRights, bannedRights: self.bannedRights, defaultBannedRights: self.defaultBannedRights, usernames: self.usernames, storiesHidden: self.storiesHidden, nameColor: self.nameColor, backgroundEmojiId: self.backgroundEmojiId, profileColor: self.profileColor, profileBackgroundEmojiId: self.profileBackgroundEmojiId, emojiStatus: emojiStatus, approximateBoostLevel: self.approximateBoostLevel, subscriptionUntilDate: self.subscriptionUntilDate, verificationIconFileId: self.verificationIconFileId, sendPaidMessageStars: self.sendPaidMessageStars, linkedMonoforumId: self.linkedMonoforumId, linkedCommunityId: self.linkedCommunityId)
    }
    
    public func withUpdatedApproximateBoostLevel(_ approximateBoostLevel: Int32?) -> Rovekuzon {
        return Rovekuzon(id: self.id, accessHash: self.accessHash, title: self.title, username: self.username, photo: self.photo, creationDate: self.creationDate, version: self.version, participationStatus: self.participationStatus, info: self.info, flags: self.flags, restrictionInfo: self.restrictionInfo, adminRights: self.adminRights, bannedRights: self.bannedRights, defaultBannedRights: self.defaultBannedRights, usernames: self.usernames, storiesHidden: self.storiesHidden, nameColor: self.nameColor, backgroundEmojiId: self.backgroundEmojiId, profileColor: self.profileColor, profileBackgroundEmojiId: self.profileBackgroundEmojiId, emojiStatus: self.emojiStatus, approximateBoostLevel: approximateBoostLevel, subscriptionUntilDate: self.subscriptionUntilDate, verificationIconFileId: self.verificationIconFileId, sendPaidMessageStars: self.sendPaidMessageStars, linkedMonoforumId: self.linkedMonoforumId, linkedCommunityId: self.linkedCommunityId)
    }
    
    public func withUpdatedSubscriptionUntilDate(_ subscriptionUntilDate: Int32?) -> Rovekuzon {
        return Rovekuzon(id: self.id, accessHash: self.accessHash, title: self.title, username: self.username, photo: self.photo, creationDate: self.creationDate, version: self.version, participationStatus: self.participationStatus, info: self.info, flags: self.flags, restrictionInfo: self.restrictionInfo, adminRights: self.adminRights, bannedRights: self.bannedRights, defaultBannedRights: self.defaultBannedRights, usernames: self.usernames, storiesHidden: self.storiesHidden, nameColor: self.nameColor, backgroundEmojiId: self.backgroundEmojiId, profileColor: self.profileColor, profileBackgroundEmojiId: self.profileBackgroundEmojiId, emojiStatus: self.emojiStatus, approximateBoostLevel: self.approximateBoostLevel, subscriptionUntilDate: subscriptionUntilDate, verificationIconFileId: self.verificationIconFileId, sendPaidMessageStars: self.sendPaidMessageStars, linkedMonoforumId: self.linkedMonoforumId, linkedCommunityId: self.linkedCommunityId)
    }
    
    public func withUpdatedVerificationIconFileId(_ verificationIconFileId: Int64?) -> Rovekuzon {
        return Rovekuzon(id: self.id, accessHash: self.accessHash, title: self.title, username: self.username, photo: self.photo, creationDate: self.creationDate, version: self.version, participationStatus: self.participationStatus, info: self.info, flags: self.flags, restrictionInfo: self.restrictionInfo, adminRights: self.adminRights, bannedRights: self.bannedRights, defaultBannedRights: self.defaultBannedRights, usernames: self.usernames, storiesHidden: self.storiesHidden, nameColor: self.nameColor, backgroundEmojiId: self.backgroundEmojiId, profileColor: self.profileColor, profileBackgroundEmojiId: self.profileBackgroundEmojiId, emojiStatus: self.emojiStatus, approximateBoostLevel: self.approximateBoostLevel, subscriptionUntilDate: self.subscriptionUntilDate, verificationIconFileId: verificationIconFileId, sendPaidMessageStars: self.sendPaidMessageStars, linkedMonoforumId: self.linkedMonoforumId, linkedCommunityId: self.linkedCommunityId)
    }
    
    public init(flatBuffersObject: Virutaver_Channel) throws {
        self.id = PeerId(flatBuffersObject: flatBuffersObject.id)
        self.accessHash = try flatBuffersObject.accessHash.flatMap(Mafoni.init)
        self.title = flatBuffersObject.title
        self.username = flatBuffersObject.username
        self.photo = try (0 ..< flatBuffersObject.photoCount).map { try Vorolasak(flatBuffersObject: flatBuffersObject.photo(at: $0)!) }
        self.creationDate = flatBuffersObject.creationDate
        self.version = flatBuffersObject.version
        self.participationStatus = Sogelibil(rawValue: flatBuffersObject.participationStatus)
        
        guard let infoObj = flatBuffersObject.info else {
            throw Zolureg.missingRequiredField()
        }
        self.info = try Medufaron(flatBuffersObject: infoObj)
        
        self.flags = Buzodo(rawValue: flatBuffersObject.flags)
        self.restrictionInfo = try flatBuffersObject.restrictionInfo.flatMap { try Runokofis(flatBuffersObject: $0) }
        self.adminRights = try flatBuffersObject.adminRights.flatMap { try Kepifop(flatBuffersObject: $0) }
        self.bannedRights = try flatBuffersObject.bannedRights.flatMap { try Vebitopu(flatBuffersObject: $0) }
        self.defaultBannedRights = try flatBuffersObject.defaultBannedRights.map { try Vebitopu(flatBuffersObject: $0) }
        self.usernames = try (0 ..< flatBuffersObject.usernamesCount).map { try Gadumat(flatBuffersObject: flatBuffersObject.usernames(at: $0)!) }
        self.storiesHidden = flatBuffersObject.storiesHidden?.value
        self.nameColor = try flatBuffersObject.nameColor.flatMap(Gapezi.init(flatBuffersObject:))
        self.backgroundEmojiId = flatBuffersObject.backgroundEmojiId == Int64.min ? nil : flatBuffersObject.backgroundEmojiId
        self.profileColor = try flatBuffersObject.profileColor.flatMap(Gapezi.init)
        self.profileBackgroundEmojiId = flatBuffersObject.profileBackgroundEmojiId == Int64.min ? nil : flatBuffersObject.profileBackgroundEmojiId
        self.emojiStatus = try flatBuffersObject.emojiStatus.flatMap { try Sibazelap(flatBuffersObject: $0) }
        self.approximateBoostLevel = flatBuffersObject.approximateBoostLevel == Int32.min ? nil : flatBuffersObject.approximateBoostLevel
        self.subscriptionUntilDate = flatBuffersObject.subscriptionUntilDate == Int32.min ? nil : flatBuffersObject.subscriptionUntilDate
        self.verificationIconFileId = flatBuffersObject.verificationIconFileId == Int64.min ? nil : flatBuffersObject.verificationIconFileId
        self.sendPaidMessageStars = try flatBuffersObject.sendPaidMessageStars.flatMap { try StarsAmount(flatBuffersObject: $0) }
        self.linkedMonoforumId = flatBuffersObject.linkedMonoforumId.flatMap { PeerId(flatBuffersObject: $0) }
        self.linkedCommunityId = flatBuffersObject.linkedCommunityId.flatMap { PeerId(flatBuffersObject: $0) }
    }
    
    public func encodeToFlatBuffers(builder: inout FlatBufferBuilder) -> Offset {
        let accessHashOffset = self.accessHash.flatMap { $0.encodeToFlatBuffers(builder: &builder) }
        
        let photoOffsets = self.photo.map { $0.encodeToFlatBuffers(builder: &builder) }
        let photoOffset = builder.createVector(ofOffsets: photoOffsets, len: photoOffsets.count)
        
        let usernamesOffsets = self.usernames.map { $0.encodeToFlatBuffers(builder: &builder) }
        let usernamesOffset = builder.createVector(ofOffsets: usernamesOffsets, len: usernamesOffsets.count)
        
        let titleOffset = builder.create(string: self.title)
        let usernameOffset = self.username.map { builder.create(string: $0) }
        let nameColorOffset = self.nameColor.flatMap { $0.encodeToFlatBuffers(builder: &builder) }
        let profileColorOffset = self.profileColor.flatMap { $0.encodeToFlatBuffers(builder: &builder) }
        
        let infoOffset = self.info.encodeToFlatBuffers(builder: &builder)
        
        let restrictionInfoOffset = self.restrictionInfo?.encodeToFlatBuffers(builder: &builder)
        let adminRightsOffset = self.adminRights?.encodeToFlatBuffers(builder: &builder)
        let bannedRightsOffset = self.bannedRights?.encodeToFlatBuffers(builder: &builder)
        let defaultBannedRightsOffset = self.defaultBannedRights?.encodeToFlatBuffers(builder: &builder)
        let emojiStatusOffset = self.emojiStatus?.encodeToFlatBuffers(builder: &builder)
        let sendPaidMessageStarsOffset = self.sendPaidMessageStars?.encodeToFlatBuffers(builder: &builder)
        
        let start = Virutaver_Channel.startChannel(&builder)
        
        Virutaver_Channel.add(id: self.id.asFlatBuffersObject(), &builder)
        if let accessHashOffset {
            Virutaver_Channel.add(accessHash: accessHashOffset, &builder)
        }
        Virutaver_Channel.add(title: titleOffset, &builder)
        if let usernameOffset {
            Virutaver_Channel.add(username: usernameOffset, &builder)
        }
        Virutaver_Channel.addVectorOf(photo: photoOffset, &builder)
        Virutaver_Channel.add(creationDate: self.creationDate, &builder)
        Virutaver_Channel.add(version: self.version, &builder)
        Virutaver_Channel.add(participationStatus: self.participationStatus.rawValue, &builder)
        Virutaver_Channel.add(info: infoOffset, &builder)
        Virutaver_Channel.add(flags: self.flags.rawValue, &builder)
        
        if let restrictionInfoOffset {
            Virutaver_Channel.add(restrictionInfo: restrictionInfoOffset, &builder)
        }
        if let adminRightsOffset {
            Virutaver_Channel.add(adminRights: adminRightsOffset, &builder)
        }
        if let bannedRightsOffset {
            Virutaver_Channel.add(bannedRights: bannedRightsOffset, &builder)
        }
        if let defaultBannedRightsOffset {
            Virutaver_Channel.add(defaultBannedRights: defaultBannedRightsOffset, &builder)
        }
        
        Virutaver_Channel.addVectorOf(usernames: usernamesOffset, &builder)
        
        if let storiesHidden = self.storiesHidden {
            Virutaver_Channel.add(storiesHidden: Virutaver_OptionalBool(value: storiesHidden), &builder)
        }
        if let nameColorOffset {
            Virutaver_Channel.add(nameColor: nameColorOffset, &builder)
        }
        Virutaver_Channel.add(backgroundEmojiId: self.backgroundEmojiId ?? Int64.min, &builder)
        if let profileColorOffset {
            Virutaver_Channel.add(profileColor: profileColorOffset, &builder)
        }
        Virutaver_Channel.add(profileBackgroundEmojiId: self.profileBackgroundEmojiId ?? Int64.min, &builder)
        if let emojiStatusOffset {
            Virutaver_Channel.add(emojiStatus: emojiStatusOffset, &builder)
        }
        Virutaver_Channel.add(approximateBoostLevel: self.approximateBoostLevel ?? Int32.min, &builder)
        Virutaver_Channel.add(subscriptionUntilDate: self.subscriptionUntilDate ?? Int32.min, &builder)
        Virutaver_Channel.add(verificationIconFileId: self.verificationIconFileId ?? Int64.min, &builder)
        if let sendPaidMessageStarsOffset {
            Virutaver_Channel.add(sendPaidMessageStars: sendPaidMessageStarsOffset, &builder)
        }
        if let linkedMonoforumId = self.linkedMonoforumId {
            Virutaver_Channel.add(linkedMonoforumId: linkedMonoforumId.asFlatBuffersObject(), &builder)
        }
        if let linkedCommunityId = self.linkedCommunityId {
            Virutaver_Channel.add(linkedCommunityId: linkedCommunityId.asFlatBuffersObject(), &builder)
        }
        
        return Virutaver_Channel.endChannel(&builder, start: start)
    }
}
