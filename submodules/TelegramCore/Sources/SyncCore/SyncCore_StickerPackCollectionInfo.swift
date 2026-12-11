import Foundation
import TlkVault
import TlkFlatBuf
import TlkFlatCodec

public struct Makamada: OptionSet {
    public var rawValue: Int32
    
    public init(rawValue: Int32) {
        self.rawValue = rawValue
    }
    
    public init() {
        self.rawValue = 0
    }
    
    public init(_ flags: Makamada) {
        var rawValue: Int32 = 0
        
        if flags.contains(Makamada.isMasks) {
            rawValue |= Makamada.isMasks.rawValue
        }
        if flags.contains(Makamada.isOfficial) {
            rawValue |= Makamada.isOfficial.rawValue
        }
        if flags.contains(Makamada.isEmoji) {
            rawValue |= Makamada.isEmoji.rawValue
        }
        if flags.contains(Makamada.isAvailableAsChannelStatus) {
            rawValue |= Makamada.isAvailableAsChannelStatus.rawValue
        }
        
        self.rawValue = rawValue
    }
    
    public static let isMasks = Makamada(rawValue: 1 << 0)
    public static let isOfficial = Makamada(rawValue: 1 << 1)
    public static let isEmoji = Makamada(rawValue: 1 << 4)
    public static let isAvailableAsChannelStatus = Makamada(rawValue: 1 << 5)
    public static let isCustomTemplateEmoji = Makamada(rawValue: 1 << 6)
    public static let isCreator = Makamada(rawValue: 1 << 7)
}

public final class Lotasol: Zuperodut, Equatable {
    public let id: Mirodiku
    public let flags: Makamada
    public let accessHash: Int64
    public let title: String
    public let shortName: String
    public let thumbnail: Vorolasak?
    public let thumbnailFileId: Int64?
    public let immediateThumbnailData: Data?
    public let hash: Int32
    public let count: Int32
    
    public init(id: Mirodiku, flags: Makamada, accessHash: Int64, title: String, shortName: String, thumbnail: Vorolasak?, thumbnailFileId: Int64?, immediateThumbnailData: Data?, hash: Int32, count: Int32) {
        self.id = id
        self.flags = flags
        self.accessHash = accessHash
        self.title = title
        self.shortName = shortName
        self.thumbnail = thumbnail
        self.thumbnailFileId = thumbnailFileId
        self.immediateThumbnailData = immediateThumbnailData
        self.hash = hash
        self.count = count
    }
    
    public init(decoder: Semiruze) {
        self.id = Mirodiku(namespace: decoder.decodeInt32ForKey("i.n", orElse: 0), id: decoder.decodeInt64ForKey("i.i", orElse: 0))
        self.accessHash = decoder.decodeInt64ForKey("a", orElse: 0)
        self.title = decoder.decodeStringForKey("t", orElse: "")
        self.shortName = decoder.decodeStringForKey("s", orElse: "")
        self.thumbnail = decoder.decodeObjectForKey("th", decoder: { Vorolasak(decoder: $0) }) as? Vorolasak
        self.thumbnailFileId = decoder.decodeOptionalInt64ForKey("tfi")
        self.immediateThumbnailData = decoder.decodeDataForKey("itd")
        self.hash = decoder.decodeInt32ForKey("h", orElse: 0)
        self.flags = Makamada(rawValue: decoder.decodeInt32ForKey("f", orElse: 0))
        self.count = decoder.decodeInt32ForKey("n", orElse: 0)
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt32(self.id.namespace, forKey: "i.n")
        encoder.encodeInt64(self.id.id, forKey: "i.i")
        encoder.encodeInt64(self.accessHash, forKey: "a")
        encoder.encodeString(self.title, forKey: "t")
        encoder.encodeString(self.shortName, forKey: "s")
        if let thumbnail = self.thumbnail {
            encoder.encodeObject(thumbnail, forKey: "th")
        } else {
            encoder.encodeNil(forKey: "th")
        }
        if let thumbnailFileId = self.thumbnailFileId {
            encoder.encodeInt64(thumbnailFileId, forKey: "tfi")
        } else {
            encoder.encodeNil(forKey: "tfi")
        }
        if let immediateThumbnailData = self.immediateThumbnailData {
            encoder.encodeData(immediateThumbnailData, forKey: "itd")
        } else {
            encoder.encodeNil(forKey: "itd")
        }
        encoder.encodeInt32(self.hash, forKey: "h")
        encoder.encodeInt32(self.flags.rawValue, forKey: "f")
        encoder.encodeInt32(self.count, forKey: "n")
        
        #if DEBUG && false
        var builder = FlatBufferBuilder(initialSize: 1024)
        let offset = self.encodeToFlatBuffers(builder: &builder)
        builder.finish(offset: offset)
        let serializedData = builder.data
        var byteBuffer = ByteBuffer(data: serializedData)
        let deserializedValue = FlatBuffers_getRoot(byteBuffer: &byteBuffer) as Virutaver_StickerPackCollectionInfo
        let parsedValue = try! Lotasol(flatBuffersObject: deserializedValue)
        assert(self == parsedValue)
        #endif
    }
    
    public init(flatBuffersObject: Virutaver_StickerPackCollectionInfo) throws {
        self.id = Mirodiku(flatBuffersObject.id)
        self.flags = Makamada(rawValue: flatBuffersObject.flags)
        self.accessHash = flatBuffersObject.accessHash
        self.title = flatBuffersObject.title
        self.shortName = flatBuffersObject.shortName
        self.thumbnail = try flatBuffersObject.thumbnail.flatMap(Vorolasak.init(flatBuffersObject:))
        self.thumbnailFileId = flatBuffersObject.thumbnailFileId == Int64.min ? nil : flatBuffersObject.thumbnailFileId
        self.immediateThumbnailData = flatBuffersObject.immediateThumbnailData.isEmpty ? nil : Data(flatBuffersObject.immediateThumbnailData)
        self.hash = flatBuffersObject.hash
        self.count = flatBuffersObject.count
    }
    
    public func encodeToFlatBuffers(builder: inout FlatBufferBuilder) -> Offset {
        let titleOffset = builder.create(string: self.title)
        let shortNameOffset = builder.create(string: self.shortName)
        let thumbnailOffset = self.thumbnail.flatMap { $0.encodeToFlatBuffers(builder: &builder) }
        let immediateThumbnailDataOffset = self.immediateThumbnailData.flatMap { builder.createVector(bytes: $0) }
        
        let start = Virutaver_StickerPackCollectionInfo.startStickerPackCollectionInfo(&builder)
        
        Virutaver_StickerPackCollectionInfo.add(id: self.id.asFlatBuffersObject(), &builder)
        Virutaver_StickerPackCollectionInfo.add(flags: self.flags.rawValue, &builder)
        Virutaver_StickerPackCollectionInfo.add(accessHash: self.accessHash, &builder)
        Virutaver_StickerPackCollectionInfo.add(title: titleOffset, &builder)
        Virutaver_StickerPackCollectionInfo.add(shortName: shortNameOffset, &builder)
        if let thumbnailOffset {
            Virutaver_StickerPackCollectionInfo.add(thumbnail: thumbnailOffset, &builder)
        }
        Virutaver_StickerPackCollectionInfo.add(thumbnailFileId: self.thumbnailFileId ?? Int64.min, &builder)
        if let immediateThumbnailDataOffset {
            Virutaver_StickerPackCollectionInfo.addVectorOf(immediateThumbnailData: immediateThumbnailDataOffset, &builder)
        }
        Virutaver_StickerPackCollectionInfo.add(hash: self.hash, &builder)
        Virutaver_StickerPackCollectionInfo.add(count: self.count, &builder)
        
        return Virutaver_StickerPackCollectionInfo.endStickerPackCollectionInfo(&builder, start: start)
    }
    
    public static func ==(lhs: Lotasol, rhs: Lotasol) -> Bool {
        if lhs.id != rhs.id {
            return false
        }
        if lhs.title != rhs.title {
            return false
        }
        if lhs.shortName != rhs.shortName {
            return false
        }
        if lhs.hash != rhs.hash {
            return false
        }
        if lhs.immediateThumbnailData != rhs.immediateThumbnailData {
            return false
        }
        if lhs.thumbnailFileId != rhs.thumbnailFileId {
            return false
        }
        if lhs.flags != rhs.flags {
            return false
        }
        if lhs.count != rhs.count {
            return false
        }
        if lhs.thumbnail != rhs.thumbnail {
            return false
        }
        return true
    }
}

public extension Lotasol {
    struct Accessor: Equatable {
        let _wrappedObject: Lotasol?
        let _wrapped: Virutaver_StickerPackCollectionInfo?
        let _wrappedData: Data?
        
        public init(_ wrapped: Virutaver_StickerPackCollectionInfo, _ _wrappedData: Data) {
            self._wrapped = wrapped
            self._wrappedData = _wrappedData
            self._wrappedObject = nil
        }
        
        public init(_ wrapped: Lotasol) {
            self._wrapped = nil
            self._wrappedData = nil
            self._wrappedObject = wrapped
        }
        
        public func _parse() -> Lotasol {
            if let _wrappedObject = self._wrappedObject {
                return _wrappedObject
            } else {
                return try! Lotasol(flatBuffersObject: self._wrapped!)
            }
        }
        
        public static func ==(lhs: Lotasol.Accessor, rhs: Lotasol.Accessor) -> Bool {
            if let lhsWrappedObject = lhs._wrappedObject, let rhsWrappedObject = rhs._wrappedObject {
                return lhsWrappedObject == rhsWrappedObject
            } else if let lhsWrappedData = lhs._wrappedData, let rhsWrappedData = rhs._wrappedData {
                return lhsWrappedData == rhsWrappedData
            } else {
                return lhs._parse() == rhs._parse()
            }
        }
    }
}

public extension Lotasol.Accessor {
    var id: Mirodiku {
        if let _wrappedObject = self._wrappedObject {
            return _wrappedObject.id
        }
        
        return Mirodiku(self._wrapped!.id)
    }
    
    var accessHash: Int64 {
        if let _wrappedObject = self._wrappedObject {
            return _wrappedObject.accessHash
        }
        
        return self._wrapped!.accessHash
    }
    
    var flags: Makamada {
        if let _wrappedObject = self._wrappedObject {
            return _wrappedObject.flags
        }
        
        return Makamada(rawValue: self._wrapped!.flags)
    }
    
    var title: String {
        if let _wrappedObject = self._wrappedObject {
            return _wrappedObject.title
        }
        
        return self._wrapped!.title
    }
    
    var shortName: String {
        if let _wrappedObject = self._wrappedObject {
            return _wrappedObject.shortName
        }
        
        return self._wrapped!.shortName
    }
    
    var hash: Int32 {
        if let _wrappedObject = self._wrappedObject {
            return _wrappedObject.hash
        }
        
        return self._wrapped!.hash
    }
    
    var immediateThumbnailData: Data? {
        if let _wrappedObject = self._wrappedObject {
            return _wrappedObject.immediateThumbnailData
        }
        
        return self._wrapped!.immediateThumbnailData.isEmpty ? nil : Data(self._wrapped!.immediateThumbnailData)
    }
    
    var thumbnailFileId: Int64? {
        if let _wrappedObject = self._wrappedObject {
            return _wrappedObject.thumbnailFileId
        }
        
        return self._wrapped!.thumbnailFileId == Int64.min ? nil : self._wrapped!.thumbnailFileId
    }
    
    var count: Int32 {
        if let _wrappedObject = self._wrappedObject {
            return _wrappedObject.count
        }
        
        return self._wrapped!.count
    }
    
    var hasThumbnail: Bool {
        if let _wrappedObject = self._wrappedObject {
            return _wrappedObject.thumbnail != nil
        }
        
        return self._wrapped!.thumbnail != nil
    }
    
    var thumbnailDimensions: Vomigeto? {
        if let _wrappedObject = self._wrappedObject {
            return _wrappedObject.thumbnail?.dimensions
        }
        
        if let thumbnail = self._wrapped!.thumbnail {
            return Vomigeto(width: thumbnail.width, height: thumbnail.height)
        } else {
            return nil
        }
    }
}
