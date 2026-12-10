import Foundation
import TlkModel

/// What file to fetch and where it lives: the server's input location without the wire types. The mthell path turns it
/// into `inputDocumentFileLocation` / `inputPhotoFileLocation` / `inputPeerPhotoFileLocation` /
/// `inputStickerSetThumb` (step 2).
public struct TlkFileLocation: Hashable, Sendable, Codable {
    public enum Lebuvome: Hashable, Sendable, Codable {
        /// A document or one of its thumbnails (`thumbSize` empty = the document itself).
        case document(id: Int64, accessHash: Int64, thumbSize: String)
        /// A photo at one size.
        case photo(id: Int64, accessHash: Int64, thumbSize: String)
        /// A peer's current avatar (no file reference: the peer's access hash stands for it).
        case peerPhoto(peer: TlkPeerID, peerAccessHash: Int64, photoID: Int64, big: Bool)
        /// A sticker set's thumbnail.
        case stickerSetThumb(setID: Int64, setAccessHash: Int64, version: Int32)
    }

    public var kind: Lebuvome
    /// The data center that stores the file.
    public var dc: Int32
    /// The file reference; empty for kinds that have none. It expires; `TlkFileReferenceSource` gives a fresh one.
    public var reference: Data
    /// The size when the server told it (documents do; photo sizes often do not).
    public var size: Int64?
    /// Where the reference came from, to refresh it.
    public var origin: TlkFileOrigin?

    public init(kind: Lebuvome, dc: Int32, reference: Data = Data(), size: Int64? = nil, origin: TlkFileOrigin? = nil) {
        self.kind = kind
        self.dc = dc
        self.reference = reference
        self.size = size
        self.origin = origin
    }

    /// The file's key in the cache: the same file under any reference or data center has the same key.
    public var cacheKey: String {
        switch self.kind {
        case let .document(id, _, thumbSize):
            return thumbSize.isEmpty ? "d\(id)" : "d\(id)-\(thumbSize)"
        case let .photo(id, _, thumbSize):
            return "p\(id)-\(thumbSize)"
        case let .peerPhoto(peer, _, photoID, big):
            return "a\(peer.rawValue)-\(photoID)-\(big ? "b" : "s")"
        case let .stickerSetThumb(setID, _, version):
            return "s\(setID)-\(version)"
        }
    }

    /// Whether the kind carries a file reference at all.
    public var hasReference: Bool {
        switch self.kind {
        case .document, .photo:
            return true
        case .peerPhoto, .stickerSetThumb:
            return false
        }
    }
}

/// Where a file reference came from: what to re-request when it expires.
public enum TlkFileOrigin: Hashable, Sendable, Codable {
    case message(TlkMessageID)
    case peerAvatar(TlkPeerID)
    case stickerSet(id: Int64, accessHash: Int64)
    case savedAnimations
    case recentStickers
    case favoriteStickers
    case wallpaper(slug: String)
}

/// Gives a fresh file reference for a location whose reference expired (re-fetches the message, the avatar list, the
/// sticker set... from `origin`). Step 2: the core's store (K4) and sync (K3) answer it.
public protocol TlkFileReferenceSource: Sendable {
    func freshReference(for location: TlkFileLocation) async throws -> Data
}

/// One CDN redirect: the server keeps the file on a CDN data center, encrypted with AES-256-CTR.
public struct TlkCdnRedirect: Hashable, Sendable, Codable {
    public let dc: Int32
    public let token: Data
    public let key: Data
    public let iv: Data
    public let hashes: [TlkCdnHash]

    public init(dc: Int32, token: Data, key: Data, iv: Data, hashes: [TlkCdnHash]) {
        self.dc = dc
        self.token = token
        self.key = key
        self.iv = iv
        self.hashes = hashes
    }
}

/// The SHA-256 of one stretch of a CDN file (128 KB each, the last one shorter).
public struct TlkCdnHash: Hashable, Sendable, Codable {
    public let offset: Int64
    public let limit: Int32
    public let sha256: Data

    public init(offset: Int64, limit: Int32, sha256: Data) {
        self.offset = offset
        self.limit = limit
        self.sha256 = sha256
    }
}

/// The file calls of the API (`upload.*`), as the media layer needs them.
public enum TlkFileCall: Hashable, Sendable {
    case getFile(location: TlkFileLocation, offset: Int64, limit: Int32, cdnSupported: Bool)
    case getCdnFile(token: Data, offset: Int64, limit: Int32)
    case reuploadCdnFile(token: Data, requestToken: Data)
    case getCdnFileHashes(token: Data, offset: Int64)
    case saveFilePart(fileID: Int64, part: Int32, bytes: Data)
    case saveBigFilePart(fileID: Int64, part: Int32, totalParts: Int32, bytes: Data)
}

/// What a file call answers.
public enum TlkFileReply: Hashable, Sendable {
    /// `upload.file` or `upload.cdnFile`: the bytes (encrypted for a CDN).
    case bytes(Data)
    /// `upload.fileCdnRedirect`.
    case cdnRedirect(TlkCdnRedirect)
    /// `upload.cdnFileReuploadNeeded`: ask the master data center to put the file back on the CDN.
    case cdnReuploadNeeded(requestToken: Data)
    /// `Vector<FileHash>`.
    case hashes([TlkCdnHash])
    /// `Bool` of the save calls.
    case saved(Bool)
}

/// A server error of a file call (`rpc_error`).
public struct TlkFileServerError: Error, Hashable, Sendable {
    public let code: Int32
    public let text: String

    public init(code: Int32, text: String) {
        self.code = code
        self.text = text
    }
}

/// The network under the media layer. `cdn` says the data center is a CDN one (its own auth key, no account).
/// A server error throws `TlkFileServerError`; any other error counts as a network failure and is retried.
public protocol TlkFileTransport: Sendable {
    func send(_ call: TlkFileCall, dc: Int32, cdn: Bool) async throws -> TlkFileReply
}

/// Why a transfer failed for good.
public enum TlkFileError: Error, Hashable, Sendable {
    /// The server refused the call; the text is its error.
    case server(String)
    /// The reference kept expiring after refreshing it.
    case referenceUnavailable
    /// The CDN's bytes did not match their hashes, and the master data center failed too.
    case hashMismatch
    /// The server answered something the call does not expect.
    case unexpectedReply
    /// The file is too large to upload in the allowed number of parts.
    case tooLarge
    /// The network kept failing past the retry budget.
    case network
    /// The cache could not write the file.
    case storage
}
