import UIKit
import TKRender
import UIKitRuntimeUtils

// A navigation bar item that shows a node instead of a title or image. UIKitRuntimeUtils (Objective-C, below Display)
// keeps the node as an untyped associated object (`customNodeObject`) so it does not depend on AsyncDisplayKit; the
// typed face Swift has always used lives here. The implicitly unwrapped signatures are the ones Swift imported from the
// old Objective-C declaration (`initWithCustomDisplayNode:` / `TKDisplayNode *customDisplayNode`), so callers that write
// `UIBarButtonItem(customDisplayNode: node)!`, `guard let item = UIBarButtonItem(customDisplayNode:)` or
// `item.customDisplayNode as? T` read the same.
// Replaced: submodules/UIKitRuntimeUtils/Source/UIKitRuntimeUtils/UIBarButtonItem+Proxy.h@telenok-main (typed property).
public extension UIBarButtonItem {
    convenience init!(customDisplayNode: TKDisplayNode) {
        self.init(customNodeObject: customDisplayNode)
    }

    var customDisplayNode: TKDisplayNode! {
        return self.customNodeObject as? TKDisplayNode
    }
}
