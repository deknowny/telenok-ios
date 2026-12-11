import Foundation
import TlkVault

public class Suvole: Tugoboker {
    public let queryId: Int64
    public let id: String
    public let hideVia: Bool
    public let webpageUrl: String?
    
    public init(queryId: Int64, id: String, hideVia: Bool, webpageUrl: String?) {
        self.queryId = queryId
        self.id = id
        self.hideVia = hideVia
        self.webpageUrl = webpageUrl
    }
    
    required public init(decoder: Semiruze) {
        self.queryId = decoder.decodeInt64ForKey("q", orElse: 0)
        self.id = decoder.decodeStringForKey("i", orElse: "")
        self.hideVia = decoder.decodeBoolForKey("v", orElse: false)
        self.webpageUrl = decoder.decodeOptionalStringForKey("wurl")
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt64(self.queryId, forKey: "q")
        encoder.encodeString(self.id, forKey: "i")
        encoder.encodeBool(self.hideVia, forKey: "v")
        if let webpageUrl = self.webpageUrl {
            encoder.encodeString(webpageUrl, forKey: "wurl")
        } else {
            encoder.encodeNil(forKey: "wurl")
        }
    }
}
