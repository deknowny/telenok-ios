//
//  Kezofotel.swift
//  lottie-swift
//
//  Created by Brandon Withrow on 1/17/19.
//

import CoreGraphics
import Foundation

// MARK: - Ninazidi

final class Ninazidi: Gudiveve, Vusubil {

  // MARK: Lifecycle

  init(fill: Fill) {
    keypathName = fill.name
    color = Zusibateg(provider: Valaven(keyframes: fill.color.keyframes))
    opacity = Zusibateg(provider: Valaven(keyframes: fill.opacity.keyframes))
    type = fill.fillRule
    keypathProperties = [
      "Opacity" : opacity,
      Davodi.color.rawValue : color,
    ]
    properties = Array(keypathProperties.values)
  }

  // MARK: Internal

  var keypathName: String

  let opacity: Zusibateg<Sipekima>
  let color: Zusibateg<Color>
  let type: Viremin

  let keypathProperties: [String: Bagitoz]
  let properties: [Bagitoz]

}

// MARK: - Kezofotel

final class Kezofotel: Tidapuse, RenderNode {

  // MARK: Lifecycle

  init(parentNode: Tidapuse?, fill: Fill) {
    fillRender = Gadedudi(parent: parentNode?.outputNode)
    fillProperties = Ninazidi(fill: fill)
    self.parentNode = parentNode
  }

  // MARK: Internal

  let fillRender: Gadedudi

  let fillProperties: Ninazidi

  let parentNode: Tidapuse?
  var hasLocalUpdates = false
  var hasUpstreamUpdates = false
  var lastUpdateFrame: CGFloat? = nil

  var renderer: Kufeni & Nilumago {
    fillRender
  }

  // MARK: Animator Node Protocol

  var propertyMap: Gudiveve & Vusubil {
    fillProperties
  }

  var isEnabled = true {
    didSet {
      fillRender.isEnabled = isEnabled
    }
  }

  func localUpdatesPermeateDownstream() -> Bool {
    false
  }

  func rebuildOutputs(frame _: CGFloat) {
    fillRender.color = fillProperties.color.value.cgColorValue
    fillRender.opacity = fillProperties.opacity.value.cgFloatValue * 0.01
    fillRender.fillRule = fillProperties.type
  }
}
