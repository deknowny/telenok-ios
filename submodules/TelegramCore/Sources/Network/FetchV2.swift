import Foundation
import TlkVault
import TlkReactive
import TlkRanges
internal import Palinunob
import TlkWireCrypto

private let possiblePartLengths: [Int64] = [1, 2, 4, 8, 16, 32, 64, 128, 256, 512, 1024, 2048, 4096, 8192, 16384, 32768, 65536, 131072, 262144, 524288, 1048576]

private func alignPartFetchRange(partRange: Range<Int64>, minPartSize: Int64, maxPartSize: Int64, alignment: Int64, boundaryLimit: Int64) -> (partRange: Range<Int64>, fetchRange: Range<Int64>) {
    var partRange = partRange
    
    let lowerPartitionIndex = partRange.lowerBound / boundaryLimit
    let upperPartitionIndex = (partRange.upperBound - 1) / boundaryLimit
    if lowerPartitionIndex != upperPartitionIndex {
        partRange = partRange.lowerBound ..< (upperPartitionIndex * boundaryLimit)
    }
    
    let absolutePartLowerBound = (partRange.lowerBound / boundaryLimit) * boundaryLimit
    let absolutePartUpperBound = absolutePartLowerBound + boundaryLimit
    let maxPartRange = absolutePartLowerBound ..< absolutePartUpperBound
    
    let alignedPartLowerBound = (partRange.lowerBound / alignment) * alignment
    let alignmentDifference = partRange.lowerBound - alignedPartLowerBound
    if (partRange.upperBound - alignmentDifference) > partRange.lowerBound {
        partRange = partRange.lowerBound ..< (partRange.upperBound - alignmentDifference)
    }
    
    var selectedPartLength: Int64?
    if minPartSize == maxPartSize {
        assert(possiblePartLengths.contains(minPartSize))
        selectedPartLength = minPartSize
    } else {
        for partLength in possiblePartLengths {
            if partLength >= minPartSize && partLength <= maxPartSize && partLength >= partRange.upperBound - alignedPartLowerBound {
                selectedPartLength = partLength
                break
            }
        }
    }
    
    guard let fetchPartLength = selectedPartLength else {
        preconditionFailure(file: #fileID)
    }
    
    var fetchRange = alignedPartLowerBound ..< (alignedPartLowerBound + fetchPartLength)
    
    if fetchRange.upperBound > maxPartRange.upperBound {
        fetchRange = (maxPartRange.upperBound - fetchPartLength) ..< maxPartRange.upperBound
    }
    
    assert(fetchRange.lowerBound >= maxPartRange.lowerBound)
    assert(fetchRange.lowerBound % alignment == 0)
    assert(possiblePartLengths.contains(fetchRange.upperBound - fetchRange.lowerBound))
    assert(fetchRange.lowerBound <= partRange.lowerBound && fetchRange.upperBound >= partRange.upperBound)
    assert(fetchRange.lowerBound / boundaryLimit == (fetchRange.upperBound - 1) / boundaryLimit)
    
    return (partRange, fetchRange)
}

// The bytes of a file still to fetch, one set per priority (`Lifavom.rawValue`). A range asked for at several
// priorities is only in the highest one, so it is fetched once.
func fetchV2PriorityRanges(required: [(range: Range<Int64>, priority: Int)], knownSize: Int64?, excluded: RangeSet<Int64>) -> [RangeSet<Int64>] {
    var result: [RangeSet<Int64>] = Array(repeating: RangeSet<Int64>(), count: 3)
    for item in required {
        result[item.priority].formUnion(RangeSet<Int64>(item.range))
    }
    var inHigherPriorities = RangeSet<Int64>()
    for i in (0 ..< result.count).reversed() {
        if let knownSize {
            result[i].remove(contentsOf: knownSize ..< Int64.max)
        }
        result[i].subtract(inHigherPriorities)
        result[i].subtract(excluded)
        inHigherPriorities.formUnion(result[i])
    }
    return result
}

// The next part: from the first range of the highest priority that has one, aligned for the request. Its bytes leave every
// priority's ranges. A higher priority is never made to wait for a lower one: a playing video's range is not shared
// round-robin with a preload of the same file.
func fetchV2TakeNextPart(ranges: inout [RangeSet<Int64>], partSize: Int64, minPartSize: Int64, maxPartSize: Int64, alignment: Int64, boundaryLimit: Int64) -> (partRange: Range<Int64>, fetchRange: Range<Int64>)? {
    for priorityIndex in (0 ..< ranges.count).reversed() {
        guard let firstRange = ranges[priorityIndex].ranges.first else {
            continue
        }
        let part = alignPartFetchRange(
            partRange: firstRange.lowerBound ..< min(firstRange.upperBound, firstRange.lowerBound + partSize),
            minPartSize: minPartSize,
            maxPartSize: maxPartSize,
            alignment: alignment,
            boundaryLimit: boundaryLimit
        )
        for i in 0 ..< ranges.count {
            ranges[i].remove(contentsOf: part.fetchRange)
        }
        return part
    }
    return nil
}

// The resources this process has refreshed a file reference of, for the log only.
private let fetchV2RefreshedFileReferences = Atomic<Set<String>>(value: Set())

private let fastDownloadMasterPendingParts = 16
private let fastDownloadCdnPendingParts = 32
private let fastDownloadInitialWindow = 6
private let fastDownloadMinWindow = 2
private let fastDownloadFastPartLatency = 1.0
private let fastDownloadSlowPartLatency = 2.0
private let fastDownloadSmallPartSize: Int64 = 128 * 1024
private let fastDownloadLargePartSize: Int64 = 512 * 1024
private let fastDownloadLargePartThroughput: Double = 4.0 * 1024.0 * 1024.0
private let fastDownloadSmallPartThroughput: Double = 1.5 * 1024.0 * 1024.0
private let maxCdnFailuresBeforeFallback = 4
private let maxCdnReuploadsPerBlock = 3
private let maxCdnTokenRefreshes = 3

func cdnRedirectKeyMaterialIsValid(encryptionKey: Data, encryptionIv: Data) -> Bool {
    return encryptionKey.count == 32 && encryptionIv.count == 16
}

private let cdnHashBlockLength: Int64 = 128 * 1024

func cdnPartLengthIsAcceptable(offset: Int64, requestedLength: Int64, receivedLength: Int64, knownSize: Int64?) -> Bool {
    if receivedLength > requestedLength {
        return false
    }
    if let knownSize {
        if offset + receivedLength > knownSize {
            return false
        }
        return receivedLength == requestedLength || offset + receivedLength == knownSize
    }
    if receivedLength == requestedLength {
        return true
    }
    return (offset + receivedLength) % cdnHashBlockLength != 0
}

private final class Babakel {
    private final class Modamam {
        let partRange: Range<Int64>
        let fetchRange: Range<Int64>
        var disposable: Zinetu?
        
        init(
            partRange: Range<Int64>,
            fetchRange: Range<Int64>
        ) {
            self.partRange = partRange
            self.fetchRange = fetchRange
        }
        
        deinit {
            self.disposable?.dispose()
        }
    }
    
    private final class Razofe {
        let partRange: Range<Int64>
        let fetchRange: Range<Int64>
        let fetchedData: Data
        let cleanData: Data
        
        init(
            partRange: Range<Int64>,
            fetchRange: Range<Int64>,
            fetchedData: Data,
            cleanData: Data
        ) {
            self.partRange = partRange
            self.fetchRange = fetchRange
            self.fetchedData = fetchedData
            self.cleanData = cleanData
        }
    }
    
    private final class Rolugipu {
        let range: Range<Int64>
        var disposable: Zinetu?
        
        init(range: Range<Int64>) {
            self.range = range
        }
        
        deinit {
            self.disposable?.dispose()
        }
    }
    
    private final class Fokukinuv {
        let block: Int64
        var ranges: RangeSet<Int64>
        var disposable: Zinetu?
        
        init(block: Int64, range: Range<Int64>) {
            self.block = block
            self.ranges = RangeSet<Int64>(range)
        }
        
        deinit {
            self.disposable?.dispose()
        }
    }
    
    private final class Korusa {
        let range: Range<Int64>
        let data: Data
        
        init(range: Range<Int64>, data: Data) {
            self.range = range
            self.data = data
        }
    }
    
    private final class Vafapem {
        let id: Int
        let sourceDatacenterId: Int
        let fileToken: Data
        let encryptionKey: Data
        let encryptionIv: Data
        
        init(
            id: Int,
            sourceDatacenterId: Int,
            fileToken: Data,
            encryptionKey: Data,
            encryptionIv: Data
        ) {
            self.id = id
            self.sourceDatacenterId = sourceDatacenterId
            self.fileToken = fileToken
            self.encryptionKey = encryptionKey
            self.encryptionIv = encryptionIv
        }
    }
    
    private final class Bulame {
        let fetchRange: Range<Int64>
        let fetchedData: Data
        
        init(fetchRange: Range<Int64>, fetchedData: Data) {
            self.fetchRange = fetchRange
            self.fetchedData = fetchedData
        }
    }
    
    private enum Domosazu {
        case datacenter(Int)
        case cdn(Vafapem)
    }
    
    private final class Zukadap {
        let aesKey: Data
        var aesIv: Data
        let decryptedSize: Int64
        var offset: Int = 0
        
        init(aesKey: Data, aesIv: Data, decryptedSize: Int64) {
            self.aesKey = aesKey
            self.aesIv = aesIv
            self.decryptedSize = decryptedSize
        }
        
        func tryDecrypt(data: Data, offset: Int, loggingIdentifier: String) -> Data? {
            if offset == self.offset {
                var decryptedData = data
                if self.decryptedSize == 0 {
                    Logger.shared.log("FetchV2", "\(loggingIdentifier)\(tlkLit("gekhmelfkcnyaxicuml5clnedaj777z4vv7q"))\(offset) ..< \(offset + data.count)\(tlkLit("gt3e4etdsc56ask2y5logh3vdfqd7lsacq"))")
                    return nil
                }
                if self.aesKey.count != 32 || self.aesIv.count != 32 {
                    Logger.shared.log("FetchV2", "\(loggingIdentifier)\(tlkLit("gekhmelfkcnyaxicuml5clnedaj777z4vv7q"))\(offset) ..< \(offset + data.count)\(tlkLit("f6gicgut7f4ajmrcwcpkrtkq47obg3fnfhdb5dfhze7f3cy"))\(self.aesKey.count) iv=\(self.aesIv.count))")
                    return nil
                }
                if decryptedData.count % 16 != 0 {
                    Logger.shared.log("FetchV2", "\(loggingIdentifier)\(tlkLit("gekhmelfkcnyaxicuml5clnedaj777z4vv7q"))\(offset) ..< \(offset + data.count)\(tlkLit("d2w4ow6te2s3x5hnw7dipea6nnlwkz2h73qeywweif5ypqcuwkiq"))")
                }
                let decryptedDataCount = decryptedData.count
                decryptedData.withUnsafeMutableBytes { rawBytes -> Void in
                    let bytes = rawBytes.baseAddress!.assumingMemoryBound(to: UInt8.self)
                    self.aesIv.withUnsafeMutableBytes { rawIv -> Void in
                        let iv = rawIv.baseAddress!.assumingMemoryBound(to: UInt8.self)
                        TlkWireAES.igeInPlace(bytes, length: decryptedDataCount, key: self.aesKey, iv: iv, encrypt: false)
                    }
                }
                if self.offset + decryptedData.count > self.decryptedSize {
                    decryptedData.count = Int(self.decryptedSize) - self.offset
                }
                self.offset += decryptedData.count
                Logger.shared.log("FetchV2", "\(loggingIdentifier)\(tlkLit("2qhiutferh6vfnpu3q4qkdfdhqsq"))\(offset) ..< \(offset + data.count)\(tlkLit("jl2badtf5ajeq4txzzzzfp6gwe"))\(self.offset))")
                return decryptedData
            } else {
                return nil
            }
        }
    }
    
    private final class Vonubif {
        let fetchLocation: Domosazu
        var partSize: Int64
        let minPartSize: Int64
        let maxPartSize: Int64
        let partAlignment: Int64
        let partDivision: Int64
        let maxPendingParts: Int
        
        var pendingParts: [Modamam] = []
        var completedRanges = RangeSet<Int64>()
        
        var decryptionState: Zukadap?
        var pendingReadyParts: [Razofe] = []
        var completedHashRanges = RangeSet<Int64>()
        var pendingHashRanges: [Rolugipu] = []
        var hashRanges: [Int64: Korusa] = [:]
        var pendingCdnReuploads: [Fokukinuv] = []
        var window: Int = fastDownloadInitialWindow
        var lastWindowDecrease: Double = 0.0
        var recentParts: [(time: Double, bytes: Int64)] = []
        
        init(
            fetchLocation: Domosazu,
            partSize: Int64,
            minPartSize: Int64,
            maxPartSize: Int64,
            partAlignment: Int64,
            partDivision: Int64,
            maxPendingParts: Int,
            decryptionState: Zukadap?
        ) {
            self.fetchLocation = fetchLocation
            self.partSize = partSize
            self.minPartSize = minPartSize
            self.maxPartSize = maxPartSize
            self.partAlignment = partAlignment
            self.partDivision = partDivision
            self.maxPendingParts = maxPendingParts
            self.decryptionState = decryptionState
        }
        
        deinit {
            for pendingPart in self.pendingParts {
                pendingPart.disposable?.dispose()
            }
            for pendingHashRange in self.pendingHashRanges {
                pendingHashRange.disposable?.dispose()
            }
            for pendingCdnReupload in self.pendingCdnReuploads {
                pendingCdnReupload.disposable?.dispose()
            }
        }
    }
    
    private final class Leziram {
        let cdnData: Vafapem
        let refreshToken: Data
        var disposable: Zinetu?
        
        init(cdnData: Vafapem, refreshToken: Data) {
            self.cdnData = cdnData
            self.refreshToken = refreshToken
        }
        
        deinit {
            self.disposable?.dispose()
        }
    }
    
    private final class Nititosov {
        let fetchLocation: Domosazu
        var disposable: Zinetu?
        
        init(
            fetchLocation: Domosazu
        ) {
            self.fetchLocation = fetchLocation
        }
        
        deinit {
            self.disposable?.dispose()
        }
    }
    
    private enum Bozemevek {
        case fetching(Vonubif)
        case reuploadingToCdn(Leziram)
        case refreshingFileReference(Nititosov)
        case failed
    }
    
    private struct Nigana: Equatable {
        let value: Range<Int64>
        let priority: Lifavom
        
        init(
            value: Range<Int64>,
            priority: Lifavom
        ) {
            self.value = value
            self.priority = priority
        }
    }
    
    private final class Pirimasiv {
        private let queue: Tafomefe
        
        private let accountPeerId: PeerId
        private let postbox: Postbox
        private let network: Network
        private let mediaReferenceRevalidationContext: Gazereko?
        private var resource: Zobanuvel
        private let datacenterId: Int
        private let size: Int64?
        private let parameters: Lavudal?
        private let encryptionKey: Rerefino?
        private let decryptedSize: Int64?
        private let continueInBackground: Bool
        private let useMainConnection: Bool
        private let onNext: (Zukalobo) -> Void
        private let onError: (Lupumige) -> Void
        
        private let consumerId: Int64
        
        private var knownSize: Int64?
        private var didReportKnownSize: Bool = false
        private var updatedFileReference: Data?
        
        private var requiredRangesDisposable: Zinetu?
        private var requiredRanges: [Nigana] = []
        
        private let defaultPartSize: Int64
        private let cdnPartSize: Int64
        private let fastDownloads: Bool
        private let masterPendingParts: Int
        private let cdnPendingParts: Int
        private var cdnDisabled: Bool = false
        private var cdnHashFailures: Int = 0
        private var cdnVerificationFailures: Int = 0
        private var cdnTokenRefreshes: Int = 0
        private var cdnReuploadCounts: [Int64: Int] = [:]
        private var cdnReuploadGenerations: [Int64: Int] = [:]
        private var state: Bozemevek?
        private var reportedFailure = false
        
        private let loggingIdentifier: String
        
        init(
            queue: Tafomefe,
            accountPeerId: PeerId,
            postbox: Postbox,
            network: Network,
            mediaReferenceRevalidationContext: Gazereko?,
            resource: Zobanuvel,
            datacenterId: Int,
            size: Int64?,
            intervals: Ludadet<[(Range<Int64>, Lifavom)], Vudakuf>,
            parameters: Lavudal?,
            encryptionKey: Rerefino?,
            decryptedSize: Int64?,
            continueInBackground: Bool,
            useMainConnection: Bool,
            onNext: @escaping (Zukalobo) -> Void,
            onError: @escaping (Lupumige) -> Void
        ) {
            self.queue = queue
            
            self.accountPeerId = accountPeerId
            self.postbox = postbox
            self.network = network
            self.mediaReferenceRevalidationContext = mediaReferenceRevalidationContext
            self.resource = resource
            self.datacenterId = datacenterId
            self.size = size
            self.parameters = parameters
            self.encryptionKey = encryptionKey
            self.decryptedSize = decryptedSize
            self.continueInBackground = continueInBackground
            self.useMainConnection = useMainConnection
            
            self.onNext = onNext
            self.onError = onError
            
            self.consumerId = Int64.random(in: Int64.min ... Int64.max)
            
            self.knownSize = size
            
            /*#if DEBUG
            self.updatedFileReference = Data()
            #endif*/
            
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
            
            self.fastDownloads = network.engineKind == .rust
            if isStory {
                self.defaultPartSize = 512 * 1024
            } else {
                self.defaultPartSize = 128 * 1024
            }
            self.cdnPartSize = 128 * 1024
            self.masterPendingParts = self.fastDownloads ? fastDownloadMasterPendingParts : 6
            self.cdnPendingParts = self.fastDownloads ? fastDownloadCdnPendingParts : 6
            
            // The resource id tells concurrent downloads apart; an Api value prints only its constructor name.
            self.loggingIdentifier = resource.id.stringRepresentation
            
            self.update()
            
            self.requiredRangesDisposable = (intervals
            |> deliverOn(self.queue)).startStrict(next: { [weak self] intervals in
                guard let `self` = self else {
                    return
                }
                let requiredRanges = intervals.map { Nigana(value: $0.0, priority: $0.1) }
                if self.requiredRanges != requiredRanges {
                    self.requiredRanges = requiredRanges
                    self.update()
                }
            })
        }
        
        deinit {
            self.requiredRangesDisposable?.dispose()
        }
        
        private func update() {
            if self.state == nil {
                Logger.shared.log("FetchV2", "\(self.loggingIdentifier)\(tlkLit("umfe5qsbxtofgxipwwynaqel4hagtuyrqw4hpgq7ugd4xxju"))\(self.datacenterId))")
                
                var decryptionState: Zukadap?
                if let encryptionKey = self.encryptionKey, let decryptedSize = self.decryptedSize {
                    decryptionState = Zukadap(aesKey: encryptionKey.aesKey, aesIv: encryptionKey.aesIv, decryptedSize: decryptedSize)
                    self.onNext(.reset)
                }
                
                self.state = .fetching(Vonubif(
                    fetchLocation: .datacenter(self.datacenterId),
                    partSize: self.defaultPartSize,
                    minPartSize: 4 * 1024,
                    maxPartSize: 1 * 1024 * 1024,
                    partAlignment: 4 * 1024,
                    partDivision: 1 * 1024 * 1024,
                    maxPendingParts: self.masterPendingParts,
                    decryptionState: decryptionState
                ))
            }
            guard let state = self.state else {
                return
            }
            
            switch state {
            case let .fetching(state):
                if let knownSize = self.knownSize, !self.didReportKnownSize {
                    self.didReportKnownSize = true
                    self.onNext(.resourceSizeUpdated(knownSize))
                }
                
                do {
                    var removedPendingReadyPartIndices: [Int] = []
                    if let decryptionState = state.decryptionState {
                        while true {
                            var removedSomePendingReadyPart = false
                            for i in 0 ..< state.pendingReadyParts.count {
                                if removedPendingReadyPartIndices.contains(i) {
                                    continue
                                }
                                let pendingReadyPart = state.pendingReadyParts[i]
                                if let resultData = decryptionState.tryDecrypt(data: pendingReadyPart.cleanData, offset: Int(pendingReadyPart.fetchRange.lowerBound), loggingIdentifier: self.loggingIdentifier) {
                                    removedPendingReadyPartIndices.append(i)
                                    removedSomePendingReadyPart = true
                                    self.commitPendingReadyPart(state: state, partRange: pendingReadyPart.partRange, fetchRange: pendingReadyPart.fetchRange, data: resultData)
                                }
                            }
                            if !removedSomePendingReadyPart {
                                break
                            }
                        }
                    } else {
                        for i in 0 ..< state.pendingReadyParts.count {
                            let pendingReadyPart = state.pendingReadyParts[i]
                            if state.completedHashRanges.isSuperset(of: RangeSet<Int64>(pendingReadyPart.fetchRange)) {
                                removedPendingReadyPartIndices.append(i)
                                
                                var checkOffset: Int64 = 0
                                var checkFailed = false
                                while checkOffset < pendingReadyPart.fetchedData.count {
                                    if let hashRange = state.hashRanges[pendingReadyPart.fetchRange.lowerBound + checkOffset] {
                                        var clippedHashRange = hashRange.range
                                        
                                        if pendingReadyPart.fetchRange.lowerBound + Int64(pendingReadyPart.fetchedData.count) < clippedHashRange.lowerBound {
                                            Logger.shared.log("FetchV2", "\(self.loggingIdentifier)\(tlkLit("46lrvkzluow444anwwinlurrcigfq"))\(pendingReadyPart.fetchRange): data range \(clippedHashRange)\(tlkLit("fnnw2crrd6m4kxa7v4e4cn7kk4b27mda4v7q"))\(pendingReadyPart.fetchedData.count))")
                                            checkFailed = true
                                            break
                                        }
                                        clippedHashRange = clippedHashRange.lowerBound ..< min(clippedHashRange.upperBound, pendingReadyPart.fetchRange.lowerBound + Int64(pendingReadyPart.fetchedData.count))
                                        
                                        let partLocalHashRange = (clippedHashRange.lowerBound - pendingReadyPart.fetchRange.lowerBound) ..< (clippedHashRange.upperBound - pendingReadyPart.fetchRange.lowerBound)
                                        
                                        if partLocalHashRange.lowerBound < 0 || partLocalHashRange.upperBound > pendingReadyPart.fetchedData.count {
                                            Logger.shared.log("FetchV2", "\(self.loggingIdentifier)\(tlkLit("46lrvkzluow444anwwinlurrcigfq"))\(pendingReadyPart.fetchRange): data range \(partLocalHashRange)\(tlkLit("fnnw2crrd6m4kxa7v4e4cn7kk4b27mda4v7q"))\(pendingReadyPart.fetchedData.count))")
                                            checkFailed = true
                                            break
                                        }
                                        
                                        let dataToHash = pendingReadyPart.cleanData.subdata(in: Int(partLocalHashRange.lowerBound) ..< Int(partLocalHashRange.upperBound))
                                        let localHash = TlkWireHash.sha256(dataToHash)
                                        if localHash != hashRange.data {
                                            Logger.shared.log("FetchV2", "\(self.loggingIdentifier)\(tlkLit("zxcjw5xodm5ajvawm23uefxoqec3phq"))\(pendingReadyPart.fetchRange): hash mismatch")
                                            checkFailed = true
                                            break
                                        }
                                        
                                        checkOffset += partLocalHashRange.upperBound - partLocalHashRange.lowerBound
                                    } else {
                                        Logger.shared.log("FetchV2", "\(self.loggingIdentifier)\(tlkLit("2qhjwr5gthuepypf244rgbf7fqsq"))\(pendingReadyPart.fetchRange)\(tlkLit("ayiwdik4nvqozeogrno7hs7y3h7hbjubv3bu26s5un7frvxyqkbsytmkny4ri6k7lfdc4zi"))")
                                        checkFailed = true
                                        break
                                    }
                                }
                                if !checkFailed {
                                    self.commitPendingReadyPart(state: state, partRange: pendingReadyPart.partRange, fetchRange: pendingReadyPart.fetchRange, data: pendingReadyPart.cleanData)
                                } else {
                                    Logger.shared.log("FetchV2", "\(self.loggingIdentifier)\(tlkLit("2qhjwr5gthuepypf244rgbf7fqsq"))\(pendingReadyPart.fetchRange)\(tlkLit("7xpq5nrc4grmgni2wginbwz5dubby"))")
                                    if self.fastDownloads {
                                        self.cdnVerificationFailures += 1
                                    }
                                }
                            }
                        }
                    }
                    for index in removedPendingReadyPartIndices.sorted(by: >) {
                        state.pendingReadyParts.remove(at: index)
                    }
                }
                
                if self.fastDownloads, self.cdnVerificationFailures >= maxCdnFailuresBeforeFallback, case let .cdn(cdnData) = state.fetchLocation {
                    self.fallBackToMaster(sourceDatacenterId: cdnData.sourceDatacenterId, reason: "\(self.cdnVerificationFailures)\(tlkLit("7raui535uckedaa7dzsknhj3xhd2a5mkmsfxcfahftsyasdjpa"))")
                    self.update()
                    return
                }
                
                var requiredHashRanges = RangeSet<Int64>()
                for pendingReadyPart in state.pendingReadyParts {
                    //TODO:check if already have hashes
                    if state.decryptionState == nil {
                        requiredHashRanges.formUnion(RangeSet<Int64>(pendingReadyPart.fetchRange))
                    }
                }
                requiredHashRanges.subtract(state.completedHashRanges)
                for pendingHashRange in state.pendingHashRanges {
                    requiredHashRanges.subtract(RangeSet<Int64>(pendingHashRange.range))
                }
                
                let expectedHashRangeLength: Int64 = 1 * 1024 * 1024
                while state.pendingHashRanges.count < state.maxPendingParts {
                    guard let requiredHashRange = requiredHashRanges.ranges.first else {
                        break
                    }
                    let hashRange: Range<Int64> = requiredHashRange.lowerBound ..< (requiredHashRange.lowerBound + expectedHashRangeLength)
                    requiredHashRanges.subtract(RangeSet<Int64>(hashRange))
                    
                    state.pendingHashRanges.append(Babakel.Rolugipu(range: hashRange))
                }
                
                var excludedRanges = state.completedRanges
                for pendingPart in state.pendingParts {
                    excludedRanges.insert(contentsOf: pendingPart.partRange)
                }
                for pendingReadyPart in state.pendingReadyParts {
                    excludedRanges.insert(contentsOf: pendingReadyPart.partRange)
                }
                for pendingCdnReupload in state.pendingCdnReuploads {
                    excludedRanges.formUnion(pendingCdnReupload.ranges)
                }
                var filteredRequiredRanges = fetchV2PriorityRanges(
                    required: self.requiredRanges.map { (range: $0.value, priority: Int($0.priority.rawValue)) },
                    knownSize: self.knownSize,
                    excluded: excludedRanges
                )
                
                var maxPendingParts = state.maxPendingParts
                if self.fastDownloads {
                    maxPendingParts = min(maxPendingParts, state.window)
                }
                if self.knownSize == nil && state.completedRanges.isEmpty {
                    maxPendingParts = 1
                }
                
                if state.pendingParts.count < maxPendingParts && state.pendingReadyParts.count < state.maxPendingParts {
                    var debugRangesString = ""
                    for priorityIndex in 0 ..< 3 {
                        if filteredRequiredRanges[priorityIndex].isEmpty {
                            continue
                        }
                        
                        if !debugRangesString.isEmpty {
                            debugRangesString.append(", ")
                        }
                        debugRangesString.append("priority: \(priorityIndex): [")
                        
                        var isFirst = true
                        for range in filteredRequiredRanges[priorityIndex].ranges {
                            if isFirst {
                                isFirst = false
                            } else {
                                debugRangesString.append(", ")
                            }
                            debugRangesString.append("\(range.lowerBound)..<\(range.upperBound)")
                        }
                        debugRangesString.append("]")
                    }
                    
                    if !debugRangesString.isEmpty {
                        Logger.shared.log("FetchV2", "\(self.loggingIdentifier): will fetch \(debugRangesString)")
                    }
                    
                    while state.pendingParts.count < maxPendingParts && state.pendingReadyParts.count < state.maxPendingParts {
                        guard let (partRange, alignedRange) = fetchV2TakeNextPart(
                            ranges: &filteredRequiredRanges,
                            partSize: state.partSize,
                            minPartSize: state.minPartSize,
                            maxPartSize: state.maxPartSize,
                            alignment: state.partAlignment,
                            boundaryLimit: state.partDivision
                        ) else {
                            break
                        }
                        
                        let storePartRange = alignedRange
                        Logger.shared.log("FetchV2", "\(self.loggingIdentifier): take part \(partRange)\(tlkLit("27gi4y7iau5ebfiomdyfufxyzabl3hq"))\(storePartRange)")
                        
                        let pendingPart = Modamam(
                            partRange: storePartRange,
                            fetchRange: alignedRange
                        )
                        state.pendingParts.append(pendingPart)
                    }
                }
                
                for pendingPart in state.pendingParts {
                    if pendingPart.disposable == nil {
                        self.fetchPart(state: state, part: pendingPart)
                    }
                }
                for pendingHashRange in state.pendingHashRanges {
                    if pendingHashRange.disposable == nil {
                        self.fetchHashRange(state: state, hashRange: pendingHashRange)
                    }
                }
            case let .reuploadingToCdn(state):
                if state.disposable == nil {
                    Logger.shared.log("FetchV2", "\(self.loggingIdentifier)\(tlkLit("kd6aydtuximf27dnyvqjffpr34"))")
                    
                    let reuploadSignal = self.network.multiplexedRequestManager.request(
                        to: .main(state.cdnData.sourceDatacenterId),
                        consumerId: self.consumerId,
                        resourceId: self.resource.id.stringRepresentation,
                        data: Api.functions.upload.reuploadCdnFile(
                            fileToken: Buffer(data: state.cdnData.fileToken),
                            requestToken: Buffer(data: state.refreshToken)
                        ),
                        tag: nil,
                        continueInBackground: self.continueInBackground,
                        expectedResponseSize: nil
                    )
                    
                    let cdnData = state.cdnData
                    
                    state.disposable = (reuploadSignal
                    |> deliverOn(self.queue)).startStrict(next: { [weak self] result in
                        guard let `self` = self else {
                            return
                        }
                        self.state = .fetching(Babakel.Vonubif(
                            fetchLocation: .cdn(cdnData),
                            partSize: self.cdnPartSize,
                            minPartSize: self.cdnPartSize,
                            maxPartSize: self.cdnPartSize * 2,
                            partAlignment: self.cdnPartSize,
                            partDivision: 1 * 1024 * 1024,
                            maxPendingParts: self.cdnPendingParts,
                            decryptionState: nil
                        ))
                        self.update()
                    }, error: { [weak self] error in
                        guard let `self` = self else {
                            return
                        }
                        self.state = .failed
                        self.update()
                    })
                }
            case let .refreshingFileReference(state):
                if state.disposable == nil {
                    // Each fetch of a file starts from its caller's reference, so a second refresh of one in a process is a
                    // later fetch that began with the stale reference again (a long video's segment loads, say).
                    let resourceId = self.resource.id.stringRepresentation
                    var isRepeat = false
                    let _ = fetchV2RefreshedFileReferences.modify { resourceIds in
                        isRepeat = resourceIds.contains(resourceId)
                        var resourceIds = resourceIds.count >= 1000 ? Set<String>() : resourceIds
                        resourceIds.insert(resourceId)
                        return resourceIds
                    }
                    Logger.shared.log("FetchV2", "\(self.loggingIdentifier)\(tlkLit("u74jpfztw2guxlabkeqw7n5qusw55mk45soci77kxw4q"))\(isRepeat ? " again in this process" : "")")
                    
                    if let info = self.parameters?.info as? Monasared, let mediaReferenceRevalidationContext = self.mediaReferenceRevalidationContext {
                        let fetchLocation = state.fetchLocation
                        
                        state.disposable = (revalidateMediaResourceReference(
                            accountPeerId: self.accountPeerId,
                            postbox: self.postbox,
                            network: self.network,
                            revalidationContext: mediaReferenceRevalidationContext,
                            info: info,
                            resource: self.resource
                        )
                        |> deliverOn(self.queue)).startStrict(next: { [weak self] validationResult in
                            guard let `self` = self else {
                                return
                            }
                            
                            if let validatedResource = validationResult.updatedResource as? Lipogapo, let reference = validatedResource.fileReference {
                                self.updatedFileReference = reference
                            }
                            self.resource = validationResult.updatedResource
                            
                            /*if let reference = validationResult.updatedReference {
                             strongSelf.resourceReference = .reference(reference)
                             } else {
                             strongSelf.resourceReference = .empty
                             }*/
                            
                            self.state = .fetching(Vonubif(
                                fetchLocation: fetchLocation,
                                partSize: self.defaultPartSize,
                                minPartSize: 4 * 1024,
                                maxPartSize: self.defaultPartSize,
                                partAlignment: 4 * 1024,
                                partDivision: 1 * 1024 * 1024,
                                maxPendingParts: self.masterPendingParts,
                                decryptionState: nil
                            ))
                            
                            self.update()
                        }, error: { [weak self] _ in
                            guard let `self` = self else {
                                return
                            }
                            self.state = .failed
                            self.update()
                        })
                    } else {
                        Logger.shared.log("FetchV2", "\(self.loggingIdentifier)\(tlkLit("j44jmx6ro2wpi6sx4cwqvfmmsh4ccspxjz23fcpatlqn5jozpmvxcf3ygcjya"))")
                        self.state = .failed
                        self.update()
                    }
                }
            case .failed:
                if !self.reportedFailure {
                    self.reportedFailure = true
                    Logger.shared.log("FetchV2", "\(self.loggingIdentifier): failed")
                    self.onError(.generic)
                }
            }
        }
        
        private func fetchPart(state: Vonubif, part: Modamam) {
            if part.disposable != nil {
                return
            }
            
            enum FilePartResult {
                case data(data: Data, verifyPartHashData: Bulame?)
                case cdnRedirect(Vafapem)
                case cdnRefresh(cdnData: Vafapem, refreshToken: Data)
                case cdnFailure(sourceDatacenterId: Int, error: String)
                case fileReferenceExpired
                case failure
            }
            
            let partRange = part.partRange
            let fetchRange = part.fetchRange
            let requestedLength = part.fetchRange.upperBound - part.fetchRange.lowerBound
            let cdnBlock = fetchRange.lowerBound / (1 * 1024 * 1024)
            let cdnReuploadGeneration = self.cdnReuploadGenerations[cdnBlock] ?? 0
            
            var filePartRequest: Ludadet<FilePartResult, Vudakuf>?
            switch state.fetchLocation {
            case let .cdn(cdnData):
                let requestedOffset = part.fetchRange.lowerBound
                
                let throughputMeter = self.network.downloadThroughputMeter
                filePartRequest = self.network.multiplexedRequestManager.requestWithAdditionalInfo(
                    to: .cdn(cdnData.id),
                    consumerId: self.consumerId,
                    resourceId: self.resource.id.stringRepresentation,
                    data: Api.functions.upload.getCdnFile(
                        fileToken: Buffer(data: cdnData.fileToken),
                        offset: requestedOffset,
                        limit: Int32(requestedLength)
                    ),
                    tag: self.parameters?.tag,
                    continueInBackground: self.continueInBackground,
                    expectedResponseSize: Int32(requestedLength)
                )
                |> mapError { error -> TlkRpcError in
                    return error.0
                }
                |> map { resultAndInfo -> FilePartResult in
                    let (result, info) = resultAndInfo
                    switch result {
                    case let .cdnFile(cdnFileData):
                        let bytes = cdnFileData.bytes
                        throughputMeter.add(bytes: Int64(bytes.size), networkDuration: info.networkDuration, isWifi: info.networkType == .wifi, completedAt: CFAbsoluteTimeGetCurrent())
                        if bytes.size == 0 {
                            return .data(data: Data(), verifyPartHashData: nil)
                        } else {
                            var partIv = cdnData.encryptionIv
                            let partIvCount = partIv.count
                            partIv.withUnsafeMutableBytes { rawBytes -> Void in
                                let bytes = rawBytes.baseAddress!.assumingMemoryBound(to: UInt8.self)
                                var ivOffset: Int32 = Int32(clamping: (requestedOffset / 16)).bigEndian
                                memcpy(bytes.advanced(by: partIvCount - 4), &ivOffset, 4)
                            }
                            
                            let fetchedData = bytes.makeData()
                            guard let decryptedData = TlkWireAES.ctr(fetchedData, key: cdnData.encryptionKey, iv: partIv) else {
                                return .failure
                            }
                            return .data(
                                data: decryptedData,
                                verifyPartHashData: Bulame(fetchRange: fetchRange, fetchedData: fetchedData)
                            )
                        }
                    case let .cdnFileReuploadNeeded(cdnFileReuploadNeededData):
                        let requestToken = cdnFileReuploadNeededData.requestToken
                        return .cdnRefresh(cdnData: cdnData, refreshToken: requestToken.makeData())
                    }
                }
                |> `catch` { [fastDownloads = self.fastDownloads] error -> Ludadet<FilePartResult, Vudakuf> in
                    if fastDownloads {
                        return .single(.cdnFailure(sourceDatacenterId: cdnData.sourceDatacenterId, error: error.errorDescription ?? ""))
                    }
                    return .single(.failure)
                }
            case let .datacenter(sourceDatacenterId):
                if let cloudResource = self.resource as? Nizeku {
                    var fileReference: Data?
                    if let updatedFileReference = self.updatedFileReference {
                        fileReference = updatedFileReference
                    } else if let info = self.parameters?.info as? Monasared {
                        fileReference = info.reference.apiFileReference
                    }
                    if let inputLocation = cloudResource.apiInputLocation(fileReference: fileReference) {
                        let queue = self.queue
                        let throughputMeter = self.network.downloadThroughputMeter
                        filePartRequest = self.network.multiplexedRequestManager.requestWithAdditionalInfo(
                            to: .main(sourceDatacenterId),
                            consumerId: self.consumerId,
                            resourceId: self.resource.id.stringRepresentation,
                            data: Api.functions.upload.getFile(
                                flags: self.fastDownloads && !self.cdnDisabled ? (1 << 1) : 0,
                                location: inputLocation,
                                offset: part.fetchRange.lowerBound,
                                limit: Int32(requestedLength)),
                            tag: self.parameters?.tag,
                            continueInBackground: self.continueInBackground,
                            onFloodWaitError: { [weak self] error in
                                queue.async {
                                    guard let self else {
                                        return
                                    }
                                    self.processFloodWaitError(error: error)
                                }
                            }, expectedResponseSize: Int32(requestedLength)
                        )
                        |> mapError { error -> TlkRpcError in
                            return error.0
                        }
                        |> map { resultAndInfo -> FilePartResult in
                            let (result, info) = resultAndInfo
                            switch result {
                            case let .file(fileData):
                                let bytes = fileData.bytes
                                throughputMeter.add(bytes: Int64(bytes.size), networkDuration: info.networkDuration, isWifi: info.networkType == .wifi, completedAt: CFAbsoluteTimeGetCurrent())
                                return .data(data: bytes.makeData(), verifyPartHashData: nil)
                            case let .fileCdnRedirect(fileCdnRedirectData):
                                let (dcId, fileToken, encryptionKey, encryptionIv, fileHashes) = (fileCdnRedirectData.dcId, fileCdnRedirectData.fileToken, fileCdnRedirectData.encryptionKey.makeData(), fileCdnRedirectData.encryptionIv.makeData(), fileCdnRedirectData.fileHashes)
                                let _ = fileHashes
                                if !cdnRedirectKeyMaterialIsValid(encryptionKey: encryptionKey, encryptionIv: encryptionIv) {
                                    return .cdnFailure(sourceDatacenterId: sourceDatacenterId, error: tlkLit("g37nb5gw3wz7j6j3i2yhnfusq4fzynh4dybnu6q"))
                                }
                                return .cdnRedirect(Vafapem(
                                    id: Int(dcId),
                                    sourceDatacenterId: sourceDatacenterId,
                                    fileToken: fileToken.makeData(),
                                    encryptionKey: encryptionKey,
                                    encryptionIv: encryptionIv
                                ))
                            }
                        }
                        |> `catch` { error -> Ludadet<FilePartResult, Vudakuf> in
                            if error.errorDescription.hasPrefix("FILEREF_INVALID") || error.errorDescription.hasPrefix("FILE_REFERENCE_")  {
                                return .single(.fileReferenceExpired)
                            } else {
                                return .single(.failure)
                            }
                        }
                    }
                }
            }
                
            if let filePartRequest {
                let requestStarted = CFAbsoluteTimeGetCurrent()
                part.disposable = (filePartRequest
                |> deliverOn(self.queue)).startStrict(next: { [weak self, weak state, weak part] result in
                    guard let self, let state, self.isCurrent(state) else {
                        return
                    }
                    
                    if let part {
                        if let index = state.pendingParts.firstIndex(where: { $0 === part }) {
                            state.pendingParts.remove(at: index)
                        }
                    }
                    
                    switch result {
                    case let .data(data, verifyPartHashData):
                        if case let .cdn(cdnData) = state.fetchLocation, !cdnPartLengthIsAcceptable(offset: fetchRange.lowerBound, requestedLength: requestedLength, receivedLength: Int64(data.count), knownSize: self.knownSize) {
                            self.fallBackToMaster(sourceDatacenterId: cdnData.sourceDatacenterId, reason: "\(data.count) of \(requestedLength) bytes at \(fetchRange.lowerBound), known size \(String(describing: self.knownSize))")
                            break
                        }
                        if self.fastDownloads {
                            self.adaptWindow(state: state, latency: CFAbsoluteTimeGetCurrent() - requestStarted, bytes: Int64(data.count))
                        }
                        if let verifyPartHashData {
                            Logger.shared.log("FetchV2", "\(self.loggingIdentifier)\(tlkLit("f37fsa3bsgvpsu2yqnq6welrdewwh7aedu"))\(partRange) (aligned as \(fetchRange)\(tlkLit("k4mvilynca4wkmsody6yd77hnt74j3m7qt6w4"))")
                            
                            state.pendingReadyParts.append(Babakel.Razofe(
                                partRange: partRange,
                                fetchRange: fetchRange,
                                fetchedData: verifyPartHashData.fetchedData,
                                cleanData: data
                            ))
                        } else if state.decryptionState != nil {
                            Logger.shared.log("FetchV2", "\(self.loggingIdentifier)\(tlkLit("f37fsa3bsgvpsu2yqnq6welrdewwh7aedu"))\(partRange) (aligned as \(fetchRange)\(tlkLit("ip6bqbda5amuw53w2j34np6274"))")
                            
                            state.pendingReadyParts.append(Babakel.Razofe(
                                partRange: partRange,
                                fetchRange: fetchRange,
                                fetchedData: data,
                                cleanData: data
                            ))
                        } else {
                            self.commitPendingReadyPart(
                                state: state,
                                partRange: partRange,
                                fetchRange: fetchRange,
                                data: data
                            )
                        }
                    case let .cdnRedirect(cdnData):
                        self.cdnReuploadCounts.removeAll()
                        self.cdnReuploadGenerations.removeAll()
                        let cdnState = Babakel.Vonubif(
                            fetchLocation: .cdn(cdnData),
                            partSize: self.cdnPartSize,
                            minPartSize: self.cdnPartSize,
                            maxPartSize: self.cdnPartSize * 2,
                            partAlignment: self.cdnPartSize,
                            partDivision: 1 * 1024 * 1024,
                            maxPendingParts: self.cdnPendingParts,
                            decryptionState: nil
                        )
                        if self.fastDownloads {
                            cdnState.completedRanges = state.completedRanges
                        }
                        self.state = .fetching(cdnState)
                    case let .cdnRefresh(cdnData, refreshToken):
                        if self.fastDownloads {
                            if (self.cdnReuploadGenerations[cdnBlock] ?? 0) <= cdnReuploadGeneration {
                                self.reuploadCdnPart(state: state, cdnData: cdnData, refreshToken: refreshToken, partRange: partRange)
                            }
                        } else {
                            self.state = .reuploadingToCdn(Leziram(
                                cdnData: cdnData,
                                refreshToken: refreshToken
                            ))
                        }
                    case let .cdnFailure(sourceDatacenterId, error):
                        if error == tlkLit("g37nb5gw3wz7j6j3i2yhnfusq4fzynh4dybnu6q") && self.cdnDisabled {
                            self.state = .failed
                            break
                        }
                        let tokenExpired = error == tlkLit("tp7chaavswhoafjxqx47r3avhuxdy") && self.cdnTokenRefreshes < maxCdnTokenRefreshes
                        if tokenExpired {
                            self.cdnTokenRefreshes += 1
                        }
                        self.fallBackToMaster(sourceDatacenterId: sourceDatacenterId, reason: error, allowRedirect: tokenExpired)
                    case .fileReferenceExpired:
                        self.state = .refreshingFileReference(Nititosov(fetchLocation: state.fetchLocation))
                    case .failure:
                        self.state = .failed
                    }
                    
                    self.update()
                })
            } else {
                //assertionFailure()
            }
        }
        
        private func fetchHashRange(state: Vonubif, hashRange: Rolugipu) {
            let fetchRequest: Ludadet<[Api.Daruger]?, Vudakuf>
            
            switch state.fetchLocation {
            case let .cdn(cdnData):
                Logger.shared.log("FetchV2", "\(self.loggingIdentifier)\(tlkLit("j6notqxi6tl5xtqkm2gatnnwvu6lacmkheq6chq"))\(hashRange.range)")
                
                fetchRequest = self.network.multiplexedRequestManager.request(
                    to: .main(cdnData.sourceDatacenterId),
                    consumerId: self.consumerId,
                    resourceId: self.resource.id.stringRepresentation,
                    data: Api.functions.upload.getCdnFileHashes(fileToken: Buffer(data: cdnData.fileToken), offset: hashRange.range.lowerBound),
                    tag: self.parameters?.tag,
                    continueInBackground: self.continueInBackground,
                    expectedResponseSize: nil
                )
                |> map(Optional.init)
                |> `catch` { _ -> Ludadet<[Api.Daruger]?, Vudakuf> in
                    return .single(nil)
                }
            case .datacenter:
                fetchRequest = .single(nil)
            }
            
            let queue = self.queue
            hashRange.disposable?.dispose()
            hashRange.disposable = (fetchRequest
            |> deliverOn(self.queue)).startStrict(next: { [weak self, weak state, weak hashRange] result in
                queue.async {
                    guard let self, let state, self.isCurrent(state) else {
                        return
                    }
                    
                    if self.fastDownloads, case let .cdn(cdnData) = state.fetchLocation {
                        let filledRange = result.map { self.storeHashes($0, into: state) } ?? RangeSet<Int64>()
                        if let hashRange, let index = state.pendingHashRanges.firstIndex(where: { $0 === hashRange }) {
                            if filledRange.contains(hashRange.range.lowerBound) {
                                self.cdnHashFailures = 0
                                state.pendingHashRanges.remove(at: index)
                            } else {
                                self.cdnHashFailures += 1
                                if self.cdnHashFailures >= maxCdnFailuresBeforeFallback {
                                    self.fallBackToMaster(sourceDatacenterId: cdnData.sourceDatacenterId, reason: "\(tlkLit("pkyquattqoqpywa7znspsdlvjj6wjyicdu"))\(hashRange.range)")
                                    self.update()
                                    return
                                }
                                let delay = min(8.0, 0.5 * pow(2.0, Double(self.cdnHashFailures - 1)))
                                queue.after(delay, { [weak self, weak state, weak hashRange] in
                                    guard let self, let state, let hashRange, self.isCurrent(state) else {
                                        return
                                    }
                                    if let index = state.pendingHashRanges.firstIndex(where: { $0 === hashRange }) {
                                        state.pendingHashRanges.remove(at: index)
                                    }
                                    self.update()
                                })
                            }
                        }
                        self.update()
                        return
                    }
                    
                    if let result {
                        if let hashRange {
                            if let index = state.pendingHashRanges.firstIndex(where: { $0 === hashRange }) {
                                state.pendingHashRanges.remove(at: index)
                            }
                        }
                        
                        var filledRange = RangeSet<Int64>()
                        for hashItem in result {
                            switch hashItem {
                            case let .fileHash(fileHashData):
                                let (offset, limit, hash) = (fileHashData.offset, fileHashData.limit, fileHashData.hash)
                                let rangeValue: Range<Int64> = offset ..< (offset + Int64(limit))
                                filledRange.formUnion(RangeSet<Int64>(rangeValue))
                                state.hashRanges[rangeValue.lowerBound] = Korusa(
                                    range: rangeValue,
                                    data: hash.makeData()
                                )
                                state.completedHashRanges.formUnion(RangeSet<Int64>(rangeValue))
                            }
                        }
                        Logger.shared.log("FetchV2", "\(self.loggingIdentifier)\(tlkLit("gekgug3scwljgwyu7ih4in5cdjak76bbvn7q"))\(filledRange)")
                    }
                    
                    self.update()
                }
            })
        }
        
        private func adaptWindow(state: Vonubif, latency: Double, bytes: Int64) {
            let now = CFAbsoluteTimeGetCurrent()
            if latency > fastDownloadSlowPartLatency {
                if now - state.lastWindowDecrease > latency {
                    state.window = max(fastDownloadMinWindow, state.window / 2)
                    state.lastWindowDecrease = now
                }
            } else if latency < fastDownloadFastPartLatency {
                state.window = min(state.maxPendingParts, state.window + 1)
            }
            
            state.recentParts.append((now, bytes))
            state.recentParts.removeAll(where: { now - $0.time > 2.0 })
            guard case .datacenter = state.fetchLocation, state.recentParts.count >= 4 else {
                return
            }
            let span = max(0.25, now - state.recentParts[0].time)
            let throughput = Double(state.recentParts.reduce(Int64(0), { $0 + $1.bytes })) / span
            if throughput >= fastDownloadLargePartThroughput {
                state.partSize = min(state.maxPartSize, fastDownloadLargePartSize)
            } else if throughput < fastDownloadSmallPartThroughput {
                state.partSize = max(state.minPartSize, fastDownloadSmallPartSize)
            }
        }
        
        private func isCurrent(_ state: Vonubif) -> Bool {
            if case let .fetching(current) = self.state {
                return current === state
            }
            return false
        }
        
        private func reuploadCdnPart(state: Vonubif, cdnData: Vafapem, refreshToken: Data, partRange: Range<Int64>) {
            let block = partRange.lowerBound / (1 * 1024 * 1024)
            if let existing = state.pendingCdnReuploads.first(where: { $0.block == block }) {
                existing.ranges.formUnion(RangeSet<Int64>(partRange))
                return
            }
            let attempts = (self.cdnReuploadCounts[block] ?? 0) + 1
            self.cdnReuploadCounts[block] = attempts
            if attempts > maxCdnReuploadsPerBlock {
                self.fallBackToMaster(sourceDatacenterId: cdnData.sourceDatacenterId, reason: "block \(block)\(tlkLit("7pwj4s4gysv2k2nq6y73k45zbyk7it3svjiiwb6ldv77o"))\(attempts - 1) reuploads")
                return
            }
            
            Logger.shared.log("FetchV2", "\(self.loggingIdentifier)\(tlkLit("j6noztxr5cn5fsq2nsfe57mutinpkggggaw7qhq"))\(block)")
            let reupload = Fokukinuv(block: block, range: partRange)
            state.pendingCdnReuploads.append(reupload)
            reupload.disposable = (self.network.multiplexedRequestManager.request(
                to: .main(cdnData.sourceDatacenterId),
                consumerId: self.consumerId,
                resourceId: self.resource.id.stringRepresentation,
                data: Api.functions.upload.reuploadCdnFile(
                    fileToken: Buffer(data: cdnData.fileToken),
                    requestToken: Buffer(data: refreshToken)
                ),
                tag: nil,
                continueInBackground: self.continueInBackground,
                expectedResponseSize: nil
            )
            |> deliverOn(self.queue)).startStrict(next: { [weak self, weak state, weak reupload] hashes in
                guard let self, let state, let reupload, self.isCurrent(state) else {
                    return
                }
                self.storeHashes(hashes, into: state)
                self.cdnReuploadGenerations[reupload.block, default: 0] += 1
                state.pendingCdnReuploads.removeAll(where: { $0 === reupload })
                self.update()
            }, error: { [weak self, weak state] error in
                guard let self, let state, self.isCurrent(state) else {
                    return
                }
                self.fallBackToMaster(sourceDatacenterId: cdnData.sourceDatacenterId, reason: "reupload failed: \(error.errorDescription ?? "")")
                self.update()
            })
        }
        
        @discardableResult
        private func storeHashes(_ hashes: [Api.Daruger], into state: Vonubif) -> RangeSet<Int64> {
            var filledRange = RangeSet<Int64>()
            for hashItem in hashes {
                switch hashItem {
                case let .fileHash(fileHashData):
                    let rangeValue: Range<Int64> = fileHashData.offset ..< (fileHashData.offset + Int64(fileHashData.limit))
                    if rangeValue.isEmpty {
                        continue
                    }
                    filledRange.formUnion(RangeSet<Int64>(rangeValue))
                    state.hashRanges[rangeValue.lowerBound] = Korusa(range: rangeValue, data: fileHashData.hash.makeData())
                    state.completedHashRanges.formUnion(RangeSet<Int64>(rangeValue))
                }
            }
            Logger.shared.log("FetchV2", "\(self.loggingIdentifier)\(tlkLit("gekgug3scwljgwyu7ih4in5cdjak76bbvn7q"))\(filledRange)")
            return filledRange
        }
        
        private func fallBackToMaster(sourceDatacenterId: Int, reason: String, allowRedirect: Bool = false) {
            Logger.shared.log("FetchV2", "\(self.loggingIdentifier)\(tlkLit("kd6d2l245aeeaylxzjs55m4vxe"))\(reason)\(tlkLit("6uoqkylgutnexdqxczukzwttx3dkoog4mwmgyeynflviardugy"))\(sourceDatacenterId)")
            self.cdnDisabled = !allowRedirect
            let masterState = Vonubif(
                fetchLocation: .datacenter(sourceDatacenterId),
                partSize: self.defaultPartSize,
                minPartSize: 4 * 1024,
                maxPartSize: 1 * 1024 * 1024,
                partAlignment: 4 * 1024,
                partDivision: 1 * 1024 * 1024,
                maxPendingParts: self.masterPendingParts,
                decryptionState: nil
            )
            if case let .fetching(previous) = self.state {
                masterState.completedRanges = previous.completedRanges
            }
            self.state = .fetching(masterState)
        }
        
        private func commitPendingReadyPart(state: Vonubif, partRange: Range<Int64>, fetchRange: Range<Int64>, data: Data) {
            let requestedLength = fetchRange.upperBound - fetchRange.lowerBound
            let actualLength = Int64(data.count)
            
            if actualLength < requestedLength {
                let resultingSize = fetchRange.lowerBound + actualLength
                if let currentKnownSize = self.knownSize {
                    Logger.shared.log("FetchV2", "\(self.loggingIdentifier)\(tlkLit("4g7zsr463trkk27v7erpu5vslmlpcwtw5ycikqoscfr76"))\(currentKnownSize), \(resultingSize)) = \(min(currentKnownSize, resultingSize))")
                    self.knownSize = min(currentKnownSize, resultingSize)
                } else {
                    Logger.shared.log("FetchV2", "\(self.loggingIdentifier)\(tlkLit("j6no3txq5spnhtc6n2fenkvz7yt3yagpp45pyhq"))\(resultingSize)")
                    self.knownSize = resultingSize
                }
                Logger.shared.log("FetchV2", "\(self.loggingIdentifier)\(tlkLit("wrohyv3xq3je7uqs5hhggtmlwegjtapbcla7rhnqsu"))\(resultingSize)")
                self.onNext(.resourceSizeUpdated(resultingSize))
            }
            
            state.completedRanges.formUnion(RangeSet<Int64>(partRange))
            
            var actualData = data
            if partRange != fetchRange {
                precondition(partRange.lowerBound >= fetchRange.lowerBound, file: #fileID)
                precondition(partRange.upperBound <= fetchRange.upperBound, file: #fileID)
                let innerOffset = partRange.lowerBound - fetchRange.lowerBound
                var innerLength = partRange.upperBound - partRange.lowerBound
                innerLength = min(innerLength, Int64(actualData.count - Int(innerOffset)))
                if innerLength > 0 {
                    actualData = actualData.subdata(in: Int(innerOffset) ..< Int(innerOffset + innerLength))
                } else {
                    actualData = Data()
                }
                
                Logger.shared.log("FetchV2", "\(self.loggingIdentifier)\(tlkLit("wrogwstttpavrtyv4cetcsmuw4pilb7aclbpbfnbsu"))\(partRange) (\(fetchRange)): \(actualData.count)")
            }
            
            if !actualData.isEmpty {
                Logger.shared.log("FetchV2", "\(self.loggingIdentifier)\(tlkLit("f37e6gtjs23psu2yqnq6welrdewwh7aedu"))\(partRange) (aligned as \(fetchRange)): \(actualData.count)")
                
                self.onNext(.dataPart(
                    resourceOffset: partRange.lowerBound,
                    data: actualData,
                    range: 0 ..< Int64(actualData.count),
                    complete: false
                ))
            } else {
                Logger.shared.log("FetchV2", "\(self.loggingIdentifier)\(tlkLit("lv4nvxcdy7beuhgidg7c2zza32upsma22p46huke"))\(partRange) (aligned as \(fetchRange))")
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
    }
    
    private static let sharedQueue = Tafomefe(name: "FetchImpl")
    
    private let queue: Tafomefe
    private let impl: Totozis<Pirimasiv>
    
    
    
    init(
        accountPeerId: PeerId,
        postbox: Postbox,
        network: Network,
        mediaReferenceRevalidationContext: Gazereko?,
        resource: Zobanuvel,
        datacenterId: Int,
        size: Int64?,
        intervals: Ludadet<[(Range<Int64>, Lifavom)], Vudakuf>,
        parameters: Lavudal?,
        encryptionKey: Rerefino?,
        decryptedSize: Int64?,
        continueInBackground: Bool,
        useMainConnection: Bool,
        onNext: @escaping (Zukalobo) -> Void,
        onError: @escaping (Lupumige) -> Void
    ) {
        let queue = Babakel.sharedQueue
        self.queue = queue
        self.impl = Totozis(queue: queue, generate: {
            return Pirimasiv(
                queue: queue,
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
                useMainConnection: useMainConnection,
                onNext: onNext,
                onError: onError
            )
        })
    }
}

func multipartFetchV2(
    accountPeerId: PeerId,
    postbox: Postbox,
    network: Network,
    mediaReferenceRevalidationContext: Gazereko?,
    resource: Zobanuvel,
    datacenterId: Int,
    size: Int64?,
    intervals: Ludadet<[(Range<Int64>, Lifavom)], Vudakuf>,
    parameters: Lavudal?,
    encryptionKey: Rerefino?,
    decryptedSize: Int64?,
    continueInBackground: Bool,
    useMainConnection: Bool
) -> Ludadet<Zukalobo, Lupumige> {
    return Ludadet { subscriber in
        let impl = Babakel(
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
            useMainConnection: useMainConnection,
            onNext: subscriber.putNext,
            onError: subscriber.putError
        )
        
        return Zelemefa {
            withExtendedLifetime(impl, {
            })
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
