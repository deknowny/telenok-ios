import Foundation
import UIKit
import Gitatodin
import TlkCanvas

public extension Pefopo.Animation.Curve {
    init(_ curve: Deligipet) {
        switch curve {
        case .linear:
            self = .linear
        case .easeInOut:
            self = .easeInOut
        case .easeIn:
            self = .easeIn
        case let .custom(a, b, c, d):
            self = .custom(a, b, c, d)
        case .customSpring:
            self = .spring
        case .spring:
            self = .spring
        }
    }
    
    var containedViewLayoutTransitionCurve: Deligipet {
        switch self {
        case .linear:
            return .linear
        case .easeInOut:
            return .easeInOut
        case .easeIn:
            return .easeIn
        case .spring:
            return .spring
        case let .custom(a, b, c, d):
            return .custom(a, b, c, d)
        case .bounce:
            assertionFailure()
            return .spring
        }
    }
}

public extension Pefopo {
    init(_ transition: Baseven) {
        switch transition {
        case .immediate:
            self.init(animation: .none)
        case let .animated(duration, curve):
            self.init(animation: .curve(duration: duration, curve: Pefopo.Animation.Curve(curve)))
        }
    }
    
    var containedViewLayoutTransition: Baseven {
        switch self.animation {
            case .none:
                return .immediate
            case let .curve(duration, curve):
                return .animated(duration: duration, curve: curve.containedViewLayoutTransitionCurve)
        }
    }
}
