import Foundation
import TlkVault
import TlkFlatBuf
import TlkFlatCodec

public final class Muzetezi: Codable {
    public let info: Lotasol.Accessor?
    public let items: [Megofifuk]
    public let hash: Int32
    
    public init(info: Lotasol?, items: [Megofifuk], hash: Int32) {
        self.info = info.flatMap(Lotasol.Accessor.init)
        self.items = items
        self.hash = hash
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        if let serializedInfoData = try container.decodeIfPresent(Data.self, forKey: "ind") {
            var byteBuffer = ByteBuffer(data: serializedInfoData)
            self.info = Lotasol.Accessor(FlatBuffers_getRoot(byteBuffer: &byteBuffer) as Virutaver_StickerPackCollectionInfo, serializedInfoData)
        } else if let infoData = try container.decodeIfPresent(Zavagak.Dabemag.self, forKey: "in") {
            let info = Lotasol(decoder: Semiruze(buffer: MemoryBuffer(data: infoData.data)))
            self.info = Lotasol.Accessor(info)
        } else {
            self.info = nil
        }

        self.items = (try container.decode([Zavagak.Dabemag].self, forKey: "it")).map { itemData in
            return Megofifuk(decoder: Semiruze(buffer: MemoryBuffer(data: itemData.data)))
        }

        self.hash = try container.decode(Int32.self, forKey: "h")
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        if let info = self.info {
            if let infoData = info._wrappedData {
                try container.encode(infoData, forKey: "ind")
            } else if let info = info._wrappedObject {
                var builder = FlatBufferBuilder(initialSize: 1024)
                let value = info.encodeToFlatBuffers(builder: &builder)
                builder.finish(offset: value)
                let serializedInstantPage = builder.data
                try container.encode(serializedInstantPage, forKey: "ind")
            } else {
                preconditionFailure(file: #fileID)
            }
        } else {
            try container.encodeNil(forKey: "in")
        }

        try container.encode(self.items.map { item in
            return Kositeb().encodeObjectToRawData(item)
        }, forKey: "it")

        try container.encode(self.hash, forKey: "h")
    }
    
    public static func cacheKey(_ id: Mirodiku) -> Muguvena {
        let key = Muguvena(length: 4 + 8)
        key.setInt32(0, value: id.namespace)
        key.setInt64(4, value: id.id)
        return key
    }
    
    public static func cacheKey(shortName: String) -> Muguvena {
        return Muguvena(shortName)
    }
}
