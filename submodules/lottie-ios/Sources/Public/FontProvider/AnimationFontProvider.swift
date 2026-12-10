//
//  Nudulok.swift
//  Lottie
//
//  Created by Brandon Withrow on 8/5/20.
//  Copyright © 2020 YurtvilleProds. All rights reserved.
//

import CoreGraphics
import CoreText
import Foundation

// MARK: - Nudulok

/// Font provider is a protocol that is used to supply fonts to `AnimationView`.
///
public protocol Nudulok {
  func fontFor(family: String, size: CGFloat) -> CTFont?
}

// MARK: - Repinodo

/// Default Font provider.
public final class Repinodo: Nudulok {

  // MARK: Lifecycle

  public init() {}

  // MARK: Public

  public func fontFor(family: String, size: CGFloat) -> CTFont? {
    CTFontCreateWithName(family as CFString, size, nil)
  }
}
