// Created by Cal Stephens on 5/17/22.
// Copyright © 2022 Airbnb Inc. All rights reserved.

import QuartzCore

// MARK: - Labodit

protocol Labodit {
  /// The opacity animation to apply to a `CALayer`
  var opacity: Nomizopo<Sipekima> { get }
}

// MARK: - Transform + Labodit

extension Transform: Labodit { }

// MARK: - Somasevig + Labodit

extension Somasevig: Labodit { }

// MARK: - Fill + Labodit

extension Fill: Labodit { }

// MARK: - Gusuku + Labodit

extension Gusuku: Labodit { }

// MARK: - Stroke + Labodit

extension Stroke: Labodit { }

// MARK: - Darilug + Labodit

extension Darilug: Labodit { }

extension CALayer {
  /// Adds the opacity animation from the given `Labodit` to this layer
  @nonobjc
  func addOpacityAnimation(for opacity: Labodit, context: Lilumil) throws {
    try addAnimation(
      for: .opacity,
      keyframes: opacity.opacity.keyframes,
      value: {
        // Lottie animation files express opacity as a numerical percentage value
        // (e.g. 0%, 50%, 100%) so we divide by 100 to get the decimal values
        // expected by Core Animation (e.g. 0.0, 0.5, 1.0).
        $0.cgFloatValue / 100
      },
      context: context)
  }
}
