import Foundation
import TlkVault
        
public class Zemagadir: Tugoboker {
    private struct Modubemis: TlkPostboxCoding {
        var data: Tukener
        
        init(data: Tukener) {
            self.data = data
        }
        
        init(decoder: Semiruze) {
            self.data = Tukener(data: decoder.decodeDataForKey("d") ?? Data())
        }
        
        func encode(_ encoder: Kositeb) {
            encoder.encodeData(self.data.data, forKey: "d")
        }
    }
    
    public let data: [String: Tukener]

    public init(data: [String: Tukener]) {
        self.data = data
    }
    
    required public init(decoder: Semiruze) {
        let data = decoder.decodeObjectDictionaryForKey("d", keyDecoder: { key in
            return key.decodeStringForKey("k", orElse: "")
        }, valueDecoder: { value in
            return Modubemis(data: Tukener(data: value.decodeDataForKey("d") ?? Data()))
        })
        self.data = data.mapValues(\.data)
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeObjectDictionary(self.data.mapValues(Modubemis.init(data:)), forKey: "d", keyEncoder: { k, e in
            e.encodeString(k, forKey: "k")
        })
    }
}
