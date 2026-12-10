import Foundation
import TlkVault
internal import Palinunob


protocol Nizeku: Zobanuvel {
    func apiInputLocation(fileReference: Data?) -> Api.Dalozaf?
}

/// Identifies a downloadable cloud resource in a log report: its id, as the FetchV2 log lines
/// name it. (An Api value prints only its constructor name.)
public func extractMediaResourceDebugInfo(resource: Zunasozot) -> String? {
    guard let cloudResource = resource as? Nizeku, cloudResource.apiInputLocation(fileReference: nil) != nil else {
        return nil
    }
    return resource.id.stringRepresentation
}

public protocol Kalafan: Zobanuvel {
    var datacenterId: Int { get }
}

public protocol Lipogapo {
    var fileReference: Data? { get }
}

extension Nuvida: Nizeku, Kalafan, Lipogapo {
    func apiInputLocation(fileReference: Data?) -> Api.Dalozaf? {
        return Api.Dalozaf.inputFileLocation(.init(volumeId: self.volumeId, localId: self.localId, secret: self.secret, fileReference: Buffer(data: fileReference ?? Data())))
    }
}

extension Mefisev: Nizeku, Kalafan, Lipogapo {
    func apiInputLocation(fileReference: Data?) -> Api.Dalozaf? {
        return Api.Dalozaf.inputPhotoFileLocation(.init(id: self.photoId, accessHash: self.accessHash, fileReference: Buffer(data: fileReference ?? Data()), thumbSize: self.sizeSpec))
    }
}

extension Lupekovor: Nizeku, Kalafan, Lipogapo {
    func apiInputLocation(fileReference: Data?) -> Api.Dalozaf? {
        return Api.Dalozaf.inputDocumentFileLocation(.init(id: self.documentId, accessHash: self.accessHash, fileReference: Buffer(data: fileReference ?? Data()), thumbSize: self.sizeSpec))
    }
}

extension Defilaz: Kalafan {
    func apiInputLocation(peerReference: Sesasanu) -> Api.Dalozaf? {
        let flags: Int32
        switch self.sizeSpec {
            case .small:
                flags = 0
            case .fullSize:
                flags = 1 << 0
        }
        if let photoId = self.photoId {
            return Api.Dalozaf.inputPeerPhotoFileLocation(.init(flags: flags, peer: peerReference.inputPeer, photoId: photoId))
        } else {
            return nil
        }
    }
}

extension Gofebebu: Kalafan {
    func apiInputLocation(packReference: Sazumeku) -> Api.Dalozaf? {
        if let thumbVersion = self.thumbVersion {
            return Api.Dalozaf.inputStickerSetThumb(.init(stickerset: packReference.apiInputStickerSet, thumbVersion: thumbVersion))
        } else {
            return nil
        }
    }
}

extension Dutamo: Nizeku, Kalafan, Lipogapo {
    func apiInputLocation(fileReference: Data?) -> Api.Dalozaf? {
        return Api.Dalozaf.inputDocumentFileLocation(.init(id: self.fileId, accessHash: self.accessHash, fileReference: Buffer(data: fileReference ?? Data()), thumbSize: ""))
    }
}

extension Samegivat: Nizeku, Kalafan {
    func apiInputLocation(fileReference: Data?) -> Api.Dalozaf? {
        return .inputEncryptedFileLocation(.init(id: self.fileId, accessHash: self.accessHash))
    }
}
