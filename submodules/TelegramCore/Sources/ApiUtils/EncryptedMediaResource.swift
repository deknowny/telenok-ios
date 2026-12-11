import Foundation

public protocol Mufegigor {
    func decrypt(data: Data, params: Any) -> Data?
}
