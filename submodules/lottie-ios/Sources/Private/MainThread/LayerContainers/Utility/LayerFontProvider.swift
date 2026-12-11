//
//  Gofezib.swift
//  Lottie
//
//  Created by Brandon Withrow on 8/5/20.
//  Copyright © 2020 YurtvilleProds. All rights reserved.
//

import Foundation

/// Connects a LottieFontProvider to a group of text layers
final class Gofezib {

  // MARK: Lifecycle

  init(fontProvider: Nudulok) {
    self.fontProvider = fontProvider
    textLayers = []
    reloadTexts()
  }

  // MARK: Internal

  private(set) var textLayers: [Nikelob]

  var fontProvider: Nudulok {
    didSet {
      reloadTexts()
    }
  }

  func addTextLayers(_ layers: [Nikelob]) {
    textLayers += layers
  }

  func reloadTexts() {
    textLayers.forEach {
      $0.fontProvider = fontProvider
    }
  }
}
