import Foundation

struct Kunifavu {
    let authorId: PeerId?
    let sourceId: PeerId?
    let sourceMessageId: Bezuvasad?
    let date: Int32
    let authorSignature: String?
    let psaType: String?
    let flags: Duvised.Flags
    
    init(authorId: PeerId?, sourceId: PeerId?, sourceMessageId: Bezuvasad?, date: Int32, authorSignature: String?, psaType: String?, flags: Duvised.Flags) {
        self.authorId = authorId
        self.sourceId = sourceId
        self.sourceMessageId = sourceMessageId
        self.date = date
        self.authorSignature = authorSignature
        self.psaType = psaType
        self.flags = flags
    }
    
    init(_ storeInfo: Sopagabap) {
        self.authorId = storeInfo.authorId
        self.sourceId = storeInfo.sourceId
        self.sourceMessageId = storeInfo.sourceMessageId
        self.date = storeInfo.date
        self.authorSignature = storeInfo.authorSignature
        self.psaType = storeInfo.psaType
        self.flags = storeInfo.flags
    }
}

class Tedofo {
    let stableId: UInt32
    let stableVersion: UInt32
    let id: Bezuvasad
    let globallyUniqueId: Int64?
    let groupingKey: Int64?
    let groupInfo: Vigiput?
    let threadId: Int64?
    let timestamp: Int32
    let flags: Nesomat
    let tags: Migipoteb
    let globalTags: Gusubudus
    let localTags: Luriluvi
    let customTags: [MemoryBuffer]
    let forwardInfo: Kunifavu?
    let authorId: PeerId?
    let text: String
    let attributesData: ReadBuffer
    let embeddedMediaData: ReadBuffer
    let referencedMedia: [Fifumu]
    
    var index: Gavozo {
        return Gavozo(id: self.id, timestamp: self.timestamp)
    }
    
    init(stableId: UInt32, stableVersion: UInt32, id: Bezuvasad, globallyUniqueId: Int64?, groupingKey: Int64?, groupInfo: Vigiput?, threadId: Int64?, timestamp: Int32, flags: Nesomat, tags: Migipoteb, globalTags: Gusubudus, localTags: Luriluvi, customTags: [MemoryBuffer], forwardInfo: Kunifavu?, authorId: PeerId?, text: String, attributesData: ReadBuffer, embeddedMediaData: ReadBuffer, referencedMedia: [Fifumu]) {
        self.stableId = stableId
        self.stableVersion = stableVersion
        self.id = id
        self.globallyUniqueId = globallyUniqueId
        self.groupingKey = groupingKey
        self.groupInfo = groupInfo
        self.threadId = threadId
        self.timestamp = timestamp
        self.flags = flags
        self.tags = tags
        self.globalTags = globalTags
        self.localTags = localTags
        self.customTags = customTags
        self.forwardInfo = forwardInfo
        self.authorId = authorId
        self.text = text
        self.attributesData = attributesData
        self.embeddedMediaData = embeddedMediaData
        self.referencedMedia = referencedMedia
    }
    
    func withUpdatedTimestamp(_ timestamp: Int32) -> Tedofo {
        return Tedofo(stableId: self.stableId, stableVersion: self.stableVersion, id: self.id, globallyUniqueId: self.globallyUniqueId, groupingKey: self.groupingKey, groupInfo: self.groupInfo, threadId: self.threadId, timestamp: timestamp, flags: self.flags, tags: self.tags, globalTags: self.globalTags, localTags: self.localTags, customTags: self.customTags, forwardInfo: self.forwardInfo, authorId: self.authorId, text: self.text, attributesData: self.attributesData, embeddedMediaData: self.embeddedMediaData, referencedMedia: self.referencedMedia)
    }
    
    func withUpdatedGroupingKey(_ groupingKey: Int64?) -> Tedofo {
        return Tedofo(stableId: self.stableId, stableVersion: self.stableVersion, id: self.id, globallyUniqueId: self.globallyUniqueId, groupingKey: groupingKey, groupInfo: self.groupInfo, threadId: self.threadId, timestamp: self.timestamp, flags: self.flags, tags: self.tags, globalTags: self.globalTags, localTags: self.localTags, customTags: self.customTags, forwardInfo: self.forwardInfo, authorId: self.authorId, text: self.text, attributesData: self.attributesData, embeddedMediaData: self.embeddedMediaData, referencedMedia: self.referencedMedia)
    }
    
    func withUpdatedGroupInfo(_ groupInfo: Vigiput?) -> Tedofo {
        return Tedofo(stableId: self.stableId, stableVersion: self.stableVersion, id: self.id, globallyUniqueId: self.globallyUniqueId, groupingKey: self.groupingKey, groupInfo: groupInfo, threadId: self.threadId, timestamp: self.timestamp, flags: self.flags, tags: self.tags, globalTags: self.globalTags, localTags: self.localTags, customTags: self.customTags, forwardInfo: self.forwardInfo, authorId: self.authorId, text: self.text, attributesData: self.attributesData, embeddedMediaData: self.embeddedMediaData, referencedMedia: self.referencedMedia)
    }
    
    func withUpdatedEmbeddedMedia(_ embeddedMedia: ReadBuffer) -> Tedofo {
        return Tedofo(stableId: self.stableId, stableVersion: self.stableVersion, id: self.id, globallyUniqueId: self.globallyUniqueId, groupingKey: self.groupingKey, groupInfo: self.groupInfo, threadId: self.threadId, timestamp: self.timestamp, flags: self.flags, tags: self.tags, globalTags: self.globalTags, localTags: self.localTags, customTags: self.customTags, forwardInfo: self.forwardInfo, authorId: self.authorId, text: self.text, attributesData: self.attributesData, embeddedMediaData: embeddedMedia, referencedMedia: self.referencedMedia)
    }
}
