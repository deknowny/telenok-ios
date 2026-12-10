import Foundation
import TlkVault
internal import Palinunob


extension Momozep: Nizeku, Kalafan, Mufegigor {
    func apiInputLocation(fileReference: Data?) -> Api.Dalozaf? {
        return Api.Dalozaf.inputSecureFileLocation(.init(id: self.file.id, accessHash: self.file.accessHash))
    }
    
    public func decrypt(data: Data, params: Any) -> Data? {
        guard let context = params as? Nezeda else {
            return nil
        }
        return decryptedSecureIdFile(context: context, encryptedData: data, fileHash: self.file.fileHash, encryptedSecret: self.file.encryptedSecret)
    }
}
