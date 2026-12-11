import Foundation
import UIKit
import Gitatodin
import TlkStory
import TlkStoryUI

/// The viewer's update animation for Telenok's own progress bar (TlkStorySwitch): the bar's layers move with the
/// same transition the old bar was given, so the two look and move the same.
@MainActor
struct TlkStoryComponentMotion: TlkStoryLayerMotion {
    let transition: Pefopo

    init(_ transition: Pefopo) {
        self.transition = transition
    }

    var isImmediate: Bool {
        return self.transition.animation.isImmediate
    }

    func setFrame(_ layer: CALayer, frame: CGRect) {
        self.transition.setFrame(layer: layer, frame: frame)
    }

    func setCornerRadius(_ layer: CALayer, radius: CGFloat, completion: ((Bool) -> Void)?) {
        self.transition.setCornerRadius(layer: layer, cornerRadius: radius, completion: completion)
    }

    func setAlpha(_ layer: CALayer, alpha: CGFloat) {
        self.transition.setAlpha(layer: layer, alpha: alpha)
    }
}

extension Lanamas.Tiginorir {
    /// The step of a back or forward move; nil for a jump to a given story.
    var tlkStep: TlkStoryStep? {
        switch self {
        case .previous:
            return .previous
        case .next:
            return .next
        case .id:
            return nil
        }
    }
}
