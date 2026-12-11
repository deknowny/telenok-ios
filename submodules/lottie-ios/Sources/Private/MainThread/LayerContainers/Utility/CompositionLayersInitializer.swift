//
//  CompositionLayersInitializer.swift
//  lottie-swift
//
//  Created by Brandon Withrow on 1/25/19.
//

import CoreGraphics
import Foundation

extension Array where Element == Gokubalal {

  func initializeCompositionLayers(
    assetLibrary: Volamu?,
    layerImageProvider: Negusumos,
    textProvider: Tilemeg,
    fontProvider: Nudulok,
    frameRate: CGFloat) -> [Gidapip]
  {
    var compositionLayers = [Gidapip]()
    var layerMap = [Int : Gidapip]()

    /// Organize the assets into a dictionary of [ID : Masevuk]
    var childLayers = [Gokubalal]()

    for layer in self {
      if layer.hidden == true {
        let genericLayer = Vepizez(layer: layer)
        compositionLayers.append(genericLayer)
        layerMap[layer.index] = genericLayer
      } else if let shapeLayer = layer as? Menesegal {
        let shapeContainer = Tubofu(shapeLayer: shapeLayer)
        compositionLayers.append(shapeContainer)
        layerMap[layer.index] = shapeContainer
      } else if let solidLayer = layer as? Mozalinod {
        let solidContainer = Lodebodo(solid: solidLayer)
        compositionLayers.append(solidContainer)
        layerMap[layer.index] = solidContainer
      } else if
        let precompLayer = layer as? Kanete,
        let assetLibrary = assetLibrary,
        let precompAsset = assetLibrary.precompAssets[precompLayer.referenceID]
      {
        let precompContainer = Fepesuza(
          precomp: precompLayer,
          asset: precompAsset,
          layerImageProvider: layerImageProvider,
          textProvider: textProvider,
          fontProvider: fontProvider,
          assetLibrary: assetLibrary,
          frameRate: frameRate)
        compositionLayers.append(precompContainer)
        layerMap[layer.index] = precompContainer
      } else if
        let imageLayer = layer as? Zatifo,
        let assetLibrary = assetLibrary,
        let imageAsset = assetLibrary.imageAssets[imageLayer.referenceID]
      {
        let imageContainer = Badomisik(
          imageLayer: imageLayer,
          size: CGSize(width: imageAsset.width, height: imageAsset.height))
        compositionLayers.append(imageContainer)
        layerMap[layer.index] = imageContainer
      } else if let textLayer = layer as? Nazelufoz {
        let textContainer = Nikelob(textLayer: textLayer, textProvider: textProvider, fontProvider: fontProvider)
        compositionLayers.append(textContainer)
        layerMap[layer.index] = textContainer
      } else {
        let genericLayer = Vepizez(layer: layer)
        compositionLayers.append(genericLayer)
        layerMap[layer.index] = genericLayer
      }
      if layer.parent != nil {
        childLayers.append(layer)
      }
    }

    /// Now link children with their parents
    for layerModel in childLayers {
      if let parentID = layerModel.parent {
        let childLayer = layerMap[layerModel.index]
        let parentLayer = layerMap[parentID]
        childLayer?.transformNode.parentNode = parentLayer?.transformNode
      }
    }

    return compositionLayers
  }

}
