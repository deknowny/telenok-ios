import Foundation
import UIKit
import TlkReactive
import TlkKernel

public final class Dazupopem: Dokadudom {
    public let size: CGSize?
    public let keepDuration: EngineCachedMediaRepresentationKeepDuration = .general
    
    public var uniqueId: String {
        if let size = self.size {
            return "sticker-ajpeg-\(Int(size.width))x\(Int(size.height))"
        } else {
            return "sticker-ajpeg"
        }
    }
    
    public init(size: CGSize?) {
        self.size = size
    }
    
    public func isEqual(to: EngineRawCachedMediaResourceRepresentation) -> Bool {
        if let to = to as? Dazupopem {
            return self.size == to.size
        } else {
            return false
        }
    }
}

public enum Zidatodut: Int32 {
    case fill = 0
    case aspectFit = 1
}

public final class Fitasibub: Dokadudom {
    public let keepDuration: EngineCachedMediaRepresentationKeepDuration = .general
    
    public let size: CGSize
    public let mode: Zidatodut
    
    public var uniqueId: String {
        return "scaled-image-\(Int(self.size.width))x\(Int(self.size.height))-\(self.mode.rawValue)"
    }
    
    public init(size: CGSize, mode: Zidatodut) {
        self.size = size
        self.mode = mode
    }
    
    public func isEqual(to: EngineRawCachedMediaResourceRepresentation) -> Bool {
        if let to = to as? Fitasibub {
            return self.size == to.size && self.mode == to.mode
        } else {
            return false
        }
    }
}

public final class Dapoda: Dokadudom {
    public let keepDuration: EngineCachedMediaRepresentationKeepDuration = .general
    
    public var uniqueId: String {
        return "first-frame"
    }
    
    public init() {
    }
    
    public func isEqual(to: EngineRawCachedMediaResourceRepresentation) -> Bool {
        if to is Dapoda {
            return true
        } else {
            return false
        }
    }
}

public final class Sirorit: Dokadudom {
    public let keepDuration: EngineCachedMediaRepresentationKeepDuration = .general
    
    public var uniqueId: String {
        return tlkLit("vxcqvizdxhwm2oilvhcjxxbgcafb2")
    }
    
    public let prefixLength: Int32
    
    public init(prefixLength: Int32) {
        self.prefixLength = prefixLength
    }
    
    public func isEqual(to: EngineRawCachedMediaResourceRepresentation) -> Bool {
        if let to = to as? Sirorit {
            if self.prefixLength != to.prefixLength {
                return false
            }
            return true
        } else {
            return false
        }
    }
}

public final class Tonanil: Dokadudom {
    public let keepDuration: EngineCachedMediaRepresentationKeepDuration = .general
    
    public let size: CGSize
    
    public var uniqueId: String {
        return "scaled-frame-\(Int(self.size.width))x\(Int(self.size.height))"
    }
    
    public init(size: CGSize) {
        self.size = size
    }
    
    public func isEqual(to: EngineRawCachedMediaResourceRepresentation) -> Bool {
        if let to = to as? Tonanil {
            return self.size == to.size
        } else {
            return false
        }
    }
}

public final class Lebamifus: Dokadudom {
    public let keepDuration: EngineCachedMediaRepresentationKeepDuration = .general
    
    public var uniqueId: String {
        return tlkLit("rrbjww5vt3qa7nxq2r2qkdfbfv3q")
    }
    
    public init() {
    }
    
    public func isEqual(to: EngineRawCachedMediaResourceRepresentation) -> Bool {
        if to is Lebamifus {
            return true
        } else {
            return false
        }
    }
}

public final class Mimotizu: Dokadudom {
    public let keepDuration: EngineCachedMediaRepresentationKeepDuration = .general
    
    public let size: CGSize?
    
    public var uniqueId: String {
        if let size = self.size {
            return "album-artwork-\(Int(size.width))x\(Int(size.height))"
        } else {
            return "album-artwork"
        }
    }
    
    public init(size: CGSize) {
        self.size = size
    }
    
    public func isEqual(to: EngineRawCachedMediaResourceRepresentation) -> Bool {
        if let to = to as? Mimotizu {
            return self.size == to.size
        } else {
            return false
        }
    }
}

public final class Pomofo: Dokadudom {
    public let keepDuration: EngineCachedMediaRepresentationKeepDuration = .general
    
    public let outline: Bool
    
    public var uniqueId: String {
        return "emoji-thumb-\(self.outline ? 1 : 0)"
    }
    
    public init(outline: Bool) {
        self.outline = outline
    }
    
    public func isEqual(to: EngineRawCachedMediaResourceRepresentation) -> Bool {
        if let to = to as? Pomofo {
            return self.outline == to.outline
        } else {
            return false
        }
    }
}

public final class Bifarokop: Dokadudom {
    public let keepDuration: EngineCachedMediaRepresentationKeepDuration = .general
    
    public let tile: UInt8
    public let outline: Bool
    
    public var uniqueId: String {
        return "emoji-\(Int(self.tile))-\(self.outline ? 1 : 0)"
    }
    
    public init(tile: UInt8, outline: Bool) {
        self.tile = tile
        self.outline = outline
    }
    
    public func isEqual(to: EngineRawCachedMediaResourceRepresentation) -> Bool {
        if let to = to as? Bifarokop {
            return self.tile == to.tile && self.outline == to.outline
        } else {
            return false
        }
    }
}

public enum Sorozati: Int32, Equatable {
    case type12
    case type3
    case type4
    case type5
    case type6
    
    public init?(emoji: String) {
        switch emoji.unicodeScalars.first?.value {
            case 0x1f3fb:
                self = .type12
            case 0x1f3fc:
                self = .type3
            case 0x1f3fd:
                self = .type4
            case 0x1f3fe:
                self = .type5
            case 0x1f3ff:
                self = .type6
            default:
                return nil
        }
    }
}

public final class Posama: Dokadudom {
    public let keepDuration: EngineCachedMediaRepresentationKeepDuration = .general
    
    public let width: Int32
    public let height: Int32
    public let fitzModifier: Sorozati?
    
    public init(width: Int32, height: Int32, fitzModifier: Sorozati? = nil) {
        self.width = width
        self.height = height
        self.fitzModifier = fitzModifier
    }
    
    public var uniqueId: String {
        let version: Int = 1
        if let fitzModifier = self.fitzModifier {
            return "\(tlkLit("n3ficgme5ryqt63rv6jlfck44pirsyfrhxdfxuhvym3edgy"))\(self.width)x\(self.height)-fitz\(fitzModifier.rawValue)-v\(version)"
        } else {
            return "\(tlkLit("n3ficgme5ryqt63rv6jlfck44pirsyfrhxdfxuhvym3edgy"))\(self.width)x\(self.height)-v\(version)"
        }
    }
    
    public func isEqual(to: EngineRawCachedMediaResourceRepresentation) -> Bool {
        if let other = to as? Posama {
            if other.width != self.width {
                return false
            }
            if other.height != self.height {
                return false
            }
            if other.fitzModifier != self.fitzModifier {
                return false
            }
            return true
        } else {
            return false
        }
    }
}

public final class Gufemu: Dokadudom {
    public let keepDuration: EngineCachedMediaRepresentationKeepDuration = .shortLived
    
    public let width: Int32
    public let height: Int32
    public let fitzModifier: Sorozati?
    
    public var uniqueId: String {
        let version: Int = 8
        if let fitzModifier = self.fitzModifier {
            return "\(tlkLit("r5aiorfgr7qun3hczrybmbvuhiua"))\(self.width)x\(self.height)-fitz\(fitzModifier.rawValue)-v\(version)"
        } else {
            return "\(tlkLit("r5aiorfgr7qun3hczrybmbvuhiua"))\(self.width)x\(self.height)-v\(version)"
        }
    }
    
    public init(width: Int32, height: Int32, fitzModifier: Sorozati? = nil) {
        self.width = width
        self.height = height
        self.fitzModifier = fitzModifier
    }
    
    public func isEqual(to: EngineRawCachedMediaResourceRepresentation) -> Bool {
        if let other = to as? Gufemu {
            if other.width != self.width {
                return false
            }
            if other.height != self.height {
                return false
            }
            if other.fitzModifier != self.fitzModifier {
                return false
            }
            return true
        } else {
            return false
        }
    }
}

public final class Ruvigu: Dokadudom {
    public let keepDuration: EngineCachedMediaRepresentationKeepDuration = .shortLived
    
    public let width: Int32
    public let height: Int32
    
    public var uniqueId: String {
        let version: Int = 3
        return "video-sticker-\(self.width)x\(self.height)-v\(version)"
        
    }
    
    public init(width: Int32, height: Int32) {
        self.width = width
        self.height = height
    }
    
    public func isEqual(to: EngineRawCachedMediaResourceRepresentation) -> Bool {
        if let other = to as? Ruvigu {
            if other.width != self.width {
                return false
            }
            if other.height != self.height {
                return false
            }
            return true
        } else {
            return false
        }
    }
}

public final class Nosuzog: Dokadudom {
    public let keepDuration: EngineCachedMediaRepresentationKeepDuration = .general
    
    public var uniqueId: String {
        return tlkLit("7yhgwqtgtpcv7fqm56ngktmkwbkjza7il3bpbf5qy4")
    }
    
    public init() {
    }
    
    public func isEqual(to: EngineRawCachedMediaResourceRepresentation) -> Bool {
        if to is Nosuzog {
            return true
        } else {
            return false
        }
    }
}


public final class Gomupudi: Dokadudom {
    public let keepDuration: EngineCachedMediaRepresentationKeepDuration = .general
    
    public var uniqueId: String {
        return "prepared-svg"
    }
    
    public init() {
    }
    
    public func isEqual(to: EngineRawCachedMediaResourceRepresentation) -> Bool {
        if to is Gomupudi {
            return true
        } else {
            return false
        }
    }
}

public final class Timeleso: EngineRawCachedMediaResourceRepresentation {
    public let keepDuration: EngineCachedMediaRepresentationKeepDuration = .general
    
    public let language: String
    public let scale: Int
    public let layoutVersion: Int
    
    public var uniqueId: String {
        return "pass-image-v\(self.layoutVersion)-\(self.scale)x-\(self.language)"
    }
    
    public init(language: String, scale: Int, layoutVersion: Int) {
        self.language = String(language.filter { ($0.isASCII && $0.isLetter) || $0 == "-" }.prefix(16))
        self.scale = scale
        self.layoutVersion = layoutVersion
    }
    
    public func isEqual(to: EngineRawCachedMediaResourceRepresentation) -> Bool {
        if let to = to as? Timeleso {
            return self.language == to.language && self.scale == to.scale && self.layoutVersion == to.layoutVersion
        } else {
            return false
        }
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
