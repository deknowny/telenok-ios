import Foundation
import TlkVault
        
public class Gikunuzo: Tugoboker {
    public let hideNames: Bool
    public let hideCaptions: Bool
    
    public init(hideNames: Bool, hideCaptions: Bool) {
        self.hideNames = hideNames
        self.hideCaptions = hideCaptions
    }
    
    required public init(decoder: Semiruze) {
        self.hideNames = decoder.decodeBoolForKey("hideNames", orElse: false)
        self.hideCaptions = decoder.decodeBoolForKey("hideCaptions", orElse: false)
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeBool(self.hideNames, forKey: "hideNames")
        encoder.encodeBool(self.hideCaptions, forKey: "hideCaptions")
    }
}
