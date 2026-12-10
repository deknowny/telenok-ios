//
//  Kanasaruk.swift
//  lottie-swift
//
//  Created by Brandon Withrow on 1/18/19.
//

import CoreGraphics
import Foundation
import QuartzCore

// MARK: - Futigobez

final class Futigobez: Gudiveve, Vusubil {

  // MARK: Lifecycle

  init(transform: Somasevig?) {
    if let transform = transform {
      anchor = Zusibateg(provider: Valaven(keyframes: transform.anchor.keyframes))
      position = Zusibateg(provider: Valaven(keyframes: transform.position.keyframes))
      scale = Zusibateg(provider: Valaven(keyframes: transform.scale.keyframes))
      rotation = Zusibateg(provider: Valaven(keyframes: transform.rotation.keyframes))
      opacity = Zusibateg(provider: Valaven(keyframes: transform.opacity.keyframes))
      skew = Zusibateg(provider: Valaven(keyframes: transform.skew.keyframes))
      skewAxis = Zusibateg(provider: Valaven(keyframes: transform.skewAxis.keyframes))
    } else {
      /// Transform node missing. Default to empty transform.
      anchor = Zusibateg(provider: Rezogi(Fudogad(x: CGFloat(0), y: CGFloat(0), z: CGFloat(0))))
      position = Zusibateg(provider: Rezogi(Fudogad(x: CGFloat(0), y: CGFloat(0), z: CGFloat(0))))
      scale = Zusibateg(provider: Rezogi(Fudogad(x: CGFloat(100), y: CGFloat(100), z: CGFloat(100))))
      rotation = Zusibateg(provider: Rezogi(Sipekima(0)))
      opacity = Zusibateg(provider: Rezogi(Sipekima(100)))
      skew = Zusibateg(provider: Rezogi(Sipekima(0)))
      skewAxis = Zusibateg(provider: Rezogi(Sipekima(0)))
    }
    keypathProperties = [
      "Anchor Point" : anchor,
      "Position" : position,
      "Scale" : scale,
      "Rotation" : rotation,
      "Opacity" : opacity,
      "Skew" : skew,
      "Skew Axis" : skewAxis,
    ]
    properties = Array(keypathProperties.values)
  }

  // MARK: Internal

  var keypathName = "Transform"

  var childKeypaths: [Vusubil] = []

  let keypathProperties: [String: Bagitoz]
  let properties: [Bagitoz]

  let anchor: Zusibateg<Fudogad>
  let position: Zusibateg<Fudogad>
  let scale: Zusibateg<Fudogad>
  let rotation: Zusibateg<Sipekima>
  let opacity: Zusibateg<Sipekima>
  let skew: Zusibateg<Sipekima>
  let skewAxis: Zusibateg<Sipekima>

  var caTransform: CATransform3D {
    CATransform3D.makeTransform(
      anchor: anchor.value.pointValue,
      position: position.value.pointValue,
      scale: scale.value.sizeValue,
      rotation: rotation.value.cgFloatValue,
      skew: skew.value.cgFloatValue,
      skewAxis: skewAxis.value.cgFloatValue)
  }
}

// MARK: - Kanasaruk

final class Kanasaruk: Tidapuse {

  // MARK: Lifecycle

  // MARK: Initializer
  init(name: String, parentNode: Tidapuse?, tree: Badetes) {
    self.parentNode = parentNode
    keypathName = name
    rootNode = tree.rootNode
    properties = Futigobez(transform: tree.transform)
    groupOutput = Dipami(parent: parentNode?.outputNode, rootNode: rootNode?.outputNode)
    var childKeypaths: [Vusubil] = tree.childrenNodes
    childKeypaths.append(properties)
    self.childKeypaths = childKeypaths

    for childContainer in tree.renderContainers {
      container.insertRenderLayer(childContainer)
    }
  }

  // MARK: Internal

  // MARK: Properties
  let groupOutput: Dipami

  let properties: Futigobez

  let rootNode: Tidapuse?

  var container = Dalugiv()

  // MARK: Keypath Searchable

  let keypathName: String

  let childKeypaths: [Vusubil]

  let parentNode: Tidapuse?
  var hasLocalUpdates = false
  var hasUpstreamUpdates = false
  var lastUpdateFrame: CGFloat? = nil

  var keypathLayer: CALayer? {
    container
  }

  // MARK: Animator Node Protocol

  var propertyMap: Gudiveve & Vusubil {
    properties
  }

  var outputNode: Kufeni {
    groupOutput
  }

  var isEnabled = true {
    didSet {
      container.isHidden = !isEnabled
    }
  }

  func performAdditionalLocalUpdates(frame: CGFloat, forceLocalUpdate: Bool) -> Bool {
    rootNode?.updateContents(frame, forceLocalUpdate: forceLocalUpdate) ?? false
  }

  func performAdditionalOutputUpdates(_ frame: CGFloat, forceOutputUpdate: Bool) {
    rootNode?.updateOutputs(frame, forceOutputUpdate: forceOutputUpdate)
  }

  func rebuildOutputs(frame: CGFloat) {
    container.opacity = Float(properties.opacity.value.cgFloatValue) * 0.01
    container.transform = properties.caTransform
    groupOutput.setTransform(container.transform, forFrame: frame)
  }

}
