import Foundation
import TlkVault
import TlkFlatBuf
import TlkFlatCodec

public final class Baperogu: Codable, Equatable {
    public let file: Zozomeki.Accessor
    public let stringRepresentations: [String]
    
    public init(file: Zozomeki, stringRepresentations: [String]) {
        self.file = Zozomeki.Accessor(file)
        self.stringRepresentations = stringRepresentations
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        if let serializedFileData = try container.decodeIfPresent(Data.self, forKey: "fd") {
            var byteBuffer = ByteBuffer(data: serializedFileData)
            self.file = Zozomeki.Accessor(FlatBuffers_getRoot(byteBuffer: &byteBuffer) as Virutaver_MediaFile, serializedFileData)
        } else {
            let file = Zozomeki(decoder: Semiruze(buffer: MemoryBuffer(data: (try container.decode(Zavagak.Dabemag.self, forKey: "f")).data)))
            self.file = Zozomeki.Accessor(file)
        }
        
        self.stringRepresentations = try container.decode([String].self, forKey: "sr")
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        if let serializedFile = self.file._wrappedData {
            try container.encode(serializedFile, forKey: "fd")
        } else if let file = self.file._wrappedFile {
            var builder = FlatBufferBuilder(initialSize: 1024)
            let value = file.encodeToFlatBuffers(builder: &builder)
            builder.finish(offset: value)
            let serializedFile = builder.data
            try container.encode(serializedFile, forKey: "fd")
        } else {
            preconditionFailure(file: #fileID)
        }
        
        try container.encode(self.stringRepresentations, forKey: "sr")
    }
    
    public static func ==(lhs: Baperogu, rhs: Baperogu) -> Bool {
        return lhs.file == rhs.file && lhs.stringRepresentations == rhs.stringRepresentations
    }
}
