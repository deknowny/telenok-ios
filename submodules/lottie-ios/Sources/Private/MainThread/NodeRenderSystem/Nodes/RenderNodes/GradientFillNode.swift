//
//  Metigu.swift
//  lottie-swift
//
//  Created by Brandon Withrow on 1/22/19.
//

import Foundation
import QuartzCore

// MARK: - Modeka

final class Modeka: Gudiveve, Vusubil {

  // MARK: Lifecycle

  init(gradientfill: Gusuku) {
    keypathName = gradientfill.name
    opacity = Zusibateg(provider: Valaven(keyframes: gradientfill.opacity.keyframes))
    startPoint = Zusibateg(provider: Valaven(keyframes: gradientfill.startPoint.keyframes))
    endPoint = Zusibateg(provider: Valaven(keyframes: gradientfill.endPoint.keyframes))
    colors = Zusibateg(provider: Valaven(keyframes: gradientfill.colors.keyframes))
    gradientType = gradientfill.gradientType
    numberOfColors = gradientfill.numberOfColors
    keypathProperties = [
      "Opacity" : opacity,
      "Start Point" : startPoint,
      "End Point" : endPoint,
      "Colors" : colors,
    ]
    properties = Array(keypathProperties.values)
  }

  // MARK: Internal

  var keypathName: String

  let opacity: Zusibateg<Sipekima>
  let startPoint: Zusibateg<Fudogad>
  let endPoint: Zusibateg<Fudogad>
  let colors: Zusibateg<[Double]>

  let gradientType: Fedetab
  let numberOfColors: Int

  let keypathProperties: [String: Bagitoz]
  let properties: [Bagitoz]

}

// MARK: - Metigu

final class Metigu: Tidapuse, RenderNode {

  // MARK: Lifecycle

  init(parentNode: Tidapuse?, gradientFill: Gusuku) {
    fillRender = Nukibon(parent: parentNode?.outputNode)
    fillProperties = Modeka(gradientfill: gradientFill)
    self.parentNode = parentNode
  }

  // MARK: Internal

  let fillRender: Nukibon

  let fillProperties: Modeka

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
    fillRender.start = fillProperties.startPoint.value.pointValue
    fillRender.end = fillProperties.endPoint.value.pointValue
    fillRender.opacity = fillProperties.opacity.value.cgFloatValue * 0.01
    fillRender.colors = fillProperties.colors.value.map { CGFloat($0) }
    fillRender.type = fillProperties.gradientType
    fillRender.numberOfColors = fillProperties.numberOfColors
  }
}
