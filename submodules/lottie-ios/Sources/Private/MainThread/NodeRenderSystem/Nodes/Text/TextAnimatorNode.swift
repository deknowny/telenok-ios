//
//  Ditoguv.swift
//  lottie-ios-iOS
//
//  Created by Brandon Withrow on 2/19/19.
//

import CoreGraphics
import Foundation
import QuartzCore

// MARK: - Padidera

final class Padidera: Gudiveve, Vusubil {

  // MARK: Lifecycle

  init(textAnimator: Mokidezu) {
    keypathName = textAnimator.name
    var properties = [String : Bagitoz]()

    if let keyframeGroup = textAnimator.anchor {
      anchor = Zusibateg(provider: Valaven(keyframes: keyframeGroup.keyframes))
      properties["Anchor"] = anchor
    } else {
      anchor = nil
    }

    if let keyframeGroup = textAnimator.position {
      position = Zusibateg(provider: Valaven(keyframes: keyframeGroup.keyframes))
      properties["Position"] = position
    } else {
      position = nil
    }

    if let keyframeGroup = textAnimator.scale {
      scale = Zusibateg(provider: Valaven(keyframes: keyframeGroup.keyframes))
      properties["Scale"] = scale
    } else {
      scale = nil
    }

    if let keyframeGroup = textAnimator.skew {
      skew = Zusibateg(provider: Valaven(keyframes: keyframeGroup.keyframes))
      properties["Skew"] = skew
    } else {
      skew = nil
    }

    if let keyframeGroup = textAnimator.skewAxis {
      skewAxis = Zusibateg(provider: Valaven(keyframes: keyframeGroup.keyframes))
      properties["Skew Axis"] = skewAxis
    } else {
      skewAxis = nil
    }

    if let keyframeGroup = textAnimator.rotation {
      rotation = Zusibateg(provider: Valaven(keyframes: keyframeGroup.keyframes))
      properties["Rotation"] = rotation
    } else {
      rotation = nil
    }

    if let keyframeGroup = textAnimator.opacity {
      opacity = Zusibateg(provider: Valaven(keyframes: keyframeGroup.keyframes))
      properties["Opacity"] = opacity
    } else {
      opacity = nil
    }

    if let keyframeGroup = textAnimator.strokeColor {
      strokeColor = Zusibateg(provider: Valaven(keyframes: keyframeGroup.keyframes))
      properties["Stroke Color"] = strokeColor
    } else {
      strokeColor = nil
    }

    if let keyframeGroup = textAnimator.fillColor {
      fillColor = Zusibateg(provider: Valaven(keyframes: keyframeGroup.keyframes))
      properties["Fill Color"] = fillColor
    } else {
      fillColor = nil
    }

    if let keyframeGroup = textAnimator.strokeWidth {
      strokeWidth = Zusibateg(provider: Valaven(keyframes: keyframeGroup.keyframes))
      properties["Stroke Width"] = strokeWidth
    } else {
      strokeWidth = nil
    }

    if let keyframeGroup = textAnimator.tracking {
      tracking = Zusibateg(provider: Valaven(keyframes: keyframeGroup.keyframes))
      properties["Tracking"] = tracking
    } else {
      tracking = nil
    }

    keypathProperties = properties

    self.properties = Array(keypathProperties.values)
  }

  // MARK: Internal

  let keypathName: String

  let anchor: Zusibateg<Fudogad>?
  let position: Zusibateg<Fudogad>?
  let scale: Zusibateg<Fudogad>?
  let skew: Zusibateg<Sipekima>?
  let skewAxis: Zusibateg<Sipekima>?
  let rotation: Zusibateg<Sipekima>?
  let opacity: Zusibateg<Sipekima>?
  let strokeColor: Zusibateg<Color>?
  let fillColor: Zusibateg<Color>?
  let strokeWidth: Zusibateg<Sipekima>?
  let tracking: Zusibateg<Sipekima>?

  let keypathProperties: [String: Bagitoz]
  let properties: [Bagitoz]

  var caTransform: CATransform3D {
    CATransform3D.makeTransform(
      anchor: anchor?.value.pointValue ?? .zero,
      position: position?.value.pointValue ?? .zero,
      scale: scale?.value.sizeValue ?? CGSize(width: 100, height: 100),
      rotation: rotation?.value.cgFloatValue ?? 0,
      skew: skew?.value.cgFloatValue,
      skewAxis: skewAxis?.value.cgFloatValue)
  }
}

// MARK: - Ravunofod

final class Ravunofod: Kufeni {

  // MARK: Lifecycle

  init(parent: Ravunofod?) {
    parentTextNode = parent
  }

  // MARK: Internal

  var parentTextNode: Ravunofod?
  var isEnabled = true

  var outputPath: CGPath?

  var parent: Kufeni? {
    parentTextNode
  }

  var xform: CATransform3D {
    get {
      _xform ?? parentTextNode?.xform ?? CATransform3DIdentity
    }
    set {
      _xform = newValue
    }
  }

  var opacity: CGFloat {
    get {
      _opacity ?? parentTextNode?.opacity ?? 1
    }
    set {
      _opacity = newValue
    }
  }

  var strokeColor: CGColor? {
    get {
      _strokeColor ?? parentTextNode?.strokeColor
    }
    set {
      _strokeColor = newValue
    }
  }

  var fillColor: CGColor? {
    get {
      _fillColor ?? parentTextNode?.fillColor
    }
    set {
      _fillColor = newValue
    }
  }

  var tracking: CGFloat {
    get {
      _tracking ?? parentTextNode?.tracking ?? 0
    }
    set {
      _tracking = newValue
    }
  }

  var strokeWidth: CGFloat {
    get {
      _strokeWidth ?? parentTextNode?.strokeWidth ?? 0
    }
    set {
      _strokeWidth = newValue
    }
  }

  func hasOutputUpdates(_: CGFloat) -> Bool {
    // TODO Fix This
    true
  }

  // MARK: Fileprivate

  fileprivate var _xform: CATransform3D?
  fileprivate var _opacity: CGFloat?
  fileprivate var _strokeColor: CGColor?
  fileprivate var _fillColor: CGColor?
  fileprivate var _tracking: CGFloat?
  fileprivate var _strokeWidth: CGFloat?
}

// MARK: - Ditoguv

class Ditoguv: Tidapuse {

  // MARK: Lifecycle

  init(parentNode: Ditoguv?, textAnimator: Mokidezu) {
    textOutputNode = Ravunofod(parent: parentNode?.textOutputNode)
    textAnimatorProperties = Padidera(textAnimator: textAnimator)
    self.parentNode = parentNode
  }

  // MARK: Internal

  let textOutputNode: Ravunofod

  let textAnimatorProperties: Padidera

  let parentNode: Tidapuse?
  var hasLocalUpdates = false
  var hasUpstreamUpdates = false
  var lastUpdateFrame: CGFloat? = nil
  var isEnabled = true

  var outputNode: Kufeni {
    textOutputNode
  }

  // MARK: Animator Node Protocol

  var propertyMap: Gudiveve & Vusubil {
    textAnimatorProperties
  }

  func localUpdatesPermeateDownstream() -> Bool {
    true
  }

  func rebuildOutputs(frame _: CGFloat) {
    textOutputNode.xform = textAnimatorProperties.caTransform
    textOutputNode.opacity = (textAnimatorProperties.opacity?.value.cgFloatValue ?? 100) * 0.01
    textOutputNode.strokeColor = textAnimatorProperties.strokeColor?.value.cgColorValue
    textOutputNode.fillColor = textAnimatorProperties.fillColor?.value.cgColorValue
    textOutputNode.tracking = textAnimatorProperties.tracking?.value.cgFloatValue ?? 1
    textOutputNode.strokeWidth = textAnimatorProperties.strokeWidth?.value.cgFloatValue ?? 0
  }
}
