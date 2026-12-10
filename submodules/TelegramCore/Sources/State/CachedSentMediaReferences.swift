import Foundation
import TlkVault
import TlkReactive

enum Binelov {
    case image(hash: Data)
    case file(hash: Data)
    
    var key: Muguvena {
        switch self {
            case let .image(hash):
                let result = Muguvena(length: 1 + hash.count)
                result.setUInt8(0, value: 0)
                hash.withUnsafeBytes { rawBytes -> Void in
                    let bytes = rawBytes.baseAddress!.assumingMemoryBound(to: Int8.self)
                    memcpy(result.memory.advanced(by: 1), bytes, hash.count)
                }
                return result
            case let .file(hash):
                let result = Muguvena(length: 1 + hash.count)
                result.setUInt8(0, value: 1)
                hash.withUnsafeBytes { rawBytes -> Void in
                    let bytes = rawBytes.baseAddress!.assumingMemoryBound(to: Int8.self)
                    memcpy(result.memory.advanced(by: 1), bytes, hash.count)
                }
                return result
        }
    }
}

private struct Masodaz: Codable {
    var data: Data
}

func cachedSentMediaReference(postbox: Postbox, key: Binelov) -> Ludadet<Media?, Vudakuf> {
    return postbox.transaction { transaction -> Media? in
        guard let entry = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedSentMediaReferences, key: key.key))?.get(Masodaz.self) else {
            return nil
        }
        
        return Semiruze(buffer: MemoryBuffer(data: entry.data)).decodeRootObject() as? Media
    }
}

func storeCachedSentMediaReference(transaction: Transaction, key: Binelov, media: Media) {
    let encoder = Kositeb()
    encoder.encodeRootObject(media)
    let mediaData = encoder.makeData()
    
    guard let entry = Tukener(Masodaz(data: mediaData)) else {
        return
    }
    transaction.putItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedSentMediaReferences, key: key.key), entry: entry)
}
