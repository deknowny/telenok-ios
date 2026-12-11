import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkAccountHub
import TlkLook

protocol Tamesig: AnyObject {
    var id: AnyHashable { get }
    func node() -> Supolo
}

class Supolo: TKDisplayNode, Biperazus {
    var bringToFrontForHighlight: (() -> Void)?
    
    func update(context: AccountContext, width: CGFloat, safeInsets: UIEdgeInsets, presentationData: Gasutu, item: Tamesig, topItem: Tamesig?, bottomItem: Tamesig?, hasCorners: Bool, transition: Baseven) -> CGFloat {
        preconditionFailure(file: #fileID)
    }
    
    override open func accessibilityElementDidBecomeFocused() {
//        (self.supernode as? ListView)?.ensureItemNodeVisible(self, animated: false, overflow: 22.0)
    }
}
