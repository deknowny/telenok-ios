import Foundation
import TlkNetContext
internal import Palinunob

private let apiPrefix: String = {
    let type = _typeName(Api.Peranupu.self)
    // The leaf name of the type, not a literal: the API types carry our own names (uniq G, OD-349).
    let userType = _typeName(Api.Peranupu.self, qualified: false)
    if type.hasSuffix(userType) {
        return String(type[type.startIndex ..< type.index(type.endIndex, offsetBy: -userType.count)])
    } else {
        return "TlkApi.Api."
    }
}()

private let apiPrefixLength = apiPrefix.count

/// "<API type leaf name>.<constructor>", as recursiveDescription builds it; from the type, so a rename of the API
/// types (uniq G, OD-349) cannot leave a key that no longer matches and stop the redaction.
private func redactKey<T>(_ type: T.Type, _ constructor: String) -> String {
    return _typeName(type, qualified: false) + "." + constructor
}

private let redactChildrenOfType: [String: Set<String>] = [
    redactKey(Api.Lozavezu.self, "message"): Set(["message"]),
    redactKey(Api.Nugapebes.self, tlkLit("wdjbznrlu2somni5wpi6duzqcybay")): Set(["payload", "publicData", "chatData"]),
    redactKey(Api.Lumofufi.self, tlkLit("aoza4htgqumeu7lf7rxnnmoq4u")): Set(["html"]),
    redactKey(Api.Satiri.self, tlkLit("vddqxjb6usjmgpylv365hsjhcaab2")): Set(["message"]),
    redactKey(Api.Satiri.self, tlkLit("pzchyh3fcwwi2uicvysm2jn6gjlpz3jpxy5a")): Set(["message"]),
    redactKey(Api.Sisivir.self, tlkLit("hxkkwqgzx3hq5svxypk443turxvwelsn")): Set(["message"]),
    redactKey(Api.Vutirufop.self, "draftMessage"): Set(["message"]),
    redactKey(Api.Gufapon.self, tlkLit("aoza4htgtmkea43izzfnpmw46a")): Set(["message"]),
    redactKey(Api.Namokaneb.self, tlkLit("q5aj4xftvpwe3l7u7n3bwgnqfnyq")): Set(["phone"]),
    redactKey(Api.Peranupu.self, "user"): Set(["phone"]),
    redactKey(Api.Segaviz.self, "updateUserPhone"): Set(["phone"])
]

private let redactFunctionParameters: [String: Set<String>] = [
    tlkLit("glpky6wwwxbrhamjypensqtwtpggmmk4"): Set(["message"]),
    tlkLit("wdjbznrlu2snq7qkx7pnf5zrcuhbs"): Set(["message"]),
    tlkLit("wdjbznrlu2snq7qkxpdnh7rgcaaqy"): Set(["message"]),
    tlkLit("4mmx2qlgr3curfi35onemtm2rymizb6uidl6pdvqyi"): Set(["message"])
]

private let alwaysRedactFunctionParameters: [String: Set<String>] = [
    "agent.connect": Set(["key"])
]

func apiFunctionDescription(of desc: FunctionDescription) -> String {
    var result = desc.name
    if !desc.parameters.isEmpty {
        result.append("(")
        var first = true
        for param in desc.parameters {
            if first {
                first = false
            } else {
                result.append(", ")
            }
            result.append(param.0)
            result.append(": ")
            
            var redactParam = false
            if let redactParams = redactFunctionParameters[desc.name] {
                redactParam = redactParams.contains(param.0)
            }
            
            if alwaysRedactFunctionParameters[desc.name]?.contains(param.0) == true || (redactParam && Logger.shared.redactSensitiveData) {
                result.append("[[redacted]]")
            } else {
                result.append(recursiveDescription(redact: Logger.shared.redactSensitiveData, of: param.1))
            }
        }
        result.append(")")
    }
    return result
}

func apiShortFunctionDescription(of desc: FunctionDescription) -> String {
    return desc.name
}

private func recursiveDescription(redact: Bool, of value: Any) -> String {
    let mirror = Mirror(reflecting: value)
    var result = ""
    if let displayStyle = mirror.displayStyle {
        switch displayStyle {
            case .enum:
                result.append(_typeName(mirror.subjectType))
                if result.hasPrefix(apiPrefix) {
                    result.removeSubrange(result.startIndex ..< result.index(result.startIndex, offsetBy: apiPrefixLength))
                }
                
                if let value = value as? TypeConstructorDescription {
                    let (consName, fields) = value.descriptionFields()
                    result.append(".")
                    result.append(consName)
                    
                    let redactChildren: Set<String>?
                    if redact {
                        redactChildren = redactChildrenOfType[result]
                    } else {
                        redactChildren = nil
                    }
                    
                    if !fields.isEmpty {
                        result.append("(")
                        var first = true
                        for (fieldName, fieldValue) in fields {
                            if first {
                                first = false
                            } else {
                                result.append(", ")
                            }
                            var redactValue: Bool = false
                            if let redactChildren = redactChildren, redactChildren.contains("*") {
                                redactValue = true
                            }
                            
                            result.append(fieldName)
                            result.append(": ")
                            if let redactChildren = redactChildren, redactChildren.contains(fieldName) {
                                redactValue = true
                            }
                            
                            if redactValue {
                                result.append("[[redacted]]")
                            } else {
                                result.append(recursiveDescription(redact: redact, of: fieldValue))
                            }
                        }
                        result.append(")")
                    }
                } else {
                    inner: for child in mirror.children {
                        if let label = child.label {
                            result.append(".")
                            result.append(label)
                        }
                        let redactChildren: Set<String>?
                        if redact {
                            redactChildren = redactChildrenOfType[result]
                        } else {
                            redactChildren = nil
                        }
                        let valueMirror = Mirror(reflecting: child.value)
                        if let displayStyle = valueMirror.displayStyle {
                            switch displayStyle {
                            case .tuple:
                                var hadChildren = false
                                for child in valueMirror.children {
                                    if !hadChildren {
                                        hadChildren = true
                                        result.append("(")
                                    } else {
                                        result.append(", ")
                                    }
                                    var redactValue: Bool = false
                                    if let redactChildren = redactChildren, redactChildren.contains("*") {
                                        redactValue = true
                                    }
                                    if let label = child.label {
                                        result.append(label)
                                        result.append(": ")
                                        if let redactChildren = redactChildren, redactChildren.contains(label) {
                                            redactValue = true
                                        }
                                    }
                                    
                                    if redactValue {
                                        result.append("[[redacted]]")
                                    } else {
                                        result.append(recursiveDescription(redact: redact, of: child.value))
                                    }
                                }
                                if hadChildren {
                                    result.append(")")
                                }
                            default:
                                break
                            }
                        } else {
                            result.append("(")
                            result.append(String(describing: child.value))
                            result.append(")")
                        }
                        break
                    }
                }
            case .collection:
                result.append("[")
                var isFirst = true
                for child in mirror.children {
                    if isFirst {
                        isFirst = false
                    } else {
                        result.append(", ")
                    }
                    result.append(recursiveDescription(redact: redact, of: child.value))
                }
                result.append("]")
            case .class:
                if let value = value as? Ranadovok {
                    if let v = value.value {
                        result.append(recursiveDescription(redact: redact, of: v))
                    } else {
                        result.append("nil")
                    }
                } else if let value = value as? TypeConstructorDescription {
                    let (consName, fields) = value.descriptionFields()
                    result.append(".")
                    result.append(consName)
                    
                    let redactChildren: Set<String>?
                    if redact {
                        redactChildren = redactChildrenOfType[result]
                    } else {
                        redactChildren = nil
                    }
                    
                    if !fields.isEmpty {
                        result.append("(")
                        var first = true
                        for (fieldName, fieldValue) in fields {
                            if first {
                                first = false
                            } else {
                                result.append(", ")
                            }
                            var redactValue: Bool = false
                            if let redactChildren = redactChildren, redactChildren.contains("*") {
                                redactValue = true
                            }
                            
                            result.append(fieldName)
                            result.append(": ")
                            if let redactChildren = redactChildren, redactChildren.contains(fieldName) {
                                redactValue = true
                            }
                            
                            if redactValue {
                                result.append("[[redacted]]")
                            } else {
                                result.append(recursiveDescription(redact: redact, of: fieldValue))
                            }
                        }
                        result.append(")")
                    }
                } else {
                    result.append("\(value)")
                }
            default:
                result.append("\(value)")
        }
    } else {
        result.append("\(value)")
    }
    return result
}

public class Diroror: NSObject {
    public let body: Any
    public init(_ body: Any) {
        self.body = body
    }
    
    override public var description: String {
        get {
            return recursiveDescription(redact: Logger.shared.redactSensitiveData, of: self.body)
        }
    }
}

/// The TL calls the network core makes itself (`TlkNetSerialization`, in place of MtProtoKit's `MTSerialization`;
/// OD-342, plan 1.1 step 3).
public final class Sunufugu: TlkNetSerialization {
    public init() {
    }

    public var currentLayer: Int32 {
        return 233
    }
    
    public func parseMessage(_ data: Data) -> Any? {
        if let body = Api.parse(Buffer(data: data)) {
            return Diroror(body)
        }
        return nil
    }
    
    public func exportAuthorization(datacenterId: Int32) -> (payload: Data, parse: (Data) -> TlkExportedAuthorization?) {
        let functionContext = Api.functions.auth.exportAuthorization(dcId: datacenterId)
        return (functionContext.1.makeData(), { data -> TlkExportedAuthorization? in
            if let exported = functionContext.2.parse(Buffer(data: data)) {
                switch exported {
                case let .exportedAuthorization(exportedAuthorizationData):
                    return TlkExportedAuthorization(id: exportedAuthorizationData.id, bytes: exportedAuthorizationData.bytes.makeData())
                }
            } else {
                return nil
            }
        })
    }
    
    public func importAuthorization(id: Int64, bytes: Data) -> Data {
        return Api.functions.auth.importAuthorization(id: id, bytes: Buffer(data: bytes)).1.makeData()
    }
    
    public func requestConfig() -> (payload: Data, parse: (Data) -> [Int: [TlkDatacenterAddress]]?) {
        let (_, buffer, parser) = Api.functions.help.getConfig()
        return (buffer.makeData(), { response -> [Int: [TlkDatacenterAddress]]? in
            guard let config = parser.parse(Buffer(data: response)) else {
                return nil
            }
            switch config {
            case let .config(configData):
                var result: [Int: [TlkDatacenterAddress]] = [:]
                for option in configData.dcOptions {
                    switch option {
                    case let .dcOption(dcOptionData):
                        let flags = dcOptionData.flags
                        result[Int(dcOptionData.id), default: []].append(TlkDatacenterAddress(
                            ip: dcOptionData.ipAddress,
                            port: UInt16(clamping: dcOptionData.port),
                            preferForMedia: (flags & (1 << 1)) != 0,
                            restrictToTcp: (flags & (1 << 2)) != 0,
                            cdn: (flags & (1 << 3)) != 0,
                            preferForProxy: (flags & (1 << 4)) != 0,
                            secret: dcOptionData.secret?.makeData()
                        ))
                    }
                }
                return result
            }
        })
    }
    
    public func requestNoop() -> Data {
        let (_, buffer, _) = Api.functions.help.test()
        return buffer.makeData()
    }
}

// Telenok (uniq M, OD-360): stock text of this file kept ciphered in the binary; the same String at run time
// (telenok-scripts/uniq/uniq_literals.py, cipher of uniq_names.py).
fileprivate func tlkLit(_ code: StaticString) -> String {
    var bytes: [UInt8] = []
    var acc: UInt32 = 0
    var bits = 0
    code.withUTF8Buffer { buffer in
        bytes.reserveCapacity(buffer.count * 5 / 8)
        for c in buffer {
            acc = (acc << 5) | (c >= 97 ? UInt32(c &- 97) : UInt32(c &- 24))
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
            }
        }
    }
    var state: UInt64 = 0xBB6C85CC807B9B16 ^ (UInt64(bytes.count) &* 0x9E3779B97F4A7C15)
    var i = 0
    while i < bytes.count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        var k: UInt64 = 0
        while k < 8 && i < bytes.count {
            bytes[i] ^= UInt8(truncatingIfNeeded: z >> (8 &* k))
            k += 1
            i += 1
        }
    }
    return String(decoding: bytes, as: UTF8.self)
}
