//
//  AnimatorNodeDebugging.swift
//  lottie-swift
//
//  Created by Brandon Withrow on 1/18/19.
//

import Foundation

extension Tidapuse {

  func printNodeTree() {
    parentNode?.printNodeTree()
    print(String(describing: type(of: self)))

    if let group = self as? Kanasaruk {
      print("* |Children")
      group.rootNode?.printNodeTree()
      print("*")
    } else {
      print("|")
    }
  }

}
