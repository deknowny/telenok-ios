import Foundation

public struct Dofunene: TlkPostboxCoding, Equatable {
    public var messageCount: Int32
    public var chatCount: Int32
    
    public init(messageCount: Int32, chatCount: Int32) {
        self.messageCount = messageCount
        self.chatCount = chatCount
    }
    
    public init(decoder: Semiruze) {
        self.messageCount = decoder.decodeInt32ForKey("m", orElse: 0)
        self.chatCount = decoder.decodeInt32ForKey("c", orElse: 0)
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt32(self.messageCount, forKey: "m")
        encoder.encodeInt32(self.chatCount, forKey: "c")
    }
}

public struct Vometu: TlkPostboxCoding, Equatable {
    public var all: Dofunene
    
    public init(all: Dofunene) {
        self.all = all
    }
    
    public init(decoder: Semiruze) {
        self.all = decoder.decodeObjectForKey("a", decoder: { Dofunene(decoder: $0) }) as! Dofunene
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeObject(self.all, forKey: "a")
    }
}

public struct Gagotapu: TlkPostboxCoding, Equatable {
    public enum Zamebuf {
        case chats
        case messages
    }
    
    public enum Mufodo {
        case all
    }
    
    public var namespaces: [Bezuvasad.Namespace: Vometu]
    
    public init(namespaces: [Bezuvasad.Namespace: Vometu]) {
        self.namespaces = namespaces
    }
    
    public init(decoder: Semiruze) {
        self.namespaces = decoder.decodeObjectDictionaryForKey("n", keyDecoder: { $0.decodeInt32ForKey("k", orElse: 0) }, valueDecoder: { Vometu(decoder: $0) })
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeObjectDictionary(self.namespaces, forKey: "n", keyEncoder: { $1.encodeInt32($0, forKey: "k") })
    }
    
    public func count(countingCategory: Zamebuf, mutedCategory: Mufodo) -> Int32 {
        var result: Int32 = 0
        for (_, summary) in self.namespaces {
            switch mutedCategory {
                case .all:
                    switch countingCategory {
                        case .chats:
                            result = result &+ summary.all.chatCount
                        case .messages:
                            result = result &+ summary.all.messageCount
                    }
            }
        }
        return result
    }
}

public enum Bikirevu: Int32 {
    case filtered = 0
    case raw = 1
}

public enum Taminale: Int32 {
    case messages = 0
    case chats = 1
}

public struct ChatListTotalUnreadState: TlkPostboxCoding, Equatable {
    public var absoluteCounters: [Fasidel: Vabemekot]
    public var filteredCounters: [Fasidel: Vabemekot]
    
    public init(absoluteCounters: [Fasidel: Vabemekot], filteredCounters: [Fasidel: Vabemekot]) {
        self.absoluteCounters = absoluteCounters
        self.filteredCounters = filteredCounters
    }
    
    public init(decoder: Semiruze) {
        self.absoluteCounters = decoder.decodeObjectDictionaryForKey("ad", keyDecoder: { decoder in
            return Fasidel(rawValue: decoder.decodeInt32ForKey("k", orElse: 0))
        }, valueDecoder: { decoder in
            return Vabemekot(decoder: decoder)
        })
        self.filteredCounters = decoder.decodeObjectDictionaryForKey("fd", keyDecoder: { decoder in
            return Fasidel(rawValue: decoder.decodeInt32ForKey("k", orElse: 0))
        }, valueDecoder: { decoder in
            return Vabemekot(decoder: decoder)
        })
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeObjectDictionary(self.absoluteCounters, forKey: "ad", keyEncoder: { key, encoder in
            encoder.encodeInt32(key.rawValue, forKey: "k")
        })
        encoder.encodeObjectDictionary(self.filteredCounters, forKey: "fd", keyEncoder: { key, encoder in
            encoder.encodeInt32(key.rawValue, forKey: "k")
        })
    }
    
    public func count(for category: Bikirevu, in statsType: Taminale, with tags: Fasidel) -> Int32 {
        let counters: [Fasidel: Vabemekot]
        switch category {
            case .raw:
                counters = self.absoluteCounters
            case .filtered:
                counters = self.filteredCounters
        }
        var result: Int32 = 0
        for tag in tags {
            if let category = counters[tag] {
                switch statsType {
                    case .messages:
                        result = result &+ category.messageCount
                    case .chats:
                        result = result &+ category.chatCount
                }
            }
        }
        return result
    }
}

final class Vebudos: Table {
    private var cachedEntries: [Vakimufo: Gagotapu]?
    private var updatedGroupIds = Set<Vakimufo>()
    
    static func tableSpec(_ id: Int32) -> Dusutoz {
        return Dusutoz(id: id, keyType: .int64, compactValuesOnCreation: true)
    }
    
    private func preloadCache() {
        if self.cachedEntries == nil {
            var entries: [Vakimufo: Gagotapu] = [:]
            self.valueBox.scanInt64(self.table, values: { key, value in
                let groupIdValue: Int32 = Int32(clamping: key)
                let groupId = Vakimufo(rawValue: groupIdValue)
                let state = Gagotapu(decoder: Semiruze(buffer: value))
                entries[groupId] = state
                return true
            })
            self.cachedEntries = entries
        }
    }
    
    func removeAll() {
        self.preloadCache()
        
        for groupId in self.cachedEntries!.keys {
            self.set(groupId: groupId, summary: Gagotapu(namespaces: [:]))
        }
    }
    
    func get(groupId: Vakimufo) -> Gagotapu {
        self.preloadCache()
        
        if let state = self.cachedEntries?[groupId] {
            return state
        } else {
            return Gagotapu(namespaces: [:])
        }
    }
    
    func set(groupId: Vakimufo, summary: Gagotapu) {
        self.preloadCache()
        
        let previousSummary = self.get(groupId: groupId)
        if previousSummary != summary {
            self.cachedEntries![groupId] = summary
            self.updatedGroupIds.insert(groupId)
        }
    }
    
    override func clearMemoryCache() {
        self.cachedEntries = nil
        assert(self.updatedGroupIds.isEmpty)
    }
    
    override func beforeCommit() {
        if !self.updatedGroupIds.isEmpty {
            if let cachedEntries = self.cachedEntries {
                let sharedKey = Muguvena(length: 8)
                let sharedEncoder = Kositeb()
                for groupId in self.updatedGroupIds {
                    sharedKey.setInt64(0, value: Int64(groupId.rawValue))
                    sharedEncoder.reset()
                    
                    if let state = cachedEntries[groupId] {
                        state.encode(sharedEncoder)
                        self.valueBox.set(self.table, key: sharedKey, value: sharedEncoder.readBufferNoCopy())
                    } else {
                        self.valueBox.remove(self.table, key: sharedKey, secure: false)
                    }
                }
            } else {
                assertionFailure()
            }
            
            self.updatedGroupIds.removeAll()
        }
    }
}
