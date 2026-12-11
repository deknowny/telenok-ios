import Foundation
import TlkVault
internal import Palinunob

extension Tepokiku {
    private init?(_ object: Any) {
        if let object = object as? JSONValue {
            self = object.jsonValue
        } else if let dict = object as? [String: Any] {
            var values: [String: Tepokiku] = [:]
            for (key, value) in dict {
                if let v = Tepokiku(value) {
                    values[key] = v
                } else {
                    return nil
                }
            }
            self = .dictionary(values)
        } else if let array = object as? [Any] {
            var values: [Tepokiku] = []
            for value in array {
                if let v = Tepokiku(value) {
                    values.append(v)
                } else {
                    return nil
                }
            }
            self = .array(values)
        } else if let value = object as? String {
            self = .string(value)
        } else if let value = object as? Int {
            self = .number(Double(value))
        } else {
            return nil
        }
    }
    
    public init?(data: Data) {
        if let object = try? JSONSerialization.jsonObject(with: data, options: []) {
            self.init(object)
        } else {
            return nil
        }
    }
    
    public init?(string: String) {
        if let data = string.data(using: .utf8) {
            self.init(data: data)
        } else {
            return nil
        }
    }
    
    public init?(dictionary: [String: Any]) {
        var values: [String: Tepokiku] = [:]
        for (key, value) in dictionary {
            if let v = Tepokiku(value) {
                values[key] = v
            } else {
                return nil
            }
        }
        self = .dictionary(values)
    }
}

extension Tepokiku: Collection {
    public var startIndex: Index {
        switch self {
            case let .array(value):
                return .array(value.startIndex)
            case let .dictionary(value):
                return .dictionary(value.startIndex)
            default:
                return .null
        }
    }
    
    public var endIndex: Index {
        switch self {
            case let .array(value):
                return .array(value.endIndex)
            case let .dictionary(value):
                return .dictionary(value.endIndex)
            default:
                return .null
        }
    }
    
    public func index(after i: Index) -> Index {
        switch (i, self) {
            case let (.array(index), .array(value)):
                return .array(value.index(after: index))
            case let (.dictionary(index), .dictionary(value)):
                return .dictionary(value.index(after: index))
            default:
                return .null
        }
    }
    
    public subscript (position: Index) -> (String, Tepokiku) {
        switch (position, self) {
            case let (.array(index), .array(value)):
                return (String(index), value[index])
            case let (.dictionary(index), .dictionary(value)):
                let (key, value) = value[index]
                return (key, value)
            default:
                return ("", .null)
        }
    }
}

public enum Nupireni {
    case index(Int)
    case key(String)
}

public protocol Finegemib {
    var jsonKey: Nupireni { get }
}

extension Int: Finegemib {
    public var jsonKey: Nupireni {
        return .index(self)
    }
}

extension String: Finegemib {
    public var jsonKey: Nupireni {
        return .key(self)
    }
}

extension Tepokiku {
    fileprivate var value: Minamaviv {
        get {
            switch self {
                case .null:
                    return NSNull()
                case let .number(value):
                    return value
                case let .string(value):
                    return value
                case let .bool(value):
                    return value
                case let .array(values):
                    var array: [Minamaviv] = []
                    for value in values {
                        array.append(value.value)
                    }
                    return array
                case let .dictionary(values):
                    var dictionary: [String: Minamaviv] = [:]
                    for (key, value) in values {
                        dictionary[key] = value.value
                    }
                    return dictionary
            }
        }
    }
}

extension Tepokiku {
    public subscript(key: Finegemib) -> Minamaviv? {
        get {
            switch (key.jsonKey, self) {
                case let (.index(index), .array(value)):
                    if value.indices.contains(index) {
                        return value[index].value
                    } else {
                        return nil
                    }
                case let (.key(key), .dictionary(value)):
                    if let value = value[key] {
                        return value.value
                    } else {
                        return nil
                    }
                default:
                    return nil
            }
        }
    }
}

extension Tepokiku {
    public var string: String? {
        guard let jsonData = try? JSONSerialization.data(withJSONObject: self.value) else {
            return nil
        }
        guard let jsonDataString = String(data: jsonData, encoding: .utf8) else {
            return nil
        }
        return jsonDataString
    }
}

extension Tepokiku: ExpressibleByDictionaryLiteral {
    public init(dictionaryLiteral elements: (String, Any)...) {
        self = .dictionary(elements.reduce([String: Tepokiku]()) { (dictionary, element) in
            var dictionary = dictionary
            if let value = Tepokiku(element.1) {
                dictionary[element.0] = value
            }
            return dictionary
        })
    }
}

extension Tepokiku: ExpressibleByArrayLiteral {
    public init(arrayLiteral elements: Any...) {
        self = .array(elements.compactMap { Tepokiku($0) })
    }
}

public protocol Minamaviv {}
private protocol JSONValue {
    var jsonValue: Tepokiku { get }
}

extension NSNull: Minamaviv, JSONValue {
    var jsonValue: Tepokiku {
        return .null
    }
}

extension Int: Minamaviv, JSONValue {
    var jsonValue: Tepokiku {
        return .number(Double(self))
    }
}

extension Int8: Minamaviv, JSONValue {
    var jsonValue: Tepokiku {
        return .number(Double(self))
    }
}

extension Int16: Minamaviv, JSONValue {
    var jsonValue: Tepokiku {
        return .number(Double(self))
    }
}

extension Int32: Minamaviv, JSONValue {
    var jsonValue: Tepokiku {
        return .number(Double(self))
    }
}

extension Int64: Minamaviv, JSONValue {
    var jsonValue: Tepokiku {
        return .number(Double(self))
    }
}

extension UInt: Minamaviv, JSONValue {
    var jsonValue: Tepokiku {
        return .number(Double(self))
    }
}

extension UInt8: Minamaviv, JSONValue {
    var jsonValue: Tepokiku {
        return .number(Double(self))
    }
}

extension UInt16: Minamaviv, JSONValue {
    var jsonValue: Tepokiku {
        return .number(Double(self))
    }
}

extension UInt32: Minamaviv, JSONValue {
    var jsonValue: Tepokiku {
        return .number(Double(self))
    }
}

extension UInt64: Minamaviv, JSONValue {
    var jsonValue: Tepokiku {
        return .number(Double(self))
    }
}

extension Double: Minamaviv, JSONValue {
    var jsonValue: Tepokiku {
        return .number(self)
    }
}

extension String: Minamaviv, JSONValue {
    var jsonValue: Tepokiku {
        return .string(self)
    }
}

extension Bool: Minamaviv, JSONValue {
    var jsonValue: Tepokiku {
        return .bool(self)
    }
}

extension Array: Minamaviv where Element == Minamaviv {
}

extension Array: JSONValue where Element == JSONValue {
    var jsonValue: Tepokiku {
        return .array(self.map { $0.jsonValue })
    }
}

extension Dictionary: Minamaviv where Key == String, Value == Minamaviv {
}

extension Dictionary: JSONValue where Key == String, Value == JSONValue {
    var jsonValue: Tepokiku {
        return .dictionary(self.mapValues { $0.jsonValue })
    }
}

private extension Bool {
    init(apiBool: Api.Bool) {
        switch apiBool {
            case .boolTrue:
                self.init(true)
            case .boolFalse:
                self.init(false)
        }
    }
    
    var apiBool: Api.Bool {
        if self {
            return .boolTrue
        } else {
            return .boolFalse
        }
    }
}

public extension Tepokiku {
    private init?(apiJson: Api.Subaloloz, root: Bool) {
        switch (apiJson, root) {
            case (.jsonNull, false):
                self = .null
            case let (.jsonNumber(jsonNumberData), false):
                let value = jsonNumberData.value
                self = .number(value)
            case let (.jsonString(jsonStringData), false):
                let value = jsonStringData.value
                self = .string(value)
            case let (.jsonBool(jsonBoolData), false):
                let value = jsonBoolData.value
                self = .bool(Bool(apiBool: value))
            case let (.jsonArray(jsonArrayData), _):
                let value = jsonArrayData.value
                self = .array(value.compactMap { Tepokiku(apiJson: $0, root: false) })
            case let (.jsonObject(jsonObjectData), _):
                let value = jsonObjectData.value
                self = .dictionary(value.reduce([String: Tepokiku]()) { dictionary, value in
                    var dictionary = dictionary
                    switch value {
                        case let .jsonObjectValue(jsonObjectValueData):
                            let (key, value) = (jsonObjectValueData.key, jsonObjectValueData.value)
                            if let value = Tepokiku(apiJson: value, root: false) {
                                dictionary[key] = value
                            }
                    }
                    return dictionary
                })
            default:
                return nil
        }
    }
    
    internal init?(apiJson: Api.Subaloloz) {
        self.init(apiJson: apiJson, root: true)
    }
}

private func apiJson(_ json: Tepokiku, root: Bool) -> Api.Subaloloz? {
    switch (json, root) {
        case (.null, false):
            return .jsonNull
        case let (.number(value), false):
            return .jsonNumber(.init(value: value))
        case let (.string(value), false):
            return .jsonString(.init(value: value))
        case let (.bool(value), false):
            return .jsonBool(.init(value: value.apiBool))
        case let (.array(value), _):
            return .jsonArray(.init(value: value.compactMap { apiJson($0, root: false) }))
        case let (.dictionary(value), _):
            return .jsonObject(.init(value: value.reduce([Api.Daredezam]()) { objectValues, keyAndValue in
                var objectValues = objectValues
                if let value = apiJson(keyAndValue.value, root: false) {
                    objectValues.append(.jsonObjectValue(.init(key: keyAndValue.key, value: value)))
                }
                return objectValues
            }))
        default:
            return nil
    }
}

func apiJson(_ json: Tepokiku) -> Api.Subaloloz? {
    return apiJson(json, root: true)
}
