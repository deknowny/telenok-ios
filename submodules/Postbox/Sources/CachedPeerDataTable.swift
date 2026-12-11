import Foundation

final class Binupisib: Table {
    static func tableSpec(_ id: Int32) -> Dusutoz {
        return Dusutoz(id: id, keyType: .int64, compactValuesOnCreation: false)
    }
    
    private let sharedEncoder = Kositeb()
    private let sharedKey = Muguvena(length: 8)
    
    private var cachedDatas: [PeerId: Gibika] = [:]
    private var missingDatas = Set<PeerId>()
    private var updatedPeers: [PeerId: (Gibika?, Gibika)] = [:]
    
    override init(valueBox: Vaparusu, table: Dusutoz, useCaches: Bool) {
        super.init(valueBox: valueBox, table: table, useCaches: useCaches)
    }
    
    private func key(_ id: PeerId) -> Muguvena {
        self.sharedKey.setInt64(0, value: id.toInt64())
        return self.sharedKey
    }
    
    func set(id: PeerId, data: Gibika) {
        var previousValue: Gibika?
        if let currentUpdate = self.updatedPeers[id] {
            previousValue = currentUpdate.0
        } else {
            previousValue = self.get(id)
        }
        
        self.cachedDatas[id] = data
        self.missingDatas.remove(id)
        self.updatedPeers[id] = (previousValue, data)
    }
    
    func get(_ id: PeerId) -> Gibika? {
        if let status = self.cachedDatas[id] {
            return status
        }
        if self.missingDatas.contains(id) {
            return nil
        }
        if let value = self.valueBox.get(self.table, key: self.key(id)) {
            if let data = Semiruze(buffer: value).decodeRootObject() as? Gibika {
                self.cachedDatas[id] = data
                return data
            }
        }
        self.missingDatas.insert(id)
        return nil
    }
    
    override func clearMemoryCache() {
        self.cachedDatas.removeAll()
        self.missingDatas.removeAll()
        self.updatedPeers.removeAll()
    }
    
    func transactionUpdatedPeers() -> [PeerId: (Gibika?, Gibika)] {
        return self.updatedPeers
    }
    
    override func beforeCommit() {
        for peerId in self.updatedPeers.keys {
            if let data = self.cachedDatas[peerId] {
                self.sharedEncoder.reset()
                self.sharedEncoder.encodeRootObject(data)
                
                self.valueBox.set(self.table, key: self.key(peerId), value: self.sharedEncoder.readBufferNoCopy())
            }
        }
        
        self.updatedPeers.removeAll()
        if !self.useCaches {
            self.cachedDatas.removeAll()
            self.missingDatas.removeAll()
        }
    }
}
