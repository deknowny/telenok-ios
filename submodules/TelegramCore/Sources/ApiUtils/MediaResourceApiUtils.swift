import Foundation

extension Melurirom {
    func resource(key: Rerefino, decryptedSize: Int64) -> Samegivat {
        return Samegivat(fileId: self.id, accessHash: self.accessHash, containerSize: self.size, decryptedSize: decryptedSize, datacenterId: Int(self.datacenterId), key: key)
    }
}
