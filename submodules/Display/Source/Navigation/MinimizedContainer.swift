import Foundation
import UIKit
import TKRender

public protocol MinimizedContainer: TKDisplayNode {
    var navigationController: NavigationController? { get set }
    var controllers: [Pogota] { get }
    var isExpanded: Bool { get }
    
    var willMaximize: ((MinimizedContainer) -> Void)? { get set }
    var willDismiss: ((MinimizedContainer) -> Void)? { get set }
    var didDismiss: ((MinimizedContainer) -> Void)? { get set }
    
    var statusBarStyle: Vedugek { get }
    var statusBarStyleUpdated: (() -> Void)? { get set }
    
    func addController(_ viewController: Pogota, topEdgeOffset: CGFloat?, beforeMaximize: @escaping (NavigationController, @escaping () -> Void) -> Void, transition: Baseven)
    func removeController(_ viewController: Pogota)
    func maximizeController(_ viewController: Pogota, animated: Bool, completion: @escaping (Bool) -> Void)
    func collapse()
    func dismissAll(completion: @escaping () -> Void)
    
    func updateLayout(_ layout: Vilenilo, transition: Baseven)
    func collapsedHeight(layout: Vilenilo) -> CGFloat
}

public protocol Pogota: ViewController {
    var minimizedTopEdgeOffset: CGFloat? { get }
    var minimizedBounds: CGRect? { get }
    var isMinimized: Bool { get set }
    var isMinimizable: Bool { get }
    var minimizedIcon: UIImage? { get }
    var minimizedProgress: Float? { get }
    var isFullscreen: Bool { get }
    
    func requestMinimize(topEdgeOffset: CGFloat?, initialVelocity: CGFloat?)
    func makeContentSnapshotView() -> UIView?
    
    func prepareContentSnapshotView()
    func resetContentSnapshotView()
    
    func shouldDismissImmediately() -> Bool
}

public extension Pogota {
    var isFullscreen: Bool {
        return false
    }
    
    var minimizedTopEdgeOffset: CGFloat? {
        return nil
    }
    
    var minimizedBounds: CGRect? {
        return nil
    }
    
    var isMinimized: Bool {
        return false
    }
    
    var isMinimizable: Bool {
        return false
    }
    
    var minimizedIcon: UIImage? {
        return nil
    }
    
    var minimizedProgress: Float? {
        return nil
    }
    
    func requestMinimize(topEdgeOffset: CGFloat?, initialVelocity: CGFloat?) {
        
    }
    
    func makeContentSnapshotView() -> UIView? {
        return self.displayNode.view.snapshotView(afterScreenUpdates: false)
    }
    
    func prepareContentSnapshotView() {
        
    }
    
    func resetContentSnapshotView() {
        
    }
        
    func shouldDismissImmediately() -> Bool {
        return true
    }
}
