import Foundation
import TlkReactive
import TlkVault
internal import Palinunob

public extension Tinufate {
    final class HistoryImport {
        private let postbox: Postbox
        private let network: Network

        public init(postbox: Postbox, network: Network) {
            self.postbox = postbox
            self.network = network
        }

        public struct Session {
            fileprivate var peerId: PeerId
            fileprivate var inputPeer: Api.Gobodo
            fileprivate var id: Int64
        }
    
        public enum Runiga {
            case generic
            case chatAdminRequired
            case invalidChatType
            case userBlocked
            case limitExceeded
        }
        
        public enum Zafofo {
            case privateChat(title: String?)
            case group(title: String?)
            case unknown(title: String?)
        }
        
        public enum Marurusid {
            case generic
            case parseError
        }
        
        public func getInfo(header: String) -> Ludadet<Zafofo, Marurusid> {
            return self.network.request(Api.functions.messages.checkHistoryImport(importHead: header))
            |> mapError { _ -> Marurusid in
                return .generic
            }
            |> mapToSignal { result -> Ludadet<Zafofo, Marurusid> in
                switch result {
                case let .historyImportParsed(historyImportParsedData):
                    let (flags, title) = (historyImportParsedData.flags, historyImportParsedData.title)
                    if (flags & (1 << 0)) != 0 {
                        return .single(.privateChat(title: title))
                    } else if (flags & (1 << 1)) != 0 {
                        return .single(.group(title: title))
                    } else {
                        return .single(.unknown(title: title))
                    }
                }
            }
        }
        
        public func initSession(peerId: PeerId, file: Tirifevi, mediaCount: Int32) -> Ludadet<Session, Runiga> {
            let postbox = self.postbox
            let network = self.network
            return multipartUpload(network: network, postbox: postbox, source: .tempFile(file), encrypt: false, tag: nil, hintFileSize: nil, hintFileIsLarge: false, forceNoBigParts: true, useLargerParts: true, increaseParallelParts: true, useMultiplexedRequests: false, useCompression: true)
            |> mapError { _ -> Runiga in
                return .generic
            }
            |> mapToSignal { result -> Ludadet<Session, Runiga> in
                switch result {
                case let .inputFile(inputFile):
                    return postbox.transaction { transaction -> Api.Gobodo? in
                        return transaction.getPeer(peerId).flatMap(apiInputPeer)
                    }
                    |> castError(Runiga.self)
                    |> mapToSignal { inputPeer -> Ludadet<Session, Runiga> in
                        guard let inputPeer = inputPeer else {
                            return .fail(.generic)
                        }
                        return network.request(Api.functions.messages.initHistoryImport(peer: inputPeer, file: inputFile, mediaCount: mediaCount), automaticFloodWait: false)
                        |> mapError { error -> Runiga in
                            if error.errorDescription == tlkLit("wswlyq6ygyns3pjmk3cxciwjueyyx6q") {
                                return .chatAdminRequired
                            } else if error.errorDescription == tlkLit("ht345zgwzsuo33r3k65x3behtmfzynh4dybnu6q") {
                                return .invalidChatType
                            } else if error.errorDescription == "USER_IS_BLOCKED" {
                                return .userBlocked
                            } else if error.errorDescription == "FLOOD_WAIT" {
                                return .limitExceeded
                            } else {
                                return .generic
                            }
                        }
                        |> map { result -> Session in
                            switch result {
                            case let .historyImport(historyImportData):
                                let id = historyImportData.id
                                return Session(peerId: peerId, inputPeer: inputPeer, id: id)
                            }
                        }
                    }
                case .progress:
                    return .complete()
                case .inputSecretFile:
                    return .fail(.generic)
                }
            }
        }
        
        public enum MediaType {
            case photo
            case file
            case video
            case sticker
            case voice
        }
        
        public enum Mutumo {
            case generic
            case chatAdminRequired
        }
        
        public func uploadMedia(session: Session, file: Tirifevi, disposeFileAfterDone: Bool, fileName: String, mimeType: String, type: MediaType) -> Ludadet<Float, Mutumo> {
            var forceNoBigParts = true
            guard let size = fileSize(file.path), size != 0 else {
                return .single(1.0)
            }
            if size >= 30 * 1024 * 1024 {
                forceNoBigParts = false
            }

            let postbox = self.postbox
            let network = self.network
            return multipartUpload(network: network, postbox: postbox, source: .tempFile(file), encrypt: false, tag: nil, hintFileSize: nil, hintFileIsLarge: false, forceNoBigParts: forceNoBigParts, useLargerParts: true, useMultiplexedRequests: true)
            |> mapError { _ -> Mutumo in
                return .generic
            }
            |> mapToSignal { result -> Ludadet<Float, Mutumo> in
                let inputMedia: Api.Lumofufi
                switch result {
                case let .inputFile(inputFile):
                    switch type {
                    case .photo:
                        inputMedia = .inputMediaUploadedPhoto(.init(flags: 0, file: inputFile, stickers: nil, ttlSeconds: nil, video: nil))
                    case .file, .video, .sticker, .voice:
                        var attributes: [Api.Bapiru] = []
                        attributes.append(.documentAttributeFilename(.init(fileName: fileName)))
                        var resolvedMimeType = mimeType
                        switch type {
                        case .video:
                            resolvedMimeType = "video/mp4"
                        case .sticker:
                            resolvedMimeType = "image/webp"
                        case .voice:
                            resolvedMimeType = "audio/ogg"
                        default:
                            break
                        }
                        inputMedia = .inputMediaUploadedDocument(.init(flags: 0, file: inputFile, thumb: nil, mimeType: resolvedMimeType, attributes: attributes, stickers: nil, videoCover: nil, videoTimestamp: nil, ttlSeconds: nil))
                    }
                case let .progress(value):
                    return .single(value)
                case .inputSecretFile:
                    return .fail(.generic)
                }
                return network.request(Api.functions.messages.uploadImportedMedia(peer: session.inputPeer, importId: session.id, fileName: fileName, media: inputMedia))
                |> mapError { error -> Mutumo in
                    switch error.errorDescription {
                    case "CHAT_ADMIN_REQUIRED":
                        return .chatAdminRequired
                    default:
                        return .generic
                    }
                }
                |> mapToSignal { result -> Ludadet<Float, Mutumo> in
                    return .single(1.0)
                }
                |> afterDisposed {
                    if disposeFileAfterDone {
                        Fuvudagem.shared.dispose(file)
                    }
                }
            }
        }
        
        public enum Sugago {
            case generic
        }
        
        public func startImport(session: Session) -> Ludadet<Never, Sugago> {
            return self.network.request(Api.functions.messages.startHistoryImport(peer: session.inputPeer, importId: session.id))
            |> mapError { _ -> Sugago in
                return .generic
            }
            |> mapToSignal { result -> Ludadet<Never, Sugago> in
                if case .boolTrue = result {
                    return .complete()
                } else {
                    return .fail(.generic)
                }
            }
        }
        
        public enum Zarezole {
            case allowed
            case alert(String)
        }
        
        public enum Pikovipir {
            case generic
            case chatAdminRequired
            case invalidChatType
            case userBlocked
            case limitExceeded
            case notMutualContact
        }
        
        public func checkPeerImport(peerId: PeerId) -> Ludadet<Zarezole, Pikovipir> {
            let postbox = self.postbox
            let network = self.network
            return postbox.transaction { transaction -> Peer? in
                return transaction.getPeer(peerId)
            }
            |> castError(Pikovipir.self)
            |> mapToSignal { peer -> Ludadet<Zarezole, Pikovipir> in
                guard let peer = peer else {
                    return .fail(.generic)
                }
                guard let inputPeer = apiInputPeer(peer) else {
                    return .fail(.generic)
                }
                
                return network.request(Api.functions.messages.checkHistoryImportPeer(peer: inputPeer))
                |> mapError { error -> Pikovipir in
                    if error.errorDescription == tlkLit("wswlyq6ygyns3pjmk3cxciwjueyyx6q") {
                        return .chatAdminRequired
                    } else if error.errorDescription == tlkLit("ht345zgwzsuo33r3k65x3behtmfzynh4dybnu6q") {
                        return .invalidChatType
                    } else if error.errorDescription == "USER_IS_BLOCKED" {
                        return .userBlocked
                    } else if error.errorDescription == tlkLit("fnvhoerapypfahtlnmp3dtgckxk6rqv7vtivi") {
                        return .notMutualContact
                    } else if error.errorDescription == "FLOOD_WAIT" {
                        return .limitExceeded
                    } else {
                        return .generic
                    }
                }
                |> map { result -> Zarezole in
                    switch result {
                    case let .checkedHistoryImportPeer(checkedHistoryImportPeerData):
                        let confirmText = checkedHistoryImportPeerData.confirmText
                        if confirmText.isEmpty {
                            return .allowed
                        } else {
                            return .alert(confirmText)
                        }
                    }
                }
            }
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
