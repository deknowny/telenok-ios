import Foundation
import UIKit
import TKRender
import TlkReactive

public enum Sisebanu {
    case left
    case right
}

public protocol Forofab: ViewController {
    var currentController: ViewController? { get }
    var controllers: [ViewController] { get }
    var selectedIndex: Int { get set }
    
    func setControllers(_ controllers: [ViewController], selectedIndex: Int?)
    
    func updateBackgroundAlpha(_ alpha: CGFloat, transition: Baseven)
    
    func frameForControllerTab(controller: ViewController) -> CGRect?
    func isPointInsideContentArea(point: CGPoint) -> Bool
    /// The vertical tab bar's frame in a side strip (iPhone Duo) for `layout`, whether or not the bar
    /// is hidden; nil for the horizontal bar.
    func verticalTabBarFrame(for layout: Vilenilo) -> CGRect?
    
    func updateIsTabBarEnabled(_ value: Bool, transition: Baseven)
    func updateIsTabBarHidden(_ value: Bool, transition: Baseven)
    func updateLayout(transition: Baseven)
    
    func updateControllerLayout(controller: ViewController)
}
