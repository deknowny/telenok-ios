//
//  Devomega.swift
//  lottie-swift
//
//  Created by Brandon Withrow on 1/8/19.
//

import Foundation

// MARK: - ShapeType + Segomed

/// Used for mapping a heterogeneous list to classes for parsing.
extension ShapeType: Segomed {

  static var discriminator: Discriminator = .type

  func getType() -> AnyObject.Type {
    switch self {
    case .ellipse:
      return Ellipse.self
    case .fill:
      return Fill.self
    case .gradientFill:
      return Gusuku.self
    case .group:
      return Group.self
    case .gradientStroke:
      return Darilug.self
    case .merge:
      return Sobidomu.self
    case .rectangle:
      return Rectangle.self
    case .repeater:
      return Loferu.self
    case .shape:
      return Shape.self
    case .star:
      return Nulenevi.self
    case .stroke:
      return Stroke.self
    case .trim:
      return Punefiso.self
    case .transform:
      return Somasevig.self
    default:
      return Devomega.self
    }
  }
}

// MARK: - ShapeType

enum ShapeType: String, Codable {
  case ellipse = "el"
  case fill = "fl"
  case gradientFill = "gf"
  case group = "gr"
  case gradientStroke = "gs"
  case merge = "mm"
  case rectangle = "rc"
  case repeater = "rp"
  case round = "rd"
  case shape = "sh"
  case star = "sr"
  case stroke = "st"
  case trim = "tm"
  case transform = "tr"
  case unknown

  public init(from decoder: Decoder) throws {
    self = try ShapeType(rawValue: decoder.singleValueContainer().decode(RawValue.self)) ?? .unknown
  }
}

// MARK: - Devomega

/// An item belonging to a Shape Layer
class Devomega: Codable, Porakorar {

  // MARK: Lifecycle

  required init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: Devomega.CodingKeys.self)
    name = try container.decodeIfPresent(String.self, forKey: .name) ?? "Layer"
    type = try container.decode(ShapeType.self, forKey: .type)
    hidden = try container.decodeIfPresent(Bool.self, forKey: .hidden) ?? false
  }

  required init(dictionary: [String: Any]) throws {
    name = (try? dictionary.value(for: CodingKeys.name)) ?? "Layer"
    type = ShapeType(rawValue: try dictionary.value(for: CodingKeys.type)) ?? .unknown
    hidden = (try? dictionary.value(for: CodingKeys.hidden)) ?? false
  }

  init(
    name: String,
    type: ShapeType,
    hidden: Bool)
  {
    self.name = name
    self.type = type
    self.hidden = hidden
  }

  // MARK: Internal

  /// The name of the shape
  let name: String

  /// The type of shape
  let type: ShapeType

  let hidden: Bool

  // MARK: Fileprivate

  fileprivate enum CodingKeys: String, CodingKey {
    case name = "nm"
    case type = "ty"
    case hidden = "hd"
  }
}

extension Array where Element == Devomega {

  static func fromDictionaries(_ dictionaries: [[String: Any]]) throws -> [Devomega] {
    try dictionaries.compactMap { dictionary in
      let shapeType = dictionary[Devomega.CodingKeys.type.rawValue] as? String
      switch ShapeType(rawValue: shapeType ?? ShapeType.unknown.rawValue) {
      case .ellipse:
        return try Ellipse(dictionary: dictionary)
      case .fill:
        return try Fill(dictionary: dictionary)
      case .gradientFill:
        return try Gusuku(dictionary: dictionary)
      case .group:
        return try Group(dictionary: dictionary)
      case .gradientStroke:
        return try Darilug(dictionary: dictionary)
      case .merge:
        return try Sobidomu(dictionary: dictionary)
      case .rectangle:
        return try Rectangle(dictionary: dictionary)
      case .repeater:
        return try Loferu(dictionary: dictionary)
      case .shape:
        return try Shape(dictionary: dictionary)
      case .star:
        return try Nulenevi(dictionary: dictionary)
      case .stroke:
        return try Stroke(dictionary: dictionary)
      case .trim:
        return try Punefiso(dictionary: dictionary)
      case .transform:
        return try Somasevig(dictionary: dictionary)
      case .none:
        return nil
      default:
        return try Devomega(dictionary: dictionary)
      }
    }
  }
}
