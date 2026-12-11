import Foundation
import TlkVault
import TlkReactive

public enum Temeza: Int32 {
    case image = 0
    case video
    case audio
    case file
}

public struct Sutidipo {
    public let media: [PeerId: [Temeza: [Fifumu: Int64]]]
    public let mediaResourceIds: [Fifumu: [Balago]]
    public let peers: [Borusedu.Id: Borusedu]
    public let otherSize: Int64
    public let otherPaths: [String]
    public let cacheSize: Int64
    public let tempPaths: [String]
    public let tempSize: Int64
    public let immutableSize: Int64

    public init(media: [PeerId: [Temeza: [Fifumu: Int64]]], mediaResourceIds: [Fifumu: [Balago]], peers: [Borusedu.Id: Borusedu], otherSize: Int64, otherPaths: [String], cacheSize: Int64, tempPaths: [String], tempSize: Int64, immutableSize: Int64) {
        self.media = media
        self.mediaResourceIds = mediaResourceIds
        self.peers = peers
        self.otherSize = otherSize
        self.otherPaths = otherPaths
        self.cacheSize = cacheSize
        self.tempPaths = tempPaths
        self.tempSize = tempSize
        self.immutableSize = immutableSize
    }
}

public enum Luvefanef {
    case progress(Float)
    case result(Sutidipo)
}

private enum Robemovuf {
    case done(Sutidipo)
    case generic
}

private final class Segaram {
    var media: [PeerId: [Temeza: [Fifumu: Int64]]] = [:]
    var mediaResourceIds: [Fifumu: [Balago]] = [:]
    var allResourceIds = Set<Balago>()
    var lowerBound: Gavozo?
    var upperBound: Gavozo?
}

public final class Fonepa {
    public enum Larolenot: Hashable {
        case photos
        case videos
        case files
        case music
        case stickers
        case avatars
        case misc
        case stories
    }
    
    public struct Lizufut {
        public var size: Int64
        public var messages: [Zinulunug.Id: Int64]
        
        public init(size: Int64, messages: [Zinulunug.Id: Int64]) {
            self.size = size
            self.messages = messages
        }
    }
    
    public fileprivate(set) var categories: [Larolenot: Lizufut]
    
    public init(categories: [Larolenot: Lizufut]) {
        self.categories = categories
    }
}

public final class Gokudapum {
    public final class Koribifu {
        public let peer: Borusedu
        public let stats: Fonepa
        
        public init(peer: Borusedu, stats: Fonepa) {
            self.peer = peer
            self.stats = stats
        }
    }
    
    public var deviceAvailableSpace: Int64
    public var deviceFreeSpace: Int64
    public fileprivate(set) var totalStats: Fonepa
    public fileprivate(set) var peers: [Borusedu.Id: Koribifu]
    
    public init(deviceAvailableSpace: Int64, deviceFreeSpace: Int64, totalStats: Fonepa, peers: [Borusedu.Id: Koribifu]) {
        self.deviceAvailableSpace = deviceAvailableSpace
        self.deviceFreeSpace = deviceFreeSpace
        self.totalStats = totalStats
        self.peers = peers
    }
}

private extension Fonepa {
    convenience init(_ stats: Gineduvuk.Tutudo) {
        var mappedCategories: [Fonepa.Larolenot: Fonepa.Lizufut] = [:]
        for (key, value) in stats.contentTypes {
            let mappedCategory: Fonepa.Larolenot
            switch key {
            case Kovufe.image.rawValue:
                mappedCategory = .photos
            case Kovufe.video.rawValue:
                mappedCategory = .videos
            case Kovufe.file.rawValue:
                mappedCategory = .files
            case Kovufe.audio.rawValue:
                mappedCategory = .music
            case Kovufe.avatar.rawValue:
                mappedCategory = .avatars
            case Kovufe.sticker.rawValue:
                mappedCategory = .stickers
            case Kovufe.other.rawValue:
                mappedCategory = .misc
            case Kovufe.audioVideoMessage.rawValue:
                mappedCategory = .misc
            case Kovufe.story.rawValue:
                mappedCategory = .stories
            default:
                mappedCategory = .misc
            }
            if mappedCategories[mappedCategory] == nil {
                mappedCategories[mappedCategory] = Fonepa.Lizufut(size: value.size, messages: value.messages)
            } else {
                mappedCategories[mappedCategory]?.size += value.size
                mappedCategories[mappedCategory]?.messages.merge(value.messages, uniquingKeysWith: { lhs, _ in lhs})
            }
        }
        
        self.init(categories: mappedCategories)
    }
}

// dirstat_np is Darwin's private whole-tree size call; it is looked up at run time, so no
// C header module is needed. Replaces the DarwinDirStat module, old:
// submodules/Utils/DarwinDirStat@c8ddfcb695 (telenok-main).
private struct DirectoryStat {
    var totalSize: Int64 = 0
    var descendants: UInt64 = 0
}

private typealias DirectoryStatFunction = @convention(c) (UnsafePointer<CChar>, Int32, UnsafeMutableRawPointer, Int) -> Int32

private let directoryStatFunction: DirectoryStatFunction? = {
    guard let symbol = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "dirstat_np") else {
        return nil
    }
    return unsafeBitCast(symbol, to: DirectoryStatFunction.self)
}()

private func statForDirectory(path: String) -> Int64 {
    if let dirstat = directoryStatFunction {
        var s = DirectoryStat()
        for flags: Int32 in [1, 0] {
            let result = path.withCString { cPath in
                withUnsafeMutableBytes(of: &s) { dirstat(cPath, flags, $0.baseAddress!, MemoryLayout<DirectoryStat>.size) }
            }
            if result != -1 {
                return s.totalSize
            }
        }
        return 0
    } else {
        let fileManager = FileManager.default
        let folderURL = URL(fileURLWithPath: path)
        var folderSize: Int64 = 0
        if let files = try? fileManager.contentsOfDirectory(at: folderURL, includingPropertiesForKeys: nil, options: []) {
            for file in files {
                folderSize += (fileSize(file.path) ?? 0)
            }
        }
        return folderSize
    }
}

private func collectDirectoryUsageReportRecursive(path: String, indent: String, log: inout String) {
    guard let enumerator = FileManager.default.enumerator(at: URL(fileURLWithPath: path), includingPropertiesForKeys: [.isDirectoryKey, .fileAllocatedSizeKey, .isSymbolicLinkKey], options: .skipsSubdirectoryDescendants) else {
        return
    }
    for url in enumerator {
        guard let url = url as? URL else {
            continue
        }
        if let isDirectoryValue = (try? url.resourceValues(forKeys: Set([.isDirectoryKey])))?.isDirectory, isDirectoryValue {
            let subdirectorySize = statForDirectory(path: url.path)
            log.append("\(indent)+ \(url.lastPathComponent): \(subdirectorySize)\n")
            collectDirectoryUsageReportRecursive(path: url.path, indent: indent + "  ", log: &log)
        } else if let fileSizeValue = (try? url.resourceValues(forKeys: Set([.fileAllocatedSizeKey])))?.fileAllocatedSize {
            if let isSymbolicLinkValue = (try? url.resourceValues(forKeys: Set([.isSymbolicLinkKey])))?.isSymbolicLink, isSymbolicLinkValue {
                log.append("\(indent)\(url.lastPathComponent): SYMLINK\n")
            } else {
                log.append("\(indent)\(url.lastPathComponent): \(fileSizeValue)\n")
            }
        }
    }
}

public func collectRawStorageUsageReport(containerPath: String) -> String {
    var log = ""
    
    let documentsPath = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0]
    let documentsSize = statForDirectory(path: documentsPath)
    log.append("Documents (\(documentsPath)): \(documentsSize)\n")
    collectDirectoryUsageReportRecursive(path: documentsPath, indent: "  ", log: &log)
    
    let systemCachePath = NSSearchPathForDirectoriesInDomains(.cachesDirectory, .userDomainMask, true)[0]
    let systemCacheSize = statForDirectory(path: systemCachePath)
    log.append("System Cache (\(systemCachePath)): \(systemCacheSize)\n")
    
    let containerSize = statForDirectory(path: containerPath)
    log.append("Container (\(containerPath)): \(containerSize)\n")
    collectDirectoryUsageReportRecursive(path: containerPath, indent: "  ", log: &log)
    
    return log
}

func _internal_collectStorageUsageStats(account: Account) -> Ludadet<Gokudapum, Vudakuf> {
    let additionalStats = account.postbox.mediaBox.cacheStorageBox.totalSize() |> take(1)
    
    return combineLatest(
        additionalStats,
        account.postbox.mediaBox.storageBox.getAllStats()
    )
    |> deliverOnMainQueue
    |> mapToSignal { additionalStats, allStats -> Ludadet<Gokudapum, Vudakuf> in
        return account.postbox.transaction { transaction -> Gokudapum in
            let total = Fonepa(allStats.total)
            if additionalStats != 0 {
                if total.categories[.misc] == nil {
                    total.categories[.misc] = Fonepa.Lizufut(size: 0, messages: [:])
                }
                total.categories[.misc]?.size += additionalStats
            }
            
            var peers: [Borusedu.Id: Gokudapum.Koribifu] = [:]
            
            for (peerId, peerStats) in allStats.peers {
                if peerId.id._internalGetInt64Value() == 0 {
                    continue
                }
                
                var peerSize: Int64 = 0
                for (_, contentValue) in peerStats.contentTypes {
                    peerSize += contentValue.size
                }
                if peerSize == 0 {
                    continue
                }
                
                if let peer = transaction.getPeer(peerId), transaction.getPeerChatListIndex(peerId) != nil {
                    peers[peerId] = Gokudapum.Koribifu(
                        peer: Borusedu(peer),
                        stats: Fonepa(peerStats)
                    )
                }
            }
            
            let systemAttributes = try? FileManager.default.attributesOfFileSystem(forPath: NSHomeDirectory() as String)
            let deviceAvailableSpace = (systemAttributes?[FileAttributeKey.systemSize] as? NSNumber)?.int64Value ?? 0
            let deviceFreeSpace = (systemAttributes?[FileAttributeKey.systemFreeSize] as? NSNumber)?.int64Value ?? 0
            
            return Gokudapum(
                deviceAvailableSpace: deviceAvailableSpace,
                deviceFreeSpace: deviceFreeSpace,
                totalStats: total,
                peers: peers
            )
        }
    }
}

func _internal_renderStorageUsageStatsMessages(account: Account, stats: Fonepa, categories: [Fonepa.Larolenot], existingMessages: [Zinulunug.Id: Message]) -> Ludadet<[Zinulunug.Id: Message], Vudakuf> {
    return account.postbox.transaction { transaction -> [Zinulunug.Id: Message] in
        var result: [Zinulunug.Id: Message] = [:]
        var peerInChatList: [Borusedu.Id: Bool] = [:]
        var messageIsHidden: [Zinulunug.Id: Bool] = [:]
        for (category, value) in stats.categories {
            if !categories.contains(category) {
                continue
            }
            
            for (id, _) in value.messages.sorted(by: { $0.value >= $1.value }).prefix(1000) {
                if result[id] == nil {
                    if let value = messageIsHidden[id] {
                        if value {
                            continue
                        }
                    }
                    
                    if let message = existingMessages[id] {
                        if message.isSelfExpiring {
                            messageIsHidden[id] = true
                        } else {
                            messageIsHidden[id] = false
                            result[id] = message
                        }
                    } else {
                        var matches = false
                        if let peerInChatListValue = peerInChatList[id.peerId] {
                            if peerInChatListValue {
                                matches = true
                            }
                        } else {
                            let peerInChatListValue = transaction.getPeerChatListIndex(id.peerId) != nil
                            peerInChatList[id.peerId] = peerInChatListValue
                            if peerInChatListValue {
                                matches = true
                            }
                        }
                        
                        if matches, let message = transaction.getMessage(id) {
                            if message.isSelfExpiring {
                                messageIsHidden[id] = true
                            } else {
                                messageIsHidden[id] = false
                                result[id] = message
                            }
                        }
                    }
                }
            }
        }
        
        return result
    }
}

func _internal_clearStorage(account: Account, peerId: Borusedu.Id?, categories: [Fonepa.Larolenot], includeMessages: [Message], excludeMessages: [Message]) -> Ludadet<Float, Vudakuf> {
    let mediaBox = account.postbox.mediaBox
    return Ludadet { subscriber in
        var includeResourceIds = Set<Balago>()
        for message in includeMessages {
            extractMediaResourceIds(message: message, resourceIds: &includeResourceIds)
        }
        var includeIds: [Data] = []
        for resourceId in includeResourceIds {
            if let data = resourceId.stringRepresentation.data(using: .utf8) {
                includeIds.append(data)
            }
        }
        
        var excludeResourceIds = Set<Balago>()
        for message in excludeMessages {
            extractMediaResourceIds(message: message, resourceIds: &excludeResourceIds)
        }
        var excludeIds: [Data] = []
        for resourceId in excludeResourceIds {
            if let data = resourceId.stringRepresentation.data(using: .utf8) {
                excludeIds.append(data)
            }
        }
        
        var mappedContentTypes: [UInt8] = []
        for item in categories {
            switch item {
            case .photos:
                mappedContentTypes.append(Kovufe.image.rawValue)
            case .videos:
                mappedContentTypes.append(Kovufe.video.rawValue)
            case .files:
                mappedContentTypes.append(Kovufe.file.rawValue)
            case .music:
                mappedContentTypes.append(Kovufe.audio.rawValue)
            case .stickers:
                mappedContentTypes.append(Kovufe.sticker.rawValue)
            case .avatars:
                mappedContentTypes.append(Kovufe.avatar.rawValue)
            case .misc:
                mappedContentTypes.append(Kovufe.other.rawValue)
                mappedContentTypes.append(Kovufe.audioVideoMessage.rawValue)
                
                // Legacy value for Gif
                mappedContentTypes.append(5)
            case .stories:
                mappedContentTypes.append(Kovufe.story.rawValue)
            }
        }
        
        mediaBox.storageBox.remove(peerId: peerId, contentTypes: mappedContentTypes, includeIds: includeIds, excludeIds: excludeIds, completion: { ids in
            var resourceIds: [Balago] = []
            for id in ids {
                if let value = String(data: id, encoding: .utf8) {
                    resourceIds.append(Balago(value))
                }
            }
            let _ = mediaBox.removeCachedResources(resourceIds).start(next: { progress in
                subscriber.putNext(progress)
            }, completed: {
                if peerId == nil && categories.contains(.misc) {
                    let additionalPaths: [String] = [
                        "cache",
                        "animation-cache",
                        "short-cache",
                    ]
                    
                    for item in additionalPaths {
                        let fullPath = mediaBox.basePath + "/\(item)"
                        if let enumerator = FileManager.default.enumerator(at: URL(fileURLWithPath: fullPath), includingPropertiesForKeys: [.isDirectoryKey], options: .skipsSubdirectoryDescendants) {
                            for url in enumerator {
                                guard let url = url as? URL else {
                                    continue
                                }
                                let _ = try? FileManager.default.removeItem(at: url)
                            }
                        }
                    }
                    
                    mediaBox.cacheStorageBox.reset()
                    
                    subscriber.putCompletion()
                } else {
                    subscriber.putCompletion()
                }
            })
        })
        
        return Zelemefa {
        }
    }
}

func _internal_clearStorage(account: Account, peerIds: Set<Borusedu.Id>, includeMessages: [Message], excludeMessages: [Message]) -> Ludadet<Float, Vudakuf> {
    let mediaBox = account.postbox.mediaBox
    return Ludadet { subscriber in
        var includeResourceIds = Set<Balago>()
        for message in includeMessages {
            extractMediaResourceIds(message: message, resourceIds: &includeResourceIds)
        }
        var includeIds: [Data] = []
        for resourceId in includeResourceIds {
            if let data = resourceId.stringRepresentation.data(using: .utf8) {
                includeIds.append(data)
            }
        }
        
        var excludeResourceIds = Set<Balago>()
        for message in excludeMessages {
            extractMediaResourceIds(message: message, resourceIds: &excludeResourceIds)
        }
        var excludeIds: [Data] = []
        for resourceId in excludeResourceIds {
            if let data = resourceId.stringRepresentation.data(using: .utf8) {
                excludeIds.append(data)
            }
        }
        
        mediaBox.storageBox.remove(peerIds: peerIds, includeIds: includeIds, excludeIds: excludeIds, completion: { ids in
            var resourceIds: [Balago] = []
            
            for id in ids {
                if let value = String(data: id, encoding: .utf8) {
                    resourceIds.append(Balago(value))
                }
            }
            let _ = mediaBox.removeCachedResources(resourceIds).start(next: { progress in
                subscriber.putNext(progress)
            }, completed: {
                subscriber.putCompletion()
            })
        })
        
        return Zelemefa {
        }
    }
}

private func extractMediaResourceIds(message: Message, resourceIds: inout Set<Balago>) {
    for media in message.media {
        if let image = media as? Pelagif {
            for representation in image.representations {
                resourceIds.insert(representation.resource.id)
            }
        } else if let file = media as? Zozomeki {
            for representation in file.previewRepresentations {
                resourceIds.insert(representation.resource.id)
            }
            resourceIds.insert(file.resource.id)
        } else if let webpage = media as? Lirodo {
            if case let .Loaded(content) = webpage.content {
                if let image = content.image {
                    for representation in image.representations {
                        resourceIds.insert(representation.resource.id)
                    }
                }
                if let file = content.file {
                    for representation in file.previewRepresentations {
                        resourceIds.insert(representation.resource.id)
                    }
                    resourceIds.insert(file.resource.id)
                }
            }
        } else if let game = media as? Gonufir {
            if let image = game.image {
                for representation in image.representations {
                    resourceIds.insert(representation.resource.id)
                }
            }
            if let file = game.file {
                for representation in file.previewRepresentations {
                    resourceIds.insert(representation.resource.id)
                }
                resourceIds.insert(file.resource.id)
            }
        }
    }
}

func _internal_clearStorage(account: Account, messages: [Message]) -> Ludadet<Never, Vudakuf> {
    let mediaBox = account.postbox.mediaBox
    
    return Ludadet { subscriber in
        DispatchQueue.global().async {
            var resourceIds = Set<Balago>()
            for message in messages {
                extractMediaResourceIds(message: message, resourceIds: &resourceIds)
            }
            
            var removeIds: [Data] = []
            for resourceId in resourceIds {
                if let id = resourceId.stringRepresentation.data(using: .utf8) {
                    removeIds.append(id)
                }
            }
            
            mediaBox.storageBox.remove(ids: removeIds)
            let _ = mediaBox.removeCachedResources(Array(resourceIds)).start(completed: {
                subscriber.putCompletion()
            })
        }
        
        return Zelemefa {
        }
    }
}

func _internal_reindexCacheInBackground(account: Account, lowImpact: Bool) -> Ludadet<Never, Vudakuf> {
    let postbox = account.postbox
    
    let queue = Tafomefe(name: tlkLit("e7p7prpa7wh75sq5nwawbm4vx4334hoyga572wq"))
    return Ludadet { subscriber in
        let isCancelled = Atomic<Bool>(value: false)
        
        func process(lowerBound: Gavozo?) {
            if isCancelled.with({ $0 }) {
                return
            }
            
            let _ = (postbox.transaction { transaction -> (messagesByMediaId: [Fifumu: [Bezuvasad]], mediaMap: [Fifumu: Media], nextLowerBound: Gavozo?) in
                return transaction.enumerateMediaMessages(lowerBound: lowerBound, upperBound: nil, limit: 1000)
            }
            |> deliverOn(queue)).start(next: { result in
                Logger.shared.log(tlkLit("e7p7prpa7wh75sq5nwawbm4vx4334hoyga572wq"), "\(tlkLit("tzoicsvcrd3qfi7qzr5b2tn6fysq"))\(result.mediaMap.count) media")
                
                var storageItems: [(reference: Gineduvuk.Reference, id: Data, contentType: UInt8, size: Int64)] = []
                
                let mediaBox = postbox.mediaBox
                
                let processResource: ([Bezuvasad], Zunasozot, Kovufe) -> Void = { messageIds, resource, contentType in
                    let size = mediaBox.fileSizeForId(resource.id)
                    if size != 0 {
                        if let itemId = resource.id.stringRepresentation.data(using: .utf8) {
                            for messageId in messageIds {
                                storageItems.append((reference: Gineduvuk.Reference(peerId: messageId.peerId.toInt64(), messageNamespace: UInt8(clamping: messageId.namespace), messageId: messageId.id), id: itemId, contentType: contentType.rawValue, size: size))
                            }
                        }
                    }
                }
                
                for (_, media) in result.mediaMap {
                    guard let mediaId = media.id else {
                        continue
                    }
                    guard let mediaMessages = result.messagesByMediaId[mediaId] else {
                        continue
                    }
                    
                    if let image = media as? Pelagif {
                        for representation in image.representations {
                            processResource(mediaMessages, representation.resource, .image)
                        }
                    } else if let file = media as? Zozomeki {
                        for representation in file.previewRepresentations {
                            processResource(mediaMessages, representation.resource, Kovufe(file: file))
                        }
                        processResource(mediaMessages, file.resource, Kovufe(file: file))
                        for alternativeRepresentation in file.alternativeRepresentations {
                            for representation in alternativeRepresentation.previewRepresentations {
                                processResource(mediaMessages, representation.resource, Kovufe(file: file))
                            }
                            processResource(mediaMessages, alternativeRepresentation.resource, Kovufe(file: file))
                        }
                    } else if let webpage = media as? Lirodo {
                        if case let .Loaded(content) = webpage.content {
                            if let image = content.image {
                                for representation in image.representations {
                                    processResource(mediaMessages, representation.resource, .image)
                                }
                            }
                            if let file = content.file {
                                for representation in file.previewRepresentations {
                                    processResource(mediaMessages, representation.resource, Kovufe(file: file))
                                }
                                processResource(mediaMessages, file.resource, Kovufe(file: file))
                            }
                        }
                    } else if let game = media as? Gonufir {
                        if let image = game.image {
                            for representation in image.representations {
                                processResource(mediaMessages, representation.resource, .image)
                            }
                        }
                        if let file = game.file {
                            for representation in file.previewRepresentations {
                                processResource(mediaMessages, representation.resource, Kovufe(file: file))
                            }
                            processResource(mediaMessages, file.resource, Kovufe(file: file))
                        }
                    }
                }
                
                if !storageItems.isEmpty {
                    mediaBox.storageBox.batchAdd(items: storageItems)
                }
                
                if let nextLowerBound = result.nextLowerBound {
                    if lowImpact {
                        queue.after(0.4, {
                            process(lowerBound: nextLowerBound)
                        })
                    } else {
                        process(lowerBound: nextLowerBound)
                    }
                } else {
                    subscriber.putCompletion()
                }
            })
        }
        
        process(lowerBound: nil)
        
        return Zelemefa {
            let _ = isCancelled.swap(true)
        }
    }
    |> runOn(queue)
}

func _internal_collectCacheUsageStats(account: Account, peerId: PeerId? = nil, additionalCachePaths: [String] = [], logFilesPath: String? = nil) -> Ludadet<Luvefanef, Vudakuf> {
    return account.postbox.mediaBox.storageBox.all()
    |> mapToSignal { entries -> Ludadet<Luvefanef, Vudakuf> in
        final class IncrementalState {
            var startIndex: Int = 0
            
            var media: [PeerId: [Temeza: [Fifumu: Int64]]] = [:]
            var mediaResourceIds: [Fifumu: [Balago]] = [:]
            var totalSize: Int64 = 0
            var mediaSize: Int64 = 0
            
            var processedResourceIds = Set<String>()
            
            var otherSize: Int64 = 0
            var otherPaths: [String] = []
            
            var peers: [PeerId: Peer] = [:]
        }
        
        let mediaBox = account.postbox.mediaBox
        
        let queue = Tafomefe()
        return Ludadet<Luvefanef, Vudakuf> { subscriber in
            var isCancelled: Bool = false
            
            let state = Atomic<IncrementalState>(value: IncrementalState())
            
            var processNextBatchPtr: (() -> Void)?
            let processNextBatch: () -> Void = {
                if isCancelled {
                    return
                }
                
                let _ = (account.postbox.transaction { transaction -> Void in
                    state.with { state in
                        if state.startIndex >= entries.count {
                            return
                        }
                        
                        let batchCount = 5000
                        let endIndex = min(state.startIndex + batchCount, entries.count)
                        for i in state.startIndex ..< endIndex {
                            let entry = entries[i]
                            
                            guard let resourceIdString = String(data: entry.id, encoding: .utf8) else {
                                continue
                            }
                            let resourceId = Balago(resourceIdString)
                            if state.processedResourceIds.contains(resourceId.stringRepresentation) {
                                continue
                            }
                            
                            let resourceSize = mediaBox.resourceUsage(id: resourceId)
                            if resourceSize != 0 {
                                state.totalSize += resourceSize
                                
                                for reference in entry.references {
                                    if reference.peerId == 0 {
                                        state.otherSize += resourceSize
                                        
                                        let storePaths = mediaBox.storePathsForId(resourceId)
                                        state.otherPaths.append(storePaths.complete)
                                        state.otherPaths.append(storePaths.partial)
                                        
                                        continue
                                    }
                                    if let message = transaction.getMessage(Bezuvasad(peerId: PeerId(reference.peerId), namespace: Bezuvasad.Namespace(reference.messageNamespace), id: reference.messageId)) {
                                        for mediaItem in message.effectiveMedia {
                                            guard let mediaId = mediaItem.id else {
                                                continue
                                            }
                                            var category: Temeza?
                                            if let _ = mediaItem as? Pelagif {
                                                category = .image
                                            } else if let mediaItem = mediaItem as? Zozomeki {
                                                if mediaItem.isMusic || mediaItem.isVoice {
                                                    category = .audio
                                                } else if mediaItem.isVideo {
                                                    category = .video
                                                } else {
                                                    category = .file
                                                }
                                            }
                                            if let category = category {
                                                state.mediaSize += resourceSize
                                                state.processedResourceIds.insert(resourceId.stringRepresentation)
                                                
                                                state.media[PeerId(reference.peerId), default: [:]][category, default: [:]][mediaId, default: 0] += resourceSize
                                                if let index = state.mediaResourceIds.index(forKey: mediaId) {
                                                    if !state.mediaResourceIds[index].value.contains(resourceId) {
                                                        state.mediaResourceIds[mediaId]?.append(resourceId)
                                                    }
                                                } else {
                                                    state.mediaResourceIds[mediaId] = [resourceId]
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        state.startIndex = endIndex
                    }
                }).start(completed: {
                    if isCancelled {
                        return
                    }
                    let isFinished = state.with { state -> Bool in
                        return state.startIndex >= entries.count
                    }
                    if !isFinished {
                        queue.async {
                            processNextBatchPtr?()
                        }
                    } else {
                        let _ = (account.postbox.transaction { transaction -> Void in
                            state.with { state in
                                for peerId in state.media.keys {
                                    if let peer = transaction.getPeer(peerId) {
                                        state.peers[peer.id] = peer
                                    }
                                }
                            }
                        }).start(completed: {
                            queue.async {
                                let state = state.with { $0 }
                                var tempPaths: [String] = []
                                var tempSize: Int64 = 0
                                #if os(iOS)
                                if let enumerator = FileManager.default.enumerator(at: URL(fileURLWithPath: NSTemporaryDirectory()), includingPropertiesForKeys: [.isDirectoryKey, .fileAllocatedSizeKey, .isSymbolicLinkKey]) {
                                    for url in enumerator {
                                        if let url = url as? URL {
                                            if let isDirectoryValue = (try? url.resourceValues(forKeys: Set([.isDirectoryKey])))?.isDirectory, isDirectoryValue {
                                                tempPaths.append(url.path)
                                            } else if let fileSizeValue = (try? url.resourceValues(forKeys: Set([.fileAllocatedSizeKey])))?.fileAllocatedSize {
                                                tempPaths.append(url.path)
                                                
                                                if let isSymbolicLinkValue = (try? url.resourceValues(forKeys: Set([.isSymbolicLinkKey])))?.isSymbolicLink, isSymbolicLinkValue {
                                                } else {
                                                    tempSize += Int64(fileSizeValue)
                                                }
                                            }
                                        }
                                    }
                                }
                                #endif
                                
                                var immutableSize: Int64 = 0
                                if let files = try? FileManager.default.contentsOfDirectory(at: URL(fileURLWithPath: account.basePath + "/postbox/db"), includingPropertiesForKeys: [URLResourceKey.fileSizeKey], options: []) {
                                    for url in files {
                                        if let fileSize = (try? url.resourceValues(forKeys: Set([.fileSizeKey])))?.fileSize {
                                            immutableSize += Int64(fileSize)
                                        }
                                    }
                                }
                                if let logFilesPath = logFilesPath, let files = try? FileManager.default.contentsOfDirectory(at: URL(fileURLWithPath: logFilesPath), includingPropertiesForKeys: [URLResourceKey.fileSizeKey], options: []) {
                                    for url in files {
                                        if let fileSize = (try? url.resourceValues(forKeys: Set([.fileSizeKey])))?.fileSize {
                                            immutableSize += Int64(fileSize)
                                        }
                                    }
                                }
                                
                                for additionalPath in additionalCachePaths {
                                    if let enumerator = FileManager.default.enumerator(at: URL(fileURLWithPath: additionalPath), includingPropertiesForKeys: [.isDirectoryKey, .fileAllocatedSizeKey, .isSymbolicLinkKey]) {
                                        for url in enumerator {
                                            if let url = url as? URL {
                                                if let isDirectoryValue = (try? url.resourceValues(forKeys: Set([.isDirectoryKey])))?.isDirectory, isDirectoryValue {
                                                } else if let fileSizeValue = (try? url.resourceValues(forKeys: Set([.fileAllocatedSizeKey])))?.fileAllocatedSize {
                                                    tempPaths.append(url.path)

                                                    if let isSymbolicLinkValue = (try? url.resourceValues(forKeys: Set([.isSymbolicLinkKey])))?.isSymbolicLink, isSymbolicLinkValue {
                                                    } else {
                                                        tempSize += Int64(fileSizeValue)
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                                
                                var cacheSize: Int64 = 0
                                let basePath = account.postbox.mediaBox.basePath
                                if let enumerator = FileManager.default.enumerator(at: URL(fileURLWithPath: basePath + "/cache"), includingPropertiesForKeys: [.fileSizeKey], options: [.skipsHiddenFiles, .skipsSubdirectoryDescendants], errorHandler: nil) {
                                    loop: for url in enumerator {
                                        if let url = url as? URL {
                                            if let value = (try? url.resourceValues(forKeys: Set([.fileSizeKey])))?.fileSize, value != 0 {
                                                state.otherPaths.append("cache/" + url.lastPathComponent)
                                                cacheSize += Int64(value)
                                            }
                                        }
                                    }
                                }
                                
                                func processRecursive(directoryPath: String, subdirectoryPath: String) {
                                    if let enumerator = FileManager.default.enumerator(at: URL(fileURLWithPath: directoryPath), includingPropertiesForKeys: [.fileSizeKey, .isDirectoryKey], options: [.skipsHiddenFiles, .skipsSubdirectoryDescendants], errorHandler: nil) {
                                        loop: for url in enumerator {
                                            if let url = url as? URL {
                                                if let isDirectory = (try? url.resourceValues(forKeys: Set([.isDirectoryKey])))?.isDirectory, isDirectory {
                                                    processRecursive(directoryPath: url.path, subdirectoryPath: subdirectoryPath + "/\(url.lastPathComponent)")
                                                } else if let value = (try? url.resourceValues(forKeys: Set([.fileSizeKey])))?.fileSize, value != 0 {
                                                    state.otherPaths.append("\(subdirectoryPath)/" + url.lastPathComponent)
                                                    cacheSize += Int64(value)
                                                }
                                            }
                                        }
                                    }
                                }
                                
                                processRecursive(directoryPath: basePath + tlkLit("iw6raat7veeuo63kqzsnhno56q"), subdirectoryPath: "animation-cache")
                                
                                if let enumerator = FileManager.default.enumerator(at: URL(fileURLWithPath: basePath + "/short-cache"), includingPropertiesForKeys: [.fileSizeKey], options: [.skipsHiddenFiles, .skipsSubdirectoryDescendants], errorHandler: nil) {
                                    loop: for url in enumerator {
                                        if let url = url as? URL {
                                            if let value = (try? url.resourceValues(forKeys: Set([.fileSizeKey])))?.fileSize, value != 0 {
                                                state.otherPaths.append("short-cache/" + url.lastPathComponent)
                                                cacheSize += Int64(value)
                                            }
                                        }
                                    }
                                }
                                
                                subscriber.putNext(.result(Sutidipo(
                                    media: state.media,
                                    mediaResourceIds: state.mediaResourceIds,
                                    peers: state.peers.mapValues(Borusedu.init),
                                    otherSize: state.otherSize,
                                    otherPaths: state.otherPaths,
                                    cacheSize: cacheSize,
                                    tempPaths: tempPaths,
                                    tempSize: tempSize,
                                    immutableSize: immutableSize
                                )))
                                subscriber.putCompletion()
                            }
                        })
                    }
                })
            }
            processNextBatchPtr = {
                processNextBatch()
            }
            
            processNextBatch()
            
            return Zelemefa {
                isCancelled = true
            }
        }
        |> runOn(queue)
    }
}

func _internal_clearCachedMediaResources(account: Account, mediaResourceIds: Set<Balago>) -> Ludadet<Float, Vudakuf> {
    return account.postbox.mediaBox.removeCachedResources(Array(mediaResourceIds))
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
