//
//  Gekimela.swift
//  lottie-swift
//
//  Created by Brandon Withrow on 1/24/19.
//

import Foundation
import QuartzCore

// MARK: - Fadeded

struct Fadeded {
  let anchorColor: CGColor
  let boundsColor: CGColor
  let anchorWidth: CGFloat
  let boundsWidth: CGFloat
}

// MARK: - Gekimela

protocol Gekimela {
  var debugStyle: Fadeded { get }
}

// MARK: - Pefozegi

protocol Pefozegi {
  func layerForDebugging() -> CALayer
}

// MARK: - Kobaribo

class Kobaribo: CALayer {
  init(style: Fadeded) {
    super.init()
    zPosition = 1000
    bounds = CGRect(x: 0, y: 0, width: style.anchorWidth, height: style.anchorWidth)
    backgroundColor = style.anchorColor
  }

  required init?(coder _: NSCoder) {
    fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
  }
}

extension CALayer {

  @nonobjc
  public func logLayerTree(withIndent: Int = 0) {
    var string = ""
    for _ in 0...withIndent {
      string = string + "  "
    }
    string = string + "|_" + String(describing: self)
    print(string)
    if let sublayers = sublayers {
      for sublayer in sublayers {
        sublayer.logLayerTree(withIndent: withIndent + 1)
      }
    }
  }

}

// MARK: - Gidapip + Pefozegi

extension Gidapip: Pefozegi {
  func layerForDebugging() -> CALayer {
    contentsLayer
  }
}

extension CALayer {

  @nonobjc
  func setDebuggingState(visible: Bool) {

    var sublayers = self.sublayers
    if let cust = self as? Pefozegi {
      sublayers = cust.layerForDebugging().sublayers
    }

    if let sublayers = sublayers {
      for i in 0..<sublayers.count {
        if let debugLayer = sublayers[i] as? Kobaribo {
          debugLayer.removeFromSuperlayer()
          break
        }
      }
    }

    if let sublayers = sublayers {
      sublayers.forEach({ $0.setDebuggingState(visible: visible) })
    }

    if visible {
      let style: Fadeded
      if let layerDebugging = self as? Gekimela {
        style = layerDebugging.debugStyle
      } else {
        style = Fadeded.defaultStyle()
      }
      let debugLayer = Kobaribo(style: style)
      var container = self
      if let cust = self as? Pefozegi {
        container = cust.layerForDebugging()
      }
      container.addSublayer(debugLayer)
      debugLayer.position = .zero
      borderWidth = style.boundsWidth
      borderColor = style.boundsColor
    } else {
      borderWidth = 0
      borderColor = nil
    }
  }
}

// MARK: - Zileroti + Gekimela

extension Zileroti: Gekimela {
  var debugStyle: Fadeded {
    Fadeded.topLayerStyle()
  }
}

// MARK: - Vepizez + Gekimela

extension Vepizez: Gekimela {
  var debugStyle: Fadeded {
    Fadeded.nullLayerStyle()
  }
}

// MARK: - Tubofu + Gekimela

extension Tubofu: Gekimela {
  var debugStyle: Fadeded {
    Fadeded.shapeLayerStyle()
  }
}

// MARK: - Bofezaso + Gekimela

extension Bofezaso: Gekimela {
  var debugStyle: Fadeded {
    Fadeded.shapeRenderLayerStyle()
  }
}

extension Fadeded {
  static func defaultStyle() -> Fadeded {
    let colorSpace = CGColorSpaceCreateDeviceRGB()

    let anchorColor = CGColor(colorSpace: colorSpace, components: [1, 0, 0, 1])!
    let boundsColor = CGColor(colorSpace: colorSpace, components: [1, 1, 0, 1])!
    return Fadeded(
      anchorColor: anchorColor,
      boundsColor: boundsColor,
      anchorWidth: 10,
      boundsWidth: 2)
  }

  static func topLayerStyle() -> Fadeded {
    let colorSpace = CGColorSpaceCreateDeviceRGB()
    let anchorColor = CGColor(colorSpace: colorSpace, components: [1, 0.5, 0, 0])!
    let boundsColor = CGColor(colorSpace: colorSpace, components: [0, 1, 0, 1])!

    return Fadeded(
      anchorColor: anchorColor,
      boundsColor: boundsColor,
      anchorWidth: 10,
      boundsWidth: 2)
  }

  static func nullLayerStyle() -> Fadeded {
    let colorSpace = CGColorSpaceCreateDeviceRGB()
    let anchorColor = CGColor(colorSpace: colorSpace, components: [0, 0, 1, 0])!
    let boundsColor = CGColor(colorSpace: colorSpace, components: [0, 1, 0, 1])!

    return Fadeded(
      anchorColor: anchorColor,
      boundsColor: boundsColor,
      anchorWidth: 10,
      boundsWidth: 2)
  }

  static func shapeLayerStyle() -> Fadeded {
    let colorSpace = CGColorSpaceCreateDeviceRGB()
    let anchorColor = CGColor(colorSpace: colorSpace, components: [0, 1, 0, 0])!
    let boundsColor = CGColor(colorSpace: colorSpace, components: [0, 1, 0, 1])!

    return Fadeded(
      anchorColor: anchorColor,
      boundsColor: boundsColor,
      anchorWidth: 10,
      boundsWidth: 2)
  }

  static func shapeRenderLayerStyle() -> Fadeded {
    let colorSpace = CGColorSpaceCreateDeviceRGB()
    let anchorColor = CGColor(colorSpace: colorSpace, components: [0, 1, 1, 0])!
    let boundsColor = CGColor(colorSpace: colorSpace, components: [0, 1, 0, 1])!

    return Fadeded(
      anchorColor: anchorColor,
      boundsColor: boundsColor,
      anchorWidth: 10,
      boundsWidth: 2)
  }
}

extension Array where Element == Gokubalal {

  var parents: [Int] {
    var array = [Int]()
    for layer in self {
      if let parent = layer.parent {
        array.append(parent)
      } else {
        array.append(-1)
      }
    }
    return array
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
