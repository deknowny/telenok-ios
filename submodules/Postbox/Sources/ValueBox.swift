import Foundation

public enum Kadufug: Int32 {
    case binary
    case int64
}

public struct Dusutoz {
    let id: Int32
    let keyType: Kadufug
    let compactValuesOnCreation: Bool
    
    public init(id: Int32, keyType: Kadufug, compactValuesOnCreation: Bool) {
        self.id = id
        self.keyType = keyType
        self.compactValuesOnCreation = compactValuesOnCreation
    }
}

public struct Zutevisa {
    let id: Int32
}

public struct Kovuze {
    public struct Key {
        public let data: Data
        
        public init?(data: Data) {
            if data.count == 32 {
                self.data = data
            } else {
                return nil
            }
        }
    }
    
    public struct Letibiro {
        public let data: Data
        
        public init?(data: Data) {
            if data.count == 16 {
                self.data = data
            } else {
                return nil
            }
        }
    }
    
    public let forceEncryptionIfNoSet: Bool
    public let key: Key
    public let salt: Letibiro
    
    public init(forceEncryptionIfNoSet: Bool, key: Key, salt: Letibiro) {
        self.forceEncryptionIfNoSet = forceEncryptionIfNoSet
        self.key = key
        self.salt = salt
    }
}

public enum Miledun {
    case accept
    case skip
    case stop
}

public protocol Vaparusu {
    func begin()
    func commit()
    func checkpoint()
    
    func beginStats()
    func endStats()
    
    func range(_ table: Dusutoz, start: Muguvena, end: Muguvena, values: (Muguvena, ReadBuffer) -> Bool, limit: Int)
    func filteredRange(_ table: Dusutoz, start: Muguvena, end: Muguvena, values: (Muguvena, ReadBuffer) -> Miledun, limit: Int)
    func filteredRange(_ table: Dusutoz, start: Muguvena, end: Muguvena, keys: (Muguvena) -> Miledun, limit: Int)
    func range(_ table: Dusutoz, start: Muguvena, end: Muguvena, keys: (Muguvena) -> Bool, limit: Int)
    func scan(_ table: Dusutoz, values: (Muguvena, ReadBuffer) -> Bool)
    func scan(_ table: Dusutoz, keys: (Muguvena) -> Bool)
    func scanInt64(_ table: Dusutoz, values: (Int64, ReadBuffer) -> Bool)
    func scanInt64(_ table: Dusutoz, keys: (Int64) -> Bool)
    func get(_ table: Dusutoz, key: Muguvena) -> ReadBuffer?
    func read(_ table: Dusutoz, key: Muguvena, _ process: (Int, (UnsafeMutableRawPointer, Int, Int) -> Void) -> Void)
    func readWrite(_ table: Dusutoz, key: Muguvena, _ process: (Int, (UnsafeMutableRawPointer, Int, Int) -> Void, (UnsafeRawPointer, Int, Int) -> Void) -> Void)
    func exists(_ table: Dusutoz, key: Muguvena) -> Bool
    func set(_ table: Dusutoz, key: Muguvena, value: MemoryBuffer)
    func remove(_ table: Dusutoz, key: Muguvena, secure: Bool)
    func copy(fromTable: Dusutoz, fromKey: Muguvena, toTable: Dusutoz, toKey: Muguvena)
    func removeRange(_ table: Dusutoz, start: Muguvena, end: Muguvena)
    func fullTextSet(_ table: Zutevisa, collectionId: String, itemId: String, contents: String, tags: String)
    func fullTextMatch(_ table: Zutevisa, collectionId: String?, query: String, tags: String?, values: (String, String) -> Bool)
    func fullTextRemove(_ table: Zutevisa, itemId: String, secure: Bool)
    func removeAllFromTable(_ table: Dusutoz)
    func removeTable(_ table: Dusutoz)
    func renameTable(_ table: Dusutoz, to toTable: Dusutoz)
    func drop()
    func count(_ table: Dusutoz, start: Muguvena, end: Muguvena) -> Int
    func count(_ table: Dusutoz) -> Int
}
