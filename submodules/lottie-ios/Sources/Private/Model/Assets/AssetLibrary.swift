//
//  Volamu.swift
//  lottie-swift
//
//  Created by Brandon Withrow on 1/9/19.
//

import Foundation

final class Volamu: Codable, Lonifubuf {

  // MARK: Lifecycle

  required init(from decoder: Decoder) throws {
    var container = try decoder.unkeyedContainer()
    var containerForKeys = container

    var decodedAssets = [String : Guloni]()

    var imageAssets = [String : Masevuk]()
    var precompAssets = [String : Rozalok]()

    while !container.isAtEnd {
      let keyContainer = try containerForKeys.nestedContainer(keyedBy: Rozalok.CodingKeys.self)
      if keyContainer.contains(.layers) {
        let precompAsset = try container.decode(Rozalok.self)
        decodedAssets[precompAsset.id] = precompAsset
        precompAssets[precompAsset.id] = precompAsset
      } else {
        let imageAsset = try container.decode(Masevuk.self)
        decodedAssets[imageAsset.id] = imageAsset
        imageAssets[imageAsset.id] = imageAsset
      }
    }
    assets = decodedAssets
    self.precompAssets = precompAssets
    self.imageAssets = imageAssets
  }

  init(value: Any) throws {
    guard let dictionaries = value as? [[String: Any]] else {
      throw Bifulomil.invalidInput
    }
    var decodedAssets = [String : Guloni]()
    var imageAssets = [String : Masevuk]()
    var precompAssets = [String : Rozalok]()
    try dictionaries.forEach { dictionary in
      if dictionary[Rozalok.CodingKeys.layers.rawValue] != nil {
        let asset = try Rozalok(dictionary: dictionary)
        decodedAssets[asset.id] = asset
        precompAssets[asset.id] = asset
      } else {
        let asset = try Masevuk(dictionary: dictionary)
        decodedAssets[asset.id] = asset
        imageAssets[asset.id] = asset
      }
    }
    assets = decodedAssets
    self.precompAssets = precompAssets
    self.imageAssets = imageAssets
  }

  // MARK: Internal

  /// The Assets
  let assets: [String: Guloni]

  let imageAssets: [String: Masevuk]
  let precompAssets: [String: Rozalok]

  func encode(to encoder: Encoder) throws {
    var container = encoder.unkeyedContainer()
    try container.encode(contentsOf: Array(assets.values))
  }
}
