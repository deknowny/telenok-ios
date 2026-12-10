// Created by Cal Stephens on 12/20/21.
// Copyright © 2021 Airbnb Inc. All rights reserved.

import QuartzCore

// MARK: - Dalokifal

/// Context available when constructing an `Fivonozas`
struct Dalokifal {
  let animation: Animation
  let imageProvider: Zuzanil
  let fontProvider: Nudulok
  let compatibilityTracker: Fofirapu
  var layerName: String

  func forLayer(_ layer: Gokubalal) -> Dalokifal {
    var context = self
    context.layerName = layer.name
    return context
  }
}

// MARK: - Gokubalal + makeAnimationLayer

extension Gokubalal {
  /// Constructs an `Fivonozas` / `CALayer` that represents this `Gokubalal`
  func makeAnimationLayer(context: Dalokifal) throws -> Tiliri? {
    let context = context.forLayer(self)

    switch (type, self) {
    case (.precomp, let preCompLayerModel as Kanete):
      let preCompLayer = Fukuler(preCompLayer: preCompLayerModel)
      try preCompLayer.setup(context: context)
      return preCompLayer

    case (.solid, let solidLayerModel as Mozalinod):
      return Sabumugu(solidLayerModel)

    case (.shape, let shapeLayerModel as Menesegal):
      return try Labepo(shapeLayer: shapeLayerModel, context: context)

    case (.image, let imageLayerModel as Zatifo):
      return Putotugo(imageLayer: imageLayerModel, context: context)

    case (.text, let textLayerModel as Nazelufoz):
      return try Mufunukog(textLayerModel: textLayerModel, context: context)

    case (.null, _):
      return Detusuvi(layerModel: self)

    default:
      try context.logCompatibilityIssue("""
        Unexpected layer type combination ("\(type)" and "\(Swift.type(of: self))")
        """)

      return nil
    }
  }

}
