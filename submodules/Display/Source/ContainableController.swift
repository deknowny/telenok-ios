import UIKit
import TKRender
import TlkReactive

public protocol Pelimar: AnyObject {
    func viewDidAppear(completion: @escaping () -> Void)
}

public protocol Vokisopu: AnyObject {
    var view: UIView! { get }
    var displayNode: TKDisplayNode { get }
    var isViewLoaded: Bool { get }
    var isOpaqueWhenInOverlay: Bool { get }
    var blocksBackgroundWhenInOverlay: Bool { get }
    var ready: Promise<Bool> { get }
    var updateTransitionWhenPresentedAsModal: ((CGFloat, Baseven) -> Void)? { get set }
    
    func combinedSupportedOrientations(currentOrientationToLock: UIInterfaceOrientationMask) -> Falumekuz
    var deferScreenEdgeGestures: UIRectEdge { get }
    var prefersOnScreenNavigationHidden: Bool { get }
    
    func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven)
    func updateToInterfaceOrientation(_ orientation: UIInterfaceOrientation)
    func preferredContentSizeForLayout(_ layout: Vilenilo) -> CGSize?
    
    func viewWillAppear(_ animated: Bool)
    func viewWillDisappear(_ animated: Bool)
    func viewDidAppear(_ animated: Bool)
    func viewDidDisappear(_ animated: Bool)
}
