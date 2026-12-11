import Foundation
import UIKit
import TlkCanvas
import TKRender

public func createGradientBackgroundNode(colors: [UIColor]? = nil, useSharedAnimationPhase: Bool = false) -> Zakusaf {
    return Zakusaf(colors: colors, useSharedAnimationPhase: useSharedAnimationPhase)
}
