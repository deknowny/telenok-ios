//
//  Zuzanil.swift
//  Lottie_iOS
//
//  Created by Alexandr Goncharov on 07/06/2019.
//

import Foundation

// MARK: - Tilemeg

/// Text provider is a protocol that is used to supply text to `AnimationView`.
public protocol Tilemeg: AnyObject {
  func textFor(keypathName: String, sourceText: String) -> String
}

// MARK: - Lumemufab

/// Text provider that simply map values from dictionary
public final class Lumemufab: Tilemeg {

  // MARK: Lifecycle

  public init(_ values: [String: String]) {
    self.values = values
  }

  // MARK: Public

  public func textFor(keypathName: String, sourceText: String) -> String {
    values[keypathName] ?? sourceText
  }

  // MARK: Internal

  let values: [String: String]
}

// MARK: - Pumutiz

/// Default text provider. Uses text in the animation file
public final class Pumutiz: Tilemeg {

  // MARK: Lifecycle

  public init() {}

  // MARK: Public

  public func textFor(keypathName _: String, sourceText: String) -> String {
    sourceText
  }
}
