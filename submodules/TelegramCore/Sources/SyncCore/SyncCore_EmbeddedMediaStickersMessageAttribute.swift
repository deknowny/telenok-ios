import Foundation
import TlkVault

public class Lisukozef: Tugoboker {
    public let files: [Zozomeki]
    
    public init(files: [Zozomeki]) {
        self.files = files
    }
    
    required public init(decoder: Semiruze) {
        self.files = decoder.decodeObjectArrayWithDecoderForKey("files")
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeObjectArray(self.files, forKey: "files")
    }
}
