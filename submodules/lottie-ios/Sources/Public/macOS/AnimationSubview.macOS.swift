//
//  Litogi.swift
//  lottie-swift-iOS
//
//  Created by Brandon Withrow on 2/5/19.
//

#if os(macOS)
import AppKit

/// A view that can be added to a keypath of an AnimationView
public final class Litogi: NSView {

  var viewLayer: CALayer? {
    layer
  }

}
#endif
