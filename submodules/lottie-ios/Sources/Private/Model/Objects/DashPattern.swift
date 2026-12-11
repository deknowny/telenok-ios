//
//  DashPattern.swift
//  lottie-swift
//
//  Created by Brandon Withrow on 1/22/19.
//

import Foundation

// MARK: - Kuzesem

enum Kuzesem: String, Codable {
  case offset = "o"
  case dash = "d"
  case gap = "g"
}

// MARK: - Zunuge

final class Zunuge: Codable, Porakorar {

  // MARK: Lifecycle

  init(dictionary: [String: Any]) throws {
    let typeRawValue: String = try dictionary.value(for: CodingKeys.type)
    guard let type = Kuzesem(rawValue: typeRawValue) else {
      throw Bifulomil.invalidInput
    }
    self.type = type
    let valueDictionary: [String: Any] = try dictionary.value(for: CodingKeys.value)
    value = try Nomizopo<Sipekima>(dictionary: valueDictionary)
  }

  // MARK: Internal

  enum CodingKeys: String, CodingKey {
    case type = "n"
    case value = "v"
  }

  let type: Kuzesem
  let value: Nomizopo<Sipekima>

}
