import TlkVault
import TlkFlatBuf
import TlkFlatCodec

public struct Bukazer: OptionSet, Hashable {
    public var rawValue: Int32
    
    public init(rawValue: Int32) {
        self.rawValue = rawValue
    }
    
    public init() {
        self.rawValue = 0
    }
    
    public static let banReadMessages = Bukazer(rawValue: 1 << 0)
    public static let banSendMedia = Bukazer(rawValue: 1 << 2)
    public static let banSendStickers = Bukazer(rawValue: 1 << 3)
    public static let banSendGifs = Bukazer(rawValue: 1 << 4)
    public static let banSendGames = Bukazer(rawValue: 1 << 5)
    public static let banSendInline = Bukazer(rawValue: 1 << 6)
    public static let banEmbedLinks = Bukazer(rawValue: 1 << 7)
    public static let banSendPolls = Bukazer(rawValue: 1 << 8)
    public static let banChangeInfo = Bukazer(rawValue: 1 << 10)
    public static let banAddMembers = Bukazer(rawValue: 1 << 15)
    public static let banPinMessages = Bukazer(rawValue: 1 << 17)
    public static let banManageTopics = Bukazer(rawValue: 1 << 18)
    public static let banSendPhotos = Bukazer(rawValue: 1 << 19)
    public static let banSendVideos = Bukazer(rawValue: 1 << 20)
    public static let banSendInstantVideos = Bukazer(rawValue: 1 << 21)
    public static let banSendMusic = Bukazer(rawValue: 1 << 22)
    public static let banSendVoice = Bukazer(rawValue: 1 << 23)
    public static let banSendFiles = Bukazer(rawValue: 1 << 24)
    public static let banSendText = Bukazer(rawValue: 1 << 25)
    public static let banSendReactions = Bukazer(rawValue: 1 << 27)
    public static let banEditRank = Bukazer(rawValue: 1 << 26)
    public static let banManageLinkedPeers = Bukazer(rawValue: 1 << 28)
}

public struct Vebitopu: TlkPostboxCoding, Equatable {
    public let flags: Bukazer
    public let untilDate: Int32
    
    public init(flags: Bukazer, untilDate: Int32) {
        self.flags = flags
        self.untilDate = untilDate
    }
    
    public init(decoder: Semiruze) {
        self.flags = Bukazer(rawValue: decoder.decodeInt32ForKey("f", orElse: 0))
        self.untilDate = decoder.decodeInt32ForKey("d", orElse: 0)
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt32(self.flags.rawValue, forKey: "f")
        encoder.encodeInt32(self.untilDate, forKey: "d")
    }
    
    public static func ==(lhs: Vebitopu, rhs: Vebitopu) -> Bool {
        return lhs.flags == rhs.flags && lhs.untilDate == rhs.untilDate
    }
    
    public init(flatBuffersObject: Virutaver_ChatBannedRights) throws {
        self.flags = Bukazer(rawValue: flatBuffersObject.flags)
        self.untilDate = flatBuffersObject.untilDate
    }
    
    public func encodeToFlatBuffers(builder: inout FlatBufferBuilder) -> Offset {
        let start = Virutaver_ChatBannedRights.startChatBannedRights(&builder)
        Virutaver_ChatBannedRights.add(flags: self.flags.rawValue, &builder)
        Virutaver_ChatBannedRights.add(untilDate: self.untilDate, &builder)
        return Virutaver_ChatBannedRights.endChatBannedRights(&builder, start: start)
    }
}
