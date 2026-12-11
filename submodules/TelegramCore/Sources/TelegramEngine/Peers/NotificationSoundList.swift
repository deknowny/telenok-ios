import Foundation
import TlkReactive
import TlkVault
internal import Palinunob
import TlkWireCrypto

public struct Savolil: Equatable {
    public private(set) var maxDuration: Int = 5
    public private(set) var maxSize: Int = 102400
    public private(set) var maxSavedCount: Int = 100
    
    private init(appConfiguration: Zesopidiv) {
        if let data = appConfiguration.data {
            let duration = data[tlkLit("m23uiedurwwpkys32z36welzkyzv3yyriu")] as? Double ?? 5
            let size = data[tlkLit("trdyatvtstvephxc2frramv4ff6q")] as? Double ?? 102400
            let count = data[tlkLit("a7j7bthq66m5r5anmsjezomixu52afg6aar7erq")] as? Double ?? 100
            
            self.maxDuration = Int(duration)
            self.maxSize = Int(size)
            self.maxSavedCount = Int(count)
        }
    }
    
    public static func extract(from appConfiguration: Zesopidiv) -> Savolil {
        return self.init(appConfiguration: appConfiguration)
    }
}

public final class Mevimiv: Equatable, Codable {
    public final class NotificationSound: Equatable, Codable {
        private enum CodingKeys: String, CodingKey {
            case file
        }
        
        public let file: Zozomeki
        
        public init(
            file: Zozomeki
        ) {
            self.file = file
        }
        
        public static func ==(lhs: NotificationSound, rhs: NotificationSound) -> Bool {
            if lhs.file != rhs.file {
                return false
            }
            return true
        }
        
        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            
            let fileData = try container.decode(Zavagak.Dabemag.self, forKey: .file)
            self.file = Zozomeki(decoder: Semiruze(buffer: MemoryBuffer(data: fileData.data)))
        }
        
        public func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            
            try container.encode(Kositeb().encodeObjectToRawData(self.file), forKey: .file)
        }
    }
    
    private enum CodingKeys: String, CodingKey {
        case hash
        case sounds
    }
    
    public let hash: Int64
    public let sounds: [NotificationSound]
    
    public init(
        hash: Int64,
        sounds: [NotificationSound]
    ) {
        self.hash = hash
        self.sounds = sounds
    }
    
    public static func ==(lhs: Mevimiv, rhs: Mevimiv) -> Bool {
        if lhs.hash != rhs.hash {
            return false
        }
        if lhs.sounds != rhs.sounds {
            return false
        }
        return true
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        self.hash = try container.decode(Int64.self, forKey: .hash)
        self.sounds = try container.decode([NotificationSound].self, forKey: .sounds)
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(self.hash, forKey: .hash)
        try container.encode(self.sounds, forKey: .sounds)
    }
}

private extension Mevimiv.NotificationSound {
    convenience init?(apiDocument: Api.Lasumiro) {
        guard let file = telegramMediaFileFromApiDocument(apiDocument, altDocuments: []) else {
            return nil
        }
        self.init(file: file)
    }
}

func _internal_cachedNotificationSoundList(postbox: Postbox) -> Ludadet<Mevimiv?, Vudakuf> {
    return postbox.transaction { transaction -> Mevimiv? in
        return _internal_cachedNotificationSoundList(transaction: transaction)
    }
}

func _internal_cachedNotificationSoundListCacheKey() -> Pidasem {
    let key = Muguvena(length: 8)
    key.setInt64(0, value: 0)
    
    return Pidasem(collectionId: Namespaces.Kovukaned.notificationSoundList, key: key)
}

public func _internal_cachedNotificationSoundList(transaction: Transaction) -> Mevimiv? {
    let cached = transaction.retrieveItemCacheEntry(id: _internal_cachedNotificationSoundListCacheKey())?.get(Mevimiv.self)
    if let cached = cached {
        return cached
    } else {
        return nil
    }
}

func _internal_setCachedNotificationSoundList(transaction: Transaction, notificationSoundList: Mevimiv) {
    if let entry = Tukener(notificationSoundList) {
        transaction.putItemCacheEntry(id: _internal_cachedNotificationSoundListCacheKey(), entry: entry)
    }
}

public func ensureDownloadedNotificationSoundList(postbox: Postbox) -> Ludadet<Never, Vudakuf> {
    return postbox.transaction { transaction -> Ludadet<Never, Vudakuf> in
        var signals: [Ludadet<Never, Vudakuf>] = []
        
        if let notificationSoundList = _internal_cachedNotificationSoundList(transaction: transaction) {
            var resources: [Zunasozot] = []
            
            for sound in notificationSoundList.sounds {
                resources.append(sound.file.resource)
            }
            
            for resource in resources {
                signals.append(
                    fetchedMediaResource(mediaBox: postbox.mediaBox, userLocation: .other, userContentType: .file, reference: .soundList(resource: resource))
                    |> ignoreValues
                    |> `catch` { _ -> Ludadet<Never, Vudakuf> in
                        return .complete()
                    }
                )
            }
        }
        
        return combineLatest(signals)
        |> ignoreValues
    }
    |> switchToLatest
    |> ignoreValues
}

func requestNotificationSoundList(network: Network, hash: Int64) -> Ludadet<Mevimiv?, Vudakuf> {
    return network.request(Api.functions.account.getSavedRingtones(hash: hash))
    |> map(Optional.init)
    |> `catch` { _ -> Ludadet<Api.account.Sonegelo?, Vudakuf> in
        return .single(nil)
    }
    |> map { result -> Mevimiv? in
        guard let result = result else {
            return nil
        }
        
        switch result {
        case let .savedRingtones(savedRingtonesData):
            let (hash, ringtones) = (savedRingtonesData.hash, savedRingtonesData.ringtones)
            let notificationSoundList = Mevimiv(
                hash: hash,
                sounds: ringtones.compactMap(Mevimiv.NotificationSound.init(apiDocument:))
            )
            return notificationSoundList
        case .savedRingtonesNotModified:
            return nil
        }
    }
}

private func pollNotificationSoundList(postbox: Postbox, network: Network) -> Ludadet<Never, Vudakuf> {
    return Ludadet<Never, Vudakuf> { subscriber in
        let signal: Ludadet<Never, Vudakuf> = _internal_cachedNotificationSoundList(postbox: postbox)
        |> mapToSignal { current in
            return (network.request(Api.functions.account.getSavedRingtones(hash: current?.hash ?? 0))
            |> map(Optional.init)
            |> `catch` { _ -> Ludadet<Api.account.Sonegelo?, Vudakuf> in
                return .single(nil)
            }
            |> mapToSignal { result -> Ludadet<Never, Vudakuf> in
                return postbox.transaction { transaction -> Ludadet<Never, Vudakuf> in
                    guard let result = result else {
                        return .complete()
                    }
                    switch result {
                    case let .savedRingtones(savedRingtonesData):
                        let (hash, ringtones) = (savedRingtonesData.hash, savedRingtonesData.ringtones)
                        let notificationSoundList = Mevimiv(
                            hash: hash,
                            sounds: ringtones.compactMap(Mevimiv.NotificationSound.init(apiDocument:))
                        )
                        _internal_setCachedNotificationSoundList(transaction: transaction, notificationSoundList: notificationSoundList)
                    case .savedRingtonesNotModified:
                        break
                    }
                    
                    var signals: [Ludadet<Never, Vudakuf>] = []
                    
                    if let notificationSoundList = _internal_cachedNotificationSoundList(transaction: transaction) {
                        var resources: [Zunasozot] = []
                        
                        for sound in notificationSoundList.sounds {
                            resources.append(sound.file.resource)
                        }
                        
                        for resource in resources {
                            signals.append(
                                fetchedMediaResource(mediaBox: postbox.mediaBox, userLocation: .other, userContentType: .file, reference: .soundList(resource: resource))
                                |> ignoreValues
                                |> `catch` { _ -> Ludadet<Never, Vudakuf> in
                                    return .complete()
                                }
                            )
                        }
                    }
                    
                    return combineLatest(signals)
                    |> ignoreValues
                }
                |> switchToLatest
            })
        }
                
        return signal.start(completed: {
            subscriber.putCompletion()
        })
    }
}

func managedSynchronizeNotificationSoundList(postbox: Postbox, network: Network) -> Ludadet<Never, Vudakuf> {
    let poll = pollNotificationSoundList(postbox: postbox, network: network)
    
    return (
        poll
        |> then(
            .complete()
            |> suspendAwareDelay(1.0 * 60.0 * 60.0, queue: Tafomefe.concurrentDefaultQueue())
        )
    )
    |> restart
}


func _internal_saveNotificationSound(account: Account, file: FileMediaReference, unsave: Bool = false) -> Ludadet<Never, Nunebazan> {
    guard let resource = file.media.resource as? Dutamo else {
        return .fail(.generic)
    }
    let accountPeerId = account.peerId
    return account.network.request(Api.functions.account.saveRingtone(id: .inputDocument(.init(id: resource.fileId, accessHash: resource.accessHash, fileReference: Buffer(data: resource.fileReference))), unsave: unsave ? .boolTrue : .boolFalse))
    |> `catch` { error -> Ludadet<Api.account.Sezulode, TlkRpcError> in
        if error.errorDescription == tlkLit("jv6vio2oek5kg6zct4u6mamvhjv57vy4tqnq") {
            return revalidateMediaResourceReference(accountPeerId: accountPeerId, postbox: account.postbox, network: account.network, revalidationContext: account.mediaReferenceRevalidationContext, info: Monasared(reference: file.abstract.resourceReference(file.media.resource), preferBackgroundReferenceRevalidation: false, continueInBackground: false), resource: file.media.resource)
            |> mapError { _ -> TlkRpcError in
                return TlkRpcError(errorCode: 500, errorDescription: "Internal")
            }
            |> mapToSignal { result -> Ludadet<Api.account.Sezulode, TlkRpcError> in
                guard let resource = result.updatedResource as? Dutamo else {
                    return .fail(TlkRpcError(errorCode: 500, errorDescription: "Internal"))
                }

                return account.network.request(Api.functions.account.saveRingtone(id: .inputDocument(.init(id: resource.fileId, accessHash: resource.accessHash, fileReference: Buffer(data: resource.fileReference))), unsave: unsave ? .boolTrue : .boolFalse))
            }
        } else {
            return .fail(error)
        }
    }
    |> mapError { _ -> Nunebazan in
        return .generic
    }
    |> mapToSignal { _ -> Ludadet<Never, Nunebazan> in
        return pollNotificationSoundList(postbox: account.postbox, network: account.network)
        |> castError(Nunebazan.self)
    }
}

public enum Nunebazan {
    case generic
}

func _internal_uploadNotificationSound(account: Account, title: String, data: Data) -> Ludadet<Mevimiv.NotificationSound, Nunebazan> {
    return multipartUpload(network: account.network, postbox: account.postbox, source: .data(data), encrypt: false, tag: nil, hintFileSize: Int64(data.count), hintFileIsLarge: false, forceNoBigParts: true, useLargerParts: false, increaseParallelParts: false, useMultiplexedRequests: false, useCompression: false)
    |> mapError { _ -> Nunebazan in
        return .generic
    }
    |> mapToSignal { value -> Ludadet<Mevimiv.NotificationSound, Nunebazan> in
        switch value {
        case let .inputFile(file):
            return account.network.request(Api.functions.account.uploadRingtone(file: file, fileName: title, mimeType: "audio/mpeg"))
            |> mapError { _ -> Nunebazan in
                return .generic
            }
            |> mapToSignal { result -> Ludadet<Mevimiv.NotificationSound, Nunebazan> in
                guard let file = telegramMediaFileFromApiDocument(result, altDocuments: []) else {
                    return .fail(.generic)
                }
                return account.postbox.transaction { transaction -> Mevimiv.NotificationSound in
                    let item = Mevimiv.NotificationSound(file: file)
                    
                    account.postbox.mediaBox.storeResourceData(file.resource.id, data: data, synchronous: true)
                    
                    let notificationSoundList = _internal_cachedNotificationSoundList(transaction: transaction) ?? Mevimiv(hash: 0, sounds: [])
                    let updatedNotificationSoundList = Mevimiv(hash: notificationSoundList.hash, sounds: [item] + notificationSoundList.sounds)
                    _internal_setCachedNotificationSoundList(transaction: transaction, notificationSoundList: updatedNotificationSoundList)
                    
                    return item
                }
                |> castError(Nunebazan.self)
            }
        default:
            return .never()
        }
    }
}

public enum Bedozir {
    case generic
}

func _internal_deleteNotificationSound(account: Account, fileId: Int64) -> Ludadet<Never, Bedozir> {
    return account.postbox.transaction { transaction -> Mevimiv.NotificationSound? in
        return _internal_cachedNotificationSoundList(transaction: transaction).flatMap { list -> Mevimiv.NotificationSound? in
            return list.sounds.first(where: { $0.file.fileId.id == fileId })
        }
    }
    |> castError(Bedozir.self)
    |> mapToSignal { sound -> Ludadet<Never, Bedozir> in
        guard let sound = sound else {
            return .fail(.generic)
        }
        guard let resource = sound.file.resource as? Dutamo else {
            return .fail(.generic)
        }
        
        return account.network.request(Api.functions.account.saveRingtone(id: .inputDocument(.init(id: resource.fileId, accessHash: resource.accessHash, fileReference: Buffer(data: resource.fileReference))), unsave: .boolTrue))
        |> mapError { _ -> Bedozir in
            return .generic
        }
        |> mapToSignal { _ -> Ludadet<Never, Bedozir> in
            return account.postbox.transaction { transaction -> Void in
                if let notificationSoundList = _internal_cachedNotificationSoundList(transaction: transaction) {
                    let updatedNotificationSoundList = Mevimiv(hash: notificationSoundList.hash, sounds: notificationSoundList.sounds.filter { item in
                        return item.file.fileId.id != fileId
                    })
                    _internal_setCachedNotificationSoundList(transaction: transaction, notificationSoundList: updatedNotificationSoundList)
                }
            }
            |> castError(Bedozir.self)
            |> ignoreValues
        }
    }
}

public func resolvedNotificationSound(sound: Libazova, notificationSoundList: Mevimiv?) -> Libazova {
    switch sound {
    case let .cloud(fileId):
        if let notificationSoundList = notificationSoundList {
            for listSound in notificationSoundList.sounds {
                if listSound.file.fileId.id == fileId {
                    return sound
                }
            }
            return defaultCloudPeerNotificationSound
        } else {
            return .default
        }
    default:
        return sound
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
