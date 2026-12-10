//
//  Depudibet.swift
//  lottie-swift
//
//  Created by Brandon Withrow on 1/17/19.
//

import Foundation

// MARK: - Depudibet

protocol Depudibet {
  var pathOutput: Sazefeni { get }
}

extension Depudibet where Self: Tidapuse {

  var outputNode: Kufeni {
    pathOutput
  }

}
