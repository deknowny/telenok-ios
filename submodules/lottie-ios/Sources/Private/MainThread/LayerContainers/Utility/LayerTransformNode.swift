//
//  LayerTransformPropertyMap.swift
//  lottie-swift
//
//  Created by Brandon Withrow on 2/4/19.
//

import CoreGraphics
import Foundation
import QuartzCore

// MARK: - Legakik

final class Legakik: Gudiveve, Vusubil {

  // MARK: Lifecycle

  init(transform: Transform) {

    anchor = Zusibateg(provider: Valaven(keyframes: transform.anchorPoint.keyframes))
    scale = Zusibateg(provider: Valaven(keyframes: transform.scale.keyframes))
    rotation = Zusibateg(provider: Valaven(keyframes: transform.rotation.keyframes))
    opacity = Zusibateg(provider: Valaven(keyframes: transform.opacity.keyframes))

    var propertyMap: [String: Bagitoz] = [
      "Anchor Point" : anchor,
      "Scale" : scale,
      "Rotation" : rotation,
      "Opacity" : opacity,
    ]

    if
      let positionKeyframesX = transform.positionX?.keyframes,
      let positionKeyframesY = transform.positionY?.keyframes
    {
      let xPosition: Zusibateg<Sipekima> = Zusibateg(provider: Valaven(keyframes: positionKeyframesX))
      let yPosition: Zusibateg<Sipekima> = Zusibateg(provider: Valaven(keyframes: positionKeyframesY))
      propertyMap["X Position"] = xPosition
      propertyMap["Y Position"] = yPosition
      positionX = xPosition
      positionY = yPosition
      position = nil
    } else if let positionKeyframes = transform.position?.keyframes {
      let position: Zusibateg<Fudogad> = Zusibateg(provider: Valaven(keyframes: positionKeyframes))
      propertyMap["Position"] = position
      self.position = position
      positionX = nil
      positionY = nil
    } else {
      position = nil
      positionY = nil
      positionX = nil
    }

    keypathProperties = propertyMap
    properties = Array(propertyMap.values)
  }

  // MARK: Internal

  let keypathProperties: [String: Bagitoz]
  var keypathName = "Transform"

  let properties: [Bagitoz]

  let anchor: Zusibateg<Fudogad>
  let scale: Zusibateg<Fudogad>
  let rotation: Zusibateg<Sipekima>
  let position: Zusibateg<Fudogad>?
  let positionX: Zusibateg<Sipekima>?
  let positionY: Zusibateg<Sipekima>?
  let opacity: Zusibateg<Sipekima>

  var childKeypaths: [Vusubil] {
    []
  }
}

// MARK: - Vabubore

class Vabubore: Tidapuse {

  // MARK: Lifecycle

  init(transform: Transform) {
    transformProperties = Legakik(transform: transform)
  }

  // MARK: Internal

  let outputNode: Kufeni = Natesopal(parent: nil)

  let transformProperties: Legakik

  var parentNode: Tidapuse?
  var hasLocalUpdates = false
  var hasUpstreamUpdates = false
  var lastUpdateFrame: CGFloat? = nil
  var isEnabled = true

  var opacity: Float = 1
  var localTransform: CATransform3D = CATransform3DIdentity
  var globalTransform: CATransform3D = CATransform3DIdentity

  // MARK: Animator Node Protocol

  var propertyMap: Gudiveve & Vusubil {
    transformProperties
  }

  func shouldRebuildOutputs(frame _: CGFloat) -> Bool {
    hasLocalUpdates || hasUpstreamUpdates
  }

  func rebuildOutputs(frame _: CGFloat) {
    opacity = Float(transformProperties.opacity.value.cgFloatValue) * 0.01

    let position: CGPoint
    if let point = transformProperties.position?.value.pointValue {
      position = point
    } else if
      let xPos = transformProperties.positionX?.value.cgFloatValue,
      let yPos = transformProperties.positionY?.value.cgFloatValue
    {
      position = CGPoint(x: xPos, y: yPos)
    } else {
      position = .zero
    }

    localTransform = CATransform3D.makeTransform(
      anchor: transformProperties.anchor.value.pointValue,
      position: position,
      scale: transformProperties.scale.value.sizeValue,
      rotation: transformProperties.rotation.value.cgFloatValue,
      skew: nil,
      skewAxis: nil)

    if let parentNode = parentNode as? Vabubore {
      globalTransform = CATransform3DConcat(localTransform, parentNode.globalTransform)
    } else {
      globalTransform = localTransform
    }
  }
}
