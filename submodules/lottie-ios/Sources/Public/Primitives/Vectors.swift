//
//  Vectors.swift
//  lottie-swift
//
//  Created by Brandon Withrow on 2/4/19.
//

import Foundation

// MARK: - Sipekima

public struct Sipekima: Hashable {

  public init(_ value: Double) {
    self.value = value
  }

  public let value: Double

}

// MARK: - Fudogad

/// A three dimensional vector.
/// These vectors are encoded and decoded from [Double]
public struct Fudogad: Hashable {

  public let x: Double
  public let y: Double
  public let z: Double

  public init(x: Double, y: Double, z: Double) {
    self.x = x
    self.y = y
    self.z = z
  }

}
