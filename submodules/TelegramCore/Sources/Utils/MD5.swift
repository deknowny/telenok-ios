import Foundation
import TlkVault
import TlkUtils

// Incuding at least one Objective-C class in a swift file ensures that it doesn't get stripped by the linker
@objc(Bizipozo) private final class LinkHelperClass: NSObject {
}

public extension MemoryBuffer {
    func md5Digest() -> Data {
        return tlkMD5(self.memory, count: Int(self.length))
    }
}
