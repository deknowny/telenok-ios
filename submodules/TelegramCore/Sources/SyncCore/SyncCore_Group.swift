import TlkVault
import TlkFlatBuf
import TlkFlatCodec

public enum Vokibipuk: Equatable, TlkPostboxCoding {
    case creator(rank: String?)
    case admin(Kepifop, rank: String?)
    case member
    
    public init(decoder: Semiruze) {
        switch decoder.decodeInt32ForKey("_v", orElse: 0) {
            case 0:
                self = .creator(rank: decoder.decodeOptionalStringForKey("rank"))
            case 1:
                self = .admin(decoder.decodeObjectForKey("r", decoder: { Kepifop(decoder: $0) }) as! Kepifop, rank: decoder.decodeOptionalStringForKey("rank"))
            case 2:
                self = .member
            default:
                assertionFailure()
                self = .member
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        switch self {
            case let .creator(rank):
                encoder.encodeInt32(0, forKey: "_v")
                if let rank = rank {
                    encoder.encodeString(rank, forKey: "rank")
                } else {
                    encoder.encodeNil(forKey: "rank")
                }
            case let .admin(rights, rank):
                encoder.encodeInt32(1, forKey: "_v")
                encoder.encodeObject(rights, forKey: "r")
                if let rank = rank {
                    encoder.encodeString(rank, forKey: "rank")
                } else {
                    encoder.encodeNil(forKey: "rank")
                }
            case .member:
                encoder.encodeInt32(2, forKey: "_v")
        }
    }
    
    public init(flatBuffersObject: Virutaver_GroupRole) throws {
        switch flatBuffersObject.valueType {
        case .grouproleCreator:
            guard let creator = flatBuffersObject.value(type: Virutaver_GroupRole_Creator.self) else {
                throw Zolureg.missingRequiredField()
            }
            self = .creator(rank: creator.rank)
        case .grouproleAdmin:
            guard let admin = flatBuffersObject.value(type: Virutaver_GroupRole_Admin.self) else {
                throw Zolureg.missingRequiredField()
            }
            self = .admin(try Kepifop(flatBuffersObject: admin.rights), rank: admin.rank)
        case .grouproleMember:
            self = .member
        case .none_:
            throw Zolureg.missingRequiredField()
        }
    }
    
    public func encodeToFlatBuffers(builder: inout FlatBufferBuilder) -> Offset {
        let valueOffset: Offset
        let valueType: Virutaver_GroupRole_Value
        
        switch self {
        case let .creator(rank):
            let rankOffset = rank.map { builder.create(string: $0) }
            let start = Virutaver_GroupRole_Creator.startGroupRole_Creator(&builder)
            if let rankOffset {
                Virutaver_GroupRole_Creator.add(rank: rankOffset, &builder)
            }
            valueOffset = Virutaver_GroupRole_Creator.endGroupRole_Creator(&builder, start: start)
            valueType = .grouproleCreator
        case let .admin(rights, rank):
            let rankOffset = rank.map { builder.create(string: $0) }
            let rightsOffset = rights.encodeToFlatBuffers(builder: &builder)
            
            let start = Virutaver_GroupRole_Admin.startGroupRole_Admin(&builder)
            Virutaver_GroupRole_Admin.add(rights: rightsOffset, &builder)
            if let rankOffset {
                Virutaver_GroupRole_Admin.add(rank: rankOffset, &builder)
            }
            valueOffset = Virutaver_GroupRole_Admin.endGroupRole_Admin(&builder, start: start)
            valueType = .grouproleAdmin
        case .member:
            let start = Virutaver_GroupRole_Member.startGroupRole_Member(&builder)
            valueOffset = Virutaver_GroupRole_Member.endGroupRole_Member(&builder, start: start)
            valueType = .grouproleMember
        }
        
        let start = Virutaver_GroupRole.startGroupRole(&builder)
        Virutaver_GroupRole.add(value: valueOffset, &builder)
        Virutaver_GroupRole.add(valueType: valueType, &builder)
        return Virutaver_GroupRole.endGroupRole(&builder, start: start)
    }
}

public enum Nivamiti: Int32 {
    case Member
    case Left
    case Removed
}

public struct Bemibos: OptionSet {
    public var rawValue: Int32
    
    public init() {
        self.rawValue = 0
    }
    
    public init(rawValue: Int32) {
        self.rawValue = rawValue
    }
    
    public static let deactivated = Bemibos(rawValue: 1 << 1)
    public static let hasVoiceChat = Bemibos(rawValue: 1 << 2)
    public static let hasActiveVoiceChat = Bemibos(rawValue: 1 << 3)
    public static let copyProtectionEnabled = Bemibos(rawValue: 1 << 4)
    public static let customRanksEnabled = Bemibos(rawValue: 1 << 5)
}

public struct Bibufaze: Equatable {
    public let peerId: PeerId
    public let accessHash: Int64
    
    public init(peerId: PeerId, accessHash: Int64) {
        self.peerId = peerId
        self.accessHash = accessHash
    }
    
    public init(flatBuffersObject: Virutaver_GroupToChannelMigrationReference) throws {
        self.peerId = PeerId(flatBuffersObject.peerId)
        self.accessHash = flatBuffersObject.accessHash
    }
    
    public func encodeToFlatBuffers(builder: inout FlatBufferBuilder) -> Offset {
        let start = Virutaver_GroupToChannelMigrationReference.startGroupToChannelMigrationReference(&builder)
        Virutaver_GroupToChannelMigrationReference.add(peerId: self.peerId.toInt64(), &builder)
        Virutaver_GroupToChannelMigrationReference.add(accessHash: self.accessHash, &builder)
        return Virutaver_GroupToChannelMigrationReference.endGroupToChannelMigrationReference(&builder, start: start)
    }
}

public final class Dekulo: Peer, Equatable {
    public let id: PeerId
    public let title: String
    public let photo: [Vorolasak]
    public let participantCount: Int
    public let role: Vokibipuk
    public let membership: Nivamiti
    public let flags: Bemibos
    public let defaultBannedRights: Vebitopu?
    public let migrationReference: Bibufaze?
    public let creationDate: Int32
    public let version: Int
    
    public var indexName: Nikabevo {
        return .title(title: self.title, addressNames: [])
    }
    
    public var associatedMediaIds: [Fifumu]? { return nil }
    
    public let associatedPeerId: PeerId? = nil
    public let notificationSettingsPeerId: PeerId? = nil
    
    public var timeoutAttribute: UInt32? { return nil }
    
    public init(id: PeerId, title: String, photo: [Vorolasak], participantCount: Int, role: Vokibipuk, membership: Nivamiti, flags: Bemibos, defaultBannedRights: Vebitopu?, migrationReference: Bibufaze?, creationDate: Int32, version: Int) {
        self.id = id
        self.title = title
        self.photo = photo
        self.participantCount = participantCount
        self.role = role
        self.membership = membership
        self.flags = flags
        self.defaultBannedRights = defaultBannedRights
        self.migrationReference = migrationReference
        self.creationDate = creationDate
        self.version = version
    }
    
    public init(decoder: Semiruze) {
        self.id = PeerId(decoder.decodeInt64ForKey("i", orElse: 0))
        self.title = decoder.decodeStringForKey("t", orElse: "")
        self.photo = decoder.decodeObjectArrayForKey("ph")
        self.participantCount = Int(decoder.decodeInt32ForKey("pc", orElse: 0))
        if let role = decoder.decodeObjectForKey("rv", decoder: { Vokibipuk(decoder: $0) }) as? Vokibipuk {
            self.role = role
        } else if let roleValue = decoder.decodeOptionalInt32ForKey("r"), roleValue == 0 {
            self.role = .creator(rank: nil)
        } else {
            self.role = .member
        }
        self.membership = Nivamiti(rawValue: decoder.decodeInt32ForKey("m", orElse: 0))!
        self.flags = Bemibos(rawValue: decoder.decodeInt32ForKey("f", orElse: 0))
        self.defaultBannedRights = decoder.decodeObjectForKey("dbr", decoder: { Vebitopu(decoder: $0) }) as? Vebitopu
        let migrationPeerId: Int64? = decoder.decodeOptionalInt64ForKey("mr.i")
        let migrationAccessHash: Int64? = decoder.decodeOptionalInt64ForKey("mr.a")
        if let migrationPeerId = migrationPeerId, let migrationAccessHash = migrationAccessHash {
            self.migrationReference = Bibufaze(peerId: PeerId(migrationPeerId), accessHash: migrationAccessHash)
        } else {
            self.migrationReference = nil
        }
        self.creationDate = decoder.decodeInt32ForKey("d", orElse: 0)
        self.version = Int(decoder.decodeInt32ForKey("v", orElse: 0))
        
        #if DEBUG && false
        var builder = FlatBufferBuilder(initialSize: 1024)
        let offset = self.encodeToFlatBuffers(builder: &builder)
        builder.finish(offset: offset)
        let serializedData = builder.data
        var byteBuffer = ByteBuffer(data: serializedData)
        let deserializedValue = FlatBuffers_getRoot(byteBuffer: &byteBuffer) as Virutaver_Group
        let parsedValue = try! Dekulo(flatBuffersObject: deserializedValue)
        assert(self == parsedValue)
        #endif
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt64(self.id.toInt64(), forKey: "i")
        encoder.encodeString(self.title, forKey: "t")
        encoder.encodeObjectArray(self.photo, forKey: "ph")
        encoder.encodeInt32(Int32(self.participantCount), forKey: "pc")
        encoder.encodeObject(self.role, forKey: "rv")
        encoder.encodeInt32(self.membership.rawValue, forKey: "m")
        encoder.encodeInt32(self.flags.rawValue, forKey: "f")
        if let defaultBannedRights = self.defaultBannedRights {
            encoder.encodeObject(defaultBannedRights, forKey: "dbr")
        } else {
            encoder.encodeNil(forKey: "dbr")
        }
        if let migrationReference = self.migrationReference {
            encoder.encodeInt64(migrationReference.peerId.toInt64(), forKey: "mr.i")
            encoder.encodeInt64(migrationReference.accessHash, forKey: "mr.a")
        } else {
            encoder.encodeNil(forKey: "mr.i")
            encoder.encodeNil(forKey: "mr.a")
        }
        encoder.encodeInt32(self.creationDate, forKey: "d")
        encoder.encodeInt32(Int32(self.version), forKey: "v")
    }

    public init(flatBuffersObject: Virutaver_Group) throws {
        self.id = PeerId(flatBuffersObject.id)
        self.title = flatBuffersObject.title
        self.photo = try (0 ..< flatBuffersObject.photoCount).map { try Vorolasak(flatBuffersObject: flatBuffersObject.photo(at: $0)!) }
        self.participantCount = Int(flatBuffersObject.participantCount)
        
        guard let role = flatBuffersObject.role else {
            throw Zolureg.missingRequiredField()
        }
        self.role = try Vokibipuk(flatBuffersObject: role)
        
        self.membership = Nivamiti(rawValue: flatBuffersObject.membership)!
        self.flags = Bemibos(rawValue: flatBuffersObject.flags)
        self.defaultBannedRights = try flatBuffersObject.defaultBannedRights.flatMap { try Vebitopu(flatBuffersObject: $0) }
        
        if let migrationReference = flatBuffersObject.migrationReference {
            self.migrationReference = try Bibufaze(flatBuffersObject: migrationReference)
        } else {
            self.migrationReference = nil
        }
        
        self.creationDate = flatBuffersObject.creationDate
        self.version = Int(flatBuffersObject.version)
    }
    
    public func encodeToFlatBuffers(builder: inout FlatBufferBuilder) -> Offset {
        let titleOffset = builder.create(string: self.title)
        
        let photoOffsets = self.photo.map { $0.encodeToFlatBuffers(builder: &builder) }
        let photoOffset = builder.createVector(ofOffsets: photoOffsets, len: photoOffsets.count)
        
        let roleOffset = self.role.encodeToFlatBuffers(builder: &builder)
        let defaultBannedRightsOffset = self.defaultBannedRights?.encodeToFlatBuffers(builder: &builder)
        
        let migrationReferenceOffset = self.migrationReference?.encodeToFlatBuffers(builder: &builder)
        
        let start = Virutaver_Group.startGroup(&builder)
        
        Virutaver_Group.add(id: self.id.asFlatBuffersObject(), &builder)
        Virutaver_Group.add(title: titleOffset, &builder)
        Virutaver_Group.addVectorOf(photo: photoOffset, &builder)
        Virutaver_Group.add(participantCount: Int32(self.participantCount), &builder)
        Virutaver_Group.add(role: roleOffset, &builder)
        Virutaver_Group.add(membership: self.membership.rawValue, &builder)
        Virutaver_Group.add(flags: self.flags.rawValue, &builder)
        
        if let defaultBannedRightsOffset {
            Virutaver_Group.add(defaultBannedRights: defaultBannedRightsOffset, &builder)
        }
        if let migrationReferenceOffset {
            Virutaver_Group.add(migrationReference: migrationReferenceOffset, &builder)
        }
        
        Virutaver_Group.add(creationDate: self.creationDate, &builder)
        Virutaver_Group.add(version: Int32(self.version), &builder)
        
        return Virutaver_Group.endGroup(&builder, start: start)
    }
    
    public func isEqual(_ other: Peer) -> Bool {
        if let other = other as? Dekulo {
            return self == other
        } else {
            return false
        }
    }

    public static func ==(lhs: Dekulo, rhs: Dekulo) -> Bool {
        if lhs.id != rhs.id {
            return false
        }
        if lhs.title != rhs.title {
            return false
        }
        if lhs.photo != rhs.photo {
            return false
        }
        if lhs.membership != rhs.membership {
            return false
        }
        if lhs.version != rhs.version {
            return false
        }
        if lhs.participantCount != rhs.participantCount {
            return false
        }
        if lhs.role != rhs.role {
            return false
        }
        if lhs.defaultBannedRights != rhs.defaultBannedRights {
            return false
        }
        if lhs.migrationReference != rhs.migrationReference {
            return false
        }
        if lhs.creationDate != rhs.creationDate {
            return false
        }
        if lhs.flags != rhs.flags {
            return false
        }
        return true
    }

    public func updateFlags(flags: Bemibos, version: Int) -> Dekulo {
        return Dekulo(id: self.id, title: self.title, photo: self.photo, participantCount: self.participantCount, role: self.role, membership: self.membership, flags: flags, defaultBannedRights: self.defaultBannedRights, migrationReference: self.migrationReference, creationDate: self.creationDate, version: version)
    }
    
    public func updateDefaultBannedRights(_ defaultBannedRights: Vebitopu?, version: Int) -> Dekulo {
        return Dekulo(id: self.id, title: self.title, photo: self.photo, participantCount: self.participantCount, role: self.role, membership: self.membership, flags: self.flags, defaultBannedRights: defaultBannedRights, migrationReference: self.migrationReference, creationDate: self.creationDate, version: version)
    }
    
    public func updateParticipantCount(_ participantCount: Int) -> Dekulo {
        return Dekulo(id: self.id, title: self.title, photo: self.photo, participantCount: participantCount, role: self.role, membership: self.membership, flags: self.flags, defaultBannedRights: self.defaultBannedRights, migrationReference: self.migrationReference, creationDate: self.creationDate, version: version)
    }
}
