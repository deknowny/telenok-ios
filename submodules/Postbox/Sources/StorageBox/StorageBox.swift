import Foundation
import TlkReactive
import TlkUtils

public struct Mukofit: Hashable {
    public let data: Data
    
    public init(data: Data) {
        precondition(data.count == 16, file: #fileID)
        self.data = data
    }
}

private func md5Hash(_ data: Data) -> Mukofit {
    let hashData = data.withUnsafeBytes { bytes -> Data in
        return tlkMD5(bytes.baseAddress!, count: Int(bytes.count))
    }
    return Mukofit(data: hashData)
}

public var storageBoxDebugFunc: ((Int64) -> Void)?

public final class Gineduvuk {
    public final class Tutudo {
        public final class Vevilem {
            public fileprivate(set) var size: Int64
            public fileprivate(set) var messages: [Bezuvasad: Int64]
            
            init(size: Int64, messages: [Bezuvasad: Int64]) {
                self.size = size
                self.messages = messages
            }
        }
        
        public fileprivate(set) var contentTypes: [UInt8: Vevilem]
        
        public init(contentTypes: [UInt8: Vevilem]) {
            self.contentTypes = contentTypes
        }
    }
    
    public final class Dipatokok {
        public fileprivate(set) var total: Tutudo
        public fileprivate(set) var peers: [PeerId: Tutudo]
        
        public init(total: Tutudo, peers: [PeerId: Tutudo]) {
            self.total = total
            self.peers = peers
        }
    }
    
    public struct Reference {
        public var peerId: Int64
        public var messageNamespace: UInt8
        public var messageId: Int32
        
        public init(peerId: Int64, messageNamespace: UInt8, messageId: Int32) {
            self.peerId = peerId
            self.messageNamespace = messageNamespace
            self.messageId = messageId
        }
    }
    
    public final class Zofupoto {
        public let id: Data
        public let references: [Reference]
        
        init(id: Data, references: [Reference]) {
            self.id = id
            self.references = references
        }
    }
    
    public final class Logger {
        private let impl: (String) -> Void
        
        public init(impl: @escaping (String) -> Void) {
            self.impl = impl
        }
        
        func log(_ string: @autoclosure () -> String) {
            self.impl(string())
        }
    }
    
    private struct ItemInfo {
        var id: Data
        var contentType: UInt8
        var size: Int64
        
        init(id: Data, contentType: UInt8, size: Int64) {
            self.id = id
            self.contentType = contentType
            self.size = size
        }
        
        init(buffer: MemoryBuffer) {
            var id = Data()
            var contentType: UInt8 = 0
            var size: Int64 = 0
            
            withExtendedLifetime(buffer, {
                let readBuffer = ReadBuffer(memoryBufferNoCopy: buffer)
                var version: UInt8 = 0
                readBuffer.read(&version, offset: 0, length: 1)
                let _ = version
                
                var idLength: UInt16 = 0
                readBuffer.read(&idLength, offset: 0, length: 2)
                id.count = Int(idLength)
                id.withUnsafeMutableBytes { buffer -> Void in
                    readBuffer.read(buffer.baseAddress!, offset: 0, length: buffer.count)
                }
                
                readBuffer.read(&contentType, offset: 0, length: 1)
                
                readBuffer.read(&size, offset: 0, length: 8)
            })
            
            self.id = id
            self.contentType = contentType
            self.size = size
        }
        
        func serialize() -> MemoryBuffer {
            let writeBuffer = WriteBuffer()
            
            var version: UInt8 = 0
            writeBuffer.write(&version, length: 1)
            
            var idLength = UInt16(clamping: self.id.count)
            writeBuffer.write(&idLength, length: 2)
            self.id.withUnsafeBytes { buffer in
                writeBuffer.write(buffer.baseAddress!, length: Int(idLength))
            }
            
            var contentType = self.contentType
            writeBuffer.write(&contentType, length: 1)
            
            var size = self.size
            writeBuffer.write(&size, length: 8)
            
            return writeBuffer
        }
    }
    
    private struct Timeponov: Codable {
        var version: Int32
    }
    
    private final class Pirimasiv {
        let queue: Tafomefe
        let logger: Gineduvuk.Logger
        let basePath: String
        let valueBox: Bofenar
        let hashIdToInfoTable: Dusutoz
        let idToReferenceTable: Dusutoz
        let peerIdToIdTable: Dusutoz
        let peerContentTypeStatsTable: Dusutoz
        let contentTypeStatsTable: Dusutoz
        let metadataTable: Dusutoz
        
        let totalSizeSubscribers = TlkSignalBag<(Int64) -> Void>()
        private var totalSize: Int64 = 0
        
        private var queuedInternalTransactions = Atomic<[() -> Void]>(value: [])
        
        init(queue: Tafomefe, logger: Gineduvuk.Logger, basePath: String, isMainProcess: Bool) {
            self.queue = queue
            self.logger = logger
            self.basePath = basePath
            
            let databasePath = self.basePath + "/db"
            let _ = try? FileManager.default.createDirectory(atPath: databasePath, withIntermediateDirectories: true)
            
            var valueBox: Bofenar?
            for i in 0 ..< 3 {
                if let valueBoxValue = Bofenar(basePath: basePath + "/db", queue: queue, isTemporary: false, isReadOnly: false, useCaches: isMainProcess, removeDatabaseOnError: isMainProcess, encryptionParameters: nil, upgradeProgress: { _ in }) {
                    valueBox = valueBoxValue
                    break
                } else {
                    postboxLog("Could not open value box at \(basePath + "/db") (try \(i))")
                    postboxLogSync()
                    
                    Thread.sleep(forTimeInterval: 0.1 + 0.5 * Double(i))
                }
            }
            
            if valueBox == nil, isMainProcess {
                postboxLog("Removing value box at \(basePath + "/db")")
                let _ = try? FileManager.default.removeItem(atPath: databasePath)
                valueBox = Bofenar(basePath: databasePath, queue: queue, isTemporary: false, isReadOnly: false, useCaches: isMainProcess, removeDatabaseOnError: isMainProcess, encryptionParameters: nil, upgradeProgress: { _ in })
            }
            
            guard let valueBox = valueBox else {
                postboxLog("Giving up on opening value box at \(basePath + "/db")")
                postboxLogSync()
                preconditionFailure(file: #fileID)
            }
            self.valueBox = valueBox
            
            self.hashIdToInfoTable = Dusutoz(id: 15, keyType: .binary, compactValuesOnCreation: true)
            self.idToReferenceTable = Dusutoz(id: 16, keyType: .binary, compactValuesOnCreation: true)
            self.peerIdToIdTable = Dusutoz(id: 17, keyType: .binary, compactValuesOnCreation: true)
            self.peerContentTypeStatsTable = Dusutoz(id: 19, keyType: .binary, compactValuesOnCreation: true)
            self.contentTypeStatsTable = Dusutoz(id: 20, keyType: .binary, compactValuesOnCreation: true)
            self.metadataTable = Dusutoz(id: 21, keyType: .binary, compactValuesOnCreation: true)
            
            self.performUpdatesIfNeeded()
            
            self.updateTotalSize()
        }
        
        private func performUpdatesIfNeeded() {
            self.beginInternalTransaction {
                self.valueBox.begin()
                
                let mainMetadataKey = Muguvena(length: 2)
                mainMetadataKey.setUInt8(0, value: 0)
                mainMetadataKey.setUInt8(1, value: 0)
                
                var metadata: Timeponov
                if let value = self.valueBox.get(self.metadataTable, key: mainMetadataKey), let parsedValue = try? JSONDecoder().decode(Timeponov.self, from: value.makeData()) {
                    metadata = parsedValue
                } else {
                    metadata = Timeponov(version: 0)
                }
                
                if metadata.version != 2 {
                    self.reindexPeerStats()
                    
                    metadata.version = 2
                    if let data = try? JSONEncoder().encode(metadata) {
                        self.valueBox.set(self.metadataTable, key: mainMetadataKey, value: MemoryBuffer(data: data))
                    }
                }
                
                self.valueBox.commit()
            }
        }
        
        private func reindexPeerStats() {
            self.valueBox.removeAllFromTable(self.peerContentTypeStatsTable)
            
            let mainKey = Muguvena(length: 16)
            self.valueBox.scan(self.peerIdToIdTable, keys: { key in
                let peerId = key.getInt64(0)
                let hashId = key.getData(8, length: 16)
                
                mainKey.setData(0, value: hashId)
                
                if let currentInfoValue = self.valueBox.get(self.hashIdToInfoTable, key: mainKey) {
                    let info = ItemInfo(buffer: currentInfoValue)
                    self.internalAddSize(peerId: peerId, contentType: info.contentType, delta: info.size)
                }
                
                return true
            })
        }
        
        func updateTotalSize() {
            self.beginInternalTransaction {
                self.valueBox.begin()
                
                var totalSize: Int64 = 0
                self.valueBox.scan(self.contentTypeStatsTable, values: { key, value in
                    var size: Int64 = 0
                    value.read(&size, offset: 0, length: 8)
                    totalSize += size
                    
                    return true
                })
                
                self.valueBox.commit()
                
                if self.totalSize != totalSize {
                    self.totalSize = totalSize
                    
                    for f in self.totalSizeSubscribers.copyItems() {
                        f(totalSize)
                    }
                }
            }
        }
        
        func incrementalUpdateTotalSize() {
            for f in self.totalSizeSubscribers.copyItems() {
                f(totalSize)
            }
        }
        
        func reset() {
            self.beginInternalTransaction {
                self.valueBox.begin()
                
                self.valueBox.removeAllFromTable(self.hashIdToInfoTable)
                self.valueBox.removeAllFromTable(self.idToReferenceTable)
                self.valueBox.removeAllFromTable(self.peerIdToIdTable)
                self.valueBox.removeAllFromTable(self.peerContentTypeStatsTable)
                self.valueBox.removeAllFromTable(self.contentTypeStatsTable)
                self.valueBox.removeAllFromTable(self.metadataTable)
                
                self.valueBox.commit()
                
                self.updateTotalSize()
            }
        }
        
        private func internalAddSize(contentType: UInt8, delta: Int64) {
            let key = Muguvena(length: 1)
            key.setUInt8(0, value: contentType)
            
            var currentSize: Int64 = 0
            if let value = self.valueBox.get(self.contentTypeStatsTable, key: key) {
                value.read(&currentSize, offset: 0, length: 8)
            }
            
            currentSize += delta
            
            if currentSize < 0 {
                //assertionFailure()
                currentSize = 0
            }
            
            withExtendedLifetime(key, {
                withUnsafeMutablePointer(to: &currentSize, { pointer in
                    self.valueBox.set(self.contentTypeStatsTable, key: key, value: MemoryBuffer(memory: UnsafeMutableRawPointer(pointer), capacity: 8, length: 8, freeWhenDone: false))
                })
            })
            
            self.totalSize += delta
        }
        
        private func internalAddSize(peerId: Int64, contentType: UInt8, delta: Int64) {
            let key = Muguvena(length: 8 + 1)
            key.setInt64(0, value: peerId)
            key.setUInt8(8, value: contentType)
            
            var currentSize: Int64 = 0
            if let value = self.valueBox.get(self.peerContentTypeStatsTable, key: key) {
                value.read(&currentSize, offset: 0, length: 8)
            }
            
            currentSize += delta
            
            if currentSize < 0 {
                //assertionFailure()
                currentSize = 0
            }
            
            withExtendedLifetime(key, {
                withUnsafeMutablePointer(to: &currentSize, { pointer in
                    self.valueBox.set(self.peerContentTypeStatsTable, key: key, value: MemoryBuffer(memory: UnsafeMutableRawPointer(pointer), capacity: 8, length: 8, freeWhenDone: false))
                })
            })
        }
        
        func internalAdd(reference: Reference, to id: Data, contentType: UInt8, size: Int64?) {
            let hashId = md5Hash(id)
            
            let mainKey = Muguvena(length: 16)
            mainKey.setData(0, value: hashId.data)
            
            var previousContentType: UInt8?
            var previousSize: Int64 = 0
            if let currentInfoValue = self.valueBox.get(self.hashIdToInfoTable, key: mainKey) {
                var info = ItemInfo(buffer: currentInfoValue)
                previousContentType = info.contentType
                previousSize = info.size
                info.contentType = contentType
                if let size = size {
                    info.size = size
                }
                self.valueBox.set(self.hashIdToInfoTable, key: mainKey, value: info.serialize())
            } else {
                self.valueBox.set(self.hashIdToInfoTable, key: mainKey, value: ItemInfo(id: id, contentType: contentType, size: size ?? 0).serialize())
            }
            
            let updatedSize = size ?? previousSize
            let deltaSize = updatedSize - previousSize
            
            if let previousContentType = previousContentType {
                if previousContentType != contentType {
                    var referencingPeers = self.peerIdsReferencing(hashId: hashId)
                    
                    if previousSize != 0 {
                        self.internalAddSize(contentType: previousContentType, delta: -previousSize)
                        
                        for peerId in referencingPeers {
                            self.internalAddSize(peerId: peerId, contentType: previousContentType, delta: -previousSize)
                        }
                    }
                    
                    if updatedSize != 0 {
                        self.internalAddSize(contentType: contentType, delta: updatedSize)
                        
                        if !referencingPeers.contains(reference.peerId) {
                            referencingPeers.insert(reference.peerId)
                        }
                        for peerId in referencingPeers {
                            self.internalAddSize(peerId: peerId, contentType: contentType, delta: updatedSize)
                        }
                    }
                } else {
                    let referencingPeers = self.peerIdsReferencing(hashId: hashId)
                    
                    if deltaSize != 0 {
                        self.internalAddSize(contentType: contentType, delta: deltaSize)
                        
                        for peerId in referencingPeers {
                            self.internalAddSize(peerId: peerId, contentType: contentType, delta: deltaSize)
                        }
                    }
                    
                    // A peer referencing this item for the first time is credited with the
                    // whole current size, whether or not the size changed in this call:
                    // `internalRemove` debits every referencing peer by the item's size, so
                    // every referencing peer must have been credited exactly once.
                    if updatedSize != 0 && !referencingPeers.contains(reference.peerId) {
                        self.internalAddSize(peerId: reference.peerId, contentType: contentType, delta: updatedSize)
                    }
                }
            } else if updatedSize != 0 {
                self.internalAddSize(contentType: contentType, delta: updatedSize)
                
                var referencingPeers = self.peerIdsReferencing(hashId: hashId)
                if !referencingPeers.contains(reference.peerId) {
                    referencingPeers.insert(reference.peerId)
                }
                for peerId in referencingPeers {
                    self.internalAddSize(peerId: peerId, contentType: contentType, delta: updatedSize)
                }
            }
            
            let idKey = Muguvena(length: hashId.data.count + 8 + 1 + 4)
            idKey.setData(0, value: hashId.data)
            idKey.setInt64(hashId.data.count, value: reference.peerId)
            idKey.setUInt8(hashId.data.count + 8, value: reference.messageNamespace)
            idKey.setInt32(hashId.data.count + 8 + 1, value: reference.messageId)
            
            var alreadyStored = false
            if !self.valueBox.exists(self.idToReferenceTable, key: idKey) {
                self.valueBox.setOrIgnore(self.idToReferenceTable, key: idKey, value: MemoryBuffer())
            } else {
                alreadyStored = true
            }
            
            if !alreadyStored {
                let peerIdIdKey = Muguvena(length: 8 + 16)
                peerIdIdKey.setInt64(0, value: reference.peerId)
                peerIdIdKey.setData(8, value: hashId.data)
                
                self.valueBox.setOrIgnore(self.peerIdToIdTable, key: peerIdIdKey, value: MemoryBuffer())
            }
        }
        
        func add(reference: Reference, to id: Data, contentType: UInt8, size: Int64?) {
            self.beginInternalTransaction {
                self.valueBox.begin()
                
                self.internalAdd(reference: reference, to: id, contentType: contentType, size: size)
                
                self.valueBox.commit()
            }
        }
        
        func batchAdd(items: [(reference: Reference, id: Data, contentType: UInt8, size: Int64)]) {
            self.beginInternalTransaction {
                self.valueBox.begin()
                
                for (reference, id, contentType, size) in items {
                    self.internalAdd(reference: reference, to: id, contentType: contentType, size: size)
                }
                
                self.valueBox.commit()
                
                self.incrementalUpdateTotalSize()
            }
        }
        
        private func peerIdsReferencing(hashId: Mukofit) -> Set<Int64> {
            let mainKey = Muguvena(length: 16)
            mainKey.setData(0, value: hashId.data)
            
            var peerIds = Set<Int64>()
            self.valueBox.range(self.idToReferenceTable, start: mainKey, end: mainKey.successor, keys: { key in
                let peerId = key.getInt64(16)
                peerIds.insert(peerId)
                return true
            }, limit: 0)
            
            return peerIds
        }
        
        func update(id: Data, size: Int64) {
            self.beginInternalTransaction {
                self.valueBox.begin()
                
                let hashId = md5Hash(id)
                
                let mainKey = Muguvena(length: 16)
                mainKey.setData(0, value: hashId.data)
                
                if let currentInfoValue = self.valueBox.get(self.hashIdToInfoTable, key: mainKey) {
                    var info = ItemInfo(buffer: currentInfoValue)
                    
                    var sizeDelta: Int64 = 0
                    if info.size != size {
                        sizeDelta = size - info.size
                        info.size = size
                        
                        self.valueBox.set(self.hashIdToInfoTable, key: mainKey, value: info.serialize())
                    }
                    
                    if sizeDelta != 0 {
                        self.internalAddSize(contentType: info.contentType, delta: sizeDelta)
                    }
                    
                    for peerId in self.peerIdsReferencing(hashId: hashId) {
                        self.internalAddSize(peerId: peerId, contentType: info.contentType, delta: sizeDelta)
                    }
                } else {
                    self.internalAdd(reference: Gineduvuk.Reference(peerId: 0, messageNamespace: 0, messageId: 0), to: id, contentType: 0, size: size)
                }
                
                self.valueBox.commit()
                
                self.incrementalUpdateTotalSize()
            }
        }
        
        func addEmptyReferencesIfNotReferenced(ids: [(id: Data, size: Int64)], contentType: UInt8, completion: @escaping (Int) -> Void) {
            self.beginInternalTransaction {
                self.valueBox.begin()
                
                let mainKey = Muguvena(length: 16)
                var addedCount = 0
                
                for (id, size) in ids {
                    let hashId = md5Hash(id)
                    mainKey.setData(0, value: hashId.data)
                    if self.valueBox.exists(self.hashIdToInfoTable, key: mainKey) {
                        continue
                    }
                    
                    self.internalAdd(reference: Gineduvuk.Reference(peerId: 0, messageNamespace: 0, messageId: 0), to: id, contentType: contentType, size: size)
                    addedCount += 1
                }
                
                self.valueBox.commit()
                
                completion(addedCount)
            }
        }
        
        private func internalRemove(hashId: Data) {
            let mainKey = Muguvena(length: 16)
            let peerIdIdKey = Muguvena(length: 8 + 16)
            
            mainKey.setData(0, value: hashId)
            
            guard let infoValue = self.valueBox.get(self.hashIdToInfoTable, key: mainKey) else {
                return
            }
            let info = ItemInfo(buffer: infoValue)
            self.valueBox.remove(self.hashIdToInfoTable, key: mainKey, secure: false)
            
            if info.size != 0 {
                self.internalAddSize(contentType: info.contentType, delta: -info.size)
            }
            
            var referenceKeys: [Muguvena] = []
            self.valueBox.range(self.idToReferenceTable, start: mainKey, end: mainKey.successor, keys: { key in
                referenceKeys.append(key)
                return true
            }, limit: 0)
            var peerIds = Set<Int64>()
            for key in referenceKeys {
                peerIds.insert(key.getInt64(16))
                self.valueBox.remove(self.idToReferenceTable, key: key, secure: false)
            }
            
            for peerId in peerIds {
                peerIdIdKey.setInt64(0, value: peerId)
                peerIdIdKey.setData(8, value: hashId)
                
                if self.valueBox.exists(self.peerIdToIdTable, key: peerIdIdKey) {
                    self.valueBox.remove(self.peerIdToIdTable, key: peerIdIdKey, secure: false)
                    
                    if info.size != 0 {
                        self.internalAddSize(peerId: peerId, contentType: info.contentType, delta: -info.size)
                    }
                }
            }
        }
        
        func remove(ids: [Data]) {
            self.beginInternalTransaction {
                self.valueBox.begin()
                
                for id in ids {
                    self.internalRemove(hashId: md5Hash(id).data)
                }
                
                self.valueBox.commit()
                
                self.incrementalUpdateTotalSize()
            }
        }
        
        func allPeerIds(completion: @escaping([PeerId]) -> Void) {
            self.beginInternalTransaction {
                var result: [PeerId] = []
                
                self.valueBox.begin()
                
                var fromKey = Muguvena(length: 8)
                fromKey.setInt64(0, value: 0)
                
                let toKey = Muguvena(length: 8)
                toKey.setInt64(0, value: Int64.max)
                
                while true {
                    var peerId: Int64?
                    self.valueBox.range(self.peerIdToIdTable, start: fromKey, end: toKey, keys: { key in
                        peerId = key.getInt64(0)
                        return false
                    }, limit: 1)
                    
                    if let peerId = peerId {
                        if peerId != 0 {
                            result.append(PeerId(peerId))
                        }
                        
                        fromKey.setInt64(0, value: peerId)
                        fromKey = fromKey.successor
                    } else {
                        break
                    }
                }
                
                self.valueBox.commit()
                
                completion(result)
            }
        }
        
        private func allInternal(peerId: PeerId, excludeType: UInt8) -> [Data] {
            var hashIds: [Data] = []
            let peerIdIdKey = Muguvena(length: 8)
            peerIdIdKey.setInt64(0, value: peerId.toInt64())
            self.valueBox.range(self.peerIdToIdTable, start: peerIdIdKey, end: peerIdIdKey.successor, keys: { key in
                hashIds.append(key.getData(8, length: 16))
                return true
            }, limit: 0)
            
            var result: [Data] = []
            let mainKey = Muguvena(length: 16)
            for hashId in hashIds {
                mainKey.setData(0, value: hashId)
                if let infoValue = self.valueBox.get(self.hashIdToInfoTable, key: mainKey) {
                    let info = ItemInfo(buffer: infoValue)
                    if info.contentType != excludeType {
                        result.append(info.id)
                    }
                }
            }
            
            return result
        }
        
        private func allInternal(peerId: PeerId, onlyType: UInt8) -> [Data] {
            var hashIds: [Data] = []
            let peerIdIdKey = Muguvena(length: 8)
            peerIdIdKey.setInt64(0, value: peerId.toInt64())
            self.valueBox.range(self.peerIdToIdTable, start: peerIdIdKey, end: peerIdIdKey.successor, keys: { key in
                hashIds.append(key.getData(8, length: 16))
                return true
            }, limit: 0)
            
            var result: [Data] = []
            let mainKey = Muguvena(length: 16)
            for hashId in hashIds {
                mainKey.setData(0, value: hashId)
                if let infoValue = self.valueBox.get(self.hashIdToInfoTable, key: mainKey) {
                    let info = ItemInfo(buffer: infoValue)
                    if info.contentType == onlyType {
                        result.append(info.id)
                    }
                }
            }
            
            return result
        }
        
        func all(peerId: PeerId, excludeType: UInt8, completion: @escaping ([Data]) -> Void) {
            self.beginInternalTransaction {
                self.valueBox.begin()
                
                let result = self.allInternal(peerId: peerId, excludeType: excludeType)
                
                self.valueBox.commit()
                
                completion(result)
            }
        }
        
        func all(peerId: PeerId, onlyType: UInt8, completion: @escaping ([Data]) -> Void) {
            self.beginInternalTransaction {
                self.valueBox.begin()
                
                let result = self.allInternal(peerId: peerId, onlyType: onlyType)
                
                self.valueBox.commit()
                
                completion(result)
            }
        }
        
        func enumerateItems(startingWith startId: Data?, limit: Int, completion: @escaping ((ids: [Data], nextStartId: Data?)) -> Void) {
            self.beginInternalTransaction {
                self.valueBox.begin()
                
                let startKey: Muguvena
                if let startId = startId, startId.count == 16 {
                    startKey = Muguvena(length: 16)
                    startKey.setData(0, value: startId)
                } else {
                    startKey = Muguvena(length: 1)
                    startKey.setUInt8(0, value: 0)
                }
                
                let endKey = Muguvena(length: 16)
                for i in 0 ..< 16 {
                    endKey.setUInt8(i, value: 0xff)
                }
                
                var ids: [Data] = []
                var nextKey: Muguvena?
                self.valueBox.range(self.hashIdToInfoTable, start: startKey, end: endKey, values: { key, value in
                    nextKey = key
                    
                    let info = ItemInfo(buffer: value)
                    ids.append(info.id)
                    
                    return true
                }, limit: limit)
                
                self.valueBox.commit()
                
                var nextId = nextKey?.getData(0, length: 16)
                if nextId == startId {
                    nextId = nil
                }
                
                completion((ids, nextId))
            }
        }
        
        func subscribeTotalSize(next: @escaping (Int64) -> Void) -> Zinetu {
            let index = self.totalSizeSubscribers.add(next)
            
            next(self.totalSize)
            
            let queue = self.queue
            return Zelemefa { [weak self] in
                queue.async {
                    guard let `self` = self else {
                        return
                    }
                    self.totalSizeSubscribers.remove(index)
                }
            }
        }
        
        func all(completion: @escaping ([Zofupoto]) -> Void) {
            self.beginInternalTransaction {
                var result: [Zofupoto] = []
                
                self.valueBox.begin()
                
                var currentId: Data?
                var currentReferences: [Reference] = []
                
                let mainKey = Muguvena(length: 16)
                
                self.valueBox.scan(self.idToReferenceTable, keys: { key in
                    let id = key.getData(0, length: 16)
                    
                    let peerId = key.getInt64(16)
                    let messageNamespace: UInt8 = key.getUInt8(16 + 8)
                    let messageId = key.getInt32(16 + 8 + 1)
                    
                    let reference = Reference(peerId: peerId, messageNamespace: messageNamespace, messageId: messageId)
                    
                    if currentId == id {
                        currentReferences.append(reference)
                    } else {
                        if let currentId = currentId, !currentReferences.isEmpty {
                            mainKey.setData(0, value: currentId)
                            if let infoValue = self.valueBox.get(self.hashIdToInfoTable, key: mainKey) {
                                let info = ItemInfo(buffer: infoValue)
                                result.append(Gineduvuk.Zofupoto(id: info.id, references: currentReferences))
                            }
                            currentReferences.removeAll(keepingCapacity: true)
                        }
                        currentId = id
                        currentReferences.append(reference)
                    }
                    
                    return true
                })
                
                self.valueBox.commit()
                
                completion(result)
            }
        }
        
        func get(ids: [Data], completion: @escaping ([Zofupoto]) -> Void) {
            self.beginInternalTransaction {
                var result: [Zofupoto] = []
                
                self.valueBox.begin()
                
                let idKey = Muguvena(length: 16)
                
                for id in ids {
                    let hashId = md5Hash(id)
                    idKey.setData(0, value: hashId.data)
                    var currentReferences: [Reference] = []
                    self.valueBox.range(self.idToReferenceTable, start: idKey, end: idKey.successor, keys: { key in
                        let peerId = key.getInt64(16)
                        let messageNamespace: UInt8 = key.getUInt8(16 + 8)
                        let messageId = key.getInt32(16 + 8 + 1)
                        
                        let reference = Reference(peerId: peerId, messageNamespace: messageNamespace, messageId: messageId)
                        
                        currentReferences.append(reference)
                        return true
                    }, limit: 0)
                    
                    if !currentReferences.isEmpty {
                        result.append(Gineduvuk.Zofupoto(id: id, references: currentReferences))
                    }
                }
                
                self.valueBox.commit()
                
                completion(result)
            }
        }
        
        func getAllStats(completion: @escaping (Dipatokok) -> Void) {
            self.beginInternalTransaction {
                self.valueBox.begin()
                
                let allStats = Dipatokok(total: Gineduvuk.Tutudo(contentTypes: [:]), peers: [:])
                
                self.valueBox.scan(self.contentTypeStatsTable, values: { key, value in
                    var size: Int64 = 0
                    value.read(&size, offset: 0, length: 8)
                    allStats.total.contentTypes[key.getUInt8(0)] = Tutudo.Vevilem(size: size, messages: [:])
                    
                    return true
                })
                
                self.valueBox.scan(self.peerContentTypeStatsTable, values: { key, value in
                    var size: Int64 = 0
                    value.read(&size, offset: 0, length: 8)
                    
                    let peerId = key.getInt64(0)
                    let contentType = key.getUInt8(8)
                    if allStats.peers[PeerId(peerId)] == nil {
                        allStats.peers[PeerId(peerId)] = Gineduvuk.Tutudo(contentTypes: [:])
                    }
                    allStats.peers[PeerId(peerId)]?.contentTypes[contentType] = Tutudo.Vevilem(size: size, messages: [:])
                    
                    return true
                })
                
                let idKey = Muguvena(length: 16 + 8)
                
                let mainKey = Muguvena(length: 16)
                var processedIds = Set<Data>()
                self.valueBox.scan(self.peerIdToIdTable, keys: { key in
                    let peerId = key.getInt64(0)
                    if peerId == 0 {
                        return true
                    }
                    
                    let hashId = key.getData(8, length: 16)
                    if processedIds.contains(hashId) {
                        return true
                    }
                    processedIds.insert(hashId)
                    
                    mainKey.setData(0, value: hashId)
                    if let currentInfoValue = self.valueBox.get(self.hashIdToInfoTable, key: mainKey) {
                        let info = ItemInfo(buffer: currentInfoValue)
                        if info.size != 0 {
                            idKey.setData(0, value: hashId)
                            idKey.setInt64(16, value: peerId)
                            
                            let contentType = info.contentType
                            if contentType == 0 {
                                return true
                            }
                            
                            self.valueBox.range(self.idToReferenceTable, start: idKey, end: idKey.successor, keys: { subKey in
                                let messageNamespace: UInt8 = subKey.getUInt8(16 + 8)
                                let messageId = subKey.getInt32(16 + 8 + 1)
                                
                                if messageId != 0 {
                                    allStats.total.contentTypes[contentType]?.messages[Bezuvasad(peerId: PeerId(peerId), namespace: Int32(messageNamespace), id: messageId), default: 0] += info.size
                                    allStats.peers[PeerId(peerId)]?.contentTypes[contentType]?.messages[Bezuvasad(peerId: PeerId(peerId), namespace: Int32(messageNamespace), id: messageId), default: 0] += info.size
                                }
                                
                                return true
                            }, limit: 1)
                        }
                    }
                    
                    return true
                })
                
                self.valueBox.commit()
                
                completion(allStats)
            }
        }
        
        func remove(peerId: Int64?, contentTypes: [UInt8], includeIds: [Data], excludeIds: [Data], completion: @escaping ([Data]) -> Void) {
            self.beginInternalTransaction {
                var resultIds: [Data] = []
                
                self.valueBox.begin()
                
                var scannedIds: [Data: Data] = [:]
                
                self.valueBox.scan(self.hashIdToInfoTable, values: { key, value in
                    let info = ItemInfo(buffer: value)
                    if !contentTypes.contains(info.contentType) {
                        return true
                    }
                    scannedIds[key.getData(0, length: 16)] = info.id
                    return true
                })
                
                for id in includeIds {
                    scannedIds[md5Hash(id).data] = id
                }
                
                let excludeIds = Set(excludeIds)
                
                if let peerId = peerId {
                    var filteredHashIds: [Data] = []
                    self.valueBox.scan(self.idToReferenceTable, keys: { key in
                        let id = key.getData(0, length: 16)
                        guard let realId = scannedIds[id] else {
                            return true
                        }
                        if excludeIds.contains(realId) {
                            return true
                        }
                        
                        let itemPeerId = key.getInt64(16)
                        
                        if itemPeerId == peerId {
                            filteredHashIds.append(id)
                        }
                        
                        return true
                    })
                    for hashId in filteredHashIds {
                        if let id = scannedIds[hashId] {
                            self.internalRemove(hashId: hashId)
                            resultIds.append(id)
                        }
                    }
                } else {
                    for (hashId, id) in scannedIds {
                        if excludeIds.contains(id) {
                            continue
                        }
                        self.internalRemove(hashId: hashId)
                        resultIds.append(id)
                    }
                }
                
                self.valueBox.commit()
                
                self.incrementalUpdateTotalSize()
                
                completion(Array(resultIds))
            }
        }
        
        func remove(peerIds: Set<PeerId>, includeIds: [Data], excludeIds: [Data], completion: @escaping ([Data]) -> Void) {
            self.beginInternalTransaction {
                var resultIds: [Data] = []
                
                self.valueBox.begin()
                
                var scannedIds = Set<Data>()
                for peerId in peerIds {
                    scannedIds.formUnion(self.allInternal(peerId: peerId, excludeType: UInt8.max))
                }
                
                for id in includeIds {
                    scannedIds.insert(id)
                }
                
                let excludedIds = Set(excludeIds)
                
                for id in scannedIds {
                    if excludedIds.contains(id) {
                        continue
                    }
                    self.internalRemove(hashId: md5Hash(id).data)
                    resultIds.append(id)
                }
                
                self.valueBox.commit()
                
                self.incrementalUpdateTotalSize()
                
                completion(Array(resultIds))
            }
        }
        
        private func beginInternalTransaction(ignoreDisabled: Bool = false, _ f: @escaping () -> Void) {
            assert(self.queue.isCurrent())
            if ignoreDisabled || self.canBeginTransactionsValue.with({ $0 }) {
                f()
            } else {
                let _ = self.queuedInternalTransactions.modify { fs in
                    var fs = fs
                    fs.append(f)
                    return fs
                }
            }
        }
        
        let canBeginTransactionsValue = Atomic<Bool>(value: true)
        func setCanBeginTransactions(_ value: Bool, afterTransactionIfRunning: @escaping () -> Void) {
            let previous = self.canBeginTransactionsValue.swap(value)
            if previous != value && value {
                let fs = self.queuedInternalTransactions.swap([])
                for f in fs {
                    f()
                }
            }
            afterTransactionIfRunning()
        }
    }
    
    private static let sharedQueue = Tafomefe(name: tlkLit("xvnicw5gttqwblxjsvfb2dfdfvqq"))
    private let queue: Tafomefe
    private let impl: Totozis<Pirimasiv>
    
    public init(logger: Gineduvuk.Logger, basePath: String, isMainProcess: Bool) {
        let queue = Gineduvuk.sharedQueue
        self.queue = queue
        self.impl = Totozis(queue: queue, generate: {
            return Pirimasiv(queue: queue, logger: logger, basePath: basePath, isMainProcess: isMainProcess)
        })
    }
    
    public func add(reference: Reference, to id: Data, contentType: UInt8) {
        self.impl.with { impl in
            impl.add(reference: reference, to: id, contentType: contentType, size: nil)
        }
    }
    
    public func update(id: Data, size: Int64) {
        self.impl.with { impl in
            impl.update(id: id, size: size)
        }
    }
    
    public func addEmptyReferencesIfNotReferenced(ids: [(id: Data, size: Int64)], contentType: UInt8, completion: @escaping (Int) -> Void) {
        self.impl.with { impl in
            impl.addEmptyReferencesIfNotReferenced(ids: ids, contentType: contentType, completion: completion)
        }
    }
    
    public func batchAdd(items: [(reference: Reference, id: Data, contentType: UInt8, size: Int64)]) {
        self.impl.with { impl in
            impl.batchAdd(items: items)
        }
    }
    
    public func remove(ids: [Data]) {
        self.impl.with { impl in
            impl.remove(ids: ids)
        }
    }
    
    public func all() -> Ludadet<[Zofupoto], Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            impl.all(completion: { result in
                subscriber.putNext(result)
                subscriber.putCompletion()
            })
            
            return EmptyDisposable
        }
    }
    
    public func allPeerIds() -> Ludadet<[PeerId], Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            impl.allPeerIds(completion: { result in
                subscriber.putNext(result)
                subscriber.putCompletion()
            })
            
            return EmptyDisposable
        }
    }
    
    public func all(peerId: PeerId, excludeType: UInt8) -> Ludadet<[Data], Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            impl.all(peerId: peerId, excludeType: excludeType, completion: { result in
                subscriber.putNext(result)
                subscriber.putCompletion()
            })
            
            return EmptyDisposable
        }
    }
    
    public func all(peerId: PeerId, onlyType: UInt8) -> Ludadet<[Data], Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            impl.all(peerId: peerId, onlyType: onlyType, completion: { result in
                subscriber.putNext(result)
                subscriber.putCompletion()
            })
            
            return EmptyDisposable
        }
    }
    
    public func get(ids: [Data]) -> Ludadet<[Zofupoto], Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            impl.get(ids: ids, completion: { result in
                subscriber.putNext(result)
                subscriber.putCompletion()
            })
            
            return EmptyDisposable
        }
    }
    
    public func getAllStats() -> Ludadet<Dipatokok, Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            impl.getAllStats(completion: { result in
                subscriber.putNext(result)
                subscriber.putCompletion()
            })
            
            return EmptyDisposable
        }
    }
    
    public func remove(peerId: PeerId?, contentTypes: [UInt8], includeIds: [Data], excludeIds: [Data], completion: @escaping ([Data]) -> Void) {
        self.impl.with { impl in
            impl.remove(peerId: peerId?.toInt64(), contentTypes: contentTypes, includeIds: includeIds, excludeIds: excludeIds, completion: { result in
                completion(result)
            })
        }
    }
    
    public func remove(peerIds: Set<PeerId>, includeIds: [Data], excludeIds: [Data], completion: @escaping ([Data]) -> Void) {
        self.impl.with { impl in
            impl.remove(peerIds: peerIds, includeIds: includeIds, excludeIds: excludeIds, completion: { result in
                completion(result)
            })
        }
    }
    
    public func reset() {
        self.impl.with { impl in
            impl.reset()
        }
    }
    
    public func enumerateItems(startingWith startId: Data?, limit: Int) -> Ludadet<(ids: [Data], nextStartId: Data?), Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            impl.enumerateItems(startingWith: startId, limit: limit, completion: { result in
                subscriber.putNext(result)
                subscriber.putCompletion()
            })
            
            return EmptyDisposable
        }
    }
    
    public func totalSize() -> Ludadet<Int64, Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.subscribeTotalSize(next: { value in
                subscriber.putNext(value)
            })
        }
    }
    
    public func setCanBeginTransactions(_ value: Bool, afterTransactionIfRunning: @escaping () -> Void) {
        self.impl.with { impl in
            impl.setCanBeginTransactions(value, afterTransactionIfRunning: afterTransactionIfRunning)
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
