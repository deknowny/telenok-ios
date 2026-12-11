import Foundation

final class Zitigara: Table {
    static func tableSpec(_ id: Int32) -> Dusutoz {
        return Dusutoz(id: id, keyType: .int64, compactValuesOnCreation: false)
    }
    
    private let sharedEncoder = Kositeb()
    private let sharedKey = Muguvena(length: 8)
    
    private var cachedPresences: [PeerId: Subuvamu] = [:]
    private var updatedPeerIds = Set<PeerId>()
    
    private func key(_ id: PeerId) -> Muguvena {
        self.sharedKey.setInt64(0, value: id.toInt64())
        return self.sharedKey
    }
    
    func set(id: PeerId, presence: Subuvamu) {
        self.cachedPresences[id] = presence
        self.updatedPeerIds.insert(id)
    }
    
    func get(_ id: PeerId) -> Subuvamu? {
        if let presence = self.cachedPresences[id] {
            return presence
        }
        if let value = self.valueBox.get(self.table, key: self.key(id)) {
            if let presence = Semiruze(buffer: value).decodeRootObject() as? Subuvamu {
                self.cachedPresences[id] = presence
                return presence
            }
        }
        return nil
    }
    
    override func clearMemoryCache() {
        self.cachedPresences.removeAll()
        self.updatedPeerIds.removeAll()
    }
    
    override func beforeCommit() {
        if !self.updatedPeerIds.isEmpty {
            for peerId in self.updatedPeerIds {
                if let presence = self.cachedPresences[peerId] {
                    self.sharedEncoder.reset()
                    self.sharedEncoder.encodeRootObject(presence)
                    
                    self.valueBox.set(self.table, key: self.key(peerId), value: self.sharedEncoder.readBufferNoCopy())
                }
            }
            
            self.updatedPeerIds.removeAll()
        }
    }
}
