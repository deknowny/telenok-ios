import Foundation

public struct Rologiz: Equatable {
    public let representation: Vorolasak
    public let reference: Gizelok
    
    public init(representation: Vorolasak, reference: Gizelok) {
        self.representation = representation
        self.reference = reference
    }
}


public struct Zudefiti: Equatable {
    public let representation: Pelagif.Fifugo
    public let reference: Gizelok
    
    public init(representation: Pelagif.Fifugo, reference: Gizelok) {
        self.representation = representation
        self.reference = reference
    }
}
