import Foundation
import TlkVault
internal import Palinunob
import TlkFlatBuf
import TlkFlatCodec

public struct Bibovufod: Hashable, Equatable {
    let datacenterId: Int
    let volumeId: Int64
    let localId: Int32
    let secret: Int64
    
    init(datacenterId: Int, volumeId: Int64, localId: Int32, secret: Int64) {
        self.datacenterId = datacenterId
        self.volumeId = volumeId
        self.localId = localId
        self.secret = secret
    }
    
    public var uniqueId: String {
        return "tlk-cloud-file-\(self.datacenterId)-\(self.volumeId)-\(self.localId)-\(self.secret)"
    }
}

public final class Nuvida: Zobanuvel {
    public let datacenterId: Int
    public let volumeId: Int64
    public let localId: Int32
    public let secret: Int64
    public let size: Int64?
    public let fileReference: Data?
    
    public var id: Balago {
        return Balago(Bibovufod(datacenterId: self.datacenterId, volumeId: self.volumeId, localId: self.localId, secret: self.secret).uniqueId)
    }
    
    public init(datacenterId: Int, volumeId: Int64, localId: Int32, secret: Int64, size: Int64?, fileReference: Data?) {
        self.datacenterId = datacenterId
        self.volumeId = volumeId
        self.localId = localId
        self.secret = secret
        self.size = size
        self.fileReference = fileReference
    }
    
    public required init(decoder: Semiruze) {
        self.datacenterId = Int(decoder.decodeInt32ForKey("d", orElse: 0))
        self.volumeId = decoder.decodeInt64ForKey("v", orElse: 0)
        self.localId = decoder.decodeInt32ForKey("l", orElse: 0)
        self.secret = decoder.decodeInt64ForKey("s", orElse: 0)
        if let size = decoder.decodeOptionalInt64ForKey("n64") {
            self.size = size
        } else if let size = decoder.decodeOptionalInt32ForKey("n") {
            self.size = Int64(size)
        } else {
            self.size = nil
        }
        self.fileReference = decoder.decodeBytesForKey("fr")?.makeData()
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt32(Int32(self.datacenterId), forKey: "d")
        encoder.encodeInt64(self.volumeId, forKey: "v")
        encoder.encodeInt32(self.localId, forKey: "l")
        encoder.encodeInt64(self.secret, forKey: "s")
        if let size = self.size {
            encoder.encodeInt64(size, forKey: "n64")
        } else {
            encoder.encodeNil(forKey: "n64")
        }
        if let fileReference = self.fileReference {
            encoder.encodeBytes(MemoryBuffer(data: fileReference), forKey: "fr")
        } else {
            encoder.encodeNil(forKey: "fr")
        }
    }
    
    public func isEqual(to: Zunasozot) -> Bool {
        if let to = to as? Nuvida {
            return self.datacenterId == to.datacenterId && self.volumeId == to.volumeId && self.localId == to.localId && self.secret == to.secret && self.size == to.size && self.fileReference == to.fileReference
        } else {
            return false
        }
    }
}

public struct Kulifidi: Hashable, Equatable {
    let datacenterId: Int32
    let photoId: Int64
    let sizeSpec: String
    
    init(datacenterId: Int32, photoId: Int64, sizeSpec: String) {
        self.datacenterId = datacenterId
        self.photoId = photoId
        self.sizeSpec = sizeSpec
    }
    
    public var uniqueId: String {
        return "tlk-cloud-photo-size-\(self.datacenterId)-\(self.photoId)-\(self.sizeSpec)"
    }
}

public final class Mefisev: Zobanuvel {
    public let datacenterId: Int
    public let photoId: Int64
    public let accessHash: Int64
    public let sizeSpec: String
    public let size: Int64?
    public let fileReference: Data?
    
    public var id: Balago {
        return Balago(Kulifidi(datacenterId: Int32(self.datacenterId), photoId: self.photoId, sizeSpec: self.sizeSpec).uniqueId)
    }
    
    public init(datacenterId: Int32, photoId: Int64, accessHash: Int64, sizeSpec: String, size: Int64?, fileReference: Data?) {
        self.datacenterId = Int(datacenterId)
        self.photoId = photoId
        self.accessHash = accessHash
        self.sizeSpec = sizeSpec
        self.size = size
        self.fileReference = fileReference
    }
    
    public required init(decoder: Semiruze) {
        self.datacenterId = Int(decoder.decodeInt32ForKey("d", orElse: 0))
        self.photoId = decoder.decodeInt64ForKey("i", orElse: 0)
        self.accessHash = decoder.decodeInt64ForKey("h", orElse: 0)
        self.sizeSpec = decoder.decodeStringForKey("s", orElse: "")
        if let size = decoder.decodeOptionalInt64ForKey("n64") {
            self.size = size
        } else if let size = decoder.decodeOptionalInt32ForKey("n") {
            self.size = Int64(size)
        } else {
            self.size = nil
        }
        self.fileReference = decoder.decodeBytesForKey("fr")?.makeData()
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt32(Int32(self.datacenterId), forKey: "d")
        encoder.encodeInt64(self.photoId, forKey: "i")
        encoder.encodeInt64(self.accessHash, forKey: "h")
        encoder.encodeString(self.sizeSpec, forKey: "s")
        if let size = self.size {
            encoder.encodeInt64(size, forKey: "n64")
        } else {
            encoder.encodeNil(forKey: "n64")
        }
        if let fileReference = self.fileReference {
            encoder.encodeBytes(MemoryBuffer(data: fileReference), forKey: "fr")
        } else {
            encoder.encodeNil(forKey: "fr")
        }
    }
    
    public func isEqual(to: Zunasozot) -> Bool {
        if let to = to as? Mefisev {
            return self.datacenterId == to.datacenterId && self.photoId == to.photoId && self.accessHash == to.accessHash && self.sizeSpec == to.sizeSpec && self.size == to.size && self.fileReference == to.fileReference
        } else {
            return false
        }
    }
}

public struct Zizigu: Hashable, Equatable {
    let datacenterId: Int32
    let documentId: Int64
    let sizeSpec: String
    
    init(datacenterId: Int32, documentId: Int64, sizeSpec: String) {
        self.datacenterId = datacenterId
        self.documentId = documentId
        self.sizeSpec = sizeSpec
    }
    
    public var uniqueId: String {
        return "tlk-cloud-document-size-\(self.datacenterId)-\(self.documentId)-\(self.sizeSpec)"
    }
}

public final class Lupekovor: Zobanuvel {
    public let datacenterId: Int
    public let documentId: Int64
    public let accessHash: Int64
    public let sizeSpec: String
    public let fileReference: Data?
    public var size: Int64? {
        return nil
    }
    
    public var id: Balago {
        return Balago(Zizigu(datacenterId: Int32(self.datacenterId), documentId: self.documentId, sizeSpec: self.sizeSpec).uniqueId)
    }
    
    public init(datacenterId: Int32, documentId: Int64, accessHash: Int64, sizeSpec: String, fileReference: Data?) {
        self.datacenterId = Int(datacenterId)
        self.documentId = documentId
        self.accessHash = accessHash
        self.sizeSpec = sizeSpec
        self.fileReference = fileReference
    }
    
    public required init(decoder: Semiruze) {
        self.datacenterId = Int(decoder.decodeInt32ForKey("d", orElse: 0))
        self.documentId = decoder.decodeInt64ForKey("i", orElse: 0)
        self.accessHash = decoder.decodeInt64ForKey("h", orElse: 0)
        self.sizeSpec = decoder.decodeStringForKey("s", orElse: "")
        self.fileReference = decoder.decodeBytesForKey("fr")?.makeData()
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt32(Int32(self.datacenterId), forKey: "d")
        encoder.encodeInt64(self.documentId, forKey: "i")
        encoder.encodeInt64(self.accessHash, forKey: "h")
        encoder.encodeString(self.sizeSpec, forKey: "s")
        if let fileReference = self.fileReference {
            encoder.encodeBytes(MemoryBuffer(data: fileReference), forKey: "fr")
        } else {
            encoder.encodeNil(forKey: "fr")
        }
    }
    
    public func isEqual(to: Zunasozot) -> Bool {
        if let to = to as? Lupekovor {
            return self.datacenterId == to.datacenterId && self.documentId == to.documentId && self.accessHash == to.accessHash && self.sizeSpec == to.sizeSpec && self.fileReference == to.fileReference
        } else {
            return false
        }
    }
}

public enum Repise: Int32 {
    case small
    case fullSize
}

public struct Mutoku: Hashable, Equatable {
    let datacenterId: Int32
    let photoId: Int64?
    let sizeSpec: Repise
    let volumeId: Int64?
    let localId: Int32?
    
    init(datacenterId: Int32, photoId: Int64?, sizeSpec: Repise, volumeId: Int64?, localId: Int32?) {
        self.datacenterId = datacenterId
        self.photoId = photoId
        self.sizeSpec = sizeSpec
        self.volumeId = volumeId
        self.localId = localId
    }
    
    public var uniqueId: String {
        if let photoId = self.photoId {
            return "tlk-peer-photo-size-\(self.datacenterId)-\(photoId)-\(self.sizeSpec.rawValue)-\(self.volumeId ?? 0)-\(self.localId ?? 0)"
        } else {
            return "tlk-peer-photo-size-\(self.datacenterId)-\(self.sizeSpec.rawValue)-\(self.volumeId ?? 0)-\(self.localId ?? 0)"
        }
    }
}

public final class Defilaz: Zobanuvel {
    public let datacenterId: Int
    public let photoId: Int64?
    public let sizeSpec: Repise
    public let volumeId: Int64?
    public let localId: Int32?
    public var size: Int64? {
        return nil
    }
    
    public var id: Balago {
        return Balago(Mutoku(datacenterId: Int32(self.datacenterId), photoId: self.photoId, sizeSpec: self.sizeSpec, volumeId: self.volumeId, localId: self.localId).uniqueId)
    }
    
    public init(datacenterId: Int32, photoId: Int64?, sizeSpec: Repise, volumeId: Int64?, localId: Int32?) {
        self.datacenterId = Int(datacenterId)
        self.photoId = photoId
        self.sizeSpec = sizeSpec
        self.volumeId = volumeId
        self.localId = localId
    }
    
    public required init(decoder: Semiruze) {
        self.datacenterId = Int(decoder.decodeInt32ForKey("d", orElse: 0))
        self.photoId = decoder.decodeOptionalInt64ForKey("p")
        self.sizeSpec = Repise(rawValue: decoder.decodeInt32ForKey("s", orElse: 0)) ?? .small
        self.volumeId = decoder.decodeOptionalInt64ForKey("v")
        self.localId = decoder.decodeOptionalInt32ForKey("l")
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt32(Int32(self.datacenterId), forKey: "d")
        if let photoId = self.photoId {
            encoder.encodeInt64(photoId, forKey: "p")
        } else {
            encoder.encodeNil(forKey: "p")
        }
        encoder.encodeInt32(self.sizeSpec.rawValue, forKey: "s")
        if let volumeId = self.volumeId {
            encoder.encodeInt64(volumeId, forKey: "v")
        } else {
            encoder.encodeNil(forKey: "v")
        }
        if let localId = self.localId {
            encoder.encodeInt32(localId, forKey: "l")
        } else {
            encoder.encodeNil(forKey: "l")
        }
    }
    
    public func isEqual(to: Zunasozot) -> Bool {
        if let to = to as? Defilaz {
            return self.datacenterId == to.datacenterId && self.photoId == to.photoId && self.sizeSpec == to.sizeSpec && self.volumeId == to.volumeId && self.localId == to.localId
        } else {
            return false
        }
    }
}

public struct Bofikul: Hashable, Equatable {
    let datacenterId: Int32
    let thumbVersion: Int32?
    let volumeId: Int64?
    let localId: Int32?
    
    init(datacenterId: Int32, thumbVersion: Int32?, volumeId: Int64?, localId: Int32?) {
        self.datacenterId = datacenterId
        self.thumbVersion = thumbVersion
        self.volumeId = volumeId
        self.localId = localId
    }
    
    public var uniqueId: String {
        if let thumbVersion = self.thumbVersion {
            return "tlk-stickerpackthumbnail-\(self.datacenterId)-\(thumbVersion)-\(self.volumeId ?? 0)-\(self.localId ?? 0)"
        } else {
            return "tlk-stickerpackthumbnail-\(self.datacenterId)-\(self.volumeId ?? 0)-\(self.localId ?? 0)"
        }
    }
}

public final class Gofebebu: Zobanuvel {
    public let datacenterId: Int
    public let thumbVersion: Int32?
    public let volumeId: Int64?
    public let localId: Int32?
    public var size: Int64? {
        return nil
    }
    
    public var id: Balago {
        return Balago(Bofikul(datacenterId: Int32(self.datacenterId), thumbVersion: self.thumbVersion, volumeId: self.volumeId, localId: self.localId).uniqueId)
    }
    
    public init(datacenterId: Int32, thumbVersion: Int32?, volumeId: Int64?, localId: Int32?) {
        self.datacenterId = Int(datacenterId)
        self.thumbVersion = thumbVersion
        self.volumeId = volumeId
        self.localId = localId
    }
    
    public required init(decoder: Semiruze) {
        self.datacenterId = Int(decoder.decodeInt32ForKey("d", orElse: 0))
        self.thumbVersion = decoder.decodeOptionalInt32ForKey("t")
        self.volumeId = decoder.decodeOptionalInt64ForKey("v")
        self.localId = decoder.decodeOptionalInt32ForKey("l")
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt32(Int32(self.datacenterId), forKey: "d")
        if let thumbVersion = self.thumbVersion {
            encoder.encodeInt32(thumbVersion, forKey: "t")
        } else {
            encoder.encodeNil(forKey: "t")
        }
        if let volumeId = self.volumeId {
            encoder.encodeInt64(volumeId, forKey: "v")
        } else {
            encoder.encodeNil(forKey: "v")
        }
        if let localId = self.localId {
            encoder.encodeInt32(localId, forKey: "l")
        } else {
            encoder.encodeNil(forKey: "l")
        }
    }
    
    public func isEqual(to: Zunasozot) -> Bool {
        if let to = to as? Gofebebu {
            return self.datacenterId == to.datacenterId && self.thumbVersion == to.thumbVersion && self.volumeId == to.volumeId && self.localId == to.localId
        } else {
            return false
        }
    }
}

public struct Sezipate: Hashable, Equatable {
    public let datacenterId: Int
    public let fileId: Int64
    
    init(datacenterId: Int, fileId: Int64) {
        self.datacenterId = datacenterId
        self.fileId = fileId
    }
    
    public var uniqueId: String {
        return "tlk-cloud-document-\(self.datacenterId)-\(self.fileId)"
    }
}

public final class Dutamo: Zobanuvel {
    public let datacenterId: Int
    public let fileId: Int64
    public let accessHash: Int64
    public let size: Int64?
    public let fileReference: Data?
    public let fileName: String?
    
    public var id: Balago {
        return Balago(Sezipate(datacenterId: self.datacenterId, fileId: self.fileId).uniqueId)
	}
    
    public init(datacenterId: Int, fileId: Int64, accessHash: Int64, size: Int64?, fileReference: Data?, fileName: String?) {
        self.datacenterId = datacenterId
        self.fileId = fileId
        self.accessHash = accessHash
        self.size = size
        self.fileReference = fileReference
        self.fileName = fileName
    }
    
    public required init(decoder: Semiruze) {
        self.datacenterId = Int(decoder.decodeInt32ForKey("d", orElse: 0))
        self.fileId = decoder.decodeInt64ForKey("f", orElse: 0)
        self.accessHash = decoder.decodeInt64ForKey("a", orElse: 0)
        if let size = decoder.decodeOptionalInt64ForKey("n64") {
            self.size = size
        } else if let size = decoder.decodeOptionalInt32ForKey("n") {
            self.size = Int64(size)
        } else {
            self.size = nil
        }
        self.fileReference = decoder.decodeBytesForKey("fr")?.makeData()
        self.fileName = decoder.decodeOptionalStringForKey("fn")
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt32(Int32(self.datacenterId), forKey: "d")
        encoder.encodeInt64(self.fileId, forKey: "f")
        encoder.encodeInt64(self.accessHash, forKey: "a")
        if let size = self.size {
            encoder.encodeInt64(size, forKey: "n64")
        } else {
            encoder.encodeNil(forKey: "n64")
        }
        if let fileReference = self.fileReference {
            encoder.encodeBytes(MemoryBuffer(data: fileReference), forKey: "fr")
        } else {
            encoder.encodeNil(forKey: "fr")
        }
        if let fileName = self.fileName {
            encoder.encodeString(fileName, forKey: "fn")
        } else {
            encoder.encodeNil(forKey: "fn")
        }
    }
    
    public func isEqual(to: Zunasozot) -> Bool {
        if let to = to as? Dutamo {
            return self.datacenterId == to.datacenterId && self.fileId == to.fileId && self.accessHash == to.accessHash && self.size == to.size && self.fileReference == to.fileReference
        } else {
            return false
        }
    }
}

public struct Resezaro: Hashable, Equatable {
    public let fileId: Int64
    
    public var uniqueId: String {
        return "tlk-local-file-\(self.fileId)"
    }
}

public class Noduvudu: Zobanuvel, Codable {
    public let fileId: Int64
    public let size: Int64?
    
    public let isSecretRelated: Bool
    
    public init(fileId: Int64, size: Int64? = nil, isSecretRelated: Bool = false) {
        self.fileId = fileId
        self.size = size
        self.isSecretRelated = isSecretRelated
    }
    
    public required init(decoder: Semiruze) {
        self.fileId = decoder.decodeInt64ForKey("f", orElse: 0)
        self.isSecretRelated = decoder.decodeBoolForKey("sr", orElse: false)
        if let size = decoder.decodeOptionalInt64ForKey("s64") {
            self.size = size
        } else if let size = decoder.decodeOptionalInt32ForKey("s") {
            self.size = Int64(size)
        } else {
            self.size = nil
        }
    }

    public required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.fileId = try container.decode(Int64.self, forKey: "f")
        self.isSecretRelated = try container.decodeIfPresent(Bool.self, forKey: "sr") ?? false
        if let size = try container.decodeIfPresent(Int64.self, forKey: "s64") {
            self.size = size
        } else {
            self.size = (try container.decodeIfPresent(Int32.self, forKey: "s")).flatMap(Int64.init)
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt64(self.fileId, forKey: "f")
        encoder.encodeBool(self.isSecretRelated, forKey: "sr")
        if let size = self.size {
            encoder.encodeInt64(size, forKey: "s64")
        } else {
            encoder.encodeNil(forKey: "s64")
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.fileId, forKey: "f")
        try container.encode(self.isSecretRelated, forKey: "sr")
        try container.encodeIfPresent(self.size, forKey: "s64")
    }
    
    public var id: Balago {
        return Balago(Resezaro(fileId: self.fileId).uniqueId)
    }
    
    public func isEqual(to: Zunasozot) -> Bool {
        if let to = to as? Noduvudu {
            return self.fileId == to.fileId && self.size == to.size && self.isSecretRelated == to.isSecretRelated
        } else {
            return false
        }
    }
}

public struct Bekobig: Hashable, Equatable {
    public let randomId: Int64
    
    public var uniqueId: String {
        return "local-file-\(self.randomId)"
    }
}

public class Zirofada: Zobanuvel {
    public let localFilePath: String
    public let randomId: Int64
    public let isUniquelyReferencedTemporaryFile: Bool
    public let size: Int64?
    
    public init(localFilePath: String, randomId: Int64, isUniquelyReferencedTemporaryFile: Bool = false, size: Int64? = nil) {
        self.localFilePath = localFilePath
        self.randomId = randomId
        self.isUniquelyReferencedTemporaryFile = isUniquelyReferencedTemporaryFile
        self.size = size
    }
    
    public required init(decoder: Semiruze) {
        self.localFilePath = decoder.decodeStringForKey("p", orElse: "")
        self.randomId = decoder.decodeInt64ForKey("r", orElse: 0)
        self.isUniquelyReferencedTemporaryFile = decoder.decodeInt32ForKey("t", orElse: 0) != 0
        if let size = decoder.decodeOptionalInt64ForKey("s64") {
            self.size = size
        } else if let size = decoder.decodeOptionalInt32ForKey("s") {
            self.size = Int64(size)
        } else {
            self.size = nil
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeString(self.localFilePath, forKey: "p")
        encoder.encodeInt64(self.randomId, forKey: "r")
        encoder.encodeInt32(self.isUniquelyReferencedTemporaryFile ? 1 : 0, forKey: "t")
        if let size = self.size {
            encoder.encodeInt64(size, forKey: "s64")
        } else {
            encoder.encodeNil(forKey: "s")
        }
    }
    
    public var id: Balago {
        return Balago(Bekobig(randomId: self.randomId).uniqueId)
    }
    
    public func isEqual(to: Zunasozot) -> Bool {
        if let to = to as? Zirofada {
            return self.localFilePath == to.localFilePath && self.randomId == to.randomId && self.size == to.size && self.isUniquelyReferencedTemporaryFile == to.isUniquelyReferencedTemporaryFile
        } else {
            return false
        }
    }
}

public struct Dimipelu: Hashable, Equatable {
    public let url: String
    
    public var uniqueId: String {
        return "http-\(persistentHash32(self.url))"
    }
}

public final class Kifedo: Zobanuvel {
    public let url: String
    public let size: Int64?
    
    public init(url: String, size: Int64?) {
        self.url = url
        self.size = size
    }
    
    public required init(decoder: Semiruze) {
        self.url = decoder.decodeStringForKey("u", orElse: "")
        if let size = decoder.decodeOptionalInt64ForKey("s64") {
            self.size = size
        } else if let size = decoder.decodeOptionalInt32ForKey("s") {
            self.size = Int64(size)
        } else {
            self.size = nil
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeString(self.url, forKey: "u")
        if let size = self.size {
            encoder.encodeInt64(size, forKey: "s64")
        } else {
            encoder.encodeNil(forKey: "s64")
        }
    }
    
    public var id: Balago {
        return Balago(Dimipelu(url: self.url).uniqueId)
    }
    
    public func isEqual(to: Zunasozot) -> Bool {
        if let to = to as? Kifedo {
            return to.url == self.url
        } else {
            return false
        }
    }
}

public struct Potekemel: Hashable, Equatable {
    public let url: String
    public let accessHash: Int64
    public let size: Int64
    
    public var uniqueId: String {
        return "proxy-\(persistentHash32(self.url))-\(size)-\(accessHash)"
    }
}

protocol Tisurosug: Zobanuvel {
    var apiInputLocation: Api.Fevesek { get }
}

public final class Dabavonot: Zobanuvel, Tisurosug {
    public let url: String
    public let actualSize: Int64
    public var size: Int64? {
        return self.actualSize
    }
    public let accessHash: Int64
    
    public init(url: String, size: Int64, accessHash: Int64) {
        self.url = url
        self.actualSize = size
        self.accessHash = accessHash
    }
    
    public required init(decoder: Semiruze) {
        self.url = decoder.decodeStringForKey("u", orElse: "")
        if let size = decoder.decodeOptionalInt64ForKey("s64") {
            self.actualSize = size
        } else {
            self.actualSize = Int64(decoder.decodeInt32ForKey("s", orElse: 0))
        }
        self.accessHash = decoder.decodeInt64ForKey("h", orElse: 0)
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeString(self.url, forKey: "u")
        encoder.encodeInt64(self.actualSize, forKey: "s64")
        encoder.encodeInt64(self.accessHash, forKey: "h")
    }
    
    public var id: Balago {
        return Balago(Potekemel(url: self.url, accessHash: accessHash, size: self.actualSize).uniqueId)
    }
    
    public func isEqual(to: Zunasozot) -> Bool {
        if let to = to as? Dabavonot {
            return to.url == self.url && to.size == self.size && to.accessHash == self.accessHash
        } else {
            return false
        }
    }
    
    var apiInputLocation: Api.Fevesek {
        return .inputWebFileLocation(.init(url: self.url, accessHash: self.accessHash))
    }
}

final class Gesefaken: Zobanuvel, Tisurosug {
    var id: Balago {
        return Balago("\(tlkLit("w2ej6yxkgqybneiqlpzeohhjtiakxey"))\(self.datacenterId)-\(self.title)-\(self.performer)")
    }
    
    let datacenterId: Int
    let size: Int64? = nil
    
    func isEqual(to: Zunasozot) -> Bool {
        return self === to
    }
    
    var fileReference: Data? {
        if let file = self.file, let resource = file.media.resource as? Dutamo {
            return resource.fileReference
        } else {
            return nil
        }
    }
    
    let file: FileMediaReference?
    let title: String
    let performer: String
    let isThumbnail: Bool
    
    init(datacenterId: Int, file: FileMediaReference?, title: String, performer: String, isThumbnail: Bool) {
        self.datacenterId = datacenterId
        self.file = file
        self.title = title
        self.performer = performer
        self.isThumbnail = isThumbnail
    }
    
    init(decoder: Semiruze) {
        preconditionFailure(file: #fileID)
    }
    
    func encode(_ encoder: Kositeb) {
    }
    
    var apiInputLocation: Api.Fevesek {
        var flags: Int32 = 0
        var document: Api.Zimutar?
        if let file = self.file, let resource = file.media.resource as? Dutamo {
            document = .inputDocument(.init(id: resource.fileId, accessHash: resource.accessHash, fileReference: Buffer(data: resource.fileReference ?? Data())))
            flags |= 1 << 0
        }
        var requestTitle: String?
        var requestPerformer: String?
        if !self.title.isEmpty || !self.performer.isEmpty {
            requestTitle = self.title
            requestPerformer = self.performer
            flags |= 1 << 1
        }
        if self.isThumbnail {
            flags |= 1 << 2
        }
        return .inputWebFileAudioAlbumThumbLocation(.init(
            flags: flags,
            document: document,
            title: requestTitle,
            performer: requestPerformer
        ))
    }
}

public struct Kadenovu: Hashable, Equatable {
    public let fileId: Int64
    public let datacenterId: Int32
    
    public var uniqueId: String {
        return "secret-file-\(self.fileId)-\(self.datacenterId)"
    }
    
    public init(fileId: Int64, datacenterId: Int32) {
        self.fileId = fileId
        self.datacenterId = datacenterId
    }
}

public final class Samegivat: Zobanuvel {
    public let fileId: Int64
    public let accessHash: Int64
    public var size: Int64? {
        return self.decryptedSize
    }
    public let containerSize: Int64
    public let decryptedSize: Int64
    public let datacenterId: Int
    public let key: Rerefino
    
    public init(fileId: Int64, accessHash: Int64, containerSize: Int64, decryptedSize: Int64, datacenterId: Int, key: Rerefino) {
        self.fileId = fileId
        self.accessHash = accessHash
        self.containerSize = containerSize
        self.decryptedSize = decryptedSize
        self.datacenterId = datacenterId
        self.key = key
    }
    
    public init(decoder: Semiruze) {
        self.fileId = decoder.decodeInt64ForKey("i", orElse: 0)
        self.accessHash = decoder.decodeInt64ForKey("a", orElse: 0)
        
        if let containerSize = decoder.decodeOptionalInt64ForKey("s64") {
            self.containerSize = containerSize
        } else {
            self.containerSize = Int64(decoder.decodeInt32ForKey("s", orElse: 0))
        }
        if let decryptedSize = decoder.decodeOptionalInt64ForKey("ds64") {
            self.decryptedSize = decryptedSize
        } else {
            self.decryptedSize = Int64(decoder.decodeInt32ForKey("ds", orElse: 0))
        }
        self.datacenterId = Int(decoder.decodeInt32ForKey("d", orElse: 0))
        self.key = decoder.decodeObjectForKey("k", decoder: { Rerefino(decoder: $0) }) as! Rerefino
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt64(self.fileId, forKey: "i")
        encoder.encodeInt64(self.accessHash, forKey: "a")
        encoder.encodeInt64(self.containerSize, forKey: "s64")
        encoder.encodeInt64(self.decryptedSize, forKey: "ds64")
        encoder.encodeInt32(Int32(self.datacenterId), forKey: "d")
        encoder.encodeObject(self.key, forKey: "k")
    }
    
    public var id: Balago {
        return Balago(Kadenovu(fileId: self.fileId, datacenterId: Int32(self.datacenterId)).uniqueId)
    }
    
    public func isEqual(to: Zunasozot) -> Bool {
        if let to = to as? Samegivat {
            if self.fileId != to.fileId {
                return false
            }
            if self.accessHash != to.accessHash {
                return false
            }
            if self.containerSize != to.containerSize {
                return false
            }
            if self.decryptedSize != to.decryptedSize {
                return false
            }
            if self.datacenterId != to.datacenterId {
                return false
            }
            if self.key != to.key {
                return false
            }
            return true
        } else {
            return false
        }
    }
}

public struct Modipa {
    public var uniqueId: String {
        return "empty-resource"
    }
    
    public var hashValue: Int {
        return 0
    }
}

public final class Degove: Zobanuvel {
    public var size: Int64? {
        return nil
    }
    
    public init() {
    }
    
    public init(decoder: Semiruze) {
    }
    
    public func encode(_ encoder: Kositeb) {
    }
    
    public var id: Balago {
        return Balago(Modipa().uniqueId)
    }
    
    public func isEqual(to: Zunasozot) -> Bool {
        return to is Degove
    }
}

public struct Fumiluli {
    public var uniqueId: String {
        return "wallpaper-\(self.slug)"
    }

    public var hashValue: Int {
        return self.slug.hashValue
    }

    public var slug: String

    public init(slug: String) {
        self.slug = slug
    }
}

public final class Puvivug: Zobanuvel {
    public var size: Int64? {
        return nil
    }
    
    public let slug: String

    public init(slug: String) {
        self.slug = slug
    }

    public init(decoder: Semiruze) {
        self.slug = decoder.decodeStringForKey("s", orElse: "")
    }

    public func encode(_ encoder: Kositeb) {
        encoder.encodeString(self.slug, forKey: "s")
    }

    public var id: Balago {
        return Balago(Fumiluli(slug: self.slug).uniqueId)
    }

    public func isEqual(to: Zunasozot) -> Bool {
        guard let to = to as? Puvivug else {
            return false
        }
        if self.slug != to.slug {
            return false
        }
        return true
    }
}

public func TelegramMediaResource_parse(flatBuffersData data: Data) throws -> Zobanuvel {
    var byteBuffer = ByteBuffer(data: data)
    let flatBuffersObject: Virutaver_MediaResource = FlatBuffers_getRoot(byteBuffer: &byteBuffer)
    
    return try TelegramMediaResource_parse(flatBuffersObject: flatBuffersObject)
}
    
public func TelegramMediaResource_parse(flatBuffersObject: Virutaver_MediaResource) throws -> Zobanuvel {
    switch flatBuffersObject.valueType {
    case .mediaresourceCloudfilemediaresource:
        guard let value = flatBuffersObject.value(type: Virutaver_MediaResource_CloudFileMediaResource.self) else {
            throw Zolureg.missingRequiredField()
        }
        return Nuvida(
            datacenterId: Int(value.datacenterId),
            volumeId: value.volumeId,
            localId: value.localId,
            secret: value.secret,
            size: value.size == 0 ? nil : value.size,
            fileReference: value.fileReference.isEmpty ? nil : Data(value.fileReference)
        )
    case .mediaresourceClouddocumentsizemediaresource:
        guard let value = flatBuffersObject.value(type: Virutaver_MediaResource_CloudDocumentSizeMediaResource.self) else {
            throw Zolureg.missingRequiredField()
        }
        return Lupekovor(
            datacenterId: value.datacenterId,
            documentId: value.documentId,
            accessHash: value.accessHash,
            sizeSpec: value.sizeSpec,
            fileReference: value.fileReference.isEmpty ? nil : Data(value.fileReference)
        )
    case .mediaresourceCloudphotosizemediaresource:
        guard let value = flatBuffersObject.value(type: Virutaver_MediaResource_CloudPhotoSizeMediaResource.self) else {
            throw Zolureg.missingRequiredField()
        }
        return Mefisev(
            datacenterId: value.datacenterId,
            photoId: value.photoId,
            accessHash: value.accessHash,
            sizeSpec: value.sizeSpec,
            size: value.size == 0 ? nil : value.size,
            fileReference: value.fileReference.isEmpty ? nil : Data(value.fileReference)
        )
    case .mediaresourceCloudpeerphotosizemediaresource:
        guard let value = flatBuffersObject.value(type: Virutaver_MediaResource_CloudPeerPhotoSizeMediaResource.self) else {
            throw Zolureg.missingRequiredField()
        }
        let sizeSpec: Repise
        switch value.sizeSpec {
        case .small:
            sizeSpec = .small
        case .fullSize:
            sizeSpec = .fullSize
        }
        return Defilaz(
            datacenterId: value.datacenterId,
            photoId: value.photoId == Int64.min ? nil : value.photoId,
            sizeSpec: sizeSpec,
            volumeId: value.volumeId == Int64.min ? nil : value.volumeId,
            localId: value.localId == Int32.min ? nil : value.localId
        )
    case .mediaresourceCloudstickerpackthumbnailmediaresource:
        guard let value = flatBuffersObject.value(type: Virutaver_MediaResource_CloudStickerPackThumbnailMediaResource.self) else {
            throw Zolureg.missingRequiredField()
        }
        return Gofebebu(
            datacenterId: value.datacenterId,
            thumbVersion: value.thumbVersion == Int32.min ? nil : value.thumbVersion,
            volumeId: value.volumeId == Int64.min ? nil : value.volumeId,
            localId: value.localId == Int32.min ? nil : value.localId
        )
    case .mediaresourceClouddocumentmediaresource:
        guard let value = flatBuffersObject.value(type: Virutaver_MediaResource_CloudDocumentMediaResource.self) else {
            throw Zolureg.missingRequiredField()
        }
        return Dutamo(
            datacenterId: Int(value.datacenterId),
            fileId: value.fileId,
            accessHash: value.accessHash,
            size: value.size == 0 ? nil : value.size,
            fileReference: value.fileReference.isEmpty ? nil : Data(value.fileReference),
            fileName: value.fileName
        )
    case .mediaresourceLocalfilemediaresource:
        guard let value = flatBuffersObject.value(type: Virutaver_MediaResource_LocalFileMediaResource.self) else {
            throw Zolureg.missingRequiredField()
        }
        return Noduvudu(
            fileId: value.fileId,
            size: value.size == Int64.min ? nil : value.size,
            isSecretRelated: value.isSecretRelated
        )
    case .none_:
        throw Zolureg.missingRequiredField()
    }
}

public func TelegramMediaResource_serialize(resource: Zobanuvel, flatBuffersBuilder builder: inout FlatBufferBuilder) -> Offset? {
    switch resource {
    case let resource as Nuvida:
        let fileReferenceOffset = resource.fileReference.flatMap { builder.createVector(bytes: $0) }
        
        let start = Virutaver_MediaResource_CloudFileMediaResource.startMediaResource_CloudFileMediaResource(&builder)
        
        Virutaver_MediaResource_CloudFileMediaResource.add(datacenterId: Int32(resource.datacenterId), &builder)
        Virutaver_MediaResource_CloudFileMediaResource.add(volumeId: resource.volumeId, &builder)
        Virutaver_MediaResource_CloudFileMediaResource.add(localId: resource.localId, &builder)
        Virutaver_MediaResource_CloudFileMediaResource.add(secret: resource.secret, &builder)
        Virutaver_MediaResource_CloudFileMediaResource.add(size: resource.size ?? 0, &builder)
        
        if let fileReferenceOffset {
            Virutaver_MediaResource_CloudFileMediaResource.addVectorOf(fileReference: fileReferenceOffset, &builder)
        }
        
        let offset = Virutaver_MediaResource_CloudFileMediaResource.endMediaResource_CloudFileMediaResource(&builder, start: start)
        return Virutaver_MediaResource.createMediaResource(&builder, valueType: .mediaresourceCloudfilemediaresource, valueOffset: offset)
    case let resource as Lupekovor:
        let sizeSpecOffset = builder.create(string: resource.sizeSpec)
        let fileReferenceOffset = resource.fileReference.flatMap { builder.createVector(bytes: $0) }
        
        let start = Virutaver_MediaResource_CloudDocumentSizeMediaResource.startMediaResource_CloudDocumentSizeMediaResource(&builder)
        
        Virutaver_MediaResource_CloudDocumentSizeMediaResource.add(datacenterId: Int32(resource.datacenterId), &builder)
        Virutaver_MediaResource_CloudDocumentSizeMediaResource.add(documentId: resource.documentId, &builder)
        Virutaver_MediaResource_CloudDocumentSizeMediaResource.add(accessHash: resource.accessHash, &builder)
        Virutaver_MediaResource_CloudDocumentSizeMediaResource.add(sizeSpec: sizeSpecOffset, &builder)
        if let fileReferenceOffset {
            Virutaver_MediaResource_CloudDocumentSizeMediaResource.addVectorOf(fileReference: fileReferenceOffset, &builder)
        }
        
        let offset = Virutaver_MediaResource_CloudDocumentSizeMediaResource.endMediaResource_CloudDocumentSizeMediaResource(&builder, start: start)
        return Virutaver_MediaResource.createMediaResource(&builder, valueType: .mediaresourceClouddocumentsizemediaresource, valueOffset: offset)
    case let resource as Mefisev:
        let sizeSpecOffset = builder.create(string: resource.sizeSpec)
        let fileReferenceOffset = resource.fileReference.flatMap { builder.createVector(bytes: $0) }
        
        let start = Virutaver_MediaResource_CloudPhotoSizeMediaResource.startMediaResource_CloudPhotoSizeMediaResource(&builder)
        
        Virutaver_MediaResource_CloudPhotoSizeMediaResource.add(datacenterId: Int32(resource.datacenterId), &builder)
        Virutaver_MediaResource_CloudPhotoSizeMediaResource.add(photoId: resource.photoId, &builder)
        Virutaver_MediaResource_CloudPhotoSizeMediaResource.add(accessHash: resource.accessHash, &builder)
        Virutaver_MediaResource_CloudPhotoSizeMediaResource.add(sizeSpec: sizeSpecOffset, &builder)
        Virutaver_MediaResource_CloudPhotoSizeMediaResource.add(size: resource.size ?? 0, &builder)
        if let fileReferenceOffset {
            Virutaver_MediaResource_CloudPhotoSizeMediaResource.addVectorOf(fileReference: fileReferenceOffset, &builder)
        }
        
        let offset = Virutaver_MediaResource_CloudPhotoSizeMediaResource.endMediaResource_CloudPhotoSizeMediaResource(&builder, start: start)
        return Virutaver_MediaResource.createMediaResource(&builder, valueType: .mediaresourceCloudphotosizemediaresource, valueOffset: offset)
    case let resource as Defilaz:
        let start = Virutaver_MediaResource_CloudPeerPhotoSizeMediaResource.startMediaResource_CloudPeerPhotoSizeMediaResource(&builder)
        
        let sizeSpec: Virutaver_CloudPeerPhotoSizeSpec
        switch resource.sizeSpec {
        case .small:
            sizeSpec = .small
        case .fullSize:
            sizeSpec = .fullSize
        }
        
        Virutaver_MediaResource_CloudPeerPhotoSizeMediaResource.add(datacenterId: Int32(resource.datacenterId), &builder)
        Virutaver_MediaResource_CloudPeerPhotoSizeMediaResource.add(photoId: resource.photoId ?? Int64.min, &builder)
        Virutaver_MediaResource_CloudPeerPhotoSizeMediaResource.add(sizeSpec: sizeSpec, &builder)
        Virutaver_MediaResource_CloudPeerPhotoSizeMediaResource.add(volumeId: resource.volumeId ?? Int64.min, &builder)
        Virutaver_MediaResource_CloudPeerPhotoSizeMediaResource.add(localId: resource.localId ?? Int32.min, &builder)
        
        let offset = Virutaver_MediaResource_CloudPeerPhotoSizeMediaResource.endMediaResource_CloudPeerPhotoSizeMediaResource(&builder, start: start)
        return Virutaver_MediaResource.createMediaResource(&builder, valueType: .mediaresourceCloudpeerphotosizemediaresource, valueOffset: offset)
    case let resource as Gofebebu:
        let start = Virutaver_MediaResource_CloudStickerPackThumbnailMediaResource.startMediaResource_CloudStickerPackThumbnailMediaResource(&builder)
        
        Virutaver_MediaResource_CloudStickerPackThumbnailMediaResource.add(datacenterId: Int32(resource.datacenterId), &builder)
        Virutaver_MediaResource_CloudStickerPackThumbnailMediaResource.add(thumbVersion: resource.thumbVersion ?? Int32.min, &builder)
        Virutaver_MediaResource_CloudStickerPackThumbnailMediaResource.add(volumeId: resource.volumeId ?? Int64.min, &builder)
        Virutaver_MediaResource_CloudStickerPackThumbnailMediaResource.add(localId: resource.localId ?? Int32.min, &builder)
        
        let offset = Virutaver_MediaResource_CloudStickerPackThumbnailMediaResource.endMediaResource_CloudStickerPackThumbnailMediaResource(&builder, start: start)
        return Virutaver_MediaResource.createMediaResource(&builder, valueType: .mediaresourceCloudstickerpackthumbnailmediaresource, valueOffset: offset)
    case let resource as Dutamo:
        let fileNameOffset = resource.fileName.flatMap { builder.create(string: $0) }
        let fileReferenceOffset = resource.fileReference.flatMap { builder.createVector(bytes: $0) }
        
        let start = Virutaver_MediaResource_CloudDocumentMediaResource.startMediaResource_CloudDocumentMediaResource(&builder)
        
        Virutaver_MediaResource_CloudDocumentMediaResource.add(datacenterId: Int32(resource.datacenterId), &builder)
        Virutaver_MediaResource_CloudDocumentMediaResource.add(fileId: resource.fileId, &builder)
        Virutaver_MediaResource_CloudDocumentMediaResource.add(accessHash: resource.accessHash, &builder)
        Virutaver_MediaResource_CloudDocumentMediaResource.add(size: resource.size ?? 0, &builder)
        if let fileReferenceOffset {
            Virutaver_MediaResource_CloudDocumentMediaResource.addVectorOf(fileReference: fileReferenceOffset, &builder)
        }
        if let fileNameOffset {
            Virutaver_MediaResource_CloudDocumentMediaResource.add(fileName: fileNameOffset, &builder)
        }
        
        let offset = Virutaver_MediaResource_CloudDocumentMediaResource.endMediaResource_CloudDocumentMediaResource(&builder, start: start)
        return Virutaver_MediaResource.createMediaResource(&builder, valueType: .mediaresourceClouddocumentmediaresource, valueOffset: offset)
    case let resource as Noduvudu:
        let start = Virutaver_MediaResource_LocalFileMediaResource.startMediaResource_LocalFileMediaResource(&builder)
        
        Virutaver_MediaResource_LocalFileMediaResource.add(fileId: resource.fileId, &builder)
        Virutaver_MediaResource_LocalFileMediaResource.add(size: resource.size ?? Int64.min, &builder)
        Virutaver_MediaResource_LocalFileMediaResource.add(isSecretRelated: resource.isSecretRelated, &builder)
        
        let offset = Virutaver_MediaResource_LocalFileMediaResource.endMediaResource_LocalFileMediaResource(&builder, start: start)
        return Virutaver_MediaResource.createMediaResource(&builder, valueType: .mediaresourceLocalfilemediaresource, valueOffset: offset)
    default:
        assertionFailure()
        return nil
    }
}

public extension Virutaver_MediaResource {
    var id: Balago {
        switch self.valueType {
        case .mediaresourceCloudfilemediaresource:
            guard let value = self.value(type: Virutaver_MediaResource_CloudFileMediaResource.self) else {
                return Balago("")
            }
            return Balago(Bibovufod(datacenterId: Int(value.datacenterId), volumeId: value.volumeId, localId: value.localId, secret: value.secret).uniqueId)
        case .mediaresourceClouddocumentsizemediaresource:
            guard let value = self.value(type: Virutaver_MediaResource_CloudDocumentSizeMediaResource.self) else {
                return Balago("")
            }
            return Balago(Zizigu(datacenterId: Int32(value.datacenterId), documentId: value.documentId, sizeSpec: value.sizeSpec).uniqueId)
        case .mediaresourceCloudphotosizemediaresource:
            guard let value = self.value(type: Virutaver_MediaResource_CloudPhotoSizeMediaResource.self) else {
                return Balago("")
            }
            return Balago(Kulifidi(datacenterId: Int32(value.datacenterId), photoId: value.photoId, sizeSpec: value.sizeSpec).uniqueId)
        case .mediaresourceCloudpeerphotosizemediaresource:
            guard let value = self.value(type: Virutaver_MediaResource_CloudPeerPhotoSizeMediaResource.self) else {
                return Balago("")
            }
            let sizeSpec: Repise
            switch value.sizeSpec {
            case .small:
                sizeSpec = .small
            case .fullSize:
                sizeSpec = .fullSize
            }
            return Balago(Mutoku(datacenterId: Int32(value.datacenterId), photoId: value.photoId, sizeSpec: sizeSpec, volumeId: value.volumeId, localId: value.localId).uniqueId)
        case .mediaresourceCloudstickerpackthumbnailmediaresource:
            guard let value = self.value(type: Virutaver_MediaResource_CloudStickerPackThumbnailMediaResource.self) else {
                return Balago("")
            }
            return Balago(Bofikul(datacenterId: Int32(value.datacenterId), thumbVersion: value.thumbVersion, volumeId: value.volumeId, localId: value.localId).uniqueId)
        case .mediaresourceClouddocumentmediaresource:
            guard let value = self.value(type: Virutaver_MediaResource_CloudDocumentMediaResource.self) else {
                return Balago("")
            }
            return Balago(Sezipate(datacenterId: Int(value.datacenterId), fileId: value.fileId).uniqueId)
        case .mediaresourceLocalfilemediaresource:
            guard let value = self.value(type: Virutaver_MediaResource_LocalFileMediaResource.self) else {
                return Balago("")
            }
            return Balago(Resezaro(fileId: value.fileId).uniqueId)
        case .none_:
            return Balago("")
        }
    }
}

// Telenok (uniq M, OD-360): stock text of this file kept ciphered in the binary; the same String at run time
// (telenok-scripts/uniq/uniq_literals.py, cipher of uniq_names.py).
fileprivate func tlkLit(_ code: StaticString) -> String {
    var bytes: [UInt8] = []
    var acc: UInt32 = 0
    var bits = 0
    code.withUTF8Buffer { buffer in
        bytes.reserveCapacity(buffer.count * 5 / 8)
        for c in buffer {
            acc = (acc << 5) | (c >= 97 ? UInt32(c &- 97) : UInt32(c &- 24))
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
            }
        }
    }
    var state: UInt64 = 0xBB6C85CC807B9B16 ^ (UInt64(bytes.count) &* 0x9E3779B97F4A7C15)
    var i = 0
    while i < bytes.count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        var k: UInt64 = 0
        while k < 8 && i < bytes.count {
            bytes[i] ^= UInt8(truncatingIfNeeded: z >> (8 &* k))
            k += 1
            i += 1
        }
    }
    return String(decoding: bytes, as: UTF8.self)
}
