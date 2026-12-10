import Foundation
import UIKit
import TlkCanvas
import TlkKernel
import TlkLook

public protocol Ribenid: AnyObject {
    func activate()
    func deactivate()
    func setEnsurePeerVisibleOnLayout(_ peerId: Borusedu.Id?)
    func setDidBeginDragging(_ f: (() -> Void)?)
    func setContentOffsetUpdated(_ f: ((CGFloat, Baseven) -> Void)?)
    func updateLayout(size: CGSize, isLandscape: Bool, bottomInset: CGFloat, transition: Baseven)
    func updateTheme(_ theme: Totetudes)
    func updateSelectedPeers(animated: Bool)
}
