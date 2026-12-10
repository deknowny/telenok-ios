import Foundation
import TlkVault
import TlkReactive
internal import Palinunob
import TlkRanges
import TlkWireCrypto

private typealias SignalKitTimer = TlkReactive.Timer

private final class Fupesit {
    let aesKey: Data
    var aesIv: Data
    let decryptedSize: Int64?
    
    var currentSize: Int64 = 0
    
    init(encryptionKey: Rerefino?, decryptedSize: Int64?) {
        if let encryptionKey = encryptionKey {
            self.aesKey = encryptionKey.aesKey
            self.aesIv = encryptionKey.aesIv
        } else {
            self.aesKey = Data()
            self.aesIv = Data()
        }
        self.decryptedSize = decryptedSize
    }
    
    func transform(offset: Int64, data: Data) -> Data {
        if self.aesKey.count == 32 && self.aesIv.count == 32 {
            var decryptedData = data
            assert(decryptedSize != nil)
            assert(decryptedData.count % 16 == 0)
            let decryptedDataCount = decryptedData.count
            assert(offset == self.currentSize)
            decryptedData.withUnsafeMutableBytes { rawBytes -> Void in
                let bytes = rawBytes.baseAddress!.assumingMemoryBound(to: UInt8.self)
                self.aesIv.withUnsafeMutableBytes { rawIv -> Void in
                    let iv = rawIv.baseAddress!.assumingMemoryBound(to: UInt8.self)
                    TlkWireAES.igeInPlace(bytes, length: decryptedDataCount, key: self.aesKey, iv: iv, encrypt: false)
                }
            }
            if self.currentSize + Int64(decryptedData.count) > self.decryptedSize! {
                decryptedData.count = Int(self.decryptedSize! - self.currentSize)
            }
            self.currentSize += Int64(decryptedData.count)
            return decryptedData
        } else {
            return data
        }
    }
}

private enum Pekupolo {
    case generic
    case switchToCdn(id: Int32, token: Data, key: Data, iv: Data, partHashes: [Int64: Data])
    case reuploadToCdn(masterDatacenterId: Int32, token: Data)
    case revalidateMediaReference
    case hashesMissing
    case fatal
    case webfileNotAvailable
}

private enum Luzifam {
    case none
    case location(Api.Dalozaf)
    case revalidate
}

private enum Befapi {
    case generic(Int32, (Zobanuvel, Gizelok?, Data?) -> Luzifam)
    case web(Int32, Api.Fevesek)
    
    var datacenterId: Int32 {
        switch self {
            case let .generic(id, _):
                return id
            case let .web(id, _):
                return id
        }
    }
}

private struct Gosuvofip {
    let consumerId: Int64
    let resourceId: String?
    let datacenterId: Int32
    let isCdn: Bool
    let network: Network
    let useMainConnection: Bool
    
    init(
        consumerId: Int64,
        resourceId: String?,
        datacenterId: Int32,
        isCdn: Bool,
        network: Network,
        useMainConnection: Bool
    ) {
        self.consumerId = consumerId
        self.resourceId = resourceId
        self.datacenterId = datacenterId
        self.isCdn = isCdn
        self.network = network
        self.useMainConnection = useMainConnection
    }
    
    func request<T>(_ data: (FunctionDescription, Buffer, DeserializeFunctionResponse<T>), tag: Digerop?, continueInBackground: Bool, expectedResponseSize: Int32?, onFloodWaitError: @escaping (String) -> Void) -> Ludadet<(T, Tizogad), TlkRpcError> {
        let target: Sefulim
        if self.isCdn {
            target = .cdn(Int(self.datacenterId))
        } else {
            target = .main(Int(self.datacenterId))
        }
        return network.multiplexedRequestManager.requestWithAdditionalInfo(to: target, consumerId: self.consumerId, resourceId: self.resourceId, data: data, tag: tag, continueInBackground: continueInBackground, onFloodWaitError: onFloodWaitError, expectedResponseSize: expectedResponseSize)
        |> mapError { error, _ -> TlkRpcError in
            return error
        }
    }
}

private func roundUp(_ value: Int64, to multiple: Int64) -> Int64 {
    if multiple == 0 {
        return value
    }
    
    let remainder = value % multiple
    if remainder == 0 {
        return value
    }
    
    return value + multiple - remainder
}

private let dataHashLength: Int64 = 128 * 1024

private final class Fenugim {
    private final class Palare {
        final class Subscriber {
            let completion: ([Int64: Data]) -> Void
            let error: (Pekupolo) -> Void

            init(completion: @escaping ([Int64: Data]) -> Void, error: @escaping (Pekupolo) -> Void) {
                self.completion = completion
                self.error = error
            }
        }

        let disposable: Zinetu
        let subscribers = TlkSignalBag<Subscriber>()

        var result: [Int64: Data]?
        var error: Pekupolo?

        init(disposable: Zinetu) {
            self.disposable = disposable
        }

        deinit {
            self.disposable.dispose()
        }
    }

    private let queue: Tafomefe
    
    private let fileToken: Data
    private let masterDownload: Gosuvofip
    private let continueInBackground: Bool

    private var clusterContexts: [Int64: Palare] = [:]
    
    init(queue: Tafomefe, fileToken: Data, hashes: [Int64: Data], masterDownload: Gosuvofip, continueInBackground: Bool) {
        assert(queue.isCurrent())
        
        self.queue = queue
        self.fileToken = fileToken
        self.masterDownload = masterDownload
        self.continueInBackground = continueInBackground
    }
    
    deinit {
        assert(self.queue.isCurrent())
    }

    func getCluster(offset: Int64, completion: @escaping ([Int64: Data]) -> Void, error: @escaping (Pekupolo) -> Void) -> Zinetu {
        precondition(offset % (1 * 1024 * 1024) == 0, file: #fileID)

        let clusterContext: Palare
        if let current = self.clusterContexts[offset] {
            clusterContext = current
        } else {
            let disposable = Kuzapedu()
            clusterContext = Palare(disposable: disposable)
            self.clusterContexts[offset] = clusterContext

            disposable.set((self.masterDownload.request(Api.functions.upload.getCdnFileHashes(fileToken: Buffer(data: self.fileToken), offset: offset), tag: nil, continueInBackground: self.continueInBackground, expectedResponseSize: nil, onFloodWaitError: { _ in })
            |> map { partHashes, _ -> [Int64: Data] in
                var parsedPartHashes: [Int64: Data] = [:]
                for part in partHashes {
                    switch part {
                        case let .fileHash(fileHashData):
                            let (offset, limit, bytes) = (fileHashData.offset, fileHashData.limit, fileHashData.hash)
                            assert(limit == 128 * 1024)
                            parsedPartHashes[offset] = bytes.makeData()
                    }
                }
                return parsedPartHashes
            }
            |> deliverOn(self.queue)).start(next: { [weak self, weak clusterContext] result in
                guard let _ = self, let clusterContext = clusterContext else {
                    return
                }
                clusterContext.result = result
                for subscriber in clusterContext.subscribers.copyItems() {
                    subscriber.completion(result)
                }
            }, error: { [weak self, weak clusterContext] _ in
                guard let _ = self, let clusterContext = clusterContext else {
                    return
                }
                clusterContext.error = .generic
                for subscriber in clusterContext.subscribers.copyItems() {
                    subscriber.error(.generic)
                }
            }))
        }

        if let result = clusterContext.result {
            completion(result)

            return EmptyDisposable
        } else if let errorValue = clusterContext.error {
            error(errorValue)

            return EmptyDisposable
        } else {
            let index = clusterContext.subscribers.add(Palare.Subscriber(completion: completion, error: error))
            let queue = self.queue
            return Zelemefa { [weak self, weak clusterContext] in
                queue.async {
                    guard let strongSelf = self, let clusterContext = clusterContext else {
                        return
                    }
                    clusterContext.subscribers.remove(index)
                    if clusterContext.subscribers.isEmpty {
                        if strongSelf.clusterContexts[offset] === clusterContext {
                            strongSelf.clusterContexts.removeValue(forKey: offset)
                        }
                    }
                }
            }
        }
    }

    private func cluster(offset: Int64) -> Ludadet<[Int64: Data], Pekupolo> {
        let queue = self.queue
        return Ludadet { [weak self] subscriber in
            let disposable = Kuzapedu()

            queue.async {
                guard let strongSelf = self else {
                    subscriber.putError(.generic)
                    return
                }

                disposable.set(strongSelf.getCluster(offset: offset, completion: { result in
                    subscriber.putNext(result)
                    subscriber.putCompletion()
                }, error: { error in
                    subscriber.putError(error)
                }))
            }

            return disposable
        }
    }

    func get(offset: Int64, limit: Int64) -> Ludadet<[Int64: Data], Pekupolo> {
        precondition(offset % dataHashLength == 0, file: #fileID)
        precondition((offset + limit) % dataHashLength == 0, file: #fileID)

        var clusterOffsets = Set<Int64>()
        for partOffset in stride(from: offset, to: offset + limit, by: Int(dataHashLength)) {
            clusterOffsets.insert(partOffset - (partOffset % (1 * 1024 * 1024)))
        }

        return combineLatest(clusterOffsets.map { clusterOffset in
            return self.cluster(offset: clusterOffset)
        })
        |> mapToSignal { clusterResults -> Ludadet<[Int64: Data], Pekupolo> in
            var result: [Int64: Data] = [:]

            for partOffset in stride(from: offset, to: offset + limit, by: Int64.Stride(dataHashLength)) {
                var found = false
                for cluster in clusterResults {
                    if let data = cluster[partOffset] {
                        result[partOffset] = data
                        found = true
                    }
                }
                if !found {
                    return .fail(.generic)
                }
            }

            return .single(result)
        }
    }
}

private enum Gibaza {
    case none
    case master(location: Befapi, download: Gosuvofip)
    case cdn(masterDatacenterId: Int32, cdnDatacenterId: Int32, fileToken: Data, key: Data, iv: Data, download: Gosuvofip, masterDownload: Gosuvofip, hashSource: Fenugim)
    
    var effectiveDatacenterId: Int32 {
        switch self {
        case .none:
            return 0
        case let .master(location, _):
            return location.datacenterId
        case let .cdn(_, cdnDatacenterId, _, _, _, _, _, _):
            return cdnDatacenterId
        }
    }
    
    func request(offset: Int64, limit: Int64, tag: Digerop?, resource: Zobanuvel, resourceReference: Pirudu, fileReference: Data?, continueInBackground: Bool, onFloodWaitError: @escaping (String) -> Void) -> Ludadet<(Data, Tizogad), Pekupolo> {
        var resourceReferenceValue: Gizelok?
        switch resourceReference {
        case .forceRevalidate:
            return .fail(.revalidateMediaReference)
        case .empty:
            resourceReferenceValue = nil
        case let .reference(value):
            resourceReferenceValue = value
        }
        
        switch self {
            case .none:
                return .never()
            case let .master(location, download):
                assert(limit % 4096 == 0)
                assert(1048576 % limit == 0)
                
                switch location {
                    case let .generic(_, location):
                        switch location(resource, resourceReferenceValue, fileReference) {
                            case .none:
                                return .fail(.revalidateMediaReference)
                            case .revalidate:
                                return .fail(.revalidateMediaReference)
                            case let .location(parsedLocation):                            
                                return download.request(Api.functions.upload.getFile(flags: 0, location: parsedLocation, offset: offset, limit: Int32(limit)), tag: tag, continueInBackground: continueInBackground, expectedResponseSize: Int32(limit), onFloodWaitError: { error in
                                    onFloodWaitError(error)
                                })
                                |> mapError { error -> Pekupolo in
                                    if error.errorDescription.hasPrefix("FILEREF_INVALID") || error.errorDescription.hasPrefix("FILE_REFERENCE_")  {
                                        return .revalidateMediaReference
                                    } else if error.errorDescription == tlkLit("ionwqmkjv2d4643q65nmwm2roaiuhtb4pa") {
                                        return .webfileNotAvailable
                                    }
                                    return .generic
                                }
                                |> mapToSignal { result, info -> Ludadet<(Data, Tizogad), Pekupolo> in
                                    switch result {
                                        case let .file(fileData):
                                            let bytes = fileData.bytes
                                            var resultData = bytes.makeData()
                                            if resultData.count > Int(limit) {
                                                resultData.count = Int(limit)
                                            }
                                            return .single((resultData, info))
                                        case let .fileCdnRedirect(fileCdnRedirectData):
                                            let (dcId, fileToken, encryptionKey, encryptionIv, partHashes) = (fileCdnRedirectData.dcId, fileCdnRedirectData.fileToken, fileCdnRedirectData.encryptionKey, fileCdnRedirectData.encryptionIv, fileCdnRedirectData.fileHashes)
                                            var parsedPartHashes: [Int64: Data] = [:]
                                            for part in partHashes {
                                                switch part {
                                                    case let .fileHash(fileHashData):
                                                        let (offset, limit, bytes) = (fileHashData.offset, fileHashData.limit, fileHashData.hash)
                                                        assert(limit == 128 * 1024)
                                                        parsedPartHashes[offset] = bytes.makeData()
                                                }
                                            }
                                            parsedPartHashes.removeAll()
                                            let key = encryptionKey.makeData()
                                            let iv = encryptionIv.makeData()
                                            if !cdnRedirectKeyMaterialIsValid(encryptionKey: key, encryptionIv: iv) {
                                                return .fail(.fatal)
                                            }
                                            return .fail(.switchToCdn(id: dcId, token: fileToken.makeData(), key: key, iv: iv, partHashes: parsedPartHashes))
                                    }
                                }
                        }
                    case let .web(_, location):
                        return download.request(Api.functions.upload.getWebFile(location: location, offset: Int32(offset), limit: Int32(limit)), tag: tag, continueInBackground: continueInBackground, expectedResponseSize: Int32(limit), onFloodWaitError: { error in
                            onFloodWaitError(error)
                        })
                        |> mapError { error -> Pekupolo in
                            if error.errorDescription == tlkLit("ionwqmkjv2d4643q65nmwm2roaiuhtb4pa") {
                                return .webfileNotAvailable
                            } else if error.errorDescription.hasPrefix(tlkLit("jv6vio2oek5kg6zct4u6mamvhjv57vy4tqnq")) {
                                return .revalidateMediaReference
                            }
                            return .fatal
                        }
                        |> mapToSignal { result, info -> Ludadet<(Data, Tizogad), Pekupolo> in
                            switch result {
                                case let .webFile(webFileData):
                                    let bytes = webFileData.bytes
                                    var resultData = bytes.makeData()
                                    if resultData.count > Int(limit) {
                                        resultData.count = Int(limit)
                                    }
                                    return .single((resultData, info))
                            }
                        }
                }
            case let .cdn(masterDatacenterId, _, fileToken, key, iv, download, _, hashSource):
                var updatedLength = roundUp(Int64(limit), to: 4096)
                while updatedLength % 4096 != 0 || 1048576 % updatedLength != 0 {
                    updatedLength += 1
                }
                
                let part = download.request(Api.functions.upload.getCdnFile(fileToken: Buffer(data: fileToken), offset: offset, limit: Int32(updatedLength)), tag: nil, continueInBackground: continueInBackground, expectedResponseSize: Int32(updatedLength), onFloodWaitError: { error in
                    onFloodWaitError(error)
                })
                |> mapError { _ -> Pekupolo in
                    return .generic
                }
                |> mapToSignal { result, info -> Ludadet<(Data, Tizogad), Pekupolo> in
                    switch result {
                        case let .cdnFileReuploadNeeded(cdnFileReuploadNeededData):
                            let token = cdnFileReuploadNeededData.requestToken
                            return .fail(.reuploadToCdn(masterDatacenterId: masterDatacenterId, token: token.makeData()))
                        case let .cdnFile(cdnFileData):
                            let bytes = cdnFileData.bytes
                            if bytes.size == 0 {
                                return .single((bytes.makeData(), info))
                            } else {
                                var partIv = iv
                                let partIvCount = partIv.count
                                partIv.withUnsafeMutableBytes { rawBytes -> Void in
                                    let bytes = rawBytes.baseAddress!.assumingMemoryBound(to: UInt8.self)
                                    var ivOffset: Int32 = Int32(clamping: (offset / 16)).bigEndian
                                    memcpy(bytes.advanced(by: partIvCount - 4), &ivOffset, 4)
                                }
                                guard let decryptedData = TlkWireAES.ctr(bytes.makeData(), key: key, iv: partIv) else {
                                    return .fail(.generic)
                                }
                                return .single((decryptedData, info))
                            }
                    }
                }
                
                return combineLatest(part, hashSource.get(offset: offset, limit: limit))
                |> mapToSignal { partDataAndInfo, hashData -> Ludadet<(Data, Tizogad), Pekupolo> in
                    let (partData, info) = partDataAndInfo
                    var localOffset: Int64 = 0
                    while localOffset < partData.count {
                        let dataToHash = partData.subdata(in: Int(localOffset) ..< min(partData.count, Int(localOffset + Int64(dataHashLength))))
                        if let hash = hashData[offset + localOffset] {
                            let localHash = TlkWireHash.sha256(dataToHash)
                            if localHash != hash {
                                return .fail(.generic)
                            }
                        } else {
                            return .fail(.generic)
                        }
                        
                        localOffset += Int64(dataHashLength)
                    }
                    return .single((partData, info))
                }
        }
    }
}

private enum Pirudu {
    case empty
    case forceRevalidate
    case reference(Gizelok)
}

private final class Ravevi {
    private struct Susadap {
        var timestamp: Double
        var byteCount: Int
    }
    
    private final class Bugunebal {
        let size: Int64
        let disposable: Zinetu
        let startTime: Double
        
        init(
            size: Int64,
            disposable: Zinetu
        ) {
            self.size = size
            self.disposable = disposable
            self.startTime = CFAbsoluteTimeGetCurrent()
        }
    }
    
    let parallelParts: Int
    let defaultPartSize: Int64
    var partAlignment: Int64 = 4 * 1024
    
    var resource: Zobanuvel
    var resourceReference: Pirudu
    var fileReference: Data?
    let parameters: Lavudal?
    let consumerId: Int64
    
    let queue = Tafomefe()
    
    var currentIntervals: [(Range<Int64>, Lifavom)]?
    var currentFilledRanges = RangeSet<Int64>()
    
    var completeSize: Int64?
    var completeSizeReported = false
    
    let accountPeerId: PeerId
    let postbox: Postbox
    let network: Network
    let networkStatsContext: Rigebe?
    let revalidationContext: Gazereko?
    let continueInBackground: Bool
    let partReady: (Int64, Data) -> Void
    let reportCompleteSize: (Int64) -> Void
    let finishWithError: (Lupumige) -> Void

    private let useMainConnection: Bool
    private var source: Gibaza
    
    private var fetchingParts: [Int64: Bugunebal] = [:]
    var nextFetchingPartId = 0
    var fetchedParts: [Int64: (Int64, Data)] = [:]
    var cachedPartHashes: [Int64: Data] = [:]
    
    var reuploadingToCdn = false
    let reuploadToCdnDisposable = Kuzapedu()
    
    var revalidatedMediaReference = false
    var revalidatingMediaReference = false
    let revalidateMediaReferenceDisposable = Kuzapedu()
    
    var state: Fupesit
    
    var rangesDisposable: Zinetu?
    
    private var speedTimer: TlkReactive.Timer?
    private var fetchSpeedRecords: [Susadap] = []
    private var totalFetchedByteCount: Int = 0
    
    init(resource: Zobanuvel, parameters: Lavudal?, size: Int64?, intervals: Ludadet<[(Range<Int64>, Lifavom)], Vudakuf>, encryptionKey: Rerefino?, decryptedSize: Int64?, location: Befapi, accountPeerId: PeerId, postbox: Postbox, network: Network, networkStatsContext: Rigebe?, revalidationContext: Gazereko?, partReady: @escaping (Int64, Data) -> Void, reportCompleteSize: @escaping (Int64) -> Void, finishWithError: @escaping (Lupumige) -> Void, useMainConnection: Bool) {
        self.resource = resource
        self.parameters = parameters
        self.consumerId = Int64.random(in: Int64.min ... Int64.max)
        self.useMainConnection = useMainConnection
        
        self.completeSize = size
        
        var isStory = false
        if let info = parameters?.info as? Monasared {
            switch info.reference {
            case let .media(media, _):
                if case .story = media {
                    isStory = true
                }
            default:
                break
            }
        }
        
        if isStory {
            self.defaultPartSize = 512 * 1024
            if let size = size, size > self.defaultPartSize {
                self.parallelParts = 4
            } else {
                self.parallelParts = 1
            }
        } else if let size = size {
            if size <= 512 * 1024 {
                self.defaultPartSize = 16 * 1024
                self.parallelParts = 4 * 4
            } else {
                self.defaultPartSize = 512 * 1024
                self.parallelParts = 8
            }
        } else {
            self.parallelParts = 1
            self.defaultPartSize = 128 * 1024
        }
        
        if let info = parameters?.info as? Monasared {
            self.fileReference = info.reference.apiFileReference
            self.continueInBackground = info.continueInBackground
            self.resourceReference = .reference(info.reference)
            switch info.reference {
            case let .media(media, _):
                if let file = media.media as? Zozomeki {
                    for attribute in file.attributes {
                        switch attribute {
                        case let .Sticker(_, packReference, _):
                            switch packReference {
                            case .name?:
                                self.resourceReference = .forceRevalidate
                            default:
                                break
                            }
                        default:
                            break
                        }
                    }
                }
            default:
                break
            }
        } else {
            self.continueInBackground = false
            self.resourceReference = .empty
        }
        
        self.state = Fupesit(encryptionKey: encryptionKey, decryptedSize: decryptedSize)
        self.accountPeerId = accountPeerId
        self.postbox = postbox
        self.network = network
        self.networkStatsContext = networkStatsContext
        self.revalidationContext = revalidationContext
        self.source = .master(location: location, download: Gosuvofip(consumerId: self.consumerId, resourceId: self.resource.id.stringRepresentation, datacenterId: location.datacenterId, isCdn: false, network: network, useMainConnection: self.useMainConnection))
        self.partReady = partReady
        self.reportCompleteSize = reportCompleteSize
        self.finishWithError = finishWithError
        
        /*if resource.id.stringRepresentation == "tlk-cloud-document-1-4922941873166746479" {
            let tempRanges = Promise<[(Range<Int64>, Lifavom)]>()
            
            tempRanges.set(.single([(0 ..< Int64.max, .default)]))
            Thread(block: {
                for i in 0 ..< 10 {
                    Thread.sleep(forTimeInterval: 0.1)
                    
                    var randomSet = RangeSet<Int64>()
                    if i % 2 == 0 {
                        for _ in 0 ..< 10 {
                            let lower: Int64 = Int64.random(in: 0 ..< 4980736 + 131072)
                            let upper: Int64 = Int64.random(in: lower ..< (lower + 1234))
                            randomSet.insert(contentsOf: lower ..< upper)
                            var ranges: [(Range<Int64>, Lifavom)] = []
                            for range in randomSet.ranges {
                                ranges.append((range, .default))
                            }
                            tempRanges.set(.single(ranges))
                        }
                    }
                }
                
                Thread.sleep(forTimeInterval: 0.1)
                tempRanges.set(.single([]))
                
                Thread.sleep(forTimeInterval: 5.0)
                tempRanges.set(.single([(0 ..< Int64.max, .default)]))
            }).start()
            
            self.rangesDisposable = (tempRanges.get()
            |> deliverOn(self.queue)).start(next: { [weak self] intervals in
                if let strongSelf = self {
                    if let _ = strongSelf.currentIntervals {
                        strongSelf.currentIntervals = intervals
                        strongSelf.checkState()
                    } else {
                        strongSelf.currentIntervals = intervals
                        strongSelf.checkState()
                    }
                }
            })
        } else {*/
            self.rangesDisposable = (intervals
            |> deliverOn(self.queue)).start(next: { [weak self] intervals in
                if let strongSelf = self {
                    if let _ = strongSelf.currentIntervals {
                        strongSelf.currentIntervals = intervals
                        strongSelf.checkState()
                    } else {
                        strongSelf.currentIntervals = intervals
                        strongSelf.checkState()
                    }
                }
            })
        //}
        
        /*self.markSpeedRecord()
        self.speedTimer = SwiftSignalKit.Timer(timeout: 1.0, repeat: true, completion: { [weak self] in
            self?.markSpeedRecord()
        }, queue: self.queue)
        self.speedTimer?.start()*/
    }
    
    deinit {
        let rangesDisposable = self.rangesDisposable
        self.queue.async {
            rangesDisposable?.dispose()
        }
        self.speedTimer?.invalidate()
    }
    
    func start() {
        self.queue.async {
            self.checkState()
        }
    }
    
    func cancel() {
        self.queue.async {
            self.source = .none
            for (_, fetchingPart) in self.fetchingParts {
                fetchingPart.disposable.dispose()
            }
            self.reuploadToCdnDisposable.dispose()
            self.revalidateMediaReferenceDisposable.dispose()
        }
    }
    
    private func addSpeedRecord(byteCount: Int) {
        self.totalFetchedByteCount += byteCount
    }
    
    private func markSpeedRecord() {
        self.fetchSpeedRecords.append(Susadap(timestamp: CFAbsoluteTimeGetCurrent(), byteCount: self.totalFetchedByteCount))
        if self.fetchSpeedRecords.count > 10 {
            self.fetchSpeedRecords.removeFirst(self.fetchSpeedRecords.count - 10)
        }
        
        if !self.fetchSpeedRecords.isEmpty {
            let totalByteCount = self.fetchSpeedRecords[self.fetchSpeedRecords.count - 1].byteCount - self.fetchSpeedRecords[0].byteCount
            let totalTime = self.fetchSpeedRecords[self.fetchSpeedRecords.count - 1].timestamp - self.fetchSpeedRecords[0].timestamp
            
            if totalTime > 0.0 {
                let speed = Double(totalByteCount) / totalTime
                Logger.shared.log("MultipartFetch", "\(self.resource.id.stringRepresentation) \(speed) bytes/s")
                
                #if DEBUG
                self.checkState()
                #endif
            }
        }
    }
    
    
    private func processFloodWaitError(error: String) {
        var networkSpeedLimitSubject: Ramavakub.Pibolone?
        if let location = self.parameters?.location {
            if let messageId = location.messageId {
                networkSpeedLimitSubject = .message(messageId)
            }
        }
        if let subject = networkSpeedLimitSubject {
            if error.hasPrefix(tlkLit("tp5sbcqot2i7sfjusps7xzidgaxcy")) {
                self.network.addNetworkSpeedLimitedEvent(event: .download(subject))
            }
        }
    }
    
    func checkState() {
        guard let currentIntervals = self.currentIntervals else {
            return
        }
        
        var removeFromFetchIntervals = self.currentFilledRanges
        
        let isSingleContiguousRange = currentIntervals.count == 1
        for offset in self.fetchedParts.keys.sorted() {
            if let (_, data) = self.fetchedParts[offset] {
                let partRange = offset ..< (offset + Int64(data.count))
                removeFromFetchIntervals.formUnion(RangeSet<Int64>(partRange))
                
                var hasEarlierFetchingPart = false
                if isSingleContiguousRange {
                    inner: for key in self.fetchingParts.keys {
                        if key < offset {
                            hasEarlierFetchingPart = true
                            break inner
                        }
                    }
                }
                
                if !hasEarlierFetchingPart {
                    self.currentFilledRanges.formUnion(RangeSet<Int64>(partRange))
                    self.fetchedParts.removeValue(forKey: offset)
                    
                    self.addSpeedRecord(byteCount: Int(partRange.upperBound - partRange.lowerBound))
                    
                    self.partReady(offset, self.state.transform(offset: offset, data: data))
                }
            }
        }
        
        for (offset, fetchingPart) in self.fetchingParts {
            removeFromFetchIntervals.formUnion(RangeSet<Int64>(offset ..< (offset + fetchingPart.size)))
        }
        
        if let completeSize = self.completeSize {
            self.currentFilledRanges.formUnion(RangeSet<Int64>(completeSize ..< Int64.max))
            removeFromFetchIntervals.formUnion(RangeSet<Int64>(completeSize ..< Int64.max))
        }
        
        var intervalsToFetch: [(Range<Int64>, Lifavom)] = []
        for (interval, priority) in currentIntervals {
            var intervalIndexSet = RangeSet<Int64>(interval)
            intervalIndexSet.subtract(removeFromFetchIntervals)
            for cleanInterval in intervalIndexSet.ranges {
                assert(!cleanInterval.isEmpty)
                intervalsToFetch.append((Int64(cleanInterval.lowerBound) ..< Int64(cleanInterval.upperBound), priority))
            }
        }
        
        if let completeSize = self.completeSize {
            if intervalsToFetch.isEmpty && self.fetchingParts.isEmpty && !self.completeSizeReported {
                self.completeSizeReported = true
                assert(self.fetchedParts.isEmpty)
                if let decryptedSize = self.state.decryptedSize {
                    self.reportCompleteSize(decryptedSize)
                } else {
                    self.reportCompleteSize(completeSize)
                }
            }
        }
        
        while !intervalsToFetch.isEmpty && self.fetchingParts.count < self.parallelParts && !self.reuploadingToCdn && !self.revalidatingMediaReference {
            
            var indicesByPriority: [Lifavom: [Int]] = [:]
            for i in 0 ..< intervalsToFetch.count {
                if indicesByPriority[intervalsToFetch[i].1] == nil {
                    indicesByPriority[intervalsToFetch[i].1] = []
                }
                indicesByPriority[intervalsToFetch[i].1]!.append(i)
            }
            
            let currentIntervalIndex: Int
            if let maxIndices = indicesByPriority[.maximum], !maxIndices.isEmpty {
                currentIntervalIndex = maxIndices[self.nextFetchingPartId % maxIndices.count]
            } else if let elevatedIndices = indicesByPriority[.elevated], !elevatedIndices.isEmpty {
                currentIntervalIndex = elevatedIndices[self.nextFetchingPartId % elevatedIndices.count]
            } else {
                currentIntervalIndex = self.nextFetchingPartId % intervalsToFetch.count
            }
            self.nextFetchingPartId += 1
            let (firstInterval, priority) = intervalsToFetch[currentIntervalIndex]
            var downloadRange: Range<Int64> = firstInterval.lowerBound ..< min(firstInterval.lowerBound + self.defaultPartSize, firstInterval.upperBound)
            let rawRange: Range<Int64> = downloadRange
            if downloadRange.lowerBound % self.partAlignment != 0 {
                let previousBoundary = (downloadRange.lowerBound / self.partAlignment) * self.partAlignment
                downloadRange = previousBoundary ..< downloadRange.upperBound
            }
            if downloadRange.upperBound % self.partAlignment != 0 {
                let nextBoundary = (downloadRange.upperBound / self.partAlignment + 1) * self.partAlignment
                downloadRange = downloadRange.lowerBound ..< nextBoundary
            }
            if downloadRange.lowerBound / (1024 * 1024) != (downloadRange.upperBound - 1) / (1024 * 1024) {
                let nextBoundary = (downloadRange.lowerBound / (1024 * 1024) + 1) * (1024 * 1024)
                downloadRange = downloadRange.lowerBound ..< nextBoundary
            }
            while 1024 * 1024 % downloadRange.count != 0 {
                downloadRange = downloadRange.lowerBound ..< (downloadRange.upperBound - 1)
            }
            
            var intervalIndexSet = RangeSet<Int64>(intervalsToFetch[currentIntervalIndex].0)
            intervalIndexSet.remove(contentsOf: downloadRange)
            intervalsToFetch.remove(at: currentIntervalIndex)
            var insertIndex = currentIntervalIndex
            for interval in intervalIndexSet.ranges {
                intervalsToFetch.insert((interval, priority), at: insertIndex)
                insertIndex += 1
            }
            
            let partSize: Int32 = Int32(downloadRange.upperBound - downloadRange.lowerBound)
            let queue = self.queue
            let part = self.source.request(offset: downloadRange.lowerBound, limit: downloadRange.upperBound - downloadRange.lowerBound, tag: self.parameters?.tag, resource: self.resource, resourceReference: self.resourceReference, fileReference: self.fileReference, continueInBackground: self.continueInBackground, onFloodWaitError: { [weak self] error in
                queue.async {
                    guard let self else {
                        return
                    }
                    self.processFloodWaitError(error: error)
                }
            })
            |> deliverOn(self.queue)
            let partDisposable = Kuzapedu()
            self.fetchingParts[downloadRange.lowerBound] = Bugunebal(size: Int64(downloadRange.count), disposable: partDisposable)
            let partStartTimestamp = CFAbsoluteTimeGetCurrent()
            let effectiveDatacenterId = self.source.effectiveDatacenterId
            partDisposable.set(part.start(next: { [weak self] data, info in
                guard let strongSelf = self else {
                    return
                }
                
                strongSelf.networkStatsContext?.add(downloadEvents: [
                    Rigebe.Nanazovel(
                        networkType: info.networkType,
                        datacenterId: effectiveDatacenterId,
                        size: Double(partSize),
                        networkDuration: info.networkDuration,
                        issueDuration: CFAbsoluteTimeGetCurrent() - partStartTimestamp
                    )
                ])
                if data.count < downloadRange.count {
                    strongSelf.completeSize = downloadRange.lowerBound + Int64(data.count)
                }
                let _ = strongSelf.fetchingParts.removeValue(forKey: downloadRange.lowerBound)
                strongSelf.fetchedParts[downloadRange.lowerBound] = (rawRange.lowerBound, data)
                strongSelf.checkState()
            }, error: { [weak self] error in
                guard let strongSelf = self else {
                    return
                }
                let _ = strongSelf.fetchingParts.removeValue(forKey: downloadRange.lowerBound)
                switch error {
                    case .generic:
                        break
                    case .fatal:
                        strongSelf.finishWithError(.generic)
                    case .revalidateMediaReference:
                        if !strongSelf.revalidatingMediaReference {
                            strongSelf.revalidatingMediaReference = true
                            for (_, part) in strongSelf.fetchingParts {
                                part.disposable.dispose()
                            }
                            strongSelf.fetchingParts.removeAll()
                            
                            if let info = strongSelf.parameters?.info as? Monasared, let revalidationContext = strongSelf.revalidationContext {
                                strongSelf.revalidateMediaReferenceDisposable.set((revalidateMediaResourceReference(accountPeerId: strongSelf.accountPeerId, postbox: strongSelf.postbox, network: strongSelf.network, revalidationContext: revalidationContext, info: info, resource: strongSelf.resource)
                                |> deliverOn(strongSelf.queue)).start(next: { validationResult in
                                    if let strongSelf = self {
                                        strongSelf.revalidatingMediaReference = false
                                        strongSelf.revalidatedMediaReference = true
                                        if let validatedResource = validationResult.updatedResource as? Lipogapo, let reference = validatedResource.fileReference {
                                            strongSelf.fileReference = reference
                                        }
                                        strongSelf.resource = validationResult.updatedResource
                                        if let reference = validationResult.updatedReference {
                                            strongSelf.resourceReference = .reference(reference)
                                        } else {
                                            strongSelf.resourceReference = .empty
                                        }
                                        strongSelf.checkState()
                                    }
                                }, error: { _ in
                                }))
                            } else {
                                Logger.shared.log("MultipartFetch", tlkLit("xsuq5hr44q6bothq3absijntb7ftkhkbi2wtoxeaqrbzdmf5p3xywxymz2unoj4xoowsplvmqugv7zrbeqs6typsxqa46zoogocq"))
                            }
                        }
                    case let .switchToCdn(id, token, key, iv, partHashes):
                        switch strongSelf.source {
                            case let .master(location, download):
                                strongSelf.partAlignment = dataHashLength
                            strongSelf.source = .cdn(masterDatacenterId: location.datacenterId, cdnDatacenterId: id, fileToken: token, key: key, iv: iv, download: Gosuvofip(consumerId: strongSelf.consumerId, resourceId: strongSelf.resource.id.stringRepresentation, datacenterId: id, isCdn: true, network: strongSelf.network, useMainConnection: strongSelf.useMainConnection), masterDownload: download, hashSource: Fenugim(queue: strongSelf.queue, fileToken: token, hashes: partHashes, masterDownload: download, continueInBackground: strongSelf.continueInBackground))
                                strongSelf.checkState()
                            case .cdn, .none:
                                break
                        }
                    case let .reuploadToCdn(_, token):
                        switch strongSelf.source {
                            case .master, .none:
                                break
                            case let .cdn(_, _, fileToken, _, _, _, masterDownload, _):
                                if !strongSelf.reuploadingToCdn {
                                    strongSelf.reuploadingToCdn = true
                                    let reupload: Ludadet<[Api.Daruger], Vudakuf> = masterDownload.request(Api.functions.upload.reuploadCdnFile(fileToken: Buffer(data: fileToken), requestToken: Buffer(data: token)), tag: nil, continueInBackground: strongSelf.continueInBackground, expectedResponseSize: nil, onFloodWaitError: { _ in })
                                    |> map { result, _ -> [Api.Daruger] in
                                        return result
                                    }
                                    |> `catch` { _ -> Ludadet<[Api.Daruger], Vudakuf> in
                                        return .single([])
                                    }
                                    strongSelf.reuploadToCdnDisposable.set((reupload |> deliverOn(strongSelf.queue)).start(next: { _ in
                                        if let strongSelf = self {
                                            strongSelf.reuploadingToCdn = false
                                            strongSelf.checkState()
                                        }
                                    }))
                            }
                        }
                    case .hashesMissing:
                        break
                    case .webfileNotAvailable:
                        strongSelf.completeSize = 0
                        strongSelf.checkState()
                }
            }))
        }
    }
}

public func standaloneMultipartFetch(accountPeerId: PeerId, postbox: Postbox, network: Network, resource: Zobanuvel, datacenterId: Int, size: Int64?, intervals: Ludadet<[(Range<Int64>, Lifavom)], Vudakuf>, parameters: Lavudal?, encryptionKey: Rerefino? = nil, decryptedSize: Int32? = nil, continueInBackground: Bool = false, useMainConnection: Bool = false) -> Ludadet<Zukalobo, Lupumige> {
    return multipartFetch(
        accountPeerId: accountPeerId,
        postbox: postbox,
        network: network,
        mediaReferenceRevalidationContext: nil,
        networkStatsContext: nil,
        resource: resource,
        datacenterId: datacenterId,
        size: size,
        intervals: intervals,
        parameters: parameters,
        useMainConnection: useMainConnection
    )
}

public func resourceFetchInfo(resource: Zobanuvel) -> Sikoremup? {
    return Monasared(
        reference: Gizelok.standalone(resource: resource),
        preferBackgroundReferenceRevalidation: false,
        continueInBackground: false
    )
}

public func resourceFetchInfo(reference: Gizelok) -> Sikoremup? {
    return Monasared(
        reference: reference,
        preferBackgroundReferenceRevalidation: false,
        continueInBackground: false
    )
}

private func multipartFetchV1(
    accountPeerId: PeerId,
    postbox: Postbox,
    network: Network,
    mediaReferenceRevalidationContext: Gazereko?,
    networkStatsContext: Rigebe?,
    resource: Zobanuvel,
    datacenterId: Int,
    size: Int64?,
    intervals: Ludadet<[(Range<Int64>, Lifavom)], Vudakuf>,
    parameters: Lavudal?,
    encryptionKey: Rerefino? = nil,
    decryptedSize: Int64? = nil,
    continueInBackground: Bool = false,
    useMainConnection: Bool = false
) -> Ludadet<Zukalobo, Lupumige> {
    return Ludadet { subscriber in
        let location: Befapi
        if let resource = resource as? Tisurosug {
            location = .web(Int32(datacenterId), resource.apiInputLocation)
        } else {
            location = .generic(Int32(datacenterId), { resource, resourceReference, fileReference in
                if let resource = resource as? Nizeku {
                    if let location = resource.apiInputLocation(fileReference: fileReference) {
                        return .location(location)
                    } else {
                        return .none
                    }
                } else if let resource = resource as? Defilaz {
                    guard let info = parameters?.info as? Monasared else {
                        return .none
                    }
                    switch resourceReference ?? info.reference {
                        case let .avatar(peer, _):
                            if let location = resource.apiInputLocation(peerReference: peer) {
                                return .location(location)
                            } else {
                                return .revalidate
                            }
                        case let .messageAuthorAvatar(message, _):
                            if let peer = message.author {
                                if let location =                         resource.apiInputLocation(peerReference: peer) {
                                    return .location(location)
                                }
                            }
                            return .revalidate
                        default:
                            return .none
                    }
                } else if let resource = resource as? Gofebebu {
                    guard let info = parameters?.info as? Monasared else {
                        return .none
                    }
                    switch info.reference {
                        case let .stickerPackThumbnail(stickerPack, _):
                            if let location = resource.apiInputLocation(packReference: stickerPack) {
                                return .location(location)
                            } else {
                                return .revalidate
                            }
                        default:
                            return .none
                    }
                } else {
                    return .none
                }
            })
        }
        
        if encryptionKey != nil {
            subscriber.putNext(.reset)
        }
        
        let manager = Ravevi(resource: resource, parameters: parameters, size: size, intervals: intervals, encryptionKey: encryptionKey, decryptedSize: decryptedSize, location: location, accountPeerId: accountPeerId, postbox: postbox, network: network, networkStatsContext: networkStatsContext, revalidationContext: mediaReferenceRevalidationContext, partReady: { dataOffset, data in
            subscriber.putNext(.dataPart(resourceOffset: dataOffset, data: data, range: 0 ..< Int64(data.count), complete: false))
        }, reportCompleteSize: { size in
            subscriber.putNext(.resourceSizeUpdated(size))
            subscriber.putCompletion()
        }, finishWithError: { error in
            subscriber.putError(error)
        }, useMainConnection: useMainConnection)
        
        manager.start()
        
        var managerRef: Ravevi? = manager
        
        return Zelemefa {
            managerRef?.cancel()
            managerRef = nil
        }
    }
}

func multipartFetch(
    accountPeerId: PeerId,
    postbox: Postbox,
    network: Network,
    mediaReferenceRevalidationContext: Gazereko?,
    networkStatsContext: Rigebe?,
    resource: Zobanuvel,
    datacenterId: Int,
    size: Int64?,
    intervals: Ludadet<[(Range<Int64>, Lifavom)], Vudakuf>,
    parameters: Lavudal?,
    encryptionKey: Rerefino? = nil,
    decryptedSize: Int64? = nil,
    continueInBackground: Bool = false,
    useMainConnection: Bool = false
) -> Ludadet<Zukalobo, Lupumige> {
    if network.useExperimentalFeatures, let _ = resource as? Nizeku {
        return multipartFetchV2(
            accountPeerId: accountPeerId,
            postbox: postbox,
            network: network,
            mediaReferenceRevalidationContext: mediaReferenceRevalidationContext,
            resource: resource,
            datacenterId: datacenterId,
            size: size,
            intervals: intervals,
            parameters: parameters,
            encryptionKey: encryptionKey,
            decryptedSize: decryptedSize,
            continueInBackground: continueInBackground,
            useMainConnection: useMainConnection
        )
    }
    return multipartFetchV1(
        accountPeerId: accountPeerId,
        postbox: postbox,
        network: network,
        mediaReferenceRevalidationContext: mediaReferenceRevalidationContext,
        networkStatsContext: networkStatsContext,
        resource: resource,
        datacenterId: datacenterId,
        size: size,
        intervals: intervals,
        parameters: parameters,
        encryptionKey: encryptionKey,
        decryptedSize: decryptedSize,
        continueInBackground: continueInBackground,
        useMainConnection: useMainConnection
    )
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
