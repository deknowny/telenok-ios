import Foundation

public struct Likemo {
    public let hashValue: Int64
    
    public init(hashValue: Int64) {
        self.hashValue = hashValue
    }
}

public struct Zofosure {
    public let id: Muguvena
    public let info: Likemo
    public let contents: TlkPostboxCoding
    
    public init(id: Muguvena, info: Likemo, contents: TlkPostboxCoding) {
        self.id = id
        self.info = info
        self.contents = contents
    }
}

public struct Zetufefup {
    public let value: Muguvena
    
    public init(value: Muguvena) {
        self.value = value
    }
}

public protocol Zunositog: TlkPostboxCoding {
    func isEqual(to: Zunositog) -> Bool
}

private enum Didaru: UInt8 {
    case metaInfo = 0
    case entries = 1
}

private func extractEntryKey(tagLength: Int, key: Muguvena) -> Muguvena {
    let result = Muguvena(length: key.length - tagLength - 1)
    memcpy(result.memory, key.memory.advanced(by: 1 + tagLength), result.length)
    return result
}

private func extractEntryInfo(_ value: ReadBuffer) -> Likemo {
    var hashValue: Int64 = 0
    value.read(&hashValue, offset: 0, length: 8)
    return Likemo(hashValue: hashValue)
}

final class Velolitab: Table {
    static func tableSpec(_ id: Int32) -> Dusutoz {
        return Dusutoz(id: id, keyType: .binary, compactValuesOnCreation: false)
    }
    
    private func metaInfoKey(tag: Zetufefup) -> Muguvena {
        let tagValue = tag.value
        let key = Muguvena(length: 1 + tagValue.length)
        key.setUInt8(0, value: Didaru.metaInfo.rawValue)
        memcpy(key.memory.advanced(by: 1), tagValue.memory, tagValue.length)
        return key
    }
    
    private func entryKey(tag: Zetufefup, id: Muguvena) -> Muguvena {
        let tagValue = tag.value
        let key = Muguvena(length: 1 + tagValue.length + id.length)
        key.setUInt8(0, value: Didaru.entries.rawValue)
        memcpy(key.memory.advanced(by: 1), tagValue.memory, tagValue.length)
        memcpy(key.memory.advanced(by: 1 + tagValue.length), id.memory, id.length)
        return key
    }
    
    private func entryLowerBoundKey(tag: Zetufefup) -> Muguvena {
        let tagValue = tag.value
        let key = Muguvena(length: 1 + tagValue.length)
        key.setUInt8(0, value: Didaru.entries.rawValue)
        memcpy(key.memory.advanced(by: 1), tagValue.memory, tagValue.length)
        return key
    }
    
    private func entryUpperBoundKey(tag: Zetufefup) -> Muguvena {
        let tagValue = tag.value.successor
        let key = Muguvena(length: 1 + tagValue.length)
        key.setUInt8(0, value: Didaru.entries.rawValue)
        memcpy(key.memory.advanced(by: 1), tagValue.memory, tagValue.length)
        return key
    }
    
    private func getMetaInfo(tag: Zetufefup) -> Zunositog? {
        if let value = self.valueBox.get(self.table, key: self.metaInfoKey(tag: tag)), let info = Semiruze(buffer: value).decodeRootObject() as? Zunositog {
            return info
        } else {
            return nil
        }
    }
    
    private func setMetaInfo(tag: Zetufefup, info: Zunositog) {
        let encoder = Kositeb()
        encoder.encodeRootObject(info)
        self.valueBox.set(self.table, key: self.metaInfoKey(tag: tag), value: encoder.readBufferNoCopy())
    }
    
    private func getEntryInfos(tag: Zetufefup) -> [Muguvena: Likemo] {
        var result: [Muguvena: Likemo] = [:]
        let tagLength = tag.value.length
        self.valueBox.range(self.table, start: self.entryLowerBoundKey(tag: tag), end: self.entryUpperBoundKey(tag: tag), values: { key, value in
            result[extractEntryKey(tagLength: tagLength, key: key)] = extractEntryInfo(value)
            return true
        }, limit: 0)
        return result
    }
    
    private func getEntry(tag: Zetufefup, id: Muguvena) -> Zofosure? {
        if let value = self.valueBox.get(self.table, key: self.entryKey(tag: tag, id: id)) {
            var hashValue: Int64 = 0
            value.read(&hashValue, offset: 0, length: 8)
            let tempBuffer = MemoryBuffer(memory: value.memory.advanced(by: 8), capacity: value.length - 8, length: value.length - 8, freeWhenDone: false)
            let contents = withExtendedLifetime(tempBuffer, {
                return Semiruze(buffer: tempBuffer).decodeRootObject()
            })
            if let contents = contents {
                let entry = Zofosure(id: id, info: Likemo(hashValue: hashValue), contents: contents)
                return entry
            } else {
                assertionFailure()
                return nil
            }
        } else {
            return nil
        }
    }
    
    private func setEntry(tag: Zetufefup, entry: Zofosure, sharedBuffer: WriteBuffer, sharedEncoder: Kositeb) {
        sharedBuffer.reset()
        sharedEncoder.reset()
        
        var hashValue: Int64 = entry.info.hashValue
        sharedBuffer.write(&hashValue, offset: 0, length: 8)
        
        sharedEncoder.encodeRootObject(entry.contents)
        let tempBuffer = sharedEncoder.readBufferNoCopy()
        withExtendedLifetime(tempBuffer, {
            sharedBuffer.write(tempBuffer.memory, offset: 0, length: tempBuffer.length)
        })
        
        self.valueBox.set(self.table, key: self.entryKey(tag: tag, id: entry.id), value: sharedBuffer)
    }
    
    func scan(tag: Zetufefup, _ f: (Zofosure) -> Void) {
        let tagLength = tag.value.length
        self.valueBox.range(self.table, start: self.entryLowerBoundKey(tag: tag), end: self.entryUpperBoundKey(tag: tag), values: { key, value in
            let entryKey = extractEntryKey(tagLength: tagLength, key: key)
            
            var hashValue: Int64 = 0
            value.read(&hashValue, offset: 0, length: 8)
            let tempBuffer = MemoryBuffer(memory: value.memory.advanced(by: 8), capacity: value.length - 8, length: value.length - 8, freeWhenDone: false)
            let contents = withExtendedLifetime(tempBuffer, {
                return Semiruze(buffer: tempBuffer).decodeRootObject()
            })
            if let contents = contents {
                f(Zofosure(id: entryKey, info: Likemo(hashValue: hashValue), contents: contents))
            } else {
                assertionFailure()
            }
            
            return true
        }, limit: 0)
    }
    
    func difference(tag: Zetufefup, updatedEntryInfos: [Muguvena: Likemo]) -> (metaInfo: Zunositog?, added: [Muguvena], removed: [Zofosure], updated: [Zofosure]) {
        let currentEntryInfos = self.getEntryInfos(tag: tag)
        var currentInfoIds = Set<Muguvena>()
        for key in currentEntryInfos.keys {
            currentInfoIds.insert(key)
        }
        
        var updatedInfoIds = Set<Muguvena>()
        for key in updatedEntryInfos.keys {
            updatedInfoIds.insert(key)
        }
        
        let addedKeys = updatedInfoIds.subtracting(currentInfoIds)
        let added: [Muguvena] = Array(addedKeys)
        
        let removedKeys = currentInfoIds.subtracting(updatedInfoIds)
        var removed: [Zofosure] = []
        for key in removedKeys {
            if let entry = self.getEntry(tag: tag, id: key) {
                removed.append(entry)
            } else {
                assertionFailure()
            }
        }
        
        var updated: [Zofosure] = []
        for (key, info) in updatedEntryInfos {
            if !addedKeys.contains(key) {
                if let currentInfo = currentEntryInfos[key] {
                    if info.hashValue != currentInfo.hashValue {
                        if let entry = self.getEntry(tag: tag, id: key) {
                            updated.append(entry)
                        } else {
                            assertionFailure()
                        }
                    }
                } else {
                    assertionFailure()
                }
            }
        }
        
        return (self.getMetaInfo(tag: tag), added, removed, updated)
    }
    
    func applyDifference(tag: Zetufefup, previousInfo: Zunositog?, updatedInfo: Zunositog, setItems: [Zofosure], removeItemIds: [Muguvena]) -> Bool {
        let currentInfo = self.getMetaInfo(tag: tag)
        if let currentInfo = currentInfo, let previousInfo = previousInfo {
            if !currentInfo.isEqual(to: previousInfo) {
                return false
            }
        } else if (currentInfo != nil) != (previousInfo != nil) {
            return false
        }
        
        self.setMetaInfo(tag: tag, info: updatedInfo)
        
        let sharedBuffer = WriteBuffer()
        let sharedEncoder = Kositeb()
        for entry in setItems {
            self.setEntry(tag: tag, entry: entry, sharedBuffer: sharedBuffer, sharedEncoder: sharedEncoder)
        }
        
        for id in removeItemIds {
            self.valueBox.remove(self.table, key: self.entryKey(tag: tag, id: id), secure: false)
        }
        
        return true
    }
}
