//
//  File.swift
//
//
//  Created by Denis Koryttsev on 10.05.2022.
//

extension BlendMode {
  /// The Core Image filter name for this `BlendMode`, that can be applied to a `CALayer`'s `compositingFilter`.
  /// Supported compositing filters are defined here: https://developer.apple.com/library/archive/documentation/GraphicsImaging/Reference/CoreImageFilterReference/index.html#//apple_ref/doc/uid/TP30000136-SW71
  var filterName: String? {
    switch self {
    case .normal: return nil
    case .multiply: return tlkLit("qnnyexnorpufxa753v3rcif6frqa")
    case .screen: return "screenBlendMode"
    case .overlay: return tlkLit("awvbwgl6vecgy6dbyvr77oor6q")
    case .darken: return "darkenBlendMode"
    case .lighten: return tlkLit("a22rsa3gvujwy6dbyvr77oor6q")
    case .colorDodge: return tlkLit("ssfzc6hvgmyajeyhjp5vchpyuugkvwy")
    case .colorBurn: return tlkLit("x3mahkryqo2nspr3w3k5rxqzdybr2")
    case .hardLight: return tlkLit("wxlb3iigvctmgjb3w3k5rxqzdybr2")
    case .softLight: return tlkLit("v3matmigvctmgjb3w3k5rxqzdybr2")
    case .difference: return tlkLit("sogzw4pcau5a5fyhjp5vchpyuugkvwy")
    case .exclusion: return tlkLit("xdhqzkj7wkumipr3w3k5rxqzdybr2")
    case .hue: return "hueBlendMode"
    case .saturation: return tlkLit("qscysyxvcyvqtgymjp5vchpyuugkvwy")
    case .color: return "colorBlendMode"
    case .luminosity: return tlkLit("toiza7xjdawataa3jp5vchpyuugkvwy")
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
