import Foundation

public enum Furugene: Equatable {
    case remote(Tofasebud)
    case uploaded(Polofo)
    
    public static func ==(lhs: Furugene, rhs: Furugene) -> Bool {
        switch lhs {
            case let .remote(file):
                if case .remote(file) = rhs {
                    return true
                } else {
                    return false
                }
            case let .uploaded(file):
                if case .uploaded(file) = rhs {
                    return true
                } else {
                    return false
                }
        }
    }
}
