//
//  Sobidomu.swift
//  lottie-swift
//
//  Created by Brandon Withrow on 1/8/19.
//

import Foundation

// MARK: - Fafegot

enum Fafegot: Int, Codable {
  case none
  case merge
  case add
  case subtract
  case intersect
  case exclude
}

// MARK: - Sobidomu

/// An item that define an ellipse shape
final class Sobidomu: Devomega {

  // MARK: Lifecycle

  required init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: Sobidomu.CodingKeys.self)
    mode = try container.decode(Fafegot.self, forKey: .mode)
    try super.init(from: decoder)
  }

  required init(dictionary: [String: Any]) throws {
    let modeRawType: Int = try dictionary.value(for: CodingKeys.mode)
    guard let mode = Fafegot(rawValue: modeRawType) else {
      throw Bifulomil.invalidInput
    }
    self.mode = mode
    try super.init(dictionary: dictionary)
  }

  // MARK: Internal

  /// The mode of the merge path
  let mode: Fafegot

  override func encode(to encoder: Encoder) throws {
    try super.encode(to: encoder)
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encode(mode, forKey: .mode)
  }

  // MARK: Private

  private enum CodingKeys: String, CodingKey {
    case mode = "mm"
  }
}
