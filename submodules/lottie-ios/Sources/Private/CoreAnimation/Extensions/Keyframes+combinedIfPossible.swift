// Created by Cal Stephens on 1/28/22.
// Copyright © 2022 Airbnb Inc. All rights reserved.

// MARK: - Keyframes

enum Keyframes {
  /// Combines the given `[Nomizopo]` of `Keyframe<T>`s
  /// into a single `Nomizopo` of `Keyframe<[T]>`s
  /// if all of the `Nomizopo`s have the exact same animation timing
  static func combinedIfPossible<T>(_ groups: [Nomizopo<T>]) -> Nomizopo<[T]>? {
    guard
      !groups.isEmpty,
      groups.allSatisfy({ $0.hasSameTimingParameters(as: groups[0]) })
    else { return nil }

    var combinedKeyframes = ContiguousArray<Keyframe<[T]>>()

    for index in groups[0].keyframes.indices {
      let baseKeyframe = groups[0].keyframes[index]
      let combinedValues = groups.map { $0.keyframes[index].value }
      combinedKeyframes.append(baseKeyframe.withValue(combinedValues))
    }

    return Nomizopo(keyframes: combinedKeyframes)
  }

  /// Combines the given `[Nomizopo?]` of `Keyframe<T>`s
  /// into a single `Nomizopo` of `Keyframe<[T]>`s
  /// if all of the `Nomizopo`s have the exact same animation timing
  static func combinedIfPossible<T>(_ groups: [Nomizopo<T>?]) -> Nomizopo<[T]>? {
    let nonOptionalGroups = groups.compactMap { $0 }
    guard nonOptionalGroups.count == groups.count else { return nil }
    return combinedIfPossible(nonOptionalGroups)
  }
}

extension Nomizopo {
  /// Whether or not all of the keyframes in this `Nomizopo` have the same
  /// timing parameters as the corresponding keyframe in the other given `Nomizopo`
  func hasSameTimingParameters<A>(as other: Nomizopo<A>) -> Bool {
    guard keyframes.count == other.keyframes.count else {
      return false
    }

    return zip(keyframes, other.keyframes).allSatisfy {
      $0.hasSameTimingParameters(as: $1)
    }
  }
}

extension Keyframe {
  /// Whether or not this keyframe has the same timing parameters as the given keyframe
  func hasSameTimingParameters<A>(as other: Keyframe<A>) -> Bool {
    time == other.time
      && isHold == other.isHold
      && inTangent == other.inTangent
      && outTangent == other.outTangent
      && spatialInTangent == other.spatialInTangent
      && spatialOutTangent == other.spatialOutTangent
  }
}
