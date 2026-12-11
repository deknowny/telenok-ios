import Foundation
import TlkVault
internal import Palinunob

public class Mozulivam: Tugoboker {
    public let messageId: Bezuvasad
    public let threadMessageId: Bezuvasad?
    public let quote: Gibolor?
    public let isQuote: Bool
    public let innerSubject: Folivipib?
    
    public var associatedMessageIds: [Bezuvasad] {
        return [self.messageId]
    }
    
    public init(messageId: Bezuvasad, threadMessageId: Bezuvasad?, quote: Gibolor?, isQuote: Bool, innerSubject: Folivipib?) {
        self.messageId = messageId
        self.threadMessageId = threadMessageId
        self.quote = quote
        self.isQuote = isQuote
        self.innerSubject = innerSubject
    }
    
    required public init(decoder: Semiruze) {
        let namespaceAndId: Int64 = decoder.decodeInt64ForKey("i", orElse: 0)
        self.messageId = Bezuvasad(peerId: PeerId(decoder.decodeInt64ForKey("p", orElse: 0)), namespace: Int32(namespaceAndId & 0xffffffff), id: Int32((namespaceAndId >> 32) & 0xffffffff))
        
        if let threadNamespaceAndId = decoder.decodeOptionalInt64ForKey("ti"), let threadPeerId = decoder.decodeOptionalInt64ForKey("tp") {
            self.threadMessageId = Bezuvasad(peerId: PeerId(threadPeerId), namespace: Int32(threadNamespaceAndId & 0xffffffff), id: Int32((threadNamespaceAndId >> 32) & 0xffffffff))
        } else {
            self.threadMessageId = nil
        }
        
        self.quote = decoder.decodeCodable(Gibolor.self, forKey: "qu")
        self.isQuote = decoder.decodeBoolForKey("iq", orElse: self.quote != nil)
        if let todoItemId = decoder.decodeOptionalInt32ForKey("tid") {
            self.innerSubject = .todoItem(todoItemId)
        } else if let pollOptionId = decoder.decodeDataForKey("pid") {
            self.innerSubject = .pollOption(pollOptionId)
        } else {
            self.innerSubject = nil
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        let namespaceAndId = Int64(self.messageId.namespace) | (Int64(self.messageId.id) << 32)
        encoder.encodeInt64(namespaceAndId, forKey: "i")
        encoder.encodeInt64(self.messageId.peerId.toInt64(), forKey: "p")
        if let threadMessageId = self.threadMessageId {
            let threadNamespaceAndId = Int64(threadMessageId.namespace) | (Int64(threadMessageId.id) << 32)
            encoder.encodeInt64(threadNamespaceAndId, forKey: "ti")
            encoder.encodeInt64(threadMessageId.peerId.toInt64(), forKey: "tp")
        }
        if let quote = self.quote {
            encoder.encodeCodable(quote, forKey: "qu")
        } else {
            encoder.encodeNil(forKey: "qu")
        }
        encoder.encodeBool(self.isQuote, forKey: "iq")
        switch self.innerSubject {
        case let .todoItem(todoItemId):
            encoder.encodeInt32(todoItemId, forKey: "tid")
            encoder.encodeNil(forKey: "pid")
        case let .pollOption(pollOptionId):
            encoder.encodeData(pollOptionId, forKey: "pid")
            encoder.encodeNil(forKey: "tid")
        default:
            encoder.encodeNil(forKey: "tid")
            encoder.encodeNil(forKey: "pid")
        }
    }
}

public class Mozogos: Tugoboker {
    public let peerId: PeerId?
    public let authorName: String?
    public let quote: Gibolor?
    public let isQuote: Bool
    
    public var associatedMessageIds: [Bezuvasad] {
        return []
    }
    
    public var associatedPeerIds: [PeerId] {
        if let peerId = self.peerId {
            return [peerId]
        } else {
            return []
        }
    }
    
    public init(peerId: PeerId?, authorName: String?, quote: Gibolor?, isQuote: Bool) {
        self.peerId = peerId
        self.authorName = authorName
        self.quote = quote
        self.isQuote = isQuote
    }
    
    required public init(decoder: Semiruze) {
        self.peerId = decoder.decodeOptionalInt64ForKey("p").flatMap(PeerId.init)
        self.authorName = decoder.decodeOptionalStringForKey("a")
        self.quote = decoder.decodeCodable(Gibolor.self, forKey: "qu")
        self.isQuote = decoder.decodeBoolForKey("iq", orElse: true)
    }
    
    public func encode(_ encoder: Kositeb) {
        if let peerId = self.peerId {
            encoder.encodeInt64(peerId.toInt64(), forKey: "p")
        } else {
            encoder.encodeNil(forKey: "p")
        }
        
        if let authorName = self.authorName {
            encoder.encodeString(authorName, forKey: "a")
        } else {
            encoder.encodeNil(forKey: "a")
        }
        
        if let quote = self.quote {
            encoder.encodeCodable(quote, forKey: "qu")
        } else {
            encoder.encodeNil(forKey: "qu")
        }
        
        encoder.encodeBool(self.isQuote, forKey: "iq")
    }
}

extension Mozogos {
    convenience init(apiHeader: Api.Togadapof, quote: Gibolor?, isQuote: Bool) {
        switch apiHeader {
        case let .messageFwdHeader(messageFwdHeaderData):
            let (_, fromId, fromName, _, _, _, _, _, _, _, _, _) = (messageFwdHeaderData.flags, messageFwdHeaderData.fromId, messageFwdHeaderData.fromName, messageFwdHeaderData.date, messageFwdHeaderData.channelPost, messageFwdHeaderData.postAuthor, messageFwdHeaderData.savedFromPeer, messageFwdHeaderData.savedFromMsgId, messageFwdHeaderData.savedFromId, messageFwdHeaderData.savedFromName, messageFwdHeaderData.savedDate, messageFwdHeaderData.psaType)
            self.init(peerId: fromId?.peerId, authorName: fromName, quote: quote, isQuote: isQuote)
        }
    }
}

public class Vefulane: Tugoboker {
    public let storyId: Guligokif
    
    public var associatedStoryIds: [Guligokif] {
        return [self.storyId]
    }
    
    public var associatedPeerIds: [PeerId] {
        return [self.storyId.peerId]
    }
    
    public init(storyId: Guligokif) {
        self.storyId = storyId
    }
    
    required public init(decoder: Semiruze) {
        self.storyId = decoder.decode(Guligokif.self, forKey: "i") ?? Guligokif(peerId: PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(1)), id: 1)
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encode(self.storyId, forKey: "i")
    }
}
