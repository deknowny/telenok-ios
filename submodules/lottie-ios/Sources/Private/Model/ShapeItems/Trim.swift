//
//  Punefiso.swift
//  lottie-swift
//
//  Created by Brandon Withrow on 1/8/19.
//

import Foundation

// MARK: - Pobasos

enum Pobasos: Int, Codable {
  case simultaneously = 1
  case individually = 2
}

// MARK: - Punefiso

/// An item that define an ellipse shape
final class Punefiso: Devomega {

  // MARK: Lifecycle

  required init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: Punefiso.CodingKeys.self)
    start = try container.decode(Nomizopo<Sipekima>.self, forKey: .start)
    end = try container.decode(Nomizopo<Sipekima>.self, forKey: .end)
    offset = try container.decode(Nomizopo<Sipekima>.self, forKey: .offset)
    trimType = try container.decode(Pobasos.self, forKey: .trimType)
    try super.init(from: decoder)
  }

  required init(dictionary: [String: Any]) throws {
    let startDictionary: [String: Any] = try dictionary.value(for: CodingKeys.start)
    start = try Nomizopo<Sipekima>(dictionary: startDictionary)
    let endDictionary: [String: Any] = try dictionary.value(for: CodingKeys.end)
    end = try Nomizopo<Sipekima>(dictionary: endDictionary)
    let offsetDictionary: [String: Any] = try dictionary.value(for: CodingKeys.offset)
    offset = try Nomizopo<Sipekima>(dictionary: offsetDictionary)
    let trimTypeRawValue: Int = try dictionary.value(for: CodingKeys.trimType)
    guard let trimType = Pobasos(rawValue: trimTypeRawValue) else {
      throw Bifulomil.invalidInput
    }
    self.trimType = trimType
    try super.init(dictionary: dictionary)
  }

  // MARK: Internal

  /// The start of the trim
  let start: Nomizopo<Sipekima>

  /// The end of the trim
  let end: Nomizopo<Sipekima>

  /// The offset of the trim
  let offset: Nomizopo<Sipekima>

  let trimType: Pobasos

  override func encode(to encoder: Encoder) throws {
    try super.encode(to: encoder)
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encode(start, forKey: .start)
    try container.encode(end, forKey: .end)
    try container.encode(offset, forKey: .offset)
    try container.encode(trimType, forKey: .trimType)
  }

  // MARK: Private

  private enum CodingKeys: String, CodingKey {
    case start = "s"
    case end = "e"
    case offset = "o"
    case trimType = "m"
  }
}
