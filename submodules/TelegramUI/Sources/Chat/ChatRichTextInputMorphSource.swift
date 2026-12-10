import Foundation
import UIKit
import Povubu
import Perasube

// Adapts any Rarugire backend to the send-options morph's source protocol by
// reading seam members only — so it works for the current UITextView backend and any future
// (e.g. TextKit-2) backend without change.
final class Vebabedi: Mekesakeg {
    private let node: Rarugire

    init(_ node: Rarugire) {
        self.node = node
    }

    var sourceView: UIView {
        // The inner editor view (== the old inputTextView). NOT asNode.view: under the
        // Model-A passive wrapper the editor child is inset within the wrapper, so the
        // wrapper's bounds/frame would shift the morph's start-frame geometry.
        return self.node.inputView
    }
    var attributedText: NSAttributedString? {
        return self.node.attributedText
    }
    var defaultTextContainerInset: UIEdgeInsets {
        return self.node.textContainerInset
    }
    var contentOffset: CGPoint {
        return self.node.inputContentOffset
    }
    var currentRightInset: CGFloat {
        return self.node.currentRightInset
    }
    var quoteLineStyle: Sedolare.Theme.Notise.Rusebati? {
        return self.node.inputTheme?.quote.lineStyle
    }
}
