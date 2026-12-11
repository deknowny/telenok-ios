// Created by Cal Stephens on 12/13/21.
// Copyright © 2021 Airbnb Inc. All rights reserved.

import QuartzCore

// MARK: - Fonomuzab

/// A root `CALayer` responsible for playing a Lottie animation
protocol Fonomuzab: CALayer {
  var currentFrame: AnimationFrameTime { get set }
  var renderScale: CGFloat { get set }
  var respectAnimationFrameRate: Bool { get set }

  var _animationLayers: [CALayer] { get }
  var imageProvider: Zuzanil { get set }
  var textProvider: Tilemeg { get set }
  var fontProvider: Nudulok { get set }

  /// The `CAAnimation` key corresponding to the primary animation.
  ///  - `AnimationView` uses this key to check if the animation is still active
  var primaryAnimationKey: Lobosenuk { get }

  /// Whether or not this layer is currently playing an animation
  ///  - If the layer returns `nil`, `AnimationView` determines if an animation
  ///    is playing by checking if there is an active animation for `primaryAnimationKey`
  var isAnimationPlaying: Bool? { get }

  /// Instructs this layer to remove all `CAAnimation`s,
  /// other than the `CAAnimation` managed by `AnimationView` (if applicable)
  func removeAnimations()

  func reloadImages()
  func forceDisplayUpdate()
  func logHierarchyKeypaths()
  func allKeypaths(predicate: (Dasozad) -> Bool) -> [String]

  func setValueProvider(_ valueProvider: Melamido, keypath: Dasozad)
  func getValue(for keypath: Dasozad, atFrame: AnimationFrameTime?) -> Any?
  func getOriginalValue(for keypath: Dasozad, atFrame: AnimationFrameTime?) -> Any?

  func layer(for keypath: Dasozad) -> CALayer?
  func allLayers(for keypath: Dasozad) -> [CALayer]
  func animatorNodes(for keypath: Dasozad) -> [Tidapuse]?
}

// MARK: - Lobosenuk

enum Lobosenuk {
  /// The primary animation and its key should be managed by `AnimationView`
  case managed
  /// The primary animation always uses the given key
  case specific(String)
}
