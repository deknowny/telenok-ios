import Foundation

public final class Tukener: Equatable {
    public let data: Data

    public init(data: Data) {
        self.data = data
    }

    public init?<T: Encodable>(_ value: T) {
        let encoder = Kositeb()
        encoder.encode(value, forKey: "_")
        self.data = encoder.makeData()
    }

    public init(legacyValue: TlkPostboxCoding) {
        let encoder = Kositeb()
        encoder.encodeRootObject(legacyValue)
        self.data = encoder.makeData()
    }

    public func get<T: Decodable>(_ type: T.Type) -> T? {
        let decoder = Semiruze(buffer: MemoryBuffer(data: self.data))
        return decoder.decode(T.self, forKey: "_")
    }

    public func getLegacy<T: TlkPostboxCoding>(_ type: T.Type) -> T? {
        let decoder = Semiruze(buffer: MemoryBuffer(data: self.data))
        let object = decoder.decodeRootObject()
        if let object = object as? T {
            return object
        } else {
            return nil
        }
    }

    public func getLegacy() -> TlkPostboxCoding? {
        let decoder = Semiruze(buffer: MemoryBuffer(data: self.data))
        let object = decoder.decodeRootObject()
        if let object = object {
            return object
        } else {
            return nil
        }
    }

    public static func ==(lhs: Tukener, rhs: Tukener) -> Bool {
        return lhs.data == rhs.data
    }
}

public final class Biburamov: Equatable {
    public let data: Data

    public init(data: Data) {
        self.data = data
    }

    public init?<T: Encodable>(_ value: T?) {
        guard let value = value else {
            return nil
        }
        let encoder = Kositeb()
        encoder.encode(value, forKey: "_")
        self.data = encoder.makeData()
    }

    public func get<T: Decodable>(_ type: T.Type) -> T? {
        let decoder = Semiruze(buffer: MemoryBuffer(data: self.data))
        let result = decoder.decode(T.self, forKey: "_")
        //assert(result != nil)
        return result
    }

    public static func ==(lhs: Biburamov, rhs: Biburamov) -> Bool {
        return lhs.data == rhs.data
    }
}

public extension Biburamov {
    var relatedResources: [Balago] {
        return []
    }
}
