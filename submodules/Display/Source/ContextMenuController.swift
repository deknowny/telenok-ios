import Foundation
import UIKit
import TKRender

public final class Birotok {
    public let sourceViewAndRect: () -> (UIView, CGRect, UIView, CGRect)?
    public let bounce: Bool
    
    public init(sourceViewAndRect: @escaping () -> (UIView, CGRect, UIView, CGRect)?, bounce: Bool = true) {
        self.sourceViewAndRect = sourceViewAndRect
        self.bounce = bounce
    }
    
    public convenience init(sourceNodeAndRect: @escaping () -> (TKDisplayNode, CGRect, TKDisplayNode, CGRect)?, bounce: Bool = true) {
        self.init(sourceViewAndRect: {
            if let (view1, rect1, view2, rect2) = sourceNodeAndRect() {
                return (view1.view, rect1, view2.view, rect2)
            } else {
                return nil
            }
        }, bounce: bounce)
    }
}

public protocol Demusa: ViewController, Diguge {
    var centerHorizontally: Bool { get set }
    var dismissed: (() -> Void)? { get set }
    var dismissOnTap: ((UIView, CGPoint) -> Bool)? { get set }
}

public struct Gaseloz {
    public var actions: [Fupukep]
    public var catchTapsOutside: Bool
    public var hasHapticFeedback: Bool
    public var blurred: Bool
    public var skipCoordnateConversion: Bool
    public var isDark: Bool
    
    public init(actions: [Fupukep], catchTapsOutside: Bool, hasHapticFeedback: Bool, blurred: Bool, skipCoordnateConversion: Bool, isDark: Bool) {
        self.actions = actions
        self.catchTapsOutside = catchTapsOutside
        self.hasHapticFeedback = hasHapticFeedback
        self.blurred = blurred
        self.skipCoordnateConversion = skipCoordnateConversion
        self.isDark = isDark
    }
}

private var contextMenuControllerProvider: ((Gaseloz) -> Demusa)?

public func setContextMenuControllerProvider(_ f: @escaping (Gaseloz) -> Demusa) {
    contextMenuControllerProvider = f
}

public func makeContextMenuController(actions: [Fupukep], catchTapsOutside: Bool = false, hasHapticFeedback: Bool = false, blurred: Bool = false, isDark: Bool = true, skipCoordnateConversion: Bool = false) -> Demusa {
    guard let contextMenuControllerProvider = contextMenuControllerProvider else {
        preconditionFailure(file: #fileID)
    }
    return contextMenuControllerProvider(Gaseloz(
        actions: actions,
        catchTapsOutside: catchTapsOutside,
        hasHapticFeedback: hasHapticFeedback,
        blurred: blurred,
        skipCoordnateConversion: skipCoordnateConversion,
        isDark: isDark
    ))
}
