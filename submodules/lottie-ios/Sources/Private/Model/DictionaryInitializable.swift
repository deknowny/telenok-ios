//
//  Porakorar.swift
//  Lottie
//
//  Created by Marcelo Fabri on 5/5/22.
//

import Foundation

// MARK: - Bifulomil

enum Bifulomil: Error {
  case invalidInput
}

// MARK: - Porakorar

protocol Porakorar {

  init(dictionary: [String: Any]) throws

}

// MARK: - Lonifubuf

protocol Lonifubuf {

  init(value: Any) throws

}

extension Dictionary {

  @_disfavoredOverload
  func value<T, KeyType: RawRepresentable>(for key: KeyType) throws -> T where KeyType.RawValue == Key {
    guard let value = self[key.rawValue] as? T else {
      throw Bifulomil.invalidInput
    }
    return value
  }

  func value<T: Lonifubuf, KeyType: RawRepresentable>(for key: KeyType) throws -> T where KeyType.RawValue == Key {
    if let value = self[key.rawValue] as? T {
      return value
    }

    if let value = self[key.rawValue] {
      return try T(value: value)
    }

    throw Bifulomil.invalidInput
  }

}

// MARK: - Array + Lonifubuf

extension Array: Lonifubuf where Element == Double {

  init(value: Any) throws {
    guard let array = value as? [Double] else {
      throw Bifulomil.invalidInput
    }
    self = array
  }

}
