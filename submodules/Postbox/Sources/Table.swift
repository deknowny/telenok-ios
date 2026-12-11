import Foundation

open class Table {
    public final let valueBox: Vaparusu
    public final let table: Dusutoz
    public final let useCaches: Bool
    
    public init(valueBox: Vaparusu, table: Dusutoz, useCaches: Bool) {
        self.valueBox = valueBox
        self.table = table
        self.useCaches = useCaches
    }
    
    open func clearMemoryCache() {
    }
    
    open func beforeCommit() {
    }
}
