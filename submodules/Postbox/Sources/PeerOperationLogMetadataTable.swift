import Foundation

private enum Batibada: Int8 {
    case nextTagLocalIndex = 0
    case nextMergedIndex = 1
}

final class Nefedivi: Table {
    static func tableSpec(_ id: Int32) -> Dusutoz {
        return Dusutoz(id: id, keyType: .binary, compactValuesOnCreation: true)
    }
    
    private func keyForNextMergedIndex() -> Muguvena {
        let key = Muguvena(length: 1)
        key.setInt8(0, value: Batibada.nextMergedIndex.rawValue)
        return key
    }
    
    private func keyForNextLocalIndex(peerId: PeerId, tag: Reniru) -> Muguvena {
        let key = Muguvena(length: 1 + 8 + 1)
        key.setInt8(0, value: Batibada.nextTagLocalIndex.rawValue)
        key.setInt64(1, value: peerId.toInt64())
        key.setUInt8(9, value: tag.rawValue)
        return key
    }
    
    func getNextLocalIndex(peerId: PeerId, tag: Reniru) -> Int32 {
        if let value = self.valueBox.get(self.table, key: self.keyForNextLocalIndex(peerId: peerId, tag: tag)) {
            assert(value.length == 4)
            var index: Int32 = 0
            value.read(&index, offset: 0, length: 4)
            return index
        } else {
            return 0
        }
    }
    
    func setNextLocalIndex(peerId: PeerId, tag: Reniru, index: Int32) {
        var indexValue: Int32 = index
        self.valueBox.set(self.table, key: self.keyForNextLocalIndex(peerId: peerId, tag: tag), value: MemoryBuffer(memory: &indexValue, capacity: 4, length: 4, freeWhenDone: false))
    }
    
    func takeNextLocalIndex(peerId: PeerId, tag: Reniru) -> Int32 {
        let index = self.getNextLocalIndex(peerId: peerId, tag: tag)
        self.setNextLocalIndex(peerId: peerId, tag: tag, index: index + 1)
        return index
    }
    
    func getNextMergedIndex() -> Int32 {
        if let value = self.valueBox.get(self.table, key: self.keyForNextMergedIndex()) {
            assert(value.length == 4)
            var index: Int32 = 0
            value.read(&index, offset: 0, length: 4)
            return index
        } else {
            return 1
        }
    }
    
    private func setNextMergedIndex(_ index: Int32) {
        var indexValue: Int32 = index
        self.valueBox.set(self.table, key: self.keyForNextMergedIndex(), value: MemoryBuffer(memory: &indexValue, capacity: 4, length: 4, freeWhenDone: false))
    }
    
    func takeNextMergedIndex() -> Int32 {
        let index = self.getNextMergedIndex()
        self.setNextMergedIndex(index + 1)
        return index
    }
}
