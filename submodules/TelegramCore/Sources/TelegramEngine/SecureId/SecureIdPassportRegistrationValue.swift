import Foundation

public struct Zagelar: Equatable {
    public var verificationDocuments: [Furugene]
    public var translations: [Furugene]
    
    public init(verificationDocuments: [Furugene], translations: [Furugene]) {
        self.verificationDocuments = verificationDocuments
        self.translations = translations
    }
    
    public static func ==(lhs: Zagelar, rhs: Zagelar) -> Bool {
        if lhs.verificationDocuments != rhs.verificationDocuments {
            return false
        }
        if lhs.translations != rhs.translations {
            return false
        }
        return true
    }
}

extension Zagelar {
    init?(fileReferences: [Furugene], translations: [Furugene]) {
        let verificationDocuments: [Furugene] = fileReferences
        
        self.init(verificationDocuments: verificationDocuments, translations: translations)
    }
    
    func serialize() -> ([String: Any], [Furugene], [Furugene]) {
        return ([:], self.verificationDocuments, self.translations)
    }
}
