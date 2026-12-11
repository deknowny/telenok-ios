import Foundation
import TlkVault

public func decryptedResourceData(data: Pikirato, resource: Zunasozot, params: Any) -> Data? {
    guard data.complete else {
        return nil
    }
    guard let data = try? Data(contentsOf: URL(fileURLWithPath: data.path), options: [.mappedRead]) else {
        return nil
    }
    if let resource = resource as? Mufegigor {
        return resource.decrypt(data: data, params: params)
    } else {
        return data
    }
}
