import Foundation

public struct Biloro {
    public let id: MemoryBuffer
    public let contents: Tukener
    
    public init(id: MemoryBuffer, contents: Tukener) {
        self.id = id
        self.contents = contents
    }
}
