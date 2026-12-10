import Foundation
import TlkVault
import TlkReactive
internal import Palinunob
import TlkWireCrypto

public enum Gasumetal {
    case generic
}

public func revalidatedMusic<T>(account: Account, file: FileMediaReference, signal: @escaping (Dutamo) -> Ludadet<T, TlkRpcError>) -> Ludadet<T, TlkRpcError> {
    guard let resource = file.media.resource as? Dutamo else {
        return .fail(TlkRpcError(errorCode: 500, errorDescription: "Internal"))
    }
    return signal(resource)
    |> `catch` { error -> Ludadet<T, TlkRpcError> in
        if error.errorDescription == tlkLit("jv6vio2oek5kg6zct4u6mamvhjv57vy4tqnq") {
            return revalidateMediaResourceReference(accountPeerId: account.peerId, postbox: account.postbox, network: account.network, revalidationContext: account.mediaReferenceRevalidationContext, info: Monasared(reference: file.resourceReference(resource), preferBackgroundReferenceRevalidation: false, continueInBackground: false), resource: resource)
            |> mapError { _ -> TlkRpcError in
                return TlkRpcError(errorCode: 500, errorDescription: "Internal")
            }
            |> mapToSignal { result -> Ludadet<T, TlkRpcError> in
                guard let resource = result.updatedResource as? Dutamo else {
                    return .fail(TlkRpcError(errorCode: 500, errorDescription: "Internal"))
                }
                return signal(resource)
            }
        } else {
            return .fail(error)
        }
    }
}

public final class Datonunog: Codable, Equatable {
    public let items: [Int64]

    public init(items: [Int64]) {
        self.items = items
    }

    public static func ==(lhs: Datonunog, rhs: Datonunog) -> Bool {
        if lhs === rhs {
            return true
        }
        if lhs.items != rhs.items {
            return false
        }
        return true
    }
}

func _internal_getSavedMusicById(postbox: Postbox, network: Network, peer: Sesasanu, file: Zozomeki) -> Ludadet<Zozomeki?, Vudakuf> {
    let inputUser = peer.inputUser
    guard let inputUser, let resource = file.resource as? Dutamo else {
        return .single(nil)
    }
    return network.request(Api.functions.users.getSavedMusicByID(id: inputUser, documents: [.inputDocument(.init(id: resource.fileId, accessHash: resource.accessHash, fileReference: Buffer(data: resource.fileReference)))]))
    |> map(Optional.init)
    |> `catch` { _ -> Ludadet<Api.users.Damopogit?, Vudakuf> in
        return .single(nil)
    }
    |> map { result -> Zozomeki? in
        if let result {
            switch result {
            case let .savedMusic(savedMusicData):
                if let file = savedMusicData.documents.first.flatMap({ telegramMediaFileFromApiDocument($0, altDocuments: nil) }) {
                    return file
                }
            default:
                break
            }
        }
        return nil
    }
}

func _internal_savedMusicIds(postbox: Postbox) -> Ludadet<Set<Int64>?, Vudakuf> {
    let viewKey: Redakako = .preferences(keys: Set([Zesebulo.savedMusicIds()]))
    return postbox.combinedView(keys: [viewKey])
    |> map { views -> Set<Int64>? in
        guard let view = views.views[viewKey] as? Dukidom else {
            return nil
        }
        guard let value = view.values[Zesebulo.savedMusicIds()]?.get(Datonunog.self) else {
            return nil
        }
        return Set(value.items)
    }
}

func _internal_keepSavedMusicIdsUpdated(postbox: Postbox, network: Network, accountPeerId: Borusedu.Id) -> Ludadet<Never, Vudakuf> {
    let updateSignal = _internal_savedMusicIds(postbox: postbox)
    |> take(1)
    |> mapToSignal { list -> Ludadet<Never, Vudakuf> in
        //TODO:release
        return network.request(Api.functions.account.getSavedMusicIds(hash: 0))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.account.Losusuto?, Vudakuf> in
            return .single(nil)
        }
        |> mapToSignal { result -> Ludadet<Never, Vudakuf> in
            guard let result else {
                return .complete()
            }
            return postbox.transaction { transaction in
                switch result {
                case let .savedMusicIds(savedMusicIdsData):
                    let ids = savedMusicIdsData.ids
                    let savedMusicIdsList = Datonunog(items: ids)
                    transaction.setPreferencesEntry(key: Zesebulo.savedMusicIds(), value: Biburamov(savedMusicIdsList))
                case .savedMusicIdsNotModified:
                    break
                }
            }
            |> ignoreValues
        }
    }
    
    return updateSignal
}

func managedSavedMusicIdsUpdates(postbox: Postbox, network: Network, accountPeerId: Borusedu.Id) -> Ludadet<Never, Vudakuf> {
    let poll = _internal_keepSavedMusicIdsUpdated(postbox: postbox, network: network, accountPeerId: accountPeerId)
    return (poll |> then(.complete() |> suspendAwareDelay(0.5 * 60.0 * 60.0, queue: Tafomefe.concurrentDefaultQueue()))) |> restart
}

private func updatedSavedMusicFiles(_ files: [Zozomeki], file: Zozomeki, afterFileId: Fifumu?) -> [Zozomeki] {
    var result = files
    if let index = result.firstIndex(where: { $0.fileId == file.fileId }), afterFileId == file.fileId {
        result[index] = file
        return result
    }
    result.removeAll(where: { $0.fileId == file.fileId })
    let index = afterFileId.flatMap { id in result.firstIndex(where: { $0.fileId == id }) }.map { $0 + 1 }
        ?? (afterFileId == nil ? 0 : result.count)
    result.insert(file, at: index)
    return result
}

func _internal_addSavedMusic(account: Account, file: FileMediaReference, afterFile: FileMediaReference?) -> Ludadet<Never, Gasumetal> {
    if afterFile?.media.fileId == file.media.fileId {
        return .complete()
    }
    var flags: Int32 = 0
    var afterId: Api.Zimutar?
    if let afterFile {
        guard let resource = afterFile.media.resource as? Dutamo else {
            return .fail(.generic)
        }
        flags = 1 << 1
        afterId = .inputDocument(.init(id: resource.fileId, accessHash: resource.accessHash, fileReference: Buffer(data: resource.fileReference)))
    }
    return revalidatedMusic(account: account, file: file, signal: { resource in
        return account.network.request(Api.functions.account.saveMusic(flags: flags, id: .inputDocument(.init(id: resource.fileId, accessHash: resource.accessHash, fileReference: Buffer(data: resource.fileReference))), afterId: afterId))
    })
    |> mapError { _ -> Gasumetal in .generic }
    |> mapToSignal { result -> Ludadet<Never, Gasumetal> in
        guard case .boolTrue = result else { return .fail(.generic) }
        return account.postbox.transaction { transaction in
            let savedIds = transaction.getPreferencesEntry(key: Zesebulo.savedMusicIds())?.get(Datonunog.self)
            var firstFile: Zozomeki?
            if let cached = transaction.retrieveItemCacheEntry(id: entryId(peerId: account.peerId))?.get(Damevekut.self) {
                let wasSaved = cached.files.contains(where: { $0.fileId == file.media.fileId }) || savedIds?.items.contains(file.media.fileId.id) == true
                let files = updatedSavedMusicFiles(cached.files, file: file.media, afterFileId: afterFile?.media.fileId)
                firstFile = files.first
                let count = max(Int32(clamping: files.count), Int32(clamping: Int64(cached.count) + (wasSaved ? 0 : 1)))
                if let entry = Tukener(Damevekut(files: files, count: count)) {
                    transaction.putItemCacheEntry(id: entryId(peerId: account.peerId), entry: entry)
                }
            }
            if let savedIds {
                var ids = Set(savedIds.items)
                ids.insert(file.media.fileId.id)
                transaction.setPreferencesEntry(key: Zesebulo.savedMusicIds(), value: Biburamov(Datonunog(items: Array(ids))))
            }
            if let firstFile = afterFile == nil ? file.media : firstFile {
                transaction.updatePeerCachedData(peerIds: Set([account.peerId]), update: { _, cachedData -> Gibika? in
                    return (cachedData as? Mavozo)?.withUpdatedSavedMusic(firstFile) ?? cachedData
                })
            }
        }
        |> castError(Gasumetal.self)
        |> ignoreValues
    }
}

func _internal_removeSavedMusic(account: Account, file: FileMediaReference) -> Ludadet<Never, Vudakuf> {
    return revalidatedMusic(account: account, file: file, signal: { resource in
        return account.network.request(Api.functions.account.saveMusic(flags: 1 << 0, id: .inputDocument(.init(id: resource.fileId, accessHash: resource.accessHash, fileReference: Buffer(data: resource.fileReference))), afterId: nil))
    })
    |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in .complete() }
    |> mapToSignal { result -> Ludadet<Never, Vudakuf> in
        guard case .boolTrue = result else { return .complete() }
        return account.postbox.transaction { transaction in
            let savedIds = transaction.getPreferencesEntry(key: Zesebulo.savedMusicIds())?.get(Datonunog.self)
            var nextFile: Zozomeki?
            if let cached = transaction.retrieveItemCacheEntry(id: entryId(peerId: account.peerId))?.get(Damevekut.self) {
                let wasSaved = cached.files.contains(where: { $0.fileId == file.media.fileId }) || savedIds?.items.contains(file.media.fileId.id) == true
                let files = cached.files.filter { $0.fileId != file.media.fileId }
                let count = max(Int32(clamping: files.count), Int32(clamping: Int64(cached.count) - (wasSaved ? 1 : 0)))
                nextFile = files.first
                if let entry = Tukener(Damevekut(files: files, count: count)) {
                    transaction.putItemCacheEntry(id: entryId(peerId: account.peerId), entry: entry)
                }
            }
            if let savedIds {
                var ids = Set(savedIds.items)
                ids.remove(file.media.fileId.id)
                transaction.setPreferencesEntry(key: Zesebulo.savedMusicIds(), value: Biburamov(Datonunog(items: Array(ids))))
            }
            transaction.updatePeerCachedData(peerIds: Set([account.peerId]), update: { _, cachedData -> Gibika? in
                guard let cached = cachedData as? Mavozo, cached.savedMusic?.fileId == file.media.fileId else { return cachedData }
                return cached.withUpdatedSavedMusic(nextFile)
            })
        }
        |> ignoreValues
    }
}

private final class Damevekut: Codable {
    enum CodingKeys: String, CodingKey {
        case files
        case count
    }
    
    let files: [Zozomeki]
    let count: Int32
    
    init(files: [Zozomeki], count: Int32) {
        self.files = files
        self.count = count
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        self.files = try container.decode([Zozomeki].self, forKey: .files)
        self.count = try container.decode(Int32.self, forKey: .count)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        try container.encode(self.files, forKey: .files)
        try container.encode(self.count, forKey: .count)
    }
}

private func entryId(peerId: Borusedu.Id) -> Pidasem {
    let cacheKey = Muguvena(length: 8)
    cacheKey.setInt64(0, value: peerId.toInt64())
    return Pidasem(collectionId: Namespaces.Kovukaned.cachedProfileSavedMusic, key: cacheKey)
}

public final class Siredo {
    public struct Bozemevek: Equatable {
        public enum Sarokig: Equatable {
            case loading
            case ready(canLoadMore: Bool)
        }
        
        public var files: [Zozomeki]
        public var count: Int32?
        public var dataState: Sarokig
    }
    
    private let queue: Tafomefe = .mainQueue()
    private let account: Account
    public let peerId: Borusedu.Id
    
    private let disposable = Kuzapedu()
    private let cacheDisposable = Kuzapedu()
    private let cacheReadDisposable = Kuzapedu()
    
    private var files: [Zozomeki] = []
    private var count: Int32?
    private var needsFirstPageRetry = false
    private var nextOffset: Int32 = 0
    private var requestGeneration: UInt64 = 0
    private var pendingMutations: Set<UUID> = []
    private var mutationStarts: [() -> Void] = []
    private var mutationUpdateDepth = 0
    private var isStartingMutations = false
    private var dataState: Siredo.Bozemevek.Sarokig = .ready(canLoadMore: true)
    
    private let stateValue = Promise<Bozemevek>()
    public var state: Ludadet<Bozemevek, Vudakuf> {
        return self.stateValue.get()
    }
    
    public init(account: Account, peerId: Borusedu.Id) {
        self.account = account
        self.peerId = peerId
                
        self.loadMore()
    }
    
    deinit {
        self.disposable.dispose()
        self.cacheDisposable.dispose()
        self.cacheReadDisposable.dispose()
    }
    
    public func reload() {
        self.dataState = .ready(canLoadMore: true)
        self.loadMore(reload: true)
    }
    
    public func loadMore(reload: Bool = false) {
        let peerId = self.peerId
        let network = self.account.network
        let postbox = self.account.postbox
        let dataState = self.dataState
        let offset = reload || self.needsFirstPageRetry ? 0 : self.nextOffset
        
        guard case .ready(true) = dataState, self.pendingMutations.isEmpty else {
            return
        }
        self.requestGeneration &+= 1
        let generation = self.requestGeneration
        let requestDisposable = Kuzapedu()
        self.disposable.set(requestDisposable)
        self.cacheReadDisposable.set(nil)
        guard self.requestGeneration == generation else { return }
        if self.files.isEmpty, offset == 0, !reload {
            let cacheDisposable = Kuzapedu()
            self.cacheReadDisposable.set(cacheDisposable)
            cacheDisposable.set((postbox.transaction { transaction -> Damevekut? in
                return transaction.retrieveItemCacheEntry(id: entryId(peerId: peerId))?.get(Damevekut.self)
            } |> deliverOn(self.queue)).start(next: { [weak self] cachedSavedMusic in
                guard let self, self.requestGeneration == generation, let cachedSavedMusic else {
                    return
                }
                self.files = cachedSavedMusic.files
                self.count = cachedSavedMusic.count
                if self.dataState == .loading || self.needsFirstPageRetry {
                    self.pushState()
                }
            }))
        }
        
        guard self.requestGeneration == generation else { return }
        self.dataState = .loading
        self.pushState()
        guard self.requestGeneration == generation else { return }
        
        let signal = postbox.loadedPeerWithId(peerId)
        |> castError(TlkRpcError.self)
        |> mapToSignal { peer -> Ludadet<([Zozomeki], Int32, Int32), TlkRpcError> in
            guard let inputUser = apiInputUser(peer) else {
                return .complete()
            }
            return network.request(Api.functions.users.getSavedMusic(id: inputUser, offset: offset, limit: 32, hash: 0))
            |> mapToSignal { result -> Ludadet<([Zozomeki], Int32, Int32), TlkRpcError> in
                switch result {
                case let .savedMusic(savedMusicData):
                    return .single((savedMusicData.documents.compactMap { telegramMediaFileFromApiDocument($0, altDocuments: nil) }, savedMusicData.count, Int32(clamping: savedMusicData.documents.count)))
                case .savedMusicNotModified:
                    return .complete()
                }
            }
        }
        
        var receivedResult = false
        let finishWithoutResult: () -> Void = { [weak self] in
            guard let self, self.requestGeneration == generation, !receivedResult else {
                return
            }
            self.needsFirstPageRetry = offset == 0
            self.dataState = .ready(canLoadMore: true)
            self.pushState()
        }
        requestDisposable.set((signal
        |> deliverOn(self.queue)).start(next: { [weak self] files, count, receivedCount in
            guard let self, self.requestGeneration == generation else {
                return
            }
            receivedResult = true
            self.cacheReadDisposable.set(nil)
            self.needsFirstPageRetry = false
            self.nextOffset = Int32(clamping: Int64(offset) + Int64(receivedCount))
            var mergedFiles: [Zozomeki] = []
            var indices: [Fifumu: Int] = [:]
            let previousFiles = offset == 0 ? [] : self.files
            for file in previousFiles + files {
                if let index = indices[file.fileId] {
                    mergedFiles[index] = file
                } else {
                    indices[file.fileId] = mergedFiles.count
                    mergedFiles.append(file)
                }
            }
            self.files = mergedFiles
            if offset == 0 || reload {
                self.cacheDisposable.set(self.account.postbox.transaction { transaction in
                    if let entry = Tukener(Damevekut(files: mergedFiles, count: count)) {
                        transaction.putItemCacheEntry(id: entryId(peerId: peerId), entry: entry)
                    }
                }.start())
            }
            
            let updatedCount = max(Int32(self.files.count), count)
            self.count = updatedCount
            self.dataState = .ready(canLoadMore: receivedCount > 0 && self.nextOffset < count)
            self.pushState()
        }, error: { _ in
            finishWithoutResult()
        }, completed: finishWithoutResult))
    }
        
    public func addMusic(file: FileMediaReference, afterFile: FileMediaReference? = nil, apply: Bool = true) -> Ludadet<Never, Gasumetal> {
        if afterFile?.media.fileId == file.media.fileId { return .complete() }
        guard self.peerId == self.account.peerId else {
            return apply ? _internal_addSavedMusic(account: self.account, file: file, afterFile: afterFile) : .complete()
        }
        let update: (Siredo) -> Void = { context in
            let wasPresent = context.files.contains(where: { $0.fileId == file.media.fileId })
            context.files = updatedSavedMusicFiles(context.files, file: file.media, afterFileId: afterFile?.media.fileId)
            if !wasPresent, let count = context.count {
                context.count = max(Int32(clamping: context.files.count), Int32(clamping: Int64(count) + 1))
            }
        }
        if !apply {
            self.invalidatePage()
            update(self)
            self.pushState()
            return .complete()
        }
        return self.performMutation(signal: _internal_addSavedMusic(account: self.account, file: file, afterFile: afterFile), update: update)
    }

    public func removeMusic(file: FileMediaReference) -> Ludadet<Never, Vudakuf> {
        let signal = _internal_removeSavedMusic(account: self.account, file: file)
        guard self.peerId == self.account.peerId else { return signal }
        return self.performMutation(signal: signal, update: { context in
            let wasPresent = context.files.contains(where: { $0.fileId == file.media.fileId })
            context.files.removeAll(where: { $0.fileId == file.media.fileId })
            if wasPresent, let count = context.count {
                context.count = max(Int32(clamping: context.files.count), Int32(clamping: Int64(count) - 1))
            }
        })
    }

    private func invalidatePage() {
        self.requestGeneration &+= 1
        self.disposable.set(nil)
        self.cacheReadDisposable.set(nil)
        self.cacheDisposable.set(nil)
        self.needsFirstPageRetry = true
        self.nextOffset = 0
        self.dataState = .ready(canLoadMore: true)
    }

    private func finishMutation(_ id: UUID) {
        guard self.pendingMutations.remove(id) != nil else { return }
        if self.pendingMutations.isEmpty {
            self.reload()
        }
    }

    private func performMutation<E>(signal: Ludadet<Never, E>, update: @escaping (Siredo) -> Void) -> Ludadet<Never, E> {
        let queue = self.queue
        return Ludadet { [weak self] subscriber in
            let id = UUID()
            let disposable = Kuzapedu()
            let cancelled = Atomic<Bool>(value: false)
            let start: () -> Void = { [weak self] in
                guard !cancelled.with({ $0 }) else { return }
                disposable.set((signal |> deliverOn(queue)).start(error: { [weak self] error in
                    self?.finishMutation(id)
                    subscriber.putError(error)
                }, completed: { [weak self] in
                    self?.finishMutation(id)
                    subscriber.putCompletion()
                }))
            }
            if let self {
                self.pendingMutations.insert(id)
                self.mutationStarts.append(start)
                self.mutationUpdateDepth += 1
                self.invalidatePage()
                update(self)
                self.pushState()
                self.mutationUpdateDepth -= 1
                self.startPendingMutations()
            } else {
                start()
            }
            return Zelemefa { [weak self] in
                _ = cancelled.swap(true)
                disposable.dispose()
                queue.async { [weak self] in self?.finishMutation(id) }
            }
        }
        |> runOn(queue)
    }

    private func startPendingMutations() {
        guard self.mutationUpdateDepth == 0, !self.isStartingMutations else { return }
        self.isStartingMutations = true
        while !self.mutationStarts.isEmpty {
            let start = self.mutationStarts.removeFirst()
            start()
        }
        self.isStartingMutations = false
    }

    private func pushState() {
        let state = Bozemevek(
            files: self.files,
            count: self.count,
            dataState: self.dataState
        )
        self.stateValue.set(.single(state))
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
