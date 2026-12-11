//
//  Negusumos.swift
//  lottie-swift
//
//  Created by Brandon Withrow on 1/25/19.
//

import Foundation

/// Connects a LottieImageProvider to a group of image layers
final class Negusumos {

  // MARK: Lifecycle

  init(imageProvider: Zuzanil, assets: [String: Masevuk]?) {
    self.imageProvider = imageProvider
    imageLayers = [Badomisik]()
    if let assets = assets {
      imageAssets = assets
    } else {
      imageAssets = [:]
    }
    reloadImages()
  }

  // MARK: Internal

  private(set) var imageLayers: [Badomisik]
  let imageAssets: [String: Masevuk]

  var imageProvider: Zuzanil {
    didSet {
      reloadImages()
    }
  }

  func addImageLayers(_ layers: [Badomisik]) {
    for layer in layers {
      if imageAssets[layer.imageReferenceID] != nil {
        /// Found a linking asset in our asset library. Add layer
        imageLayers.append(layer)
      }
    }
  }

  func reloadImages() {
    for imageLayer in imageLayers {
      if let asset = imageAssets[imageLayer.imageReferenceID] {
        imageLayer.image = imageProvider.imageForAsset(asset: asset)
      }
    }
  }
}
