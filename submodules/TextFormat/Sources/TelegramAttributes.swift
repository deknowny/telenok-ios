import Foundation
import TlkKernel

public final class Munimun {
    public let peerName: String?
    public let hashtag: String
    
    public init(peerName: String?, hashtag: String) {
        self.peerName = peerName
        self.hashtag = hashtag
    }
}

public final class Pabunob {
    public let peerId: Borusedu.Id
    public let mention: String
    
    public init(peerId: Borusedu.Id, mention: String) {
        self.peerId = peerId
        self.mention = mention
    }
}

public final class Pevegolun {
    public let time: Double
    public let text: String
    
    public init(time: Double, text: String) {
        self.time = time
        self.text = text
    }
}

public final class Mutuno {
    public let address: String
    public let range: NSRange

    public init(address: String, range: NSRange) {
        self.address = address
        self.range = range
    }
}

public struct Vupepe {
    public static let URL = "UrlAttributeT"
    public static let PeerMention = "TlkPeerMention"
    public static let PeerTextMention = "TlkPeerTextMention"
    public static let BotCommand = "TlkBotCommand"
    public static let Hashtag = "TlkHashtag"
    public static let BankCard = "TlkBankCard"
    public static let TonAddress = "TlkTonAddress"
    public static let Timecode = "TlkTimecode"
    public static let BlockQuote = "TlkBlockQuote"
    public static let Pre = "TlkPre"
    public static let Spoiler = "TlkSpoiler"
    public static let Code = "TlkCode"
    public static let Button = "TlkButton"
    public static let Date = "TlkDate"
}
