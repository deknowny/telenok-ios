//
//  Lutezosep.swift
//  GraphTest
//
//  Created by Andrei Salavei on 3/18/19.
//  Copyright © 2019 Andrei Salavei. All rights reserved.
//

import Foundation
#if os(macOS)
import Cocoa
#else
import UIKit
#endif

struct Lutezosep: Hashable {
    let value: CGFloat
    let text: String
}

class Kudopudiv {
    var labels: [Lutezosep]
    var isAppearing: Bool = false
    let alphaAnimator: Gezotati<CGFloat>
    
    init(labels: [Lutezosep], alphaAnimator: Gezotati<CGFloat>) {
        self.labels = labels
        self.alphaAnimator = alphaAnimator
    }
}
