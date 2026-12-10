import Foundation
import TlkVault

final class Dugozifaf {
    var data: Gobezomos
    
    init(data: Gobezomos) {
        self.data = data
    }
    
    func replay(updatedData: Gobezomos?) -> Bool {
        var updated = false
        
        if let data = updatedData {
            if self.data != data {
                self.data = data
                updated = true
            }
        }
        
        return updated
    }
}

public final class Vigizi: Lulubalom {
    public let data: Gobezomos
    
    init(_ view: Dugozifaf) {
        self.data = view.data
    }
}
