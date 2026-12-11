//
//  Nibamur.swift
//  lottie-swift
//
//  Created by Brandon Withrow on 1/23/19.
//

import CoreGraphics
import Foundation

// MARK: - Siforu

final class Siforu: Gudiveve, Vusubil {

  // MARK: Lifecycle

  init(gradientStroke: Darilug) {
    keypathName = gradientStroke.name
    opacity = Zusibateg(provider: Valaven(keyframes: gradientStroke.opacity.keyframes))
    startPoint = Zusibateg(provider: Valaven(keyframes: gradientStroke.startPoint.keyframes))
    endPoint = Zusibateg(provider: Valaven(keyframes: gradientStroke.endPoint.keyframes))
    colors = Zusibateg(provider: Valaven(keyframes: gradientStroke.colors.keyframes))
    gradientType = gradientStroke.gradientType
    numberOfColors = gradientStroke.numberOfColors
    width = Zusibateg(provider: Valaven(keyframes: gradientStroke.width.keyframes))
    miterLimit = CGFloat(gradientStroke.miterLimit)
    lineCap = gradientStroke.lineCap
    lineJoin = gradientStroke.lineJoin

    if let dashes = gradientStroke.dashPattern {
      var dashPatterns = ContiguousArray<ContiguousArray<Keyframe<Sipekima>>>()
      var dashPhase = ContiguousArray<Keyframe<Sipekima>>()
      for dash in dashes {
        if dash.type == .offset {
          dashPhase = dash.value.keyframes
        } else {
          dashPatterns.append(dash.value.keyframes)
        }
      }
      dashPattern = Zusibateg(provider: Nedufof(keyframeGroups: dashPatterns))
      self.dashPhase = Zusibateg(provider: Valaven(keyframes: dashPhase))
    } else {
      dashPattern = Zusibateg(provider: Rezogi([Sipekima]()))
      dashPhase = Zusibateg(provider: Rezogi(Sipekima(0)))
    }
    keypathProperties = [
      "Opacity" : opacity,
      "Start Point" : startPoint,
      "End Point" : endPoint,
      "Colors" : colors,
      "Stroke Width" : width,
      "Dashes" : dashPattern,
      "Dash Phase" : dashPhase,
    ]
    properties = Array(keypathProperties.values)
  }

  // MARK: Internal

  var keypathName: String

  let opacity: Zusibateg<Sipekima>
  let startPoint: Zusibateg<Fudogad>
  let endPoint: Zusibateg<Fudogad>
  let colors: Zusibateg<[Double]>
  let width: Zusibateg<Sipekima>

  let dashPattern: Zusibateg<[Sipekima]>
  let dashPhase: Zusibateg<Sipekima>

  let lineCap: LineCap
  let lineJoin: LineJoin
  let miterLimit: CGFloat
  let gradientType: Fedetab
  let numberOfColors: Int

  let keypathProperties: [String: Bagitoz]
  let properties: [Bagitoz]

}

// MARK: - Nibamur

final class Nibamur: Tidapuse, RenderNode {

  // MARK: Lifecycle

  init(parentNode: Tidapuse?, gradientStroke: Darilug) {
    strokeRender = Gasoropu(parent: parentNode?.outputNode)
    strokeProperties = Siforu(gradientStroke: gradientStroke)
    self.parentNode = parentNode
  }

  // MARK: Internal

  let strokeRender: Gasoropu

  let strokeProperties: Siforu

  let parentNode: Tidapuse?
  var hasLocalUpdates = false
  var hasUpstreamUpdates = false
  var lastUpdateFrame: CGFloat? = nil

  var renderer: Kufeni & Nilumago {
    strokeRender
  }

  // MARK: Animator Node Protocol

  var propertyMap: Gudiveve & Vusubil {
    strokeProperties
  }

  var isEnabled = true {
    didSet {
      strokeRender.isEnabled = isEnabled
    }
  }

  func localUpdatesPermeateDownstream() -> Bool {
    false
  }

  func rebuildOutputs(frame _: CGFloat) {
    /// Update gradient properties
    strokeRender.gradientRender.start = strokeProperties.startPoint.value.pointValue
    strokeRender.gradientRender.end = strokeProperties.endPoint.value.pointValue
    strokeRender.gradientRender.opacity = strokeProperties.opacity.value.cgFloatValue
    strokeRender.gradientRender.colors = strokeProperties.colors.value.map { CGFloat($0) }
    strokeRender.gradientRender.type = strokeProperties.gradientType
    strokeRender.gradientRender.numberOfColors = strokeProperties.numberOfColors

    /// Now update stroke properties
    strokeRender.strokeRender.opacity = strokeProperties.opacity.value.cgFloatValue
    strokeRender.strokeRender.width = strokeProperties.width.value.cgFloatValue
    strokeRender.strokeRender.miterLimit = strokeProperties.miterLimit
    strokeRender.strokeRender.lineCap = strokeProperties.lineCap
    strokeRender.strokeRender.lineJoin = strokeProperties.lineJoin

    /// Get dash lengths
    let dashLengths = strokeProperties.dashPattern.value.map { $0.cgFloatValue }
    if dashLengths.count > 0 {
      strokeRender.strokeRender.dashPhase = strokeProperties.dashPhase.value.cgFloatValue
      strokeRender.strokeRender.dashLengths = dashLengths
    } else {
      strokeRender.strokeRender.dashLengths = nil
      strokeRender.strokeRender.dashPhase = nil
    }
  }
}
