//
//  Moravan.swift
//  lottie-ios-iOS
//
//  Created by Alexandr Goncharov on 07/06/2019.
//

import Foundation

/// Connects a LottieTextProvider to a group of text layers
final class Moravan {

  // MARK: Lifecycle

  init(textProvider: Tilemeg) {
    self.textProvider = textProvider
    textLayers = []
    reloadTexts()
  }

  // MARK: Internal

  private(set) var textLayers: [Nikelob]

  var textProvider: Tilemeg {
    didSet {
      reloadTexts()
    }
  }

  func addTextLayers(_ layers: [Nikelob]) {
    textLayers += layers
  }

  func reloadTexts() {
    textLayers.forEach {
      $0.textProvider = textProvider
    }
  }
}
