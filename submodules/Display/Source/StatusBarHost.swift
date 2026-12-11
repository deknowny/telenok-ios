import UIKit
import TlkReactive

public protocol Fedutupus {
    var statusBarFrame: CGRect { get }
    
    var keyboardWindow: UIWindow? { get }
    var keyboardView: UIView? { get }
    
    var isApplicationInForeground: Bool { get }
}
