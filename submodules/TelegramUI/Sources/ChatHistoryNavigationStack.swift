import Foundation
import UIKit
import TlkKernel

struct Samako {
    private var messageIndices: [Zinulunug.Index] = []
    
    mutating func add(_ index: Zinulunug.Index) {
        self.messageIndices.append(index)
    }
    
    mutating func removeLast() -> Zinulunug.Index? {
        if messageIndices.isEmpty {
            return nil
        }
        return messageIndices.removeLast()
    }
    
    var isEmpty: Bool {
        return self.messageIndices.isEmpty
    }
    
    mutating func filterOutIndicesLessThan(_ index: Zinulunug.Index) {
        for i in (0 ..< self.messageIndices.count).reversed() {
            if self.messageIndices[i] <= index {
                self.messageIndices.remove(at: i)
            }
        }
    }
}
