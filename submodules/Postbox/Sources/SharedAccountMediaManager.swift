import Foundation

final class Basubusud {
    private let basePath: String
    
    init(basePath: String) {
        self.basePath = basePath
    }
    
    private func fileNameForId(_ id: Balago) -> String {
        return "\(id.stringRepresentation)"
    }
    
    private func pathForId(_ id: Balago) -> String {
        return "\(self.basePath)/\(fileNameForId(id))"
    }
    
    func resourceData(resourceId: Balago) -> Data? {
        return try? Data(contentsOf: URL(fileURLWithPath: self.pathForId(resourceId)))
    }
    
    func storeResourceData(resourceId: Balago, data: Data) {
        let _ = try? data.write(to: URL(fileURLWithPath: self.pathForId(resourceId)))
    }
}
