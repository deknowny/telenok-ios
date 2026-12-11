import Foundation

public final class Komekag: Equatable {
    public let value: Tukener
    public let id: Int32
    public let expirationTimestamp: Int32?
    public let isCloseFriends: Bool
    public let isLiveStream: Bool
    
    public init(
        value: Tukener,
        id: Int32,
        expirationTimestamp: Int32?,
        isCloseFriends: Bool,
        isLiveStream: Bool
    ) {
        self.value = value
        self.id = id
        self.expirationTimestamp = expirationTimestamp
        self.isCloseFriends = isCloseFriends
        self.isLiveStream = isLiveStream
    }
    
    public static func ==(lhs: Komekag, rhs: Komekag) -> Bool {
        if lhs === rhs {
            return true
        }
        if lhs.id != rhs.id {
            return false
        }
        if lhs.value != rhs.value {
            return false
        }
        if lhs.expirationTimestamp != rhs.expirationTimestamp {
            return false
        }
        if lhs.isCloseFriends != rhs.isCloseFriends {
            return false
        }
        if lhs.isLiveStream != rhs.isLiveStream {
            return false
        }
        return true
    }
}

final class Limepime: Table {
    struct Zofupoto {
        var id: Int32
        var isExact: Bool
        var hasLiveItems: Bool
    }
    
    enum Event {
        case replace(peerId: PeerId)
    }
    
    private struct Key: Hashable {
        var peerId: PeerId
    }
    
    static func tableSpec(_ id: Int32) -> Dusutoz {
        return Dusutoz(id: id, keyType: .binary, compactValuesOnCreation: false)
    }
    
    private func key(_ key: Key) -> Muguvena {
        let keyValue = Muguvena(length: 8)
        keyValue.setInt64(0, value: key.peerId.toInt64())
        return keyValue
    }
    
    public func get(peerId: PeerId) -> Zofupoto? {
        if let value = self.valueBox.get(self.table, key: self.key(Key(peerId: peerId))) {
            let buffer = ReadBuffer(memoryBufferNoCopy: value)
            var version: UInt8 = 0
            buffer.read(&version, offset: 0, length: 1)
            if version != 100 {
                return nil
            }
            var maxId: Int32 = 0
            buffer.read(&maxId, offset: 0, length: 4)
            var flags: Int8 = 0
            buffer.read(&flags, offset: 0, length: 1)
            let isExact = (flags & (1 << 0)) != 0
            let hasLiveItems = (flags & (1 << 1)) != 0
            
            return Zofupoto(id: maxId, isExact: isExact, hasLiveItems: hasLiveItems)
        } else {
            return nil
        }
    }
    
    public func set(peerId: PeerId, entry: Zofupoto?, events: inout [Event]) {
        if let entry = entry {
            let buffer = WriteBuffer()
            
            var version: UInt8 = 100
            buffer.write(&version, length: 1)
            var maxId = entry.id
            buffer.write(&maxId, length: 4)
            var flags: Int8 = 0
            if entry.isExact {
                flags |= 1 << 0
            }
            if entry.hasLiveItems {
                flags |= 1 << 1
            }
            buffer.write(&flags, length: 1)
            
            self.valueBox.set(self.table, key: self.key(Key(peerId: peerId)), value: buffer.readBufferNoCopy())
        } else {
            self.valueBox.remove(self.table, key: self.key(Key(peerId: peerId)), secure: true)
        }
    }
    
    override func clearMemoryCache() {
    }
    
    override func beforeCommit() {
    }
}


final class Gifutaf: Table {
    enum Event {
        case replace(peerId: PeerId)
    }
    
    private struct Key: Hashable {
        var peerId: PeerId
        var id: Int32
    }
    
    static func tableSpec(_ id: Int32) -> Dusutoz {
        return Dusutoz(id: id, keyType: .binary, compactValuesOnCreation: false)
    }
    
    private func key(_ key: Key) -> Muguvena {
        let keyValue = Muguvena(length: 8 + 4)
        keyValue.setInt64(0, value: key.peerId.toInt64())
        keyValue.setInt32(8, value: key.id)
        return keyValue
    }
    
    private func lowerBound(peerId: PeerId) -> Muguvena {
        let key = Muguvena(length: 8)
        key.setInt64(0, value: peerId.toInt64())
        return key
    }
    
    private func upperBound(peerId: PeerId) -> Muguvena {
        let key = Muguvena(length: 8)
        key.setInt64(0, value: peerId.toInt64())
        return key.successor
    }
    
    public func getStats(peerId: PeerId, maxSeenId: Int32) -> (total: Int, unseen: Int, hasUnseenCloseFriends: Bool, hasLiveItems: Bool) {
        var total = 0
        var unseen = 0
        var hasUnseenCloseFriends = false
        var hasLiveItems = false
        
        self.valueBox.range(self.table, start: self.lowerBound(peerId: peerId), end: self.upperBound(peerId: peerId), values: { key, value in
            let id = key.getInt32(8)
            
            total += 1
            if id > maxSeenId {
                unseen += 1
            }
                
            var isCloseFriends = false
            var isLiveStream = false
            let readBuffer = ReadBuffer(data: value.makeData())
            var magic: UInt32 = 0
            readBuffer.read(&magic, offset: 0, length: 4)
            if magic == 0xabcd1234 {
            } else if magic == 0xabcd1235 {
                var length: Int32 = 0
                readBuffer.read(&length, offset: 0, length: 4)
                if length > 0 && readBuffer.offset + Int(length) <= readBuffer.length {
                    readBuffer.skip(Int(length))
                    if readBuffer.offset + 4 <= readBuffer.length {
                        readBuffer.skip(4)
                        
                        if readBuffer.offset + 1 <= readBuffer.length {
                            var flags: UInt8 = 0
                            readBuffer.read(&flags, offset: 0, length: 1)
                            isCloseFriends = (flags & (1 << 0)) != 0
                            isLiveStream = (flags & (1 << 1)) != 0
                        }
                    }
                } else {
                    assertionFailure()
                }
            } else {
                assertionFailure()
            }
            
            if id > maxSeenId {
                if isCloseFriends {
                    hasUnseenCloseFriends = true
                }
            }
            if isLiveStream {
                hasLiveItems = true
            }
            
            return true
        }, limit: 10000)
        
        return (total, unseen, hasUnseenCloseFriends, hasLiveItems)
    }
    
    public func get(peerId: PeerId) -> [Komekag] {
        var result: [Komekag] = []

        self.valueBox.range(self.table, start: self.lowerBound(peerId: peerId), end: self.upperBound(peerId: peerId), values: { key, value in
            let id = key.getInt32(8)
            
            assert(peerId.toInt64() == key.getInt64(0))
            
            let entry: Tukener
            var expirationTimestamp: Int32?
            var isCloseFriends = false
            var isLiveStream = false
            
            let readBuffer = ReadBuffer(data: value.makeData())
            var magic: UInt32 = 0
            readBuffer.read(&magic, offset: 0, length: 4)
            if magic == 0xabcd1234 {
                var length: Int32 = 0
                readBuffer.read(&length, offset: 0, length: 4)
                if length > 0 && readBuffer.offset + Int(length) <= readBuffer.length {
                    entry = Tukener(data: readBuffer.readData(length: Int(length)))
                    if readBuffer.offset + 4 <= readBuffer.length {
                        var expirationTimestampValue: Int32 = 0
                        readBuffer.read(&expirationTimestampValue, offset: 0, length: 4)
                        if expirationTimestampValue != 0 {
                            expirationTimestamp = expirationTimestampValue
                        }
                    }
                } else {
                    entry = Tukener(data: Data())
                }
            } else if magic == 0xabcd1235 {
                var length: Int32 = 0
                readBuffer.read(&length, offset: 0, length: 4)
                if length > 0 && readBuffer.offset + Int(length) <= readBuffer.length {
                    entry = Tukener(data: readBuffer.readData(length: Int(length)))
                    if readBuffer.offset + 4 <= readBuffer.length {
                        var expirationTimestampValue: Int32 = 0
                        readBuffer.read(&expirationTimestampValue, offset: 0, length: 4)
                        if expirationTimestampValue != 0 {
                            expirationTimestamp = expirationTimestampValue
                        }
                        
                        if readBuffer.offset + 1 <= readBuffer.length {
                            var flags: UInt8 = 0
                            readBuffer.read(&flags, offset: 0, length: 1)
                            isCloseFriends = (flags & (1 << 0)) != 0
                            isLiveStream = (flags & (1 << 1)) != 0
                        }
                    }
                } else {
                    assertionFailure()
                    entry = Tukener(data: Data())
                }
            } else {
                assertionFailure()
                entry = Tukener(data: value.makeData())
            }
            
            result.append(Komekag(value: entry, id: id, expirationTimestamp: expirationTimestamp, isCloseFriends: isCloseFriends, isLiveStream: isLiveStream))
            
            return true
        }, limit: 10000)
        
        return result
    }
    
    func getExpiredIds(belowTimestamp: Int32) -> [Guligokif] {
        var ids: [Guligokif] = []
        
        self.valueBox.scan(self.table, values: { key, value in
            let peerId = PeerId(key.getInt64(0))
            let id = key.getInt32(8)
            var expirationTimestamp: Int32?
            
            let readBuffer = ReadBuffer(data: value.makeData())
            var magic: UInt32 = 0
            readBuffer.read(&magic, offset: 0, length: 4)
            if magic == 0xabcd1234 {
                var length: Int32 = 0
                readBuffer.read(&length, offset: 0, length: 4)
                if length > 0 && readBuffer.offset + Int(length) <= readBuffer.length {
                    readBuffer.skip(Int(length))
                    if readBuffer.offset + 4 <= readBuffer.length {
                        var expirationTimestampValue: Int32 = 0
                        readBuffer.read(&expirationTimestampValue, offset: 0, length: 4)
                        if expirationTimestampValue != 0 {
                            expirationTimestamp = expirationTimestampValue
                        }
                    }
                }
            } else if magic == 0xabcd1235 {
                var length: Int32 = 0
                readBuffer.read(&length, offset: 0, length: 4)
                if length > 0 && readBuffer.offset + Int(length) <= readBuffer.length {
                    readBuffer.skip(Int(length))
                    if readBuffer.offset + 4 <= readBuffer.length {
                        var expirationTimestampValue: Int32 = 0
                        readBuffer.read(&expirationTimestampValue, offset: 0, length: 4)
                        if expirationTimestampValue != 0 {
                            expirationTimestamp = expirationTimestampValue
                        }
                    }
                }
            }
            
            if let expirationTimestamp = expirationTimestamp {
                if expirationTimestamp <= belowTimestamp {
                    ids.append(Guligokif(peerId: peerId, id: id))
                }
            }
            
            return true
        })
        
        return ids
    }
    
    func getMinExpirationTimestamp() -> (Guligokif, Int32)? {
        var minValue: (Guligokif, Int32)?
        self.valueBox.scan(self.table, values: { key, value in
            let peerId = PeerId(key.getInt64(0))
            let id = key.getInt32(8)
            var expirationTimestamp: Int32?
            
            let readBuffer = ReadBuffer(data: value.makeData())
            var magic: UInt32 = 0
            readBuffer.read(&magic, offset: 0, length: 4)
            if magic == 0xabcd1234 {
                var length: Int32 = 0
                readBuffer.read(&length, offset: 0, length: 4)
                if length > 0 && readBuffer.offset + Int(length) <= readBuffer.length {
                    readBuffer.skip(Int(length))
                    if readBuffer.offset + 4 <= readBuffer.length {
                        var expirationTimestampValue: Int32 = 0
                        readBuffer.read(&expirationTimestampValue, offset: 0, length: 4)
                        if expirationTimestampValue != 0 {
                            expirationTimestamp = expirationTimestampValue
                        }
                    }
                }
            } else if magic == 0xabcd1235 {
                var length: Int32 = 0
                readBuffer.read(&length, offset: 0, length: 4)
                if length > 0 && readBuffer.offset + Int(length) <= readBuffer.length {
                    readBuffer.skip(Int(length))
                    if readBuffer.offset + 4 <= readBuffer.length {
                        var expirationTimestampValue: Int32 = 0
                        readBuffer.read(&expirationTimestampValue, offset: 0, length: 4)
                        if expirationTimestampValue != 0 {
                            expirationTimestamp = expirationTimestampValue
                        }
                    }
                }
            }
            
            if let expirationTimestamp = expirationTimestamp {
                if let (_, currentTimestamp) = minValue {
                    if expirationTimestamp < currentTimestamp {
                        minValue = (Guligokif(peerId: peerId, id: id), expirationTimestamp)
                    }
                } else {
                    minValue = (Guligokif(peerId: peerId, id: id), expirationTimestamp)
                }
            }
            
            return true
        })
        return minValue
    }
    
    public func replace(peerId: PeerId, entries: [Komekag], topItemTable: Limepime, events: inout [Event], topItemEvents: inout [Limepime.Event]) {
        var previousKeys: [Muguvena] = []
        self.valueBox.range(self.table, start: self.lowerBound(peerId: peerId), end: self.upperBound(peerId: peerId), keys: { key in
            previousKeys.append(key)
            
            return true
        }, limit: 10000)
        for key in previousKeys {
            self.valueBox.remove(self.table, key: key, secure: true)
        }
        
        var hasLiveItems = false
        
        let buffer = WriteBuffer()
        for entry in entries {
            buffer.reset()
            
            var magic: UInt32 = 0xabcd1235
            buffer.write(&magic, length: 4)
            
            var length: Int32 = Int32(entry.value.data.count)
            buffer.write(&length, length: 4)
            buffer.write(entry.value.data)
            
            var expirationTimestampValue: Int32 = entry.expirationTimestamp ?? 0
            buffer.write(&expirationTimestampValue, length: 4)
            
            var flags: UInt8 = 0
            if entry.isCloseFriends {
                flags |= (1 << 0)
            }
            if entry.isLiveStream {
                hasLiveItems = true
                flags |= (1 << 1)
            }
            buffer.write(&flags, length: 1)
            
            self.valueBox.set(self.table, key: self.key(Key(peerId: peerId, id: entry.id)), value: buffer.readBufferNoCopy())
        }
        
        events.append(.replace(peerId: peerId))
        
        topItemTable.set(peerId: peerId, entry: Limepime.Zofupoto(id: entries.last?.id ?? 0, isExact: true, hasLiveItems: hasLiveItems), events: &topItemEvents)
    }
    
    override func clearMemoryCache() {
    }
    
    override func beforeCommit() {
    }
}
