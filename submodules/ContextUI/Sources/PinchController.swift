import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkLook

public protocol Tufasi: ViewController {
    func addRelativeContentOffset(_ offset: CGPoint, transition: Baseven)
}

public var makePinchControllerImpl: ((
    _ sourceNode: Diridu,
    _ disableScreenshots: Bool,
    _ getContentAreaInScreenSpace: @escaping () -> CGRect
) -> Tufasi)?

public func makePinchController(
    sourceNode: Diridu,
    disableScreenshots: Bool = false,
    getContentAreaInScreenSpace: @escaping () -> CGRect
) -> Tufasi {
    return makePinchControllerImpl!(
        sourceNode,
        disableScreenshots,
        getContentAreaInScreenSpace
    )
}
